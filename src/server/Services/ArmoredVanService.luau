--!strict
-- ArmoredVanService (GC6, a409, MAJ 6, DEV-133) : la casse du siècle. Valeurs : Config/ArmoredVan ; interrupteur
-- Features.ArmoredVan. Repris de TruckEventService (cible d'événement de WindowService, PV partagés, annonces), sans
-- le toucher : un seul fourgon à la fois, indépendant du camion.
--
--   1. Horaire : départ toutes les Period s, à heure fixe (os.time() multiple de Period, + Offset : l'heure pile et la
--      demie en V0), annoncé WarnBefore s avant (Shared/Announce). Il ne part que de jour (phase Day de
--      NightCycleService) avec au moins TravelTime s avant l'alerte ; sinon il attend le jour suivant (DawnDelay s après
--      l'aube) ; un départ en attente est remplacé par celui de l'heure suivante.
--      a425 (L-318 Q1) : jamais en même temps que le camion (TruckEventService, modèle taggé EventTruck) : un départ dû
--      pendant un camion, ou moins de TruckGap s après lui, attend (annonce DelayedTruck) et part dès que la voie est
--      libre ; dans l'autre sens, TruckEventService demande HoldsTruck() avant chaque camion (pas pendant un fourgon,
--      en jeu ou en attente, ni TruckGap s après lui, ni dans les TruckLead s avant un départ à l'horaire).
--      a425 (L-318 Q2) : attributs du Workspace StateAttribute ("Soon" de l'annonce au départ, "Road" pendant le
--      trajet, absent sinon) et EndsAtAttribute (heure serveur du départ, puis de la fuite) : EventBannerController
--      montre le fourgon et son minuteur dans UI_EventBanner quand aucun événement live n'y est.
--   2. Trajet : de l'arche ZoneGate de la plus petite zone à celle de la plus grande, en TravelTime s à vitesse
--      constante, posé au sol (rayon), l'avant (−Z) dans le sens du trajet. Collisions, contacts et requêtes coupés :
--      il ne pousse ni ne bloque personne. Moins de deux arches dans la map : pas de fourgon (une ligne).
--      a595 (audit fps L-561, L-563 ; Features.VanClientMotion / VanClientMotionDev) : le serveur ne le déplace plus à
--      chaque image ; il pose le chemin et l'heure (Shared/ClientMotion) et chaque client l'anime chez lui
--      (ClientMotionController). Coups (boîte donnée à WindowService), paliers, casse et fuite suivent la place calculée
--      par le temps ; à la casse il est posé une fois à cette place (PathStop). Coupé : déplacé à chaque image, comme avant.
--   3. Modèle : copie de ENV_Event_ArmoredVan de Clément (Assets), vidée de ses scripts, toutes pièces ancrées ; absent :
--      un fourgon en blocs construit ici (VanSize). Nom ArmoredVan, tag ArmoredVan (posés par le code). Barre de vie :
--      copie de BB_ArmoredVanHP (Assets/UI) ou repli construit ici (Title, Bar/Fill, HPText), au point HealthBarPoint
--      ou au-dessus du fourgon, remplie par le serveur (répliquée).
--   4. PV partagés : WindowService.AddTarget(model, PV) ; PV = HPPerDamage × somme des dégâts par coup des joueurs du
--      serveur au départ (ToolService.GetHitDamage), au moins MinHP. Frappé comme le camion (HitController, HitWindow).
--      Dégâts de chacun comptés par WindowService.OnHit.
--   5. Casse (OnBroken) : classement par dégâts (Ranking) ; chaque casseur avec au moins MinShare des PV reçoit un colis
--      de zone (Rewards : top 3 le meilleur, puis selon sa part), UnboxService.GiveZoneBoxItem depuis sa meilleure zone,
--      objet mis dans l'inventaire tout de suite ; Notify à chacun, annonce du top 3 à tous ; retrait RemoveDelay s
--      plus tard. a425 (L-324) : le fourgon s'arrête, sa barre et son contour s'éteignent, attribut ExplodedAt (heure
--      serveur) : ArmoredVanController reprend l'explosion du camion (pièces depuis BlastPoint, Cargo visible, jet de
--      billets à CashPoint). a425 (L-325 réponse 2) : inventaire plein, le colis tombe derrière le fourgon (rayon
--      d'événement StoreHeistService.AddEventShelf, StoreId « Truck_ArmoredVan_<n>_<UserId> », DropLifetime s), à
--      ouvrir par n'importe qui ; rareté tirée ici par la même règle (Shared/ZoneBoxOdds). Sans rayon : perdu (Lost).
--      a509 (L-457, Features.ArmoredVanBurst / ArmoredVanBurstDev et BurstBoxes) : le colis de chaque casseur récompensé jaillit du fourgon (depuis BlastPoint, sinon
--      le centre du modèle) et retombe derrière lui sur ce même rayon d'événement, à ouvrir sur place comme les colis
--      du camion, au lieu d'aller dans l'inventaire ; sans rayon d'événement, l'objet va dans l'inventaire.
--   6. Échappé (fin du trajet ou alerte de la nuit) : annonce, retrait, rien n'est donné.
--   7. a516 (Cantin, 27/11 ; Features.ArmoredVanV2 / ArmoredVanV2Dev, Config/ArmoredVan.V2 ; l'emporte sur le point 5 et
--      sur ArmoredVanBurst) : plus de PV selon les joueurs présents ni de classement. Trajet en 6 paliers de 25 s (zone 6
--      au départ, zone 1 à la fin) ; chaque coup ajoute dégâts / seuil fixe du palier en cours (V2Threshold) à une
--      progression gardée d'un palier à l'autre (bornée à V2.CarryMax, a533) ; le fourgon casse au coup qui la fait
--      atteindre 100 %, jamais au changement de palier (a533, Cantin 28/11). Jauge au-dessus
--      (BB_VanGauge de Clément ou repli). À la casse : 12 colis de la zone du palier (règles NextZone, Zone, BestZone de
--      Config/Rewards.ZoneBox) au sol sur un rayon d'événement, placés comme ceux du camion (TruckEventService.LandingPoint),
--      ouverts sur place par n'importe qui, chance au moins ×3 (MinLuck), objet de la zone du palier (a530 : les 3 NextZone, étiquetés « ZONE N+1 », dans la zone N+1) ; annonce « Zone N » (celle du palier, 9 colis sur 12).
--
-- Crochet de test, STUDIO SEULEMENT (barre de commande serveur) :
--   workspace:SetAttribute("ArmoredVanNow", true)       -- un fourgon tout de suite (même de nuit)
--   workspace:SetAttribute("ArmoredVanNow", "Break")    -- le fourgon présent est cassé tout de suite (récompenses)
--   workspace:SetAttribute("ArmoredVanNow", "Escape")   -- le fourgon présent s'échappe tout de suite
--
-- API (serveur) :
--   ArmoredVanService.NextDeparture(unix) -> number   heure (os.time) du prochain départ à l'horaire, après unix
--   ArmoredVanService.Ranking(damage, maxHP) -> { Place }   classement pur des casseurs (bancs)
--   ArmoredVanService.MaxHP(damages) -> number        PV du fourgon pour ces dégâts par coup (bancs)
--   ArmoredVanService.IsActive() -> boolean
--   ArmoredVanService.HoldsTruck() -> boolean         a425 : vrai si un camion ne doit pas apparaître maintenant
--   ArmoredVanService.BlocksTruck(untilDeparture, active, waiting, sinceVan) -> boolean   règle pure (bancs)
--   ArmoredVanService.TruckAllowsVan(truckInPlay, sinceTruck) -> boolean                  règle pure (bancs)
--   ArmoredVanService.LeavesOnTime(phase, untilPhaseEnd, sinceDawn, untilDeparture) -> boolean   13/12 : règle pure (bancs)
--   ArmoredVanService.DropOffsets(count) -> { number }   écarts latéraux des colis tombés (bancs)
--   ArmoredVanService.V2Threshold(zone) -> number        a516 : seuil fixe de la zone (bancs)
--   ArmoredVanService.V2Step(elapsed) -> (palier, zone)  a516 : palier en cours `elapsed` s après le départ (bancs)
--   ArmoredVanService.V2BreakAt(perSecond) -> (palier?, s?)   a516 : casse d'un serveur à ce débit de dégâts (bancs)
--   ArmoredVanService.V2Carry(progress) -> number        a533 : progression gardée au changement de palier (bancs)
--   ArmoredVanService.ProgressText(progress) -> string   14/12 : texte du pourcentage de la jauge V2 (VanGaugeDecimals)
--   ArmoredVanService.StepAttributes(step) -> (zone?, seuil?)   14/12 : attributs du palier (nil : VanTooWeak coupé)
--   ArmoredVanService.RoutePoints(points, model) -> { Vector3 }  14/12 : trajet du fourgon (VanRouteEnd ; coupé : points)
--
--   8. Cantin 14/12 (Play DEV, map courte) : Features.VanRouteEnd / VanRouteEndDev : le trajet va jusqu'au mur de fin du
--      couloir (NextZoneWall) au lieu de s'arrêter à l'arche de la zone 6 (son début), et part l'arrière du fourgon sur
--      l'arche de la zone 1 (Shared/VanRoute) ; même TravelTime. Features.VanGaugeDecimals / …Dev : « 42.37 % » sur la
--      jauge V2. Features.VanTooWeak / …Dev : attributs StepZone et StepThreshold du fourgon (zone et seuil du palier en
--      cours, posés au départ et à chaque palier), lus par ArmoredVanController pour le message « TOO WEAK » du frappeur.
--      Coupés : comme avant (aucun attribut de plus).
--   9. L-1029 (Clément, 26/12 ; Features.VanCutscene / …Dev, lu à chaque départ) : la caméra des joueurs va le voir partir
--      (TruckSceneController). Attribut VanPosition du Workspace (sa place de départ) une seconde avant, le temps de charger la rue ;
--      il part donc une seconde plus tard ; VanSpawnedAt (heure serveur) quand il part ; retirés quand il s'en va ou casse. Les
--      joueurs libres sont protégés comme pour le camion (Truck/SceneSafe). Pas de scène si une autre est en cours. Coupé : comme avant.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local ArmoredVan = require(Shared.Config.ArmoredVan)
local Features = require(Shared.Config.Features)
local Items = require(Shared.Config.Items)
local Mutations = require(Shared.Config.Mutations)
local Rarities = require(Shared.Config.Rarities)
local Zones = require(Shared.Config.Zones)
local Cosmetics = require(Shared.Config.Cosmetics)
local Tools = require(Shared.Config.Tools)
local Announce = require(Shared.Announce)
local Format = require(Shared.Format)
local Net = require(Shared.Net.Net)
local ZoneBoxOdds = require(Shared.ZoneBoxOdds)

local DataService = require(script.Parent.DataService)
local NightCycleService = require(script.Parent.NightCycleService)
local ToolService = require(script.Parent.ToolService)
local UnboxService = require(script.Parent.UnboxService)
local WindowService = require(script.Parent.WindowService)

export type Place = {
	UserId: number,
	Damage: number,
	Share: number, -- part des PV max, de 0 à 1
	Rank: number,
	Tier: ArmoredVan.RewardTier?, -- nil : trop peu de dégâts
}

type Van = {
	Model: Model,
	WindowId: string,
	MaxHP: number,
	From: number, -- os.clock() du départ
	Path: { Vector3 },
	Length: number,
	Damage: { [number]: number }, -- [UserId] = dégâts
	Names: { [number]: string },
	Done: boolean,
	Heartbeat: RBXScriptConnection?,
	-- a516 (V2) : total des dégâts reçus depuis le départ (journal), palier en cours (1 à #V2.StepZones), jauge à
	-- rafraîchir ; a533 : progression (part du seuil, 0 à 1), seule à décider de la casse et à remplir la jauge.
	V2: boolean,
	Total: number,
	Progress: number,
	Step: number,
	Refresh: (() -> ())?,
	-- a595 (VanClientMotion) : boîte englobante par rapport au pivot (fixe : tout est ancré), pivot d'arrêt à la casse.
	BoxOffset: CFrame?,
	BoxSize: Vector3?,
	Stopped: CFrame?,
}

local TAG = "ArmoredVan" -- posé par le code, hors du contrat 2.1
local VAN_NAME = "ArmoredVan"
local ZONE_GATE_TAG = "ZoneGate"
local OLD_END_ATTRIBUTE = "OldMapEnd" -- ZoneMapService : place du mur de fin de la zone 6, une fois retiré
local ZONE_ATTRIBUTE = "Zone"
local HEALTH_BAR_POINT = "HealthBarPoint"
local ASSETS_NAME = "Assets"
local INBOX_NAME = "_INBOX_CLEMENT"
local SANDBOX_NAME = "_SANDBOX_IRONIX"
local TEST_ATTRIBUTE = "ArmoredVanNow" -- Studio seulement
local HP_ATTRIBUTE = "HP" -- posé par WindowService sur la cible
local ENDS_AT_ATTRIBUTE = "EndsAt" -- heure serveur de la fin du trajet (lisible par une UI)
local TICK = 0.5 -- V0 : horaire revu 2 fois par seconde
-- a425 : camion de l'événement (posé par TruckEventService), casse vue par les clients, colis tombés.
local TRUCK_TAG = "EventTruck"
local EXPLODED_AT_ATTRIBUTE = "ExplodedAt" -- heure serveur de la casse, lue par ArmoredVanController
local OUTLINE_NAME = "OutlineHighlight"
local BAR_NAME = "VanHP"
local BLAST_POINT = "BlastPoint"
local DROP_PREFIX = "Truck_ArmoredVan_" -- préfixe Truck_ : ni vigile ni témoin (GuardService), comme la Fortune Tower
local GROUND_RAY_UP = 30 -- V0 : sol cherché de 30 studs au-dessus…
local GROUND_RAY_DOWN = 60 -- … à 60 en dessous du point
local IS_STUDIO = RunService:IsStudio()
local ENABLED: boolean = (Features :: any).ArmoredVan == true
-- a509 (L-457) : colis qui jaillissent, Features.ArmoredVanBurst (partout) ou ArmoredVanBurstDev (jeu DEV, Config/ProductIds
-- chargé s'il est là ; sans lui, jeu PROD), et le réglage Config/ArmoredVan.BurstBoxes. Coupé : inventaire, comme avant.
local IS_DEV: boolean = (function(): boolean
	local ok, ids = pcall(function(): any
		return require(Shared.Config.ProductIds)
	end)
	return ok and type(ids) == "table" and ids.IsDev == true
end)()
local BURST: boolean = ArmoredVan.BurstBoxes == true
	and ((Features :: any).ArmoredVanBurst == true or ((Features :: any).ArmoredVanBurstDev == true and IS_DEV))
-- a516 (décision de Cantin, 27/11) : fourgon V2, Features.ArmoredVanV2 (partout) ou ArmoredVanV2Dev (jeu DEV et TEST) ;
-- l'emporte sur BURST. Coupé : tout le reste de ce fichier, comme avant.
local V2CFG = ArmoredVan.V2
local V2: boolean = (Features :: any).ArmoredVanV2 == true or ((Features :: any).ArmoredVanV2Dev == true and IS_DEV)
-- a516 : Config/Rewards (règles des colis de zone) et Config/TruckEvent (durée au sol des colis du camion), protégés
-- (absents d'un faux arbre de banc : V2 sans colis, durée DropLifetime).
local function optional(get: () -> any): any
	local ok, result = pcall(get)
	return if ok and type(result) == "table" then result else nil
end
local RewardsConfig: any = optional(function(): any
	return require(Shared.Config.Rewards) :: any
end)
local TruckConfig: any = optional(function(): any
	return require(Shared.Config.TruckEvent) :: any
end)
-- a595 (audit fps L-561, L-563 ; Features.VanClientMotion / VanClientMotionDev) : le serveur ne déplace plus les pièces
-- à chaque image (182 pièces répliquées 60 fois par seconde). Il pose l'heure de départ et le chemin (Shared/ClientMotion :
-- PathAt, PathTime, PathPoint_<i>) ; chaque client déplace le fourgon chez lui (ClientMotionController), comme le camion.
-- La place vraie, pour les coups (WindowService.AddTarget, boîte donnée ici) et la casse, vient du temps et du chemin ;
-- à la casse, le serveur pose PathStop puis le fourgon à cette place (une seule fois). Modèle Persistent : envoyé à tous
-- quelle que soit sa place sur le serveur (il y reste au départ). Coupé, ou Shared/ClientMotion absent : comme avant.
local VanMotion: any = if (Features :: any).VanClientMotion == true or ((Features :: any).VanClientMotionDev == true and IS_DEV)
	then optional(function(): any
		return require(Shared:FindFirstChild("ClientMotion") :: any) :: any
	end)
	else nil
-- Cantin (13/12 : « un texte qui apparaît pour l'armored van […] sauf qu'il n'apparaît pas » ; Features.ArmoredVanSpawnFix
-- / ArmoredVanSpawnFixDev) : l'annonce « dans 60 s » partait avant chaque départ à l'horaire, même quand il ne pouvait pas
-- partir à l'heure (moins de TravelTime s avant l'alerte, nuit, alerte, camion) : il attendait alors le jour suivant, sans
-- autre annonce que « waits for daylight ». Allumé : l'annonce (et la bannière « Soon ») ne part que pour un départ qui
-- se fera à l'heure (LeavesOnTime) ; le départ et ses règles ne changent pas. Coupé : annonce à chaque départ, comme avant.
local SPAWN_FIX: boolean = (Features :: any).ArmoredVanSpawnFix == true or ((Features :: any).ArmoredVanSpawnFixDev == true and IS_DEV)
local SOON_MARGIN = 2 -- s : écart entre os.time (horaire), l'heure serveur et le pas de TICK s
-- Cantin 14/12 : interrupteurs lus à chaque usage (surcharges sans republier : Features est la table vivante en jeu).
local function featureOn(name: string): boolean
	local features = Features :: any
	return features[name] == true or (features[name .. "Dev"] == true and IS_DEV)
end
-- Cantin 14/12 (VanRouteEnd) : bouts du trajet (Shared/VanRoute) et nom du mur de fin (Config/NextZone.WallName),
-- protégés (absents d'un faux arbre de banc : trajet d'avant).
local VanRoute: any = optional(function(): any
	return require(Shared:FindFirstChild("VanRoute") :: any) :: any
end)
local END_WALL: string? = (function(): string?
	local config = optional(function(): any
		return require(Shared.Config:FindFirstChild("NextZone") :: any) :: any
	end)
	return if config ~= nil and type(config.WallName) == "string" then config.WallName else nil
end)()
local STEP_ZONE_ATTRIBUTE = "StepZone" -- Cantin 14/12 (VanTooWeak) : zone du palier en cours
local STEP_THRESHOLD_ATTRIBUTE = "StepThreshold" -- Cantin 14/12 (VanTooWeak) : seuil du palier en cours

-- L-1029 (VanCutscene) : modules facultatifs (faux arbres des bancs) ; absents : pas de scène.
local Arrival = { Waiting = nil :: thread?, Forced = false, Position = nil :: Vector3?, SafeUntil = 0, SteppedAt = 0 }
Arrival.Live = optional(function(): any
	return require(Shared:FindFirstChild("LiveFeatures") :: any) :: any
end)
Arrival.Safe = optional(function(): any
	return require((script.Parent:FindFirstChild("Truck") :: any):FindFirstChild("SceneSafe")) :: any
end)

local ArmoredVanService = {}
ArmoredVanService.Priority = 135 -- V0 : après NightCycleService (120) et TruckEventService (130)

local van: Van? = nil
local announcedSlot = -1 -- départ déjà annoncé (WarnBefore)
local startedSlot = -1 -- départ déjà fait (ou mis en attente)
local pending = false -- un départ attend le jour
local dayStartedAt = -math.huge -- os.clock() de la dernière aube
local warned: { [string]: boolean } = {}
local truckSeenAt = -math.huge -- a425 : os.clock() du dernier camion vu en jeu
local vanEndedAt = -math.huge -- a425 : os.clock() de la fin du dernier fourgon (cassé ou échappé)
local vanCount = 0
-- a425 : StoreHeistService (AddEventShelf), chargé dans Init, protégé (absent d'un banc : colis perdu).
local heistApi: { AddEventShelf: (options: any) -> Model? }? = nil
-- a516 : placement des colis du camion (TruckEventService.LandingPoint, BoxWidth), chargé dans Init, protégé (absent : en rang).
local truckApi: { LandingPoint: (from: Vector3, center: Vector3, width: number, taken: { any }) -> Vector3, BoxWidth: (rarity: string) -> number }? = nil

-- Un colis gagné qui n'entre pas dans l'inventaire (a425, L-325 réponse 2), ou qui jaillit du fourgon (a509, Burst).
type Drop = { Player: Player, Label: string, Zone: number, Rarity: string, Burst: boolean, Place: Place }

local function log(message: string)
	if IS_STUDIO then
		print(`[ArmoredVanService] {message}`)
	end
end

local function warnOnce(key: string, message: string)
	if not warned[key] then
		warned[key] = true
		warn(`[ArmoredVanService] {message}`)
	end
end

local function announce(message: string, detail: string?)
	local ok, problem = pcall(function()
		Announce.send(message, detail, ArmoredVan.AnnounceIcon)
	end)
	if not ok then
		warnOnce("announce", `annonce ratée ({tostring(problem)})`)
	end
end

local function notify(player: Player, message: string, kind: string)
	pcall(function()
		Net.Server.Notify:Fire(player, message, kind)
	end)
end

-- Calculs purs (bancs) ------------------------------------------------------------------------------------------

function ArmoredVanService.NextDeparture(unix: number): number
	local period = ArmoredVan.Period
	local offset = ArmoredVan.Offset
	return (math.floor((unix - offset) / period) + 1) * period + offset
end

function ArmoredVanService.MaxHP(damages: { number }): number
	local total = 0
	for _, damage in damages do
		if type(damage) == "number" and damage == damage and damage > 0 and damage < math.huge then
			total += damage
		end
	end
	return math.max(ArmoredVan.MinHP, math.round(ArmoredVan.HPPerDamage * total))
end

function ArmoredVanService.Ranking(damage: { [number]: number }, maxHP: number): { Place }
	local places: { Place } = {}
	for userId, value in damage do
		if type(value) == "number" and value > 0 and value < math.huge then
			table.insert(places, { UserId = userId, Damage = value, Share = math.clamp(value / math.max(maxHP, 1), 0, 1), Rank = 0, Tier = nil })
		end
	end
	table.sort(places, function(a: Place, b: Place): boolean
		if a.Damage ~= b.Damage then
			return a.Damage > b.Damage
		end
		return a.UserId < b.UserId
	end)
	for index, place in places do
		place.Rank = index
		if place.Share >= ArmoredVan.MinShare then
			for _, tier in ArmoredVan.Rewards do
				local byRank = tier.MaxRank ~= nil and index <= tier.MaxRank
				local byShare = tier.MinShare ~= nil and place.Share >= tier.MinShare
				if byRank or byShare then
					place.Tier = tier
					break
				end
			end
		end
	end
	return places
end

-- a425 (L-318 Q1) : un camion peut-il apparaître ? Non pendant un fourgon (active), ni pendant un départ en attente
-- (waiting), ni moins de TruckGap s après la fin du dernier (sinceVan), ni dans les TruckLead s avant un départ.
function ArmoredVanService.BlocksTruck(untilDeparture: number, active: boolean, waiting: boolean, sinceVan: number): boolean
	return active or waiting or sinceVan < ArmoredVan.TruckGap or untilDeparture <= ArmoredVan.TruckLead
end

-- a425 (L-318 Q1) : le fourgon peut-il partir ? Aucun camion en jeu, et le dernier parti depuis TruckGap s au moins.
function ArmoredVanService.TruckAllowsVan(truckInPlay: boolean, sinceTruck: number): boolean
	return not truckInPlay and sinceTruck >= ArmoredVan.TruckGap
end

-- Cantin 13/12 (ArmoredVanSpawnFix) : le départ dû dans `untilDeparture` s se fera-t-il à l'heure ? Mêmes règles que
-- dayAllows au moment du départ : de jour, au moins DawnDelay s après l'aube et TravelTime s avant l'alerte ; la nuit, aube
-- au moins DawnDelay s avant le départ (une nuit raccourcie finit plus tôt : toujours vrai) ; alerte : non. Marge de
-- SOON_MARGIN s du côté prudent. `untilPhaseEnd` : s avant la fin de la phase ; `sinceDawn` : s depuis l'aube.
function ArmoredVanService.LeavesOnTime(phase: string, untilPhaseEnd: number, sinceDawn: number, untilDeparture: number): boolean
	if phase == "Day" then
		return sinceDawn + untilDeparture >= ArmoredVan.DawnDelay + SOON_MARGIN
			and untilPhaseEnd - untilDeparture >= ArmoredVan.TravelTime + SOON_MARGIN
	elseif phase == "Night" then
		return untilPhaseEnd + ArmoredVan.DawnDelay + SOON_MARGIN <= untilDeparture
	end
	return false
end

-- a425 (L-325) : écarts latéraux (studs) de `count` colis côte à côte, centrés derrière le fourgon.
function ArmoredVanService.DropOffsets(count: number): { number }
	local offsets: { number } = {}
	local n = math.max(math.floor(count), 0)
	for index = 1, n do
		table.insert(offsets, (index - (n + 1) / 2) * ArmoredVan.DropSpacing)
	end
	return offsets
end

-- Cantin (05/12) : coup de référence d'une zone = meilleure arme × meilleure aura en vente pour elle (TargetZones),
-- plus Zones[zone].AdvisedDamage (le kit de base, bien plus faible depuis les nouvelles armes) ; nil si aucune arme.
-- L-645 (Features.AurasRemoved, Config/AuraMerge, relu à chaque calcul) : auras retirées, la meilleure arme compensée
-- seule (× l'aura du kit de sa zone, plus aucune aura en vente).
local auraMerge: any = (function(): any
	local ok, result = pcall(function(): any
		local module = Shared.Config:FindFirstChild("AuraMerge")
		return if module ~= nil then (require :: any)(module) else nil
	end)
	return if ok and type(result) == "table" then result else nil
end)()
local function bestGearDamage(zone: number): number?
	if (Zones :: any)[zone] == nil then
		return nil
	end
	local removed = auraMerge ~= nil and auraMerge.On() == true
	local power, aura = 0, Cosmetics.NoneMultiplier
	for _, tool in Tools.List do
		if tool.TargetZones[1] <= zone and zone <= tool.TargetZones[2] then
			power = math.max(power, if removed then auraMerge.ToolPower(tool) else tool.Power)
		end
	end
	if not removed then
		for _, cosmetic in Cosmetics.Auras do
			if cosmetic.TargetZones[1] <= zone and zone <= cosmetic.TargetZones[2] then
				aura = math.max(aura, cosmetic.Multiplier)
			end
		end
	end
	return if power > 0 then power * aura else nil
end

-- a516 (V2) : seuil fixe d'une zone (Config/ArmoredVan.V2 : 3 joueurs × 5 coups/s × 20 s × coup de référence, celui du
-- meilleur équipement de la zone depuis le 05/12) ; 0 pour une zone inconnue.
function ArmoredVanService.V2Threshold(zone: number): number
	local damage = bestGearDamage(zone)
	if type(damage) ~= "number" or damage ~= damage or damage <= 0 or damage == math.huge then
		return 0
	end
	return V2CFG.ThresholdPlayers * V2CFG.ThresholdHitsPerSecond * V2CFG.ThresholdSeconds * damage
end

-- a516 (V2) : palier (1 à #StepZones) et zone de ses colis, `elapsed` s après le départ.
function ArmoredVanService.V2Step(elapsed: number): (number, number)
	local count = #V2CFG.StepZones
	local index = math.clamp(math.floor(math.max(elapsed, 0) / V2CFG.StepTime) + 1, 1, count)
	return index, V2CFG.StepZones[index]
end

-- a533 (Cantin, 28/11) : progression gardée au changement de palier, bornée à V2.CarryMax (toujours < 1 : pas de
-- casse sans coup).
function ArmoredVanService.V2Carry(progress: number): number
	if type(progress) ~= "number" or progress ~= progress or progress <= 0 then
		return 0
	end
	return math.min(progress, V2CFG.CarryMax, 0.999999)
end

-- a516 (V2) : un serveur qui frappe sans arrêt à `perSecond` dégâts par seconde casse le fourgon au palier rendu, à la
-- seconde rendue (après le départ) ; nil s'il s'échappe (bancs, tableau du rapport). a533 : progression en part du
-- seuil du palier en cours, gardée d'un palier à l'autre (V2Carry).
function ArmoredVanService.V2BreakAt(perSecond: number): (number?, number?)
	if type(perSecond) ~= "number" or perSecond ~= perSecond or perSecond <= 0 then
		return nil, nil
	end
	local progress = 0
	for index, zone in V2CFG.StepZones do
		local from = (index - 1) * V2CFG.StepTime
		local to = math.min(index * V2CFG.StepTime, ArmoredVan.TravelTime)
		if from >= to then
			break
		end
		local threshold = math.max(ArmoredVanService.V2Threshold(zone), 1)
		local at = from + (1 - progress) * threshold / perSecond
		if at < to then
			return index, at
		end
		progress = ArmoredVanService.V2Carry(progress + perSecond * (to - from) / threshold)
	end
	return nil, nil
end

-- Carte ---------------------------------------------------------------------------------------------------------

local function inMap(instance: Instance): boolean
	if not instance:IsDescendantOf(Workspace) then
		return false
	end
	for _, name in { INBOX_NAME, SANDBOX_NAME } do
		local folder = Workspace:FindFirstChild(name)
		if folder and instance:IsDescendantOf(folder) then
			return false
		end
	end
	return true
end

local function groundY(position: Vector3, exclude: { Instance }): number
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(exclude, player.Character)
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclude
	params.RespectCanCollide = true
	params.IgnoreWater = true
	local origin = position + Vector3.new(0, GROUND_RAY_UP, 0)
	local result = Workspace:Raycast(origin, Vector3.new(0, -(GROUND_RAY_UP + GROUND_RAY_DOWN), 0), params)
	return if result then result.Position.Y else position.Y
end

-- Points du trajet : les arches de zone, de la plus petite à la plus grande, au sol.
local function pathPoints(): { Vector3 }
	local byZone: { [number]: Vector3 } = {}
	local zones: { number } = {}
	for _, gate in CollectionService:GetTagged(ZONE_GATE_TAG) do
		local zone = gate:GetAttribute(ZONE_ATTRIBUTE)
		if type(zone) == "number" and zone <= ArmoredVan.LastZone and not table.find(zones, zone) and gate:IsA("PVInstance") and inMap(gate) then
			byZone[zone] = (gate :: PVInstance):GetPivot().Position
			table.insert(zones, zone)
		end
	end
	table.sort(zones)
	local points: { Vector3 } = {}
	for _, zone in zones do
		local p = byZone[zone]
		table.insert(points, Vector3.new(p.X, groundY(p, {}), p.Z))
	end
	return points
end

local function pathLength(points: { Vector3 }): number
	local length = 0
	for i = 2, #points do
		length += (points[i] - points[i - 1]).Magnitude
	end
	return length
end

-- Pivot du fourgon à la distance `distance` du début du trajet, avant (−Z) dans le sens du trajet.
local function frameAt(points: { Vector3 }, distance: number): CFrame
	local left = math.max(distance, 0)
	for i = 2, #points do
		local a, b = points[i - 1], points[i]
		local segment = (b - a).Magnitude
		if left <= segment or i == #points then
			local t = if segment > 0 then math.clamp(left / segment, 0, 1) else 0
			local position = a:Lerp(b, t)
			local ahead = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
			if ahead.Magnitude < 1e-3 then
				return CFrame.new(position)
			end
			return CFrame.lookAt(position, position + ahead.Unit)
		end
		left -= segment
	end
	return CFrame.new(points[1])
end

-- a595 (VanClientMotion) : pivot vrai du fourgon, que le serveur ne déplace plus : sa place d'arrêt (casse), sinon celle
-- de son temps de trajet (le même calcul que le Heartbeat d'avant et que les clients).
local function vanFrame(current: Van): CFrame
	local stopped = current.Stopped
	if stopped then
		return stopped
	end
	local t = math.clamp((os.clock() - current.From) / ArmoredVan.TravelTime, 0, 1)
	return frameAt(current.Path, t * current.Length)
end

-- Modèle --------------------------------------------------------------------------------------------------------

local function findAsset(name: string): Instance?
	for _, service in { ReplicatedStorage, ServerStorage } :: { Instance } do
		local assets = service:FindFirstChild(ASSETS_NAME)
		local found = if assets then assets:FindFirstChild(name, true) else nil
		if found then
			return found
		end
	end
	return nil
end

local function block(parent: Instance, name: string, size: Vector3, cframe: CFrame, color: Color3, material: Enum.Material, shape: Enum.PartType?): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cframe
	part.Color = color
	part.Material = material
	if shape then
		part.Shape = shape
	end
	part.Parent = parent
	return part
end

-- Repli : un fourgon en blocs (VanSize), pivot en bas au centre, avant vers −Z.
local function buildFallback(): Model
	local size = ArmoredVan.VanSize
	local model = Instance.new("Model")
	local wheel = size.Y * 0.18
	local root = block(model, "Root", Vector3.new(size.X, 0.2, size.Z), CFrame.new(0, 0.1, 0), Color3.new(0, 0, 0), Enum.Material.SmoothPlastic)
	root.Transparency = 1
	model.PrimaryPart = root
	local bodyHeight = size.Y - wheel
	local cabLength = size.Z * 0.25
	local steel = Color3.fromRGB(70, 76, 84)
	block(model, "Body", Vector3.new(size.X, bodyHeight, size.Z - cabLength), CFrame.new(0, wheel + bodyHeight / 2, cabLength / 2), steel, Enum.Material.DiamondPlate)
	block(model, "Cab", Vector3.new(size.X, bodyHeight * 0.75, cabLength), CFrame.new(0, wheel + bodyHeight * 0.375, -(size.Z - cabLength) / 2), steel, Enum.Material.Metal)
	block(model, "Windshield", Vector3.new(size.X * 0.85, bodyHeight * 0.3, 0.4), CFrame.new(0, wheel + bodyHeight * 0.55, -size.Z / 2), Color3.fromRGB(40, 60, 80), Enum.Material.Glass)
	block(model, "Stripe", Vector3.new(size.X + 0.2, bodyHeight * 0.12, size.Z - cabLength), CFrame.new(0, wheel + bodyHeight * 0.55, cabLength / 2), Color3.fromRGB(255, 196, 40), Enum.Material.Neon)
	for index, z in { -size.Z * 0.32, size.Z * 0.32 } do
		for side, x in { -size.X / 2, size.X / 2 } do
			block(model, `Wheel_{index}{side}`, Vector3.new(wheel * 0.8, wheel * 2, wheel * 2), CFrame.new(x, wheel, z), Color3.fromRGB(25, 25, 25), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
		end
	end
	local point = Instance.new("Attachment")
	point.Name = HEALTH_BAR_POINT
	point.Position = Vector3.new(0, size.Y + 3, 0)
	point.Parent = root
	return model
end

local function makeModel(): (Model?, string)
	local asset = findAsset(ArmoredVan.Asset)
	if asset and asset:IsA("Model") then
		local copy = (asset :: Model):Clone() :: Model?
		if copy then
			return copy, ArmoredVan.Asset
		end
		warnOnce("archivable", `{asset:GetFullName()} n'est pas Archivable : fourgon en blocs à la place`)
	elseif not warned.asset then
		warned.asset = true
		log(`{ArmoredVan.Asset} pas rangé dans Assets : fourgon en blocs (repli)`)
	end
	return buildFallback(), "repli"
end

local function prepare(model: Model)
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("LuaSourceContainer") then
			descendant:Destroy() -- jamais de script dans un modèle (CLAUDE.md)
		elseif descendant:IsA("BasePart") then
			local part = descendant :: BasePart
			part.Anchored = true
			part.CanCollide = false
			part.CanTouch = false
			part.CanQuery = false
		end
	end
	model.Name = VAN_NAME
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
end

-- Barre de vie (Fill = part des PV restants, HPText = « 1.2K / 3K »).
local function attachBar(model: Model, maxHP: number)
	local point = model:FindFirstChild(HEALTH_BAR_POINT, true)
	local adornee: Instance? = if point and point:IsA("Attachment") then point else model.PrimaryPart
	local gui: BillboardGui
	local template = findAsset(ArmoredVan.BillboardAsset)
	if template and template:IsA("BillboardGui") then
		gui = (template :: BillboardGui):Clone()
	else
		gui = Instance.new("BillboardGui")
		gui.Size = UDim2.fromScale(ArmoredVan.BillboardSize.X, ArmoredVan.BillboardSize.Y)
		gui.AlwaysOnTop = true
		gui.MaxDistance = ArmoredVan.BillboardMaxDistance
		local title = Instance.new("TextLabel")
		title.Name = "Title"
		title.BackgroundTransparency = 1
		title.Size = UDim2.fromScale(1, 0.45)
		title.Font = Enum.Font.FredokaOne
		title.TextScaled = true
		title.TextColor3 = Color3.fromRGB(255, 210, 60)
		title.TextStrokeTransparency = 0
		title.Text = "ARMORED VAN"
		title.Parent = gui
		local bar = Instance.new("Frame")
		bar.Name = "Bar"
		bar.Position = UDim2.fromScale(0, 0.5)
		bar.Size = UDim2.fromScale(1, 0.5)
		bar.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
		bar.Parent = gui
		local fill = Instance.new("Frame")
		fill.Name = "Fill"
		fill.Size = UDim2.fromScale(1, 1)
		fill.BackgroundColor3 = Color3.fromRGB(230, 70, 60)
		fill.BorderSizePixel = 0
		fill.Parent = bar
		local text = Instance.new("TextLabel")
		text.Name = "HPText"
		text.BackgroundTransparency = 1
		text.Size = UDim2.fromScale(1, 1)
		text.Font = Enum.Font.FredokaOne
		text.TextScaled = true
		text.TextColor3 = Color3.new(1, 1, 1)
		text.TextStrokeTransparency = 0
		text.ZIndex = 2
		text.Parent = bar
	end
	gui.Name = "VanHP"
	if adornee == nil or not adornee:IsA("Attachment") then
		local _, size = model:GetBoundingBox()
		gui.StudsOffsetWorldSpace = Vector3.new(0, size.Y / 2 + 3, 0)
	end
	if adornee then
		gui.Adornee = adornee
	end
	gui.Parent = adornee or model
	local fill = gui:FindFirstChild("Fill", true)
	local text = gui:FindFirstChild("HPText", true)
	local function refresh()
		local hp = model:GetAttribute(HP_ATTRIBUTE)
		local value = if type(hp) == "number" then math.max(hp, 0) else maxHP
		if fill and fill:IsA("GuiObject") then
			fill.Size = UDim2.fromScale(math.clamp(value / maxHP, 0, 1), fill.Size.Y.Scale)
		end
		if text and text:IsA("TextLabel") then
			text.Text = `{Format.short(value)} / {Format.short(maxHP)}`
		end
	end
	refresh()
	model:GetAttributeChangedSignal(HP_ATTRIBUTE):Connect(refresh)
end

-- Cantin 14/12 (Features.VanGaugeDecimals / …Dev, lu à chaque coup) : « 42.37 % », deux décimales arrondies vers le bas
-- (jamais « 100.00 % » avant la casse) ; coupé : « 42 % », comme avant.
function ArmoredVanService.ProgressText(progress: number): string
	if featureOn("VanGaugeDecimals") then
		return string.format(V2CFG.ProgressDecimals, math.floor(progress * 10000 + 1e-6) / 100)
	end
	return `{math.floor(progress * 100)} %`
end

-- a516 (V2) : jauge en 6 paliers au-dessus du fourgon, copie de BB_VanGauge de Clément (Assets/UI) ou repli construit ici
-- (Title, Steps/Step_n avec Current et Done, Bar/Fill, ProgressText ; Config/ArmoredVan.V2). Renvoie la fonction qui la
-- remplit (palier en cours, part du seuil atteinte), appelée par le serveur (répliquée).
local function attachGauge(model: Model, current: Van): () -> ()
	local point = model:FindFirstChild(HEALTH_BAR_POINT, true)
	local adornee: Instance? = if point and point:IsA("Attachment") then point else model.PrimaryPart
	local count = #V2CFG.StepZones
	local gui: BillboardGui
	local template = findAsset(V2CFG.GaugeAsset)
	if template and template:IsA("BillboardGui") then
		gui = (template :: BillboardGui):Clone()
	else
		gui = Instance.new("BillboardGui")
		gui.Size = UDim2.fromScale(V2CFG.GaugeSize.X, V2CFG.GaugeSize.Y)
		gui.AlwaysOnTop = true
		gui.MaxDistance = ArmoredVan.BillboardMaxDistance
		local title = Instance.new("TextLabel")
		title.Name = "Title"
		title.BackgroundTransparency = 1
		title.Size = UDim2.fromScale(1, 0.4)
		title.Font = Enum.Font.FredokaOne
		title.TextScaled = true
		title.TextColor3 = Color3.fromRGB(255, 210, 60)
		title.TextStrokeTransparency = 0
		title.Parent = gui
		local steps = Instance.new("Frame")
		steps.Name = "Steps"
		steps.BackgroundTransparency = 1
		steps.Position = UDim2.fromScale(0, 0.42)
		steps.Size = UDim2.fromScale(1, 0.18)
		steps.Parent = gui
		for index = 1, count do
			local step = Instance.new("Frame")
			step.Name = `Step_{index}`
			step.Position = UDim2.fromScale((index - 1) / count, 0)
			step.Size = UDim2.new(1 / count, -2, 1, 0)
			step.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
			step.BorderSizePixel = 0
			step.Parent = steps
			local marks: { [string]: Color3 } = { Done = Color3.fromRGB(25, 25, 25), Current = Color3.fromRGB(255, 196, 40) }
			for markName, color in marks do
				local frame = Instance.new("Frame")
				frame.Name = markName
				frame.Size = UDim2.fromScale(1, 1)
				frame.BackgroundColor3 = color
				frame.BorderSizePixel = 0
				frame.Visible = false
				frame.Parent = step
			end
		end
		local bar = Instance.new("Frame")
		bar.Name = "Bar"
		bar.Position = UDim2.fromScale(0, 0.64)
		bar.Size = UDim2.fromScale(1, 0.36)
		bar.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
		bar.Parent = gui
		local fill = Instance.new("Frame")
		fill.Name = "Fill"
		fill.Size = UDim2.fromScale(0, 1)
		fill.BackgroundColor3 = Color3.fromRGB(230, 70, 60)
		fill.BorderSizePixel = 0
		fill.Parent = bar
		local text = Instance.new("TextLabel")
		text.Name = "ProgressText"
		text.BackgroundTransparency = 1
		text.Size = UDim2.fromScale(1, 1)
		text.Font = Enum.Font.FredokaOne
		text.TextScaled = true
		text.TextColor3 = Color3.new(1, 1, 1)
		text.TextStrokeTransparency = 0
		text.ZIndex = 2
		text.Parent = bar
	end
	gui.Name = BAR_NAME -- éteinte à la casse comme la barre de vie
	if adornee == nil or not adornee:IsA("Attachment") then
		local _, size = model:GetBoundingBox()
		gui.StudsOffsetWorldSpace = Vector3.new(0, size.Y / 2 + 3, 0)
	end
	if adornee then
		gui.Adornee = adornee
	end
	gui.Parent = adornee or model
	local title = gui:FindFirstChild("Title", true)
	local titleShadow = gui:FindFirstChild("TitleShadow", true) -- L-489 point 1 : ombre du titre de Clément (vide au gabarit)
	local fill = gui:FindFirstChild("Fill", true)
	local text = gui:FindFirstChild("ProgressText", true)
	local marks: { { Current: Instance?, Done: Instance? } } = {}
	for index = 1, count do
		local step = gui:FindFirstChild(`Step_{index}`, true)
		marks[index] = {
			Current = if step then step:FindFirstChild("Current") else nil,
			Done = if step then step:FindFirstChild("Done") else nil,
		}
	end
	return function()
		local zone = V2CFG.StepZones[current.Step]
		if title and title:IsA("TextLabel") then
			title.Text = string.format(V2CFG.ZoneText, zone)
		end
		if titleShadow and titleShadow:IsA("TextLabel") and featureOn("SmallScreens2212") then
			titleShadow.Text = string.format(V2CFG.ZoneText, zone)
		end
		-- a533 : la progression (part du seuil, gardée d'un palier à l'autre), pas le total : pas de saut au changement.
		local progress = math.clamp(current.Progress, 0, 1)
		if fill and fill:IsA("GuiObject") then
			fill.Size = UDim2.fromScale(progress, fill.Size.Y.Scale)
		end
		if text and text:IsA("TextLabel") then
			text.Text = ArmoredVanService.ProgressText(progress)
		end
		for index, mark in marks do
			if mark.Current and mark.Current:IsA("GuiObject") then
				(mark.Current :: GuiObject).Visible = index == current.Step
			end
			if mark.Done and mark.Done:IsA("GuiObject") then
				(mark.Done :: GuiObject).Visible = index < current.Step
			end
		end
	end
end

-- Fourgon ---------------------------------------------------------------------------------------------------------

-- a425 (L-318 Q2) : état lu par la bannière (EventBannerController) ; nil efface.
local function setState(state: string?, endsAt: number?)
	Workspace:SetAttribute(ArmoredVan.StateAttribute, state)
	Workspace:SetAttribute(ArmoredVan.EndsAtAttribute, endsAt)
end

-- L-1029 (VanCutscene) : la scène de son départ. On ; Open : il vient de partir ; Step : à chaque pas du fourgon ; Clear : tout retiré.
function Arrival.On(): boolean
	return Arrival.Live ~= nil and Arrival.Safe ~= nil and Arrival.Live.On("VanCutscene") == true
end

function Arrival.Clear()
	local waiting = Arrival.Waiting
	Arrival.Waiting = nil
	if waiting then
		task.cancel(waiting)
	end
	if Arrival.Position == nil then
		return
	end
	Arrival.Position = nil
	if os.clock() < Arrival.SafeUntil then
		Arrival.Safe.Clear()
	end
	Arrival.SafeUntil = 0
	Workspace:SetAttribute("VanSpawnedAt", nil)
	Workspace:SetAttribute("VanPosition", nil)
end

function Arrival.Open()
	if Arrival.Position == nil then
		return
	elseif not Arrival.On() or Arrival.Safe.Active() then
		Arrival.Clear() -- coupé pendant l'annonce, ou scène du camion ou du coffre en cours
		return
	end
	Arrival.Safe.Grant() -- avant l'attribut : un client occupé rend la sienne aussitôt
	Arrival.SafeUntil = os.clock() + Arrival.Safe.Length() + 1
	Workspace:SetAttribute("VanSpawnedAt", Workspace:GetServerTimeNow())
end

function Arrival.Step()
	local now = os.clock()
	if now < Arrival.SafeUntil and now - Arrival.SteppedAt >= 0.1 then
		Arrival.SteppedAt = now
		Arrival.Safe.Step(now)
	end
end

local function removeVan(current: Van, delay: number)
	if van == current then
		van = nil
		setState(nil, nil)
		Arrival.Clear()
	end
	if not current.Done then
		vanEndedAt = os.clock()
	end
	current.Done = true
	if current.Heartbeat then
		current.Heartbeat:Disconnect()
	end
	WindowService.RemoveTarget(current.WindowId)
	task.delay(delay, function()
		current.Model:Destroy()
	end)
end

local function escape(current: Van)
	if current.Done then
		return
	end
	removeVan(current, 0)
	announce(ArmoredVan.Messages.Escaped)
	log("fourgon échappé : rien n'est donné")
end

-- a516 (V2) : rafraîchit la jauge et casse le fourgon si la progression atteint 100 % (défini après breakVan ; a533 :
-- appelé seulement après un coup).
local checkV2: (current: Van) -> ()

-- Cantin 14/12 (Features.VanTooWeak / …Dev) : zone et seuil du palier en cours, en attributs du fourgon (au départ et à
-- chaque palier ; lus par le client du frappeur pour le message « TOO WEAK »). Coupé : rien n'est posé.
function ArmoredVanService.StepAttributes(step: number): (number?, number?)
	local zone = V2CFG.StepZones[step]
	if zone == nil or not featureOn("VanTooWeak") then
		return nil, nil
	end
	return zone, ArmoredVanService.V2Threshold(zone)
end

local function publishStep(current: Van)
	local zone, threshold = ArmoredVanService.StepAttributes(current.Step)
	if zone == nil then
		return
	end
	current.Model:SetAttribute(STEP_ZONE_ATTRIBUTE, zone)
	current.Model:SetAttribute(STEP_THRESHOLD_ATTRIBUTE, threshold)
end

-- a533 (Cantin, 28/11) : passe au palier du moment ; à un nouveau palier, la progression est gardée (V2Carry, toujours
-- < 1 : aucune casse ici). Vrai si le palier a changé.
local function advanceV2(current: Van): boolean
	local elapsed = math.min(os.clock() - current.From, ArmoredVan.TravelTime - 1e-3)
	local step = ArmoredVanService.V2Step(elapsed)
	if step <= current.Step then
		return false
	end
	current.Step = step
	current.Progress = ArmoredVanService.V2Carry(current.Progress)
	publishStep(current)
	return true
end

-- Cantin 14/12 (VanRouteEnd) : positions des murs de fin du couloir (NextZoneWall, cherchés par leur nom dans
-- Workspace/Map, hors des dossiers de travail). Cantin 23/12 (ArmoredVan.LastZone) : zones neuves ouvertes, le mur de la zone 6
-- n'est plus là : sa place vient de ZoneMapService ; à défaut, l'arche de la zone d'après ferme le trajet.
local function endWalls(): { Vector3 }
	local walls: { Vector3 } = {}
	if END_WALL == nil then
		return walls
	end
	local root = Workspace:FindFirstChild("Map") or Workspace
	for _, descendant in root:GetDescendants() do
		if descendant.Name == END_WALL and descendant:IsA("PVInstance") and inMap(descendant) then
			table.insert(walls, (descendant :: PVInstance):GetPivot().Position)
		end
	end
	local opened = Workspace:GetAttribute(OLD_END_ATTRIBUTE)
	if typeof(opened) == "Vector3" then
		table.insert(walls, opened)
	end
	for _, gate in CollectionService:GetTagged(ZONE_GATE_TAG) do
		if gate:GetAttribute(ZONE_ATTRIBUTE) == ArmoredVan.LastZone + 1 and gate:IsA("PVInstance") and inMap(gate) then
			table.insert(walls, (gate :: PVInstance):GetPivot().Position)
		end
	end
	return walls
end

-- Cantin 14/12 (VanRouteEnd) : trajet prolongé jusqu'au mur de fin (Shared/VanRoute), d'après la boîte du modèle (pivot
-- en bas au centre, avant vers −Z) : `rear` = de pivot à l'arrière, `front` = de pivot à l'avant. Coupé : `points`.
function ArmoredVanService.RoutePoints(points: { Vector3 }, model: Model): { Vector3 }
	if VanRoute == nil or not featureOn(VanRoute.Switch) then
		return points
	end
	local boxFrame, size = model:GetBoundingBox()
	local centerZ = model:GetPivot():PointToObjectSpace(boxFrame.Position).Z
	local rear = centerZ + size.Z / 2
	local front = size.Z / 2 - centerZ
	local ok, result, extended = pcall(VanRoute.Ends, points, endWalls(), rear, front, ArmoredVan.RouteEndMargin)
	if not ok or type(result) ~= "table" then
		warnOnce("route", `trajet jusqu'au mur de fin : {tostring(result)} ; trajet d'arche à arche`)
		return points
	end
	if not extended then
		warnOnce("routeEnd", `aucun mur {tostring(END_WALL)} devant la dernière arche : le fourgon s'arrête à l'arche`)
	end
	return result
end

local function spawnVan(): boolean
	if van ~= nil then
		return false
	end
	local points = pathPoints()
	if #points < 2 then
		warnOnce("path", `moins de deux arches {ZONE_GATE_TAG} dans la map : pas de fourgon`)
		return false
	end
	local model, origin = makeModel()
	if model == nil then
		return false
	end
	prepare(model)
	points = ArmoredVanService.RoutePoints(points, model) -- Cantin 14/12 (VanRouteEnd) ; coupé : inchangé
	local damages: { number } = {}
	for _, player in Players:GetPlayers() do
		local ok, damage = pcall(ToolService.GetHitDamage, player)
		if ok and type(damage) == "number" then
			table.insert(damages, damage)
		end
	end
	local maxHP = ArmoredVanService.MaxHP(damages)
	if V2 then
		-- a516 : la casse vient de la progression (checkV2), pas des PV de la cible. a533 : PV = deux fois la somme des
		-- seuils, plus que tous les dégâts possibles avant 100 % (au plus un seuil par palier) : WindowService ne casse
		-- jamais le fourgon avant la progression.
		local sum = 0
		for _, zone in V2CFG.StepZones do
			sum += ArmoredVanService.V2Threshold(zone)
		end
		maxHP = math.max(1, 2 * sum)
	end
	model:PivotTo(frameAt(points, 0))
	local endsAt = Workspace:GetServerTimeNow() + ArmoredVan.TravelTime
	model:SetAttribute(ENDS_AT_ATTRIBUTE, endsAt)
	-- a595 (VanClientMotion) : chemin et heure posés avant l'arrivée chez les clients ; boîte gardée par rapport au pivot.
	local motion = VanMotion
	local boxOffset: CFrame? = nil
	local boxSize: Vector3? = nil
	if motion then
		local boxFrame, size = model:GetBoundingBox()
		boxOffset = model:GetPivot():ToObjectSpace(boxFrame)
		boxSize = size
		model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
		model:SetAttribute(motion.PathCountAttribute, #points)
		for index, point in points do
			model:SetAttribute(`{motion.PathPointPrefix}{index}`, point)
		end
		model:SetAttribute(motion.PathTimeAttribute, ArmoredVan.TravelTime)
		model:SetAttribute(motion.PathAtAttribute, Workspace:GetServerTimeNow())
		CollectionService:AddTag(model, motion.Tag)
	end
	model.Parent = Workspace
	CollectionService:AddTag(model, TAG)
	local holder: { Van } = {} -- a595 : le fourgon, lu par la boîte des coups (posé juste après)
	local box: (() -> (CFrame, Vector3))? = nil
	if motion and boxOffset and boxSize then
		local offset: CFrame, size: Vector3 = boxOffset, boxSize
		box = function(): (CFrame, Vector3)
			local created = holder[1]
			if created == nil then
				return model:GetBoundingBox()
			end
			return vanFrame(created) * offset, size
		end
	end
	local windowId = WindowService.AddTarget(model, maxHP, box)
	if windowId == nil then
		model:Destroy()
		return false
	end
	local current: Van = {
		Model = model,
		WindowId = windowId,
		MaxHP = maxHP,
		From = os.clock(),
		Path = points,
		Length = pathLength(points),
		Damage = {},
		Names = {},
		Done = false,
		Heartbeat = nil,
		V2 = V2,
		Total = 0,
		Progress = 0,
		Step = 1,
		Refresh = nil,
		BoxOffset = boxOffset,
		BoxSize = boxSize,
		Stopped = nil,
	}
	holder[1] = current
	if V2 then
		local refresh = attachGauge(model, current)
		current.Refresh = refresh
		refresh()
		publishStep(current) -- Cantin 14/12 (VanTooWeak)
	else
		attachBar(model, maxHP)
	end
	van = current
	vanCount += 1
	setState("Road", endsAt)
	current.Heartbeat = RunService.Heartbeat:Connect(function()
		if current.Done then
			return
		end
		Arrival.Step()
		local elapsed = os.clock() - current.From
		local t = elapsed / ArmoredVan.TravelTime
		if t >= 1 then
			escape(current)
			return
		end
		if motion == nil then
			model:PivotTo(frameAt(current.Path, t * current.Length))
		end
		if current.V2 then
			-- a516 : nouveau palier : seuil plus bas, la jauge change. a533 : même pourcentage, jamais de casse ici.
			if advanceV2(current) and current.Refresh then
				current.Refresh()
			end
		end
	end)
	if V2 then
		announce(ArmoredVan.Messages.Started, V2CFG.Messages.StartedDetail)
	else
		announce(ArmoredVan.Messages.Started, ArmoredVan.Messages.StartedDetail)
	end
	log(`fourgon ({origin}) : {maxHP} PV{if V2 then " (V2, paliers)" else ""}, {math.round(current.Length)} studs en {ArmoredVan.TravelTime} s`)
	Arrival.Open()
	return true
end

-- Cantin 23/12 (Features.NightStreetOpen, attribut posé par NightCycleService) : la rue reste ouverte la nuit, le fourgon
-- part à son heure et finit son trajet, de jour comme de nuit.
local function streetOpen(): boolean
	return Workspace:GetAttribute("NightStreetOpen") == true
end

-- L-1029 (VanCutscene) : fait partir le fourgon ; scène allumée : annoncé, puis parti Cutscene.AnnounceTime s après (`forced`, à la main :
-- même si la nuit est tombée entre-temps) ; sinon tout de suite, comme avant. Faux : pas de fourgon (pas de trajet).
local function callVan(forced: boolean): boolean
	if Arrival.Waiting ~= nil then
		Arrival.Forced = Arrival.Forced or forced
		return true
	end
	local points = if Arrival.On() and TruckConfig ~= nil then pathPoints() else {}
	if #points < 2 then
		return spawnVan()
	end
	local asset = findAsset(ArmoredVan.Asset)
	if asset and asset:IsA("Model") then
		points = ArmoredVanService.RoutePoints(points, asset :: Model) -- sa vraie place de départ ; repli en blocs : l'arche
	end
	Arrival.Position = points[1]
	Arrival.Forced = forced
	Workspace:SetAttribute("VanPosition", points[1])
	Arrival.Waiting = task.delay(TruckConfig.Cutscene.AnnounceTime, function()
		Arrival.Waiting = nil
		if Arrival.Forced or streetOpen() or NightCycleService.GetPhase() == "Day" then
			if spawnVan() then
				return
			end
		else
			pending = true -- la nuit vient de tomber : il attend le jour
		end
		setState(nil, nil)
		Arrival.Clear()
	end)
	return true
end

-- Meilleure zone parmi les objets du joueur (zone 1 sans objet) : la même règle que RewardService.
local function bestZone(data: any): number
	-- Cantin 14/12 (Features.GiftZoneVanWeekly) : la règle des cadeaux (Prize/Grant.giftZone) ici aussi : la plus haute zone
	-- braquée (BestHeistZone), bornée aux zones ; coupé, profil sans le champ ou HeistZoneReference coupé : comme avant.
	local okLive, live = pcall(function(): any
		return (require :: any)(Shared.LiveFeatures)
	end)
	local heist = if type(data) == "table" then data.BestHeistZone else nil
	if okLive and type(live) == "table" and live.On("GiftZoneVanWeekly") and live.On("HeistZoneReference") and type(heist) == "number" and heist == heist then
		return math.clamp(math.floor(heist), 1, #Zones)
	end
	local best = 1
	local items = if type(data) == "table" then data.Items else nil
	if type(items) ~= "table" then
		return best
	end
	for _, entry in items do
		local def = if type(entry) == "table" then Items.ById[entry.Id] else nil
		if def then
			local zone = def.Zone or entry.Zone
			if type(zone) == "number" and Zones[zone] ~= nil and zone > best then
				best = zone
			end
		end
	end
	return best
end

-- a425 (L-325 réponse 2) : zone et rareté du colis qui tombe, par la règle du colis gagné (comme GiveZoneBoxItem).
local function dropFor(player: Player, tier: ArmoredVan.RewardTier, best: number, place: Place, burst: boolean): Drop?
	local ok, zone, rarity = pcall(function(): (number?, string?)
		local z = ZoneBoxOdds.Zone(tier.Rule :: any, best)
		if z == nil then
			return nil, nil
		end
		local drawn = ZoneBoxOdds.Draw(ZoneBoxOdds.Chances(tier.Rule :: any, z), math.random())
		return z, if drawn then drawn.Id else nil
	end)
	if not ok or zone == nil or rarity == nil then
		warnOnce("drop", `colis tombé du fourgon : aucune rareté pour {player.Name} (zone {tostring(best)})`)
		return nil
	end
	return { Player = player, Label = tier.Label, Zone = zone, Rarity = rarity, Burst = burst, Place = place }
end

-- L'objet du colis tout droit dans l'inventaire ; inventaire plein : le colis tombe derrière le fourgon (drops).
local function giveItem(player: Player, place: Place, tier: ArmoredVan.RewardTier, data: any, drops: { Drop }): boolean
	local percent = math.round(place.Share * 100)
	local ok, itemUid, reason, itemId = pcall(function(): (string?, string?, string?)
		local uid, why, id = UnboxService.GiveZoneBoxItem(player, tier.Rule, bestZone(data))
		return uid, why, id
	end)
	if not ok or itemUid == nil or itemId == nil then
		if ok and reason == "InventoryFull" then
			local drop = dropFor(player, tier, bestZone(data), place, false)
			if drop then
				table.insert(drops, drop) -- posé et annoncé après la boucle (placeDrops)
			else
				notify(player, ArmoredVan.Messages.Lost, "Warning")
			end
		else
			warnOnce(`give:{tostring(if ok then reason else itemUid)}`, `colis du fourgon pas donné à {player.Name} ({tostring(if ok then reason else itemUid)})`)
		end
		return false
	end
	local def = Items.ById[itemId]
	local entry = (data :: any).Items[itemUid]
	local rarity = if def then Rarities.ById[def.Rarity] else nil
	local name = if def then Mutations.ItemName(def.DisplayName, if entry then entry.Mutation else nil) else tostring(itemId)
	notify(player, string.format(ArmoredVan.Messages.Reward, place.Rank, percent, tier.Label, if rarity then rarity.DisplayName else "", name), "Success")
	log(`{player.Name} : #{place.Rank} ({percent} %), {tier.Label} : {itemId}`)
	return true
end

local function reward(player: Player, place: Place, drops: { Drop }): boolean
	local tier = place.Tier
	if tier == nil then
		notify(player, ArmoredVan.Messages.TooLittle, "Info")
		return false
	end
	local data = DataService.Get(player)
	if data == nil then
		return false
	end
	-- a509 (L-457) : le colis jaillit du fourgon, à ouvrir sur place (posé et annoncé après la boucle, placeDrops).
	if BURST and heistApi ~= nil then
		local drop = dropFor(player, tier, bestZone(data), place, true)
		if drop then
			table.insert(drops, drop)
			return false
		end
	end
	return giveItem(player, place, tier, data, drops)
end

-- a425 (L-325 réponse 2) : chaque colis qui n'est pas entré dans l'inventaire tombe derrière le fourgon arrêté, côte à
-- côte, sur un rayon d'événement à lui (n'importe qui l'ouvre et prend l'objet). Renvoie le nombre de colis posés.
local function placeDrops(current: Van, drops: { Drop }): number
	if #drops == 0 then
		return 0
	end
	local model = current.Model
	local pivot = model:GetPivot()
	local _, size = model:GetBoundingBox()
	local blast = model:FindFirstChild(BLAST_POINT, true)
	-- a509 : colis qui jaillissent (BURST) sans BlastPoint : du centre du modèle (comme l'explosion).
	local from: Vector3? = if blast and blast:IsA("Attachment")
		then (blast :: Attachment).WorldPosition
		elseif BURST then model:GetBoundingBox().Position
		else nil
	-- Avant vers −Z (LookVector) : l'arrière est de l'autre côté.
	local behind = pivot.Position - pivot.LookVector * (size.Z / 2 + ArmoredVan.DropBehind)
	local offsets = ArmoredVanService.DropOffsets(#drops)
	local addShelf = if heistApi then heistApi.AddEventShelf else nil
	local placed = 0
	for index, drop in drops do
		local point = behind + pivot.RightVector * offsets[index]
		local ground = Vector3.new(point.X, groundY(point, { model }), point.Z)
		local shelf: Model? = nil
		if addShelf then
			local ok, result = pcall(addShelf, {
				Id = `{DROP_PREFIX}{vanCount}_{drop.Player.UserId}`,
				Zone = drop.Zone,
				Spots = { { CFrame = CFrame.new(ground), Rarity = drop.Rarity, From = from } },
				Lifetime = ArmoredVan.DropLifetime,
			})
			shelf = if ok then result else nil
		end
		if shelf and drop.Burst then
			placed += 1
			notify(drop.Player, string.format(ArmoredVan.Messages.Burst, drop.Place.Rank, math.round(drop.Place.Share * 100), drop.Label), "Success")
			log(`{drop.Player.Name} : #{drop.Place.Rank}, {drop.Label} ({drop.Rarity}, zone {drop.Zone}) jailli du fourgon`)
		elseif shelf then
			placed += 1
			notify(drop.Player, string.format(ArmoredVan.Messages.Full, drop.Label), "Warning")
			log(`{drop.Player.Name} : inventaire plein, {drop.Label} ({drop.Rarity}, zone {drop.Zone}) tombé derrière le fourgon`)
		elseif drop.Burst then
			-- a509 : rayon refusé, l'objet va dans l'inventaire comme avant (plein : perdu, le rayon manque).
			local data = DataService.Get(drop.Player)
			local tier = drop.Place.Tier
			local full: { Drop } = {}
			if data and tier and giveItem(drop.Player, drop.Place, tier, data, full) then
				placed += 1
			elseif #full > 0 then
				notify(drop.Player, ArmoredVan.Messages.Lost, "Warning")
			end
			warnOnce("noburst", "StoreHeistService.AddEventShelf refusé : colis du fourgon mis dans l'inventaire")
		else
			notify(drop.Player, ArmoredVan.Messages.Lost, "Warning")
			warnOnce("noshelf", "StoreHeistService.AddEventShelf indisponible ou refusé : colis du fourgon perdu (inventaire plein)")
		end
	end
	return placed
end

-- a516 (V2) : règle d'un colis (Config/Rewards.ZoneBox[nom], celles des colis de zone du camion), nil si absente.
local function v2Rule(name: string): ZoneBoxOdds.Rule?
	local rules = if RewardsConfig then RewardsConfig.ZoneBox else nil
	local rule = if type(rules) == "table" then rules[name] else nil
	return if type(rule) == "table" then rule :: any else nil
end

-- a516 (V2) : rareté d'un colis de règle `rule`, zone de référence `zone` (ZoneBoxOdds, comme dropFor et le camion).
-- a517 : renvoie aussi la zone du colis (étiquette « ZONE N » si plus haute que celle du palier).
local function v2Rarity(rule: ZoneBoxOdds.Rule, zone: number): (string?, number?)
	local ok, rarity, boxZone = pcall(function(): (string?, number?)
		local z = ZoneBoxOdds.Zone(rule, ZoneBoxOdds.EventReference(rule, zone)) -- Cantin 23/12 : palier de zone 6, colis de zone 6
		local drawn = if z then ZoneBoxOdds.Draw(ZoneBoxOdds.Chances(rule, z), math.random()) else nil
		return if drawn then drawn.Id else nil, z
	end)
	if not ok then
		return nil, nil
	end
	return rarity, boxZone
end

-- a516 (V2) : les colis de la zone du palier (V2.Boxes) tombent autour du fourgon sur un seul rayon d'événement, à
-- ouvrir sur place par n'importe qui (au moins V2.MinLuck de chance, objet de la zone du palier), placés comme ceux du
-- camion (TruckEventService.LandingPoint ; absent : en rang derrière le fourgon), même durée au sol que le camion.
local function breakV2(current: Van)
	local step = ArmoredVanService.V2Step(math.min(os.clock() - current.From, ArmoredVan.TravelTime - 1e-3))
	current.Step = math.max(current.Step, step)
	local zone = V2CFG.StepZones[current.Step]
	local model = current.Model
	local pivot = model:GetPivot()
	local _, size = model:GetBoundingBox()
	local blast = model:FindFirstChild(BLAST_POINT, true)
	local from: Vector3 = if blast and blast:IsA("Attachment")
		then (blast :: Attachment).WorldPosition
		else model:GetBoundingBox().Position
	local rarities: { string } = {}
	local boxZones: { [number]: number } = {} -- a517 : zone de chaque colis (même index que rarities)
	for _, entry in (V2CFG.Boxes :: { any }) do -- 17/12 : liste choisie par EventBoxesTop4 (Config/ArmoredVan)
		local rule = v2Rule(entry.Rule)
		if rule == nil then
			warnOnce(`v2rule:{entry.Rule}`, `V2 : règle Config/Rewards.ZoneBox.{entry.Rule} absente : ces colis sont sautés`)
			continue
		end
		for _ = 1, entry.Count do
			local rarity, boxZone = v2Rarity(rule, zone)
			if rarity then
				table.insert(rarities, rarity)
				if boxZone then
					boxZones[#rarities] = boxZone
				end
			else
				warnOnce(`v2rarity:{entry.Rule}:{zone}`, `V2 : aucune rareté pour un colis {entry.Rule} de zone {zone}`)
			end
		end
	end
	local spots: { any } = {}
	local taken: { any } = {}
	local behind = pivot.Position - pivot.LookVector * (size.Z / 2 + ArmoredVan.DropBehind)
	local offsets = ArmoredVanService.DropOffsets(#rarities)
	for index, rarity in rarities do
		local landing: Vector3? = nil
		local api = truckApi
		if api then
			local ok, result = pcall(function(): Vector3
				local width = api.BoxWidth(rarity)
				local point = api.LandingPoint(from, pivot.Position, width, taken)
				table.insert(taken, { Position = point, Width = width })
				return point
			end)
			landing = if ok then result else nil
		end
		if landing == nil then
			local point = behind + pivot.RightVector * offsets[index]
			landing = Vector3.new(point.X, groundY(point, { model }), point.Z)
		end
		table.insert(spots, { CFrame = CFrame.new(landing :: Vector3), Rarity = rarity, From = from, Zone = boxZones[index] })
	end
	local lifetime = if TruckConfig and type(TruckConfig.FlightTime) == "number" and type(TruckConfig.BoxLifetime) == "number"
		then TruckConfig.FlightTime + TruckConfig.BoxLifetime
		else ArmoredVan.DropLifetime
	local addShelf = if heistApi then heistApi.AddEventShelf else nil
	local placed = 0
	if addShelf and #spots > 0 then
		local ok, shelf = pcall(addShelf, {
			Id = `{DROP_PREFIX}{vanCount}`,
			Zone = zone,
			Spots = spots,
			Lifetime = lifetime,
			-- L'objet sort de la zone du palier seulement, comme au camion (les 10 % de zone suivante : retirés, Cantin 27/11). a530 : sauf un colis étiqueté « ZONE N+1 », tiré dans cette zone (StoreHeistService.placeBox).
			NextZoneChance = 0,
			MinLuck = V2CFG.MinLuck,
		})
		if ok and shelf then
			placed = #spots
		else
			warnOnce("v2shelf", "V2 : StoreHeistService.AddEventShelf refusé : le fourgon casse sans colis")
		end
	elseif #spots > 0 then
		warnOnce("v2noshelf", "V2 : StoreHeistService indisponible : le fourgon casse sans colis")
	end
	announce(string.format(V2CFG.Messages.Broken, zone), string.format(V2CFG.Messages.BrokenDetail, placed))
	log(`fourgon V2 cassé au palier {current.Step} (zone {zone}) : {math.round(current.Total)} dégâts, {placed} colis au sol`)
end

local function breakVan(current: Van)
	if current.Done then
		return
	end
	-- a595 (VanClientMotion) : arrêté à sa place vraie, donnée aux clients (PathStop, avant ExplodedAt) puis posée sur le
	-- serveur (une seule réplication) : colis et explosion partent de là.
	if VanMotion and current.BoxOffset then
		local frame = vanFrame(current)
		current.Stopped = frame
		current.Model:SetAttribute(VanMotion.PathStopAttribute, frame)
		current.Model:PivotTo(frame)
	end
	removeVan(current, ArmoredVan.RemoveDelay)
	-- a425 (L-324) : l'explosion se joue chez les clients (ArmoredVanController, comme le camion) ; ici le fourgon est
	-- arrêté (removeVan), sa barre et son contour s'éteignent.
	local model = current.Model
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BillboardGui") and descendant.Name == BAR_NAME then
			(descendant :: BillboardGui).Enabled = false
		elseif descendant:IsA("Highlight") and descendant.Name == OUTLINE_NAME then
			descendant:Destroy() -- éteint, ShelfBoxController le rallumait chez les joueurs proches (25/12)
		end
	end
	model:SetAttribute(EXPLODED_AT_ATTRIBUTE, Workspace:GetServerTimeNow())
	if current.V2 then
		breakV2(current)
		return
	end
	local places = ArmoredVanService.Ranking(current.Damage, current.MaxHP)
	local top: { string } = {}
	local rewarded = 0
	local drops: { Drop } = {}
	for _, place in places do
		local player = Players:GetPlayerByUserId(place.UserId)
		if #top < 3 then
			table.insert(top, current.Names[place.UserId] or "?")
		end
		if player and reward(player, place, drops) then
			rewarded += 1
		end
	end
	rewarded += placeDrops(current, drops)
	announce(string.format(ArmoredVan.Messages.Broken, table.concat(top, ", ")), string.format(ArmoredVan.Messages.BrokenDetail, rewarded))
	log(`fourgon cassé : {#places} casseur(s), {rewarded} colis donné(s)`)
end

checkV2 = function(current: Van)
	if current.Done then
		return
	end
	local elapsed = os.clock() - current.From
	if elapsed >= ArmoredVan.TravelTime then
		return -- il s'échappe (Heartbeat)
	end
	advanceV2(current)
	if current.Refresh then
		current.Refresh()
	end
	if current.Progress >= 1 - 1e-9 then -- a533 : 100 % atteint par ce coup (à l'arrondi près)
		breakVan(current)
	end
end

-- Horaire ---------------------------------------------------------------------------------------------------------

local function dayAllows(): boolean
	if streetOpen() then
		return true
	end
	if NightCycleService.GetPhase() ~= "Day" then
		return false
	end
	if os.clock() - dayStartedAt < ArmoredVan.DawnDelay then
		return false
	end
	return NightCycleService.GetPhaseEndsAt() - Workspace:GetServerTimeNow() >= ArmoredVan.TravelTime
end

-- a425 (L-318 Q1) : un camion de l'événement est-il en jeu ? Note l'heure du dernier vu (pause TruckGap).
local function truckInPlay(): boolean
	for _, truck in CollectionService:GetTagged(TRUCK_TAG) do
		if truck:IsDescendantOf(Workspace) then
			truckSeenAt = os.clock()
			return true
		end
	end
	return false
end

local function step()
	local now = os.time()
	local slot = ArmoredVanService.NextDeparture(now)
	local last = slot - ArmoredVan.Period -- dernier départ à l'horaire, déjà passé
	local roadFree = ArmoredVanService.TruckAllowsVan(truckInPlay(), os.clock() - truckSeenAt)
	if slot - now <= ArmoredVan.WarnBefore and announcedSlot ~= slot then
		announcedSlot = slot
		local untilSlot = math.max(0, slot - now)
		if SPAWN_FIX then
			-- Cantin 13/12 : annonce et bannière seulement pour un départ qui se fera à l'heure.
			local serverNow = Workspace:GetServerTimeNow()
			local phase = NightCycleService.GetPhase()
			if van == nil and roadFree and (streetOpen() or ArmoredVanService.LeavesOnTime(phase, NightCycleService.GetPhaseEndsAt() - serverNow, os.clock() - dayStartedAt, untilSlot)) then
				announce(string.format(ArmoredVan.Messages.Soon, untilSlot), ArmoredVan.Messages.SoonDetail)
				setState("Soon", serverNow + untilSlot)
			end
		else
			announce(string.format(ArmoredVan.Messages.Soon, untilSlot), ArmoredVan.Messages.SoonDetail)
			if van == nil and roadFree and (streetOpen() or NightCycleService.GetPhase() == "Day") then
				setState("Soon", Workspace:GetServerTimeNow() + untilSlot)
			end
		end
	end
	if startedSlot ~= last then
		startedSlot = last
		if van == nil then
			if dayAllows() and roadFree then
				pending = false
				if not callVan(false) then
					setState(nil, nil) -- pas de fourgon (pas de trajet) : la bannière s'éteint
				end
			else
				pending = true
				setState(nil, nil)
				-- Cantin 13/12 (décision n° 11, Features.AdminEventCleanup / AdminEventCleanupDev) : « waits for daylight »
				-- partait aussi de jour. Allumé : AfterNight s'il ne partira qu'après la nuit (nuit, alerte, ou moins de
				-- TravelTime s de jour après l'attente de l'aube), sinon DelayedDawn (juste après l'aube). Coupé : comme avant.
				local delayed = ArmoredVan.Messages.Delayed
				if roadFree and ((Features :: any).AdminEventCleanup == true or ((Features :: any).AdminEventCleanupDev == true and IS_DEV)) then
					local dawnWait = math.max(ArmoredVan.DawnDelay - (os.clock() - dayStartedAt), 0)
					local dayLeft = NightCycleService.GetPhaseEndsAt() - Workspace:GetServerTimeNow()
					delayed = if NightCycleService.GetPhase() == "Day" and dayLeft - dawnWait >= ArmoredVan.TravelTime
						then ArmoredVan.Messages.DelayedDawn
						else ArmoredVan.Messages.AfterNight
				end
				announce(if roadFree then delayed else ArmoredVan.Messages.DelayedTruck)
			end
		end
	elseif pending and van == nil and dayAllows() and roadFree then
		pending = false
		callVan(false)
	end
end

local function onHit(player: Player, windowId: string, _kind: string, _model: Model, damage: number)
	local current = van
	if current == nil or current.WindowId ~= windowId or current.Done then
		return
	end
	if type(damage) == "number" and damage > 0 and damage < math.huge then
		current.Damage[player.UserId] = (current.Damage[player.UserId] or 0) + damage
		current.Names[player.UserId] = player.Name
		if current.V2 then
			current.Total += damage -- a516 : dégâts de tous, cumulés depuis le départ (journal)
			-- a533 : le coup compte en part du seuil du palier où il tombe.
			advanceV2(current)
			local threshold = ArmoredVanService.V2Threshold(V2CFG.StepZones[current.Step])
			current.Progress += damage / math.max(threshold, 1)
			checkV2(current)
		end
	end
end

local function onBroken(info: WindowService.BreakInfo)
	local current = van
	if current and info.WindowId == current.WindowId then
		breakVan(current)
	end
end

local function onPhaseChanged(phase: string, _previous: string)
	if phase == "Day" then
		dayStartedAt = os.clock()
	elseif van ~= nil and not streetOpen() then
		escape(van :: Van) -- alerte ou nuit : le mur ferme le couloir
	end
end

local function onTest()
	local value = Workspace:GetAttribute(TEST_ATTRIBUTE)
	if value == nil then
		return
	end
	Workspace:SetAttribute(TEST_ATTRIBUTE, nil)
	local current = van
	if value == "Break" and current then
		breakVan(current)
	elseif value == "Escape" and current then
		escape(current)
	elseif value == true then
		if current then
			removeVan(current, 0)
		end
		callVan(true)
	end
end

function ArmoredVanService.IsActive(): boolean
	return van ~= nil or Arrival.Waiting ~= nil
end

-- Lot D du 16/12 (L-935 point 13, STOP du panneau admin ; AdminService, Features.AdminFixes1612) : retire tout de suite le fourgon
-- en route, sans rien donner ni annonce. Renvoie vrai si un fourgon était en route.
function ArmoredVanService.Stop(): boolean
	local current = van
	if current == nil then
		local waiting = Arrival.Waiting ~= nil
		if waiting then -- annoncé, pas encore parti
			setState(nil, nil)
			Arrival.Clear()
		end
		return waiting
	end
	removeVan(current, 0)
	log("fourgon arrêté par un admin : rien n'est donné")
	return true
end

function ArmoredVanService.HoldsTruck(): boolean
	if not ENABLED then
		return false
	end
	local now = os.time()
	return ArmoredVanService.BlocksTruck(ArmoredVanService.NextDeparture(now) - now, van ~= nil, pending or Arrival.Waiting ~= nil, os.clock() - vanEndedAt)
end

function ArmoredVanService.Init()
	if not ENABLED then
		return
	end
	WindowService.OnHit(onHit :: any)
	WindowService.OnBroken(onBroken)
	-- a425 (L-325) : rayons d'événement de StoreHeistService (colis tombés), protégé comme dans TruckEventService.
	local module = script.Parent:FindFirstChild("StoreHeistService")
	if module and module:IsA("ModuleScript") then
		local ok, api = pcall(require, module)
		if ok and type(api) == "table" and type((api :: any).AddEventShelf) == "function" then
			heistApi = api :: any
		end
	end
	-- a516 (V2) : placement des colis du camion (TruckEventService), protégé comme StoreHeistService.
	if V2 then
		local truckModule = script.Parent:FindFirstChild("TruckEventService")
		if truckModule and truckModule:IsA("ModuleScript") then
			local ok, api = pcall(require, truckModule)
			if ok and type(api) == "table" and type((api :: any).LandingPoint) == "function" and type((api :: any).BoxWidth) == "function" then
				truckApi = api :: any
			end
		end
	end
	NightCycleService.OnPhaseChanged(onPhaseChanged :: any)
	if Arrival.Safe then
		Arrival.Safe.Init()
	end
end

function ArmoredVanService.Start()
	if not ENABLED then
		print("[ArmoredVanService] casse du siècle coupée (Features.ArmoredVan = false) : aucun fourgon")
		return
	end
	-- Le départ en cours au démarrage du serveur est déjà passé : on attend le suivant.
	startedSlot = ArmoredVanService.NextDeparture(os.time()) - ArmoredVan.Period
	if NightCycleService.GetPhase() == "Day" then
		dayStartedAt = -math.huge
	end
	-- Cantin (13/12, « l'event ne marchait pas ») : le bouton Van de l'admin en ligne (Features.AdminWorldEventsOnline, 11/12)
	-- pose ce même attribut ; il n'était écouté que dans Studio. Un attribut du Workspace ne se pose que côté serveur.
	local features = Features :: any
	if IS_STUDIO or features.AdminWorldEventsOnline == true or (features.AdminWorldEventsOnlineDev == true and IS_DEV) then
		Workspace:GetAttributeChangedSignal(TEST_ATTRIBUTE):Connect(onTest)
	end
	local model = if findAsset(ArmoredVan.Asset) then ArmoredVan.Asset else `{ArmoredVan.Asset} pas encore rangé, repli en blocs`
	print(`[ArmoredVanService] casse du siècle : un fourgon toutes les {ArmoredVan.Period // 60} min à heure fixe, de jour ; {model}`)
	while true do
		task.wait(TICK)
		xpcall(step, function(err: any)
			warn(`[ArmoredVanService] tick : {err}\n{debug.traceback()}`)
		end)
	end
end

return ArmoredVanService
