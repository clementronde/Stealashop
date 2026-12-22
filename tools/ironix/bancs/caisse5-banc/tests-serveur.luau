--!nocheck
-- Banc caisse5, partie serveur (L-985, Cantin 22/12 ; Features.ExclusiveCrateFive). Vrais MonetizationService, DataService,
-- InventoryService, ChanceDetails, Config sur le harnais de robuxcrate-banc. C5_PASS :
--   cinq      interrupteur allumé : 5 objets ; coupee : la caisse d'avant ; devseul : …Dev seul, jeu vu comme la PROD = coupée ;
--   devjeu    …Dev seul dans le vrai jeu DEV (GameId et Ids de produits du DEV) : 5 objets.
-- Attentes écrites à la main d'après la décision de Cantin et l'étude 2026-12-22_reponses-clement-985-992, jamais relues de Config.
local DEV_GAME = C5_PASS == "devjeu"
local FIVE = C5_PASS == "cinq" or DEV_GAME
local CRATE1, CRATE3, CRATE10 = 8301, 8302, 8303
if DEV_GAME then
	CRATE1, CRATE3, CRATE10 = 3744400457, 3744400478, 3744400495 -- Config/ProductIds.Dev, produits créés le 13/12
end
moduleScript(SERVICES, "PawnShopService", "server/Services/PawnShopService.luau")
do -- Prize/Weigh branché avant le premier don, comme en jeu (repris de l894)
	local prize = SERVICES:FindFirstChild("Prize") or folder(SERVICES, "Prize")
	if prize:FindFirstChild("Weigh") == nil then
		moduleScript(prize, "Weigh", "server/Services/Prize/Weigh.luau")
	end
end
advance(1000)

local ROCKET, GRAMO = "Exclusive_GoldenRocket", "Exclusive_GoldenGramophone"
-- Id, rareté, chance (%), « 1 IN N » montré et gardé (100 / chance, arrondi)
local WANT = if FIVE
	then {
		{ "Exclusive_DiscoBall", "Epic", 60, 2 },
		{ GRAMO, "Legendary", 25, 4 },
		{ "Exclusive_CrystalSkull", "Mythic", 10, 10 },
		{ "Exclusive_NeonJukebox", "Secret", 4, 25 },
		{ "Exclusive_GoldenPlanet", "Divine", 1, 100 },
	}
	else {
		{ "Exclusive_DiscoBall", "Epic", 30, 3 },
		{ GRAMO, "Epic", 30, 3 },
		{ ROCKET, "Legendary", 25, 4 },
		{ "Exclusive_CrystalSkull", "Mythic", 10, 10 },
		{ "Exclusive_NeonJukebox", "Secret", 4, 25 },
		{ "Exclusive_GoldenPlanet", "Divine", 1, 100 },
	}
local ONE_IN = {}
for _, want in WANT do
	ONE_IN[want[1]] = want[4]
end
-- Chance du joueur → chances de chaque case (à la main : totaux par rareté 60 / 25 / 10 / 4 / 1, règle additive P3).
local LUCKS = if FIVE
	then {
		{ 1, { 60, 25, 10, 4, 1 }, "60% 25% 10% 4% 1%" },
		{ 2, { 20, 50, 20, 8, 2 }, "20% 50% 20% 8% 2%" },
		{ 2.5, { 0, 62.5, 25, 10, 2.5 }, "0% 62.5% 25% 10% 2.5%" },
		{ 3, { 0, 55, 30, 12, 3 }, "0% 55% 30% 12% 3%" },
		{ 5, { 0, 25, 50, 20, 5 }, "0% 25% 50% 20% 5%" },
	}
	else {
		{ 1, { 30, 30, 25, 10, 4, 1 }, "30% 30% 25% 10% 4% 1%" },
		{ 2, { 10, 10, 50, 20, 8, 2 }, "10% 10% 50% 20% 8% 2%" },
		{ 2.5, { 0, 0, 62.5, 25, 10, 2.5 }, "0% 0% 62.5% 25% 10% 2.5%" },
		{ 3, { 0, 0, 55, 30, 12, 3 }, "0% 0% 55% 30% 12% 3%" },
		{ 5, { 0, 0, 25, 50, 20, 5 }, "0% 0% 25% 50% 20% 5%" },
	}

