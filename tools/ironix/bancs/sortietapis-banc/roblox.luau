-- Banc sortietapis, faux Roblox (voir run.sh) : deux mondes séparés, le serveur et le client du joueur, reliés par un réseau
-- à latence réglable (file dans l'ordre d'envoi, comme les remotes fiables). Vecteurs, repères tournés, pièces en boîtes
-- orientées, rayons, boîtes balayées, et un corps qui marche, bute, tombe et saute chez le client.
T0 = 100
LUS = {}
NOW = T0

-- Vector3 -------------------------------------------------------------------------------------------------------------------
local V = {}
local function vec(x, y, z) return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, V) end
local vm = {
	Dot = function(a, b) return a.X * b.X + a.Y * b.Y + a.Z * b.Z end,
	Lerp = function(a, b, t) return vec(a.X + (b.X - a.X) * t, a.Y + (b.Y - a.Y) * t, a.Z + (b.Z - a.Z) * t) end,
}
V.__index = function(s, k)
	if vm[k] then return vm[k] end
	local m = math.sqrt(s.X * s.X + s.Y * s.Y + s.Z * s.Z)
	if k == "Magnitude" then return m elseif k == "Unit" then return vec(s.X / m, s.Y / m, s.Z / m) end
	return nil
end
V.__add = function(a, b) return vec(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
V.__sub = function(a, b) return vec(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
V.__unm = function(a) return vec(-a.X, -a.Y, -a.Z) end
V.__mul = function(a, b)
	if type(a) == "number" then a = vec(a, a, a) end
	if type(b) == "number" then b = vec(b, b, b) end
	return vec(a.X * b.X, a.Y * b.Y, a.Z * b.Z)
end
V.__div = function(a, b) return vec(a.X / b, a.Y / b, a.Z / b) end
V.__eq = function(a, b) return a.X == b.X and a.Y == b.Y and a.Z == b.Z end
V.__tostring = function(a) return string.format("(%.2f, %.2f, %.2f)", a.X, a.Y, a.Z) end
Vector3 = { new = vec, zero = vec(0, 0, 0), yAxis = vec(0, 1, 0), one = vec(1, 1, 1) }

-- CFrame : colonnes droite, haut, arrière -------------------------------------------------------------------------------------
local C = {}
local function cf(p, r, u, b)
	return setmetatable({ Position = p, r = r or vec(1, 0, 0), u = u or vec(0, 1, 0), b = b or vec(0, 0, 1) }, C)
end
local function cross(a, b) return vec(a.Y * b.Z - a.Z * b.Y, a.Z * b.X - a.X * b.Z, a.X * b.Y - a.Y * b.X) end
local cm = {
	VectorToWorldSpace = function(s, v) return s.r * v.X + s.u * v.Y + s.b * v.Z end,
	VectorToObjectSpace = function(s, v) return vec(s.r:Dot(v), s.u:Dot(v), s.b:Dot(v)) end,
	PointToObjectSpace = function(s, p)
		local d = p - s.Position
		return vec(s.r:Dot(d), s.u:Dot(d), s.b:Dot(d))
	end,
}
C.__index = function(s, k)
	if cm[k] then return cm[k] end
	if k == "RightVector" then return s.r elseif k == "UpVector" then return s.u elseif k == "LookVector" then return -s.b end
	if k == "Rotation" then return cf(vec(), s.r, s.u, s.b) end
	return nil
end
C.__mul = function(a, o)
	if getmetatable(o) == C then
		return cf(a.Position + a:VectorToWorldSpace(o.Position), a:VectorToWorldSpace(o.r), a:VectorToWorldSpace(o.u), a:VectorToWorldSpace(o.b))
	end
	return a.Position + a:VectorToWorldSpace(o)
end
CFrame = {
	new = function(x, y, z) return cf(if type(x) == "table" then x else vec(x, y, z)) end,
	Angles = function(_, ry, _)
		local c, s = math.cos(ry), math.sin(ry)
		return cf(vec(), vec(c, 0, -s), vec(0, 1, 0), vec(s, 0, c))
	end,
	lookAt = function(p, at)
		local b = -(at - p).Unit
		local r = cross(vec(0, 1, 0), b).Unit
		return cf(p, r, cross(b, r), b)
	end,
}

local function enumOf(names)
	local e = {}
	for _, n in names do e[n] = { Name = n } end
	return e
end
Enum = {
	HumanoidStateType = enumOf({ "Jumping", "Freefall", "Seated", "Climbing", "Swimming", "FallingDown", "Ragdoll", "PlatformStanding", "Physics", "Flying", "Running", "Landed" }),
	HumanoidRigType = enumOf({ "R15", "R6" }),
	UserInputType = enumOf({ "MouseButton1", "Touch", "Keyboard" }),
	KeyCode = enumOf({ "ButtonR2", "Unknown" }),
	Material = enumOf({ "Plastic", "Water" }),
	RaycastFilterType = enumOf({ "Exclude", "Include" }),
}

function signal()
	local s = { _c = {} }
	function s:Connect(fn)
		local c = { fn = fn, on = true }
		table.insert(self._c, c)
		return { Disconnect = function() c.on = false end }
	end
	function s:Fire(...)
		for _, c in table.clone(self._c) do
			if c.on then c.fn(...) end
		end
	end
	return s
end

-- Un monde : instances, services, requêtes. `ecrit(objet, propriété, valeur)` : appelé à chaque propriété écrite par un script.
function Monde(cote)
	local W = { cote = cote, version = 0, ecrit = nil, tags = {}, plus = {}, moins = {}, journal = {} }
	local I, methods = {}, {}
	local game
	local PARENTS = { Part = "BasePart", BasePart = "PVInstance", Model = "PVInstance" }
	local function dedans(o)
		while o do
			if o == game then return true end
			o = rawget(o, "_p")
		end
		return false
	end
	local function sig(t, tag)
		t[tag] = t[tag] or signal()
		return t[tag]
	end
	I.__index = function(s, k)
		if methods[k] then return methods[k] end
		if k == "Parent" then return rawget(s, "_p") end
		local v = rawget(s, "_v")[k]
		if v ~= nil then return v end
		if k == "Position" and rawget(s, "_v").CFrame then return rawget(s, "_v").CFrame.Position end
		if (k == "WorldCFrame" or k == "WorldPosition") and s.ClassName == "Attachment" then
			local w = rawget(s, "_p").CFrame * s.CFrame
			return if k == "WorldCFrame" then w else w.Position
		end
		for _, c in rawget(s, "_k") do
			if c._v.Name == k then return c end
		end
		return nil
	end
	I.__newindex = function(s, k, v)
		if k == "Parent" then
			local avant, old = dedans(s), rawget(s, "_p")
			W.version += 1
			if old then table.remove(old._k, table.find(old._k, s)) end
			rawset(s, "_p", v)
			if v then table.insert(v._k, s) end
			local apres = dedans(s)
			if avant ~= apres then
				local tout = s:GetDescendants()
				table.insert(tout, 1, s)
				for _, o in tout do
					for tag in rawget(o, "_t") do sig(if apres then W.plus else W.moins, tag):Fire(o) end
				end
			end
			return
		end
		rawget(s, "_v")[k] = v
		if W.ecrit then W.ecrit(s, k, v) end
	end
	function W.new(class, name, parent, props)
		local o = setmetatable({ _v = { ClassName = class, Name = name }, _k = {}, _a = {}, _s = {}, _t = {} }, I)
		if class == "Part" then
			o._v.CFrame, o._v.Size, o._v.CanCollide, o._v.CollisionGroup = cf(vec()), vec(1, 1, 1), true, "Default"
			o._v.AssemblyLinearVelocity = vec()
		end
		for k, v in props or {} do o._v[k] = v end
		if parent then o.Parent = parent end
		return o
	end
	function methods.IsA(s, c)
		local k = s.ClassName
		while k do
			if k == c then return true end
			k = PARENTS[k]
		end
		return c == "Instance"
	end
	function methods.GetChildren(s) return table.clone(s._k) end
	function methods.GetDescendants(s)
		local r = {}
		for _, c in s._k do
			table.insert(r, c)
			for _, d in c:GetDescendants() do table.insert(r, d) end
		end
		return r
	end
	function methods.FindFirstChild(s, name, deep)
		for _, c in s._k do
			if c.Name == name then return c end
		end
		for _, c in if deep then s:GetDescendants() else {} do
			if c.Name == name then return c end
		end
		return nil
	end
	methods.WaitForChild = methods.FindFirstChild
	function methods.FindFirstChildOfClass(s, class)
		for _, c in s._k do
			if c.ClassName == class then return c end
		end
		return nil
	end
	function methods.IsDescendantOf(s, a)
		local p = rawget(s, "_p")
		while p do
			if p == a then return true end
			p = rawget(p, "_p")
		end
		return false
	end
	function methods.GetFullName(s) return s.Name end
	function methods.GetAttribute(s, k) return s._a[k] end
	function methods.SetAttribute(s, k, v)
		if s._a[k] == v then return end
		s._a[k] = v
		if W.attribut then W.attribut(s, k, v) end
		if s._s["@" .. k] then s._s["@" .. k]:Fire() end
	end
	function methods.GetAttributeChangedSignal(s, k)
		s._s["@" .. k] = s._s["@" .. k] or signal()
		return s._s["@" .. k]
	end
	function methods.GetPropertyChangedSignal(s, k)
		s._s[k] = s._s[k] or signal()
		return s._s[k]
	end
	function methods.GetNetworkPing() return 0 end
	function methods.GetPivot(s) return s:FindFirstChild("HumanoidRootPart").CFrame end
	function methods.PivotTo(s, c)
		local root = s:FindFirstChild("HumanoidRootPart")
		root.CFrame = c
		if W.pivot then W.pivot(c) end
	end
	function methods.GetBoundingBox(s) -- repère de la première pièce (les modèles du banc sont droits dans leur repère)
		local base, lo, hi = nil, nil, nil
		for _, p in s:GetDescendants() do
			if p.ClassName == "Part" then
				base = base or p.CFrame
				local c, h = base:PointToObjectSpace(p.Position), p.Size / 2
				lo = if lo then vec(math.min(lo.X, c.X - h.X), math.min(lo.Y, c.Y - h.Y), math.min(lo.Z, c.Z - h.Z)) else c - h
				hi = if hi then vec(math.max(hi.X, c.X + h.X), math.max(hi.Y, c.Y + h.Y), math.max(hi.Z, c.Z + h.Z)) else c + h
			end
		end
		return base * CFrame.new((lo + hi) / 2), hi - lo
	end

	game = W.new("DataModel", "game")
	W.game = game
	W.workspace = W.new("Workspace", "Workspace", game)
	W.players = W.new("Players", "Players", game)
	W.storage = W.new("ReplicatedStorage", "ReplicatedStorage", game)
	W.heartbeat = signal()
	W.players._v.PlayerAdded, W.players._v.PlayerRemoving = signal(), signal()
	W.players._v.GetPlayers = function(s)
		local r = {}
		for _, p in s._k do table.insert(r, p) end
		return r
	end
	function W.tag(o, tag)
		o._t[tag] = true
		W.tags[tag] = W.tags[tag] or {}
		table.insert(W.tags[tag], o)
		if dedans(o) then sig(W.plus, tag):Fire(o) end
	end
	local services = {
		Players = W.players,
		ReplicatedStorage = W.storage,
		Workspace = W.workspace,
		RunService = { Heartbeat = W.heartbeat, IsStudio = function() return false end },
		UserInputService = { InputBegan = signal() },
		CollectionService = {
			HasTag = function(_, o, tag) return o._t[tag] == true end,
			GetInstanceAddedSignal = function(_, tag) return sig(W.plus, tag) end,
			GetInstanceRemovedSignal = function(_, tag) return sig(W.moins, tag) end,
			GetTagged = function(_, tag)
				local r = {}
				for _, o in W.tags[tag] or {} do
					if dedans(o) then table.insert(r, o) end
				end
				return r
			end,
		},
	}
	game._v.GetService = function(_, n) return assert(services[n], n) end

	-- Requêtes : boîtes orientées (axes séparateurs), balayage par petits pas (0,1 stud) ; pièces déjà touchées au départ
	-- ignorées (règle de Blockcast) ; CanCollide respecté comme demandé.
	local function pieces(params)
		local r = {}
		local function parcours(o)
			for _, x in params.FilterDescendantsInstances or {} do
				if x == o then return end
			end
			if o.ClassName == "Part" and o.CanCollide then table.insert(r, o) end
			for _, c in o._k do parcours(c) end
		end
		parcours(W.workspace)
		return r
	end
	local function touche(a, sa, b, sb)
		local d = b.Position - a.Position
		local ha, hb = sa / 2, sb / 2
		for _, axis in { a.r, a.u, a.b, b.r, b.u, b.b } do
			local ra = math.abs(a.r:Dot(axis)) * ha.X + math.abs(a.u:Dot(axis)) * ha.Y + math.abs(a.b:Dot(axis)) * ha.Z
			local rb = math.abs(b.r:Dot(axis)) * hb.X + math.abs(b.u:Dot(axis)) * hb.Y + math.abs(b.b:Dot(axis)) * hb.Z
			if math.abs(d:Dot(axis)) >= ra + rb - 1e-6 then return false end
		end
		return true
	end
	W.touche = touche
	W.pieces = pieces
	W.workspace._v.GetPartBoundsInBox = function(_, c, size, params)
		local r = {}
		for _, p in pieces(params) do
			if touche(c, size, p.CFrame, p.Size) then table.insert(r, p) end
		end
		return r
	end
	local function balaie(c, size, dir, params, pas)
		local liste, n = {}, math.ceil(dir.Magnitude / pas)
		for _, p in pieces(params) do
			if not touche(c, size, p.CFrame, p.Size) then table.insert(liste, p) end
		end
		for i = 1, n do
			local at = setmetatable({ Position = c.Position + dir * (i / n), r = c.r, u = c.u, b = c.b }, C)
			for _, p in liste do
				if touche(at, size, p.CFrame, p.Size) then return p, at.Position end
			end
		end
		return nil, nil
	end
	W.workspace._v.Blockcast = function(_, c, size, dir, params)
		local p = balaie(c, size, dir, params, 0.1)
		return if p then { Instance = p } else nil
	end
	W.workspace._v.Raycast = function(_, from, dir, params) -- vers le bas seulement ; sols plats du banc
		local haut, bas = nil, from.Y + dir.Y
		for _, p in pieces(params) do
			local l = p.CFrame:PointToObjectSpace(vec(from.X, p.Position.Y, from.Z))
			local dessus = p.Position.Y + p.Size.Y / 2
			if math.abs(l.X) <= p.Size.X / 2 and math.abs(l.Z) <= p.Size.Z / 2 and dessus <= from.Y and dessus >= bas and (haut == nil or dessus > haut.Position.Y) then
				haut = { Instance = p, Position = vec(from.X, dessus, from.Z), Normal = vec(0, 1, 0), Material = p.Material or Enum.Material.Plastic }
			end
		end
		return haut
	end

	-- Modules : vraie source (SOURCES) ou bouchon.
	local shared = W.new("Folder", "Shared", W.storage)
	W.config = W.new("Folder", "Config", shared)
	W.net = W.new("Folder", "Net", shared)
	W.shared = shared
	W.services = W.new("Folder", "Services", game)
	local cache = {}
	function W.module(parent, name, value)
		return W.new("ModuleScript", name, parent, if type(value) == "string" then { Cle = value } else { Valeur = value })
	end
	local env
	function W.require(m)
		if cache[m] == nil then
			if m.Valeur ~= nil then
				cache[m] = m.Valeur
			else
				local source = assert(SOURCES[m.Cle], m.Cle)
				local tables = string.sub(m.Cle, 1, 14) == "shared/Config/" -- valeurs gelées : lues une fois pour tout le banc
				cache[m] = tables and LUS[source]
				if not cache[m] then
					local fn = assert(loadstring(source, m.Cle))
					setfenv(fn, setmetatable({ script = m }, { __index = env }))
					cache[m] = fn()
					if tables then LUS[source] = cache[m] end
				end
			end
		end
		return cache[m]
	end
	local function dis(prefixe)
		return function(...)
			local t = {}
			for i, v in { ... } do t[i] = tostring(v) end
			table.insert(W.journal, prefixe .. table.concat(t, " "))
		end
	end
	env = setmetatable({
		game = game,
		workspace = W.workspace,
		require = W.require,
		RaycastParams = { new = function() return {} end },
		OverlapParams = { new = function() return {} end },
		typeof = function(v) return if type(v) == "table" and getmetatable(v) == I then "Instance" else type(v) end,
		os = { clock = function() return NOW end, time = function() return 1 end },
		task = { spawn = function(f, ...) f(...) end, defer = function(f, ...) f(...) end },
		print = dis(""),
		warn = dis("WARN "),
	}, { __index = getfenv(1) })
	W.env = env
	return W
end
