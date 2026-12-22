-- Compléments du faux Roblox (fake.luau) : vecteurs et CFrame complets, rayons sur des boîtes, services et montage des
-- vrais modules (toute l'arborescence shared, services et contrôleurs donnés par run.sh).

---------------------------------------------------------------- Vector3
local V = getmetatable(Vector3.new(0, 0, 0))
local vec = Vector3.new
function V.Dot(a, b)
	return a.X * b.X + a.Y * b.Y + a.Z * b.Z
end
function V.FuzzyEq(a, b, eps)
	return math.abs(a.X - b.X) <= eps and math.abs(a.Y - b.Y) <= eps and math.abs(a.Z - b.Z) <= eps
end
V.__index = function(v, k)
	if k == "Magnitude" then
		return math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z)
	elseif k == "Unit" then
		return v / math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z)
	end
	return rawget(V, k)
end
V.__mul = function(a, b)
	if type(a) == "number" then
		return vec(a * b.X, a * b.Y, a * b.Z)
	elseif type(b) == "number" then
		return vec(a.X * b, a.Y * b, a.Z * b)
	end
	return vec(a.X * b.X, a.Y * b.Y, a.Z * b.Z)
end
V.__div = function(a, b)
	return vec(a.X / b, a.Y / b, a.Z / b)
end
V.__unm = function(a)
	return vec(-a.X, -a.Y, -a.Z)
end
Vector3.xAxis, Vector3.yAxis, Vector3.zAxis, Vector3.one = vec(1, 0, 0), vec(0, 1, 0), vec(0, 0, 1), vec(1, 1, 1)

---------------------------------------------------------------- CFrame (rotation par lignes)
local C = {}
C.__type = "CFrame"
local function cf(x, y, z, a, b, c, d, e, f, g, h, i)
	return setmetatable({ Position = vec(x, y, z), a = a, b = b, c = c, d = d, e = e, f = f, g = g, h = h, i = i }, C)
end
C.__index = function(m, k)
	if k == "RightVector" then
		return vec(m.a, m.d, m.g)
	elseif k == "UpVector" then
		return vec(m.b, m.e, m.h)
	elseif k == "LookVector" then
		return vec(-m.c, -m.f, -m.i)
	end
	return rawget(C, k)
end
function C.VectorToWorldSpace(m, v)
	return vec(m.a * v.X + m.b * v.Y + m.c * v.Z, m.d * v.X + m.e * v.Y + m.f * v.Z, m.g * v.X + m.h * v.Y + m.i * v.Z)
end
function C.VectorToObjectSpace(m, v)
	return vec(m.a * v.X + m.d * v.Y + m.g * v.Z, m.b * v.X + m.e * v.Y + m.h * v.Z, m.c * v.X + m.f * v.Y + m.i * v.Z)
end
function C.PointToWorldSpace(m, p)
	return m:VectorToWorldSpace(p) + m.Position
end
function C.PointToObjectSpace(m, p)
	return m:VectorToObjectSpace(p - m.Position)
end
C.__add = function(m, v)
	local p = m.Position + v
	return cf(p.X, p.Y, p.Z, m.a, m.b, m.c, m.d, m.e, m.f, m.g, m.h, m.i)
end
C.__mul = function(m, o)
	if getmetatable(o) == V then
		return m:PointToWorldSpace(o)
	end
	local p = m:PointToWorldSpace(o.Position)
	return cf(p.X, p.Y, p.Z,
		m.a * o.a + m.b * o.d + m.c * o.g, m.a * o.b + m.b * o.e + m.c * o.h, m.a * o.c + m.b * o.f + m.c * o.i,
		m.d * o.a + m.e * o.d + m.f * o.g, m.d * o.b + m.e * o.e + m.f * o.h, m.d * o.c + m.e * o.f + m.f * o.i,
		m.g * o.a + m.h * o.d + m.i * o.g, m.g * o.b + m.h * o.e + m.i * o.h, m.g * o.c + m.h * o.f + m.i * o.i)
end
function C.Inverse(m)
	local p = m:VectorToObjectSpace(-m.Position)
	return cf(p.X, p.Y, p.Z, m.a, m.d, m.g, m.b, m.e, m.h, m.c, m.f, m.i)
end
function C.ToObjectSpace(m, o)
	return m:Inverse() * o
end
CFrame.new = function(x, y, z)
	if type(x) == "table" then
		x, y, z = x.X, x.Y, x.Z
	end
	return cf(x or 0, y or 0, z or 0, 1, 0, 0, 0, 1, 0, 0, 0, 1)
end
CFrame.identity = CFrame.new(0, 0, 0)
CFrame.fromAxisAngle = function(axis, t)
	local u = axis.Unit
	local x, y, z = u.X, u.Y, u.Z
	local c, s = math.cos(t), math.sin(t)
	local k = 1 - c
	return cf(0, 0, 0, c + x * x * k, x * y * k - z * s, x * z * k + y * s, y * x * k + z * s, c + y * y * k, y * z * k - x * s, z * x * k - y * s, z * y * k + x * s, c + z * z * k)
