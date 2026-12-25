---------------------------------------------------------------- scenes2412 : compléments du faux Roblox d'a32
-- Ajouts à stubs.luau, ext29.luau et ext32.luau, pour Controllers/Cutscene et CutsceneService (L-982) : rotation interpolée et lue
-- (CFrame.Lerp, ToOrientation), Vector3 Min et Max, images de rendu (BindToRenderStep, par priorité), marche et caméra du joueur local
-- (comme le PlayerModule), projection d'un point, modèle remis à l'échelle, piste arrêtée sur une heure, chargement d'une rue,
-- services absents d'a32 (GuiService, ProximityPromptService, GeometryService), et photo de tout ce qui se voit chez un joueur.

math.randomseed(982) -- PlotService.PutOutside tire sa place au hasard : la même à chaque passe (trace)

for class, supers in {
	Decal = { "FaceInstance" },
	Texture = { "Decal", "FaceInstance" },
	Accessory = { "Accoutrement" },
	Shirt = { "Clothing" },
	SurfaceLight = { "Light" },
	WorldModel = { "WorldRoot", "Model", "PVInstance" },
	ViewportFrame = { "GuiObject", "GuiBase2d" },
	SurfaceGui = { "LayerCollector", "GuiBase2d" },
	Motor6D = { "JointInstance" },
	BallSocketConstraint = { "Constraint" },
	AnimationConstraint = { "Constraint" },
} do
	SUPER[class] = supers
end
DEFAULTS.Decal = function()
	return { Transparency = 0, Texture = "" }
end
DEFAULTS.Motor6D = function()
	return { Enabled = true, C0 = CFrame.identity, C1 = CFrame.identity }
end

do
	local base = DEFAULTS.BasePart
	DEFAULTS.BasePart = function()
		local props = base()
		props.CollisionGroup = "Default"
		return props
	end
end

V3Methods.Min = function(a, b)
	return v3(math.min(a.X, b.X), math.min(a.Y, b.Y), math.min(a.Z, b.Z))
end
V3Methods.Max = function(a, b)
	return v3(math.max(a.X, b.X), math.max(a.Y, b.Y), math.max(a.Z, b.Z))
end
NumberSequence.new = function(a, b)
	if type(a) == "table" then -- liste de points (fumée du film court)
		return setmetatable({ Keypoints = a }, { __type = "NumberSequence" })
	end
	local last = if b == nil then a else b
	return setmetatable({ Start = a, End = last, Keypoints = { { Time = 0, Value = a }, { Time = 1, Value = last } } }, { __type = "NumberSequence" })
end

do
	local base = CFMT.__index
	CFMT.__index = function(c, k)
		if k == "Lerp" then
			return function(self, other, t)
				-- le plus court chemin, à vitesse constante (comme Roblox)
				local r = (inverse(self).Rotation * other.Rotation).r
				local cos = math.clamp((r[1] + r[5] + r[9] - 1) / 2, -1, 1)
				local angle = math.acos(cos)
				local at = self.p + (other.p - self.p) * t
				if angle < 1e-9 then
					return cf(at, self.r)
				end
				local axis = v3(r[8] - r[6], r[3] - r[7], r[4] - r[2])
				if axis.Magnitude < 1e-6 then
					axis = v3(0, 1, 0)
				end
				return cf(at, mulRR(self.r, CFrame.fromAxisAngle(axis.Unit, angle * t).r))
			end
		elseif k == "VectorToWorldSpace" then
			return function(self, v)
				return self.Rotation * v
			end
		elseif k == "ToOrientation" then
			return function(self)
				local r = self.r
				return math.asin(math.clamp(-r[6], -1, 1)), math.atan2(r[3], r[9]), math.atan2(r[4], r[5])
			end
		end
		return base(c, k)
	end
end

Enum = setmetatable({ RenderPriority = { Input = { Value = 100 }, Camera = { Value = 200 } } }, getmetatable(Enum))

CollectionService.GetTags = function(_, inst)
	return Methods.GetTags(inst)
end

-- Personnage : direction de marche demandée, saut.
function Methods.Move(self, direction)
	rawset(self, "_move", direction)
end
function Methods.GetPlayingAnimationTracks()
	return {}
end
function Methods.GetScale(self)
	return rawget(self, "_props").ModelScale or 1
