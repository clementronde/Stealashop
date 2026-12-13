--!nocheck
-- Banc l842, partie « prise » (L-842, Features.InventoryFullAlert) : vrais StoreHeistService, CarryService, BatService sur le
-- faux Roblox du banc a202 (comme carrynotlost et fullguard) ; faux DisplayService dont HasInventoryRoom est piloté par
-- FULL_INVENTORY[player] = true. CarryNeverLost et UnboxFullInventoryGuard allumés dans les deux passes (les refus qu'ils
-- font) ; seul InventoryFullAlert change. Sources de refus :
--   1. colis d'un rayon d'événement (camion) qu'on ouvre, inventaire plein (StoreHeistService.FullGuard) ;
--   2. objet sorti de ce colis qu'on prend, inventaire plein (CarryService.NeverLost, GrabItem) ;
--   3. objet tombé au sol (pluie d'objets) qu'on ramasse, inventaire plein (CarryService.NeverLost, GrabDropped).
-- Attendu : un seul Notify par tentative refusée (début et fin du maintien = une tentative), de genre « InventoryFull »
-- allumé, « Warning » coupé, message inchangé ; aucun Notify sur une prise réussie. Attentes en littéraux.
local ON = L842_PASS == "on"
local KIND = if ON then "InventoryFull" else "Warning"
local MSG_TAKE = "Your inventory is full: display or sell an item first."
local MSG_OPEN = "Your inventory is full: make room before opening a box."
moduleScript(SERVICES, "DisplayService", "stub/DisplayServiceFull")
startAll(true)
local Features = sharedModule("Config/Features")
local A = player("Alice", Vector3.new(40, 3, 50))
local B = player("Bob", Vector3.new(100, 3, 2))
flush()

-- Genres des Notify `list` (args[2]), séparés par des virgules.
local function kinds(list)
	local out = {}
	for _, e in list do
		table.insert(out, tostring(e.args[2]))
	end
	return table.concat(out, ",")
end
local function inventoryFullSince(t, p)
	local n = 0
	for _, e in notifies(nil, p) do
		if e.t >= t and e.args[2] == "InventoryFull" then
			n += 1
		end
	end
	return n
end

section("0. Réglages (" .. L842_PASS .. ")")
check(Features.InventoryFullAlert == ON and Features.InventoryFullAlertDev == ON, "0a InventoryFullAlert et …Dev = " .. tostring(ON))
check(Features.CarryNeverLost == true and Features.UnboxFullInventoryGuard == true, "0b CarryNeverLost et UnboxFullInventoryGuard allumés (refus d'aujourd'hui)")
check(SERVICES:FindFirstChild("DisplayService") ~= nil, "0c faux DisplayService posé")
local t0 = now()

local function eventItem(shelf)
	for _, m in shelf:FindFirstChild("ShelfBoxes"):GetChildren() do
		if hasTag(m, "ShelfItem") and m:GetAttribute("Landed") ~= false then
			return m
		end
	end
	return nil
end
local function grab(p, slotId, hold)
	fireAs(p, "GrabItem", slotId, "Begin")
	advance(hold)
	fireAs(p, "GrabItem", slotId, "End")
	flush()
end

section("1. Colis d'un rayon d'événement, inventaire plein : ouverture refusée")
local shelf = Heist.AddEventShelf({
	Id = "Truck_L842",
	Zone = 1,
	Spots = { { CFrame = CFrame.new(40, 0.5, 44), Rarity = "Common" } },
	Lifetime = 600,
})
flush()
check(shelf ~= nil, "1a rayon d'événement posé")
moveTo(A, Vector3.new(40, 3, 47), Vector3.new(0, 0, -1))
flush()
FULL_INVENTORY[A] = true
local t1 = now()
fireOpen(A, "Truck_L842/01")
local open1 = notifiesSince(MSG_OPEN, t1, A)
check(#open1 == 1, "1b un seul message pour la tentative (début et fin du maintien) (lu " .. #open1 .. ")")
check(kinds(open1) == KIND, "1c genre « " .. KIND .. " » (lu « " .. kinds(open1) .. " »)")
check(open1[1] == nil or open1[1].args[1] == MSG_OPEN, "1d message inchangé")
FULL_INVENTORY[A] = nil
advance(3.1)
local t1b = now()
fireOpen(A, "Truck_L842/01")
local item = nil
for _ = 1, 80 do
	advance(0.25)
	item = shelf and eventItem(shelf)
	if item then
		break
	end
end
advance(1)
check(item ~= nil and item.Parent ~= nil, "1e place faite : le colis s'ouvre, objet posé sur le rayon")
check(inventoryFullSince(t1b, A) == 0 and #notifiesSince(MSG_OPEN, t1b, A) == 0, "1f ouverture réussie : aucun refus")

section("2. Objet sorti du colis, inventaire plein : prise refusée")
FULL_INVENTORY[A] = true
local hold = (item and grabTimeOf(item) or 0) + 0.05
local t2 = now()
grab(A, "Truck_L842/01", hold)
local take2 = notifiesSince(MSG_TAKE, t2, A)
check(not Carry.IsCarrying(A), "2a rien n'est pris")
check(#take2 == 1, "2b un seul message pour la tentative (lu " .. #take2 .. ")")
check(kinds(take2) == KIND, "2c genre « " .. KIND .. " » (lu « " .. kinds(take2) .. " »)")
advance(3.1)
local t2b = now()
grab(A, "Truck_L842/01", hold)
local take2b = notifiesSince(MSG_TAKE, t2b, A)
check(#take2b == 1 and kinds(take2b) == KIND, "2d nouvelle tentative 3 s plus tard : un nouveau message, même genre (lu " .. #take2b .. ")")
FULL_INVENTORY[A] = nil
advance(3.1)
local t2c = now()
grab(A, "Truck_L842/01", hold)
check(Carry.IsCarrying(A), "2e place faite : Alice prend l'objet")
check(inventoryFullSince(t2c, A) == 0 and #notifiesSince(MSG_TAKE, t2c, A) == 0, "2f prise réussie : aucun refus")

section("3. Objet au sol (pluie d'objets), inventaire plein : ramassage refusé")
local payload = { Kind = "NPCItem", ItemId = "Z1_ChocolatDeDubai", Rarity = "Common", Zone = 1, StoreId = "Truck_ItemRain", SlotId = "Truck_ItemRain/01", Luck = 1 }
local dropId = Carry.PlaceItemDrop(payload, Vector3.new(100, 0, 0), 60)
flush()
check(dropId ~= nil and Carry.GetDrop(dropId) ~= nil, "3a objet posé au sol")
moveTo(B, Vector3.new(100, 3, 2), Vector3.new(0, 0, -1))
flush()
FULL_INVENTORY[B] = true
local function grabDropped(p)
	fireAs(p, "GrabDropped", dropId, "Begin")
	advance(BatCfg.DroppedGrabTime + 0.05)
	fireAs(p, "GrabDropped", dropId, "End")
	flush()
end
local t3 = now()
grabDropped(B)
local drop3 = notifiesSince(MSG_TAKE, t3, B)
check(not Carry.IsCarrying(B) and Carry.GetDrop(dropId) ~= nil, "3b rien n'est ramassé, l'objet reste au sol")
check(#drop3 == 1, "3c un seul message pour la tentative (lu " .. #drop3 .. ")")
check(kinds(drop3) == KIND, "3d genre « " .. KIND .. " » (lu « " .. kinds(drop3) .. " »)")
FULL_INVENTORY[B] = nil
advance(3.1)
local t3b = now()
grabDropped(B)
check(Carry.IsCarrying(B) and Carry.GetDrop(dropId) == nil, "3e place faite : Bob le ramasse")
check(inventoryFullSince(t3b, B) == 0 and #notifiesSince(MSG_TAKE, t3b, B) == 0, "3f ramassage réussi : aucun refus")

section("4. Bilan")
local total = inventoryFullSince(t0, A) + inventoryFullSince(t0, B)
check(total == (if ON then 4 else 0), "4a Notify de genre « InventoryFull » : " .. (if ON then 4 else 0) .. " en tout, un par tentative refusée (lu " .. total .. ")")
summary("banc l842 prise " .. L842_PASS)
