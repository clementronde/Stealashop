--!nocheck
-- Banc quetesplus, partie « main » : Features.QuestsPlus allumé. Attentes en littéraux.
advance(82000) -- minuit UTC à 86 400 s
forceFeatures()
startServer()
questTest("days 100")
addStores(1, 2)
addStores(2, 2)
addStores(3, 2)

section("Config")
do
	local lots = { ["Cash/10"] = true, ["Cash/5"] = true, ["Box/2"] = true, ["Box/Top"] = true, ["Boost/10"] = true, ["Boost/2"] = true, ["Potion/Money"] = true }
	local ids = {}
	for _, list in { Quests.List, Quests.PlusList } do
		for _, quest in list do
			check(ids[quest.Id] == nil and Quests.ById[quest.Id] == quest and GENRE[quest.Id] ~= nil, `{quest.Id} : Id unique et connu`)
			ids[quest.Id] = true
			local words = 0
			for _ in string.gmatch(string.format(quest.Text, "3"), "%S+") do
				words += 1
			end
			check(words <= 8, `{quest.Id} : {words} mots`)
			local r = quest.Reward
			check(lots[`{r.Kind}/{r.Minutes or r.Rank or r.Potion}`], `{quest.Id} : lot déjà donné par les quêtes`)
			check(quest.Event == "Treadmill" or quest.Event == "EarnCash" or quest.Goal <= 5, `{quest.Id} : objectif lisible par un ancien serveur`)
		end
	end
	check(#Quests.List == 6 and #Quests.PlusList == 10, "6 quêtes d'avant, 10 en plus")
	check(Quests.Bonus.Kind == "Cash" and (Quests.Bonus.Minutes == 10 or Quests.Bonus.Minutes == 5), "bonus : 10 ou 5 min de revenus")
	check(Quests.SwapSeconds >= 120 and Quests.CollectSeconds >= 30, "remplacement toutes les quelques minutes ; ramassages espacés")
end

-- Bonus attendu pour un joueur sans revenu (50 $ par minute au moins), selon les minutes de Config.
local BONUS = ({ [10] = 500, [5] = 250 })[Quests.Bonus.Minutes] or 0
local BONUS_TEXT = ({ [10] = "All quests done! +$500 cash!", [5] = "All quests done! +$250 cash!" })[Quests.Bonus.Minutes]

section("tirage : débutant seul")
local ada = join("Ada", profile(0), 9001)
advance(1.5)
do
	local seen, bad = draws(ada, 800)
	check(bad == 0, `3 quêtes de 3 genres à chaque tirage ({bad} faute(s))`)
	check(sorted(seen) == "BreakWindow CleanHeist EarnCash Heist HitTruck OpenBoxes Treadmill TreadmillLong", `débutant seul : {sorted(seen)}`)
	FORCE.TruckEvent = false
	seen = draws(ada, 400)
	check(seen.HitTruck == nil, "camion éteint : pas de quête du camion")
	FORCE.TruckEvent = nil
end

section("tirage : zone et magasins")
do
	dataOf(ada).BestHeistZone = 1
	local seen = draws(ada, 400)
	check(seen.BestZone == nil and seen.BreakBest == nil and seen.NewStore == nil, "zone 1, 2 magasins : ni meilleure zone, ni 3 magasins différents")
	dataOf(ada).BestHeistZone = 2
	seen = draws(ada, 600)
	check(seen.BestZone and seen.BreakBest and seen.NewStore and seen.RareItem == nil, "zone 2 : meilleure zone et 3 magasins, pas encore d'objet Peu commun")
	dataOf(ada).BestHeistZone = 3
	seen = draws(ada, 600)
	check(seen.RareItem ~= nil and seen.Collect == nil, "zone 3 : objet Peu commun ; rien d'exposé : pas de « Collect »")
	dataOf(ada).BestHeistZone = nil
	seen = draws(ada, 400)
	check(seen.BestZone == nil and seen.RareItem == nil, "record de zone absent du profil : comme zone 0")
end

section("tirage : ce que le joueur peut faire")
do
	-- Zone 3 au record (objet ramassé), panneaux : 3 000 de Speed en zone 2, 300 000 en zone 3.
	dataOf(ada).BestHeistZone = 3
	able(dataOf(ada), 299999)
	local seen = draws(ada, 600)
	check(seen.RareItem == nil and seen.BestZone ~= nil and seen.BreakBest ~= nil, "Speed sous le panneau de la zone 3 : comme zone 2")
	local zone, wrong = nil, 0
	for _ = 1, 300 do
		dataOf(ada).Quests.Day = 0
		QuestService.GetState(ada)
		for _, entry in dataOf(ada).Quests.List do
			zone = entry.Zone or zone
			wrong += if entry.Zone == nil or entry.Zone == 2 then 0 else 1
		end
	end
	check(zone == 2 and wrong == 0, "zone figée au tirage : 2")
	able(dataOf(ada), 2999)
	seen = draws(ada, 500)
	check(seen.RareItem == nil and seen.BestZone == nil and seen.BreakBest == nil and seen.NewStore == nil, "Speed sous le panneau de la zone 2 : comme zone 1")
	able(dataOf(ada), 1e30, "Fists")
	seen = draws(ada, 500)
	check(seen.RareItem == nil and seen.BestZone == nil and seen.BreakBest == nil, "poings : aucune zone au-dessus de la 1")
	able(dataOf(ada))
end

section("tirage : autres joueurs")
local bob = join("Bob", profile(3, 2), 9002)
local cal = join("Cal", profile(3, 2), 9003)
local dan = join("Dan", profile(3, 2), 9004)
advance(1.5)
do
	local seen, bad = draws(bob, 2500)
	check(bad == 0 and sorted(seen) == "BestZone BreakBest BreakWindow CleanHeist Collect EarnCash Heist HitPlayer HitTruck NewStore OpenBoxes RareItem StealPlayer TeamBreak Treadmill TreadmillLong", `zone 3, 3 autres joueurs : les 16 ({sorted(seen)})`)
	FORCE.BatFreePvP = false
	seen = draws(bob, 500)
	check(seen.HitPlayer == nil and seen.TeamBreak ~= nil, "PvP libre éteint : pas de « Hit »")
	FORCE.BatFreePvP = nil
	PROTECTED[cal], SHIELDED[dan] = true, true
	seen = draws(bob, 600)
	-- reste Ada, sans objet exposé
	check(seen.HitPlayer == nil and seen.StealPlayer == nil and seen.TeamBreak ~= nil, "un seul joueur visable, sans objet : ni « Hit 2 », ni vol")
	TUTORIAL_ACTIVE[ada] = true
	seen = draws(bob, 600)
	check(seen.HitPlayer == nil and seen.StealPlayer == nil and seen.TeamBreak == nil, "les autres dans le tuto ou protégés : aucune quête de joueur")
	BOT_PLOT = MAP
	seen = draws(bob, 600)
	check(seen.StealPlayer ~= nil and seen.HitPlayer == nil and seen.TeamBreak == nil, "boutique du bot : vol possible, le reste non")
	BOT_PLOT = nil
	TUTORIAL_ACTIVE[ada], PROTECTED[cal], SHIELDED[dan] = nil, nil, nil
	local auto = DisplayService.HasAutoCollect
	DisplayService.HasAutoCollect = function() return true end
	seen = draws(bob, 500)
	check(seen.Collect == nil, "encaissement automatique : pas de « Collect »")
	DisplayService.HasAutoCollect = auto
	leave(cal)
	leave(dan)
	seen = draws(bob, 600)
	check(seen.HitPlayer == nil and seen.StealPlayer == nil, "joueurs partis : plus comptés")
	cal = join("Cal", profile(3, 2), 9013)
	dan = join("Dan", profile(3, 2), 9014)
	advance(1.5)
end

section("format du profil")
do
	local ok, plusSeen = true, 0
	local old = { Heist = true, OpenBoxes = true, EarnCash = true, Treadmill = true, StealPlayer = true, BreakWindow = true }
	for _ = 1, 600 do
		dataOf(bob).Quests.Day = 0
		QuestService.GetState(bob)
		local used = {}
		for _, entry in dataOf(bob).Quests.List do
			if not old[entry.Id] or used[entry.Id] or (entry.Plus == "TreadmillLong") ~= (entry.Plus ~= nil and entry.Id == "Treadmill") or entry.Id == entry.Plus then
				ok = false
			end
			used[entry.Id] = true
			plusSeen += if entry.Plus then 1 else 0
		end
	end
	check(ok and plusSeen > 300, `chaque quête a un Id que l'ancien code connaît, jamais deux fois ({plusSeen} quêtes en plus vues)`)
	local plus = dataOf(bob).Quests.Plus
	check(plus.Day == 100 and plus.Bonus == 0, "suivi du jour créé, bonus dû")
end

section("progression : braquages")
do
	setPlus(ada, { "BestZone", "NewStore", "CleanHeist" }, nil, 2)
	check(ada:GetAttribute("Quest1") == "BestZone" and ada:GetAttribute("Quest3Goal") == 2, "attributs : la vraie quête")
	bring(ada, "STORE_Z1_1")
	check(progress(ada, 1) == 0 and progress(ada, 2) == 1 and progress(ada, 3) == 1, "magasin de zone 1 : pas la meilleure zone")
	bring(ada, "STORE_Z1_1")
	check(progress(ada, 2) == 1 and progress(ada, 3) == 2, "même magasin : compté une fois dans « différents »")
	bring(ada, "STORE_Z2_1")
	check(progress(ada, 1) == 1 and progress(ada, 2) == 2, "zone 2 : meilleure zone")
	ORIGINS.Truck_1 = { zone = 6, event = true }
	bring(ada, "Truck_1")
	bring(ada, "Inconnu")
	bring(ada, nil)
	check(progress(ada, 1) == 1 and progress(ada, 2) == 2, "camion, fourgon ou origine inconnue : pas un magasin")
	-- La zone monte après le tirage : celle du tirage compte toujours.
	dataOf(ada).BestHeistZone = 3
	bring(ada, "STORE_Z2_2")
	check(progress(ada, 1) == 2, "record passé à 3 après le tirage : la zone 2 compte encore")
	dataOf(ada).BestHeistZone = 2
end

section("échange entre amis")
do
	setPlus(ada, { "BestZone", "NewStore", "CleanHeist" }, nil, 2)
	setPlus(bob, { "Heist" })
	-- Bob sort l'objet, Ada le frappe, le ramasse et le range.
	local payload = { Kind = "NPCItem", StoreId = "STORE_Z2_1", ItemId = "Z1_Brocoli" }
	CarryService.Give(bob, payload); flush()
	bring(ada, "STORE_Z2_1", payload)
	check(progress(ada, 1) == 0 and progress(ada, 2) == 0 and progress(ada, 3) == 0, "objet pris à un autre porteur : rien pour les trois quêtes")
	setPlus(ada, { "Heist" })
	bring(ada, "STORE_Z2_1", payload)
	check(progress(ada, 1) == 1, "la quête « Rob 3 stores » d'avant ne change pas")
	-- Ada reprend son propre objet, passé par les mains de Bob : il est à elle.
	setPlus(ada, { "BestZone", "NewStore", "CleanHeist" }, nil, 2)
	local mine = { Kind = "NPCItem", StoreId = "STORE_Z2_1", ItemId = "Z1_Brocoli" }
	CarryService.Give(ada, mine); flush()
	CarryService.Give(bob, mine); flush()
	bring(ada, "STORE_Z2_1", mine)
	check(progress(ada, 1) == 1 and progress(ada, 2) == 1 and progress(ada, 3) == 1, "premier porteur, perdu puis repris : compte")
end

section("sans être attrapé")
do
	setPlus(ada, { "CleanHeist", "Heist" })
	bring(ada, "STORE_Z1_1")
	fireList(CAUGHT, ada, 1, false, false)
	check(progress(ada, 1) == 0 and progress(ada, 2) == 1 and ada:GetAttribute("Quest1Progress") == 0, "attrapé : repart de 0, le reste garde")
	-- Attrapé avec l'objet, quête à 0 : l'objet repris au sol ne compte pas, le suivant oui.
	local payload = { Kind = "NPCItem", StoreId = "STORE_Z1_1", ItemId = "Z1_Brocoli" }
	CarryService.Give(ada, payload); flush()
	fireList(CAUGHT, ada, 1, false, true)
	bring(ada, "STORE_Z1_1", payload)
	check(progress(ada, 1) == 0 and progress(ada, 2) == 2, "objet porté pendant la capture, repris puis rangé : ne compte pas")
	bring(ada, "STORE_Z1_1")
	bring(ada, "STORE_Z1_2")
	fireList(CAUGHT, ada, 1, false, true)
	check(progress(ada, 1) == 2, "déjà finie : une capture ne la défait pas")
end

section("progression : colis, argent, tapis, camion")
do
	setPlus(ada, { "RareItem", "Collect", "HitTruck" })
	local byRarity = {}
	for _, def in Items.List do
		byRarity[def.Rarity] = byRarity[def.Rarity] or def.Id
	end
	CarryService.Give(ada, { Kind = "NPCItem", StoreId = "STORE_Z1_1", ItemId = byRarity.Common }); flush()
	check(progress(ada, 1) == 0, "objet Commun : ne compte pas")
	local payload = { Kind = "NPCItem", StoreId = "STORE_Z1_1", ItemId = byRarity.Uncommon }
	CarryService.Give(ada, payload); flush()
	CarryService.Give(ada, payload); flush()
	check(progress(ada, 1) == 1, "objet Peu commun : une fois, même repris au sol")
	CarryService.Give(ada, { Kind = "NPCItem", StoreId = "STORE_Z1_1", ItemId = byRarity.Epic }); flush()
	check(progress(ada, 1) == 2, "Épique : « ou mieux »")
	local truck = make("Model", { Name = "EventTruck" }, MAP)
	addTag(truck, "EventTruck")
	fireList(HITS, ada, "Tower", "Event", make("Model", { Name = "Tower" }, MAP), 5)
	fireList(HITS, ada, "STORE_Z1_1", "NPC", STORES.STORE_Z1_1, 5)
	check(progress(ada, 3) == 0, "tour et vitrine : pas le camion")
	fireList(HITS, ada, "EventTruck_1", "Event", truck, 5)
	check(progress(ada, 3) == 1, "coup sur le camion : fini")
	check(dataOf(ada).Quests.List[3].Goal == 1, "camion : un seul coup suffit")
	setPlus(bob, { "Collect", "TreadmillLong" })
	advance(5)
	local before = progress(bob, 1)
	DisplayService.AddOfflineEarnings(bob, 100); flush()
	DisplayService.CashOut(bob); flush()
	check(before == 0 and progress(bob, 1) == 0, "gains hors ligne et caisse vidée par le jeu : pas un ramassage")
	-- Plaques : 5 ramassages d'affilée ne finissent pas la quête (une fois par minute au plus).
	local function pads()
		for _ = 1, 5 do
			fireList(CASHOUT, bob, 10, "Pad")
			advance(1.2)
		end
	end
	pads()
	check(progress(bob, 1) == 1, `5 plaques en 6 s : 1/5 ({progress(bob, 1)})`)
	advance(60)
	pads()
	check(progress(bob, 1) == 2, "une minute après : 2/5")
	TRAINING[bob] = true
	advance(4.2)
	TRAINING[bob] = nil
	check(progress(bob, 2) >= 3 and progress(bob, 2) <= 5, `tapis : secondes comptées ({progress(bob, 2)})`)
end

section("progression : autres joueurs, une fois par joueur et par jour")
do
	setPlus(ada, { "HitPlayer", "BreakBest", "TeamBreak" })
	for _ = 1, 3 do
		fireList(BAT, ada, bob, "Free")
	end
	check(progress(ada, 1) == 1, "Bob frappé 3 fois : 1/2")
	fireList(BAT, bob, ada, "Free")
	fireList(BAT, ada, cal, "Box")
	check(progress(ada, 1) == 2, "Cal : 2/2")
	-- Le jour suivant, Bob compte de nouveau.
	questTest("days 1")
	setPlus(ada, { "HitPlayer", "StealPlayer" }, { 3, 3 })
	fireList(BAT, ada, bob, "Free")
	check(progress(ada, 1) == 1, "jour suivant : Bob compte de nouveau")
	fireList(PVP_ENDED, ada, bob, "Z1_Brocoli", "Stolen", "Stowed")
	fireList(PVP_ENDED, ada, bob, "Z1_Brocoli", "Stolen", "Stowed")
	fireList(PVP_ENDED, ada, cal, "Z1_Brocoli", "Returned", "Caught")
	check(progress(ada, 2) == 1, "deux vols à Bob : 1")
	fireList(PVP_ENDED, ada, cal, "Z1_Brocoli", "Stolen", "Stowed")
	check(progress(ada, 2) == 2, "vol à Cal : 2")

	setPlus(ada, { "BreakBest", "TeamBreak" }, nil, 2)
	setPlus(bob, { "TeamBreak" })
	local function hit(player, id) fireList(HITS, player, id, "NPC", STORES[id], 1) end
	local function broken(player, id) fireList(BROKEN, { Kind = "NPC", Breaker = player, WindowId = id, Model = STORES[id] }) end
	hit(ada, "STORE_Z1_1")
	broken(ada, "STORE_Z1_1")
	check(progress(ada, 1) == 0 and progress(ada, 2) == 0, "vitrine de zone 1 cassée seule : rien")
	hit(bob, "STORE_Z2_1")
	advance(61)
	hit(ada, "STORE_Z2_1")
	broken(ada, "STORE_Z2_1")
	check(progress(ada, 1) == 1 and progress(ada, 2) == 0 and progress(bob, 1) == 0, "zone 2 : 1 ; coup de Bob trop ancien (61 s) : pas à deux")
	hit(bob, "STORE_Z2_1")
	broken(bob, "STORE_Z2_1")
	check(progress(ada, 2) == 0, "les coups d'une vitrine déjà cassée ne comptent plus")
	hit(bob, "STORE_Z2_1")
	hit(ada, "STORE_Z2_1")
	broken(ada, "STORE_Z2_1")
	check(progress(ada, 2) == 1 and progress(bob, 1) == 1, "cassée à deux : comptée pour les deux")
end

section("bonus")
local minimum = 50 -- Rewards.MinCashPerMinute
local function finish(player)
	for _, entry in dataOf(player).Quests.List do
		entry.Progress = entry.Goal
	end
end
do
	setPlus(ada, { "HitPlayer", "Collect", "EarnCash" }, { 2, 5, 1000000 }) -- 10 min, 5 min, boost
	finish(ada)
	local cash = dataOf(ada).Cash
	claimQuest(ada, 1)
	claimQuest(ada, 2)
	check(dataOf(ada).Cash == cash + 15 * minimum and #notifies(ada, "All quests done!") == 0, "2 réclamées sur 3 : pas de bonus")
	claimQuest(ada, 3)
	check(dataOf(ada).Cash == cash + 750 + BONUS, `3e réclamée : le bonus en plus ({dataOf(ada).Cash - cash - 750})`)
	local list = notifies(ada, "All quests done!")
	check(#list == 1 and list[1].args[1] == BONUS_TEXT and list[1].args[2] == "Info", `message : « {list[1] and list[1].args[1]} »`)
	check(dataOf(ada).Quests.Plus.Bonus > 0, "bonus noté dans le profil")
	local sku = 0
	for _, e in telemetryOf(ada, "QuestReward") do
		sku += if e.sku == "Quest_Bonus" and e.amount == BONUS then 1 else 0
	end
	check(sku == 1, "télémétrie : Quest_Bonus une fois")
	for slot = 1, 3 do
		claimQuest(ada, slot)
	end
	advance(15)
	check(dataOf(ada).Cash == cash + 750 + BONUS, "clics en plus : rien")
	-- Le même jour tiré de nouveau (horloge en désaccord) : pas de 2e bonus.
	dataOf(ada).Quests.Day = 0
	QuestService.GetState(ada)
	check(dataOf(ada).Quests.Plus.Bonus > 0, "même jour tiré de nouveau : bonus toujours noté")
	finish(ada)
	for slot = 1, 3 do
		claimQuest(ada, slot)
	end
	check(#notifies(ada, "All quests done!") == 1, "un seul bonus par jour")
	-- Départ et retour.
	local saved = dataOf(ada)
	leave(ada)
	ada = join("Ada", saved, 9001)
	advance(15)
	check(#notifies(ada, "All quests done!") == 0, "reconnexion : pas de 2e bonus")
end

section("bonus : don en erreur")
do
	questTest("days 1")
	setPlus(ada, { "HitPlayer", "Collect", "BestZone" })
	finish(ada)
	claimQuest(ada, 1)
	claimQuest(ada, 2)
	local grant = requireModule(SERVICES:FindFirstChild("Prize"):FindFirstChild("Grant"), "server")
	local give, calls = grant.Give, 0
	grant.Give = function(...)
		calls += 1
		if calls == 2 then
			error("panne du banc")
		end
		return give(...)
	end
	local cash = dataOf(ada).Cash
	claimQuest(ada, 3)
	check(dataOf(ada).Cash == cash + 10 * minimum and dataOf(ada).Quests.Plus.Bonus == 0, "erreur, rien donné : quête payée, bonus toujours dû")
	grant.Give = give
	local saved = dataOf(ada)
	leave(ada)
	ada = join("Ada", saved, 9001)
	advance(5)
	cash = dataOf(ada).Cash
	advance(10)
	check(dataOf(ada).Cash == cash + BONUS and #notifies(ada, "All quests done!") == 1, "session suivante : donné une fois")
	advance(30)
	check(dataOf(ada).Cash == cash + BONUS, "et une seule")
	-- Erreur après le versement : noté.
	questTest("days 1")
	setPlus(ada, { "HitPlayer", "Collect", "BestZone" })
	finish(ada)
	claimQuest(ada, 1)
	claimQuest(ada, 2)
	calls = 0
	grant.Give = function(...)
		calls += 1
		if calls == 2 then
			give(...)
			error("panne du banc")
		end
		return give(...)
	end
	cash = dataOf(ada).Cash
	claimQuest(ada, 3)
	grant.Give = give
	check(dataOf(ada).Cash == cash + 500 + BONUS and dataOf(ada).Quests.Plus.Bonus > 0, "erreur après le versement : noté, jamais redonné")
end

section("RESET puis RESTORE")
do
	-- AdminService remplace le contenu du profil au départ du joueur : copie d'abord, profil neuf, puis la copie rendue.
	questTest("days 1")
	setPlus(ada, { "HitPlayer", "Collect", "BestZone" })
	finish(ada)
	for slot = 1, 3 do
		claimQuest(ada, slot)
	end
	local backup = copyOf(dataOf(ada))
	check(backup.Quests.Plus.Bonus > 0, "bonus donné avant le RESET")
	leave(ada)
	SAVED.Player_9001 = nil -- le profil remplacé, pas celui de la fausse DataStore
	ada = join("Ada", profile(0), 9001)
	advance(15)
	local quests = dataOf(ada).Quests
	check(#quests.List == 3 and quests.Plus.Bonus == 0 and quests.List[1].Claimed == 0 and #notifies(ada, "All quests done!") == 0, "RESET : trois quêtes neuves, pas de bonus sans les finir")
	leave(ada)
	SAVED.Player_9001 = nil -- le profil remplacé, pas celui de la fausse DataStore
	ada = join("Ada", copyOf(backup), 9001)
	local cash = dataOf(ada).Cash
	advance(15)
	for slot = 1, 3 do
		claimQuest(ada, slot)
	end
	check(cash == backup.Cash and dataOf(ada).Cash == cash and dataOf(ada).Quests.List[3].Claimed > 0 and #notifies(ada, "All quests done!") == 0, "RESTORE : quêtes et bonus toujours notés, rien de plus")
end

section("aller-retour autour de minuit, MoneyFixes2212 coupé")
do
	-- QuestsPlus allumé seul : J+1, J, J+1. Aucun bonus, à aucun passage ; allumés ensemble : un seul.
	local function trip()
		local day = dataOf(ada).Quests.Day
		local given = #notifies(ada, "All quests done!")
		for _, ahead in { true, false, true } do
			local quests = dataOf(ada).Quests
			-- Vu d'un serveur au jour `day`, la liste vient d'être finie au jour d'après (ahead), ou l'horloge le rattrape.
			if ahead then
				quests.Day = day + 1
				if quests.Plus then
					quests.Plus.Day = day + 1
				end
			end
			advance(1.2)
			finish(ada)
			for slot = 1, 3 do
				claimQuest(ada, slot)
			end
		end
		return #notifies(ada, "All quests done!") - given
	end
	questTest("days 1")
	FORCE.MoneyFixes2212 = false
	dataOf(ada).Quests.Day = 0
	advance(1.2)
	local plus = false
	for _, entry in dataOf(ada).Quests.List do
		plus = plus or entry.Plus ~= nil
	end
	check(not plus, "MoneyFixes2212 coupé : tirage d'avant")
	check(trip() == 0, "MoneyFixes2212 coupé : aucun bonus")
	FORCE.MoneyFixes2212 = nil
	questTest("days 3")
	check(trip() == 1, "les deux allumés : un seul bonus")
end

section("quête devenue impossible")
do
	setPlus(ada, { "Heist", "HitPlayer", "EarnCash" }, { 3, 2, 1000 })
	local function away(value)
		for _, other in Players:GetPlayers() do
			PROTECTED[other] = value
		end
	end
	advance(200)
	check(dataOf(ada).Quests.List[2].Plus == "HitPlayer", "des joueurs présents : la quête reste")
	away(true)
	dataOf(ada).Quests.List[2].Progress = 1
	advance(200)
	check(dataOf(ada).Quests.List[2].Plus == "HitPlayer", "commencée : jamais remplacée")
	dataOf(ada).Quests.List[2].Progress = 0
	advance(200)
	local list = dataOf(ada).Quests.List
	local new = QuestService.GetState(ada).List[2].Id
	check(#list == 3 and GENRE[new] ~= "joueur" and GENRE[new] ~= "vol" and GENRE[new] ~= "argent", `encore à 0, serveur vide : remplacée à sa place par un autre genre ({new})`)
	check(list[1].Id == "Heist" and list[3].Id == "EarnCash" and list[2].Id ~= "Heist" and list[2].Id ~= "EarnCash" and ada:GetAttribute("Quest2") == new, "les deux autres intactes, écran à jour")
	-- Au plus une fois par SwapSeconds.
	setPlus(ada, { "Heist", "HitPlayer", "EarnCash" }, { 3, 2, 1000 })
	local changed = 0
	for _ = 1, 170 do
		advance(1)
		if dataOf(ada).Quests.List[2].Plus ~= "HitPlayer" then
			changed += 1
			dataOf(ada).Quests.List[2] = { Id = "OpenBoxes", Plus = "HitPlayer", Progress = 0, Goal = 2, Claimed = 0 }
		end
	end
	check(changed <= 1, `au plus un remplacement en 170 s ({changed})`)
	-- Tirage d'avant : gardé tel quel.
	dataOf(ada).Quests.List = { { Id = "StealPlayer", Progress = 0, Goal = 1, Claimed = 0 } }
	dataOf(ada).Quests.Plus = nil
	advance(200)
	check(dataOf(ada).Quests.List[1].Id == "StealPlayer", "quête d'un ancien tirage : jamais remplacée")
	away(nil)
end

section("minuit UTC")
do
	questTest("days 3") -- l'aller-retour l'a laissée au jour d'après
	setPlus(ada, { "HitPlayer", "CleanHeist", "HitTruck" })
	fireList(BAT, ada, bob, "Free")
	finish(ada)
	claimQuest(ada, 1)
	local given = #notifies(ada, "All quests done!")
	local day = dataOf(ada).Quests.Day
	local left = 86400 - (math.floor(now()) % 86400)
	check(now() < 86400 and left > 5, "aucun minuit avant celui-ci")
	advance(left - 5, 1)
	check(dataOf(ada).Quests.Day == day and dataOf(ada).Quests.List[1].Claimed > 0, "5 s avant : mêmes quêtes")
	advance(8, 0.5)
	local quests = dataOf(ada).Quests
	check(quests.Day == day + 1 and #quests.List == 3 and progress(ada, 1) == 0, "après : 3 nouvelles quêtes à 0")
	check(quests.Plus.Day == day + 1 and quests.Plus.Bonus == 0 and next(quests.Plus.Seen) == nil, "suivi du jour remis à zéro")
	check(#notifies(ada, "All quests done!") == given, "quêtes finies mais pas réclamées : pas de bonus")
	-- MoneyFixes2212 : profil déjà au jour suivant (serveur en avance).
	FORCE.MoneyFixes2212 = true
	setPlus(ada, { "HitPlayer", "CleanHeist", "HitTruck" })
	quests.Day += 1
	quests.Plus.Day += 1
	local list = quests.List
	advance(2.5)
	fireList(BAT, ada, bob, "Free")
	check(quests.List == list and progress(ada, 1) == 1 and quests.Plus.Day == day + 2 and quests.Plus.Bonus == 0, "serveur en retard : quêtes, bonus et suivi gardés")
	FORCE.MoneyFixes2212 = nil
end

section("ancien profil")
do
	local day = dataOf(bob).Quests.Day
	local data = profile(1)
	data.Quests = { Day = day, List = {
		{ Id = "Heist", Progress = 2, Goal = 3, Claimed = 0 },
		{ Id = "OpenBoxes", Progress = 3, Goal = 3, Claimed = 12345 },
		{ Id = "Treadmill", Progress = 180, Goal = 180, Claimed = 12345 },
	} }
	local eve = join("Eve", data, 9005)
	advance(1.5)
	check(table.concat(idsOf(eve), " ") == "Heist OpenBoxes Treadmill" and eve:GetAttribute("Quest1Progress") == 2, "ses quêtes en cours sont gardées")
	fireList(STOWED, eve, "e1", "Z1_Brocoli", "STORE_Z1_1")
	local cash = dataOf(eve).Cash
	claimQuest(eve, 1)
	advance(15)
	check(dataOf(eve).Cash == cash + 10 * minimum and #notifies(eve, "All quests done!") == 0, "finie et payée ; tirage d'avant : pas de bonus")
	for _, bad in { "abîmé", { Day = day }, { Day = day, Bonus = "x", Seen = 3 }, { Day = 0 / 0, Seen = {} } } do
		dataOf(eve).Quests.Plus = bad
		fireList(PVP_ENDED, eve, bob, "Z1_Brocoli", "Stolen", "Stowed")
		advance(1.1)
	end
	dataOf(eve).Quests.List = { { Id = "Heist", Plus = "Disparue", Progress = 1, Goal = 3, Claimed = 0 }, { Id = "Nope", Progress = 0, Goal = 1, Claimed = 0 } }
	advance(1.1)
	check(eve:GetAttribute("Quest1") == "Heist" and #dataOf(eve).Quests.List == 1, "quête en plus retirée du jeu : celle qui la porte ; Id inconnu : retiré")
	check(not logHas("[QuestService] horloge", "WARN"), "suivi abîmé : aucune erreur")
end

section("écran")
do
	buildUi(ada)
	buildQuestUi(ada)
	startClient(ada)
	advance(0.5)
	setPlus(ada, { "NewStore", "TreadmillLong", "TeamBreak" })
	dataOf(ada).Quests.List[2].Progress = 90
	advance(1.1)
	click(QUI.questButtons[1])
	advance(0.4)
	local r1, r2, r3 = questRow(1), questRow(2), questRow(3)
	check(QUI.list:FindFirstChild("Quest_4") == nil and r1.frame.Visible and r2.frame.Visible and r3.frame.Visible, "3 lignes")
	check(r1.name.Text == "Rob 3 different stores" and r1.progress.Text == "0/3" and r1.reward.Text == "Rare box", `ligne 1 : « {r1.name.Text} » {r1.progress.Text}`)
	check(r2.name.Text == "Run 5:00 on the treadmill" and r2.progress.Text == "1:30/5:00", `ligne 2 : « {r2.name.Text} » {r2.progress.Text}`)
	check(r3.name.Text == "Break a store window with another player", `ligne 3 : « {r3.name.Text} »`)
	check(r1.icon.Image == "rbxassetid://700", "sans icône : l'image du modèle")
end
summary("main")
