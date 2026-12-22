-- Banc ancienprofil : le faux Roblox. Un DataStore, une messagerie et une horloge communs ; autant de serveurs de jeu que voulu,
-- chacun avec ses modules, ses joueurs, ses tâches et son arrêt (normal ou plantage). Les modules chargés sont les VRAIS fichiers
-- de src (SOURCES[version][chemin], posés par run.sh), DataService et ProfileStore compris. Rien ne touche à Roblox.
local realPrint = print

-- Horloge et ordonnanceur (temps simulé) -------------------------------------------------------------------------------------------
Monde = { NOW = 0, START = 1798000000, STEP = 1 / 20 } -- START : 23/12/2026 04:26:40 UTC
local sleeping, deferred, beats = {}, {}, {}
local owner = setmetatable({}, { __mode = "k" }) -- [tâche] = serveur (un serveur planté ne reprend plus rien)
Erreurs = {} -- erreurs non rattrapées des tâches

local function alive(co)
	local server = owner[co]
	return server == nil or not server.dead
end
local function resume(co, ...)
	if not alive(co) or coroutine.status(co) ~= "suspended" then
		return
	end
	local ok, err = coroutine.resume(co, ...)
	if not ok then
		table.insert(Erreurs, tostring(err))
		if VERBOSE then
			realPrint("      ! " .. tostring(err) .. "\n" .. debug.traceback(co))
		end
	end
end
local function newTask(server)
	local function toThread(f)
		local co = if type(f) == "thread" then f else coroutine.create(f)
		if owner[co] == nil then
			owner[co] = server
		end
		return co
	end
	return {
		spawn = function(f, ...)
			local co = toThread(f)
			resume(co, ...)
			return co
		end,
		defer = function(f, ...)
			local co = toThread(f)
			table.insert(deferred, { co = co, args = table.pack(...) })
			return co
		end,
		delay = function(t, f, ...)
			local co = toThread(f)
			table.insert(sleeping, { co = co, at = Monde.NOW + math.max(t or 0, 0), args = table.pack(...) })
			return co
		end,
		wait = function(t)
			local from = Monde.NOW
			local entry = { co = coroutine.running(), at = from + math.max(t or 0, 0), from = from }
			table.insert(sleeping, entry)
			return coroutine.yield()
		end,
		cancel = function(co)
			for i = #sleeping, 1, -1 do
				if sleeping[i].co == co then
					table.remove(sleeping, i)
				end
			end
			for i = #deferred, 1, -1 do
				if deferred[i].co == co then
					table.remove(deferred, i)
				end
			end
		end,
		synchronize = function() end,
		desynchronize = function() end,
	}
end
local T = newTask(nil)

function Pas()
	Monde.NOW += Monde.STEP
	for _, beat in table.clone(beats) do
		if not beat.server.dead and beat.on then
			beat.server.task.spawn(beat.f, Monde.STEP)
		end
	end
	local due, keep = {}, {}
	for _, s in sleeping do
		table.insert(if s.at <= Monde.NOW + 1e-9 then due else keep, s)
	end
	sleeping = keep
	for _, s in due do
		if s.args then
			resume(s.co, table.unpack(s.args, 1, s.args.n))
		else
			resume(s.co, Monde.NOW - s.from)
		end
	end
	local rounds = 0
	while #deferred > 0 and rounds < 50 do
		rounds += 1
		local list = deferred
		deferred = {}
		for _, s in list do
			resume(s.co, table.unpack(s.args, 1, s.args.n))
		end
	end
end
function Jusqua(cond, limit)
	local from = Monde.NOW
	while not cond() do
		if Monde.NOW - from > limit then
			return false
		end
		Pas()
	end
	return true
end
function Attendre(seconds)
	local at = Monde.NOW + seconds
	Jusqua(function()
		return Monde.NOW >= at - 1e-9
	end, seconds + 10)
end

-- DataStore commun --------------------------------------------------------------------------------------------------------------------
-- Comme Roblox : chaque appel rend la main ; UpdateAsync relit la valeur au moment d'écrire ; la valeur part en JSON (refusée si elle
-- n'y va pas : NaN, infini, fonction, tableau à trous, clés mélangées). Pannes : Panne(nom, clé, appel) renvoie « avant » (rien
-- d'écrit, erreur), « apres » (écrit, mais le serveur reçoit une erreur) ou nil. Lent : secondes de réponse.
Base = {} -- [nom de magasin][clé] = valeur
Ecrits = {} -- { store, key, value, at }
Refus = {} -- valeurs refusées par le magasin
Panne, Lent = nil, 0.1

function Copie(v)
	if type(v) ~= "table" then
		return v
	end
	local out = {}
	for k, x in v do
		out[k] = Copie(x)
	end
	return out
