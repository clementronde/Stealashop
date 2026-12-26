--!strict
-- Liste unique de tous les remotes du jeu (DEV-002, section 9.4 du doc).
-- ReplicatedStorage/Shared/Net/Definitions, lue par Net (serveur et client).
--
-- Une entrée par remote :
--   Name          nom du remote (le serveur et le client le trouvent par ce nom)
--   Direction     "ClientToServer" ou "ServerToClient"
--   Reliable      false = UnreliableRemoteEvent (peut se perdre, pour les flux fréquents)
--   Args          types attendus des arguments, dans l'ordre (voir ArgSpec)
--   RatePerSecond client → serveur seulement : appels acceptés par joueur sur
--                 toute seconde glissante ; au-delà, l'appel est ignoré
--   Jitter        facultatif (vague 40) : débit régulier. Le remote passe RatePerSecond appels par seconde sur
--                 la durée, et un appel peut arriver jusqu'à Jitter / RatePerSecond s en avance sur ce rythme
--                 sans être perdu (seau à jetons de RateLimiter, au lieu de la fenêtre glissante)
--   SmoothDebt    facultatif (Cantin 21/12), avec Jitter : appels en avance gardés jusqu'à leur tour au lieu d'être perdus,
--                 quand Features.WindowHitSmooth est allumé (lu par Net au premier appel de chaque joueur)
--   Budget        facultatif (a276) : nom d'un budget de Budgets (plus bas), partagé avec d'autres remotes. Un
--                 appel qui passe son débit et la forme des arguments prend aussi un jeton dans ce budget du
--                 joueur ; budget vide : appel ignoré (refus « Budget »)
--
-- Net ne contrôle que la forme des appels (nombre, types, bornes, débit). Les
-- règles de jeu de la colonne « Le serveur vérifie » (distance, outil équipé,
-- recharge, argent…) restent dans les services.
--
-- Ajouter ou renommer un remote : le faire ici, puis mettre à jour la section 9.4
-- du doc partagé dans le même tour.

-- "string" : chaîne UTF-8 valide de longueur Min (défaut 1) à Max (obligatoire)
-- "int"    : nombre entier fini, entre Min et Max s'ils sont donnés
-- "number" : nombre fini (ni NaN ni infini), entre Min et Max s'ils sont donnés
-- "boolean", "Vector3" (composantes finies), "Player", "Instance"
export type ArgKind = "string" | "int" | "number" | "boolean" | "Vector3" | "Player" | "Instance"

export type ArgSpec = {
	Name: string, -- nom lisible, repris dans les messages d'erreur
	Kind: ArgKind,
	Optional: boolean?, -- nil accepté ; seulement pour les derniers arguments
	Min: number?,
	Max: number?,
}

export type Direction = "ClientToServer" | "ServerToClient"

export type RemoteDef = {
	Name: string,
	Direction: Direction,
	Reliable: boolean,
	Args: { ArgSpec },
	RatePerSecond: number?,
	Jitter: number?,
	SmoothDebt: number?,
	Budget: string?,
}

