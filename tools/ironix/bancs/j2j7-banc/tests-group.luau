--!nocheck
-- Banc j2j7, scénarios group et groupoff (11/12, Clément validé par Cantin) : vrais RewardService et GroupGiftService.
--   group     Features.GroupJoinGift et DailyJ2OGTitle allumés (avec DailyJ2J7, RewardsV2, HeistZoneReference) ;
--   groupoff  les deux coupés.
-- « Quelle régression passerait encore au vert ? » couvert ici : cadeau du groupe donné deux fois (deux vérifications,
-- reconnexion, quitter puis rejoindre le groupe, deux commandes à la suite), cadeau perdu (refus noté quand même,
-- groupe illisible pris pour « pas membre », tuto pas fini noté), message d'invitation répété ; titre OG perdu (pas noté,
-- pas sauvegardé, J2 refusé mais OG noté, OG donné un autre jour) ou annoncé deux fois ; interrupteurs coupés qui lisent
-- le groupe ou écrivent quand même.

if SOURCES["server/Services/GroupGiftService.luau"] == nil then
	print(`scénario j2j7-rewards-{SCENARIO} : SAUTÉ, GroupGiftService absent : 0 vérification(s), 0 échec(s)`)
	return
end

-- PlayerTitleService du banc : note les Republish (le vrai est couvert par le banc l741).
REPUBLISHED = {}
SOURCES["stub/PlayerTitleService"] = [==[
local PlayerTitleService = {}
function PlayerTitleService.Republish(player)
	table.insert(REPUBLISHED, player)
end
return PlayerTitleService
]==]
moduleScript(SERVICES, "PlayerTitleService", "stub/PlayerTitleService")
moduleScript(SERVICES, "GroupGiftService", "server/Services/GroupGiftService.luau")

advance(1000)
startServer()
days(10)
local ON = SCENARIO == "group"
local Features = sharedModule("Config/Features")
local GIFT = Rewards.GroupGift
local MAX = sharedModule("Config/Balance").Display.InventoryMax

local function freshProfile(ref, streak)
	local data = newProfile8()
	data.Tutorial = { Step = 13, Done = true }
	data.Lifetime = { Heists = 0, Steals = 0, Defenses = 0, PlaySeconds = 0 }
	data.BestHeistZone = ref
	data.Rewards.Daily = { Streak = streak, LastDay = RewardService.GetDay() - 1 }
	return data
end
local function claimGifts(p)
	local keys = itemKeys(p)
	claimDaily(p)
	advance(2)
	return giftsSince(p, keys)
end
local function republishedFor(p)
	local n = 0
	for _, q in REPUBLISHED do
		if q == p then
			n += 1
		end
	end
	return n
end
local function groupClaims(p)
	local n = 0
	for _, ev in eventsOf(p, "RewardClaim") do
		if table.find(ev.fields, "Sku - GroupJoin") and table.find(ev.fields, "Source - Group") then
			n += 1
		end
	end
	return n
end
local function fill(data)
	for n = 1, MAX do
		addItem(data, string.format("full-%02d", n), "Z1_Banane", nil, 1, n)
	end
end
-- Attend `seconds` (images de 0,5 s : le service ne compte que des délais).
local function wait(seconds)
	advance(seconds, 0.5)
end
local OG_TEXT = "New title: OG!"

section("config")
check(Features.GroupJoinGiftDev == true and Features.DailyJ2OGTitleDev == true, "variantes Dev allumées (jeu DEV)")
check((Features.GroupJoinGift == true) == ON and (Features.DailyJ2OGTitle == true) == ON, `interrupteurs = {tostring(ON)} ({SCENARIO})`)
check(GIFT.Reward.Kind == "ZoneBox" and GIFT.Reward.Rule == "BestZone" and Rewards.ZoneBox.BestZone ~= nil, "cadeau : colis de la meilleure zone (règle BestZone)")
check(GIFT.Messages.Invite == "Like the game and join the group for a free gift!", "message d'invitation (V0 de la demande)")
check(GIFT.FirstDelay > 0 and GIFT.RecheckSeconds > GIFT.FirstDelay and GIFT.ReadTries >= 1, "délais")
check(Rewards.Daily[2].Kind == "ZoneBox" and Rewards.Daily[2].Rule == "Zone3", "J2 reste le colis de la zone 3 (DailyJ2J7)")