end
-- nil si `v` se range en JSON sans perte, sinon où et pourquoi.
function PasJson(v, path)
	path = path or "valeur"
	local t = type(v)
	if t == "number" then
		return if v ~= v or v == math.huge or v == -math.huge then path .. " = " .. tostring(v) else nil
	elseif t == "string" or t == "boolean" then
		return nil
	elseif t ~= "table" or getmetatable(v) ~= nil then
		return path .. " : " .. t .. " (pas une donnée)"
	end
	local n, strings, max = 0, 0, 0
	for k, x in v do
		n += 1
		if type(k) == "string" then
			strings += 1
		elseif type(k) == "number" and k % 1 == 0 and k >= 1 then
			max = math.max(max, k)
		else
			return path .. " : clé " .. tostring(k)
		end
		local bad = PasJson(x, path .. "." .. tostring(k))
		if bad then
			return bad
		end
	end
	if strings > 0 and strings < n then
		return path .. " : clés texte et numéros mélangés"
	elseif max > 0 and max ~= n then
		return path .. " : tableau à trous"
	end
	return nil
end
local function keyInfo(userIds)
	return { Version = "v", CreatedTime = 0, UpdatedTime = 0, GetUserIds = function()
		return userIds or {}
	end, GetMetadata = function()
		return {}
	end }
end
local function dataStore(server, name)
	local wait = server.task.wait
	local function gate(key, call)
		wait(Lent)
		return if Panne then Panne(name, key, call, server) else nil
	end
	local store = {}
	local function write(key, value, call, userIds)
		local bad = PasJson(value)
		if bad then
			table.insert(Refus, `{name}/{key} : {bad}`)
			error("104: Cannot store value in data store (" .. bad .. ")")
		end
		Base[name] = Base[name] or {}
		Base[name][key] = Copie(value)
		table.insert(Ecrits, { store = name, key = key, value = Copie(value), at = Monde.NOW, server = server, userIds = userIds })
	end
	function store:UpdateAsync(key, transform)
		local fault = gate(key, "UpdateAsync")
		if fault == "avant" then
			error("502: API Services rejected request with error. HTTP 500 (Internal Server Error)")
		end
		local value, userIds = transform(Copie(Base[name] and Base[name][key]), keyInfo())
		if value == nil then
			return nil
		end
		write(key, value, "UpdateAsync", userIds)
		wait(Lent) -- la réponse revient
		if fault == "apres" then
			error("504: DataStoreService: HTTP 504 (Gateway Timeout)")
		end
		return Copie(value), keyInfo(userIds)
	end
	function store:GetAsync(key)
		if gate(key, "GetAsync") then
			error("502: API Services rejected request")
		end
		return Copie(Base[name] and Base[name][key]), keyInfo()
	end
	function store:SetAsync(key, value)
		if gate(key, "SetAsync") == "avant" then
			error("502: API Services rejected request")
		end
		write(key, value, "SetAsync")
	end
	function store:RemoveAsync(key)
		wait(Lent)
		local old = Base[name] and Base[name][key]
		if Base[name] then
			Base[name][key] = nil
		end
		return old
	end
	function store:GetSortedAsync()
		wait(Lent)
		return { IsFinished = true, GetCurrentPage = function()
			return {}
		end, AdvanceToNextPageAsync = function() end }
	end
	function store:GetRangeAsync()
		return {}
	end
	return store
end

-- Messagerie commune (MessagingService) : MessagesPerdus = true, rien n'arrive
MessagesPerdus = false
local topics = {}

-- Valeurs Roblox ------------------------------------------------------------------------------------------------------------------------
-- Vector3 et CFrame (sans rotation) suffisent aux distances ; le reste (Color3, UDim2, Enum…) est une valeur neutre.
local anyValue
local ANY = {}
ANY.__index = function()
	return anyValue
end
ANY.__call = function()
	return anyValue
end
ANY.__newindex = function() end
ANY.__iter = function()
	return next, {}
end
ANY.__tostring = function()
	return "valeur neutre"
end
ANY.__concat = function(a, b)
	return tostring(a) .. tostring(b)
end
for _, op in { "__add", "__sub", "__mul", "__div", "__unm" } do
	ANY[op] = function()
		return anyValue
	end
end
anyValue = setmetatable({}, ANY)

local V3 = {}
local function vec(x, y, z)
	return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, V3)
end
local function isV(v)
	return type(v) == "table" and getmetatable(v) == V3
end
V3.__index = function(v, k)
	if k == "Magnitude" then
		return math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z)
	elseif k == "Unit" then
		local m = math.max(1e-9, v.Magnitude)
		return vec(v.X / m, v.Y / m, v.Z / m)
	elseif k == "Dot" then
		return function(a, b)
			return a.X * b.X + a.Y * b.Y + a.Z * b.Z
		end
	elseif k == "Cross" then
		return function(a, b)
			return vec(a.Y * b.Z - a.Z * b.Y, a.Z * b.X - a.X * b.Z, a.X * b.Y - a.Y * b.X)
		end
	elseif k == "Lerp" then
		return function(a, b, t)
			return a + (b - a) * t
		end
	end
	return nil
