--!nocheck
-- Banc giftzone (Cantin 13/12, Features.GiftZoneFromHeist) : zone des cadeaux de la roue (lots ZoneBox), des quêtes (lot
-- Box) et des codes « Item » = BestHeistZone (plus haute zone braquée), comme RewardService ; coupé : la meilleure zone
-- des objets possédés, cadeaux compris. Attentes en littéraux, par scénario (run.sh) : on, off, sansref.
advance(1000)
startServer()
days(10)
questTest("days 10")
wheelTest("days 10")
local ItemsCfg = sharedModule("Config/Items")
local FeaturesCfg = sharedModule("Config/Features")
local function zoneOf(g) return g and g.entry and g.entry.Zone end
local function rarityOf(g)
	local d = g and g.entry and ItemsCfg.ById[g.entry.Id]
	return d and d.Rarity
end
local function only(list) return if #list == 1 then list[1] else nil end
print(`[giftzone] {SCENARIO} : GiftZoneFromHeist={tostring(FeaturesCfg.GiftZoneFromHeist)} HeistZoneReference={tostring(FeaturesCfg.HeistZoneReference)} DailyJ2J7={tostring(FeaturesCfg.DailyJ2J7)} ZoneBoxEverywhere={tostring(FeaturesCfg.ZoneBoxEverywhere)}`)

-- Zone de l'objet donné, par étape. on : BestHeistZone (Ada 1, Bob 3). off et sansref : la meilleure zone des objets,
-- montée par le J2 (zone 3), puis par la RARE BOX (zone 4) ; Bob sans objet : zone 1.
local WANT = {
	on = { code1 = 1, code2 = 2, box = 1, rare = 2, quest = 1, bobBox = 3, bobCode = 3 },
	off = { code1 = 3, code2 = 3, box = 3, rare = 4, quest = 4, bobBox = 1, bobCode = 1 },
	sansref = { code1 = 3, code2 = 3, box = 3, rare = 4, quest = 4, bobBox = 1, bobCode = 1 },
}
local want = WANT[SCENARIO]
assert(want, "scénario inconnu")

local function giftProfile(bestHeist)
	local d = newProfile8()
	d.Tutorial = { Step = 13, Done = true }
	d.Lifetime = { Heists = 0, Steals = 0, Defenses = 0, PlaySeconds = 0 }
	d.BestHeistZone = bestHeist
	return d
end

------------------------------------------------------------------------------
section("Ada : BestHeistZone 1, J2 (colis de la zone 3) puis codes, roue, palier, quête")
local data = giftProfile(1)
data.Rewards.Daily = { Streak = 1, LastDay = RewardService.GetDay() - 1 } -- J1 pris hier : J2 aujourd'hui
local ada = join("Ada", data, 71)
advance(1.5)

local keys = itemKeys(ada)
claimDaily(ada)
advance(6)
local j2 = only(giftsSince(ada, keys))
print(`[giftzone] J2 : zone {tostring(zoneOf(j2))} ; BestHeistZone {tostring(dataOf(ada).BestHeistZone)}`)
check(zoneOf(j2) == 3, "J2 : un objet de la zone 3")
check(dataOf(ada).BestHeistZone == 1, "J2 : BestHeistZone reste 1 (un cadeau n'est pas un braquage)")

keys = itemKeys(ada)
check(redeem(ada, "GiftZone1") == "Redeemed", "code GiftZone1 pris")
local g = only(giftsSince(ada, keys))
print(`[giftzone] code GiftZone1 : zone {tostring(zoneOf(g))} ({tostring(rarityOf(g))})`)
check(zoneOf(g) == want.code1, `code Item : zone {want.code1}`)

keys = itemKeys(ada)
check(redeem(ada, "GiftZone2") == "Redeemed", "code GiftZone2 pris")
g = only(giftsSince(ada, keys))
print(`[giftzone] code GiftZone2 (MinZone 2) : zone {tostring(zoneOf(g))} ({tostring(rarityOf(g))})`)
check(zoneOf(g) == want.code2, `code Item MinZone 2 : zone {want.code2}`)

wheelTest("force 2")
keys = itemKeys(ada)
spin(ada)
g = only(giftsSince(ada, keys))
print(`[giftzone] roue BOX : zone {tostring(zoneOf(g))} ({tostring(rarityOf(g))})`)
check(zoneOf(g) == want.box, `roue BOX : zone {want.box}`)

