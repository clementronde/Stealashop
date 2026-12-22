--!strict
-- CarryController (DEV-017, client) : le portage côté joueur (Partie 1, section 5.6).
--
-- Rôle :
--   - suit l'attribut Carrying du joueur local (posé par CarryService : Id de la rareté portée,
--     nil sinon) et appelle AnimationController.SetCarrying(true/false), qui joue CarryIdle à
--     l'arrêt et CarryRun en courant (après Grab, s'il joue encore). Sans AnimationController,
--     rien, sans erreur ;
--   - colis posé sur la tête au geste de Grab (L-071, point 4), pour le porteur seulement : si Grab
--     joue encore quand le colis arrive (AnimationController.AfterGrab), son visuel CarryVisual
--     (soudé à la tête par CarryService dès que le serveur a accepté la prise) est caché en local
--     jusqu'à ce que Grab l'ait posé : marqueur Grab, sinon fin de Grab, sinon délai de secours
--     (GRAB_MAX_WAIT d'AnimationController). Pièces et décalques : LocalTransparencyModifier ;
--     étiquette, halo et contours : Enabled (Visible pour une SelectionBox). Rien n'attend côté
--     serveur, et les autres joueurs voient le colis dès la prise ;
--   - objet dans les mains (L-989, Clément 22/12 ; Features.CarryInHands, lu à chaque geste) : au lieu d'être caché, l'objet
--     pris reste à sa place jusqu'au marqueur Lift, suit les mains jusqu'à Grab, puis se pose sur la tête ; à la pose, une
--     copie locale fait le trajet inverse et l'objet posé ne se montre qu'à Release (Carry/HandPath). Le geste Place se joue
--     aussi à l'invite « Display » d'un présentoir. Coupé, ou cas que HandPath refuse : caché jusqu'à Grab, comme ci-dessus ;
--   - pendant le portage, range tout outil que le joueur sort (5.6 : ni outil ni batte en main).
--     Le serveur fait de même et fait foi ; ici, c'est pour que l'outil ne s'affiche pas en main ;
--   - saut : autorisé (Balance.Carry.CanJump = true, 5.6), rien à faire. Si CanJump passe à false,
--     le saut est coupé pendant le portage ;
--   - gros objets translucides chez tous (Cantin 21/12, Features.CarryFadeForAll) : tout objet porté sur la tête ou tenu en
--     main par un joueur, d'échelle Weight.CarryFadeFromScale ou plus, garde au moins Weight.CarryFade de transparence
--     locale (pièces et décalques) tant qu'il est porté ou tenu ;
--   - colis et objets Secret, portés ou au sol (tag CarryRainbow posé par CarryService) : anime en
--     local leur arc-en-ciel (RainbowColors de la rareté) sur les pièces Tint, la lumière du halo
--     et le texte Rarity de l'étiquette (BB_Box ou BB_Carry). Colis Secret d'un rayon : le tag est
--     posé sur son étiquette BB_Box seule (CarryService.AttachBoxLabel), seul le texte Rarity
--     change, le colis garde l'aspect de son type.
-- Aucun remote, aucune UI créée.
--
-- API (client) :
--   CarryController.IsCarrying() -> boolean   le joueur local porte un colis ou un objet

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
local Balance = require(Config:WaitForChild("Balance"))
-- Cantin 18/12 (CarryVisualOutside) : le visuel porté peut être hors du personnage (Workspace/CarryVisuals/<UserId>).
local CarryVisualFind = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CarryVisualFind"))
local Rarities = require(Config:WaitForChild("Rarities"))
local WeightConfig = require(Config:WaitForChild("Weight")) -- a220 : objet porté énorme translucide chez le porteur

type AnimationApi = {
	SetCarrying: (carrying: boolean) -> (),
	-- Absent d'un AnimationController plus ancien : le colis n'est jamais caché.
	AfterGrab: ((callback: (fromGrab: boolean) -> ()) -> boolean)?,
	PlayPlayer: ((name: string, fadeTime: number?) -> AnimationTrack?)?,
	OnMarker: ((animName: string, markerName: string, callback: () -> ()) -> () -> ())?,
}

-- Mêmes noms que CarryService.
local CARRYING_ATTRIBUTE = "Carrying"
local RAINBOW_TAG = "CarryRainbow"
local TINT = "Tint"
local RARITY_LABEL = "Rarity"
local VISUAL_NAME = "CarryVisual"
local HELD_NAME = "HeldItem" -- Config/HeldItem.ModelName (HeldItemService)
local CARRIED_TAG = "CarriedItem" -- CarryService CARRIED_ITEM_TAG (Contract/Tags.CodeTags)
-- V0 proposé, absent du doc : durée d'un tour complet de l'arc-en-ciel, en secondes.
local RAINBOW_PERIOD = 2

type Rainbow = {
	tints: { BasePart },
	lights: { Light },
	labels: { TextLabel },
	added: RBXScriptConnection?, -- descendants arrivés après le tag (streaming) : ajoutés à leur arrivée
}

-- Visuel du colis caché en local en attendant que Grab l'ait posé : valeurs à remettre.
type Switch = { inst: Instance, prop: string } -- propriété (Enabled ou Visible) passée de true à false
type Hidden = {
	modifiers: { [Instance]: number }, -- pièces et décalques : LocalTransparencyModifier d'avant
	switches: { Switch }, -- étiquettes, halo, contours (Highlight, SelectionBox) éteints ici
	added: RBXScriptConnection?, -- descendants arrivés après coup, cachés aussi
}

local CarryController = {}

local localPlayer = Players.LocalPlayer
local animation: AnimationApi? = nil
local carrying = false
local characterConnection: RBXScriptConnection? = nil
local rainbowColors: { Color3 } = {}
local rainbows: { [Instance]: Rainbow } = {}
local rainbowConnection: RBXScriptConnection? = nil
local holding = false -- colis du joueur local caché jusqu'à ce que Grab l'ait posé
local holdToken = 0 -- change à chaque début ou fin de portage : périme une attente d'avant
local hidden: { [Instance]: Hidden } = {}

local function loadAnimationController(): AnimationApi?
	local folder = script.Parent
	local module = if folder then folder:FindFirstChild("AnimationController") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module)
	if ok and type(result) == "table" and type((result :: any).SetCarrying) == "function" then
		return result :: any
	end
	return nil
