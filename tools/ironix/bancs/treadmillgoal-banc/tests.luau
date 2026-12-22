--!nocheck
-- Banc treadmillgoal : scénarios (voir run.sh). SOURCES est posé par run.sh.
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
	return setmetatable({}, { __index = function() return function() return {} end end })
end
Color3, Vector2, Enum, UDim = anything(), anything(), anything(), anything()
UDim2 = setmetatable({ new = function(xs, xo, ys, yo) return { X = { Scale = xs, Offset = xo }, Y = { Scale = ys, Offset = yo } } end }, { __index = anything() })
Vector3 = setmetatable({ new = function(x, y, z) return { X = x, Y = y, Z = z } end }, { __index = anything() })

-- Faux Instances : arbre, FindFirstChild récursif, Clone, attributs.
local Inst = {}
Inst.__index = function(t, k)
	if k == "Parent" then return rawget(t, "_parent") end
	return Inst[k]
end
local function new(class, name, props)
	local o = setmetatable({ ClassName = class, Name = name, Children = {}, Attributes = {} }, Inst)
	for k, v in props or {} do o[k] = v end
	return o
end
function Inst.__newindex(t, k, v)
	if k == "Parent" then
		local old = rawget(t, "_parent")
		if old then local i = table.find(old.Children, t) if i then table.remove(old.Children, i) end end
		if v then table.insert(v.Children, t) end
		rawset(t, "_parent", v)
		return
	end
	rawset(t, k, v)
end
function Inst:Add(child) child.Parent = self return child end
function Inst:IsA(class)
	return self.ClassName == class or class == "Instance" or (class == "GuiObject" and (self.ClassName == "Frame" or self.ClassName == "TextLabel"))
		or (class == "BasePart" and self.ClassName == "Part") or (class == "LuaSourceContainer" and self.ClassName == "Script")
end
function Inst:FindFirstChild(name, recursive)
	for _, c in self.Children do
		if c.Name == name then return c end
	end
	if recursive then
		for _, c in self.Children do
			local f = c:FindFirstChild(name, true)
			if f then return f end
		end
	end
	return nil
end
function Inst:FindFirstChildOfClass(class)
	for _, c in self.Children do if c.ClassName == class then return c end end
	return nil
end
function Inst:GetChildren() return table.clone(self.Children) end
function Inst:GetDescendants()
	local l = {}
	for _, c in self.Children do table.insert(l, c) for _, d in c:GetDescendants() do table.insert(l, d) end end
	return l
end
function Inst:Clone()
	local copy = new(self.ClassName, self.Name)
	for k, v in self do
		if k ~= "Children" and k ~= "_parent" and k ~= "Attributes" then rawset(copy, k, v) end
	end
	for _, c in self.Children do copy:Add(c:Clone()) end
	return copy
end
function Inst:Destroy() self.Parent = nil end
function Inst:GetAttribute(n) return self.Attributes[n] end
function Inst:SetAttribute(n, v) self.Attributes[n] = v end

typeof = function(v) return if getmetatable(v) == Inst then "Instance" else type(v) end

local function billboard(variantA, withFill)
	local bb = new("BillboardGui", "BB_TreadmillGoal", { Enabled = false })
	bb:Add(new("TextLabel", "Title", { Text = "x" }))
	if variantA then
		bb:Add(new("Frame", "BandNext", { Visible = true }))
		bb:Add(new("Frame", "BandOpen", { Visible = false }))
	end
	local panel = bb:Add(new("Frame", "Panel"))
	panel:Add(new("TextLabel", "Goal", { Text = "x" }))
	panel:Add(new("TextLabel", "Hint", { Text = "x", Visible = false }))
	local progress = panel:Add(new("Frame", "Progress", { Visible = true }))
	if withFill then progress:Add(new("Frame", "Fill", { Size = UDim2.new(0.2, 0, 1, 0) })) end
	bb:Add(new("Script", "Evil"))
	return bb
end

