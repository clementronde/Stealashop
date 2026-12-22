--!nocheck
-- Banc robuxweek (Cantin 18/12, L-975 ; voir run.sh). Vrais MonetizationService (ProcessReceipt, fin d'achat de gamepass),
-- WeeklyLeaderboardService, DataService sur le faux Roblox d'a53. Attentes en littéraux : Cash10 = 29 R$, Auto Collect = 99 R$
-- (prix Roblox écrits à la main, jamais relus depuis Config pour l'attente). Chaque section dit quelle régression elle attrape.
local PASS = ROBUXWEEK_PASS
local ON = PASS == "on" -- les achats comptent
local SWITCH = PASS ~= "off" -- interrupteur allumé (jeu TEST compris : achats coupés)

-- 22/12 (Features.PassTrials) : le service demande aussi GetPassOwnershipAsync (acheté ou essai) ; ce faux Roblox n'a pas d'essai.
function MarketplaceStub.GetPassOwnershipAsync(_self, player, passId)
	local list = MARKET.owns[player.UserId]
	local owned = list ~= nil and list[passId] == true
	return { Owned = owned, Active = owned }
end
advance(1000)
startServer()
local MS = serverModule("MonetizationService")
local DS = serverModule("DataService")
local WS = serverModule("WeeklyLeaderboardService")
local Mon = sharedModule("Config/Monetization")
local WeeklyCfg = sharedModule("Config/WeeklyLeaderboard")

local function decision(entry)
	settle(entry, 15)
	local d = entry.decision
	return if type(d) == "table" or type(d) == "userdata" then d.Name else tostring(d)
end
local function board(player)
	local data = DS.Get(player)
	return data and data.WeeklyBoard
end
local function robux(player)
	local b = board(player)
	return b and b.Robux
end
local function storesOf(prefix)
	local names = {}
	for name in STORE do
		if string.sub(name, 1, #prefix) == prefix then
			table.insert(names, name)
		end
	end
	table.sort(names)
	return names
end

local CASH10 = Mon.ProductByKey.Cash10
local AUTO = Mon.PassByKey.AutoCollect

---------------------------------------------------------------- 0. réglages
-- Régressions attrapées : prix du code différent du prix Roblox ; stat absente de la config ; titre changé.
section(`0 réglages (passe {PASS})`)
check(CASH10 ~= nil and CASH10.Price == 29 and CASH10.Ready == true and (CASH10.Id ~= 0) == (PASS ~= "test"), "Cash10 : 29 R$, prêt, Id posé (0 en jeu TEST)")
check(AUTO ~= nil and AUTO.Price == 99 and (AUTO.Id ~= 0) == (PASS ~= "test"), "Auto Collect : 99 R$, Id posé (0 en jeu TEST)")
local spec = WeeklyCfg.Stats.WeeklyRobux
check(spec ~= nil and spec.Title == "TOP ROBUX WEEK" and spec.RankAttribute == "WeeklyRobuxRank" and spec.NoReward == true and spec.Log == false, "stat WeeklyRobux : « TOP ROBUX WEEK », WeeklyRobuxRank, sans récompense, sans log")
check(table.find(WeeklyCfg.Order, "WeeklyRobux") ~= nil, "WeeklyRobux dans l'ordre des classements")
check(WeeklyCfg.Encode("WeeklyRobux", 157) == 157 and WeeklyCfg.Decode("WeeklyRobux", 157) == 157, "codage entier : 157 → 157")
check((BOARDS.WeeklyRobux ~= nil) == SWITCH, `panneau WeeklyRobux {if SWITCH then "ajouté" else "pas ajouté"} à LeaderboardService`)
if SWITCH and BOARDS.WeeklyRobux then
	check(BOARDS.WeeklyRobux.Title == "TOP ROBUX WEEK", "titre du panneau « TOP ROBUX WEEK »")
end
check(BOARDS.WeeklyIncome ~= nil and BOARDS.WeeklySteals ~= nil, "les deux autres panneaux sont toujours là")

local ann = join("Ann", newProfile8(), 7101)
local bob = join("Bob", newProfile8(), 7102)
advance(2)

---------------------------------------------------------------- 1. reçu de produit
-- Régressions attrapées : achat pas compté ; montant du reçu (CurrencySpent du faux reçu = 0) au lieu du prix ; compte qui
-- dépend de la boutique ; achat qui ne marche plus.
section("1 reçu de produit")
local cashBefore = DS.Get(ann).Cash
local d1 = decision(receipt(ann, CASH10.Id, "W-1"))
if PASS == "test" then
	check(d1 == "NotProcessedYet", `jeu TEST : reçu refusé ({d1})`)
	check(robux(ann) == nil, `jeu TEST : rien compté ({tostring(robux(ann))})`)
else
	check(d1 == "PurchaseGranted", `reçu accepté ({d1})`)
	check(DS.Get(ann).Cash > cashBefore, "argent du pack donné (achat inchangé)")
	if ON then
		check(robux(ann) == 29, `+29 R$ ({tostring(robux(ann))})`)
		check(WS.ValueOf(ann, "WeeklyRobux") == 29, `ValueOf = 29 ({WS.ValueOf(ann, "WeeklyRobux")})`)
	else
		check(robux(ann) == nil, `coupé : aucun champ Robux ({tostring(robux(ann))})`)
		check(WS.ValueOf(ann, "WeeklyRobux") == 0, "coupé : ValueOf = 0")
	end
end

---------------------------------------------------------------- 2. reçu rejoué
-- Régression attrapée : double comptage quand Roblox rappelle un reçu déjà livré.
section("2 reçu rejoué")
local d2 = decision(receipt(ann, CASH10.Id, "W-1"))
if PASS ~= "test" then
	check(d2 == "PurchaseGranted", `reçu rejoué accepté ({d2})`)
end
check(robux(ann) == (if ON then 29 else nil), `reçu rejoué : rien de plus ({tostring(robux(ann))})`)
local d3 = decision(receipt(ann, CASH10.Id, "W-2"))
check(robux(ann) == (if ON then 58 else nil), `deuxième achat (W-2, {d3}) : 58 ({tostring(robux(ann))})`)

---------------------------------------------------------------- 3. gamepass
-- Régressions attrapées : gamepass pas compté ; compté sans confirmation de Roblox ; recompté à chaque fin d'achat.
section("3 gamepass")
MARKET.owns[ann.UserId] = { [AUTO.Id] = true }
finishPassPurchase(ann, AUTO.Id, true)
advance(3)
check(robux(ann) == (if ON then 157 else nil), `Auto Collect confirmé : +99 → 157 ({tostring(robux(ann))})`)
finishPassPurchase(ann, AUTO.Id, true)
advance(3)
check(robux(ann) == (if ON then 157 else nil), `fin d'achat rejouée, déjà possédé : rien de plus ({tostring(robux(ann))})`)

---------------------------------------------------------------- 4. client menteur
-- Régressions attrapées : fin d'achat crue sans possession ; gamepass ou produit inconnu compté ; wasPurchased = false compté.
section("4 client menteur")
finishPassPurchase(bob, AUTO.Id, true) -- Roblox : pas possédé
advance(6)
finishPassPurchase(bob, 123456, true) -- gamepass inconnu
finishPassPurchase(bob, AUTO.Id, false)
advance(3)
local d4 = decision(receipt(bob, 987654321, "L-1")) -- produit inconnu
check(d4 == "NotProcessedYet", `produit inconnu refusé ({d4})`)
check(robux(bob) == nil, `Bob : rien compté ({tostring(robux(bob))})`)
check(WS.ValueOf(bob, "WeeklyRobux") == 0, "Bob : ValueOf = 0")
check(MS.HasPass(bob, "AutoCollect") == false, "Bob : gamepass pas donné")

---------------------------------------------------------------- 5. écriture et rang
-- Régressions attrapées : stat jamais écrite dans son OrderedDataStore ; rang absent ; écrite alors que coupée.
section("5 écriture et rang")
advance(WeeklyCfg.WriteInterval + WeeklyCfg.ReadInterval + 5)
local week = WeeklyCfg.WeekOf(WS.Now())
local names = storesOf("LeaderboardWeek_Robux")
if ON then
	check(#names == 1 and string.match(names[1], `_W{week}$`) ~= nil, `un store de la semaine {week} ({table.concat(names, ", ")})`)
	local s = names[1] and STORE[names[1]]
	check(s ~= nil and s.data[tostring(ann.UserId)] == 157, `Ann écrite à 157 ({tostring(s and s.data[tostring(ann.UserId)])})`)
	check(s ~= nil and s.data[tostring(bob.UserId)] == nil, "Bob pas écrit (0)")
	check(ann:GetAttribute("WeeklyRobuxRank") == 1, `rang d'Ann : 1 ({tostring(ann:GetAttribute("WeeklyRobuxRank"))})`)
	check(bob:GetAttribute("WeeklyRobuxRank") == 0, `rang de Bob : 0 ({tostring(bob:GetAttribute("WeeklyRobuxRank"))})`)
	check(STATUES.WeeklyRobux == ann.UserId, "statue du n° 1 : Ann")
	local rows = WS.Rows("WeeklyRobux")
	check(#rows == 1 and rows[1].UserId == ann.UserId and rows[1].Value == 157, "lignes du panneau : Ann, 157")
	check(BOARDS.WeeklyRobux ~= nil and BOARDS.WeeklyRobux.Text(157) == "157 R$", `texte « 157 R$ » ({tostring(BOARDS.WeeklyRobux and BOARDS.WeeklyRobux.Text(157))})`)
elseif SWITCH then
	-- jeu TEST : classement allumé, mais aucun achat livré : rien écrit, personne au rang 1
	local written = 0
	for _, name in names do
		for _ in STORE[name].data do
			written += 1
		end
	end
	check(written == 0, `jeu TEST : rien écrit dans TOP ROBUX ({written})`)
	check(ann:GetAttribute("WeeklyRobuxRank") == 0, `jeu TEST : rang 0 ({tostring(ann:GetAttribute("WeeklyRobuxRank"))})`)
	check(STATUES.WeeklyRobux == 0, `jeu TEST : statue vide ({tostring(STATUES.WeeklyRobux)})`)
	check(robux(ann) == nil, "jeu TEST : aucun champ Robux")
else
	check(#names == 0, `aucun store TOP ROBUX ({table.concat(names, ", ")})`)
	check(ann:GetAttribute("WeeklyRobuxRank") == nil, "aucun attribut WeeklyRobuxRank")
	check(STATUES.WeeklyRobux == nil, "aucune statue WeeklyRobux montrée")
	local b = board(ann)
	local keys = {}
	for k in b or {} do
		table.insert(keys, k)
	end
	table.sort(keys)
	check(table.concat(keys, ",") == "BestIncome,Pending,Rewarded,StealsAt,Week", `profil comme avant : {table.concat(keys, ",")}`)
end

---------------------------------------------------------------- 6. nouvelle semaine
-- Régressions attrapées : compteur pas remis à zéro le lundi ; récompense de rang donnée pour ce classement ; achat de la
-- nouvelle semaine compté dans l'ancienne.
section("6 nouvelle semaine")
local itemsBefore = 0
for _ in DS.Get(ann).Items do
	itemsBefore += 1
end
Workspace:SetAttribute("WeeklyBoardTest", "Rollover")
flush()
advance(WeeklyCfg.WriteInterval + WeeklyCfg.ReadInterval + 5)
local week2 = WeeklyCfg.WeekOf(WS.Now())
check(week2 == week + 1, `semaine suivante ({week2})`)
check(WS.ValueOf(ann, "WeeklyRobux") == 0, `nouvelle semaine : 0 ({WS.ValueOf(ann, "WeeklyRobux")})`)
check(robux(ann) == (if ON then 0 else nil), `champ Robux : {tostring(robux(ann))}`)
local b = board(ann)
check(b.Rewarded.WeeklyRobux == nil, "aucune récompense réglée pour TOP ROBUX")
if ON then
	check(table.find(b.Pending, week) == nil, `semaine finie réglée (Pending : {table.concat(b.Pending, ",")})`)
end
local itemsAfter = 0
for _ in DS.Get(ann).Items do
	itemsAfter += 1
end
check(itemsAfter == itemsBefore, `aucun objet donné au n° 1 de TOP ROBUX ({itemsBefore} → {itemsAfter})`)
local d5 = decision(receipt(ann, CASH10.Id, "W-3"))
check(robux(ann) == (if ON then 29 else nil), `achat de la nouvelle semaine (W-3, {d5}) : 29 ({tostring(robux(ann))})`)
advance(WeeklyCfg.WriteInterval + 5)
if ON then
	local s1 = STORE[storesOf("LeaderboardWeek_Robux")[1]]
	check(s1.data[tostring(ann.UserId)] == 157, "store de la semaine finie gardé (157)")
	local newNames = storesOf("LeaderboardWeek_Robux")
	local found = nil
	for _, name in newNames do
		if string.match(name, `_W{week2}$`) then
			found = STORE[name]
		end
	end
	check(found ~= nil and found.data[tostring(ann.UserId)] == 29, `store de la nouvelle semaine : 29 ({tostring(found and found.data[tostring(ann.UserId)])})`)
elseif not SWITCH then
	check(#storesOf("LeaderboardWeek_Robux") == 0, "toujours aucun store TOP ROBUX")
end

---------------------------------------------------------------- 7. sauvegarde
-- Régression attrapée : compteur hors du profil sauvegardé (perdu au départ, recompté au retour).
section("7 sauvegarde")
DS.Save(ann)
advance(3)
local saved = SAVED[`Player_{ann.UserId}`]
local savedRobux = saved and saved.WeeklyBoard and saved.WeeklyBoard.Robux
check(savedRobux == (if ON then 29 else nil), `sauvegardé : {tostring(savedRobux)}`)

summary(`banc robuxweek (passe {PASS})`)
