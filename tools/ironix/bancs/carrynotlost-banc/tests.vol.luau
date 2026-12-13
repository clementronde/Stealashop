--!nocheck
-- Banc carrynotlost, partie « vol » (décision de Cantin du 14/12, Features.CarryNeverLost) : vrais PvPService, BatService,
-- CarryService, DisplayService et PvP/RobRules sur le faux Roblox d'a32 (comme robrules ; ThiefHitByAnyone forcé à true).
--   1. voleur à l'inventaire plein (30) : la prise est refusée, comme avant (les deux passes) ;
--   2. inventaire rempli pendant la fuite (29 → 30) : allumé, l'objet est déposé quand même chez le voleur (31) ;
--      coupé, rendu à la victime (« NoRoom »), comme avant ;
--   3. voleur frappé par un tiers, objet au sol : un autre joueur à l'inventaire plein ne le ramasse pas (allumé), il reste
--      au sol puis rentre chez la victime ; coupé : ramassé, comme avant ;
--   4. le propriétaire à l'inventaire plein reprend son objet volé au sol : retour sur son présentoir (les deux passes).
-- Attentes en littéraux (uids du banc a32, 30 objets pour un inventaire plein).
local ON = CN_PASS == "on"
local MSG = "Your inventory is full: display or sell an item first."
moduleScript(folder(SERVICES, "PvP"), "RobRules", "server/Services/PvP/RobRules.luau")
startServer()
local Features = sharedModule("Config/Features")
local Bat = sharedModule("Config/Bat")
local Balance = sharedModule("Config/Balance")
local RobRules = requireModule(SERVICES:FindFirstChild("PvP"):FindFirstChild("RobRules"), "server")
local SPEED = Balance.Carry.StolenItemWalkSpeed
local function fill(data, prefix, n)
	for i = 1, n do
		addItem(data, `{prefix}-{i}`, "Z1_Donut")
	end
	return data
end
local adaData = fill(victimProfile(), "a", 30)
local ada = join("Ada", adaData)
local bobData = fill(newProfile(), "b", 30)
local bob = join("Bob", bobData)
local cyData = newProfile()
local cy = join("Cy", cyData)
local danData = newProfile()
local dan = join("Dan", danData)
local eveData = fill(newProfile(), "e", 30)
local eve = join("Eve", eveData)
for _, p in { ada, bob, cy, dan, eve } do
	giveBat(p)
end
advance(1.2)
local hits = {}
BatService.OnHit(function(hitter, target, usage)
	table.insert(hits, { hitter = hitter, target = target, usage = usage })
end)
local plot = shopOf(ada)
local S = refsOfShop(plot)

