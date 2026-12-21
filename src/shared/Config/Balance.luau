--!strict
-- Constantes d'équilibrage générales (Partie 1, sections 5.1 à 5.8, 6.2, 9.4, 9.6, 9.7).
-- Durées en secondes, distances en studs, vitesses en WalkSpeed, fractions
-- entre 0 et 1 (0.03 = 3 %). Les valeurs propres à un domaine vivent dans
-- leur module : Training, Night, Bat, PvP, Tutorial, Upgrades.

local DeepFreeze = require(script.Parent.DeepFreeze)

-- a486 : table de l'économie à appliquer par-dessus les nombres de ce fichier (Config/Economy.Override : la table 2
-- quand elle est active). nil avec la table 1, ou sans le module (bancs à liste de modules fixe, comme dans
-- Config/Items) : les nombres écrits dans ce fichier, qui SONT la table 1, ne sont jamais remplacés.
local ECO: any = (function(): any
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild("Economy")
	end)
	if found and module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" and type(result.Override) == "table" and type(result.Override.Version) == "number" then
			return result.Override
		end
	end
	return nil
end)()

-- a500 : Config/GameEnv (le seul endroit qui dit DEV, TEST ou PROD) chargé s'il est là ; Profiles.DevGameId n'en est
-- plus qu'un alias (repli sans lui : le même nombre, bancs à liste de modules fixe).
local GAME_ENV: any = (function(): any
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild("GameEnv")
	end)
	if found and module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" and type(result.DevGameId) == "number" then
			return result
		end
	end
	return nil
end)()

export type BoxTier = "Standard" | "Premium" | "Luxe"

export type BoxTierInfo = {
	DisplayName: string, -- nom affiché, en anglais (L-036) ; la clé reste le Tier (Luxe)
	Look: string, -- aspect sur le rayon, avant la révélation de la rareté (7.3) ; description, jamais affichée
	Count: number, -- colis de ce type par magasin (5.3)
	GrabTime: number, -- durée de maintien pour le prendre (5.3)
}

local TIER_ORDER: { BoxTier } = { "Standard", "Premium", "Luxe" }

-- Clé = BoxTier (valeur de l'attribut `Tier` des ShelfSlot, 10.4)
-- a440 : avec Features.ZoneBoxEverywhere, plus rien ne lit BOX_TIERS ni TIER_ORDER en jeu (camion, cadeaux du jour, codes
-- en colis de zone) ; à supprimer quand l'interrupteur sera allumé en PROD (liste : rapport d'a440).
local BOX_TIERS: { [string]: BoxTierInfo } = {
	Standard = { DisplayName = "Standard", Look = "Carton brun", Count = 6, GrabTime = 0.3 },
	Premium = { DisplayName = "Premium", Look = "Carton bleu scellé", Count = 3, GrabTime = 0.6 },
	Luxe = { DisplayName = "Luxury", Look = "Caisse en bois cerclée d'or", Count = 1, GrabTime = 1.0 },
}

