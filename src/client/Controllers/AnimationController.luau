--!strict
-- AnimationController (DEV-006) : les animations du personnage local, jouées par leur nom.
--
-- À chaque apparition du personnage, prépare les 14 animations du joueur
-- (ReplicatedStorage/Assets/Animations/Player, contrat 2.4) sur son Animator, rebranche les
-- marqueurs (sons de Shared/Anim/MarkerSounds et branchements des autres contrôleurs) et rejoue
-- l'état en cours. Préchargement une fois par session. Déjà branché, sans autre service :
--   - TreadmillRun en boucle tant que l'attribut TrainingMachine du Player vaut "Treadmill" (posé
--     par TrainingService quand le joueur s'arrête sur la bande du tapis, L-071) ;
--   - (plus de BenchLift ni de BenchIdle depuis le rééquilibrage v2 du 2026-11-14 : plus de banc) ;
--   - portage : SetCarrying(true), appelé par CarryController quand l'attribut Carrying du joueur
--     arrive (CarryService), joue CarryIdle à l'arrêt et CarryRun en mouvement ; SetCarrying(false)
--     les arrête. Grab pose le colis sur la tête, puis CarryIdle et CarryRun le tiennent (L-071,
--     point 4) : si Grab joue encore (lancé au ramassage par HeistController, PvPController,
--     TruckController ou BatController), la boucle attend que Grab ait posé le colis (AfterGrab),
--     puis prend sa suite en fondu (GRAB_BLEND) : les deux pistes, en Action, ne se mélangent pas.
--   - tenue de l'outil en main (L-562, L-510 ; Features.ToolIdle, Shared/Anim/ToolIdle) : quand un Tool arrive dans le
--     personnage ou en sort, l'Animation de Animate.toolnone (script Animate de Roblox) est remplacée par
--     ToolIdle_<Famille> de l'outil (Config/Tools), ou remise à celle d'origine (éteint, pas de famille, objet à deux
--     mains, animation pas livrée). Animate la joue comme sa pose « outil en main », en priorité Idle : les coups (Action)
--     passent par-dessus et la tenue revient après, sans rien d'autre ici.
--   - attente corps entier d'une arme (L-998, Features.WeaponOwnAnims) : par-dessus cette tenue, ToolIdle_<Famille>_Full tant
--     que le perso est à l'arrêt, au sol (voir « Attente corps entier »).
--   - attente tenue (L-1034, Config/Tools.HoldIdle : épée et bouclier, baguettes, bélier, corde) : jouée ici, en plus d'Animate, tant
--     que l'arme est en main (voir « Attente tenue »).
--   - animations d'arme (L-1034, Features.WeaponAnimsOnDemand, Shared/Anim/WeaponAnims) : chargées pour l'arme équipée et l'arme en
--     main, pas toutes à l'apparition.
-- En Studio, mode test de DEV-006 : voir Shared/Anim/AnimTest.
--
-- « Grab a posé le colis » (AfterGrab) : au marqueur Grab de l'animation Grab (Clément le pose sur
-- l'image où le colis arrive sur la tête), sinon à la fin de Grab, au plus tard GRAB_MAX_WAIT s
-- (ou la durée de Grab, si elle est plus longue) après son lancement. Côté client seulement, pour le
-- joueur local : le serveur a déjà décidé la prise, rien ne l'attend.
--
-- API (les autres contrôleurs le requièrent avec pcall et continuent sans lui) :
--   AnimationController.PlayPlayer(name, fadeTime?) -> AnimationTrack?
--   AnimationController.StopPlayer(name, fadeTime?)
--   AnimationController.OnMarker(animName, markerName, callback) -> débrancher
--     (le branchement suit le joueur d'une vie à l'autre)
--   AnimationController.SetCarrying(carrying)
--   AnimationController.NeedsTwoHands(character) -> boolean   objet tenu Big, Huge ou Colossal (HoldItem, vague 56)
--   AnimationController.AdjustPlayer(name, speed) -> boolean  vitesse de lecture d'une piste en cours (voir plus bas)
--   AnimationController.FreezePlayer(duration) -> boolean     arrêt sur image du perso local (F-027, voir plus bas)
--   AnimationController.HoldPlayer(duration)                  le même arrêt, sans interrupteur (coup en zone safe, L-986)
--   AnimationController.HasPlayer(name) -> boolean            l'animation est livrée (posée, avec un AnimationId)
--   AnimationController.PlayPlayerAt(name, at, fadeTime?) -> AnimationTrack?   jouée à partir de `at(piste)` s (L-988)
--   AnimationController.SwapPlayer(from, to, shift, fadeTime) -> AnimationTrack?   `to` prend la suite de `from` au même moment du geste (L-988)
--   AnimationController.AfterGrab(callback) -> boolean
--     callback(fromGrab) quand le Grab en cours a posé le colis (voir plus haut) : fromGrab = true.
--     Sans Grab en cours, tout de suite, avant le retour : callback(false), et AfterGrab renvoie
--     false. Renvoie true si l'appel est différé (CarryController cache le colis en attendant).
-- Une animation pas encore livrée ne fait rien, sans erreur (un avertissement en Studio).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AnimFolder = Shared:WaitForChild("Anim")
local AnimPlayer = require(AnimFolder:WaitForChild("AnimPlayer"))
local MarkerSounds = require(AnimFolder:WaitForChild("MarkerSounds"))
local Animations = require(Shared:WaitForChild("Contract"):WaitForChild("Animations"))

