--!nocheck
-- Banc l894, partie caisse (Cantin 14/12 : « s'il achète ×3, il faut qu'il voie les 3 animations de caisse à la suite. S'il
-- achète ×10, les 10 animations à la suite »). Features.CrateEachReveal posé par caisse.sh (CE_PASS) ; RobuxCrate allumé.
-- Revue « quelle régression passerait au vert ? » : un lot qui ne joue que la plus rare, une ouverture qui saute un objet ou
-- en rejoue un, un résumé « you got » laissé en bas, un lot qui part dans le désordre, un lot interrompu dont les objets
-- restants ne sont jamais annoncés, et, coupé, un comportement qui aurait changé.
local ON = CE_PASS == "on"
-- Prize/Weigh (Features.WeightAllBoxes) branché dans le faux arbre avant le premier don (MonetizationService le charge
-- une fois) : chaque objet d'un lot est pesé, comme en jeu.
do
	local prize = SERVICES:FindFirstChild("Prize") or folder(SERVICES, "Prize")
	if prize:FindFirstChild("Weigh") == nil then
		moduleScript(prize, "Weigh", "server/Services/Prize/Weigh.luau")
	end
end
advance(1000)
startServer()
local Mon = serverModule("MonetizationService")

local function startedFor(player, since)
	local list = {}
	for i = since + 1, #REMOTE_LOG do
		local e = REMOTE_LOG[i]
		if e.name == "RevealStarted" and e.args[1] == player then
			table.insert(list, { item = e.args[4], id = e.args[10], plan = e.args[11] })
		end
	end
	return list
end
local function endedSince(since)
	local n = 0
	for i = since + 1, #REMOTE_LOG do
		if REMOTE_LOG[i].name == "RevealEnded" then
			n += 1
		end
	end
	return n
end
local function crateMessages(player, since)
	local n = 0
	for i = since + 1, #REMOTE_LOG do
		local e = REMOTE_LOG[i]
		if e.name == "Notify" and e.to == player and type(e.args[1]) == "string" and string.find(e.args[1], "Exclusive Crate: you got", 1, true) then
			n += 1
		end
	end
	return n
end
local function exclusives(player)
	local bag = {}
	for _, entry in dataOf(player).Items do
		if type(entry) == "table" and type(entry.Id) == "string" and string.find(entry.Id, "^Exclusive_") then
			bag[entry.Id] = (bag[entry.Id] or 0) + 1
		end
	end
	return bag
end
local function bagOf(list)
	local bag = {}
	for _, x in list do
		bag[x.item] = (bag[x.item] or 0) + 1
	end
	return bag
end
local function sameBag(a, b)
	for k, v in a do
		if b[k] ~= v then
			return false
		end
	end
	for k, v in b do
		if a[k] ~= v then
			return false
		end
	end
	return true
