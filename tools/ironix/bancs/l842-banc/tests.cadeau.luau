--!nocheck
-- Banc l842, partie « cadeau » (L-842, Features.InventoryFullAlert) : vrais GroupGiftService, RewardService, DataService,
-- DisplayService sur le harnais du banc l860 (freegift, j2j7, a166, a53), GroupGiftItem allumé dans les deux passes : le
-- cadeau du groupe est un objet donné par le chemin des récompenses (RewardService, refus « inventaire plein »).
-- Attendu : CLAIM inventaire plein = un seul Notify par CLAIM, genre « InventoryFull » allumé, « Warning » coupé, message
-- inchangé, rien de donné ni de noté ; place faite : objet donné, aucun refus. Attentes en littéraux.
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
local ON = SCENARIO == "on"
local KIND = if ON then "InventoryFull" else "Warning"
local Features = sharedModule("Config/Features")
local MAX = sharedModule("Config/Balance").Display.InventoryMax
local ITEM = "Z3_RenneDore"
local FULL_MESSAGE = "Your inventory is full: display or sell an item first."

local function kinds(list)
	local out = {}
	for _, e in list do
		table.insert(out, tostring(e.args[2]))
	end
	return table.concat(out, ",")
end
local function alerts(p)
	return #remotes("Notify", function(e)
		return e.to == p and e.args[2] == "InventoryFull"
	end)
end
local function claim(p)
	advance(1.05) -- ClaimGroupGift : 1 appel par seconde au plus (Net)
	fireAs(p, "ClaimGroupGift")
	flush()
	advance(0.1)
end
local function itemCount(p, id)
	local n = 0
	for _, entry in dataOf(p).Items do
		if entry.Id == id then
			n += 1
		end
	end
	return n
end

section(`réglages (passe {SCENARIO})`)
check(Features.InventoryFullAlert == ON and Features.InventoryFullAlertDev == ON, `InventoryFullAlert et …Dev = {ON}`)
check(Rewards.GroupGiftItemOn == true, "GroupGiftItem allumé (cadeau = objet)")
check(MAX == 30, `inventaire plein à 30 objets (Balance.Display.InventoryMax ; lu {MAX})`)

section(`cadeau du groupe, inventaire plein (passe {SCENARIO})`)
GROUP_MEMBERS[4201] = true
local data = newProfile8()
data.Tutorial = { Step = 13, Done = true }
data.Lifetime = { Heists = 0, Steals = 0, Defenses = 0, PlaySeconds = 0 }
data.BestHeistZone = 1
for n = 1, 30 do
	addItem(data, string.format("full-%02d", n), "Z1_Banane", nil, 1, n)
end
local p = join("Plein", data, 4201)
advance(1)
claim(p)
local sent = notifies(p, FULL_MESSAGE)
check(#sent == 1, `CLAIM : un seul message (lu {#sent})`)
check(kinds(sent) == KIND, `genre « {KIND} » (lu « {kinds(sent)} »)`)
check(itemCount(p, ITEM) == 0 and dataOf(p).GroupGift ~= true, "rien de donné ni de noté (comme avant)")
claim(p)
sent = notifies(p, FULL_MESSAGE)
check(#sent == 2 and kinds(sent) == KIND .. "," .. KIND, `2e CLAIM toujours plein : un 2e message, même genre (lu {#sent})`)
dataOf(p).Items["full-01"] = nil
claim(p)
check(itemCount(p, ITEM) == 1 and dataOf(p).GroupGift == true, "place faite : objet donné")
check(#notifies(p, FULL_MESSAGE) == 2, "réussite : aucun refus de plus")
check(alerts(p) == (if ON then 2 else 0), `Notify « InventoryFull » : {if ON then 2 else 0} en tout (lu {alerts(p)})`)
leave(p)

summary(`scénario l842-cadeau-{SCENARIO}`)
