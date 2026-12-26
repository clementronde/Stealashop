-- Passes jour2 et jour2coupe (L-1063, Features.DailyDay2Item) : le 2e jour donne le Ninja Sushi. Mise en place : début de tests.luau.
local ON2 = SCENARIO == "jour2"
local SUSHI = "Z3_SushiNinja"
local function sushis(p)
	return itemCount(p, SUSHI)
end
local function toDay2(p)
	dataOf(p).Rewards.Daily = { Streak = 1, LastDay = RewardService.GetDay() - 1 }
	advance(1.1)
end

section(`config (passe {SCENARIO})`)
check(Features.DailyDay2Item == ON2 and Features.DailyDay2ItemDev == ON2, `DailyDay2Item à {tostring(ON2)}`)
check(Rewards.DailyDay2Item.Day == 2 and Rewards.DailyDay2Item.ItemId == SUSHI, "Config/Rewards.DailyDay2Item : jour 2, Z3_SushiNinja")
check(Items.ById[SUSHI] ~= nil and Items.ById[SUSHI].DisplayName == "Ninja Sushi", "Ninja Sushi au catalogue")
check(Items.ById[SUSHI].OutOfDraw == true and sharedModule("Config/Formulas").ItemIncome(SUSHI) == 68750, "hors tirage, 68 750 $/s")
local d2 = Rewards.Daily
if ON2 then
	check(d2[2].Kind == "Item" and d2[2].ItemId == SUSHI, "jour 2 : Ninja Sushi")
else
	check(d2[2].Kind == "ZoneBox" and d2[2].Rule == "Zone3", "coupé : colis de la zone 3")
end
check(#d2 == 7 and d2[1].Kind == "Cash" and d2[3].Kind == "Cash" and d2[7].Kind == "Item" and d2[7].ItemId == EGG, "les autres jours ne changent pas")
check(Rewards.DailyJ2J7[2].Rule == "Zone3", "table DailyJ2J7 gardée telle quelle")

section("jour 1 puis jour 2")
local p = join("Lea", profile(0), 5101)
advance(1.5)
advance(3)
claimDaily(p)
check(sushis(p) == 0, "jour 1 : pas de Ninja Sushi")
check(#notifies(p, if ON2 then "Tomorrow: Ninja Sushi (68.7K/s)!" else "Tomorrow: Zone 3 item!") == 1, "annonce du lendemain, avec le bon cadeau")
days(1)
local before = countKeys(dataOf(p).Items)
claimDaily(p)
check(stateOf(p).Day == 2 and stateOf(p).DailyClaimed == true, "jour 2 réclamé")
check(countKeys(dataOf(p).Items) == before + 1, "jour 2 : un objet de plus")
if ON2 then
	check(sushis(p) == 1, "jour 2 : c'est le Ninja Sushi")
	for _, e in dataOf(p).Items do
		if e.Id == SUSHI then
			check(e.Mutation == nil and e.Zone == 3, "sans mutation, zone 3")
		end
	end
end
claimDaily(p)
check(countKeys(dataOf(p).Items) == before + 1, "redemandé : rien de plus")
leave(p)
advance(2)
p = join("Lea", nil, 5101)
advance(1.5)
claimDaily(p)
check(countKeys(dataOf(p).Items) == before + 1, "revenu le même jour : l'objet gardé, rien de plus")
leave(p)

section("inventaire plein au jour 2 : rien de perdu")
local full = profile(0)
fill(full)
local q = join("Pleine", full, 5102)
advance(1.5)
toDay2(q)
claimDaily(q)
check(#notifies(q, FULL_MESSAGE) == 1 and stateOf(q).DailyClaimed == false and sushis(q) == 0, "plein : message, rien de donné, jour pas noté")
days(1)
check(stateOf(q).Day == 2 and stateOf(q).DailyClaimed == false, "le lendemain, c'est encore le jour 2")
dataOf(q).Items["full-01"] = nil
claimDaily(q)
check(countKeys(dataOf(q).Items) == MAX and stateOf(q).DailyClaimed == true, "place libre : donné une fois, noté")
if ON2 then
	check(sushis(q) == 1, "et c'est le Ninja Sushi")
end
leave(q)

section("case Day2 de UI_Rewards")
local u = join("Ecran2", profile(0), 5103)
advance(1.5)
buildUi(u)
startClient(u)
advance(1)
clientModule("RewardsController").Open()
advance(1)
local name2 = UI.days[2].frame:FindFirstChild("RewardName").Text
check(name2 == (if ON2 then "Ninja Sushi" else "Zone 3 Box"), `Day2.RewardName ({name2})`)
check(not logHas("[RewardsController]", "ERROR"), "aucune erreur du contrôleur")
summary(`scénario recompenses1412-{SCENARIO}`)