end
V3.__add = function(a, b)
	return vec(a.X + b.X, a.Y + b.Y, a.Z + b.Z)
end
V3.__sub = function(a, b)
	return vec(a.X - b.X, a.Y - b.Y, a.Z - b.Z)
end
V3.__mul = function(a, b)
	if type(a) == "number" then
		return vec(a * b.X, a * b.Y, a * b.Z)
	elseif type(b) == "number" then
		return vec(a.X * b, a.Y * b, a.Z * b)
	end
	return vec(a.X * b.X, a.Y * b.Y, a.Z * b.Z)
end
V3.__div = function(a, b)
	return if type(b) == "number" then vec(a.X / b, a.Y / b, a.Z / b) else vec(a.X / b.X, a.Y / b.Y, a.Z / b.Z)
end
V3.__unm = function(a)
	return vec(-a.X, -a.Y, -a.Z)
end
V3.__eq = function(a, b)
	return a.X == b.X and a.Y == b.Y and a.Z == b.Z
end
local Vector3 = { new = vec, zero = vec(0, 0, 0), one = vec(1, 1, 1), yAxis = vec(0, 1, 0), xAxis = vec(1, 0, 0), zAxis = vec(0, 0, 1) }
local CF = {}
local function cf(p)
	return setmetatable({ Position = p or vec() }, CF)
end
CF.__index = function(c, k)
	if k == "X" or k == "Y" or k == "Z" then
		return c.Position[k]
	elseif k == "LookVector" then
		return vec(0, 0, -1)
	elseif k == "RightVector" then
		return vec(1, 0, 0)
	elseif k == "UpVector" then
		return vec(0, 1, 0)
	elseif k == "Rotation" then
		return cf()
	elseif k == "PointToObjectSpace" or k == "VectorToObjectSpace" then
		return function(a, p)
			return p - a.Position
		end
	elseif k == "PointToWorldSpace" then
		return function(a, p)
			return p + a.Position
		end
	elseif k == "VectorToWorldSpace" then
		return function(_, p)
			return p
		end
	elseif k == "Inverse" then
		return function(a)
			return cf(-a.Position)
		end
	elseif k == "ToObjectSpace" then
		return function(a, b)
			return cf(b.Position - a.Position)
		end
	elseif k == "ToWorldSpace" then
		return function(a, b)
			return cf(b.Position + a.Position)
		end
	elseif k == "ToOrientation" or k == "ToEulerAnglesYXZ" or k == "ToEulerAnglesXYZ" then
		return function()
			return 0, 0, 0
		end
	end
	return nil
end
CF.__mul = function(a, b)
	return if isV(b) then a.Position + b else cf(a.Position + b.Position)
end
CF.__add = function(a, b)
	return cf(a.Position + b)
end
CF.__sub = function(a, b)
	return cf(a.Position - b)
end
local CFrame = { identity = cf(), new = function(a, b, c)
	return cf(if isV(a) then a else vec(a, b, c))
end, lookAt = function(a)
	return cf(a)
end, Angles = function()
	return cf()
end, fromEulerAnglesYXZ = function()
	return cf()
end, fromOrientation = function()
	return cf()
end, fromMatrix = function(p)
	return cf(p)
end }
local EnumFaux = setmetatable({}, { __index = function(self, kind)
	local items = setmetatable({}, { __index = function(list, item)
		if item == "GetEnumItems" then
			return function()
				return {}
			end
		end
		local value = setmetatable({ Name = item, EnumType = kind, Value = 0 }, { __tostring = function()
			return "Enum." .. kind .. "." .. item
		end })
		rawset(list, item, value)
		return value
	end })
	rawset(self, kind, items)
	return items
end })

-- Instances ----------------------------------------------------------------------------------------------------------------------------
local function newSignal(server)
	local s = { list = {} }
	function s:Connect(f)
		local entry = { f = f }
		table.insert(self.list, entry)
		return { Connected = true, Disconnect = function()
			local i = table.find(self.list, entry)
			if i then
				table.remove(self.list, i)
			end
		end }
	end
	s.Once = function(self, f)
		local c
		c = self:Connect(function(...)
			c.Disconnect()
			f(...)
		end)
		return c
	end
	function s:Wait()
		local co = coroutine.running()
		self:Once(function(...)
			server.task.spawn(co, ...)
		end)
		return coroutine.yield()
	end
	function s:Fire(...)
		for _, entry in table.clone(self.list) do
			server.task.spawn(entry.f, ...)
		end
	end
	return s
end
local SIGNALS = {}
for _, name in { "ChildAdded", "ChildRemoved", "DescendantAdded", "DescendantRemoving", "AncestryChanged", "Destroying", "Changed", "AttributeChanged", "CharacterAdded", "CharacterRemoving", "CharacterAppearanceLoaded", "Chatted", "Idled", "Touched", "TouchEnded", "Triggered", "PromptButtonHoldBegan", "PromptButtonHoldEnded", "Died", "HealthChanged", "StateChanged", "Running", "Jumping", "Seated", "Equipped", "Unequipped", "Activated", "PlayerAdded", "PlayerRemoving", "MoveToFinished", "Ended", "Stopped", "Event", "OnServerEvent", "OnTeleport" } do
	SIGNALS[name] = true
