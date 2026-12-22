--!nocheck
-- Banc l788 (12/12, L-788 point 1 ; L-792 points 1, 3 et 5). Passe L788_PASS (run.sh) : « on » (interrupteurs allumés) ou
-- « off » (coupés), sept paliers dans les deux. Régressions attrapées : un autre objet que le plus proche de 140M/s ; l'objet
-- pas donné (ou un colis donné en plus) ; interrupteur coupé qui change quand même la case de 1 h, le Timer ou le texte de
-- 15 min ; « CLAIMED » encore écrit dans Timer allumé, ou disparu coupé ; barre Progress au mauvais ratio ou mauvais texte,
-- visible quand coupée.
local ON = L788_PASS == "on"
local Rewards = sharedModule("Config/Rewards")
local Items = sharedModule("Config/Items")
local Formulas = sharedModule("Config/Formulas")

advance(1000)
startServer()
days(10)
local ada = join("Ada", newProfile8(), 50)
advance(1.5)
local ui = buildUi(ada)
-- Barre de progression de Clément (UI-015) : elle n'existe pas dans le relevé de 2026-11-09, on la pose, cachée.
local progress = make("Frame", { Name = "Progress", Visible = false }, ui.playPage)
local nextLabel = make("TextLabel", { Name = "NextLabel", Text = "" }, progress)
local track = make("Frame", { Name = "Track" }, progress)
local fill = make("Frame", { Name = "Fill" }, track)
startClient(ada)
advance(0.5)

local function itemCount(player, itemId)
	local n = 0
	for _, entry in dataOf(player).Items do
		if entry.Id == itemId then
			n += 1
		end
	end
	return n
end
local function tierOf(minutes)
	for _, tier in Rewards.Playtime do
		if tier.Minutes == minutes then
			return tier
		end
	end
	return nil
end

