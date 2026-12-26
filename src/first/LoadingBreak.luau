--!strict
-- LoadingBreak (L-1004, Clément et Cantin 22/12 ; Features.LoadingBreak / LoadingBreakDev) : l'arrivée dans le jeu, jouée par
-- LoadingScreen (même dossier) par-dessus la fin de son vrai déroulé. Note de Clément, qui fait foi :
-- docs/claude/notes/2026-12-22_arrivee_casse_chargement.md. Valeurs : LoadingConfig.Break.
--   À chaque visite (Clément 26/12 ; avant, la première seulement) : à 90 %, une copie LOCALE de l'avatar
--     du joueur joue LoadingBreak derrière l'écran, qui se casse comme une vitre (Root/Shards de Clément) : aux Impact, aux Grab
--     et aux Release de l'animation, comptés dans l'ordre ; puis les derniers morceaux tombent, la caméra fait un demi-tour et
--     le vrai personnage reprend la place de la copie.
--   Quelque chose qui n'est pas prêt PrepareWait s après 90 % (avatar, zone, vitre…) : à 100 %, seulement le demi-tour, sur le
--     vrai personnage, pendant le fondu de l'écran.
--   Attribut LoadingBreakSeen du Player absent (ArrivalService n'a pas répondu) ou ReducedMotionEnabled : rien, l'écran se ferme
--     comme d'habitude. Sa valeur (casse déjà vue) ne change plus rien ici : gardée dans le profil pour la suite.
-- Rien n'est envoyé aux autres joueurs. Ce module ne ferme jamais l'écran lui-même : il le demande (context.leave), et
-- LoadingScreen, à CHAQUE fermeture (fin, SKIP, erreur, garde-fou), appelle Restore, qui rend tout : caméra, HUD, personnage.
--
-- API : LoadingBreak.new(context) -> arrival
--   arrival.Advance(progress, step)   à chaque relevé du chargement
--   arrival.Full() -> boolean         à 100 % : vrai, l'arrivée s'occupe de la fermeture
--   arrival.IsRunning() -> boolean    la séquence est à l'écran
--   arrival.Restore(skipped)          rend tout, une seule fois
--   LoadingBreak.Moment(name, rank)   appelé à chaque moment fort (Impact, Grab, Release, Drop, Turn, Done) : joue son son, s'il
--                                     en a un (LoadingConfig.Break.Sounds, Clément 25/12). Un son absent, pas encore chargé ou
--                                     en erreur : rien, ni attente, ni casse annulée
-- Purs : LoadingBreak.Pose, LoadingBreak.Yaw, LoadingBreak.Fall.

local CollectionService = game:GetService("CollectionService")
local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local BIND_NAME = "LoadingBreak"
local MASK_KEY = "LoadingBreak"
local ANIMATION_PATH = { "Assets", "Animations", "Player", "LoadingBreak" }
local HANDS = { { "LeftHand" }, { "RightHand" }, { "LeftHand", "RightHand" } } -- main(s) du morceau de rang 1, 2, 3

export type Context = {
	player: Player,
	root: GuiObject,
	shards: Instance?, -- Root/Shards, sorti de l'écran par LoadingScreen (ses images ne se chargent que si on s'en sert)
	config: any, -- LoadingConfig
	begin: () -> (), -- la séquence commence : SKIP visible, garde-fou armé
	fade: (seconds: number) -> (), -- fond l'écran, sauf SKIP et les morceaux
	leave: (seconds: number) -> (), -- ferme l'écran (LoadingScreen appelle Restore)
}

export type Pose = {
	Eased: number,
	Angle: number, -- radians, depuis l'avant du joueur
	Fov: number,
	Distance: number, -- à l'horizontale, depuis le centre
	Eye: number, -- hauteur de l'œil au-dessus du centre
	Aim: number, -- hauteur du point visé au-dessus du centre
}

type Shard = {
	Gui: any,
	Drop: number, -- Coup : 1, 2 ou 3
	Rank: number, -- Saisi : 0, ou 1 à 3
	Crack: number, -- Fissure
	X: number, -- centre et taille, en parts du cadre
	Y: number,
	W: number,
	H: number,
	FellAt: number?,
	HeldAt: number?,
	FromX: number, -- centre au moment de tomber
	FromY: number,
}

local LoadingBreak = {}

-- Purs --------------------------------------------------------------------------------------------------

