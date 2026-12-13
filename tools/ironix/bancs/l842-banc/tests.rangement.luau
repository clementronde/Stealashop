--!nocheck
-- Banc l842, partie « rangement » (L-842, Features.InventoryFullAlert) : vrais UnboxService, InventoryService, DataService,
-- DisplayService… sur le faux Roblox d'a53 (comme carrynotlost rangement ; faux CarryService d'a53 : CarryService.Give,
-- CARRY_ENDS). CarryNeverLost coupé dans les deux passes (le rangement refusé d'avant existe). Sources de refus :
--   1. objet porté qui arrive en zone safe, inventaire rempli en route (UnboxService.stowItem) ;
--   2. objet repris d'un présentoir, inventaire plein (InventoryService, UnplaceItem).
-- Attendu : un seul Notify par tentative, genre « InventoryFull » allumé, « Warning » coupé, message et règles inchangés
-- (objet pas rangé, objet resté sur son présentoir) ; aucun Notify de ce genre sur une réussite. Attentes en littéraux.
local ON = L842_PASS == "on"
local KIND = if ON then "InventoryFull" else "Warning"
local MSG = "Your inventory is full: display or sell an item first."
advance(1000)
startServer()
local Features = sharedModule("Config/Features")
local DisplayService = serverModule("DisplayService")
local ITEM = "Z1_ChocolatDeDubai"

local function kinds(list)
	local out = {}
	for _, e in list do
		table.insert(out, tostring(e.args[2]))
	end
	return table.concat(out, ",")
end
local function alerts(p)
	return #remotes("Notify", function(e)
		return e.to == p and e.args[2] == "InventoryFull"
	end)
end

section(`0 réglages (passe {L842_PASS})`)
check(Features.InventoryFullAlert == ON and Features.InventoryFullAlertDev == ON, `InventoryFullAlert et …Dev = {ON}`)
check(Features.CarryNeverLost == false and Features.CarryNeverLostDev == false, "CarryNeverLost coupé (le rangement refusé d'avant)")

local function fresh(n)
	local data = newProfile8()
	data.Tutorial = { Step = 13, Done = true }
	data.Lifetime = { Heists = 0, Steals = 0, Defenses = 0, PlaySeconds = 0 }
	for i = 1, n do
		addItem(data, `full-{i}`, ITEM, nil, 1, 500)
	end
	return data
end
local function payload()
	return { Kind = "NPCItem", ItemId = ITEM, Rarity = "Common", Zone = 1, StoreId = "STORE_Z1_Superette", SlotId = "STORE_Z1_Superette/01", Weight = 10 }
end
local function bring(p, before)
	moveTo(p, CORRIDOR)
	advance(0.05)
	CarryService.Give(p, payload())
	advance(0.3)
	before()
	moveTo(p, refsOfShop(shopOf(p)).center)
	advance(0.6)
	flush()
end

section(`1 objet porté, inventaire rempli en route (passe {L842_PASS})`)
local ana = join("Ana", fresh(29), 811)
advance(1.5)
bring(ana, function()
	addItem(dataOf(ana), "gift-30", ITEM, nil, 1, 500)
end)
local sent1 = notifies(ana, MSG)
check(countKeys(dataOf(ana).Items) == 30, `objet pas rangé, comme avant (30 objets ; lu {countKeys(dataOf(ana).Items)})`)
check(#sent1 == 1, `un seul message (lu {#sent1})`)
check(kinds(sent1) == KIND, `genre « {KIND} » (lu « {kinds(sent1)} »)`)
advance(2)
check(#notifies(ana, MSG) == 1, "pas de répétition ensuite (2 s plus tard, toujours 1)")

section(`2 place libre : rangé, aucun refus (passe {L842_PASS})`)
local bea = join("Bea", fresh(3), 812)
advance(1.5)
bring(bea, function() end)
check(countKeys(dataOf(bea).Items) == 4, "objet rangé (4 objets)")
check(#notifies(bea, MSG) == 0 and alerts(bea) == 0, "aucun refus")

section(`3 objet repris d'un présentoir, inventaire plein (passe {L842_PASS})`)
local data = fresh(30)
addItem(data, "shown-1", ITEM, 1, 1, 500)
local cid = join("Cid", data, 813)
advance(1.5)
check(DisplayService.HasInventoryRoom(cid) == false, "30 objets dans l'inventaire : plein")
fireAs(cid, "UnplaceItem", "shown-1")
flush()
advance(0.2)
local sent3 = notifies(cid, MSG)
check(dataOf(cid).Display["1"] == "shown-1", "l'objet reste sur son présentoir")
check(#sent3 == 1, `un seul message (lu {#sent3})`)
check(kinds(sent3) == KIND, `genre « {KIND} » (lu « {kinds(sent3)} »)`)

section(`4 bilan (passe {L842_PASS})`)
local total = alerts(ana) + alerts(bea) + alerts(cid)
check(total == (if ON then 2 else 0), `Notify « InventoryFull » : {if ON then 2 else 0} en tout (lu {total})`)
summary(`banc l842 rangement {L842_PASS}`)