---------------------------------------------------------------- 1. la case de 1 h
section(`1 case de 1 h (passe {L788_PASS})`)
check(#Rewards.Playtime == 7, "sept paliers")
local last = tierOf(60)
if ON then
	check(last.Reward.Kind == "Item" and last.Reward.ItemId == Rewards.PlaytimeFixedItem.ItemId, "60 min : Kind « Item », ItemId de PlaytimeFixedItem")
	local def = Items.ById[last.Reward.ItemId]
	check(def ~= nil, `ItemId {last.Reward.ItemId} est dans le catalogue actif`)
	local income = Formulas.ItemIncome(last.Reward.ItemId)
	-- Le plus proche de 140M/s : aucun autre objet du catalogue actif n'est plus près.
	local best, bestGap = nil, math.huge
	for _, item in Items.List do
		local gap = math.abs(Formulas.ItemIncome(item.Id) - 140e6)
		if gap < bestGap then
			best, bestGap = item.Id, gap
		end
	end
	check(math.abs(income - 140e6) <= bestGap + 1, `aucun objet plus proche de 140M/s (revenu {income}, meilleur écart {bestGap})`)
	check(income >= 100e6 and income <= 200e6, "revenu entre 100M/s et 200M/s")
else
	check(last.Reward.Kind == "ZoneBox" and last.Reward.Rule == "EpicBestZone", "coupé : 60 min = colis Épique de la meilleure zone, comme avant")
end

-- Réclamation de la case de 1 h.
addPlay(ada, 3700)
local boxesBefore = storedBoxes(ada)
local itemsBefore = if ON then itemCount(ada, last.Reward.ItemId) else 0
claimPlay(ada, 60)
if ON then
	check(itemCount(ada, last.Reward.ItemId) == itemsBefore + 1, "60 min : l'objet fixe est dans l'inventaire (une fois)")
	check(storedBoxes(ada) == boxesBefore, "aucun colis donné en plus")
	check(dataOf(ada).Rewards.Playtime.Claimed["60"] ~= nil, "palier noté réclamé")
	claimPlay(ada, 60)
	check(itemCount(ada, last.Reward.ItemId) == itemsBefore + 1, "deuxième réclamation : rien de plus")
else
	check(dataOf(ada).Rewards.Playtime.Claimed["60"] ~= nil, "coupé : palier de 60 min réclamé comme avant")
	check(itemCount(ada, "Z5_SoucoupeVolante") == 0, "coupé : pas l'objet fixe")
end

---------------------------------------------------------------- 2. textes de l'écran
section(`2 textes (passe {L788_PASS})`)
click(ui.button)
click(ui.playTab)
advance(0.6)
local r15, r60 = rowOf(15), rowOf(60)
check(r15 and r60, "lignes Tier_15 et Tier_60")
if ON then
	check(string.find(r15.name.Text, "Zone box", 1, true) ~= nil and string.find(r15.name.Text, "best zone", 1, true) == nil, `15 min : « Zone box » ({r15.name.Text})`)
	local def = Items.ById[last.Reward.ItemId]
	check(string.find(r60.name.Text, def.DisplayName, 1, true) ~= nil, `60 min : le nom de l'objet ({r60.name.Text})`)
	check(string.find(r60.name.Text, "156M/s", 1, true) ~= nil, `60 min : son revenu « 156M/s » ({r60.name.Text})`)
else
	check(string.find(r15.name.Text, "Box from your best zone", 1, true) ~= nil, `coupé : 15 min comme avant ({r15.name.Text})`)
	check(string.find(r60.name.Text, "Epic box", 1, true) ~= nil, `coupé : 60 min « Epic box » ({r60.name.Text})`)
end
check(r60.claimed.Visible, "60 min prise : Claimed visible")
if ON then
	check(r60.timer.Text == "", "60 min prise : Timer vide (plus de « CLAIMED »)")
else
	check(r60.timer.Text == "CLAIMED", "coupé : Timer « CLAIMED » comme avant")
end

---------------------------------------------------------------- 3. barre de progression
section(`3 barre Progress (passe {L788_PASS})`)
-- Temps de jeu remis à une valeur connue : la journée suivante (rollover) puis 7,5 min jouées.
days(1)
advance(2)
local function played()
	return stateOf(ada).PlaySeconds / 60
end
local start = played()
addPlay(ada, 7.5 * 60 - start * 60)
advance(0.6)
if ON then
	check(progress.Visible, "Progress visible (l'élément existe)")
	check(nextLabel.Text == "GIFT READY!", `case de 1 min prête : « GIFT READY! » ({nextLabel.Text})`)
	local p = played()
	local want = 0.5 / 7 + (1 / 7) * (p - 1) / 9 -- entre la case 1 (1 min) et la case 2 (10 min)
	check(near(fill.Size.X.Scale, want, 0.01) and fill.Size.Y.Scale == 1, `remplissage {fill.Size.X.Scale} ~ {want} (minutes {p})`)
	claimPlay(ada, 1)
	advance(0.6)
	local left = 10 * 60 - stateOf(ada).PlaySeconds
	check(string.match(nextLabel.Text, "^NEXT GIFT IN %d+:%d%d$") ~= nil, `plus rien de prêt : « NEXT GIFT IN m:ss » ({nextLabel.Text}, reste {left} s)`)
	-- Avant la case 1 : c(1) × minutes / minutes de la case 1 (jour suivant, temps remis à zéro).
	days(1)
	advance(2)
	check(string.match(nextLabel.Text, "^NEXT GIFT IN 0:5%d$") ~= nil or string.match(nextLabel.Text, "^NEXT GIFT IN 1:00$") ~= nil, `nouveau jour : prochaine case dans 1 min au plus ({nextLabel.Text})`)
	check(fill.Size.X.Scale < 0.5 / 7 + 0.001, `avant la case 1 : remplissage sous c(1) ({fill.Size.X.Scale})`)
	addPlay(ada, 3700)
	advance(0.6)
	check(nextLabel.Text == "GIFT READY!", "toutes atteintes mais pas prises : « GIFT READY! »")
	for _, minutes in { 1, 10, 15, 20, 30, 45, 60 } do
		claimPlay(ada, minutes)
	end
	advance(0.6)
	check(nextLabel.Text == "ALL GIFTS UNLOCKED!", `toutes prises : « ALL GIFTS UNLOCKED! » ({nextLabel.Text})`)
	check(fill.Size.X.Scale == 1, "remplissage plein")
else
	check(not progress.Visible and nextLabel.Text == "" and fill.Size.X.Scale == 0, "coupé : barre Progress laissée telle quelle (cachée, vide)")
end
summary(`scénario l788-{L788_PASS}`)
