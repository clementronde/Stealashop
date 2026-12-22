--!strict
-- Auras (multiplicateur de puissance) et trails (multiplicateur de vitesse) de la
-- boutique d'auras (Partie 1, sections 5.10 et 7.4). Lu par CosmeticService (possession,
-- équipement, multiplicateurs, effets), ShopService (prix), CosmeticController et
-- AuraShopController (client).
-- Une aura et un trail équipés à la fois ; on garde tout ce qu'on a acheté, et
-- acheter un palier ne demande pas d'avoir le précédent.
--
-- Origine de chaque valeur, notée en commentaire :
--   doc   valeur de la Partie 1 (tables 7.4, sections 5.10 et 7.1) ;
--   V0    V0 proposé, absent du doc, à régler à l'œil.
--
-- `Id` est la clé de la sauvegarde (Cosmetics.Auras, Cosmetics.Trails, 9.5) et de
-- BuyItem / EquipCosmetic (9.4). `DisplayName` est le nom affiché, en anglais (L-036).
-- `Texture` est le nom du Decal de Clément (MOD-045 : PNG 256 × 256 sur fond transparent),
-- cherché dans ReplicatedStorage/Assets, sous-dossiers compris (le premier Decal de ce nom), au
-- format `FX_Aura_<Nom>` / `FX_Trail_<Nom>` de 10.4. Le <Nom> est le nom français d'origine sans
-- accents : c'est un nom technique, que L-036 ne traduit pas. Les 11 Decals sont livrés dans
-- ReplicatedStorage/Assets/FX (Clément, 2026-11-07, L-042).
-- Le même nom désigne aussi l'effet complet de Clément (vague 26, L-097 point 1) : le modèle
-- Assets/FX/Auras/FX_Aura_<Nom> ou Assets/FX/Trails/FX_Trail_<Nom>, dont CosmeticService copie les
-- Attachments sur le personnage ; sans ce modèle, l'effet est refait à partir du Decal. Lien Id ↔
-- modèle : Spark = Etincelle, Flame = Flamme, Lightning = Foudre, Plasma, Galaxy = Galaxie,
-- Royal = Royale ; Dust = Poussiere, Wind = Vent, Turbo, Comet = Comete, Hyperspace = Hyperespace.
-- `Color` est la couleur principale du palier (10.4) : elle teinte les particules, la lumière et
-- le trail (texture de Clément en gris ou en blanc, comme ENV_Texture_Stud, L-030). Couleurs de
-- Clément (MOD-045, L-042).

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

-- L-661 (09/12) : Config/Features et Config/ProductIds chargés s'ils sont là (bancs à liste de modules fixe, comme
-- Config/SkillTree) ; sans eux, interrupteur coupé et IsDev faux (PROD).
local function optional(name: string): any
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild(name)
	end)
	if found and module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" then
			return result
		end
	end
	return {}
end
local FEATURES: any = optional("Features")
-- L-661 (Clément 09/12, validé par Cantin) : 21 trails, allumés partout (Features.Trails21) ou dans le jeu DEV seulement
-- (Trails21Dev et ProductIds.IsDev). Lu une fois, au chargement. Coupé : les 5 trails d'avant, tels quels.
local TRAILS_21: boolean = FEATURES.Trails21 == true or (FEATURES.Trails21Dev == true and optional("ProductIds").IsDev == true)

export type CosmeticKind = "Aura" | "Trail"

export type Cosmetic = {
	Id: string,
	Kind: CosmeticKind,
	Order: number, -- palier, du plus faible au plus fort
	DisplayName: string,
	Multiplier: number, -- aura : M aura des dégâts ; trail : M trail de la Speed affichée (7.1, v2)
	Price: number, -- en $ du jeu
	TargetZones: { number }, -- { première, dernière } zone visée
	Texture: string,
	Color: Color3,
	-- Vague 63 (a210) : ancienne aura retirée de la boutique (vague 63) ; gardée dans ById pour les
	-- sauvegardes, les kits de Config/Zones et les récompenses de Config/Index.
	Retired: boolean?,
}