end
local INST, METHODS = {}, {}
local PARTS = { Part = true, MeshPart = true, UnionOperation = true, WedgePart = true, SpawnLocation = true }
local function isA(class, c)
	return class == c or c == "Instance" or (c == "BasePart" and PARTS[class] == true) or (c == "PVInstance" and (class == "Model" or PARTS[class] == true or class == "Tool")) or (c == "Model" and class == "Tool") or (c == "GuiObject" and (class == "Frame" or class == "TextLabel" or class == "ImageLabel"))
end
local function node(server, class, name, parent)
	local self = setmetatable({ _s = server, _c = {}, _a = {}, _p = {}, _parent = false, _events = {} }, INST)
	self._p.ClassName, self._p.Name = class, name or class
	if PARTS[class] then
		self._p.Position, self._p.CFrame, self._p.Size, self._p.Transparency = vec(), cf(), vec(1, 1, 1), 0
	elseif class == "Attachment" then
		self._p.Position, self._p.WorldPosition, self._p.CFrame, self._p.WorldCFrame = vec(), vec(), cf(), cf()
	elseif class == "Humanoid" then
		self._p.Health, self._p.MaxHealth, self._p.WalkSpeed, self._p.JumpHeight, self._p.JumpPower, self._p.HipHeight = 100, 100, 16, 7.2, 50, 2
	elseif class == "Tool" then
		self._p.Grip = cf()
	end
	if parent then
		self.Parent = parent
	end
	return self
end
INST.__index = function(self, k)
	if METHODS[k] then
		return METHODS[k]
	elseif k == "Parent" then
		return self._parent or nil
	end
	local value = self._p[k]
	if value ~= nil then
		return value
	end
	if SIGNALS[k] then
		self._events[k] = self._events[k] or newSignal(self._s)
		return self._events[k]
	end
	for _, child in self._c do
		if child._p.Name == k then
			return child
		end
	end
	return nil
end
local function fire(self, event, ...)
	local s = self._events[event]
	if s then
		s:Fire(...)
	end
end
INST.__newindex = function(self, k, v)
	if k ~= "Parent" then
		self._p[k] = v
		if k == "Position" and PARTS[self._p.ClassName] then
			self._p.CFrame = cf(v)
		elseif k == "CFrame" and PARTS[self._p.ClassName] and getmetatable(v) == CF then
			self._p.Position = v.Position
		end
		return
	end
	local old = self._parent
	if old == (v or false) then
		return
	end
	if old then
		local i = table.find(old._c, self)
		if i then
			table.remove(old._c, i)
		end
		fire(old, "ChildRemoved", self)
	end
	rawset(self, "_parent", v or false)
	if v then
		table.insert(v._c, self)
		fire(v, "ChildAdded", self)
	end
	fire(self, "AncestryChanged", self, v)
end
INST.__tostring = function(self)
	return self._p.Name
end
function METHODS.IsA(self, c)
	return isA(self._p.ClassName, c)
end
function METHODS.FindFirstChild(self, name, deep)
	for _, child in self._c do
		if child._p.Name == name then
			return child
		end
	end
	if deep then
		for _, child in self._c do
			local found = METHODS.FindFirstChild(child, name, true)
			if found then
				return found
			end
		end
	end
	return nil
end
function METHODS.WaitForChild(self, name)
	return METHODS.FindFirstChild(self, name)
end
function METHODS.FindFirstChildOfClass(self, class)
	for _, child in self._c do
		if child._p.ClassName == class then
			return child
		end
	end
	return nil
end
function METHODS.FindFirstChildWhichIsA(self, class, deep)
	for _, child in if deep then METHODS.GetDescendants(self) else self._c do
		if isA(child._p.ClassName, class) then
			return child
		end
	end
	return nil
end
function METHODS.FindFirstAncestor(self, name)
	local at = self._parent
	while at do
		if at._p.Name == name then
			return at
		end
		at = at._parent
	end
	return nil
end
function METHODS.FindFirstAncestorWhichIsA(self, class)
	local at = self._parent
	while at do
		if isA(at._p.ClassName, class) then
			return at
		end
		at = at._parent
	end
	return nil
end
METHODS.FindFirstAncestorOfClass = METHODS.FindFirstAncestorWhichIsA
function METHODS.GetChildren(self)
	return table.clone(self._c)
end
function METHODS.GetDescendants(self)
	local out = {}
	local function add(at)
		for _, child in at._c do
			table.insert(out, child)
			add(child)
		end
	end
	add(self)
	return out
end
function METHODS.IsDescendantOf(self, other)
	local at = self._parent
	while at do
		if at == other then
			return true
		end
		at = at._parent
	end
	return false
end
function METHODS.IsAncestorOf(self, other)
	return METHODS.IsDescendantOf(other, self)