type AnimPlayer = AnimPlayer.AnimPlayer

-- a519 (L-448, Features.StrikeFeel / StrikeFeelDev) : coups plus secs (fondu court, arrêt au marqueur Impact sur la piste
-- du coup) et CarryRun à la vitesse au sol. Absent ou en erreur : comme avant.
type StrikeFeel = {
	fade: (name: string, fallback: number?) -> number?,
	isStrike: (name: string) -> boolean,
	impact: (name: string, track: AnimationTrack) -> (),
	hold: (track: AnimationTrack, duration: number, rate: number?) -> (),
	isSlowed: (name: string) -> boolean,
	setSpeed: (track: AnimationTrack, speed: number) -> (),
	runRate: (name: string, groundSpeed: number) -> number?,
}
local strikeFeel: StrikeFeel? = (function(): StrikeFeel?
	local module = AnimFolder:FindFirstChild("StrikeFeel")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result :: any else nil
end)()

-- L-1057 (Features.MomentSounds) : le son du coup de chaque arme (Weapons/<Id>_Hit), et un seul choc quand on est attrapé. Absent : comme avant.
local moments: any = (function(): any
	local module = Shared:FindFirstChild("MomentSounds")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

-- L-562 (L-510, Features.ToolIdle / ToolIdleDev) : tenue de l'outil ou du petit objet en main (Shared/Anim/ToolIdle).
-- Absent ou en erreur : la pose toolnone de Roblox, comme avant.
type ToolIdleApi = {
	on: () -> boolean,
	nameFor: (tool: Instance, twoHands: boolean) -> string?,
	fallbackFor: (name: string) -> string?,
	fullFor: (tool: Instance) -> string?,
	heldFor: (tool: Instance) -> string?,
}
local toolIdle: ToolIdleApi? = (function(): ToolIdleApi?
	local module = AnimFolder:FindFirstChild("ToolIdle")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result :: any else nil
end)()

-- L-1034 : animations d'arme chargées à l'équipement (Shared/Anim/WeaponAnims). Absent ou en erreur : toutes à l'apparition, comme avant.
type WeaponAnimsApi = {
	on: () -> boolean,
	onDemand: (name: string) -> boolean,
	prepare: (anims: AnimPlayer, recent: { string }, toolId: string, has: (string) -> boolean) -> (),
}
local weaponAnims: WeaponAnimsApi? = (function(): WeaponAnimsApi?
	local module = AnimFolder:FindFirstChild("WeaponAnims")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result :: any else nil
end)()

-- Cantin 11/12 (Features.RefusedHitNoFx / …Dev, Shared/RefusedHit) : la lecture d'un coup que le serveur refusera
-- (HitController la rend muette) ne joue à son marqueur ni son (MarkerSounds) ni arrêt sur image (StrikeFeel).
-- Absent ou en erreur : comme avant.
type RefusedHitApi = { isMuted: (track: AnimationTrack?) -> boolean }
local refusedHit: RefusedHitApi? = (function(): RefusedHitApi?
	local module = Shared:FindFirstChild("RefusedHit")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" and type((result :: any).isMuted) == "function" then result :: any else nil
end)()

-- Chantier de fidélité (16/12, F-027) : Features.AnimFreezeFactor / …Dev par Shared/LiveFeatures (se rallume sans
-- republier). Absent ou en erreur : coupé, comme avant.
local liveFeatures: any = (function(): any
	local module = Shared:FindFirstChild("LiveFeatures")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
local function freezeFactorOn(): boolean
	local live = liveFeatures
	if live == nil then
		return false
	end
	local ok, on = pcall(function(): any
		return live.On("AnimFreezeFactor")
	end)
	return ok and on == true
end

-- Branchement d'un autre contrôleur sur un marqueur, rebranché à chaque vie du personnage.
type Sub = { anim: string, marker: string, callback: () -> (), off: (() -> ())? }

local AnimationController = {}

-- Attributs du Player posés par TrainingService, lus ici sans require.
local TRAINING_MACHINE = "TrainingMachine"

-- V0 proposé, absent du doc : vitesse (studs/s) au-dessus de laquelle le porteur court
-- (CarryRun) ; en dessous, CarryIdle. Même seuil que le script Animate de Roblox.
local CARRY_RUN_SPEED = 0.75

-- Prise d'un colis (contrat 2.4) : animation Grab et son marqueur.
local GRAB_ANIMATION = "Grab"
local GRAB_MARKER = "Grab"
for _, spec in Animations.Player do
	local marker = spec.Marker
	if spec.Name == GRAB_ANIMATION and marker then
		GRAB_MARKER = marker
	end
end
-- V0 proposé, absent du doc : au plus tard ce délai (s) après le lancement de Grab, le colis est
-- tenu pour posé (Grab sans marqueur dont la fin ne vient pas : piste pas encore chargée…).
local GRAB_MAX_WAIT = 1.5
-- V0 proposé, absent du doc : fondu (s) entre Grab et la boucle de portage (CarryIdle ou CarryRun).
local GRAB_BLEND = 0.2

-- Vague 56 (a181, L-162, Clément) : objet tenu en main (Tool de HeldItemService, attribut HeldItemUid ; son modèle
-- HeldItem porte MutationSize, DisplayService) de taille Big, Huge ou Colossal : HoldItem (deux mains, boucle) tant
-- qu'il est en main. Pas encore livrée, ou autre taille : la pose « outil » de Roblox reste. Noms de Config/HeldItem
-- et DisplayService, lus ici sans require.
local HOLD_ANIMATION = "HoldItem"
local HELD_TOOL_ATTRIBUTE = "HeldItemUid"
local HELD_MODEL_NAME = "HeldItem"
local SIZE_ATTRIBUTE = "MutationSize"
local TWO_HAND_SIZES: { [string]: boolean } = { Big = true, Huge = true, Colossal = true, Titan = true, Cosmic = true } -- a528 : Titan, Cosmic
-- Vague 62 (a203) : avec le poids, attribut Weight (kg) du modèle (DisplayService) : deux mains dès TWO_HANDS_FROM kg (mêmes
-- valeurs que Config/Weight.Attribute et .TwoHandsFrom, lues ici sans require, comme les noms ci-dessus).
local WEIGHT_ATTRIBUTE = "Weight"
local TWO_HANDS_FROM = 50

local IS_STUDIO = RunService:IsStudio()

local player = Players.LocalPlayer
local playerFolder: Instance? = nil
local current: AnimPlayer? = nil
local currentCharacter: Model? = nil
local characterConnections: { RBXScriptConnection } = {}
local subs: { Sub } = {}
local carrying = false
local carryReady = false -- la boucle de portage peut jouer (Grab a posé le colis, ou pas de Grab)
local carryToken = 0 -- change à chaque SetCarrying : périme une attente de Grab d'avant

-- L-988 (SwapPlayer) : `shadows[to] = from`, `to` a pris la suite de `from`, qui joue encore sans se voir (`dimmed`) : c'est le
-- marqueur Impact de `from` qui fait partir le coup et son son, `to` reste muette.
local shadows: { [string]: string } = {}
local dimmed: { [string]: boolean } = {}
-- Poids de la piste relayée : pas 0, une piste sans poids ne donne plus ses marqueurs.
local DIMMED_WEIGHT = 0.01

-- Cantin 11/12 : la lecture en cours de l'animation `name` (ou de celle qu'elle relaie) est celle d'un coup refusé
-- (Shared/RefusedHit).
local function impactMuted(name: string): boolean
	local api = refusedHit
	if api == nil then
		return false
	end
	local anims = current
	local track = if anims then anims.tracks[shadows[name] or name] else nil
	local ok, result = pcall(api.isMuted, track)
	return ok and result == true
end

local carryAnim: string? = nil
-- Grab lancés (PlayPlayer) et dernier Grab qui a posé son colis ; appels d'AfterGrab en attente.
local grabPlays = 0
local grabDone = 0
local grabWaiters: { (fromGrab: boolean) -> () } = {}

local function bindSub(anims: AnimPlayer, sub: Sub)
	sub.off = anims:OnMarker(sub.anim, sub.marker, function(_param: string)
		sub.callback()
	end)
end

-- Prise d'un colis -----------------------------------------------------------------

-- Le Grab n° `id` a posé son colis (marqueur, fin ou délai) : les attentes d'AfterGrab partent.
-- Sans effet pour un Grab dépassé par un plus récent, ou déjà compté.
local function grabReached(id: number)
	if id ~= grabPlays or grabDone >= id then
		return
	end
	grabDone = id
	local waiters = grabWaiters
	grabWaiters = {}
	for _, waiter in waiters do
		task.spawn(waiter, true)
	end
end

-- Un Grab vient d'être lancé (piste rendue par PlayPlayer) : sa fin, ou au plus tard GRAB_MAX_WAIT
-- (sa durée, si elle est plus longue : un marqueur tardif n'est jamais devancé), tiendra lieu de
-- marqueur s'il n'en a pas.
local function onGrabStarted(track: AnimationTrack)
	grabPlays += 1
	local id = grabPlays
	track.Stopped:Once(function()
		grabReached(id)
	end)
	task.delay(math.max(GRAB_MAX_WAIT, track.Length), grabReached, id)
end

-- Un Grab joue et n'a pas encore posé son colis.
local function grabPending(): boolean
	local anims = current
	return grabDone < grabPlays and anims ~= nil and anims:IsPlaying(GRAB_ANIMATION)
end

-- Joue une animation du joueur. Renvoie sa piste, ou nil si elle n'est pas encore livrée ou si le
-- personnage n'est pas là.
function AnimationController.PlayPlayer(name: string, fadeTime: number?): AnimationTrack?
	local anims = current
	if anims == nil then
		return nil
	end
	local feel = strikeFeel
	-- L-988 : relancée après un SwapPlayer, elle retrouve son poids.
	local weight = if dimmed[name] then 1 else nil
	dimmed[name] = nil
	shadows[name] = nil
	local track = anims:Play(name, if feel then feel.fade(name, fadeTime) else fadeTime, weight)
	if track and name == GRAB_ANIMATION then
		onGrabStarted(track)
	end
	return track
end

function AnimationController.HasPlayer(name: string): boolean
	return AnimPlayer.findAnimation(playerFolder, name) ~= nil
end

-- L-988 : joue `name` depuis `at(piste)` s, au fondu `fadeTime` tel quel (pas celui des coups).
function AnimationController.PlayPlayerAt(name: string, at: (track: AnimationTrack) -> number, fadeTime: number?): AnimationTrack?
	local anims = current
	if anims == nil then
		return nil
	end
	local weight = if dimmed[name] then 1 else nil
	dimmed[name] = nil
	shadows[name] = nil
	local track = anims:Play(name, fadeTime, weight)
	if track then
		track.TimePosition = at(track)
	end
	return track
end

-- L-988 : le perso se met à marcher pendant un coup corps entier : `to` (haut du corps) continue le geste où `from` en est,
-- `shift` s plus tôt ; `from` s'efface sans s'arrêter (voir `shadows`). `to` pas livrée : `from` s'arrête. Rend la piste de `to`.
function AnimationController.SwapPlayer(from: string, to: string, shift: number, fadeTime: number): AnimationTrack?
	local anims = current
	local source = if anims then anims.tracks[from] else nil
	if anims == nil or source == nil or not source.IsPlaying then
		return nil
	end
	local at = math.max(source.TimePosition - shift, 0)
	local track = anims:Play(to, fadeTime, if dimmed[to] then 1 else nil)
	if track == nil then
		source:Stop(fadeTime)
		return nil
	end
	track.TimePosition = at
	dimmed[to] = nil
	shadows[to] = from
	dimmed[from] = true
	source:AdjustWeight(DIMMED_WEIGHT, fadeTime)
	return track
end

-- Voir l'en-tête.
function AnimationController.AfterGrab(callback: (fromGrab: boolean) -> ()): boolean
	if not grabPending() then
		callback(false)
		return false
	end
	table.insert(grabWaiters, callback)
	return true
end

-- Cantin (08/12, rythme du tapis : TreadmillRhythmController) : vitesse de lecture d'une animation du joueur en cours
-- (AnimationTrack:AdjustSpeed seulement, l'animation n'est pas touchée), réglée seulement si elle diffère. Renvoie
-- true si la piste joue (rien sinon : une piste rejouée repart à 1, l'appelant la règle de nouveau).
function AnimationController.AdjustPlayer(name: string, speed: number): boolean
	local anims = current
	local track = if anims then anims.tracks[name] else nil
	if track == nil or not track.IsPlaying then
		return false
	end
	if math.abs(track.Speed - speed) > 1e-3 then
		local feel = strikeFeel
		if feel and freezeFactorOn() then
			feel.setSpeed(track, speed) -- F-027 : pendant un arrêt sur image, la vitesse attend la fin de l'arrêt
		else
			track:AdjustSpeed(speed)
		end
	end
	return true
end

-- Chantier de fidélité (16/12, F-027 ; Features.AnimFreezeFactor / …Dev, lu à chaque appel) : arrêt sur image de toutes les
-- animations en cours du personnage local pendant `duration` s (casse de vitrine, ShatterController). AnimationController
-- tient l'arrêt : chaque piste passe par l'arrêt partagé (StrikeFeel.hold, cumulé avec l'arrêt au marqueur Impact) et ses
-- vitesses décidées pendant l'arrêt (AdjustPlayer : rythme du tapis ; course portée) sont rendues à la fin, au lieu de la
-- vitesse notée au départ. Renvoie false (rien n'est fait, l'appelant fait comme avant) si coupé ou sans StrikeFeel.
-- L-988 : un *_Finish n'est pas figé, il a déjà son ralenti (AnimFeel.BodyHits.FinishRate).
function AnimationController.FreezePlayer(duration: number): boolean
	local feel = strikeFeel
	if feel == nil or not freezeFactorOn() then
		return false
	end
	local anims = current
	local spared: { [AnimationTrack]: boolean } = {}
	if anims then
		for name, track in anims.tracks do
			if feel.isSlowed(name) then
				spared[track] = true
			end
		end
	end
	AnimationController.HoldPlayer(duration, spared)
	return true
end

-- Arrêt sur image de toutes les pistes en cours du personnage local, sauf `spared` (L-986 : coup de batte en zone safe).
function AnimationController.HoldPlayer(duration: number, spared: { [AnimationTrack]: boolean }?)
	local feel = strikeFeel
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local animator = if humanoid then humanoid:FindFirstChildOfClass("Animator") else nil
	if feel == nil or animator == nil then
		return
	end
	for _, track in (animator :: Animator):GetPlayingAnimationTracks() do
		if spared == nil or not spared[track] then
			feel.hold(track, duration)
		end
	end
end

function AnimationController.StopPlayer(name: string, fadeTime: number?)
	local anims = current
	if anims then
		anims:Stop(name, fadeTime)
	end
end

-- Appelle `callback` à chaque passage du marqueur `markerName` de l'animation `animName` du
-- joueur, d'une vie à l'autre. Renvoie une fonction qui débranche.
function AnimationController.OnMarker(animName: string, markerName: string, callback: () -> ()): () -> ()
	local sub: Sub = { anim = animName, marker = markerName, callback = callback, off = nil }
	table.insert(subs, sub)
	local anims = current
	if anims then
		bindSub(anims, sub)
	end
	return function()
		local index = table.find(subs, sub)
		if index then
			table.remove(subs, index)
		end
		local off = sub.off
		if off then
			sub.off = nil
			off()
		end
	end
end

local function rootPart(): BasePart?
	local character = currentCharacter
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if root and root:IsA("BasePart") then
		return root :: BasePart
	end
	return nil
end

local function horizontalSpeed(): number
	local root = rootPart()
	if root == nil then
		return 0
	end
	local velocity = root.AssemblyLinearVelocity
	return Vector3.new(velocity.X, 0, velocity.Z).Magnitude
end

-- Portage ----------------------------------------------------------------------

local function setCarryAnim(name: string?, fadeTime: number?)
	if name == carryAnim then
		return
	end
	local previous = carryAnim
	carryAnim = name
	if previous then
		AnimationController.StopPlayer(previous, fadeTime)
	end
	if name then
		AnimationController.PlayPlayer(name, fadeTime)
	end
end

-- a519 (L-448) : la course portée jouée à la vitesse au sol (StrikeFeel.runRate ; éteint : rien ne change).
local function matchRunSpeed(speed: number)
	local feel = strikeFeel
	local name = carryAnim
	local anims = current
	if feel == nil or name == nil or anims == nil then
		return
	end
	local rate = feel.runRate(name, speed)
	local track = anims.tracks[name]
	if rate and track and track.IsPlaying then
		feel.setSpeed(track, rate)
	end
end

local function updateCarry(speed: number, fadeTime: number?)
	if carrying and carryReady then
		setCarryAnim(if speed > CARRY_RUN_SPEED then "CarryRun" else "CarryIdle", fadeTime)
		matchRunSpeed(speed)
	else
		setCarryAnim(nil)
	end
end

-- Colis ou objet porté (DEV-017) : true joue CarryIdle ou CarryRun selon la vitesse, et suit les
-- changements de vitesse ; false les arrête. Pendant un Grab, la boucle attend qu'il ait posé le
-- colis, puis prend sa suite en fondu (voir l'en-tête).
function AnimationController.SetCarrying(on: boolean)
	carrying = on
	carryToken += 1
	carryReady = false
	if not on then
		updateCarry(0)
		return
	end
	local token = carryToken
	AnimationController.AfterGrab(function(fromGrab: boolean)
		if token ~= carryToken or not carrying then
			return -- portage fini ou recommencé entre-temps
		end
		carryReady = true
		if fromGrab then
			AnimationController.StopPlayer(GRAB_ANIMATION, GRAB_BLEND)
		end
		updateCarry(horizontalSpeed(), if fromGrab then GRAB_BLEND else nil)
	end)
end

-- Entraînement (attributs du Player tenus par TrainingService) ------------------

local function applyTreadmill()
	local machine = player:GetAttribute(TRAINING_MACHINE)
	if machine == "Treadmill" then
		AnimationController.PlayPlayer("TreadmillRun")
	else
		AnimationController.StopPlayer("TreadmillRun")
	end
	-- Rééquilibrage v2 (2026-11-14) : plus de banc, donc plus de BenchIdle ni de BenchLift joués ici.
end

-- Objet tenu (vague 56, voir HOLD_ANIMATION) -----------------------------------

local holdPlaying = false

-- true si `character` tient en main un objet de l'inventaire assez gros pour les deux mains.
function AnimationController.NeedsTwoHands(character: Instance): boolean
	for _, child in character:GetChildren() do
		if child:IsA("Tool") and child:GetAttribute(HELD_TOOL_ATTRIBUTE) ~= nil then
			local model = child:FindFirstChild(HELD_MODEL_NAME)
			local weight = if model then model:GetAttribute(WEIGHT_ATTRIBUTE) else nil
			if type(weight) == "number" then
				return weight >= TWO_HANDS_FROM
			end
			local size = if model then model:GetAttribute(SIZE_ATTRIBUTE) else nil
			return type(size) == "string" and TWO_HAND_SIZES[size] == true
		end
	end
	return false
end

local function applyHold()
	local character = currentCharacter
	local want = character ~= nil and AnimationController.NeedsTwoHands(character)
	if want == holdPlaying then
		return
	end
	holdPlaying = want
	if want then
		AnimationController.PlayPlayer(HOLD_ANIMATION)
	else
		AnimationController.StopPlayer(HOLD_ANIMATION)
	end
end

-- Attente corps entier (L-998) -----------------------------------------------------

-- Jouée en priorité Movement : au-dessus de la tenue haut du corps et de la marche d'Animate (Idle et Core), sous les coups
-- (Action). Dès que le perso bouge, elle s'efface et la tenue haut du corps, qui joue dessous, reste seule : les pieds ne
-- glissent pas et le bras ne saute pas. Pas posée : la tenue seule, comme avant.
local STANCE_FADE = 0.15 -- V0 proposé, absent du doc : fondu (s) d'entrée et de sortie
local STANCE_MOVE = 0.1 -- MoveDirection au-dessus de laquelle le perso bouge (celle des coups, AnimFeel.MovingKick.MoveThreshold)
local stance: string? = nil -- celle de l'arme en main, livrée
local stanceStep: RBXScriptConnection? = nil

-- Boucles du corps entier jouées par le code (contrat : Idle ou Movement, TreadmillRun et Sleep) : elles gardent la main.
local BODY_LOOPS: { string } = {}
for _, spec in Animations.Player do
	if spec.Loop and (spec.Priority == "Idle" or spec.Priority == "Movement") then
		table.insert(BODY_LOOPS, spec.Name)
	end
end

local function atRest(anims: AnimPlayer): boolean
	local character = currentCharacter
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if humanoid == nil or humanoid.MoveDirection.Magnitude > STANCE_MOVE or horizontalSpeed() > CARRY_RUN_SPEED then
		return false
	end
	local state = humanoid:GetState()
	if state ~= Enum.HumanoidStateType.Running and state ~= Enum.HumanoidStateType.RunningNoPhysics then
		return false -- saut, chute, assis, mort
	end
	for _, name in BODY_LOOPS do
		if anims:IsPlaying(name) then
			return false
		end
	end
	return true
end

local function updateStance()
	local anims = current
	local name = stance
	if anims == nil or name == nil then
		return
	end
	local rest = atRest(anims)
	if rest == anims:IsPlaying(name) then
		return
	end
	if not rest then
		anims:Stop(name, STANCE_FADE)
		return
	end
	local track = anims:GetTrack(name)
	if track then
		track.Priority = Enum.AnimationPriority.Movement
		anims:Play(name, STANCE_FADE)
	end
end

local function setStance(name: string?)
	if name == stance then
		return
	end
	if stance then
		AnimationController.StopPlayer(stance, STANCE_FADE)
	end
	stance = name
	if name and stanceStep == nil then
		stanceStep = RunService.Heartbeat:Connect(updateStance)
	elseif name == nil and stanceStep then
		stanceStep:Disconnect()
		stanceStep = nil
	end
	updateStance()
end

-- Animations de l'arme équipée et de l'arme en main (L-1034), avant tout coup ------
local EQUIPPED_TOOL = "EquippedTool" -- attribut du Player (ShopService)
local TOOL_ID = "ToolId" -- attribut du Tool (ToolService)
local weaponRecent: { string }? = nil -- armes chargées sur ce personnage ; nil : tout est chargé à l'apparition

local function prepareWeapons()
	local api, anims, recent, character = weaponAnims, current, weaponRecent, currentCharacter
	if api == nil or anims == nil or recent == nil then
		return
	end
	local tool = if character then character:FindFirstChildOfClass("Tool") else nil
	local equipped = player:GetAttribute(EQUIPPED_TOOL)
	local held = if tool then tool:GetAttribute(TOOL_ID) else nil
	if type(equipped) == "string" then
		api.prepare(anims, recent, equipped, AnimationController.HasPlayer)
	end
	if type(held) == "string" and held ~= equipped then
		api.prepare(anims, recent, held, AnimationController.HasPlayer)
	end
end

local function applyStance()
	local character = currentCharacter
	local tool = if character then character:FindFirstChildOfClass("Tool") else nil
	local api = toolIdle
	local name = if api and tool and api.on() then api.fullFor(tool) else nil
	setStance(if name and AnimationController.HasPlayer(name) then name else nil)
end

-- Attente tenue (L-1034) -----------------------------------------------------------

-- Animate ne regarde la main que toutes les 0,1 s : d'ici là, rien ne tient le bouclier, la 2e baguette ni la corde (Config/Tools.HoldIdle),
-- et le bouclier se voit dans l'épée à chaque prise en main en courant. L'attente de l'arme joue donc aussi ici, sans fondu, de l'image
-- où elle arrive à celle où elle part. En priorité Core, sous celle d'Animate (Idle) : dès que la sienne joue, seule la sienne se voit.
local heldIdle: string? = nil

local function applyHeldIdle()
	local anims, character, api = current, currentCharacter, toolIdle
	local tool = if character then character:FindFirstChildOfClass("Tool") else nil
	local name = if api and tool and api.on() then api.heldFor(tool) else nil
	if anims == nil or name == heldIdle then
		return
	end
	if heldIdle then
		anims:Stop(heldIdle, 0)
	end
	heldIdle = name
	local track = if name then anims:GetTrack(name) else nil
	if name and track then
		track.Priority = Enum.AnimationPriority.Core
		anims:Play(name, 0)
	end
end

-- Tenue de l'outil en main (L-562, voir l'en-tête) -------------------------------

-- Pose « outil en main » du script Animate de Roblox (StringValue toolnone et son Animation) ; AnimationId d'origine de
-- chaque toolnone, noté avant tout changement.
local TOOLNONE = "toolnone"
local toolNoneDefault = setmetatable({} :: { [Instance]: string }, { __mode = "k" })

-- AnimationId voulu dans Animate.toolnone : ToolIdle_<Famille> de l'outil en main (allumé et livrée), sinon celui d'origine.
local function applyToolIdle()
	local character = currentCharacter
	local animate = if character then character:FindFirstChild("Animate") else nil
	local slot = if animate then animate:FindFirstChild(TOOLNONE) else nil
	if character == nil or slot == nil then
		return
	end
	local current: Animation? = nil
	for _, child in slot:GetChildren() do
		if child:IsA("Animation") then
			current = child
			break
		end
	end
	if current == nil then
		return
	end
	local default = toolNoneDefault[slot]
	if default == nil then
		default = current.AnimationId
		toolNoneDefault[slot] = default
	end
	local wanted = default
	local api = toolIdle
	local tool = character:FindFirstChildOfClass("Tool")
	if api and tool and api.on() then
		local name = api.nameFor(tool, AnimationController.NeedsTwoHands(character))
		local folder = playerFolder
		-- L-698 : pose propre absente (pas encore posée) = la famille d'avant, puis toolnone.
		local candidates: { string } = {}
		if name then
			table.insert(candidates, name)
			local old = api.fallbackFor(name)
			if old then
				table.insert(candidates, old)
			end
		end
		for _, candidate in candidates do
			local anim = if folder then folder:FindFirstChild(candidate) else nil
			if anim and anim:IsA("Animation") and string.match(anim.AnimationId, "%w+$") then
				wanted = anim.AnimationId
				break
			end
		end
	end
	if current.AnimationId == wanted then
		return
	end
	-- Une Animation neuve, pas l'AnimationId changé en place : Animate compare l'objet Animation, pas son Id, et ne
	-- rechargerait pas sa piste si l'outil est déjà en main (passage direct d'un outil à un autre).
	local replacement = Instance.new("Animation")
	replacement.Name = current.Name
	replacement.AnimationId = wanted
	replacement.Parent = slot
	for _, child in slot:GetChildren() do
		if child ~= replacement and child:IsA("Animation") then
			child:Destroy()
		end
	end
end

local function onToolChanged(child: Instance)
	if child:IsA("Tool") then
		pcall(prepareWeapons)
		pcall(applyHeldIdle)
		pcall(applyStance)
		-- Tout de suite (avant qu'Animate lance toolnone), puis après les attributs et le modèle de l'objet (deux mains).
		pcall(applyToolIdle)
		task.defer(function()
			pcall(applyToolIdle)
			pcall(applyHeldIdle)
			pcall(applyStance)
		end)
	end
end

-- Personnage -------------------------------------------------------------------

local function clearCharacter()
	for _, connection in characterConnections do
		connection:Disconnect()
	end
	table.clear(characterConnections)
	for _, sub in subs do
		sub.off = nil
	end
	pcall(setStance, nil)
	local anims = current
	current = nil
	if anims then
		anims:Destroy()
	end
	carryAnim = nil
	heldIdle = nil
	holdPlaying = false
	table.clear(shadows)
	table.clear(dimmed)
end

local function onCharacter(character: Model)
	if currentCharacter == character then
		return -- déjà en cours pour ce personnage
	end
	clearCharacter()
	currentCharacter = character
	local animator = AnimPlayer.waitForAnimator(character)
	if currentCharacter ~= character then
		return -- un autre personnage est arrivé entre-temps
	end
	if animator == nil then
		if IS_STUDIO then
			warn("[Anim] Joueur : pas d'Animator dans le Humanoid du personnage, aucune animation jouée")
		end
		return
	end
	local api = weaponAnims
	local onDemand = if api and api.on() then api.onDemand else nil
	local anims = AnimPlayer.new(animator, playerFolder, Animations.Player, "Joueur", onDemand)
	current = anims
	weaponRecent = if onDemand then {} else nil
	anims:LoadAll()
	pcall(prepareWeapons)
	for _, sub in subs do
		bindSub(anims, sub)
	end
	local humanoid = animator.Parent
	if humanoid and humanoid:IsA("Humanoid") then
		table.insert(
			characterConnections,
			(humanoid :: Humanoid).Running:Connect(function(speed: number)
				if carrying then
					updateCarry(speed)
				end
			end)
		)
	end
	-- Objet tenu : un Tool arrive dans le personnage ou en sort (task.defer : son modèle et ses attributs d'abord).
	table.insert(characterConnections, character.ChildAdded:Connect(function(child: Instance)
		onToolChanged(child)
		task.defer(applyHold)
	end))
	table.insert(characterConnections, character.ChildRemoved:Connect(function(child: Instance)
		onToolChanged(child)
		task.defer(applyHold)
	end))
	applyTreadmill()
	updateCarry(horizontalSpeed())
	applyHold()
	pcall(applyToolIdle)
	pcall(applyHeldIdle)
	pcall(applyStance)
end

local function onCharacterRemoving(character: Model)
	if currentCharacter == character then
		clearCharacter()
		currentCharacter = nil
	end
end

local function preloadOnce()
	local names: { string } = {}
	for _, spec in Animations.Player do
		table.insert(names, spec.Name)
	end
	local count = AnimPlayer.preload(playerFolder, names)
	if not IS_STUDIO then
		return
	end
	if playerFolder == nil then
		print(
			`[Anim] Joueur : ReplicatedStorage.{table.concat(Animations.PlayerFolder, ".")} absent, aucune des {#names} animations n'est encore livrée`
		)
	else
		print(`[Anim] Joueur : {count}/{#names} animation(s) préchargée(s)`)
	end
end

function AnimationController.Start()
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end
	playerFolder = AnimPlayer.playerFolder()

	-- Sons des marqueurs (registre Shared/Anim/MarkerSounds), joués sur le personnage local.
	if IS_STUDIO then
		MarkerSounds.check(MarkerSounds.Player, Animations.Player, "Player")
	end
	for _, entry in MarkerSounds.Player do
		AnimationController.OnMarker(entry.Anim, entry.Marker, function()
			if impactMuted(entry.Anim) then
				return -- Cantin 11/12 : coup refusé, pas de son d'impact
			end
			if shadows[entry.Anim] then
				return -- L-988 : le son vient de la piste relayée
			end
			local name = entry.Sound
			if moments then
				if moments.Covered(name) then
					return -- L-1057 : attrapé, le claquement de la capture seul
				end
				name = moments.WeaponHit(name, player.Character)
			end
			MarkerSounds.play(name, rootPart())
		end)
	end
	-- Grab a posé le colis sur la tête : la boucle de portage et le colis du porteur suivent (L-071).
	AnimationController.OnMarker(GRAB_ANIMATION, GRAB_MARKER, function()
		grabReached(grabPlays)
	end)
	-- a519 (L-448) : arrêt sur image de la seule piste du coup, à son marqueur Impact (StrikeFeel.impact ; éteint : rien).
	local feel = strikeFeel
	if feel then
		for _, spec in Animations.Player do
			local name = spec.Name
			if feel.isStrike(name) then
				AnimationController.OnMarker(name, spec.Marker or "Impact", function()
					local anims = current
					local track = if anims then anims.tracks[name] else nil
					if track and not impactMuted(name) then -- Cantin 11/12 : coup refusé, pas d'arrêt sur image
						feel.impact(name, track)
					end
				end)
			end
		end
	end

	player:GetAttributeChangedSignal(TRAINING_MACHINE):Connect(applyTreadmill)
	player:GetAttributeChangedSignal(EQUIPPED_TOOL):Connect(function()
		pcall(prepareWeapons)
		if moments then
			moments.PrepareWeapon(player:GetAttribute(EQUIPPED_TOOL))
		end
	end)
	if moments then
		moments.PrepareWeapon(player:GetAttribute(EQUIPPED_TOOL))
	end

	player.CharacterAdded:Connect(onCharacter)
	player.CharacterRemoving:Connect(onCharacterRemoving)
	local character = player.Character
	if character then
		task.spawn(onCharacter, character)
	end

	task.spawn(preloadOnce)

	-- Mode test de DEV-006, chargé en Studio seulement (Shared/Anim/AnimTest).
	if IS_STUDIO then
		local ok, err = pcall(function()
			require(AnimFolder:WaitForChild("AnimTest")).start()
		end)
		if not ok then
			warn(`[Anim] mode test indisponible : {err}`)
		end
	end
end

return AnimationController