-- Rééquilibrage v2 (Cantin, 2026-11-14 ; note equilibrage-v2-proposition.md, 4.4, V0 proposés) : l'aura est LE
-- multiplicateur de force (dégâts d'un coup = P arme × M aura) ; un kit par zone (arme, aura, trail), mêmes paliers
-- pour les auras et les trails (×2, ×3, ×5, ×8, ×12), plus Royal ×20. Galaxy : palier du milieu de la zone 5.
-- Color : couleurs de Clément (MOD-045, liaison L-042, 2026-11-07).
-- Vague 63 (a210) : les 6 anciennes auras, retirées de la boutique (a438 : plus de Features.NewAuras) ; gardées pour
-- les sauvegardes (migration), les kits de Config/Zones et les récompenses de Config/Index.
-- Vague 68 (a226, V0 proposés) : prix revus avec ceux des armes (Config/Tools, temps entre zones qui s'allonge) ;
-- la première aura et la première traînée à 100 $ (L-210 (a), Clément : achetables dès le tuto, où l'objet Rare
-- exposé rapporte 5 $/s ; la clé à molette reste donnée). Multiplicateurs inchangés. Avant : 500, 60 K, 1,5 M, 30 M,
-- 400 M, 8 B (auras) ; 300, 40 K, 1 M, 20 M, 2,5 B (traînées) ; Storm 300 K, Demon 2 B.
local LegacyAuras: { Cosmetic } = {
	{ Id = "Spark", Kind = "Aura", Order = 1, DisplayName = "Spark", Multiplier = 2, Price = 100, TargetZones = { 2, 2 }, Texture = "FX_Aura_Etincelle", Color = Color3.fromRGB(255, 217, 59) },
	{ Id = "Flame", Kind = "Aura", Order = 2, DisplayName = "Flame", Multiplier = 3, Price = 4_700, TargetZones = { 3, 3 }, Texture = "FX_Aura_Flamme", Color = Color3.fromRGB(255, 106, 26) }, -- V0 proposé (Cantin, 20/11), avant : 120_000
	{ Id = "Lightning", Kind = "Aura", Order = 3, DisplayName = "Lightning", Multiplier = 5, Price = 130_000, TargetZones = { 4, 4 }, Texture = "FX_Aura_Foudre", Color = Color3.fromRGB(47, 196, 255) }, -- V0 proposé (Cantin, 20/11), avant : 6_000_000
	{ Id = "Plasma", Kind = "Aura", Order = 4, DisplayName = "Plasma", Multiplier = 8, Price = 1_900_000, TargetZones = { 5, 5 }, Texture = "FX_Aura_Plasma", Color = Color3.fromRGB(255, 59, 212) }, -- V0 proposé (Cantin, 20/11), avant : 180_000_000
	{ Id = "Galaxy", Kind = "Aura", Order = 5, DisplayName = "Galaxy", Multiplier = 12, Price = 15_000_000, TargetZones = { 5, 5 }, Texture = "FX_Aura_Galaxie", Color = Color3.fromRGB(139, 92, 255) }, -- V0 proposé (Cantin, 20/11), avant : 1_500_000_000
	{ Id = "Royal", Kind = "Aura", Order = 6, DisplayName = "Royal", Multiplier = 20, Price = 110_000_000, TargetZones = { 6, 6 }, Texture = "FX_Aura_Royale", Color = Color3.fromRGB(255, 194, 26) }, -- V0 proposé (Cantin, 20/11), avant : 11_000_000_000
}

-- Vague 63 (a210, L-205 et L-206) : les 8 auras de Clément (prix validés par lui en L-210, vague 66).
-- Ordre de Clément (L-205), du plus simple au plus fort. Les 6 paliers d'aujourd'hui
-- gardent leur multiplicateur, leur prix et leurs zones (×2, ×3, ×5, ×8, ×12, ×20 : mêmes PV de vitrine, même kit
-- par zone dans Config/Zones) ; deux paliers s'intercalent : Storm ×4 (fin de zone 3) et Demon ×16 (fin de zone 5).
-- Id = clé de sauvegarde, en anglais (L-036) ; « Lightning » est pris par l'ancienne aura, d'où Storm pour Éclair
-- (nuage, pluie et éclairs). Texture = modèle de Clément dans Assets/FX/Auras (et ICON_Aura_<Nom> de L-179).
-- Prix de Storm et Demon, Id, DisplayName et Color : V0 proposés, absents du doc.
local NewAuras: { Cosmetic } = {
	{ Id = "Shine", Kind = "Aura", Order = 1, DisplayName = "Shine", Multiplier = 2, Price = 100, TargetZones = { 2, 2 }, Texture = "FX_Aura_Shine", Color = Color3.fromRGB(255, 240, 170) },
	{ Id = "Fire", Kind = "Aura", Order = 2, DisplayName = "Fire", Multiplier = 3, Price = 4_700, TargetZones = { 3, 3 }, Texture = "FX_Aura_Feu", Color = Color3.fromRGB(255, 106, 26) }, -- V0 proposé (Cantin, 20/11), avant : 120_000
	{ Id = "Storm", Kind = "Aura", Order = 3, DisplayName = "Storm", Multiplier = 4, Price = 22_000, TargetZones = { 3, 3 }, Texture = "FX_Aura_Eclair", Color = Color3.fromRGB(47, 196, 255) }, -- V0 proposé (Cantin, 20/11), avant : 1_000_000
	{ Id = "Poison", Kind = "Aura", Order = 4, DisplayName = "Poison", Multiplier = 5, Price = 130_000, TargetZones = { 4, 4 }, Texture = "FX_Aura_Poison", Color = Color3.fromRGB(120, 230, 60) }, -- V0 proposé (Cantin, 20/11), avant : 6_000_000
	{ Id = "Tornado", Kind = "Aura", Order = 5, DisplayName = "Tornado", Multiplier = 8, Price = 1_900_000, TargetZones = { 5, 5 }, Texture = "FX_Aura_Tornado", Color = Color3.fromRGB(200, 210, 220) }, -- V0 proposé (Cantin, 20/11), avant : 180_000_000
	{ Id = "Angel", Kind = "Aura", Order = 6, DisplayName = "Angel", Multiplier = 12, Price = 15_000_000, TargetZones = { 5, 5 }, Texture = "FX_Aura_Angel", Color = Color3.fromRGB(255, 230, 150) }, -- V0 proposé (Cantin, 20/11), avant : 1_500_000_000
	{ Id = "Demon", Kind = "Aura", Order = 7, DisplayName = "Demon", Multiplier = 16, Price = 39_000_000, TargetZones = { 5, 5 }, Texture = "FX_Aura_Demon", Color = Color3.fromRGB(220, 30, 40) }, -- V0 proposé (Cantin, 20/11), avant : 4_000_000_000
	{ Id = "Chained", Kind = "Aura", Order = 8, DisplayName = "Chained", Multiplier = 20, Price = 110_000_000, TargetZones = { 6, 6 }, Texture = "FX_Aura_Chained", Color = Color3.fromRGB(110, 70, 160) }, -- V0 proposé (Cantin, 20/11), avant : 11_000_000_000
}

-- Proposition a210 : chaque ancienne aura achetée devient la nouvelle de même multiplicateur (personne ne perd
-- rien). Appliquée au chargement du profil par CosmeticService, toujours (a438).
local Migration: { [string]: string } = {
	Spark = "Shine",
	Flame = "Fire",
	Lightning = "Poison",
	Plasma = "Tornado",
	Galaxy = "Angel",
	Royal = "Chained",
}

local Auras: { Cosmetic } = NewAuras

-- Rééquilibrage v2 (note 4.4, V0 proposés) : le trail multiplie la Speed affichée (Vitesse × M trail), d'où sort
-- la marche (Formulas.WalkSpeed, en log) : un trail ×2 vaut un niveau de tapis.
-- Color : couleurs de Clément (MOD-045, liaison L-042, 2026-11-07).
local Trails: { Cosmetic } = {
	{ Id = "Dust", Kind = "Trail", Order = 1, DisplayName = "Dust", Multiplier = 2, Price = 100, TargetZones = { 2, 2 }, Texture = "FX_Trail_Poussiere", Color = Color3.fromRGB(229, 195, 138) },
	{ Id = "Wind", Kind = "Trail", Order = 2, DisplayName = "Wind", Multiplier = 3, Price = 3_100, TargetZones = { 3, 3 }, Texture = "FX_Trail_Vent", Color = Color3.fromRGB(140, 255, 212) }, -- V0 proposé (Cantin, 20/11), avant : 80_000
	{ Id = "Turbo", Kind = "Trail", Order = 3, DisplayName = "Turbo", Multiplier = 5, Price = 88_000, TargetZones = { 4, 4 }, Texture = "FX_Trail_Turbo", Color = Color3.fromRGB(255, 122, 26) }, -- V0 proposé (Cantin, 20/11), avant : 4_000_000
	{ Id = "Comet", Kind = "Trail", Order = 4, DisplayName = "Comet", Multiplier = 8, Price = 1_200_000, TargetZones = { 5, 5 }, Texture = "FX_Trail_Comete", Color = Color3.fromRGB(79, 195, 255) }, -- V0 proposé (Cantin, 20/11), avant : 120_000_000
	{ Id = "Hyperspace", Kind = "Trail", Order = 5, DisplayName = "Hyperspace", Multiplier = 12, Price = 30_000_000, TargetZones = { 6, 6 }, Texture = "FX_Trail_Hyperespace", Color = Color3.fromRGB(155, 92, 255) }, -- V0 proposé (Cantin, 20/11), avant : 3_000_000_000
}

-- L-661 (Clément 09/12, VFX-002, validé par Cantin ; Features.Trails21 / Trails21Dev) : 21 trails, un par rang d'arme
-- (Config/Tools), avec les 16 modèles FX_Trail_<Nom> de Clément (ReplicatedStorage/Assets/FX/Trails). Order = rang de
-- l'arme ; Price (table 1) et TargetZones = ceux de l'arme du même rang, sauf Sweat (rang 1 : Fists est gratuite, 40 $
-- de la liste VFX-002). Toutes les valeurs sont des V0 de Clément (L-661). Id : Galaxy et Lightning sont pris par les
-- anciennes auras (LegacyAuras, Migration), d'où GalaxyTrail et LightningTrail (noms affichés « Galaxy » et « Lightning »).
-- Prix de la table 2 : Config/Economy, Trails21Prices. Allumé, les 5 trails d'avant prennent leur rang (RANKS) et Dust
-- vise la zone 1 ; leurs prix et multiplicateurs ne changent pas.
local NewTrails: { Cosmetic } = {
	{ Id = "Sweat", Kind = "Trail", Order = 1, DisplayName = "Sweat", Multiplier = 1.5, Price = 40, TargetZones = { 1, 1 }, Texture = "FX_Trail_Sueur", Color = Color3.fromRGB(110, 190, 255) },
	{ Id = "Confetti", Kind = "Trail", Order = 3, DisplayName = "Confetti", Multiplier = 2.2, Price = 140, TargetZones = { 1, 1 }, Texture = "FX_Trail_Confettis", Color = Color3.fromRGB(255, 90, 90) },
	{ Id = "Foam", Kind = "Trail", Order = 4, DisplayName = "Foam", Multiplier = 2.3, Price = 300, TargetZones = { 2, 2 }, Texture = "FX_Trail_Ecume", Color = Color3.fromRGB(40, 210, 235) },
	{ Id = "Ink", Kind = "Trail", Order = 5, DisplayName = "Ink", Multiplier = 2.5, Price = 550, TargetZones = { 2, 2 }, Texture = "FX_Trail_Encre", Color = Color3.fromRGB(95, 35, 170) },
	{ Id = "Coins", Kind = "Trail", Order = 6, DisplayName = "Coins", Multiplier = 2.6, Price = 950, TargetZones = { 2, 2 }, Texture = "FX_Trail_Pieces", Color = Color3.fromRGB(255, 205, 40) },
	{ Id = "Sand", Kind = "Trail", Order = 7, DisplayName = "Sand", Multiplier = 2.8, Price = 1_700, TargetZones = { 2, 2 }, Texture = "FX_Trail_Sable", Color = Color3.fromRGB(214, 170, 90) },
	{ Id = "Snow", Kind = "Trail", Order = 9, DisplayName = "Snow", Multiplier = 3.3, Price = 6_000, TargetZones = { 3, 3 }, Texture = "FX_Trail_Neige", Color = Color3.fromRGB(220, 240, 255) },
	{ Id = "Footprints", Kind = "Trail", Order = 10, DisplayName = "Footprints", Multiplier = 3.7, Price = 12_000, TargetZones = { 3, 3 }, Texture = "FX_Trail_Empreintes", Color = Color3.fromRGB(80, 255, 120) },
	{ Id = "CandyCane", Kind = "Trail", Order = 11, DisplayName = "Candy Cane", Multiplier = 4, Price = 23_000, TargetZones = { 3, 3 }, Texture = "FX_Trail_CanneSucre", Color = Color3.fromRGB(230, 40, 60) },
	{ Id = "Aurora", Kind = "Trail", Order = 12, DisplayName = "Aurora", Multiplier = 4.5, Price = 45_000, TargetZones = { 3, 3 }, Texture = "FX_Trail_Aurore", Color = Color3.fromRGB(30, 230, 120) },
	{ Id = "LightningTrail", Kind = "Trail", Order = 14, DisplayName = "Lightning", Multiplier = 6, Price = 210_000, TargetZones = { 4, 4 }, Texture = "FX_Trail_Eclair", Color = Color3.fromRGB(255, 230, 60) },
	{ Id = "Rainbow", Kind = "Trail", Order = 15, DisplayName = "Rainbow", Multiplier = 7, Price = 510_000, TargetZones = { 4, 4 }, Texture = "FX_Trail_ArcEnCiel", Color = Color3.fromRGB(255, 80, 200) },
	{ Id = "Lava", Kind = "Trail", Order = 17, DisplayName = "Lava", Multiplier = 10, Price = 9_900_000, TargetZones = { 5, 5 }, Texture = "FX_Trail_Lave", Color = Color3.fromRGB(255, 110, 20) },
	{ Id = "GalaxyTrail", Kind = "Trail", Order = 19, DisplayName = "Galaxy", Multiplier = 16, Price = 69_000_000, TargetZones = { 6, 6 }, Texture = "FX_Trail_Galaxie", Color = Color3.fromRGB(150, 60, 255) },
	{ Id = "Phoenix", Kind = "Trail", Order = 20, DisplayName = "Phoenix", Multiplier = 20, Price = 250_000_000, TargetZones = { 6, 6 }, Texture = "FX_Trail_Phenix", Color = Color3.fromRGB(255, 150, 30) },
	{ Id = "BlackHole", Kind = "Trail", Order = 21, DisplayName = "Void", Multiplier = 25, Price = 960_000_000, TargetZones = { 6, 6 }, Texture = "FX_Trail_TrouNoir", Color = Color3.fromRGB(120, 40, 220) },
}
-- L-661 : rang des 5 trails d'avant parmi les 21 (Order quand l'interrupteur est allumé).
local RANKS: { [string]: number } = { Dust = 2, Wind = 8, Turbo = 13, Comet = 16, Hyperspace = 18 }
if TRAILS_21 then
	for _, trail in Trails do
		trail.Order = RANKS[trail.Id]
		if trail.Id == "Dust" then
			trail.TargetZones = { 1, 1 } -- L-661 : Dust vise la zone 1 (avant : la zone 2)
		end
	end
	for _, trail in NewTrails do
		table.insert(Trails, trail)
	end
	table.sort(Trails, function(a: Cosmetic, b: Cosmetic): boolean
		return a.Order < b.Order
	end)
end
-- Cantin 22/12 (note 2026-12-22_calage_zones_7_a_12.md, 1.1) : zone 7 allumée (Config/Rarities.ZoneOdds[7]) avec la table 2 et
-- les 21 trails, un 22e trail : × 40, 20 Qa (prix de la table 2, écrit ici). Id, nom, texture et couleur : V0 du code, le
-- modèle FX_Trail_Sakura et l'icône ICON_Trail_Sakura sont demandés à Clément. Éteinte : les 21 trails, exactement.
local ZONE7: boolean = TRAILS_21 and ECO ~= nil and type(optional("Rarities").ZoneOdds) == "table" and optional("Rarities").ZoneOdds[7] ~= nil
local ZONE_TRAIL_IDS: { [string]: boolean } = {}
if ZONE7 then
	local zoneTrails: { Cosmetic } = { -- [zone − 6] : un trail de plus par zone ouverte
		{ Id = "Sakura", Kind = "Trail", Order = 22, DisplayName = "Sakura", Multiplier = 40, Price = 20_000_000_000_000_000, TargetZones = { 7, 7 }, Texture = "FX_Trail_Sakura", Color = Color3.fromRGB(255, 160, 205) },
		-- Zones 8 à 12 : multiplicateurs et prix de la même note ; Id, noms, textures et couleurs V0, à confirmer avec Clément
		-- avant d'allumer la zone (un Id entre dans les sauvegardes au premier achat).
		{ Id = "Paws", Kind = "Trail", Order = 23, DisplayName = "Paw Prints", Multiplier = 64, Price = 3.5e18, TargetZones = { 8, 8 }, Texture = "FX_Trail_Pattes", Color = Color3.fromRGB(255, 190, 120) },
		{ Id = "Runes", Kind = "Trail", Order = 24, DisplayName = "Runes", Multiplier = 100, Price = 110e18, TargetZones = { 9, 9 }, Texture = "FX_Trail_Runes", Color = Color3.fromRGB(90, 200, 255) },
		{ Id = "Scarabs", Kind = "Trail", Order = 25, DisplayName = "Golden Scarabs", Multiplier = 160, Price = 1.3e21, TargetZones = { 10, 10 }, Texture = "FX_Trail_Scarabees", Color = Color3.fromRGB(255, 200, 60) },
		{ Id = "DragonFire", Kind = "Trail", Order = 26, DisplayName = "Dragon Fire", Multiplier = 250, Price = 13e21, TargetZones = { 11, 11 }, Texture = "FX_Trail_FeuDeDragon", Color = Color3.fromRGB(255, 80, 40) },
		{ Id = "Tide", Kind = "Trail", Order = 27, DisplayName = "Tide", Multiplier = 400, Price = 140e21, TargetZones = { 12, 12 }, Texture = "FX_Trail_Maree", Color = Color3.fromRGB(0, 170, 190) },
	}
	for index = 1, #optional("Rarities").ZoneOdds - 6 do
		table.insert(Trails, zoneTrails[index])
		ZONE_TRAIL_IDS[zoneTrails[index].Id] = true
	end
end
local NEW_TRAIL: { [string]: boolean } = {}
for _, trail in NewTrails do
	NEW_TRAIL[trail.Id] = true
end

-- Auras et trails partagent le même espace d'Id (un seul catalogId pour BuyItem).
-- Les anciennes auras restent dans ById, marquées Retired (pas dans Auras : ni boutique ni
-- achat) : un Id d'ancienne aura (sauvegarde, kit de Config/Zones, récompense de Config/Index) se lit toujours.
local ById: { [string]: Cosmetic } = {}
local retired: { Cosmetic } = {}
for _, cosmetic in LegacyAuras do
	cosmetic.Retired = true
	table.insert(retired, cosmetic)
end
for _, list in { Auras, Trails, retired } do
	for _, cosmetic in list do
		assert(ById[cosmetic.Id] == nil, `Config.Cosmetics : Id en double {cosmetic.Id}`)
		-- a486 : prix pris dans la table active de l'économie (Config/Economy ; une ancienne aura y a le prix de son
		-- équivalente). Les multiplicateurs ne dépendent pas de la table.
		if ECO ~= nil and not ZONE_TRAIL_IDS[cosmetic.Id] then
			-- L-661 : les 16 trails ajoutés ont leurs prix à part (Config/Economy, Trails21Prices), lus seulement allumé.
			local price = if NEW_TRAIL[cosmetic.Id] then (ECO.Trails21Prices or {})[cosmetic.Id] else ECO.CosmeticPrices[cosmetic.Id]
			assert(type(price) == "number", `Config/Cosmetics : prix de {cosmetic.Id} absent de Config/Economy`)
			cosmetic.Price = price
		end
		ById[cosmetic.Id] = cosmetic
	end
