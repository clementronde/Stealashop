-- Banc a721 : compte à rebours de la prochaine zone (L-721). ROOT posé par run.sh.
local checks, fails = 0, 0
local function check(cond, label)
	checks += 1
	if not cond then
		fails += 1
		print("ÉCHEC : " .. label)
	end
end
local function readFile(path)
	return assert(SOURCES[path], path)
end
-- Cantin 17/12 tard (Config/NextZone.NotBefore = samedi 26/12/2026 16 h de Paris) : les scénarios d'avant tournent sans
-- plancher (NotBefore = 0 dans leur copie) ; le plancher est vérifié à part, à la fin. Copie d'avant : tests.luau.avant-notbefore.
local NEXTZONE_ORIGINAL = SOURCES["src/shared/Config/NextZone.luau"]
SOURCES["src/shared/Config/NextZone.luau"] = (string.gsub(NEXTZONE_ORIGINAL, "\n\tNotBefore = %d+,", "\n\tNotBefore = 0,", 1))

-- Faux Roblox minimal
local Node = {}
Node.__index = function(t, k) local m = rawget(Node, k); if m ~= nil then return m end for _, c in rawget(t, "kids") do if c.Name == k then return c end end return nil end
local function node(class, name, parent)
	local n = setmetatable({ ClassName = class, Name = name, Parent = parent, kids = {}, attrs = {}, Text = "" }, Node)
	if parent then table.insert(parent.kids, n) end
	return n
end
function Node:IsA(c) return self.ClassName == c or (c == "BasePart" and self.ClassName == "Part") end
function Node:FindFirstChild(name, rec)
	for _, k in self.kids do
		if k.Name == name then return k end
		if rec then local r = k:FindFirstChild(name, true); if r then return r end end
	end
	return nil
end
function Node:WaitForChild(name) return self:FindFirstChild(name) or error("absent " .. name) end
function Node:GetAttribute(a) return self.attrs[a] end
function Node:SetAttribute(a, v) self.attrs[a] = v end

local nowServer = 0
local function build()
	local ws = node("Workspace", "Workspace")
	function ws:GetServerTimeNow() return nowServer end
	return ws
end

local function load(path, env)
	local fn = assert(loadstring(readFile(path), "=" .. path))
	setfenv(fn, env)
	return fn()
end

-- Environnement d'un module : require par étiquette (tag) des faux ModuleScript.
local function makeEnv(ws, features, isDev, configValue)
	local Shared = node("Folder", "Shared")
	local ConfigF = node("Folder", "Config", Shared)
	local registry = {}
	local function req(m)
		local key = m.tag
		if key == "DeepFreeze" then return function(t) return t end end
		return registry[key] or error("require inconnu " .. tostring(key))
	end
	for _, n in { "Features", "ProductIds", "NextZone", "DeepFreeze", "Codes", "LiveEvents" } do
		node("ModuleScript", n, ConfigF).tag = n
	end
	node("ModuleScript", "NextZoneCountdown", Shared).tag = "NextZoneCountdown"
	local holder = node("ModuleScript", "x", ConfigF)
	holder.tag = "x"
	registry.Features = features
	registry.ProductIds = { IsDev = isDev }
	registry.NextZone = load("src/shared/Config/NextZone.luau", setmetatable({ script = holder, require = req }, { __index = _G }))
	local cfgEnv = function() return setmetatable({ script = holder, require = req }, { __index = _G }) end
	registry.LiveEvents = load("src/shared/Config/LiveEvents.luau", cfgEnv())
	registry.Codes = load("src/shared/Config/Codes.luau", cfgEnv())
	registry.NextZoneCountdown = load("src/shared/NextZoneCountdown.luau", setmetatable({}, { __index = _G }))
	local rs = node("Folder", "RS")
	table.insert(rs.kids, Shared)
	local env = setmetatable({
		game = {
			GetService = function(_, s)
				if s == "ReplicatedStorage" then return rs end
				if s == "Workspace" then return ws end
				if s == "ConfigService" then
					return {
						GetConfigAsync = function()
							return { GetValue = function(_, k) if k == "NextZone_UnixTime" then return configValue end return nil end }
						end,
					}
				end
				return nil
			end,
		},
		script = holder,
		require = req,
		task = { spawn = function() end, wait = function() end },
		warn = function() end,
	}, { __index = _G })
	return env, registry.NextZoneCountdown, registry.NextZone, registry.Codes
end

