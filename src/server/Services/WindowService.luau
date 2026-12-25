--!strict
-- WindowService (DEV-014) : PV, régénération, casse et reconstruction des vitrines
-- (Partie 1, sections 5.2, 5.3, 5.4, 6, 7.1, 9.4 et 9.7). Le même code sert aux magasins
-- PNJ et aux parcelles des joueurs (9.3).
--
-- Une vitrine = l'objet `Window` (Part, MeshPart ou Model) d'un modèle taggé `NPCStore` ou
-- `PlayerPlot` (contrat 2.1 et 10.4), posé dans la map : Workspace, hors _INBOX_CLEMENT.
-- Au démarrage, le serveur pose sur cet objet :
--   WindowId (texte)   identifiant stable, renvoyé par le client dans HitWindow :
--                      magasin = nom du modèle (« STORE_Z1_Superette »), parcelle =
--                      « Plot_<PlotIndex> » (suffixe _2, _3… si un nom est en double) ;
--   MaxHP (nombre)     PV max ; 0 = incassable (parcelle libre) ;
--   Broken (booléen)   vitrine cassée, pour les clients qui arrivent ou la voient apparaître.
--
-- Règles :
--   - PV max : magasin PNJ = Zones[Zone].WindowHP (4). Parcelle occupée (attribut
--     OwnerUserId ≠ 0, posé par PlotService, propriétaire présent) : L-163 (a159, décision de Clément du
--     2026-11-14) : ses PV sont des COUPS, GetPlotDoorHits(propriétaire) (PvP.DoorHits = 40 de base, plus
--     Reinforced Door), recalculés à chaque tick, à fraction de PV égale. Chaque coup validé sur une porte
--     de boutique (bot compris) retire 1, quelle que soit la force (ni GetHitDamage ni potion) (Cantin 09/12, Features.DoorBreaker : retire
--     GetDoorDamage(frappeur), Door Breaker 1 à 2, PV décimaux), et la porte
--     compte au plus PvP.DoorMaxHitsPerSecond (8) coups par seconde, tous voleurs confondus (un coup trop
--     tôt est ignoré, sans rien envoyer). Parcelle libre : incassable. Sur une parcelle,
--     cette vitrine est la vitre de la porte (PlotDoor/Window) : la porte n'a pas d'autres PV.
--   - Régénération continue de 3 % des PV max par seconde (5.3, Balance.Window). Porte de boutique (L-163) :
--     seulement quand aucun coup n'y a été compté depuis PvP.DoorRepairDelay (3) s ; un coup l'arrête.
--   - Défenses de la boutique (arbre de compétences, vague 27 ; SkillTreeService remplace les points
--     d'accroche GetPlotDoorHits et GetPlotRegen, plus bas) : coups de la porte d'une parcelle occupée =
--     GetPlotDoorHits(propriétaire) (Reinforced Door), réparation de GetPlotRegen(propriétaire) des PV max par
--     seconde au lieu de Balance.Window.RegenPerSecond (Glass Regen). Lus à chaque tick : un achat compte
--     au tick suivant (0,1 s), à fraction de PV égale. Une erreur ou une valeur invalide (pas un nombre
--     fini > 0 pour les PV, ≥ 0 pour la réparation) reprend la valeur de base.
--   - Chrono de casse, magasins PNJ seulement (Clément, L-074) : le premier coup lance un chrono de
--     Balance.Window.BreakTimer s (8 depuis le 2026-11-14 ; 13 avant), montré dans HeistTimer à chaque joueur qui frappe (même
--     remote que le chrono du braquage, même identifiant que le magasin, avec police = true : c'est le
--     chrono de police, « POLICE IN 8s », Cantin 2026-11-14). Cassée à temps : il disparaît chez ceux qui
--     ont frappé et StoreHeistService lance le chrono « HEIST » de Balance.Heist.Duration s (BreakInfo.ChronoEndsAt
--     reste dans BreakInfo, plus lu par StoreHeistService). Sinon la vitre revient à ses PV max, chrono masqué et message à ceux qui
--     ont frappé. Pas de régénération plus forte en plus : le chrono suffit contre la casse lente.
--     Zone safe (a157, Cantin 2026-11-14 ; Shared/SafeZone) : un frappeur à l'abri perd son chrono (HeistTimer 0, sans
--     message à la fin), et un coup sur une vitrine PNJ depuis la zone safe est refusé.
--   - HitWindow(windowId) (9.4), ignoré si : vitrine inconnue, cassée ou incassable ; vitrine
--     du joueur lui-même ; outil de casse pas en main ; plus de 10 studs entre le joueur et
--     le point le plus proche de la vitre (Balance.Hit.ServerMaxDistance) ; CanBeHit refuse ; joueur attrapé (29/11,
--     règle de Cantin, Features.NoHitWhenCaught ou NoHitWhenCaughtDev dans le jeu DEV, lu à chaque coup) : capture
--     confirmée par le serveur et étourdissement pas fini (GuardService.IsStunned : vigile de jour ou de nuit, policier,
--     conducteur), y compris un coup lancé avant la capture dont le HitWindow arrive après (refus à la réception).
--     Vaut pour toute cible de HitWindow (vitrines PNJ, portes de boutique, cibles d'événement).
--     Cantin 21/12 (Features.WindowHitSmooth) : la distance se juge aussi sur les places du joueur des dernières
--     Balance.Hit.Smooth.RewindSeconds s (vitrine visée au clic, coup parti à l'impact : en courant, il est déjà plus
--     loin) ; trop loin quand même, le coup attend HoldSeconds s que sa place, en retard sur le coup, arrive à portée.
--     Le débit (≤ 5 coups/s depuis le 2026-11-14, Balance.Hit.MaxHitsPerSecond) est déjà limité par Net. Dégâts = ToolService.GetHitDamage (porte de boutique : 1, L-163).
--   - Une vitrine à la fois (Cantin, 06/12 ; Features.OneWindowAtATime, ou OneWindowAtATimeDev dans le jeu DEV et TEST, lu
--     à chaque coup), magasins PNJ seulement : dès le premier coup compté d'un joueur sur la vitrine d'un magasin A, ses
--     coups sur la vitrine d'un AUTRE magasin PNJ sont refusés (aucun dégât, ni WindowHit, ni chrono de casse), avec
--     Balance.Window.OneAtATimeMessage et le temps restant (au plus un message toutes les OneAtATimeNoticeInterval s),
--     tant que la vitrine de A n'est pas cassée et que OneAtATimeDuration (20) s ne sont pas passées depuis son DERNIER
--     coup compté sur A (un nouveau coup sur A repart pour 20 s). Vitrine de A réparée faute de casse à temps (« Too
--     slow ») : le verrou tient jusqu'à 20 s après son dernier coup. Cassée (par lui ou par un autre), reconstruite ou
--     retirée : le verrou tombe, et la règle « un seul braquage à la fois » de StoreHeistService (AddHitGate), appelée
--     avant celle-ci et inchangée, prend le relais pour le casseur. Le verrou tombe aussi à la capture
--     (GuardService.OnCatch) et au départ du joueur ; il reste à la mort et à la réapparition (sinon un reset le
--     contournerait). Par joueur : rien ne change pour les autres. Portes des boutiques des joueurs et cibles
--     d'événement (camion, fourgon) : ni refusées, ni comptées comme vitrine commencée. Coupé : comme avant.
--   - Chaque coup validé, celui qui casse compris : WindowHit(windowId, point de frappe, frappeur,
--     dégâts), non fiable, au frappeur et aux joueurs à moins de Config.Shatter.HitBroadcastRadius
--     studs du point (L-028 a) : chacun voit le creux des coups des autres (ShatterController, L-081) et
--     le chiffre de dégâts de chaque coup (DamageNumberController, DEV-053). Le coup qui casse
--     l'envoie juste avant WindowBroken. Un coup refusé n'envoie rien.
--   - À 0 PV : la vitre est cachée et ne bloque plus (Transparency, CanCollide, CanQuery),
--     Broken = true, WindowBroken(windowId, point d'impact) part à tous ; la casse elle-même
--     (éclats, flash, son) est jouée par les clients (5.4, ShatterController, DEV-016). Les
--     éclats sont ancrés et déplacés par le client, sans collision : aucun groupe de collision
--     n'est nécessaire pour qu'ils ignorent les joueurs.
--   - Reconstruction automatique, PV pleins : 5.3 dit « 20 s après la fermeture », et le
--     rideau tombe à la fin du chrono de 10 s, soit 10 + 20 = 30 s après la casse
--     (Balance.Heist.Duration + Balance.Window.RebuildDelay). Parcelle : même mécanique (6),
--     PvP.StealDuration (10) + 20 s au plus tôt ; vague 33 (Cantin, 2026-11-13) : plus de chrono chez un
--     joueur, et sa porte attend sans limite les points d'attente (AddRebuildGate : PvPService la garde
--     cassée tant qu'un intrus est dedans) ; les vitrines PNJ gardent GATE_MAX_WAIT. Le chrono de casse
--     reste aux magasins PNJ.
--   - WindowHP(windowId, hp, maxHp), non fiable : au plus 10 fois par seconde par vitrine
--     (Balance.Window.HPSyncHz), et seulement si les PV ou les PV max ont changé ; a284 : pendant la seule
--     régénération, au plus Balance.Window.RegenSyncHz fois par seconde, et toujours au retour aux PV pleins.
--     02/12 (audit fps L-561 point 8 ; Features.WindowHPNear, WindowHPNearDev dans le jeu DEV) : allumé, pas à tous,
--     mais aux joueurs à moins de Shatter.HitBroadcastRadius studs de la vitre (le rayon de WindowHit) et à ceux qui
--     la frappent (chrono de casse, porte) ; toutes les HP_CATCHUP_INTERVAL s, un joueur entré dans ce rayon qui a
--     manqué le dernier envoi reçoit les PV actuels.
--
-- Cible d'événement (Kind = "Event" ; camion de l'événement, liaison L-049, TruckEventService) : un
-- modèle ajouté par le code avec AddTarget, frappé par la même chaîne que les vitrines : HitWindow,
-- outil de casse en main, 10 studs au plus du point le plus proche de la boîte du modèle, débit de
-- Net, CanBeHit, dégâts de ToolService.GetHitDamage. Ce qui change pour elle seulement :
--   - PV max fixes (donnés à AddTarget), sans régénération ni reconstruction ;
--   - un seul remote, WindowHit, comme pour une vitrine (chaque coup validé, celui qui casse compris,
--     avec ses dégâts : chiffre flottant, et son du coup joué par TruckController ; DEV-053) ; ni
--     WindowHP ni WindowBroken. Les clients n'y posent aucun effet de verre (WindowController ne
--     relaie à ShatterController que les coups sur ses vitrines). Ses PV sont l'attribut HP du
--     modèle, écrit au tick (10 fois par seconde au plus), lisible aussi par un client qui arrive en
--     cours de route ;
--   - à 0 PV : Broken = true et HP = 0, puis OnBroken (Kind = "Event") ; rien n'est caché ni
--     reconstruit, le service qui l'a ajoutée décide de la suite ;
--   - le modèle porte le tag HitTarget (posé par le code, hors du contrat de la section 2.1) et les
--     attributs WindowId, MaxHP, HP et Broken : HitController la vise comme une vitrine.
-- Les vitrines (magasins PNJ et parcelles) ne changent pas.
--
-- API (serveur) :
--   WindowService.CanBeHit(player, windowId) -> boolean
--       Point d'accroche des protections du jalon M3 (bouclier débutant, immunité après un
--       vol, 6.4) : renvoie true. PvPService le remplace (WindowService.CanBeHit = function…).
--       false ou une erreur = coup ignoré.
--   WindowService.AddHitGate(gate)
--       gate(player, windowId, kind, model) -> boolean, appelé pour chaque coup qui passerait (après
--       CanBeHit, juste avant les dégâts) : false = coup ignoré, sans dégâts, ni WindowHit, ni chrono
--       de casse ; c'est au point d'accroche de prévenir le joueur s'il le faut. Une erreur laisse
--       passer le coup (un avertissement). StoreHeistService s'en sert : un seul braquage à la fois
--       (Cantin, 2026-11-11, L-099 point 3).
--   WindowService.GetPlotDoorHits(owner) -> number      (L-163 ; remplace GetPlotHPMultiplier)
--   WindowService.GetPlotRegen(owner) -> number
--       Points d'accroche des défenses de la boutique de `owner` (voir les règles) : PvP.DoorHits et
--       Balance.Window.RegenPerSecond par défaut. SkillTreeService les remplace (WindowService.X = function…).
--   WindowService.GetDoorDamage(attacker) -> number
--       Cantin 09/12 (Features.DoorBreaker) : dégâts d'un coup compté sur la porte d'une boutique (1 par défaut, comme
--       avant ; Door Breaker 1,2 à 2, posé par SkillTreeService). PV de porte alors décimaux : la porte casse à ≤ 0.
--   WindowService.GetHitDamageMultiplier(player) -> number
--       Point d'accroche des potions (vague 28, L-085 : Strength) : multiplicateur des dégâts d'un coup de
--       `player` (vitrines, parcelles et cibles d'événement), 1 par défaut. PotionService le remplace en gardant
--       celui d'avant. Ne touche ni ToolService.GetHitDamage, ni l'attribut Damage, ni les PV de la vitrine de
--       sa boutique. Une erreur ou une valeur qui n'est pas un nombre fini > 0 compte pour 1.
--   WindowService.GetFreePlotHP(model) -> number
--       Point d'accroche du bot joueur (L-105) : PV max de la porte d'une parcelle libre (OwnerUserId = 0),
--       0 (incassable) par défaut ; BotService le remplace pour la parcelle de son bot.
--   WindowService.TakeOneHit(player, kind, model, share) -> boolean
--       L-817, L-905 : point d'accroche posé par ContextOfferService (false par défaut) ; appelé juste avant les dégâts d'un coup
--       déjà accepté sur une vitrine PNJ ou une porte de boutique qu'il ne casserait pas. true : une casse « d'un coup » payée
--       vient d'être retirée au joueur, ce coup casse. share = part des PV qui restent (0 à 1). Sans yield. Une erreur compte
--       pour false.
--   WindowService.NearestIntact(player, range) -> (string?, Model?, number)
--       L-817, L-905 : genre (« NPC » ou « Plot »), modèle et part des PV de la vitrine intacte et cassable la plus proche de
--       `player`, à `range` studs au plus ; jamais sa boutique ni une cible d'événement.
--   WindowService.WouldRefuse(player, model) -> boolean
--       L-817, L-905 : ses coups sur la vitrine de `model` seraient-ils refusés ici (attrapé, une autre vitrine commencée) ? Sans
--       message. Les autres refus sont à leurs services (CanBeHit, AddHitGate).
--   WindowService.OnHit(listener) -> déconnexion
--       listener(player, windowId, kind, model, damage) après chaque coup validé et compté (celui qui
--       casse compris, cibles d'événement comprises), juste après WindowHit. Pour les caméras de la
--       boutique (SkillTreeService, vague 27).
--   WindowService.OnBroken(listener) -> déconnexion
--       listener(info) à chaque casse ; info = { WindowId, Kind ("NPC" ou "Plot"), Model
--       (le magasin ou la parcelle), Breaker (joueur du dernier coup), ImpactPoint }.
--   WindowService.OnRebuilt(listener) -> déconnexion
--       listener(windowId, model) à chaque reconstruction.
--   WindowService.GetWindowId(model) -> string?
--       Id de la vitrine d'un magasin PNJ ou d'une parcelle.
--   WindowService.IsBroken(windowId) -> boolean
--   WindowService.IsBreaking(model, player) -> boolean
--       Vague 55 (a177) : `player` casse la porte de la parcelle `model` (coup compté il y a au plus
--       PvP.BreakerMemory s, encore à Balance.Hit.ServerMaxDistance + PvP.BreakerMargin studs de la vitre).
--   WindowService.Rebuild(windowId) -> boolean
--       Reconstruit tout de suite (ex. à l'aube, NightCycleService) ; false si la vitrine
--       est inconnue ou déjà intacte.
--   WindowService.AddTarget(model, maxHP, box?) -> string?
--       a595 (L-561) : `box` facultatif, () -> (CFrame, Vector3) : la boîte frappée à la place de GetBoundingBox du
--       modèle (fourgon blindé animé chez les clients : sa place vraie vient du temps et du chemin).
--       Ajoute la cible d'événement `model` (voir plus haut), PV pleins ; renvoie son id (le nom du
--       modèle, suffixe _2… s'il est pris). nil, avec un avertissement, si le modèle n'est pas dans
--       le Workspace, s'il est déjà une cible ou une vitrine, ou si maxHP n'est pas un nombre > 0.
--       Retirée toute seule quand le modèle quitte le Workspace (Destroy compris).
--   WindowService.RemoveTarget(windowId) -> boolean
--       Retire une cible d'événement : plus aucun coup, tag HitTarget retiré (les attributs restent).
--       false si `windowId` n'est pas une cible d'événement enregistrée.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Balance = require(Shared.Config.Balance)
local PvP = require(Shared.Config.PvP)
local Shatter = require(Shared.Config.Shatter)
local Zones = require(Shared.Config.Zones)
local Attributes = require(Shared.Contract.Attributes)
local Net = require(Shared.Net.Net)
local SafeZone = require(Shared.SafeZone)

local ToolService = require(script.Parent.ToolService)

-- 29/11 (règle de Cantin) : Features.NoHitWhenCaught / NoHitWhenCaughtDev et Config/ProductIds.IsDev ; absents (faux arbres
-- des bancs plus anciens) : coupé, comme avant.
local function optionalConfig(name: string): any
	local module = Shared.Config:FindFirstChild(name)
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok then result else nil
end
local Features: any = optionalConfig("Features")
local ProductIds: any = optionalConfig("ProductIds")
-- Cantin 11/12 (Features.RefusedHitNoFx / …Dev) : Shared/RefusedHit, pour publier la vitrine commencée (voir
-- publishStarted) ; absent (faux arbre d'un banc) : rien n'est publié.
local RefusedHit: any = (function(): any
	local module = Shared:FindFirstChild("RefusedHit")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
-- Cantin 24/12 (Features.WeaponOfferOnFail) : Shared/MomentOffer ; absent (faux arbre d'un banc) : rien, comme avant.
local MomentOffer: any = (function(): any
	local module = Shared:FindFirstChild("MomentOffer")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

-- Cantin 21/12 : Features.WindowHitSmooth (ou …Dev en DEV et TEST), lu à chaque coup ; Config absent (faux arbres) : coupé.
local HitSmooth: any = (Balance.Hit :: any).Smooth
local function hitSmooth(): boolean
	local features = Features
	if features == nil or HitSmooth == nil then
		return false
	end
	return features.WindowHitSmooth == true
		or (features.WindowHitSmoothDev == true and ProductIds ~= nil and ProductIds.IsDev == true)
end

export type WindowKind = "NPC" | "Plot" | "Event"

export type BreakInfo = {
	WindowId: string,
	Kind: WindowKind,
	Model: Model,
	Breaker: Player,
	ImpactPoint: Vector3,
	-- Magasin PNJ (L-118 point 9) : fin du chrono lancé au premier coup (heure serveur), qui continue après
	-- la casse ; nil pour une parcelle ou une cible d'événement.
	ChronoEndsAt: number?,
}

type BrokenListener = (info: BreakInfo) -> ()
type HitListener = (player: Player, windowId: string, kind: WindowKind, model: Model, damage: number) -> ()
type RebuiltListener = (windowId: string, model: Model) -> ()

type SavedPart = { CanCollide: boolean, CanQuery: boolean, Transparency: number }

type Window = {
	Id: string,
	Kind: WindowKind,
	Model: Model, -- le magasin PNJ ou la parcelle
	Object: Instance, -- l'objet nommé Window (BasePart ou Model)
	Parts: { BasePart }, -- ses pièces
	Saved: { [BasePart]: SavedPart }, -- leur état d'avant la casse
	SavedGlints: { [Decal]: number }, -- L-869 (Features.WindowGlintsHide) : Transparency d'avant la casse des Decal FX_WindowGlints
	Zone: number, -- magasin PNJ ; 0 pour une parcelle
	OwnerUserId: number, -- parcelle ; 0 = libre
	HP: number,
	MaxHP: number, -- 0 = incassable
	FixedMaxHP: number, -- cible d'événement : PV max donnés à AddTarget ; 0 pour une vitrine
	Broken: boolean,
	Dirty: boolean, -- PV à envoyer au prochain tick
	RebuildToken: number, -- change à chaque casse ou reconstruction : périme l'ancien délai
	Connections: { RBXScriptConnection },
	BreakEndsAt: number?, -- chrono de casse (L-074) : GetServerTimeNow() de la fin ; nil = pas lancé
	Hitters: { [Player]: boolean }?, -- joueurs qui voient ce chrono (ceux qui ont frappé)
	DoorTokens: number?, -- porte de boutique (L-163) : jetons du plafond de coups par seconde
	DoorTokensAt: number?, -- os.clock() de leur dernier calcul
	LastDoorHitAt: number?, -- os.clock() du dernier coup compté sur la porte (réparation après PvP.DoorRepairDelay)
	DoorHitters: { [Player]: number }?, -- a177 : os.clock() du dernier coup compté de chaque frappeur (IsBreaking)
	SentAt: number?, -- a284 : os.clock() du dernier WindowHP envoyé (régénération à Balance.Window.RegenSyncHz)
	Box: (() -> (CFrame, Vector3))?, -- a595 : cible d'événement dont la boîte vient de son service (AddTarget)
	HPVersion: number?, -- 02/12 (Features.WindowHPNear) : numéro du dernier WindowHP envoyé ; nil : jamais
}

-- Modèles qui portent une vitrine (contrat 2.1, Contract/Tags).
local WATCHED: { { Tag: string, Kind: WindowKind } } = {
	{ Tag = "NPCStore", Kind = "NPC" },
	{ Tag = "PlayerPlot", Kind = "Plot" },
}
local WINDOW_NAME = "Window" -- enfant obligatoire (10.4)
-- Livraisons de Clément pas encore posées dans la map (2.1) : comme le ContractChecker,
-- on ne les compte pas (ni les modèles rangés hors du Workspace, dans Assets).
local INBOX_NAME = "_INBOX_CLEMENT"
local OWNER_ATTRIBUTE = "OwnerUserId" -- posé par PlotService sur la parcelle
local PLOT_INDEX_ATTRIBUTE = "PlotIndex" -- posé sur la parcelle (greybox, L-015)
-- Posés ici sur l'objet Window, lus par les clients (mêmes noms dans HitController).
local WINDOW_ID_ATTRIBUTE = "WindowId"
local MAX_HP_ATTRIBUTE = "MaxHP"
local BROKEN_ATTRIBUTE = "Broken"
-- Cible d'événement seulement (mêmes noms dans HitController et TruckController).
local HP_ATTRIBUTE = "HP"
local HIT_TARGET_TAG = "HitTarget"
-- Longueur max d'un id accepté par Net (Definitions, windowId) ; 4 de marge pour « _n ».
local MAX_ID_LENGTH = 64

local SYNC_INTERVAL = 1 / Balance.Window.HPSyncHz
-- a284 (audit a271 point 7) : régénération seule envoyée au plus RegenSyncHz fois par seconde.
-- Absent (faux arbres des bancs plus anciens) : HPSyncHz, comme avant.
-- Moins un demi-tick : les ticks (task.wait) ne tombent pas pile, un envoi ne saute jamais un tick de trop.
local REGEN_SYNC_INTERVAL = 1 / ((Balance.Window :: any).RegenSyncHz or Balance.Window.HPSyncHz) - SYNC_INTERVAL / 2
-- Porte de boutique (L-163) : jetons au plus du plafond de coups par seconde (V0 : 2, un coup d'avance au plus).
local DOOR_BURST = 2
-- Cantin 09/12 (Door Breaker) : reste d'arrondi des PV décimaux d'une porte compté comme 0 (bien sous un coup de 1).
local DOOR_EPSILON = 1e-6
local IS_STUDIO = RunService:IsStudio()
-- Chrono de casse (L-074) : message quand la vitre se répare faute d'être cassée à temps. V0, en anglais (L-036).
local BREAK_TOO_SLOW = "Too slow! The glass repaired itself. Hit harder!"

local WindowService = {}
WindowService._Hit = nil :: any -- posé plus bas, avec onHitWindow
WindowService._Occupied = nil :: any -- L-616 : posé plus bas, avec AddOccupiedCheck
-- Cantin 22/12 (« à chaque réparation de vitrine, les ouvriers », boutiques comprises ; Features.WindowRepairWorkers) :
-- heure serveur du début des ouvriers dans l'attribut WindowRepairAt du magasin ou de la parcelle, lue par
-- WindowRepairController (visuel seul). La vitre garde son heure : une réparation prévue est annoncée Lead s avant
-- (breakWindow ; StoreHeistService.RegenSchedule pour les 10 s des magasins PNJ), les autres (capture, verrou, aube) quand
-- elles se font, sauf si les ouvriers viennent de travailler ; une casse retire l'attribut. Coupé : rien n'est écrit ici.
-- L-1050 point 4 (Clément 25/12 ; Features.RepairWhenEmpty) : boutique d'un joueur ou du bot, voir repairOnceEmpty.
WindowService.Workers = (function(): any
	local ok, live = pcall(function(): any
		return require(Shared:FindFirstChild("LiveFeatures") :: any) :: any
	end)
	local config = optionalConfig("StoreSmash")
	return {
		Attribute = "WindowRepairAt",
		Lead = if type(config) == "table" then config.RepairSeconds else 5, -- durée de la scène de Clément
		On = function(): boolean
			return ok and type(live) == "table" and live.On("WindowRepairWorkers") == true
		end,
		EmptyFirst = function(): boolean
			return ok and type(live) == "table" and live.On("RepairWhenEmpty") == true
		end,
	}
end)()

-- Point d'accroche (RepairWhenEmpty) : plus aucun intrus dans la boutique `model` ? Remplacé par PvPService. Sans yield.
function WindowService.ShopEmpty(_model: Model): boolean
	return true
end

local windows: { [string]: Window } = {}
local byModel: { [Instance]: Window } = {}
local brokenListeners: { BrokenListener } = {}
local hitListeners: { HitListener } = {}
local modifierWarned: { [string]: boolean } = {}
local rebuiltListeners: { RebuiltListener } = {}
local lastRefusal: { [Player]: number } = {}
local canBeHitWarned = false
-- Points d'accroche de chaque coup (voir AddHitGate).
type HitGate = (player: Player, windowId: string, kind: WindowKind, model: Model) -> boolean
local hitGates: { HitGate } = {}
local hitGateWarned = false

function WindowService.CanBeHit(_player: Player, _windowId: string): boolean
	return true
end

-- Points d'accroche des défenses de la boutique (voir l'en-tête) : valeurs de base.
function WindowService.GetPlotDoorHits(_owner: Player): number
	return PvP.DoorHits
end

function WindowService.GetPlotRegen(_owner: Player): number
	return Balance.Window.RegenPerSecond
end

function WindowService.GetHitDamageMultiplier(_player: Player): number
	return 1
end

-- Cantin 09/12 (Features.DoorBreaker) : dégâts d'un coup compté de `attacker` sur la porte d'une boutique (joueur ou bot) ;
-- 1 par défaut, comme avant. SkillTreeService le remplace (Door Breaker : 1,2 à 2).
function WindowService.GetDoorDamage(_attacker: Player): number
	return 1
end

-- L-817, L-905 : voir l'en-tête.
function WindowService.TakeOneHit(_player: Player, _kind: string, _model: Model, _share: number): boolean
	return false
end

-- Point d'accroche du bot joueur (L-105) : PV max de la porte d'une parcelle sans propriétaire joueur
-- (OwnerUserId = 0) ; 0 = incassable, par défaut. BotService le remplace pour la parcelle de son bot. Lu à
-- chaque tick, régénération de base ; une erreur ou une valeur invalide compte pour 0.
function WindowService.GetFreePlotHP(_model: Model): number
	return 0
end

-- Valeur d'un point d'accroche : un nombre fini ≥ 0 (> 0 si `strict`), sinon `base` (une erreur :
-- un avertissement, une fois par point d'accroche).
local function modifier(label: string, fn: (Player) -> number, owner: Player, base: number, strict: boolean): number
	local ok, value = pcall(fn, owner)
	if not ok then
		if not modifierWarned[label] then
			modifierWarned[label] = true
			warn(`[WindowService] {label} : erreur ({value}), valeur de base gardée`)
		end
		return base
	end
	if type(value) ~= "number" or value ~= value or value == math.huge or value < 0 or (strict and value == 0) then
		return base
	end
	return value
end

-- PV max de la porte d'une parcelle libre (GetFreePlotHP) : un nombre fini ≥ 0, sinon 0.
local function freePlotHP(model: Model): number
	local ok, value = pcall(WindowService.GetFreePlotHP, model)
	if not ok or type(value) ~= "number" or value ~= value or value == math.huge or value < 0 then
		return 0
	end
	return value
end

-- Renvoie une fonction qui retire `listener` de `list`.
local function subscribe<T>(list: { T }, listener: T): () -> ()
	table.insert(list, listener)
	return function()
		local index = table.find(list, listener)
		if index then
			table.remove(list, index)
		end
	end
end

-- Coup refusé pour une raison anormale : signalé en Studio seulement (aide au test), au plus
-- une ligne par seconde et par joueur.
local function refuse(player: Player, windowId: string, reason: string)
	if not IS_STUDIO then
		return
	end
	local now = os.clock()
	if now - (lastRefusal[player] or -math.huge) < 1 then
		return
	end
	lastRefusal[player] = now
	warn(`[WindowService] coup de {player.Name} sur « {windowId} » ignoré : {reason}`)
end

local function windowBox(window: Window): (CFrame, Vector3)
	local object = window.Object
	local box = window.Box
	if box then
		return box()
	end
	if object:IsA("BasePart") then
		return object.CFrame, object.Size
	end
	return (object :: Model):GetBoundingBox()
end

-- Point de la boîte (cf, size) le plus proche de `point`.
local function closestPoint(cf: CFrame, size: Vector3, point: Vector3): Vector3
	local p = cf:PointToObjectSpace(point)
	local h = size / 2
	return (cf:PointToWorldSpace(
		Vector3.new(math.clamp(p.X, -h.X, h.X), math.clamp(p.Y, -h.Y, h.Y), math.clamp(p.Z, -h.Z, h.Z))
	)) -- parenthèses : une seule valeur (PointToWorldSpace est déclarée variadique)
end

local function computeMaxHP(window: Window): number
	if window.Kind == "Event" then
		return window.FixedMaxHP
	end
	if window.Kind == "NPC" then
		return math.max(1, math.round(Zones[window.Zone].WindowHP * (Workspace:GetAttribute("LiveEventWindowHealth") :: number? or 1))) -- a167 : EventService
	end
	if window.OwnerUserId == 0 then
		return freePlotHP(window.Model) -- 0 (incassable), sauf la boutique du bot joueur (L-105)
	end
	local owner = Players:GetPlayerByUserId(window.OwnerUserId)
	if owner == nil then
		return 0
	end
	-- L-163 (a159) : PV d'une porte = nombre de coups, sans lien avec le niveau de la boutique ni la force.
	return math.max(1, math.floor(modifier("GetPlotDoorHits", WindowService.GetPlotDoorHits, owner, PvP.DoorHits, true)))
end

-- Part des PV max réparée par seconde (5.3) ; parcelle occupée : celle de son propriétaire (Glass Regen).
local function regenRate(window: Window): number
	local base = Balance.Window.RegenPerSecond
	if window.Kind ~= "Plot" or window.OwnerUserId == 0 then
		return base
	end
	local owner = Players:GetPlayerByUserId(window.OwnerUserId)
	if owner == nil then
		return base
	end
	return modifier("GetPlotRegen", WindowService.GetPlotRegen, owner, base, false)
end

-- Nouveaux PV max, même fraction de PV (une vitrine pleine reste pleine).
local function setMaxHP(window: Window, maxHP: number)
	if maxHP == window.MaxHP then
		return
	end
	if not window.Broken then
		window.HP = if window.MaxHP > 0 then window.HP / window.MaxHP * maxHP else maxHP
	end
	window.MaxHP = maxHP
	window.Dirty = true
	window.Object:SetAttribute(MAX_HP_ATTRIBUTE, maxHP)
end

-- PV max recalculés, PV pleins.
local function refill(window: Window)
	window.MaxHP = computeMaxHP(window)
	window.HP = window.MaxHP
	window.Dirty = true
	window.Object:SetAttribute(MAX_HP_ATTRIBUTE, window.MaxHP)
end

-- L-869 (Clément 13/12, VFX-010) : Decal de reflets FX_WindowGlints (Config/Shatter.GlintsDecal) cachés avec la vitre.
-- Features.WindowGlintsHide, ou WindowGlintsHideDev dans le jeu DEV, lu à chaque casse ; coupé : les reflets restent, comme avant.
local function glintsHide(): boolean
	local features = Features
	if features == nil then
		return false
	end
	return features.WindowGlintsHide == true
		or (features.WindowGlintsHideDev == true and ProductIds ~= nil and ProductIds.IsDev == true)
end

local function hideGlass(window: Window)
	local glints = glintsHide()
	for _, part in window.Parts do
		window.Saved[part] = { CanCollide = part.CanCollide, CanQuery = part.CanQuery, Transparency = part.Transparency }
		part.CanCollide = false
		part.CanQuery = false
		part.Transparency = 1
		if glints then
			for _, child in part:GetChildren() do
				if child.Name == Shatter.GlintsDecal and child:IsA("Decal") then
					window.SavedGlints[child] = child.Transparency
					child.Transparency = 1
				end
			end
		end
	end
end

local function restoreGlass(window: Window)
	for part, saved in window.Saved do
		part.CanCollide = saved.CanCollide
		part.CanQuery = saved.CanQuery
		part.Transparency = saved.Transparency
	end
	table.clear(window.Saved)
	-- L-869 : valeur d'avant la casse (remise même si l'interrupteur a été coupé entre-temps).
	for decal, transparency in window.SavedGlints do
		decal.Transparency = transparency
	end
	table.clear(window.SavedGlints)
end

-- Réparation faite maintenant : ouvriers tout de suite, sauf s'ils travaillent déjà ou viennent de finir (1 s de marge).
local function announceRepair(window: Window)
	local workers = WindowService.Workers
	if window.Kind == "Event" or not workers.On() then
		return
	end
	local now = Workspace:GetServerTimeNow()
	local at = window.Model:GetAttribute(workers.Attribute)
	if type(at) ~= "number" or at > now or now >= at + workers.Lead + 1 then
		window.Model:SetAttribute(workers.Attribute, now)
	end
end

local function rebuild(window: Window): boolean
	if not window.Broken then
		return false
	end
	-- RepairWhenEmpty : porte refermée d'un coup (verrou) sur des voleurs encore dedans : pas d'ouvriers.
	if window.Kind ~= "Plot" or not WindowService.Workers.EmptyFirst() or WindowService.ShopEmpty(window.Model) then
		announceRepair(window)
	end
	window.Broken = false
	window.RebuildToken += 1
	restoreGlass(window)
	refill(window)
	window.Object:SetAttribute(BROKEN_ATTRIBUTE, false)
	for _, listener in table.clone(rebuiltListeners) do
		task.spawn(listener, window.Id, window.Model)
	end
	return true
end

-- Points d'attente avant la reconstruction automatique d'une vitrine (voir AddRebuildGate). V0
-- proposés, absents du doc : contrôle toutes les 0,25 s, 60 s d'attente en plus au plus.
type RebuildGate = (windowId: string, model: Model?) -> boolean
local rebuildGates: { RebuildGate } = {}
local GATE_POLL = 0.25
local GATE_MAX_WAIT = 60

local function gatesOpen(window: Window): boolean
	for _, gate in rebuildGates do
		local ok, open = pcall(gate, window.Id, window.Model)
		if ok and open == false then
			return false
		end
	end
	return true
end

local function rebuildDelay(window: Window): number
	local openFor = if window.Kind == "NPC" then Balance.Heist.Duration else PvP.StealDuration
	return openFor + Balance.Window.RebuildDelay
end

-- L-1050 point 4 (Clément 25/12 : « la réparation ne commence que quand la boutique est vidée de tous les voleurs » ;
-- RepairWhenEmpty) : porte de boutique. Au plus tôt à l'heure d'avant, les ouvriers commencent quand plus aucun intrus n'est
-- dedans, et la porte revient quand ils ont fini ; quelqu'un entre pendant ce temps : ils s'arrêtent, et tout recommence.
-- Garde-fou (joueur immobile dedans) : EMPTY_MAX_WAIT s après l'heure prévue, la réparation se fait quand même, avec les points
-- d'attente d'avant (PvPService.rebuildGate) : la porte ne se referme sur quelqu'un que si la vitre le laisse sortir à pied.
local EMPTY_MAX_WAIT = 60 -- s, V0

local function repairOnceEmpty(window: Window, token: number)
	local workers = WindowService.Workers
	local lead = if workers.On() then workers.Lead else 0
	task.wait(math.max(rebuildDelay(window) - lead, 0))
	local limit = os.clock() + EMPTY_MAX_WAIT
	local function mine(): boolean
		return window.RebuildToken == token and windows[window.Id] == window
	end
	local function free(): boolean
		return gatesOpen(window) and (os.clock() >= limit or WindowService.ShopEmpty(window.Model))
	end
	while mine() do
		if not free() then
			task.wait(GATE_POLL)
			continue
		end
		announceRepair(window)
		local ends = os.clock() + lead
		while mine() and os.clock() < ends and free() do
			task.wait(math.min(GATE_POLL, ends - os.clock()))
		end
		if not mine() then
			return
		elseif os.clock() >= ends and free() then
			rebuild(window)
			return
		elseif workers.On() then
			window.Model:SetAttribute(workers.Attribute, nil) -- un voleur est entré : les ouvriers s'en vont
		end
	end
end

-- Prévient les écouteurs d'OnBroken.
local function emitBroken(window: Window, breaker: Player, impactPoint: Vector3, chronoEndsAt: number?)
	local info: BreakInfo = {
		WindowId = window.Id,
		Kind = window.Kind,
		Model = window.Model,
		Breaker = breaker,
		ImpactPoint = impactPoint,
		ChronoEndsAt = chronoEndsAt,
	}
	table.freeze(info :: any) -- gelée sur place ; :: any : le nouveau solveur bute sur le type générique de table.freeze
	for _, listener in table.clone(brokenListeners) do
		task.spawn(listener, info)
	end
end

local function breakWindow(window: Window, breaker: Player, impactPoint: Vector3)
	-- Cassée à temps : le chrono lancé au premier coup continue, c'est celui du vigile (L-118 point 9) ;
	-- cassée d'un seul coup : il part maintenant.
	local chronoEndsAt = if window.Kind == "NPC"
		then window.BreakEndsAt or Workspace:GetServerTimeNow() + Balance.Window.BreakTimer
		else nil
	local hitters = window.Hitters
	window.BreakEndsAt = nil
	window.Hitters = nil
	window.Broken = true
	window.HP = 0
	window.Dirty = true
	window.RebuildToken += 1
	local token = window.RebuildToken
	hideGlass(window)
	window.Object:SetAttribute(BROKEN_ATTRIBUTE, true)
	Net.Server.WindowBroken:FireAll(window.Id, impactPoint, breaker) -- breaker : L-988, Cantin 22/12
	local workers = WindowService.Workers
	if workers.On() then
		window.Model:SetAttribute(workers.Attribute, nil) -- recassée pendant la réparation : les ouvriers s'arrêtent
	end
	local emptyFirst = window.Kind == "Plot" and workers.EmptyFirst()
	if emptyFirst then
		task.spawn(repairOnceEmpty, window, token)
	elseif workers.On() then
		task.delay(math.max(rebuildDelay(window) - workers.Lead, 0), function()
			if window.RebuildToken == token and windows[window.Id] == window and gatesOpen(window) then
				announceRepair(window)
			end
		end)
	end
	task.delay(rebuildDelay(window), function()
		if emptyFirst then
			return
		end
		-- Points d'attente (AddRebuildGate) : le magasin ne se rouvre pas tant que ses vigiles ne
		-- sont pas rentrés (GuardService). Au plus GATE_MAX_WAIT s d'attente en plus, par sécurité.
		local waited = 0
		-- Vague 33 : une porte de boutique attend sans limite (PvPService : tant qu'un intrus est dedans).
		-- L-616 (braquage sous surveillance) : tant qu'un intrus est dedans (AddOccupiedCheck), pas de reconstruction forcée.
		while
			window.RebuildToken == token
			and windows[window.Id] == window
			and (window.Kind == "Plot" or waited < GATE_MAX_WAIT or WindowService._Occupied(window))
			and not gatesOpen(window)
		do
			task.wait(GATE_POLL)
			waited += GATE_POLL
		end
		if window.RebuildToken == token and windows[window.Id] == window then
			rebuild(window)
		end
	end)
	-- Vague 40 (Cantin, 2026-11-14) : cassée à temps, le chrono de police disparaît chez ceux qui ont frappé ;
	-- StoreHeistService (OnBroken, juste après, même remote et même identifiant) montre le chrono « HEIST ».
	if hitters then
		for hitter in hitters do
			if hitter.Parent == Players then
				Net.Server.HeistTimer:Fire(hitter, window.Id, 0)
			end
		end
	end
	emitBroken(window, breaker, impactPoint, chronoEndsAt)
end

-- Cible d'événement à 0 PV : ni verre caché, ni remote, ni reconstruction (voir l'en-tête).
local function breakTarget(window: Window, breaker: Player, impactPoint: Vector3)
	window.Broken = true
	window.HP = 0
	window.Dirty = false
	window.RebuildToken += 1
	window.Object:SetAttribute(HP_ATTRIBUTE, 0)
	window.Object:SetAttribute(BROKEN_ATTRIBUTE, true)
	emitBroken(window, breaker, impactPoint)
end

-- Coup validé (celui qui casse compris) : WindowHit au frappeur (écho de son coup, au point
-- calculé ici, et son chiffre de dégâts) et aux joueurs proches du point de frappe (L-028 a,
-- DEV-053). Un joueur sans personnage ne reçoit rien, sauf le frappeur.
local function broadcastHit(window: Window, hitter: Player, point: Vector3, damage: number)
	for _, other in Players:GetPlayers() do
		if other ~= hitter then
			local character = other.Character
			local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
			if root == nil or not root:IsA("BasePart") then
				continue
			end
			if ((root :: BasePart).Position - point).Magnitude > Shatter.HitBroadcastRadius then
				continue
			end
		end
		Net.Server.WindowHit:Fire(other, window.Id, point, hitter, damage)
	end
end

local function canBeHit(player: Player, windowId: string): boolean
	local ok, allowed = pcall(WindowService.CanBeHit, player, windowId)
	if ok then
		return allowed == true
	end
	if not canBeHitWarned then
		canBeHitWarned = true
		warn(`[WindowService] CanBeHit : erreur ({allowed}), coups ignorés tant qu'elle se produit`)
	end
	return false
end

-- 29/11 : la règle « attrapé, plus de dégâts » allumée (Features.NoHitWhenCaught, ou NoHitWhenCaughtDev dans le jeu DEV).
local function noHitWhenCaught(): boolean
	local features = Features
	if features == nil then
		return false
	end
	return features.NoHitWhenCaught == true
		or (features.NoHitWhenCaughtDev == true and ProductIds ~= nil and ProductIds.IsDev == true)
end

-- GuardService, cherché au premier coup (il requiert WindowService : pas de require au chargement) ; false = absent.
local guardService: any = nil
local function findGuardService(): any
	if guardService == nil then
		local parent = script.Parent
		local module = if parent then parent:FindFirstChild("GuardService") else nil
		local ok, result = false, nil
		if module and module:IsA("ModuleScript") then
			ok, result = pcall(require, module :: any)
		end
		guardService = if ok and type(result) == "table" then result else false
	end
	return guardService
end

-- 29/11 : `player` attrapé (capture confirmée par le serveur, étourdissement pas fini : GuardService.IsStunned), règle
-- allumée. GuardService absent ou en erreur : false (le coup passe, comme avant).
local function caught(player: Player): boolean
	if not noHitWhenCaught() then
		return false
	end
	local service = findGuardService()
	local fn = if service then service.IsStunned else nil
	if type(fn) ~= "function" then
		return false
	end
	local ok, value = pcall(fn, player)
	return ok and value == true
end

-- Points d'accroche (AddHitGate) : false si l'un refuse le coup ; une erreur le laisse passer.
local function gatesAllow(player: Player, window: Window): boolean
	for _, gate in hitGates do
		local ok, allowed = pcall(gate, player, window.Id, window.Kind, window.Model)
		if not ok then
			if not hitGateWarned then
				hitGateWarned = true
				warn(`[WindowService] AddHitGate : erreur ({allowed}), coup laissé passer`)
			end
		elseif allowed == false then
			return false
		end
	end
	return true
end

-- Une vitrine à la fois (règle de Cantin, 06/12) allumée : Features.OneWindowAtATime, ou OneWindowAtATimeDev dans le jeu
-- DEV et TEST ; lu à chaque coup. Coupé : rien n'est noté ni refusé, comme avant.
local function oneWindowAtATime(): boolean
	local features = Features
	if features == nil then
		return false
	end
	return features.OneWindowAtATime == true
		or (features.OneWindowAtATimeDev == true and ProductIds ~= nil and ProductIds.IsDev == true)
end

-- [joueur] = la vitrine de magasin PNJ qu'il a commencée : l'heure (os.clock()) de son dernier coup compté sur elle, et
-- le RebuildToken de la vitre à ce coup (il change à la casse, à la reconstruction et au retrait de la vitrine : le
-- verrou tombe alors de lui-même). Une seule par joueur : tant qu'elle tient, il n'en commence aucune autre.
type Started = { Window: Window, Token: number, At: number }
local started: { [Player]: Started } = {}
local startedNoticeAt: { [Player]: number } = {}
local startedCatchHooked = false

-- Cantin 11/12 (Features.RefusedHitNoFx / …Dev, Shared/RefusedHit) : la vitrine commencée de `player` (WindowId) et l'heure
-- serveur où son verrou tombe (OneAtATimeDuration s après ce coup), publiées sur le Player : son client sait d'avance
-- qu'un coup sur une autre vitrine PNJ sera refusé et n'en joue pas l'impact. `window` nil (capture, casse de la vitrine)
-- ou interrupteur coupé : attributs retirés. Le verrou lui-même reste celui de `started`, inchangé.
local function publishStarted(player: Player, window: Window?)
	local api = RefusedHit
	if api == nil then
		return
	end
	local on = window ~= nil and api.on() == true
	pcall(function()
		player:SetAttribute(api.StartedWindowAttribute, if on and window then window.Id else nil)
		player:SetAttribute(
			api.StartedUntilAttribute,
			if on then Workspace:GetServerTimeNow() + Balance.Window.OneAtATimeDuration else nil
		)
	end)
end

-- Coup compté de `player` sur la vitrine de magasin PNJ `window`, encore debout après ce coup : elle devient (ou reste)
-- sa vitrine commencée, pour Balance.Window.OneAtATimeDuration s de plus. Au premier coup noté, branche la capture
-- (GuardService.OnCatch : vigile de jour ou de nuit, policier, conducteur) : attrapé, le verrou tombe. GuardService
-- absent : rien.
local function noteStarted(player: Player, window: Window)
	if not oneWindowAtATime() then
		return
	end
	if not startedCatchHooked then
		startedCatchHooked = true
		local service = findGuardService()
		local onCatch = if service then service.OnCatch else nil
		if type(onCatch) == "function" then
			pcall(onCatch, function(caughtPlayer: Player)
				started[caughtPlayer] = nil
				publishStarted(caughtPlayer, nil) -- Cantin 11/12
			end)
		end
		-- Cantin 11/12 : vitrine commencée cassée (par lui ou un autre) : le verrou tombe (RebuildToken), l'attribut aussi.
		subscribe(brokenListeners, function(info: BreakInfo)
			for other, entry in started do
				if entry.Window.Id == info.WindowId then
					publishStarted(other, nil)
				end
			end
		end)
	end
	started[player] = { Window = window, Token = window.RebuildToken, At = os.clock() }
	publishStarted(player, window) -- Cantin 11/12
end

-- `player` frappe la vitrine de magasin PNJ `window` alors qu'il en a commencé une autre, ni cassée ni laissée depuis
-- OneAtATimeDuration s : true = coup refusé, avec le message et le temps restant (au plus un message toutes les
-- OneAtATimeNoticeInterval s). Cassée : c'est la règle « un seul braquage à la fois » de StoreHeistService qui joue.
local function startedElsewhere(player: Player, window: Window, quiet: boolean?): boolean
	local entry = started[player]
	if entry == nil or entry.Window == window or not oneWindowAtATime() then
		return false
	end
	local now = os.clock()
	local left = Balance.Window.OneAtATimeDuration - (now - entry.At)
	if left <= 0 or entry.Window.RebuildToken ~= entry.Token then
		started[player] = nil
		return false
	end
	if quiet then
		return true -- L-905 (WouldRefuse)
	end
	if now - (startedNoticeAt[player] or -math.huge) >= Balance.Window.OneAtATimeNoticeInterval then
		startedNoticeAt[player] = now
		Net.Server.Notify:Fire(player, string.format(Balance.Window.OneAtATimeMessage, math.ceil(left)), "Warning")
	end
	refuse(player, window.Id, `une vitrine à la fois (« {entry.Window.Id} » commencée, encore {math.ceil(left)} s)`)
	return true
end

-- Cantin 21/12 (Features.WindowHitSmooth) : places récentes de chaque joueur vues par le serveur, une par image, gardées
-- Balance.Hit.Smooth.RewindSeconds s. `Root` : un nouveau personnage repart de zéro.
type Trail = { Root: BasePart, Times: { number }, Points: { Vector3 } }
local trails: { [Player]: Trail } = {}

local function recordTrails()
	if not hitSmooth() then
		if next(trails) ~= nil then
			table.clear(trails)
		end
		return
	end
	local now = os.clock()
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
		if root == nil or not root:IsA("BasePart") then
			trails[player] = nil
			continue
		end
		local trail = trails[player]
		if trail == nil or trail.Root ~= root then
			trail = { Root = root :: BasePart, Times = {}, Points = {} }
			trails[player] = trail
		end
		local times, points = trail.Times, trail.Points
		while #times > 0 and now - times[1] > HitSmooth.RewindSeconds do
			table.remove(times, 1)
			table.remove(points, 1)
		end
		table.insert(times, now)
		table.insert(points, (root :: BasePart).Position)
	end
end

-- Point de la vitre le plus proche du joueur et sa distance : depuis sa place actuelle ; hors de portée (WindowHitSmooth),
-- depuis la plus récente de ses places gardées qui était à portée.
local function reach(player: Player, root: BasePart, window: Window): (Vector3, number)
	local cf, size = windowBox(window)
	local position = root.Position
	local point = closestPoint(cf, size, position)
	local distance = (point - position).Magnitude
	local trail = trails[player]
	if distance <= Balance.Hit.ServerMaxDistance or trail == nil or trail.Root ~= root or not hitSmooth() then
		return point, distance
	end
	local now = os.clock()
	for index = #trail.Points, 1, -1 do
		if now - trail.Times[index] > HitSmooth.RewindSeconds then
			break
		end
		local past = trail.Points[index]
		local pastPoint = closestPoint(cf, size, past)
		local pastDistance = (pastPoint - past).Magnitude
		if pastDistance <= Balance.Hit.ServerMaxDistance then
			return pastPoint, pastDistance
		end
	end
	return point, distance
end

-- `held` : coup déjà gardé HoldSeconds s (WindowHitSmooth) ; jamais donné par Net (contrôle des arguments).
local function onHitWindow(player: Player, windowId: string, held: boolean?)
	local window = windows[windowId]
	if window == nil then
		refuse(player, windowId, "vitrine inconnue")
		return
	end
	if window.Broken or window.MaxHP <= 0 then
		return -- déjà cassée ou incassable : normal juste après une casse, rien à signaler
	end
	if window.Kind == "Plot" and window.OwnerUserId == player.UserId then
		return -- sa propre vitrine
	end
	if caught(player) then
		refuse(player, windowId, "joueur attrapé (NoHitWhenCaught)") -- 29/11 : aucun dégât, rien d'envoyé
		return
	end
	if not ToolService.IsHoldingTool(player) then
		refuse(player, windowId, "outil de casse pas en main")
		return
	end
	local character = player.Character
	if character == nil then
		return
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if humanoid == nil or humanoid.Health <= 0 or root == nil or not root:IsA("BasePart") then
		return
	end
	local position = (root :: BasePart).Position
	local impactPoint, distance = reach(player, root :: BasePart, window)
	if not (distance <= Balance.Hit.ServerMaxDistance) then -- écrit ainsi : une position invalide (NaN) est refusée aussi
		if not held and hitSmooth() then
			-- Sa place arrive après le coup quand il court vers la vitre : tous les contrôles sont refaits une seule fois,
			-- à portée ou à la fin de l'attente. Au plus 1 ou 2 coups gardés par joueur (débit de Net).
			task.spawn(function()
				local untilAt = os.clock() + HitSmooth.HoldSeconds
				repeat
					task.wait()
					local _, left = reach(player, root :: BasePart, window)
				until left <= Balance.Hit.ServerMaxDistance or os.clock() >= untilAt
				if player.Parent == Players and windows[windowId] == window then
					WindowService._Hit(player, windowId, true)
				end
			end)
			return
		end
		refuse(player, windowId, `trop loin ({math.round(distance * 10) / 10} studs)`)
		return
	end
	if not canBeHit(player, windowId) then
		return
	end
	if window.Kind == "NPC" and SafeZone.Contains(position) then
		refuse(player, windowId, "en zone safe") -- a157 : aucun événement PNJ ne démarre depuis la zone safe
		return
	end
	if not gatesAllow(player, window) then
		return
	end
	if window.Kind == "NPC" and startedElsewhere(player, window) then
		return -- 06/12 (une vitrine à la fois) : aucun dégât, ni WindowHit, ni chrono de casse
	end
	local damage = 1 -- porte de boutique (L-163) : un coup = 1, quelle que soit la force
	if window.Kind == "Plot" then
		-- Au plus PvP.DoorMaxHitsPerSecond coups comptés par seconde, tous voleurs confondus (seau de jetons de
		-- DOOR_BURST jetons : deux voleurs qui frappent en alternance à 5 coups/s comptent bien 8 coups/s) : le
		-- coup en trop est ignoré, sans rien envoyer (comme un coup refusé).
		local now = os.clock()
		local tokens = math.min(
			DOOR_BURST,
			(window.DoorTokens or DOOR_BURST) + (now - (window.DoorTokensAt or now)) * PvP.DoorMaxHitsPerSecond
		)
		window.DoorTokensAt = now
		if tokens < 1 then
			window.DoorTokens = tokens
			return
		end
		window.DoorTokens = tokens - 1
		window.LastDoorHitAt = now -- Door Repair arrêtée (PvP.DoorRepairDelay)
		local doorHitters: { [Player]: number } = window.DoorHitters or setmetatable({}, { __mode = "k" }) :: any
		window.DoorHitters = doorHitters -- clés faibles : un joueur parti s'en va
		doorHitters[player] = now -- a177 : casseur de la porte (IsBreaking)
		-- Cantin 09/12 (Door Breaker) : dégâts de l'attaquant, quelle que soit son arme (1 sans achat ; erreur ou valeur
		-- invalide : 1). Le plafond de coups par seconde, juste au-dessus, est inchangé.
		damage = modifier("GetDoorDamage", WindowService.GetDoorDamage, player, 1, true)
	else
		damage = ToolService.GetHitDamage(player)
			* modifier("GetHitDamageMultiplier", WindowService.GetHitDamageMultiplier, player, 1, true)
		if damage <= 0 then
			return
		end
	end
	if window.Kind ~= "Event" and damage < window.HP then
		local ok, taken = pcall(WindowService.TakeOneHit, player, window.Kind, window.Model, window.HP / window.MaxHP) -- L-817, L-905 : casse d'un coup payée
		if ok and taken == true then
			damage = window.HP
		end
	end
	window.HP = math.max(0, window.HP - damage)
	if window.Kind == "Plot" and window.HP < DOOR_EPSILON then
		window.HP = 0 -- Cantin 09/12 : PV décimaux (30 − 25 × 1,2) ; la porte casse à ≤ 0, sans reste d'arrondi
	end
	window.Dirty = true
	if window.Kind == "NPC" and window.HP > 0 then
		noteStarted(player, window) -- 06/12 (une vitrine à la fois) : sa vitrine commencée, tant qu'elle n'est pas cassée
		-- Chrono de casse (L-074) : lancé au premier coup, montré à chaque joueur qui frappe.
		local endsAt = window.BreakEndsAt
		if endsAt == nil then
			endsAt = Workspace:GetServerTimeNow() + Balance.Window.BreakTimer
			window.BreakEndsAt = endsAt
		end
		local hitters = window.Hitters or {}
		window.Hitters = hitters
		if not hitters[player] then
			hitters[player] = true
			Net.Server.HeistTimer:Fire(player, window.Id, endsAt, true) -- chrono de police (vague 40)
		end
	end
	-- Avant la casse : le chiffre du coup qui casse part comme les autres (DEV-053).
	broadcastHit(window, player, impactPoint, damage)
	for _, listener in table.clone(hitListeners) do
		task.spawn(listener, player, window.Id, window.Kind, window.Model, damage)
	end
	if window.Kind == "Event" then
		if window.HP <= 0 then
			breakTarget(window, player, impactPoint)
		end
	elseif window.HP <= 0 then
		breakWindow(window, player, impactPoint)
	end
end

-- 29/11 : pour les essais du LAB seulement (tools/ironix/lab/capture-frappe.luau, Script serveur posé pendant un Play) : un
-- HitWindow reçu de `player`, par la même chaîne de contrôles (sans le débit ni la vérification des arguments de Net).
-- Champ et non locale ; jamais appelé par le jeu.
WindowService._Hit = onHitWindow

-- 02/12 (audit fps L-561 point 8) : WindowHP aux seuls joueurs proches (Features.WindowHPNear, ou WindowHPNearDev dans
-- le jeu DEV et TEST), lu à chaque envoi ; coupé : à tous, comme avant.
local function hpNear(): boolean
	local features = Features
	if features == nil then
		return false
	end
	return features.WindowHPNear == true
		or (features.WindowHPNearDev == true and ProductIds ~= nil and ProductIds.IsDev == true)
end

-- V0 proposé, absent du doc : rythme (s) du rattrapage des joueurs entrés dans le rayon d'une vitre.
local HP_CATCHUP_INTERVAL = 0.5
-- [joueur][windowId] = HPVersion du dernier WindowHP reçu (clés faibles : un joueur parti s'en va seul).
local hpSeen: { [Player]: { [string]: number } } = setmetatable({}, { __mode = "k" }) :: any
local hpCatchupClock = 0
local hpVersions = 0

local function windowCenter(window: Window): Vector3?
	local object = window.Object
	if object:IsA("BasePart") then
		return (object :: BasePart).Position
	elseif object:IsA("Model") then
		return (object :: Model):GetPivot().Position
	end
	return nil
end

-- `player` doit-il recevoir les PV de `window` : à moins de HitBroadcastRadius studs, ou il la frappe.
local function hpWanted(window: Window, player: Player, center: Vector3?): boolean
	local hitters = window.Hitters
	local doorHitters = window.DoorHitters
	if (hitters and hitters[player]) or (doorHitters and doorHitters[player]) then
		return true
	end
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if center == nil or root == nil or not root:IsA("BasePart") then
		return false
	end
	return ((root :: BasePart).Position - center).Magnitude <= Shatter.HitBroadcastRadius
end

local function fireHP(window: Window, player: Player)
	local seen = hpSeen[player]
	if seen == nil then
		seen = {}
		hpSeen[player] = seen
	end
	seen[window.Id] = window.HPVersion or 0
	Net.Server.WindowHP:Fire(player, window.Id, window.HP, window.MaxHP)
end

-- Envoie les PV de `window` (WindowHP).
local function sendHP(window: Window)
	if not hpNear() then
		Net.Server.WindowHP:FireAll(window.Id, window.HP, window.MaxHP)
		return
	end
	hpVersions += 1 -- numéro unique à tout le service : une vitre réenregistrée ne reprend jamais un ancien numéro
	window.HPVersion = hpVersions
	local center = windowCenter(window)
	for _, player in Players:GetPlayers() do
		if hpWanted(window, player, center) then
			fireHP(window, player)
		end
	end
end

-- Rattrapage (Features.WindowHPNear) : un joueur dans le rayon d'une vitre qui n'a pas reçu son dernier envoi reçoit
-- ses PV actuels.
local function catchUpHP()
	for _, window in windows do
		local version = window.HPVersion
		if version == nil or window.Kind == "Event" then
			continue
		end
		local center = windowCenter(window)
		for _, player in Players:GetPlayers() do
			local seen = hpSeen[player]
			if (seen == nil or seen[window.Id] ~= version) and hpWanted(window, player, center) then
				fireHP(window, player)
			end
		end
	end
end

-- Un tick (10 par seconde) : PV max des parcelles, régénération, envoi des PV changés.
local function step(dt: number)
	if hpNear() then
		hpCatchupClock += dt
		if hpCatchupClock >= HP_CATCHUP_INTERVAL then
			hpCatchupClock = 0
			catchUpHP()
		end
	end
	for _, window in windows do
		if window.Kind == "Event" then
			-- Cible d'événement : ni régénération ni WindowHP, ses PV sont l'attribut HP (en-tête).
			if window.Dirty then
				window.Dirty = false
				window.Object:SetAttribute(HP_ATTRIBUTE, window.HP)
			end
			continue
		end
		if window.Kind == "Plot" or window.Kind == "NPC" then -- a167 : NPC aussi (PV d'un événement live)
			setMaxHP(window, computeMaxHP(window))
		end
		local endsAt = window.BreakEndsAt
		local sheltered = window.Hitters
		if endsAt and sheltered then
			-- a157 : à l'abri en zone safe, le chrono de police disparaît pour lui, sans « too slow » à la fin.
			for hitter in table.clone(sheltered) do
				if hitter.Parent == Players and SafeZone.ContainsPlayer(hitter) then
					sheltered[hitter] = nil
					Net.Server.HeistTimer:Fire(hitter, window.Id, 0)
				end
			end
		end
		if endsAt and not window.Broken and Workspace:GetServerTimeNow() >= endsAt then
			-- Pas cassée à temps (L-074) : la vitre revient à ses PV max.
			window.HP = window.MaxHP
			window.Dirty = true
			local hitters = window.Hitters
			if hitters then
				for hitter in hitters do
					if hitter.Parent == Players then
						Net.Server.HeistTimer:Fire(hitter, window.Id, 0)
						Net.Server.Notify:Fire(hitter, BREAK_TOO_SLOW, "Alert")
						if MomentOffer ~= nil then
							MomentOffer.Send(hitter, "Weapon", window.Zone)
						end
					end
				end
			end
			window.BreakEndsAt = nil
			window.Hitters = nil
		end
		-- Porte de boutique (L-163) : réparée seulement quand personne ne frappe depuis PvP.DoorRepairDelay s.
		local hitAt = window.LastDoorHitAt
		local repairing = window.Kind ~= "Plot" or hitAt == nil or os.clock() - hitAt >= PvP.DoorRepairDelay
		if repairing and not window.Broken and window.HP < window.MaxHP then
			local hp = math.min(window.MaxHP, window.HP + regenRate(window) * dt * window.MaxHP)
			if hp ~= window.HP then
				window.HP = hp
				-- a284 : la régénération seule part au plus REGEN_SYNC_INTERVAL ; toujours au retour aux PV pleins.
				if hp >= window.MaxHP or os.clock() - (window.SentAt or -math.huge) >= REGEN_SYNC_INTERVAL then
					window.Dirty = true
				end
			end
		end
		if window.Dirty then
			window.Dirty = false
			window.SentAt = os.clock()
			sendHP(window) -- 02/12 (Features.WindowHPNear) : coupé, FireAll comme avant
		end
	end
end

local function readOwner(model: Model): number
	local value = model:GetAttribute(OWNER_ATTRIBUTE)
	return if type(value) == "number" then value else 0
end

-- Nouveau propriétaire ou parcelle libérée : vitrine intacte, PV pleins.
local function onOwnerChanged(window: Window)
	local owner = readOwner(window.Model)
	if owner == window.OwnerUserId then
		return
	end
	window.OwnerUserId = owner
	if not rebuild(window) then
		refill(window)
	end
end

local function makeId(kind: WindowKind, model: Model): string
	local index = model:GetAttribute(PLOT_INDEX_ATTRIBUTE)
	local base = if kind == "Plot" and type(index) == "number" then `Plot_{index}` else model.Name
	if base == "" then
		base = WINDOW_NAME
	end
	base = string.sub(base, 1, MAX_ID_LENGTH - 4)
	local id, n = base, 1
	while windows[id] ~= nil do
		n += 1
		id = `{base}_{n}`
	end
	return id
end

local function inMap(instance: Instance): boolean
	if not instance:IsDescendantOf(Workspace) then
		return false
	end
	local inbox = Workspace:FindFirstChild(INBOX_NAME)
	return inbox == nil or not instance:IsDescendantOf(inbox)
end

local function register(instance: Instance, kind: WindowKind)
	if not instance:IsA("Model") or byModel[instance] ~= nil or not inMap(instance) then
		return
	end
	local model = instance :: Model
	local object = model:FindFirstChild(WINDOW_NAME) or model:FindFirstChild(WINDOW_NAME, true)
	if object == nil or not (object:IsA("BasePart") or object:IsA("Model")) then
		warn(`[WindowService] {model:GetFullName()} : pas de vitrine « {WINDOW_NAME} » (Part ou Model), ignoré`)
		return
	end
	local zone = 0
	if kind == "NPC" then
		local value = model:GetAttribute(Attributes.Zone.Name)
		if type(value) ~= "number" or Zones[value] == nil then
			warn(`[WindowService] {model:GetFullName()} : attribut {Attributes.Zone.Name} invalide ({value}), vitrine ignorée`)
			return
		end
		zone = value
	end
	local parts: { BasePart } = {}
	if object:IsA("BasePart") then
		table.insert(parts, object)
	end
	for _, descendant in object:GetDescendants() do
		if descendant:IsA("BasePart") then
			table.insert(parts, descendant)
		end
	end
	local window: Window = {
		Id = makeId(kind, model),
		Kind = kind,
		Model = model,
		Object = object,
		Parts = parts,
		Saved = {},
		SavedGlints = {},
		Zone = zone,
		OwnerUserId = if kind == "Plot" then readOwner(model) else 0,
		HP = 0,
		MaxHP = 0,
		FixedMaxHP = 0,
		Broken = false,
		Dirty = false,
		RebuildToken = 0,
		Connections = {},
	}
	windows[window.Id] = window
	byModel[model] = window
	object:SetAttribute(WINDOW_ID_ATTRIBUTE, window.Id)
	object:SetAttribute(BROKEN_ATTRIBUTE, false)
	refill(window)
	window.Dirty = false -- PV pleins : rien à envoyer, l'attribut MaxHP suffit
	if kind == "Plot" then
		table.insert(
			window.Connections,
			model:GetAttributeChangedSignal(OWNER_ATTRIBUTE):Connect(function()
				onOwnerChanged(window)
			end)
		)
	end
end

local function unregister(instance: Instance)
	local window = byModel[instance]
	if window == nil then
		return
	end
	byModel[instance] = nil
	windows[window.Id] = nil
	window.RebuildToken += 1
	for _, connection in window.Connections do
		connection:Disconnect()
	end
end

function WindowService.OnHit(listener: HitListener): () -> ()
	return subscribe(hitListeners, listener)
end

function WindowService.OnBroken(listener: BrokenListener): () -> ()
	return subscribe(brokenListeners, listener)
end

function WindowService.OnRebuilt(listener: RebuiltListener): () -> ()
	return subscribe(rebuiltListeners, listener)
end

function WindowService.GetWindowId(model: Instance): string?
	local window = byModel[model]
	return if window then window.Id else nil
end

function WindowService.IsBroken(windowId: string): boolean
	local window = windows[windowId]
	return window ~= nil and window.Broken
end

-- Vague 55 (a177, Cantin, 2026-11-15) : `player` casse-t-il la porte de la parcelle `model` ? Porte encore debout
-- (cassée : il a fini, c'est un voleur), un coup compté sur
-- elle il y a au plus PvP.BreakerMemory s, et il est encore, vivant, à Balance.Hit.ServerMaxDistance +
-- PvP.BreakerMargin studs au plus de la vitre. PvPService (propriétaire) et BotService (bot) le frappent à la batte.
function WindowService.IsBreaking(model: Instance, player: Player): boolean
	local window = byModel[model]
	local hitters = if window then window.DoorHitters else nil
	local at = if hitters then hitters[player] else nil
	if window == nil or window.Broken or at == nil or os.clock() - at > PvP.BreakerMemory then
		return false
	end
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if humanoid == nil or humanoid.Health <= 0 or root == nil or not root:IsA("BasePart") then
		return false
	end
	local position = (root :: BasePart).Position
	local cf, size = windowBox(window)
	return (closestPoint(cf, size, position) - position).Magnitude <= Balance.Hit.ServerMaxDistance + PvP.BreakerMargin
end

-- Ajoute un point d'attente à la reconstruction automatique (après la casse) : tant qu'il renvoie
-- false, la vitrine attend (au plus GATE_MAX_WAIT s). WindowService.Rebuild, appelé par le code (aube,
-- tests), ne l'attend pas. Utilisé par GuardService : pas de rouverture tant qu'un vigile rentre.
-- L-616 : `check(windowId, model)` vrai = un occupant est dedans : la reconstruction attend sans limite (au lieu de
-- GATE_MAX_WAIT s au plus), tant que les points d'attente sont fermés. StoreHeistService (StoreStealth).
WindowService._OccupiedChecks = {} :: { RebuildGate }
WindowService._Occupied = function(window: Window): boolean
	for _, check in WindowService._OccupiedChecks do
		local ok, occupied = pcall(check, window.Id, window.Model)
		if ok and occupied == true then
			return true
		end
	end
	return false
end
function WindowService.AddOccupiedCheck(check: RebuildGate)
	table.insert(WindowService._OccupiedChecks, check)
end

function WindowService.AddRebuildGate(gate: RebuildGate)
	table.insert(rebuildGates, gate)
end

function WindowService.AddHitGate(gate: HitGate)
	table.insert(hitGates, gate)
end

-- Cantin 23/12 (NightStreetOpen, StoreHeistService._ResetBusy) : la vitrine de magasin PNJ `model` est-elle en train
-- d'être cassée ? Chrono de casse en cours (L-074 : du premier coup à la casse, ou à BreakTimer s).
function WindowService.IsUnderAttack(model: Instance): boolean
	local window = byModel[model]
	return window ~= nil and not window.Broken and window.BreakEndsAt ~= nil
end

function WindowService.NearestIntact(player: Player, range: number): (WindowKind?, Model?, number)
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if root == nil or not root:IsA("BasePart") then
		return nil, nil, 0
	end
	local position = (root :: BasePart).Position
	local best: Window? = nil
	local bestDistance = range
	for _, window in windows do
		if window.Kind == "Event" or window.Broken or window.MaxHP <= 0 or window.OwnerUserId == player.UserId then
			continue
		end
		local cf, size = windowBox(window)
		local distance = (closestPoint(cf, size, position) - position).Magnitude
		if distance <= bestDistance then
			best, bestDistance = window, distance
		end
	end
	if best == nil then
		return nil, nil, 0
	end
	return best.Kind, best.Model, best.HP / best.MaxHP
end

function WindowService.WouldRefuse(player: Player, model: Model): boolean
	local window = byModel[model]
	return window == nil or caught(player) or (window.Kind == "NPC" and startedElsewhere(player, window, true))
end

function WindowService.Rebuild(windowId: string): boolean
	local window = windows[windowId]
	return window ~= nil and rebuild(window)
end

-- Cibles d'événement (voir l'en-tête) -------------------------------------------------------

local function removeTarget(window: Window): boolean
	if window.Kind ~= "Event" or windows[window.Id] ~= window then
		return false
	end
	unregister(window.Model)
	CollectionService:RemoveTag(window.Model, HIT_TARGET_TAG)
	return true
end

function WindowService.AddTarget(model: Model, maxHP: number, box: (() -> (CFrame, Vector3))?): string?
	if typeof(model) ~= "Instance" or not model:IsA("Model") or not model:IsDescendantOf(Workspace) then
		warn(debug.traceback(`[WindowService] AddTarget({model}) refusé : il faut un Model posé dans le Workspace`, 2))
		return nil
	end
	if byModel[model] ~= nil then
		warn(debug.traceback(`[WindowService] AddTarget({model:GetFullName()}) refusé : déjà une cible ou une vitrine`, 2))
		return nil
	end
	if type(maxHP) ~= "number" or maxHP ~= maxHP or maxHP <= 0 or maxHP == math.huge then
		warn(debug.traceback(`[WindowService] AddTarget({model:GetFullName()}) refusé : PV max invalides ({maxHP})`, 2))
		return nil
	end
	local window: Window = {
		Id = makeId("Event", model),
		Kind = "Event",
		Model = model,
		Object = model,
		Parts = {},
		Saved = {},
		SavedGlints = {},
		Zone = 0,
		OwnerUserId = 0,
		HP = maxHP,
		MaxHP = maxHP,
		FixedMaxHP = maxHP,
		Broken = false,
		Dirty = false,
		RebuildToken = 0,
		Connections = {},
		Box = box,
	}
	windows[window.Id] = window
	byModel[model] = window
	model:SetAttribute(WINDOW_ID_ATTRIBUTE, window.Id)
	model:SetAttribute(MAX_HP_ATTRIBUTE, maxHP)
	model:SetAttribute(HP_ATTRIBUTE, maxHP)
	model:SetAttribute(BROKEN_ATTRIBUTE, false)
	table.insert(
		window.Connections,
		model.AncestryChanged:Connect(function()
			if not model:IsDescendantOf(Workspace) then
				removeTarget(window)
			end
		end)
	)
	CollectionService:AddTag(model, HIT_TARGET_TAG)
	return window.Id
end

function WindowService.RemoveTarget(windowId: string): boolean
	local window = windows[windowId]
	return window ~= nil and removeTarget(window)
end

function WindowService.Init()
	for _, watched in WATCHED do
		for _, instance in CollectionService:GetTagged(watched.Tag) do
			register(instance, watched.Kind)
		end
		CollectionService:GetInstanceAddedSignal(watched.Tag):Connect(function(instance: Instance)
			register(instance, watched.Kind)
		end)
		CollectionService:GetInstanceRemovedSignal(watched.Tag):Connect(unregister)
	end
	Net.Server.HitWindow:Connect(onHitWindow)
	Players.PlayerRemoving:Connect(function(player: Player)
		lastRefusal[player] = nil
		started[player] = nil -- 06/12 (une vitrine à la fois) : le verrou tombe au départ
		startedNoticeAt[player] = nil
		trails[player] = nil
	end)

	local stores, plots = 0, 0
	for _, window in windows do
		if window.Kind == "NPC" then
			stores += 1
		else
			plots += 1
		end
	end
	print(`[WindowService] {stores + plots} vitrine(s) prête(s) : {stores} de magasins PNJ, {plots} de parcelles`)
end

function WindowService.Start()
	task.spawn(function() -- Cantin 21/12 (WindowHitSmooth) : une place par image
		while true do
			task.wait()
			recordTrails()
		end
	end)
	while true do
		local dt = task.wait(SYNC_INTERVAL)
		local ok, err = pcall(step, dt)
		if not ok then
			warn(`[WindowService] tick : {err}`)
		end
	end
end

return WindowService
