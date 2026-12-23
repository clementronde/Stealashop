--!nocheck
-- Banc prendre, partie « mains » (L-989) : vrais CarryController et Carry/HandPath, image par image (60 images/s), réseau
-- simulé. Mains et tête : poses relevées le 22/12 dans les animations publiées (Grab 136776053617645, Place 119513490312822,
-- Rig_Player), en littéraux : le banc ne relit jamais le trajet du module.
local ON = PR_PASS ~= "off"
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

-- Vecteurs et repères (rotation en quaternion) ----------------------------------------------------------------------
local V3, CF = {}, {}
local function v(x, y, z)
	return setmetatable({ X = x, Y = y, Z = z }, V3)
end
V3.__index = function(a, k)
	if k == "Magnitude" then
		return math.sqrt(a.X * a.X + a.Y * a.Y + a.Z * a.Z)
	elseif k == "Dot" then
		return function(_, b) return a.X * b.X + a.Y * b.Y + a.Z * b.Z end
	elseif k == "Lerp" then
		return function(_, b, t) return a + (b - a) * t end
	end
	return nil
end
V3.__add = function(a, b) return v(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
V3.__sub = function(a, b) return v(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
V3.__unm = function(a) return v(-a.X, -a.Y, -a.Z) end
V3.__mul = function(a, b)
	if type(a) == "number" then a, b = b, a end
	return v(a.X * b, a.Y * b, a.Z * b)
end
V3.__div = function(a, b) return v(a.X / b, a.Y / b, a.Z / b) end
local function qmul(a, b)
	return {
		a[1] * b[1] - a[2] * b[2] - a[3] * b[3] - a[4] * b[4],
		a[1] * b[2] + a[2] * b[1] + a[3] * b[4] - a[4] * b[3],
		a[1] * b[3] - a[2] * b[4] + a[3] * b[1] + a[4] * b[2],
		a[1] * b[4] + a[2] * b[3] - a[3] * b[2] + a[4] * b[1],
	}
end
local function conj(q) return { q[1], -q[2], -q[3], -q[4] } end
local function turn(q, p)
	local r = qmul(qmul(q, { 0, p.X, p.Y, p.Z }), conj(q))
	return v(r[2], r[3], r[4])
end
local function cf(p, q) return setmetatable({ p = p, q = q }, CF) end
local ID = { 1, 0, 0, 0 }
local function slerp(a, b, t)
	local d = a[1] * b[1] + a[2] * b[2] + a[3] * b[3] + a[4] * b[4]
	local s = if d < 0 then -1 else 1
	d = math.min(math.abs(d), 1)
	local th = math.acos(d)
	local x, y = 1 - t, t
	if th > 1e-5 then
		x, y = math.sin((1 - t) * th) / math.sin(th), math.sin(t * th) / math.sin(th)
	end
	return { a[1] * x + b[1] * y * s, a[2] * x + b[2] * y * s, a[3] * x + b[3] * y * s, a[4] * x + b[4] * y * s }
end
CF.__index = function(c, k)
	if k == "Position" then return c.p
	elseif k == "Rotation" then return cf(v(0, 0, 0), c.q)
	elseif k == "LookVector" then return turn(c.q, v(0, 0, -1))
	elseif k == "XVector" then return turn(c.q, v(1, 0, 0))
	elseif k == "YVector" then return turn(c.q, v(0, 1, 0))
	elseif k == "ZVector" then return turn(c.q, v(0, 0, 1))
	elseif k == "Inverse" then return function(s) return cf(turn(conj(s.q), -s.p), conj(s.q)) end
	elseif k == "ToObjectSpace" then return function(s, o) return s:Inverse() * o end
	elseif k == "Lerp" then return function(s, o, t) return cf(s.p + (o.p - s.p) * t, slerp(s.q, o.q, t)) end
	end
	error("CFrame." .. tostring(k))
end
CF.__mul = function(a, b)
	if getmetatable(b) == V3 then return a.p + turn(a.q, b) end
	return cf(a.p + turn(a.q, b.p), qmul(a.q, b.q))
end
CF.__add = function(a, b) return cf(a.p + b, a.q) end
CF.__sub = function(a, b) return cf(a.p - b, a.q) end
local function at(x, y, z) return cf(v(x or 0, y or 0, z or 0), ID) end
local function yaw(a) return cf(v(0, 0, 0), { math.cos(a / 2), 0, math.sin(a / 2), 0 }) end
local function pitch(a) return cf(v(0, 0, 0), { math.cos(a / 2), math.sin(a / 2), 0, 0 }) end
local Vector3M = { new = v }
local CFrameM = { new = function(a, b, c) return if type(a) == "table" then cf(a, ID) else at(a, b, c) end, identity = at(), Angles = function(_, y) return yaw(y) end }
local function angle(a, b) -- degrés entre deux orientations
	local d = math.abs(a.q[1] * b.q[1] + a.q[2] * b.q[2] + a.q[3] * b.q[3] + a.q[4] * b.q[4])
	return math.deg(2 * math.acos(math.min(d, 1)))
end

-- Faux monde --------------------------------------------------------------------------------------------------------
local function signal()
	local s = { fns = {} }
	function s:Connect(fn)
		table.insert(self.fns, fn)
		return { Disconnect = function()
			local i = table.find(s.fns, fn)
			if i then table.remove(s.fns, i) end
		end }
	end
	function s:Fire(...)
		for _, f in table.clone(self.fns) do f(...) end
	end
	return s
end
local function sig(t, k)
	t[k] = t[k] or signal()
	return t[k]
end
local IS = { MeshPart = { "BasePart" }, Texture = { "Decal" }, BillboardGui = { "LayerCollector" } }
local tags, tagAdded, tagRemoved = {}, {}, {}
local world
local function inst(class, name, props)
	local data = { ClassName = class, Name = name }
	for k, x in props or {} do data[k] = x end
	local kids, attrs, changed = {}, {}, {}
	local api = { ChildAdded = signal(), DescendantAdded = signal() }
	local self
	function api:IsA(c) return c == class or c == "Instance" or table.find(IS[class] or {}, c) ~= nil end
	function api:FindFirstChild(n)
		for _, k in kids do if k.Name == n then return k end end
		return nil
	end
	function api:WaitForChild(n) return api.FindFirstChild(self, n) end
	function api:FindFirstChildOfClass(c)
		for _, k in kids do if k.ClassName == c then return k end end
		return nil
	end
	function api:GetChildren() return table.clone(kids) end
	function api:GetDescendants()
		local list = {}
		local function go(n) for _, k in n:GetChildren() do table.insert(list, k); go(k) end end
		go(self)
		return list
	end
	function api:IsDescendantOf(o)
		local n = self.Parent
		while n do if n == o then return true end; n = n.Parent end
		return false
	end
	function api:GetAttribute(a) return attrs[a] end
	function api:SetAttribute(a, x) attrs[a] = x; sig(changed, "@" .. a):Fire() end
	function api:GetAttributeChangedSignal(a) return sig(changed, "@" .. a) end
	function api:GetPropertyChangedSignal(p) return sig(changed, p) end
	function api:GetScale() return data.Scale or 1 end
	function api:UnequipTools() end
	function api:GetPivot() -- modèle : pivot en bas au centre de Corps
		return self.Corps.CFrame * at(0, -self.Corps.Size.Y / 2, 0)
	end
	function api:PivotTo(c) self.Corps.CFrame = c * at(0, self.Corps.Size.Y / 2, 0) end
	function api:Remove_(k) local i = table.find(kids, k); if i then table.remove(kids, i) end end
	function api:Add(k) k.Parent = self; return k end
	function api:Destroy()
		for _, k in table.clone(kids) do k:Destroy() end
		self.Parent = nil
	end
	function api:Clone()
		local copy = inst(class, data.Name, props)
		for k, x in data do if k ~= "Parent" and k ~= "LocalTransparencyModifier" then copy[k] = x end end
		if data.LocalTransparencyModifier then copy.LocalTransparencyModifier = 0 end
		for a, x in attrs do copy:SetAttribute(a, x) end
		for t, set in tags do if set[self] then set[copy] = true end end
		for _, k in kids do k:Clone().Parent = copy end
		return copy
	end
	self = setmetatable({}, {
		__index = function(_, k)
			if api[k] ~= nil then return api[k] end
			if k == "Position" then return self.CFrame.p end
			local x = data[k]
			if x ~= nil then return if k == "CFrame" and type(x) == "function" then x() else x end
			return api.FindFirstChild(self, k)
		end,
		__newindex = function(_, k, x)
			if k == "Parent" then
				local old = data.Parent
				if old == x then return end
				if old then old:Remove_(self) end
				data.Parent = x
				if x then
					x:Kid_(self)
				end
				return
			end
			if data[k] ~= x then
				data[k] = x
				if changed[k] then changed[k]:Fire() end
			end
		end,
	})
	function api:Kid_(k)
		table.insert(kids, k)
		api.ChildAdded:Fire(k)
		local up = self
		while up do up.DescendantAdded:Fire(k); up = up.Parent end
	end
	return self
end
world = inst("Workspace", "Workspace")
world.CurrentCamera = inst("Camera", "Camera", { CFrame = at(0, 8, 14) })
local function hasTag(i, t) return tags[t] ~= nil and tags[t][i] == true end
local function addTag(i, t)
	tags[t] = tags[t] or {}
	tags[t][i] = true
	sig(tagAdded, t):Fire(i)
end
local CollectionService = {
	GetInstanceAddedSignal = function(_, t) return sig(tagAdded, t) end,
	GetInstanceRemovedSignal = function(_, t) return sig(tagRemoved, t) end,
	GetTagged = function() return {} end,
	HasTag = function(_, i, t) return hasTag(i, t) end,
	GetTags = function(_, i)
		local list = {}
		for t in tags do if hasTag(i, t) then table.insert(list, t) end end
		return list
	end,
	RemoveTag = function(_, i, t) tags[t][i] = nil end,
}

-- Personnage et poses mesurées : { t, main x, main y, main z, tête y, tête z, regard y } (repère du torse, 60 % du rig R15).
local GRAB = {
	{ 0, 1.32, -0.25, -1.00, 1.66, -0.24, -0.10 }, { 0.033, 1.26, -0.28, -1.22, 1.58, -0.47, -0.16 }, { 0.067, 1.16, -0.33, -1.64, 1.38, -0.87, -0.25 },
	{ 0.1, 1.10, -0.36, -1.86, 1.27, -1.04, -0.29 }, { 0.133, 1.22, 0.39, -1.79, 1.43, -0.85, -0.25 }, { 0.167, 1.36, 1.50, -1.52, 1.63, -0.52, -0.17 },
	{ 0.2, 1.39, 2.25, -0.59, 1.81, -0.02, -0.05 }, { 0.233, 1.42, 2.64, 0.19, 1.80, 0.26, 0.03 }, { 0.3, 1.42, 1.75, -0.96, 0.93, -0.76, -0.12 },
	{ 0.4, 1.42, 2.38, -0.29, 1.55, -0.17, -0.02 }, { 0.6, 1.42, 2.40, 0.09, 1.55, 0.16, 0.03 },
}
local PLACE = {
	{ 0, 1.42, 2.40, 0.09, 1.55, 0.16, 0.03 }, { 0.067, 1.42, 2.59, 0.30, 1.75, 0.34, 0.07 }, { 0.1, 1.42, 2.04, -0.59, 1.75, 0, -0.04 },
	{ 0.133, 1.42, 1.10, -1.60, 1.63, -0.45, -0.17 }, { 0.167, 1.27, 0.16, -1.79, 1.43, -0.83, -0.25 }, { 0.2, 1.12, -0.48, -1.86, 1.20, -1.13, -0.31 },
	{ 0.3, 1.16, -0.65, -1.84, 0.93, -1.33, -0.39 }, { 0.433, 1.62, -0.28, -1.10, 1.60, -0.51, -0.17 }, { 0.9, 1.55, -0.78, -0.06, 1.67, 0, 0 },
}
local REST = { { 0, 1.5, -0.8, 0, 1.67, 0, 0 } }
local CARRY = { { 0, 1.41, 2.82, 0.07, 1.67, 0, 0 } }
local ROOT = at(30, 3, 40) * yaw(0.6) -- tourné : aucun axe du monde ne tombe juste par hasard
local pose, poseT = REST, 0
local function sample()
	local a, b = pose[1], pose[#pose]
	for i = 1, #pose - 1 do
		if poseT >= pose[i][1] and poseT <= pose[i + 1][1] then a, b = pose[i], pose[i + 1] end
	end
	if poseT >= pose[#pose][1] then a = b end
	local f = if b[1] > a[1] then (poseT - a[1]) / (b[1] - a[1]) else 0
	local out = {}
	for i = 2, 7 do out[i] = a[i] + (b[i] - a[i]) * f end
	return out
end
local me = inst("Player", "Moi", { UserId = 1, CharacterAdded = signal() })
local function newCharacter(hands)
	local c = inst("Model", "Perso")
	local function limb(name, size, fn) c:Add(inst("MeshPart", name, { Size = size, CFrame = fn, Transparency = 0 })) end
	limb("HumanoidRootPart", v(2, 2, 1), function() return ROOT end)
	limb("Head", v(1.159, 1.182, 1.161), function()
		local s = sample()
		return ROOT * at(0, s[5], s[6]) * pitch(math.asin(s[7]))
	end)
	if hands ~= false then
		limb("LeftHand", v(1, 0.3, 1), function() local s = sample(); return ROOT * at(-s[2], s[3], s[4]) end)
		limb("RightHand", v(1, 0.3, 1), function() local s = sample(); return ROOT * at(s[2], s[3], s[4]) end)
	end
	local animator = inst("Animator", "Animator", { AnimationPlayed = signal() })
	c:Add(inst("Humanoid", "Humanoid", { HipHeight = 2 })):Add(animator)
	c.Parent = world
	return c, animator
end
local function mid()
	local s = sample()
	return ROOT * v(0, s[3], s[4])
end

-- Faux AnimationController : même contrat que le vrai (AfterGrab, OnMarker, PlayPlayer), Grab au marqueur 0,233 s.
local markers, waiters, playing, grabDone, animator = {}, {}, nil, true, nil
local noLift = false
local MARKS = { Grab = { Lift = 0.1, Grab = 0.233 }, Place = { Lower = 0.067, Release = 0.2 } }
local anim = { SetCarrying = function() end }
function anim.OnMarker(a, m, fn) markers[a .. m] = fn; return function() end end
local function grabReached()
	if not grabDone then
		grabDone = true
		local list = waiters
		waiters = {}
		for _, f in list do f(true) end
	end
end
function anim.AfterGrab(fn)
	if grabDone then fn(false); return false end
	table.insert(waiters, fn)
	return true
end
local plays = {}
function anim.PlayPlayer(name)
	table.insert(plays, name)
	local track = { IsPlaying = true, TimePosition = 0, Animation = { Name = name }, Length = if name == "Grab" then 0.6 else 0.9 }
	playing = track
	if name == "Grab" then grabDone = false end
	pose, poseT = if name == "Grab" then GRAB else PLACE, 0
	animator.AnimationPlayed:Fire(track)
	return track
end

-- Modules -----------------------------------------------------------------------------------------------------------
local RS = inst("ReplicatedStorage", "ReplicatedStorage")
local function yes() return true end
local function no() return false end
local frame, prompts = signal(), signal()
local services = {
	Players = { LocalPlayer = me, GetPlayers = function() return { me } end, GetPlayerFromCharacter = function(_, c) return if c == me.Character then me else nil end },
	CollectionService = CollectionService, ReplicatedStorage = RS, Workspace = world,
	RunService = { IsStudio = no, IsServer = no, IsClient = yes, IsRunning = yes, RenderStepped = frame, Heartbeat = signal() },
	ProximityPromptService = { PromptTriggered = prompts },
}
local fakeGame = { GameId = 10774974820, PlaceId = 0, PrivateServerOwnerId = 0, PrivateServerId = "" }
function fakeGame:GetService(n) return assert(services[n], "service " .. n) end
local paths, cache, client, all = {}, {}, inst("Folder", "client"), {}
for path in SOURCES do table.insert(all, path) end
table.sort(all)
for _, path in all do
	local parts = string.split((string.gsub(path, "%.luau$", "")), "/")
	local node = if parts[1] == "shared" then RS else client
	if parts[1] == "shared" then parts[1] = "Shared" else table.remove(parts, 1) end
	for i, part in parts do
		local child = node:FindFirstChild(part)
		if child == nil then child = node:Add(inst(if i == #parts then "ModuleScript" else "Folder", part)) end
		node = child
	end
	paths[node] = path
end
-- 23/12 (L-1028) : attribut posé par le serveur avant l'arrivée des clients (Config/NewZoneItems ; vide = rien ne manque).
local newZones = RS.Shared.Config:FindFirstChild("NewZoneItems")
if newZones then newZones:SetAttribute("Missing", "") end
paths[client.Controllers:Add(inst("ModuleScript", "AnimationController"))] = "anim"
cache.anim = { anim }
local neutral = newproxy(true)
do
	local meta = getmetatable(neutral)
	local function same() return neutral end
	for _, name in { "__index", "__call", "__add", "__sub", "__mul", "__div", "__unm" } do meta[name] = same end
end
local clock, warnings = 100, {}
local function req(module)
	local path = assert(paths[module], "module inconnu")
	if cache[path] == nil then
		local exact = string.find(path, "^client") ~= nil
		local env = setmetatable({
			script = module, game = fakeGame, workspace = world, require = req,
			Color3 = neutral, Enum = neutral, Vector2 = neutral, UDim2 = neutral, UDim = neutral,
			Vector3 = if exact then Vector3M else neutral, CFrame = if exact then CFrameM else neutral,
			TweenInfo = neutral, ColorSequence = neutral, NumberSequence = neutral, NumberRange = neutral, Font = neutral,
			os = { clock = function() return clock end, time = os.time, date = os.date },
			warn = function(m) table.insert(warnings, m) end,
			task = { defer = function(f, ...) f(...) end, spawn = function(f, ...) f(...) end, delay = function() end, wait = function() end },
		}, { __index = getfenv() })
		local f = assert(loadstring(SOURCES[path], path))
		setfenv(f, env)
		cache[path] = { f() }
	end
	return cache[path][1]
end
local Features = req(RS.Shared.Config.Features)
check(Features.CarryInHands == ON and Features.CarryInHandsDev == ON, "0 interrupteur à la valeur de la passe")
me.Character, animator = newCharacter()
req(client.Controllers.CarryController).Start()

-- Une image : le temps avance, l'animation joue, ses marqueurs partent, puis le rendu.
local DT = 1 / 60
local function tick()
	clock += DT
	local track = playing
	if track then
		local before = track.TimePosition
		track.TimePosition += DT
		poseT = track.TimePosition
		for name, when in MARKS[track.Animation.Name] do
			if before < when and track.TimePosition >= when and not (noLift and (name == "Lift" or name == "Lower")) then
				if name == "Grab" then grabReached() end
				local fn = markers[track.Animation.Name .. name]
				if fn then fn() end
			end
		end
		if track.TimePosition >= track.Length then
			track.IsPlaying = false
			playing = nil
			pose, poseT = if me:GetAttribute("Carrying") then CARRY else REST, 0
		end
	end
	frame:Fire(DT)
end

-- Objets : `size` en studs ; pivot en bas au centre, face vers -Z.
local function item(name, size, cframe)
	local m = inst("Model", name, { Scale = 1 })
	m:Add(inst("MeshPart", "Corps", { Size = size, Transparency = 0, LocalTransparencyModifier = 0, CFrame = at() }))
	m:PivotTo(cframe)
	return m
end
local HOME = at(0, 0.841, 0) -- demi-tête 0,591 + HeadGap 0,25
local function carried(size)
	local m = inst("Model", "CarryVisual", { Scale = 1 })
	local weld = inst("Weld", "CarryWeld", { C0 = HOME, C1 = at(0, -size.Y / 2, 0) * yaw(math.pi), Part0 = me.Character.Head })
	local body = inst("MeshPart", "Corps", { Size = size, Transparency = 0, LocalTransparencyModifier = 0 })
	body.CFrame = function() return weld.Part0.CFrame * weld.C0 * weld.C1:Inverse() end
	weld.Part1 = body
	m:Add(body):Add(weld)
	return m, weld
end
local function shown(m) return m ~= nil and m.Parent ~= nil and m.Corps.LocalTransparencyModifier == 0 end
local function reset()
	for _ = 1, 90 do tick() end
	table.clear(plays)
end
local FRONT = ROOT * at(0, -0.36, -3.4) * yaw(math.pi) -- objet du rayon, à la hauteur des mains à Lift, face vers le joueur
local function inHead(m) -- l'objet traverse-t-il la tête ? (boîtes, repère du personnage, 0,1 stud toléré)
	local head = ROOT:ToObjectSpace(me.Character.Head.CFrame).Position
	local c, s = ROOT:ToObjectSpace(m.Corps.CFrame).Position, m.Corps.Size
	return math.abs(c.Y - head.Y) < s.Y / 2 + 0.591 - 0.1 and math.abs(c.Z - head.Z) < s.Z / 2 + 0.58 - 0.1 and math.abs(c.X) < s.X / 2 + 0.58 - 0.1
end

-- Prise : Triggered à t = 0, le serveur répond `lag` s plus tard (objet retiré, visuel et Carrying dans la même image).
local function grab(o)
	local size = o.size or v(1.4, 1.6, 1.4)
	local src = item("ITM", size, o.from or FRONT)
	addTag(src, o.tag or "ShelfItem")
	src.Parent = world
	local prompt = src.Corps:Add(inst("ProximityPrompt", "GrabPrompt"))
	prompts:Fire(prompt)
	anim.PlayPlayer("Grab")
	local log = { gone = 0, head = 0, track = 0, spin = 0, jump = 0, early = 0, ahead = 0 }
	local t, visual, weld, last, lastRot = 0, nil, nil, src:GetPivot(), nil
	for _ = 1, 48 do
		t += DT
		if visual == nil and o.lag and t >= o.lag then
			src:Destroy()
			visual, weld = carried(size)
			if o.attributeFirst then
				me:SetAttribute("Carrying", "Common")
				visual.Parent = me.Character
			else
				visual.Parent = me.Character
				me:SetAttribute("Carrying", "Common")
			end
		end
		tick()
		if o.each then o.each(t, visual, weld) end
		if visual and visual.Parent == nil then break end
		local m = if visual then visual else src
		if not shown(m) then log.gone += 1 end
		local pivot = m:GetPivot()
		if t < 0.045 and (pivot.p - FRONT.p).Magnitude > 1e-6 then log.early += 1 end
		if playing and playing.TimePosition > 0.12 and playing.TimePosition < 0.21 and visual then
			-- Hauteur et côté : exactement le milieu des mains (objet pris à leur hauteur). Devant : profondeur / 2 + 0,18 (Clément, 22/12).
			local gap = ROOT:ToObjectSpace(at()).Rotation * (pivot.p - mid())
			log.track = math.max(log.track, math.abs(gap.Y), math.abs(gap.X), math.abs(-gap.Z - (o.push or 0.88)))
			log.ahead = math.max(log.ahead, -gap.Z)
			if lastRot then log.spin = math.max(log.spin, angle(pivot, lastRot)) end
			lastRot = pivot
		end
		if visual and inHead(m) then log.head += 1 end
		log.jump = math.max(log.jump, (pivot.p - last.p).Magnitude)
		last = pivot
	end
	log.visual, log.weld, log.src = visual, weld, src
	return log
end
local function finish(log)
	if log.visual then log.visual:Destroy() end
	if log.src.Parent then log.src:Destroy() end
	me:SetAttribute("Carrying", nil)
	reset()
end
local function home(log) return (log.weld.C0.p - HOME.p).Magnitude < 1e-9 and angle(log.weld.C0, HOME) < 1e-6 end

if not ON then
	local log = grab({ lag = 0.05 })
	check(log.gone >= 9 and log.gone <= 12, `C1 coupé : caché de la réponse à Grab, comme avant ({log.gone} images)`)
	check(home(log) and shown(log.visual), "C2 coupé : soudure du serveur jamais touchée, visible après Grab")
	finish(log)
	local touched = false
	log = grab({ lag = 0.05, each = function(_, _, w) if w and (w.C0.p - HOME.p).Magnitude > 0 then touched = true end end })
	check(not touched, "C3 coupé : C0 inchangé à chaque image")
	finish(log)
	prompts:Fire(inst("ProximityPrompt", "DisplayHeldPrompt"))
	check(#plays == 0, "C4 coupé : aucun geste Place ajouté à l'invite Display")
else
	for _, lag in { 0.02, 0.05, 0.08 } do
		local log = grab({ lag = lag })
		check(log.gone == 0, `G1 réponse {lag} s : visible à chaque image ({log.gone} sans)`)
		check(log.early == 0, `G2 réponse {lag} s : à sa place avant l'approche`)
		check(log.track < 0.02, `G3 réponse {lag} s : le dessous suit le milieu des mains de Lift à Grab ({string.format("%.3f", log.track)})`)
		check(log.spin < 0.01, `G4 réponse {lag} s : ne tourne pas dans les mains ({string.format("%.3f", log.spin)}°)`)
		check(log.head == 0, `G5 réponse {lag} s : ne traverse pas la tête ({log.head} images)`)
		check(home(log), `G6 réponse {lag} s : soudure du serveur rendue exactement`)
		finish(log)
	end
	for _, lag in { 0.15, 0.2, 0.3 } do
		local log = grab({ lag = lag })
		check(log.gone == 0 and log.early == 0, `G7 réseau lent {lag} s : visible à chaque image, à sa place au départ`)
		check(log.jump < 1.6, `G8 réseau lent {lag} s : pas de saut (au plus {string.format("%.2f", log.jump)} stud par image)`)
		check(log.head == 0, `G9 réseau lent {lag} s : ne traverse pas la tête ({log.head} images)`)
		check(home(log), `G10 réseau lent {lag} s : soudure du serveur rendue`)
		finish(log)
	end
	local log = grab({ lag = 0.05, attributeFirst = true })
	check(log.gone == 0 and home(log), "G11 Carrying avant le visuel : visible, soudure rendue")
	finish(log)
	log = grab({ size = v(1, 1, 0.2), lag = 0.05, push = 0.28 })
	check(log.track < 0.02 and log.gone == 0, `G12a objet mince (0,2 stud) : au milieu des mains, avancée {string.format("%.2f", log.ahead)}`)
	finish(log)
	log = grab({ size = v(1.4, 1.6, 3), lag = 0.05, push = 1.68 })
	check(log.head == 0 and log.gone == 0 and log.track < 0.02, `G12 objet profond de 3 studs : passe devant le visage sans la traverser ({log.head} images)`)
	finish(log)
	log = grab({ size = v(60, 60, 60), lag = 0.05 })
	check(log.gone == 0 and home(log), "G13 objet énorme (60 studs) : visible, soudure rendue")
	finish(log)
	log = grab({ from = FRONT * yaw(1), lag = 0.05 })
	check(log.spin < 0.01 and home(log), "G14 objet pris de biais : ne tourne pas entre Lift et Grab")
	finish(log)
	for _, tag in { "DisplayItem", "FloorItem", "CarriedItem" } do
		log = grab({ tag = tag, lag = 0.05 })
		check(log.gone == 0 and log.track < 0.02, `G15 pris d'un modèle {tag} : même trajet`)
		finish(log)
	end
	log = grab({})
	check(log.gone == 0 and (log.src:GetPivot().p - FRONT.p).Magnitude == 0, "G16 prise refusée : l'objet n'a jamais bougé")
	finish(log)
	log = grab({ tag = "Autre", lag = 0.05 })
	check(log.gone >= 9 and home(log), "G17 place de départ inconnue : caché jusqu'à Grab, comme avant")
	finish(log)
	noLift = true
	log = grab({ lag = 0.02 })
	check(log.gone >= 3 and shown(log.visual) and home(log), `G18 marqueur Lift absent : caché jusqu'à Grab, puis visible ({log.gone} images)`)
	finish(log)
	noLift = false
	world.CurrentCamera.CFrame = ROOT * at(0, 1.7, 0)
	log = grab({ lag = 0.05 })
	check(log.gone >= 9 and home(log), "G19 première personne : comme avant")
	finish(log)
	world.CurrentCamera.CFrame = at(0, 8, 14)
	log = grab({ lag = 0.05, each = function(t, vis)
		if t > 0.15 and t < 0.17 then vis:Destroy(); me:SetAttribute("Carrying", nil) end
	end })
	tick()
	check(#frame.fns == 0, "G20 éjection pendant le geste : plus aucun travail par image")
	log.visual = nil
	finish(log)
	-- Mort et retour pendant le geste ; personnage sans mains R15.
	log = grab({ lag = 0.05, each = function(t)
		if t > 0.15 and t < 0.17 then
			me.Character.Parent = nil
			me.Character, animator = newCharacter(false)
			me.CharacterAdded:Fire(me.Character)
		end
	end })
	check(#frame.fns == 0 and home(log), "G21 mort pendant le geste : arrêté, soudure rendue")
	finish(log)
	log = grab({ lag = 0.05 })
	check(log.gone >= 9 and home(log), "G22 personnage sans LeftHand ni RightHand : comme avant")
	finish(log)
	me.Character.Parent = nil
	me.Character, animator = newCharacter()
	me.CharacterAdded:Fire(me.Character)

	-- Pose : l'objet tenu en main disparaît quand l'objet posé arrive.
	local SPOT = ROOT * at(0.5, -2, -3) * yaw(2)
	local function put(o)
		local size, spot = o.size or v(1.4, 1.6, 1.4), o.spot or SPOT
		local tool = me.Character:Add(inst("Tool", "Objet"))
		tool:SetAttribute("HeldItemUid", "u1")
		me:SetAttribute("HeldItem", "u1")
		local held = item("HeldItem", size, at())
		held.Corps.CFrame = function() return ROOT * at(1.4, 0, -1) end
		if not o.unseen then tool:Add(held) end -- unseen : objet tenu introuvable, la copie part du trajet lui-même
		if o.prompt then prompts:Fire(inst("ProximityPrompt", "DisplayHeldPrompt")) else anim.PlayPlayer("Place") end
		local out = { none = 0, twice = 0, early = 0, spin = 0, ghosts = 0, real = nil, off = 0 }
		local t, rot = 0, nil
		for _ = 1, 30 do
			t += DT
			if out.real == nil and o.lag and t >= o.lag then
				tool:Destroy()
				me:SetAttribute("HeldItem", nil)
				local m = item("FloorItem", size, spot)
				m:SetAttribute("ItemUid", o.uid or "u1")
				m:SetAttribute("OwnerUserId", 1)
				m.Corps:Add(inst("ProximityPrompt", "P"))
				m.Parent = world
				out.real = m
				addTag(m, o.tag or "FloorItem")
			end
			tick()
			if o.each then o.each(t, out.real) end
			local ghost = world:FindFirstChild("PlaceGhost")
			if ghost then
				out.ghosts += 1
				for name, set in tags do if set[ghost] then out.tagged = name end end
				if ghost.Corps:FindFirstChild("P") then out.prompt = true end
				if playing and playing.TimePosition > 0.15 and playing.TimePosition < 0.2 then
					if rot then out.spin = math.max(out.spin, angle(ghost:GetPivot(), rot)) end
					rot = ghost:GetPivot()
				end
			end
			local seen = (if shown(ghost) then 1 else 0) + (if shown(out.real) then 1 else 0) + (if tool.Parent then 1 else 0)
			if seen == 0 then out.none += 1 elseif seen > 1 then out.twice += 1 end
			if shown(out.real) and playing and playing.TimePosition < 0.2 - 1e-6 then out.early += 1 end
			out.last = if ghost then ghost:GetPivot() else out.last
		end
		if tool.Parent then tool:Destroy() end
		me:SetAttribute("HeldItem", nil)
		return out
	end
	local function clean(out)
		check(world:FindFirstChild("PlaceGhost") == nil and #frame.fns == 0, "P0 rien ne reste dans Workspace, plus de travail par image")
		if out.real and out.real.Parent then out.real:Destroy() end
		reset()
	end
	for _, tag in { "FloorItem", "DisplayItem" } do
		local out = put({ lag = 0.04, tag = tag })
		check(out.none == 0 and out.twice == 0, `P1 {tag} : un seul objet visible à chaque image ({out.none} vides, {out.twice} doubles)`)
		check(out.early == 0 and shown(out.real), `P2 {tag} : l'objet posé ne se montre qu'à Release`)
		check(out.ghosts >= 8 and out.tagged == nil and not out.prompt, `P3 {tag} : copie sans tag ni invite ({out.ghosts} images)`)
		check(out.spin < 0.01, `P4 {tag} : ne tourne pas en descendant`)
		check((out.last.p - SPOT.p).Magnitude < 1.2, `P5 {tag} : la copie finit à la place de l'objet ({string.format("%.2f", (out.last.p - SPOT.p).Magnitude)})`)
		clean(out)
	end
	local out = put({ lag = 0.15 })
	check(out.none == 0 and out.early == 0, "P6 réseau lent 0,15 s : jamais de vide")
	clean(out)
	out = put({ lag = 0.3 })
	check(out.none == 0 and out.ghosts == 0 and shown(out.real), "P7 réponse après Release : montré tout de suite, sans copie")
	clean(out)
	out = put({})
	check(out.none == 0 and out.ghosts == 0, "P8 pose refusée : l'objet reste en main")
	clean(out)
	out = put({ lag = 0.04, uid = "autre" })
	check(out.ghosts == 0 and shown(out.real), "P9 échange de place, autre objet : pas touché")
	clean(out)
	out = put({ lag = 0.04, each = function(t, real) if t > 0.1 and real then real:Destroy() end end })
	check(world:FindFirstChild("PlaceGhost") == nil, "P10 objet posé retiré pendant le geste : copie détruite")
	clean(out)
	out = put({ lag = 0.04, each = function(t) if t > 0.1 and t < 0.12 then
		me.Character.Parent = nil
		me.Character, animator = newCharacter()
		me.CharacterAdded:Fire(me.Character)
	end end })
	check(world:FindFirstChild("PlaceGhost") == nil and shown(out.real), "P11 mort pendant la pose : copie détruite, objet montré")
	clean(out)
	out = put({ lag = 0.04, prompt = true })
	check(plays[1] == "Place" and out.ghosts >= 8, "P12 invite Display : le geste Place se joue, même trajet")
	clean(out)

	-- Trajet de Clément, image par image : { profondeur, { devant le joueur, au-dessus des pieds }, … }, studs. Objet de 2,2 studs de haut
	-- sur le présentoir de son film. Tableaux sortis de reference.py (ses chiffres et son fichier, jamais notre code).
	local REF_PRISE = { -- images [3, 5, 6, 8, 10, 12, 13, 14, 15, 17, 20, 24, 30]
		{ 0.2, { 2.50, 1.16 }, { 2.19, 1.17 }, { 2.14, 1.16 }, { 2.07, 2.17 }, { 1.80, 3.50 }, { 0.87, 4.93 }, { 0.48, 5.36 }, { 0.10, 5.64 }, { 0.17, 5.42 }, { 0.58, 4.98 }, { 0.64, 4.97 }, { 0.19, 5.39 }, { 0.00, 5.39 } },
		{ 1.4, { 2.50, 1.16 }, { 2.59, 1.17 }, { 2.74, 1.16 }, { 2.67, 2.17 }, { 2.40, 3.50 }, { 1.47, 4.93 }, { 1.08, 5.36 }, { 0.70, 5.64 }, { 0.44, 5.42 }, { 0.58, 4.98 }, { 0.64, 4.97 }, { 0.19, 5.39 }, { 0.00, 5.39 } },
		{ 3, { 2.50, 1.16 }, { 3.12, 1.17 }, { 3.54, 1.16 }, { 3.47, 2.17 }, { 3.20, 3.50 }, { 2.27, 4.93 }, { 1.88, 5.36 }, { 1.50, 5.64 }, { 0.80, 5.42 }, { 0.58, 4.98 }, { 0.64, 4.97 }, { 0.19, 5.39 }, { 0.00, 5.39 } },
		{ 5, { 2.50, 1.16 }, { 3.79, 1.17 }, { 4.54, 1.16 }, { 4.47, 2.17 }, { 4.20, 3.50 }, { 3.27, 4.93 }, { 2.88, 5.36 }, { 2.50, 5.64 }, { 1.75, 5.42 }, { 0.58, 4.98 }, { 0.64, 4.97 }, { 0.19, 5.39 }, { 0.00, 5.39 } },
		{ 7, { 2.50, 1.16 }, { 4.45, 1.17 }, { 5.54, 1.16 }, { 5.47, 2.17 }, { 5.20, 3.50 }, { 4.27, 4.93 }, { 3.88, 5.36 }, { 3.50, 5.64 }, { 2.76, 5.42 }, { 1.27, 4.98 }, { 0.64, 4.97 }, { 0.19, 5.39 }, { 0.00, 5.39 } },
		{ 10, { 2.50, 1.16 }, { 5.45, 1.17 }, { 7.04, 1.16 }, { 6.97, 2.17 }, { 6.70, 3.50 }, { 5.77, 4.93 }, { 5.38, 5.36 }, { 5.00, 5.64 }, { 4.26, 5.42 }, { 2.80, 4.98 }, { 0.64, 4.97 }, { 0.19, 5.39 }, { 0.00, 5.39 } },
		{ 14, { 2.50, 1.16 }, { 6.79, 1.17 }, { 9.04, 1.16 }, { 8.97, 2.17 }, { 8.70, 3.50 }, { 7.77, 4.93 }, { 7.38, 5.36 }, { 7.00, 5.64 }, { 6.27, 5.42 }, { 4.81, 4.98 }, { 1.83, 4.97 }, { 0.19, 5.39 }, { 0.00, 5.39 } },
		{ 20, { 2.50, 1.16 }, { 8.79, 1.17 }, { 12.04, 1.16 }, { 11.97, 2.17 }, { 11.70, 3.50 }, { 10.77, 4.93 }, { 10.38, 5.36 }, { 10.00, 5.64 }, { 9.27, 5.41 }, { 7.83, 4.98 }, { 4.86, 4.97 }, { 0.37, 5.39 }, { 0.00, 5.39 } },
		{ 25, { 2.50, 1.16 }, { 2.50, 1.16 }, { 2.50, 1.16 }, { 2.31, 1.70 }, { 2.01, 2.31 }, { 1.52, 2.96 }, { 1.28, 3.25 }, { 1.02, 3.55 }, { 1.00, 3.72 }, { 1.09, 3.96 }, { 0.76, 4.72 }, { 0.19, 5.39 }, { 0.00, 5.39 } },
	}
	local REF_POSE = { -- images [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]
		{ 0.2, { -0.03, 5.44 }, { 0.09, 5.49 }, { 0.03, 5.54 }, { -0.02, 5.59 }, { 0.42, 5.24 }, { 0.87, 4.74 }, { 1.38, 3.90 }, { 1.88, 3.18 }, { 1.98, 2.61 }, { 2.21, 1.75 }, { 2.37, 1.31 } },
		{ 1.4, { 0.30, 5.44 }, { 0.69, 5.49 }, { 0.63, 5.54 }, { 0.58, 5.59 }, { 1.02, 5.24 }, { 1.47, 4.74 }, { 1.98, 3.90 }, { 2.48, 3.18 }, { 2.58, 2.61 }, { 2.61, 1.75 }, { 2.57, 1.31 } },
		{ 3, { 0.75, 5.44 }, { 1.49, 5.49 }, { 1.43, 5.54 }, { 1.38, 5.59 }, { 1.82, 5.24 }, { 2.27, 4.74 }, { 2.78, 3.90 }, { 3.28, 3.18 }, { 3.38, 2.61 }, { 3.46, 1.33 }, { 3.31, 1.17 } },
		{ 5, { 0.80, 5.44 }, { 1.78, 5.49 }, { 2.43, 5.54 }, { 2.38, 5.59 }, { 2.82, 5.24 }, { 3.27, 4.74 }, { 3.78, 3.90 }, { 4.28, 3.18 }, { 4.38, 2.61 }, { 4.44, 1.33 }, { 4.11, 1.17 } },
		{ 7, { 0.79, 5.44 }, { 1.76, 5.49 }, { 2.74, 5.54 }, { 3.38, 5.59 }, { 3.82, 5.24 }, { 4.27, 4.74 }, { 4.78, 3.90 }, { 5.28, 3.18 }, { 5.38, 2.61 }, { 5.43, 1.33 }, { 4.91, 1.17 } },
		{ 10, { 0.78, 5.44 }, { 1.75, 5.49 }, { 2.71, 5.54 }, { 3.68, 5.59 }, { 5.13, 5.45 }, { 5.77, 5.26 }, { 6.28, 4.51 }, { 6.78, 3.32 }, { 6.88, 2.61 }, { 6.91, 1.33 }, { 6.11, 1.17 } },
		{ 14, { 0.78, 5.44 }, { 1.74, 5.49 }, { 2.70, 5.54 }, { 3.66, 5.59 }, { 5.04, 5.49 }, { 6.50, 5.47 }, { 8.08, 5.45 }, { 8.78, 4.83 }, { 8.88, 3.73 }, { 8.89, 1.37 }, { 7.72, 1.17 } },
		{ 20, { 0.77, 5.44 }, { 1.73, 5.49 }, { 2.68, 5.54 }, { 3.64, 5.59 }, { 4.97, 5.52 }, { 6.36, 5.51 }, { 7.86, 5.47 }, { 9.39, 5.45 }, { 10.59, 5.44 }, { 11.77, 5.45 }, { 11.61, 1.46 } },
		{ 25, { -0.01, 5.11 }, { 0.17, 4.83 }, { 0.35, 4.54 }, { 0.53, 4.26 }, { 0.71, 3.98 }, { 0.89, 3.70 }, { 1.07, 3.42 }, { 1.25, 3.13 }, { 1.43, 2.85 }, { 1.60, 2.57 }, { 1.78, 2.29 } },
	}
	local IMAGES = { REF_PRISE = { 3, 5, 6, 8, 10, 12, 13, 14, 15, 17, 20, 24, 30 }, REF_POSE = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 } }
	local STAND = ROOT * at(0, -1.84, -2.5) * yaw(math.pi)
	local function compare(what, row, images, seen) -- seen[image] : pivot vu à cette image
		local worst, where = 0, "?"
		for i, k in images do
			local p = seen[k] and ROOT:ToObjectSpace(seen[k]).p
			local gap = if p then math.max(math.abs(-p.Z - row[i + 1][1]), math.abs(p.Y + 3 - row[i + 1][2]), math.abs(p.X)) else 99
			if gap > worst then worst, where = gap, `image {k}` end
		end
		check(worst < 0.03, `{what}, profondeur {row[1]} : trajet de Clément à {#images} instants (écart {string.format("%.3f", worst)}, {where})`)
	end
	for _, row in REF_PRISE do
		local seen = {}
		local taken = grab({ size = v(1.4, 2.2, row[1]), from = STAND, lag = 0.01, each = function(t, m) seen[math.round(t * 60)] = m:GetPivot() end })
		compare("R1 prise", row, IMAGES.REF_PRISE, seen)
		check(taken.gone == 0 and home(taken), `R2 prise, profondeur {row[1]} : visible à chaque image, soudure rendue`)
		if row[1] <= 20 then check(taken.head == 0, `R3 prise, profondeur {row[1]} : ne traverse pas la tête ({taken.head} images)`) end
		finish(taken)
	end
	for _, row in REF_POSE do
		local seen, inside = {}, 0
		local placed = put({ size = v(1.4, 2.2, row[1]), spot = STAND, unseen = true, lag = 0.01, each = function(t)
			local ghost = world:FindFirstChild("PlaceGhost")
			if ghost then
				seen[math.round(t * 60)] = ghost:GetPivot()
				if inHead(ghost) then inside += 1 end
			end
		end })
		compare("R4 pose", row, IMAGES.REF_POSE, seen)
		check(placed.none == 0 and placed.twice == 0 and shown(placed.real), `R5 pose, profondeur {row[1]} : un seul objet visible à chaque image ({placed.none} vides, {placed.twice} doubles)`)
		if row[1] <= 20 then
			check(placed.early == 0 and inside == 0, `R6 pose, profondeur {row[1]} : montré à Release, ne traverse pas la tête ({inside} images)`)
		else
			check(placed.ghosts == 14 or placed.ghosts == 15, `R7 pose, profondeur {row[1]} : tout droit en 0,25 s, puis l'objet posé ({placed.ghosts} images de copie)`)
		end
		clean(placed)
	end
	-- Depuis la main (cas du jeu) : la copie rejoint le trajet sans traverser la tête. Réponse en 0,01 s (Studio) non exigée :
	-- une image touche encore la tête.
	for _, depth in { 1.4, 3, 7 } do
		for _, lag in { 0.03, 0.05, 0.08, 0.12, 0.15 } do
			local inside = 0
			local placed = put({ size = v(1.4, 2.2, depth), spot = STAND, lag = lag, each = function()
				local ghost = world:FindFirstChild("PlaceGhost")
				if ghost and inHead(ghost) then inside += 1 end
			end })
			check(placed.none == 0 and placed.early == 0 and inside == 0, `R10 pose depuis la main à {lag} s, profondeur {depth} : tête libre ({inside} images)`)
			clean(placed)
		end
	end
	-- Réseau lent, objets profonds : l'objet rejoint le même trajet sans disparaître ni traverser la tête.
	for _, depth in { 5, 14, 25 } do
		for _, lag in { 0.15, 0.3 } do
			local late = grab({ size = v(1.4, 2.2, depth), from = STAND, lag = lag })
			check(late.gone == 0 and home(late) and (depth > 20 or late.head == 0), `R8 prise à {lag} s, profondeur {depth} : visible, soudure rendue, tête libre ({late.gone}, {late.head})`)
			finish(late)
		end
	end
	-- Joueur 1,5 fois plus grand : l'objet recule quand même au-dessus de sa tête, jamais au travers.
	do
		local c = me.Character
		c.Humanoid.HipHeight = 3.5
		local tall = grab({ size = v(1.4, 2.2, 1.4), from = STAND, lag = 0.01 })
		check(tall.gone == 0 and home(tall), "R9 mains sous le seuil (grand joueur) : l'objet finit sur la tête à Grab")
		finish(tall)
		c.Humanoid.HipHeight = 2
	end
end
check(#warnings == 0, `Z aucune erreur signalée ({warnings[1] or "rien"})`)
print(`banc prendre mains : {checks} vérification(s), {fails} échec(s)`)
