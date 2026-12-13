--!nocheck
-- Banc l894, partie caisse (Cantin 14/12 : « s'il achète ×3, il faut qu'il voie les 3 animations de caisse à la suite. S'il
-- achète ×10, les 10 animations à la suite »). Features.CrateEachReveal posé par caisse.sh (CE_PASS) ; RobuxCrate allumé.
-- Revue « quelle régression passerait au vert ? » : un lot qui ne joue que la plus rare, une ouverture qui saute un objet ou
-- en rejoue un, un résumé « you got » laissé en bas, un lot qui part dans le désordre, un lot interrompu dont les objets
-- restants ne sont jamais annoncés, et, coupé, un comportement qui aurait changé.
local ON = CE_PASS == "on"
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