-- Vague 61 (a198, Cantin : « x2 la vitesse réelle par rapport à la fausse vitesse écrite en bas à gauche ») :
-- facteur unique de la vitesse RÉELLE (studs/s). La Speed affichée (HUD, panneaux, seuils des zones) ne change
-- pas ; la marche du joueur (Formulas.WalkSpeed, base et plafond compris : 16 → 32, 70 → 140) et tout ce qui court
-- contre lui (vigiles, vigiles de nuit, policier, conducteur du camion, bot, porteur, anti-triche) en sont
-- multipliés, chacun dans son Config (Zones, Chase, Night, Bot, TruckEvent, AntiCheat) ou, pour la vitesse imposée
-- par le tutoriel (Tutorial.GuardSpeed, à l'échelle 1), dans GuardService et WitnessService. Les distances et les
-- durées ne changent pas. 1 = tout comme avant. V0.
local REAL_SPEED_SCALE = 2

-- Cantin 10/12 (Features.CorridorSpeedScale / CorridorSpeedScaleDev) : « Regarde l'ancienne taille de la map entière,
-- seulement la zone des magasins, et la nouvelle taille de la zone actuelle ; la différence entre les deux, tu la réadaptes
-- pour la vitesse réelle dans le jeu. Pas la vitesse en bas à gauche, la vitesse réelle. » Choix de Cantin : « ×2,67,
-- couloir seulement ». Couloir des 6 zones mesuré dans le Studio DEV (10/12) : ancien (ServerStorage/_ANCIENNES_ZONES)
-- de x 20 à x 938 = 918 studs ; nouveau (Workspace/Map/Zone_1 à Zone_6) de x 22 à x 2 474 = 2 452 studs ; 2 452 / 918.
-- Allumé : Stats.RealSpeedScale (la marche hors zone safe et hors magasin, et tout ce qui court contre le joueur : vigiles,
-- vigiles de nuit, policier, conducteur du camion, porteur d'un objet volé ; Zones, Chase, Night, TruckEvent, vitesse
-- imposée du tuto dans GuardService et WitnessService) vaut REAL_SPEED_SCALE × CORRIDOR_SPEED_SCALE. Config/Bot le lit
-- aussi (le bot défend sa boutique, dans le hub : à passer sur HubRealSpeedScale s'il reste). Gardent leur vitesse :
-- la zone safe et le hub (SafeZoneSpeed), l'intérieur des magasins PNJ (StoreSpeedCap, qui prend SafeZoneSpeed), le garde
-- du corps de la boutique et le plancher de l'anti-triche (Stats.HubRealSpeedScale). La Speed affichée, les distances et
-- les durées ne changent pas. Lu une fois, au chargement (serveur et client : la même réponse ; un changement par
-- ConfigService est pris au prochain serveur). Coupé : facteur 1, tout comme avant.
local CORRIDOR_SPEED_SCALE = 1.4 -- Cantin 11/12 : « au lieu de fois 1,7, tu mets fois 1,4 et on reste sur ça » (1,7 plus tôt le 11/12 ; 2,671 = 2 452 / 918, longueurs du couloir)
-- Interrupteur `name` de Config/Features allumé ici (name, ou nameDev dans le jeu DEV, TEST ou LAB), lu une fois au chargement.
local featureOn: (string) -> boolean = (function(): (string) -> boolean
	-- Config/Features chargé s'il est là (bancs à liste de modules fixe : coupé). Jamais Config/ProductIds (il requiert ce
	-- module) : le jeu DEV, TEST ou LAB se lit dans Config/GameEnv (IsDevLike, la règle de ProductIds.IsDev en « Auto »).
	local features: any = nil
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild("Features")
	end)
	if not found or module == nil then
		found, module = pcall(function(): any
			return (script.Parent :: any).Features
		end)
	end
	if found and module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" then
			features = result
		end
	end
	local isDev = GAME_ENV ~= nil and GAME_ENV.IsDevLike == true
	return function(name: string): boolean
		return features ~= nil and (features[name] == true or (features[name .. "Dev"] == true and isDev))
	end
end)()
local CORRIDOR_ON: boolean = featureOn("CorridorSpeedScale")
local CORRIDOR_FACTOR = if CORRIDOR_ON then CORRIDOR_SPEED_SCALE else 1
-- Le facteur réel du couloir, calculé une fois : tous les lecteurs ont le même nombre au bit près (Zones.PanelCarrySpeed).
local CORRIDOR_REAL_SPEED_SCALE = REAL_SPEED_SCALE * CORRIDOR_FACTOR

