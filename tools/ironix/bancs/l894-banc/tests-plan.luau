--!nocheck
-- Banc l894, partition (L-894, VFX-011 v5 d'Astra ; Reveal/ChestPlan, Reveal/Chest, Config/RevealChest, RevealController).
-- Vrais modules du dépôt (prélude : faux arbre ReplicatedStorage.Shared), jeu DEV (ProductIds.IsDev). Attentes en
-- littéraux : le tableau « Sept lectures du DEV » de docs/claude/vfx/VFX-011_ouverture_astra.md (section v5, objets témoins
-- de la démo, gains des coups tous au niveau 1), la partition de Clément (5, 8, 11, 14° ; 108, 101, 104° ; 99 tenu 0,25 s,
-- 999 tenu 0,375 s ; rupture 0,38 s avant la couleur, invisible à 0,24 s, éteinte à 0,10 s), jamais recalculées avec les
-- formules testées. Rouge sur la base (7ffdb210) : Reveal/ChestPlan absent.
-- Revue « quelle régression passerait au vert ? » : une durée de la partition, un angle du capot, un palier 99 / 999, la
-- cote finale (doit être celle du serveur), un son qui se superpose, l'interrupteur coupé qui changerait l'ouverture
-- d'aujourd'hui, un branchement de RevealController qui jouerait les deux ouvertures à la fois.

OVERRIDE["shared/Config/ProductIds"] = { IsDev = true }
local ChestPlan = load("client/Controllers/Reveal/ChestPlan")
local Weight = load("shared/Config/Weight")
local ItemOdds = load("shared/ItemOdds")
local UnboxPlan = load("shared/UnboxPlan")
local Features = load("shared/Config/Features")
local RC = "client/Controllers/RevealController.luau"
local CH = "client/Controllers/Reveal/Chest.luau"

------------------------------------------------------------------------------
-- 1. Les sept lectures du DEV (tableau de la doc v5)
------------------------------------------------------------------------------
-- { rareté, objet témoin, palier de Weight.Tiers, Noir, formes, appâts, 1 IN final, Fragments, Blanc, Couleur, Pose, Fin, sons }
local TABLE = {
	{ "Common", "Z1_Canette67", 1, 1.913, 3, 0, 10, 1.933, 2.213, 2.313, 3.093, 3.343, 13 },
	{ "Uncommon", "Z2_PerroquetPirate", 3, 2.085, 4, 0, 30, 2.105, 2.385, 2.485, 3.265, 3.515, 21 },
	{ "Rare", "Z2_Kraken", 5, 2.420, 4, 1, 560, 2.580, 2.860, 2.960, 3.760, 4.010, 27 },
	{ "Epic", "Z6_Meduse", 7, 2.660, 5, 1, 16, 2.960, 3.240, 3.340, 4.160, 4.410, 31 },
	{ "Legendary", "Z6_Pegase", 9, 2.960, 6, 2, 21, 3.420, 3.700, 3.800, 4.640, 5.180, 33 },
	{ "Mythic", "Z6_FoudreDeZeus", 10, 3.900, 7, 2, 250, 4.420, 4.700, 4.800, 5.660, 6.200, 35 },
	{ "Secret", "Secret_ToilettesEnOr", 11, 4.500, 6, 2, 3600, 5.140, 5.420, 5.520, 6.400, 6.940, 35 },
}
-- 23/12 : cote du jeu depuis LuckP3 (Cantin 18/12 : la chance exacte au tirage de référence, plus de ×N tiré) ; le reste du tableau
-- est la démo de la doc v5, jouée avec ses cotes à elle. Kraken, calcul à la main avec les tables de la zone 2 : colis Rare 1,2 % × 58,94 / 88,24
-- + Peu commun 24,8 % × 0,83 / 88,12 + Commun 74 % × 0,00747 / 89,60 = 1,0413 % de Rares ; × 0,7513 / 3,4869 (son poids parmi les 4 Rares)
-- × 85,8 % (sans effet) × 93,61 % (sans taille) = 1 sur 554,9, montré 550.
local ODDS_NOW = { Rare = 550 }
local EPS = 0.0015 -- la doc arrondit au millième

-- Plan « du serveur » : texte relu par UnboxPlan.parse, cote = celle du témoin, luck 1.00, six gains au niveau 1 (la démo).
local function serverPlan(rarity, odds)
	return UnboxPlan.parse(`Hammer:{rarity}|{odds}|1.00|111111`)
end

local partitions = {}
for _, row in TABLE do
	local rarity, id, tier = row[1], row[2], row[3]
	local kg = Weight.Tiers[tier].Min
	local oneIn = ItemOdds.OneIn(id, nil)
	local wantOdds = ODDS_NOW[rarity] or row[7]
	check(oneIn == wantOdds, `{rarity} : cote du témoin {id} = 1 IN {wantOdds} (lu : {tostring(oneIn)})`)
	local plan = serverPlan(rarity, row[7])
	check(plan ~= nil and plan.Odds == row[7] and plan.Luck == 1 and #plan.Hits == 6, `{rarity} : plan du serveur relu`)
	local target = ChestPlan.Target(plan, nil)
	check(target == row[7], `{rarity} : cote finale montrée = celle du plan du serveur ({target})`)
	local from, to, mins = ChestPlan.LuckRange(plan)
	check(near(from, 1) and near(to, 2.2) and mins and near(mins[1], 1.4) and near(mins[2], 1.8), `{rarity} : luck du plan ×1.00 → ×1.40 → ×1.80 → ×2.20`)
	local pool = ChestPlan.Catalogue(id, rarity, target, function(x)
		return ItemOdds.OneIn(x, nil)
	end, function(_, v)
		return v
	end)
	local p, why = ChestPlan.Build({ Rarity = rarity, Kg = kg, Side = 5, BoxHeight = 3, LuckFrom = from, LuckTo = to, LuckMins = mins, Target = target, Pool = pool, WinnerId = id, Word = kg >= 2500 })
	check(p ~= nil, `{rarity} : partition construite ({tostring(why)})`)
	if p == nil then
		continue
	end
	partitions[rarity] = p
	local baits = 0
	for _, s in p.shapes do
		if s.bait then
			baits += 1
		end
	end
	local cues = ChestPlan.Cues(p, nil)
	check(near(p.shapesAt, row[4], EPS), `{rarity} : silhouettes à {row[4]} s ({string.format("%.4f", p.shapesAt)})`)
	check(#p.shapes == row[5] and baits == row[6], `{rarity} : {row[5]} formes dont {row[6]} appât(s) ({#p.shapes}/{baits})`)
	check(p.shapes[#p.shapes].id == id and p.shapes[#p.shapes].value == row[7], `{rarity} : la dernière forme est l'objet du serveur, à sa cote`)
	check(near(p.burst, row[8], EPS) and near(p.white, row[9], EPS) and near(p.color, row[10], EPS), `{rarity} : fragments {row[8]}, blanc {row[9]}, couleur {row[10]}`)
	check(near(p.pose, row[11], EPS) and near(p.finish, row[12], EPS), `{rarity} : pose {row[11]}, fin {row[12]}`)
	check(#cues == row[13], `{rarity} : {row[13]} départs de son ({#cues})`)
	-- Rupture : 0,38 s avant la couleur ; caisse invisible à 0,24 s ; fragments et fumée éteints à 0,10 s.
	check(near(p.color - p.burst, 0.38) and near(p.color - p.white, 0.10), `{rarity} : rupture 0,38 s avant la couleur, tout éteint 0,10 s avant`)
	-- Un seul son à la fois : chacun fini avant le suivant, aucun après la fin.
	local alone = true
	for i, cue in cues do
		local nextCue = cues[i + 1]
		alone = alone and cue.length >= 0 and (nextCue == nil or cue.at + cue.length <= nextCue.at + 1e-9) and cue.at + cue.length <= p.finish + 1e-9
	end
	check(alone, `{rarity} : un seul son à la fois, coupé au départ du suivant`)
	-- La cote ne redescend jamais et finit sur celle du serveur au blanc ; une seule forme à la fois.
	local last, mono = 0, true
	for k = 0, 400 do
		local t = p.shapesAt + (p.white - p.shapesAt) * k / 400
		local _, v = ChestPlan.Shape(p, t)
		mono = mono and v >= last
		last = v
	end
	local _, atWhite = ChestPlan.Shape(p, p.white)
	check(mono and atWhite == row[7], `{rarity} : « 1 IN N » monte sans redescendre et finit sur {row[7]} ({atWhite})`)
end

------------------------------------------------------------------------------
-- 2. Capot, luck, paliers 99 / 999, poids (Mythique et Secret)
------------------------------------------------------------------------------
local M = partitions.Mythic
if M then
	check(#M.hits == 4, `Mythique : 4 coups (3 paliers de luck)`)
	local angles = {}
	for j = 1, 4 do
		local t = M.hits[j] + ChestPlan.Hop(M, j) * 0.43 -- sommet du saut
		angles[j] = ChestPlan.Lid(M, t)
	end
	check(near(angles[1], 5, 0.01) and near(angles[2], 8, 0.01) and near(angles[3], 11, 0.01) and near(angles[4], 14, 0.01),
		`capot qui saute à 5, 8, 11, 14° ({string.format("%.2f %.2f %.2f %.2f", angles[1], angles[2], angles[3], angles[4])})`)
	check(near(ChestPlan.Lid(M, M.hits[1] - 0.05), 0) and near(ChestPlan.Lid(M, M.hits[2] - 0.001), 0, 0.5), "capot retombé entre deux coups")
	local o = function(f)
		return ChestPlan.Lid(M, M.lift + M.course * f)
	end
	check(near(o(0.72), 108, 0.01) and near(o(0.88), 101, 0.01) and near(o(1), 104, 0.01), `capot entier ouvert : 108°, retour 101°, pose 104° ({o(0.72)}, {o(0.88)}, {o(1)})`)
	local v1 = ChestPlan.Luck(M, M.hits[1] - 0.01)
	local v2 = ChestPlan.Luck(M, M.hits[2] + 0.01)
	local v4 = ChestPlan.Luck(M, M.open)
	check(near(v1, 1) and near(v2, 1.4, 1e-6) and near(v4, 2.2), `luck ×1.00 avant le 1er coup, ×1.40 au 2e, ×2.20 à l'ouverture ({v1}, {v2}, {v4})`)
	-- Paliers de la cote : 99 tenu 0,25 s (cible 250 > 99).
	local held
	for _, s in M.shapes do
		if s.bait and s.value == 99 then
			held = s
		end
	end
	check(held ~= nil and near(held.hold, 0.25), "Mythique : un appât tient « 1 IN 99 » pendant 0,25 s")
	if held then
		local _, a = ChestPlan.Shape(M, held.top + 0.01)
		local _, b = ChestPlan.Shape(M, held.top + 0.24)
		check(a == 99 and b == 99, `Mythique : 99 affiché pendant le blocage ({a}, {b})`)
	end
end
local S = partitions.Secret
if S then
	local values = {}
	for _, s in S.shapes do
		if s.bait then
			table.insert(values, { s.value, s.hold })
		end
	end
	check(#values == 2 and values[1][1] == 99 and near(values[1][2], 0.25) and values[2][1] == 999 and near(values[2][2], 0.375),
		"Secret : appâts « 99 » 0,25 s puis « 999 » 0,375 s (cible 3 600)")
	-- Poids : 99 kg tenu 0,25 s, 999 kg tenu 0,375 s, puis 2 500 kg ; COLOSSAL! après.
	local kgHolds = {}
	for _, ph in S.kgPhases do
		if ph.milestone then
			table.insert(kgHolds, { ph.to, ph.resume - ph.reach })
		end
	end
	check(#kgHolds == 2 and kgHolds[1][1] == 99 and near(kgHolds[1][2], 0.25) and kgHolds[2][1] == 999 and near(kgHolds[2][2], 0.375),
		"Secret : poids bloqué à 99 kg (0,25 s) puis 999 kg (0,375 s)")
	check(ChestPlan.Kg(S, S.finish) == 2500 and S.word == true and S.wordAt >= S.kgPhases[#S.kgPhases].resume - 1e-9, "Secret : 2 500 kg du serveur, COLOSSAL! après le poids")
end
local C = partitions.Common
if C then
	check(C.strong == false and M and M.strong == true, "mise en scène forte (feinte) à partir de Mythique")
	local commonBaits = 0
	for _, s in C.shapes do
		commonBaits += if s.bait then 1 else 0
	end
	check(commonBaits == 0, "Commun : aucun appât")
end

------------------------------------------------------------------------------
-- 3. Candidats de l'index, cas limites
------------------------------------------------------------------------------
local pool = ChestPlan.Pool({
	{ Id = "a", Order = 1, Value = 5 },
	{ Id = "b", Order = 1, Value = 3 },
	{ Id = "c", Order = 2, Value = 4 },
	{ Id = "d", Order = 2, Value = 50 },
	{ Id = "e", Order = 3, Value = 400 },
}, 100)
check(#pool == 3 and pool[1].Id == "b" and pool[2].Id == "a" and pool[3].Id == "d", "Pool : sous la cible, trié, strictement croissant (b 3, a 5, d 50)")
local solo = ChestPlan.Build({ Rarity = "Divine", Kg = 10, Side = 5, BoxHeight = 3, LuckFrom = 1, LuckTo = 1, LuckMins = nil, Target = 100, Pool = {}, WinnerId = "Exclusive_GoldenPlanet", Word = false })
check(solo ~= nil and #solo.shapes == 1 and solo.shapes[1].id == "Exclusive_GoldenPlanet" and solo.shapes[1].value == 100, "objet sans zone ni candidats (caisse, Divin) : le gagnant seul, à sa cote")
local crate = UnboxPlan.parse("Hammer:Epic|17")
local cf, ct = ChestPlan.LuckRange(crate)
check(cf == 1 and ct == 1, "caisse à chances fixes (plan sans luck) : « ×1.00 », aucun boost montré")
-- Plafonds : la scène tient sous ceux du serveur et du client (aucune ouverture coupée par le serveur).
local fits = true
for _, row in TABLE do
	local p = partitions[row[1]]
	if p then
		fits = fits and UnboxPlan.serverMaxSeconds(row[1], "Small", 1) > p.finish + 1 and UnboxPlan.clientMaxSeconds(row[1], "Small", 1) > p.finish
	end
end
check(fits, "la partition tient sous les plafonds du serveur et du client (une action)")

------------------------------------------------------------------------------
-- 4. Interrupteur et branchement (coupé = l'ouverture d'aujourd'hui)
------------------------------------------------------------------------------
-- 23/12 : ouverture v5 en Réserve depuis le 17/12 (cae6bbca : remplacée par la v22b) ; CrateEachReveal rallumé partout le 18/12
-- (ded7b422, Cantin : achat réel de la caisse exclusive).
check(Features.UnboxChestV5 == false and Features.UnboxChestV5Dev == false, "UnboxChestV5 : en Réserve, coupé partout")
check(Features.CrateEachReveal == true and Features.CrateEachRevealDev == true, "CrateEachReveal : allumé en PROD et dans le jeu DEV")
local function chestEnabled(features, isDev)
	OVERRIDE["shared/Config/Features"] = features
	OVERRIDE["shared/Config/ProductIds"] = { IsDev = isDev }
	reset()
	local ok, Chest = pcall(load, "client/Controllers/Reveal/Chest")
	return ok and Chest.Enabled(), ok and Chest or tostring(Chest)
end
local on, chestOrWhy = chestEnabled({ UnboxChestV5 = false, UnboxChestV5Dev = true }, true)
check(on == true, `Chest.Enabled : jeu DEV, XDev allumé → oui ({tostring(chestOrWhy)})`)
check((chestEnabled({ UnboxChestV5 = false, UnboxChestV5Dev = true }, false)) == false, "Chest.Enabled : PROD (X éteint) → non")
check((chestEnabled({ UnboxChestV5 = false, UnboxChestV5Dev = false }, true)) == false, "Chest.Enabled : coupé dans le DEV → non")
check((chestEnabled({ UnboxChestV5 = true, UnboxChestV5Dev = false }, false)) == true, "Chest.Enabled : rallumé en PROD sans republier → oui")
OVERRIDE["shared/Config/Features"] = nil
OVERRIDE["shared/Config/ProductIds"] = { IsDev = true }
reset()

local beginChest = body(RC, "local function beginChest(")
check(string.find(beginChest, "local okOn, on = pcall(Chest.Enabled)\n\tif not okOn or on ~= true then\n\t\treturn\n\tend", 1, true) ~= nil,
	"beginChest : interrupteur lu à chaque ouverture ; coupé, rien (scene.chest reste nil)")
-- L-941 (lot T2) : ni pendant le tuto (scene.direct, banc t2tuto) ; copie d'avant : tests-plan.luau.avant-l941.
check(string.find(beginChest, "scene.pick or scene.handed ~= nil or scene.direct then", 1, true) ~= nil, "beginChest : jamais la scène de crochetage ni celle qui la suit (ni le tuto, L-941)")
check(string.find(beginChest, "Weight = payload.Weight,", 1, true) and string.find(beginChest, "ItemId = payload.ItemId,", 1, true)
	and string.find(beginChest, "Rarity = payload.Rarity,", 1, true) and string.find(beginChest, "Plan = plan,", 1, true)
	and string.find(beginChest, "IncomeText = incomeText(payload),", 1, true) ~= nil, "beginChest : objet, rareté, poids, plan et revenu du serveur (RevealStarted)")
local begin = body(RC, "local function begin(payload: Payload)")
check(string.find(begin, "if RevealGrow and not scene.pick and payload.Plan ~= nil and RevealGrow.Enabled() and scene.chest == nil then", 1, true) ~= nil
	and string.find(begin, "if UnboxCinema and isOpener and not scene.pick and payload.Plan ~= nil and UnboxCinema.Enabled() and scene.chest == nil then", 1, true) ~= nil
	and string.find(begin, "if scene.chest == nil then\n\t\tbeginUnbox(scene, slotFrame or CFrame.new(at), aisleDir)\n\tend", 1, true) ~= nil,
	"begin : sans scene.chest, RevealGrow, UnboxCinema et Reveal/Unbox comme avant ; avec, aucun des trois (jamais deux ouvertures)")
check(string.find(begin, "if scene.chest then\n\t\tscene.stage = \"Chest\"", 1, true) ~= nil, "begin : étape « Chest » menée par Reveal/Chest")
local stepStage = body(RC, "local function stepStage(")
check(string.find(stepStage, "if scene.chest and Chest then\n\t\tif scene.stage == \"Chest\" then\n\t\t\tlocal okStep, event = pcall(Chest.Step, scene.chest, dt)\n\t\t\tif not okStep or event == \"Done\" then\n\t\t\t\tchestLand(scene)", 1, true) ~= nil,
	"stepStage : la partition avance à chaque image ; « Done » (ou une erreur) → chestLand")
local land = body(RC, "local function chestLand(")
check(string.find(land, "net.Client.RevealDone:Fire(scene.id)", 1, true) ~= nil and string.find(land, "releaseOpener(scene, true)", 1, true) ~= nil,
	"chestLand : RevealDone une fois (commandes rendues par le serveur), retour au jeu en douceur")
check(has(RC, "\tif scene.chest and Chest then\n\t\tpcall(Chest.Destroy, scene.chest) -- L-894"), "finish : la scène v5 retirée quelle que soit la fin")
check(has(RC, "\t\t\tif scene.chest then\n\t\t\t\tchestLand(scene) -- L-894\n\t\t\telse\n\t\t\t\tfire(scene, \"Land\")"), "plafond du client : chestLand, jamais les marqueurs de l'ouverture d'avant")
check(has(CH, "gui.Name = GUI_NAME -- jamais « UI_* » : HudMask ne le cache pas") and has(CH, "local GUI_NAME = \"ChestOpenText\""), "textes : ScreenGui du code hors HudMask")
check(not has(CH, "Instance.new(\"Highlight\")") and not has(CH, "Enum.Material.Neon then\n\t\t\t\t\tx.Material = Enum.Material.Neon"), "aucun Highlight créé, aucun Neon")
check(has(CH, "if x:IsA(\"LuaSourceContainer\") or x:IsA(\"Highlight\")"), "copies vidées de leurs scripts et Highlight")
check(not has(CH, "_PROTO_VFX011_ASTRA") and not has("client/Controllers/Reveal/ChestPlan.luau", "_PROTO_VFX011_ASTRA"), "le dossier _PROTO_VFX011_ASTRA n'est jamais lu par le jeu")
check(has(CH, "current:Stop() -- un seul son à la fois"), "sons : le suivant coupe le précédent")

-- L-896 : l'ouverture d'aujourd'hui (Reveal/Unbox) n'impose plus OPEN_BOX_HEIGHT avec UnboxChestV5 (DEV) ; coupé : comme avant.
local UB = "client/Controllers/Reveal/Unbox.luau"
check(has(UB, "local function noFloor(): boolean\n\treturn OPEN_BOX_HEIGHT ~= nil and featureOn(\"UnboxChestV5\")\nend") and has(UB, "\t\tnoFloor = noFloor(), -- L-896"),
	"L-896 : plancher OPEN_BOX_HEIGHT retiré avec UnboxChestV5 (lu au début de chaque ouverture), gardé coupé")
check(has(UB, "\t\tlocal height = if state.noFloor then nil else OPEN_BOX_HEIGHT -- L-896\n\t\tadoptBox")
	and has(UB, "\tlocal height = if state.noFloor then nil else OPEN_BOX_HEIGHT -- L-896\n\t-- L-772")
	and has(UB, "elseif OPEN_BOX_HEIGHT ~= nil and shownBox ~= nil and not state.noFloor then"), "L-896 : buildBox, growTarget et la place du perso lisent state.noFloor")
check(not has(UB, "\t\tlocal height = OPEN_BOX_HEIGHT\n") and not has(UB, "\tlocal height = OPEN_BOX_HEIGHT\n"), "L-896 : OPEN_BOX_HEIGHT n'est plus lu sans state.noFloor")

summary("l894 partition")