section("J2 : titre OG en plus")
do
	local p = join("OgDeux", freshProfile(1, 1), 1001)
	advance(1.5)
	check(dataOf(p).TitleOG ~= true, "avant J2 : pas OG")
	local got = claimGifts(p)
	check(#got == 1 and got[1].entry.Zone == 3, "J2 : le colis de la zone 3 reste donné")
	check(dataOf(p).Rewards.Daily.Streak == 2, "J2 noté")
	if ON then
		check(dataOf(p).TitleOG == true, "J2 : TitleOG = true dans le profil")
		check(#notifies(p, OG_TEXT) == 1, "J2 : un message « New title: OG! »")
		check(republishedFor(p) == 1, "J2 : PlayerTitleService.Republish appelé une fois")
	else
		check(dataOf(p).TitleOG ~= true and #notifies(p, OG_TEXT) == 0 and republishedFor(p) == 0, "coupé : J2 sans OG, sans message")
	end
	claimGifts(p)
	check(#notifies(p, OG_TEXT) == (if ON then 1 else 0), "2e réclamation le même jour : pas de 2e message")
	-- Reconnexion : OG sauvegardé
	leave(p)
	advance(2)
	p = join("OgDeux", nil, 1001)
	advance(1.5)
	check((dataOf(p).TitleOG == true) == ON, "reconnexion : TitleOG gardé")
	-- Cycle suivant : J2 de nouveau, déjà OG : rien de plus
	if ON then
		dataOf(p).Rewards.Daily = { Streak = 1, LastDay = RewardService.GetDay() - 1 }
		local before = #notifies(p, OG_TEXT)
		local again = claimGifts(p)
		check(#again == 1 and dataOf(p).Rewards.Daily.Streak == 2, "cycle suivant : J2 donné")
		check(dataOf(p).TitleOG == true and #notifies(p, OG_TEXT) == before and republishedFor(p) == 0, "déjà OG : ni message ni Republish de plus")
	end
	leave(p)
end
do
	local data = freshProfile(1, 1)
	data.TitleOG = true -- OG gagné par la fenêtre OG_EndUnix
	local p = join("OgDeja", data, 1002)
	advance(1.5)
	claimGifts(p)
	check(dataOf(p).TitleOG == true and #notifies(p, OG_TEXT) == 0 and republishedFor(p) == 0, "déjà OG (fenêtre) : J2 n'annonce rien")
	leave(p)
end
do
	local p = join("OgTrois", freshProfile(1, 2), 1003)
	advance(1.5)
	local got = claimGifts(p)
	check(dataOf(p).Rewards.Daily.Streak == 3 and dataOf(p).TitleOG ~= true and #notifies(p, OG_TEXT) == 0, "J3 : pas d'OG")
	leave(p)
end
do
	local data = freshProfile(1, 1)
	fill(data)
	local p = join("OgPlein", data, 1004)
	advance(1.5)
	claimGifts(p)
	check(dataOf(p).Rewards.Daily.Streak == 1 and dataOf(p).TitleOG ~= true and #notifies(p, OG_TEXT) == 0, "J2 refusé (inventaire plein) : OG pas noté")
	dataOf(p).Items["full-01"] = nil
	local got = claimGifts(p)
	check(#got == 1 and dataOf(p).Rewards.Daily.Streak == 2, "place libérée : J2 donné")
	check((dataOf(p).TitleOG == true) == ON and #notifies(p, OG_TEXT) == (if ON then 1 else 0), "... et OG avec lui (allumé)")
	leave(p)
end

section("cadeau du groupe : membre")
do
	GROUP_MEMBERS[2001] = true
	local calls = GROUP_CALLS
	local p = join("Membre", freshProfile(4, 0), 2001)
	local keys = itemKeys(p)
	wait(GIFT.FirstDelay - 2)
	check(#giftsSince(p, keys) == 0 and GROUP_CALLS == calls, "avant FirstDelay : rien de lu ni de donné")
	wait(3)
	local got = giftsSince(p, keys)
	if ON then
		check(GROUP_CALLS == calls + 1, "une lecture du groupe")
		check(#got == 1 and got[1].entry.Zone == 4, `un colis de la meilleure zone (référence 4 ; zone {got[1] and got[1].entry.Zone})`)
		check(dataOf(p).GroupGift == true, "GroupGift = true dans le profil")
		check(#notifies(p, GIFT.Messages.Thanks) == 1 and #notifies(p, GIFT.Messages.Invite) == 0, "message de remerciement, pas d'invitation")
		check(groupClaims(p) == 1, "télémétrie RewardClaim Source Group, Sku GroupJoin")
	else
		check(GROUP_CALLS == calls and #got == 0 and dataOf(p).GroupGift ~= true, "coupé : groupe jamais lu, rien donné ni noté")
		check(#notifies(p, GIFT.Messages.Thanks) == 0 and #notifies(p, GIFT.Messages.Invite) == 0, "coupé : aucun message")
	end
	local after = GROUP_CALLS
	wait(GIFT.RecheckSeconds * 2 + 1)
	check(#giftsSince(p, keys) == (if ON then 1 else 0) and GROUP_CALLS == after, "ensuite : plus de lecture ni de don")
	-- Reconnexion, puis quitte et rejoint le groupe
	leave(p)
	advance(2)
	p = join("Membre", nil, 2001)
	keys = itemKeys(p)
	wait(GIFT.FirstDelay + 1)
	check(#giftsSince(p, keys) == 0 and GROUP_CALLS == after, "reconnexion : pas redonné, groupe pas relu")
	check((dataOf(p).GroupGift == true) == ON, "reconnexion : GroupGift gardé")
	GROUP_MEMBERS[2001] = nil
	leave(p)
	advance(2)
	GROUP_MEMBERS[2001] = true
	p = join("Membre", nil, 2001)
	keys = itemKeys(p)
	wait(GIFT.FirstDelay + GIFT.RecheckSeconds + 1)
	check(#giftsSince(p, keys) == 0 and #notifies(p, GIFT.Messages.Thanks) == 0 and (dataOf(p).GroupGift == true) == ON, "quitte puis rejoint le groupe : jamais redonné")
	leave(p)
end

if ON then
	section("cadeau du groupe : pas membre, puis membre en jeu")
	do
		local calls = GROUP_CALLS
		local p = join("Visiteur", freshProfile(2, 0), 2002)
		local keys = itemKeys(p)
		wait(GIFT.FirstDelay + 1)
		check(GROUP_CALLS == calls + 1 and #giftsSince(p, keys) == 0 and dataOf(p).GroupGift ~= true, "pas membre : rien donné ni noté")
		check(#notifies(p, GIFT.Messages.Invite) == 1, "pas membre : invitation envoyée")
		wait(GIFT.RecheckSeconds)
		check(GROUP_CALLS == calls + 2 and #notifies(p, GIFT.Messages.Invite) == 1, "relu à RecheckSeconds ; invitation une seule fois par session")
		GROUP_MEMBERS[2002] = true
		wait(GIFT.RecheckSeconds)
		check(#giftsSince(p, keys) == 1 and dataOf(p).GroupGift == true and #notifies(p, GIFT.Messages.Thanks) == 1, "rejoint le groupe en jeu : cadeau à la vérification suivante, sans se reconnecter")
		wait(GIFT.RecheckSeconds * 2)
		check(#giftsSince(p, keys) == 1 and GROUP_CALLS == calls + 3, "puis plus rien")
		leave(p)
	end

	section("cadeau du groupe : groupe illisible")
	do
		GROUP_MEMBERS[2003] = "fail"
		local calls = GROUP_CALLS
		local p = join("Panne", freshProfile(1, 0), 2003)
		local keys = itemKeys(p)
		wait(GIFT.FirstDelay + GIFT.RetrySeconds * GIFT.ReadTries + 1)
		check(GROUP_CALLS == calls + GIFT.ReadTries, `GetGroupsAsync essayé ReadTries fois ({GROUP_CALLS - calls})`)
		check(#giftsSince(p, keys) == 0 and dataOf(p).GroupGift ~= true and #notifies(p, GIFT.Messages.Invite) == 0, "illisible : rien donné, rien noté, pas pris pour « pas membre »")
		GROUP_MEMBERS[2003] = true
		wait(GIFT.RecheckSeconds)
		check(#giftsSince(p, keys) == 1 and dataOf(p).GroupGift == true, "lisible à la vérification suivante : cadeau donné")
		leave(p)
	end

	section("cadeau du groupe : inventaire plein")
	do
		GROUP_MEMBERS[2004] = true
		local data = freshProfile(1, 0)
		fill(data)
		local calls = GROUP_CALLS
		local p = join("Plein", data, 2004)
		local keys = itemKeys(p)
		wait(GIFT.FirstDelay + 1)
		check(#giftsSince(p, keys) == 0 and dataOf(p).GroupGift ~= true, "plein : rien donné, GroupGift pas noté")
		check(#notifies(p, "Your inventory is full") == 1 and #notifies(p, GIFT.Messages.Thanks) == 0, "plein : la raison, pas de remerciement")
		dataOf(p).Items["full-01"] = nil
		wait(GIFT.RecheckSeconds)
		check(#giftsSince(p, keys) == 1 and dataOf(p).GroupGift == true and #notifies(p, GIFT.Messages.Thanks) == 1, "place libérée : donné une fois à la vérification suivante")
		check(GROUP_CALLS == calls + 1, "membre gardé en mémoire : groupe lu une seule fois")
		leave(p)
	end

	section("cadeau du groupe : tuto pas fini")
	do
		GROUP_MEMBERS[2005] = true
		local data = freshProfile(1, 0)
		data.Tutorial = { Step = 3, Done = false }
		local calls = GROUP_CALLS
		local p = join("Tuto", data, 2005)
		local keys = itemKeys(p)
		wait(GIFT.FirstDelay + GIFT.RecheckSeconds + 1)
		check(GROUP_CALLS == calls and #giftsSince(p, keys) == 0 and dataOf(p).GroupGift ~= true, "tuto pas fini : groupe pas lu, rien donné ni noté")
		dataOf(p).Tutorial.Done = true
		wait(GIFT.RecheckSeconds)
		check(#giftsSince(p, keys) == 1 and dataOf(p).GroupGift == true, "tuto fini : cadeau à la vérification suivante")
		leave(p)
	end

	section("cadeau du groupe : deux vérifications à la suite, profil d'avant le champ")
	do
		GROUP_MEMBERS[2006] = true
		local data = freshProfile(1, 0)
		data.GroupGift = nil -- profil d'avant le champ (absent = pas donné)
		local p = join("Double", data, 2006)
		local keys = itemKeys(p)
		Workspace:SetAttribute(GIFT.TestAttribute, "member Double")
		flush()
		Workspace:SetAttribute(GIFT.TestAttribute, "member Double")
		flush()
		advance(1)
		wait(GIFT.FirstDelay + GIFT.RecheckSeconds + 1)
		check(#giftsSince(p, keys) == 1 and #notifies(p, GIFT.Messages.Thanks) == 1 and groupClaims(p) == 1, "deux commandes « member » puis la boucle : un seul cadeau")
		-- reset (Studio) : redonné une fois, pas plus
		Workspace:SetAttribute(GIFT.TestAttribute, "reset Double")
		flush()
		advance(1)
		check(#giftsSince(p, keys) == 2 and dataOf(p).GroupGift == true, "« reset » : redonné une fois (test Studio)")
		wait(GIFT.RecheckSeconds + 1)
		check(#giftsSince(p, keys) == 2, "puis plus rien")
		leave(p)
	end

	section("cadeau du groupe : erreur pendant le don")
	do
		GROUP_MEMBERS[2007] = true
		local p = join("Erreur", freshProfile(1, 0), 2007)
		local keys = itemKeys(p)
		local real = UnboxService.GiveZoneBoxItem
		UnboxService.GiveZoneBoxItem = function()
			error("panne du banc")
		end
		wait(GIFT.FirstDelay + 1)
		UnboxService.GiveZoneBoxItem = real
		check(#giftsSince(p, keys) == 0 and dataOf(p).GroupGift == true, "erreur pendant le don : noté quand même (règle de claim : jamais deux fois)")
		wait(GIFT.RecheckSeconds * 2)
		check(#giftsSince(p, keys) == 0, "pas redonné ensuite")
		leave(p)
	end
end

summary(`scénario j2j7-rewards-{SCENARIO}`)