-- L-873 (Clément 13/12, L-892 point 3 : « ×1,4 gardé, distances ramenées à la nouvelle longueur » ; Features.ShortCorridor
-- / ShortCorridorDev) : map courte du DEV, mesurée par MCP le 13/12 (lecture seule) : ZoneGate_1 à _6 à x 30,4 / 138,2 /
-- 328,2 / 553,2 / 783,2 / 1 033,2, fin x 1 351,2 (zones 107,8 / 190 / 225 / 230 / 250 / 318, couloir 1 320,8 au lieu de
-- 2 437,6 : rapport 0,5418) ; vitrines à |z| 64,5 au lieu de 120,4 (rapport 0,5357). Allumé, Config/Zones (ReturnDistance),
-- Chase (V3.HoldDistance), TruckEvent (arrivée, colis au sol) et Witness (foule, fuite) prennent leurs valeurs ramenées
-- (rapport et règle de chaque valeur : agents/fix-1412b/l873-rapport.md). CORRIDOR_SPEED_SCALE (1,4), les vitesses, les
-- temps de zone et l'économie ne changent pas. Coupé (PROD, ancienne map) : les valeurs d'avant, exactement.
local SHORT_CORRIDOR: boolean = featureOn("ShortCorridor")

local Balance = {
	-- L-873 : map courte du DEV (voir SHORT_CORRIDOR plus haut) ; lu au chargement par Zones, Chase, TruckEvent, Witness.
	ShortCorridor = SHORT_CORRIDOR,
	-- Rééquilibrage v2 (Cantin, 2026-11-14 ; docs/claude/notes/equilibrage-v2-proposition.md, section 3) :
	--   Speed affichée = Vitesse entraînée × M trail
	--   WalkSpeed      = min(70, 16 + 4 × log10(1 + Speed affichée / 100)) : « un zéro de plus = +4 de marche »
	--   Plus de banc ni de Force : dégâts d'un coup = P arme × M aura (× potion de force). Formulas.
	--   Ces nombres sont à l'échelle 1 : marche réelle = RealSpeedScale × la formule (32 au départ, 140 au plus).
	Stats = {
		-- vague 61, voir plus haut (V0) ; Cantin 10/12 : × CORRIDOR_SPEED_SCALE avec Features.CorridorSpeedScale (2 ou 2,8 ; 5,342 le 10/12)
		RealSpeedScale = CORRIDOR_REAL_SPEED_SCALE,
		-- Cantin 10/12 : la zone safe, le hub et l'intérieur des magasins gardent l'échelle de la vague 61 (toujours 2).
		HubRealSpeedScale = REAL_SPEED_SCALE,
		CorridorSpeedScale = CORRIDOR_FACTOR, -- Cantin 11/12 : 1,4 allumé (2,671 le 10/12), 1 coupé (Features.CorridorSpeedScale)
		BaseWalkSpeed = 16, -- à l'échelle 1
		MaxWalkSpeed = 70, -- à l'échelle 1 (plafond réel : 70 × RealSpeedScale) ; une sécurité : Speed 3,2Qa
		WalkPerDecade = 4, -- V0 proposé (note v2) : WalkSpeed gagné chaque fois que la Speed affichée est multipliée par 10
		SpeedScale = 100, -- V0 proposé (note v2) : Speed affichée à partir de laquelle la marche commence à monter
	},

	-- 5.2 : slot 1 = outil de casse équipé, slot 2 = batte
	Hotbar = {
		ToolSlot = 1,
		BatSlot = 2,
	},

	-- 5.2 et 9.4 : un tap = un coup
	Hit = {
		Range = 8, -- portée d'un coup (5.2)
		ServerMaxDistance = 10, -- distance acceptée par le serveur pour HitWindow (9.4)
		-- Plafond du serveur, pour tout le monde et pour toutes les cibles (vitrines, portes, camion, tour) :
		-- 5 coups par seconde (Cantin, 2026-11-14 ; avant : 10). C'est aussi le débit du remote HitWindow
		-- (Net/Definitions) et la cadence du client (HitController). Les PV des vitrines en dépendent (Zones).
		MaxHitsPerSecond = 5,
		-- Cantin 21/12 (Features.WindowHitSmooth), V0 : la vitrine est visée au clic, le coup part au marqueur Impact (0,3 s au
		-- plus, Shatter.Hit.ImpactMaxWait) et la place du joueur arrive au serveur par un autre chemin que le coup.
		Smooth = {
			RewindSeconds = 0.5, -- places du joueur gardées par le serveur : à portée de l'une d'elles, le coup compte
			HoldSeconds = 0.25, -- coup reçu trop loin : gardé ce temps, compté si le joueur arrive à portée
			DoorBurst = 3, -- porte de boutique : coups groupés acceptés (1 + SmoothJitter de HitWindow, Net/Definitions)
			PredictSeconds = 1, -- client : un coup montré d'avance dans la barre de PV et jamais compté est rendu après ce temps
		},
	},

	-- 5.3, 5.4, 9.4, 9.7 : vitrines PNJ et joueurs (WindowService)
	Window = {
		RegenPerSecond = 0.03, -- fraction des PV max régénérée chaque seconde
		-- Chrono de casse (Clément, liaison L-074, 2026-11-10 ; V0 à tester) : au premier coup sur une
		-- vitrine de magasin PNJ, il faut la casser en BreakTimer s, sinon elle revient à ses PV max.
		BreakTimer = 8, -- chrono de police (Cantin, 2026-11-14, passe 3 du rééquilibrage v2 ; avant : 13)
		RebuildDelay = 20, -- reconstruction après la fermeture du rideau
		HPSyncHz = 10, -- WindowHP envoyé en non fiable, 10 fois par seconde au plus
		-- V0 proposé (Cantin, 23/11 ; audit a271 point 7) : pendant la seule régénération (aucun coup ni autre changement
		-- depuis le dernier envoi), WindowHP part au plus RegenSyncHz fois par seconde, et toujours au retour aux PV
		-- pleins. Les coups restent à HPSyncHz.
		RegenSyncHz = 2,
		-- Une vitrine à la fois (Cantin, 06/12 ; Features.OneWindowAtATime, WindowService) : dès son premier coup compté
		-- sur la vitrine d'un magasin PNJ, un joueur ne fait plus aucun dégât à la vitrine d'un AUTRE magasin PNJ tant
		-- que la première n'est pas cassée (la règle « un seul braquage à la fois », Heist.OneAtATimeMessage, prend
		-- alors le relais) et que OneAtATimeDuration s ne sont pas passées depuis son DERNIER coup compté sur elle.
		-- Portes des boutiques des joueurs, camion et fourgon : pas concernés.
		OneAtATimeDuration = 20, -- V0 Cantin 06/12 (« environ 20 s ») : s après le dernier coup compté sur la vitrine commencée
		-- V0 Cantin 06/12, à valider (anglais, L-036) : message au joueur dont le coup est refusé ; %d = secondes restantes.
		OneAtATimeMessage = "Finish the window you started! (%ds)",
		OneAtATimeNoticeInterval = 1, -- V0 Cantin 06/12 : s, au plus un message par joueur sur cette durée
	},

	-- PV des vitrines des magasins PNJ (rééquilibrage v2, passe 3 du 2026-11-14 : chrono de police de 8 s ;
	-- V0 proposés, note equilibrage-v2-proposition.md, « Passe 3 du 14/11 (8 s) »). LES TROIS NOMBRES À
	-- REMPLACER quand la règle change (chrono de police, temps de casse) : Config/Zones en déduit tous les PV,
	-- rien d'autre à toucher.
	--   PV = dégâts du panneau (arme × aura du kit de la zone) × joueurs × temps × Hit.MaxHitsPerSecond
	--        / (1 + Window.RegenPerSecond × temps)
	--   zones 1 à 5 : 1 joueur, SoloBreakTime        → 27,197 × dégâts (27, 272, 3 264, 40 795, 543 933)
	--   dernière zone : LastZoneTeamSize joueurs, LastZoneBreakTime → 50,847 × dégâts (101 694 915)
	--   (avant le 28/11 : 6,5 s, soit 54,393 × dégâts, 108 786 611 ; passe 2, chrono de 13 s : 11 s partout, soit
	--   41,35 et 82,7 × dégâts : 41, 414, 4 962, 62 030, 827 068, 165.4M)
	-- À garder vrai : un joueur seul au panneau ne casse pas la dernière zone dans le chrono de police
	-- (Window.BreakTimer, 8 s en passe 3), même avec la potion de force : 14,6 s seul, 8,5 s avec la potion
	-- (43 coups à 3M, pour 41 au plus en 8 s avec la réserve du remote HitWindow).
	WindowHP = {
		SoloBreakTime = 6.5, -- s : zones 1 à 5, un joueur seul au niveau du panneau casse en ce temps
		-- Cantin, 28/11 : « très, très juste » à deux en zone 6 ; 6,5 → 6 s (environ 2 s de marge sur le chrono de 8 s
		-- au lieu de 1,5). Pas en dessous de 6 sans toucher à la potion : à 5,7 s, seul avec la potion casse en 8 s.
		LastZoneBreakTime = 6, -- s : dernière zone, l'équipe au niveau du panneau casse en ce temps
		LastZoneTeamSize = 2, -- joueurs de cette équipe au kit du panneau ; 01/12 (Cantin, V1) : seul possible avec Chainsaw ou Magma Hammer (Config/Tools)
	},

	-- 5.3 : panneau au-dessus de la vitrine. Vert si le joueur atteint la valeur
	-- conseillée, orange de 50 à 99 %, rouge en dessous.
	StorePanel = {
		OrangeFrom = 0.5,
	},

	-- 5.3 et 9.4 : braquage d'un magasin PNJ
	Heist = {
		-- Chrono « HEIST » après la casse (Cantin, 2026-11-21 : 6 → 10 s ; avant, 2026-11-14, rééquilibrage v2 : 10 → 6 s). Il part à la casse
		-- (il ne reprend plus la fin du chrono de police, Balance.Window.BreakTimer) ; le rideau tombe à la fin.
		Duration = 10,
		BreakerHeadStart = 1, -- avance exclusive du casseur (5.3, point 8 : proposition à valider en section 15)
		GrabMaxDistance = 8, -- GrabItem (9.4)
		-- Portée tolérée pendant un maintien (début et revérifications, pas la fin ; Cantin, 2026-11-14) : le serveur
		-- voit le perso en retard d'environ vitesse × latence. Tolérance = min(WalkSpeed × (ping + ReachLatencyPad), plafond),
		-- plafond = max(ReachToleranceMin, WalkSpeed × ReachToleranceSeconds), en plus de GrabMaxDistance et autour du volume Bounds. Aussi pour les colis au sol.
		ReachLatencyPad = 0.8, -- s, V0 (0,1 puis 0,3 puis 0,5 ; en Play le 14/11, jusqu'à 0,37 s de retard à ping 0 ; 0,8 s couvre aussi environ 400 ms de ping en ligne ; la télémétrie RemoteRefused dira s'il faut régler)
		-- Plafond qui suit la vitesse (Cantin, 2026-11-14, « une ouverture très clean ») : un plafond fixe de 8 studs
		-- était trop juste en courant vite (en Play le 14/11, à 65 studs/s, le serveur voyait le perso jusqu'à 15,7 studs
		-- pour une limite de 16). À 65 studs/s le plafond vaut 32,5 studs ; à 16 studs/s il reste 8. La fin du maintien
		-- reste stricte. La télémétrie RemoteRefused dira en ligne combien de « trop loin » restent, pour régler 0,5 s.
		ReachToleranceMin = 8, -- studs, V0 (plafond minimal, l'ancien ReachToleranceMax)
		ReachToleranceSeconds = 0.8, -- s, V0 (plafond = WalkSpeed × 0,8 s quand c'est plus que ReachToleranceMin ; 0,5 au départ)
		ShelfSlots = 10, -- ShelfSlot_01 à ShelfSlot_10 (10.4)
		TierOrder = TIER_ORDER,
		BoxTiers = BOX_TIERS,
		-- Un seul braquage à la fois (Cantin, 2026-11-11, L-099 point 3) : un joueur dont le braquage n'est
		-- pas fini ne fait aucun dégât à la vitrine d'un autre magasin PNJ. V0 proposés, absents du doc :
		-- le message (anglais, L-036 ; Clément choisira le texte final) et son délai minimal entre deux
		-- envois au même joueur (s).
		OneAtATimeMessage = "Easy there, greedy! Finish your heist first.",
		OneAtATimeCooldown = 3,
		-- a286 (L-216 point 10 ; Features.HeistPartnerBonus) : prime au complice. Quand le porteur range en base
		-- l'objet d'un magasin PNJ, chaque ami (HubService) entré dans ce magasin pendant la même ouverture reçoit
		-- PartnerBonusSeconds s du revenu de l'objet (L-235 du 2026-11-17 ; rien n'est versé au porteur en plus).
		-- PartnerBonusMessage : V0 du 2026-11-21 (anglais, L-036).
		PartnerBonusSeconds = 60, -- validé par Cantin, 21/11 (Features.HeistPartnerBonus allumé, a293)
		PartnerBonusMessage = "Partner bonus! +%s",
	},

	-- 9.5 : DataStore des profils joueurs (DataService), choisie selon le jeu Roblox (game.GameId).
	-- Remise à zéro des profils de la place DEV (Cantin, 2026-11-14, rééquilibrage v2) : le jeu DEV lit une
	-- autre DataStore, vide ; le jeu PROD (GameId 10774998269) et tout autre jeu gardent StoreName, à ne
	-- jamais changer. L'ancienne DataStore « PlayerData » du jeu DEV n'est ni effacée ni modifiée : pour y
	-- revenir, DevStoreName = "PlayerData". Pour une nouvelle remise à zéro du DEV : un nouveau nom.
	Profiles = {
		StoreName = "PlayerData", -- PROD : ne jamais le changer (un autre nom = profils vides)
		-- « Steal a Shop [DEV] » (liaison, L-001) ; a500 : alias de Config/GameEnv.DevGameId. Le jeu TEST (GameEnv.TestGameId)
		-- lit aussi DevStoreName (DataService, par GameEnv.IsDevLikeFor).
		DevGameId = if GAME_ENV ~= nil then GAME_ENV.DevGameId :: number else 10774974820,
		DevStoreName = "PlayerData_DEV_20261114",
	},

	-- 5.4 : séquence de casse, simulée côté client
	Shatter = {
		FreezeFrame = 0.06, -- arrêt sur image
		FlashDuration = 0.08, -- flash blanc
		CameraShakeDuration = 0.25,
		ShardFadeDelay = 1.5, -- les éclats restent au sol avant de s'effacer
		ShardFadeDuration = 1.2,
		LowEndShards = 10, -- mobile faible, ou au-delà de MaxFullShattersAtOnce
		MaxFullShattersAtOnce = 2,
		SoundPitchVariation = 0.1, -- ±10 %
	},

	-- 5.5 et 9.7 : vigile de jour (GuardService). Vitesses par zone : Zones.
	Guard = {
		PerThief = 1,
		MaxPerStore = 3,
		MaxActivePerServer = 6, -- 9.7
		PathRecomputeInterval = 0.3, -- PathfindingService sans ligne de vue : au plus un calcul toutes les 0,3 s (L-091)
		CatchDistance = 4, -- vérifiée côté serveur
		-- 2,4 s (Cantin, 2026-11-10 ; le doc disait 1,5) : le temps des animations de Clément, Knockdown
		-- (1,2 s) puis GetUp (1,2 s), pour que le joueur ne reparte pas en glissant pendant qu'il se relève.
		CatchStunDuration = 2.4,
		-- Poursuite sans fin (Cantin, 2026-11-11) : le vigile n'abandonne plus au bout de 20 s ni à 120 studs
		-- d'avance, seulement à la zone safe (ou à la fin du portage). Cette distance ne sert plus qu'à
		-- l'échelle de la jauge GuardMeter du HUD (HudController) : vide à cette distance, pleine à CatchDistance.
		GiveUpLead = 120,
		-- Seule exception à la poursuite sans fin (Cantin, 2026-11-13, « environ 10 secondes ») : le vigile sorti à
		-- la fin du chrono pour un intrus resté sans objet (ChaseIntruder) abandonne au bout de ce temps de
		-- poursuite (s). Si l'intrus prend un objet entre-temps, c'est une poursuite de porteur, sans fin.
		IntruderChaseTime = 10,
		HeartbeatDistance = 10, -- battements de cœur sous cette distance
		-- V0 proposé, absent du doc (liaison L-077, question posée à Clément) : où s'arrête le retour
		-- du vigile de jour, qui s'y efface en fondu. "Reserve" (b) : il traverse le magasin jusqu'à
		-- son GuardSpawn ; "Door" (a) : il s'arrête à la porte du magasin (`Door`, sinon la vitrine),
		-- côté rue. Passage fermé (rideau baissé, vitrine reconstruite) : devant la porte, dans les
		-- deux cas. Déjà dans le magasin quand il rentre : jusqu'au GuardSpawn, dans les deux cas.
		ReturnEnd = "Reserve",
		ReturnFadeTime = 0.6, -- V0 proposé, absent du doc : durée du fondu de sa disparition (s)
		-- Décision d'Ironix (2026-11-08) : le magasin ne se rouvre (vitrine reconstruite, rideau levé)
		-- qu'une fois tous ses vigiles de jour rentrés, puis ce nombre de secondes (V0).
		ReopenAfterReturn = 3,
	},

	-- 5.6 et 6.1 : porter un colis ou un objet volé
	Carry = {
		NPCBoxSpeedMultiplier = 0.9, -- −10 % avec un colis PNJ
		-- Objet volé à un joueur (ou au bot) : vitesse FIXE, la même pour tous, quels que soient la Vitesse,
		-- le trail, l'Adrénaline ou la potion du voleur (Cantin, 2026-11-13 : contre les voleurs trop rapides ;
		-- remplace le −25 % du doc, 6.1). V0 proposé : 16 = la vitesse d'un joueur neuf, à régler en test.
		-- vague 61 : 16 à l'échelle 1 (32 à × 2) ; Cantin 10/12 : hors zone safe, × CORRIDOR_SPEED_SCALE avec
		-- Features.CorridorSpeedScale (44,8 ; 85,5 le 10/12) ; dans la zone safe, SafeZoneSpeed (34) comme avant
		StolenItemWalkSpeed = 16 * CORRIDOR_REAL_SPEED_SCALE,
		CanJump = true,
		-- V0 proposé, absent du doc (L-071, point 4) : espace (studs) entre le haut de la tête et le
		-- dessous du colis ou de l'objet porté (CarryAttachment), soudé à la tête. À régler sur la
		-- hauteur des mains de CarryIdle et CarryRun (bras levés), quand Clément les livre.
		HeadGap = 0.25,
	},

	-- 5.8 : présentoirs, inventaire, receleur. Améliorations : Upgrades.
	Display = {
		StartSlots = 4,
		MaxSlots = 20,
		InventoryMax = 30, -- objets non exposés
		FenceIncomeMultiplier = 120, -- le receleur rachète un objet 120 × son $/s
	},

	-- 9.6 : contrôle des déplacements (AntiCheatService)
	AntiCheat = {
		CheckInterval = 0.25,
		SpeedTolerance = 1.25, -- distance acceptée = vitesse autorisée × 1,25
		MaxAnomalies = 3, -- 3 anomalies…
		AnomalyWindow = 5, -- … en 5 s : retour à la dernière position valide, colis rendu
		TeleportDistance = 30, -- saut entre deux contrôles qui rend le colis ou l'objet
	},

	-- a426 (L-319, décision de Clément du 23/11) : vitesse dans une zone `SafeZone` (StatsService ; interrupteur
	-- Features.SafeZoneSpeed). Dehors, chacun garde la sienne (formule, trail) et le voleur la vitesse fixe de Carry.
	SafeZoneSpeed = {
		-- V0 proposé (Cantin, 24/11) : vitesse commune à tous dans la zone, à la place de la formule (Vitesse et
		-- trail) : 20 à l'échelle 1 (40 à × 2), un peu plus qu'un joueur neuf (16). Les modificateurs (Adrénaline,
		-- colis PNJ, étourdi) s'appliquent ensuite.
		WalkSpeed = 20 * REAL_SPEED_SCALE,
		-- V0 proposé (Cantin, 24/11) : objet pris chez un joueur (ou au bot), porté dans la zone : WalkSpeed × 0,85
		-- (34), à la place de Carry.StolenItemWalkSpeed ; la victime (40, 50 avec l'Adrénaline) le rattrape.
		StolenItemMultiplier = 0.85,
		-- V0 proposé (Cantin, 24/11) : le serveur regarde qui est dans la zone toutes les 0,2 s.
		CheckInterval = 0.2,
	},

	-- Cantin 09/12 (Features.StoreSpeedCap / StoreSpeedCapDev ; StatsService, Guard/StoreSpeed) : « quand on rentre dans un
	-- magasin, on a une limite de vitesse pareille que dans la safe zone ». Dans le volume `Bounds` d'un magasin PNJ
	-- (Shared/StoreZone), le joueur a SafeZoneSpeed.WalkSpeed à la place de sa formule et de son trail, regardé au même
	-- rythme (SafeZoneSpeed.CheckInterval) ; les modificateurs (colis PNJ, étourdi…) s'appliquent ensuite, comme dans la
	-- zone safe. Dehors : la vitesse de chacun, comme avant.
	StoreSpeedCap = {
		-- V0 Cantin 09/12 : 5 à 10 % sous le joueur. Vigile de jour qui court après un joueur DANS un magasin : au plus
		-- ce facteur × la WalkSpeed de ce joueur (colis ou objet porté compris), jamais plus que sa vitesse de course du
		-- code ; le joueur sorti, la poursuite reprend ses règles (V3, CloseFactor…) sans changement.
		GuardFactor = 0.92,
		-- V0 proposé (Cantin, 11/12, L-755 point 2 ; Features.StoreSpeedEase) : la vitesse du joueur passe de celle du couloir à
		-- celle du magasin (et inversement à la sortie) en ce nombre de secondes, sans à-coup. 0 = saut net, comme avant.
		EaseSeconds = 0.3,
	},
}

