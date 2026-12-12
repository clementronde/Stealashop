--!nocheck
-- Banc boostready : scénarios (voir run.sh). SOURCES est posé par run.sh.
local checks, fails = 0, 0
local function check(ok, what)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC : " .. what)
	elseif VERBOSE then
		print("ok : " .. what)
	end
end

local function anything()
	local t = {}
	return setmetatable(t, { __index = function(_, k) return anything() end })
end
Color3, Vector2, Vector3, UDim2, UDim, Enum = anything(), anything(), anything(), anything(), anything(), anything()
Color3 = setmetatable({}, { __index = function() return function() return {} end end })

local function signal()
	return { Connect = function() return { Disconnect = function() end } end }
end

-- Faux bouton : Visible lisible, Activated, pas d'enfant.
local function fakeButton(name)
	local b = { Name = name, Visible = true, Activated = signal(), Parent = nil }
	function b:IsA(c) return c == "GuiButton" or c == "GuiObject" or c == "Instance" end
	function b:GetAttribute() return nil end
	function b:FindFirstChild() return nil end
	function b:GetDescendants() return {} end
	function b:GetPropertyChangedSignal() return signal() end
	return b
end

-- `edit(path, src)` retouche une source avant chargement ; `state.zone` = zone du joueur (0 = safe).
local function world(gameId, edit)
	local state = { zone = 1 }
	local fakeGame = { GameId = gameId, PlaceId = 0, PrivateServerOwnerId = 0 }
	local nodes = {}
	local function node(path)
		if nodes[path] then return nodes[path] end
		local n = { __path = path, __kids = {} }
		n.Name = string.match(path, "([^/]+)$") or path
		nodes[path] = n
		local parentPath = string.match(path, "^(.*)/[^/]+$")
		if parentPath then
			local p = node(parentPath)
			n.Parent = p
			p.__kids[n.Name] = n
		end
		function n:FindFirstChild(child) return self.__kids[child] end
		function n:WaitForChild(child) return assert(self.__kids[child], "WaitForChild " .. child) end
		function n:GetChildren() local l = {} for _, k in self.__kids do table.insert(l, k) end return l end
		function n:IsA(class) return class == "ModuleScript" or class == "Instance" end
		function n:GetAttribute() return nil end
		function n:GetFullName() return self.__path end
		setmetatable(n, { __index = function(self, k) return rawget(self, "__kids")[k] end })
		return n
	end
	for path in SOURCES do node((string.gsub(path, "%.luau$", ""))) end
	node("client/Controllers/ZoneGateController")
	local shared = node("shared")
	local sleep = fakeButton("SleepButton")
	local gui = fakeButton("UI_HUD")
	gui.GetDescendants = function() return { sleep } end
	function gui:IsA(c) return c == "ScreenGui" or c == "Instance" end
	local playerGui = { ChildAdded = signal() }
	function playerGui:FindFirstChild(name) return if name == "UI_HUD" then gui else nil end
	local player = { UserId = 1 }
	function player:GetAttribute() return nil end
	function player:GetAttributeChangedSignal() return signal() end
	function player:WaitForChild() return playerGui end
	local services = {
		ReplicatedStorage = { WaitForChild = function(_, name) assert(name == "Shared", name) return shared end },
		Players = { LocalPlayer = player },
		RunService = { Heartbeat = signal(), IsStudio = function() return false end },
		Workspace = { GetServerTimeNow = function() return 1000 end, GetAttribute = function() return nil end },
	}
	function fakeGame:GetService(name)
		return services[name] or setmetatable({}, { __index = function() return function() return false end end })
	end
	local cache = {}
	local function req(n)
		local path = n.__path
		if cache[path] ~= nil then return cache[path] end
		local src
		if path == "client/Controllers/ZoneGateController" then
			src = "return { GetZone = function() return ZONE() end }"
		else
			src = assert(SOURCES[path .. ".luau"], "source absente : " .. path)
		end
		if edit then src = edit(path, src) end
		local fn = assert(loadstring(src, "=" .. path))
		local env = setmetatable({ script = n, game = fakeGame, ZONE = function() return state.zone end }, { __index = getfenv(0) })
		env.require = req
		setfenv(fn, env)
		cache[path] = fn()
		return cache[path]
	end
	local hud = req(node("client/Controllers/HudMenuController"))
	hud.Start()
	return hud, sleep, state, req(shared.Config.Balance)
end

-- Retouche : lignes « Clé = valeur » de Features (interrupteurs) et lignes de Boosts (prêt / Id).
local function edits(opts)
	return function(path, src)
		local function sub(p, r)
			local out, n = string.gsub(src, p, r)
			assert(n == 1, p .. " introuvable (" .. path .. ")")
			src = out
		end
		if path == "shared/Config/Features" then
			sub("\n\tBoostButtonReadyOnly = %a+,", "\n\tBoostButtonReadyOnly = " .. tostring(opts.prod) .. ",")
			sub("\n\tBoostButtonReadyOnlyDev = %a+,", "\n\tBoostButtonReadyOnlyDev = " .. tostring(opts.dev) .. ",")
		elseif path == "shared/Config/Boosts" then
			-- 13/12 (Sleeping Guards codé) : Ready suit l'interrupteur SleepGuardsBoost ; le banc le force à chaque passe.
			sub('Ready = switchOn%("SleepGuardsBoost"%),', "Ready = " .. tostring(opts.ready == true) .. ",")
		end
		return src
	end
end

local _, _, _, Balance = world(0)
local DEV = Balance.Profiles.DevGameId
check(type(DEV) == "number" and DEV ~= 0, "GameId du jeu DEV lu dans Config/Balance")

local function shownIn(gameId, opts, zone)
	local hud, sleep, state = world(gameId, edits(opts))
	state.zone = zone
	hud.Refresh()
	return sleep.Visible, hud.GetShown().SleepGuards
end

-- Interrupteurs allumés (PROD, DEV)
check(shownIn(0, { prod = true, dev = true }, 1) == false, "PROD allumé, couloir, Ready faux : SleepButton caché")
check(shownIn(DEV, { prod = true, dev = true }, 1) == false, "DEV allumé, couloir, Ready faux : SleepButton caché")
check(shownIn(0, { prod = true, dev = true, ready = true }, 1) == true, "PROD allumé, couloir, Ready vrai et Id > 0 : montré")
check(shownIn(0, { prod = true, dev = true, ready = true }, 0) == false, "PROD allumé, zone safe, Ready vrai : caché (règle)")
-- Coupés : comme avant
check(shownIn(0, { prod = false, dev = false }, 1) == true, "coupés, couloir, Ready faux : montré comme avant")
check(shownIn(0, { prod = false, dev = false }, 0) == false, "coupés, zone safe : caché")
-- Variante Dev seule : seulement dans le jeu DEV
check(shownIn(DEV, { prod = false, dev = true }, 1) == false, "Dev seul, jeu DEV : caché")
check(shownIn(0, { prod = false, dev = true }, 1) == true, "Dev seul, jeu PROD : montré comme avant")
-- Passage de la zone : suit la règle quand l'effet est prêt
do
	local hud, sleep, state = world(0, edits({ prod = true, dev = true, ready = true }))
	state.zone = 0; hud.Refresh()
	check(sleep.Visible == false, "prêt, zone safe : caché")
	state.zone = 2; hud.Refresh()
	check(sleep.Visible == true, "prêt, zone 2 : montré")
	state.zone = 0; hud.Refresh()
	check(sleep.Visible == false, "prêt, retour en zone safe : recaché")
end

print(string.format("banc boostready : %d vérification(s), %d échec(s)", checks, fails))
