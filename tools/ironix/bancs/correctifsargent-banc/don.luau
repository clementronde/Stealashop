--!nocheck
-- Banc correctifs-argent, partie « don » (A8, receleur, cadeaux ; voir run.sh). VRAIS QuestService, RewardService, PawnShopService,
-- GiftService, MonetizationService, DataService, DisplayService, InventoryService, UnboxService sur le faux Roblox d'a53 (harnais
-- du banc cadeau). Attentes en littéraux.
local ON = CA_PASS == "on"
-- Compte à part les échecs de check et les erreurs de tâche (le harnais met les deux dans FAILS).
local harnessCheck, checkFails = check, 0
local function check(cond, label)
	if not cond then
		checkFails += 1
	end
	harnessCheck(cond, label)
end
local function fixed(good, before, label)
	if ON then
		check(good, label)
	else
		check(before, "coupé, comme avant : " .. label)
	end
end
moduleScript(SERVICES, "PawnShopService", "server/Services/PawnShopService.luau")
local STAND = make("Model", { Name = "ENV_Hub_PawnStall" }, HUB)
make("Part", { Name = "ShopPad", Anchored = true, CFrame = CFrame.new(-60, 0.5, 60), Size = Vector3.new(6, 1, 6) }, STAND)
addTag(STAND, "PawnShop")
advance(1000)
startServer()
questTest("days 100") -- jour des quêtes : 100 (l'horloge du banc est au jour 0)
days(100) -- jour des récompenses : 100
local MS = serverModule("MonetizationService")

---------------------------------------------------------------- A8 quêtes
section(`A8.1 quêtes : serveur dont l'horloge retarde ({CA_PASS})`)
do
	local ada = join("Ada", newProfile8(), 8101)
	advance(1.5)
	setQuests(ada, { "OpenBoxes" }, { 1 })
	local entry = entryOf(ada, "OpenBoxes")
	entry.Progress = 1
	claimQuest(ada, 1)
	check(entry.Claimed > 0, "quête réclamée une fois")
	local quests = dataOf(ada).Quests
	check(quests.Day == 100, `jour noté : 100 ({quests.Day})`)
	local list = quests.List
	local keys = itemKeys(ada)
	quests.Day = 101 -- réclamée sur un serveur déjà au jour 101 ; ce serveur est encore au jour 100
	advance(2.5)
	fixed(quests.Day == 101 and quests.List == list and list[1].Claimed > 0, quests.Day == 100 and quests.List ~= list, "liste et réclamation gardées")
	claimQuest(ada, 1)
	fixed(#giftsSince(ada, keys) == 0 and ada:GetAttribute("Quest1Claimed") == true, true, "nouvelle réclamation : rien")
	questTest("days 1") -- minuit passe ici aussi
	advance(1.5)
	fixed(quests.Day == 101 and quests.List == list, true, "minuit ici : même liste, pas de nouveau tirage")
	-- Progression : une quête pas finie avance toujours sur le serveur en retard.
	quests.List = { { Id = "OpenBoxes", Progress = 0, Goal = 3, Claimed = 0 } }
	quests.Day = 102
	QuestService.Add(ada, "OpenBox", 2)
	fixed(quests.List[1].Progress == 2 and quests.List[1].Goal == 3, true, "la progression continue")
	for _, day in { 103, 5000, 1e300, 0 / 0, 100 } do
		quests.Day = day
		local old = quests.List
		advance(1.5)
		check(quests.Day == 101 and quests.List ~= old and #quests.List == 3, `jour enregistré {day} : nouveau tirage au jour 101 ({quests.Day})`)
	end
	leave(ada)
end

---------------------------------------------------------------- A8 temps de jeu
section(`A8.2 temps de jeu : serveur dont l'horloge retarde ({CA_PASS})`)
do
	local bea = join("Bea", newProfile8(), 8102)
	advance(1.5)
	addPlay(bea, 400)
	local cash = dataOf(bea).Cash
	local keys = itemKeys(bea)
	claimPlay(bea, 1)
	local play = dataOf(bea).Rewards.Playtime
	check(play.Claimed["1"] ~= nil and play.Day == 100, "palier de 1 min réclamé au jour 100")
	check(dataOf(bea).Cash > cash or #giftsSince(bea, keys) == 1, "cadeau reçu")
	cash, keys = dataOf(bea).Cash, itemKeys(bea)
	play.Day = 101
	advance(2.5)
	fixed(play.Day == 101 and play.Claimed["1"] ~= nil and play.Seconds >= 400, play.Day == 100 and play.Claimed["1"] == nil, "temps et paliers gardés")
	addPlay(bea, 400)
	claimPlay(bea, 1)
	local again = dataOf(bea).Cash > cash or #giftsSince(bea, keys) > 0
	fixed(not again, again, "le palier de 1 min ne se redonne pas")
	days(1)
	advance(1)
	fixed(play.Day == 101 and play.Claimed["1"] ~= nil, true, "minuit ici : toujours réclamé")
	for _, day in { 103, 5000, 0 / 0, 100 } do
		play.Day, play.Seconds, play.Claimed = day, 900, { ["1"] = 1 }
		advance(1.5)
		check(play.Day == 101 and play.Seconds < 10 and next(play.Claimed) == nil, `jour enregistré {day} : remis à zéro au jour 101 ({play.Day})`)
	end
	leave(bea)
end

---------------------------------------------------------------- receleur
section(`receleur : « tout vendre » ({CA_PASS})`)
do
	local cal = join("Cal", newProfile8(), 8103)
	advance(1)
	moveTo(cal, Vector3.new(-60, 3, 60))
	local data = dataOf(cal)
	local function put(...)
		data.Items = {}
		for i, id in { ... } do
			data.Items["u_" .. id] = { Id = id, Source = "NPC", At = i, Zone = 1 }
		end
	end
	local function ask()
		advance(0.6)
		fireAs(cal, "PawnAsk")
		flush()
		local list = remotes("PawnOffer", function(e) return e.to == cal end)
		return list[#list].args[4], list[#list].args[5]
	end
	local function sellAll(count)
		advance(0.6)
		fireAs(cal, "PawnSellAll", count)
		flush()
		local list = remotes("PawnSold", function(e) return e.to == cal end)
		return list[#list].args[2], list[#list].args[1]
	end
	local ids = {}
	for _, def in Items.List do
		if def.Zone == 1 and not def.TutorialOnly then
			table.insert(ids, def.Id)
		end
	end
	local A, B, C = ids[1], ids[2], ids[3]

	put(A, B)
	check(ask() == 2, "offre : 2 objets")
	local cash = data.Cash
	local sold, amount = sellAll(2)
	check(sold == 2 and amount > 0 and data.Cash == cash + amount and next(data.Items) == nil, "rien n'a changé : 2 objets vendus, payés une fois")
	check(sellAll(2) == 0 and data.Cash == cash + amount, "double clic : rien de plus")

	put(A, B)
	ask()
	put(A, C) -- B parti, C arrivé : toujours 2 objets
	cash = data.Cash
	sold = sellAll(2)
	fixed(sold == 0 and data.Items["u_" .. C] ~= nil and data.Cash == cash, sold == 2, "objet remplacé après l'offre : pas vendu")
	if ON then
		sold = sellAll(2)
		check(sold == 2 and next(data.Items) == nil, "nouvelle offre reçue, confirmée : vendu")
	end

	-- Le client redemande l'offre dès que l'inventaire change, fenêtre « 2 items for $X. Deal? » de l'ancienne offre ouverte.
	put(A, B)
	ask()
	put(A, C)
	check(ask() == 2, "offre rafraîchie : toujours 2 objets")
	sold = sellAll(2)
	fixed(sold == 0 and data.Items["u_" .. C] ~= nil, sold == 2, "deux offres différentes de même nombre : pas vendu")
	if ON then
		check(sellAll(2) == 2, "puis vendu une fois l'offre du moment confirmée")
	end

	put(A, B)
	ask()
	data.Items["u_" .. B].Weight = 50 -- même objet, autre prix
	sold = sellAll(2)
	fixed(sold == 0, sold == 2, "prix d'un objet changé : pas vendu à l'ancien accord")
	if ON then
		check(sellAll(2) == 2, "nouveau prix confirmé : vendu")
	end
	put(A, B)
	ask()
	ask()
	ask()
	check(sellAll(2) == 2, "offres identiques redemandées : vendu du premier coup")
	put(A, B, C)
	ask()
	data.Items["u_" .. C] = nil
	ask()
	check(sellAll(2) == 2, "offres de nombres différents : la dernière confirmée est vendue")
	-- Client du jour : il renvoie le numéro de l'offre confirmée (6e argument de PawnOffer).
	local function offerId()
		local list = remotes("PawnOffer", function(e) return e.to == cal end)
		return list[#list].args[6]
	end
	local function sellOffer(count, id)
		advance(0.6)
		local before = #remotes("PawnSold", function(e) return e.to == cal end)
		fireAs(cal, "PawnSellAll", count, id)
		flush()
		local list = remotes("PawnSold", function(e) return e.to == cal end)
		return if #list > before then list[#list].args[2] else nil
	end
	put(A, B)
	ask()
	local first = offerId()
	if ON then
		check(type(first) == "number", "offre numérotée")
		ask()
		check(offerId() == first, "même offre redemandée : même numéro")
		put(A, C) -- parti sans vendre, revenu avec autant d'objets, mais d'autres
		ask()
		local second = offerId()
		check(second ~= first, "autres objets : autre numéro")
		check(sellOffer(2, second) == 2 and next(data.Items) == nil, "revenu avec autant d'objets différents : vendu du premier coup")
		put(A, B)
		ask()
		local old = offerId()
		put(A, C)
		ask()
		cash = data.Cash
		check(sellOffer(2, old) == 0 and data.Items["u_" .. C] ~= nil and data.Cash == cash, "confirmation de l'ancienne offre : pas vendu")
		put(A, B)
		ask()
		put(A, C)
		check(sellOffer(2, offerId()) == 0 and data.Items["u_" .. C] ~= nil, "objet remplacé sans nouvelle offre : pas vendu")
		local now = offerId()
		for _, id in { 0, -1, 1.5, 1e12, 0 / 0, "7", true } do
			check(sellOffer(2, id) == nil and data.Items["u_" .. C] ~= nil, `numéro {tostring(id)} : refusé par Net`)
		end
		check(sellOffer(2, 999) == 0, "numéro inventé : pas vendu")
		check(sellOffer(2, now) == 2 and data.Cash > cash, "bon numéro : vendu")
		check(sellOffer(2, now) == 0, "numéro rejoué : rien de plus")
	else
		check(first == nil, "coupé : offre sans numéro, comme avant")
		put(A, C)
		check(sellOffer(2, 5) == 2, "coupé : numéro ignoré, le nombre seul compte")
	end
	put(A, B)
	check(sellAll(3) == 0 and data.Items["u_" .. A] ~= nil, "nombre faux : refusé")
	leave(cal)
	put(A)
end

---------------------------------------------------------------- cadeaux entre joueurs
section(`cadeaux : livraison en erreur ({CA_PASS})`)
do
	local function gift(userId, id)
		DSS.data.GiftInbox = DSS.data.GiftInbox or {}
		local list = DSS.data.GiftInbox[`Player_{userId}`] or {}
		table.insert(list, { Id = id, Key = "Cash10", From = 7000, FromName = "Zed", At = 3 })
		DSS.data.GiftInbox[`Player_{userId}`] = list
	end
	local function given(player, id)
		local done = dataOf(player).Monetization.GiftDone
		return done ~= nil and done[id] ~= nil
	end
	local POLL = sharedModule("Config/Monetization").Gifts.PollSeconds
	local realProblem = MS.Gift.problem
	local broken = {}
	MS.Gift.problem = function(player, ...)
		if broken[player] then
			error("boom dans la livraison")
		end
		return realProblem(player, ...)
	end
	local taskErrors = FAILS - checkFails
	gift(8104, "G-1")
	local dan = join("Dan", newProfile8(), 8104)
	broken[dan] = true
	advance(20)
	check(not given(dan, "G-1"), "livraison en erreur : rien donné")
	local inbox = dataOf(dan).Monetization.GiftInbox
	check(#queueOf(8104) == 1 or (inbox ~= nil and inbox["G-1"] ~= nil), "le cadeau reste gardé (DataStore ou profil)")
	broken[dan] = nil
	local eve = join("Eve", newProfile8(), 8105)
	advance(2)
	gift(8104, "G-2")
	advance(POLL * 2 + 15)
	fixed(given(dan, "G-2") and #queueOf(8104) == 0, not given(dan, "G-2") and #queueOf(8104) == 2, `cadeau suivant lu et donné ({#queueOf(8104)} en attente)`)
	check(given(dan, "G-1"), "premier cadeau donné une fois l'erreur passée")
	local cash = dataOf(dan).Cash
	advance(POLL * 2 + 15)
	check(dataOf(dan).Cash == cash, "aucun cadeau donné deux fois")
	-- Erreur pendant la relecture d'un joueur : les autres reçoivent toujours les leurs.
	broken[dan] = true
	dataOf(dan).Monetization.GiftInbox = { ["G-3"] = { Key = "Cash10", From = 7000, FromName = "Zed", At = 3, Tries = 0 } }
	advance(POLL + 10)
	gift(8105, "G-4")
	advance(POLL * 2 + 15)
	fixed(given(eve, "G-4"), not given(eve, "G-4"), "la relecture des autres joueurs continue")
	broken[dan] = nil
	cash = dataOf(dan).Cash
	advance(POLL * 2 + 15)
	fixed(given(dan, "G-3") and dataOf(dan).Cash > cash, not given(dan, "G-3"), "puis le sien est donné")
	-- Départ pendant une lecture, puis retour : rien de bloqué, rien en double.
	gift(8105, "G-5")
	DSS.delay = 3
	advance(POLL + 6)
	leave(eve)
	DSS.delay = 0.1
	advance(10)
	local back = join("Eve", nil, 8105)
	advance(POLL + 30)
	fixed(given(back, "G-5") and #queueOf(8105) == 0, true, "départ en cours de lecture : donné au retour")
	-- (R6) Un cadeau en erreur ne retient pas les autres : donnés, sauvegardés, retirés de la DataStore ; lui reste gardé.
	local bad = nil
	for key, offer in sharedModule("Config/Monetization").Gifts.ByKey do
		if offer.Kind == "Pass" and (bad == nil or key < bad) then
			bad = key
		end
	end
	MS.Gift.problem = function(player, data, offer)
		if offer.Key == bad then
			error("boom d'une seule offre")
		end
		return realProblem(player, data, offer)
	end
	if ON then
		DSS.data.GiftInbox["Player_8190"] = {
			{ Id = "R-1", Key = bad, From = 1, FromName = "Zed", At = 3 },
			{ Id = "R-2", Key = "Cash10", From = 1, FromName = "Zed", At = 4 },
		}
		local rex = join("Rex", newProfile8(), 8190)
		advance(POLL * 2 + 15)
		check(given(rex, "R-2") and #queueOf(8190) == 0, `le bon cadeau est donné et retiré de la DataStore ({#queueOf(8190)} en file)`)
		check(not given(rex, "R-1") and dataOf(rex).Monetization.GiftInbox["R-1"] ~= nil, "le cadeau en erreur reste dans le profil")
		advance(5)
		leave(rex)
		advance(2)
		local saved = SAVED["Player_8190"]
		local text = if saved then saved else nil
		check(text ~= nil, "profil sauvegardé")
		rex = join("Rex", nil, 8190)
		advance(POLL + 10)
		check(given(rex, "R-2") and dataOf(rex).Monetization.GiftInbox["R-1"] ~= nil, "au retour : R-2 toujours noté donné, R-1 toujours gardé")
		local cashNow = dataOf(rex).Cash
		MS.Gift.problem = realProblem
		advance(POLL * 2 + 15)
		check(given(rex, "R-1") and dataOf(rex).Cash == cashNow, "l'erreur passe : R-1 donné, R-2 pas redonné")

		-- Erreur hors d'un cadeau (sauvegarde) : ni témoin bloqué, ni boucle arrêtée.
		local DS = serverModule("DataService")
		local realAsync, realSave = DS.SaveAsync, DS.Save
		DS.SaveAsync = function(player, ...)
			if player == rex then
				error("boom de la sauvegarde")
			end
			return realAsync(player, ...)
		end
		gift(8190, "R-3")
		advance(POLL + 10)
		check(#queueOf(8190) == 1, "sauvegarde en erreur : le cadeau reste dans la DataStore")
		DS.SaveAsync = realAsync
		advance(POLL * 2 + 15)
		check(given(rex, "R-3") and #queueOf(8190) == 0, "puis retiré : le passage suivant a eu lieu")
		DS.Save = function(player, ...)
			if player == rex then
				error("boom de la sauvegarde")
			end
			return realSave(player, ...)
		end
		dataOf(rex).Monetization.GiftInbox["R-4"] = { Key = "Cash10", From = 1, FromName = "Zed", At = 5, Tries = 0 }
		advance(POLL + 10)
		check(given(rex, "R-4"), "R-4 donné, sa sauvegarde lève une erreur")
		DS.Save = realSave
		gift(8190, "R-5")
		advance(POLL * 2 + 15)
		check(given(rex, "R-5"), "la relecture continue pour tout le monde")
		leave(rex)
	end
	MS.Gift.problem = realProblem
	-- Coupé : l'erreur remonte et arrête la boucle, une seule fois (attendue ici, retirée du compte du harnais).
	local raised = FAILS - checkFails - taskErrors
	FAILS -= raised
	fixed(raised == 0, raised == 1, `erreurs qui remontent jusqu'à la tâche : {raised}`)
	leave(dan)
	leave(back)
end

---------------------------------------------------------------- quête « gagner de l'argent » (mesure seulement, voir le rapport)
section(`quête EarnCash : objectif avant la réponse de Roblox ({CA_PASS})`)
do
	local double = sharedModule("Config/Monetization").PassByKey.DoubleCash
	local function goal(id, cached)
		local data = newProfile8()
		addItem(data, "x1", "Z1_Brocoli", 1, 1)
		data.Monetization.Passes = if cached then { DoubleCash = true } else {}
		MARKET.owns[id] = { [double.Id] = true }
		local p = join("P" .. id, data, id)
		advance(1.5)
		local entry = entryOf(p, "EarnCash")
		local value = if entry then entry.Goal else nil
		local later = DisplayService.GetGlobalMultiplier(p)
		leave(p)
		return value, later
	end
	for _, cached in { true, false } do
		local found, mult
		for i = 1, 25 do
			found, mult = goal(8200 + i + (if cached then 100 else 0), cached)
			if found then
				break
			end
		end
		print(`  mesure : ×2 Cash {if cached then "déjà connu du profil" else "acheté hors du jeu, jamais vu"} : objectif {tostring(found)}, multiplicateur ensuite {tostring(mult)}`)
	end
end

summary(`don {CA_PASS}`)