-- a486 (économie « B/T », Config/Economy) : avec la table 2, trois nombres sont remplacés ici, après coup (les lignes
-- d'origine plus haut ne changent pas : ce sont la table 1, et d'anciens bancs les retouchent par leur texte) :
--   Stats.WalkPerDecade et Stats.SpeedScale : 2,95 et 140 (Speed des zones × 107 environ par zone : la marche aux
--     panneaux des zones 2 à 5 reste 22, 28, 34, 40 ; plafond de 70 atteint vers Speed 284Qi) ;
--   Profiles.DevStoreName : un store neuf pour le jeu DEV (Cantin, 25/11 : profils DEV remis à zéro avec la table 2).
--     Rien n'est effacé : revenir à la table 1 dans le jeu DEV relit le store du 14/11, intact. StoreName (PROD) ne
--     dépend jamais de la table.
if ECO ~= nil then
	assert(
		type(ECO.WalkPerDecade) == "number" and type(ECO.SpeedScale) == "number" and type(ECO.DevStoreName) == "string",
		"Config/Balance : WalkPerDecade, SpeedScale ou DevStoreName absent de Config/Economy"
	)
	Balance.Stats.WalkPerDecade = ECO.WalkPerDecade
	Balance.Stats.SpeedScale = ECO.SpeedScale
	Balance.Profiles.DevStoreName = ECO.DevStoreName
end

export type Balance = typeof(Balance)

return DeepFreeze(Balance)
