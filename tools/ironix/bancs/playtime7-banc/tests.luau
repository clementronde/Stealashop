--!nocheck
-- Banc playtime7 (11/12, L-732 / L-741), vrais RewardService / UnboxService / RewardsController. SCENARIO (posé par
-- rewards.sh) : on, off, prod. « Quelle régression passerait encore au vert ? » : un palier donné deux fois (double clic,
-- reconnexion, ancienne table), un palier de l'ancienne table perdu, un nouveau palier (10, 20, 45) refusé à qui a pris
-- les anciens, un gain faux (10 min = 5 min de revenus, 45 min = 15, 60 min = Légendaire), l'interrupteur coupé qui change
-- quand même la table, une ligne d'écran avec le texte ou l'icône d'un autre palier.

advance(1000)
startServer()
days(10)
local Features = sharedModule("Config/Features")
local FULL = SCENARIO == "onfull" -- mêmes interrupteurs que « on » ; seul l'écran change (7 cases posées)
local ON = SCENARIO == "on" or FULL

local function minutesOf(list)
	local out = {}
	for _, tier in list do
		table.insert(out, tier.Minutes)
	end
	return table.concat(out, ",")
end

local function rarityOf(entry)
	local def = entry and Items.ById[entry.Id]
	return def and def.Rarity
end

section("config")
check(Features.Playtime7Dev == true, "Playtime7Dev allumé (jeu DEV)")
check((Features.Playtime7 == true) == ON and Rewards.Playtime7 == ON, `Playtime7 = {tostring(ON)} ({SCENARIO})`)
check(minutesOf(Rewards.PlaytimeV2) == "1,10,15,20,30,45,60", "PlaytimeV2 : 1, 10, 15, 20, 30, 45, 60")
local v2 = Rewards.PlaytimeV2
check(v2[1].Reward.Kind == "Cash" and v2[1].Reward.Minutes == 2, "1 min : 2 min de revenus")
check(v2[2].Reward.Kind == "Cash" and v2[2].Reward.Minutes == 5, "10 min : 5 min de revenus")
check(v2[3].Reward.Kind == "ZoneBox" and v2[3].Reward.Rule == "BestZone", "15 min : colis de la meilleure zone")
check(v2[4].Reward.Kind == "Boost" and v2[4].Reward.Minutes == 10, "20 min : x2 cash pendant 10 min (page de Clément)")
check(v2[5].Reward.Kind == "Cash" and v2[5].Reward.Minutes == 25, "30 min : 25 min de revenus")
check(v2[6].Reward.Kind == "ZoneBox" and v2[6].Reward.Rule == "RareBestZone", "45 min : colis Rare de la zone du joueur")
check(v2[7].Reward.Kind == "ZoneBox" and v2[7].Reward.Rule == "EpicBestZone", "60 min : colis Épique de la zone du joueur")
check(Rewards.ZoneBox.RareBestZone.Rarity == "Rare" and Rewards.ZoneBox.RareBestZone.AnyZone == nil and Rewards.ZoneBox.EpicBestZone.Rarity == "Epic" and Rewards.ZoneBox.EpicBestZone.AnyZone == nil, "règles RareBestZone et EpicBestZone : rareté fixe, pas AnyZone")
check(Rewards.Texts.ZoneBox.RareBestZone == "Rare box" and Rewards.Texts.ZoneBox.EpicBestZone == "Epic box", "textes « Rare box » et « Epic box »")
if ON then
	check(Rewards.Playtime == Rewards.PlaytimeV2, "allumé : Playtime est PlaytimeV2")
else
	local p = Rewards.Playtime
	check(minutesOf(p) == "5,15,30,60", "coupé : les 4 paliers d'avant")
	check(p[1].Reward.Kind == "Cash" and p[1].Reward.Minutes == 2 and p[2].Reward.Rule == "BestZone", "coupé : 5 min et 15 min d'avant")
	check(p[3].Reward.Kind == "Boost" and p[3].Reward.Minutes == 10 and p[4].Reward.Rule == "NextZone", "coupé : 30 min boost, 60 min NextZone d'avant")
