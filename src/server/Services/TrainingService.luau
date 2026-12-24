--!strict
-- TrainingService (DEV-012) : tapis de course (Vitesse)
-- (Partie 1, sections 5.1, 7.5 et 9.4 ; tapis sans invite : liaison L-071, point 3 ; par zone : L-093, point 1).
-- Rééquilibrage v2 (Cantin, 2026-11-14) : PLUS DE BANC (a437 : plus rien ne lit son ancien tag Bench). La Force
-- n'existe plus : les dégâts d'un coup sont arme × aura (Formulas.HitDamage).
--
-- Rôle :
--   - entrée par zone, sans invite ni clic (L-093, point 1). Zone du tapis, bande et place du joueur :
--     Shared/TrainingZone (mêmes calculs chez le client, qui se met en place sans attendre :
--     TrainingController). Le serveur seul décide : à chaque Heartbeat (CHECK_INTERVAL = 0), il regarde où
--     est le HumanoidRootPart de chaque joueur. Dans la zone (même en marchant, sans attente :
--     START_DWELL = 0, a115) et, a180, sur la bande, arrivé par un de ses grands côtés (a454 : ou par
--     l'arrière, Training.Treadmill.EntryEdges ; passer devant ne déclenche rien : TrainingZone.track), le joueur monte sur le tapis : placé sur le UsePoint (debout, tourné vers son
--     axe −Z). Zones qui se recouvrent : la machine au UsePoint le plus proche ;
--   - le tapis garde le joueur en place : vitesse 0 par le modificateur « Training » de StatsService, sans
--     rotation (a115 : il ne glisse plus hors de la bande en bougeant un peu) ;
--   - tapis (tag Treadmill d'une parcelle PlayerPlot de Workspace) : il descend dès qu'il bouge (touche
--     de déplacement ou joystick) : le client envoie TrainLeave (a115). Fin de la séance aussi :
--     HumanoidRootPart hors de la bande élargie de LEAVE_MARGIN, jusqu'à STAY_ABOVE au-dessus (un saut
--     sur place ne coupe rien, poussé hors du tapis si), mort, état Seated, Swimming, Ragdoll…,
--     parcelle perdue, départ, machine retirée sans remplaçante, ou TrainingService.Stop ;
--   - a200 (Cantin, 2026-11-15) : tapis remplacé par une variante (MachineVariantService, à l'amélioration) :
--     la séance continue sur le nouveau tapis de la même parcelle, sans s'arrêter ni repasser par l'entrée
--     par le côté d'a180 (crédits, bonus du tap et TrainingMachine gardés). La séance dont le tapis est
--     retiré attend son remplaçant au plus Training.Treadmill.SwapGrace s (l'ancien peut partir avant ou
--     après l'arrivée du nouveau) ; le joueur n'est replacé que si le UsePoint du nouveau a bougé ;
--   - pas de remontée en boucle : une séance finie (descendu, Stop, état…) ou un refus bloque ce tapis
--     pour ce joueur. Débloqué s'il sort de la zone (son emprise au sol, à n'importe quelle hauteur :
--     sauter sur place ne débloque rien), ou (a115, la zone de Clément couvre tout le modèle) s'il quitte
--     le cœur de la machine (TrainingZone.inCore : la bande du tapis, élargie de
--     Training.Treadmill.SideEntryMargin en travers depuis a310, vers l'arrière depuis a454) puis y revient : il remonte aussitôt ;
--   - seul le propriétaire de la parcelle qui contient le tapis s'y entraîne (attribut OwnerUserId de la
--     parcelle, posé par PlotService) ; un autre joueur est refusé et reçoit NOT_OWNER_MESSAGE, au plus
--     une fois toutes les NOT_OWNER_COOLDOWN s (on passe souvent à côté des machines des autres). Porter
--     un colis n'empêche pas de s'entraîner (règle inchangée) ;
--   - crédite les gains par StatsService, qui les écrit dans le profil (sauvegardé) ;
--   - L-608 (Clément, 03/12 ; Features.TreadmillLock / TreadmillLockDev, Shared/TrainingZone.locked) : allumé, la zone
--     du tapis est un cercle de Training.Treadmill.LockRadius studs autour de sa bande, où l'on monte par n'importe quel
--     côté (calculs dans Shared/TrainingZone, rien de changé ici) ; au tapis, bouger ne fait plus descendre : le client
--     n'envoie TrainLeave qu'au saut (TrainingController). Le reste (vitesse 0, gains, fin de séance) ne change pas ;
--   - L-825 (Clément, 12/12 ; Features.TreadmillZoneEnter / TreadmillZoneEnterDev, TrainingZone.zoneEnter) : allumé, la zone
--     du tapis est sa UseZone, où l'on monte par n'importe quel côté (console, retombée d'un saut, haut), sans condition de
--     bord ni de hauteur (calculs dans Shared/TrainingZone, rien de changé ici : propriétaire seul, blocage après une
--     descente et départs du tuto restent) ; coupé, EntryEdges et le cercle d'avant ;
--   - Cantin (24/12 ; Features.TreadmillMoveExit / TreadmillMoveExitDev, TrainingZone.moveExit) : allumé, le client envoie
--     TrainLeave dès que le joueur bouge ou saute et le pose lui-même à côté du tapis (TrainingController). Ici : la séance finit
--     comme avant (plus aucun gain, la bulle comprise), l'attribut TreadmillLeaves compte ces descentes (une descente demandée
--     par un autre écran, le tuto, fait alors le même pas de côté), et ce tapis ne reprend le joueur que quand son client le
--     redemande (TrainTap hors séance, envoyé à la montée : lui seul sait si le joystick est encore tenu). Le serveur ne déplace
--     personne et ne dit rien à l'anti-triche ; TrainLeave en double ou en retard ne fait rien de plus.
--
-- Gains (v2) : chaque seconde passée sur le tapis rapporte Formulas.TreadmillGain(niveau) en Vitesse, soit
--   2^(niveau affiché − 1) : 1 par seconde au niveau 1 (profil neuf, Upgrades.Treadmill = 0), ×2 à chaque
--   niveau, jusqu'à 524 288 au niveau 20 ; × GetGainMultiplier (gamepass ×2 Entraînement), même sans rien
--   faire (AFK autorisé, aucune limite de durée).
--   Interprétation V0 du « +50 % au tap » : une seconde rapporte × (1 + TapBonus) = × 1,5
--   si un TrainTap a été accepté dans la TapBonusWindow (1 s) qui précède son crédit.
--   Il suffit donc de taper au moins une fois par seconde ; taper plus vite ne donne rien
--   de plus, et au-delà de 6 taps/s Net refuse l'appel (Definitions, TrainTap).
--   Cantin, 28/11 : TapBonus = 0 (Config/Training) : un tap ne rapporte plus rien ; seule une bulle de BubbleService
--   multiplie un gain au clic.
--
-- Attributs du Player :
--   TrainingMachine  "Treadmill" ou nil (pas sur le tapis) : AnimationController joue TreadmillRun tant
--                    qu'il est posé, TutorialService compte le temps d'entraînement
--   TreadmillLeaves  Cantin 24/12 (TreadmillMoveExit) : nombre de séances finies par TrainLeave ; écrit juste avant TrainingMachine
--   TreadmillMultiplier  Cantin 08/12, revu le 09/12 (Features.TreadmillRhythm / TreadmillRhythmDev, lu à chaque contrôle) :
--                    multiplicateur de la bulle (1 sans bulle ; nil interrupteur coupé). Mis à N dès la prise, puis, à
--                    chaque crédit du tapis, au multiplicateur DE CE CRÉDIT, écrit juste avant sa hausse de Speed : le
--                    client qui lit l'attribut en recevant un crédit sait donc qu'il est × N. Il reste à N jusqu'au
--                    premier crédit sans bulle (le temps que le client montre les apparitions du dernier crédit × N) ;
--                    hors séance : 1. Le client en tire les apparitions (N fois plus, même valeur chacune), les foulées,
--                    l'éclair et le « ×N » (Shared/TreadmillRhythm). Cantin, 09/12 : « Le pass, ça ne change rien à ça :
--                    ça change le gain direct, mais ça n'accélère pas la vitesse » : GetGainMultiplier (pass, paliers,
--                    événements) multiplie le gain crédité (chaque apparition plus grosse) sans toucher à la cadence.
--   Bonus de bulle (TrainingService.BubbleBoost, appelé par BubbleService.Claim, interrupteur allumé ; Cantin, 09/12 : « une
--     bulle ×2 doit rapporter ×2 », V0 du chef code) : les `credits` prochains crédits d'une seconde du tapis de ce joueur
--     sont × N, entiers (pas de prorata de seconde) : (N − 1) × le crédit normal de ces secondes en plus ; un crédit
--     normal entier donne un total entier. Nouvelle bulle pendant un bonus : la plus forte garde la place et le compte de
--     crédits repart (V0). Descendu du tapis (stop) : le bonus s'arrête, rien n'est versé d'avance.
--   Crochets de test, STUDIO SEULEMENT, avec TreadmillRhythm (comme TreadmillLevelTest de MachineVariantService) :
--     workspace:SetAttribute("TreadmillMultiplierTest", 2) remplace GetGainMultiplier (comme un pass ×2 : gains vraiment
--     crédités ×2, cadence inchangée, apparitions deux fois plus grosses ; nil : rendu) ;
--     workspace:SetAttribute("TreadmillBoostTest", 2) : une bulle ×2 simulée pour chaque joueur sur le tapis (crédits de
--     Config/Bubbles, comme une vraie), puis le serveur remet l'attribut à nil.
--
-- Remotes (client → serveur, sans argument ; débit déjà limité par Net) : TrainTap ; TrainLeave (a115 :
-- le joueur a bougé au tapis, il en descend ; sans effet hors séance).
--
-- API (côté serveur) :
--   TrainingService.Stop(player)
--       Fait descendre le joueur de sa machine (sans effet s'il n'y est pas), pour un service
--       qui a besoin de lui libre (alerte de vol et batte automatique, 6.2 ; tutoriel…). Même pas
--       encore monté (dans la zone, avant START_DWELL) : il doit sortir de la zone puis y revenir.
--   TrainingService.GetGainMultiplier(player, kind) -> number
--       Point d'accroche (DEV-100) : multiplie chaque gain du tapis (kind = "Treadmill", la seule machine
--       depuis le rééquilibrage v2), en plus du gain du niveau ; 1 par défaut. MonetizationService le remplace en
--       gardant celui d'avant (gamepass ×2 Entraînement). Ne doit pas yield ; une erreur ou une
--       valeur qui n'est pas un nombre fini > 0 compte pour 1.
--   TrainingService.IsTraining(player) -> boolean
--       Vague 64 (a214, bulles ×N) : vrai pendant une séance sur le tapis (dès la montée, jusqu'à la descente ;
--       aussi pendant l'attente du tapis remplaçant d'a200). Lu par BubbleService.
--   TrainingService.GainPerSecond(player) -> number
--       Vague 64 (a214) : gain de Vitesse d'une seconde de tapis pour ce joueur (niveau × GetGainMultiplier, comme
--       chaque crédit du tapis), sans le bonus du tap ni celui d'une bulle. Rythme coupé : BubbleService verse
--       GainPerSecond × N à la prise d'une bulle.
--   TrainingService.BubbleBoost(player, multiplier, credits) -> boolean
--       Cantin (09/12) : rythme allumé et joueur en séance : les `credits` prochains crédits du tapis × multiplier (voir
--       plus haut ; Config/Bubbles.BoostCredits), true ; sinon rien, false (BubbleService fait alors le gain d'un coup
--       d'avant).
--   TrainingService.BubbleMultiplier(player) -> number
--       Multiplicateur de la bulle dont des crédits restent à verser (1 sans bulle).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Formulas = require(ReplicatedStorage.Shared.Config.Formulas)
local Training = require(ReplicatedStorage.Shared.Config.Training)
local Net = require(ReplicatedStorage.Shared.Net.Net)
local TrainingZone = require(ReplicatedStorage.Shared.TrainingZone)
local AntiCheatService = require(script.Parent.AntiCheatService)
local DataService = require(script.Parent.DataService)
local StatsService = require(script.Parent.StatsService)

type MachineKind = "Treadmill"

type Machine = {
	kind: MachineKind,
	model: Instance, -- modèle taggé (clé de `machines`)
	plot: Instance, -- parcelle PlayerPlot qui contient la machine
	zone: TrainingZone.Zone, -- UsePoint, zone d'entrée, bande (Shared/TrainingZone)
	occupant: Player?,
}

type Session = {
	machine: Machine,
	humanoid: Humanoid,
	root: BasePart,
	target: CFrame, -- place du HumanoidRootPart sur la machine
	startedAt: number,
	nextTick: number, -- prochain crédit du tapis
	lastTap: number, -- dernier TrainTap accepté
	gained: number, -- gagné pendant cette séance (pour la sortie de Studio)
	autoRotate: boolean, -- Humanoid.AutoRotate avant la séance (remis à la fin)
	connections: { RBXScriptConnection },
	orphanedAt: number?, -- a200 : heure où son tapis a été retiré (nil : tapis en place)
	boost: Boost?, -- Cantin (09/12) : bulle dont des crédits restent à multiplier (nil : aucune)
	rhythm: number, -- Cantin (09/12) : attribut TreadmillMultiplier (bulle prise, puis multiplicateur du dernier crédit)
}

-- Bonus d'une bulle (Cantin, 09/12) : les `left` prochains crédits du tapis × multiplier.
type Boost = { multiplier: number, left: number }

-- Joueur dans la zone d'une machine, pas encore en séance (START_DWELL).
type Standing = { machine: Machine, since: number }
-- Machine bloquée pour un joueur (pas de remontée en boucle) ; armed : il a quitté le cœur de la
-- machine depuis, y revenir le fait remonter.
-- left (Cantin, 24/12) : descendu de lui-même (TrainLeave) : bloquée jusqu'à ce que son client redemande (onTap).
type Block = { machine: Machine, armed: boolean, left: boolean? }

local IS_STUDIO = RunService:IsStudio()

-- Contrat (sections 2.1 et 10.4) : tags des machines et de la parcelle (UsePoint, Belt et UseZone :
-- Shared/TrainingZone).
local TREADMILL_TAG = "Treadmill"
local PLOT_TAG = "PlayerPlot"
-- Attribut de la parcelle posé par PlotService : UserId du propriétaire, 0 = libre.
local OWNER_ATTRIBUTE = "OwnerUserId"
-- Clé du modificateur de StatsService qui immobilise le joueur sur le tapis.
local SPEED_MODIFIER = "Training"
-- Cantin (24/12, TreadmillMoveExit) : nombre de séances finies par TrainLeave (voir l'en-tête).
local LEAVES_ATTRIBUTE = "TreadmillLeaves"
-- 5.1 : « +1 par seconde » : le tapis crédite seconde par seconde.
local TREADMILL_TICK = 1

-- V0 proposé, absent du doc : délai (s) après la mise en place pendant lequel ni l'état du
-- Humanoid ni la position ne libèrent le joueur (la téléportation met un instant à arriver
-- chez le client, qui possède la physique de son perso).
local SETTLE_TIME = 0.5
-- V0 proposé, absent du doc : message au joueur qui essaie la machine d'un autre.
local NOT_OWNER_MESSAGE = "You can only train in your own shop."
-- V0 proposé, absent du doc : au plus un message de refus (s) par joueur, qui passe souvent à côté
-- des machines des autres.
local NOT_OWNER_COOLDOWN = 10

-- Entrée par zone (L-071 point 3, L-093 point 1). V0 proposés, absents du doc :
-- cadence du contrôle des zones (s) ; a115 : 0 = à chaque Heartbeat (au plus 6 joueurs × 12 machines,
-- quelques produits de matrices), au lieu de 0,1 ;
local CHECK_INTERVAL = 0
-- temps (s) dans la zone avant de monter ; a115 : 0 au lieu de 0,25 (Cantin, 2026-11-13 : la montée
-- doit être instantanée ; le client se met déjà en place à l'entrée dans la zone) ;
local START_DWELL = 0
-- tapis : marge (studs) autour de l'emprise de la bande pour rester en séance (poussé d'un pas ne
-- coupe pas la séance), hauteur du HumanoidRootPart au-dessus du dessus de la bande (un saut monte
-- d'environ 7 studs : sauter sur place ne coupe pas la séance).
local LEAVE_MARGIN = 1
local STAY_ABOVE = 12
-- a200 : attente (s) du tapis remplaçant d'une séance dont le tapis a été retiré (Config/Training).
local SWAP_GRACE: number = if type(Training.Treadmill.SwapGrace) == "number" then Training.Treadmill.SwapGrace else 0.5
-- a200 : écart (studs) entre l'ancienne et la nouvelle place au-dessous duquel le joueur n'est pas replacé.
local SWAP_REPLACE_EPSILON = 0.05
-- Cantin (24/12, TreadmillMoveExit), V0 : à moins de cet écart (studs), le client s'est déjà mis en place : le serveur ne le
-- replace pas (son placement, en retard d'un aller-retour, ramenait sur le tapis un joueur déjà descendu).
local IN_PLACE = 0.5

-- Cantin (08/12) : rythme du tapis (Features.TreadmillRhythm, lu à chaque contrôle par Shared/LiveFeatures ; module
-- facultatif : absent, l'interrupteur compte pour coupé). Attribut du Player, crochets de Studio (voir l'en-tête).
local RHYTHM_FEATURE = "TreadmillRhythm"
local MULTIPLIER_ATTRIBUTE = "TreadmillMultiplier"
local TEST_MULTIPLIER = "TreadmillMultiplierTest"
local TEST_BOOST = "TreadmillBoostTest"
local TEST_BOOST_DEFAULT = 2 -- bulle simulée par TreadmillBoostTest = true (ou une valeur qui n'est pas un nombre > 1)
local TEST_BOOST_CREDITS = 2 -- sans Config/Bubbles (module facultatif ici : bancs plus anciens)
local liveFeatures: any = nil
do
	local shared = ReplicatedStorage:FindFirstChild("Shared")
	local module = if shared then shared:FindFirstChild("LiveFeatures") else nil
	if module and module:IsA("ModuleScript") then
		local ok, result = pcall(require, module :: ModuleScript)
		liveFeatures = if ok and type(result) == "table" then result else nil
	end
end

-- Config/Bubbles (crédits d'une bulle simulée par TreadmillBoostTest), lu à l'usage : module facultatif ici.
local function bubblesConfig(): any
	local shared = ReplicatedStorage:FindFirstChild("Shared")
	local config = if shared then shared:FindFirstChild("Config") else nil
	local bubbles = if config then config:FindFirstChild("Bubbles") else nil
	if bubbles and bubbles:IsA("ModuleScript") then
		local ok, result = pcall(require, bubbles :: ModuleScript)
		return if ok and type(result) == "table" then result else nil
	end
	return nil
end

-- États du Humanoid qui font descendre du tapis : siège, nage… Sauter sur place ne fait pas descendre :
-- seule la position compte pour le saut.
local LEAVE_STATES: { [Enum.HumanoidStateType]: boolean } = {
	[Enum.HumanoidStateType.Seated] = true,
	[Enum.HumanoidStateType.Climbing] = true,
	[Enum.HumanoidStateType.Swimming] = true,
	[Enum.HumanoidStateType.FallingDown] = true,
	[Enum.HumanoidStateType.Ragdoll] = true,
	[Enum.HumanoidStateType.PlatformStanding] = true,
	[Enum.HumanoidStateType.Physics] = true,
	[Enum.HumanoidStateType.Flying] = true,
}

local TrainingService = {}

local machines: { [Instance]: Machine } = {}
local sessions: { [Player]: Session } = {}
-- Joueurs dans la zone d'une machine (avant START_DWELL), et la machine dont chaque joueur doit
-- sortir de la zone avant de remonter (séance finie, refus) ; dernier message de refus.
local standing: { [Player]: Standing } = {}
local blocked: { [Player]: Block } = {}
local refusedAt: { [Player]: number } = {}
-- a180 : arrivée de chaque joueur sur la bande d'un tapis (par un grand côté ?), TrainingZone.track.
local approaches: { [Player]: TrainingZone.Approach } = {}
local checkClock = 0
local gainHookWarned = false

local function log(message: string)
	if IS_STUDIO then
		print(`[TrainingService] {message}`)
	end
end

-- Rythme du tapis (Cantin, 08/12) : interrupteur en vigueur (coupé sans Shared/LiveFeatures).
local function rhythmOn(): boolean
	local live = liveFeatures
	if live == nil then
		return false
	end
	local ok, on = pcall(live.On, RHYTHM_FEATURE)
	return ok and on == true
end

-- Crochet de test du rythme, STUDIO SEULEMENT (voir l'en-tête) : GetGainMultiplier forcé (comme un pass).
local function studioMultiplier(value: number): number
	if not IS_STUDIO or not rhythmOn() then
		return value
	end
	local forced = workspace:GetAttribute(TEST_MULTIPLIER)
	return if type(forced) == "number" and forced > 0 and forced < math.huge then forced else value
end

local function isOwner(player: Player, machine: Machine): boolean
	return machine.plot:GetAttribute(OWNER_ATTRIBUTE) == player.UserId
end

-- Multiplicateur de l'accroche GetGainMultiplier (1 si elle échoue ou renvoie une valeur invalide).
local function gainMultiplier(player: Player, kind: MachineKind): number
	local ok, value = pcall(TrainingService.GetGainMultiplier, player, kind)
	if ok and type(value) == "number" and value == value and value > 0 and value < math.huge then
		return studioMultiplier(value)
	end
	if not gainHookWarned then
		gainHookWarned = true
		warn(`[TrainingService] GetGainMultiplier : erreur ou valeur invalide ({value}), multiplicateur 1 utilisé`)
	end
	return studioMultiplier(1)
end

-- Cantin (09/12) : multiplicateur de la bulle dont des crédits restent à verser (1 sans bulle).
local function boostOf(session: Session?): number
	local boost = if session then session.boost else nil
	return if boost ~= nil and boost.left > 0 then boost.multiplier else 1
end

-- Attribut TreadmillMultiplier d'un joueur (nil : interrupteur coupé), écrit seulement quand la valeur change.
local function publishRhythm(player: Player, value: number?)
	if player:GetAttribute(MULTIPLIER_ATTRIBUTE) ~= value then
		player:SetAttribute(MULTIPLIER_ATTRIBUTE, value)
	end
end

-- Rythme du tapis (Cantin, 08/12, revu le 09/12) : attribut TreadmillMultiplier de chaque joueur (voir l'en-tête) ; 1
-- hors séance, nil interrupteur coupé.
local function publishMultipliers()
	local on = rhythmOn()
	for _, player in Players:GetPlayers() do
		local session = sessions[player]
		publishRhythm(player, if not on then nil elseif session then session.rhythm else 1)
	end
end

-- Gain de Vitesse du tapis par seconde (v2 : 2^(niveau affiché − 1), bonus de GetGainMultiplier compris) et
-- niveau enregistré de son amélioration.
local function treadmillGain(player: Player): (number, number)
	local data = DataService.Get(player)
	local level = if data == nil then 0 else data.Upgrades.Treadmill
	return Formulas.TreadmillGain(level) * gainMultiplier(player, "Treadmill"), level
end

-- Géométrie (Shared/TrainingZone, commune avec le client).
local function inZone(machine: Machine, position: Vector3): boolean
	return TrainingZone.inZone(machine.zone, position)
end

local function overZone(machine: Machine, position: Vector3): boolean
	return TrainingZone.overZone(machine.zone, position)
end

-- Machine dont la zone contient `position` (celle au UsePoint le plus proche), ou nil.
local function machineAt(position: Vector3): Machine?
	local best: Machine? = nil
	local bestDistance = math.huge
	for _, machine in machines do
		if inZone(machine, position) then
			local distance = (machine.zone.usePoint.WorldPosition - position).Magnitude
			if distance < bestDistance then
				best, bestDistance = machine, distance
			end
		end
	end
	return best
end

-- HumanoidRootPart et Humanoid vivant du joueur, sinon nil.
local function bodyOf(player: Player): (BasePart?, Humanoid?)
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if humanoid == nil or humanoid.Health <= 0 then
		return nil, nil
	end
	local root = humanoid.RootPart
	if root == nil then
		return nil, nil
	end
	return root, humanoid
end

-- Audit du 13/12 (Features.PaidBubbleKeep, lu par BubbleService) : point d'accroche de la fin de séance, appelé par stop
-- quand une bulle garde `left` crédits ×multiplier pas versés. BubbleService le remplace (boost payé : les crédits qui
-- restent rendus au profil). Ne doit pas yield. Par défaut : rien.
function TrainingService.BoostCut(_player: Player, _multiplier: number, _left: number) end

local function stop(player: Player, reason: string)
	local session = sessions[player]
	if session == nil then
		return
	end
	sessions[player] = nil
	for _, connection in session.connections do
		connection:Disconnect()
	end
	-- Cantin (09/12) : bulle en cours : elle s'arrête, rien n'est versé d'avance (attribut rendu à 1 par publishMultipliers).
	-- Audit du 13/12 : ses crédits pas versés sont annoncés à BoostCut (avant la libération du profil au départ).
	local boost = session.boost
	session.boost = nil
	if boost ~= nil and boost.left > 0 then
		local ok, err = pcall(function()
			TrainingService.BoostCut(player, boost.multiplier, boost.left)
		end)
		if not ok then
			warn(`[TrainingService] BoostCut ({player.Name}) : {err}`)
		end
	end
	local machine = session.machine
	if machine.occupant == player then
		machine.occupant = nil
	end
	-- Pas de remontée en boucle : il sort de la zone, ou quitte le cœur de la machine et y revient,
	-- avant une nouvelle séance (déjà sorti, ou machine retirée : levé au contrôle suivant).
	if player.Parent == Players then
		blocked[player] = { machine = machine, armed = false }
	end
	StatsService.SetSpeedModifier(player, SPEED_MODIFIER, nil)
	if session.humanoid.Parent ~= nil then
		session.humanoid.AutoRotate = session.autoRotate
	end
	if player.Parent == Players then
		player:SetAttribute("TrainingMachine", nil)
	end
	log(
		`{player.Name} quitte le tapis ({reason}) : +{string.format("%.2f", session.gained)} Vitesse en {string.format("%.1f", os.clock() - session.startedAt)} s`
	)
end

-- Commence la séance. Renvoie false (rien ne change) si le personnage ne peut pas s'y mettre.
local function start(player: Player, machine: Machine): boolean
	local root, humanoid = bodyOf(player)
	if root == nil or humanoid == nil or humanoid.SeatPart ~= nil or player.Character == nil then
		return false
	end
	-- Cantin 18/12 (Features.NoTreadmillWhileStealing, lu à chaque montée) : un joueur qui porte un objet qu'il est en train de
	-- voler (portage de CarryService) ne monte pas sur le tapis en passant à côté. Un objet tenu en main (HeldItem) ne compte pas.
	if liveFeatures ~= nil and liveFeatures.On("NoTreadmillWhileStealing") == true then
		local okCarry, carrying = pcall(function(): boolean
			local CarryService: any = (require :: any)((script.Parent :: any).CarryService)
			return CarryService.IsCarrying(player) == true
		end)
		if okCarry and carrying then
			return false
		end
	end
	local character = player.Character :: Model
	-- Le contrôle des zones vient de vérifier qu'il est dans la zone de la machine (serveur seul).

	local now = os.clock()
	local session: Session = {
		machine = machine,
		humanoid = humanoid,
		root = root,
		target = TrainingZone.standingCFrame(machine.zone.usePoint, humanoid, root),
		startedAt = now,
		nextTick = now + TREADMILL_TICK,
		lastTap = -math.huge,
		gained = 0,
		autoRotate = humanoid.AutoRotate,
		connections = {},
		boost = nil,
		rhythm = 1,
	}
	sessions[player] = session
	machine.occupant = player
	standing[player] = nil

	AntiCheatService.Allow(player, 0, "TrainingService (placement sur la machine)") -- déplacement du code (DEV-060)
	if not TrainingZone.moveExit() or (root.Position - session.target.Position).Magnitude > IN_PLACE then
		character:PivotTo(session.target)
	end
	-- Gardé en place, sans rotation (a115) : il descend dès qu'il bouge (TrainLeave du client).
	StatsService.SetSpeedModifier(player, SPEED_MODIFIER, 0)
	humanoid.AutoRotate = false
	player:SetAttribute("TrainingMachine", machine.kind)

	-- Les événements arrivent en différé : ils ne doivent arrêter que cette séance-ci.
	local function leave(reason: string)
		if sessions[player] == session then
			stop(player, reason)
		end
	end
	table.insert(
		session.connections,
		humanoid.StateChanged:Connect(function(_old: Enum.HumanoidStateType, new: Enum.HumanoidStateType)
			if LEAVE_STATES[new] and os.clock() - session.startedAt >= SETTLE_TIME then
				leave(`état {new.Name}`)
			end
		end)
	)
	table.insert(
		session.connections,
		humanoid.Died:Connect(function()
			leave("mort")
		end)
	)
	table.insert(
		session.connections,
		player.CharacterRemoving:Connect(function()
			leave("perso retiré")
		end)
	)

	local gain, level = treadmillGain(player)
	log(`{player.Name} monte sur le tapis (niveau affiché {Formulas.TreadmillShownLevel(level)}, +{gain} Vitesse par seconde)`)
	return true
end

-- Un joueur vient de rester START_DWELL s dans la zone de `machine`. Une seule tentative par entrée :
-- refusé (pas propriétaire, machine prise…) ou parti en séance, il doit sortir de la zone (ou quitter
-- le cœur de la machine et y revenir) avant la suivante. Profil pas encore chargé : on réessaie au
-- contrôle suivant.
local function tryStart(player: Player, machine: Machine, now: number)
	if not isOwner(player, machine) then
		blocked[player] = { machine = machine, armed = false }
		log(
			`{player.Name} ne peut pas s'entraîner sur {machine.plot:GetFullName()} : OwnerUserId = {machine.plot:GetAttribute(OWNER_ATTRIBUTE)}, son UserId = {player.UserId}`
		)
		-- 24/12 : pas à un joueur au sol ou projeté, que le coup du propriétaire a fait passer au-dessus de son tapis.
		local humanoid = if player.Character then player.Character:FindFirstChildOfClass("Humanoid") else nil
		local last = refusedAt[player]
		if not (humanoid and humanoid.PlatformStand) and (last == nil or now - last >= NOT_OWNER_COOLDOWN) then
			refusedAt[player] = now
			Net.Server.Notify:Fire(player, NOT_OWNER_MESSAGE, "Warning")
		end
		return
	end
	if not DataService.IsLoaded(player) then
		return
	end
	if (machine.occupant ~= nil and machine.occupant ~= player) or not start(player, machine) then
		blocked[player] = { machine = machine, armed = false }
	end
end

-- Machine encore bloquée pour ce joueur à `position`, ou nil (voir l'en-tête : sorti de la zone, ou
-- revenu au cœur de la machine après l'avoir quitté).
local function blockedMachine(player: Player, position: Vector3?): Machine?
	local block = blocked[player]
	if block == nil then
		return nil
	end
	local machine = block.machine
	if block.left and position ~= nil and machines[machine.model] == machine then
		return machine -- Cantin (24/12) : descendu de lui-même, son client ne l'a pas encore redemandé
	end
	if position == nil or machines[machine.model] ~= machine or not overZone(machine, position) then
		-- Sorti de la zone (ou plus de personnage, ou machine retirée) : la prochaine entrée compte.
		blocked[player] = nil
		return nil
	end
	local inCore = TrainingZone.inCore(machine.zone, position)
	if not inCore then
		block.armed = true
	elseif block.armed then
		-- Il avait quitté le cœur de la machine et y revient : il veut remonter.
		blocked[player] = nil
		return nil
	end
	return machine
end

-- Contrôle des zones (CHECK_INTERVAL) : qui reste START_DWELL s dans la zone d'une machine y monte.
local function checkZones(now: number)
	for _, player in Players:GetPlayers() do
		local root, humanoid = bodyOf(player)
		local position = if root then root.Position else nil
		local found = if position then machineAt(position) else nil
		-- a180 : suivi à chaque contrôle, même en séance (comme le client) ; un tapis n'accueille que sur
		-- sa bande, entré par un de ses grands côtés.
		local approach = approaches[player]
		if approach == nil then
			approach = TrainingZone.newApproach()
			approaches[player] = approach
		end
		local allowed = true
		if position == nil then
			approach.lastPosition = nil
			approach.zone = nil
		elseif
			not TrainingZone.track(approach, if found then found.zone else nil, position)
			and Training.Treadmill.SideEntryOnly
		then
			allowed = false
		end
		local machine = if allowed then found else nil
		if sessions[player] then
			standing[player] = nil
			continue -- déjà en séance (leaveReason la surveille)
		end
		local block = blockedMachine(player, position)
		if root == nil or humanoid == nil or machine == nil or machine == block or humanoid.SeatPart ~= nil then
			standing[player] = nil
			continue
		end
		local stand = standing[player]
		if stand == nil or stand.machine ~= machine then
			stand = { machine = machine, since = now }
			standing[player] = stand
		end
		if now - stand.since >= START_DWELL then
			standing[player] = nil
			tryStart(player, machine, now)
		end
	end
end

-- Tapis : crédite chaque seconde écoulée (plusieurs d'un coup si le serveur a ralenti).
local function creditTreadmill(player: Player, session: Session, now: number)
	local settings = Training.Treadmill
	while now >= session.nextTick do
		local tickAt = session.nextTick
		session.nextTick += TREADMILL_TICK
		local bonus = if tickAt - session.lastTap <= settings.TapBonusWindow then 1 + settings.TapBonus else 1
		local gain = TREADMILL_TICK * treadmillGain(player) * bonus
		-- Cantin (09/12) : bulle ×N : ce crédit entier × N (un de ceux qui restent) ; le multiplicateur de ce crédit est
		-- publié juste avant sa hausse de Speed (le client le lit en la recevant).
		local boost = session.boost
		local n = 1
		if boost ~= nil then
			n = boost.multiplier
			boost.left -= 1
			if boost.left <= 0 then
				session.boost = nil
			end
		end
		if n > 1 then
			gain *= n
		end
		session.rhythm = n
		if rhythmOn() then
			publishRhythm(player, n)
		end
		-- nil : profil plus chargé, rien n'est crédité
		if StatsService.AddSpeed(player, gain) ~= nil then
			session.gained += gain
		end
	end
end

-- Raison de libérer le joueur, ou nil s'il reste sur la machine.
local function leaveReason(player: Player, session: Session, now: number): string?
	if player.Parent ~= Players or session.humanoid.Health <= 0 or session.root.Parent == nil then
		return "perso absent"
	end
	if not isOwner(player, session.machine) then
		return "parcelle perdue"
	end
	if now - session.startedAt < SETTLE_TIME then
		return nil
	end
	local position = session.root.Position
	if not TrainingZone.overBelt(session.machine.zone, position, LEAVE_MARGIN, STAY_ABOVE) then
		return "descendu du tapis"
	end
	return nil
end

-- a200 : tapis qui remplace celui de `session` (même parcelle, même sorte, libre) sous le joueur, ou nil.
local function replacementFor(player: Player, session: Session): Machine?
	local old = session.machine
	local position = session.root.Position
	for _, machine in machines do
		if
			machine ~= old
			and machine.plot == old.plot
			and machine.kind == old.kind
			and (machine.occupant == nil or machine.occupant == player)
			and (inZone(machine, position) or TrainingZone.overBelt(machine.zone, position, LEAVE_MARGIN, STAY_ABOVE))
		then
			return machine
		end
	end
	return nil
end

-- a200 : la séance passe sur `machine` (variante posée à l'amélioration), sans rien couper.
local function adopt(player: Player, session: Session, machine: Machine)
	local old = session.machine
	if old.occupant == player then
		old.occupant = nil
	end
	session.machine = machine
	session.orphanedAt = nil
	machine.occupant = player
	local approach = approaches[player]
	if approach then
		TrainingZone.adopt(approach, machine.zone)
	end
	local target = TrainingZone.standingCFrame(machine.zone.usePoint, session.humanoid, session.root)
	if (target.Position - session.target.Position).Magnitude > SWAP_REPLACE_EPSILON then
		local character = player.Character
		if character then
			AntiCheatService.Allow(player, 0, "TrainingService (tapis remplacé par sa variante)")
			character:PivotTo(target)
		end
	end
	session.target = target
	log(`{player.Name} reste en séance sur le nouveau tapis ({machine.model:GetFullName()})`)
end

local function update(dt: number)
	local now = os.clock()
	for player, session in sessions do
		local orphanedAt = session.orphanedAt
		if orphanedAt then
			-- a200 : tapis retiré ; la séance attend son remplaçant (crédits gardés pendant l'attente).
			local replacement = replacementFor(player, session)
			if replacement then
				adopt(player, session, replacement)
			elseif now - orphanedAt >= SWAP_GRACE then
				stop(player, "machine retirée")
				continue
			end
		end
		local reason: string? = nil
		if session.orphanedAt == nil then
			reason = leaveReason(player, session, now)
		elseif player.Parent ~= Players or session.humanoid.Health <= 0 or session.root.Parent == nil then
			reason = "perso absent"
		end
		if reason then
			stop(player, reason)
		else
			creditTreadmill(player, session, now)
		end
	end
	checkClock += dt
	if checkClock >= CHECK_INTERVAL then
		-- Le reste est gardé (cadence juste en moyenne), sans rafale après un ralentissement.
		checkClock = math.min(checkClock - CHECK_INTERVAL, CHECK_INTERVAL)
		checkZones(now)
	end
	-- Rythme du tapis (Cantin, 08/12, revu le 09/12) : attribut du rythme (interrupteur, descente) à chaque image.
	publishMultipliers()
end

local function onTap(player: Player)
	local session = sessions[player]
	if session == nil then
		-- Pas sur une machine : tap ignoré. Cantin (24/12, TreadmillMoveExit) : après une descente, le client qui remonte sur son
		-- tapis le dit par ce tap ; la zone et le propriétaire se vérifient ensuite comme toujours (checkZones).
		local block = blocked[player]
		if block and block.left then
			blocked[player] = nil
		end
		return
	end
	session.lastTap = os.clock() -- bonus × (1 + Training.Treadmill.TapBonus) sur la seconde qui suit (0 depuis le 28/11)
end

-- TrainLeave (a115) : le joueur a bougé (touche de déplacement ou joystick) au tapis, il en descend.
-- Sans risque : il ne fait que finir sa propre séance.
-- Pas encore en séance (sa montée, prédite par le client, n'est pas encore vue ici) : le tapis où il
-- est se bloque, comme après une séance, pour qu'il n'y soit pas remis.
local function onLeave(player: Player)
	local session = sessions[player]
	if TrainingZone.moveExit() then
		-- Cantin (24/12) : la séance finit, et son tapis attend que son client le redemande, où que soit le joueur (sa position
		-- d'ici est en retard). Déjà descendu (demande en double ou en retard) : rien d'autre à faire.
		if session then
			local count = player:GetAttribute(LEAVES_ATTRIBUTE)
			player:SetAttribute(LEAVES_ATTRIBUTE, (if type(count) == "number" then count else 0) + 1)
			stop(player, "a bougé")
		end
		for _, machine in machines do
			if isOwner(player, machine) then
				blocked[player] = { machine = machine, armed = false, left = true }
				standing[player] = nil
			end
		end
		return
	end
	if session then
		stop(player, "a bougé")
		return
	end
	local root = bodyOf(player)
	local under = if root then machineAt(root.Position) else nil
	if under then
		blocked[player] = { machine = under, armed = false }
		standing[player] = nil
	end
end

-- Première parcelle (tag PlayerPlot) parmi les ancêtres de la machine, dans Workspace.
local function findPlot(model: Instance): Instance?
	local current = model.Parent
	while current ~= nil and current ~= workspace do
		if CollectionService:HasTag(current, PLOT_TAG) then
			return current
		end
		current = current.Parent
	end
	return nil
end

local function register(model: Instance, kind: MachineKind)
	if machines[model] or not model:IsDescendantOf(workspace) then
		return
	end
	local plot = findPlot(model)
	if plot == nil then
		return -- hors parcelle (_INBOX_CLEMENT, modèle de référence…) : rien
	end
	-- Zone d'entrée (L-093) : la pièce UseZone de Clément, sinon la boîte du modèle, calculée une fois
	-- Shared/TrainingZone.
	local zone = TrainingZone.describe(model, kind)
	if zone == nil then
		warn(
			`[TrainingService] {model:GetFullName()} : pas d'Attachment {TrainingZone.USE_POINT} (contrat 10.4), machine inutilisable`
		)
		return
	end

	local machine: Machine = {
		kind = kind,
		model = model,
		plot = plot,
		zone = zone,
		occupant = nil,
	}
	-- Plus d'invite sur les machines (L-071, L-093) : celle que le modèle porterait est désactivée.
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("ProximityPrompt") and descendant.Enabled then
			descendant.Enabled = false
			log(`{descendant:GetFullName()} : invite désactivée, on monte en entrant dans la zone (L-093)`)
		end
	end
	-- La bande sert à rester en séance (la zone sert à monter).
	if zone.belt == nil then
		local size = TrainingZone.FALLBACK_BELT_SIZE
		warn(
			`[TrainingService] {model:GetFullName()} : pas de pièce {TrainingZone.BELT} (contrat 10.4) : on s'entraîne sur une zone de {size.X} × {size.Z} studs autour du {TrainingZone.USE_POINT}`
		)
	end
	machines[model] = machine
end

local function unregister(model: Instance)
	local machine = machines[model]
	if machine == nil then
		return
	end
	machines[model] = nil
	local occupant = machine.occupant
	local session = if occupant then sessions[occupant] else nil
	if session and session.machine == machine then
		-- a200 : variante posée à l'amélioration : la séance attend le nouveau tapis (update), sans s'arrêter.
		session.orphanedAt = os.clock()
	elseif occupant then
		stop(occupant, "machine retirée")
	end
	for player, stand in standing do
		if stand.machine == machine then
			standing[player] = nil
		end
	end
end

local function watchTag(tag: string, kind: MachineKind)
	CollectionService:GetInstanceAddedSignal(tag):Connect(function(model: Instance)
		register(model, kind)
	end)
	CollectionService:GetInstanceRemovedSignal(tag):Connect(unregister)
	for _, model in CollectionService:GetTagged(tag) do
		register(model, kind)
	end
end

function TrainingService.Stop(player: Player)
	-- Même pas encore monté (dans une zone, avant START_DWELL) : il en sort avant la prochaine fois.
	local root = bodyOf(player)
	local under = if root and player.Parent == Players then machineAt(root.Position) else nil
	if under then
		blocked[player] = { machine = under, armed = false }
	end
	standing[player] = nil
	stop(player, "demandé par un service")
end

function TrainingService.GetGainMultiplier(_player: Player, _kind: MachineKind): number
	return 1
end

-- Vague 64 (a214) : en séance sur le tapis (bulles ×N de BubbleService).
function TrainingService.IsTraining(player: Player): boolean
	return sessions[player] ~= nil
end

-- Vague 64 (a214) : gain d'une seconde de tapis, comme creditTreadmill sans le bonus du tap ni celui d'une bulle.
function TrainingService.GainPerSecond(player: Player): number
	local gain = treadmillGain(player)
	return TREADMILL_TICK * gain
end

-- Cantin (09/12) : multiplicateur de la bulle dont des crédits restent à verser (1 sans bulle).
function TrainingService.BubbleMultiplier(player: Player): number
	return boostOf(sessions[player])
end

-- Audit du 13/12 (PaidBubbleKeep) : crédits pas encore versés du bonus de bulle en cours (0 sans bulle).
function TrainingService.BubbleLeft(player: Player): number
	local session = sessions[player]
	local boost = if session then session.boost else nil
	return if boost then boost.left else 0
end

-- Cantin (09/12) : bonus de bulle (voir l'en-tête) : les `credits` prochains crédits × multiplier. La plus forte garde
-- la place ; le compte de crédits repart d'ici.
function TrainingService.BubbleBoost(player: Player, multiplier: number, credits: number): boolean
	local session = sessions[player]
	if session == nil or not rhythmOn() then
		return false
	end
	if not (type(multiplier) == "number" and multiplier >= 1 and multiplier < math.huge) then
		return false
	end
	if not (type(credits) == "number" and credits >= 1 and credits < math.huge) then
		return false
	end
	local kept = math.max(multiplier, boostOf(session))
	local count = math.floor(credits)
	session.boost = { multiplier = kept, left = count }
	session.rhythm = kept
	publishRhythm(player, kept) -- tout de suite, avant BubbleGone
	log(`{player.Name} : bulle ×{kept} sur {count} crédit(s)`)
	return true
end

function TrainingService.Init()
	watchTag(TREADMILL_TAG, "Treadmill")
	Net.Server.TrainTap:Connect(onTap)
	Net.Server.TrainLeave:Connect(onLeave)
	RunService.Heartbeat:Connect(update)
	if IS_STUDIO then
		-- Crochet de test du rythme (Studio seulement) : TreadmillBoostTest = N, une bulle ×N simulée (voir l'en-tête).
		workspace:GetAttributeChangedSignal(TEST_BOOST):Connect(function()
			local value = workspace:GetAttribute(TEST_BOOST)
			if value == nil then
				return
			end
			local multiplier = if type(value) == "number" and value > 1 and value < math.huge then value else TEST_BOOST_DEFAULT
			local config = bubblesConfig()
			local credits = TEST_BOOST_CREDITS
			if config and type(config.BoostCredits) == "number" then
				local big = type(config.BigFrom) == "number" and multiplier >= config.BigFrom and type(config.BoostCreditsBig) == "number"
				credits = if big then config.BoostCreditsBig else config.BoostCredits
			end
			local count = 0
			for player in sessions do
				if TrainingService.BubbleBoost(player, multiplier, credits) then
					count += 1
				end
			end
			log(`bulle de test (TreadmillBoostTest) : ×{multiplier} sur {credits} crédit(s) pour {count} joueur(s) sur le tapis`)
			workspace:SetAttribute(TEST_BOOST, nil)
		end)
	end

	-- Avant la libération du profil : la séance se termine pendant que l'écriture compte encore.
	DataService.OnProfileReleasing(function(player: Player)
		stop(player, "départ")
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		stop(player, "départ")
		standing[player] = nil
		blocked[player] = nil
		refusedAt[player] = nil
		approaches[player] = nil
	end)
end

return TrainingService