-- Caméra du demi-tour, k de 0 (de face) à 1 (place de la caméra de jeu) : la fonction placer() du film validé par Clément.
-- La taille du joueur à l'écran (H) passe en douceur de l'une à l'autre ; champ vertical.
function LoadingBreak.Pose(k: number, c: any): Pose
	local u = k * k * (3 - 2 * k)
	local h0 = 1 / (c.FrontDistance * math.tan(math.rad(c.FrontFov / 2)))
	local h1 = 1 / (c.BackDistance * math.tan(math.rad(c.BackFov / 2)))
	local start = math.rad(c.FrontAngle)
	local h = h0 + (h1 - h0) * u
	local fov = c.FrontFov + (c.BackFov - c.FrontFov) * u
	return {
		Eased = u,
		Angle = start + (math.pi - start) * u,
		Fov = fov,
		Distance = 1 / (h * math.tan(math.rad(fov / 2))),
		Eye = c.FrontEye + (c.BackEye - c.FrontEye) * u,
		Aim = (c.FrontAim * h0 + (c.BackAim * h1 - c.FrontAim * h0) * u) / h,
	}
end

-- Écran plus carré (ou plus large) que le téléphone de référence : rotation de la caméra (radians, positif = vers la
-- gauche) pour que le poing arrive sur le point Impact de la vitre. 0 à la proportion de référence.
function LoadingBreak.Yaw(impactX: number, aspect: number, c: any): number
	local side = (impactX - 0.5) * 2 * math.tan(math.rad(c.FrontFov / 2))
	return math.atan(side * aspect) - math.atan(side * c.Aspect)
end

