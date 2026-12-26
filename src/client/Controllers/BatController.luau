--!strict
-- BatController (client, DEV-043 et DEV-048) : la batte vue par le joueur (Partie 1, 6.2 et 9.4 ;
-- serveur : BatService ; la batte elle-même est donnée par ToolService ; valeurs : Config/Bat).
-- Rien de ce qui compte ne se décide ici : cible, recharge, portée, effet et ramassage sont au serveur.
--
--   - Coup : quand le joueur active la batte (clic ou tap : Tool.Activated du Tool qui porte
--     l'attribut BatTool), au plus une fois toutes les Bat.Cooldown s, personnage vivant, batte en
--     main, mains vides (attribut Carrying) et pas étourdi : il joue SwingBat (AnimationController
--     s'il est là) et envoie SwingBat au serveur quand le coup touche, au marqueur Impact de
--     l'animation (2.4), comme les coups sur les vitrines (HitController) :
--       - SwingBat pas livrée (ou AnimationController absent) : SwingBat part au clic ;
--       - marqueur pas arrivé après Bat.ImpactMaxWait s : le coup part quand même ;
--       - au moment d'envoyer, la batte doit être encore en main et le personnage vivant, sinon le
--         coup est abandonné (le serveur l'aurait refusé).
--     Corps entier (Clément 26/12, Features.BatFullSwing / …Dev) : à l'arrêt, SwingBat_Full à la place de SwingBat ; le joueur qui se
--     met à marcher pendant ce coup le finit en SwingBat, au même moment du geste (Shared/Anim/BodyHits, la règle des armes). Même
--     marqueur Impact, un seul coup. Coupé, ou SwingBat_Full pas livrée : SwingBat toujours.
--     Même dans le vide : c'est le serveur qui choisit la cible. Le son du coup est celui du
--     marqueur (MarkerSounds : SwingBat_Impact, un souffle, joué par AnimationController). Coup qui
--     touche (vague 26) : Bat.HitSound (SwingBat_Hit) en 3D sur la cible, chez chaque client, quand
--     l'attribut BatStun d'un joueur apparaît (BatService le pose à chaque coup réussi). Cantin 21/12
--     (Features.BatServerRewind / …Dev) : chez le frappeur, ce son part dès l'Impact sur le joueur qu'il voit
--     touché (predictHit), et la confirmation du serveur ne le rejoue pas. Le son seulement : l'effet est au serveur.
--     L-986 (Cantin 22/12, Features.SafeHitInPlace / …Dev) : coup léger en zone safe (BatPush, BatPushSide) : la cible encaisse
--     sur place (Pushed, _Hands avec un outil ou un objet porté, _Mirror touchée à droite) ; effet Bat.SafeHit.Effect au côté
--     de sa tête et son Bat.SafeHit.Sound chez tous ; arrêt sur image chez elle et chez le frappeur, qui voit et entend tout
--     dès l'Impact (predictPush). Pas encore livrés : Bat.HitSound seul.
--     25/12 (Features.BatSeenHit / …Dev, avec BatServerRewind ; Config/Bat.SeenHit) : le souffle (son du marqueur) part au clic avec
--     le geste ; quelqu'un à portée à l'écran dès le clic : SwingBat part au clic, et la réponse du serveur est souvent là à
--     l'Impact ; personne : à l'Impact, comme avant, sauf un coup vu manqué de peu, qui ne part pas (le serveur, qui voit en retard,
--     pourrait le compter). À l'Impact, l'effet et le son de choc : touche confirmée, ou touche sûre (sureHit) ; sinon rien
--     d'autre que le souffle, et ils viennent avec la confirmation.
--     26/12 (L-580, Features.BatImpactFeel / …Dev ; Config/Bat.ImpactFeel ; Shared/Anim/BatImpact) : tous les coups partent plus
--     franchement et la batte laisse sa traînée (SwingTrail) ; un coup qui touche dans la rue s'arrête 0,12 s, secoue la caméra du
--     frappeur et plie la cible sur la batte. SwingBat dit alors au serveur si le coup part au clic (true) ou à l'Impact (false).
--   - Étourdi par un coup (attribut BatStun du joueur local, posé par BatService) : « Knockback »
--     → Knockback, puis Stunned tant que l'attribut reste ; « Stun » → Stunned tant qu'il reste ; « Launch » (L-580) →
--     BatLaunchShort au contact (attribut BatLaunch), puis Stunned.
--     Fin (attribut retiré) : Stunned s'arrête. Animations pas livrées : rien ne se joue.
--   - Colis tombé au sol après un coup (modèles de Workspace/CarryDrops portant BatDrop, posés par
--     CarryService) : ProximityPrompt Bat.GrabActionText (« Grab ») / « Premium Box », maintien
--     Bat.DroppedGrabTime, portée Bat.DroppedGrabMaxDistance − 0,5, active mains vides et pas
--     étourdi. Début du maintien : GrabDropped(dropId) ; invite déclenchée : GrabDropped(dropId)
--     une seconde fois et animation Grab. Les colis du camion (TruckBox) restent à TruckController.
--   - Alerte de vol (TheftAlert(true), envoyée par PvPService à la victime ; 6.2 usage 1,
--     PvP.AutoEquipBatOnAlert) : la batte s'équipe toute seule, si le joueur ne porte rien.
--
-- Lu sur les objets (rien n'est cherché par chemin) : attributs BatTool (Tool, ToolService),
-- Carrying (Player, CarryService), BatStun (Player, BatService), DropId, BoxRarity et BatDrop (colis au
-- sol, CarryService) ; ItemId, MutationSize, MutationEffect (objet NPCItem au sol, L-112 : son nom sur l'invite).
-- API (client) : BatController.SwungAt() -> number   heure (os.clock) du dernier clic compté : le film du home run part de là (L-1050)

local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Bat = require(Config:WaitForChild("Bat"))
local Items = require(Config:WaitForChild("Items"))
local Mutations = require(Config:WaitForChild("Mutations"))
local PvP = require(Config:WaitForChild("PvP"))
-- Cantin 21/12 : lus sans faire échouer un faux arbre de banc plus ancien (absents : son à la confirmation, comme avant).
local function optionalConfig(name: string): any
	local module = Config:FindFirstChild(name)
	if module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end
local Features: any = optionalConfig("Features")
local ProductIds: any = optionalConfig("ProductIds")
local AnimFeel: any = optionalConfig("AnimFeel")
-- Cantin 28/11, variante A : Config/Weight.HugeSize (Features.HugeWeightSize / HugeWeightSizeDev) ; illisible : coupé.
local HUGE_SIZE: boolean = (function(): boolean
	local ok, on = pcall(function(): boolean
		local module = Config:FindFirstChild("Weight")
		return module ~= nil and (require(module :: any) :: any).HugeSize == true
	end)
	return ok and on == true
end)()
-- Cantin 29/11 (bug 4) : Shared/HugeItems, protégé (absent : comme avant).
local HugeItems: any = (function(): any
	local found = Shared:FindFirstChild("HugeItems")
	if found == nil then
		return nil
	end
	local ok, module = pcall(require, found :: any)
	return if ok and type(module) == "table" and type(module.FollowPoint) == "function" then module else nil
end)()
-- Cantin 11/12 (Features.BigItemPrompt) : Shared/BigItemPrompt, protégé (absent ou coupé : comme avant).
local BigItemPrompt: any = (function(): any
	local found = Shared:FindFirstChild("BigItemPrompt")
	if found == nil then
		return nil
	end
	local ok, module = pcall(require, found :: any)
	return if ok and type(module) == "table" then module else nil
end)()
local MarkerSounds = require(Shared:WaitForChild("Anim"):WaitForChild("MarkerSounds"))

-- Ce que ce contrôleur utilise d'AnimationController (a09).
type AnimationApi = {
	PlayPlayer: (name: string, fadeTime: number?) -> AnimationTrack?,
	StopPlayer: (name: string, fadeTime: number?) -> (),
	HoldPlayer: ((duration: number) -> ())?, -- L-986
}

-- Un joueur que l'écran montre touché.
type Seen = { Player: Player, Root: BasePart }

-- Coup d'un clic qui attend le marqueur Impact de SwingBat.
type PendingSwing = {
	Tool: Tool,
	Character: Model,
	Sent: boolean, -- déjà parti (ou abandonné) : plus rien ne le renvoie
	Connection: RBXScriptConnection?,
	-- BatSeenHit :
	Track: AnimationTrack?,
	LaunchedAt: number?, -- os.clock de l'envoi au serveur, au clic ou à l'Impact
	Target: Seen?, -- vu touché à cet instant
	Confirmed: ((direct: boolean?) -> ())?, -- le serveur a déjà compté le coup sur Target : effet et son, à jouer à l'Impact
	Struck: boolean?, -- L-580 : secousse et pose de la cible déjà faites
}

type DropWatch = {
	Model: Model,
	DropId: string,
	Prompt: ProximityPrompt?,
}

-- Posés par le serveur (mêmes noms dans ToolService, BatService et CarryService).
local BAT_ATTRIBUTE = "BatTool"
local STUN_ATTRIBUTE = "BatStun"
local PUSH_ATTRIBUTE = "BatPush" -- Cantin 21/12 : coup léger en zone safe (BatService), le son seulement
local PUSH_SIDE_ATTRIBUTE = "BatPushSide" -- L-986 : « Right » ou « Left », posé avant BatPush
local LAUNCH_ATTRIBUTE = "BatLaunch" -- L-580 : heure serveur du contact, sur la cible d'un coup « Launch »
local PUSHED_ANIMATIONS = { "Pushed", "Pushed_Mirror", "Pushed_Hands", "Pushed_Hands_Mirror" }
local CARRYING_ATTRIBUTE = "Carrying"
local DROPS_FOLDER = "CarryDrops"
local DROP_ID_ATTRIBUTE = "DropId"
local BAT_DROP_ATTRIBUTE = "BatDrop"
-- Contrat 2.4.
local SWING_ANIMATION = "SwingBat"
local SWING_FULL = "SwingBat_Full" -- corps entier, à l'arrêt
local SWING_SOUND = "SwingBat_Impact" -- le souffle (MarkerSounds.Player)
local STUNNED_ANIMATION = "Stunned"
local KNOCKBACK_ANIMATION = "Knockback"
local LAUNCH_ANIMATION = "BatLaunchShort"
local GRAB_ANIMATION = "Grab"
local IMPACT_MARKER = "Impact"
local PROMPT_NAME = "GrabPrompt"
local BOX_SUFFIX = "Box" -- « Epic Box » (L-036, comme le camion)
-- a412 : « Epic Box » d'après la rareté du colis (attribut BoxRarity, comme les rayons), sinon « Box » ; plus de
-- type Standard / Premium / Luxe à l'écran. Id de rareté = son DisplayName anglais (Config/Rarities).
local BOX_RARITY_ATTRIBUTE = "BoxRarity"

-- V0 proposé, absent du doc : invite visible un demi-stud avant la portée du serveur (comme les rayons).
local PROMPT_DISTANCE_MARGIN = 0.5
-- a265 (vague 79), V0 proposé, absent du doc : relâché plus de 0,1 s avant la fin du maintien = annulé ("Cancel"
-- envoyé au serveur, qui vide le maintien). La marge évite d'annuler un maintien conclu si le relâché arrive avant Triggered.
local HOLD_CANCEL_MARGIN = 0.1

local player = Players.LocalPlayer

local BatController = {}

local Net: any = nil
local animation: AnimationApi? = nil
local lastSwingAt = -math.huge
local pending: PendingSwing? = nil
local hookedTools = setmetatable({} :: { [Tool]: boolean }, { __mode = "k" })
local drops: { [Instance]: DropWatch } = {}
local stunKind: string? = nil
local stunToken = 0

local function isBat(instance: Instance): boolean
	return instance:IsA("Tool") and instance:GetAttribute(BAT_ATTRIBUTE) == true
end

local function isCarrying(): boolean
	return player:GetAttribute(CARRYING_ATTRIBUTE) ~= nil
end

local function isStunned(): boolean
	return player:GetAttribute(STUN_ATTRIBUTE) ~= nil
end

local function play(name: string): AnimationTrack?
	local api = animation
	if api == nil then
		return nil
	end
	local ok, track = pcall(api.PlayPlayer, name, nil)
	return if ok then track else nil
end

local function stopAnimation(name: string)
	local api = animation
	if api then
		pcall(api.StopPlayer, name, nil)
	end
end

-- Le coup ------------------------------------------------------------------------------------------

local predicted: { [Player]: number } = {} -- son déjà joué d'avance sur ce joueur (os.clock)

local function rootOf(other: Player): BasePart?
	local character = other.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root else nil
end

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

local function featureOn(name: string): boolean
	return Features ~= nil
		and (Features[name] == true or (Features[name .. "Dev"] == true and ProductIds ~= nil and ProductIds.IsDev == true))
end

-- Le joueur le plus proche que l'écran montre touché (portée et cône de Config/Bat, rien entre eux, ni au sol ni en pleine
-- ouverture), ou nil.
local function aimed(mine: BasePart, halfAngle: number?): Seen?
	local look = flat(mine.CFrame.LookVector)
	local best: Seen? = nil
	local bestDistance = Bat.Range
	local characters: { Instance } = {}
	for _, other in Players:GetPlayers() do
		if other.Character then
			table.insert(characters, other.Character)
		end
		local root = if other ~= player then rootOf(other) else nil
		if root == nil or other:GetAttribute(STUN_ATTRIBUTE) ~= nil or other:GetAttribute("RevealProtected") == true then
			continue
		end
		local offset = root.Position - mine.Position
		local away = flat(offset)
		local inFront = away.Magnitude < Bat.PointBlankRange
			or look.Magnitude < 1e-3
			or away.Unit:Dot(look.Unit) >= math.cos(math.rad(halfAngle or Bat.FrontHalfAngle))
		if away.Magnitude <= bestDistance and math.abs(offset.Y) <= Bat.Range and inFront then
			best = { Player = other, Root = root }
			bestDistance = away.Magnitude
		end
	end
	local target = best
	if target == nil then
		return nil
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = characters
	params.RespectCanCollide = true
	return if Workspace:Raycast(mine.Position, target.Root.Position - mine.Position, params) then nil else target
end

-- Cantin 21/12 (Features.BatServerRewind) : le son du coup tout de suite. Le serveur juge le coup à part. `seen` (BatSeenHit) : la
-- cible déjà choisie.
local function predictHit(seen: Seen?)
	local mine = rootOf(player)
	local target = seen or (if mine and featureOn("BatServerRewind") then aimed(mine) else nil)
	if target then
		predicted[target.Player] = os.clock()
		MarkerSounds.play(Bat.HitSound, target.Root)
	end
end

-- Coup léger en zone safe (L-986) -------------------------------------------------------------------

local pushPredicted: { [Player]: number } = {} -- effet et son déjà joués d'avance sur ce joueur (os.clock)

-- Shared/SafeZone et Shared/ShopInside, protégés (faux arbre d'un banc : pas d'avance, tout attend le serveur).
local function sharedModule(name: string): any
	local module = Shared:FindFirstChild(name)
	if module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end
local SafeZone: any = sharedModule("SafeZone")
local ShopInside: any = sharedModule("ShopInside")

local function hitEffect(): Model?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local folder = if assets then assets:FindFirstChild("FX") else nil
	local effect = if folder then folder:FindFirstChild(Bat.SafeHit.Effect) else nil
	return if effect and effect:IsA("Model") and effect:FindFirstChild("Root") then effect else nil
end

local function numberOf(instance: Instance?, attribute: string, fallback: number): number
	local value = if instance then instance:GetAttribute(attribute) else nil
	return if type(value) == "number" then value else fallback
end

-- L'effet de Clément au côté touché de la tête et le son, sur `other`.
local function showPush(other: Player, side: string)
	local root = rootOf(other)
	local character = other.Character
	local head = if character then character:FindFirstChild("Head") else nil
	local template = hitEffect()
	if template and root and head and head:IsA("BasePart") then
		pcall(function()
			local sign = if side == "Right" then 1 else -1
			local contact = head.CFrame * Vector3.new(sign * (head.Size.X / 2 + Bat.SafeHit.HeadGap), Bat.SafeHit.HeadLift, 0)
			local effect = template:Clone()
			Debris:AddItem(effect, numberOf(template, "Duration", Bat.SafeHit.Duration))
			effect:PivotTo(root.CFrame.Rotation + contact)
			effect.Parent = Workspace
			local suffix = if side == "Right" then "Droite" else "Gauche"
			for _, name in { "Lumiere", "Grains_" .. suffix, "Fumee_" .. suffix } do
				local group = (effect :: any).Root:FindFirstChild(name)
				for _, emitter in if group then group:GetChildren() else {} do
					if emitter:IsA("ParticleEmitter") then
						emitter:Emit(numberOf(emitter, "EmitCount", 0))
					end
				end
			end
		end)
	end
	MarkerSounds.play(if MarkerSounds.find(Bat.SafeHit.Sound) then Bat.SafeHit.Sound else Bat.HitSound, root)
end

local function holdFrame()
	local api = animation
	if api and api.HoldPlayer then
		pcall(api.HoldPlayer, numberOf(hitEffect(), "Arret", Bat.SafeHit.Stop))
	end
end

-- Cible dans la boutique du joueur local : c'est une défense (le serveur étourdit), pas un coup léger.
local function inMyShop(position: Vector3): boolean
	for _, plot in CollectionService:GetTagged("PlayerPlot") do
		if plot:GetAttribute("OwnerUserId") == player.UserId then
			local bounds = plot:FindFirstChild("Bounds")
			return bounds ~= nil and ShopInside.Contains(plot, bounds, position)
		end
	end
	return false
end

-- Le frappeur voit et entend son coup léger dès l'Impact, sans attendre le serveur. false : ce n'en est pas un à coup sûr (hors
-- zone safe, tapis, tuto, cible qui porte un objet, chez lui) : l'effet viendra de la confirmation. `seen` : comme predictHit.
local function predictPush(seen: Seen?): boolean
	local mine = rootOf(player)
	if mine == nil or SafeZone == nil or ShopInside == nil or not (featureOn("SafeZoneBat") and featureOn("SafeHitInPlace")) then
		return false
	end
	local step = player:GetAttribute("TutorialStep")
	if player:GetAttribute("TrainingMachine") ~= nil or (type(step) == "number" and step > 0) or not SafeZone.Contains(mine.Position) then
		return false
	end
	local target = seen or aimed(mine)
	if target == nil then
		return false
	end
	local other, root = target.Player, target.Root
	if
		other:GetAttribute("TrainingMachine") ~= nil
		or other:GetAttribute(CARRYING_ATTRIBUTE) ~= nil
		or not SafeZone.Contains(root.Position)
		or inMyShop(root.Position)
	then
		return false
	end
	pushPredicted[other] = os.clock()
	local from = mine.Position + mine.CFrame.RightVector * Bat.SafeHit.SwingLead - root.Position -- comme BatService
	showPush(other, if from:Dot(root.CFrame.RightVector) > 0 then "Right" else "Left")
	if hitEffect() then
		holdFrame()
	end
	return true
end

-- BatPush d'un joueur a changé : le serveur a compté un coup léger sur lui.
local function onPushed(other: Player)
	if other == player then
		local character = player.Character
		local name = "Pushed"
			.. (if isCarrying() or (character and character:FindFirstChildOfClass("Tool")) then "_Hands" else "")
			.. (if player:GetAttribute(PUSH_SIDE_ATTRIBUTE) == "Right" then "_Mirror" else "")
		local api = animation
		if api then
			for _, before in PUSHED_ANIMATIONS do
				if before ~= name then
					pcall(api.StopPlayer, before, 0)
				end
			end
			local ok, track = pcall(api.PlayPlayer, name, 0) -- fondu 0 : le coup reste sec
			if ok and track then
				holdFrame()
			end
		end
	end
	local at = pushPredicted[other]
	pushPredicted[other] = nil
	if at == nil or os.clock() - at > Bat.Rewind.PredictMemory then
		showPush(other, if other:GetAttribute(PUSH_SIDE_ATTRIBUTE) == "Right" then "Right" else "Left")
	end
end

local function fireSwing()
	Net.Client.SwingBat:Fire()
	local ok, shown = pcall(predictPush, nil)
	if not (ok and shown) then
		predictHit()
	end
end

-- Personnage vivant, batte en main : le coup peut partir.
local function canStrike(tool: Tool, character: Model): boolean
	if player.Character ~= character or tool.Parent ~= character then
		return false
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and humanoid.Health > 0
end

-- Coup vu, coup compté (BatSeenHit) ----------------------------------------------------------------

local CatchReach: any = sharedModule("CatchReach")
local RefusedHit: any = sharedModule("RefusedHit")
local function animModule(name: string): any
	local module = Shared.Anim:FindFirstChild(name)
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end
local StrikeFeel: any = animModule("StrikeFeel")
local BodyHits: any = animModule("BodyHits")
local BatImpact: any = animModule("BatImpact") -- L-580 ; absent (faux arbre d'un banc) : coupé
local impact: any = nil -- BatImpact.new, au démarrage
local launched: PendingSwing? = nil -- dernier coup envoyé (BatSeenHit) : sa confirmation peut venir après l'Impact

local function impactOn(): boolean
	return impact ~= nil and BatImpact.On()
end

local function seenHitOn(): boolean
	return CatchReach ~= nil and RefusedHit ~= nil and featureOn("BatSeenHit") and featureOn("BatServerRewind")
end

-- Cône du serveur (BatService).
local function halfAngle(): number
	return if featureOn("BatReachV2") then Bat.ReachV2.FrontHalfAngle else Bat.FrontHalfAngle
end

-- Le coup d'un joueur en `mine` : "In", quelqu'un est à portée à l'écran (règle du serveur, sans les murs) ; "Near", personne, mais
-- quelqu'un est si près, à ces vitesses, que le serveur pourrait s'y tromper ; "Out", personne.
local function reading(mine: BasePart): string
	local rules = Bat.SeenHit
	local look = flat(mine.CFrame.LookVector)
	local result = "Out"
	for _, other in Players:GetPlayers() do
		local root = if other ~= player then rootOf(other) else nil
		if root == nil then
			continue
		end
		local away = flat(root.Position - mine.Position)
		if CatchReach.InRange(mine.Position, root.Position, Bat.Range) then
			if away.Magnitude < Bat.PointBlankRange or look.Magnitude < 1e-3 or away.Unit:Dot(look.Unit) >= math.cos(math.rad(halfAngle())) then
				return "In"
			end
		end
		local drift = flat(mine.AssemblyLinearVelocity).Magnitude * rules.UpSlack + flat(root.AssemblyLinearVelocity).Magnitude * rules.ViewSlack
		if away.Magnitude <= Bat.Range + 2 * drift then -- son erreur, puis sa tolérance
			result = "Near"
		end
	end
	return result
end

local function launch(swing: PendingSwing, mine: BasePart, atClick: boolean)
	swing.LaunchedAt = os.clock()
	swing.Target = aimed(mine, halfAngle())
	launched = swing
	if impactOn() then
		Net.Client.SwingBat:Fire(atClick)
	else
		Net.Client.SwingBat:Fire()
	end
end

local function pingOf(): number
	local ok, ping = pcall(function(): number
		return player:GetNetworkPing()
	end)
	return if ok and type(ping) == "number" and ping > 0 then ping else 0
end

local function plotShielded(owner: Player): boolean
	for _, plot in CollectionService:GetTagged("PlayerPlot") do
		if plot:GetAttribute("OwnerUserId") == owner.UserId then
			return plot:GetAttribute("NewPlayerShield") == true
		end
	end
	return false
end

-- Le serveur comptera-t-il ce coup, vu touché et pas encore confirmé ? Dans le doute, non : l'effet attendra la confirmation.
local function sureHit(swing: PendingSwing, target: Seen): boolean
	local other = target.Player
	local network = pingOf()
	if network + Bat.Rewind.ViewSeconds > Bat.Rewind.MaxSeconds or os.clock() - (swing.LaunchedAt or 0) > network + Bat.SeenHit.AnswerSeconds then
		return false -- image trop vieille pour lui, ou réponse déjà due : refusé
	end
	local step = other:GetAttribute("TutorialStep")
	return not (
		isStunned()
		or isCarrying()
		or other:GetAttribute(STUN_ATTRIBUTE) ~= nil
		or other:GetAttribute("TruckSceneSafe") == true
		or (type(step) == "number" and step > 0)
	)
end

-- Coup dans la rue, ou contre un intrus chez soi : ni l'un ni l'autre en zone safe, pas de bouclier débutant possible.
local function streetHit(target: Seen): boolean
	local mine = rootOf(player)
	if mine == nil or SafeZone == nil or ShopInside == nil then
		return false
	end
	return inMyShop(target.Root.Position)
		or not (SafeZone.Contains(mine.Position) or SafeZone.Contains(target.Root.Position) or plotShielded(target.Player))
end

-- L-580 : le coup `swing` touche `other` et l'éjecte. Une seule fois.
local function strike(swing: PendingSwing, other: Player)
	if not swing.Struck then
		swing.Struck = true
		impact.Strike(other, math.max((swing.LaunchedAt or 0) + pingOf() + Bat.SeenHit.AnswerSeconds - os.clock(), 0))
	end
end

-- L-580 : le coup que le serveur a compté sur `other` l'a-t-il éjecté ? « Launch », ou « Knockback » (animation pas chargée chez lui :
-- ragdoll) ; « Stun » : intrus, faux passant ou scène du home run.
local function ejected(other: Player): boolean
	local kind = other:GetAttribute(STUN_ATTRIBUTE)
	return kind == "Launch" or (kind == "Knockback" and featureOn("BatFreePvP"))
end

-- L'Impact du coup `swing` (marqueur, ou au plus tard Bat.ImpactMaxWait s après le clic), une seule fois. L-580 : rend true si le
-- coup touche et éjecte.
local function contact(swing: PendingSwing): boolean
	if swing.Sent then
		return false
	end
	swing.Sent = true
	local connection = swing.Connection
	swing.Connection = nil
	if connection then
		connection:Disconnect()
	end
	local mine = rootOf(player)
	if swing.LaunchedAt == nil and mine and canStrike(swing.Tool, swing.Character) and reading(mine) ~= "Near" then
		launch(swing, mine, false)
	end
	if pending == swing then
		pending = nil
	end
	local confirmed, target = swing.Confirmed, swing.Target
	if confirmed then
		confirmed()
		if target and impactOn() and ejected(target.Player) then
			strike(swing, target.Player)
		end
	elseif target and sureHit(swing, target) then
		local ok, shown = pcall(predictPush, target)
		if not (ok and shown) and streetHit(target) then
			predictHit(target)
			-- Un porteur peut finir en home run (SceneAfterHit) : sa pose attend la confirmation.
			if
				impactOn()
				and featureOn("BatFreePvP")
				and target.Player:GetAttribute(CARRYING_ATTRIBUTE) == nil
				and not inMyShop(target.Root.Position)
			then
				strike(swing, target.Player)
			end
		end
	end
	return swing.Struck == true
end

-- Le clic : souffle, puis envoi tout de suite si quelqu'un est à portée à l'écran.
local function begin(swing: PendingSwing)
	local mine = rootOf(player)
	if swing.Track then
		RefusedHit.setMuted(swing.Track, true) -- le marqueur ne rejoue pas le souffle
		MarkerSounds.play(SWING_SOUND, mine)
	end
	if mine and reading(mine) == "In" then
		launch(swing, mine, swing.Track ~= nil)
	end
end

-- Sons de la batte chargés d'avance : le premier coup ne les attend pas.
local function preloadSounds()
	local sounds: { Instance } = {}
	for _, name in { SWING_SOUND, Bat.HitSound, Bat.SafeHit.Sound } do
		local sound = MarkerSounds.find(name)
		if sound then
			table.insert(sounds, sound)
		end
	end
	game:GetService("ContentProvider"):PreloadAsync(sounds)
end

-- Envoie le coup en attente `swing`, une seule fois (marqueur, délai max ou clic suivant).
local function sendSwing(swing: PendingSwing)
	if swing.Sent then
		return
	end
	swing.Sent = true
	local connection = swing.Connection
	swing.Connection = nil
	if connection then
		connection:Disconnect()
	end
	if pending == swing then
		pending = nil
	end
	if canStrike(swing.Tool, swing.Character) then
		fireSwing()
	end
end

-- Le geste : corps entier à l'arrêt, haut du corps en mouvement (BatFullSwing) ---------------------

local body: any = nil -- session de BodyHits ; nil : module absent ou AnimationController trop ancien, SwingBat toujours
local relay: AnimationTrack? = nil -- SwingBat qui a pris la suite du SwingBat_Full en cours : c'est elle qui se voit

-- Le joueur marche, ou court sur le tapis : le corps entier ferait glisser ses jambes.
local function isMoving(): boolean
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	return player:GetAttribute("TrainingMachine") ~= nil
		or (humanoid ~= nil and humanoid.MoveDirection.Magnitude > AnimFeel.MovingKick.MoveThreshold)
end

local function newBody(): any
	local api: any = animation
	if BodyHits == nil or AnimFeel == nil or api == nil or type(api.SwapPlayer) ~= "function" or type(api.HasPlayer) ~= "function" then
		return nil
	end
	return BodyHits.new({
		Play = play,
		PlayAt = api.PlayPlayerAt,
		Stop = api.StopPlayer,
		Swap = function(from: string, to: string, shift: number, fade: number)
			relay = (api.SwapPlayer :: any)(from, to, shift, fade)
			if impact then
				impact.Follow(relay)
			end
		end,
		-- Étourdi : Knockback ou Stunned joue, SwingBat ne se relance pas par-dessus.
		Moving = function(): boolean
			return isMoving() and not isStunned()
		end,
		CheerName = function(): string?
			return nil -- pas de joie à la batte
		end,
		CancelPending = function(): boolean
			return false
		end,
		Step = function(callback: () -> ()): () -> ()
			local connection = RunService.Heartbeat:Connect(function(_dt: number)
				callback()
			end)
			return function()
				connection:Disconnect()
			end
		end,
	})
end

-- Joue le geste d'un clic ; rend sa piste (nil : pas livrée) et son nom.
local function playSwing(): (AnimationTrack?, string)
	relay = nil
	local session = body
	if session == nil then
		return play(SWING_ANIMATION), SWING_ANIMATION
	end
	local full = featureOn("BatFullSwing") and not isMoving() and (animation :: any).HasPlayer(SWING_FULL)
	local name = if full then SWING_FULL else SWING_ANIMATION
	return session:Launch(name), name
end

local function onActivated(tool: Tool)
	local now = os.clock()
	if now - lastSwingAt < Bat.Cooldown then
		return
	end
	local character = player.Character
	if character == nil or not canStrike(tool, character) or isCarrying() or isStunned() then
		return
	end
	lastSwingAt = now
	local previous = pending
	if previous then
		sendSwing(previous) -- avant que l'animation reparte du début
	end
	local track, swingName = playSwing()
	if impact then
		impact.Swing(track, tool)
	end
	if seenHitOn() then
		local swing: PendingSwing = { Tool = tool, Character = character, Sent = false, Track = track }
		pending = swing
		begin(swing)
		if track == nil then
			contact(swing) -- pas d'animation : tout au clic
			return
		end
		local ok, signal = pcall(function()
			return track:GetMarkerReachedSignal(IMPACT_MARKER)
		end)
		if ok and signal then
			swing.Connection = signal:Connect(function()
				local touched = impactOn() and contact(swing) -- L-580 : un coup qui touche s'arrête plus longtemps
				if StrikeFeel and not touched then
					-- L'arrêt sur image du marqueur, que la lecture muette ne fait plus, sur le geste qui se voit.
					pcall(StrikeFeel.impact, if relay then SWING_ANIMATION else swingName, relay or track)
				end
				if touched then
					impact.Touch(relay or track)
				end
				contact(swing) -- sans effet s'il l'a déjà été
			end)
		end
		task.delay(Bat.ImpactMaxWait, contact, swing)
		return
	end
	if track == nil then
		fireSwing() -- pas d'animation : le coup part au clic
		return
	end
	local swing: PendingSwing = { Tool = tool, Character = character, Sent = false, Connection = nil }
	pending = swing
	-- Branché après le Play de ce clic : un marqueur de la lecture précédente ne peut pas l'atteindre.
	local ok, signal = pcall(function()
		return track:GetMarkerReachedSignal(IMPACT_MARKER)
	end)
	if ok and signal then
		swing.Connection = signal:Connect(function()
			sendSwing(swing)
		end)
	end
	task.delay(Bat.ImpactMaxWait, sendSwing, swing)
end

local function hookTool(child: Instance)
	if not isBat(child) then
		return
	end
	local tool = child :: Tool
	if hookedTools[tool] then
		return
	end
	hookedTools[tool] = true
	tool.Activated:Connect(function()
		onActivated(tool)
	end)
end

-- Une batte activée est forcément en main, donc enfant du personnage.
local function watchCharacter(character: Model)
	character.ChildAdded:Connect(hookTool)
	for _, child in character:GetChildren() do
		hookTool(child)
	end
end

-- La batte s'équipe toute seule à l'alerte de vol (6.2, usage 1).
local function equipBat()
	if isCarrying() then
		return
	end
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if character == nil or humanoid == nil or humanoid.Health <= 0 then
		return
	end
	for _, child in character:GetChildren() do
		if isBat(child) then
			return -- déjà en main
		end
	end
	local backpack = player:FindFirstChildOfClass("Backpack")
	if backpack == nil then
		return
	end
	for _, child in backpack:GetChildren() do
		if isBat(child) then
			humanoid:EquipTool(child :: Tool)
			return
		end
	end
end

-- Étourdi -----------------------------------------------------------------------------------------

local function onStunChanged()
	local value = player:GetAttribute(STUN_ATTRIBUTE)
	local kind = if type(value) == "string" then value else nil
	if kind == stunKind then
		return
	end
	stunKind = kind
	stunToken += 1
	local token = stunToken
	if kind == nil then
		stopAnimation(STUNNED_ANIMATION)
		if impact then
			stopAnimation(LAUNCH_ANIMATION)
		end
		return
	end
	local function startStunned()
		if token == stunToken and stunKind ~= nil then
			play(STUNNED_ANIMATION)
		end
	end
	if kind == "Launch" and impact then
		impact.Await(function(): boolean
			return token == stunToken and stunKind ~= nil
		end, startStunned)
		return
	end
	if kind == "Knockback" then
		local track = play(KNOCKBACK_ANIMATION)
		if track then
			track.Stopped:Once(startStunned)
			return
		end
	end
	startStunned()
end

-- Colis tombé au sol -------------------------------------------------------------------------------

local function anchorOf(model: Model): BasePart?
	local primary = model.PrimaryPart
	if primary then
		return primary
	end
	local part = model:FindFirstChildWhichIsA("BasePart", true)
	return if part then part :: BasePart else nil
end

-- HumanoidRootPart du joueur local, ou nil (bug 4 : invite d'un gros objet).
local function localRoot(): BasePart?
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root else nil
end

local function refreshPrompt(watch: DropWatch)
	local prompt = watch.Prompt
	if prompt then
		prompt.Enabled = not isCarrying() and not isStunned()
	end
end

local function refreshPrompts()
	for _, watch in drops do
		refreshPrompt(watch)
	end
end

local function trackDrop(instance: Instance)
	if not instance:IsA("Model") or drops[instance] ~= nil or instance:GetAttribute(BAT_DROP_ATTRIBUTE) ~= true then
		return
	end
	local model = instance :: Model
	local dropId = model:GetAttribute(DROP_ID_ATTRIBUTE)
	local part = anchorOf(model)
	if type(dropId) ~= "string" or part == nil then
		return
	end
	local watch: DropWatch = { Model = model, DropId = dropId, Prompt = nil }
	drops[instance] = watch
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = PROMPT_NAME
	prompt.ActionText = Bat.GrabActionText
	-- Objet sorti d'un colis (NPCItem lâché, L-112, a107) : son nom, comme un objet volé à un joueur.
	local itemId = model:GetAttribute("ItemId")
	local item = if type(itemId) == "string" then Items.ById[itemId] else nil
	if item then
		local mutation = { Size = model:GetAttribute("MutationSize"), Effect = model:GetAttribute("MutationEffect") }
		prompt.ObjectText = Mutations.ItemName(item.DisplayName, mutation)
	else
		local rarity = model:GetAttribute(BOX_RARITY_ATTRIBUTE)
		prompt.ObjectText = if type(rarity) == "string" then `{rarity} {BOX_SUFFIX}` else BOX_SUFFIX
	end
	prompt.HoldDuration = Bat.DroppedGrabTime
	prompt.MaxActivationDistance = math.max(Bat.DroppedGrabMaxDistance - PROMPT_DISTANCE_MARGIN, 1)
	prompt.RequiresLineOfSight = false
	-- a265 (vague 79) : étape envoyée avec chaque appel ; relâché avant la fin = "Cancel" (le serveur vide le maintien).
	local holdBegan: number? = nil
	prompt.PromptButtonHoldBegan:Connect(function()
		holdBegan = os.clock()
		Net.Client.GrabDropped:Fire(dropId, "Begin") -- début du maintien
	end)
	prompt.PromptButtonHoldEnded:Connect(function()
		local began = holdBegan
		holdBegan = nil
		if began and os.clock() - began < prompt.HoldDuration - HOLD_CANCEL_MARGIN then
			Net.Client.GrabDropped:Fire(dropId, "Cancel")
		end
	end)
	prompt.Triggered:Connect(function()
		holdBegan = nil
		Net.Client.GrabDropped:Fire(dropId, "End") -- fin du maintien
		play(GRAB_ANIMATION)
	end)
	-- Cantin 28/11, variante A (Weight.HugeSize) : invite au pivot du modèle (au sol, contrat 10.1), pas au centre de sa
	-- pièce principale, à 200 studs de haut pour un objet de 10 000 kg (hors de MaxActivationDistance). Échec : la pièce.
	local holder: Instance = part
	-- Cantin 11/12 (Features.BigItemPrompt) : objet énorme (même sans HugeSize), invite au point de sa boîte le plus proche
	-- du perso, boîte relue pendant la chute (pluie d'objets) ; sinon à sa place d'avant (pivot avec HugeSize, pièce sinon).
	local big = if BigItemPrompt then BigItemPrompt.Attach(prompt, model, part, if HUGE_SIZE then model:GetPivot().Position else nil) else nil
	if big then
		holder = big
	elseif HUGE_SIZE then
		pcall(function()
			local point = Instance.new("Attachment")
			point.Name = `{PROMPT_NAME}Point`
			point.Position = part.CFrame:PointToObjectSpace(model:GetPivot().Position)
			point.Parent = part
			holder = point
			-- Cantin 29/11 (bug 4, Shared/HugeItems) : un gros objet garde son invite au point de sa boîte le plus proche du
			-- perso (le serveur mesure la même distance, à la boîte) ; un petit objet, au pivot comme avant.
			local follow = if HugeItems then HugeItems.FollowPoint(point, model, localRoot) else nil
			if follow then
				prompt.Destroying:Connect(function()
					follow:Disconnect()
				end)
			end
		end)
	end
	prompt.Parent = holder
	watch.Prompt = prompt
	refreshPrompt(watch)
end

local function untrackDrop(instance: Instance)
	local watch = drops[instance]
	if watch == nil then
		return
	end
	drops[instance] = nil
	local prompt = watch.Prompt
	watch.Prompt = nil
	if prompt then
		prompt:Destroy()
	end
end

local function watchDrops(folder: Instance)
	-- Les attributs du colis sont posés par le serveur avant le parentage : déjà là à ChildAdded.
	folder.ChildAdded:Connect(trackDrop)
	folder.ChildRemoved:Connect(untrackDrop)
	for _, child in folder:GetChildren() do
		trackDrop(child)
	end
end

-- Coup qui touche (vague 26) ------------------------------------------------------------------------

local launchSounds: { [Player]: boolean } = {} -- L-580 : son du coup à jouer au contact (BatLaunch)

-- BatStun apparaît sur un joueur = un coup de batte confirmé par le serveur : SwingBat_Hit sur lui (3D).
local function watchHits(other: Player)
	if impact then
		other:GetAttributeChangedSignal(STUN_ATTRIBUTE):Connect(function()
			impact.Stunned(other, other:GetAttribute(STUN_ATTRIBUTE))
		end)
		other:GetAttributeChangedSignal(LAUNCH_ATTRIBUTE):Connect(function()
			if launchSounds[other] then
				launchSounds[other] = nil
				MarkerSounds.play(Bat.HitSound, rootOf(other))
			end
			if other == player then
				impact.Launch()
			end
		end)
	end
	for _, attribute in { STUN_ATTRIBUTE, PUSH_ATTRIBUTE } do
		other:GetAttributeChangedSignal(attribute):Connect(function()
			if other:GetAttribute(attribute) == nil then
				return
			end
			local function show(direct: boolean?) -- direct : à l'arrivée de l'attribut, pas à l'Impact du frappeur
				if attribute == PUSH_ATTRIBUTE and featureOn("SafeHitInPlace") then
					predicted[other] = nil
					onPushed(other)
					return
				end
				local at = predicted[other]
				predicted[other] = nil
				if at ~= nil and os.clock() - at <= Bat.Rewind.PredictMemory then
					return -- déjà entendu, à l'instant du coup
				end
				if impact and direct and attribute == STUN_ATTRIBUTE and other:GetAttribute(STUN_ATTRIBUTE) == "Launch" then
					launchSounds[other] = true
					return
				end
				MarkerSounds.play(Bat.HitSound, rootOf(other))
			end
			local swing = pending
			if swing and swing.LaunchedAt and swing.Confirmed == nil and (swing.Target == nil or swing.Target.Player == other) then
				swing.Confirmed = show -- BatSeenHit : la batte n'est pas encore arrivée, l'effet part avec elle
			else
				show(true)
				-- L-580 : confirmation arrivée après l'Impact, sans touche sûre à ce moment-là.
				local late = launched
				if
					late
					and late.Sent
					and late.Target
					and late.Target.Player == other
					and os.clock() - (late.LaunchedAt or 0) <= Bat.Rewind.PredictMemory
					and attribute == STUN_ATTRIBUTE
					and impactOn()
					and ejected(other)
				then
					strike(late, other)
				end
			end
		end)
	end
end

-- Démarrage ----------------------------------------------------------------------------------------

function BatController.SwungAt(): number
	return lastSwingAt
end

function BatController.Start()
	-- Peut attendre que le serveur ait créé les remotes.
	Net = require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
	local module = script.Parent:FindFirstChild("AnimationController")
	if module and module:IsA("ModuleScript") then
		local ok, result = pcall(require, module)
		if ok and type(result) == "table" and type((result :: any).PlayPlayer) == "function" then
			animation = result :: any
		end
	end
	body = newBody()
	if BatImpact then
		local uiFolder = script.Parent:FindFirstChild("UI")
		local shakeModule = if uiFolder then uiFolder:FindFirstChild("CameraShake") else nil
		local okShake, CameraShake = pcall(require, shakeModule :: any)
		impact = BatImpact.new({
			Play = function(name: string, fadeTime: number): AnimationTrack?
				local api = animation
				local ok, track = pcall(function(): AnimationTrack?
					return if api then api.PlayPlayer(name, fadeTime) else nil
				end)
				return if ok then track else nil
			end,
			Shake = function(source: string, spec: any)
				if okShake then
					(CameraShake :: any).Add(source, spec)
				end
			end,
			Ready = function()
				Net.Client.BatLaunchReady:Fire()
			end,
		})
		task.spawn(impact.Prepare)
		player.CharacterAdded:Connect(impact.Prepare) -- rallumé en cours de partie
	end

	if seenHitOn() then
		task.spawn(pcall, preloadSounds)
	end
	player.CharacterAdded:Connect(watchCharacter)
	if player.Character then
		watchCharacter(player.Character)
	end
	player:GetAttributeChangedSignal(STUN_ATTRIBUTE):Connect(function()
		onStunChanged()
		refreshPrompts()
	end)
	player:GetAttributeChangedSignal(CARRYING_ATTRIBUTE):Connect(refreshPrompts)
	onStunChanged()
	for _, other in Players:GetPlayers() do
		watchHits(other)
	end
	Players.PlayerAdded:Connect(watchHits)
	Players.PlayerRemoving:Connect(function(other: Player)
		predicted[other] = nil
		pushPredicted[other] = nil
		launchSounds[other] = nil
		if impact then
			impact.Forget(other)
		end
	end)

	local folder = Workspace:FindFirstChild(DROPS_FOLDER)
	if folder then
		watchDrops(folder)
	end
	Workspace.ChildAdded:Connect(function(child: Instance)
		if child.Name == DROPS_FOLDER then
			watchDrops(child)
		end
	end)

	Net.Client.TheftAlert:Connect(function(active: boolean)
		if active and PvP.AutoEquipBatOnAlert then
			equipBat()
		end
	end)
end

return BatController