wheelTest("reset Ada")
wheelTest("force 6")
keys = itemKeys(ada)
spin(ada)
g = only(giftsSince(ada, keys))
print(`[giftzone] roue RARE BOX : zone {tostring(zoneOf(g))} ({tostring(rarityOf(g))})`)
check(zoneOf(g) == want.rare, `roue RARE BOX : zone {want.rare}`)

addPlay(ada, 900)
keys = itemKeys(ada)
claimPlay(ada, 15)
advance(6)
g = only(giftsSince(ada, keys))
print(`[giftzone] palier 15 min (RewardService) : zone {tostring(zoneOf(g))}`)
if SCENARIO ~= "sansref" then
	check(zoneOf(g) == 1, "palier 15 min (RewardService, inchangé) : zone 1")
end

setQuests(ada, { "StealPlayer", "OpenBoxes", "Heist" }, { 1, 1, 3 })
local entry, slot = entryOf(ada, "StealPlayer")
entry.Progress = 1
advance(1.1)
keys = itemKeys(ada)
claimQuest(ada, slot)
g = only(giftsSince(ada, keys))
print(`[giftzone] quête StealPlayer : zone {tostring(zoneOf(g))} ({tostring(rarityOf(g))})`)
check(zoneOf(g) == want.quest, `quête StealPlayer (Best box) : zone {want.quest}`)

check(j2 ~= nil and dataOf(ada).Items[j2.uid] ~= nil, "l'objet du J2 déjà donné reste dans l'inventaire")
check(dataOf(ada).BestHeistZone == 1, "BestHeistZone toujours 1 après les cadeaux")

------------------------------------------------------------------------------
section("Bob : BestHeistZone 3, aucun objet")
local bob = join("Bob", giftProfile(3), 72)
advance(1.5)
wheelTest("force 2")
keys = itemKeys(bob)
spin(bob)
g = only(giftsSince(bob, keys))
print(`[giftzone] Bob roue BOX : zone {tostring(zoneOf(g))} ({tostring(rarityOf(g))})`)
check(zoneOf(g) == want.bobBox, `Bob roue BOX : zone {want.bobBox}`)
keys = itemKeys(bob)
check(redeem(bob, "GiftZone3") == "Redeemed", "Bob : code GiftZone3 pris")
g = only(giftsSince(bob, keys))
print(`[giftzone] Bob code GiftZone3 : zone {tostring(zoneOf(g))} ({tostring(rarityOf(g))})`)
check(zoneOf(g) == want.bobCode, `Bob code Item : zone {want.bobCode}`)

------------------------------------------------------------------------------
if SCENARIO == "on" then
	-- Avant le correctif : J7 (Légendaire de la zone 5 ou 6) montait la zone, et StealPlayer donnait un Secret à 1 sur 3.
	section("J7 puis quête StealPlayer, BestHeistZone 1 : jamais au-dessus de la zone 1")
	for i = 1, 4 do
		local d = giftProfile(1)
		d.Rewards.Daily = { Streak = 6, LastDay = RewardService.GetDay() - 1 } -- J7 aujourd'hui
		local p = join(`P{i}`, d, 100 + i)
		advance(1.5)
		local k = itemKeys(p)
		claimDaily(p)
		advance(6)
		local j7 = only(giftsSince(p, k))
		setQuests(p, { "StealPlayer", "OpenBoxes", "Heist" }, { 1, 3, 3 })
		local e, s = entryOf(p, "StealPlayer")
		e.Progress = 1
		advance(1.1)
		k = itemKeys(p)
		claimQuest(p, s)
		local q = only(giftsSince(p, k))
		print(`[giftzone] P{i} : J7 zone {tostring(zoneOf(j7))} ({tostring(rarityOf(j7))}) -> StealPlayer zone {tostring(zoneOf(q))} ({tostring(rarityOf(q))})`)
		check(rarityOf(j7) == "Legendary", `P{i} : J7 Légendaire`)
		check(zoneOf(q) == 1, `P{i} : StealPlayer après J7 : zone 1`)
		check(rarityOf(q) ~= "Secret", `P{i} : StealPlayer après J7 : pas de Secret`)
		leave(p)
		advance(1)
	end
end

summary("scénario " .. SCENARIO)
