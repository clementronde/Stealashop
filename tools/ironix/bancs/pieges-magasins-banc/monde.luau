-- Faux Roblox du banc pieges-magasins (voir run.sh) : Vector3 et CFrame calculés, arbre d'instances, horloge et témoins.
local V = {}
V.__index = function(v, k)
	if k == "Magnitude" then return math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z) end
	return V[k]
end
local function vec(x, y, z) return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, V) end
V.__add = function(a, b) return vec(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
V.__sub = function(a, b) return vec(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
V.__unm = function(a) return vec(-a.X, -a.Y, -a.Z) end
V.__div = function(a, n) return vec(a.X / n, a.Y / n, a.Z / n) end
Vector3 = { new = vec }
local C = {}
local function cf(p, r) return setmetatable({ Position = p, R = r }, C) end
local EYE = { { 1, 0, 0 }, { 0, 1, 0 }, { 0, 0, 1 } }
local function turn(r, v)
	return vec(r[1][1] * v.X + r[1][2] * v.Y + r[1][3] * v.Z, r[2][1] * v.X + r[2][2] * v.Y + r[2][3] * v.Z, r[3][1] * v.X + r[3][2] * v.Y + r[3][3] * v.Z)
end
C.__index = C
C.__mul = function(a, b)
	local m = {}
	for i = 1, 3 do
		m[i] = {}
		for j = 1, 3 do m[i][j] = a.R[i][1] * b.R[1][j] + a.R[i][2] * b.R[2][j] + a.R[i][3] * b.R[3][j] end
	end
	return cf(a.Position + turn(a.R, b.Position), m)
end
function C:PointToObjectSpace(p)
	local d, r = p - self.Position, self.R
	return vec(r[1][1] * d.X + r[2][1] * d.Y + r[3][1] * d.Z, r[1][2] * d.X + r[2][2] * d.Y + r[3][2] * d.Z, r[1][3] * d.X + r[2][3] * d.Y + r[3][3] * d.Z)
end
CFrame = {
	new = function(x, y, z) return cf(if type(x) == "table" then x else vec(x, y, z), EYE) end,
	Angles = function(_, y, _) -- seul l'axe Y sert
		local c, s = math.cos(y), math.sin(y)
		return cf(vec(), { { c, 0, s }, { 0, 1, 0 }, { -s, 0, c } })
	end,
	identity = cf(vec(), EYE),
}
Enum = { RaycastFilterType = { Exclude = "Exclude" } }
RaycastParams = { new = function() return {} end }

-- Instances : enfants, attributs (écritures comptées), classes par héritage.
local IS = { Part = { BasePart = true, PVInstance = true }, Model = { Model = true, PVInstance = true }, Sound = { Sound = true } }
local Node = {}
Node.__index = Node
function node(class, name, props)
	local n = setmetatable({ ClassName = class, Name = name, kids = {}, attrs = {}, writes = 0 }, Node)
	for k, v in props or {} do n[k] = v end
	return n
end
function Node:add(child) table.insert(self.kids, child); child.Parent = self; return child end
function Node:GetChildren() return table.clone(self.kids) end
function Node:FindFirstChild(name, deep)
	for _, kid in self.kids do if kid.Name == name then return kid end end
	if deep then for _, kid in self.kids do local f = kid:FindFirstChild(name, true); if f then return f end end end
	return nil
end
Node.WaitForChild = function(self, name) return assert(self:FindFirstChild(name), "WaitForChild " .. name) end
function Node:FindFirstChildOfClass(class) for _, kid in self.kids do if kid.ClassName == class then return kid end end return nil end
function Node:IsA(class) return class == self.ClassName or (IS[self.ClassName] ~= nil and IS[self.ClassName][class] == true) end
function Node:GetAttribute(k) return self.attrs[k] end
function Node:SetAttribute(k, v) self.attrs[k] = v; self.writes += 1 end
function Node:IsDescendantOf(root) local p = self.Parent; while p do if p == root then return true end; p = p.Parent end; return false end
function Node:GetPivot() return self.CFrame end
function Node:PivotTo(c) self.CFrame = c; self.moves = (self.moves or 0) + 1 end
function Node:Play() self.plays = (self.plays or 0) + 1 end

local function part(name, position, size) return node("Part", name, { CFrame = CFrame.new(position), Size = size, Transparency = 1 }) end

-- Un monde neuf : opts = { prod, dev, isDev, ping }. Interrupteurs `prod` (X) et `dev` (XDev) ; allumé par défaut en DEV.
function newWorld(opts)
	opts = opts or {}
	local W = { now = 1000, players = {}, stores = {}, walls = {}, chases = {}, speeds = {}, notified = {}, chased = {}, night = {}, hidden = {}, invisible = {},
		asleep = false, chaseOk = true, rays = 0, sleeping = {}, joins = {}, render = nil }
	local signal = { Connect = function() end }
	local workspaceNode = node("Workspace", "Workspace")
	W.workspace = workspaceNode
	function workspaceNode:GetServerTimeNow() return W.now end
	-- Rayon : murs = boîtes droites { min, max }.
	function workspaceNode:Raycast(from, dir)
		W.rays += 1
		for _, wall in W.walls do
			local first, last = 0, 1
			for _, k in { "X", "Y", "Z" } do
				local d = dir[k]
				if math.abs(d) < 1e-9 then
					if from[k] < wall[1][k] or from[k] > wall[2][k] then first = 2 end
				else
					local a, b = (wall[1][k] - from[k]) / d, (wall[2][k] - from[k]) / d
					first, last = math.max(first, math.min(a, b)), math.min(last, math.max(a, b))
				end
			end
			if first <= last then return { Instance = "mur" } end
		end
		return nil
	end
	local features = { StoreHazards = opts.prod == true, StoreHazardsDev = opts.dev ~= false }
	W.features = features
	local fakes = {
		["shared/Config/Features"] = features,
		["shared/Config/ProductIds"] = { IsDev = opts.isDev ~= false },
		["shared/Net/Net"] = { Server = { Notify = { Fire = function(_, player, text, kind) table.insert(W.notified, { player, text, kind }) end } } },
		["shared/Contract/Find"] = { inMap = function() return true end },
		["shared/LiveFeatures"] = { On = function(name) return features[name] == true or features[name .. "Dev"] == true end },
		["server/Services/GuardService"] = {
			ChaseIntruder = function(player, store)
				table.insert(W.chases, { player, store, W.now })
				if W.chaseOk then W.chased[player] = true end
				return W.chaseOk
			end,
			IsChased = function(player) return W.chased[player] == true end,
			IsNightChased = function(player) return W.night[player] == true end,
			IsHiddenFromNight = function(player) return W.hidden[player] == true end,
			IsAsleep = function() return W.asleep end,
		},
		["server/Services/InvisibleService"] = { Hidden = function(player) return W.invisible[player] == true end },
		["server/Services/StatsService"] = { SetSpeedModifier = function(player, key, value) table.insert(W.speeds, { player, key, value, W.now }) end },
		["server/Services/StoreHeistService"] = { GetStoreModel = function(id) W.asked = (W.asked or 0) + 1; return W.stores[id] end },
	}
	-- Arbre des modules : `require` rend le témoin, sinon la vraie source.
	local mods, cache = {}, {}
	local function mod(path)
		if mods[path] then return mods[path] end
		local n = node("ModuleScript", string.match(path, "([^/]+)$"))
		n.path = path
		setmetatable(n, { __index = function(self, k) return Node[k] or self:FindFirstChild(k) end })
		mods[path] = n
		local up = string.match(path, "^(.*)/[^/]+$")
		if up then mod(up):add(n) end
		return n
	end
	for path in SOURCES do mod(path) end
	for path in fakes do mod(path) end
	local replicated = node("ReplicatedStorage", "ReplicatedStorage")
	replicated.Shared = mod("shared")
	table.insert(replicated.kids, replicated.Shared) -- WaitForChild ; `shared` s'appelle Shared chez Roblox
	replicated.WaitForChild = function() return replicated.Shared end
	local services = {
		Players = { GetPlayers = function() return W.players end, PlayerRemoving = { Connect = function(_, fn) W.leave = fn end }, LocalPlayer = opts.localPlayer },
		ReplicatedStorage = replicated, Workspace = workspaceNode,
		CollectionService = { GetTagged = function() local list = {}; for _, s in W.stores do table.insert(list, s) end; return list end },
		RunService = { PreRender = { Connect = function(_, fn) W.render = fn; return { Disconnect = function() W.render = nil end } end } },
	}
	local fakeGame = { GetService = function(_, name) return assert(services[name], "service " .. name) end }
	local fakeTask = {
		spawn = function(fn, ...) fn(...) end,
		wait = function(s) table.insert(W.sleeping, s); return coroutine.yield(s) end,
	}
	function W.req(n)
		local path = n.path
		if fakes[path] then return fakes[path] end
		if cache[path] == nil then
			local chunk = assert(loadstring("local script, game, require, task = ...; " .. SOURCES[path], path))
			cache[path] = chunk(n, fakeGame, W.req, fakeTask)
		end
		return cache[path]
	end
	W.config = W.req(mod("shared/Config/StoreHazards"))
	W.load = function(path) return W.req(mod(path)) end

	-- Un magasin `STORE_Z<zone>_<id>` et ses pièces : { "Laser_01", centre, taille }, caméra : { "Camera_01", pivot, taille du cône }.
	function W.store(zone, id, pieces)
		local name = `STORE_Z{zone}_{id}`
		local store = workspaceNode:add(node("Model", name))
		store.attrs.Zone = zone
		store:add(part("Bounds", vec(0, 10, -30), vec(60, 30, 90)))
		if pieces then
			local folder = store:add(node("Folder", "Hazards"))
			for _, spec in pieces do
				local model = folder:add(node("Model", spec[1]))
				model:add(node("Sound", "WarnSound"))
				model:add(node("Sound", "HitSound"))
				if string.sub(spec[1], 1, 6) == "Camera" then
					model:add(part("Head", spec[2], vec(1, 1, 1)))
					model:add(part("Cone", vec(spec[2].X, 0.1, spec[2].Z - spec[3].Z / 2), spec[3]))
				else
					model:add(part(if string.sub(spec[1], 1, 5) == "Laser" then "Beam" else "Pad", spec[2], spec[3]))
				end
			end
		end
		W.stores[name] = store
		return store
	end
	function W.join(name, ping)
		local player = node("Player", name)
		player.GetNetworkPing = function() return ping or 0 end
		local character = node("Model", name)
		player.Character = character
		player.root = character:add(node("Part", "HumanoidRootPart", { Position = vec(0, 3, 0), Size = vec(2, 2, 1) }))
		player.humanoid = character:add(node("Humanoid", "Humanoid", { Health = 100, HipHeight = 2 }))
		table.insert(W.players, player)
		return player
	end
	-- Avance l'horloge de `dt`, pose le joueur, un contrôle.
	function W.tick(dt, player, position)
		W.now += dt
		if player and position then player.root.Position = position end
		W.service.Step()
	end
	if opts.client then
		W.controller = W.load("client/Controllers/StoreHazardController")
	else
		W.service = W.load("server/Services/StoreHazardService")
	end
	return W
end