end
-- Proposition a210 : la migration garde le multiplicateur (même kit, mêmes PV de vitrine).
for old, new in Migration do
	local before: number? = nil
	for _, legacy in LegacyAuras do
		if legacy.Id == old then
			before = legacy.Multiplier
		end
	end
	local after: number? = nil
	for _, aura in NewAuras do
		if aura.Id == new then
			after = aura.Multiplier
		end
	end
	assert(before ~= nil and before == after, `Config.Cosmetics : migration {old} → {new} sans le même multiplicateur`)
	-- L-661 : aucune migration d'aura ne part d'un trail ajouté ni n'y arrive (GalaxyTrail ≠ Galaxy, LightningTrail ≠ Lightning).
	assert(not NEW_TRAIL[old] and not NEW_TRAIL[new], `Config.Cosmetics : migration {old} → {new} sur un trail de L-661`)
end

-- Id à jour : une ancienne aura donne sa remplaçante (Migration) ; sinon l'Id tel quel.
local function current(id: string): string
	return Migration[id] or id
end

local Cosmetics = {
	Auras = Auras,
	Trails = Trails,
	ById = ById,
	-- Vague 63 (a210) : proposition des 8 auras de Clément (L-205) et migration des 6 anciennes, en jeu depuis la
	-- vague 66. Current(id) : Id à jour (Grant, Equip, Owns de CosmeticService).
	NewAuras = NewAuras,
	LegacyAuras = LegacyAuras,
	Migration = Migration,
	Current = current,
	-- L-661 (Features.Trails21 / Trails21Dev) : true quand les 21 trails sont allumés sur ce serveur ; nil coupé (le module
	-- est alors exactement celui d'avant, banc a486).
	Trails21 = (if TRAILS_21 then true else nil) :: boolean?,
	-- L-661 : coupure des particules du trail à l'arrêt (CosmeticController, client, visuel seulement), allumée avec les
	-- 21 trails (nil coupé). Vitesse horizontale du HumanoidRootPart (studs/s), mesurée toutes les Interval s : sous
	-- StopSpeed, les ParticleEmitter du trail passent à Enabled = false ; au-dessus de MoveSpeed, ils reviennent (l'écart
	-- évite le clignotement). Valeurs « environ 2 » et « environ 3 » de Clément (L-661) ; Interval : V0 proposé (09/12).
	TrailStop = (if TRAILS_21 then { StopSpeed = 2, MoveSpeed = 3, Interval = 0.15 } else nil) :: { StopSpeed: number, MoveSpeed: number, Interval: number }?,
	-- doc 7.1 : sans aura ou sans trail équipé, le multiplicateur vaut 1.
	NoneMultiplier = 1,
	-- doc 5.10 : les auras des autres joueurs perdent la moitié de leurs particules au-delà de
	-- 60 studs (distance à la caméra du joueur local ; CosmeticController).
	RemoteParticleCutDistance = 60,
	RemoteParticleCutFactor = 0.5,
	-- V0 : intervalle (s) entre deux mesures de distance des auras des autres joueurs.
	RemoteParticleCheckInterval = 0.5,
	-- a541 (L-511, piste A) : aura pendant le port (Features.AuraCarryMode / AuraCarryModeDev ; CosmeticController).
	-- Attribut CarryMode posé par Clément sur les Attachments des FX_Aura_* : "Off" ou "Dim" ; sans attribut : rien.
	CarryAura = {
		Attribute = "CarryMode",
		DimRate = 0.3, -- Clément (L-511) : débit des émetteurs d'un Attachment « Dim » = FullRate × 0,3
		DimLight = 0.3, -- Clément (L-511) : Brightness de ses lumières à 30 %
	},
	-- Cantin (06/12, audit L-566, Features.ClientCosmetics / ClientCosmeticsDev) : effets d'aura et de trail construits
	-- chez chaque client (CosmeticFxController). Le perso du joueur local a toujours les siens ; celui d'un autre joueur
	-- les reçoit à Distance studs ou moins (de la caméra à son HumanoidRootPart) et les perd au-delà de
	-- Distance + Hysteresis (pas de va-et-vient à la limite). Distance mesurée toutes les CheckInterval s.
	ClientFx = {
		Distance = 200, -- V0 proposé (06/12), absent du doc
		Hysteresis = 20, -- V0 proposé (06/12), absent du doc
		CheckInterval = 0.5, -- V0 proposé (06/12), comme RemoteParticleCheckInterval
	},
	-- Vague 63 (a210, L-206) : mouvement des pièces soudées des auras de Clément (attributs Spin, Orbit, Tumble,
	-- Period ; CosmeticController), une seule boucle côté client pour tous les porteurs.
	PieceMotion = {
		MaxDistance = 120, -- V0 : au-delà (studs, de la caméra à la pièce d'accroche), les pièces restent figées
		-- Vague GC3 (a283, audit a271 point 5) : sur appareil faible (ShatterController.IsLowEnd), distance plus courte ;
		-- et une pièce hors de l'écran reste figée (sphère autour de la pièce d'accroche : écart de la pièce + sa taille
		-- + ScreenMargin).
		MaxDistanceLow = 60, -- V0 proposé (Cantin, 23/11)
		OnScreenOnly = true, -- V0 proposé (Cantin, 23/11)
		ScreenMargin = 2, -- V0 proposé (Cantin, 23/11) : studs ajoutés à la sphère (bulles qui partent sur la flaque)
		-- Bulles (Period) : prototype de Clément (L-206) : gonfle de 0 à sa taille sur 86 % du cycle, enfle d'un coup,
		-- disparaît, puis repart ailleurs sur la flaque.
		BubbleGrowShare = 0.86, -- Clément (note du 2026-11-16)
		BubblePopShare = 0.07, -- V0 : part du cycle où la bulle enfle d'un coup (puis cachée jusqu'au cycle suivant)
		BubblePopScale = 1.25, -- V0 : taille au moment d'éclater (× taille livrée)
		BubbleMinScale = 0.05, -- V0 : taille de départ (une pièce ne peut pas avoir une taille nulle)
		BubbleSpread = 1.6, -- V0 : rayon (studs) autour de l'axe de la pièce d'accroche où la bulle réapparaît
	},
}

export type Cosmetics = typeof(Cosmetics)

return DeepFreeze(Cosmetics)