local function swingAt(hitter, target)
	local pos = rootOf(target).Position
	moveTo(hitter, pos + Vector3.new(0, 0, 4), Vector3.new(0, 0, -1))
	if not holdsBat(hitter) then
		humanoidOf(hitter):EquipTool(batOf(hitter))
	end
	advance(0.9)
	local count = #hits
	fireAs(hitter, "SwingBat")
	flush()
	if #hits > count and hits[#hits].target == target then
		return hits[#hits].usage
	end
	return nil
end
local function dropOf(itemId)
	local holder = Workspace:FindFirstChild("CarryDrops")
	if holder then
		for _, m in holder:GetChildren() do
			if m:GetAttribute("ItemId") == itemId and m:GetAttribute("BatDrop") == true then
				return m:GetAttribute("DropId"), m
			end
		end
	end
	return nil, nil
end
local function grab(p, dropId)
	local _, pos = CarryService.GetDrop(dropId)
	if pos == nil then
		return false
	end
	moveTo(p, pos + Vector3.new(0, 3, 2), Vector3.new(0, 0, -1))
	fireAs(p, "GrabDropped", dropId, "Begin")
	advance(Bat.DroppedGrabTime + 0.05)
	fireAs(p, "GrabDropped", dropId, "End")
	flush()
	return true
end
local function outToHub(p)
	walkTo(p, Vector3.new(S.door.X, 3, S.door.Z) + S.front * 1, SPEED)
	walkTo(p, S.outside, SPEED)
	walkTo(p, HUB_CENTER, SPEED)
end
local function owners(uid)
	local n = 0
	for _, data in { adaData, bobData, cyData, danData, eveData } do
		if data.Items[uid] ~= nil then
			n += 1
		end
	end
	return n
end
local function count(t)
	local n = 0
	for _ in t do
		n += 1
	end
	return n
end
local function stealAgain(p, slot)
	return steal(p, plot, slot) or (breakDoor(p, plot) and steal(p, plot, slot))
end

section("0. Réglages (" .. CN_PASS .. ")")
check(Features.CarryNeverLost == ON and Features.CarryNeverLostDev == ON, "0a CarryNeverLost et …Dev = " .. tostring(ON))
check(RobRules.HitOn(), "0b ThiefHitByAnyone allumé dans la copie du banc")
check(DisplayService.HasInventoryRoom(bob) == false and DisplayService.HasInventoryRoom(eve) == false, "0c Bob et Eve : 30 objets, inventaire plein")
check(DisplayService.HasInventoryRoom(ada) == false, "0d Ada : 30 objets dans l'inventaire (plus 5 exposés)")
check(breakDoor(dan, plot), "0e Dan casse la porte d'Ada")

section("1. Voleur à l'inventaire plein : prise refusée, comme avant")
check(not steal(bob, plot, 1), "1a Bob ne prend pas la Canette")
check(adaData.Display["1"] == "v-soda" and not DisplayService.IsHeld(ada, "v-soda"), "1b la Canette reste exposée chez Ada")
check(#notifies(bob, "make room before stealing") >= 1, "1c message « make room before stealing »")

section("2. Inventaire rempli pendant la fuite")
bobData.Items["b-30"] = nil
check(DisplayService.HasInventoryRoom(bob) == true, "2a Bob : 29 objets, une place")
check(steal(bob, plot, 2), "2b Bob prend les Chips")
addItem(bobData, "b-30", "Z1_Donut") -- cadeau reçu en route : 30 objets
check(DisplayService.HasInventoryRoom(bob) == false, "2c cadeau reçu en route : inventaire de Bob plein")
runHome(bob, plot, SPEED)
advance(0.5)
check(not CarryService.IsCarrying(bob), "2d Bob ne porte plus rien")
if ON then
	check(bobData.Items["v-chips"] ~= nil and adaData.Items["v-chips"] == nil and owners("v-chips") == 1, "2e allumé : Chips déposées chez Bob, un seul propriétaire")
	check(count(bobData.Items) == 31, "2f allumé : 31 objets chez Bob (au-delà du plafond ; lu " .. count(bobData.Items) .. ")")
	check(DisplayService.HasInventoryRoom(bob) == false, "2g allumé : le plafond bloque toujours")
	check(not steal(bob, plot, 3), "2h allumé : Bob ne peut plus voler (inventaire plein)")
else
	check(adaData.Display["2"] == "v-chips" and bobData.Items["v-chips"] == nil and owners("v-chips") == 1, "2e coupé : Chips rendues à Ada, comme avant")
	check(count(bobData.Items) == 30, "2f coupé : 30 objets chez Bob (lu " .. count(bobData.Items) .. ")")
end

section("3. Objet au sol après un coup, ramassé par un joueur à l'inventaire plein")
advance(3.1)
check(stealAgain(dan, 4), "3a Dan prend le Donut")
outToHub(dan)
check(swingAt(cy, dan) == "Thief", "3b Cy frappe Dan dehors")
local donutDrop = dropOf("Z1_Donut")
check(donutDrop ~= nil, "3c Donut au sol")
local before3 = #notifies(eve, MSG)
check(grab(eve, donutDrop), "3d Eve tente de le ramasser")
if ON then
	check(not CarryService.IsCarrying(eve) and CarryService.GetDrop(donutDrop) ~= nil, "3e allumé : Eve ne le ramasse pas, il reste au sol")
	check(#notifies(eve, MSG) - before3 == 1, "3f allumé : un seul message à Eve (lu " .. (#notifies(eve, MSG) - before3) .. ")")
	advance(Bat.DroppedLifetime + 0.5)
	check(adaData.Display["4"] == "v-donut" and not DisplayService.IsHeld(ada, "v-donut") and owners("v-donut") == 1, "3g allumé : pas ramassé à temps, de retour chez Ada")
else
	check(CarryService.IsCarrying(eve) and CarryService.GetDrop(donutDrop) == nil, "3e coupé : Eve le ramasse, comme avant")
	check(#notifies(eve, MSG) - before3 == 0, "3f coupé : aucun message")
	kill(eve)
	advance(0.3)
	check(adaData.Display["4"] == "v-donut" and not DisplayService.IsHeld(ada, "v-donut") and owners("v-donut") == 1, "3g coupé : Eve meurt, Donut rendu à Ada")
end

section("4. Le propriétaire à l'inventaire plein reprend son objet au sol")
advance(Bat.StunDuration + 3.1)
check(stealAgain(dan, 5), "4a Dan prend la Banane")
outToHub(dan)
check(swingAt(cy, dan) == "Thief", "4b Cy frappe Dan dehors")
local bananaDrop = dropOf("Z1_Banane")
check(bananaDrop ~= nil, "4c Banane au sol")
local before4 = #notifies(ada, MSG)
check(grab(ada, bananaDrop), "4d Ada ramasse sa Banane")
check(not CarryService.IsCarrying(ada) and CarryService.GetDrop(bananaDrop) == nil, "4e Ada ne la porte pas, plus rien au sol")
check(adaData.Display["5"] == "v-banana" and not DisplayService.IsHeld(ada, "v-banana") and owners("v-banana") == 1, "4f Banane de retour sur son présentoir")
check(#notifies(ada, MSG) - before4 == 0, "4g aucun message d'inventaire plein à Ada")

section("sortie")
check(not logHas("tick :", "WARN"), "aucune erreur dans les boucles des services")
summary("banc carrynotlost vol " .. CN_PASS)
