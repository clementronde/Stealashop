--!nocheck
-- Banc coteobjet, rangement : payload NPCItem.Odds → Items[uid].Odds ; colis de zone offert ; objet sans cote.
local ON = CO_PASS == "on"
advance(1000)
startServer()
local ITEM = "Z1_ChocolatDeDubai"
local function bring(p, odds)
	local keys = itemKeys(p)
	moveTo(p, CORRIDOR)
	advance(0.05)
	CarryService.Give(p, { Kind = "NPCItem", ItemId = ITEM, Rarity = "Common", Zone = 1, StoreId = "STORE_Z1_Superette", SlotId = "STORE_Z1_Superette/01", Weight = 10, Odds = odds })
	advance(0.3)
	moveTo(p, refsOfShop(shopOf(p)).center)
	advance(0.6)
	flush()
	local got = giftsSince(p, keys)
	return got[1] and got[1].entry
end
local data = newProfile8()
data.Tutorial = { Step = 13, Done = true }
local ana = join("Ana", data, 801)
advance(1.5)
section("rangement " .. CO_PASS)
local e = bring(ana, 1234567)
check(e ~= nil and e.Odds == 1234567 and e.Weight == 10, `cote 1234567 rangée avec l'objet (lu {e and e.Odds})`)
e = bring(ana, nil)
check(e ~= nil and e.Odds == nil, "sans cote : champ absent, comme avant")
e = bring(ana, 0 / 0)
check(e ~= nil and e.Odds == nil, "cote illisible : champ absent")
e = bring(ana, 9e300)
check(e ~= nil and e.Odds == 1e15, "cote démesurée : bornée à 1e15")
local Unbox = serverModule("UnboxService")
local Rewards = sharedModule("Config/Rewards")
local ItemOdds = sharedModule("ItemOdds")
local UnboxPlan = sharedModule("UnboxPlan")
local Formulas = sharedModule("Config/Formulas")
local rule
for _, r in Rewards.ZoneBox do
	if type(r) == "table" then
		rule = rule or r
	end
end
local uid, why, _, gift = Unbox.GiveZoneBoxItem(ana, rule, 3)
check(uid ~= nil, `colis de zone offert donné ({why})`)
if uid then
	local kept = dataOf(ana).Items[uid].Odds
	if ON then
		local film = UnboxPlan.itemOddsShown(gift.Zone, Formulas.UnboxOdds(gift.Chance / 100), { Zone = gift.Zone })
		check(kept ~= nil and ItemOdds.Format(kept) == ItemOdds.Format(film), `colis offert : la cote de son ouverture ({kept})`)
	else
		check(kept == nil, "coupé : colis offert sans cote")
	end
end
summary("banc coteobjet rangement " .. CO_PASS)
