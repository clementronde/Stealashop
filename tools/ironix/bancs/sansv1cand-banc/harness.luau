--!nocheck
-- Banc sansv1cand : faux Roblox minimal (repris du harnais du banc v1cand, lui-même tiré du banc a442) pour
-- Shared/LiveFeatures et les modules de Config qu il lit (ProductIds, Monetization, Economy, Disguise, Potions, SkillTree).
-- Un « monde » = un serveur et, au besoin, un client ; `game` est un vrai userdata (newproxy) : la porte de
-- Config/Features s ouvre comme en jeu. SOURCES[chemin] est rempli par run.sh (tout shared/).

CHECKS, FAILS = 0, 0
function check(cond, label)
	CHECKS += 1
	if cond then
		if VERBOSE then
			print("  ok   " .. label)
		end
	else
		FAILS += 1
		print("  ÉCHEC " .. label)
	end
end
function section(title)
	print("== " .. title)
end

---------------------------------------------------------------- types Roblox lus par les modules de Config
local function bag(...)
	return { ... }
end
local ctor = { __index = function()
	return bag
end }
Color3 = setmetatable({}, ctor)
Vector3 = setmetatable({ zero = {}, one = {} }, ctor)
Vector2 = setmetatable({ zero = {}, one = {} }, ctor)
UDim2 = setmetatable({}, ctor)
UDim = setmetatable({}, ctor)
CFrame = setmetatable({ identity = {} }, ctor)
ColorSequence = setmetatable({}, ctor)
ColorSequenceKeypoint = setmetatable({}, ctor)
NumberSequence = setmetatable({}, ctor)
NumberSequenceKeypoint = setmetatable({}, ctor)
NumberRange = setmetatable({}, ctor)
TweenInfo = setmetatable({}, ctor)
BrickColor = setmetatable({}, ctor)
Rect = setmetatable({}, ctor)
Font = setmetatable({}, ctor)
PhysicalProperties = setmetatable({}, ctor)
Enum = setmetatable({}, { __index = function(_, k)
	return setmetatable({}, { __index = function(_, k2)
		return k .. "." .. k2
	end })
end })

---------------------------------------------------------------- signaux et instances
function signal()
	local s = { handlers = {} }
	function s:Connect(fn)
		table.insert(self.handlers, fn)
		local handlers = self.handlers
		return {
			Disconnect = function()
				local i = table.find(handlers, fn)
				if i then
					table.remove(handlers, i)
				end
			end,
		}
	end
	function s:Fire(...)
		for _, h in table.clone(self.handlers) do
			h(...)
		end
	end
	return s
end

local GUI_OBJECTS = { Frame = true, TextLabel = true, TextButton = true, ImageLabel = true, ImageButton = true, ScrollingFrame = true }
local Inst = {}
local InstMethods = {}
Inst.__index = function(self, key)
	if key == "Parent" then
		return rawget(self, "_parent")
	end
	local m = InstMethods[key]
	if m ~= nil then
		return m
	end
	local children = rawget(self, "_children")
	return children and children[key] or nil
end
Inst.__newindex = function(self, key, value)
	if key == "Parent" then
		local old = rawget(self, "_parent")
		if old then
			old._children[rawget(self, "Name")] = nil
		end
		rawset(self, "_parent", value)
		if value then
			value._children[rawget(self, "Name")] = self
			local added = rawget(value, "ChildAdded")
			if added then
				added:Fire(self)
			end
		end
	else
		rawset(self, key, value)
		local changed = rawget(self, "_changed")
		if changed and changed[key] then
			changed[key]:Fire()
		end
	end
end
function InstMethods:FindFirstChild(name)
	return self._children[name]
end
function InstMethods:WaitForChild(name)
	return self._children[name]
end
function InstMethods:IsA(className)
	local mine = rawget(self, "ClassName")
	return mine == className or (className == "GuiObject" and GUI_OBJECTS[mine] == true) or className == "Instance"
end
function InstMethods:GetChildren()
	local out = {}
	for _, c in self._children do
		table.insert(out, c)
	end
	table.sort(out, function(a, b)
		return a.Name < b.Name
	end)
	return out
