--!strict
-- MusicController (DEV-051, client) : la musique de fond du joueur, en fondu enchaîné avec les musiques
-- d'événement (liaison L-056, demande de Clément du 2026-11-07 ; valeurs : Config/Music).
--
-- Fond (demande de Cantin du 2026-11-11 : plus de musique par zone) : partout, zone safe, couloir,
-- toutes les zones, de jour comme de nuit, la playlist Music.AmbientTracks (6 morceaux, Morning Mood
-- en premier) : chaque morceau joue une fois (copie sans boucle) ; à sa fin (signal Ended), le suivant
-- monte en fondu (FadeTime), et après le dernier on repart du premier. Elle ne redémarre pas d'une
-- zone à l'autre (la position du joueur ne compte pas pour le fond). Un morceau absent de Studio est
-- sauté (une ligne en Studio, une fois) ; aucun morceau : Music.FallbackTrack (MUS_Hub) en boucle
-- partout (une ligne) ; sans lui non plus : silence (hors événements). MUS_Z1 à MUS_Z6 ne sont plus
-- jouées.
--
-- Pistes : les Sound de Clément dans ReplicatedStorage/Assets/Music (sous-dossiers compris). Ils ne
-- sont jamais modifiés : chaque piste jouée est une copie, faite la première fois qu'elle sert, rangée
-- dans SoundService (son 2D, chez ce joueur seulement), en boucle (Looped forcé sur la copie), sauf
-- les morceaux de la playlist (Looped = false forcé).
-- Volume plein d'une piste = le Volume du Sound de Clément × le réglage du joueur (attribut
-- Music.VolumeAttribute du Player local, de 0 à 1, absent : 1 ; posé par UI_Settings), suivi en direct.
--
-- Fondu : une seule piste visée à la fois. Elle monte vers son volume plein pendant que toutes les
-- autres descendent, à la même vitesse (de 0 au plein en FadeTime s) : deux pistes ne sont jamais à
-- fond ensemble, et leurs parts additionnées ne dépassent jamais une piste pleine. Une piste
-- descendue à 0 est mise en pause (Playing = false) : le morceau de fond reprend où il en était après
-- un événement.
--
-- Musiques d'événement (liaison L-071, points 6 et 7 ; Config/Music), avant le fond, dans cet ordre :
--   1. poursuite : Music.ChaseTrack (MUS_Chase) tant qu'un vigile poursuit le joueur local
--      (ChaseController.IsChased, d'après le remote ChaseState de GuardService) ;
--   2. braquage (vague 26, ordre de Clément) : Music.HeistTrack (MUS_Heist) tant qu'un chrono de
--      braquage est affiché chez le joueur (HeistController.GetTimers, remote HeistTimer, après la casse
--      d'une vitrine), avec la respiration Music.HeistBreath (Heist_Breath, Assets/Sounds) en boucle,
--      dont le volume suit le fondu de MUS_Heist (son d'effet : groupe SFX, réglage SfxVolume) ;
--      braquage sans chrono (Cantin 05/12, Features.HeistNoTimer / HeistNoTimerDev, avec le braquage sous surveillance ;
--      HeistController.InHeist) : aussi de la casse à l'entrée (chrono HEIST reçu mais caché) et tant que le joueur est
--      entré dans le magasin (attribut StealthStore), hors cinématique d'ouverture : du 1er coup sur la vitrine (chrono de
--      police, comme avant) à la sortie, la capture ou la réapparition. Coupé : le chrono seul, comme avant ;
--   3. camion : Music.TruckTrack (MUS_Truck) tant que le joueur est à moins de TruckRadius studs d'un
--      camion de l'événement (tag EventTruck, posé par TruckEventService) ou, après l'explosion, d'un de
--      ses colis au sol (Workspace/CarryDrops, attribut TruckBox). Une fois dedans, il en sort au-delà
--      de TruckRadius + TruckExitMargin. Camion et colis hors du streaming : pas comptés ;
--   3 bis. événement (L-1050 point 15, Features.EventDisplay ; Config/Music.EventPrefix) : MUS_Event_<Id> tant que le thème joué par
--      EventThemeController, sinon l'événement live, est en cours ; en fondu avec le fond, qui reprend où il en était ;
--   4. sinon le fond (plus haut).
-- Une musique d'événement absente (ou qui n'est pas un Sound) ne change rien : la suivante, ou le
-- fond, continue (une ligne en Studio, une fois). Redescendue au silence, elle repart du début au
-- prochain événement (RestartEventTracks ; MUS_Chase part de Config/ChaseFeel.MusicStartAt, L-095, la
-- première fois comme les suivantes) ; reprise pendant son fondu de sortie, elle continue sans saut.
-- Vague 24 : MUS_Chase n'est visée que Config/ChaseFeel.MusicDelay s après le départ de la poursuite
-- (sons du départ espacés), sauf pendant ce fondu de sortie (elle reprend tout de suite).
--
-- a477 (L-377, L-385, Clément 25/11 ; Config/Music.Steal, Features.StealMusic / StealMusicDev) : musique du vol.
-- Allumée, l'ordre devient :
-- Cantin 11/12 (Features.ChaseMusicOnSpotted / …Dev, Shared/ChaseMusicRule) : MUS_Steal ne joue plus à la seule prise : seulement si un vigile
-- poursuit le joueur local (IsChased) ; sinon le fond continue. MUS_Chase part à la poursuite. Coupé : comme avant.
--   0a. vol : Steal.StealTrack (MUS_Steal) tant que le joueur local porte un objet volé (attribut Carrying de
--       CarryService : rayon PNJ comme présentoir d'un joueur), avec ou sans vigile. À la prise (Carrying posé), revue
--       tout de suite ; MUS_Steal repart du début, monte en TensionFadeIn s, et la piste qui jouait est coupée net
--       (CutOthersOnSteal). Arrivée (fin du portage et remote ItemSecured à 1 s au plus l'un de l'autre) : MUS_Steal
--       descend en SafeOutTime s et le fond ne revient que SafeReturnDelay s après ; sinon (objet lâché) : fondu normal. Capture : CutChase coupe
--       aussi MUS_Steal, qui ne repart pas avant la fin du portage ;
--   0b. victime : Steal.VictimTrack (MUS_Victim) tant qu'un voleur porte un objet du joueur local
--       (TheftAlertController.IsRobbed), montée en TensionFadeIn s ;
--   1. poursuite (MUS_Chase, montée en TensionFadeIn s, délai MusicDelay inchangé) ;
--   2. braquage : chrono PNJ comme avant, et aussi dès le 1er coup du joueur local sur la porte d'une boutique de joueur
--      (remote WindowHit, Id « Plot_<PlotIndex> »), tant que ce coup date de PlotHeistHold s au plus ou que la boutique
--      reste ouverte au vol (StealOpen) à PlotHeistRadius studs au plus ;
--   3. camion ; 4. fond.
-- Coupée : rien de tout cela, la musique fait exactement comme avant.
-- L-739 (Features.HeistUiSafeHide / …Dev, décidé par ChaseController.StealCalm) : objet ramené du couloir dans la zone
-- safe, pas encore posé : MUS_Steal sort comme à l'arrivée (SafeOutTime, fond après SafeReturnDelay) ; MUS_Chase suit
-- IsChased, déjà faux au calme. Elle revient si le joueur, ressorti avec l'objet, est poursuivi. Coupé : comme avant.
-- Audit copie conforme 15/12 (Features.ProtoFidelityChase / …Dev, revu à chaque revue ; Config/Music.ProtoChase) : MUS_Heist
-- monte en HeistFadeIn s et descend en HeistFadeOut s (prototype feel2 de Clément) ; les autres pistes gardent leurs fondus.
-- Coupé : FadeTime, comme avant.
--
-- Rien n'est envoyé au serveur. API (client) :
--   MusicController.GetState() -> { Track, Levels, Event }
--       Piste visée (nil : silence), part du volume plein de chaque copie (0 à 1) et événement dont la
--       musique joue ("Steal", "Victim", "Chase", "Heist", "Truck", nil : le fond), pour un test dans Studio (barre de
--       commande côté client).
--   MusicController.CutChase()   vague 59 : coupe MUS_Chase d'un coup (capture, CatchSceneController) ; a477 : MUS_Steal aussi
--
-- Cantin 08/12 (passe son, V0 validée ; Features.SoundPass / SoundPassDev lus par Controllers/UI/SoundPass à chaque appel ;
-- réglages Config/Music.SoundPass ; fiche docs/references/SoundDesign-Clip-2026-12-08.md, recettes 5 et 6) : toutes les
-- musiques (pas la respiration Heist_Breath) passent par un gain commun = baisse × coupure, et chaque copie reçoit un
-- EqualizerSoundEffect (fait à la première baisse) qui l'étouffe à proportion de la baisse. Éteinte : gain 1, aucun
-- égaliseur, la musique d'avant exactement.
--   MusicController.Duck(key, on)   on : une raison de baisser (RevealController : ouverture d'un colis par le joueur
--       local) ; la musique descend vers SoundPass.UnboxVolume et s'étouffe en UnboxDownTime s tant qu'une raison reste,
--       puis revient en UnboxUpTime s. Passe son éteinte : on = true ignoré ; on = false retire toujours la raison.
--   MusicController.Silence(hold)   coupe la musique net (volume 0 tout de suite) pendant `hold` s (remplace une coupure
--       en cours ; 0 : la fin de la coupure tout de suite), puis elle revient en SilenceUpTime s, au niveau baissé si une
--       ouverture est en cours. Passe son éteinte : rien.
--   GetState() rend aussi Duck (0 à 1, part de la baisse en cours) et Gain (gain commun appliqué).
--
-- L-953 (Clément 18/12, L953-Heist.patch recalé sur le film V29 ; Features.OpeningHeistMusic / …Dev, lu au début de chaque
-- scène) : MUS_Heist joue aussi pendant l'ouverture d'un colis par le joueur local, crochetage compris, au rang du braquage
-- (MUS_Steal, MUS_Victim et MUS_Chase gardent leur priorité). Déjà en train de jouer, elle continue sans repartir du début.
-- Heist_Breath ne joue pas pour la seule ouverture. Coupé : comme avant.
--   MusicController.OpeningHeist(key, on)   on : une scène d'ouverture commence (RevealController) ; off : elle est finie. La
--       musique tient encore jusqu'à la fin de RevealProtected (le serveur le lève un instant après le film) : sans cela, elle
--       tomberait à zéro entre le film et la fuite, puis repartirait du début.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Music = require(Shared:WaitForChild("Config"):WaitForChild("Music"))
local ChaseMusicRule = require(Shared:WaitForChild("ChaseMusicRule"))
-- Départ de MUS_Chase (L-095, Clément : « à partir de 1,5 s ») : Config/ChaseFeel.MusicStartAt, 0 sans lui.
local chaseFeelModule = Shared:WaitForChild("Config"):FindFirstChild("ChaseFeel")
local CHASE_START_AT: number = if chaseFeelModule and chaseFeelModule:IsA("ModuleScript")
	then (require(chaseFeelModule) :: any).MusicStartAt or 0
	else 0
-- Vague 24 (sons du départ espacés) : MUS_Chase ne monte que Config/ChaseFeel.MusicDelay s après le
-- départ de la poursuite (0 sans lui), sauf si elle est encore audible (fondu de sortie).
local CHASE_DELAY: number = if chaseFeelModule and chaseFeelModule:IsA("ModuleScript")
	then (require(chaseFeelModule) :: any).MusicDelay or 0
	else 0

-- a477 (L-385) : musique du vol, Config/Music.Steal (absent d'un ancien Config : coupée).
local STEAL: any = (Music :: any).Steal
local STEAL_ON: boolean = type(STEAL) == "table" and STEAL.Enabled == true
local STEAL_TRACK: string? = if STEAL_ON then STEAL.StealTrack else nil
local FAST_IN: { [string]: boolean } = {}
if STEAL_ON then
	for _, name in STEAL.TensionTracks do
		FAST_IN[name] = true
	end
end
-- Arrivée (L-385 point 5) : remote ItemSecured (objet mis à l'abri, magasin PNJ comme boutique de joueur) reçu à
-- SECURED_WINDOW s au plus de la fin du portage, dans un sens ou dans l'autre. Les boutiques sont dans la zone safe :
-- la position seule ne distingue pas l'arrivée d'un objet lâché chez la victime.
local SECURED_WINDOW = 1

type Track = {
	Copy: Sound,
	FullVolume: number, -- Volume du Sound de Clément
	Level: number, -- part du volume plein, de 0 à 1
	Written: number, -- dernier Volume écrit sur la copie
	Eq: EqualizerSoundEffect?, -- Cantin 08/12 (passe son) : étouffement, fait à la première baisse
}

export type EventKind = string -- "Chase", "Heist" ou "Truck"

export type State = {
	Track: string?,
	Levels: { [string]: number },
	Event: EventKind?,
	Duck: number, -- Cantin 08/12 (passe son) : part de la baisse en cours, de 0 à 1
	Gain: number, -- Cantin 08/12 (passe son) : gain commun appliqué aux musiques (baisse × coupure)
}

-- Ce que ce contrôleur utilise de ChaseController.
type ChaseApi = {
	IsChased: () -> boolean,
	StealCalm: (() -> boolean)?, -- L-739 (absent d'un ancien ChaseController : jamais au calme)
}

-- Ce que ce contrôleur utilise de HeistController (chronos affichés : storeId → endsAt, heure serveur ; InHeist :
-- braquage sans chrono, HeistNoTimer, absent d'un ancien HeistController).
type HeistApi = {
	GetTimers: () -> { [string]: number },
	InHeist: (() -> boolean)?,
}

-- a477 : ce que ce contrôleur utilise de TheftAlertController.
type TheftApi = {
	IsRobbed: () -> boolean,
}

local ROOT_PART = "HumanoidRootPart"
-- a477 : posés par le serveur (mêmes noms dans CarryService, PvPService, WindowService, PlotService).
local CARRYING_ATTRIBUTE = "Carrying"
local PLOT_TAG = "PlayerPlot"
local PLOT_INDEX_ATTRIBUTE = "PlotIndex"
local STEAL_OPEN_ATTRIBUTE = "StealOpen"
local PLOT_WINDOW_PATTERN = "^Plot_(%d+)"
local PROTECTED_ATTRIBUTE = "RevealProtected" -- L-953 : Shared/ShelfOpenState.ProtectedAttribute (StoreHeistService)
-- Posés par le serveur (mêmes noms dans TruckEventService et CarryService).
local TRUCK_TAG = "EventTruck"
local DROPS_FOLDER = "CarryDrops"
local TRUCK_BOX_ATTRIBUTE = "TruckBox"

local IS_STUDIO = RunService:IsStudio()
local FOLDER_PATH = `ReplicatedStorage.{table.concat(Music.Folder, ".")}`

local localPlayer = Players.LocalPlayer

local MusicController = {}

local tracks: { [string]: Track } = {} -- copies faites, par nom de piste
local target: string? = nil -- piste visée ; nil = silence
local volumeScale = 1
local sinceCheck = math.huge -- première vérification à la première image
local said: { [string]: boolean } = {}
local chase: ChaseApi? = nil
local heist: HeistApi? = nil
local breath: Sound? = nil -- copie en boucle de Heist_Breath, avec MUS_Heist
local breathFull = 0 -- Volume du Sound de Clément
local event: EventKind? = nil -- événement dont la musique joue
local nearTruck = false -- dans le cercle du camion (avec la marge de sortie)
local chasedFor = 0 -- secondes depuis le départ de la poursuite (0 hors poursuite)
local ambientIndex = 1 -- morceau de la playlist en cours (Music.AmbientTracks)
-- a477 (L-385) :
local theft: TheftApi? = nil
local stealBlocked = false -- capture : MUS_Steal ne repart pas avant la fin du portage
local stealOutFast = false -- arrivée en zone safe : MUS_Steal descend en SafeOutTime s
local holdUntil = -math.huge -- arrivée en zone safe : silence de fond jusqu'à cette heure (os.clock)
local plotHitIndex: number? = nil -- boutique de joueur frappée en dernier par le joueur local (PlotIndex)
local plotHitAt = -math.huge -- heure (os.clock) de ce coup
local carryEndedAt = -1e9 -- heure (os.clock) de la dernière fin de portage
local securedAt = -2e9 -- heure (os.clock) du dernier ItemSecured (jamais : loin de carryEndedAt)
local calmWas = false -- L-739 : ChaseController.StealCalm à la vérification précédente
-- Cantin 08/12 (passe son, Config/Music.SoundPass) :
local SOUND_PASS: any = (Music :: any).SoundPass -- réglages (absents d'un ancien Config : rien)
local duckKeys: { [string]: boolean } = {} -- raisons de baisser en cours (Duck)
local duck = 0 -- part de la baisse en cours, de 0 (rien) à 1 (UnboxVolume et étouffement pleins)
local silenceLeft = 0 -- s de coupure restantes (Silence)
local silenceGain = 1 -- part de la musique après une coupure, de 0 (coupée) à 1
local soundPassApi: any = nil
local soundPassLooked = false
-- Audit copie conforme 15/12 (Features.ProtoFidelityChase, revu à chaque revue) : fondus de MUS_Heist du prototype.
local PROTO_CHASE: any = (Music :: any).ProtoChase
local protoHeist = false
-- L-953 (OpeningHeist) :
local OPENING_FADE = 0.18 -- s : fondu vers MUS_Heist pendant l'ouverture (L953-Heist.patch de Clément)
local openingKeys: { [string]: boolean } = {} -- scènes d'ouverture du joueur local en cours
local openingTail = false -- scène finie, RevealProtected pas encore levé par le serveur
local openingOnly = false -- MUS_Heist visée pour la seule ouverture (aucun braquage en cours) : pas de respiration
local breathPart = 1 -- part de la respiration : 1 en braquage, descend à 0 quand seule l'ouverture garde MUS_Heist
local lastHeistLevel = 0 -- part de MUS_Heist à l'image d'avant

local function sayOnce(key: string, message: string, isProblem: boolean?)
	if not IS_STUDIO or said[key] then
		return
	end
	said[key] = true
	if isProblem then
		warn(`[MusicController] {message}`)
	else
		print(`[MusicController] {message}`)
	end
end

-- Pistes ----------------------------------------------------------------------------------------------

-- `effect` : ce que le manque de la piste change, pour la ligne de Studio (nil : pas de ligne).
local function findTemplate(name: string, effect: string?): Sound?
	local current: Instance? = ReplicatedStorage
	for _, segment in Music.Folder do
		current = if current then current:FindFirstChild(segment) else nil
	end
	if current == nil then
		sayOnce("folder", `{FOLDER_PATH} absent : pas de musique (L-056)`)
		return nil
	end
	local found = current:FindFirstChild(name, true)
	if found and found:IsA("Sound") then
		return found :: Sound
	end
	if effect then
		sayOnce(`track:{name}`, `{name} absent de {FOLDER_PATH} (ou pas un Sound) : {effect}`)
	end
	return nil
end

local SKIP_EFFECT = "morceau sauté dans la playlist de fond (demande du 2026-11-11)"

-- Fin d'un morceau de la playlist (signal Ended) : il est remis au début et à 0, et si c'était le
-- morceau en cours, on passe au suivant (après le dernier : le premier), revu à l'image suivante.
local function onAmbientEnded(name: string)
	local track = tracks[name]
	if track then
		track.Level = 0
		track.Copy.TimePosition = 0
	end
	local list = Music.AmbientTracks
	if list[ambientIndex] == name then
		ambientIndex = ambientIndex % #list + 1
	end
	sinceCheck = math.huge
end

-- La copie de la piste `name`, faite au besoin ; false si la piste manque. `ambient` : morceau de la
-- playlist (sans boucle, suivi de sa fin) ; sinon la copie joue en boucle.
local function ensureTrack(name: string, effect: string?, ambient: boolean?): boolean
	if tracks[name] then
		return true
	end
	local template = findTemplate(name, effect)
	if template == nil then
		return false
	end
	local copy = template:Clone() :: Sound?
	if copy == nil then
		sayOnce(`archivable:{name}`, `{name} ne se copie pas (Archivable = false) : {effect or SKIP_EFFECT}`, true)
		return false
	end
	copy.Looped = not ambient
	copy.Playing = false
	copy.Volume = 0
	copy.Parent = SoundService
	if ambient then
		copy.Ended:Connect(function()
			onAmbientEnded(name)
		end)
	end
	tracks[name] = { Copy = copy, FullVolume = template.Volume, Level = 0, Written = 0, Eq = nil }
	return true
end

local FALLBACK_EFFECT = "pas de musique de fond"

-- Piste de fond : le morceau en cours de la playlist, ou le suivant présent (les absents sautés, une
-- ligne en Studio chacun) ; aucun : MUS_Hub ; sinon nil (silence).
local function backgroundTrack(): string?
	local list = Music.AmbientTracks
	local skipped: { string } = {}
	for offset = 0, #list - 1 do
		local index = (ambientIndex - 1 + offset) % #list + 1
		local name = list[index]
		if ensureTrack(name, nil, true) then
			ambientIndex = index
			for _, missing in skipped do
				sayOnce(`track:{missing}`, `{missing} absent de {FOLDER_PATH} (ou pas un Sound) : {SKIP_EFFECT}`)
			end
			return name
		end
		table.insert(skipped, name)
	end
	sayOnce("playlist", `aucun morceau de la playlist de fond dans {FOLDER_PATH} : repli sur {Music.FallbackTrack} partout (demande du 2026-11-11)`)
	if ensureTrack(Music.FallbackTrack, FALLBACK_EFFECT) then
		return Music.FallbackTrack
	end
	return nil
end

local function localPosition(): Vector3?
	local character = localPlayer.Character
	local root = if character then character:FindFirstChild(ROOT_PART) else nil
	return if root and root:IsA("BasePart") then (root :: BasePart).Position else nil
end

-- Événements (L-071) ----------------------------------------------------------------------------------

local CHASE: EventKind = "Chase"
local TRUCK: EventKind = "Truck"
local CHASE_EFFECT = "la musique de fond continue pendant les poursuites (L-071)"
local TRUCK_EFFECT = "la musique de fond continue près du camion (L-071)"
local HEIST: EventKind = "Heist"
local HEIST_EFFECT = "pas de musique de tension pendant le braquage (L-097)"
local EVENT: EventKind = "Event"
local EVENT_EFFECT = "la musique de fond continue pendant cet événement (L-1050)"
local STEAL_KIND: EventKind = "Steal"
local VICTIM_KIND: EventKind = "Victim"
local STEAL_EFFECT = "pas de musique pendant le vol (L-385)"
local VICTIM_EFFECT = "pas de musique chez le joueur volé (L-385)"

local function within(instance: Instance, position: Vector3, radius: number): boolean
	return instance:IsA("PVInstance") and ((instance :: PVInstance):GetPivot().Position - position).Magnitude <= radius
end

-- Un chrono de braquage est-il affiché chez le joueur (et pas encore fini) ? HeistNoTimer : ou un braquage sans
-- chrono est-il en cours chez lui (HeistController.InHeist) ?
local function heistRunning(): boolean
	local api = heist
	if api == nil then
		return false
	end
	local inHeist = api.InHeist
	if inHeist and inHeist() then
		return true
	end
	local now = Workspace:GetServerTimeNow()
	for _, endsAt in api.GetTimers() do
		if endsAt > now then
			return true
		end
	end
	return false
end

-- a477 : dans la map jouée (Workspace, aucun ancêtre en « _ » : dossiers de travail), comme Contract/Find.inMap.
local function inMap(instance: Instance): boolean
	if not instance:IsDescendantOf(Workspace) then
		return false
	end
	local node: Instance? = instance
	while node ~= nil and node ~= Workspace do
		if string.sub(node.Name, 1, 1) == "_" then
			return false
		end
		node = node.Parent
	end
	return true
end

-- a477 (L-385 point 1) : la boutique de joueur d'index `index`, dans la map jouée.
local function plotByIndex(index: number): Instance?
	for _, plot in CollectionService:GetTagged(PLOT_TAG) do
		if plot:GetAttribute(PLOT_INDEX_ATTRIBUTE) == index and inMap(plot) then
			return plot
		end
	end
	return nil
end

-- a477 (L-385 point 1) : braquage d'une boutique de joueur en cours chez le joueur local (après son 1er coup sur la porte).
local function plotHeistRunning(position: Vector3?): boolean
	local index = plotHitIndex
	if index == nil then
		return false
	end
	if os.clock() - plotHitAt <= STEAL.PlotHeistHold then
		return true
	end
	local plot = plotByIndex(index)
	if plot and plot:GetAttribute(STEAL_OPEN_ATTRIBUTE) == true and position and within(plot, position, STEAL.PlotHeistRadius) then
		return true
	end
	plotHitIndex = nil -- fini : il faudra un nouveau coup
	return false
end

-- a477 (L-385 points 2 et 3) : le joueur local porte-t-il un objet volé ?
local function carrying(): boolean
	return localPlayer:GetAttribute(CARRYING_ATTRIBUTE) ~= nil
end

-- Le Sound Heist_Breath de Clément (Assets/Sounds, sous-dossiers compris, comme MarkerSounds), ou nil.
local function findBreath(): Sound?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local sounds = if assets then assets:FindFirstChild("Sounds") else nil
	local found = if sounds then sounds:FindFirstChild(Music.HeistBreath, true) else nil
	return if found and found:IsA("Sound") then found :: Sound else nil
end

-- Respiration avec la tension : copie en boucle (SoundService ; nom sans MUS_, donc rangée dans le
-- groupe SFX par SettingsController), volume = son Volume × la part de MUS_Heist. Absente : rien.
local function updateBreath(heistLevel: number)
	if heistLevel <= 0 then
		local copy = breath
		if copy and copy.Playing then
			copy.Playing = false
		end
		return
	end
	local copy = breath
	if copy == nil then
		local template = findBreath()
		if template == nil then
			sayOnce("breath", `{Music.HeistBreath} absent de ReplicatedStorage.Assets.Sounds : pas de respiration pendant le braquage (L-097)`)
			return
		end
		local made = template:Clone()
		made.Looped = true
		made.Volume = 0
		made.Parent = SoundService
		breathFull = template.Volume
		breath = made
		copy = made
	end
	local sound = copy :: Sound
	sound.Volume = breathFull * heistLevel
	if not sound.Playing then
		sound.TimePosition = 0
		sound.Playing = true
	end
end


-- Le joueur, en `position`, est-il près du camion de l'événement ou d'un de ses colis au sol ? Une fois
-- dedans, le cercle grandit de TruckExitMargin.
local function truckNear(position: Vector3): boolean
	local radius = Music.TruckRadius + (if nearTruck then Music.TruckExitMargin else 0)
	for _, truck in CollectionService:GetTagged(TRUCK_TAG) do
		if truck:IsDescendantOf(Workspace) and within(truck, position, radius) then
			return true
		end
	end
	local drops = Workspace:FindFirstChild(DROPS_FOLDER)
	if drops then
		for _, drop in drops:GetChildren() do
			if drop:GetAttribute(TRUCK_BOX_ATTRIBUTE) == true and within(drop, position, radius) then
				return true
			end
		end
	end
	return false
end

-- L-739 (Features.HeistUiSafeHide, décidé par ChaseController) : objet ramené du couloir dans la zone safe, pas encore
-- posé : MUS_Steal se tait. ChaseController absent, ancien ou en erreur : non.
local function stealCalm(): boolean
	local api = chase
	local calmApi = if api then api.StealCalm else nil
	if calmApi == nil then
		return false
	end
	local ok, result = pcall(calmApi)
	return ok and result == true
end

-- Cantin 11/12 (Features.ChaseMusicOnSpotted, lu à chaque revue) : la règle de Shared/ChaseMusicRule ; module ou interrupteur absent : éteinte.
local function spottedRule(): boolean
	local module = Shared:FindFirstChild("LiveFeatures")
	if module == nil or not module:IsA("ModuleScript") then
		return false
	end
	local ok, value = pcall(function(): any
		return (require(module) :: any).On("ChaseMusicOnSpotted")
	end)
	return ok and value == true
end

-- Audit copie conforme 15/12 (Features.ProtoFidelityChase) : module, interrupteur ou réglages absents : éteint.
local function protoChaseOn(): boolean
	if PROTO_CHASE == nil then
		return false
	end
	local module = Shared:FindFirstChild("LiveFeatures")
	if module == nil or not module:IsA("ModuleScript") then
		return false
	end
	local ok, value = pcall(function(): any
		return (require(module) :: any).On("ProtoFidelityChase")
	end)
	return ok and value == true
end

-- L-953 (Features.OpeningHeistMusic) : module ou interrupteur absent : éteint.
local function openingHeistOn(): boolean
	local module = Shared:FindFirstChild("LiveFeatures")
	if module == nil or not module:IsA("ModuleScript") then
		return false
	end
	local ok, value = pcall(function(): any
		return (require(module) :: any).On("OpeningHeistMusic")
	end)
	return ok and value == true
end

-- L-953 : le joueur local ouvre un colis (scène en cours, ou finie et pas encore rendue au jeu par le serveur).
local function opening(): boolean
	if next(openingKeys) ~= nil then
		return true
	end
	openingTail = openingTail and localPlayer:GetAttribute(PROTECTED_ATTRIBUTE) == true
	return openingTail
end

-- L-1050 point 15 : Id de l'événement qui a droit à sa musique : le thème joué (EventThemeController : admin abuse, boost ou événement
-- live qui porte un thème), sinon l'événement live ; interrupteur, modules ou événement absents : nil.
local function eventId(): string?
	local ok, id = pcall(function(): any
		if not (require(Shared:FindFirstChild("LiveFeatures") :: any) :: any).On("EventDisplay") then
			return nil
		end
		local theme = (require(script.Parent:FindFirstChild("EventThemeController") :: any) :: any).Playing()
		if theme ~= nil then
			return theme
		end
		local live = require((Shared:FindFirstChild("Config") :: any):FindFirstChild("LiveEvents")) :: any
		local endsAt = Workspace:GetAttribute(live.EndsAtAttribute)
		return if type(endsAt) == "number" and endsAt > Workspace:GetServerTimeNow() then Workspace:GetAttribute(live.IdAttribute) else nil
	end)
	return if ok and type(id) == "string" then id else nil
end

-- Musique d'événement à jouer, dans l'ordre de priorité, et son événement ; nil : le fond.
local function eventTrack(position: Vector3?): (string?, EventKind?)
	if STEAL_ON then
		-- a477 (L-385) : MUS_Steal, puis MUS_Victim, avant tout le reste.
		local chaseApi = chase
		local chased = chaseApi ~= nil and chaseApi.IsChased()
		if ChaseMusicRule.StealAllowed(spottedRule(), carrying(), chased) and not stealBlocked and not stealCalm() and ensureTrack(STEAL.StealTrack, STEAL_EFFECT) then
			return STEAL.StealTrack, STEAL_KIND
		end
		local robbed = theft
		if robbed and robbed.IsRobbed() and ensureTrack(STEAL.VictimTrack, VICTIM_EFFECT) then
			return STEAL.VictimTrack, VICTIM_KIND
		end
	end
	local api = chase
	local chaseTrack = tracks[Music.ChaseTrack]
	local audible = chaseTrack ~= nil and chaseTrack.Level > 0
	if api and api.IsChased() and (chasedFor >= CHASE_DELAY or audible) and ensureTrack(Music.ChaseTrack, CHASE_EFFECT) then
		return Music.ChaseTrack, CHASE
	end
	local robbing = heistRunning() or (STEAL_ON and plotHeistRunning(position))
	if (robbing or opening()) and ensureTrack(Music.HeistTrack, HEIST_EFFECT) then
		openingOnly = not robbing -- L-953
		return Music.HeistTrack, HEIST
	end
	if position then
		nearTruck = truckNear(position)
	end
	if nearTruck and ensureTrack(Music.TruckTrack, TRUCK_EFFECT) then
		return Music.TruckTrack, TRUCK
	end
	local running = eventId()
	if running and ensureTrack(Music.EventPrefix .. running, EVENT_EFFECT) then
		return Music.EventPrefix .. running, EVENT
	end
	return nil, nil
end

-- Boucle ----------------------------------------------------------------------------------------------

local function check()
	-- L-739 : à l'entrée au calme, MUS_Steal (si elle s'entend) sort comme à l'arrivée : SafeOutTime s, puis le fond
	-- attend SafeReturnDelay s.
	local calmNow = STEAL_ON and stealCalm()
	if calmNow and not calmWas then
		local track = if STEAL_TRACK then tracks[STEAL_TRACK] else nil
		if track and track.Level > 0 then
			stealOutFast = true
			holdUntil = os.clock() + STEAL.SafeReturnDelay
		end
	end
	calmWas = calmNow
	protoHeist = protoChaseOn()
	local name, kind = eventTrack(localPosition())
	if kind == nil then
		-- a477 (L-385 point 5) : arrivée en zone safe, le fond attend SafeReturnDelay s.
		name = if os.clock() < holdUntil then nil else backgroundTrack()
	elseif kind == EVENT and os.clock() < holdUntil then -- L-1050 : la musique de l'événement aussi
		name, kind = nil, nil
	end
	if kind == STEAL_KIND then
		stealOutFast = false -- reprise d'un objet : MUS_Steal remonte normalement
	end
	-- a477 (L-385 point 2) : à la prise, ce qui jouait est coupé net (en pause : le fond reprendra où il en était).
	if kind == STEAL_KIND and name ~= target and STEAL.CutOthersOnSteal then
		for other, track in tracks do
			if other ~= name and track.Level > 0 then
				track.Level = 0
				track.Written = 0
				track.Copy.Volume = 0
				track.Copy.Playing = false
			end
		end
	end
	-- Musique d'événement qui revient du silence : elle repart du début (MUS_Chase : de CHASE_START_AT).
	if name and name ~= target and kind ~= nil and Music.RestartEventTracks then
		local track = tracks[name]
		if track and track.Level <= 0 then
			track.Copy.TimePosition = if kind == CHASE then CHASE_START_AT else 0
		end
	end
	event = kind
	target = name
end

-- Vitesse d'un fondu de `time` s (0 : tout de suite).
local function rateOf(dt: number, time: number): number
	return if time > 0 then dt / time else math.huge
end

-- Passe son (Cantin 08/12) -----------------------------------------------------------------------------

-- L'interrupteur, lu à chaque appel par Controllers/UI/SoundPass (absent : éteint).
local function soundPassOn(): boolean
	if SOUND_PASS == nil then
		return false
	end
	if not soundPassLooked then
		soundPassLooked = true
		local ui = script.Parent:FindFirstChild("UI")
		local module = if ui then ui:FindFirstChild("SoundPass") else nil
		if module and module:IsA("ModuleScript") then
			local ok, result = pcall(require, module :: any)
			soundPassApi = if ok and type(result) == "table" then result else nil
		end
	end
	local api = soundPassApi
	if api == nil then
		return false
	end
	local ok, on = pcall(api.On)
	return ok and on == true
end

-- Gain commun des musiques : baisse de l'ouverture × coupure. 1 au repos (et toujours, passe son éteinte).
local function soundGain(): number
	if SOUND_PASS == nil then
		return 1
	end
	return (1 - duck * (1 - SOUND_PASS.UnboxVolume)) * silenceGain
end

-- Avance la baisse et la coupure de `dt` s.
local function stepSoundPass(dt: number)
	if SOUND_PASS == nil then
		return
	end
	local goal = if next(duckKeys) ~= nil then 1 else 0
	if duck < goal then
		duck = math.min(duck + rateOf(dt, SOUND_PASS.UnboxDownTime), goal)
	elseif duck > goal then
		duck = math.max(duck - rateOf(dt, SOUND_PASS.UnboxUpTime), goal)
	end
	if silenceLeft > 0 then
		silenceLeft = math.max(silenceLeft - dt, 0)
	elseif silenceGain < 1 then
		silenceGain = math.min(silenceGain + rateOf(dt, SOUND_PASS.SilenceUpTime), 1)
	end
end

-- Étouffement d'une copie, à proportion de la baisse : égaliseur fait à la première baisse, coupé au repos.
local function muffle(track: Track)
	local eq = track.Eq
	if eq == nil then
		if duck <= 0 then
			return
		end
		local made = Instance.new("EqualizerSoundEffect")
		made.Name = "SoundPassMuffle"
		made.LowGain = 0
		made.Parent = track.Copy
		track.Eq = made
		eq = made
	end
	local effect = eq :: EqualizerSoundEffect
	local on = duck > 0
	if effect.Enabled ~= on then
		effect.Enabled = on
	end
	effect.MidGain = duck * SOUND_PASS.MuffleMidGain
	effect.HighGain = duck * SOUND_PASS.MuffleHighGain
end

local function fade(dt: number)
	stepSoundPass(dt)
	local gain = soundGain()
	local fast = next(openingKeys) ~= nil and target == Music.HeistTrack -- L-953 : l'ouverture prend la musique en OPENING_FADE s
	local rate = rateOf(dt, if fast then OPENING_FADE else Music.FadeTime)
	for name, track in tracks do
		local goal = if name == target then 1 else 0
		local level = track.Level
		if level < goal then
			-- a477 (L-385) : les pistes de tension montent en TensionFadeIn s.
			-- Audit copie conforme 15/12 (ProtoFidelityChase) : MUS_Heist monte en ProtoChase.HeistFadeIn s.
			local up = if fast then rate
				elseif FAST_IN[name] then rateOf(dt, STEAL.TensionFadeIn)
				elseif protoHeist and name == Music.HeistTrack then rateOf(dt, PROTO_CHASE.HeistFadeIn)
				else rate
			level = math.min(level + up, goal)
		elseif level > goal then
			-- a477 (L-385 point 5) : MUS_Steal à l'arrivée en zone safe descend en SafeOutTime s.
			-- Audit copie conforme 15/12 (ProtoFidelityChase) : MUS_Heist descend en ProtoChase.HeistFadeOut s.
			local down = if stealOutFast and name == STEAL_TRACK
				then rateOf(dt, STEAL.SafeOutTime)
				elseif protoHeist and name == Music.HeistTrack then rateOf(dt, PROTO_CHASE.HeistFadeOut)
				else rate
			level = math.max(level - down, goal)
			if level <= 0 and name == STEAL_TRACK then
				stealOutFast = false
			end
		end
		track.Level = level
		local copy = track.Copy
		local volume = track.FullVolume * level * volumeScale * gain -- Cantin 08/12 : gain de la passe son (1 au repos)
		if SOUND_PASS ~= nil then
			muffle(track)
		end
		if volume ~= track.Written then
			copy.Volume = volume
			track.Written = volume
		end
		local playing = level > 0 or goal > 0
		if copy.Playing ~= playing then
			copy.Playing = playing -- false : en pause, la piste reprendra où elle en était
		end
	end
	local heistTrack = tracks[Music.HeistTrack]
	local heistLevel = if heistTrack then heistTrack.Level else 0
	-- L-953 : la respiration sort et revient avec les fondus de MUS_Heist quand le braquage passe à la seule ouverture et
	-- retour ; hors ouverture, breathPart vaut 1 (la part de MUS_Heist, comme avant).
	local part = if openingOnly then 0 else 1
	if heistLevel <= 0 or lastHeistLevel <= 0 then
		breathPart = part -- MUS_Heist part du silence : rien à fondre
	elseif breathPart > part then
		breathPart = math.max(breathPart - rateOf(dt, if protoHeist then PROTO_CHASE.HeistFadeOut else Music.FadeTime), part)
	elseif breathPart < part then
		breathPart = math.min(breathPart + rateOf(dt, if protoHeist then PROTO_CHASE.HeistFadeIn else Music.FadeTime), part)
	end
	lastHeistLevel = heistLevel
	updateBreath(heistLevel * breathPart)
end

local function step(dt: number)
	local api = chase
	chasedFor = if api and api.IsChased() then chasedFor + dt else 0
	sinceCheck += dt
	if sinceCheck >= Music.CheckInterval then
		sinceCheck = 0
		check()
	end
	fade(dt)
end

local function readVolumeScale()
	local value = localPlayer:GetAttribute(Music.VolumeAttribute)
	volumeScale = if type(value) == "number" and value == value then math.clamp(value, 0, 1) else 1
end

-- API -------------------------------------------------------------------------------------------------

function MusicController.GetState(): State
	local levels: { [string]: number } = {}
	for name, track in tracks do
		levels[name] = track.Level
	end
	return { Track = target, Levels = levels, Event = event, Duck = duck, Gain = soundGain() }
end

-- Vague 59 (a192, L-184 point 1) : à la capture, la musique de poursuite est coupée d'un coup (sans fondu de
-- sortie) ; le fond remonte ensuite comme d'habitude. Pas encore jouée : rien.
-- a477 (L-385 point 6) : MUS_Steal aussi, qui ne repart pas avant la fin du portage (l'objet part au même moment).
function MusicController.CutChase()
	local names = { Music.ChaseTrack }
	if STEAL_TRACK then
		table.insert(names, STEAL_TRACK)
		stealBlocked = carrying()
	end
	for _, name in names do
		local track = tracks[name]
		if track then
			track.Level = 0
			track.Written = 0
			track.Copy.Volume = 0
			track.Copy.Playing = false
		end
	end
	sinceCheck = math.huge -- musique revue dès la prochaine image
end

-- Cantin 08/12 (passe son) : voir l'en-tête (API).
function MusicController.Duck(key: string, on: boolean)
	if not on then
		duckKeys[key] = nil
	elseif soundPassOn() and SOUND_PASS.MusicDuck ~= false then -- Cantin 08/12 après test : MusicDuck = false
		duckKeys[key] = true
	end
end

-- L-953 : voir l'en-tête (API).
function MusicController.OpeningHeist(key: string, on: boolean)
	if on then
		if not openingHeistOn() then
			return
		end
		openingKeys[key] = true
	elseif openingKeys[key] then
		openingKeys[key] = nil
		openingTail = true
	else
		return
	end
	sinceCheck = math.huge -- musique revue dès la prochaine image
end

function MusicController.Silence(hold: number)
	if not soundPassOn() or SOUND_PASS.MusicSilence == false then -- Cantin 08/12 après test : MusicSilence = false
		return
	end
	silenceLeft = math.max(hold, 0)
	silenceGain = 0
	for _, track in tracks do -- coupée net : tout de suite, pas à la prochaine image
		if track.Written ~= 0 then
			track.Copy.Volume = 0
			track.Written = 0
		end
	end
end

-- a477 (L-385 point 5) : arrivée avec l'objet, si la fin du portage et ItemSecured sont proches : MUS_Steal (si elle
-- s'entend) descend en SafeOutTime s, le fond attend SafeReturnDelay s après la fin du portage.
local function arrival()
	if carrying() or math.abs(carryEndedAt - securedAt) > SECURED_WINDOW then
		return
	end
	local track = if STEAL_TRACK then tracks[STEAL_TRACK] else nil
	if track and track.Level > 0 then
		stealOutFast = true
		holdUntil = carryEndedAt + STEAL.SafeReturnDelay
		sinceCheck = math.huge
	end
end

-- a477 (L-385) : le portage commence ou finit (attribut Carrying).
local function onCarryingChanged()
	sinceCheck = math.huge -- prise : MUS_Steal tout de suite
	if carrying() then
		return
	end
	stealBlocked = false
	carryEndedAt = os.clock()
	arrival()
end

local function onItemSecured()
	securedAt = os.clock()
	arrival()
end

-- a477 (L-385 point 1) : un coup validé du joueur local sur la porte d'une boutique de joueur (Id « Plot_<PlotIndex> »).
local function onWindowHit(windowId: string, _point: Vector3, hitter: Player?)
	if hitter ~= localPlayer or type(windowId) ~= "string" then
		return
	end
	local digits: string? = string.match(windowId, PLOT_WINDOW_PATTERN)
	local index = if digits then tonumber(digits) else nil
	if index then
		plotHitIndex = index
		plotHitAt = os.clock()
		sinceCheck = math.huge
	end
end

-- TheftAlertController, s'il est là (a477, MUS_Victim) ; sans lui, pas de musique chez le joueur volé.
local function loadTheft(): TheftApi?
	local module = script.Parent:FindFirstChild("TheftAlertController")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module)
	if ok and type(result) == "table" and type((result :: any).IsRobbed) == "function" then
		return result :: any
	end
	sayOnce("theft", `TheftAlertController : require impossible ({result}) : pas de musique chez le joueur volé`, true)
	return nil
end

-- ChaseController, s'il est là (poursuite : L-071, point 6) ; sans lui, pas de musique de poursuite.
local function loadChase(): ChaseApi?
	local module = script.Parent:FindFirstChild("ChaseController")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module)
	if ok and type(result) == "table" and type((result :: any).IsChased) == "function" then
		return result :: any
	end
	sayOnce("chase", `ChaseController : require impossible ({result}) : pas de musique de poursuite`, true)
	return nil
end

-- HeistController, s'il est là (chrono du braquage) ; sans lui, pas de musique de tension.
local function loadHeist(): HeistApi?
	local module = script.Parent:FindFirstChild("HeistController")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module)
	if ok and type(result) == "table" and type((result :: any).GetTimers) == "function" then
		return result :: any
	end
	sayOnce("heist", `HeistController : require impossible ({result}) : pas de musique de tension`, true)
	return nil
end

function MusicController.Start()
	chase = loadChase()
	heist = loadHeist()
	readVolumeScale()
	localPlayer:GetAttributeChangedSignal(Music.VolumeAttribute):Connect(readVolumeScale)
	if STEAL_ON then
		theft = loadTheft()
		localPlayer:GetAttributeChangedSignal(CARRYING_ATTRIBUTE):Connect(onCarryingChanged)
		local netFolder = Shared:FindFirstChild("Net")
		local module = if netFolder then netFolder:FindFirstChild("Net") else nil
		local net: any = nil
		if module and module:IsA("ModuleScript") then
			local ok, result = pcall(require, module)
			net = if ok then result else nil
		end
		local hitWired = net ~= nil and pcall(function()
			net.Client.WindowHit:Connect(onWindowHit)
		end)
		if not hitWired then
			sayOnce("windowhit", "remote WindowHit absent : pas de MUS_Heist chez un joueur (L-385)")
		end
		local securedWired = net ~= nil and pcall(function()
			net.Client.ItemSecured:Connect(onItemSecured)
		end)
		if not securedWired then
			sayOnce("secured", "remote ItemSecured absent : MUS_Steal sort au fondu normal à l'arrivée (L-385)")
		end
	end
	local function onError(err: any) -- a283 (audit a271 point 12) : définie une fois, pas une fermeture par image
		sayOnce(`error:{err}`, tostring(err), true)
	end
	RunService.Heartbeat:Connect(function(dt: number)
		xpcall(step, onError, dt)
	end)
end

return MusicController