end

local cashMin = Rewards.MinCashPerMinute
-- Cantin 12/12 : Rare et Épique toujours vrais. Attendus écrits en dur, jamais recalculés avec ZoneBoxOdds : la zone du joueur si la
-- rareté y existe, sinon la première zone qui l'a. Catalogue v2 (celui du banc) : Rare dès la zone 3 ; v3 : dès la zone 2 ; Épique
-- dès la zone 4 dans les deux.
local V3 = sharedModule("Config/Rarities").CatalogV3 == true
local RARE_FIRST = if V3 then 2 else 3
local EPIC_FIRST = 4
local function claimed(p)
	return table.concat(stateOf(p).PlayClaimed, ",")
end

if SCENARIO == "on" then
	section("sept paliers dans l'ordre : un don chacun, jamais deux")
	local ada = join("Ada", newProfile8(), 50)
	advance(1.5)
	local cash = dataOf(ada).Cash
	-- L-995 : premier cadeau à 1 min (60 s). Secondes déjà comptées et attente de claimPlay (1,05 s) comprises.
	addPlay(ada, 47)
	claimPlay(ada, 1)
	check(stateOf(ada).PlaySeconds >= 49 and stateOf(ada).PlaySeconds < 55, `vers 50 s de jeu ({stateOf(ada).PlaySeconds})`)
	check(dataOf(ada).Cash == cash and claimed(ada) == "" and #notifies(ada, "Keep playing") >= 1, "1 min à 50 s de jeu : refusé")
	addPlay(ada, 9)
	claimPlay(ada, 1)
	check(stateOf(ada).PlaySeconds >= 60 and stateOf(ada).PlaySeconds < 64, `vers 60 s de jeu ({stateOf(ada).PlaySeconds})`)
	check(dataOf(ada).Cash == cash + 2 * cashMin and claimed(ada) == "1", `1 min à 60 s : +{2 * cashMin} $ ({dataOf(ada).Cash - cash})`)
	check(dataOf(ada).Cash - cash == 100, "premier cadeau sans revenu : 100 $, comme avant à 5 min")
	claimPlay(ada, 1)
	check(dataOf(ada).Cash == cash + 2 * cashMin, "1 min redemandé : pas redonné")
	claimPlay(ada, 5)
	check(logHas("palier de 5 min inconnu") and dataOf(ada).Cash == cash + 2 * cashMin, "palier de 5 min : n'existe plus, ignoré")
	cash = dataOf(ada).Cash
	claimPlay(ada, 10)
	check(dataOf(ada).Cash == cash, "10 min à 1 min de jeu : refusé")
	addPlay(ada, 540)
	claimPlay(ada, 10)
	check(dataOf(ada).Cash == cash + 5 * cashMin, `10 min : 5 min de revenus, +{5 * cashMin} $ ({dataOf(ada).Cash - cash})`)
	claimPlay(ada, 10)
	check(dataOf(ada).Cash == cash + 5 * cashMin, "10 min redemandé : rien de plus")
	check(claimed(ada) == "1,10" and ada:GetAttribute("RewardPlayClaimed") == "1,10", "paliers notés : 1,10")
	local tel = telemetryOf(ada, "PlaytimeReward")
	check(#tel == 2 and tel[2].sku == "Playtime10", "télémétrie : Playtime10")

	addPlay(ada, 300)
	local keys = itemKeys(ada)
	claimPlay(ada, 15)
	local g15 = giftsSince(ada, keys)
	check(#g15 == 1 and claimed(ada) == "1,10,15", "15 min : un objet")
	addPlay(ada, 300)
	keys = itemKeys(ada)
	claimPlay(ada, 20)
	local g20 = giftsSince(ada, keys)
	check(#g20 == 0 and claimed(ada) == "1,10,15,20" and near(ada:GetAttribute("CashBoostEndsAt") or 0, serverTime() + 600, 1.5), "20 min : aucun objet, boost x2 jusqu'à maintenant + 10 min")
	addPlay(ada, 600)
	cash = dataOf(ada).Cash
	keys = itemKeys(ada)
	claimPlay(ada, 30)
	check(dataOf(ada).Cash == cash + 25 * cashMin and #giftsSince(ada, keys) == 0, `30 min : 25 min de revenus, +{25 * cashMin} $ ({dataOf(ada).Cash - cash}), aucun objet`)
	addPlay(ada, 900)
	cash = dataOf(ada).Cash
	keys = itemKeys(ada)
	claimPlay(ada, 45)
	local g45 = giftsSince(ada, keys)
	check(dataOf(ada).Cash == cash and #g45 == 1 and claimed(ada) == "1,10,15,20,30,45", "45 min : un objet, pas d'argent")
	-- zone 1 : pas de Rare dans la zone du joueur : la première zone qui en a, jamais une rareté plus basse
	check(g45[1] and g45[1].entry.Zone == RARE_FIRST and rarityOf(g45[1].entry) == "Rare", `45 min, joueur de zone 1 : Rare de la première zone qui en a ({RARE_FIRST}) ({g45[1] and g45[1].entry.Id}, zone {g45[1] and g45[1].entry.Zone})`)
	addPlay(ada, 900)
	keys = itemKeys(ada)
	claimPlay(ada, 60)
	local g60 = giftsSince(ada, keys)
	check(#g60 == 1 and g60[1].entry.Zone == EPIC_FIRST and rarityOf(g60[1].entry) == "Epic", `60 min, joueur de zone 1 : Épique de la zone {EPIC_FIRST} ({g60[1] and g60[1].entry.Id})`)
	check(claimed(ada) == "1,10,15,20,30,45,60", "7 paliers réclamés")
	check(#eventsOf(ada, "RewardClaim") == 7, "7 événements RewardClaim")
	-- tout redemandé : rien ne bouge
	cash = dataOf(ada).Cash
	keys = itemKeys(ada)
	for _, m in { 1, 10, 15, 20, 30, 45, 60 } do
		claimPlay(ada, m)
	end
	check(dataOf(ada).Cash == cash and #giftsSince(ada, keys) == 0 and #eventsOf(ada, "RewardClaim") == 7, "tout redemandé : aucun don de plus")
	claimPlay(ada, 25)
	check(logHas("palier de 25 min inconnu"), "palier de 25 min : inconnu, ignoré")

	section("reconnexion, puis lendemain")
	leave(ada)
	advance(30)
	ada = join("Ada", nil, 50)
	advance(1.5)
	check(claimed(ada) == "1,10,15,20,30,45,60", "reconnexion : paliers gardés")
	cash = dataOf(ada).Cash
	claimPlay(ada, 45)
	check(dataOf(ada).Cash == cash, "reconnexion : 45 min pas redonné")
	days(1)
	check(claimed(ada) == "" and stateOf(ada).PlaySeconds < 2, "lendemain : tout repart à zéro")
	addPlay(ada, 600)
	cash = dataOf(ada).Cash
	claimPlay(ada, 10)
	check(dataOf(ada).Cash == cash + 5 * cashMin, "lendemain : 10 min réclamable")

	section("profil de l'ancienne table (5, 15, 30, 60 déjà pris) : rien deux fois, rien de perdu")
	local data = newProfile8()
	data.Rewards.Playtime = { Day = RewardService.GetDay(), Seconds = 3700, Claimed = { ["5"] = 111, ["15"] = 112, ["30"] = 113, ["60"] = 114 } }
	local old = join("Ancien", data, 60)
	advance(1.5)
	check(claimed(old) == "15,30,60", "15, 30 et 60 vus comme pris (5 n'est plus un palier)")
	cash = dataOf(old).Cash
	keys = itemKeys(old)
	for _, m in { 5, 15, 30, 60 } do
		claimPlay(old, m)
	end
	check(dataOf(old).Cash == cash and #giftsSince(old, keys) == 0 and old:GetAttribute("CashBoostEndsAt") == nil, "anciens paliers redemandés : rien (ni argent, ni objet, ni boost)")
	check(dataOf(old).Rewards.Playtime.Claimed["5"] == 111 and dataOf(old).Rewards.Playtime.Claimed["60"] == 114, "dates des anciens paliers inchangées")
	-- L-995 : « 5 » déjà pris le jour de la mise à jour : le palier de 1 min se prend une fois, puis plus (accepté).
	claimPlay(old, 1)
	check(dataOf(old).Cash == cash + 2 * cashMin, "« 5 » déjà pris le même jour : 1 min donné une fois")
	claimPlay(old, 1)
	claimPlay(old, 5)
	check(dataOf(old).Cash == cash + 2 * cashMin and claimed(old) == "1,15,30,60" and dataOf(old).Rewards.Playtime.Claimed["5"] == 111, "puis plus : ni 1 ni 5 redonnés")
	cash = dataOf(old).Cash
	claimPlay(old, 10)
	check(dataOf(old).Cash == cash + 5 * cashMin, "10 min (nouveau) : donné à qui a déjà les anciens")
	keys = itemKeys(old)
	claimPlay(old, 45)
	check(dataOf(old).Cash == cash + 5 * cashMin and #giftsSince(old, keys) == 1, "45 min (nouveau) : un objet, pas d'argent")
	keys = itemKeys(old)
	claimPlay(old, 20)
	local boostEnds = old:GetAttribute("CashBoostEndsAt")
	check(#giftsSince(old, keys) == 0 and boostEnds ~= nil and near(boostEnds, serverTime() + 600, 1.5), "20 min (nouveau) : boost x2 10 min, aucun objet")
	check(claimed(old) == "1,10,15,20,30,45,60", "7 paliers vus pris")
	cash = dataOf(old).Cash
	keys = itemKeys(old)
	for _, m in { 10, 20, 45 } do
		claimPlay(old, m)
	end
	check(dataOf(old).Cash == cash and #giftsSince(old, keys) == 0 and old:GetAttribute("CashBoostEndsAt") == boostEnds, "10, 20, 45 redemandés : rien de plus (ni argent, ni objet, boost inchangé)")

	section("45 et 60 min : un objet Rare puis Épique de la zone de référence du joueur, jamais d'une autre zone")
	local cases = {
		{ ref = 2, z45 = RARE_FIRST, z60 = EPIC_FIRST },
		{ ref = 3, z45 = 3, z60 = EPIC_FIRST },
		{ ref = 4, z45 = 4, z60 = 4 },
		{ ref = 5, z45 = 5, z60 = 5 },
		{ ref = 6, z45 = 6, z60 = 6 },
	}
	for _, case in cases do
		for round = 1, 3 do
			local d = newProfile8()
			d.BestHeistZone = case.ref
			d.Rewards.Playtime = { Day = RewardService.GetDay(), Seconds = 4000, Claimed = {} }
			local pl = join(`Ref{case.ref}x{round}`, d, 80 + case.ref)
			advance(1.5)
			keys = itemKeys(pl)
			claimPlay(pl, 45)
			local a = giftsSince(pl, keys)
			check(#a == 1 and a[1].entry.Zone == case.z45 and rarityOf(a[1].entry) == "Rare", `joueur de zone {case.ref}, 45 min : Rare de la zone {case.z45} ({a[1] and a[1].entry.Id}, zone {a[1] and a[1].entry.Zone})`)
			keys = itemKeys(pl)
			claimPlay(pl, 60)
			local b = giftsSince(pl, keys)
			check(#b == 1 and b[1].entry.Zone == case.z60 and rarityOf(b[1].entry) == "Epic", `joueur de zone {case.ref}, 60 min : Épique de la zone {case.z60} ({b[1] and b[1].entry.Id}, zone {b[1] and b[1].entry.Zone})`)
			check(claimed(pl) == "45,60", "45 et 60 notés")
			keys = itemKeys(pl)
			claimPlay(pl, 45)
			claimPlay(pl, 60)
			check(#giftsSince(pl, keys) == 0, "45 et 60 redemandés : rien de plus")
		end
	end

	section("coupure de l'interrupteur après réclamation : la clé d'un palier neuf reste sans effet")
	check(dataOf(old).Rewards.Playtime.Claimed["10"] ~= nil, "Claimed[« 10 »] noté dans le profil (clé = minutes)")

	section("inventaire plein : le palier d'objet n'est pas noté")
	local full = newProfile8()
	full.Rewards.Playtime = { Day = RewardService.GetDay(), Seconds = 4000, Claimed = {} }
	local MAX = sharedModule("Config/Balance").Display.InventoryMax
	for n = 1, MAX do
		addItem(full, string.format("full-%02d", n), "Z1_Banane", nil, 1, n)
	end
	local f = join("Plein", full, 70)
	advance(1.5)
	claimPlay(f, 60)
	check(claimed(f) == "" and #notifies(f, "Your inventory is full") >= 1, "plein : 60 min pas noté, Notify inventaire plein")
	dataOf(f).Items["full-01"] = nil
	keys = itemKeys(f)
	claimPlay(f, 60)
	local gf = giftsSince(f, keys)
	check(#gf == 1 and rarityOf(gf[1].entry) == "Epic" and gf[1].entry.Zone == EPIC_FIRST and claimed(f) == "60", "une place libérée : Épique de la zone 4 donné et noté")
elseif not ON then
	section("coupé : les 4 paliers d'avant, 10, 20 et 45 min inconnus")
	local ada = join("Ada", newProfile8(), 50)
	advance(1.5)
	local cash = dataOf(ada).Cash
	addPlay(ada, 4000)
	for _, m in { 10, 20, 45 } do
		claimPlay(ada, m)
		check(logHas(`palier de {m} min inconnu`) and dataOf(ada).Cash == cash, `{m} min : inconnu, ignoré`)
	end
	claimPlay(ada, 5)
	check(dataOf(ada).Cash == cash + 2 * cashMin, "5 min : 2 min de revenus")
	local keys = itemKeys(ada)
	claimPlay(ada, 60)
	local g = giftsSince(ada, keys)
	check(#g == 1 and claimed(ada) == "5,60", "60 min : colis NextZone d'avant")
	check(rarityOf(g[1] and g[1].entry) ~= nil and g[1].entry.Zone == 2, `60 min : zone suivante (2) depuis la zone 1 ({g[1] and g[1].entry.Zone})`)
	claimPlay(ada, 15)
	claimPlay(ada, 30)
	check(claimed(ada) == "5,15,30,60", "4 paliers réclamés : 5,15,30,60")
	check(#eventsOf(ada, "RewardClaim") == 4, "4 événements")
end

section("écran UI_Rewards : lignes des paliers")
local screenData = newProfile8()
screenData.BestHeistZone = 5 -- Cantin 12/12 : joueur de zone 5, pour le texte « Rare box · Zone 5 » des cases de 45 et 60 min
local u = join("Ecran", screenData, 900)
advance(1.5)
buildUi(u)
if FULL then
	local list = UI.list
	local layout = list:FindFirstChild("UIListLayout")
	if layout then
		layout:Destroy()
	end
	for n = 4, 7 do
		local c = list.Preview_1:Clone()
		c.Name = `Preview_{n}`
		c.Parent = list
	end
	for n = 1, 7 do
		local c = list:FindFirstChild(`Preview_{n}`)
		c:SetAttribute("Slot", n)
		c.Icon.Image = `rbxassetid://{700 + n}`
	end
end
startClient(u)
advance(1)
local nTiers = #Rewards.Playtime
local rows = {}
for _, child in UI.list:GetChildren() do
	if string.sub(child.Name, 1, 5) == "Tier_" then
		table.insert(rows, child)
	end
end
check(#rows == nTiers, `{nTiers} lignes Tier_<minutes> ({#rows})`)
local last = rowOf(Rewards.Playtime[nTiers].Minutes)
check(last ~= nil and last.frame.LayoutOrder == nTiers, "dernière ligne : dernier rang")
if FULL then
	local ok = true
	for rank, tier in Rewards.Playtime do
		local r = rowOf(tier.Minutes)
		if r == nil or r.frame:GetAttribute("Slot") ~= rank or r.icon.Image ~= `rbxassetid://{700 + rank}` or string.sub(r.name.Text, 1, #tostring(tier.Minutes) + 5) ~= `{tier.Minutes} min:` then
			ok = false
			check(false, `{tier.Minutes} min : ligne pas copiée de la case {rank}`)
		end
	end
	check(ok, "7 cases posées sans liste ni grille : chaque palier est la copie de sa case (même rang, même icône)")
	check(not logHas("[RewardsController]", "WARN") and not logHas("[RewardsController]", "ERROR"), "aucun avertissement du contrôleur")
elseif ON then
	-- 3 cases d'exemple seulement : aucune reprise, jamais le texte ou l'icône d'un autre palier.
	local r1, r10, r60 = rowOf(1), rowOf(10), rowOf(60)
	check(r1 and r10 and r60, "lignes Tier_1, Tier_10, Tier_60")
	-- Cantin 12/12 : la case écrit la rareté et la zone réelle du tirage pour CE joueur (RewardRefZone, ZoneBoxOdds.RarityZone).
	check(u:GetAttribute("RewardRefZone") == 5, "attribut RewardRefZone = 5 (joueur de zone 5)")
	check(rowOf(45) and rowOf(45).name.Text == "45 min: Rare box · Zone 5", `45 min, zone 5 : « Rare box · Zone 5 » ({rowOf(45) and rowOf(45).name.Text})`)
	check(rowOf(60) and rowOf(60).name.Text == "60 min: Epic box · Zone 5", `60 min, zone 5 : « Epic box · Zone 5 » ({rowOf(60) and rowOf(60).name.Text})`)
	-- La fonction partagée, attendus écrits en dur (même règle côté serveur et côté client).
	local RZ = sharedModule("ZoneBoxOdds").RarityZone
	check(RZ("Rare", 1) == RARE_FIRST and RZ("Epic", 1) == EPIC_FIRST and RZ("Rare", 3) == 3 and RZ("Epic", 3) == EPIC_FIRST, "RarityZone : zone 1 et 3")
	check(RZ("Rare", 5) == 5 and RZ("Epic", 5) == 5 and RZ("Rare", 6) == 6 and RZ("Epic", 99) == 6 and RZ("Divine", 5) == nil, "RarityZone : zones 5 et 6, bornée, rareté sans zone")
	local leftovers = 0
	for _, child in UI.list:GetChildren() do
		if string.sub(child.Name, 1, 8) == "Preview_" then
			leftovers += 1
		end
	end
	check(leftovers == 0, "cases d'exemple retirées de la copie du joueur")
	check(UI.playTab ~= nil and UI.alert.Visible ~= nil, "écran construit sans erreur")
	check(not logHas("[RewardsController]", "WARN") and not logHas("[RewardsController]", "ERROR"), "aucun avertissement du contrôleur")
else
	local r5, r15, r60 = rowOf(5), rowOf(15), rowOf(60)
	check(r5 and r5.icon.Image == "rbxassetid://611", "coupé : palier 1 garde Preview_1 (comme avant)")
	check(r15 and r15.icon.Image == "rbxassetid://612" and r60 and r60.icon.Image == "rbxassetid://600", "coupé : palier 2 = Preview_2, palier 4 sans case = Template")
	check(rowOf(10) == nil and rowOf(20) == nil and rowOf(45) == nil, "coupé : pas de ligne 10, 20, 45")
end

summary("scénario playtime7")