-- 1. Logique pure
do
	local _, cd, st = makeEnv(build(), {}, false, nil)
	check(st.DefaultUnix == 0, "par défaut : aucune date")
	check(cd.Compute(0, 1000, 86400).soon == true, "sans date : SOON")
	check(cd.Compute(5000, 5000, 86400).soon == true, "date atteinte : SOON")
	check(cd.Compute(5000, 9000, 86400).soon == true, "date passée : SOON")
	check(cd.Compute(0 / 0, 1, 86400).soon == true, "NaN : SOON")
	local r = cd.Compute(1000 + 6 * 86400 + 23 * 3600 + 59 * 60 + 59, 1000, 86400)
	check(r.soon == false and r.countdown == "6d 23h 59m", "6d 23h 59m, obtenu " .. tostring(r.countdown))
	check(cd.Compute(1000 + 7 * 86400, 1000, 86400).countdown == "7d 00h 00m", "7d 00h 00m")
	check(cd.Compute(1000 + 86400, 1000, 86400).countdown == "1d 00h 00m", "exactement 1 jour : format jours")
	check(cd.Compute(1000 + 86399, 1000, 86400).countdown == "23h 59m 59s", "dernier jour : secondes")
	check(cd.Compute(1000 + 1, 1000, 86400).countdown == "00h 00m 01s", "une seconde")
	check(cd.Compute(1000.4, 1000, 86400).countdown == "00h 00m 01s", "fraction arrondie vers le haut")
end

-- 2. Contrôleur et service
local function wall(ws, mode)
	local map = node("Folder", "Map", ws)
	local z6 = node("Folder", "Zone_6", map)
	local w = node("Part", "NextZoneWall", z6)
	local gui = node("SurfaceGui", "SG_NextZone", w)
	local t, c
	if mode ~= "none" then
		t = node("TextLabel", "Title", gui)
		t.Text = "NEW ZONE IN"
		if mode ~= "notitle" then
			c = node("TextLabel", "Countdown", gui)
			c.Text = "7d 00h 00m"
		end
	end
	return t, c
end
local function modules(ws, features, isDev, configValue)
	local env = makeEnv(ws, features, isDev, configValue)
	local ctl = load("src/client/Controllers/NextZoneController.luau", env)
	local svc = load("src/server/Services/NextZoneService.luau", env)
	return ctl, svc
end
local ON = { NextZoneCountdownDev = true }

do -- DEV, clé -1 : « NEW ZONE » / « SOON » (retour sans republier)
	local ws = build()
	local t, c = wall(ws)
	local ctl, svc = modules(ws, ON, true, -1)
	svc.Refresh()
	check(ws:GetAttribute("NextZoneUnix") == 0, "serveur : clé -1, date 0")
	ctl.Tick()
	check(t.Text == "NEW ZONE" and c.Text == "SOON", "clé -1 : NEW ZONE / SOON")
end
do -- clé absente ou 0 : prochain rendez-vous de la MAJ (samedi 16 h Paris), Title de Clément
	for _, cfg in { "absente", 0 } do
		local ws = build()
		local t, c = wall(ws)
		local ctl, svc = modules(ws, ON, true, if cfg == "absente" then nil else 0)
		local before = os.time()
		svc.Refresh()
		local unix = ws:GetAttribute("NextZoneUnix")
		check(type(unix) == "number" and unix > before and unix - before <= 7 * 86400, "clé " .. tostring(cfg) .. " : prochain samedi, dans la semaine")
		check(os.date("!%w", unix) == "6", "clé " .. tostring(cfg) .. " : un samedi")
		nowServer = unix - 3 * 86400
		ctl.Tick()
		check(t.Text == "NEW ZONE IN" and c.Text == "3d 00h 00m", "clé " .. tostring(cfg) .. " : compte à rebours, obtenu " .. c.Text)
		nowServer = 0
	end
end
do -- ReadUnix : hiver, été, juste après 16 h, bascules d'heure ; clé > 0 prioritaire
	local _, _, _, codes = makeEnv(build(), {}, true, nil)
	local ws = build()
	local _, svc = modules(ws, ON, true, nil)
	check(svc.ReadUnix(1796983200) == 1797087600, "vendredi 11/12 hiver : samedi 12/12 15:00 UTC (16 h Paris)")
	check(svc.ReadUnix(1796896800) == 1797087600, "jeudi 10/12 : même samedi")
	check(svc.ReadUnix(1797087600 - 1) == 1797087600, "1 s avant 16 h : ce samedi")
	check(svc.ReadUnix(1797087600) == 1797692400, "pile 16 h : samedi suivant")
	check(svc.ReadUnix(1797087601) == 1797692400, "juste après 16 h : samedi suivant")
	check(svc.ReadUnix(1783173600 + 1) == 1783778400, "été : samedi 11/07 14:00 UTC (16 h Paris)")
	check(svc.ReadUnix(1774713600) == 1775311200, "bascule mars : samedi 28/03 16 h UTC -> samedi 04/04 14:00 UTC (été)")
	check(svc.ReadUnix(1792854000) == 1793458800, "bascule octobre : samedi 24/10 15:00 UTC -> samedi 31/10 15:00 UTC (hiver)")
	check(svc.ReadUnix(1796983200) == codes.NextUpdateAt(1796983200), "même date que UpdateCountdown (Codes.NextUpdateAt)")
	local ws2 = build()
	local _, svc2 = modules(ws2, ON, true, 1900000000)
	check(svc2.ReadUnix(1796983200) == 1900000000, "clé > 0 : prioritaire sur le samedi")
	local _, svc3 = modules(build(), ON, true, -1)
	check(svc3.ReadUnix(1796983200) == 0, "clé -1 : 0 (SOON)")