end
function METHODS.GetFullName(self)
	return if self._parent then METHODS.GetFullName(self._parent) .. "." .. self._p.Name else self._p.Name
end
function METHODS.GetAttribute(self, k)
	return self._a[k]
end
function METHODS.GetAttributes(self)
	return table.clone(self._a)
end
function METHODS.SetAttribute(self, k, v)
	local t = type(v)
	if v ~= nil and t ~= "number" and t ~= "string" and t ~= "boolean" and t ~= "table" then
		error(`SetAttribute({k}) : {t}`)
	end
	if self._a[k] == v then
		return
	end
	self._a[k] = v
	fire(self, "@" .. k)
	fire(self, "AttributeChanged", k)
end
function METHODS.GetAttributeChangedSignal(self, k)
	local key = "@" .. k
	self._events[key] = self._events[key] or newSignal(self._s)
	return self._events[key]
end
function METHODS.GetPropertyChangedSignal(self, k)
	local key = "." .. k
	self._events[key] = self._events[key] or newSignal(self._s)
	return self._events[key]
end
function METHODS.Destroy(self)
	fire(self, "Destroying")
	self.Parent = nil
end
METHODS.Remove = METHODS.Destroy
function METHODS.ClearAllChildren(self)
	for _, child in table.clone(self._c) do
		child:Destroy()
	end
end
function METHODS.Clone(self)
	local copy = node(self._s, self._p.ClassName, self._p.Name)
	for k, v in self._p do
		copy._p[k] = v
	end
	for k, v in self._a do
		copy._a[k] = v
	end
	for _, child in self._c do
		METHODS.Clone(child).Parent = copy
	end
	return copy
end
function METHODS.GetPivot(self)
	return self._p.CFrame or cf()
end
function METHODS.PivotTo(self, at)
	self._p.CFrame = at
end
function METHODS.GetExtentsSize()
	return vec(1, 1, 1)
end
function METHODS.GetBoundingBox()
	return cf(), vec(1, 1, 1)
end
function METHODS.ScaleTo(self, k)
	self._p.Scale = k
end
function METHODS.GetScale(self)
	return self._p.Scale or 1
end
for _, name in { "SetNetworkOwner", "AddTag", "RemoveTag", "EquipTool", "UnequipTools", "ChangeState", "SetStateEnabled", "Play", "Stop", "Emit", "LoadCharacter", "SetPrimaryPartCFrame", "BreakJoints", "Fire", "FireClient", "FireAllClients", "SetExperimentalFeatures", "ApplyImpulse", "ActivatePrompt", "RequestStreamAroundAsync" } do
	METHODS[name] = function() end
end
function METHODS.HasTag()
	return false
end
function METHODS.GetTags()
	return {}
end
function METHODS.GetState()
	return EnumFaux.HumanoidStateType.Running
end
-- Joueur
function METHODS.GetRankInGroupAsync()
	return 0
end
METHODS.GetRankInGroup = METHODS.GetRankInGroupAsync
METHODS.IsInGroupAsync = function(self)
	return self._p.dansGroupe == true
end
METHODS.IsInGroup = METHODS.IsInGroupAsync
function METHODS.GetJoinData()
	return {}
end
function METHODS.GetFriendsOnlineAsync()
	return {}
end
METHODS.IsFriendsWithAsync = function()
	return false
end
METHODS.IsFriendsWith = METHODS.IsFriendsWithAsync
METHODS.IsVerified = METHODS.IsFriendsWithAsync
function METHODS.GetNetworkPing()
	return 0.05
end
function METHODS.DistanceFromCharacter()
	return 0
end