-- Monde : sources réelles, UpgradeController remplacé par un faux Board. `opts` : variantA, noModel, edit, unix, now.
local function world(gameId, opts)
	opts = opts or {}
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
	local shared = node("shared")
	local assetsUI = new("Folder", "UI")
	local assets = new("Folder", "Assets")
	assets:Add(assetsUI)
	if not opts.noModel then assetsUI:Add(billboard(opts.variantA, not opts.noFill)) end
	local playerGui = new("PlayerGui", "PlayerGui")
	local player = new("Player", "Local", { UserId = 1 })
	player:Add(playerGui)
	local workspaceObj = new("Workspace", "Workspace")
	workspaceObj.GetServerTimeNow = function() return opts.now or 1000 end
	if opts.unix then workspaceObj.Attributes.NextZoneUnix = opts.unix end
	local board = new("Part", "Board", { Size = { X = 4, Y = 2, Z = 1 }, CFrame = { RightVector = { Y = 0 }, UpVector = { Y = 1 }, LookVector = { Y = 0 } } })
	local state = { board = if opts.noBoard then nil else board }
	local rs = {
		WaitForChild = function(_, name) assert(name == "Shared", name) return shared end,
		FindFirstChild = function(_, name) return if name == "Assets" then assets elseif name == "Shared" then shared else nil end,
	}
	local services = { ReplicatedStorage = rs, Players = { LocalPlayer = player }, Workspace = workspaceObj }
	function fakeGame:GetService(name)
		return services[name] or setmetatable({}, { __index = function() return function() return false end end })
	end
	local warns = {}
	local cache = {}
	local function req(n)
		local path = n.__path
		if cache[path] ~= nil then return cache[path] end
		local src = assert(SOURCES[path .. ".luau"], "source absente : " .. path)
		-- L-905 (banc bandeaux) : ce banc teste le billboard au-dessus du panneau, donc NextZoneTreadmillOnly coupé (= comme
		-- avant) ; opts.keepNextZone garde la valeur du dépôt.
		if path == "shared/Config/Features" and not opts.keepNextZone then
			src = (string.gsub(src, "NextZoneTreadmillOnlyDev = true", "NextZoneTreadmillOnlyDev = false"))
			-- 22/12 (hud2212) : NextZoneTreadmillOnly est à true depuis l alignement DEV = PROD du 17/12 : coupé aussi (le banc
			-- était rouge depuis). Copie d avant : tests.luau.avant-hud2212.
			src = (string.gsub(src, "\tNextZoneTreadmillOnly = true", "\tNextZoneTreadmillOnly = false"))
		end
		if path == "client/Controllers/UpgradeController" then
			src = "return { GetTreadmillBoard = function() return STATE.board end }"
		elseif opts.edit then
			src = opts.edit(path, src)
		end
		local fn = assert(loadstring(src, "=" .. path))
		local env = setmetatable({ script = n, game = fakeGame, STATE = state, warn = function(m) table.insert(warns, m) end, task = { spawn = function() end, wait = function() end } }, { __index = getfenv(0) })
		env.require = req
		setfenv(fn, env)
		cache[path] = fn()
		return cache[path]
	end
	local controller = req(node("client/Controllers/TreadmillGoalController"))
	return controller, { player = player, playerGui = playerGui, workspace = workspaceObj, warns = warns, state = state, zones = req(node("shared/Config/Zones")), balance = req(node("shared/Config/Balance")), format = req(node("shared/Format")) }
end

local function features(subs)
	return function(path, src)
		if path == "shared/Config/Features" then
			for _, p in subs do
				local out, n = string.gsub(src, p[1], p[2])
				assert(n == 1, p[1] .. " introuvable (" .. n .. ")")
				src = out
			end
		end
		return src
	end
end

local function shownGui(w) return w.playerGui:FindFirstChild("BB_TreadmillGoal") end
local function text(gui, name) return gui:FindFirstChild(name, true).Text end

