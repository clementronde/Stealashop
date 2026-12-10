--!nocheck
-- Banc j2j7 (10/12, L-738), vrais RewardService / UnboxService / RewardsController. SCENARIO (posé par rewards.sh) :
-- on, v1, off, prod. « Quelle régression passerait encore au vert ? » : J2 hors zone 3, J7 pas Légendaire ou toujours la
-- même zone, deux dons le même jour, un don non noté (réclamable encore), un refus noté quand même, un profil qui perd le
-- jour après reconnexion, l'interrupteur coupé qui change quand même J2 ou J7.

advance(1000)
startServer()
days(10) -- jour UTC 0 du faux Roblox : un LastDay à 0 compte pour « jamais »
local Features = sharedModule("Config/Features")
local Zones = sharedModule("Config/Zones")
local ZoneBoxOdds = sharedModule("ZoneBoxOdds")
local MAX = sharedModule("Config/Balance").Display.InventoryMax
local J2J7 = SCENARIO == "on" or SCENARIO == "v1"
local V2 = SCENARIO == "on" or SCENARIO == "off"

local function freshProfile(ref, streak)
	local data = newProfile8()
	data.Tutorial = { Step = 13, Done = true }
	data.Lifetime = { Heists = 0, Steals = 0, Defenses = 0, PlaySeconds = 0 }
	data.BestHeistZone = ref
	data.Rewards.Daily = { Streak = streak, LastDay = RewardService.GetDay() - 1 }
	return data
end

-- Réclame le jour du calendrier ; renvoie les objets apparus.
local function claimGifts(p)
	local keys = itemKeys(p)
	claimDaily(p)
	advance(2)
	return giftsSince(p, keys)
end

local function rarityOf(entry)
	local def = entry and Items.ById[entry.Id]
	return def and def.Rarity
end

-- Zones de Config/Zones qui ont au moins un Légendaire tirable (Items.ByZone).
local legendaryZones = {}
for z = 1, #Zones do
	local list = Items.ByZone[z] and Items.ByZone[z].Legendary
	if list and #list > 0 then
		legendaryZones[z] = true
	end
end
local legendaryCount = 0
for _ in legendaryZones do
	legendaryCount += 1
end