-- Un serveur de jeu ---------------------------------------------------------------------------------------------------------------------
-- opts : version (clé de SOURCES), gameId, vrais (services chargés pour de vrai ; les autres sont muets), passes ([UserId] =
-- { [Id de gamepass] = true }), passKo (Roblox ne répond pas pour les gamepasses).
local jobs = 0
function Serveur(opts)
	jobs += 1
	local server = { dead = false, close = {}, players = {}, remotes = {}, sent = {}, warns = {}, lines = {}, job = "job-" .. jobs, opts = opts }
	server.task = newTask(server)
	local src = SOURCES[opts.version or "actuel"]
	local passes = opts.passes or {}
	local game = node(server, "DataModel", "game")
	game._p.PlaceId, game._p.JobId, game._p.GameId, game._p.CreatorId = 1, server.job, opts.gameId, 777
	game._p.PrivateServerId, game._p.PrivateServerOwnerId, game._p.PlaceVersion, game._p.CreatorType = "", 0, 1, EnumFaux.CreatorType.Group
	local Workspace = node(server, "Workspace", "Workspace", game)
	local Players = node(server, "Players", "Players", game)
	local ReplicatedStorage = node(server, "ReplicatedStorage", "ReplicatedStorage", game)
	local ServerStorage = node(server, "ServerStorage", "ServerStorage", game)
	local Root = node(server, "ServerScriptService", "ServerScriptService", game)
	server.game, server.Workspace, server.Players = game, Workspace, Players
	Workspace._p.GetServerTimeNow = function()
		return Monde.START + Monde.NOW
	end
	Workspace._p.Raycast = function() end
	Workspace._p.GetPartBoundsInBox = function()
		return {}
	end
	Workspace._p.GetPartBoundsInRadius = Workspace._p.GetPartBoundsInBox
	Workspace._p.Gravity = 196.2
	Players._p.MaxPlayers = 6
	Players._p.GetPlayers = function()
		return table.clone(server.players)
	end
	Players._p.GetPlayerByUserId = function(_, id)
		for _, p in server.players do
			if p.UserId == id then
				return p
			end
		end
		return nil
	end
	Players._p.GetPlayerFromCharacter = function(_, character)
		for _, p in server.players do
			if p.Character == character then
				return p
			end
		end
		return nil
	end
	Players._p.GetNameFromUserIdAsync = function()
		return "Someone"
	end
	local guid = 0
	local tagged = {}
	local Services = {
		Players = Players, Workspace = Workspace, ReplicatedStorage = ReplicatedStorage, ServerStorage = ServerStorage, ServerScriptService = Root,
		DataStoreService = { GetDataStore = function(_, name)
			return dataStore(server, name)
		end, GetOrderedDataStore = function(_, name)
			return dataStore(server, name)
		end, GetRequestBudgetForRequestType = function()
			return 1000
		end },
		MessagingService = { SubscribeAsync = function(_, topic, f)
			topics[topic] = topics[topic] or {}
			local entry = { server = server, f = f }
			table.insert(topics[topic], entry)
			return { Disconnect = function()
				local i = table.find(topics[topic], entry)
				if i then
					table.remove(topics[topic], i)
				end
			end }
		end, PublishAsync = function(_, topic, data)
			if MessagesPerdus then
				return
			end
			for _, entry in table.clone(topics[topic] or {}) do
				entry.server.task.delay(0.3, entry.f, { Data = Copie(data), Sent = 0 })
			end
		end },
		HttpService = { GenerateGUID = function()
			guid += 1
			return `{server.job}-{guid}`
		end, JSONEncode = function(_, v)
			return tostring(v)
		end, JSONDecode = function()
			return {}
		end },
		RunService = { IsStudio = function()
			return false
		end, IsServer = function()
			return true
		end, IsClient = function()
			return false
		end, IsRunning = function()
			return true
		end, IsRunMode = function()
			return false
		end, IsEdit = function()
			return false
		end },
		CollectionService = { GetTagged = function(_, tag)
			return table.clone(tagged[tag] or {})
		end, HasTag = function(_, o, tag)
			return tagged[tag] ~= nil and table.find(tagged[tag], o) ~= nil
		end, AddTag = function(_, o, tag)
			tagged[tag] = tagged[tag] or {}
			table.insert(tagged[tag], o)
		end, RemoveTag = function() end, GetTags = function()
			return {}
		end, GetInstanceAddedSignal = function()
			return newSignal(server)
		end, GetInstanceRemovedSignal = function()
			return newSignal(server)
		end },
		MarketplaceService = { UserOwnsGamePassAsync = function(_, userId, id)
			server.task.wait(0.2)
			if opts.passKo then
				error("HTTP 500")
			end
			return passes[userId] ~= nil and passes[userId][id] == true
		end, GetPassOwnershipAsync = function(_, player, id)
			server.task.wait(0.2)
			if opts.passKo then
				error("HTTP 500")
			end
			local mine = passes[player.UserId]
			return { Owned = mine ~= nil and mine[id] == true, Active = mine ~= nil and mine[id] == true }
		end, PromptGamePassPurchaseFinished = newSignal(server), PromptProductPurchaseFinished = newSignal(server), PromptProductPurchase = function() end, PromptGamePassPurchase = function() end, GetProductInfoAsync = function()
			return { PriceInRobux = 1 }
		end, GetUserSubscriptionStatusAsync = function()
			return { IsSubscribed = false }
		end },
		PolicyService = { GetPolicyInfoForPlayerAsync = function()
			return { ArePaidRandomItemsRestricted = false, AllowedExternalLinkReferences = {} }
		end },
		GroupService = { GetGroupsAsync = function()
			return {}
		end },
		ConfigService = { GetConfigAsync = function()
			error("pas de configs dans le banc")
		end },
		TextService = anyValue, AnalyticsService = anyValue, TweenService = anyValue, Debris = { AddItem = function() end },
	}
	for _, name in { "Heartbeat", "PreSimulation", "PostSimulation", "Stepped" } do
		Services.RunService[name] = { Connect = function(_, f)
			local beat = { server = server, f = f, on = true }
			table.insert(beats, beat)
			return { Disconnect = function()
				beat.on = false
			end }
		end, Wait = function()
			return server.task.wait()
		end, Once = function(_, f)
			server.task.defer(f, Monde.STEP)
		end }
	end
	server.Marketplace = Services.MarketplaceService
	game._p.GetService = function(_, name)
		return Services[name] or anyValue
	end
	game._p.BindToClose = function(_, f)
		table.insert(server.close, f)
	end

	-- Arbre des modules
	local Serv = node(server, "Folder", "Server", Root)
	local keys, values, cache = {}, {}, {}
	local function folder(at, name)
		return METHODS.FindFirstChild(at, name) or node(server, "Folder", name, at)
	end
	for path in src do
		local parts = string.split((string.gsub(path, "%.luau$", "")), "/")
		local at = if parts[1] == "shared" then folder(ReplicatedStorage, "Shared") else Serv
		for i = if parts[1] == "shared" then 2 else 1, #parts - 1 do
			at = folder(at, parts[i])
		end
		local name = parts[#parts]
		local m = if name == "init" then at else folder(at, name)
		m._p.ClassName = "ModuleScript"
		keys[m] = path
	end
	local ServicesFolder = folder(Serv, "Services")
	local quiet = setmetatable({}, { __index = function(_, name)
		return if name == "Priority" or name == "Init" or name == "Start" then nil else function() end
	end })
	local real = {}
	for _, name in opts.vrais do
		real[name] = true
	end
	for _, m in ServicesFolder:GetChildren() do
		if m._p.ClassName == "ModuleScript" and not real[m._p.Name] then
			values[m] = (opts.bouchons and opts.bouchons[m._p.Name] and opts.bouchons[m._p.Name](server)) or quiet
		end
	end
	local net = METHODS.FindFirstChild(folder(folder(ReplicatedStorage, "Shared"), "Net"), "Net")
	if net then
		values[net] = { Server = setmetatable({}, { __index = function(_, name)
			return { Connect = function(_, f)
				server.remotes[name] = server.remotes[name] or {}
				table.insert(server.remotes[name], f)
			end, Fire = function(_, player, ...)
				table.insert(server.sent, { name = name, player = player, args = table.pack(...) })
			end, FireAll = function() end, FireExcept = function() end, FireNear = function() end, FireList = function() end }
		end }), Client = anyValue }
	end
	local FAKE_OS = setmetatable({ clock = function()
		return Monde.NOW
	end, time = function(t)
		return if t then os.time(t) else Monde.START + math.floor(Monde.NOW)
	end, date = function(format, at)
		return os.date(format, at or Monde.START + math.floor(Monde.NOW))
	end }, { __index = os })
	local function say(list)
		return function(...)
			local parts = {}
			for i = 1, select("#", ...) do
				table.insert(parts, tostring((select(i, ...))))
			end
			local line = table.concat(parts, " ")
			table.insert(list, line)
			if BAVARD then
				realPrint("      > " .. line)
			end
		end
	end
	local rng = Random and Random.new or nil
	local env
	env = setmetatable({
		game = game, workspace = Workspace, Workspace = Workspace, task = server.task, os = FAKE_OS, print = say(server.lines), warn = say(server.warns),
		Vector3 = Vector3, CFrame = CFrame, Enum = EnumFaux, typeof = function(v)
			local mt = if type(v) == "table" then getmetatable(v) else nil
			return if mt == INST then "Instance" elseif mt == V3 then "Vector3" elseif mt == CF then "CFrame" else type(v)
		end,
		Instance = { new = function(class, parent)
			return node(server, class, class, parent)
		end },
		Random = { new = rng or function()
			return { NextNumber = function(_, a, b)
				local x = math.random()
				return if a then a + (b - a) * x else x
			end, NextInteger = function(_, a, b)
				return math.random(a, b)
			end, Clone = function(self)
				return self
			end, Shuffle = function() end }
		end },
		require = function(module)
			if cache[module] ~= nil then
				return cache[module]
			end
			local value = values[module]
			if value == nil then
				local key = keys[module]
				if key == nil then
					error("require d'un module absent : " .. tostring(module), 2)
				end
				local chunk, err = loadstring(src[key], "=" .. key)
				if chunk == nil then
					error(err)
				end
				setfenv(chunk, setmetatable({ script = module }, { __index = env }))
				value = chunk()
			end
			cache[module] = value
			return value
		end,
	}, { __index = getfenv(0) })
	for _, name in { "Color3", "UDim", "UDim2", "Vector2", "NumberRange", "NumberSequence", "NumberSequenceKeypoint", "ColorSequence", "ColorSequenceKeypoint", "Font", "TweenInfo", "RaycastParams", "OverlapParams", "Rect", "PhysicalProperties", "BrickColor", "DateTime", "Region3", "Ray", "PathWaypoint" } do
		rawset(env, name, anyValue)
	end
	server.require = env.require
	server.module = function(path)
		local at = Serv
		for part in string.gmatch(path, "[^/]+") do
			at = METHODS.FindFirstChild(at, part)
		end
		return env.require(at)
	end
	server.shared = function(path)
		local at = METHODS.FindFirstChild(ReplicatedStorage, "Shared")
		for part in string.gmatch(path, "[^/]+") do
			at = METHODS.FindFirstChild(at, part)
		end
		return env.require(at)
	end

	-- Démarrage : le vrai Loader (Priority, Init puis Start)
	server.tag = function(o, tag)
		Services.CollectionService.AddTag(nil, o, tag)
	end
	-- Carte : le gabarit PLOT_Shop avec son étage (Floor_2 : places 31 à 42) et six boutiques taggées PlayerPlot, présentoirs 1 à 8
	-- et bonus 21 à 24 (+4 Displays), chacune loin des autres.
	local function boutique(parent, index)
		local plot = node(server, "Model", if index then "PLOT_Shop_" .. index else "PLOT_Shop", parent)
		local at = vec(200 * (index or 0), 0, 0)
		local bounds = node(server, "Part", "Bounds", plot)
		bounds.Position, bounds.Size = at, vec(60, 40, 60)
		local function slot(under, n)
			local a = node(server, "Attachment", string.format("DisplaySlot_%02d", n), under)
			a._p.WorldPosition = at + vec(n % 8 * 5, 0, 5)
			a._p.WorldCFrame = cf(a._p.WorldPosition)
			local pad = node(server, "Part", string.format("CollectPad_%02d", n), under)
			pad.Position = a._p.WorldPosition + vec(0, 0, 3)
		end
		for n = 1, 8 do
			slot(plot, n)
		end
		for n = 21, 24 do
			slot(plot, n)
		end
		node(server, "Attachment", "SpawnPoint", plot)
		node(server, "Part", "DepositZone", plot)
		if index == nil then
			local floor = node(server, "Model", "Floor_2", plot)
			for n = 31, 42 do
				slot(floor, n)
			end
		else
			plot:SetAttribute("PlotIndex", index)
			server.tag(plot, "PlayerPlot")
		end
	end
	if not opts.sansCarte then
		boutique(folder(folder(ReplicatedStorage, "Assets"), "Plots"), nil)
		for index = 1, 6 do
			boutique(Workspace, index)
		end
		for _, tag in { "WeaponShop", "PawnShop" } do -- là où les persos arrivent
			server.tag(node(server, "Part", tag, Workspace), tag)
		end
	end
	server.task.spawn(function()
		server.Data = server.module("Services/DataService")
		server.shared("Loader").start(ServicesFolder, "Banc")
		server.ready = true
	end)
	assert(Jusqua(function()
		return server.ready == true
	end, 30), "serveur pas démarré : " .. tostring(Erreurs[1]))
	Pas()

	-- Joueurs
	function server.arrive(name, id, noWait)
		local p = node(server, "Player", name)
		p._p.UserId, p._p.DisplayName, p._p.AccountAge, p._p.Presence, p._p.MembershipType = id, name, 1000, EnumFaux.PlayerPresence and EnumFaux.PlayerPresence.Connected, EnumFaux.MembershipType.None
		node(server, "Backpack", "Backpack", p)
		node(server, "PlayerGui", "PlayerGui", p)
		local character = node(server, "Model", name, Workspace)
		local root = node(server, "Part", "HumanoidRootPart", character)
		character._p.PrimaryPart = root
		node(server, "Part", "Head", character)
		node(server, "Humanoid", "Humanoid", character)
		p._p.Character = character
		p._p.Kick = function(_, message)
			p._p.kicked = p._p.kicked or message or "(sans message)"
			server.task.defer(function()
				server.part(p)
			end)
		end
		p.Parent = Players
		table.insert(server.players, p)
		Players.PlayerAdded:Fire(p)
		if not noWait then
			Jusqua(function()
				return server.Data.IsLoaded(p) or p.Parent == nil
			end, 200)
		end
		return p
	end
	function server.part(p) -- départ (Players.PlayerRemoving, puis Parent = nil)
		local i = table.find(server.players, p)
		if i == nil then
			return
		end
		table.remove(server.players, i)
		Players.PlayerRemoving:Fire(p)
		p.Parent = nil
	end
	-- Demande du client (déjà validée par Shared/Net, qui n'est pas le sujet ici)
	function server.demande(remote, p, ...)
		local list = server.remotes[remote]
		if list == nil then
			return false
		end
		for _, f in list do
			server.task.spawn(f, p, ...)
		end
		return true
	end
	-- Arrêt normal : Roblox prévient (BindToClose), attend 30 s au plus, puis coupe. Rend la durée.
	function server.arret()
		local from, left = Monde.NOW, #server.close
		for _, f in server.close do
			server.task.spawn(function()
				f()
				left -= 1
			end)
		end
		for _, p in table.clone(server.players) do
			server.part(p)
		end
		Jusqua(function()
			return left == 0
		end, 30)
		server.dead = true
		return Monde.NOW - from, left == 0
	end
	function server.plante() -- coupé net, aucune écriture de fin
		server.dead = true
	end
	return server
end