end
function InstMethods:GetDescendants()
	local out = {}
	local function walk(node)
		for _, c in node:GetChildren() do
			table.insert(out, c)
			walk(c)
		end
	end
	walk(self)
	return out
end
function InstMethods:FindFirstChildWhichIsA(className, recursive)
	for _, c in (if recursive then self:GetDescendants() else self:GetChildren()) do
		if c:IsA(className) then
			return c
		end
	end
	return nil
end
function InstMethods:GetPropertyChangedSignal(name)
	local changed = rawget(self, "_changed")
	if changed == nil then
		changed = {}
		rawset(self, "_changed", changed)
	end
	changed[name] = changed[name] or signal()
	return changed[name]
end
function InstMethods:SetAttribute(name, value)
	if self._attrs[name] == value then
		return
	end
	self._attrs[name] = value
	local mirror = rawget(self, "_mirror") -- réplication serveur → client (jamais l'inverse)
	if mirror then
		mirror:SetAttribute(name, value)
	else
		local held = rawget(self, "_held") -- réplication retenue (client qui n'a pas encore reçu l'état)
		if held then
			table.insert(held, { name = name, value = value })
		end
	end
	self.AttributeChanged:Fire(name)
end
function InstMethods:GetAttribute(name)
	return self._attrs[name]
end
function InstMethods:GetAttributes()
	return table.clone(self._attrs)
end
function newInst(className, name, parent)
	local inst = setmetatable({ ClassName = className, Name = name, _children = {}, _attrs = {} }, Inst)
	rawset(inst, "AttributeChanged", signal())
	rawset(inst, "ChildAdded", signal())
	if parent then
		inst.Parent = parent
	end
	return inst
end

---------------------------------------------------------------- faux ConfigService
-- mode : "ok", "error" (GetConfigAsync lève), "hang" (attend answer()).
function fakeConfigService(mode, values)
	local svc = { mode = mode, values = values or {}, snapshots = {}, calls = 0, pending = nil }
	function svc:snapshot()
		local service = self
		local snap = { _values = table.clone(self.values), UpdateAvailable = signal(), refreshes = 0 }
		function snap:GetValue(key)
			return self._values[key]
		end
		function snap:Refresh()
			self.refreshes += 1
			self._values = table.clone(service.values)
		end
		table.insert(self.snapshots, snap)
		return snap
	end
	function svc:GetConfigAsync()
		self.calls += 1
		if self.mode == "error" then
			error("HTTP 503 (Service Unavailable)")
		elseif self.mode == "hang" then
			self.pending = coroutine.running()
			local outcome = coroutine.yield()
			if outcome == "error" then
				error("HTTP 504 (late)")
			end
			return self:snapshot()
		end
		return self:snapshot()
	end
	-- Publie de nouvelles valeurs : chaque instantané reçoit UpdateAvailable (comme le Creator Hub).
	function svc:publish(newValues)
		self.values = newValues
		for _, s in table.clone(self.snapshots) do
			s.UpdateAvailable:Fire()
		end
	end
	function svc:answer(outcome)
		local co = self.pending
		self.pending = nil
		assert(co, "aucune lecture en attente")
		local ok, err = coroutine.resume(co, outcome)
		assert(ok, err)
	end
	return svc
end

---------------------------------------------------------------- mondes
DEV_GAME_ID = 10774974820
TEST_GAME_ID = 10778712931
LAB_GAME_ID = 10779757060
PROD_GAME_ID = 10774998269

-- opts : gameId, studio (false), running (true), userdata (true), configService (faux service ou nil),
--        client (true : crée aussi un
--        client), holdClient (true : la réplication des attributs vers le client attend world.replicate()),
--        patch = { [chemin] = { { de, vers }, … } }, sources = { [chemin] = texte } (remplace une source)
local WORLD_ID = 0
function newWorld(opts)
	WORLD_ID += 1
	local world = { id = WORLD_ID, now = 0, timers = {}, log = {}, opts = opts, sides = {}, managed = {}, players = {} }
	local sources = {}
	for path, text in SOURCES do
		sources[path] = text
	end
	for path, text in opts.sources or {} do
		sources[path] = text
	end
	for path, list in opts.patch or {} do
		for _, pair in list do
			local text = assert(sources[path], "patch : source absente " .. path)
			local s, e = string.find(text, pair[1], 1, true)
			assert(s, "patch introuvable dans " .. path .. " : " .. pair[1])
			sources[path] = string.sub(text, 1, s - 1) .. pair[2] .. string.sub(text, e + 1)
		end
	end
	world.sources = sources

	local function logLine(side, kind, text)
		table.insert(world.log, { side = side, kind = kind, text = text, at = world.now })
		if VERBOSE then
			print(`    [{world.id} {side} {kind}] {text}`)
		end
	end

	-- Coroutines du faux task : task.wait y rend la main (reprise par world.advance) ; hors d'elles (fil du banc),
	-- task.wait avance l'horloge tout de suite (attente bornée du démarrage de LiveFeatures).
	local function resume(side, co, ...)
		local ok, a = coroutine.resume(co, ...)
		if not ok then
			logLine(side, "ERROR", tostring(a)) -- une erreur dans une tâche : la ligne rouge de la sortie
			return
		end
		if coroutine.status(co) == "suspended" and type(a) == "table" and a.__wait ~= nil then
			table.insert(world.timers, { at = world.now + a.__wait, co = co, side = side })
		end
	end
	function world.advance(dt)
		local target = world.now + dt
		while true do
			table.sort(world.timers, function(a, b)
				return a.at < b.at
			end)
			local first = world.timers[1]
			if first == nil or first.at > target then
				break
			end
			table.remove(world.timers, 1)
			world.now = first.at
			if first.co then
				resume(first.side, first.co)
			else
				first.fn()
			end
		end
		world.now = target
	end
	local function taskFor(side)
		local lib = {}
		function lib.spawn(fn, ...)
			local co = coroutine.create(fn)
			world.managed[co] = true
			resume(side, co, ...)
			return co
		end
		lib.defer = lib.spawn
		function lib.delay(dt, fn)
			table.insert(world.timers, { at = world.now + dt, fn = fn })
		end
		function lib.wait(dt)
			local co = coroutine.running()
			if co ~= nil and world.managed[co] then
				coroutine.yield({ __wait = dt or 0 })
				return dt
			end
			world.advance(dt or 0)
			return dt
		end
		return lib
	end

	local function makeSide(side)
		local S = { side = side, cache = {}, task = taskFor(side) }
		local root = newInst("DataModel", "Game")
		local RS = newInst("ReplicatedStorage", "ReplicatedStorage", root)
		local Shared = newInst("Folder", "Shared", RS)
		S.Shared = Shared
		-- Tout shared/ : un ModuleScript par source, dans ses dossiers.
		local paths = {}
		for path in sources do
			table.insert(paths, path)
		end
		table.sort(paths)
		for _, path in paths do
			local rest = string.match(path, "^shared/(.+)%.luau$")
			if rest then
				local parent = Shared
				local parts = string.split(rest, "/")
				for i = 1, #parts - 1 do
					parent = parent:FindFirstChild(parts[i]) or newInst("Folder", parts[i], parent)
				end
				local m = newInst("ModuleScript", parts[#parts], parent)
				rawset(m, "_src", path)
			end
		end
		S.Features = Shared.Config.Features
		S.LiveModule = Shared.LiveFeatures
		local Players = newInst("Players", "Players", root)
		rawset(Players, "PlayerAdded", signal())
		rawset(Players, "PlayerRemoving", signal())
		function Players:GetPlayers()
			local out = {}
			for _, p in world.players do
				table.insert(out, p)
			end
			return out
		end
		S.Players = Players
		local SSS = newInst("ServerScriptService", "ServerScriptService", root)
		local RunService = {
			IsRunning = function()
				return opts.running ~= false
			end,
			IsServer = function()
				return side == "server"
			end,
			IsClient = function()
				return side == "client"
			end,
			IsStudio = function()
				return opts.studio == true
			end,
		}
		local services = { RunService = RunService, ReplicatedStorage = RS, Players = Players }
		if side == "server" then
			services.ServerScriptService = SSS
			if opts.configService then
				services.ConfigService = opts.configService
			end
		end
		S.services = services
		local function getService(_, name)
			local s = services[name]
			if s == nil then
				error(name .. " n'est pas un service valide")
			end
			return s
		end
		if opts.userdata == false then
			S.game = { GetService = getService, GameId = opts.gameId or 0 }
		else
			local g = newproxy(true)
			getmetatable(g).__index = function(_, key)
				if key == "GetService" then
					return getService
				elseif key == "GameId" then
					return opts.gameId or 0
				end
				return nil
			end
			S.game = g
		end
		return S
	end

	local server = makeSide("server")
	world.sides.server = server
	if opts.client then
		local client = makeSide("client")
		world.sides.client = client
		if opts.holdClient then
			rawset(server.Features, "_held", {})
		else
			rawset(server.Features, "_mirror", client.Features)
		end
	end
	-- Le client reçoit enfin les attributs retenus (dans l'ordre où le serveur les a posés), puis suit.
	function world.replicate()
		local held = rawget(server.Features, "_held")
		rawset(server.Features, "_held", nil)
		rawset(server.Features, "_mirror", world.sides.client.Features)
		for _, entry in held or {} do
			world.sides.client.Features:SetAttribute(entry.name, entry.value)
		end
	end

	function world.require(side, m)
		local S = world.sides[side]
		local cached = S.cache[m]
		if cached ~= nil then
			return cached
		end
		local stub = rawget(m, "_stub")
		if stub ~= nil then
			S.cache[m] = stub
			return stub
		end
		local path = rawget(m, "_src")
		local source = assert(world.sources[path], "source absente " .. tostring(path))
		local fn, err = loadstring(source, path)
		assert(fn, err)
		local function logger(kind)
			return function(...)
				local parts = {}
				for i = 1, select("#", ...) do
					table.insert(parts, tostring((select(i, ...))))
				end
				logLine(side, kind, table.concat(parts, " "))
			end
		end
		local env = setmetatable({
			game = S.game,
			script = m,
			require = function(target)
				assert(target ~= nil, "require(nil) depuis " .. tostring(path))
				return world.require(side, target)
			end,
			task = S.task,
			os = {
				clock = function()
					return world.now
				end,
				time = function()
					return math.floor(world.now)
				end,
				date = function()
					return "00:00:00"
				end,
			},
			print = logger("PRINT"),
			warn = logger("WARN"),
		}, { __index = getfenv(1) })
		setfenv(fn, env)
		local result = fn()
		S.cache[m] = result
		return result
	end

	function world.features(side)
		return world.require(side or "server", world.sides[side or "server"].Features)
	end
	function world.live(side)
		return world.require(side or "server", world.sides[side or "server"].LiveModule)
	end
	function world.shared(path, side)
		local node = world.sides[side or "server"].Shared
		for _, part in string.split(path, "/") do
			node = node:FindFirstChild(part)
			assert(node, "module absent : " .. path)
		end
		return world.require(side or "server", node)
	end
	-- Un joueur (serveur) ; admin = true : la règle d admin du banc (rawget(p, "_admin")) le dit admin.
	function world.addPlayer(name, userId, admin)
		local p = newInst("Player", name, nil)
		rawset(p, "UserId", userId)
		rawset(p, "_admin", admin == true)
		table.insert(world.players, p)
		world.sides.server.Players.PlayerAdded:Fire(p)
		return p
	end
	function world.logHas(pattern, kind, side)
		for _, line in world.log do
			if (kind == nil or line.kind == kind) and (side == nil or line.side == side) and string.find(line.text, pattern, 1, true) then
				return true
			end
		end
		return false
	end
	function world.logCount(pattern, kind, side)
		local n = 0
		for _, line in world.log do
			if (kind == nil or line.kind == kind) and (side == nil or line.side == side) and string.find(line.text, pattern, 1, true) then
				n += 1
			end
		end
		return n
	end
	return world
end

