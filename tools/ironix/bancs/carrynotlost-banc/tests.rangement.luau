--!nocheck
-- Banc carrynotlost, partie « rangement » (décision de Cantin du 14/12, Features.CarryNeverLost) : vrais UnboxService,
-- DataService, DisplayService, InventoryService, IndexService… sur le faux Roblox d'a53 (comme stowsave ; faux CarryService
-- d'a53 : CarryService.Give, CARRY_ENDS). Un objet porté (payload NPCItem) arrive en zone safe alors que l'inventaire s'est
-- rempli en route (30 objets, Balance.Display.InventoryMax).
-- Allumé : objet rangé quand même (31 objets), sous antivol, braquage compté, ItemSecured, aucun Fail ; le plafond bloque
-- toujours (HasInventoryRoom faux). Coupé : comme avant (portage rendu « InventoryFull », 30 objets, pas de braquage).
-- Attentes en littéraux : « Z1_ChocolatDeDubai » (catalogue v3, Commun), 30 objets pour un inventaire plein.
local ON = CN_PASS == "on"
advance(1000)
startServer()
local Features = sharedModule("Config/Features")
local DisplayService = serverModule("DisplayService")
local ITEM = "Z1_ChocolatDeDubai"

section(`0 réglages (passe {CN_PASS})`)
check(Features.CarryNeverLost == ON and Features.CarryNeverLostDev == ON, `CarryNeverLost et …Dev = {ON}`)
check(Items.ById[ITEM] ~= nil and Items.ById[ITEM].Rarity == "Common", `{ITEM} est au catalogue, Commun`)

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
local function endsOf(p)
	local out = {}
	for _, e in CARRY_ENDS do
		if e.player == p then
			table.insert(out, e)
		end
	end
	return out
end
local function secured(p)
	return #remotes("ItemSecured", function(e)
		return e.to == p
	end)
end

section(`1 inventaire rempli pendant le portage (passe {CN_PASS})`)
local ana = join("Ana", fresh(29), 801)
advance(1.5)
check(DisplayService.HasInventoryRoom(ana) == true, "29 objets : il reste une place au départ")
local keys = itemKeys(ana)
local securedBefore = secured(ana)
bring(ana, function()
	addItem(dataOf(ana), "gift-30", ITEM, nil, 1, 500) -- cadeau reçu en route : 30 objets
	check(DisplayService.HasInventoryRoom(ana) == false, "cadeau reçu en route : inventaire plein (30)")
end)
local got = giftsSince(ana, keys)
local ends = endsOf(ana)
if ON then
	check(#got == 2 and countKeys(dataOf(ana).Items) == 31, `allumé : l'objet porté est rangé au-delà du plafond (31 objets ; lu {countKeys(dataOf(ana).Items)})`)
	local stowed = nil
	for _, g in got do
		if g.uid ~= "gift-30" then
			stowed = g.entry
		end
	end
	check(stowed ~= nil and stowed.Id == ITEM and stowed.AntiTheft == true and stowed.Source == "NPC", "allumé : rangé sous antivol, Source NPC")
	check(dataOf(ana).Lifetime.Heists == 1, "allumé : braquage compté (1)")
	check(#ends == 1 and ends[1].result == "Consumed", `allumé : portage consommé, pas d'échec (fin : {ends[1] and ends[1].result or "aucune"} {ends[1] and ends[1].reason or ""})`)
	check(secured(ana) - securedBefore == 1, "allumé : ItemSecured envoyé (arrivée en zone safe)")
	check(DisplayService.HasInventoryRoom(ana) == false, "allumé : le plafond bloque toujours les prises suivantes")
else
	check(#got == 1 and countKeys(dataOf(ana).Items) == 30, `coupé : l'objet porté n'est pas rangé, comme avant (30 objets ; lu {countKeys(dataOf(ana).Items)})`)
	check(dataOf(ana).Lifetime.Heists == 0, "coupé : aucun braquage compté")
	check(#ends == 1 and ends[1].result == "Failed" and ends[1].reason == "InventoryFull", `coupé : portage rendu « InventoryFull » (fin : {ends[1] and ends[1].reason or "aucune"})`)
	check(secured(ana) - securedBefore == 0, "coupé : aucun ItemSecured")
end

section(`2 place libre : rangé dans les deux passes (passe {CN_PASS})`)
local bea = join("Bea", fresh(3), 802)
advance(1.5)
local keysB = itemKeys(bea)
bring(bea, function() end)
check(#giftsSince(bea, keysB) == 1 and countKeys(dataOf(bea).Items) == 4, "objet rangé (4 objets)")
check(dataOf(bea).Lifetime.Heists == 1, "braquage compté (1)")

section(`3 anti-triche inchangé, inventaire plein (passe {CN_PASS})`)
local cid = join("Cid", fresh(30), 803)
advance(1.5)
local keysC = itemKeys(cid)
VERIFY_VERDICT = false
bring(cid, function() end)
VERIFY_VERDICT = true
check(#giftsSince(cid, keysC) == 0 and countKeys(dataOf(cid).Items) == 30, "trajet refusé par l'anti-triche : rien n'est rangé, même allumé")
check(dataOf(cid).Lifetime.Heists == 0, "aucun braquage compté")

summary(`banc carrynotlost rangement {CN_PASS}`)