end
function Methods.ScaleTo(self, scale)
	local ratio = scale / self:GetScale()
	local pivot = self:GetPivot()
	for _, d in self:GetDescendants() do
		if d:IsA("BasePart") then
			local rel = pivot:ToObjectSpace(d.CFrame)
			d.Size = d.Size * ratio
			d.CFrame = pivot * (CFrame.new(rel.Position * ratio) * rel.Rotation)
		end
	end
	self.ModelScale = scale
end
function Methods.WorldToViewportPoint(self, p)
	local q = self.CFrame:PointToObjectSpace(p)
	local s = self.ViewportSize.Y / 2 / math.tan(math.rad(self.FieldOfView / 2))
	local at = Vector3.new(self.ViewportSize.X / 2 + q.X / -q.Z * s, self.ViewportSize.Y / 2 - q.Y / -q.Z * s, -q.Z)
	return at, at.Z > 0 and at.X >= 0 and at.X <= self.ViewportSize.X and at.Y >= 0 and at.Y <= self.ViewportSize.Y
end
-- Film court (homerun2512) : fumée émise ou effacée, et réseau du joueur local (s, à l'aller et au retour ; 0 partout ailleurs).
EMITS, CLEARS = {}, 0 -- { t, emitter, count, at }
function Methods.Emit(self, count)
	table.insert(EMITS, { t = now(), emitter = self, count = count, at = self.Parent.CFrame })
end
function Methods.Clear(self)
	CLEARS += 1
end
NET = { Up = 0, Down = 0 }
do
	local up, down = Methods.FireServer, Methods.FireClient
	function Methods.FireServer(self, ...)
		if NET.Up > 0 then
			taskLib.delay(NET.Up, up, self, ...)
		else
			up(self, ...)
		end
	end
	function Methods.FireClient(self, player, ...)
		if NET.Down > 0 and player == CLIENT_PLAYER then
			table.insert(REMOTE_LOG, { t = now(), name = self.Name, to = player, args = table.pack(...) })
			taskLib.delay(NET.Down, function(...)
				self.OnClientEvent:Fire(...)
			end, ...)
		else
			down(self, player, ...)
		end
	end
end
STREAMS = {} -- { t, player, position }
STREAM_WAIT = 0.2
function Methods.RequestStreamAroundAsync(self, position, timeout)
	table.insert(STREAMS, { t = now(), player = self, position = position })
	taskLib.wait(STREAM_WAIT)
end
Workspace.StreamingEnabled = true
CAMERA.CameraType = "Enum.CameraType.Custom"
CAMERA.FieldOfView = 70
CAMERA.ViewportSize = Vector2.new(1280, 720)

TRACKS = {} -- toutes les pistes chargées
-- Une piste garde l'heure qu'on lui donne ; PLAYING : la dernière piste jouée par chaque Animator.
do
	local load = Methods.LoadAnimation
	function Methods.LoadAnimation(self, animation)
		local track = load(self, animation)
		track.Animator = self
		table.insert(TRACKS, track)
		local play, stop = track.Play, track.Stop
		function track.Play(t, fade, weight, speed)
			t.Speed = speed or 1
			play(t)
			rawset(self, "_track", t)
		end
		function track.Stop(t, fade)
			stop(t)
			if rawget(self, "_track") == t then
				rawset(self, "_track", nil)
			end
		end
		return track
	end
end
function trackOf(model)
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local animator = if humanoid then humanoid:FindFirstChildOfClass("Animator") else nil
	return if animator then rawget(animator, "_track") else nil
end

-- Services du client en plus. Les sources qui les lisent sont préfixées par withServices.
GUI_SERVICE = { ReducedMotionEnabled = false, IsTenFootInterface = function() return false end }
PROMPTS = { Enabled = true }
FRAGMENTS = 0
local GEOMETRY = {
	FragmentAsync = function(_, part, sites)
		FRAGMENTS += 1
		taskLib.wait(1 / 60)
		local out = {}
		for index = 1, 4 do
			table.insert(out, { Instance = part:Clone(), Index = index })
		end
		return out
	end,
}
BANC_SERVICES = { GuiService = GUI_SERVICE, ProximityPromptService = PROMPTS, GeometryService = GEOMETRY, UserInputService = { TouchEnabled = false, KeyboardEnabled = true } }
function withServices(key)
	assert(SOURCES[key], key)
	SOURCES[key] = "local vraiJeu = game\nlocal game = { GetService = function(_, name) return BANC_SERVICES[name] or vraiJeu:GetService(name) end }\n" .. SOURCES[key]
end

-- Images de rendu du joueur local : ce qui est lié, dans l'ordre des priorités, avec sa marche (100) et sa caméra (200) à lui.
BINDS = {}
INPUT = Vector3.zero -- touche tenue
local PLAYER_MODULE = {
	{ at = 100, fn = function(humanoid)
		humanoid:Move(INPUT)
	end },
	{ at = 200, fn = function(_, root)
		if CAMERA.CameraType == "Enum.CameraType.Custom" then
			CAMERA.CFrame = CFrame.lookAt(root.Position + Vector3.new(0, 6, 12), root.Position)
		end
	end },
}
function renderStep(dt)
	local player = CLIENT_PLAYER
	local character = if player then player.Character else nil
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local list = {}
	if humanoid and root then
		for _, own in PLAYER_MODULE do
			table.insert(list, { at = own.at, fn = function() own.fn(humanoid, root) end })
		end
	end
	for name, bind in BINDS do
		table.insert(list, { at = bind.at, name = name, fn = bind.fn })
	end
	table.sort(list, function(a, b)
		return a.at < b.at
	end)
	for _, bind in list do
		if bind.name == nil or BINDS[bind.name] then
			taskLib.spawn(bind.fn, dt)
		end
	end
	local move = if humanoid then rawget(humanoid, "_move") else nil
	if move and move.Magnitude > 0 and humanoid.Health > 0 and root.Parent then
		character:PivotTo(character:GetPivot() + move * humanoid.WalkSpeed * dt)
	end
end
function bindRender(run)
	run.BindToRenderStep = function(_, name, at, fn)
		assert(type(at) == "number", "priorité de rendu")
		BINDS[name] = { at = at, fn = fn }
	end
	run.UnbindFromRenderStep = function(_, name)
		BINDS[name] = nil
	end
end

-- Photo de tout ce qui se voit et se règle chez ce joueur : propriétés d'affichage de chaque chose, caméra, HUD, invites, liaisons.
local WATCHED = { "LocalTransparencyModifier", "Transparency", "Enabled", "Visible", "Brightness", "DisplayDistanceType", "Archivable", "CollisionGroup" }
function photo()
	local shot = { things = {}, count = 0 }
	for _, root in { Workspace, CLIENT_PLAYER:FindFirstChild("PlayerGui") } do
		for _, d in root:GetDescendants() do
			local values = {}
			for _, key in WATCHED do
				values[key] = rawget(d, "_props")[key]
			end
			shot.things[d] = values
			shot.count += 1
		end
	end
	shot.camera = { CAMERA.CameraType, CAMERA.FieldOfView, CAMERA:GetAttribute("UnboxFovBase") }
	shot.prompts = PROMPTS.Enabled
	shot.binds = {}
	for name in BINDS do
		table.insert(shot.binds, name)
	end
	table.sort(shot.binds)
	return shot
end
-- Les différences entre deux photos, en texte ("" : identique). `skip(instance)` : à ne pas regarder.
function compare(before, after, skip)
	local out = {}
	local function say(text)
		if #out < 6 then
			table.insert(out, text)
		end
	end
	for thing, values in before.things do
		local now2 = after.things[thing]
		if skip and skip(thing) then
			continue
		elseif now2 == nil then
			say(`disparu : {thing:GetFullName()}`)
			continue
		end
		for _, key in WATCHED do
			if values[key] ~= now2[key] then
				say(`{thing:GetFullName()}.{key} : {tostring(values[key])} -> {tostring(now2[key])}`)
			end
		end
	end
	for thing in after.things do
		if before.things[thing] == nil and not (skip and skip(thing)) then
			say(`en trop : {thing:GetFullName()}`)
		end
	end
	for index = 1, 3 do
		if before.camera[index] ~= after.camera[index] then
			say(`caméra : {tostring(before.camera[index])} -> {tostring(after.camera[index])}`)
		end
	end
	if before.prompts ~= after.prompts then
		say("invites pas rendues")
	end
	if table.concat(before.binds, ",") ~= table.concat(after.binds, ",") then
		say(`liaisons : {table.concat(after.binds, ",")}`)
	end
	return table.concat(out, " ; ")
end