end
do -- date future, puis dernier jour, puis passée
	local ws = build()
	local t, c = wall(ws)
	local ctl, svc = modules(ws, ON, true, 1000 + 3 * 86400 + 3600)
	nowServer = 1000
	svc.Refresh()
	ctl.Tick()
	check(c.Text == "3d 01h 00m" and t.Text == "NEW ZONE IN", "date future : jours, Title de Clément, obtenu " .. c.Text .. " / " .. t.Text)
	nowServer = 1000 + 3 * 86400 + 3600 - 3661
	ctl.Tick()
	check(c.Text == "01h 01m 01s", "dernier jour : secondes, obtenu " .. c.Text)
	nowServer = 1000 + 3 * 86400 + 3600
	ctl.Tick()
	check(t.Text == "NEW ZONE" and c.Text == "SOON", "date passée : SOON")
	nowServer = 0
end
do -- clé négative : date par défaut
	local ws = build()
	wall(ws)
	local _, svc = modules(ws, ON, true, -5)
	svc.Refresh()
	check(ws:GetAttribute("NextZoneUnix") == 0, "clé négative : défaut")
end
do -- PROD (interrupteur Dev, jeu non DEV) et tout éteint : on ne touche à rien
	local ws = build()
	local t, c = wall(ws)
	local ctl, svc = modules(ws, ON, false, 9999999999)
	svc.Refresh()
	ctl.Tick()
	check(t.Text == "NEW ZONE IN" and c.Text == "7d 00h 00m", "PROD : textes de Clément intacts")
	check(ws:GetAttribute("NextZoneUnix") == nil, "PROD : aucun attribut")
	local ws2 = build()
	local _, c2 = wall(ws2)
	local ctl2 = modules(ws2, { NextZoneCountdown = false, NextZoneCountdownDev = false }, true, nil)
	ctl2.Tick()
	check(c2.Text == "7d 00h 00m", "tout éteint, même en DEV : intact")
end
do -- éléments absents : rien, sans erreur
	for _, mode in { "none", "notitle" } do
		local ws = build()
		wall(ws, mode)
		local ctl = modules(ws, ON, true, nil)
		check(pcall(ctl.Tick), "étiquettes absentes (" .. mode .. ") : pas d'erreur")
	end
	local ctl = modules(build(), ON, true, nil)
	check(pcall(ctl.Tick), "aucun mur : pas d'erreur")
	local ws2 = build()
	node("Folder", "Map", ws2)
	local ctl2 = modules(ws2, ON, true, nil)
	check(pcall(ctl2.Tick), "Map sans mur : pas d'erreur")
end

-- 3. Contrat et interrupteurs
do
	local src = readFile("src/shared/Contract/Models.luau")
	check(string.find(src, 'Names = { "NextZoneWall" }', 1, true) ~= nil, "contrat : NextZoneWall dans Models")
	check(string.find(src, 'Name = "SG_NextZone"', 1, true) ~= nil and string.find(src, 'Name = "Countdown"', 1, true) ~= nil, "contrat : SG_NextZone, Countdown")
	local feat = readFile("src/shared/Config/Features.luau")
	check(string.find(feat, "NextZoneCountdown = false", 1, true) ~= nil and string.find(feat, "NextZoneCountdownDev = true", 1, true) ~= nil, "interrupteurs PROD faux / DEV vrai")
end

do -- plancher NotBefore : Cantin 24/12 (« 7 jours, samedi prochain ») : samedi 02/01/2027 16 h de Paris = 1798902000 (avant : 26/12)
	check(string.find(NEXTZONE_ORIGINAL, "NotBefore = 1798902000,", 1, true) ~= nil, "Config/NextZone.NotBefore = samedi 02/01 15:00 UTC")
	SOURCES["src/shared/Config/NextZone.luau"] = NEXTZONE_ORIGINAL
	local _, svcN = modules(build(), ON, true, nil)
	check(svcN.ReadUnix(1798131600) == 1798902000, "jeudi 24/12 18 h : plus samedi 26/12, mais samedi 02/01 16 h Paris")
	check(svcN.ReadUnix(1798297200 + 1) == 1798902000, "après le samedi 26/12 : toujours le 02/01")
	check(svcN.ReadUnix(1798902000 + 1) == 1799506800, "le 02/01 passé : samedi 09/01 16 h Paris (rythme normal)")
	local _, svcK = modules(build(), ON, true, 1900000000)
	check(svcK.ReadUnix(1798131600) == 1900000000, "clé Configs > 0 : toujours prioritaire sur le plancher")
end

print(string.format("banc a721 : %d vérification(s), %d échec(s)", checks, fails))