-- Chute d'un morceau, t s après qu'il a lâché : décalage (parts du cadre en x, hauteurs d'écran en y) et rotation (degrés).
function LoadingBreak.Fall(t: number, side: number, index: number, f: any): (number, number, number)
	local turn = if index % 2 == 0 then 1 else -1
	return side * f.Push * t, 0.5 * f.Gravity * t * t, turn * (f.Spin + index % 5 * f.Spin / 5) * t
end

-- Outils ------------------------------------------------------------------------------------------------

local function attempt(fn: () -> ())
	local ok, err = pcall(fn :: any)
	if not ok then
		warn(`[LoadingBreak] {err}`)
	end
end

local function find(from: Instance?, path: { string }): Instance?
	local current = from
	for _, name in path do
		current = if current then current:FindFirstChild(name) else nil
	end
	return current
end

-- Sons de la casse : une copie de chacun dans SoundService (2D, elle survit à l'écran), prête avant la casse.
local sounds: { [string]: Sound } = {} -- « Impact1 »

-- À part du reste de la préparation : un son qui manque ou ne se charge pas n'y change rien. Attend (yield).
local function readySounds(B: any)
	local folder = find(ReplicatedStorage, B.SoundFolder)
	local list: { Instance } = {}
	for name, files in B.Sounds do
		for rank, file in files do
			local source = if folder then folder:FindFirstChild(file) else nil
			if source and source:IsA("Sound") then
				local sound = source:Clone()
				sound.Parent = game:GetService("SoundService")
				sounds[`{name}{rank}`] = sound
				table.insert(list, sound)
			end
		end
	end
	if #list > 0 then
		ContentProvider:PreloadAsync(list)
	end
end

function LoadingBreak.Moment(name: string, rank: number)
	local sound: Sound? = sounds[`{name}{rank}`]
	if sound then
		attempt(function()
			if sound.IsLoaded then -- sinon il partirait en retard
				sound:Play()
			end
		end)
	end
end

-- SKIP : le son en cours se tait en `fade` s ; sinon il finit. Puis les copies partent.
local function endSounds(skipped: boolean, fade: number)
	for key, sound in sounds do
		sounds[key] = nil
		attempt(function()
			local rest = 0
			if sound.IsPlaying and skipped then
				rest = fade
				TweenService:Create(sound, TweenInfo.new(fade), { Volume = 0 }):Play()
			elseif sound.IsPlaying then
				rest = math.max(sound.TimeLength - sound.TimePosition, 0) + fade
			end
			task.delay(rest, function()
				sound:Destroy()
			end)
		end)
	end
end

local function flat(v: Vector3): Vector3?
	local level = Vector3.new(v.X, 0, v.Z)
	return if level.Magnitude > 1e-3 then level.Unit else nil
end

-- Ce qui n'est pas l'avatar (corps, vêtements, visage, accessoires) est retiré de la copie, avec tout script et tout tag.
local KEPT = { "BasePart", "Accoutrement", "Clothing", "ShirtGraphic", "BodyColors", "CharacterMesh", "Humanoid" }
local REMOVED = { "LuaSourceContainer", "Sound", "LayerCollector", "Highlight", "ProximityPrompt", "ForceField", "ParticleEmitter", "Trail", "Beam" }
local function isAny(inst: Instance, classes: { string }): boolean
	for _, class in classes do
		if inst:IsA(class) then
			return true
		end
	end
	return false
end

local function copyOf(character: Model): Model?
	local archivable = character.Archivable
	character.Archivable = true
	local copy: Model? = character:Clone()
	character.Archivable = archivable
	if copy == nil then
		return nil
	end
	for _, child in copy:GetChildren() do
		if not isAny(child, KEPT) then
			child:Destroy()
		end
	end
	for _, inst in copy:GetDescendants() do
		if isAny(inst, REMOVED) then
			inst:Destroy()
		else
			for _, tag in CollectionService:GetTags(inst) do
				CollectionService:RemoveTag(inst, tag)
			end
			if inst:IsA("BasePart") then
				inst.CanCollide = false
				inst.CanTouch = false
				inst.CanQuery = false
				inst.Anchored = inst.Name == "HumanoidRootPart"
			end
		end
	end
	for _, tag in CollectionService:GetTags(copy) do
		CollectionService:RemoveTag(copy, tag)
	end
	local humanoid = copy:FindFirstChildOfClass("Humanoid")
	if humanoid == nil then
		copy:Destroy()
		return nil
	end
	humanoid.EvaluateStateMachine = false
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	copy.Name = "LoadingBreakCopy"
	return copy
end

-- Arrivée -----------------------------------------------------------------------------------------------

function LoadingBreak.new(context: Context): any
	local player = context.player
	local root = context.root
	local shardsFrame: any = context.shards
	local config = context.config
	local B = config.Break

	local over = false
	local running = false
	local gaveUp = false
	local full = false
	local kind: string? = nil -- "first", "later" ou "none", décidé quand le profil et la zone sont là
	local deadline: number? = nil -- au-delà, plus de casse (posée à 90 %)
	local startedAt = 0
	local turnAt: number? = nil

	local character: any = nil
	local rootPart: any = nil
	local forward = Vector3.new(0, 0, -1)
	local startPosition = Vector3.zero
	local copy: any = nil
	local track: any = nil
	local played = false
	local impacts, grabs, releases = 0, 0, 0
	local dropAt: number? = nil
	local dropped, turned = false, false
	local shards: { Shard } = {}
	local impactX, impactLocalX = 0.5, 0.5
	local frameX, frameW = 0, 1 -- cadre des morceaux, en parts de l'écran (sa hauteur est celle de l'écran)
	local connections: { RBXScriptConnection } = {}
	local hidden: { [any]: any } = {} -- vrai personnage : valeur d'avant de chaque chose cachée
	local cameraFov: number? = nil
	local hudMask: any = nil
	local cameraWall: any = nil

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.IgnoreWater = true
	rayParams.RespectCanCollide = true

	local function living(): boolean
		local current = player.Character
		local part = if current then current:FindFirstChild("HumanoidRootPart") else nil
		local humanoid = if current then current:FindFirstChildOfClass("Humanoid") else nil
		if current == nil or part == nil or humanoid == nil or (humanoid :: Humanoid).Health <= 0 then
			return false
		end
		if not running then
			character, rootPart = current, part
		end
		return character == current and rootPart == part
	end

	local function ignoreCharacters()
		local list: { Instance } = { character }
		if copy ~= nil then
			table.insert(list, copy)
		end
		rayParams.FilterDescendantsInstances = list
	end

	local function groundUnder(position: Vector3): number?
		ignoreCharacters()
		local hit = Workspace:Raycast(position, Vector3.new(0, -B.GroundReach, 0), rayParams)
		return if hit then hit.Position.Y else nil
	end

	-- Caméra ----------------------------------------------------------------------------------------------

	-- Même règle que CameraWallController : cache la vue ce qui est assez opaque et n'est pas un personnage.
	local function hides(inst: Instance): boolean
		if inst:IsA("BasePart") and inst.Transparency >= B.SeeThrough then
			return false
		end
		local model = inst:FindFirstAncestorOfClass("Model")
		while model ~= nil do
			if model:FindFirstChildOfClass("Humanoid") ~= nil then
				return false
			end
			model = model:FindFirstAncestorOfClass("Model")
		end
		return true
	end

	-- Distance libre de `from` vers `eye` (toute la distance si rien ne gêne, ou sans Shared/CameraWall).
	local function openDistance(from: Vector3, eye: Vector3): (number, number)
		local offset = eye - from
		local distance = offset.Magnitude
		if cameraWall == nil then
			return distance, distance
		end
		ignoreCharacters()
		local base = rayParams.FilterDescendantsInstances
		local resolved = cameraWall.Resolve(distance, 1, 4, function(ignored: { Instance }): any
			local list = table.clone(base)
			for _, inst in ignored do
				table.insert(list, inst)
			end
			rayParams.FilterDescendantsInstances = list
			return Workspace:Spherecast(from, B.CameraRadius, offset, rayParams)
		end, hides)
		return resolved, distance
	end

	local function viewAt(center: Vector3, k: number): (CFrame, CFrame, number, boolean)
		local pose = LoadingBreak.Pose(k, B.Camera)
		local right = forward:Cross(Vector3.yAxis)
		local direction = forward * math.cos(pose.Angle) + right * math.sin(pose.Angle)
		local eye = center + direction * pose.Distance + Vector3.new(0, pose.Eye, 0)
		local aim = center + Vector3.new(0, pose.Aim, 0)
		local view = CFrame.lookAt(eye, aim)
		local camera = Workspace.CurrentCamera
		if kind == "first" and camera ~= nil and camera.ViewportSize.Y > 0 then
			local yaw = LoadingBreak.Yaw(impactX, camera.ViewportSize.X / camera.ViewportSize.Y, B.Camera)
			view = view * CFrame.Angles(0, yaw * (1 - pose.Eased), 0)
		end
		local from = center + Vector3.new(0, B.HeadHeight, 0)
		local open, distance = openDistance(from, eye)
		if open < distance then
			view = view - view.Position + from + (eye - from).Unit * open -- un mur : la caméra passe devant, même direction
		end
		return view, CFrame.new(aim), pose.Fov, open < distance
	end

	local function showCamera(center: Vector3, k: number)
		local camera = Workspace.CurrentCamera
		if camera == nil then
			return
		end
		if camera.CameraType ~= Enum.CameraType.Scriptable then
			camera.CameraType = Enum.CameraType.Scriptable
		end
		local view, focus, fov = viewAt(center, k)
		camera.FieldOfView = fov
		camera.CFrame = view
		camera.Focus = focus
	end

	-- Centre du demi-tour : là où la copie finit, ou le vrai personnage.
	local function centerOf(): Vector3
		return if kind == "first" then startPosition - forward * B.StepBack else startPosition
	end

	-- Vitre -----------------------------------------------------------------------------------------------

	local function readShards(): boolean
		table.clear(shards)
		if shardsFrame == nil or not shardsFrame:IsA("GuiObject") then
			return false
		end
		local impact = shardsFrame:GetAttribute("Impact")
		if typeof(impact) ~= "Vector2" then
			return false
		end
		frameW = shardsFrame.Size.X.Scale
		frameX = shardsFrame.Position.X.Scale - shardsFrame.AnchorPoint.X * frameW
		impactLocalX = (impact :: Vector2).X
		impactX = frameX + impactLocalX * frameW
		local held = 0
		for _, gui in shardsFrame:GetChildren() do
			local drop = gui:GetAttribute("Coup")
			if gui:IsA("GuiObject") and type(drop) == "number" then
				local rank = tonumber(gui:GetAttribute("Saisi")) or 0
				local w, h = gui.Size.X.Scale, gui.Size.Y.Scale
				local x = gui.Position.X.Scale + (0.5 - gui.AnchorPoint.X) * w
				local y = gui.Position.Y.Scale + (0.5 - gui.AnchorPoint.Y) * h
				held += if rank > 0 then 1 else 0
				table.insert(shards, {
					Gui = gui,
					Drop = drop,
					Rank = rank,
					Crack = tonumber(gui:GetAttribute("Fissure")) or 0,
					X = x,
					Y = y,
					W = w,
					H = h,
					FellAt = nil,
					HeldAt = nil,
					FromX = x,
					FromY = y,
				})
			end
		end
		return held >= #HANDS
	end

	local function moveShard(shard: Shard, x: number, y: number)
		local gui = shard.Gui
		shard.FromX, shard.FromY = x, y
		gui.Position = UDim2.fromScale(x + (gui.AnchorPoint.X - 0.5) * shard.W, y + (gui.AnchorPoint.Y - 0.5) * shard.H)
	end

	local function letGo(shard: Shard, now: number)
		if shard.FellAt == nil then
			shard.HeldAt = nil
			shard.FellAt = now
			shard.X, shard.Y = shard.FromX, shard.FromY
		end
	end

	-- Milieu de la main (ou des deux) à l'écran, en parts du cadre des morceaux ; nil si on ne la voit pas.
	local function handOnGlass(rank: number): (number?, number?)
		local camera = Workspace.CurrentCamera
		local sum, count = Vector3.zero, 0
		for _, name in HANDS[rank] do
			local hand = if copy then copy:FindFirstChild(name) else nil
			if hand then
				sum += hand.Position
				count += 1
			end
		end
		if camera == nil or count == 0 then
			return nil, nil
		end
		local point = camera:WorldToViewportPoint(sum / count)
		if point.Z <= 0 then
			return nil, nil
		end
		return (point.X / camera.ViewportSize.X - frameX) / frameW, point.Y / camera.ViewportSize.Y
	end

	local function moveShards(now: number)
		for index, shard in shards do
			local heldAt, fellAt = shard.HeldAt, shard.FellAt
			if fellAt ~= nil then
				local t = now - fellAt
				if t > B.Fall.Time then
					shard.Gui.Visible = false
				else
					local dx, dy, turn = LoadingBreak.Fall(t, shard.X - impactLocalX, index, B.Fall)
					moveShard(shard, shard.X + dx, shard.Y + dy)
					shard.Gui.Rotation = turn
				end
			elseif heldAt ~= nil then
				local x, y = handOnGlass(shard.Rank)
				if x ~= nil and y ~= nil then
					local a = math.clamp((now - heldAt) / B.StickTime, 0, 1) -- V0 : le morceau rejoint la main sans saut
					moveShard(shard, shard.X + (x - shard.X) * a, shard.Y + (y - shard.Y) * a)
				end
			end
		end
	end

	local function onImpact()
		impacts += 1
		if impacts == 1 then
			-- La vitre : les morceaux remplacent l'illustration, le jeu se voit dans les trous.
			shardsFrame.Visible = true
			root.BackgroundTransparency = 1
			for _, name in { "Hero", "Cracks" } do
				local gui: any = root:FindFirstChild(name)
				if gui then
					gui.Visible = false
				end
			end
		end
		local now = os.clock()
		for _, shard in shards do
			local edge = shard.Gui:FindFirstChild("Edge")
			if edge and shard.Crack > 0 and shard.Crack <= impacts then
				edge.Visible = true
			end
			if shard.Drop == impacts and shard.Drop < 3 then
				letGo(shard, now)
			end
		end
		LoadingBreak.Moment("Impact", impacts)
	end

	local function onGrab()
		grabs += 1
		for _, shard in shards do
			if shard.Rank == grabs and shard.FellAt == nil then
				shard.HeldAt = os.clock()
				shard.Gui.ZIndex += 1 -- devant les autres morceaux
			end
		end
		LoadingBreak.Moment("Grab", grabs)
	end

	local function onRelease()
		releases += 1
		local now = os.clock()
		for _, shard in shards do
			if shard.Rank == releases then
				letGo(shard, now)
			end
		end
		LoadingBreak.Moment("Release", releases)
		if releases == #HANDS then
			dropAt = now + B.DropAfter
			turnAt = now + B.TurnAfter
		end
	end

	-- Vrai personnage : caché chez ce joueur seulement, puis rendu --------------------------------------------

	local function hideCharacter()
		for _, inst in character:GetDescendants() :: { any } do
			local property: string? = nil
			local value: any = nil
			if inst:IsA("BasePart") or inst:IsA("Decal") then
				property, value = "LocalTransparencyModifier", 1
			elseif
				inst:IsA("ParticleEmitter")
				or inst:IsA("Trail")
				or inst:IsA("Beam")
				or inst:IsA("LayerCollector")
				or inst:IsA("Highlight")
				or inst:IsA("Light")
			then
				property, value = "Enabled", false
			end
			if property ~= nil and inst[property] ~= value then
				if hidden[inst] == nil then
					hidden[inst] = { Property = property, Value = inst[property] }
				end
				inst[property] = value
			end
		end
	end

	-- Le vrai personnage reprend la place où la copie s'est arrêtée, si elle est libre et sur le même sol ; sinon il reste.
	local function takePlace()
		local torso = copy:FindFirstChild("LowerTorso") or copy:FindFirstChild("Torso")
		if torso == nil then
			return
		end
		local back = math.clamp((startPosition - torso.Position):Dot(forward), 0, B.StepBackMax)
		local target = rootPart.Position - forward * back
		local here, there = groundUnder(rootPart.Position), groundUnder(target)
		if here == nil or there == nil or math.abs(here - there) > B.GroundStep then
			return
		end
		local overlap = OverlapParams.new()
		overlap.FilterType = Enum.RaycastFilterType.Exclude
		overlap.FilterDescendantsInstances = { character, copy }
		local size = Vector3.new(B.BodyBox[1], B.BodyBox[2], B.BodyBox[3])
		for _, part in Workspace:GetPartBoundsInBox(CFrame.new(target), size, overlap) do
			if part.CanCollide then
				return
			end
		end
		character:PivotTo(character:GetPivot() - forward * back)
	end

	-- Déroulé ---------------------------------------------------------------------------------------------

	-- Le personnage n'est plus celui du début : mort, réapparu, ou déplacé par le serveur.
	local function displaced(): boolean
		return not living() or (rootPart.Position - startPosition).Magnitude > B.MovedLimit
	end

	local function step()
		if over then
			return
		end
		if displaced() then
			context.leave(B.LeaveFade)
			return
		end
		local now = os.clock()
		if kind == "first" then
			hideCharacter()
			if not played and now - startedAt >= B.AnimationDelay then
				played = true
				track:Play(0, 1, B.AnimationSpeed)
			elseif played and (not track.IsPlaying or track.Length - track.TimePosition <= B.HoldBeforeEnd) then
				track:AdjustSpeed(0) -- la dernière pose tient jusqu'à la fin du demi-tour
				if turnAt == nil then
					dropAt, turnAt = now, now -- un marqueur manque dans l'animation : on finit quand même
				end
			end
			moveShards(now)
			if dropAt ~= nil and not dropped and now >= dropAt then
				dropped = true
				for _, shard in shards do
					letGo(shard, now)
				end
				context.fade(config.FadeTime) -- barre, astuce et logo partent avec les derniers morceaux (V0)
				LoadingBreak.Moment("Drop", 1)
			end
		end
		local from = turnAt
		local k = if from == nil then 0 else math.clamp((now - from) / B.TurnTime, 0, 1)
		if from ~= nil and now >= from and not turned then
			turned = true
			LoadingBreak.Moment("Turn", 1)
		end
		showCamera(centerOf(), k)
		if k >= 1 then
			LoadingBreak.Moment("Done", 1)
			context.leave(B.LeaveFade)
		end
	end

	-- Toute erreur de la séquence rend le jeu au joueur.
	local function guarded(fn: () -> ()): () -> ()
		return function()
			if over then
				return
			end
			local ok, err = pcall(fn :: any)
			if not ok then
				warn(`[LoadingBreak] séquence arrêtée : {err}`)
				context.leave(B.LeaveFade)
			end
		end
	end

	local function start()
		if over or running then
			return
		end
		running = true
		context.begin()
		startedAt = os.clock()
		startPosition = rootPart.Position
		local camera = Workspace.CurrentCamera
		cameraFov = if camera then camera.FieldOfView else nil
		if hudMask ~= nil then
			attempt(function()
				hudMask.Push(MASK_KEY, { KeepScreens = {} })
			end)
		end
		if kind == "first" then
			-- La racine de la copie (pas le pivot du modèle) sur celle du vrai personnage, bien droite.
			local place = CFrame.lookAt(startPosition, startPosition + forward)
			copy:PivotTo(place * copy:FindFirstChild("HumanoidRootPart").CFrame:Inverse() * copy:GetPivot())
			shardsFrame.Visible = false
			shardsFrame.Parent = root
			connections = {
				track:GetMarkerReachedSignal("Impact"):Connect(guarded(onImpact)),
				track:GetMarkerReachedSignal("Grab"):Connect(guarded(onGrab)),
				track:GetMarkerReachedSignal("Release"):Connect(guarded(onRelease)),
			}
		else
			turnAt = startedAt
			context.fade(config.FadeTime)
		end
		local frame = guarded(step)
		frame() -- la caméra est en place avant la première image
		if not over then
			RunService:BindToRenderStep(BIND_NAME, Enum.RenderPriority.Camera.Value + 3, frame :: any)
		end
	end

	-- Préparation -----------------------------------------------------------------------------------------

	local function readForward(): boolean
		local look = flat(rootPart.CFrame.LookVector)
		if look ~= nil then
			forward = look
		end
		return look ~= nil
	end

	local function findModules()
		task.spawn(function()
			pcall(function()
				cameraWall = (require :: any)(find(ReplicatedStorage, { "Shared", "CameraWall" }))
			end)
		end)
		task.spawn(function()
			pcall(function()
				hudMask = (require :: any)(find(player, { "PlayerScripts", "Client", "Controllers", "UI", "HudMask" }))
			end)
		end)
	end

	-- Le demi-tour seul, à 100 %.
	local function turnOnly()
		if living() and readForward() then
			start()
		else
			context.leave(config.FadeTime)
		end
	end

	-- La vitre, la zone et la copie : chaque tour dit ce qui manque encore ; nil, tout est prêt.
	local function prepare()
		local streams, images = 0, false
		local broken: string? = if readShards() then nil else "Root/Shards absent ou incomplet"
		local animation: any = find(ReplicatedStorage, ANIMATION_PATH)
		if animation == nil or not animation:IsA("Animation") or (string.match(animation.AnimationId, "%d+") or "0") == "0" then
			broken = "animation LoadingBreak absente ou sans identifiant"
		end
		if broken == nil then
			task.spawn(function()
				attempt(function()
					readySounds(B)
				end)
			end)
			local front, back = B.Camera.FrontDistance, B.Camera.BackDistance
			for _, offset in { forward * front, forward * -back } do
				task.spawn(function()
					pcall(function()
						player:RequestStreamAroundAsync(rootPart.Position + offset, B.StreamWait)
					end)
					streams += 1
				end)
			end
			task.spawn(function()
				local failed = false
				pcall(function()
					ContentProvider:PreloadAsync({ shardsFrame, animation }, function(_id: string, status: Enum.AssetFetchStatus)
						if status == Enum.AssetFetchStatus.Failure or status == Enum.AssetFetchStatus.TimedOut then
							failed = true
						end
					end)
				end)
				images = true
				if failed then
					broken = "une image de la vitre ou l'animation ne se charge pas"
				end
			end)
		end
		local source: any = nil -- personnage dont `copy` est la copie
		local avatarReady = false
		local stillAt, stillSince = nil :: Vector3?, 0

		local function missing(): string?
			if broken ~= nil then
				return broken
			end
			if not living() then
				return "personnage absent"
			end
			local now, position = os.clock(), rootPart.Position
			if stillAt == nil or (position - (stillAt :: Vector3)).Magnitude > 0.5 then
				stillAt, stillSince = position, now
			end
			-- L'attribut : même réponse, donnée par le serveur (ArrivalService), seul à recevoir CharacterAppearanceLoaded.
			if not player:HasAppearanceLoaded() and player:GetAttribute(B.AvatarAttribute) ~= true then
				return "avatar pas encore chargé"
			end
			if source ~= character then
				source = character
				if copy ~= nil then
					copy:Destroy()
				end
				copy = copyOf(character)
				local animator = if copy then copy:FindFirstChildWhichIsA("Animator", true) else nil
				if animator == nil then
					broken = "copie de l'avatar impossible"
					return broken
				end
				copy.Parent = Workspace
				track = animator:LoadAnimation(animation)
				track.Priority = Enum.AnimationPriority.Action
				track.Looped = false
				avatarReady = false
				local made = copy
				task.spawn(function()
					pcall(function()
						ContentProvider:PreloadAsync({ made }) -- ses vêtements et son visage
					end)
					avatarReady = avatarReady or made == copy
				end)
			end
			if not avatarReady then
				return "avatar pas encore chargé"
			elseif track.Length <= 0 then
				return "animation pas encore chargée"
			elseif not images then
				return "images de la vitre pas encore chargées"
			elseif streams < 2 then
				return "zone pas encore chargée"
			elseif now - stillSince < B.StillTime then
				return "personnage encore en mouvement"
			elseif not readForward() or groundUnder(position) == nil then
				return "personnage pas au sol"
			end
			local _, _, _, blocked = viewAt(position - forward * B.StepBack, 0)
			return if blocked then "vue de face cachée" else nil
		end

		while not over and not running do
			local ok, reason = pcall(missing)
			if not ok then
				broken = `erreur : {reason}`
			end
			local limit = deadline
			if ok and reason == nil and limit ~= nil then
				guarded(start)()
				return
			end
			if broken ~= nil or (limit ~= nil and os.clock() >= limit) then
				gaveUp = true
				kind = "later"
				warn(`[LoadingBreak] pas de casse cette fois, demi-tour seul : {broken or reason}`)
				if copy ~= nil then
					copy:Destroy()
					copy = nil
				end
				if full then
					guarded(turnOnly)()
				end
				return
			end
			task.wait(config.CheckInterval)
		end
	end

	local function decide(): string
		local seen = player:GetAttribute(B.SeenAttribute)
		local calm = false
		pcall(function()
			calm = (GuiService :: any).ReducedMotionEnabled == true
		end)
		if calm or type(seen) ~= "boolean" or not living() or not readForward() then
			return "none"
		end
		findModules()
		return "first"
	end

	local arrival = {}

	function arrival.Advance(progress: number, step: string?)
		if over or running or gaveUp then
			return
		end
		if step ~= nil and step ~= "Assets" then
			return -- profil, personnage, écrans et zone d'abord
		end
		if kind == nil then
			kind = decide()
			if kind == "first" then
				task.spawn(prepare)
			end
		end
		if progress >= B.At and deadline == nil then
			deadline = os.clock() + B.PrepareWait
		end
	end

	function arrival.Full(): boolean
		arrival.Advance(1, nil)
		if running then
			return true
		elseif kind == "first" and not gaveUp then
			full = true -- encore un instant pour préparer (deadline), puis la casse, ou le demi-tour seul
			return true
		elseif kind == "later" then
			task.delay(config.BarTweenTime, guarded(turnOnly)) -- la barre finit de se remplir
			return true
		end
		return false
	end

	function arrival.IsRunning(): boolean
		return running and not over
	end

	local function reportSeen()
		task.spawn(function()
			pcall(function()
				local wait = config.ShieldRemoteWait
				local remotes = ReplicatedStorage:WaitForChild("Remotes", wait)
				local remote: any = if remotes then remotes:WaitForChild(B.SeenRemote, wait) else nil
				if remote ~= nil then
					remote:FireServer()
				end
			end)
		end)
	end

	function arrival.Restore(skipped: boolean)
		if over then
			return
		end
		local intact = false
		if running then
			attempt(function()
				intact = not displaced()
			end)
		end
		over = true
		endSounds(skipped, B.SoundStop)
		pcall(function()
			RunService:UnbindFromRenderStep(BIND_NAME)
		end)
		for _, connection in connections do
			connection:Disconnect()
		end
		if running then
			if kind == "first" and intact then
				attempt(takePlace)
			end
			for inst, before in hidden do
				pcall(function()
					inst[before.Property] = before.Value
				end)
			end
			attempt(function()
				local camera = Workspace.CurrentCamera
				if camera == nil then
					return
				end
				if cameraFov ~= nil then
					camera.FieldOfView = cameraFov
				end
				if intact then -- à la place de la caméra de jeu, derrière le joueur, même après un SKIP
					local view, focus = viewAt(rootPart.Position, 1)
					camera.CFrame = view
					camera.Focus = focus
				end
			end)
			attempt(function()
				local camera = Workspace.CurrentCamera
				if camera ~= nil then
					camera.CameraType = Enum.CameraType.Custom
				end
			end)
			if hudMask ~= nil then
				attempt(function()
					hudMask.Pop(MASK_KEY)
				end)
			end
			if kind == "first" and (impacts > 0 or skipped) and player:GetAttribute(B.SeenAttribute) ~= true then
				reportSeen()
			end
		end
		if copy ~= nil then
			attempt(function()
				copy:Destroy()
			end)
		end
	end

	return arrival
end

return LoadingBreak
