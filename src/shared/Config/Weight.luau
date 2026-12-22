--!strict
-- Poids des objets (vague 62, a203 ; décision de Cantin et Clément du 2026-11-15 au soir, liaison L-198) : chaque
-- objet tiré a un poids, dès 1 kg et sans plafond (Cantin, 28/11 et 07/12 : au-delà de 10 000 kg, voir Tail plus bas),
-- gardé partout (profil Items[uid].Weight, objet porté, au sol, au rayon, présentoir). Le poids fait la taille du
-- modèle et le revenu, et remplace les mutations de taille : Huge, Colossal, Titan et Cosmic sont des paliers de poids
-- (Tiny et Big n'existent plus) ; les mutations d'effet (Gold, Neon…)
-- restent un tirage à part (Config/Mutations). Les calculs sont dans Shared/ItemWeight ; ce module n'a que les
-- valeurs. Toujours actif (a438 : plus de Features.SingleBoxReveal).
--
-- Origine de chaque valeur : « Cantin » = décision de Cantin du 2026-11-15 ; V0 = proposé par a203 au simulateur
-- (bash tools/ironix/equilibrage/run.sh, RAPPORT=poids), absent du doc, à régler en jeu.
-- Unités : kg, pour cent, multiplicateurs (×1 = rien).

local DeepFreeze = require(script.Parent.DeepFreeze)

export type Tier = {
	Min: number, -- kg, compris
	Max: number, -- kg, non compris (Min = Max : ce poids exact)
	Chance: number, -- pour cent à ×1 (somme des paliers : 100)
	-- a513 v2 : chance progressive (paliers V2) : la chance du palier × luck ^ LuckExponent ; absent (paliers d'avant) :
	-- × luck si Min >= LuckFrom, sinon rien.
	LuckExponent: number?,
}

export type ScalePoint = {
	Kg: number,
	Scale: number,
}

-- a234 (V0) : courbe poids → taille (voir ScaleCurve dans la table).
-- a418 (décision de Cantin 23/11, variante A2, docs/references/Taille-Objet-De-Base.md) : petits objets × 2, gros
-- inchangés ; seuls les points de 1, 10 et 100 kg bougent (avant : 0.1 ^ (1/3), 1 et 2.6).
-- Cantin 28/11, variante A : un objet de 10 000 kg environ 10 fois plus gros (×16 → ×160, environ 400 studs pour un
-- objet de 2,5 studs) ; rien ne change de 1 à 10 kg ; points de 1 000, 2 500 et 5 000 kg ajoutés. Avant : 100 kg ×4,2,
-- 500 kg ×7, 10 000 kg ×16 (1 000 kg ≈ ×8,5, 2 500 kg ≈ ×10,9, 5 000 kg ≈ ×13,2 sur la droite).
-- Seulement avec Features.HugeWeightSize / HugeWeightSizeDev (Weight.HugeSize, plus bas) ; coupé : LEGACY_SCALE_CURVE.
-- Cantin 21/12 (« réduire la taille, on va essayer 1,5 fois ») : de 500 à 10 000 kg, la taille est divisée par 1,5 (×160 → ×106,7) ;
-- 100 kg ×5 → ×4,2 (raccord progressif, la valeur de la courbe d'avant) ; 1 et 10 kg inchangés (déjà petits). Présentoir : plafond ×16 inchangé, donc seul un objet de 250 à 1 300 kg environ y rapetisse un peu.
local HUGE_SIZE_CUT = 1.5
local HUGE_SCALE_CURVE: { ScalePoint } = {
	{ Kg = 1, Scale = 2 * 0.1 ^ (1 / 3) }, -- décision de Cantin 23/11, variante A2 (≈ ×0,93)
	{ Kg = 10, Scale = 2 }, -- décision de Cantin 23/11, variante A2
	{ Kg = 100, Scale = 4.2 }, -- Cantin 21/12 (avant : 5)
	{ Kg = 500, Scale = 12 / HUGE_SIZE_CUT }, -- Cantin 28/11, variante A (avant : 7)
	{ Kg = 1000, Scale = 20 / HUGE_SIZE_CUT }, -- Cantin 28/11, variante A (point ajouté ; avant ≈ 8,5)
	{ Kg = 2500, Scale = 40 / HUGE_SIZE_CUT }, -- Cantin 28/11, variante A (point ajouté ; avant ≈ 10,9)
	{ Kg = 5000, Scale = 80 / HUGE_SIZE_CUT }, -- Cantin 28/11, variante A (point ajouté ; avant ≈ 13,2)
	{ Kg = 10000, Scale = 160 / HUGE_SIZE_CUT }, -- Cantin 28/11, variante A (avant : 16)
}

-- Cantin 28/11, variante A : la courbe d'avant (a418). Courbe de la taille quand HugeSize est coupé (tout comme
-- avant) ; toujours celle du grossissement des présentoirs (Config/DisplaySize.GrowthFor, par DisplayScaleAt).
local LEGACY_SCALE_CURVE: { ScalePoint } = {
	{ Kg = 1, Scale = 2 * 0.1 ^ (1 / 3) },
	{ Kg = 10, Scale = 2 },
	{ Kg = 100, Scale = 4.2 },
	{ Kg = 500, Scale = 7 },
	{ Kg = 10000, Scale = 16 },
}

-- Échelle de `kg` sur `curve` : droite entre les deux points voisins en échelle logarithmique (une puissance du
-- poids entre deux points) ; avant le premier point ou après le dernier, la pente du segment le plus proche.
local function scaleOn(curve: { ScalePoint }, kg: number): number
	local count = #curve
	local index = 1
	while index < count - 1 and kg > curve[index + 1].Kg do
		index += 1
	end
	local a, b = curve[index], curve[index + 1]
	if kg == a.Kg or kg == b.Kg then
		return if kg == a.Kg then a.Scale else b.Scale -- valeur exacte sur un point (10 kg = ×2 tout juste)
	end
	local slope = math.log(b.Scale / a.Scale) / math.log(b.Kg / a.Kg)
	return a.Scale * (math.max(kg, 1e-6) / a.Kg) ^ slope
end

-- a513 v2 (décision de Cantin, 27/11 ; L-444 b) : paliers du poids V2 (Weight.TiersV2), total 100 % à ×1 ; 10 000 kg
-- pile à 0,2 % (1 sur 500). Chance PROGRESSIVE : avec la chance L de la boîte (déjà additionnée, Shared/OpenLuck), la
-- chance de chaque palier est multipliée par L ^ LuckExponent, puis le total est ramené à 100 % (Shared/ItemWeight).
-- LuckExponent = 0 jusqu'au palier de 10 à 20 kg compris, puis 1/9 (20 à 50 kg), 2/9 (50 à 100 kg)… 9/9 (10 000 kg) :
-- plus le palier est lourd, plus la chance le pousse. 10 000 kg : 0,2 % à ×1, ≈ 1,3 % à ×8, ≈ 4,2 % à ×36, ≈ 9,4 % à
-- ×125 (où 5 000 à 10 000 kg, ≈ 9,7 %, le dépasse un peu) ; à ×1, 10 à 20 kg reste le plus probable.
-- (a513 v1, remplacé : 10 à 10 000 kg en loi de puissance, 10 000 kg à 0,2 %, et ×L sur tous les paliers de 50 kg et plus.)
local LUCK_STEP_V2 = 1 / 9 -- pas de l'exposant d'un palier lourd au suivant (Cantin)
local TIERS_V2: { Tier } = {
	{ Min = 1, Max = 2, Chance = 6, LuckExponent = 0 },
	{ Min = 2, Max = 5, Chance = 14, LuckExponent = 0 },
	{ Min = 5, Max = 10, Chance = 22, LuckExponent = 0 },
	{ Min = 10, Max = 20, Chance = 24, LuckExponent = 0 },
	{ Min = 20, Max = 50, Chance = 17.95, LuckExponent = 1 * LUCK_STEP_V2 },
	{ Min = 50, Max = 100, Chance = 6.5, LuckExponent = 2 * LUCK_STEP_V2 },
	{ Min = 100, Max = 250, Chance = 4.5, LuckExponent = 3 * LUCK_STEP_V2 },
	{ Min = 250, Max = 500, Chance = 2.0, LuckExponent = 4 * LUCK_STEP_V2 },
	{ Min = 500, Max = 1000, Chance = 1.2, LuckExponent = 5 * LUCK_STEP_V2 },
	{ Min = 1000, Max = 2500, Chance = 0.8, LuckExponent = 6 * LUCK_STEP_V2 },
	{ Min = 2500, Max = 5000, Chance = 0.5, LuckExponent = 7 * LUCK_STEP_V2 },
	{ Min = 5000, Max = 10000, Chance = 0.35, LuckExponent = 8 * LUCK_STEP_V2 },
	{ Min = 10000, Max = 10000, Chance = 0.2, LuckExponent = 9 * LUCK_STEP_V2 },
}

-- Module de Config chargé s'il est là (bancs à liste de modules fixe : absent = nil).
local function optional(name: string): any
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild(name)
	end)
	if not found or module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end

-- a528 (Cantin, 28/11) : tirage du poids au-dessus de 10 000 kg, Features.WeightTail (partout) ou WeightTailDev (jeu
-- DEV et jeu TEST, Config/GameEnv.IsDevLike). Coupé, ou sans Features (bancs à liste de modules fixe) : le tirage donne
-- 10 000 kg au plus, comme avant.
local function devFlag(name: string): boolean
	local features = optional("Features")
	if features == nil then
		return false
	end
	if features[name] == true then
		return true
	end
	local env = optional("GameEnv")
	return features[name .. "Dev"] == true and env ~= nil and env.IsDevLike == true
end
local WEIGHT_TAIL: boolean = devFlag("WeightTail")
-- Cantin 28/11, variante A : objets énormes, Features.HugeWeightSize (partout) ou HugeWeightSizeDev (jeu DEV et jeu
-- TEST, Config/GameEnv.IsDevLike). Coupé, ou sans Features (bancs à liste de modules fixe) : comme avant.
local HUGE_WEIGHT_SIZE: boolean = devFlag("HugeWeightSize")

-- Courbe de la taille de ce serveur : la nouvelle (×160 à 10 000 kg) avec HugeSize, celle d'avant (×16) sinon.
local SCALE_CURVE: { ScalePoint } = if HUGE_WEIGHT_SIZE then HUGE_SCALE_CURVE else LEGACY_SCALE_CURVE

local function scaleAt(kg: number): number
	return scaleOn(SCALE_CURVE, kg)
end

local function displayScaleAt(kg: number): number
	return scaleOn(LEGACY_SCALE_CURVE, kg)
end

-- a513 : poids V2 allumé par Config/Economy.WeightIncomeV2 (Features.WeightIncomeV2 ou WeightIncomeV2Dev, avec la table 2
-- seulement). Allumé : Tiers = TiersV2 et IncomeExponent = IncomeExponentV2 (fin du fichier) ; coupé, ou sans
-- Config/Economy (bancs à liste de modules fixe) : les valeurs écrites plus bas, à l'identique.
local WEIGHT_V2: boolean = (function(): boolean
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild("Economy")
	end)
	if not found or module == nil then
		return false
	end
	local ok, economy = pcall(require, module :: any)
	return ok and type(economy) == "table" and (economy :: any).WeightIncomeV2 == true
end)()
for index, chance in (if WEIGHT_V2 then optional("Economy").WeightTierChances else nil) or {} do TIERS_V2[index].Chance = chance end -- L-977 : prix du début (Economy.EARLY_WEIGHT_TIERS)

