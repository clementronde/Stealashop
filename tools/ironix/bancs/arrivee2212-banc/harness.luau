-- Faux Roblox du banc arrivee2212 : maths (Vector2, Vector3, CFrame, UDim2), instances, horloge à images, caméra, animation
-- avec marqueurs, lancers de rayon sur des boîtes, services. Rien ici ne connaît la séquence testée.
NOW = 0
FRAME = 1 / 60
ERRORS = 0

-- Maths -------------------------------------------------------------------------------------------------
Vector2 = {}
Vector2.new = function(x, y) return { X = x, Y = y, __t = "Vector2" } end
local V3 = {}
V3.__index = function(v, k)
	if k == "Magnitude" then
		return math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z)
	elseif k == "Unit" then
		return v / v.Magnitude
	end
	return V3[k]
end
Vector3 = {}
function Vector3.new(x, y, z) return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0, __t = "Vector3" }, V3) end
V3.__add = function(a, b) return Vector3.new(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
V3.__sub = function(a, b) return Vector3.new(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
V3.__unm = function(a) return Vector3.new(-a.X, -a.Y, -a.Z) end
V3.__mul = function(a, b)
	if type(a) == "number" then a, b = b, a end
	return Vector3.new(a.X * b, a.Y * b, a.Z * b)
end
V3.__div = function(a, b) return Vector3.new(a.X / b, a.Y / b, a.Z / b) end
function V3.Dot(a, b) return a.X * b.X + a.Y * b.Y + a.Z * b.Z end
function V3.Cross(a, b) return Vector3.new(a.Y * b.Z - a.Z * b.Y, a.Z * b.X - a.X * b.Z, a.X * b.Y - a.Y * b.X) end
Vector3.zero = Vector3.new(0, 0, 0)
Vector3.yAxis = Vector3.new(0, 1, 0)

local CF = {}
local function frame(p, r, u, b) return setmetatable({ Position = p, R = r, U = u, B = b, __t = "CFrame" }, CF) end
CF.__index = function(c, k)
	if k == "LookVector" then return -c.B end
	return CF[k]
end
local function rotate(c, v) return c.R * v.X + c.U * v.Y + c.B * v.Z end
CF.__mul = function(a, b)
	if b.__t == "Vector3" then return a.Position + rotate(a, b) end
	return frame(a.Position + rotate(a, b.Position), rotate(a, b.R), rotate(a, b.U), rotate(a, b.B))
end
CF.__add = function(a, v) return frame(a.Position + v, a.R, a.U, a.B) end
CF.__sub = function(a, v) return frame(a.Position - v, a.R, a.U, a.B) end
function CF.PointToObjectSpace(c, p)
	local d = p - c.Position
	return Vector3.new(d:Dot(c.R), d:Dot(c.U), d:Dot(c.B))
end
function CF.Inverse(c)
	local r = Vector3.new(c.R.X, c.U.X, c.B.X)
	local u = Vector3.new(c.R.Y, c.U.Y, c.B.Y)
	local b = Vector3.new(c.R.Z, c.U.Z, c.B.Z)
	local out = frame(Vector3.zero, r, u, b)
	out.Position = -rotate(out, c.Position)
	return out
end
local X, Y, Z = Vector3.new(1, 0, 0), Vector3.new(0, 1, 0), Vector3.new(0, 0, 1)
CFrame = {}
function CFrame.new(x, y, z) return frame(if type(x) == "table" then x else Vector3.new(x, y, z), X, Y, Z) end
function CFrame.lookAt(eye, target)
	local b = (eye - target).Unit
	local r = Y:Cross(b).Unit
	return frame(eye, r, b:Cross(r), b)
end
function CFrame.Angles(_, a, _) return frame(Vector3.zero, Vector3.new(math.cos(a), 0, -math.sin(a)), Y, Vector3.new(math.sin(a), 0, math.cos(a))) end
UDim2 = {}
function UDim2.fromScale(x, y) return { X = { Scale = x, Offset = 0 }, Y = { Scale = y, Offset = 0 } } end

-- Horloge et fils ---------------------------------------------------------------------------------------
local TIMERS = {}
local function schedule(t, item) table.insert(TIMERS, { at = NOW + t, item = item }) end
local function run(item, ...)
	if type(item) == "thread" then
		local ok, err = coroutine.resume(item, ...)
		if not ok then
			ERRORS += 1
			print("ERREUR " .. tostring(err))
		end
	else
		item(...)
	end
end
fakeTask = {
	delay = function(t, fn, ...)
		local args = table.pack(...)
		schedule(t, function() run(coroutine.create(function() fn(table.unpack(args, 1, args.n)) end)) end)
	end,
	spawn = function(fn, ...) run(coroutine.create(fn), ...) end,
	wait = function(t)
		schedule(t or FRAME, coroutine.running())
		coroutine.yield()
	end,
}

-- Signaux et instances ----------------------------------------------------------------------------------
local function newSignal()
	local s = { links = {}, waiting = {}, __signal = true }
	function s:Connect(fn)
		local link = { fn = fn, on = true }
		table.insert(self.links, link)
		return { Disconnect = function() link.on = false end }
	end
	function s:Wait()
		table.insert(self.waiting, coroutine.running())
		return coroutine.yield()
	end
	function s:Fire(...)
		for _, link in table.clone(self.links) do
			if link.on then link.fn(...) end
		end
		local waiting = self.waiting
		self.waiting = {}
		for _, co in waiting do run(co, ...) end
	end
	return s
end
local BASE = {
	ScreenGui = "LayerCollector", BillboardGui = "LayerCollector", Frame = "GuiObject", TextLabel = "GuiObject", ImageLabel = "GuiObject",
	TextButton = "GuiButton", ImageButton = "GuiButton", GuiButton = "GuiObject", Texture = "Decal", Part = "BasePart", MeshPart = "BasePart",
	Accessory = "Accoutrement", Shirt = "Clothing", Pants = "Clothing", LocalScript = "LuaSourceContainer", Script = "LuaSourceContainer",
	ModuleScript = "LuaSourceContainer", PointLight = "Light",
}
local M = {}
local I = {}
I.__index = function(self, k)
	if k == "Parent" then return rawget(self, "_parent") end
	if M[k] then return M[k] end
	if k == "Position" and rawget(self, "CFrame") then return rawget(self, "CFrame").Position end
	for _, child in rawget(self, "_children") do
		if child.Name == k then return child end
	end
	return nil
end
I.__newindex = function(self, k, v)
	if k == "Parent" then
		local old = rawget(self, "_parent")
		if old then table.remove(old._children, table.find(old._children, self)) end
		rawset(self, "_parent", v)
		if v then table.insert(v._children, self) end
		return
	end
	rawset(self, k, v)
end
function node(class, name, parent, props)
	local o = setmetatable({ ClassName = class, Name = name, _children = {}, _attrs = {}, _tags = {} }, I)
	for k, v in props or {} do rawset(o, k, v) end
	if parent then o.Parent = parent end
	return o
end
function part(name, parent, cf, props)
	local o = node("Part", name, parent, { CFrame = cf, Size = Vector3.new(1, 1, 1), Transparency = 0, LocalTransparencyModifier = 0, CanCollide = true, CanQuery = true, CanTouch = true, Anchored = false })
	for k, v in props or {} do rawset(o, k, v) end
	return o
end
function M.IsA(self, c)
	local k = self.ClassName
	while k do
		if k == c then return true end
		k = BASE[k]
	end
	return c == "Instance"
end
function M.FindFirstChild(self, name)
	for _, child in self._children do
		if child.Name == name then return child end
	end
	return nil
end
function M.FindFirstChildOfClass(self, class)
	for _, child in self._children do
		if child.ClassName == class then return child end
	end
	return nil
end
function M.FindFirstChildWhichIsA(self, class, deep)
	for _, child in if deep then self:GetDescendants() else self._children do
		if child:IsA(class) then return child end
	end
	return nil
end
function M.FindFirstAncestorOfClass(self, class)
	local up = self.Parent
	while up do
		if up.ClassName == class then return up end
		up = up.Parent
	end
	return nil
end
function M.WaitForChild(self, name, timeout)
	local limit = NOW + (timeout or 1e9)
	while NOW < limit do
		local found = self:FindFirstChild(name)
		if found then return found end
		fakeTask.wait(0.1)
	end
	return nil
end
function M.GetChildren(self) return table.clone(self._children) end
function M.GetDescendants(self)
	local out = {}
	local function walk(o)
		for _, child in o._children do
			table.insert(out, child)
			walk(child)
		end
	end
	walk(self)
	return out
end
function M.IsDescendantOf(self, other)
	local up = self.Parent
	while up do
		if up == other then return true end
		up = up.Parent
	end
	return false
end
function M.Destroy(self)
	self.Parent = nil
	rawset(self, "Destroyed", true)
end
function M.SetAttribute(self, k, v)
	if self.OnAttribute then self.OnAttribute(k, v) end
	self._attrs[k] = v
end
function M.GetAttribute(self, k) return self._attrs[k] end
function M.Clone(self)
	if self.Archivable == false then return nil end
	local copy = node(self.ClassName, self.Name)
	for k, v in self do
		if k == "_attrs" or k == "_tags" then
			rawset(copy, k, table.clone(v))
		elseif k ~= "_children" and k ~= "_parent" and k ~= "ClassName" and k ~= "Name" then
			rawset(copy, k, if type(v) == "table" and v.__signal then newSignal() else v)
		end
	end
	for _, child in self._children do child:Clone().Parent = copy end
	return copy
end
function M.GetPivot(self) return self.HumanoidRootPart.CFrame end
function M.PivotTo(self, cf)
	if self.OnPivot then self.OnPivot(cf) end
	local move = cf * self.HumanoidRootPart.CFrame:Inverse()
	for _, inst in self:GetDescendants() do
		if inst:IsA("BasePart") then inst.CFrame = move * inst.CFrame end
	end
end

-- Animation : marqueurs lus sur LoadingBreak publiée (129456785758237, 22/12) : 4,6 s.
LENGTH = 4.6
MARKERS = {
	{ "Impact", 0.8 }, { "Impact", 1.6 }, { "Grab", 2.1 }, { "Release", 2.3333 }, { "Grab", 2.5 }, { "Release", 2.7333 }, { "Grab", 2.9 }, { "Release", 3.1667 },
}
local TRACKS = {}
function M.LoadAnimation(self, animation)
	assert(self.ClassName == "Animator" and self:IsDescendantOf(W.Workspace), "LoadAnimation hors du monde")
	local track = { Length = 0, TimePosition = 0, IsPlaying = false, Speed = 1, animation = animation, signals = {}, model = self:FindFirstAncestorOfClass("Model") }
	if not W.opts.animationStuck then
		fakeTask.delay(0.2, function() track.Length = LENGTH end)
	end
	function track:Play(_, _, speed) self.IsPlaying, self.Speed, self.PlayedAt = true, speed or 1, NOW end
	function track:AdjustSpeed(speed) self.Speed = speed end
	function track:GetMarkerReachedSignal(name)
		self.signals[name] = self.signals[name] or newSignal()
		return self.signals[name]
	end
	table.insert(TRACKS, track)
	W.track = track
	return track
end
-- Pose de la copie au temps t de l'animation : bassin qui recule de 1,62 stud entre 3,3 et 4,3 s, mains qui montent.
local function posed(track)
	local model, t = track.model, track.TimePosition
	local base = model.HumanoidRootPart.CFrame
	local back = if track.IsPlaying then 1.62 * math.clamp(t - 3.3, 0, 1) else 0
	model.LowerTorso.CFrame = base * CFrame.new(0, -1, back)
	model.LeftHand.CFrame = base * CFrame.new(-1, 0.3 * t, -2)
	model.RightHand.CFrame = base * CFrame.new(1, 0.2 * t, -2)
end
local function animate(dt)
	for _, track in TRACKS do
		if track.IsPlaying and not track.model.Destroyed then
			local before = track.TimePosition
			track.TimePosition = before + dt * track.Speed
			if track.TimePosition >= track.Length then track.IsPlaying = false end
			posed(track)
			for _, marker in if W.opts.noMarkers then {} else MARKERS do
				if marker[2] > before and marker[2] <= track.TimePosition and track.signals[marker[1]] then
					track.signals[marker[1]]:Fire()
				end
			end
		end
	end
end

-- Monde : boîtes alignées sur les axes ---------------------------------------------------------------------
local function excluded(inst, params)
	for _, root in params.FilterDescendantsInstances or {} do
		if inst == root or inst:IsDescendantOf(root) then return true end
	end
	return inst.CanQuery == false or (params.RespectCanCollide and not inst.CanCollide)
end
local function cast(origin, ray, radius, params)
	local best, bestT = nil, 1
	for _, inst in W.Workspace:GetDescendants() do
		if inst:IsA("BasePart") and not excluded(inst, params) then
			local t0, t1 = 0, 1
			for _, axis in { "X", "Y", "Z" } do
				local half = inst.Size[axis] / 2 + radius
				local o, d = origin[axis] - inst.Position[axis], ray[axis]
				if math.abs(d) < 1e-9 then
					if math.abs(o) > half then t0 = 2 end
				else
					local a, b = (-half - o) / d, (half - o) / d
					t0, t1 = math.max(t0, math.min(a, b)), math.min(t1, math.max(a, b))
				end
			end
			if t0 <= t1 and t0 < bestT then best, bestT = inst, t0 end
		end
	end
	return if best then { Instance = best, Position = origin + ray * bestT, Distance = ray.Magnitude * bestT } else nil
end

function M.WorldToViewportPoint(self, p)
	local q = self.CFrame:PointToObjectSpace(p)
	local s = self.ViewportSize.Y / 2 / math.tan(math.rad(self.FieldOfView / 2))
	return Vector3.new(self.ViewportSize.X / 2 + q.X / -q.Z * s, self.ViewportSize.Y / 2 - q.Y / -q.Z * s, -q.Z)
end

-- Avance le jeu : minuteurs, animations, puis rendu. `paused` : les images ne sont plus rendues (onglet réduit).
paused = false
function advance(seconds, each)
	local steps = math.floor(seconds / FRAME + 0.5)
	for _ = 1, steps do
		NOW += FRAME
		local due = true
		while due do
			due = false
			for index, timer in TIMERS do
				if timer.at <= NOW + 1e-9 then
					table.remove(TIMERS, index)
					run(timer.item)
					due = true
					break
				end
			end
		end
		if not paused then
			animate(FRAME)
			local binds = {}
			for name, bind in W.binds do table.insert(binds, bind) end
			table.sort(binds, function(a, b) return a.at < b.at end)
			for _, bind in binds do bind.fn(FRAME) end
		end
		if each then each() end
	end
end
function resetClock()
	NOW, ERRORS, paused = 0, 0, false
	table.clear(TIMERS)
	table.clear(TRACKS)
end
fakeCast, fakeSchedule, fakeSignal = cast, schedule, newSignal
