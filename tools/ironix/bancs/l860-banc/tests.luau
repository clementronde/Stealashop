--!nocheck
-- Banc l860 (L-860 ; Features.GroupGiftItem / GroupGiftItemDev) : vrais GroupGiftService, RewardService, DataService,
-- DisplayService sur le harnais du banc freegift. Scénarios : on, off (voir run.sh). Attentes en littéraux (Id, nom, textes).
-- « Quelle régression passerait encore au vert ? » couvert ici : objet donné deux fois (2e CLAIM, reconnexion) ; objet donné
-- sans être membre ; inventaire plein qui note le cadeau pris (objet perdu) ou qui bloque le CLAIM suivant ; ×2 LUCK donné en
-- plus de l'objet ; autre objet que Golden Reindeer ; textes de la page restés « ×2 LUCK » ; interrupteur coupé qui donne
-- l'objet ou qui ne redonne plus la chance d'avant ; chance déjà prise avant perdue.

if SOURCES["server/Services/GroupGiftService.luau"] == nil then
	print(`scénario l860-{SCENARIO} : SAUTÉ, GroupGiftService absent : 0 vérification(s), 0 échec(s)`)
	return
end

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
local ON = SCENARIO ~= "off"
local OpenLuck = sharedModule("OpenLuck")
local MAX = sharedModule("Config/Balance").Display.InventoryMax
local GIFT = Rewards.GroupGift
local CLAIM = GIFT.Claim

local ITEM = "Z3_RenneDore"
local ITEM_MESSAGE = "Rare Item: Golden Reindeer"
local FULL_MESSAGE = "Your inventory is full: display or sell an item first."
local CLAIMED_LUCK = "×2 Luck for 30 min: thanks for joining the group!"
local ALREADY = "You already claimed your group gift."
local NOT_MEMBER = "Join the group first to claim your gift."

local function freshProfile(ref)
	local data = newProfile8()
	data.Tutorial = { Step = 13, Done = true }
	data.Lifetime = { Heists = 0, Steals = 0, Defenses = 0, PlaySeconds = 0 }
	data.BestHeistZone = ref
	return data
end
local function wait(seconds)
	advance(seconds, 0.5)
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
local function countItems(p)
	local n = 0
	for _ in dataOf(p).Items do
		n += 1
	end
	return n
end
local function fill(data)
	for n = 1, MAX do
		addItem(data, string.format("full-%02d", n), "Z1_Banane", nil, 1, n)
	end
end
local function groupItemClaims(p)
	local n = 0
	for _, ev in eventsOf(p, "RewardClaim") do
		if table.find(ev.fields, "Sku - GroupGiftItem") and table.find(ev.fields, "Source - Group") and table.find(ev.fields, "Gift - Item") then
			n += 1
		end
	end
	return n
end
local function serverNow()
	return Workspace:GetServerTimeNow()
end
local function luckLeft(p)
	local endsAt = p:GetAttribute(OpenLuck.GiftEndsAtAttribute)
	return if type(endsAt) == "number" then endsAt - serverNow() else 0
end
local function near(a, b, tolerance)
	return type(a) == "number" and math.abs(a - b) <= (tolerance or 2)
end

section(`config (passe {SCENARIO})`)
check(Rewards.GroupGiftItemOn == ON, `Rewards.GroupGiftItemOn = {tostring(ON)}`)
check(Rewards.GroupGiftItem.ItemId == ITEM, "objet du cadeau : Z3_RenneDore (Golden Reindeer)")
if ON then
	check(CLAIM.RewardText == "GOLDEN REINDEER", `RewardLabel : « GOLDEN REINDEER » ({CLAIM.RewardText})`)
	check(CLAIM.FallbackText == "FREE GIFT: GOLDEN REINDEER" and CLAIM.FallbackJoinText == "JOIN THE GROUP FOR A GOLDEN REINDEER", "textes du repli gris : l'objet")
else
	check(CLAIM.RewardText == "×2 LUCK · 30 MIN", "coupé : RewardLabel d'avant")
	check(CLAIM.FallbackText == "FREE GIFT: ×2 LUCK · 30 MIN" and CLAIM.FallbackJoinText == "JOIN THE GROUP FOR ×2 LUCK", "coupé : textes du repli d'avant")
end
check(CLAIM.Factor == 2 and CLAIM.Seconds == 1800, "chance d'avant gardée dans Config (×2, 30 min)")

