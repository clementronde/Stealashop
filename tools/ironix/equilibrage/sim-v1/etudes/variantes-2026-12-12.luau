--!nocheck
-- Variantes de l'étude du 12/12 (L-802 et L-803, études v1 à v3 de l'équilibrage du début) : des PROPOSITIONS de valeurs, pas le jeu.
-- Chaque variante change en mémoire des lignes de Config/Economy et Config/Weight (le texte à remplacer doit exister une seule
-- fois : si Config a bougé depuis, le simulateur s'arrête en disant laquelle). Choisie par VARIANTE (base = le jeu tel quel).
-- base, petite, moyenne, forte, q15, q175, q175t, q175s, comp, q175l, q20, puis v5 suivi de lettres : f ou g (étage), t (arbre
-- niveau 3), p (présentoir 4), b (Box Luck 2). Exemple : v5gb. Assemblé par sim.sh devant rapport-rythme ou rapport-creux.

local function remplace(texte, ancien, nouveau, quoi)
	local i, j = string.find(texte, ancien, 1, true)
	assert(i, `{quoi} : « {ancien} » introuvable`)
	local i2 = string.find(texte, ancien, j + 1, true)
	assert(i2 == nil, `{quoi} : « {ancien} » plusieurs fois`)
	return string.sub(texte, 1, i - 1) .. nouveau .. string.sub(texte, j + 1)
end

local V = OPTIONS.Variante
local ARMES = OPTIONS.Achats == "armes"
local E, W = "Config/Economy", "Config/Weight"
local function eco(a, b)
	SOURCES[E] = remplace(SOURCES[E], a, b, E)
end
local function wgt(a, b)
	SOURCES[W] = remplace(SOURCES[W], a, b, W)
end
local INCOME_OLD = "Income = { Common = 1, Uncommon = 25, Rare = 625,"
local function arbre()
	eco("GlassThickness = { 2_600, 140_000, 7_700_000, 6.1e9, 9e12 }", "GlassThickness = { 1_000, 15_000, 7_700_000, 6.1e9, 9e12 }")
	eco("GlassRegen = { 3_500, 1_100_000, 11_000_000, 6.1e9, 5e12 }", "GlassRegen = { 1_500, 60_000, 11_000_000, 6.1e9, 5e12 }")
	eco("BoxLuck = { 22_000, 4_600_000, 940_000_000, 1.6e12, 150e12 }", "BoxLuck = { 5_000, 400_000, 940_000_000, 1.6e12, 150e12 }")
end
local function moyenne()
	eco(INCOME_OLD, "Income = { Common = 3, Uncommon = 30, Rare = 625,")
	arbre()
	eco("OfflineTime1 = { 98_000_000 },", "OfflineTime1 = { 10_000_000 },")
	eco("TreadmillCosts = { 150, 450, 34_000, 70_000, 150_000, 480_000,", "TreadmillCosts = { 150, 450, 6_000, 25_000, 90_000, 400_000,")
	eco("DisplaySlotCosts = { 600, 1_600, 34_000, 68_000,", "DisplaySlotCosts = { 600, 1_600, 12_000, 40_000,")
	wgt("{ Min = 1, Max = 2, Chance = 6, LuckExponent = 0 },", "{ Min = 1, Max = 2, Chance = 2, LuckExponent = 0 },")
	wgt("{ Min = 2, Max = 5, Chance = 14, LuckExponent = 0 },", "{ Min = 2, Max = 5, Chance = 8, LuckExponent = 0 },")
	wgt("{ Min = 10, Max = 20, Chance = 24, LuckExponent = 0 },", "{ Min = 10, Max = 20, Chance = 34, LuckExponent = 0 },")
end
-- Kit de la zone 3 (arme Crowbar + aura du kit, Flame, et son équivalente de boutique Fire, que le simulateur achète).
local function kit3(crowbar, aura)
	eco("Wrench = 400, Crowbar = 1_900_000,", `Wrench = 400, Crowbar = {crowbar},`)
	eco("Shine = 130,\n\t\tFire = 1_100_000,", `Shine = 130,\n\t\tFire = {aura},`)
	eco("Spark = 130,\n\t\tFlame = 1_100_000,", `Spark = 130,\n\t\tFlame = {aura},`)
end
if V == "petite" then
	eco(INCOME_OLD, "Income = { Common = 2.5, Uncommon = 25, Rare = 625,")
	arbre()
elseif V == "moyenne" then
	moyenne()
elseif V == "forte" then
	moyenne()
	eco("SpeedRequired = { 0, 15_000, 1_600_000, 170_000_000,", "SpeedRequired = { 0, 6_000, 600_000, 170_000_000,")
	kit3(700000, 300000)
elseif V == "q15" then
	moyenne()
	kit3(950000, 550000)
elseif V == "q175" then
	moyenne()
	kit3(1100000, 650000)
elseif V == "q20" then
	moyenne()
	kit3(1250000, 750000)
elseif V == "q175t" then
	moyenne()
	kit3(1100000, 650000)
	eco("400_000, 970_000, 1_400_000, 2_900_000, 5_300_000,", "400_000, 600_000, 900_000, 1_600_000, 5_300_000,")
elseif V == "q175s" then
	moyenne()
	kit3(1100000, 650000)
	eco("SpeedRequired = { 0, 15_000, 1_600_000, 170_000_000,", "SpeedRequired = { 0, 15_000, 1_000_000, 170_000_000,")
elseif V == "comp" then
	moyenne()
	kit3(1100000, 650000)
	eco("400_000, 970_000, 1_400_000, 2_900_000, 5_300_000,", "400_000, 600_000, 900_000, 1_600_000, 5_300_000,")
	eco("SpeedRequired = { 0, 15_000, 1_600_000, 170_000_000,", "SpeedRequired = { 0, 10_000, 1_000_000, 170_000_000,")
elseif V == "q175l" then
	moyenne()
	kit3(1100000, 650000)
	eco("90_000, 400_000, 970_000, 1_400_000, 2_900_000, 5_300_000,", "60_000, 200_000, 450_000, 900_000, 1_600_000, 5_300_000,")
elseif string.sub(V, 1, 2) == "v5" then
	-- 5e variante (étude v3) : la 4e lissée, puis les briques demandées par les lettres après « v5 ».
	moyenne()
	kit3(1100000, 650000)
	eco("90_000, 400_000, 970_000, 1_400_000, 2_900_000, 5_300_000,", "60_000, 200_000, 450_000, 900_000, 1_600_000, 5_300_000,")
	local opt = string.sub(V, 3)
	if string.find(opt, "f") then -- étage : 3,7M + 6,2M -> 500K + 1M
		eco("Floor2Cost = 3_700_000,", "Floor2Cost = 500_000,")
		eco("Floor2Costs = { 6_200_000, 7_000_000,", "Floor2Costs = { 1_000_000, 7_000_000,")
	end
	if string.find(opt, "g") then -- étage plus doux : 3,7M + 6,2M -> 900K + 1,6M
		eco("Floor2Cost = 3_700_000,", "Floor2Cost = 900_000,")
		eco("Floor2Costs = { 6_200_000, 7_000_000,", "Floor2Costs = { 1_600_000, 7_000_000,")
	end
	if string.find(opt, "t") then -- arbre niveau 3 : 7,7M et 11M -> 1,5M et 2,5M
		eco("GlassThickness = { 1_000, 15_000, 7_700_000,", "GlassThickness = { 1_000, 15_000, 1_500_000,")
		eco("GlassRegen = { 1_500, 60_000, 11_000_000,", "GlassRegen = { 1_500, 60_000, 2_500_000,")
	end
	if string.find(opt, "p") then -- présentoir 4 : 40K -> 68K (comme aujourd hui)
		eco("DisplaySlotCosts = { 600, 1_600, 12_000, 40_000,", "DisplaySlotCosts = { 600, 1_600, 12_000, 68_000,")
	end
	if string.find(opt, "b") then -- Box Luck 2 : 400K -> 250K
		eco("BoxLuck = { 5_000, 400_000,", "BoxLuck = { 5_000, 250_000,")
	end
elseif V == "v6a" or V == "v6b" or V == "v6c" then
	-- Variantes 6 (étude v4, L-802) : la 5e (v5gb), puis, de a à c, de plus en plus de baisses pour les zones 2 et 3.
	-- a : tapis, niveaux 5 à 10 : 25K, 60K, 200K, 450K, 900K, 1,6M -> 10K, 30K, 100K, 250K, 500K, 1M.
	-- b : a + kit de la zone 3 1,75M -> 1M (Crowbar 600K, Fire et Flame 400K) + présentoirs 3 et 4 12K, 40K -> 6K, 20K.
	-- c : b + revenu de base Commun 3 -> 5 et Peu commun 30 -> 50 (l'écart ×10 entre les deux est gardé).
	moyenne()
	if V == "v6a" then
		kit3(1100000, 650000)
	else
		kit3(600000, 400000)
	end
	eco("TreadmillCosts = { 150, 450, 6_000, 25_000, 90_000, 400_000, 970_000, 1_400_000, 2_900_000, 5_300_000,", "TreadmillCosts = { 150, 450, 6_000, 10_000, 30_000, 100_000, 250_000, 500_000, 1_000_000, 5_300_000,")
	eco("Floor2Cost = 3_700_000,", "Floor2Cost = 900_000,")
	eco("Floor2Costs = { 6_200_000, 7_000_000,", "Floor2Costs = { 1_600_000, 7_000_000,")
	eco("BoxLuck = { 5_000, 400_000,", "BoxLuck = { 5_000, 250_000,")
	if V ~= "v6a" then
		eco("DisplaySlotCosts = { 600, 1_600, 12_000, 40_000,", "DisplaySlotCosts = { 600, 1_600, 6_000, 20_000,")
	end
	if V == "v6c" then
		eco("Income = { Common = 3, Uncommon = 30, Rare = 625,", "Income = { Common = 5, Uncommon = 50, Rare = 625,")
	end
elseif V ~= "base" and V ~= "" then
	error("variante inconnue " .. V)
end