startServer()
local Mon = sharedModule("Config/Monetization")
local Formulas = sharedModule("Config/Formulas")
local ChanceDetails = sharedModule("ChanceDetails")
local Crate = Mon.Crate

local function decision(entry)
	settle(entry, 10)
	local d = entry.decision
	return if type(d) == "table" or type(d) == "userdata" then d.Name else tostring(d)
end
local function exclusives(items)
	local list, n = {}, 0
	for uid, entry in items or {} do
		if type(entry) == "table" and type(entry.Id) == "string" and string.find(entry.Id, "^Exclusive_") then
			list[uid] = entry
			n += 1
		end
	end
	return list, n
end
local function owned(player)
	local _, n = exclusives(dataOf(player).Items)
	return n
end
local function near(value, want, part)
	return type(value) == "number" and math.abs(value / want - 1) < part
end

section(`A contenu ({C5_PASS})`)
check(sharedModule("Config/ProductIds", "server").IsDev == DEV_GAME, `IsDev = {tostring(DEV_GAME)}`)
check(#Crate.Items == #WANT and #Crate.Odds == #WANT, `{#WANT} objets et {#WANT} chances, même longueur (lu : {#Crate.Items}, {#Crate.Odds})`)
local total = 0
for index, want in WANT do
	local def = Items.ById[want[1]]
	check(Crate.Items[index] == want[1] and Crate.Odds[index] == want[3], `case {index} : {want[1]} à {want[3]} % (lu : {tostring(Crate.Items[index])}, {tostring(Crate.Odds[index])})`)
	check(def ~= nil and def.Rarity == want[2] and def.Exclusive == true, `{want[1]} : {want[2]} (lu : {def and def.Rarity})`)
end
for _, odds in Crate.Odds do
	total += odds
end
check(total == 100, `total 100 % ({total})`)
check((table.find(Crate.Items, ROCKET) ~= nil) == not FIVE, `Golden Rocket {if FIVE then "hors de" else "dans"} la caisse`)

section(`B la fusée et le gramophone des possesseurs ({C5_PASS})`)
local rocket = Items.ById[ROCKET]
check(rocket ~= nil and rocket.DisplayName == "Golden Rocket" and rocket.Rarity == "Legendary" and rocket.Asset == "ITM_Exclusive_GoldenRocket" and rocket.Exclusive == true,
	"Golden Rocket : sa ligne reste, Légendaire, même modèle")
check(#Items.Exclusives == 6, `6 objets exclusifs connus du jeu, fusée comprise ({#Items.Exclusives})`)
local rocketIncome, gramoIncome = Formulas.ItemIncome(ROCKET, nil), Formulas.ItemIncome(GRAMO, nil)
check(near(rocketIncome, 12.35e9, 0.01), `fusée : environ 12,35 Md $/s, inchangé ({rocketIncome})`)
check(near(gramoIncome, if FIVE then 12.35e9 else 494e6, 0.01), `gramophone : environ {if FIVE then "12,35 Md" else "494 M"} $/s ({gramoIncome})`)

section(`C jamais tirés ailleurs ({C5_PASS})`)
local leaks = 0
for _, item in Items.List do
	leaks += if item.Exclusive then 1 else 0
end
for _, list in Items.AllZones do
	for _, item in list do
		leaks += if item.Exclusive then 1 else 0
	end
end
for zone = 1, 6 do
	for _, rarity in Rarities.List do
		for _ = 1, 100 do
			local item = Items.Pick(zone, rarity.Id)
			leaks += if item ~= nil and item.Exclusive then 1 else 0
		end
	end
end
check(leaks == 0, `aucun objet exclusif dans les listes ni dans 4 800 tirages de colis ({leaks})`)

section(`D chances montrées à toute chance ({C5_PASS})`)
for _, case in LUCKS do
	local parts = if case[1] == 1 then {} else { Dose = case[1] }
	check(ChanceDetails.CrateLuck(parts) == case[1], `chance ×{case[1]}`)
	local percents, ok = ChanceDetails.CratePercents(parts), true
	for index, want in case[2] do
		ok = ok and percents[index] ~= nil and math.abs(percents[index] - want) < 1e-6
	end
	check(ok and #percents == #WANT, `×{case[1]} : poids du tirage {table.concat(case[2], " / ")} (lu {table.concat(percents, " / ")})`)
	local texts = ChanceDetails.CrateTexts(parts)
	check(texts ~= nil and table.concat(texts, " ") == case[3], `×{case[1]} : cases écrites « {case[3]} » (lu « {texts and table.concat(texts, " ")} »)`)
	local view = ChanceDetails.ForOffer("Crate3", parts, 1)
	local rows, okRows = view.Boxes[1].Items, true
	for index, want in WANT do
		local found = nil
		for _, row in rows do
			if row.Id == want[1] then
				found = row
			end
		end
		okRows = okRows and found ~= nil and math.abs(found.Now - case[2][index]) < 1e-6
	end
	check(okRows and #rows == #WANT, `×{case[1]} : vue des chances = les mêmes {#WANT} lignes ({#rows})`)
end

section(`E vrais achats : tirage = chances montrées, cote gardée, aucune fusée à 5 objets ({C5_PASS})`)
local function buy(player, tag, packs, want)
	for index = 1, packs do
		if decision(receipt(player, CRATE10, `{tag}-{index}`)) ~= "PurchaseGranted" then
			check(false, `reçu {tag}-{index} accordé`)
		end
	end
	local seen, n, oddsOk, stranger = {}, 0, true, 0
	for _, entry in (exclusives(dataOf(player).Items)) do
		seen[entry.Id] = (seen[entry.Id] or 0) + 1
		n += 1
		oddsOk = oddsOk and entry.Odds == ONE_IN[entry.Id]
		stranger += if ONE_IN[entry.Id] == nil then 1 else 0
	end
	check(n == packs * 10, `{tag} : {packs * 10} objets payés, {n} reçus`)
	check(stranger == 0 and (not FIVE or seen[ROCKET] == nil), `{tag} : aucun objet hors de la caisse, fusée {seen[ROCKET] or 0}`)
	check(oddsOk, `{tag} : chaque objet garde le « 1 IN N » de sa case`)
	local ok, text = true, {}
	for index, chance in want do
		local got = 100 * (seen[WANT[index][1]] or 0) / n
		local p = chance / 100
		ok = ok and (if chance == 0 then got == 0 else math.abs(got - chance) <= 100 * 4 * math.sqrt(p * (1 - p) / n))
		table.insert(text, string.format("%.1f", got))
	end
	check(ok, `{tag} : tirés {table.concat(text, " / ")} pour {table.concat(want, " / ")}`)
end
local ada = join("Ada", newProfile8(), 81)
advance(2)
buy(ada, "x1", 100, LUCKS[1][2])
local fay = join("Fay", newProfile8(), 86)
advance(2)
fay:SetAttribute("PersonalLuck", 3)
fay:SetAttribute("PersonalLuckEndsAt", math.huge)
buy(fay, "x3", 100, LUCKS[4][2])

section(`F ouverture : l'objet, sa cote « 1 IN N » ({C5_PASS})`)
local gus = join("Gus", newProfile8(), 87)
advance(2)
local plans, wrong = 0, 0
for index = 1, 12 do
	local mark = #REMOTE_LOG
	decision(receipt(gus, CRATE1, `G-{index}`))
	advance(0.5)
	for i = mark + 1, #REMOTE_LOG do
		local e = REMOTE_LOG[i]
		if e.name == "RevealStarted" and e.args[1] == gus then
			plans += 1
			local shown = tonumber(string.match(tostring(e.args[11]), "|([%d%.]+)")) -- plan envoyé : « coups|N »
			wrong += if shown ~= ONE_IN[e.args[4]] then 1 else 0
			fireAs(gus, "RevealDone", e.args[10])
			advance(0.5)
		end
	end
end
check(plans == 12 and wrong == 0, `12 ouvertures à la cote de leur case ({plans} jouées, {wrong} fausses)`)

section(`G payé avant la bascule, traité après ({C5_PASS})`)
-- Profil laissé par un serveur d'avant : une fusée et un gramophone gardés (cotes 4 et 3 d'alors), un reçu déjà livré, une
-- dette (×3 payé, don en erreur). Un reçu ×10 payé juste avant arrive ensuite pour la première fois.
local old = newProfile8()
old.Items = old.Items or {}
old.Items["uid-fusee"] = { Id = ROCKET, Source = "NPC", At = 900, Weight = 52, Odds = 4 }
old.Items["uid-gramo"] = { Id = GRAMO, Source = "NPC", At = 901, Weight = 31, Odds = 3 }
old.Purchases = old.Purchases or {}
old.Purchases["OLD-1"] = 902
old.Purchases["OLD-3"] = 903
old.PendingGrants = { ["OLD-3"] = { ProductId = CRATE3, Key = "Crate", At = 903, Tries = 1 } }
local bea = join("Bea", old, 88)
local before = exclusives(dataOf(bea).Items)
check(before["uid-fusee"] ~= nil and before["uid-gramo"] ~= nil, "au chargement : fusée et gramophone gardés")
advance(Mon.Receipts.PendingFirstDelay + 3)
check(owned(bea) == 5, `dette ×3 : 3 objets donnés en plus des 2 gardés ({owned(bea)})`)
check(dataOf(bea).PendingGrants == nil or dataOf(bea).PendingGrants["OLD-3"] == nil, "dette retirée")
check(decision(receipt(bea, CRATE10, "OLD-10")) == "PurchaseGranted" and owned(bea) == 15, `reçu ×10 arrivé après la bascule : 10 objets ({owned(bea)})`)
for _, id in { "OLD-1", "OLD-3", "OLD-10" } do
	check(decision(receipt(bea, if id == "OLD-1" then CRATE1 elseif id == "OLD-3" then CRATE3 else CRATE10, id)) == "PurchaseGranted" and owned(bea) == 15, `reçu {id} rappelé : rien de plus ({owned(bea)})`)
end
local newRockets, outside = 0, 0
for uid, entry in (exclusives(dataOf(bea).Items)) do
	if uid ~= "uid-fusee" and uid ~= "uid-gramo" then
		newRockets += if entry.Id == ROCKET then 1 else 0
		outside += if table.find(Crate.Items, entry.Id) then 0 else 1
	end
end
check(outside == 0 and (not FIVE or newRockets == 0), `les 13 objets livrés viennent de la caisse du serveur qui livre (fusées neuves : {newRockets})`)
advance(3)
leave(bea)
local bea2 = join("Bea", nil, 88)
advance(2)
local kept = exclusives(dataOf(bea2).Items)
local r, g = kept["uid-fusee"], kept["uid-gramo"]
check(owned(bea2) == 15, `retour : les 15 objets relus du profil ({owned(bea2)})`)
check(r ~= nil and r.Id == ROCKET and r.Weight == 52 and r.Odds == 4, "fusée possédée : même objet, même poids, même cote 1 IN 4")
check(g ~= nil and g.Id == GRAMO and g.Weight == 31 and g.Odds == 3, "gramophone possédé : même objet, même poids, même cote 1 IN 3")

section(`H fusée possédée : posée, encaissée, vendue ({C5_PASS})`)
-- 10 kg, sans mutation ni bonus : 12,35 Md $/s ; le receleur donne 120 × ce revenu, soit 1 482 Md $.
local RATE, SALE = 12.35e9, 1.482e12
local PawnShop = serverModule("PawnShopService")
local owner = newProfile8()
owner.Items["fusee-1"] = { Id = ROCKET, Source = "NPC", At = 900, Weight = 10, Odds = 4 }
owner.Items["fusee-2"] = { Id = ROCKET, Source = "NPC", At = 901, Weight = 10, Odds = 4 }
local hal = join("Hal", owner, 89)
advance(2)
fireAs(hal, "PlaceItemAuto", "fusee-1")
advance(1)
local posed = nil
for slot, uid in dataOf(hal).Display do
	posed = if uid == "fusee-1" then slot else posed
end
check(posed ~= nil, `fusée posée sur un présentoir ({tostring(posed)})`)
local seenOnStand = false
for _, item in DisplayService.GetExposed(hal) do
	seenOnStand = seenOnStand or item.Uid == "fusee-1"
end
check(seenOnStand and near(DisplayService.GetIncome(hal), RATE, 0.01), `exposée : la boutique gagne environ 12,35 Md $/s ({DisplayService.GetIncome(hal)})`)
DisplayService.CashOut(hal)
advance(10)
local cash = dataOf(hal).Cash
local paid = DisplayService.CashOut(hal)
check(near(paid, 10 * RATE, 0.03) and dataOf(hal).Cash - cash == paid, `encaissement après 10 s : environ 123,5 Md $ versés ({paid})`)
cash = dataOf(hal).Cash
local sold = PawnShop.SellOne(hal, "fusee-1")
check(near(sold, SALE, 0.01) and dataOf(hal).Cash - cash == sold, `fusée exposée vendue environ 1 482 Md $ ({tostring(sold)})`)
check(dataOf(hal).Items["fusee-1"] == nil and DisplayService.GetIncome(hal) == 0, "vendue : hors du profil et du présentoir, plus de revenu")
cash = dataOf(hal).Cash
check(PawnShop.SellOne(hal, "fusee-1") == nil and dataOf(hal).Cash == cash, "seconde vente refusée, rien versé")
check(near(PawnShop.SellOne(hal, "fusee-2"), SALE, 0.01) and owned(hal) == 0, "fusée de l'inventaire vendue au même prix")

section(`I réglé par le fichier seulement : clé Configs refusée ({C5_PASS})`)
do
	local warns, prints = {}, {}
	local keys = { Feature_ExclusiveCrateFive = true, Feature_ExclusiveCrateFiveDev = true, Feature_RobuxCrate = false }
	local live = sharedModule("LiveFeatures").new({ ExclusiveCrateFive = false, ExclusiveCrateFiveDev = false, RobuxCrate = true }, {
		side = "server",
		settings = sharedModule("Config/LiveFeatures"),
		module = nil,
		configService = { GetConfigAsync = function()
			return { GetValue = function(_, key) return keys[key] end, UpdateAvailable = { Connect = function() end } }
		end },
		isDev = function() return true end,
		clock = function() return 0 end,
		wait = function() end,
		spawn = function(fn) fn() end,
		delay = function() end,
		print = function(text) table.insert(prints, text) end,
		warn = function(text) table.insert(warns, text) end,
	})
	check(live.Get("ExclusiveCrateFive") == false and live.Get("ExclusiveCrateFiveDev") == false and live.On("ExclusiveCrateFive") == false, "Feature_ExclusiveCrateFive et …Dev : sans effet, le fichier vaut")
	check(#warns == 2 and string.find(table.concat(warns, " "), "Feature_ExclusiveCrateFive ignorée", 1, true) ~= nil, `une ligne par clé refusée ({#warns})`)
	check(live.Get("RobuxCrate") == false and live.Source("RobuxCrate") == "Config", "retour arrière : Feature_RobuxCrate = false reste prise")
end

summary(`caisse5 serveur {C5_PASS}`)
