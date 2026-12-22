--!strict
-- Ouverture des colis sur le rayon du magasin PNJ et antivol en base (liaison L-112 ; décisions de Cantin
-- du 2026-11-12 au soir ; Features.ShelfOpen). Lu par StoreHeistService, UnboxService, PvPService et
-- DisplayService (serveur), par ShelfOpenController (client) et par Shared/ShelfOpenState (calcul commun
-- de la chance qui monte).
--
-- Déroulé (L-112) : le joueur lance l'ouverture d'un colis sur son rayon ; le serveur tire la chance au
-- hasard (LuckTable) ; les rabats se lèvent (FlapsTime), puis « ×N LUCK » monte de LuckStep à chaque tic,
-- de plus en plus vite, jusqu'à la chance tirée, en RiseMax s au plus (tirée à ×1 : l'objet sort tout de
-- suite après les rabats) ; à la
-- sortie, la rareté de l'objet est tirée dans BoxRarityOdds[rareté de la caisse], la chance multipliant
-- les raretés au-dessus d'un seuil (LuckBoost), puis l'objet, sa mutation et sa taille
-- sont tirés (vague 32, règle de Cantin du 2026-11-13, qui remplace les crans) ; l'objet sort à la
-- place du colis, réservé ReserveTime s à l'ouvreur ; en base, l'objet posé garde un antivol
-- (AntiTheft[rareté] s) pendant lequel il est volable.
--
-- Origine de chaque valeur, notée en commentaire :
--   L-112   décision écrite dans la liaison (Clément ou Cantin) ;
--   T.5x    ligne du tableau d'animations de Clément (docs/claude/notes/ui-motion-skilltree.md) ;
--   V0      proposé, absent du doc, à régler en jeu.
-- Unités : secondes ; chances en multiplicateur (×1 = aucune chance) ; poids relatifs (somme libre).

local DeepFreeze = require(script.Parent.DeepFreeze)

-- Cantin 13/12 (décision n° 10 ; Features.LuckRushEffect, ou LuckRushEffectDev dans le jeu DEV, Config/ProductIds.IsDev) :
-- allumé, Reveal.EventLuck (plus bas) vaut true. Config/Features et Config/ProductIds cherchés sans erreur (bancs à liste
-- de modules fixe : sans Config/Features, coupé ; sans Config/ProductIds, PROD).
local LUCK_RUSH_EFFECT: boolean = (function(): boolean
	local function sibling(name: string): any
		local found, module = pcall(function(): any
			return script.Parent:FindFirstChild(name)
		end)
		if not found or module == nil then
			return nil
		end
		local ok, result = pcall(require, module :: any)
		return if ok and type(result) == "table" then result else nil
	end
	local features = sibling("Features")
	if features == nil then
		return false
	elseif features.LuckRushEffect == true then
		return true
	elseif features.LuckRushEffectDev ~= true then
		return false
	end
	local ids = sibling("ProductIds")
	return ids ~= nil and ids.IsDev == true
end)()

export type LuckEntry = {
	Luck: number, -- chance tirée, ≥ 1
	Weight: number, -- poids relatif, > 0
}

