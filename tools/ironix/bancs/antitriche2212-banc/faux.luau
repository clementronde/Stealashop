--!nocheck
-- Faux Roblox réduit : horloge simulée, vecteurs, CFrame sans rotation, un joueur dont le client et le serveur ont chacun
-- leur position, réseau avec retard et trous. Le code testé est chargé depuis SOURCES (aucune copie retouchée hors mutant).

local clock = 100 -- os.clock simulé
local checks, fails = 0, 0
function check(ok, label)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC " .. label)
	elseif VERBOSE then
		print("ok " .. label)
	end
end
function resume()
	print(`résumé : {checks} vérification(s), {fails} échec(s)`)
end

-- Vecteurs, CFrame (translation seule) -------------------------------------------------------------
local V = {}
V.__index = function(v, k)
	if k == "Magnitude" then
		return math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z)
	end
	return nil
end
function vec(x, y, z)
	return setmetatable({ X = x, Y = y, Z = z }, V)
end
V.__add = function(a, b) return vec(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
V.__sub = function(a, b) return vec(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
V.__mul = function(a, k) return vec(a.X * k, a.Y * k, a.Z * k) end
local Vector3 = { new = vec, zero = vec(0, 0, 0) }
local C = {}
C.__index = function(c, k)
	if k == "Rotation" then
		return setmetatable({ Position = vec(0, 0, 0) }, C)
	elseif k == "ToObjectSpace" then
		return function(a, b) return setmetatable({ Position = b.Position - a.Position }, C) end
	end
	return nil
end
C.__mul = function(a, b) return setmetatable({ Position = a.Position + b.Position }, C) end
local CFrame = { new = function(p) return setmetatable({ Position = p }, C) end }

-- Signaux, tâches -----------------------------------------------------------------------------------
local function signal()
	local s = { list = {} }
	function s:Connect(fn)
		table.insert(s.list, fn)
		return { Disconnect = function()
			local i = table.find(s.list, fn)
			if i then table.remove(s.list, i) end
		end }
	end
	function s:Fire(...)
		for _, fn in table.clone(s.list) do fn(...) end
	end
	return s
end
local deferred = {}
local function flush()
	while #deferred > 0 do
		local list = deferred
		deferred = {}
		for _, fn in list do fn() end
	end
end
local task = {
	defer = function(fn, ...)
		local args = table.pack(...)
		table.insert(deferred, function() fn(table.unpack(args, 1, args.n)) end)
	end,
	spawn = function(fn, ...) coroutine.wrap(fn)(...) end,
}

-- Instances -----------------------------------------------------------------------------------------
LOG = {}
local Heartbeat, PlayerAdded, PlayerRemoving = signal(), signal(), signal()
local playerList = {}
local Players = { PlayerAdded = PlayerAdded, PlayerRemoving = PlayerRemoving, GetPlayers = function() return playerList end }
GROUND = function(_position) return 0 end -- hauteur du sol
local Workspace = {
	GetAttribute = function() return nil end,
	GetAttributeChangedSignal = function() return signal() end,
	FindFirstChild = function() return nil end,
	Raycast = function(_, origin, ray)
		local y = GROUND(origin)
		return if y ~= nil and origin.Y >= y and origin.Y + ray.Y <= y then { Position = vec(origin.X, y, origin.Z) } else nil
	end,
}
local anomalies = {} -- CarryService.ReportAnomaly
CARRYING = {}
local fakeCarry = {
	IsCarrying = function(p) return CARRYING[p] == true end,
	ReportAnomaly = function(p, detail)
		table.insert(anomalies, detail)
		CARRYING[p] = nil
	end,
}

local loaded = {}
local shared = { Name = "Shared" }
local env
local function load(key)
	if loaded[key] == nil then
		local source = SOURCES[key]
		assert(source, "module absent : " .. key)
		local fn, err = loadstring(source, key)
		assert(fn, err)
		local dir = string.match(key, "^(.*)/[^/]+$")
		local parent
		parent = setmetatable({ Parent = shared }, { __index = function(_, name)
			if name == "FindFirstChild" or name == "WaitForChild" then
				return function(_, child) return if SOURCES[`{dir}/{child}.luau`] then parent[child] else nil end
			end
			return { key = `{dir}/{name}.luau`, Parent = parent, IsA = function() return true end }
		end })
		if dir == "server/Services" then
			loaded["server/Services/CarryService.luau"] = fakeCarry
		end
		local moduleEnv = setmetatable({ script = { Parent = parent, Name = key } }, { __index = env })
		setfenv(fn, moduleEnv)
		loaded[key] = fn()
	end
	return loaded[key]
end
shared.Config = setmetatable({}, { __index = function(_, name)
	return { key = `shared/Config/{name}.luau` }
end })
shared.FindFirstChild = function() return nil end
local services = {
	Players = Players,
	ReplicatedStorage = { Shared = shared },
	RunService = { IsStudio = function() return false end, IsServer = function() return true end, IsClient = function() return false end, Heartbeat = Heartbeat },
	Workspace = Workspace,
}
env = setmetatable({
	game = { GameId = 0, PlaceId = 0, GetService = function(_, name) return services[name] or {} end },
	Vector3 = Vector3,
	CFrame = CFrame,
	Color3 = { fromRGB = function(...) return { ... } end, new = function(...) return { ... } end, fromHex = function(h) return h end },
	Enum = setmetatable({}, { __index = function(_, a) return setmetatable({}, { __index = function(_, b) return `{a}.{b}` end }) end }),
	RaycastParams = { new = function() return {} end },
	task = task,
	os = { clock = function() return clock end, time = os.time },
	typeof = function(v)
		local mt = if type(v) == "table" then getmetatable(v) else nil
		if mt == V then return "Vector3" elseif type(v) == "table" and v.isInstance then return "Instance" end
		return type(v)
	end,
	require = function(m) return load(m.key) end,
	warn = function(text) table.insert(LOG, text) end,
	print = function() end,
	debug = { traceback = function(t) return t end },
}, { __index = getfenv() })

function setSwitch(name, value)
	local key = "shared/Config/Features.luau"
	local text, n = string.gsub(SOURCES[key], `\n\t{name} = %a+,`, `\n\t{name} = {value},`)
	assert(n == 1, name .. " introuvable")
	SOURCES[key] = text
end
function patch(key, from, to)
	local at, last = string.find(SOURCES[key], from, 1, true)
	assert(at and not string.find(SOURCES[key], from, last + 1, true), "mutant : texte introuvable ou double : " .. from)
	SOURCES[key] = string.sub(SOURCES[key], 1, at - 1) .. to .. string.sub(SOURCES[key], last + 1)
end
loadModule = load

-- La vraie fonction verifyCarry d'UnboxService, avec le vrai AntiCheatService.
function realVerifyCarry(service, carryStarts)
	local body = string.match(SOURCES["server/Services/UnboxService.luau"], "\nlocal function verifyCarry(.-\nend)\n")
	assert(body, "verifyCarry introuvable")
	local fn = assert(loadstring("local AntiCheatService, carryStarts = ...\nlocal function verifyCarry" .. body .. "\nreturn verifyCarry"))
	return fn(service, carryStarts)
end

-- Joueur : client et serveur ------------------------------------------------------------------------
-- p.client : position vraie, simulée à 60 images/s ; p.root : ce que voit le serveur. net = { lag, holeAt, holeFor }.
local serverDt = 1 / 60
local nextId = 0
function newPlayer(at, walk, net, fps)
	serverDt = 1 / (fps or 60)
	nextId += 1
	local p = { isInstance = true, Name = `J{nextId}`, UserId = nextId, Parent = Players, attributes = {}, inbox = {}, orders = {}, net = net or { lag = 0.05 } }
	p.IsA = function(_, c) return c == "Player" end
	p.GetNetworkPing = function() return p.net.lag end
	p.SetAttribute = function(_, k, v) p.attributes[k] = v end
	p.CharacterAdded, p.CharacterRemoving = signal(), signal()
	p.t0 = clock
	table.insert(playerList, p)
	spawnCharacter(p, at, walk)
	PlayerAdded:Fire(p)
	return p
end
function spawnCharacter(p, at, walk)
	if p.Character then
		p.CharacterRemoving:Fire(p.Character)
		p.Character.Parent = nil
		p.root.Parent = nil
	end
	local changed = signal()
	local character = { Parent = Workspace }
	local state = { position = at }
	local root
	root = setmetatable({ Parent = character, Size = vec(2, 2, 1), AssemblyLinearVelocity = vec(0, 0, 0) }, {
		__index = function(_, k)
			if k == "Position" then return state.position elseif k == "CFrame" then return CFrame.new(state.position) end
			return nil
		end,
		__newindex = function(r, k, v)
			if k == "CFrame" then
				state.position = v.Position
				if p.root == r then p.onServerSet(v.Position) end
			else
				rawset(r, k, v)
			end
		end,
	})
	root.IsA = function() return true end
	local hs = { WalkSpeed = walk }
	local humanoid = setmetatable({ Health = 100, HipHeight = 2, Died = signal(), IsA = function() return true end,
		GetPropertyChangedSignal = function() return changed end }, {
		__index = hs,
		__newindex = function(h, k, v)
			if k == "WalkSpeed" then
				hs.WalkSpeed = v
				changed:Fire()
				table.insert(p.orders, { at = clock + p.net.lag, walk = v })
			else rawset(h, k, v) end
		end,
	})
	character.FindFirstChild = function(_, n) return if n == "HumanoidRootPart" then root else nil end
	character.WaitForChild = function(_, n) return if n == "HumanoidRootPart" then root else humanoid end
	character.FindFirstChildOfClass = function() return humanoid end
	character.IsDescendantOf = function() return character.Parent ~= nil end
	character.GetPivot = function() return CFrame.new(state.position) end
	character.PivotTo = function(_, cf) root.CFrame = cf end
	p.state, p.root, p.humanoid, p.Character = state, root, humanoid, character
	p.client, p.walk = at, walk
	p.inbox, p.orders = {}, {}
	p.serverOwned = false
	-- Déplacement posé par le serveur : vu tout de suite par lui, reçu par le client après le retard (et après un trou).
	p.onServerSet = function(position)
		table.insert(p.orders, { at = clock + p.net.lag, position = position })
	end
	p.CharacterAdded:Fire(character)
end
local function hole(p)
	local h = p.net
	-- batch() : positions livrées par paquets ; donne le temps (s) jusqu'au paquet suivant.
	if h.batch then return clock < (p.nextBatch or 0) end
	return h.holeFor ~= nil and clock - p.t0 >= h.holeAt and clock - p.t0 < h.holeAt + h.holeFor
end

-- Avance de `seconds` ; `drive(p, dt)` (facultatif) déplace p.client à chaque image du client (1/60 s).
local acc = 0
function run(p, seconds, drive)
	local stop = clock + seconds
	while clock < stop - 1e-9 do
		local dt = 1 / 60
		clock += dt
		if not hole(p) then
			while p.orders[1] and p.orders[1].at <= clock do
				local order = table.remove(p.orders, 1)
				if order.walk then p.walk = order.walk elseif not p.serverOwned then p.client = order.position end
			end
		end
		local before = p.client
		if drive then drive(p, dt) end
		if not p.serverOwned then
			table.insert(p.inbox, { at = clock + p.net.lag, position = p.raw or p.client, velocity = (p.client - before) * (1 / dt) })
			if not hole(p) then
				local newest
				while p.inbox[1] and p.inbox[1].at <= clock do newest = table.remove(p.inbox, 1) end
				if newest then
					p.state.position = newest.position
					p.root.AssemblyLinearVelocity = newest.velocity
				end
				if p.net.batch then p.nextBatch = clock + p.net.batch() end
			end
		end
		acc += dt
		if clock < (p.frozenUntil or 0) then
			-- serveur figé : ni contrôle ni image, le temps passe
		elseif acc >= serverDt - 1e-9 then
			Heartbeat:Fire(acc)
			acc = 0
		end
		flush()
	end
end
function leave(p)
	PlayerRemoving:Fire(p)
	p.Parent = nil
	table.remove(playerList, table.find(playerList, p))
end
function now() return clock end
function settleTasks() flush() end
-- Le serveur déplace le joueur (Allow puis pose), comme les services du jeu.
function serverMove(service, p, seconds, reason, to)
	service.Allow(p, seconds, reason)
	if to then p.root.CFrame = CFrame.new(to) end
	flush()
end
-- Image de simulation par le serveur (ragdoll) : le corps appartient au serveur, qui voit sa vraie place.
function own(p, server)
	p.serverOwned = server
	p.inbox = {}
	if not server then p.client = p.state.position end
end
function anomalyCount() return #anomalies end