section("config")
check(Features.DailyJ2J7Dev == true, "DailyJ2J7Dev allumé (jeu DEV)")
check((Features.DailyJ2J7 == true) == J2J7 and Rewards.J2J7 == J2J7, `DailyJ2J7 = {tostring(J2J7)} ({SCENARIO})`)
check(#Rewards.Daily == 7, "7 jours")
check(Rewards.DailyV2[2].BoxRarity == "Epic" and Rewards.DailyV2[7].Kind == "ZoneBox" and Rewards.DailyV2[7].Rule == "NextZone", "DailyV2 lui-même inchangé")
check(Rewards.ZoneBox.Zone3 and Rewards.ZoneBox.Zone3.Zone == 3, "règle Zone3 : zone 3 fixe")
check(Rewards.ZoneBox.LegendaryAnyZone and Rewards.ZoneBox.LegendaryAnyZone.Rarity == "Legendary" and Rewards.ZoneBox.LegendaryAnyZone.AnyZone == true, "règle LegendaryAnyZone")
local d = Rewards.Daily
if J2J7 then
	check(d[2].Kind == "ZoneBox" and d[2].Rule == "Zone3", "J2 = colis de la zone 3")
	check(d[7].Kind == "ZoneBox" and d[7].Rule == "LegendaryAnyZone", "J7 = Légendaire de n'importe quelle zone")
else
	check(not (d[2].Kind == "ZoneBox" and d[2].Rule == "Zone3") and not (d[7].Kind == "ZoneBox" and d[7].Rule == "LegendaryAnyZone"), "coupé : ni Zone3 ni LegendaryAnyZone au calendrier")
end
if V2 then
	for _, k in { 1, 3, 4, 5, 6 } do
		check(d[k] == Rewards.DailyV2[k], `J{k} = celui du calendrier v2`)
	end
	if not J2J7 then
		check(d == Rewards.DailyV2, "coupé : Daily est DailyV2, exactement")
		check(d[2].Kind == "Box" and d[2].BoxRarity == "Epic" and d[2].MinZone == 2, "coupé : J2 colis Épique d'avant")
		check(d[7].Kind == "ZoneBox" and d[7].Rule == "NextZone", "coupé : J7 NextZone d'avant")
	end
else
	check(d[1].Kind == "Cash" and d[1].Minutes == 5 and d[3].Kind == "Cash" and d[3].Minutes == 15, "v1 : J1 et J3 d'argent")
	check(d[4].Kind == "Box" and d[4].Tier == "Premium" and d[5].Kind == "Boost" and d[5].Minutes == 15 and d[6].Minutes == 30, "v1 : J4, J5, J6")
	if not J2J7 then
		check(d[2].Kind == "Box" and d[2].Tier == "Standard" and d[7].Kind == "Box" and d[7].BoxRarity == "Epic", "PROD : J2 Standard et J7 Épique d'avant")
	end
end

section("ZoneBoxOdds : règles d'avant inchangées")
local R = Rewards.ZoneBox
check(ZoneBoxOdds.Zone(R.NextZone, 2) == 3 and ZoneBoxOdds.Zone(R.NextZone, 6) == 6 and ZoneBoxOdds.Zone(R.Zone, 4) == 4, "Zone : référence + ZoneStep")
local c6 = ZoneBoxOdds.Chances(R.NextZone, 6)
check(#c6 == 3 and c6[1].Id == "Epic" and math.abs(c6[3].Chance - 10) < 1e-9, "NextZone, zone 6 : Épique, Légendaire, Mythique à 60/30/10")
check(ZoneBoxOdds.Zone(R.Zone3, 1) == 3 and ZoneBoxOdds.Zone(R.Zone3, 6) == 3, "Zone3 : zone 3 depuis la référence 1 comme 6")
local z3, zr = ZoneBoxOdds.Chances(R.Zone3, 3), ZoneBoxOdds.Chances(R.Zone, 3)
local same = #z3 == #zr and #z3 > 0
for i = 1, #z3 do
	same = same and z3[i].Id == zr[i].Id and math.abs(z3[i].Chance - zr[i].Chance) < 1e-9
end
check(same, "Zone3 : chances des rayons de la zone 3 (comme la règle Zone)")
local leg = ZoneBoxOdds.Chances({ ZoneStep = 0, Zone = 1, Rarity = "Legendary" }, 1)
check(#leg == 1 and leg[1].Id == "Legendary" and leg[1].Chance == 100, "rareté fixe : Légendaire à 100 %")
check(legendaryCount >= 1, `{legendaryCount} zone(s) avec un Légendaire tirable`)

if J2J7 then
	section("J2 : colis de la zone 3, une seule fois par jour")
	for i, ref in { 1, 6 } do
		local p = join(`Deux{ref}`, freshProfile(ref, 1), 600 + i)
		advance(1.5)
		local got = claimGifts(p)
		local e = got[1] and got[1].entry
		local def = e and Items.ById[e.Id]
		check(#got == 1 and e.Zone == 3 and def and def.Zone == 3, `référence {ref} : un objet de la zone 3 ({e and e.Zone}, {e and e.Id})`)
		check(def and Rarities.Allows(3, def.Rarity), "rareté des rayons de la zone 3")
		local rd = dataOf(p).Rewards.Daily
		check(rd.Streak == 2 and rd.LastDay == RewardService.GetDay() and p:GetAttribute("RewardDailyClaimed") == true, "J2 noté (Streak 2, aujourd'hui)")
		local again = claimGifts(p)
		check(#again == 0 and #notifies(p, "Already claimed") >= 1, "2e réclamation : rien de plus")
		local claims = 0
		for _, ev in eventsOf(p, "RewardClaim") do
			claims += 1
		end
		check(claims == 1, `une seule télémétrie RewardClaim ({claims})`)
	end

	section("J7 : un Légendaire, zone au hasard parmi celles qui en ont")
	local seen, nSeen, allOk = {}, 0, true
	for i = 1, 16 do
		local p = join(`Sept{i}`, freshProfile(1 + (i % 6), 6), 700 + i)
		advance(1.5)
		local got = claimGifts(p)
		local e = got[1] and got[1].entry
		local def = e and Items.ById[e.Id]
		local ok = #got == 1 and def ~= nil and def.Rarity == "Legendary" and legendaryZones[e.Zone] == true and def.Zone == e.Zone
		if not ok then
			allOk = false
			check(false, `J7 n°{i} : {#got} objet(s), {e and e.Id}, zone {e and e.Zone}, rareté {rarityOf(e)}`)
		elseif not seen[e.Zone] then
			seen[e.Zone] = true
			nSeen += 1
		end
		check(dataOf(p).Rewards.Daily.Streak == 7, `J7 n°{i} noté`)
		leave(p)
	end
	check(allOk, "16 J7 : toujours un seul objet Légendaire, d'une zone qui en a")
	check(legendaryCount < 2 or nSeen >= 2, `plusieurs zones tirées ({nSeen} sur {legendaryCount})`)

	section("J7 : profil gardé, jamais deux fois")
	local p = join("Garde", freshProfile(2, 6), 780)
	advance(1.5)
	local got = claimGifts(p)
	local uid = got[1] and got[1].uid
	check(#got == 1 and rarityOf(got[1].entry) == "Legendary", "J7 réclamé")
	leave(p)
	advance(2)
	p = join("Garde", nil, 780)
	advance(1.5)
	check(dataOf(p).Items[uid] ~= nil and dataOf(p).Rewards.Daily.Streak == 7 and p:GetAttribute("RewardDailyClaimed") == true, "reconnexion : objet et J7 gardés")
	check(#claimGifts(p) == 0, "reconnexion : J7 pas redonné")
	days(1)
	advance(2)
	local next = claimGifts(p)
	check(#next == 0 and dataOf(p).Rewards.Daily.Streak == 1, "lendemain : le cycle repart à J1 (argent)")

	section("J7 : inventaire plein, rien de noté")
	local data = freshProfile(3, 6)
	for n = 1, MAX do
		addItem(data, string.format("full-%02d", n), "Z1_Banane", nil, 1, n)
	end
	local f = join("Plein", data, 790)
	advance(1.5)
	local before = #claimGifts(f)
	check(before == 0 and dataOf(f).Rewards.Daily.Streak == 6 and f:GetAttribute("RewardDailyClaimed") ~= true, "plein : rien donné, J7 pas noté")
	check(#notifies(f, "Your inventory is full") == 1, "Notify inventaire plein")
	dataOf(f).Items["full-01"] = nil
	local after = claimGifts(f)
	check(#after == 1 and rarityOf(after[1].entry) == "Legendary" and dataOf(f).Rewards.Daily.Streak == 7, "une place libérée : J7 donné et noté")
elseif SCENARIO == "off" then
	section("coupé : J2 et J7 d'avant")
	local p = join("Deux", freshProfile(1, 1), 801)
	advance(1.5)
	local got = claimGifts(p)
	local e = got[1] and got[1].entry
	local def = e and Items.ById[e.Id]
	check(#got == 1 and def and Rarities.ById[def.Rarity].Order >= Rarities.ById.Epic.Order, `J2 : objet Épique ou mieux ({e and e.Id})`)
	local q = join("Sept", freshProfile(2, 6), 802)
	advance(1.5)
	got = claimGifts(q)
	e = got[1] and got[1].entry
	check(#got == 1 and e.Zone == 3, `J7 : NextZone depuis la référence 2, zone 3 ({e and e.Zone})`)
end

section("écran UI_Rewards : textes des jours")
local u = join("Ecran", freshProfile(1, 0), 900)
advance(1.5)
buildUi(u)
startClient(u)
advance(1)
click(UI.button) -- écran ouvert (les jours sont peints à l'ouverture)
advance(0.5)
check(UI.screen.Enabled, "UI_Rewards ouvert")
local name2 = UI.days[2].frame:FindFirstChild("RewardName").Text
local name7 = UI.days[7].frame:FindFirstChild("RewardName").Text
if J2J7 then
	check(name2 == Rewards.Texts.DayZoneBox.Zone3 and name2 == "Zone 3 Box", `Day2 : « {name2} »`)
	check(name7 == Rewards.Texts.DayZoneBox.LegendaryAnyZone and name7 == "Legendary Box", `Day7 : « {name7} »`)
else
	check(name2 == "Standard Box" and name7 == "Luxe Box", `coupé : textes de Clément gardés (« {name2} », « {name7} »)`)
end
check(UI.days[1].frame:FindFirstChild("RewardName").Text == "5 min of income", "Day1 : texte de Clément")

summary(`scénario j2j7-rewards-{SCENARIO}`)