local Weight = {
	Min = 1, -- Cantin : de 1 kg…
	-- Cantin : … à 10 000 kg, le haut des paliers. Ce n'est plus un plafond du poids (Cantin, 07/12 : « ce n'est plus un
	-- cap, c'est infini ») : un poids plus lourd est gardé, compté et montré en entier partout (Shared/ItemWeight) ; avec
	-- Tail, le tirage va au-delà (dernier palier « 10 000 kg et plus »).
	Max = 10000,
	-- V0 : poids de référence = la taille et le revenu d'aujourd'hui (×1), au milieu du gros du tirage.
	Reference = 10,

	-- V0 : paliers en échelle logarithmique ; dans un palier, le poids est tiré au hasard en échelle
	-- logarithmique (autant de chances entre 100 et 200 kg qu'entre 200 et 400 kg). Cantin : le gros du tirage
	-- autour de 5 à 50 kg (66 % à ×1), 10 000 kg vers 0,001 % à ×1 ; le léger est le moins avantageux.
	Tiers = {
		{ Min = 1, Max = 2, Chance = 6 },
		{ Min = 2, Max = 5, Chance = 14 },
		{ Min = 5, Max = 10, Chance = 22 },
		{ Min = 10, Max = 20, Chance = 24 },
		{ Min = 20, Max = 50, Chance = 20 },
		{ Min = 50, Max = 100, Chance = 8.3 },
		{ Min = 100, Max = 250, Chance = 3.6 },
		{ Min = 250, Max = 500, Chance = 1.2 },
		{ Min = 500, Max = 1000, Chance = 0.5 },
		{ Min = 1000, Max = 2500, Chance = 0.25 },
		{ Min = 2500, Max = 5000, Chance = 0.1 },
		{ Min = 5000, Max = 10000, Chance = 0.049 },
		{ Min = 10000, Max = 10000, Chance = 0.001 },
	} :: { Tier },
	-- Cantin : le multiplicateur de chance de la boîte (celui de la rareté, ×1 à ×8) multiplie les chances des
	-- paliers lourds, comme celles des raretés au-dessus de la caisse (ShelfOpen.LuckBoost « AboveBox »), puis le
	-- total est ramené à 100 % : rien n'est garanti, ×8 rend les paliers lourds 8 fois plus probables que les
	-- légers. V0 : « lourd » = un palier qui commence à LuckFrom kg ou plus.
	LuckFrom = 50, -- a513 v2 : paliers d'avant seulement (les paliers V2 ont leur LuckExponent)
	-- a513 (Cantin et Clément, 27/11 ; L-444 b) : le poids V2. TiersV2 : paliers et chance progressive (plus haut) ;
	-- IncomeExponentV2 = 1, le revenu suit le poids (1 kg ×0,1, 10 kg ×1, 100 kg ×10, 1 000 kg ×100, 10 000 kg ×1 000 ;
	-- Reference gardé à 10 kg).
	-- IncomeV2 : vrai quand ils remplacent Tiers et IncomeExponent sur ce serveur (Config/Economy.WeightIncomeV2).
	TiersV2 = TIERS_V2,
	IncomeExponentV2 = 1,
	IncomeV2 = WEIGHT_V2,

	-- Taille du modèle (échelle ×, 10 kg = ×2 depuis a418) : courbe par points (ScaleAt, plus bas), droite entre deux
	-- points en échelle logarithmique (kg et taille). a418 (décision de Cantin 23/11, variante A2 : l'objet de base à
	-- environ deux tiers du perso, comme le jeu de référence ; « 500 kg = une voiture » gardé) : sous 10 kg, la racine
	-- cubique × 2 (1 kg ≈ ×0,93) ; puis 10 kg = ×2 (canette de 1,6 stud : 3,2 studs), 20 kg ≈ ×2,5, 50 kg ≈ ×3,36,
	-- 100 kg = ×4,2, 250 kg ≈ ×5,6, 500 kg = ×7 (un objet de 1,6 à 2 studs : 11 à 14 studs, une voiture), 2 500 kg ≈ ×10,9,
	-- 10 000 kg = ×16 (de 500 kg à 10 000 kg : comme a234). a234 (V0, Clément L-219 point 6 et L-220) : 1 kg ≈ ×0,46,
	-- 10 kg = ×1, 50 kg ≈ ×1,95, 100 kg = ×2,6, 250 kg ≈ ×4,6. Avant a234 : (kg / 10) ^ (1/3), soit 10 000 kg = ×10.
	-- Ouverture du colis et objet porté : cette taille (au plus CarryMaxScale) ; présentoir : réduite pour tenir dans
	-- FitSize (DisplayService) ; socle « BEST ITEM » : au plus RarestMaxScale. Points rangés par poids croissant.
	ScaleCurve = SCALE_CURVE,
	-- (kg) -> échelle ; appelé par Shared/ItemWeight.ScaleFor, qui garde au plus MaxVisualScale (au-delà de 10 000 kg, la
	-- courbe continue sur la pente de son dernier segment).
	ScaleAt = scaleAt,
	-- Cantin 28/11, variante A : la courbe d'avant (×16 à 10 000 kg), pour le seul grossissement des présentoirs
	-- (Config/DisplaySize.GrowthFor) : sur un présentoir, rien ne change.
	DisplayScaleCurve = LEGACY_SCALE_CURVE,
	DisplayScaleAt = displayScaleAt,
	-- Revenu (Cantin : le poids change directement le revenu) : (kg / Reference) ^ IncomeExponent. V0 : la même
	-- racine cubique que la taille (10 000 kg = ×10, comme l'ancien Colossal ; 1 kg ≈ ×0,46) ; moyenne
	-- ×1,22 à ×1, ×1,30 avec la chance tirée dans ShelfOpen.LuckTable, comme les anciennes tailles (×1,30 ; rapport
	-- « poids » du simulateur).
	IncomeExponent = 1 / 3,

	-- V0 : paliers des mutations de taille (étiquette « HUGE », « COLOSSAL » et effet de Clément seulement : elles
	-- ne multiplient plus le revenu, le poids le fait déjà). Colossal = aussi la classe de taille du haut de la
	-- cinématique (la caméra sort du magasin).
	HugeFrom = 250,
	ColossalFrom = 2500,
	-- a528 (Cantin, 28/11) : deux étiquettes au-dessus de Colossal, comme Huge et Colossal (Shared/ItemWeight.
	-- SizeMutationFor, Config/Mutations). Toujours lues (Cantin, 07/12 : un objet aussi lourd garde son étiquette
	-- partout) ; sans Tail, aucun tirage ne dépasse Max : jamais tirées.
	TitanFrom = 50000, -- Cantin
	CosmicFrom = 100000, -- Cantin
	-- a528 : tirage au-dessus de 10 000 kg allumé (Features.WeightTail / WeightTailDev, plus haut). a528b : allumé, le
	-- dernier palier de Tiers (10 000 kg pile) devient « 10 000 kg et plus » (Shared/ItemWeight.Roll, RollForSize,
	-- SizeChance, IsValidKg) et 10 000 kg pile s'écrit « 10K kg ». Coupé : le tirage et l'admin donnent 10 000 kg au
	-- plus, comme avant. La LECTURE d'un poids (chargement du profil, revenu, revente, étiquette, texte) ne dépend pas
	-- de cet interrupteur : elle n'a plus de plafond nulle part (Cantin, 07/12).
	Tail = WEIGHT_TAIL,
	-- a528b (Cantin, 28/11), avec Tail : forme du palier « 10 000 kg et plus ». Part des poids d'au moins w kg =
	-- (Max / w) ^ TailAlpha (loi de Pareto) : avec 2, un quart pèse 20 000 kg ou plus, 4 % 50 000 kg ou plus (Titan),
	-- 1 % 100 000 kg ou plus (Cosmic), 1 sur 10 000 un million de kilos ou plus ; moyenne du palier : 20 000 kg. La
	-- chance ne change pas cette forme (elle change seulement la chance d'atteindre le palier).
	TailAlpha = 2, -- Cantin (28/11, a528 : P(≥ w | ≥ 10 000) = (10 000 / w)²)
	-- Garde-fou technique du poids (kg), le seul plafond qui reste, partout (tirage, admin, chargement du profil,
	-- lecture) : au-delà, ramené ici (Cantin, 28/11 : 1e12 kg au plus). Il ne coupe aucun tirage réel (un tirage ne peut
	-- pas dépasser environ 9,5e11 kg : 10 000 × racine de 2^53) ; il protège d'un nombre absurde (profil abîmé, admin),
	-- qui ferait un revenu infini.
	TailMax = 1e12,
	-- a528 (Cantin) : taille du modèle au plus ×MaxVisualScale, celle du Colossal le plus lourd (10 000 kg, haut de
	-- ScaleCurve) ; un Titan ou un Cosmic n'est pas plus grand (plafond de taille, pas de poids ; lu avec ou sans Tail).
	-- Cantin et Clément peuvent la changer ici : plus haut, les objets de plus de 10 000 kg grandissent encore (pente du
	-- dernier segment de ScaleCurve) ; plus bas, les plus gros Colossal rapetissent aussi.
	-- Cantin 28/11, variante A, avec HugeSize : HugeMaxVisualScale à la place (fin du fichier).
	MaxVisualScale = 16,
	-- a528 (V0) : à partir de ce poids, il s'écrit en K, M, B (Shared/Format.short : « 10K kg », « 1M kg ») ; en
	-- dessous, comme avant (« 1,250 kg »). Sans Tail, 10 000 kg pile reste « 10,000 kg » (seuls les poids plus lourds
	-- passent en K, M, B).
	ShortFormatFrom = 10000,

	-- V0 : poids donné à un objet du profil qui n'en a pas (DataService, au chargement), selon sa mutation de
	-- taille d'avant ; chacun garde au moins son revenu d'avant (taille et effet) et Huge, Colossal restent dans
	-- leur palier : Tiny ×0,5 → 2,2 kg (×0,60, sa taille d'avant) ; Big ×2 → 80 kg (×2) ; Huge ×5 → 1 250 kg (×5) ;
	-- Colossal ×10 → 10 000 kg (×10) ; sans taille → Reference (×1).
	Legacy = {
		Tiny = 2.2,
		Big = 80,
		Huge = 1250,
		Colossal = 10000,
	} :: { [string]: number },

	-- V0 : plafonds d'échelle du modèle. Présentoir et objet posé au sol : à sa taille (Cantin). Objet tenu en main
	-- (HeldItemService) et grand socle « BEST ITEM » (VfxController) : plafonnés pour ne pas cacher le joueur ni la
	-- parcelle. Objet porté sur la tête (CarryService) : à sa taille comme sur un présentoir (a220, Clément L-210 point 3 :
	-- « sa vraie taille, même énorme »), au plus CarryMaxScale (1 = l'ancien rendu, taille du catalogue).
	-- a234 : DisplayMaxScale et CarryMaxScale suivent le haut de ScaleCurve (×16 ; avant ×10), pour que l'objet porté
	-- garde sa taille de l'ouverture ; sur un présentoir qui a FitSize, l'objet est en plus réduit pour y tenir.
	-- RarestMaxScale (a234, L-220 : vraie taille sur le socle, sans FitSize, avec une limite pour ne pas couvrir le hub) :
	-- ×6, soit 9,6 à 12 studs pour un objet de 1,6 à 2 studs, sous LabelPoint (11 studs au-dessus du plateau) ; avant ×3.
	-- a418 (variante A2) : DisplayMaxScale, CarryMaxScale et RarestMaxScale inchangés (le haut de la courbe ne bouge pas).
	-- Cantin 28/11, variante A : DisplayMaxScale reste à ×16 (plafond de Mutations.Scale : en main, au sol de la
	-- boutique, présentoir) ; seul CarryMaxScale suit le nouveau haut de ScaleCurve, avec HugeSize (plus bas).
	DisplayMaxScale = 16,
	-- a418, V0 (décision de Cantin 23/11, variante A2) : 3,4 plafonne les mêmes objets qu'avant (≥ 52 kg ; ×2 avant, ≥ 53 kg) ;
	-- au plus 5,4 studs en main pour un objet de 1,6 stud.
	HeldMaxScale = 3.4,
	RarestMaxScale = 6,
	-- Cantin 28/11, variante A, avec HugeSize : HugeCarryMaxScale à la place (fin du fichier) ; l'objet porté et tombé
	-- au sol garde sa taille de l'ouverture (CarryService lit ce plafond à la place de DisplayMaxScale).
	CarryMaxScale = 16,
	-- Cantin 28/11, variante A : Features.HugeWeightSize / HugeWeightSizeDev (courbe ×160 à 10 000 kg, porté et tombé
	-- au sol à sa taille jusqu'à ×160, invite de l'objet tombé posée au sol, place de fin de l'ouverture bornée à
	-- Unbox.New.EndStandMax). Coupé : ScaleCurve, MaxVisualScale et CarryMaxScale d'avant.
	HugeSize = HUGE_WEIGHT_SIZE,
	HugeMaxVisualScale = 160 / HUGE_SIZE_CUT, -- Cantin 28/11, variante A : Titan et Cosmic restent à la taille de 10 000 kg
	HugeCarryMaxScale = 160 / HUGE_SIZE_CUT, -- Cantin 28/11, variante A : le haut de la nouvelle ScaleCurve
	-- Cantin 29/11, avec HugeSize seulement (Shared/HugeItems) :
	-- bug 1 : en main, l'objet suit sa vraie taille comme porté (au plus CarryMaxScale, ×160) : ni HeldMaxScale, ni le
	-- plafond ×16 de l'objet au sol (HeldItemService, DisplayService.BuildFloorItem avec `held`).
	-- bug 3 : un objet posé au sol de sa boutique (sous antivol), ou exposé sur un présentoir sans FitSize, garde son haut
	-- sous le plafond direct au-dessus de lui (rayon vers le haut depuis son pied, dans sa boutique), moins CeilingMargin
	-- studs ; un « plafond » à moins de CeilingMinHeight studs du pied (tapis, étagère basse) n'en est pas un ; rayon de
	-- CeilingRayLength studs au plus. Le plafond ×16 (DisplayMaxScale) reste s'il est plus petit.
	CeilingMargin = 0.5, -- V0
	CeilingMinHeight = 6, -- V0 : un peu plus que le perso (5 studs)
	CeilingRayLength = 1000, -- V0 : plus haut que l'objet le plus grand (×160)
	-- bug 4 : un objet dont la boîte a un côté d'au moins GrabBoxFrom studs se prend à la distance de sa boîte (son point le
	-- plus proche), pas de son pied ni de son invite, côté serveur comme côté client ; plus petit : comme avant.
	GrabBoxFrom = 8, -- V0 : la portée de prise (Bat.DroppedGrabMaxDistance, PvP.StealMaxDistance : 8 studs)
	-- Cantin 16/12 (Features.HugeGrabNearFoot / …Dev, « le trou noir… j'ai pu le prendre de hyper loin ») : cette boîte de
	-- prise fait au plus GrabBoxMaxSide studs de côté (largeur, profondeur et hauteur depuis le bas), autour du pied de
	-- l'objet (Shared/BigItemPrompt.GrabPoint) : un trou noir de 10 000 kg (×160, 880 studs de large) se prend à 8 studs
	-- de cette boîte réduite, plus à 8 studs de son bord à 440 studs de là. Plus petit (tout objet de 48 studs au plus) :
	-- comme avant.
	GrabBoxMaxSide = 48, -- V0 à valider par Cantin : au plus 24 + 8 = 32 studs du centre de l'objet, à hauteur du perso
	-- a220 (V0) : chez le porteur seulement (CarryController), un objet porté à partir de cette échelle devient
	-- translucide (LocalTransparencyModifier CarryFade) pour qu'il voie encore son perso et la rue ; les autres le voient
	-- plein. CarryFade = 0 : jamais.
	-- a418, V0 (décision de Cantin 23/11, variante A2) : 4 garde à peu près les mêmes objets translucides qu'avant (≥ 86 kg,
	-- 7,5 % des tirages à ×1 ; avant 2,5, ≥ 91 kg, 6,8 %) ; 2,5 rendrait translucides tous ceux de 20 kg et plus.
	CarryFadeFromScale = 4,
	-- Cantin 21/12 (Features.CarryFadeForAll) : mêmes seuil et fondu chez tous les joueurs, porté sur la tête ou tenu en main.
	CarryFade = 0.55,
	-- Cantin 21/12 (Features.CarryWeightPhysics) : vitesse et hauteur de saut du porteur selon le poids. ×1 jusqu'à
	-- FromKg, puis une courbe douce (lissée aux deux bouts, en échelle logarithmique du poids) jusqu'à ToKg, puis plus rien
	-- ne baisse (ItemWeight.CarryFactors). Toutes les valeurs sont des V0 à valider par Cantin, sauf 5 et 50 000 kg.
	CarryPhysics = {
		FromKg = 5, -- Cantin : « 5 kg = comme aujourd'hui »
		ToKg = 50000, -- Cantin : l'exemple de l'objet énorme
		MinSpeed = 0.7, -- V0 (22/12) : part de la vitesse gardée à ToKg et plus, objet pris à un PNJ
		-- V0 (22/12) : la même, objet volé à un joueur (Cantin : « ça s'applique à un objet volé à un joueur, oui »). Moins
		-- dure : sa vitesse fixe est déjà sous celle de la victime (34 contre 40 dans la zone safe), et rien ne la rattrape.
		MinStolenSpeed = 0.8,
		-- V0 (22/12) : part de la hauteur de saut gardée à ToKg et plus : 7,2 → 5 studs, au-dessus du plus haut obstacle du
		-- trajet entre les boutiques (4,6 studs, mesuré dans la place DEV le 22/12 ; marches et bordures : 2 au plus).
		MinJump = 0.7,
		-- V0 : dans le couloir, un objet pris dans un magasin PNJ ne fait jamais descendre le porteur sous cette part de la
		-- marche du porteur au panneau de la zone du magasin (Zones.PanelCarrySpeed, la vitesse de base du vigile) : qui pouvait
		-- tenir son écart le peut encore. 0 : pas de plancher.
		ChaseFloor = 1,
	},
	-- V0 : objet tenu à deux mains (AnimationController, HoldItem) à partir de ce poids (l'ancien Big = 80 kg).
	TwoHandsFrom = 50,

	-- Affichage (ItemWeight.Format) : « 3.4 kg », « 12 kg », « 1,250 kg » (V0 : séparateur anglais des milliers, les
	-- textes du jeu sont en anglais, L-036).
	Unit = "kg",
	ThousandsSeparator = ",",
	-- Noms posés par le code (V0) : attribut Weight (kg) des modèles d'objet (présentoir, sol, en main, porté) et
	-- élément facultatif Weight des billboards et cases qui montrent déjà le revenu (Contract/UI).
	Attribute = "Weight",
	-- a234 : attribut posé par DisplayService sur un objet exposé réduit pour tenir dans le FitSize de son présentoir
	-- (nombre < 1, la réduction ; absent : aucune). VfxController le retire de la copie du socle « BEST ITEM ».
	FitScaleAttribute = "FitScale",
	-- a491 (L-429, bug d'échelle) : échelle propre du modèle livré (Model:GetScale de l'ITM : 3,57 pour 37 objets du lot
	-- Meshy), posée par DisplayService et CarryService sur la copie quand elle n'est pas 1 (absente : 1). Les échelles du
	-- poids et leurs plafonds (HeldMaxScale, RarestMaxScale, CarryFadeFromScale) se comptent à partir d'elle.
	BaseScaleAttribute = "BaseScale",
	Field = "Weight",
}

-- a513 : le poids V2 remplace les paliers et l'exposant du revenu (coupé : rien ne change).
if WEIGHT_V2 then
	Weight.Tiers = Weight.TiersV2
	Weight.IncomeExponent = Weight.IncomeExponentV2
end

-- Cantin 28/11, variante A : les objets énormes relèvent les plafonds de la taille (coupé : rien ne change).
if HUGE_WEIGHT_SIZE then
	Weight.MaxVisualScale = Weight.HugeMaxVisualScale
	Weight.CarryMaxScale = Weight.HugeCarryMaxScale
end

export type WeightConfig = typeof(Weight)

return DeepFreeze(Weight)
