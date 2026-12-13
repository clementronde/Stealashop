--!nocheck
-- Banc quest-retry (audit 13/12, E9) : réclamation d'une quête dont le don lève une erreur (Features.QuestClaimRetry).
-- SCENARIO = "on" (interrupteur allumé : rien donné = quête pas notée, à réclamer de nouveau) ou "off" (coupé : noté
-- réclamé quand même, comme avant). Attentes en littéraux : 0 / 1 don, Claimed nul ou non.
advance(1000)
startServer()
questTest("days 10")
local ada = join("Ada", newProfile8(), 71)
advance(1.5)
local on = SCENARIO == "on"

local realGive = UnboxService.GiveBoxRarityItem
local function finish(player, id)
	setQuests(player, { id }, { 1 })
	local entry = entryOf(player, id)
	entry.Progress = entry.Goal
	return entry
end

section(`don en erreur, profil inchangé ({SCENARIO})`)
local e1 = finish(ada, "OpenBoxes")
UnboxService.GiveBoxRarityItem = function()
	error("boom")
end
local keys = itemKeys(ada)
claimQuest(ada, 1)
check(#giftsSince(ada, keys) == 0, "rien donné pendant l'erreur")
if on then
	check(e1.Claimed == 0, "interrupteur allumé : quête pas notée réclamée")
	check(#notifies(ada, "Try again") == 1, "joueur prévenu une fois")
else
	check(e1.Claimed > 0, "interrupteur coupé : notée réclamée quand même (comme avant)")
end
UnboxService.GiveBoxRarityItem = realGive
claimQuest(ada, 1)
if on then
	check(e1.Claimed > 0 and #giftsSince(ada, keys) == 1, "nouvelle réclamation : un objet donné, notée")
	claimQuest(ada, 1)
	check(#giftsSince(ada, keys) == 1, "deux CLAIM de suite : un seul don")
else
	check(#giftsSince(ada, keys) == 0, "coupé : la quête notée ne redonne rien (comme avant)")
end

section(`don en erreur après un changement du profil ({SCENARIO})`)
local e2 = finish(ada, "OpenBoxes")
UnboxService.GiveBoxRarityItem = function(player)
	local data = dataOf(player)
	data.Items["partial_uid"] = { Id = "Z1_Brocoli", Zone = 1 }
	error("boom après changement")
end
claimQuest(ada, 1)
check(e2.Claimed > 0, "don passé en partie : noté réclamé dans les deux cas (jamais deux fois)")
UnboxService.GiveBoxRarityItem = realGive
local keys2 = itemKeys(ada)
claimQuest(ada, 1)
check(#giftsSince(ada, keys2) == 0, "pas de 2e don après une réclamation partielle")

summary(`scénario quest-retry {SCENARIO}`)