end
CFrame.Angles = function(x, y, z)
	return CFrame.fromAxisAngle(vec(1, 0, 0), x) * CFrame.fromAxisAngle(vec(0, 1, 0), y) * CFrame.fromAxisAngle(vec(0, 0, 1), z)
end
CFrame.lookAt = function(from, to)
	local back = (from - to).Unit
	local right = vec(back.Z, 0, -back.X).Unit
	local up = vec(back.Y * right.Z - back.Z * right.Y, back.Z * right.X - back.X * right.Z, back.X * right.Y - back.Y * right.X)
	return cf(from.X, from.Y, from.Z, right.X, up.X, back.X, right.Y, up.Y, back.Y, right.Z, up.Z, back.Z)
end

---------------------------------------------------------------- instances
local MT = getmetatable(game)
local oldIndex, oldNewIndex = MT.__index, MT.__newindex
local More = {}
local serviceTable = {}
MT.__index = function(inst, key)
	if More[key] then
		return More[key]
	end
	local props = rawget(inst, "_props")
	if key == "CFrame" and props.CFrame == nil then
		return CFrame.new(oldIndex(inst, "Position") or Vector3.zero)
	elseif key == "Position" and props.CFrame ~= nil then
		return props.CFrame.Position
	elseif key == "AncestryChanged" or key == "PlayerRemoving" or key == "PlayerAdded" then
		props[key] = props[key] or newSignal()
		return props[key]
	end
	return oldIndex(inst, key)
end
function More:GetPivot()
	local props = rawget(self, "_props")
	if props.PivotFrame then
		return props.PivotFrame
	elseif self:IsA("BasePart") then
		return self.CFrame
	elseif props.Pivot then
		return CFrame.new(props.Pivot)
	end
	local part = props.PrimaryPart or self:FindFirstChildWhichIsA("BasePart", true)
	return if part then part.CFrame else CFrame.identity
end
function More:PivotTo(frame)
	rawget(self, "_props").PivotFrame = frame
end
function More:HasTag(tag)
	return rawget(self, "_tags")[tag] == true
end
function More:FindFirstAncestor(name)
	local a = self.Parent
	while a do
		if a.Name == name then
			return a
		end
		a = a.Parent
	end
	return nil
end
function More:GetBoundingBox()
	return CFrame.identity, vec(1e6, 1e6, 1e6)
end
function More:GetPropertyChangedSignal()
	return newSignal()
end
function More:GetAttributeChangedSignal()
	return newSignal()
end
function More:GetPlayers()
	local out = {}
	for _, child in rawget(self, "_children") do
		if rawget(child, "_class") == "Player" then
			table.insert(out, child)
		end
	end
	return out
end
function More:GetServerTimeNow()
	return simTime
end
function More:GetAttributes()
	return table.clone(rawget(self, "_attrs"))
end
function More:GetFullName()
	local names, a = {}, self
	while a and a ~= game do
		table.insert(names, 1, a.Name)
		a = a.Parent
	end
	return table.concat(names, ".")
end
local allTags = {}
local realAddTag = CollectionServiceStub.AddTag
CollectionServiceStub.AddTag = function(self, inst, tag)
	allTags[tag] = true
	return realAddTag(self, inst, tag)
end
CollectionServiceStub.GetAllTags = function()
	local out = {}
	for tag in allTags do
		table.insert(out, tag)
	end
	return out
end
Workspace.GlobalWind = Vector3.zero

---------------------------------------------------------------- énumérations et types de valeurs manquants
local function enumOf(kind, known)
	return setmetatable(known or {}, { __index = function(t, k)
		local v = kind .. "." .. k
		rawset(t, k, v)
		return v
	end })
end
for kind, known in Enum do
	enumOf(kind, known)
end
setmetatable(Enum, { __index = function(t, kind)
	local e = enumOf(kind)
	rawset(t, kind, e)
	return e
end })
local function bag(...)
	return { ... }
end
local any = setmetatable({}, { __index = function()
	return bag
end })
for _, name in { "NumberRange", "TweenInfo", "Font", "Rect", "PhysicalProperties", "BrickColor", "UDim", "UDim2", "ColorSequence", "ColorSequenceKeypoint", "NumberSequence", "NumberSequenceKeypoint", "Vector2", "DateTime" } do
	getfenv(1)[name] = any
end
local C3 = getmetatable(Color3.new(0, 0, 0))
C3.__index = function(_, k)
	return if k == "Lerp" then function(a) return a end elseif k == "ToHex" then function() return "ffffff" end else nil
end
Color3.fromHSV = Color3.new
Random = { new = function(seed)
	-- Suite reproductible : même graine, mêmes tirages.
	local state = seed or 7
	return {
		NextNumber = function(_, a, b)
			state = (state * 16807) % 2147483647
			local u = state / 2147483647
			return if a then a + (b - a) * u else u
		end,
		NextInteger = function(self, a, b)
			return math.floor(self:NextNumber(a, b + 1))
		end,
	}
end }
RaycastParams = { new = function()
	return { FilterDescendantsInstances = {}, RespectCanCollide = false }
end }