-- a276 (vague GC2, faille F1 de l'audit a272) : budget partagé par plusieurs remotes client → serveur (champ
-- Budget d'une entrée). Seau à jetons par joueur : RatePerSecond jetons rendus par seconde, Burst au plus en réserve.
export type BudgetDef = {
	RatePerSecond: number,
	Burst: number,
}

local Budgets: { [string]: BudgetDef } = {
	-- Remotes qui créent, déplacent ou détruisent un modèle répliqué aux autres clients (Tool en main, objet sur un
	-- présentoir ou au sol, outil, émetteurs d'aura). Chacun a son propre débit (1 à 5 par seconde), mais en les
	-- mêlant un client en faisait ~20 par seconde. V0 proposé (Cantin, 23/11) : 3 par seconde sur la durée, 6 d'un
	-- coup après un temps calme. Un joueur normal fait un ou deux gestes par seconde ; la réserve de 6 laisse passer
	-- une rafale de touches 1 à 6 de la barre ou six objets posés à la suite. Equip Best compte pour un seul appel.
	Models = { RatePerSecond = 3, Burst = 6 },
}

-- V0 proposé, absent du doc : longueur maximale d'un identifiant envoyé par le
-- client (windowId, slotId, itemUid…). Un GUID fait 36 à 38 caractères.
local MAX_ID_LENGTH = 64

-- V0 proposé, absent du doc : borne de sécurité des numéros d'établi et de
-- présentoir. Ce n'est pas la règle de jeu : le service vérifie la vraie limite
-- (20 présentoirs max en V1, section 5.8 ; établis selon les améliorations).
local MAX_INDEX = 100

-- V0 proposé, absent du doc : longueur maximale d'un message Notify.
local MAX_MESSAGE_LENGTH = 200

local function id(name: string): ArgSpec
	return { Name = name, Kind = "string", Max = MAX_ID_LENGTH }
end

local function index(name: string): ArgSpec
	return { Name = name, Kind = "int", Min = 1, Max = MAX_INDEX }
end

-- a265 (vague 79) : étape OBLIGATOIRE d'un maintien d'invite, en dernier argument (GrabItem, OpenShelfBox, StealItem,
-- StealFloorItem, GrabDropped) : "Begin" au début de l'appui, "End" à la fin, "Cancel" au relâché avant la fin. Le
-- service refuse toute autre valeur ; un "Begin" rouvre toujours le maintien à zéro. Un appel sans étape est refusé
-- (le serveur ne déduit jamais l'étape de son état : un client qui l'omettait retrouvait l'ancien défaut).
local function holdPhase(): ArgSpec
	return { Name = "phase", Kind = "string", Max = 8 }
end

local List: { RemoteDef } = {
	-- Client vers serveur (tableau 9.4). Débits : doc quand il en donne, sinon V0.
	{
		Name = "HitWindow",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { id("windowId") },
		-- 5 coups par seconde au plus, pour tout le monde et toutes les cibles (Cantin, 2026-11-14 ; avant : 10).
		-- Garder égal à Config/Balance.Hit.MaxHitsPerSecond (un banc le vérifie).
		RatePerSecond = 5,
		-- V0 proposé, absent du doc : débit régulier. Le client envoie un coup toutes les 0,2 s exactement ;
		-- un coup arrivé jusqu'à 0,1 s en avance (écarts du réseau) passe quand même, sans dépasser 5 coups par
		-- seconde sur la durée. Sans cela, des coups se perdent et un joueur au plafond tombe sous les 4,42
		-- coups par seconde qu'il faut pour casser une vitrine à son niveau (Config/Zones).
		Jitter = 0.5,
		-- Cantin 21/12 (Features.WindowHitSmooth), V0 : un paquet retenu par le réseau fait arriver 2 ou 3 coups ensemble ;
		-- ceux en avance de plus de 0,1 s étaient perdus. 2 au plus attendent leur tour, au même débit.
		SmoothDebt = 2,
	},
	{
		-- Perf phase 2 (Cantin 18/12), TEMPORAIRE : résumé texte du diagnostic client (PerfDiagController), DEV et Studio
		-- seulement (Features.PerfDiag / PerfDiagDev) ; PerfDiagService l'imprime dans la sortie du serveur, rien d'autre.
		-- Le client envoie au plus un résumé toutes les 10 s (et un à la fin d'une poursuite).
		Name = "PerfDiagReport",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { { Name = "text", Kind = "string", Max = 900 } },
		RatePerSecond = 1,
	},
	{
		Name = "GrabItem",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { id("slotId"), holdPhase() },
		RatePerSecond = 5, -- V0 proposé, absent du doc ; maintien vérifié par le service
	},
	{
		-- Ajout de la vague 10 (DEV-041, 2026-11-08), absent du tableau 9.4 : prise d'un objet exposé
		-- dans la boutique d'un autre joueur, porte cassée (6.1). plotIndex = attribut PlotIndex de la
		-- parcelle, slotIndex = numéro du présentoir (DisplaySlot_xx). Deux appels, comme GrabItem :
		-- début du maintien, puis fin (PvP.StealGrabTime). Un remote à part de GrabItem : les règles
		-- (protections 6.4, coffre-fort, transfert sûr) sont celles de PvPService, pas du braquage PNJ.
		Name = "StealItem",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { index("plotIndex"), index("slotIndex"), holdPhase() },
		RatePerSecond = 5, -- V0 proposé, absent du doc ; maintien vérifié par le service
	},
	{
		-- Vague 52 (a170) : depuis la fin du colis porté (a158), boxUid = uid d'un objet sous antivol de
		-- l'inventaire (Items du profil, AntiTheft) ; le nom du remote et de l'argument restent. point = point du
		-- monde visé sur le sol de sa boutique. Le serveur cherche lui-même le sol sous ce point (Bounds de SA
		-- boutique, à portée, ni sur un autre objet posé, ni sur un présentoir, ni dans le décor).
		Name = "PlaceBox",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { id("boxUid"), { Name = "point", Kind = "Vector3" } },
		RatePerSecond = 4, -- V0 proposé, absent du doc
		Budget = "Models", -- a276 : budget « modèles » partagé (Budgets plus haut)
	},
	{
		-- Vague 52 (a170) : boxUid = uid d'un objet posé au sol de sa boutique, débloqué (attribut ItemUid du
		-- modèle FloorItem) : le serveur le reprend (a152 : en main, sinon dans l'inventaire).
		Name = "OpenBox",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { id("boxUid") },
		RatePerSecond = 4, -- V0 proposé, absent du doc
		Budget = "Models", -- a276 : budget « modèles » partagé (Budgets plus haut)
	},
	{
		-- L-089 : itemUid = un objet de l'inventaire, posé sur ce présentoir libre (depuis la vague 21, plus
		-- envoyé par le client : l'écran d'inventaire envoie PlaceItemAuto ; gardé pour un choix du présentoir).
		Name = "PlaceItem",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { id("itemUid"), index("slotIndex") },
		RatePerSecond = 5, -- V0 proposé, absent du doc
		Budget = "Models", -- a276 : budget « modèles » partagé (Budgets plus haut)
	},
	{
		-- Ajout de la vague 18 (L-089, L-079 : bouton Equip Best de l'écran d'inventaire de Clément, à
		-- venir), absent du tableau 9.4 : les objets qui rapportent le plus vont sur les présentoirs
		-- débloqués (DisplayService, règle V0 dans son en-tête). Aucun argument : le serveur décide tout.
		Name = "EquipBest",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {},
		RatePerSecond = 1, -- V0 proposé, absent du doc
		Budget = "Models", -- a276 : budget « modèles » partagé (Budgets plus haut)
	},
	{
		-- Ajout de la vague 21 (L-079, L-091 point 6 : écran UI_Inventory, bouton PlaceButton d'un objet),
		-- absent du tableau 9.4 : itemUid = un objet de l'inventaire (attribut InventoryState du Player),
		-- posé sur le présentoir libre et débloqué le plus proche, sinon le premier libre. InventoryService
		-- vérifie tout (objet à lui, ni exposé, ni au coffre-fort, ni volé ; un présentoir libre).
		Name = "PlaceItemAuto",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { id("itemUid") },
		RatePerSecond = 4, -- V0 proposé, absent du doc
		Budget = "Models", -- a276 : budget « modèles » partagé (Budgets plus haut)
	},
	{
		-- Ajout de la vague 21 (bouton UnequipButton d'un objet exposé de UI_Inventory), absent du tableau
		-- 9.4 : itemUid = un objet exposé, qui retourne dans l'inventaire. InventoryService vérifie tout
		-- (objet à lui et exposé, pas tenu par un voleur, de la place dans l'inventaire).
		Name = "UnplaceItem",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { id("itemUid") },
		RatePerSecond = 4, -- V0 proposé, absent du doc
		Budget = "Models", -- a276 : budget « modèles » partagé (Budgets plus haut)
	},
	{
		Name = "SwingBat",
		Direction = "ClientToServer",
		Reliable = true,
		-- L-580 (Features.BatImpactFeel) : vrai, parti au clic ; faux ou absent, à l'Impact. Ne retarde que l'image du coup (0,167 s au plus).
		Args = { { Name = "atClick", Kind = "boolean", Optional = true } },
		RatePerSecond = 3, -- V0 proposé, absent du doc ; la recharge de 0,8 s (9.4) reste au PvPService
	},
	{
		-- L-580 (Features.BatImpactFeel) : BatLaunchShort est chargée chez ce joueur, il peut la jouer s'il est frappé (sinon ragdoll).
		Name = "BatLaunchReady",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {},
		RatePerSecond = 1, -- V0 : envoyé une fois par partie
	},
	{
		Name = "GrabDropped",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { id("dropId"), holdPhase() },
		RatePerSecond = 5, -- V0 proposé, absent du doc
	},
	{
		Name = "BuyItem",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { id("catalogId") },
		RatePerSecond = 4, -- V0 proposé, absent du doc
	},
	{
		Name = "EquipCosmetic",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { id("cosmeticId") },
		RatePerSecond = 4, -- V0 proposé, absent du doc
		Budget = "Models", -- a276 : budget « modèles » partagé (Budgets plus haut)
	},
	{
		-- Ajout du 2026-11-07 (DEV-031), absent du tableau 9.4 : bouton EquipButton de
		-- UI_WeaponShop. ShopService vérifie que l'outil existe et qu'il est possédé.
		Name = "EquipTool",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { id("toolId") },
		RatePerSecond = 4, -- V0 proposé, absent du doc
		Budget = "Models", -- a276 : budget « modèles » partagé (Budgets plus haut)
	},
	{
		Name = "TrainTap",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {},
		RatePerSecond = 6, -- doc 9.4 : ≤ 6 taps/s au tapis ; le ≤ 3/s du banc reste au TrainingService
	},
	{
		Name = "TutorialSkip",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {},
		RatePerSecond = 1, -- V0 proposé, absent du doc
	},
	{
		-- Cantin 18/12 (Features.ShopHiddenWhileLoading, Services/PvP/LoadingShield) : l'écran de chargement
		-- (ReplicatedFirst/First/LoadingScreen) annonce sa fermeture. Aucun argument ; PvPService ne l'accepte qu'une fois par
		-- joueur, pas avant PvP.LoadingShield.MinSeconds s après l'arrivée, Player.Presence Connected ; il ne fait que lever
		-- la protection de la boutique de l'appelant (jamais celle d'un autre).
		Name = "LoadingFinished",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {},
		RatePerSecond = 1, -- V0 proposé
	},
	{
		-- L-1029 (Features.TruckCutscene, Services/Truck/SceneSafe) : ce joueur ne regarde pas, ou plus, la scène du camion.
		-- Aucun argument ; ne fait que lever SA protection, jamais en donner une.
		Name = "TruckSceneDone",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {},
		RatePerSecond = 2, -- V0 proposé
	},
	{
		-- L-982 (Features.HomeRunScene, PoliceScene ; CutsceneService) : ce joueur ne joue pas, ou plus, sa scène (« Reduced », « Missing »,
		-- « Street », « Camera »… ; « End » : finie). Ne fait que lever SA protection et reprendre la suite d'aujourd'hui.
		Name = "CutsceneDone",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {
			{ Name = "id", Kind = "int", Min = 1 },
			{ Name = "reason", Kind = "string", Max = 16 },
		},
		RatePerSecond = 2, -- V0 proposé
	},
	{
		-- L-1004 (Cantin 22/12, Features.LoadingBreak, Services/ArrivalService) : le joueur a vu son avatar casser l'écran de
		-- chargement ; il ne la reverra plus. Aucun argument ; mentir ne change que sa propre arrivée.
		Name = "LoadingBreakSeen",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {},
		RatePerSecond = 1, -- V0 proposé
	},
	{
		-- Tuto v4, tranche 2 (Cantin 14/12, document de l'autre IA, section 15 : mesure ShopOpened) : le client annonce
		-- l'ouverture de la boutique d'armes (écran UI_WeaponShop) à l'étape 7. Aucun argument ; TutorialService ne le croit
		-- que pendant le tuto v4, à l'étape 7, près d'un comptoir WeaponShop, et n'en fait qu'une mesure (TutorialTelemetry).
		Name = "TutorialShopOpened",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {},
		RatePerSecond = 1, -- V0 proposé
	},
	{
		-- Ajout de la vague 19 (DEV-101, 2026-11-09), absent du tableau 9.4 : bouton DailyClaimButton de
		-- UI_Rewards. Aucun argument : RewardService décide du jour (heure du serveur, minuit UTC) et de la
		-- récompense (Config/Rewards) ; une seule réclamation par jour UTC.
		Name = "ClaimDaily",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {},
		RatePerSecond = 2, -- V0 proposé, absent du doc
	},
	{
		-- Ajout de la vague 19 (DEV-101) : ClaimButton d'un palier de temps de jeu de UI_Rewards. minutes =
		-- le palier (Config/Rewards.Playtime, en minutes) ; RewardService vérifie qu'il existe, que le
		-- temps de jeu du jour (compté par le serveur) l'atteint et qu'il n'est pas déjà réclamé.
		Name = "ClaimPlaytime",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { { Name = "minutes", Kind = "int", Min = 1, Max = 1440 } },
		RatePerSecond = 4, -- V0 proposé, absent du doc
	},
	{
		-- Ajout de la vague 22 (L-092 3f, DEV-102), absent du tableau 9.4 : bouton ClaimButton de l'écran
		-- UI_Offline. Aucun argument : OfflineService verse ce qui attend dans le profil (Offline.Pending),
		-- puis le remet à 0 ; rien en attente : rien versé (jamais deux fois).
		Name = "ClaimOffline",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {},
		RatePerSecond = 2, -- V0 proposé, absent du doc
	},

	-- Serveur vers client (9.4). Le doc ne donne que les noms (et « id, point
	-- d'impact » pour WindowBroken) : les arguments ci-dessous sont des V0
	-- proposés, absents du doc, à ajuster par le service qui les envoie. Le
	-- serveur n'est pas contrôlé en jeu ; en Studio, Net avertit si un envoi ne
	-- respecte pas ces types.
	{
		-- Non fiable, 10 Hz max (9.4, 9.7) : c'est WindowService qui tient la cadence.
		Name = "WindowHP",
		Direction = "ServerToClient",
		Reliable = false,
		Args = {
			id("windowId"),
			{ Name = "hp", Kind = "number", Min = 0 },
			{ Name = "maxHp", Kind = "number", Min = 0 },
		},
	},
	{
		Name = "WindowBroken",
		Direction = "ServerToClient",
		Reliable = true,
		-- breaker (L-988, Cantin 22/12) : le joueur dont le coup a cassé la vitre (sa joie, HitController).
		Args = {
			id("windowId"),
			{ Name = "impactPoint", Kind = "Vector3" },
			{ Name = "breaker", Kind = "Player", Optional = true },
		},
	},
	{
		-- Chaque coup validé (liaison L-028 a, DEV-016), pour que chacun voie les fissures des autres :
		-- point = point de frappe calculé par le serveur ; hitter = le joueur qui a frappé (son client
		-- a déjà joué son retour local). Envoyé par WindowService au frappeur et aux joueurs proches
		-- (Config.Shatter.HitBroadcastRadius). Non fiable : un coup perdu ne coûte qu'une fissure et
		-- un chiffre.
		-- Ajout de la vague 12 (DEV-053, 2026-11-08) : damage = dégâts du coup appliqués par le serveur
		-- (ToolService.GetHitDamage), pour le chiffre de dégâts flottant (DamageNumberController).
		-- WindowHit part désormais pour chaque coup validé, celui qui casse compris (avant
		-- WindowBroken), et sur toute cible : vitrine de magasin PNJ, porte de boutique, cible
		-- d'événement (camion, dont TruckController joue le son du coup). Un coup refusé n'envoie rien.
		Name = "WindowHit",
		Direction = "ServerToClient",
		Reliable = false,
		Args = {
			id("windowId"),
			{ Name = "point", Kind = "Vector3" },
			{ Name = "hitter", Kind = "Player", Optional = true },
			{ Name = "damage", Kind = "number", Min = 0, Optional = true }, -- toujours envoyé ; facultatif car après hitter
		},
	},
	{
		-- a315 (L-291) : intrus projeté à travers une vitre de boutique (GlassThrowService → GlassThrowController), à
		-- tous. kind = "Throw" (le coup : sons, traînée, secousse), "Hole" (le corps passe la vitre ; fresh = false :
		-- trou déjà ouvert), "Land" (relevé : Knockback), "Repair" (le trou se referme) ; pane = la vitre (une BasePart
		-- de la boutique) ; point = centre du trou ; direction = sens du vol, à plat ; victim et hitter absents de Repair.
		Name = "GlassThrow",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			{ Name = "kind", Kind = "string", Max = 8 },
			{ Name = "pane", Kind = "Instance" },
			{ Name = "point", Kind = "Vector3" },
			{ Name = "direction", Kind = "Vector3" },
			{ Name = "victim", Kind = "Player", Optional = true },
			{ Name = "hitter", Kind = "Player", Optional = true },
			{ Name = "fresh", Kind = "boolean", Optional = true },
		},
	},
	{
		-- endsAt = workspace:GetServerTimeNow() de fin du chrono ; 0 = masquer le chrono.
		-- Ajout de la vague 40 (Cantin, 2026-11-14) : police = true pour le chrono de police (lancé au premier
		-- coup sur une vitrine de magasin PNJ, WindowService, « POLICE IN 8s ») ; absent = chrono « HEIST »
		-- d'après la casse (StoreHeistService). Même identifiant de magasin : le dernier reçu remplace l'autre.
		Name = "HeistTimer",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			id("storeId"),
			{ Name = "endsAt", Kind = "number", Min = 0 },
			{ Name = "police", Kind = "boolean", Optional = true },
		},
	},
	{
		-- active = poursuite en cours ; guard = modèle du vigile (nil à la fin).
		Name = "ChaseState",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			{ Name = "active", Kind = "boolean" },
			{ Name = "guard", Kind = "Instance", Optional = true },
		},
	},
	{
		-- Envoyé à la victime : active = vol en cours ; thief et itemId nil à la fin. Envoyé par
		-- PvPService à la prise de l'objet (true, voleur, ItemId) et à la fin du vol (false).
		-- Plusieurs vols en même temps chez la même victime (DEV-042, 2026-11-08) : juste après chaque
		-- false, TheftAlertService renvoie (true, voleur, ItemId) pour chaque vol encore en cours, du
		-- plus ancien au plus récent ; TheftAlertController garde l'alerte ouverte sur le dernier.
		Name = "TheftAlert",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			{ Name = "active", Kind = "boolean" },
			{ Name = "thief", Kind = "Player", Optional = true },
			{ Name = "itemId", Kind = "string", Max = MAX_ID_LENGTH, Optional = true },
		},
	},
	-- Vague 52 (a170) : BoxReady et UnboxReveal (colis posé puis ouvert en base) retirés.
	{
		-- Guidage du tuto (DEV-046, TutorialService) : step = étape en cours, 0 = plus de tuto (tout
		-- cacher) ; hint = clé de Config.Tutorial.Hints à afficher à la place de la bulle de l'étape
		-- (nil = la bulle de l'étape) ; target = point visé par la flèche au sol (nil = pas de flèche).
		Name = "TutorialStep",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			{ Name = "step", Kind = "int", Min = 0, Max = MAX_INDEX },
			{ Name = "hint", Kind = "string", Max = 32, Optional = true },
			{ Name = "target", Kind = "Vector3", Optional = true },
			-- Vague 60 (a197, liste des tâches) : progression de l'étape (have sur need : argent, secondes de tapis,
			-- Speed, temps de bouclier), nil sans progression ; Shared/TutorialTasks en fait le texte.
			{ Name = "have", Kind = "number", Optional = true },
			{ Name = "need", Kind = "number", Optional = true },
		},
	},
	{
		-- Ajout de la vague 21 (L-091 points 4 et 5), absent du tableau 9.4 : un joueur vient de ramasser
		-- l'argent d'une plaque de sa boutique. Envoyé à tous les clients (DisplayService) : plotIndex =
		-- attribut PlotIndex de la parcelle, slotIndex = numéro de la plaque (CollectPad_xx), amount = $
		-- ramassés. DisplayController fait la gerbe de BurstPoint et prévient OnCollect chez le propriétaire.
		Name = "CashCollect",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			index("plotIndex"),
			index("slotIndex"),
			{ Name = "amount", Kind = "number", Min = 1 },
		},
	},
	{
		-- Ajout du 02/12 (audit fps L-561 point 6 ; Features.OwnerInventoryState), absent du tableau 9.4 : l'état de
		-- l'inventaire (texte de Shared/InventoryState) envoyé au seul joueur à qui il appartient, à chaque changement
		-- (InventoryService), au lieu de l'attribut InventoryState du Player répliqué à tous. Le client le repose en
		-- attribut sur son LocalPlayer (InventoryStateController). Ici, au milieu de la liste : des bancs vérifient
		-- que leur remote est le dernier.
		Name = "InventoryStateText",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			{ Name = "text", Kind = "string", Min = 0, Max = 200000 },
		},
	},
	{
		-- Ajout du 06/12 (audit L-566, Features.ClientMarkerSounds), absent du tableau 9.4 : un son ponctuel d'un PNJ
		-- (Npc/NearSound : Catch_Impact, sons du témoin, souffle de la batte du bot), envoyé aux seuls joueurs proches de
		-- la source au lieu d'un Sound créé par le serveur. name = nom du son dans Assets/Sounds (Shared/Anim/MarkerSounds),
		-- position = la pièce source au moment du son, at = cette pièce (nil chez un client qui ne l'a pas,
		-- StreamingEnabled). MarkerSoundController le joue. Son seulement. Ici, au milieu de la liste : des bancs vérifient
		-- que leur remote est le dernier.
		Name = "MarkerSound",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			{ Name = "name", Kind = "string", Max = 64 },
			{ Name = "position", Kind = "Vector3" },
			{ Name = "at", Kind = "Instance", Optional = true },
		},
	},
	{
		-- L-604, suite (07/12 ; Features.LockpickOnOpen / LockpickOnOpenDev), absent du tableau 9.4 : série de crochetage
		-- jouée pendant l'ouverture revealId d'un colis de rayon de magasin PNJ, à TOUS les clients, AVANT RevealStarted
		-- (l'objet n'est pas encore tiré : rien de lui ne part). Envoyé au début de la série (hits = 0), puis à chaque test
		-- réussi. opener, shopId, slotName, revealId : comme RevealStarted, qui suit avec le même revealId ; plan = gestes
		-- du perso pendant la série (Shared/UnboxPlan.pickPlan, décoratif ; « » : pas de scène) ; luck = luck de
		-- l'ouverture avec le crochetage gagné jusque-là (affichage seulement : le tirage se fait sur le serveur, à la fin
		-- de la série) ; hits = tests réussis ; scaleZone : comme RevealStarted. Les tests eux-mêmes partent au seul
		-- ouvreur par LockpickRound, et ses appuis reviennent par LockpickPress (Reveal/OpenPick juge). Ici, au milieu de
		-- la liste : des bancs vérifient que leur remote est le dernier.
		Name = "RevealPick",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			{ Name = "opener", Kind = "Player" },
			id("shopId"),
			id("slotName"),
			id("revealId"),
			{ Name = "plan", Kind = "string", Min = 0, Max = 256 },
			{ Name = "luck", Kind = "number", Min = 0 },
			{ Name = "hits", Kind = "int", Min = 0, Max = 10 },
			{ Name = "scaleZone", Kind = "number", Min = 1, Max = 6, Optional = true },
		},
	},
	{
		-- kind : catégorie libre pour le style du message (ex. "Info", "Warning").
		Name = "Notify",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			{ Name = "message", Kind = "string", Max = MAX_MESSAGE_LENGTH },
			{ Name = "kind", Kind = "string", Max = 32, Optional = true },
		},
	},
	{
		-- Ajout de la vague 23 (L-095 point 2), absent du tableau 9.4 : le joueur enregistre ses réglages
		-- (écran UI_Settings, SettingsController), tous à la fois, une fois qu'il a fini de les changer.
		-- music et sfx = volumes de 0 à 1, vfx = effets visuels complets, click = Id d'un son de clic
		-- (SettingsService vérifie qu'il est dans Config/Settings.Clicks). Rien de sensible : la sauvegarde
		-- ne touche que le champ Settings du profil.
		Name = "SaveSettings",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {
			{ Name = "music", Kind = "number", Min = 0, Max = 1 },
			{ Name = "sfx", Kind = "number", Min = 0, Max = 1 },
			{ Name = "vfx", Kind = "boolean" },
			{ Name = "click", Kind = "string", Max = 16 }, -- Config/Settings.MaxClickLength
			-- SettingsFix (Cantin 06/12) : rangées de confort et de performance (Config/Settings.Toggles, dans
			-- l'ordre, puis HudSizes), envoyées seulement interrupteur allumé ; absentes : SettingsService garde
			-- ce qui est enregistré. Il vérifie que hud est l'une des tailles de Config/Settings.HudSizes.
			{ Name = "perf", Kind = "boolean", Optional = true },
			{ Name = "others", Kind = "boolean", Optional = true },
			{ Name = "shake", Kind = "boolean", Optional = true },
			{ Name = "fov", Kind = "boolean", Optional = true },
			{ Name = "flash", Kind = "boolean", Optional = true },
			{ Name = "hud", Kind = "string", Max = 16, Optional = true },
			-- Cantin 25/12 : ULTRA PERFORMANCE, envoyé seulement avec Features.UltraPerf ; absent : gardé tel quel.
			{ Name = "ultra", Kind = "boolean", Optional = true },
		},
		RatePerSecond = 4, -- V0 proposé, absent du doc (Config/Settings.SaveRate) ; le client attend 0,5 s entre deux envois
	},
	-- Vague 52 (a170) : BoxSecured (colis porté mis à l'abri) retiré ; l'objet a ItemSecured.
	{
		-- Ajout de la vague 25 (retour du Play de Cantin du 2026-11-11), absent du tableau 9.4 : le joueur a
		-- rangé sa barre du bas UI_Hotbar (HotbarController, glisser-déposer). slot1 à slot6 = identifiant de
		-- chaque case, dans l'ordre (Shared/HotbarLayout) : "Tool", "Bat", uid d'un colis ou d'un objet, ou ""
		-- pour une case vide ; 6 au plus (un 7e argument est refusé par Net), absent = vide. HotbarService
		-- vérifie que chaque uid est à ce joueur et qu'aucun n'est en double ; refusé, rien ne change. Rien
		-- de sensible : la sauvegarde ne touche que le champ Hotbar du profil.
		Name = "SetHotbar",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {
			{ Name = "slot1", Kind = "string", Min = 0, Max = MAX_ID_LENGTH, Optional = true },
			{ Name = "slot2", Kind = "string", Min = 0, Max = MAX_ID_LENGTH, Optional = true },
			{ Name = "slot3", Kind = "string", Min = 0, Max = MAX_ID_LENGTH, Optional = true },
			{ Name = "slot4", Kind = "string", Min = 0, Max = MAX_ID_LENGTH, Optional = true },
			{ Name = "slot5", Kind = "string", Min = 0, Max = MAX_ID_LENGTH, Optional = true },
			{ Name = "slot6", Kind = "string", Min = 0, Max = MAX_ID_LENGTH, Optional = true },
		},
		RatePerSecond = 4, -- V0 proposé, absent du doc ; le client regroupe ses envois (0,5 s)
	},
	{
		-- Ajout de la vague 27 (arbre de compétences, L-096 point 2), absent du tableau 9.4 : achète le niveau
		-- suivant de la compétence `id` (Config/SkillTree). SkillTreeService vérifie que l'Id existe, que la tuile
		-- est ouverte, que le niveau est codé (Coded) et pas au maximum, et l'argent (prix du serveur) ; refusé,
		-- rien ne change. Le niveau revient au client par l'attribut Skill_<Id> du joueur.
		Name = "BuySkill",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {
			{ Name = "id", Kind = "string", Min = 1, Max = 32 },
		},
		RatePerSecond = 4, -- V0 proposé, absent du doc
	},
	{
		-- Ajout de la vague 27 (arbre de compétences, Cameras niveau 2), absent du tableau 9.4 : envoyé par
		-- SkillTreeService au seul propriétaire d'une boutique dont la vitrine est frappée par `attacker`.
		-- CameraAlertController surligne l'attaquant à travers les murs jusqu'à endsAt (heure serveur,
		-- Workspace:GetServerTimeNow). Rien de sensible : effet visuel du seul propriétaire.
		Name = "CameraSpotted",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			{ Name = "attacker", Kind = "Player" },
			{ Name = "endsAt", Kind = "number", Min = 0 },
		},
	},
	{
		-- Vague 28 (potions, L-085), absent du tableau 9.4 : une potion personnelle apparaît pour ce joueur seul
		-- (Config/Potions) : uid de la potion, Id du type (« Speed »…), position au sol.
		Name = "PotionSpawned",
		Direction = "ServerToClient",
		Reliable = true,
		Args = { id("uid"), id("potionId"), { Name = "position", Kind = "Vector3" } },
	},
	{
		-- Vague 28 : la potion `uid` de ce joueur disparaît (ramassée, expirée, retirée).
		Name = "PotionRemoved",
		Direction = "ServerToClient",
		Reliable = true,
		Args = { id("uid") },
	},
	{
		-- Vague 28 : le joueur ramasse sa potion `uid`. PotionService vérifie qu'elle est à lui, encore là, et
		-- à Config/Potions.PickupMaxDistance studs au plus ; refusé, rien ne change.
		Name = "PickPotion",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { id("uid") },
		RatePerSecond = 4, -- V0 proposé, absent du doc
	},
	{
		-- Vague 29 (receleur, DEV-034 ; L-106 point 4, L-107 point 2), absent du tableau 9.4 : le joueur est monté
		-- sur la plaque ShopPad du stand taggé PawnShop et demande ce que le receleur lui offre. PawnShopService
		-- vérifie le profil et la distance au stand (Config/Pawn.Reach), puis répond par PawnOffer.
		Name = "PawnAsk",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {},
		RatePerSecond = 4, -- V0 proposé, absent du doc ; le client regroupe ses demandes
	},
	{
		-- Vague 29 : l'offre du receleur, calculée par le serveur. heldUid et heldItemId = l'objet « tenu en
		-- main » (V0 : le dernier objet obtenu de l'inventaire, ni exposé ni au coffre-fort), "" s'il n'y en a pas
		-- (ou pendant un portage) ; heldPrice = son prix ; allCount et allPrice = les objets de l'inventaire hors
		-- objets exposés, et leur prix total. Prix = Config/Pawn.PriceFactor × $/s de l'objet (DEV-034). offerId (22/12,
		-- Features.MoneyFixes2212) : numéro de l'offre « tout vendre », à renvoyer dans PawnSellAll ; absent quand c'est coupé.
		Name = "PawnOffer",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			{ Name = "heldUid", Kind = "string", Min = 0, Max = MAX_ID_LENGTH },
			{ Name = "heldItemId", Kind = "string", Min = 0, Max = MAX_ID_LENGTH },
			{ Name = "heldPrice", Kind = "number", Min = 0 },
			{ Name = "allCount", Kind = "int", Min = 0 },
			{ Name = "allPrice", Kind = "number", Min = 0 },
			{ Name = "offerId", Kind = "int", Min = 1, Optional = true },
		},
	},
	{
		-- Vague 29 : vendre l'objet tenu. itemUid = celui de la dernière PawnOffer (ce que le joueur a vu et
		-- confirmé). PawnShopService vérifie la distance, l'absence de portage, que l'objet est à lui et qu'il est
		-- encore l'objet tenu (sinon refus : rien ne change), recalcule le prix, puis répond par PawnSold.
		Name = "PawnSellHeld",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { id("itemUid") },
		RatePerSecond = 2, -- V0 proposé, absent du doc
	},
	{
		-- Vague 29 : vendre tout l'inventaire (hors objets exposés). count = le nombre d'objets confirmé par le
		-- joueur (« 9 items for $2.1M. Deal? ») : si l'inventaire n'a plus ce nombre d'objets, refus (rien ne
		-- change). offerId (22/12) : numéro de l'offre confirmée (PawnOffer) ; autre offre depuis : refus aussi. Le serveur
		-- recalcule chaque prix, puis répond par PawnSold.
		Name = "PawnSellAll",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {
			{ Name = "count", Kind = "int", Min = 1, Max = 200 }, -- Config/Pawn.MaxSellAll
			{ Name = "offerId", Kind = "int", Min = 1, Max = 1e9, Optional = true },
		},
		RatePerSecond = 2, -- V0 proposé, absent du doc
	},
	{
		-- Vague 29 : résultat d'une vente au receleur. count = objets vendus, amount = argent versé (déjà crédité) ;
		-- count = 0 : vente refusée (inventaire changé entre l'offre et la vente, portage), rien n'a changé. Suivi
		-- d'une nouvelle PawnOffer.
		Name = "PawnSold",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			{ Name = "amount", Kind = "number", Min = 0 },
			{ Name = "count", Kind = "int", Min = 0 },
		},
	},
	{
		-- Vague 29 (panel admin, L-108 point 4), absent du tableau 9.4 : une commande de Config/Admin.Commands.
		-- target = joueur visé (absent = soi) ; value, text et text2 = arguments de la commande (Config/Admin).
		-- AdminService refuse tout appelant qui n'est pas admin, toute commande inconnue, et revalide chaque
		-- argument (bornes, Id de Config, cible présente sur le serveur).
		Name = "AdminCommand",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {
			{ Name = "commandId", Kind = "string", Max = 32 },
			{ Name = "target", Kind = "Player", Optional = true },
			{ Name = "value", Kind = "number", Min = 0, Max = 1e15, Optional = true },
			{ Name = "text", Kind = "string", Min = 0, Max = MAX_ID_LENGTH, Optional = true },
			{ Name = "text2", Kind = "string", Min = 0, Max = MAX_ID_LENGTH, Optional = true },
		},
		RatePerSecond = 5, -- V0 proposé, absent du doc
	},
	{
		-- Vague 29 : réponse d'AdminService au seul admin qui a envoyé la commande (UI_Admin.Root.StatusLabel).
		Name = "AdminResult",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			{ Name = "commandId", Kind = "string", Max = 32 },
			{ Name = "ok", Kind = "boolean" },
			{ Name = "message", Kind = "string", Max = MAX_MESSAGE_LENGTH },
		},
	},
	{
		-- Vague 31 (L-112) : lancer l'ouverture d'un colis du rayon. Deux appels, comme GrabItem
		-- (Cantin, 2026-11-13) : début du maintien, puis fin (GrabTime du type du colis). slotId = même format
		-- que GrabItem (attribut SlotId du colis). StoreHeistService décide de
		-- tout (magasin ouvert, joueur dedans, colis fermé, témoins) et tire la chance. Même forme que GrabItem.
		Name = "OpenShelfBox",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { id("slotId"), holdPhase() },
		RatePerSecond = 5, -- V0 proposé, absent du doc (comme GrabItem)
	},
	{
		-- Vague 31 (L-112, agent a105), absent du tableau 9.4 : prise d'un objet sous antivol posé au sol de la
		-- boutique d'un autre joueur (UnboxService), porte cassée. plotIndex = attribut PlotIndex de la parcelle,
		-- itemUid = attribut ItemUid du modèle FloorItem. Deux appels, comme StealItem : début du maintien, puis
		-- fin (PvP.StealGrabTime). PvPService vérifie tout (mêmes règles que StealItem, antivol encore en cours).
		Name = "StealFloorItem",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { index("plotIndex"), id("itemUid"), holdPhase() },
		RatePerSecond = 5, -- V0 proposé, absent du doc ; maintien vérifié par le service
	},
	{
		-- Vague 33 (demande de Cantin du 2026-11-13), absent du tableau 9.4 : le joueur boit une potion de son
		-- inventaire (champ PotionStock du profil). PotionService vérifie l'Id (Config/Potions), le profil, le
		-- stock (≥ 1) et le personnage vivant ; effet du même type déjà actif : la durée s'ajoute (cumul).
		-- Refusé, rien ne change.
		Name = "UsePotion",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { id("potionId") },
		RatePerSecond = 4, -- V0 proposé, absent du doc
	},
	{
		-- Agent a115 (Cantin, 2026-11-13), absent du tableau 9.4 : le joueur bouge (touche de déplacement ou
		-- joystick) sur le tapis : il en descend (TrainingController). Aucun argument : TrainingService finit
		-- seulement la séance de tapis en cours de ce joueur (rien hors séance, rien au banc).
		Name = "TrainLeave",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {},
		RatePerSecond = 4, -- V0 proposé, absent du doc
	},
	{
		-- Vague 34 (L-127 point 2, agent a117), absent du tableau 9.4 : réclamer la prime d'une zone complète de
		-- l'Index. zone = la zone visible (Rewards.ClaimButton de UI_Index_v3) ; absente = toutes les zones
		-- complètes pas encore réclamées, en une demande (UnlockedBar.ClaimAllButton). IndexService revérifie
		-- tout d'après le profil (index ouvert, zone complète, pas déjà réclamée) et note chaque prime avant de
		-- la verser (jamais deux fois). Rien à réclamer : rien ne change.
		Name = "ClaimIndexReward",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { { Name = "zone", Kind = "int", Min = 1, Max = MAX_INDEX, Optional = true } },
		RatePerSecond = 2, -- V0 proposé, absent du doc (comme ClaimDaily)
	},
	{
		-- Agent a142 (Cantin, 2026-11-14), absent du tableau 9.4 : mettre en main un objet de l'inventaire choisi
		-- dans la barre du bas (InventoryController.HoldItem). HeldItemService revérifie tout (objet à lui, ni
		-- exposé, ni au coffre-fort, ni tenu par un voleur, ni au sol ; pas de portage) ; le ranger ne passe pas
		-- par ici (le client range le Tool, le serveur le détruit). Rien de sensible : le Tool n'est qu'un visuel.
		Name = "HoldItem",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { id("itemUid") },
		RatePerSecond = 4, -- V0 proposé, absent du doc
		Budget = "Models", -- a276 : budget « modèles » partagé (Budgets plus haut)
	},
	{
		-- a485 (L-351, Cantin le 25/11), absent du tableau 9.4 : achat du gamepass +4 Displays demandé depuis sa carte de
		-- la boutique Robux (RobuxShopController, avec Features.ExtraStandsGate). MonetizationService ouvre la fenêtre
		-- d'achat de Roblox seulement si les présentoirs bonus sont utilisables (étage de la boutique acheté s'ils y
		-- sont, DisplayService.ExtraStandsOpen) et le gamepass pas encore possédé ; sinon refus et message. Aucun argument.
		Name = "PromptExtraStands",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {},
		RatePerSecond = 1, -- V0 proposé, absent du doc
	},
	{
		-- L-731 (10/12, Features.ServerLuckStairs), absent du tableau 9.4 : achat du ×4 ou du ×8 Server Luck demandé depuis
		-- sa carte de la boutique Robux (RobuxShopController). MonetizationService ouvre la fenêtre d'achat seulement si la
		-- tranche qui tourne sur le serveur atteint le palier (Monetization.ServerLuck.Stairs.Needs, Shared/ServerLuckStairs) ;
		-- sinon refus et message. key = clé de l'offre (ServerLuck4, ServerLuck8 ; une autre clé de Server Luck : fenêtre
		-- ouverte sans règle ; autre chose : rien).
		Name = "PromptServerLuck",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { id("key") },
		RatePerSecond = 1, -- V0 proposé, absent du doc (comme PromptExtraStands)
	},
	{
		-- Cantin 26/12 (Features.TeamTestPurchases), absent du tableau 9.4 : achat d'essai demandé depuis la boutique Robux au lieu de la
		-- fenêtre de Roblox, qui ne donne rien en essai d'équipe. MonetizationService.TestBuy ne l'écoute que dans Studio, place du
		-- DEV, et revérifie tout ; ailleurs, personne ne l'écoute. id = Id Roblox du gamepass (isPass) ou du produit.
		Name = "TestPurchase",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { { Name = "id", Kind = "int", Min = 1 }, { Name = "isPass", Kind = "boolean" } },
		RatePerSecond = 1,
	},
	{
		-- L-467 partie 1 (15/12, Features.TreadmillLevelRobux), absent du tableau 9.4 : clic sur le bouton « +1 LEVEL » du
		-- panneau du tapis (UpgradeController). Aucun argument : le client ne dit que l'intention. MonetizationService choisit
		-- le palier selon le niveau du tapis du profil (Config/Monetization.LevelSkip) et ouvre la fenêtre d'achat, seulement
		-- interrupteur allumé, hors tuto, sous le niveau max, achats permis et produit créé ; sinon rien.
		Name = "PromptLevelSkip",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {},
		RatePerSecond = 1, -- V0 (comme PromptExtraStands)
	},
	{
		-- L-817, L-905 (Features.ContextOffers), absent du tableau 9.4 : clic sur la carte d'une offre proposée à cet endroit
		-- (UI_ContextOffer). key = clé de l'offre (Config/ContextOffers) : l'intention seulement. ContextOfferService n'ouvre la
		-- fenêtre d'achat que si c'est l'offre qu'il propose lui-même à ce joueur, là où il est maintenant ; sinon rien.
		Name = "PromptContextOffer",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { id("key") },
		RatePerSecond = 1, -- V0 (comme PromptExtraStands)
	},
	{
		-- Cantin 18/12 (Features.RobuxGift), absent du tableau 9.4 : un joueur choisi dans UI_GiftPicker pour lui offrir une
		-- offre de la boutique Robux (GiftController). key = clé de l'offre offerte (Config/Monetization.Gifts.ByKey), userId =
		-- UserId du destinataire. GiftService vérifie tout (interrupteur, achats permis, offre offrable et créée, destinataire
		-- présent sur ce serveur, profil chargé, différent de l'acheteur, qui ne possède pas déjà l'offre, une seule fenêtre à
		-- la fois), note l'intention dans le profil de l'acheteur, puis ouvre la fenêtre d'achat du produit cadeau ; sinon
		-- refus et message. Rien n'est donné ici : le reçu le fait. Aucun prix ni Id ne vient du client.
		Name = "GiftPrompt",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { id("key"), { Name = "userId", Kind = "int", Min = 1 } },
		RatePerSecond = 1, -- V0 (comme PromptExtraStands)
	},
	{
		-- L-1002 (Features.Revenge), absent du tableau 9.4 : à la victime, au moment du dépôt : un joueur lui a volé un objet
		-- dont elle peut acheter une copie (RevengeService, écran UI_Revenge). theftId = le seul argument de RevengeBuy ; le reste
		-- est pour l'affichage (income = $/s, entier, mutation et poids compris ; price = Robux ; effect = Id d'effet de
		-- Config/Mutations). Pas envoyé : aucune offre.
		Name = "RevengeOffer",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			id("theftId"),
			{ Name = "thiefUserId", Kind = "int" },
			{ Name = "thiefName", Kind = "string", Max = 64 },
			id("itemId"),
			{ Name = "income", Kind = "int", Min = 0 },
			{ Name = "price", Kind = "int", Min = 1 },
			{ Name = "weight", Kind = "number", Min = 0, Optional = true },
			{ Name = "effect", Kind = "string", Max = 64, Optional = true },
		},
	},
	{
		-- L-1002, absent du tableau 9.4 : clic sur « GET IT BACK ». Le client n'envoie que l'identifiant du vol ; RevengeService
		-- vérifie tout (vol de ce joueur sur ce serveur, délai, limite du jour, une fenêtre à la fois), sauvegarde la fiche, puis
		-- ouvre la fenêtre d'achat. Réponse : RevengeState.
		Name = "RevengeBuy",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { id("theftId") },
		RatePerSecond = 1, -- V0 (comme PromptExtraStands)
	},
	{
		-- L-1002, absent du tableau 9.4 : suite d'une offre, à la victime. state : « Opened » (fenêtre d'achat ouverte),
		-- « Cancelled » (fermée sans achat : l'offre peut être redemandée), « Busy » ou « Retry » (pas ouverte maintenant, de même),
		-- « Limit » ou « Expired » (offre finie), « Display » ou « Inventory » (copie livrée, et où ; peut arriver à un joueur
		-- revenu sur un autre serveur, sans RevengeOffer avant).
		Name = "RevengeState",
		Direction = "ServerToClient",
		Reliable = true,
		Args = { id("theftId"), { Name = "state", Kind = "string", Max = 16 } },
	},
	{
		-- L-1002 (Features.StealWin), absent du tableau 9.4 : au voleur d'un vrai joueur, au dépôt, juste avant ItemSecured du
		-- même objet : qui il a volé (écran UI_StealWin). Vol au bot ou à un magasin : pas envoyé.
		Name = "StealWin",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			{ Name = "victimUserId", Kind = "int" },
			{ Name = "victimName", Kind = "string", Max = 64 },
			id("itemId"),
			{ Name = "income", Kind = "int", Min = 0 },
		},
	},
	{
		-- Vague 46 (Cantin, 2026-11-14, agent a154), absent du tableau 9.4 : l'objet sorti d'un colis que portait le
		-- joueur vient d'être mis à l'abri en zone safe (UnboxService, rangé sous antivol). UiFeelController joue
		-- l'arrivée en zone safe (UI_Escape) avec l'icône et le nom de l'objet. Rien de sensible : l'objet est déjà
		-- révélé (porté au-dessus de sa tête, BB_Item), effet visuel du seul joueur concerné.
		Name = "ItemSecured",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			id("itemId"),
			-- a502 (Cantin, 26/11) : revenu de l'objet ($/s, entier, mutation et poids compris, Formulas.RoundIncome)
			-- calculé par le serveur ; la carte « ITEM SECURED! » le montre tel quel ; absent : le client le calcule.
			{ Name = "income", Kind = "int", Min = 0, Optional = true },
			-- a521 (L-405, bug du Play du lot 1) : poids de l'objet (kg, celui du profil) ; la carte l'écrit dans
			-- Card.Weight (Shared/ItemWeight.Format) ; absent (objet du tuto, ancien serveur) : Weight vide.
			{ Name = "weight", Kind = "number", Min = 0, Optional = true },
			-- a521 (L-405, Features.SecuredCardV2) : coup de chance (Shared/SecuredTier.LuckyFor, calculé par le serveur) :
			-- la carte passe au grand palier, « LUCKY! » ; absent : false.
			{ Name = "lucky", Kind = "boolean", Optional = true },
			-- L-999 (22/12, Features.SecuredBanner) : d'où vient l'objet, "Store" (magasin PNJ, UnboxService) ou "Player" (volé à
			-- un joueur ou au bot, PvPService). Le bandeau ne joue que pour "Store" ; absent : la carte.
			{ Name = "from", Kind = "string", Max = 8, Optional = true },
		},
	},
	{
		-- Vague 44 (a152, Cantin, 2026-11-14), absent du tableau 9.4 : invite « Take » (touche E) sur un objet
		-- exposé de SA boutique (DisplayController) : il quitte son présentoir pour l'inventaire (barre du bas si
		-- une case est libre). InventoryService revérifie tout (objet à lui et exposé, pas tenu par un voleur,
		-- personnage vivant à portée du présentoir, de la place dans l'inventaire).
		Name = "TakeDisplayItem",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { id("itemUid") },
		RatePerSecond = 4, -- V0 proposé, absent du doc
		Budget = "Models", -- a276 : budget « modèles » partagé (Budgets plus haut)
	},
	{
		-- a162 (MAJ 0), absent du tableau 9.4 : champ de saisie d'un code cadeau (UI_Settings ou UI_Rewards,
		-- CodeController). CodeService compare à Config/Codes, vérifie la fin et le code déjà pris, donne et note.
		Name = "RedeemCode",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { { Name = "code", Kind = "string", Max = 20 } }, -- Config/Codes.MaxLength
		RatePerSecond = 1, -- V0 proposé, absent du doc
	},
	{
		-- a162 (MAJ 0) : réponse à RedeemCode, au seul joueur. status = Redeemed, Invalid, AlreadyUsed, Expired ou
		-- Unavailable ; message = texte anglais de Config/Codes.Messages.
		Name = "CodeResult",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			{ Name = "status", Kind = "string", Max = 32 },
			{ Name = "message", Kind = "string", Max = MAX_MESSAGE_LENGTH },
		},
	},
	{
		-- Vague 51 (a164, DEV-120), absent du tableau 9.4 : le joueur confirme sa renaissance (2e appui sur
		-- UI_Rebirth.ConfirmButton, RebirthController). level = la renaissance confirmée (faites + 1) : une
		-- demande en retard ou en double est ignorée. RebirthService revérifie tout (Features.Rebirth, argent,
		-- objet requis, rien au sol, rien de porté ni de volé) ; coupé, le remote est ignoré.
		Name = "Rebirth",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { { Name = "level", Kind = "int", Min = 1, Max = 1000 } },
		RatePerSecond = 1, -- V0 proposé, absent du doc
	},
	{
		-- Agent a159 (L-163, décision de Clément du 2026-11-14), absent du tableau 9.4 : le propriétaire verrouille
		-- sa boutique (tuile Curtain devenue Lock, invite de ShopLockController sur sa porte). Aucun argument :
		-- SkillTreeService retrouve sa boutique et décide de tout (porte intacte, pas déjà verrouillée, recharge
		-- finie, durée selon son niveau).
		Name = "LockShop",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {},
		RatePerSecond = 2, -- V0 proposé, absent du doc
	},
	{
		-- Agent a166 (MAJ 1, DEV-101 ; Partie 2, 3.3), absent du tableau 9.4 : bouton WeeklyClaimButton de
		-- UI_Rewards. Aucun argument : RewardService vérifie que le coffre est allumé (Features.WeeklyChest),
		-- les 5 jours de connexion de la semaine (comptés par le serveur) et qu'il n'est pas déjà réclamé.
		Name = "ClaimWeekly",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {},
		RatePerSecond = 2, -- V0 proposé, absent du doc (comme ClaimDaily)
	},
	{
		-- Vague 59 (a192, L-184 point 1), absent du tableau 9.4 : la capture mise en scène, au coup du vigile (marqueur
		-- Impact de Catch, ou délai de secours ; arrestation de nuit : à son début), envoyée au seul joueur attrapé par
		-- GuardService. Rien de sensible : la capture est décidée. outcome = "Shelf", "Drop" ou "None" ; homeIn =
		-- secondes avant le renvoi à la base (0 : pas de renvoi) ; itemId = l'objet porté, s'il y en avait un.
		Name = "CatchScene",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			{ Name = "night", Kind = "boolean" },
			{ Name = "outcome", Kind = "string", Max = 8 },
			{ Name = "homeIn", Kind = "number", Min = 0, Max = 60 },
			{ Name = "itemId", Kind = "string", Max = MAX_ID_LENGTH, Optional = true },
			-- a252 (L-244) : le modèle de celui qui attrape (vigile, policier, conducteur), pour le plan large de la caméra.
			{ Name = "by", Kind = "Instance", Optional = true },
		},
	},
	{
		-- Vague 62 (a202, a204 ; L-198), absent du tableau 9.4 : la cinématique d'ouverture d'un colis, à TOUS les
		-- clients (tout le monde la voit). Rien de sensible : le tirage est fait et ne change plus. opener = qui ouvre
		-- (sa caméra joue la cinématique, il est protégé par le serveur) ; shopId = StoreId du magasin ; slotName = le
		-- rayon (« ShelfSlot_03 », ou le SlotId « <StoreId>/03 ») ; mutation = mutation d'effet (« » sans) ; weight en
		-- kg ; scale = taille finale du modèle (Shared/ItemWeight.ScaleFor) ; sizeClass = « Small », « Large » ou
		-- « Colossal » (ItemWeight.SizeClassFor) ; revealId = id de cette cinématique (RevealEnded, RevealDone).
		Name = "RevealStarted",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			{ Name = "opener", Kind = "Player" },
			id("shopId"),
			id("slotName"),
			id("itemId"),
			{ Name = "rarity", Kind = "string", Max = 32 },
			{ Name = "mutation", Kind = "string", Min = 0, Max = 32 },
			{ Name = "weight", Kind = "number", Min = 0, Max = 1e12 }, -- Cantin 07/12 : poids sans plafond (garde-fou Config/Weight.TailMax ; avant : 1_000_000)
			{ Name = "scale", Kind = "number", Min = 0, Max = 100 },
			{ Name = "sizeClass", Kind = "string", Max = 16 },
			id("revealId"),
			-- Vague 73 (a251, L-236) : plan de la nouvelle ouverture (Shared/UnboxPlan : actions, rareté montrée après chacune,
			-- cote finale), tiré par le serveur ; absent : la cinématique d'avant.
			{ Name = "plan", Kind = "string", Min = 0, Max = 256, Optional = true },
			-- a493 (Cantin, 26/11) : revenu de l'objet ($/s) tel que la boutique le comptera une fois rangé, calculé par le
			-- serveur (BB_Reveal.Income le montre tel quel) ; absent : le client le calcule comme avant.
			{ Name = "income", Kind = "number", Min = 0, Optional = true },
			-- a517 (Cantin, 27/11) : zone écrite « ZONE N » sur le colis offert (Shared/BoxZoneTag, plus haute que la meilleure zone
			-- du joueur) ; absent : aucune étiquette (le colis d'un rayon la lit dans son attribut BoxZone).
			{ Name = "boxZone", Kind = "number", Min = 1, Max = 99, Optional = true },
			-- L-441, L-538 (Cantin 28/11, variante B) : zone du magasin PNJ (1 à 6) d'un colis de rayon, pour l'échelle
			-- d'AFFICHAGE de la luck et de la cote (Shared/ZoneLuckScale) ; posée par StoreHeistService.startReveal seul,
			-- Features.ZoneLuckScale allumé ; absente : les vraies valeurs (caisse exclusive, roue, cadeaux).
			-- Cantin 29/11 (Features.WheelStoreReveal) : aussi pour le colis de la roue (MonetizationService.startReveal),
			-- zone de l'objet tiré.
			{ Name = "scaleZone", Kind = "number", Min = 1, Max = 6, Optional = true },
		},
	},
	{
		-- Vague 62 (a202, a204 ; L-198) : fin de la cinématique revealId, à tous les clients (RevealDone de
		-- l'ouvreur, plafond RevealMaxSeconds, départ ou mort de l'ouvreur) ; l'objet est alors sur sa tête.
		Name = "RevealEnded",
		Direction = "ServerToClient",
		Reliable = true,
		Args = { id("revealId") },
	},
	{
		-- L-953 (Clément 17/12, casse F27 ; Features.StoreSmash / StoreSmashDev ; absents du tableau 9.4) : casse d'un magasin
		-- PNJ par l'objet ouvert puis porté. Quatre remotes serveur → client, jamais envoyés interrupteur coupé. Début d'une
		-- session, à TOUS les clients, et au joueur qui arrive pendant une session (reprise : suivi de ses impacts dans
		-- l'ordre, puis de StoreSmashExit s'il y a lieu). opener = l'ouvreur ; shopId = StoreId du magasin ; smashId = id de
		-- la session (le RevealId de l'ouverture) ; itemId, weight, mutation (mutation d'effet, « » sans) : le résultat du
		-- serveur ; start = heure du serveur (GetServerTimeNow) du début ; anchor = pied de l'objet pendant sa croissance ;
		-- seed = graine de la cadence des ouvriers. Durée, avance et variante : Shared/StoreSmash/Volume, des deux côtés.
		Name = "StoreSmashStarted",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			{ Name = "opener", Kind = "Player" },
			id("shopId"),
			id("smashId"),
			id("itemId"),
			{ Name = "weight", Kind = "number", Min = 0, Max = 1e12 },
			{ Name = "mutation", Kind = "string", Min = 0, Max = 32 },
			{ Name = "start", Kind = "number" },
			{ Name = "anchor", Kind = "Vector3" },
			{ Name = "seed", Kind = "int", Min = 0, Max = 2147483647 },
		},
	},
	{
		-- L-953 : un impact validé par le serveur (volume de l'objet contre le magasin), dans l'ordre. at = secondes depuis
		-- start ; position, rotation (axe × angle, radians) et size = le volume orienté au moment du contact ; count =
		-- pièces touchées ; flags = 1 magasin entier, 2 enseigne, 4 vitre, 8 pendant le portage. Jamais une référence de pièce.
		Name = "StoreSmashImpact",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			id("smashId"),
			{ Name = "at", Kind = "number", Min = 0 },
			{ Name = "position", Kind = "Vector3" },
			{ Name = "rotation", Kind = "Vector3" },
			{ Name = "size", Kind = "Vector3" },
			{ Name = "count", Kind = "int", Min = 0, Max = 100000 },
			{ Name = "flags", Kind = "int", Min = 0, Max = 15 },
		},
	},
	{
		-- L-953 : le porteur est sorti du magasin après des dégâts, une seule fois par session : les ouvriers réparent à
		-- partir de at (heure du serveur) ; StoreSmashEnded suit Config/StoreSmash.RepairSeconds s plus tard.
		Name = "StoreSmashExit",
		Direction = "ServerToClient",
		Reliable = true,
		Args = { id("smashId"), { Name = "at", Kind = "number" } },
	},
	{
		-- L-953 : fin de la session smashId (réparation finie, aucun dégât, mort, départ, erreur ou nouvelle ouverture) :
		-- chaque client restaure le magasin et retire son rendu.
		Name = "StoreSmashEnded",
		Direction = "ServerToClient",
		Reliable = true,
		Args = { id("smashId") },
	},
	{
		-- Vague 62 (a202, a204 ; L-198) : l'ouvreur a vu sa cinématique jusqu'au bout (marqueur Land, ou fin du
		-- repli). Le serveur n'accepte que l'ouvreur de cette cinématique, une fois ; sinon il attend son plafond.
		Name = "RevealDone",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { id("revealId") },
		RatePerSecond = 2, -- V0 proposé, absent du doc
	},
	{
		-- Vague 63 (a206, L-192 Q3, L-202 point 4), absent du tableau 9.4 : DisplayButton d'un objet de la réserve
		-- (UI_Displayed.Panel.Reserve) : itemUid va sur le présentoir libre et débloqué le plus proche. DisplayService
		-- vérifie tout (objet de SA réserve, ni exposé, ni au coffre-fort, ni sous antivol ; sa parcelle ; un présentoir
		-- libre et débloqué, sinon Notify « No free display » et rien ne bouge).
		Name = "PlaceFromReserve",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { id("itemUid") },
		RatePerSecond = 4, -- V0 proposé, absent du doc (comme PlaceItemAuto)
		Budget = "Models", -- a276 : budget « modèles » partagé (Budgets plus haut)
	},
	{
		-- a314 (L-292, L-271), absent du tableau 9.4 : SellButton d'une ligne de UI_Displayed (objet exposé ou de la
		-- réserve) : le client demande le prix de vente à montrer dans la confirmation. PawnShopService le calcule
		-- (même prix qu'au comptoir du receleur) et répond par DisplayedSellPrice.
		Name = "DisplayedSellAsk",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { id("itemUid") },
		RatePerSecond = 4, -- V0 proposé, absent du doc
	},
	{
		-- a314 : réponse à DisplayedSellAsk. sellable = false : l'objet ne peut pas se vendre (price = 0).
		Name = "DisplayedSellPrice",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			id("itemUid"),
			{ Name = "price", Kind = "number", Min = 0 },
			{ Name = "sellable", Kind = "boolean" },
		},
	},
	{
		-- a314 : YesButton de la confirmation : vendre cet objet. PawnShopService vérifie tout (objet à lui, règles du
		-- receleur sauf la distance ; exposé : retiré de son présentoir, pas tenu par un voleur), recalcule le prix,
		-- retire l'objet et verse l'argent dans la même exécution (une seule vente par objet), puis répond par
		-- DisplayedSold.
		Name = "DisplayedSell",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { id("itemUid") },
		RatePerSecond = 4, -- V0 proposé, absent du doc
	},
	{
		-- a314 : résultat de DisplayedSell. sold = false : refusée, rien n'a changé (amount = 0).
		Name = "DisplayedSold",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			id("itemUid"),
			{ Name = "amount", Kind = "number", Min = 0 },
			{ Name = "sold", Kind = "boolean" },
		},
	},
	{
		-- Vague 64 (a214, bulles ×N du tapis ; Config/Bubbles), absent du tableau 9.4 : une bulle apparaît pour le seul
		-- joueur en séance sur le tapis. Rien de sensible : la valeur est tirée par le serveur, qui seul verse le gain.
		-- lifetime = secondes avant qu'elle disparaisse (Bubbles.Lifetime).
		-- 12/12 (Features.BubblesPaid) : price = prix en Robux d'une bulle payante (Config/Monetization.BubblesPaid), absent
		-- pour une bulle gratuite ; le client l'affiche seulement : c'est le serveur qui ouvre la fenêtre d'achat.
		Name = "BubbleSpawn",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			id("bubbleId"),
			{ Name = "multiplier", Kind = "int", Min = 1, Max = 1000 },
			{ Name = "lifetime", Kind = "number", Min = 0, Max = 60 },
			{ Name = "price", Kind = "int", Min = 1, Max = 100000, Optional = true },
		},
	},
	{
		-- Vague 64 (a214) : la bulle bubbleId s'en va. reason = « Claimed » (prise : gain = Vitesse versée), « Expired »
		-- (personne ne l'a prise à temps) ou « Cleared » (le joueur a quitté le tapis).
		Name = "BubbleGone",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			id("bubbleId"),
			{ Name = "reason", Kind = "string", Max = 16 },
			{ Name = "gain", Kind = "number", Min = 0, Optional = true },
		},
	},
	{
		-- Vague 64 (a214) : clic sur une bulle. BubbleService vérifie tout (bulle à lui, pas expirée, pas déjà prise,
		-- joueur toujours sur le tapis, Bubbles.ClaimMinGap) et calcule le gain lui-même.
		-- 12/12 (Features.BubblesPaid) : sur une bulle payante, mêmes contrôles, puis le serveur ouvre la fenêtre d'achat de
		-- son produit (au plus une par Bubbles.PaidPromptGap s) ; rien n'est donné ici, seulement au reçu.
		Name = "ClaimBubble",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { id("bubbleId") },
		RatePerSecond = 4, -- V0 proposé, absent du doc (au plus 2 bulles à la fois, une toutes les 2 à 3 s)
	},
	{
		-- Vague 73 (a254, L-240 point 3 ; Shared/Announce, AnnounceController), absent du tableau 9.4 : une annonce à
		-- tout le serveur dans UI_Announce. message en RichText (balises <font>), detail = petite ligne, icon = noms de
		-- Decals séparés par « | » (vide : l'icône de Clément), plain = message sans balises (repli Notify du client).
		Name = "Announce",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			{ Name = "message", Kind = "string", Max = 400 },
			{ Name = "detail", Kind = "string", Min = 0, Max = 120 },
			{ Name = "icon", Kind = "string", Min = 0, Max = 160 },
			{ Name = "plain", Kind = "string", Max = MAX_MESSAGE_LENGTH },
			-- a457 (L-335 point 2) : durée à l'écran en s, pour cette annonce seulement (l'aube : Config/Announce.DawnBoxHold) ;
			-- absente : Config/Announce.Hold.
			{ Name = "hold", Kind = "number", Min = 0, Max = 30, Optional = true },
			-- a457 (L-379) : true = sortie qui défile au bout de hold s (Config/Announce.DawnBoxScroll) ; absent : fermeture d'avant.
			{ Name = "scroll", Kind = "boolean", Optional = true },
		},
	},
	{
		-- a543 (L-495, liaison L-405) : annonce d'un gros objet ramené sur un AUTRE serveur (CrossServerAnnounce), dans
		-- UI_Announce.BigAnnounce de Clément (carte de UI_Escape.Card, objet en 3D) ; sans BigAnnounce : Banner avec
		-- message, detail, icon et plain, comme le remote Announce. who = « {player} got {a} » (Message), name = nom de
		-- l'objet (mutation comprise), income = $/s calculé par le serveur, weight = kg (0 : sans poids).
		Name = "BigAnnounce",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			{ Name = "message", Kind = "string", Max = 400 },
			{ Name = "detail", Kind = "string", Min = 0, Max = 120 },
			{ Name = "icon", Kind = "string", Min = 0, Max = 160 },
			{ Name = "plain", Kind = "string", Max = MAX_MESSAGE_LENGTH },
			id("itemId"),
			{ Name = "who", Kind = "string", Min = 0, Max = 120 },
			{ Name = "name", Kind = "string", Min = 0, Max = 120 },
			{ Name = "income", Kind = "number", Min = 0 },
			{ Name = "weight", Kind = "number", Min = 0 },
		},
	},
	{
		-- Vague 80 (a266, DEV-132), absent du tableau 9.4 : bouton ClaimButton d'une ligne de UI_Quests. slot = place de la
		-- quête (1 à Config/Quests.PerDay) ; QuestService vérifie qu'elle est finie et pas réclamée, puis donne la récompense.
		-- Aucune progression ne vient du client.
		Name = "ClaimQuest",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { { Name = "slot", Kind = "int", Min = 1, Max = 3 } },
		RatePerSecond = 2, -- V0 proposé (Cantin, 20/11), comme ClaimDaily
	},
	{
		-- Vague 80 (a266, DEV-141), absent du tableau 9.4 : SpinButton de UI_Wheel. Aucun argument : WheelService vérifie
		-- qu'un tour est permis (gratuit du jour, sinon un tour en plus), tire le secteur et donne le lot.
		Name = "SpinWheel",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {},
		RatePerSecond = 1, -- V0 proposé (Cantin, 20/11)
	},
	{
		-- Vague 80 (a266, DEV-141) : résultat d'un tour, au seul joueur qui a tourné, déjà donné. sector = secteur tiré
		-- (1 à 8, Config/Wheel.Sectors) ; message = le lot (anglais). Le client anime la roue jusqu'à ce secteur.
		Name = "WheelResult",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			{ Name = "sector", Kind = "int", Min = 1, Max = 8 },
			{ Name = "message", Kind = "string", Min = 0, Max = MAX_MESSAGE_LENGTH },
		},
	},
	{
		-- Vague GC6 (a410, MAJ 7), absent du tableau 9.4 : la fenêtre du jeu passe au premier plan (true) ou le quitte
		-- (false) (NotificationController). NotificationService n'en tire qu'une chose : un objet volé dans la boutique
		-- d'un joueur hors du premier plan lui est signalé par une notification Roblox. Rien d'autre ne le lit.
		Name = "ReportFocus",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { { Name = "focused", Kind = "boolean" } },
		RatePerSecond = 2, -- V0 proposé (Cantin, 23/11)
	},
	{
		-- Cantin 22/12 (Features.NotificationAskAtGift) : la fenêtre d'accord aux notifications de Roblox va être montrée à ce
		-- joueur (NotificationController). NotificationService note NotificationAsked dans son profil, si la demande était due :
		-- jamais remontrée. Un client qui ment ne change que sa propre demande.
		Name = "NotificationPrompted",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {},
		RatePerSecond = 1,
	},
	{
		-- a414 (vague GC7, Features.Analytics), absent du tableau 9.4 : étape d'un entonnoir que seul le client voit (écran de
		-- chargement fermé, boutique ouverte, offre regardée, bouton d'achat ; FunnelController). step = clé de
		-- Config/Funnels.ClientSteps (toute autre est ignorée) ; value = secondes de chargement (Loaded seulement).
		-- FunnelService n'en tire que des mesures (AnalyticsService), jamais d'argent ni d'état de jeu.
		Name = "FunnelStep",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {
			{ Name = "step", Kind = "string", Max = 24 },
			{ Name = "value", Kind = "number", Min = 0, Max = 100000, Optional = true },
		},
		RatePerSecond = 4, -- V0 proposé (Cantin, 23/11) ; FunnelService borne aussi à Funnels.ClientStepsPerMinute
	},
	{
		-- a411 (vague GC6, L-113), absent du tableau 9.4 : choix d'une zone dans l'écran de la cabine d'essayage.
		-- zone = 1 à 6 ; DisguiseService vérifie tout (compétence FittingRoom, cabine de SA boutique, zone ouverte par
		-- ses renaissances, recharge, un déguisé par zone, jour) puis déguise et déplace le joueur.
		Name = "Disguise",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { { Name = "zone", Kind = "int", Min = 1, Max = 6 } },
		RatePerSecond = 1, -- V0 proposé (Cantin, 23/11)
	},
	{
		-- a411 (vague GC6, L-113 point 3), absent du tableau 9.4 : maintien de l'invite « Call the police » d'un magasin
		-- PNJ par un joueur déguisé. storeName = nom du modèle du magasin (STORE_Z<n>_<Id>) ; étape obligatoire comme
		-- les autres maintiens. DisguiseService vérifie le déguisement, la zone, la distance, le regard et la durée.
		Name = "Denounce",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { id("storeName"), holdPhase() },
		RatePerSecond = 4, -- V0 proposé (Cantin, 23/11)
	},
	{
		-- a475 (L-371), absent du tableau 9.4 : un objet vient d'être ramené en zone safe (CelebrationService, à tous les
		-- joueurs) ; VfxController tire les feux d'artifice aux points FireworksPoint de la map. Visuel seulement.
		-- Lot H (F-088, Features.FireworksRarity / …Dev) : `rarity` = Id de rareté de l'objet ramené, lu par le serveur dans
		-- Config/Items (jamais venu d'un client : ce remote va du serveur aux clients) ; VfxController teinte les émetteurs
		-- RarityTint et saute ceux sous leur MinRarity. Absent (interrupteur coupé) : feux comme avant.
		Name = "Fireworks",
		Direction = "ServerToClient",
		Reliable = true,
		Args = { { Name = "rarity", Kind = "string", Max = 32, Optional = true } },
	},
	{
		-- a522 (L-455), absent du tableau 9.4 : un autre joueur vient de ramener un objet en zone safe
		-- (CelebrationService, à tous sauf lui, au plus un toutes les Config/Announce.ServerWin.Gap s) ; ServerWinController
		-- joue Heist_ServerWin en 3D à `position` (là où il a passé la ligne safe). Son seulement.
		Name = "ServerWin",
		Direction = "ServerToClient",
		Reliable = true,
		Args = { { Name = "position", Kind = "Vector3" } },
	},
	{
		-- L-604 (Features.Lockpick / LockpickDev), absent du tableau 9.4 : invite « Pick Lock » sur son objet posé sous
		-- antivol. LockpickService vérifie l'interrupteur, l'objet (le sien, au sol, antivol en cours), la portée, les
		-- essais (Config/Lockpick.MaxAttempts), la pause entre deux parties et qu'aucune partie ne court déjà.
		Name = "LockpickStart",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { id("itemUid") },
		RatePerSecond = 2, -- V0 proposé (L-604)
	},
	{
		-- L-604 : un appui (E ou PressButton) pour l'étape `step`, à l'heure serveur `pressTime` vue par le client.
		-- LockpickService ignore une étape qui n'est pas l'étape en cours (un seul appui compte par étape), borne
		-- pressTime à [réception − Config/Lockpick.MaxLag, réception] et juge lui-même contre la zone qu'il a tirée.
		-- L-604, suite (LockpickOnOpen) : le même appui pour le test `step` de la série jouée pendant l'ouverture d'un
		-- colis ; Reveal/OpenPick le juge de la même façon (Config/Lockpick.OnOpen).
		Name = "LockpickPress",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {
			{ Name = "step", Kind = "int", Min = 1, Max = 10 },
			{ Name = "pressTime", Kind = "number", Min = 0 },
			-- Cantin 18/12 (mesure LockpickSeries) : appareil du joueur, 1 tactile, 2 clavier et souris, 3 manette ; facultatif,
			-- lu par Reveal/OpenPick pour la mesure seulement (aucun effet en jeu ; une valeur fausse ne fausse que sa statistique).
			{ Name = "device", Kind = "int", Min = 1, Max = 3, Optional = true },
		},
		RatePerSecond = 4, -- V0 proposé (L-604) : une partie fait au plus 3 appuis en ~4 s
	},
	{
		-- L-604 : état de la partie, au seul joueur qui crochète. kind : "Step" (nouvelle étape : zone et aiguille),
		-- "Picked" (cadenas crocheté), "Fail" (raté, trop lent ou objet parti ; message). origin = heure serveur où
		-- l'aiguille est à 0°, turn = s par tour, center et half = zone en degrés, deadline = limite de l'étape.
		-- L-604, suite (LockpickOnOpen) : aussi les tests de la série jouée pendant l'ouverture d'un colis (Reveal/OpenPick),
		-- au seul ouvreur : "Step" (test suivant ; message = bonus gagné, « +1.5 LUCK », vide au 1er), "Picked" (dernier
		-- test réussi, plafond atteint), "Fail" (test raté ou trop lent : la série s'arrête, ce qui est gagné reste).
		Name = "LockpickRound",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			{ Name = "kind", Kind = "string", Max = 8 },
			{ Name = "step", Kind = "int", Min = 0, Max = 10 },
			{ Name = "steps", Kind = "int", Min = 0, Max = 10 },
			{ Name = "origin", Kind = "number", Min = 0 },
			{ Name = "turn", Kind = "number", Min = 0 },
			{ Name = "center", Kind = "number", Min = 0, Max = 360 },
			{ Name = "half", Kind = "number", Min = 0, Max = 180 },
			{ Name = "deadline", Kind = "number", Min = 0 },
			{ Name = "message", Kind = "string", Min = 0, Max = MAX_MESSAGE_LENGTH },
		},
	},
	{
		-- L-394 / L-741 (Features.PlayerTitles) : EquipButton d'une carte de l'onglet TITLES de UI_Inventory. titleId =
		-- un Id de Config/Titles, "" = aucun titre. PlayerTitleService refuse un titre que le joueur ne possède pas (règle
		-- du serveur, Config/Titles.Owned), sauvegarde le choix et le montre à tous (attribut PlayerTitle).
		Name = "EquipTitle",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { { Name = "titleId", Kind = "string", Min = 0, Max = 32 } },
		RatePerSecond = 2, -- V0 proposé (Cantin, 11/12), absent du doc
	},
	{
		-- Cantin (11/12, Features.FeedbackBox) : message de la boîte aux lettres du hub (FeedbackController, UI_Feedback). Max =
		-- 4 octets × Config/Feedback.MaxLength (300 caractères UTF-8) ; FeedbackService nettoie, mesure en caractères, filtre
		-- (TextService), limite par jour et par minute, puis range dans la DataStore Feedback_v1.
		Name = "SendFeedback",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { { Name = "text", Kind = "string", Min = 1, Max = 1200 } },
		RatePerSecond = 1, -- V0 proposé (Cantin, 11/12), absent du doc
	},
	{
		-- Cantin (11/12) : réponse à SendFeedback, au seul joueur. status = Sent, Empty, TooShort, TooLong, Cooldown, DayLimit,
		-- FilterFailed, Unavailable ou Disabled ; message = texte anglais de Config/Feedback.Messages.
		Name = "FeedbackResult",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			{ Name = "status", Kind = "string", Max = 32 },
			{ Name = "message", Kind = "string", Max = MAX_MESSAGE_LENGTH },
		},
	},
	{
		-- Cantin (11/12, Features.AdminAnnounce) : SEND TO ALL SERVERS de la section ANNOUNCE du panneau admin
		-- (AdminController). Passe par AdminService.Run comme la commande Announce de Config/Admin (admin, journal, réponse
		-- AdminResult) ; un remote à part parce que le texte d'AdminCommand est un Id (64 octets). Max = 4 octets ×
		-- Config/AdminAnnounce.MaxLength (150 caractères UTF-8) ; seconds facultatif (DefaultSeconds). AdminAnnounceService
		-- nettoie, mesure en caractères, borne la durée, limite le débit par admin et filtre (TextService).
		Name = "AdminAnnounce",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {
			{ Name = "text", Kind = "string", Min = 1, Max = 600 },
			{ Name = "seconds", Kind = "number", Min = 0, Max = 1000, Optional = true },
			-- L-856 (Features.AdminPanelV5) : true = THIS SERVER (l'annonce n'est pas publiée aux autres serveurs) ; coupé : ignoré.
			{ Name = "here", Kind = "boolean", Optional = true },
		},
		RatePerSecond = 1, -- V0 proposé (Cantin, 11/12), absent du doc
	},
	{
		-- Cantin (11/12, Features.AdminAnnounce) : annonce d'un admin (texte déjà filtré), à tous les joueurs du serveur ;
		-- seconds = temps d'affichage qui reste. AdminAnnouncementController la montre en haut de l'écran, au-dessus de
		-- toutes les UI ; la nouvelle remplace l'ancienne.
		Name = "AdminAnnouncement",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			{ Name = "text", Kind = "string", Max = 600 },
			{ Name = "seconds", Kind = "number", Min = 0, Max = 130 }, -- 12/12 : Config/AdminAnnounce.MaxSeconds = 120
			-- L-856 (annonces façon chat, UI_AnnounceChat) : UserId et nom de l'admin qui écrit (tête et nom de la ligne).
			{ Name = "by", Kind = "number", Min = 0, Optional = true },
			{ Name = "byName", Kind = "string", Max = 64, Optional = true },
		},
	},
	{
		-- L-892 point 7 / L-857 (panneau Admin v6, Clément 13/12) : demande d'un onglet v6 du panneau admin (AdminController,
		-- Admin/PanelV6). tab = Id de l'onglet (« Log », …) ; a, b, c = arguments de l'onglet (Config/Admin.PanelV6). AdminPanelService
		-- revérifie à chaque appel l'admin de Config/Admin.UserIds, l'interrupteur de l'onglet et un débit par admin ; un non-admin
		-- est ignoré. Réponse : AdminPanelData (listes) ou AdminResult (refus).
		Name = "AdminPanel",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {
			{ Name = "tab", Kind = "string", Max = 16 },
			{ Name = "a", Kind = "string", Min = 0, Max = MAX_ID_LENGTH, Optional = true },
			{ Name = "b", Kind = "string", Min = 0, Max = 16, Optional = true },
			{ Name = "c", Kind = "string", Min = 0, Max = 16, Optional = true },
		},
		RatePerSecond = 2, -- V0 (L-857) : le serveur ajoute Config/Admin.PanelV6.QueryGap par admin
	},
	{
		-- L-857 : réponse d'AdminPanelService au seul admin qui a demandé : tab, et le contenu de l'onglet en JSON (HttpService).
		Name = "AdminPanelData",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			{ Name = "tab", Kind = "string", Max = 16 },
			{ Name = "json", Kind = "string", Min = 0, Max = 100000 },
		},
	},
	{
		-- Cantin (12/12, Features.GroupGiftClaim) : ClaimButton de UI_Rewards.GiftPage (ou le bouton gris de repli du code).
		-- Aucun argument : GroupGiftService relit le groupe du studio tout de suite (membre seulement), refuse un profil qui
		-- a déjà son cadeau (champ GroupGift) et donne ×2 de chance personnelle 30 min ; réponse par Notify et attributs.
		Name = "ClaimGroupGift",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {},
		RatePerSecond = 1, -- V0 (12/12) : chaque appel peut lire le groupe (appel web)
	},
	{
		-- Cantin 13/12 (audit I2x, Features.InventoryStateResend) : le client demande une fois, au démarrage, l'état de son
		-- inventaire s'il a manqué le premier envoi (InventoryStateText). Aucun argument ; InventoryService ne renvoie que
		-- le texte déjà calculé, une fois par session.
		Name = "InventoryStateAsk",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {},
		RatePerSecond = 1,
	},
	{
		-- Clément 14/12 (Features.ShopLikes / ShopLikesDev) : invite « Like » du socle BEST ITEM d'une boutique (ShopLikeController).
		-- plotIndex = attribut PlotIndex de la parcelle. ShopLikeService vérifie le propriétaire (un autre joueur présent), la
		-- distance au point du like (Config/ShopLikes.MaxDistance), le like déjà donné et la mémoire pleine.
		Name = "LikeShop",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { index("plotIndex") },
		RatePerSecond = 2, -- V0 (14/12) : un like se donne une fois par boutique ; 2/s laisse passer un double appui
	},
	{
		-- Clément 14/12 (Features.ShopLikes) : au seul joueur qui a liké la boutique de ownerUserId (au like, au chargement de son
		-- profil, à l'arrivée de cette boutique) ; son client coupe l'invite de cette boutique. Rien de secret : son propre like.
		Name = "ShopLiked",
		Direction = "ServerToClient",
		Reliable = true,
		Args = { { Name = "ownerUserId", Kind = "int" } },
	},
	{
		-- L-856 (Features.AdminPollsTab) : LAUNCH POLL de l'onglet POLLS du panneau admin. Durée (s), question, 2 à 4 réponses
		-- (texte : 4 octets × Config/Admin.PanelV6.Polls.QuestionMax ou AnswerMax caractères). Forme seulement : AdminPollService
		-- revérifie l'admin de Config/Admin.UserIds, l'interrupteur, la durée (liste Durations), les longueurs, et filtre le texte.
		Name = "AdminPoll",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {
			{ Name = "seconds", Kind = "int", Min = 1, Max = 600 },
			{ Name = "question", Kind = "string", Max = 320 },
			{ Name = "answer1", Kind = "string", Max = 120 },
			{ Name = "answer2", Kind = "string", Max = 120 },
			{ Name = "answer3", Kind = "string", Min = 0, Max = 120, Optional = true },
			{ Name = "answer4", Kind = "string", Min = 0, Max = 120, Optional = true },
		},
		RatePerSecond = 1, -- V0 : un seul sondage à la fois par serveur (AdminPollService)
	},
	{
		-- L-856 (Features.AdminPollsTab) : vote d'un joueur (ChoiceButton de UI_Poll) : Id du sondage en cours et choix (1 à 4).
		-- Ouvert à tout joueur : AdminPollService refuse un sondage fini ou inconnu, un choix hors des réponses et un second vote.
		Name = "PollVote",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {
			{ Name = "pollId", Kind = "string", Max = MAX_ID_LENGTH },
			{ Name = "choice", Kind = "int", Min = 1, Max = 4 },
		},
		RatePerSecond = 2,
	},
	{
		-- L-856 : état du sondage à chaque joueur du serveur (JSON : Id, Question, Answers, Counts, Total, EndsAt, Ended, Mine ;
		-- texte déjà filtré) ; "" = plus de sondage (écran fermé). PollController (UI_Poll), Admin/PanelV6b (PollResultList).
		Name = "PollState",
		Direction = "ServerToClient",
		Reliable = true,
		Args = { { Name = "json", Kind = "string", Min = 0, Max = 4000 } },
	},
	{
		-- L-911 (Features.TreadmillAd) : AdButton de UI_TreadmillAd_F2R (TreadmillAdController). AdRewardService refuse : interrupteur
		-- coupé ou produit à 0, joueur pas en séance sur son tapis, boost de la pub en cours, pub déjà en cours ou demandée il y a
		-- moins de Monetization.TreadmillAd.Cooldown s ; sinon AdService montre la pub. Aucun argument : rien ne vient du client.
		Name = "TreadmillAdRequest",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {},
		RatePerSecond = 1,
	},
	{
		-- L-911 : réponse à TreadmillAdRequest, au seul joueur : nom de l'Enum.ShowAdResult (« ShowCompleted »…) ou raison du refus
		-- (« NotOnTreadmill », « Active », « Busy », « Cooldown », « Off », « Error »). La récompense arrive à part (reçu, attribut
		-- AdSpeedX2EndsAt du Player).
		Name = "TreadmillAdResult",
		Direction = "ServerToClient",
		Reliable = true,
		Args = { { Name = "result", Kind = "string", Max = 64 } },
	},
	{
		-- Cantin 17/12 tard (Features.AdminAnnounceClear / …Dev) : ClearAnnounceButton du panneau admin (AdminController). Aucun
		-- argument : AdminAnnounceService revérifie l'interrupteur et l'admin de Config/Admin.UserIds, retire les annonces écrites
		-- de cet admin sur ce serveur et, si sa dernière annonce est partie à tous les serveurs, partout (MessagingService).
		-- Réponse : AdminResult (« AnnounceClear »).
		Name = "AdminAnnounceClear",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {},
		RatePerSecond = 1, -- V0 (17/12)
	},
	{
		-- Cantin 17/12 tard (Features.AdminAnnounceClear) : retrait des annonces écrites par l'admin `by` (UserId) ;
		-- AdminAnnouncementController efface sa ligne ou son bandeau et vide celles de `by` en attente dans la file du haut
		-- (TopSlot). Les annonces automatiques ne sont jamais touchées.
		Name = "AdminAnnouncementClear",
		Direction = "ServerToClient",
		Reliable = true,
		Args = { { Name = "by", Kind = "number", Min = 0 } },
	},
	{
		-- Cantin 21/12 (Features.Gear) : se servir d'un équipement (Config/Gear). Le serveur (GearService) vérifie possession,
		-- recharge, outil en main, et choisit lui-même la cible.
		Name = "UseGear",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { id("gearId") },
		RatePerSecond = 4, -- V0
	},
	{
		-- Cantin 21/12 (Features.Gear) : acheter un équipement en argent du jeu (prix et argent vérifiés par GearService).
		Name = "BuyGear",
		Direction = "ClientToServer",
		Reliable = true,
		Args = { id("gearId") },
		RatePerSecond = 2, -- V0
	},
	{
		-- Cantin 21/12 (Features.WantedList) : intrus dans la boutique de ce joueur, envoyé par WantedService à lui seul, à
		-- chaque changement. inside false : il est sorti (croix rouge) ; holding : il porte un objet volé ici.
		Name = "Wanted",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			{ Name = "userId", Kind = "int" }, -- négatif pour les joueurs d'un test Studio
			{ Name = "name", Kind = "string", Max = MAX_ID_LENGTH },
			{ Name = "inside", Kind = "boolean" },
			{ Name = "holding", Kind = "boolean" },
			{ Name = "itemId", Kind = "string", Max = MAX_ID_LENGTH, Optional = true }, -- 23/12 : l'objet porté
		},
	},
	{
		-- L-999 (22/12, Features.PurchasedCard) : un pack d'argent acheté en Robux vient d'être donné à ce joueur
		-- (MonetizationService.CashPackShown) ; PurchasedCardController montre la carte UI_Obtained. Affichage seulement :
		-- amount = l'argent déjà ajouté ; message = la ligne d'avant, pour une place sans la carte.
		Name = "PurchaseShown",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			id("key"),
			{ Name = "amount", Kind = "number", Min = 0 },
			{ Name = "message", Kind = "string", Min = 0, Max = MAX_MESSAGE_LENGTH }, -- vide : MonetizationService.Card.send
		},
	},
	{
		-- Cantin 24/12 (Features.CashShortOffer, Shared/CashShort.Refuse) : un achat en argent du jeu vient d'être refusé à ce
		-- joueur faute d'argent, juste après son message. missing = les dollars qui manquent ; itemName = ce qu'il voulait ;
		-- icon = son image (Shared/CashShort.Refuse). CashShortController propose des packs d'argent. Affichage seulement : rien ne revient au serveur.
		Name = "CashShort",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			{ Name = "missing", Kind = "number", Min = 1 },
			{ Name = "itemName", Kind = "string", Max = MAX_MESSAGE_LENGTH, Optional = true },
			{ Name = "icon", Kind = "string", Max = MAX_ID_LENGTH, Optional = true },
		},
	},
	{
		-- Cantin 24/12 (Features.WeaponOfferOnFail, DisplayOfferOnFull ; Shared/MomentOffer.Send) : ce joueur vient d'être bloqué, juste
		-- après son message : moment = « Weapon » (vitrine du magasin de la zone `zone` pas cassée à temps) ou « Displays » (présentoirs
		-- pleins). MomentOfferController propose l'achat qui débloque. Affichage seulement : rien ne revient au serveur.
		Name = "MomentOffer",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			{ Name = "moment", Kind = "string", Max = 8 },
			{ Name = "zone", Kind = "number", Min = 1, Max = 99, Optional = true },
		},
	},
	{
		-- L-1048 (24/12, Features.FrictionMeasures) : ce que seul le client voit, pour des mesures (FrictionController ;
		-- TelemetryService/Telemetry/Friction). kind = « Menu » (menu de Roblox ouvert), « Open » (fenêtre du jeu ouverte), « Fps » (value =
		-- images par seconde), « Screen_<nom> » (fenêtre refermée tout de suite ; value = secondes) ; tout autre est ignoré. Jamais
		-- d'argent, d'état de jeu ni de texte du joueur : un client qui ment ne fausse que ses propres mesures, au débit borné du serveur.
		Name = "Friction",
		Direction = "ClientToServer",
		Reliable = true,
		Args = {
			{ Name = "kind", Kind = "string", Max = 24 },
			{ Name = "value", Kind = "number", Min = 0, Max = 1000, Optional = true },
		},
		RatePerSecond = 4,
	},
	{
		-- L-1036 (24/12, Features.LockDuelIntro) : l'écran de duel du verrou, envoyé une fois par piège à chaque joueur qui le voit
		-- (LockTrapService ; LockDuelController). startsAt = heure serveur de l'ouverture ; thief1 à thief5 = UserId des enfermés, le
		-- plus proche du propriétaire d'abord. Affichage seulement : rien ne revient au serveur. UserId négatifs en test Studio.
		Name = "LockDuel",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			{ Name = "duelId", Kind = "int" },
			{ Name = "ownerId", Kind = "int" },
			{ Name = "startsAt", Kind = "number" },
			{ Name = "thief1", Kind = "int" },
			{ Name = "thief2", Kind = "int", Optional = true },
			{ Name = "thief3", Kind = "int", Optional = true },
			{ Name = "thief4", Kind = "int", Optional = true },
			{ Name = "thief5", Kind = "int", Optional = true },
		},
	},
	{
		-- L-982 (24/12, Features.HomeRunScene, PoliceScene) : la scène de ce joueur, envoyée à lui seul (CutsceneService,
		-- CutsceneController). startAt = heure serveur de la première image, la même pour les deux ; otherId = UserId de l'autre
		-- (0 : police) ; at, yaw = la place où elle commence (boutique du coup, ou rue de la capture) ; homeAt, homeYaw = sa boutique ;
		-- film court du home run (HomeRunShort, scene = HomeRunHitter8 ou HomeRunVictim8) : at, yaw = les pieds de la personne frappée et le
		-- sens du coup ; chez le frappeur, homeAt, homeYaw = ses pieds et son regard ;
		-- itemId = l'objet qu'on volait. Affichage seulement : tout est déjà décidé.
		Name = "Cutscene",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			{ Name = "id", Kind = "int" },
			{ Name = "scene", Kind = "string", Max = 16 },
			{ Name = "startAt", Kind = "number" },
			{ Name = "otherId", Kind = "int" },
			{ Name = "at", Kind = "Vector3" },
			{ Name = "yaw", Kind = "number" },
			{ Name = "homeAt", Kind = "Vector3" },
			{ Name = "homeYaw", Kind = "number" },
			{ Name = "itemId", Kind = "string", Max = MAX_ID_LENGTH, Optional = true },
		},
	},
	{
		-- L-982 : le serveur arrête la scène de ce joueur (la nuit tombe).
		Name = "CutsceneStop",
		Direction = "ServerToClient",
		Reliable = true,
		Args = {
			{ Name = "id", Kind = "int" },
			{ Name = "reason", Kind = "string", Max = 16 },
		},
	},
}