end

-- Portage du joueur local ----------------------------------------------------------

local function humanoidOf(): Humanoid?
	local character = localPlayer.Character
	return if character then character:FindFirstChildOfClass("Humanoid") else nil
end

local function stowTools()
	local humanoid = humanoidOf()
	if carrying and humanoid then
		humanoid:UnequipTools()
	end
end

-- Colis caché jusqu'au geste de Grab ----------------------------------------------

-- Éteint `prop` (Enabled ou Visible) de `inst` s'il est allumé, et le note pour revealAll.
local function switchOff(record: Hidden, inst: Instance, prop: string)
	local target = inst :: any
	if target[prop] == true then
		target[prop] = false
		table.insert(record.switches, { inst = inst, prop = prop })
	end
end

local function hideOne(record: Hidden, descendant: Instance)
	if descendant:IsA("BasePart") then
		local part = descendant :: BasePart
		if record.modifiers[part] == nil then -- déjà caché (déplacé dans le visuel) : garder sa valeur d'avant
			record.modifiers[part] = part.LocalTransparencyModifier
		end
		part.LocalTransparencyModifier = 1
	elseif descendant:IsA("Decal") then -- Texture compris
		local decal = descendant :: Decal
		if record.modifiers[decal] == nil then
			record.modifiers[decal] = decal.LocalTransparencyModifier
		end
		decal.LocalTransparencyModifier = 1
	elseif
		descendant:IsA("LayerCollector")
		or descendant:IsA("ParticleEmitter")
		or descendant:IsA("Beam")
		or descendant:IsA("Trail")
		or descendant:IsA("Light")
		or descendant:IsA("Highlight")
	then
		switchOff(record, descendant, "Enabled")
	elseif descendant:IsA("GuiBase3d") then -- SelectionBox des arêtes noires (BOX_*, L-031)
		switchOff(record, descendant, "Visible")
	end