---------------------------------------------------------------- rayons
-- Boîtes orientées ; comme Roblox, un rayon qui part de l'intérieur d'une pièce ne la touche pas.
RAYS = 0
function More:Raycast(origin, direction, params)
	RAYS += 1
	local best, bestT, bestN = nil, 1, nil
	for _, part in ALL_PARTS() do
		if part.CanQuery == false or (params.RespectCanCollide and part.CanCollide == false) then
			continue
		end
		local out = false
		for _, root in params.FilterDescendantsInstances do
			out = out or part == root or part:IsDescendantOf(root)
		end
		if out then
			continue
		end
		local frame, half = part.CFrame, part.Size / 2
		local o, d = frame:PointToObjectSpace(origin), frame:VectorToObjectSpace(direction)
		local tIn, tOut, normal = -math.huge, math.huge, nil
		for _, k in { "X", "Y", "Z" } do
			if math.abs(d[k]) < 1e-12 then
				if math.abs(o[k]) > half[k] then
					tIn = math.huge
				end
			else
				local t1, t2 = (-half[k] - o[k]) / d[k], (half[k] - o[k]) / d[k]
				if t1 > t2 then
					t1, t2 = t2, t1
				end
				if t1 > tIn then
					tIn = t1
					normal = vec(if k == "X" then -math.sign(d.X) else 0, if k == "Y" then -math.sign(d.Y) else 0, if k == "Z" then -math.sign(d.Z) else 0)
				end
				tOut = math.min(tOut, t2)
			end
		end
		if tIn >= 0 and tIn <= tOut and tIn <= bestT then
			best, bestT, bestN = part, tIn, frame:VectorToWorldSpace(normal)
		end
	end
	if best == nil then
		return nil
	end
	return { Instance = best, Position = origin + direction * bestT, Normal = bestN }
end
local partList
function ALL_PARTS()
	if partList == nil then
		partList = {}
		for _, d in Workspace:GetDescendants() do
			if d:IsA("BasePart") then
				table.insert(partList, d)
			end
		end
	end
	return partList
end
function MAP_CHANGED()
	partList = nil
end

---------------------------------------------------------------- services
local StarterGui = newInstance("Folder", { Name = "StarterGui", Parent = game })
local ServerStorage = newInstance("Folder", { Name = "ServerStorage", Parent = game })
INPUT = { PreferredInput = Enum.PreferredInput.KeyboardAndMouse, TouchEnabled = false, KeyboardEnabled = true }
serviceTable = {
	Workspace = Workspace,
	ReplicatedStorage = ReplicatedStorage,
	Players = PlayersService,
	CollectionService = CollectionServiceStub,
	RunService = RunServiceStub,
	ProximityPromptService = ProximityPromptServiceStub,
	StarterGui = StarterGui,
	ServerStorage = ServerStorage,
	UserInputService = INPUT,
}
RunServiceStub.IsServer = function()
	return true
end
RunServiceStub.IsClient = function()
	return true
end
function More:GetService(name)
	return serviceTable[name] or setmetatable({}, { __index = function()
		return function() end
	end })
end
debug = { profilebegin = function() end, profileend = function() end, traceback = function()
	return ""
end }

---------------------------------------------------------------- modules
-- Monte SOURCES comme dans la place. stubs : [clé sans « .luau »] = valeur (« server/Services/CarryService » = {…}).
function mountAll(stubs)
	local roots = {
		shared = newInstance("Folder", { Name = "Shared", Parent = ReplicatedStorage }),
		server = newInstance("Folder", { Name = "Server", Parent = game }),
		client = newInstance("Folder", { Name = "Client", Parent = game }),
	}
	local folders = {}
	local function folderFor(path)
		if roots[path] then
			return roots[path]
		elseif folders[path] then
			return folders[path]
		end
		local up, name = string.match(path, "^(.+)/([^/]+)$")
		folders[path] = newInstance("Folder", { Name = name, Parent = folderFor(up) })
		return folders[path]
	end
	local modules = {}
	local function put(path, source)
		local dir, name = string.match(path, "^(.+)/([^/]+)$")
		modules[path] = moduleScript(folderFor(dir), name, source)
	end
	for key in SOURCES do
		local path = string.gsub(key, "%.luau$", "")
		if stubs[path] == nil then
			put(path, key)
		end
	end
	for path, value in stubs do
		put(path, { value = value })
	end
	return function(path)
		return requireModule(assert(modules[path], "module absent : " .. path))
	end
end
function logs(text, kind)
	local n = 0
	for _, line in LOG do
		if (kind == nil or line.kind == kind) and string.find(line.text, text, 1, true) then
			n += 1
		end
	end
	return n
end
function box(name, parent, x, y, z, sx, sy, sz, props)
	local p = newInstance("Part", { Name = name, CFrame = CFrame.new(x, y, z), Size = vec(sx, sy, sz), Anchored = true, CanCollide = true, CanQuery = true, CanTouch = false })
	for k, v in props or {} do
		p[k] = v
	end
	p.Parent = parent
	return p
end