-- a486 (économie « B/T ») : avec la table 2 de l'économie, la borne de `value` du remote AdminCommand suit
-- Config/Admin.MaxAmount (Config/Economy.Override, AdminMaxAmount : 1e30). Remplacée ici, après coup : la ligne
-- Max = 1e15 plus haut reste la table 1. Module chargé s'il est là (bancs à liste de modules fixe) ; avec la table 1
-- ou sans lui, rien ne change. Ce n'est que la forme de l'appel : AdminService revalide chaque montant.
do
	local found, module = pcall(function(): any
		return (script.Parent :: any).Parent:FindFirstChild("Config"):FindFirstChild("Economy")
	end)
	if found and module ~= nil then
		local ok, result = pcall(require, module :: any)
		local override: any = if ok and type(result) == "table" then (result :: any).Override else nil
		if type(override) == "table" and type(override.Version) == "number" and type(override.AdminMaxAmount) == "number" then
			for _, def in List do
				if def.Name == "AdminCommand" then
					for _, arg in def.Args do
						if arg.Name == "value" then
							arg.Max = override.AdminMaxAmount
						end
					end
				end
			end
		end
	end
end

-- L-771 (12/12, zone 7 « Japan », Features.Zone7) : les arguments « zone de 1 à 6 » (Max = 6 plus haut : scaleZone de
-- RevealPick et RevealStarted, zone de Disguise) acceptent la zone 7 quand elle est allumée (Config/Rarities.ZoneOdds[7] :
-- la même décision que Config/Zones). Remplacé ici, après coup ; éteinte ou sans le module (bancs) : rien ne change.
do
	local found, module = pcall(function(): any
		return (script.Parent :: any).Parent:FindFirstChild("Config"):FindFirstChild("Rarities")
	end)
	if found and module ~= nil then
		local ok, result = pcall(require, module :: any)
		local odds: any = if ok and type(result) == "table" then (result :: any).ZoneOdds else nil
		if type(odds) == "table" and odds[7] ~= nil then
			for _, def in List do
				for _, arg in def.Args do
					if (arg.Name == "scaleZone" or (def.Name == "Disguise" and arg.Name == "zone")) and arg.Max == 6 then
						arg.Max = #odds
					end
				end
			end
		end
	end
end

return {
	List = List,
	Budgets = Budgets,
}
