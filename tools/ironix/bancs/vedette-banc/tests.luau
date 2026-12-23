--!nocheck
-- Banc vedette : attentes en littéraux (raretés garanties, zones, textes), jamais recalculées par la règle du service.
-- on  : V1 serveur vide, V2 une aube (colis, annonce, rien d'autre), V3 jamais deux fois le même magasin, V4 zone du joueur le
--       moins avancé, V5 rareté garantie de chaque zone, V6 magasin en cours de braquage, V7 rayon presque rare, V8 rayon
--       d'événement et nuit suivante, V9 passages qui ne sont pas une aube, V10 joueurs très écartés (une aube sur deux).
-- off : les mêmes aubes ne changent ni un colis ni une annonce.

local ON = SCENARIO == "on"
do
	local key = "shared/Config/Features.luau"
	local source = SOURCES[key]
	assert(string.find(source, "\tFeaturedStore = false,", 1, true), "Features.FeaturedStore = false attendu dans le fichier")
	assert(string.find(source, "\tFeaturedStoreDev = true,", 1, true), "Features.FeaturedStoreDev = true attendu dans le fichier (DEV, Cantin 23/12)")
	source = string.gsub(source, "\tFeaturedStoreDev = true,", "\tFeaturedStoreDev = false,")
	SOURCES[key] = source -- off : la PROD, rien ne change
	if ON then
		SOURCES[key] = string.gsub(source, "\tFeaturedStore = false,", "\tFeaturedStore = true,")
	end
end
moduleScript(SERVICES, "FeaturedStoreService", "server/Services/FeaturedStoreService.luau")

-- Deux magasins par zone, noms de la place DEV (zone 1 : STORE_A Superette, STORE_B Kiosque, déjà posés).
local STORE_IDS = {
	{ "NavireNord", "NavireSud" },
	{ "MagasinNord", "MagasinSud" },
	{ "MammothMart", "RexCo" },
	{ "UfoMart", "Lab51" },
	{ "Olympus", "Sparte" },
}
for i, pair in STORE_IDS do
	buildStore(`STORE_Z{i + 1}_{pair[1]}`, i + 1, 65 + 100 * i, 1)
	buildStore(`STORE_Z{i + 1}_{pair[2]}`, i + 1, 65 + 100 * i, -1)
end
local SHOWN = {
	STORE_Z1_Superette = "Mini Mart", STORE_Z1_Kiosque = "Kiosk",
	STORE_Z2_NavireNord = "Pirate Ship", STORE_Z2_NavireSud = "Treasure Ship",
	STORE_Z3_MagasinNord = "Santa's Workshop", STORE_Z3_MagasinSud = "North Pole Post",
	STORE_Z4_MammothMart = "Mammoth Mart", STORE_Z4_RexCo = "Rex & Co.",
	STORE_Z5_UfoMart = "UFO Mart", STORE_Z5_Lab51 = "Lab 51",
	STORE_Z6_Olympus = "Olympus", STORE_Z6_Sparte = "Sparta",
}
local ORDER = { Common = 1, Uncommon = 2, Rare = 3, Epic = 4, Legendary = 5, Mythic = 6, Secret = 7 }
-- Rareté garantie par zone (chances des colis du 26/11 : Commun ou Peu commun, puis Rare, Rare, Épique, Légendaire).
local GUARANTEED = { "Uncommon", "Uncommon", "Rare", "Rare", "Epic", "Legendary" }
local COUNT = { 2, 2, 1, 2, 2, 2 } -- colis garantis par zone

startServer()
setStrict(true)
local Zones = sharedModule("Config/Zones")
local shelves = Heist._Shelves

local function rarityAt(store)
	local out = {}
	for _, box in shelfBoxes(store) do
		out[box:GetAttribute("Slot")] = { Rarity = box:GetAttribute("BoxRarity"), Model = box }
	end
	return out
end
local function snapshot()
	local out = {}
	for _, store in STORES do
		out[store] = rarityAt(store)
	end
	return out
end
local function luckState()
	local out = {}
	for name, value in Workspace:GetAttributes() do
		if string.find(name, "Luck") then
			table.insert(out, `{name}={tostring(value)}`)
		end
	end
	for _, player in Players:GetPlayers() do
		for name, value in player:GetAttributes() do
			if string.find(name, "Luck") then
				table.insert(out, `{player.Name}.{name}={tostring(value)}`)
			end
		end
	end
	table.sort(out)
	return table.concat(out, ";")
end
local function guaranteedAnnounces()
	return remotes("Announce", function(e)
		return string.find(e.args[1], "guaranteed", 1, true) ~= nil
	end)
end

-- Zone atteinte (panneaux) de chaque joueur, posée juste avant l'aube : { Damage, ShownSpeed }.
local levels = {}
local function setLevels()
	for player, level in levels do
		player:SetAttribute("Damage", level[1])
		player:SetAttribute("ShownSpeed", level[2])
	end
end
local function panel(zone)
	-- La vitrine de la zone 6 se casse à deux : seul, il faut deux fois la force du kit (couleur du panneau).
	return { Zones[zone].AdvisedDamage * (if zone == 6 then 2 else 1), Zones[zone].SpeedRequired }
end

-- Une nuit complète puis l'aube. `before` joue juste avant l'aube, `after` juste après. Rend ce qui a changé.
local function dawn(before, after)
	if Night.GetPhase() ~= "Night" then
		Night.SkipTo("Night", 60)
		advance(2.6) -- rayons remplis (2,4 s)
	end
	if before then
		before()
	end
	setLevels()
	local boxes, luck, sent = snapshot(), luckState(), #guaranteedAnnounces()
	Night.SkipTo("Day", 400)
	if after then
		after()
	end
	local result = { Stores = {}, Changes = {}, Lost = 0, SameLuck = luck == luckState() }
	local now = snapshot()
	for store, slots in boxes do
		for slot, was in slots do
			local is = now[store][slot]
			if is == nil then
				result.Lost += 1
			elseif is.Model ~= was.Model then
				if not table.find(result.Stores, store) then
					table.insert(result.Stores, store)
				end
				table.insert(result.Changes, { Slot = slot, From = was.Rarity, To = is.Rarity, Box = is.Model, Old = was.Model })
			end
		end
	end
	result.Store = result.Stores[1]
	result.Zone = if result.Store then result.Store:GetAttribute("Zone") else nil
	result.Before = boxes
	result.Announces = {}
	for index, e in guaranteedAnnounces() do
		if index > sent then
			table.insert(result.Announces, e)
		end
	end
	return result
end
local function nothing(r)
	return #r.Changes == 0 and #r.Announces == 0 and r.Lost == 0
end

section("V1 Serveur vide")
check(#Players:GetPlayers() == 0, "V1a aucun joueur")
for i = 1, 3 do
	local r = dawn()
	check(nothing(r), `V1b aube {i} : aucun colis changé, aucune annonce`)
end

local ada = join("Ada", newProfile())
local bob = join("Bob", newProfile())
advance(1)

if not ON then
	section("Coupé : rien")
	levels[ada], levels[bob] = panel(6), panel(6)
	for i = 1, 8 do
		local r = dawn()
		check(nothing(r), `O1 aube {i} : aucun colis changé, aucune annonce`)
	end
	check(logCount("[FeaturedStoreService]") == 0, "O2 aucune ligne au journal")
	summary("scénario vedette off")
	return
end

section("V2 Une aube, deux joueurs débutants")
levels[ada], levels[bob] = { 0, 0 }, { 0, 0 }
local last = nil
local seen1 = {}
for i = 1, 12 do
	local r = dawn()
	check(#r.Stores == 1 and r.Zone == 1, `V2a aube {i} : un seul magasin changé, en zone 1 (lu {#r.Stores}, zone {tostring(r.Zone)})`)
	check(r.Lost == 0, `V2b aube {i} : aucun colis perdu`)
	local lower = 0
	for _, was in r.Before[r.Store] do
		if was.Rarity == "Common" then
			lower += 1
		end
	end
	check(#r.Changes == math.min(2, lower), `V2c aube {i} : deux colis changés (lu {#r.Changes})`)
	for _, change in r.Changes do
		check(change.From == "Common" and change.To == "Uncommon", `V2d aube {i} : {change.From} devient {change.To}`)
		check(change.Old.Parent == nil, "V2e l'ancien colis est retiré")
		check(change.Box:GetAttribute("Landed") == true and hasTag(change.Box, "ShelfBox"), "V2f colis neuf posé, tagué comme tout colis")
		check(change.Box:GetAttribute("SlotId") == change.Old:GetAttribute("SlotId"), "V2g même SlotId")
	end
	check(r.SameLuck, "V2h aucun attribut de Luck changé")
	check(#r.Announces == 2, `V2i une annonce par joueur (lu {#r.Announces})`)
	local args = r.Announces[1].args
	local name = SHOWN[r.Store.Name]
	check(args[1] == `{name} has 2 guaranteed <font color="#2FE08F">UNCOMMON</font> boxes!`, `V2j texte : {args[1]}`)
	check(args[2] == "Featured store · Zone 1 · until nightfall", `V2k détail : {args[2]}`)
	check(args[3] == "ICON_BOX_Uncommon" and args[4] == `{name} has 2 guaranteed UNCOMMON boxes!`, "V2l icône et texte simple")
	check(args[5] == 5, "V2m cinq secondes à l'écran")
	section("V3 Jamais deux fois de suite")
	check(r.Store ~= last, `V3a aube {i} : pas le magasin d'avant`)
	last = r.Store
	seen1[r.Store] = true
end
check(seen1[STORE_A] and seen1[STORE_B], "V3b les deux magasins de la zone 1 sont sortis")

section("V4 Zone du joueur le moins avancé")
local function zonesOver(count)
	local seen, bad = {}, 0
	for _ = 1, count do
		local r = dawn()
		if #r.Stores ~= 1 then
			bad += 1
		else
			seen[r.Zone] = (seen[r.Zone] or 0) + 1
			local lower = 0
			for _, was in r.Before[r.Store] do
				if ORDER[was.Rarity] < ORDER[GUARANTEED[r.Zone]] then
					lower += 1
				end
			end
			if #r.Changes ~= math.min(COUNT[r.Zone], lower) then
				bad += 1
			end
			for _, change in r.Changes do
				if change.To ~= GUARANTEED[r.Zone] or ORDER[change.From] >= ORDER[change.To] then
					bad += 1
				end
			end
		end
	end
	local list = {}
	for zone = 1, 7 do
		if seen[zone] then
			table.insert(list, zone)
		end
	end
	return table.concat(list, ","), bad
end
levels[ada], levels[bob] = panel(3), panel(4)
local list, bad = zonesOver(24)
check(list == "1,2,3" and bad == 0, `V4a Ada au panneau 3, Bob au 4 : zones {list}, {bad} écart(s)`)
levels[bob] = panel(3)
levels[ada] = { Zones[3].AdvisedDamage, Zones[3].SpeedRequired - 1 }
list, bad = zonesOver(16)
check(list == "1,2" and bad == 0, `V4b une vitesse sous le panneau 3 : zones {list}`)
levels[ada] = { Zones[3].AdvisedDamage * 0.9, Zones[6].SpeedRequired }
list, bad = zonesOver(16)
check(list == "1,2" and bad == 0, `V4c force sous le panneau 3 : zones {list}`)
levels[ada], levels[bob] = panel(2), { 0, 0 }
list = zonesOver(10)
check(list == "1", `V4d l'autre joueur débutant : zones {list}`)

section("V5 Rareté garantie de chaque zone")
levels[ada], levels[bob] = panel(6), panel(6)
list, bad = zonesOver(48)
check(list == "1,2,3,4,5,6" and bad == 0, `V5a tous au panneau 6 : zones {list}, {bad} écart(s) de rareté ou de nombre`)
local single = remotes("Announce", function(e)
	return e.args[2] == "Featured store · Zone 3 · until nightfall"
end)
check(#single > 0, "V5b zone 3 annoncée")
for _, e in single do
	check(e.args[4] == "Santa's Workshop has a guaranteed RARE box!" or e.args[4] == "North Pole Post has a guaranteed RARE box!", `V5c zone 3, un seul colis : {e.args[4]}`)
end

section("V6 Magasin en cours de braquage")
levels[ada], levels[bob] = { 0, 0 }, { 0, 0 }
local innerA, innerB = shelves.Stores[STORE_A], shelves.Stores[STORE_B]
local function lastIsA()
	for _ = 1, 3 do
		if dawn().Store == STORE_A then
			return true
		end
	end
	return false
end
local slotB = innerB.Slots[1]
for _, case in
	{
		{ "ouvert", function() innerB.Open = true end, function() innerB.Open = false end },
		{ "rideau en attente", function() innerB.ShutterPending = true end, function() innerB.ShutterPending = false end },
		{ "remplissage reporté", function() innerB.RefillPending = true end, function() innerB.RefillPending = false end },
		{
			"ouverture en cours",
			function() slotB.Box.Opening = { ByUserId = bob.UserId, Luck = 1, OpenAt = 0 } end,
			function() slotB.Box.Opening = nil end,
		},
	}
do
	check(lastIsA(), "V6a la Superette vient de sortir")
	local r = dawn(case[2], case[3])
	check(nothing(r), `V6b Kiosque {case[1]} : pas choisi, et la Superette non plus (rien)`)
	r = dawn()
	check(r.Store == STORE_B, `V6c Kiosque libre à l'aube suivante : choisi`)
end

section("V7 Rayon presque rare")
local function fill(inner, rarities)
	for index, slot in inner.Slots do
		shelves.Remove(slot)
		shelves.Place(slot, rarities[index] or "Rare")
	end
end
check(lastIsA(), "V7a la Superette vient de sortir")
local r = dawn(function() fill(innerB, { "Uncommon", "Uncommon" }) end)
check(nothing(r), "V7b Kiosque sans colis en dessous de Peu commun : pas choisi, aucun colis baissé")
r = dawn(function() fill(innerB, { "Uncommon", "Common" }) end)
check(#r.Changes == 1 and r.Store == STORE_B and r.Changes[1].Slot == "ShelfSlot_02", "V7c un seul colis en dessous : lui seul est relevé")
check(#r.Announces == 2 and r.Announces[1].args[4] == "Kiosk has a guaranteed UNCOMMON box!", `V7d texte au singulier : {r.Announces[1] and r.Announces[1].args[4]}`)

section("V8 Rayon d'événement, puis la nuit")
local truck
r = dawn(function()
	truck = Heist.AddEventShelf({
		Id = "Truck_BancVedette",
		Zone = 1,
		Spots = { { CFrame = CFrame.new(170, 0, -15), Rarity = "Common" } },
		Lifetime = 600,
	})
end)
local truckBoxes = truck:FindFirstChild("ShelfBoxes"):GetChildren()
check(#r.Stores == 1 and #truckBoxes == 1 and truckBoxes[1]:GetAttribute("BoxRarity") == "Common", "V8a le colis du camion reste Commun")
local raised = r.Changes
Night.SkipTo("Night", 60)
advance(3.5)
for _, change in raised do
	check(change.Box.Parent == nil, "V8b colis garanti remplacé par le tirage de la nuit")
end
for _, store in STORES do
	check(landedCount(store) == 10, `V8c {store.Name} : dix colis après la nuit`)
end

section("V9 Pas une aube")
dawn()
local before, sent = snapshot(), #guaranteedAnnounces()
Night.SkipTo("Warning", 60)
Night.SkipTo("Day", 60)
local same = true
for store, slots in snapshot() do
	for slot, is in slots do
		same = same and before[store][slot].Model == is.Model
	end
end
check(same and #guaranteedAnnounces() == sent, "V9a alerte puis jour, sans nuit : rien")
Night.SkipTo("Night", 60)
Night.SkipTo("Night", 60)
advance(3.5)
check(#guaranteedAnnounces() == sent, "V9b nuit sur nuit : aucune annonce")

section("V10 Joueurs très écartés : une aube sur deux")
local function alternates(low, high, label)
	local previous, previousStore, good = nil, nil, true
	for _ = 1, 10 do
		local r = dawn()
		good = good and #r.Stores == 1 and (r.Zone == low or r.Zone == high) and r.Zone ~= previous and r.Store ~= previousStore
		previous, previousStore = r.Zone, r.Store
	end
	check(good, label)
end
levels[ada], levels[bob] = { 0, 0 }, panel(6)
alternates(1, 6, "V10a débutant et joueur au panneau 6 : zones 1 et 6 tour à tour")
local cleo = join("Cleo", newProfile())
advance(1)
levels[cleo] = panel(3)
alternates(1, 3, "V10b un débutant, un au 3, un au 6 : zones 1 et 3 (médiane) tour à tour")
levels[cleo] = { 0, 0 }
list = zonesOver(10)
check(list == "1", `V10c deux débutants sur trois : zones {list}`)
levels[cleo] = panel(2)
list = zonesOver(10)
check(list == "1", `V10d médiane une zone au-dessus : pas d'alternance, zones {list}`)
check(logCount("FeaturedStoreService", "WARN") == 0, "V9c aucun avertissement")

summary("scénario vedette on")