if ON then
	section("pas membre : rien")
	do
		local p = join("Visiteur", freshProfile(2), 4001)
		wait(GIFT.FirstDelay + 1)
		claim(p)
		check(#notifies(p, NOT_MEMBER) == 1, "CLAIM : « join the group first »")
		check(itemCount(p, ITEM) == 0 and dataOf(p).GroupGift ~= true and p:GetAttribute(CLAIM.ClaimedAttribute) == false, "aucun objet, rien noté")

		section("membre : Golden Reindeer, une seule fois")
		GROUP_MEMBERS[4001] = true
		local before = countItems(p)
		claim(p)
		check(itemCount(p, ITEM) == 1, "Z3_RenneDore dans l'inventaire")
		check(countItems(p) == before + 1, "un seul objet ajouté (pas de colis en plus)")
		check(dataOf(p).GroupGift == true and p:GetAttribute(CLAIM.ClaimedAttribute) == true, "GroupGift = true, GroupGiftClaimed = true")
		check(#notifies(p, ITEM_MESSAGE) == 1, "message « Rare Item: Golden Reindeer »")
		check(p:GetAttribute(OpenLuck.GiftAttribute) == nil and OpenLuck.GiftFactorOf(p) == 1 and #notifies(p, CLAIMED_LUCK) == 0, "pas de ×2 LUCK en plus")
		check(groupItemClaims(p) == 1, "télémétrie RewardClaim : Source - Group, Sku - GroupGiftItem, Gift - Item")
		local entry
		for _, e in dataOf(p).Items do
			if e.Id == ITEM then
				entry = e
			end
		end
		check(entry ~= nil and entry.Mutation == nil and entry.Zone == 3, "objet fixe : sans mutation, zone 3")
		claim(p)
		check(#notifies(p, ALREADY) == 1 and itemCount(p, ITEM) == 1, "2e CLAIM : « already claimed », toujours un seul objet")
		leave(p)
		advance(2)
		p = join("Visiteur", nil, 4001)
		advance(1)
		check(p:GetAttribute(CLAIM.ClaimedAttribute) == true, "reconnexion : cadeau pris")
		claim(p)
		check(itemCount(p, ITEM) == 1 and groupItemClaims(p) == 0, "reconnexion : CLAIM ne redonne rien")
		leave(p)
	end

	section("inventaire plein : rien de perdu, réclamable ensuite")
	do
		GROUP_MEMBERS[4002] = true
		local data = freshProfile(1)
		fill(data)
		local p = join("Plein", data, 4002)
		advance(1)
		claim(p)
		check(#notifies(p, FULL_MESSAGE) == 1, "message « inventaire plein »")
		check(itemCount(p, ITEM) == 0, "aucun objet donné")
		check(dataOf(p).GroupGift ~= true and p:GetAttribute(CLAIM.ClaimedAttribute) == false, "cadeau PAS noté pris (GroupGift false, GroupGiftClaimed false)")
		check(p:GetAttribute(OpenLuck.GiftAttribute) == nil, "pas de chance à la place")
		claim(p)
		check(#notifies(p, FULL_MESSAGE) == 2 and dataOf(p).GroupGift ~= true, "toujours plein : refusé de nouveau, rien noté")
		dataOf(p).Items["full-01"] = nil -- une place libérée (objet vendu ou exposé)
		claim(p)
		check(itemCount(p, ITEM) == 1 and dataOf(p).GroupGift == true and p:GetAttribute(CLAIM.ClaimedAttribute) == true, "place libre : objet donné, cadeau pris")
		claim(p)
		check(itemCount(p, ITEM) == 1, "puis plus jamais")
		leave(p)
	end

	section("chance prise avant l'interrupteur : elle continue")
	do
		GROUP_MEMBERS[4003] = true
		local data = freshProfile(1)
		data.GroupGift = true
		data.GroupGiftLuckLeft = 600
		local p = join("Ancien", data, 4003)
		advance(1)
		if SCENARIO == "avantp3" then
			check(p:GetAttribute(OpenLuck.GiftAttribute) == 2 and near(luckLeft(p), 600, 3), `chance ×2 reprise (reste {luckLeft(p)})`)
		else -- LuckP3 (Cantin 18/12 nuit : « supprime l'ancien effet résiduel du cadeau de groupe »)
			check(p:GetAttribute(OpenLuck.GiftAttribute) == nil and dataOf(p).GroupGiftLuckLeft == 0, `reste du ×2 remis à 0, aucune chance (reste {tostring(dataOf(p).GroupGiftLuckLeft)})`)
		end
		claim(p)
		check(#notifies(p, ALREADY) == 1 and itemCount(p, ITEM) == 0, "CLAIM : déjà pris, pas d'objet")
		leave(p)
	end
else
	section("coupé : ×2 LUCK comme avant")
	do
		GROUP_MEMBERS[4101] = true
		local p = join("Coupe", freshProfile(2), 4101)
		advance(1)
		local before = countItems(p)
		claim(p)
		check(dataOf(p).GroupGift == true and p:GetAttribute(CLAIM.ClaimedAttribute) == true, "cadeau pris")
		check(p:GetAttribute(OpenLuck.GiftAttribute) == 2 and near(luckLeft(p), 1800, 3), `×2 pendant 1800 s (reste {luckLeft(p)})`)
		check(#notifies(p, CLAIMED_LUCK) == 1, "message d'avant")
		check(itemCount(p, ITEM) == 0 and countItems(p) == before, "aucun objet")
		check(groupItemClaims(p) == 0 and #notifies(p, ITEM_MESSAGE) == 0, "pas de don d'objet")
		leave(p)
		-- Inventaire plein : la chance se prend quand même (comme avant, rien ne passe par l'inventaire).
		GROUP_MEMBERS[4102] = true
		local data = freshProfile(1)
		fill(data)
		local q = join("CoupePlein", data, 4102)
		advance(1)
		claim(q)
		check(dataOf(q).GroupGift == true and q:GetAttribute(OpenLuck.GiftAttribute) == 2 and #notifies(q, FULL_MESSAGE) == 0, "coupé, inventaire plein : chance prise comme avant")
		leave(q)
	end
end

summary(`scénario l860-{SCENARIO}`)
