--!strict
-- GuardLifeController (client, 22/12, L-987 ; note de Clément docs/claude/notes/2026-12-22_vigile_sifflote.md) : le vigile de
-- magasin sifflote pendant ses pauses, sursaute quand il remarque quelqu'un, siffle au départ de la poursuite et dort sur
-- une chaise pendant Sleeping Guards. Apparence seulement, chez ce joueur : rien n'est envoyé au serveur, rien n'a de
-- collision, rien ne change la détection, les vitesses ni les chronos.
--
-- L'état vient des attributs que Guard/Life pose sur le modèle (GuardLife, GuardLifeAt, GuardLifeUntil, GuardLifeStore ;
-- Features.GuardLife). Sans attribut (interrupteur coupé, animations pas livrées, vigile de nuit, police) : rien.
-- Valeurs : Config/Guards.Life. Un vigile à plus de Range studs n'a ni piste, ni instance, ni son chez ce joueur.
--
--   Walk    ronde en marche (Walk du serveur, à sa vitesse) ; objet de la main gauche caché
--   Pause   GuardStrollIdle ; une phrase quand son silence est fini et qu'elle tient dans la pause (une note par Beat),
--           sinon GuardHush (lèvres fermées)
--   Notice  GuardHuh ; à Freeze la mélodie se coupe et les notes en l'air tombent ; coupé au départ du trot
--   Sleep   chaise et GuardDoze, « ZZZ » à chaque Snore ; GuardWake finit avec le boost (racheté : il se rendort)
--           L-1057 (Features.MomentSounds) : Guard_Snore sur sa tête, en boucle, coupé dès GuardWake
--   Chase   WhistleRun (WhistleGiant : vigile agrandi), sifflet en main ; OnWhistle au marqueur (ChaseFeelController)
--
-- Visuels de Clément, cherchés à chaque usage, absents = rien : Assets/UI/BB_GuardNote et BB_GuardSnore,
-- Assets/Guards/Vigile_Accessoires/Chaise et Sifflet, Assets/Sounds/Guard_Hum_1 à _3 (Features.GuardWhistleSound).
--
-- API (client) :
--   GuardLifeController.WillWhistle(model) -> boolean   ce vigile sifflera par son animation (pas encore fait)
--   GuardLifeController.OnWhistle(fn)                   fn(model) au marqueur Whistle
--   GuardLifeController.GetState(model) -> table?       pour un banc ou un test dans Studio

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Life = (require(Shared:WaitForChild("Config"):WaitForChild("Guards")) :: any).Life
local GuardSpecs = (require(Shared:WaitForChild("Contract"):WaitForChild("Animations")) :: any).Guard
local AnimPlayer = require(Shared:WaitForChild("Anim"):WaitForChild("AnimPlayer")) :: any
local MarkerSounds = require(Shared:WaitForChild("Anim"):WaitForChild("MarkerSounds")) :: any
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures")) :: any
-- L-1057 (Shared/MomentSounds, Features.MomentSounds) : Guard_Snore tant qu'un vigile dort. Absent : rien.
local moments: any = (function(): any
	local module = Shared:FindFirstChild("MomentSounds")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

local ACTIVE_FOLDER = "ActiveGuards" -- GuardService
local FOLDER_NAME = "GuardLife" -- Workspace, chez ce client : chaise et sifflet
local FLASHLIGHT = "TOOL_Guard_Flashlight" -- Guard/Flashlight
local AUDIO_GROUP = "GuardLife" -- écouteur et émetteurs de ce module, à part de tout autre
local RANGE_EVERY = 0.25 -- s entre deux contrôles de distance
local WHISTLE_LATE = 0.5 -- s : départ vu plus tard que ça (joueur arrivé en cours) : pas de sifflet
local SNORE_SOUND = "Guard_Snore"
local SNORE_RETRY = 1 -- s : au moins entre deux départs du ronflement (son pas encore posé, ou très court)
local FADE_NOTE = 0.5 -- s, fin de vie d'une note ou d'un « Z »

type Sign = {
	gui: BillboardGui,
	images: { [ImageLabel]: number }, -- transparence de Clément
	born: number,
	from: Vector3,
	fallAt: number?, -- heure de la rupture (Freeze)
	fallTo: Vector3?,
	popAt: number?,
	size: UDim2,
}
type Audio = {
	player: any,
	filter: any,
	fader: any,
	all: { Instance },
	clear: number, -- 0 étouffé … 1 clair
	cutAt: number?,
}
type Rec = {
	model: Model,
	near: boolean,
	state: string?, -- état montré
	anims: any,
	left: { [Instance]: number }?, -- pièces cachées → valeur d'avant
	right: { [Instance]: number }?,
	silenceUntil: number,
	phraseEnd: number?,
	beats: number, -- notes encore à poser
	lastPhrase: number,
	hushing: boolean,
	notes: { Sign },
	snores: { Sign },
	snoreAt: { number }, -- « Z » à venir (os.clock)
	chair: Model?,
	chairAt: CFrame?,
	wakeAt: number?, -- os.clock de GuardWake
	whistleAt: number?,
	whistleTime: number,
	whistled: boolean,
	whistle: Model?,
	audio: Audio?,
	snoring: Sound?, -- ronflement en cours (Guard_Snore)
	snoringNext: number, -- os.clock : pas de nouveau départ avant
}

local GuardLifeController = {}

local player = Players.LocalPlayer
local records: { [Model]: Rec } = {}
local listeners: { (Model) -> () } = {}
local random = Random.new()
local rangeAt = 0
local listener: Instance? = nil

local function assets(...: string): Instance?
	local current: Instance? = ReplicatedStorage:FindFirstChild("Assets")
	for _, name in { ... } do
		current = if current then current:FindFirstChild(name) else nil
	end
	return current
end

local function rootOf(model: Model): BasePart?
	local root = model:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

local function headOf(model: Model): BasePart?
	local head = model:FindFirstChild("Head")
	return if head and head:IsA("BasePart") then head else nil
end

local function groundOf(model: Model, root: BasePart): number
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	return root.Position.Y - root.Size.Y / 2 - (if humanoid then humanoid.HipHeight else 2)
end

local function distanceTo(model: Model): number
	local root = rootOf(model)
	local character = player.Character
	local mine = if character then rootOf(character) else nil
	local camera = Workspace.CurrentCamera
	local from = if mine then mine.Position elseif camera then camera.CFrame.Position else nil
	return if root and from then (root.Position - from).Magnitude else math.huge
end

local function sameStore(rec: Rec): boolean
	local store = rec.model:GetAttribute("GuardLifeStore")
	return store ~= nil and player:GetAttribute("StealthStore") == store
end

local function timeLeft(rec: Rec): number
	local untilAt = rec.model:GetAttribute("GuardLifeUntil")
	return if type(untilAt) == "number" then untilAt - Workspace:GetServerTimeNow() else math.huge
end

-- Objets en main ------------------------------------------------------------------------------------------------

local function hide(model: Model, names: { string }): { [Instance]: number }
	local before: { [Instance]: number } = {}
	for _, name in names do
		local object = model:FindFirstChild(name, true)
		if object then
			local list = object:GetDescendants()
			table.insert(list, object)
			for _, inst in list do
				if inst:IsA("BasePart") or inst:IsA("Decal") then
					before[inst] = (inst :: any).LocalTransparencyModifier;
					(inst :: any).LocalTransparencyModifier = 1
				end
			end
		end
	end
	return before
end

local function restore(before: { [Instance]: number }?)
	if before then
		for inst, value in before do
			(inst :: any).LocalTransparencyModifier = value
		end
	end
end

local function hideLeft(rec: Rec, hidden: boolean)
	if hidden and rec.left == nil then
		rec.left = hide(rec.model, Life.LeftHand)
	elseif not hidden and rec.left then
		restore(rec.left)
		rec.left = nil
	end
end

-- Signes : notes et « ZZZ » -----------------------------------------------------------------------------------------

local function newSign(rec: Rec, template: string, from: Vector3, scale: number): Sign?
	local model = assets("UI", template)
	local head = headOf(rec.model)
	local gui = player:FindFirstChildOfClass("PlayerGui")
	if model == nil or not model:IsA("BillboardGui") or head == nil or gui == nil then
		return nil
	end
	local copy = model:Clone()
	local size = copy.Size
	copy.Size = UDim2.new(size.X.Scale * scale, size.X.Offset * scale, size.Y.Scale * scale, size.Y.Offset * scale)
	copy.Adornee = head
	copy.AlwaysOnTop = sameStore(rec) -- sinon le mur le cache et la vitre le laisse voir
	copy.MaxDistance = Life.SignDistance
	copy.Enabled = true
	local images: { [ImageLabel]: number } = {}
	for _, inst in copy:GetDescendants() do
		if inst:IsA("ImageLabel") then
			images[inst] = inst.ImageTransparency
		end
	end
	copy.Parent = gui
	return { gui = copy, images = images, born = os.clock(), from = from, fallAt = nil, fallTo = nil, popAt = nil, size = copy.Size }
end

local function fade(sign: Sign, alpha: number)
	for image, base in sign.images do
		image.ImageTransparency = base + (1 - base) * math.clamp(alpha, 0, 1)
	end
end

local function clearSigns(list: { Sign })
	for _, sign in list do
		sign.gui:Destroy()
	end
	table.clear(list)
end

local function addNote(rec: Rec)
	local cfg = Life.Notes
	if rec.beats <= 0 or #rec.notes >= cfg.Max then
		return
	end
	rec.beats -= 1
	local side = if rec.beats % 2 == 0 then 1 else -1
	local sign = newSign(rec, "BB_GuardNote", Vector3.new(0.8 * side, 1, 0), 1)
	if sign then
		local double = rec.beats % 2 == 0
		for _, name in { "Icon", "IconDouble" } do
			local icon = sign.gui:FindFirstChild(name, true)
			if icon and icon:IsA("GuiObject") then
				icon.Visible = double == (name == "IconDouble")
			end
		end
		table.insert(rec.notes, sign)
	end
end

-- Freeze : les notes en l'air se figent, puis tombent au sol devant ses jambes, côté caméra.
local function dropNotes(rec: Rec, clock: number)
	local root, head, camera = rootOf(rec.model), headOf(rec.model), Workspace.CurrentCamera
	if root == nil or head == nil then
		return
	end
	local toward = if camera then (camera.CFrame.Position - root.Position) * Vector3.new(1, 0, 1) else Vector3.zero
	local flat = if toward.Magnitude > 0.1 then toward.Unit else root.CFrame.LookVector
	for i, sign in rec.notes do
		if sign.fallAt == nil then
			sign.from = sign.gui.StudsOffsetWorldSpace
			sign.fallAt = clock
			local spread = flat:Cross(Vector3.yAxis) * (i - 2)
			sign.fallTo = root.Position + flat * 2 + spread - head.Position
				+ Vector3.new(0, groundOf(rec.model, root) - root.Position.Y + 0.3, 0)
		end
	end
end

local function stepNotes(rec: Rec, clock: number)
	local cfg = Life.Notes
	for i = #rec.notes, 1, -1 do
		local sign = rec.notes[i]
		local done
		if sign.fallAt and sign.fallTo then
			local p = math.clamp((clock - sign.fallAt - cfg.FreezeHold) / (cfg.FallEnd - cfg.FreezeHold), 0, 1)
			local drop = math.min(p * 2, 1) -- au sol à mi-course, puis il s'efface
			sign.gui.StudsOffsetWorldSpace = sign.from:Lerp(sign.fallTo, drop * drop)
			fade(sign, p * 2 - 1)
			done = p >= 1
		else
			local age = clock - sign.born
			sign.gui.StudsOffsetWorldSpace = sign.from + Vector3.new(0, cfg.Rise * math.min(age / cfg.Life, 1), 0)
			fade(sign, (age - cfg.Life + FADE_NOTE) / FADE_NOTE)
			done = age >= cfg.Life
		end
		if done or sign.gui.Parent == nil then
			sign.gui:Destroy()
			table.remove(rec.notes, i)
		end
	end
end

local function popSnores(rec: Rec, clock: number)
	table.clear(rec.snoreAt)
	for _, sign in rec.snores do
		sign.popAt = sign.popAt or clock
	end
end

local function stepSnores(rec: Rec, clock: number)
	local cfg = Life.Snore
	while rec.snoreAt[1] and clock >= rec.snoreAt[1] do
		table.remove(rec.snoreAt, 1)
		local i = #cfg.Scales - #rec.snoreAt -- la 1re petite, la 3e grande
		local sign = newSign(rec, "BB_GuardSnore", Vector3.new(cfg.Side + (i - 1) * cfg.Step, 0.5 + (i - 1) * cfg.Rise, 0), cfg.Scales[i])
		if sign then
			sign.gui.StudsOffset = sign.from -- à droite de la tête vu de la caméra
			table.insert(rec.snores, sign)
		end
	end
	for i = #rec.snores, 1, -1 do
		local sign = rec.snores[i]
		local age = clock - sign.born
		local pop = if sign.popAt then math.clamp((clock - sign.popAt) / cfg.PopTime, 0, 1) else 0
		if sign.popAt then
			local k = 1 + (cfg.PopScale - 1) * pop
			local size = sign.size
			sign.gui.Size = UDim2.new(size.X.Scale * k, size.X.Offset * k, size.Y.Scale * k, size.Y.Offset * k)
		end
		fade(sign, math.max(pop, (age - cfg.Life + FADE_NOTE) / FADE_NOTE))
		if pop >= 1 or age >= cfg.Life or sign.gui.Parent == nil then
			sign.gui:Destroy()
			table.remove(rec.snores, i)
		end
	end
end

-- Son du sifflotement (Features.GuardWhistleSound) --------------------------------------------------------------------

local function wire(from: Instance, to: Instance): Instance
	local link = Instance.new("Wire") :: any
	link.SourceInstance = from
	link.TargetInstance = to
	link.Parent = to
	return link
end

-- Écouteur de ce joueur, un seul pour tous les vigiles (sans lui, un AudioEmitter reste muet).
local function ensureListener()
	local camera = Workspace.CurrentCamera
	if camera == nil or (listener and listener.Parent == camera) then
		return
	end
	if listener then
		listener:Destroy()
	end
	local ear = Instance.new("AudioListener") :: any
	ear.Name = "GuardLifeListener"
	ear.AudioInteractionGroup = AUDIO_GROUP
	local output = SoundService:FindFirstChild("GuardLifeOutput")
	if output == nil then
		output = Instance.new("AudioDeviceOutput");
		(output :: Instance).Name = "GuardLifeOutput";
		(output :: Instance).Parent = SoundService
	end
	local link = wire(ear, output :: Instance)
	link.Parent = ear
	ear.Parent = camera
	listener = ear
end

local function windowBroken(rec: Rec): boolean
	local id = rec.model:GetAttribute("GuardLifeStore")
	for _, store in CollectionService:GetTagged("NPCStore") do
		if store.Name == id then
			local window = store:FindFirstChild("Window")
			return window ~= nil and window:GetAttribute("Broken") == true
		end
	end
	return false
end

local function mix(audio: Audio)
	local muffled, clear = Life.Muffled, Life.Clear
	audio.filter.Frequency = muffled.Frequency * (clear.Frequency / muffled.Frequency) ^ audio.clear
	local cut = if audio.cutAt then math.clamp(1 - (os.clock() - audio.cutAt) / Life.CutTime, 0, 1) else 1
	audio.fader.Volume = (muffled.Volume + (clear.Volume - muffled.Volume) * audio.clear) * cut
end

local function dropAudio(rec: Rec)
	local audio = rec.audio
	if audio then
		rec.audio = nil
		for _, inst in audio.all do
			inst:Destroy()
		end
	end
end

local function playPhrase(rec: Rec, template: Sound)
	local head = headOf(rec.model)
	if head == nil then
		return
	end
	ensureListener()
	if rec.audio == nil then
		local source = Instance.new("AudioPlayer") :: any
		local filter = Instance.new("AudioFilter") :: any
		local fader = Instance.new("AudioFader") :: any
		local emitter = Instance.new("AudioEmitter") :: any
		filter.FilterType = (Enum :: any).AudioFilterType.Lowpass12dB
		filter.Q = Life.FilterQ
		emitter.AudioInteractionGroup = AUDIO_GROUP
		emitter:SetDistanceAttenuation(Life.Rolloff)
		local all: { Instance } = { source, filter, fader, emitter, wire(source, filter), wire(filter, fader), wire(fader, emitter) }
		for i = 1, 4 do
			all[i].Name = "GuardLife_" .. all[i].ClassName
			all[i].Parent = head
		end
		local made: Audio = { player = source, filter = filter, fader = fader, all = all, clear = 0, cutAt = nil }
		rec.audio = made
	end
	local a = rec.audio :: Audio
	a.cutAt = nil
	a.clear = if windowBroken(rec) then 1 else 0
	local sfx = player:GetAttribute("SfxVolume")
	a.player.Asset = template.SoundId
	a.player.Volume = template.Volume * (if type(sfx) == "number" then sfx else 1)
	mix(a)
	a.player.TimePosition = 0
	a.player:Play()
end

local function stepAudio(rec: Rec, dt: number)
	local audio = rec.audio
	if audio == nil or (rec.phraseEnd == nil and audio.cutAt == nil) then
		return
	end
	if windowBroken(rec) then
		audio.clear = math.min(audio.clear + dt / Life.BreakTime, 1)
	else
		audio.clear = math.max(audio.clear - dt / Life.RepairTime, 0)
	end
	mix(audio)
	if audio.cutAt and os.clock() - audio.cutAt >= Life.CutTime then
		audio.cutAt = nil
		audio.player:Stop()
	end
end

-- Phrases et silences ---------------------------------------------------------------------------------------------------

local function hush(rec: Rec, on: boolean)
	if on == rec.hushing then
		return
	end
	rec.hushing = on
	if on then
		rec.anims:Play("GuardHush", Life.HushFade)
	else
		rec.anims:Stop("GuardHush", Life.HushFade)
	end
end

local function endPhrase(rec: Rec, cut: boolean)
	if rec.phraseEnd == nil then
		return
	end
	rec.phraseEnd = nil
	rec.beats = 0
	rec.silenceUntil = os.clock() + random:NextNumber(Life.SilenceMin, Life.SilenceMax)
	if cut and rec.audio then
		rec.audio.cutAt = os.clock()
	end
end

-- Appelé au début de la pause (image 0 de la boucle) et à chaque Beat : une phrase entière, ou rien.
local function tryPhrase(rec: Rec, clock: number)
	if rec.phraseEnd or clock < rec.silenceUntil then
		return
	end
	local withSound = LiveFeatures.On("GuardWhistleSound") and distanceTo(rec.model) <= Life.SoundRange
	local left = timeLeft(rec)
	local picks: { number } = {}
	for i, phrase in Life.Phrases do
		if i ~= rec.lastPhrase and (if withSound then phrase.Time else phrase.Beats * Life.Beat) <= left then
			table.insert(picks, i)
		end
	end
	if #picks == 0 then
		return
	end
	local index = picks[random:NextInteger(1, #picks)]
	local phrase = Life.Phrases[index]
	local template = if withSound then MarkerSounds.find(phrase.Sound) else nil
	rec.lastPhrase = index
	rec.beats = phrase.Beats
	rec.phraseEnd = clock + (if template then phrase.Time else phrase.Beats * Life.Beat)
	hush(rec, false)
	if template then
		playPhrase(rec, template)
	end
end

-- Accessoires -------------------------------------------------------------------------------------------------------------

local function accessory(name: string, scale: number): Model?
	local template = assets("Guards", Life.Accessories, name)
	if template == nil or not template:IsA("Model") then
		return nil
	end
	local copy = template:Clone()
	copy:ScaleTo(template:GetScale() * scale)
	for _, inst in copy:GetDescendants() do
		if inst:IsA("BasePart") then
			inst.CanCollide = false
			inst.CanTouch = false
			inst.CanQuery = false
			inst.Massless = true
			inst.Anchored = true
		end
	end
	return copy
end

local function put(copy: Model)
	local folder = Workspace:FindFirstChild(FOLDER_NAME)
	if folder == nil then
		local created = Instance.new("Folder")
		created.Name = FOLDER_NAME
		created.Parent = Workspace
		folder = created
	end
	copy.Parent = folder
end

local function dropChair(rec: Rec)
	if rec.chair then
		rec.chair:Destroy()
	end
	rec.chair, rec.chairAt = nil, nil
end

local function placeChair(rec: Rec)
	dropChair(rec)
	local root = rootOf(rec.model)
	local copy = if root then accessory(Life.Chair.Name, rec.model:GetScale()) else nil
	if root == nil or copy == nil then
		return
	end
	local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	local at = Vector3.new(root.Position.X, groundOf(rec.model, root), root.Position.Z)
	local frame = CFrame.lookAt(at, at + (if look.Magnitude > 0.01 then look.Unit else Vector3.zAxis))
	copy:PivotTo(frame)
	put(copy)
	rec.chair, rec.chairAt = copy, frame
end

-- Au réveil la chaise recule et bascule en arrière sur son bord arrière, puis disparaît.
local function stepChair(rec: Rec, clock: number)
	local chair, at, wakeAt = rec.chair, rec.chairAt, rec.wakeAt
	if chair == nil or at == nil or wakeAt == nil then
		return
	end
	local cfg = Life.Chair
	local age = clock - wakeAt
	if age >= Life.WakeLead + cfg.GoneAfter then
		dropChair(rec)
		return
	end
	local p = math.clamp((age - cfg.FallFrom) / (cfg.FallTo - cfg.FallFrom), 0, 1)
	if p > 0 and chair:GetAttribute("Down") ~= true then
		local edge = chair:GetExtentsSize().Z / 2
		chair:PivotTo(at * CFrame.new(0, 0, cfg.SlideDistance * p + edge) * CFrame.Angles(math.rad(90) * p * p, 0, 0) * CFrame.new(0, 0, -edge))
		if p >= 1 then
			chair:SetAttribute("Down", true)
		end
	end
end

local function dropWhistle(rec: Rec)
	if rec.whistle then
		rec.whistle:Destroy()
		rec.whistle = nil
	end
end

local function holdWhistle(rec: Rec)
	local hand = rec.model:FindFirstChild("RightHand", true)
	local copy = accessory(Life.Whistle.Name, rec.model:GetScale())
	local handle = if copy then copy:FindFirstChild("Handle", true) else nil
	if copy == nil or hand == nil or not hand:IsA("BasePart") or handle == nil or not handle:IsA("BasePart") then
		return
	end
	-- Déjà dans la main et plus ancré avant d'entrer dans le jeu : une pièce ancrée soudée à sa main retiendrait le vigile.
	copy:PivotTo(hand.CFrame * handle.CFrame:Inverse() * copy:GetPivot())
	for _, part in copy:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = false
			if part ~= handle then
				local link = Instance.new("WeldConstraint")
				link.Part0, link.Part1 = handle, part
				link.Parent = part
			end
		end
	end
	local weld = Instance.new("Weld")
	weld.Part0, weld.Part1 = hand, handle -- sans décalage (note)
	weld.Parent = handle
	put(copy)
	rec.whistle = copy
end

-- Sifflet terminé (ou coupé par une capture) : objets rendus aux deux mains.
local function endWhistle(rec: Rec)
	rec.whistleAt = nil
	dropWhistle(rec)
	restore(rec.right)
	rec.right = nil
	hideLeft(rec, false)
end

-- États -----------------------------------------------------------------------------------------------------------------------

-- Pose de fond (GuardStrollIdle, GuardDoze) : publiées en priorité Idle comme l'Idle que le serveur joue sans arrêt ; à
-- priorité égale Roblox mélangerait les deux. Montée à Movement chez ce client, sans toucher à l'animation.
local function playPose(rec: Rec, name: string, elapsed: number)
	local track: any = rec.anims:Play(name, Life.Fade)
	if track then
		track.Priority = Enum.AnimationPriority.Movement
		if elapsed > 1 and track.Length > 0 then
			track.TimePosition = elapsed % track.Length -- joueur arrivé en cours
		end
	end
end

local function sleepPose(rec: Rec, elapsed: number)
	rec.wakeAt = nil
	rec.anims:Stop("GuardWake", Life.Fade)
	playPose(rec, "GuardDoze", elapsed)
	placeChair(rec)
end

local function wake(rec: Rec, clock: number)
	rec.wakeAt = clock
	popSnores(rec, clock)
	rec.anims:Play("GuardWake", 0.1)
	rec.anims:Stop("GuardDoze", 0.1)
end

local function whistleName(model: Model): string?
	local folder = model:FindFirstChild("Animations")
	if folder == nil then
		return nil
	elseif model:GetScale() > 1.01 and folder:FindFirstChild("WhistleGiant") then
		return "WhistleGiant"
	end
	return if folder:FindFirstChild("WhistleRun") then "WhistleRun" else nil
end

local function makeAnims(rec: Rec): any
	local model = rec.model
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local animator = if humanoid then humanoid:FindFirstChildOfClass("Animator") else nil
	if animator == nil then
		return nil
	end
	local anims = AnimPlayer.new(animator, AnimPlayer.modelFolder(model), GuardSpecs, model.Name)
	anims:OnMarker("GuardStrollIdle", "Beat", function()
		if rec.state == "Pause" then
			tryPhrase(rec, os.clock())
			addNote(rec)
		end
	end)
	anims:OnMarker("GuardHuh", "Freeze", function()
		endPhrase(rec, true)
		dropNotes(rec, os.clock())
	end)
	anims:OnMarker("GuardDoze", "Snore", function()
		if rec.state == "Sleep" and rec.wakeAt == nil then
			local clock = os.clock()
			table.clear(rec.snoreAt)
			for i = 1, #Life.Snore.Scales do
				rec.snoreAt[i] = clock + (i - 1) * Life.Snore.Every
			end
		end
	end)
	anims:OnMarker("GuardDoze", "Startle", function()
		popSnores(rec, os.clock())
	end)
	for _, name in { "WhistleRun", "WhistleGiant" } do
		anims:OnMarker(name, "Whistle", function()
			if rec.whistleAt and not rec.whistled then
				rec.whistled = true
				for _, fn in listeners do
					task.spawn(fn, model)
				end
			end
		end)
	end
	return anims
end

local function enter(rec: Rec, state: string?)
	local before = rec.state
	local clock = os.clock()
	if state ~= nil and rec.anims == nil then
		rec.anims = makeAnims(rec)
		if rec.anims == nil then
			return -- Animator pas encore arrivé (streaming) : nouvel essai au prochain contrôle
		end
	end
	rec.state = state
	local startedAt = rec.model:GetAttribute("GuardLifeAt")
	local elapsed = if type(startedAt) == "number" then math.max(Workspace:GetServerTimeNow() - startedAt, 0) else 0

	-- Ce que l'état d'avant laisse.
	if before == "Pause" then
		hush(rec, false)
		rec.anims:Stop("GuardStrollIdle", Life.Fade)
		if state ~= "Notice" then
			endPhrase(rec, true) -- Notice : coupée à Freeze
		end
	elseif before == "Notice" then
		endPhrase(rec, true) -- marqueur pas arrivé
		dropNotes(rec, clock)
		rec.anims:Stop("GuardHuh", 0.1)
		rec.silenceUntil = 0 -- il reprend par une phrase
	elseif before == "Sleep" then
		popSnores(rec, clock)
		rec.anims:Stop("GuardDoze", Life.Fade)
		rec.wakeAt = rec.wakeAt or clock -- GuardWake finit seul, la chaise part
	elseif before == "Chase" then
		for _, name in { "WhistleRun", "WhistleGiant" } do
			rec.anims:Stop(name, Life.WhistleFade)
		end
		endWhistle(rec)
	end

	if state == "Pause" then
		playPose(rec, "GuardStrollIdle", elapsed)
		tryPhrase(rec, clock)
		hush(rec, rec.phraseEnd == nil)
	elseif state == "Notice" then
		local track: any = rec.anims:GetTrack("GuardHuh")
		if track and (track.Length <= 0 or elapsed < track.Length) then
			rec.anims:Play("GuardHuh", 0.1)
		end
	elseif state == "Sleep" then
		sleepPose(rec, elapsed)
	elseif state == "Chase" then
		local name = whistleName(rec.model)
		if name and elapsed <= WHISTLE_LATE then
			local track: any = rec.anims:Play(name, Life.WhistleFade)
			if track then
				rec.whistleAt = clock
				rec.whistleTime = if track.Length > 0 then track.Length else 1
				rec.whistled = false
				rec.right = hide(rec.model, { FLASHLIGHT })
			end
		end
	end
	hideLeft(rec, state ~= nil and (state ~= "Chase" or rec.whistleAt ~= nil))
end

-- Ronflement (L-1057) : en boucle sur sa tête tant qu'il dort, coupé net dès qu'il se réveille. Une copie se joue en entier, puis la
-- suivante : Looped est retiré, une copie en boucle serait coupée au milieu à la fin de sa vie (MarkerSounds, 10 s).
local function hushSnore(rec: Rec)
	local sound = rec.snoring
	rec.snoring = nil
	if sound then
		sound:Destroy()
	end
end

local function stepSnoring(rec: Rec, clock: number)
	local asleep = moments ~= nil and rec.state == "Sleep" and rec.wakeAt == nil
	local sound = rec.snoring
	if sound and (not asleep or sound.Parent == nil or not moments.On()) then
		hushSnore(rec)
	end
	if asleep and rec.snoring == nil and clock >= rec.snoringNext then
		rec.snoringNext = clock + SNORE_RETRY
		local at = headOf(rec.model) or rootOf(rec.model)
		local started: Sound? = if at then moments.Play(SNORE_SOUND, at) else nil
		if started then
			started.Looped = false
		end
		rec.snoring = started
	end
end

-- Plus rien chez ce joueur : trop loin, vigile parti, erreur.
local function release(rec: Rec)
	rec.near = false
	rec.state = nil
	if rec.anims then
		rec.anims:Destroy()
		rec.anims = nil
	end
	endWhistle(rec)
	clearSigns(rec.notes)
	clearSigns(rec.snores)
	table.clear(rec.snoreAt)
	hushSnore(rec)
	dropChair(rec)
	dropAudio(rec)
	rec.phraseEnd, rec.beats, rec.hushing, rec.wakeAt = nil, 0, false, nil
end

local function stepRec(rec: Rec, clock: number, dt: number)
	local wanted = rec.model:GetAttribute("GuardLife") :: string?
	if wanted ~= rec.state then
		enter(rec, wanted)
	end
	if rec.phraseEnd and clock >= rec.phraseEnd then
		endPhrase(rec, false)
		hush(rec, rec.state == "Pause")
	end
	if rec.state == "Sleep" then
		local left = timeLeft(rec)
		if rec.wakeAt == nil and left <= Life.WakeLead then
			wake(rec, clock)
		elseif rec.wakeAt and left > Life.WakeLead then
			sleepPose(rec, 0) -- boost racheté pendant le réveil
		end
	end
	local whistleAt = rec.whistleAt
	if whistleAt then
		local age = clock - whistleAt
		if age >= Life.Whistle.ShowAt and age < Life.Whistle.HideAt then
			if rec.whistle == nil then
				holdWhistle(rec)
			end
		else
			dropWhistle(rec)
		end
		if age >= rec.whistleTime then
			endWhistle(rec)
		end
	end
	if #rec.notes > 0 then
		stepNotes(rec, clock)
	end
	if #rec.snores > 0 or #rec.snoreAt > 0 then
		stepSnores(rec, clock)
	end
	stepSnoring(rec, clock)
	stepChair(rec, clock)
	stepAudio(rec, dt)
end

local function step(dt: number)
	if next(records) == nil then
		return
	end
	local clock = os.clock()
	local check = clock >= rangeAt
	if check then
		rangeAt = clock + RANGE_EVERY
	end
	for model, rec in records do
		if check then
			-- Sans attribut et sans rien de monté, un vigile (nuit, police, animations absentes) ne coûte qu'une lecture.
			local shown = model:GetAttribute("GuardLife") ~= nil
			local distance = if rec.near or shown then distanceTo(model) else math.huge
			if rec.near and distance > Life.RangeKeep then
				release(rec)
			elseif not rec.near and shown and distance <= Life.Range then
				rec.near = true
			end
		end
		if rec.near then
			local ok, err = pcall(stepRec :: any, rec, clock, dt)
			if not ok then
				warn(`[GuardLifeController] {model.Name} : {err}`)
				release(rec)
				rangeAt = clock + 5 -- pas d'erreur à chaque image
			end
		end
	end
end

local function track(child: Instance)
	if not child:IsA("Model") or records[child] then
		return
	end
	records[child] = {
		model = child,
		near = false,
		state = nil,
		anims = nil,
		left = nil,
		right = nil,
		silenceUntil = os.clock() + random:NextNumber(Life.SilenceMin, Life.SilenceMax),
		phraseEnd = nil,
		beats = 0,
		lastPhrase = 0,
		hushing = false,
		notes = {},
		snores = {},
		snoreAt = {},
		chair = nil,
		chairAt = nil,
		wakeAt = nil,
		whistleAt = nil,
		whistleTime = 1,
		whistled = false,
		whistle = nil,
		audio = nil,
		snoring = nil,
		snoringNext = 0,
	}
end

local function untrack(child: Instance)
	local rec = records[child :: Model]
	if rec then
		records[child :: Model] = nil
		release(rec)
	end
end

local function watch(folder: Instance)
	folder.ChildAdded:Connect(track)
	folder.ChildRemoved:Connect(untrack)
	for _, child in folder:GetChildren() do
		track(child)
	end
end

-- API ---------------------------------------------------------------------------------------------------------------------

function GuardLifeController.WillWhistle(model: Model?): boolean
	local rec = if model then records[model] else nil
	if rec == nil or not LiveFeatures.On("GuardLife") or whistleName(rec.model) == nil then
		return false
	end
	if rec.state == "Chase" then
		return rec.whistleAt ~= nil and not rec.whistled
	end
	return distanceTo(rec.model) <= Life.Range
end

function GuardLifeController.OnWhistle(fn: (Model) -> ())
	table.insert(listeners, fn)
end

function GuardLifeController.GetState(model: Model): any
	return records[model]
end

function GuardLifeController.Start()
	local folder = Workspace:FindFirstChild(ACTIVE_FOLDER)
	if folder then
		watch(folder)
	else
		local connection: RBXScriptConnection? = nil
		connection = Workspace.ChildAdded:Connect(function(child: Instance)
			if child.Name == ACTIVE_FOLDER and connection then
				connection:Disconnect()
				connection = nil
				watch(child)
			end
		end)
	end
	RunService.Heartbeat:Connect(step)
end

return GuardLifeController