end

-- Cache en local le visuel `model` du colis porté (pièces, étiquette BB_Box ou BB_Carry, halo,
-- contours), jusqu'à revealAll.
local function hideVisual(model: Instance)
	if hidden[model] then
		return
	end
	local record: Hidden = { modifiers = {}, switches = {}, added = nil }
	hidden[model] = record
	for _, descendant in model:GetDescendants() do
		hideOne(record, descendant)
	end
	record.added = model.DescendantAdded:Connect(function(descendant: Instance)
		hideOne(record, descendant)
	end)
end

local function reveal(model: Instance)
	local record = hidden[model]
	if record == nil then
		return
	end
	hidden[model] = nil
	local added = record.added
	if added then
		added:Disconnect()
	end
	for inst, value in record.modifiers do
		if inst.Parent ~= nil then
			(inst :: any).LocalTransparencyModifier = value
		end
	end
	for _, switch in record.switches do
		if switch.inst.Parent ~= nil then
			(switch.inst :: any)[switch.prop] = true
		end
	end
end

-- Remet tout ce que hideVisual a caché (sur un visuel encore là ; un colis déjà retiré est oublié).
local function revealAll()
	holding = false
	for model in table.clone(hidden) do
		reveal(model)
	end
end

-- a220 (L-210 point 3) : l'objet porté a la taille de son poids (CarryService, au plus CarryMaxScale). Chez le porteur seulement,
-- un objet d'échelle Weight.CarryFadeFromScale ou plus devient translucide (Weight.CarryFade) : il cache sinon le perso et
-- la rue derrière la caméra. Pièces et décalques encore cachés jusqu'au Grab : leur valeur à remettre devient le fondu.
local function isBig(model: Instance): boolean
	if not model:IsA("Model") or WeightConfig.CarryFade <= 0 then
		return false
	end
	local ok, scale = pcall(function()
		return (model :: Model):GetScale()
	end)
	-- a491 (L-429 point 1) : seuil compté depuis l'échelle propre du modèle livré (attribut posé par CarryService, absent = 1).
	local okBase, base = pcall(model.GetAttribute, model, WeightConfig.BaseScaleAttribute)
	local from = WeightConfig.CarryFadeFromScale * (if okBase and type(base) == "number" and base > 0 and base < math.huge then base else 1)
	if not ok or type(scale) ~= "number" or scale < from then
		return false
	end
	return true
end

-- Cantin 21/12 (Features.CarryFadeForAll) : tous les gros objets portés ou tenus, chez tous (fadeForAll) ; lu à chaque objet.
-- Modules absents (bancs à liste de modules fixe) : éteint.
local function fadeAllOn(): boolean
	local ok, on = pcall(function(): any
		return (require(ReplicatedStorage.Shared:FindFirstChild("LiveFeatures") :: any) :: any).On("CarryFadeForAll")
	end)
	return ok and on == true
end

local function fadeBig(model: Instance)
	local fade = WeightConfig.CarryFade
	if fadeAllOn() or not isBig(model) then
		return -- allumé : fadeForAll s'en charge, pour le porteur aussi
	end
	local record = hidden[model]
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") or d:IsA("Decal") then
			local target = d :: any
			if record and record.modifiers[d] ~= nil then
				record.modifiers[d] = math.max(record.modifiers[d], fade)
			elseif target.LocalTransparencyModifier < fade then
				target.LocalTransparencyModifier = fade
			end
		end
	end
end

local fadedAll: { [Instance]: { RBXScriptConnection } } = {}

local function unfade(model: Instance)
	local connections = fadedAll[model]
	if connections then
		fadedAll[model] = nil
		for _, connection in connections do
			connection:Disconnect()
		end
	end
end