local ShelfOpen = {
	FlapsTime = 0.6, -- V0 : les deux rabats se lèvent et la lumière sort, avant que la chance monte (T.53)
	LuckStep = 1.03, -- T.54 : chance × 1,03 à chaque tic
	-- L-118 point 4 (Clément : « 2 s au plus, avec une accélération ») : la plus forte chance de LuckTable monte
	-- en RiseMax s, une plus petite en RiseMax × √(ses tics / ceux de la plus forte) ; les tics se serrent
	-- (Shared/ShelfOpenState). Montée (rabats non compris) : ×1,5 en 0,85 s, ×2 en 1,1 s, ×3 en 1,4 s,
	-- ×5 en 1,7 s, ×8 en 1,9 s, ×10 en 2 s.
	RiseMax = 2,

	-- L-112 (Cantin) : la chance est tirée au hasard au lancement, elle ne dépend pas du temps passé appuyé.
	-- L-112, table d'équilibrage adoptée par Cantin le 2026-11-12.
	LuckTable = {
		{ Luck = 1, Weight = 55 },
		{ Luck = 1.5, Weight = 20 },
		{ Luck = 2, Weight = 12 },
		{ Luck = 3, Weight = 7 },
		{ Luck = 5, Weight = 4 },
		{ Luck = 8, Weight = 1.5 },
		{ Luck = 10, Weight = 0.5 },
	} :: { LuckEntry },

	-- Règle de Cantin du 2026-11-13 (vague 32 ; remplace les crans de rareté du 2026-11-12) : chaque caisse a
	-- une rareté (celle tirée à la mise en rayon, ShelfBoxes.ZoneOdds ou Rarities.BoxOdds par type de colis :
	-- son modèle BOX_<Rareté>). La rareté de l'OBJET est tirée à l'ouverture, dans la table de sa caisse :
	-- BoxRarityOdds[rareté de la caisse][rareté de l'objet] = poids relatif (une rareté absente = 0). Rien
	-- n'est garanti : une caisse Mythique peut donner un Commun, elle donne seulement plus souvent du rare.
	-- La chance tirée (LuckTable) agit selon LuckBoost, puis le total est ramené à 100 % :
	--   "AboveBox" : les poids des raretés AU-DESSUS de celle de la caisse sont multipliés par la chance
	--   (sa rareté et celles en dessous perdent leur part) ;
	--   "AboveLowest" : les poids de toutes les raretés au-dessus de la plus basse de la table (la plus basse
	--   de poids > 0) sont multipliés par la chance (la plus basse perd sa part). Ex. de la règle de Cantin,
	--   caisse Mythique Commun 35, Rare 25, Épique 20, Légendaire 12, Mythique 7, Secret 1 ; à ×3 : 15 %,
	--   33 %, 26 %, 16 %, 9 %, 1,3 %.
	--   Autre valeur : la chance ne change pas la rareté de l'objet (avertissement du serveur).
	-- L'objet est ensuite choisi dans cette rareté : zone du magasin, sinon la zone la plus proche qui en a
	-- (zone + 1, puis − 1, + 2…) ; un Secret (ou une Divine), toutes zones ; jamais un objet TutorialOnly ;
	-- aucun objet de cette rareté dans tout le catalogue (Divine aujourd'hui) : la rareté la plus proche en
	-- dessous qui en a. Mutation et taille (Config/Mutations) tirées au même moment.
	-- Tables : proposé par l'équilibrage, note equilibrage-caisses-L122.md, en attente de Clément (a108,
	-- 2026-11-13). Chaque table fait 100 ; une caisse donne surtout sa rareté, un peu au-dessus et en dessous.
	BoxRarityOdds = {
		Common = { Common = 88.841, Uncommon = 9, Rare = 1.8, Epic = 0.3, Legendary = 0.05, Mythic = 0.008, Secret = 0.001, Divine = 0 },
		Uncommon = { Common = 23, Uncommon = 64.29, Rare = 10, Epic = 2.3, Legendary = 0.34, Mythic = 0.06, Secret = 0.01, Divine = 0 },
		Rare = { Common = 8.3, Uncommon = 21, Rare = 58.94, Epic = 9.3, Legendary = 2.1, Mythic = 0.31, Secret = 0.05, Divine = 0 },
		Epic = { Common = 3, Uncommon = 8, Rare = 20, Epic = 57.6, Legendary = 9.1, Mythic = 2, Secret = 0.3, Divine = 0 },
		Legendary = { Common = 2, Uncommon = 3, Rare = 8, Epic = 20, Legendary = 56, Mythic = 9, Secret = 2, Divine = 0 },
		Mythic = { Common = 1, Uncommon = 2, Rare = 3, Epic = 8, Legendary = 20, Mythic = 57, Secret = 9, Divine = 0 },
		Secret = { Common = 0.5, Uncommon = 1, Rare = 2, Epic = 3.5, Legendary = 8.5, Mythic = 22, Secret = 62.5, Divine = 0 },
		Divine = { Common = 0.5, Uncommon = 1, Rare = 2, Epic = 3, Legendary = 3.5, Mythic = 8, Secret = 22, Divine = 60 },
	} :: { [string]: { [string]: number } },
	-- Vague 76 (Cantin, 20/11 : « Viser l'objet ») : sur un rayon de magasin (contenu limité à la zone,
	-- ShelfBoxes.ContentWeights avec une zone), le poids d'une rareté AU-DESSUS de la caisse est aussi multiplié par
	-- ShelfStepUp à la puissance du nombre de crans au-dessus (1 cran : × 0,05 ; 2 crans : × 0,0025…), avant la
	-- chance : le contenu peut toujours monter, rarement, et la vraie part de chaque rareté par zone suit les repères
	-- de Cantin (plus basse ≈ moitié, rareté qui apparaît de 1 à 3 %, Mythique ≈ 0,5 %, Secret de 0,02 à 0,05 %).
	-- Camion, tour, cadeaux et rayons d'événement (sans zone) : inchangés (× 1).
	ShelfStepUp = 0.05, -- V0 proposé (Cantin, 20/11), avant : 1 (aucune réduction)
	-- Proposé par l'équilibrage (a108 : « AboveLowest » ne change presque rien au-dessus d'une caisse), en
	-- attente de la validation de Clément. "AboveBox" ou "AboveLowest" (voir plus haut).
	LuckBoost = "AboveBox" :: string,

	ReserveTime = 5, -- L-112 (Cantin) : l'objet sorti n'est prenable que par l'ouvreur pendant 5 s, puis par tous
	RevealTintMinRarity = "Epic", -- L-112 : voile plein écran UI_HUD.RevealTint pour Épique et plus
	AnnounceMinRarity = "Legendary", -- V0 : un objet sorti de cette rareté ou plus est annoncé à tout le serveur

	-- Vague 62 (liaison L-198), valeurs V0 : un seul colis par braquage, contenu tiré à
	-- l'ouverture, cinématique, objet porté d'office (StoreHeistService ; voir son en-tête).
	Reveal = {
		-- Chance de la boîte : la chance tirée dans LuckTable au lancement (comme avant), seule source ; elle agit
		-- sur la rareté (LuckBoost) et sur le poids (ItemWeight.Roll). false = ×1 (la rareté de la caisse seule).
		TableLuck = true,
		-- Bonus de chance des événements (attribut LiveEventShelfLuck du Workspace) : coupé (Cantin : la chance ne
		-- vient que de la boîte pour l'instant). true = multiplié comme avant. La montée de la chance avec le temps
		-- et sa coupure par la police n'existent pas dans ce déroulé (aucune attente).
		-- Cantin 13/12 (décision n° 10 : « que tu la mettes avec un effet, avec l'effet qui était dédié à cela ») : avec
		-- Features.LuckRushEffect (LUCK_RUSH_EFFECT plus haut), true : l'événement LUCK ×3 (Config/LiveEvents, LuckRush,
		-- ShelfLuck = 3) retrouve son effet d'origine (a167 : la chance tirée × LiveEventShelfLuck), perdu par les colis des
		-- magasins PNJ à la vague 62. Même place que le boost Luck de l'admin abuse : la part Event d'OpenLuck.Combine (×N tiré ×
		-- Event × chance achetée), jamais dans la chance achetée (table du ×N). LiveEventShelfLuck comprend déjà ce boost
		-- (EventService.SetOverlay) et remplace alors AdminAbuseShelfLuck : jamais compté deux fois. Coupé : false, comme avant.
		EventLuck = LUCK_RUSH_EFFECT,
		-- Plafond de la cinématique par classe de taille (ItemWeight.SizeClassFor), en s : sans RevealDone de
		-- l'ouvreur, elle finit là. Le client se coupe lui-même à Reveal.MaxSeconds (a204 : 6, 8 et 10 s) ; ici
		-- 2 s de marge au-dessus. Classe inconnue : DefaultMaxSeconds.
		RevealMaxSeconds = {
			Small = 8,
			Large = 10,
			Colossal = 12,
		} :: { [string]: number },
		DefaultMaxSeconds = 10,
		-- Plafond du magasin cassé (attribut CeilingBroken) par un objet Large ou Colossal : réparé après ce temps,
		-- compté depuis la fin de la dernière cinématique qui l'a cassé.
		CeilingRepairSeconds = 20,
		-- Poids de l'objet imposé par le tuto (contentFor) : la taille d'aujourd'hui, sans tirage.
		TutorialWeight = 10,
	},

	-- L-112 (Cantin) : durée de l'antivol en base, par rareté (Id de Config/Rarities) ; volable pendant ce temps.
	-- Cantin 21/12 : bien plus long (avant 5, 10, 20, 30, 60, 90, 120 et 180 s). L'objet du tuto garde ses 5 s
	-- (Config/Tutorial.AntiTheftDelay). La plus longue doit rester couverte par le dernier palier d'Open Now (Config/Monetization).
	AntiTheft = {
		Common = 10,
		Uncommon = 20,
		Rare = 45,
		Epic = 3 * 60,
		Legendary = 6 * 60,
		Mythic = 10 * 60,
		Secret = 16 * 60,
		Divine = 24 * 60,
	} :: { [string]: number },

	-- a486 (Cantin, 25/11 ; note d'a479, section 5 : règle « R2, sans plafond ») : modèle de chance allumé par
	-- Features.LuckModelV2 (partout) ou LuckModelV2Dev (jeu DEV) ; Shared/OpenLuck. Chance achetée = personnelle (×3 Luck,
	-- attributs du Player plus bas) × arbre (BoxLuck) × serveur (ServerLuck). À l'ouverture, les poids des entrées de
	-- LuckTable à partir de BoostedMinLuck (le ×8 et le ×10) sont multipliés par la chance achetée, pris sur l'entrée ×1 ;
	-- ×1 vide : le reste est ramené à 100 %. Le ×N tiré est ensuite multiplié par la chance achetée. Aucun plafond.
	LuckV2 = {
		BoostedMinLuck = 8, -- note d'a479 (Cantin, 25/11) : « seuls ×8 et ×10 multipliés par la chance »
		-- Chance personnelle (gamepass ×3 Luck, 30 min) : posée sur le Player par le serveur seul (MonetizationService, à
		-- l'achat), lue ici tant que PersonalLuckEndsAt (heure de Workspace:GetServerTimeNow) n'est pas passée.
		PersonalAttribute = "PersonalLuck",
		PersonalEndsAtAttribute = "PersonalLuckEndsAt",
		-- Dose du gamepass ×3 Luck (Config/Monetization, Luck3) : décision de Cantin, 25/11. À poser à l'achat :
		-- PersonalLuck = PersonalFactor, PersonalLuckEndsAt = Workspace:GetServerTimeNow() + PersonalMinutes × 60.
		PersonalFactor = 3,
		PersonalMinutes = 30,
	},

	-- L-441, L-538 (Cantin 28/11, variante B de docs/claude/notes/proposition-luck-zones.md) : échelle d'AFFICHAGE de la
	-- luck et de la cote de l'ouverture d'un colis de rayon de magasin PNJ (Shared/ZoneLuckScale ; Features.ZoneLuckScale,
	-- ZoneLuckScaleDev). Purement visuel : le tirage ne change pas. Plage [bas, haut] par zone (1 à 6), ×100 à chaque
	-- zone, le bas d'une zone = le haut de la précédente ; suffixes K, M, B, T (Shared/LuckTiers.Suffixes,
	-- UnboxPlan.formatOdds). Restent aux vraies valeurs : caisse exclusive et sa scène, roue, cadeaux, camion, Fortune
	-- Tower, rayons d'événement (aucune zone envoyée), socle de l'objet le plus rare.
	ZoneDisplay = {
		-- Luck affichée : bas × (haut / bas)^(ln s / ln LuckRef) × luck achetée (non remise à l'échelle).
		LuckBounds = {
			{ 1, 100 },
			{ 100, 10_000 },
			{ 10_000, 1_000_000 },
			{ 1_000_000, 100_000_000 },
			{ 100_000_000, 10_000_000_000 },
			{ 10_000_000_000, 1_000_000_000_000 },
			{ 1_000_000_000_000, 100_000_000_000_000 },
			{ 1e14, 1e16 }, -- zones 8 à 12 : la même règle, ×100
			{ 1e16, 1e18 },
			{ 1e18, 1e20 },
			{ 1e20, 1e22 },
			{ 1e22, 1e24 },
		} :: { { number } },
		-- Cote « 1 IN N » affichée : bas × (haut / bas)^(ln N / ln OddsRef).
		OddsBounds = {
			{ 2, 50 },
			{ 50, 5_000 },
			{ 5_000, 500_000 },
			{ 500_000, 50_000_000 },
			{ 50_000_000, 5_000_000_000 },
			{ 5_000_000_000, 500_000_000_000 },
			{ 500_000_000_000, 50_000_000_000_000 },
			{ 5e13, 5e15 },
			{ 5e15, 5e17 },
			{ 5e17, 5e19 },
			{ 5e19, 5e21 },
			{ 5e21, 5e23 },
		} :: { { number } },
		LuckRef = 40, -- la plus forte luck montrée sans achat (×10 tiré × 4 avec les gains des coups) : le haut de la zone
		OddsRef = 1e9, -- cote réelle qui touche le haut de la zone ; fixe : changer le catalogue ne décale pas l'échelle
		Ease = 2, -- montée : bas × (final / bas)^(1 − (1 − t)^Ease), t = part de l'ouverture faite (0,44 à 25 %, 0,75 à 50 %)
	},
}

export type ShelfOpenConfig = typeof(ShelfOpen)

return DeepFreeze(ShelfOpen)