end
-- Joue un lot jusqu'au bout : un RevealDone par ouverture reçue, dans l'ordre ; rend les ouvertures.
local function playLot(player, since, most)
	local seen = 0
	for _ = 1, most + 2 do
		advance(0.5)
		local list = startedFor(player, since)
		if #list <= seen then
			break
		end
		seen = #list
		fireAs(player, "RevealDone", list[#list].id)
	end
	advance(0.5)
	return startedFor(player, since)
end

section(`caisse ({CE_PASS}) : lots ×3 et ×10`)
for _, lot in { { Count = 3, Id = 8302, User = 71 }, { Count = 10, Id = 8303, User = 72 } } do
	local player = join(`Lot{lot.Count}`, newProfile8(), lot.User)
	advance(2)
	local mark = #REMOTE_LOG
	settle(receipt(player, lot.Id, `CE-{lot.Count}`), 10)
	local got = exclusives(player)
	local total = 0
	for _, n in got do
		total += n
	end
	check(total == lot.Count, `×{lot.Count} : {lot.Count} objets donnés (tirage inchangé ; {total})`)
	local reveals = playLot(player, mark, lot.Count)
	local ended = endedSince(mark)
	local messages = crateMessages(player, mark)
	if ON then
		check(#reveals == lot.Count, `×{lot.Count} : {lot.Count} ouvertures complètes, l'une après l'autre ({#reveals})`)
		check(ended == lot.Count, `×{lot.Count} : {lot.Count} RevealEnded, un par ouverture ({ended})`)
		check(sameBag(bagOf(reveals), got), `×{lot.Count} : chaque objet du don ouvert une fois, aucun en plus`)
		check(messages == 0, `×{lot.Count} : aucun résumé « you got » en bas ({messages})`)
		local distinct, plans = {}, true
		for _, r in reveals do
			distinct[r.id] = true
			plans = plans and type(r.plan) == "string"
		end
		local ids = 0
		for _ in distinct do
			ids += 1
		end
		check(ids == lot.Count and plans, `×{lot.Count} : une ouverture neuve à chaque caisse (RevealId distincts, un plan du serveur chacune)`)
		check(player:GetAttribute("RevealProtected") == nil, `×{lot.Count} : le joueur est rendu à la fin du lot`)
	else
		check(#reveals == 1, `coupé, ×{lot.Count} : une seule ouverture, comme avant ({#reveals})`)
		check(messages == lot.Count - 1, `coupé, ×{lot.Count} : les {lot.Count - 1} autres objets en message, comme avant ({messages})`)
		local rarest, order = nil, -1
		for id in got do
			local o = Rarities.ById[Items.ById[id].Rarity].Order
			if o > order then
				rarest, order = id, o
			end
		end
		check(#reveals == 1 and Items.ById[reveals[1].item] and Rarities.ById[Items.ById[reveals[1].item].Rarity].Order == order,
			`coupé, ×{lot.Count} : l'ouverture montre l'objet le plus rare du lot`)
	end
end

if ON then
	section("ordre du serveur : un lot connu joué dans son ordre (CrateChain.start)")
	local player = join("Ordre", newProfile8(), 73)
	advance(2)
	local mark = #REMOTE_LOG
	local lot = { "Exclusive_GoldenPlanet", "Exclusive_DiscoBall", "Exclusive_CrystalSkull", "Exclusive_DiscoBall" }
	local why = Mon.CrateChain.start(player, lot, nil, 1)
	check(why == nil, `lot lancé ({tostring(why)})`)
	local reveals = playLot(player, mark, #lot)
	local inOrder = #reveals == #lot
	for i, r in reveals do
		inOrder = inOrder and r.item == lot[i]
	end
	check(inOrder, `ouvertures dans l'ordre du don : Golden Planet, Disco Ball, Crystal Skull, Disco Ball (lu : {#reveals})`)
	check(crateMessages(player, mark) == 0, "aucun résumé « you got »")

	-- Relecture profonde (14/12) : départ, reçu rejoué, client muet, poids montrés.
	local function weightsBag(list)
		local bag = {}
		for _, x in list do
			local key = `{x.item}@{string.format("%.4f", x.weight or -1)}`
			bag[key] = (bag[key] or 0) + 1
		end
		return bag
	end
	local function savedPairs(entries)
		local list = {}
		for _, entry in entries or {} do
			if type(entry) == "table" and type(entry.Id) == "string" and string.find(entry.Id, "^Exclusive_") then
				table.insert(list, { item = entry.Id, weight = entry.Weight })
			end
		end
		return list
	end
	local function startedWeights(player, since)
		local list = {}
		for i = since + 1, #REMOTE_LOG do
			local e = REMOTE_LOG[i]
			if e.name == "RevealStarted" and e.args[1] == player then
				table.insert(list, { item = e.args[4], weight = e.args[7], id = e.args[10] })
			end
		end
		return list
	end
	local function notifiesTo(player, since)
		local n = 0
		for i = since + 1, #REMOTE_LOG do
			local e = REMOTE_LOG[i]
			if e.name == "Notify" and e.to == player then
				n += 1
			end
		end
		return n
	end

	section("(a) départ pendant la caisse 2 sur 10 : les 10 objets sauvegardés, aucun message ni ouverture après")
	local eve = join("Eve", newProfile8(), 75)
	advance(2)
	local markA = #REMOTE_LOG
	settle(receipt(eve, 8303, "CE-LEAVE"), 10)
	advance(0.5)
	local firstA = startedFor(eve, markA)
	fireAs(eve, "RevealDone", firstA[1].id)
	advance(0.5)
	check(#startedFor(eve, markA) == 2, "(a) la 2e caisse a commencé")
	local beforeLeave = #REMOTE_LOG
	leave(eve)
	advance(60)
	check(notifiesTo(eve, beforeLeave) == 0, `(a) aucun message au joueur parti ({notifiesTo(eve, beforeLeave)})`)
	check(#startedFor(eve, beforeLeave) == 0, "(a) aucune ouverture après le départ")
	local savedEve = SAVED["Player_75"]
	local savedCount = #savedPairs(savedEve and savedEve.Items)
	check(savedEve ~= nil and savedEve.Purchases["CE-LEAVE"] ~= nil and savedCount == 10, `(a) les 10 objets et le reçu dans la sauvegarde ({savedCount})`)

	section("(b) reçu rejoué pendant un lot : rien donné deux fois, le lot va au bout")
	local fay = join("Fay", newProfile8(), 76)
	advance(2)
	local markB = #REMOTE_LOG
	settle(receipt(fay, 8303, "CE-REPLAY"), 10)
	advance(0.5)
	local firstB = startedFor(fay, markB)
	fireAs(fay, "RevealDone", firstB[1].id)
	advance(0.5)
	local replay = receipt(fay, 8303, "CE-REPLAY")
	settle(replay, 10)
	local dB = replay.decision
	local totalB = 0
	for _, n in exclusives(fay) do
		totalB += n
	end
	check(totalB == 10 and string.find(tostring(dB), "PurchaseGranted", 1, true) ~= nil, `(b) reçu rejoué : PurchaseGranted, toujours 10 objets ({totalB}, {tostring(dB)})`)
	check(#startedFor(fay, markB) == 2, `(b) le reçu rejoué ne relance aucune ouverture ({#startedFor(fay, markB)})`)
	local allB = playLot(fay, markB, 10)
	check(#allB == 10 and crateMessages(fay, markB) == 0, `(b) le lot va au bout : 10 ouvertures, aucun résumé ({#allB})`)

	section("(c) client muet (jamais de RevealDone) : le plafond du serveur fait avancer le lot jusqu'au bout")
	local gus = join("Gus", newProfile8(), 77)
	advance(2)
	local markC = #REMOTE_LOG
	settle(receipt(gus, 8303, "CE-MUTE"), 10)
	for _ = 1, 12 do
		advance(40) -- au-delà de UnboxPlan.serverMaxSeconds d'une caisse
	end
	local allC = startedFor(gus, markC)
	check(#allC == 10, `(c) 10 ouvertures sans RevealDone ({#allC})`)
	check(crateMessages(gus, markC) == 0 and gus:GetAttribute("RevealProtected") == nil, "(c) aucun résumé, joueur rendu à la fin")

	section("(d) chaque ouverture montre le poids de l'objet sauvegardé")
	local hal = join("Hal", newProfile8(), 78)
	advance(2)
	local markD = #REMOTE_LOG
	settle(receipt(hal, 8303, "CE-WEIGHT"), 10)
	playLot(hal, markD, 10)
	local shownD = startedWeights(hal, markD)
	local storedD = savedPairs(dataOf(hal).Items)
	local weighted = true
	for _, x in storedD do
		weighted = weighted and type(x.weight) == "number" and x.weight > 0
	end
	if VERBOSE then
		for i, x in storedD do
			print("  stocké", x.item, tostring(x.weight), "montré", shownD[i] and shownD[i].item, shownD[i] and tostring(shownD[i].weight))
		end
	end
	check(#shownD == 10 and #storedD == 10 and weighted, `(d) 10 ouvertures, 10 objets pesés ({#shownD}, {#storedD})`)
	check(sameBag(weightsBag(shownD), weightsBag(storedD)), "(d) chaque RevealStarted montre le poids (args[7]) de l'objet sauvegardé")

	section("lot interrompu : mort pendant la 2e caisse, les objets restants ont leur message")
	local dan = join("Dan", newProfile8(), 74)
	advance(2)
	local mark2 = #REMOTE_LOG
	Mon.CrateChain.start(dan, { "Exclusive_DiscoBall", "Exclusive_GoldenRocket", "Exclusive_NeonJukebox" }, nil, 1)
	advance(0.5)
	local first = startedFor(dan, mark2)
	fireAs(dan, "RevealDone", first[1].id)
	advance(0.5)
	local second = startedFor(dan, mark2)
	check(#second == 2 and second[2].item == "Exclusive_GoldenRocket", "2e caisse lancée après le RevealDone de la 1re")
	local humanoid = dan.Character:FindFirstChildOfClass("Humanoid")
	humanoid.Died:Fire()
	advance(1)
	check(#startedFor(dan, mark2) == 2, "aucune 3e ouverture après la mort")
	check(crateMessages(dan, mark2) == 1, `la 3e caisse (Neon Jukebox) annoncée en message ({crateMessages(dan, mark2)})`)
end

summary(`l894 caisse {CE_PASS}`)