local _, W0 = world(0)
local DEV = W0.balance.Profiles.DevGameId
check(type(DEV) == "number" and DEV ~= 0, "GameId du jeu DEV lu dans Config/Balance")
local ZONES = W0.zones
check(#ZONES >= 2, "Config/Zones : au moins 2 zones")

-- 1. Zone suivante et ratio (Goal pure, valeurs fixées à la main).
do
	local C = world(DEV)
	local speeds = { 0, 100, 1000 }
	local cases = {
		{ 0, false, 100, 0, "0 : zone 2, barre vide" },
		{ 50, false, 100, 0.5, "50 : zone 2, moitié" },
		{ 99, false, 100, 0.99, "juste sous le palier : zone 2" },
		{ 100, false, 1000, 0.1, "au palier : zone 3 (le palier est atteint)" },
		{ 101, false, 1000, 0.101, "juste au-dessus : zone 3" },
		{ 999, false, 1000, 0.999, "juste sous la dernière : zone 3" },
		{ 1000, true, nil, 1, "à la dernière : tout ouvert" },
		{ 5000, true, nil, 1, "au-delà de la dernière : tout ouvert" },
	}
	for _, c in cases do
		local g = C.Goal(speeds, c[1])
		check(g.open == c[2] and g.speed == c[3] and math.abs(g.ratio - c[4]) < 1e-9, `Goal {c[5]} (reçu open={tostring(g.open)} speed={tostring(g.speed)} ratio={g.ratio})`)
	end
end

-- 2. Billboard posé : zone suivante réelle de Config/Zones, interrupteurs du dépôt (DEV).
do
	local C, W = world(DEV, { variantA = true })
	W.player.Attributes.ShownSpeed = 0
	C.Refresh()
	local gui = shownGui(W)
	check(gui ~= nil and gui.Enabled == true, "DEV : billboard copié sous PlayerGui et allumé")
	check(gui ~= nil and gui.Adornee == W.state.board, "posé sur le Board du tapis")
	check(gui ~= nil and gui:FindFirstChild("Evil") == nil, "script retiré de la copie")
	local second = W.zones[2].SpeedRequired
	check(text(gui, "Title") == "NEXT ZONE", "Title « NEXT ZONE »")
	check(text(gui, "Goal") == W.format.short(second) .. " SPEED", `Panel.Goal = vitesse de la zone 2 + « SPEED » (reçu {text(gui, "Goal")})`)
	check(gui:FindFirstChild("Fill", true).Size.X.Scale == 0, "ShownSpeed 0 : Fill à 0")
	check(gui:FindFirstChild("BandNext", true).Visible == true and gui:FindFirstChild("BandOpen", true).Visible == false, "variante A : BandNext visible, BandOpen caché")
	check(gui:FindFirstChild("Hint", true).Visible == false and gui:FindFirstChild("Progress", true).Visible == true, "Hint caché, barre visible")
	-- au palier de la zone 2 : on vise la zone 3
	W.player.Attributes.ShownSpeed = second
	C.Refresh()
	check(text(gui, "Goal") == W.format.short(W.zones[3].SpeedRequired) .. " SPEED", "ShownSpeed = zone 2 : objectif zone 3")
	-- tri26 (13/12) : « juste sous » = 0,5 % sous la zone 2, plus « 1 de moins ». Depuis Zone2Easy (1da232ac puis 9a1d184d,
	-- Cantin 14/12, DEV), la zone 2 demande 30 de Speed : 29/30 = 0,967 sortait de la bande. Copie d'avant : tests.luau.avant-tri26
	W.player.Attributes.ShownSpeed = second * 0.995
	C.Refresh()
	check(text(gui, "Goal") == W.format.short(second) .. " SPEED", "juste sous la zone 2 : objectif zone 2")
	local fill = gui:FindFirstChild("Fill", true).Size.X.Scale
	check(fill > 0.99 and fill < 1, `juste sous la zone 2 : Fill presque plein (reçu {fill})`)
	-- tout ouvert, sans date : « SOON »
	W.player.Attributes.ShownSpeed = W.zones[#W.zones].SpeedRequired * 2
	C.Refresh()
	check(text(gui, "Title") == "ALL ZONES OPEN" and text(gui, "Goal") == "NEW ZONE", "tout ouvert : « ALL ZONES OPEN » / « NEW ZONE »")
	check(text(gui, "Hint") == "SOON" and gui:FindFirstChild("Hint", true).Visible == true, "tout ouvert sans date : Hint « SOON » visible")
	check(gui:FindFirstChild("Progress", true).Visible == false, "tout ouvert : barre cachée")
	check(gui:FindFirstChild("BandNext", true).Visible == false and gui:FindFirstChild("BandOpen", true).Visible == true, "variante A tout ouvert : BandOpen visible")
end

-- 3. Tout ouvert avec une date : compte à rebours (Hint), mis à jour avec l'heure.
do
	local C, W = world(DEV, { unix = 1000 + 2 * 86400 + 4 * 3600, now = 1000 })
	W.player.Attributes.ShownSpeed = W.zones[#W.zones].SpeedRequired * 2
	C.Refresh()
	local gui = shownGui(W)
	check(text(gui, "Hint") == "2d 04h 00m", `compte à rebours « 2d 04h 00m » (reçu {text(gui, "Hint")})`)
	W.workspace.GetServerTimeNow = function() return 1000 + 3600 end
	C.Refresh()
	check(text(gui, "Hint") == "2d 03h 00m", "une heure plus tard : « 2d 03h 00m »")
	W.workspace.Attributes.NextZoneUnix = 500 -- date passée
	C.Refresh()
	check(text(gui, "Hint") == "SOON", "date passée : « SOON »")
end

-- 4. Variante B (sans BandNext/BandOpen) et modèle sans Fill : aucune erreur.
do
	local C, W = world(DEV, { variantA = false })
	W.player.Attributes.ShownSpeed = 1
	local ok, err = pcall(C.Refresh)
	check(ok, `variante B : aucune erreur ({tostring(err)})`)
	check(shownGui(W) ~= nil and shownGui(W).Enabled == true, "variante B : billboard allumé")
	local C2, W2 = world(DEV, { noFill = true })
	local ok2, err2 = pcall(C2.Refresh)
	check(ok2, `sans Fill : aucune erreur ({tostring(err2)})`)
end

-- 5. Modèle absent : rien, un seul warn, aucune erreur.
do
	local C, W = world(DEV, { noModel = true })
	for _ = 1, 3 do
		local ok, err = pcall(C.Refresh)
		check(ok, `modèle absent : aucune erreur ({tostring(err)})`)
	end
	check(shownGui(W) == nil, "modèle absent : rien sous PlayerGui")
	check(#W.warns == 1, `modèle absent : un seul warn (reçu {#W.warns})`)
end

-- 6. Pas de panneau du tapis (Board absent) : rien. Billboard allumé qui perd son Board : éteint.
do
	local C, W = world(DEV, { noBoard = true })
	check(pcall(C.Refresh), "sans Board : aucune erreur")
	check(shownGui(W) == nil, "sans Board : rien posé")
	local C2, W2 = world(DEV)
	C2.Refresh()
	check(shownGui(W2).Enabled == true, "avec Board : allumé")
	W2.state.board = nil
	C2.Refresh()
	check(shownGui(W2).Enabled == false, "Board perdu : éteint")
end

-- 7. Interrupteurs : coupés = rien ; PROD (GameId inconnu) avec TreadmillGoalBoard seul.
do
	local C, W = world(DEV, { edit = features({ { "TreadmillGoalBoardDev = true", "TreadmillGoalBoardDev = false" }, { "\tTreadmillGoalBoard = true", "\tTreadmillGoalBoard = false" } }) })
	C.Refresh()
	check(shownGui(W) == nil, "DEV, les deux interrupteurs coupés : rien")
	local C2, W2 = world(DEV, { edit = features({ { "TreadmillGoalBoardDev = true", "TreadmillGoalBoardDev = false" } }) })
	C2.Refresh()
	check(shownGui(W2) ~= nil, "DEV, TreadmillGoalBoardDev coupé mais TreadmillGoalBoard allumé : posé")
	local C3, W3 = world(0, { edit = features({ { "\tTreadmillGoalBoard = true", "\tTreadmillGoalBoard = false" } }) })
	C3.Refresh()
	check(shownGui(W3) == nil, "jeu non DEV, TreadmillGoalBoard coupé : rien (la variante Dev ne compte pas)")
	local C4, W4 = world(0)
	C4.Refresh()
	check(shownGui(W4) ~= nil, "jeu non DEV, TreadmillGoalBoard allumé : posé")
end

-- L-905 (banc bandeaux) : NextZoneTreadmillOnlyDev du dépôt (allumé), jeu DEV : plus de billboard au-dessus du panneau ;
-- hors du tapis, rien à l'écran (UI_HUD absent ici : rien non plus sur le tapis, sans erreur).
do
	local C, W = world(DEV, { keepNextZone = true })
	W.player.Attributes.ShownSpeed = 0
	C.Refresh()
	check(shownGui(W) == nil, "DEV, NextZoneTreadmillOnly : pas de billboard sur le panneau hors du tapis")
	W.player.Attributes.TrainingMachine = "Treadmill"
	C.Refresh()
	check(shownGui(W) == nil, "DEV, NextZoneTreadmillOnly : pas de billboard sur le panneau sur le tapis non plus")
end

print(`banc treadmillgoal : {checks} vérification(s), {fails} échec(s)`)