-- `model` : objet qui vient de recevoir le tag CarriedItem (CarryService, HeldItemService). Porté (CarryVisual) ou en main
-- (HeldItem) seulement : au sol, son nom est Drop_<n>, il reste plein. Le fondu est un minimum : un effet qui cache la pièce
-- (Grab, cinématique, potion d'invisibilité) passe devant, et le fondu revient quand cet effet la remet à 0.
local function fadeForAll(model: Instance)
	if fadedAll[model] or (model.Name ~= VISUAL_NAME and model.Name ~= HELD_NAME) or not fadeAllOn() or not isBig(model) then
		return
	end
	local fade = WeightConfig.CarryFade
	local connections: { RBXScriptConnection } = {}
	fadedAll[model] = connections
	local function fadeOne(d: Instance)
		if not (d:IsA("BasePart") or d:IsA("Decal")) then
			return
		end
		local target = d :: any
		local function apply()
			if target.LocalTransparencyModifier < fade then
				target.LocalTransparencyModifier = fade
			end
		end
		table.insert(connections, d:GetPropertyChangedSignal("LocalTransparencyModifier"):Connect(apply))
		apply()
	end
	table.insert(connections, model.DescendantAdded:Connect(fadeOne))
	for _, d in model:GetDescendants() do
		fadeOne(d)
	end
end

-- Objet dans les mains (L-989, Features.CarryInHands ; Carry/HandPath) --------------------------

local GRAB_ANIMATION = "Grab"
local PLACE_ANIMATION = "Place"
local LIFT_MARKER = "Lift" -- Contract/Animations (Grab, Start)
local RELEASE_MARKER = "Release" -- Contract/Animations (Place, Marker)
local PLACE_PROMPT = "DisplayHeldPrompt" -- DisplayController : « Display » sur un présentoir libre
local SOURCE_TAGS = { "ShelfItem", "DisplayItem", "FloorItem", CARRIED_TAG } -- rayon, présentoir, sol de boutique, tombé
local PLACED_TAGS = { "DisplayItem", "FloorItem" }
local SOURCE_KEEP = 1.5 -- s : place d'un objet gardée après l'appui (GRAB_MAX_WAIT d'AnimationController)

type Press = { source: any, at: number, lifted: boolean }
type Placing = { uid: string, track: AnimationTrack, at: number, held: Model?, frame: CFrame? }

local handPath: any = nil -- nil : module absent (bancs à liste fixe), comme avant
local press: Press? = nil -- dernier objet dont l'invite a été validée
local grabTrack: AnimationTrack? = nil
local placingNow: Placing? = nil
local session: any = nil -- prise ou pose en cours (HandPath.Session), une à la fois
local stepConnection: RBXScriptConnection? = nil

local function handsOn(): boolean
	if handPath == nil then
		return false
	end
	local ok, on = pcall(function(): any
		return (require(ReplicatedStorage.Shared:FindFirstChild("LiveFeatures") :: any) :: any).On("CarryInHands")
	end)
	return ok and on == true
end

local function onFrame(dt: number)
	local place = placingNow
	if place then
		local held = place.held
		if held and held:IsDescendantOf(Workspace) then
			place.frame = held:GetPivot() -- dernière place vue avant que le serveur ne retire l'objet tenu
		end
		if not place.track.IsPlaying then
			placingNow = nil
		end
	end
	local current = session
	if current and not handPath.Step(current, dt) and session == current then
		session = nil
	end
	local connection = stepConnection
	if session == nil and placingNow == nil and connection then
		connection:Disconnect()
		stepConnection = nil
	end
end

local function watchFrames()
	if stepConnection == nil then
		stepConnection = RunService.RenderStepped:Connect(onFrame)
	end
end

local function stopSession()
	local current = session
	session = nil
	if current then
		handPath.Stop(current)
	end
end

local function sourceOf(prompt: Instance): Model?
	local node = prompt.Parent
	while node and node ~= Workspace do
		if node:IsA("Model") then
			for _, tag in SOURCE_TAGS do
				if CollectionService:HasTag(node, tag) then
					return node :: Model
				end
			end
		end
		node = node.Parent
	end
	return nil
end

local function onPrompt(prompt: ProximityPrompt)
	if not handsOn() then
		return
	end
	if prompt.Name == PLACE_PROMPT then
		local play = if animation then animation.PlayPlayer else nil
		if play then
			play(PLACE_ANIMATION)
		end
		return
	end
	local model = sourceOf(prompt)
	press = if model
		then { source = { frame = model:GetPivot(), scale = model:GetScale() }, at = os.clock(), lifted = false }
		else nil
end

local function onTrack(track: AnimationTrack)
	local source = track.Animation
	local name = if source then source.Name else ""
	if name == GRAB_ANIMATION then
		grabTrack = track
	elseif name == PLACE_ANIMATION and handsOn() then
		local uid = localPlayer:GetAttribute("HeldItem") -- Config/HeldItem.PlayerAttribute
		local character = localPlayer.Character
		if type(uid) ~= "string" or character == nil then
			return
		end
		local held: Model? = nil
		for _, tool in character:GetChildren() do
			if tool:IsA("Tool") and tool:GetAttribute("HeldItemUid") == uid then
				held = tool:FindFirstChild(HELD_NAME) :: Model?
			end
		end
		placingNow = { uid = uid, track = track, at = os.clock(), held = held, frame = if held then held:GetPivot() else nil }
		watchFrames()
	end
end

-- L'objet posé par le serveur arrive pendant Place : caché, une copie locale fait le trajet jusqu'à Release.
local function onPlaced(model: Instance)
	local place = placingNow
	local character = localPlayer.Character
	if
		place == nil
		or character == nil
		or not model:IsA("Model")
		or model:GetAttribute("ItemUid") ~= place.uid
		or model:GetAttribute("OwnerUserId") ~= localPlayer.UserId
	then
		return
	end
	placingNow = nil
	stopSession()
	session = handPath.StartPlace({
		character = character,
		track = place.track,
		real = model,
		held = place.frame,
		age = os.clock() - place.at,
		onDone = function()
			reveal(model)
		end,
	})
	if session then
		hideVisual(model)
		watchFrames()
	end
end

local function onReleased()
	placingNow = nil -- un objet posé qui arrive après Release se montre tout de suite
	if session and session.kind == "Place" and not session.direct then -- direct : très gros objet, il finit son trajet
		stopSession()
	end
end

-- Début du portage avec la place de l'objet pris : true, il reste visible et rejoint les mains.
local function startHands(character: Model?, deferred: boolean): boolean
	local taken = press
	press = nil
	if taken == nil or character == nil or os.clock() - taken.at > SOURCE_KEEP or not handsOn() then
		return false
	end
	stopSession()
	session = handPath.StartGrab({
		character = character,
		track = grabTrack,
		source = taken.source,
		lifted = taken.lifted,
		grabbed = not deferred,
		onOld = function() -- marqueur Lift absent : caché jusqu'à Grab, comme avant
			local visual = CarryVisualFind.Find(localPlayer.Character)
			if carrying then
				holding = true
				if visual then
					hideVisual(visual)
				end
			end
		end,
	})
	if session == nil then
		return false
	end
	watchFrames()
	return true
end

local function bindHands()
	local parent = script.Parent
	local folder = if parent then parent:FindFirstChild("Carry") else nil
	local module = if folder then folder:FindFirstChild("HandPath") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return
	end
	handPath = (require :: any)(module)
	game:GetService("ProximityPromptService").PromptTriggered:Connect(onPrompt)
	for _, tag in PLACED_TAGS do
		CollectionService:GetInstanceAddedSignal(tag):Connect(onPlaced)
	end
	local onMarker = if animation then animation.OnMarker else nil
	if onMarker then
		onMarker(GRAB_ANIMATION, LIFT_MARKER, function()
			if press then
				press.lifted = true
			end
			if session and session.kind == "Grab" then
				handPath.Lift(session)
			end
		end)
		onMarker(PLACE_ANIMATION, RELEASE_MARKER, onReleased)
	end
end

local function watchTracks(character: Model)
	if handPath == nil then
		return
	end
	stopSession()
	press, grabTrack, placingNow = nil, nil, nil
	task.spawn(function()
		local humanoid = character:WaitForChild("Humanoid", 10)
		local animator = if humanoid then humanoid:WaitForChild("Animator", 10) else nil
		if animator and animator:IsA("Animator") then
			animator.AnimationPlayed:Connect(onTrack)
		end
	end)
end

-- Début du portage : si Grab joue encore, le colis reste caché jusqu'à ce qu'il l'ait posé (ou suit les mains, ci-dessus).
local function holdUntilGrab()
	local anim = animation
	local afterGrab = if anim then anim.AfterGrab else nil
	if afterGrab == nil then
		return
	end
	local token = holdToken
	local deferred = afterGrab(function(_fromGrab: boolean)
		if token == holdToken then
			revealAll()
			if session and session.kind == "Grab" then
				handPath.Grabbed(session)
			end
		end
	end)
	if startHands(localPlayer.Character, deferred) then
		session.visual = CarryVisualFind.Find(localPlayer.Character)
		return
	end
	if not deferred then
		return -- pas de Grab en cours : le colis se voit tout de suite
	end
	holding = true
	local visual = CarryVisualFind.Find(localPlayer.Character)
	if visual then
		hideVisual(visual)
	end
end

local function applyJump()
	if Balance.Carry.CanJump then
		return -- saut autorisé pendant le portage (5.6) : on ne touche à rien
	end
	local humanoid = humanoidOf()
	if humanoid then
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, not carrying)
	end
end

local function onVisualAdded(child: Instance)
	if holding then
		hideVisual(child) -- le colis arrive après l'attribut Carrying
	elseif session and session.kind == "Grab" and session.visual == nil then
		session.visual = child
	end
	fadeBig(child) -- a220
end

local function watchCharacter(character: Model)
	if characterConnection then
		characterConnection:Disconnect()
	end
	characterConnection = character.ChildAdded:Connect(function(child: Instance)
		if carrying and child:IsA("Tool") then
			task.defer(stowTools) -- pas pendant l'événement : Roblox refuse de changer le parent
		elseif child.Name == VISUAL_NAME then
			onVisualAdded(child)
		end
	end)
	applyJump()
	watchTracks(character)
end

local function onCarryingChanged()
	local now = localPlayer:GetAttribute(CARRYING_ATTRIBUTE) ~= nil
	if now == carrying then
		return
	end
	carrying = now
	holdToken += 1
	local anim = animation
	if anim then
		anim.SetCarrying(now)
	end
	if now then
		stowTools()
		holdUntilGrab()
		local visual = CarryVisualFind.Find(localPlayer.Character)
		if visual then
			fadeBig(visual) -- a220
		end
	else
		if session and session.kind == "Grab" then
			stopSession()
		end
		revealAll()
	end
	applyJump()
end

-- Arc-en-ciel des Secrets ----------------------------------------------------------

local function rainbowAt(clock: number): Color3
	local count = #rainbowColors
	local position = (clock / RAINBOW_PERIOD) % 1 * count
	local index = math.floor(position)
	local from = rainbowColors[index + 1]
	local to = rainbowColors[(index + 1) % count + 1]
	return from:Lerp(to, position - index)
end

-- Vague 39 (optimisation téléphone, audit perf-telephone.md, correction 3) : avant, un modèle tagué
-- sans rien à colorer était relu (GetDescendants) à chaque image. Désormais il est lu une fois au tag,
-- puis chaque descendant qui arrive après coup (streaming) est ajouté à son arrivée ; la boucle
-- d'image ne tourne que s'il y a quelque chose à colorer (aucun travail par image sinon).
local colorable = 0 -- pièces Tint, lumières et textes Rarity suivis, tous modèles confondus

local function addOne(rainbow: Rainbow, descendant: Instance): boolean
	if descendant:IsA("BasePart") and descendant.Name == TINT then
		table.insert(rainbow.tints, descendant)
	elseif descendant:IsA("Light") then
		table.insert(rainbow.lights, descendant)
	elseif descendant:IsA("TextLabel") and descendant.Name == RARITY_LABEL then
		table.insert(rainbow.labels, descendant)
	else
		return false
	end
	colorable += 1
	return true
end

local function collect(model: Instance): Rainbow
	local rainbow: Rainbow = { tints = {}, lights = {}, labels = {}, added = nil }
	for _, descendant in model:GetDescendants() do
		addOne(rainbow, descendant)
	end
	return rainbow
end

local function updateRainbows()
	local color = rainbowAt(os.clock())
	for _, rainbow in rainbows do
		for _, part in rainbow.tints do
			part.Color = color
		end
		for _, light in rainbow.lights do
			light.Color = color
		end
		for _, label in rainbow.labels do
			label.TextColor3 = color
		end
	end
end

-- Boucle d'image branchée seulement quand il y a quelque chose à colorer.
local function syncRainbowLoop()
	local connection = rainbowConnection
	if colorable > 0 and connection == nil then
		rainbowConnection = RunService.RenderStepped:Connect(updateRainbows)
	elseif colorable == 0 and connection then
		connection:Disconnect()
		rainbowConnection = nil
	end
end

local function forget(rainbow: Rainbow)
	colorable -= #rainbow.tints + #rainbow.lights + #rainbow.labels
	local added = rainbow.added
	if added then
		added:Disconnect()
	end
end

local function addRainbow(model: Instance)
	local old = rainbows[model]
	if old then
		forget(old) -- tag annoncé deux fois : relu une seule fois
	end
	local rainbow = collect(model)
	rainbow.added = model.DescendantAdded:Connect(function(descendant: Instance)
		if rainbows[model] == rainbow and addOne(rainbow, descendant) then
			syncRainbowLoop()
		end
	end)
	rainbows[model] = rainbow
	syncRainbowLoop()
end

local function removeRainbow(model: Instance)
	local rainbow = rainbows[model]
	if rainbow == nil then
		return
	end
	rainbows[model] = nil
	forget(rainbow)
	syncRainbowLoop()
end

function CarryController.IsCarrying(): boolean
	return carrying
end

function CarryController.Start()
	animation = loadAnimationController()
	local bound, problem = pcall(bindHands :: any)
	if not bound then
		handPath = nil
		warn(`[CarryController] objet dans les mains : {problem}`)
	end

	localPlayer:GetAttributeChangedSignal(CARRYING_ATTRIBUTE):Connect(onCarryingChanged)
	localPlayer.CharacterAdded:Connect(watchCharacter)
	-- Cantin 18/12 (CarryVisualOutside) : visuel rangé hors du personnage, reconnu par son attribut CarrierUserId.
	CollectionService:GetInstanceAddedSignal(CARRIED_TAG):Connect(function(model: Instance)
		if model.Name == VISUAL_NAME and model:GetAttribute(CarryVisualFind.CarrierAttribute) == localPlayer.UserId then
			onVisualAdded(model)
		end
	end)
	-- Cantin 21/12 (CarryFadeForAll) : objets portés ou tenus par tous les joueurs.
	CollectionService:GetInstanceAddedSignal(CARRIED_TAG):Connect(fadeForAll)
	CollectionService:GetInstanceRemovedSignal(CARRIED_TAG):Connect(unfade)
	for _, model in CollectionService:GetTagged(CARRIED_TAG) do
		fadeForAll(model)
	end
	local character = localPlayer.Character
	if character then
		watchCharacter(character)
	end
	onCarryingChanged()

	for _, rarity in Rarities.List do
		local colors = rarity.RainbowColors
		if rarity.Rainbow and colors and #colors >= 2 then
			rainbowColors = colors
			break
		end
	end
	if #rainbowColors >= 2 then
		CollectionService:GetInstanceAddedSignal(RAINBOW_TAG):Connect(addRainbow)
		CollectionService:GetInstanceRemovedSignal(RAINBOW_TAG):Connect(removeRainbow)
		for _, model in CollectionService:GetTagged(RAINBOW_TAG) do
			addRainbow(model)
		end
	end
end

return CarryController
