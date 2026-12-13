--!nocheck
-- Banc carrynotlost, partie « prise » (décision de Cantin du 14/12, Features.CarryNeverLost ; CarryService.NeverLost) :
-- vrais StoreHeistService, CarryService, BatService sur le faux Roblox du banc a202 (comme fullguard) ; faux DisplayService
-- dont HasInventoryRoom est piloté par FULL_INVENTORY[player] = true (inventaire plein).
--   1. objet sorti d'un rayon d'événement (camion : AddEventShelf), GrabItem Begin puis End, inventaire plein ;
--   2. objet au sol (pluie d'objets : CarryService.PlaceItemDrop), GrabDropped Begin puis End, inventaire plein.
-- Allumé : rien n'est pris, l'objet reste (rayon, sol), un seul message pour le début et la fin ; place faite : la prise
-- passe. Coupé (CN_PASS = "off") : prise comme avant, aucun message. Attentes en littéraux.
local ON = CN_PASS == "on"
local MSG = "Your inventory is full: display or sell an item first."
moduleScript(SERVICES, "DisplayService", "stub/DisplayServiceFull")
startAll(true)
local Features = sharedModule("Config/Features")
local Bat = serverModule("BatService")
local A = player("Alice", Vector3.new(40, 3, 50))
local B = player("Bob", Vector3.new(100, 3, 2))
flush()

section("0. Réglages (" .. CN_PASS .. ")")
check(Features.CarryNeverLost == ON and Features.CarryNeverLostDev == ON, "0a CarryNeverLost et …Dev = " .. tostring(ON))
check(SERVICES:FindFirstChild("DisplayService") ~= nil, "0b faux DisplayService posé")
if ON then
	check(type(Carry.NeverLost) == "table" and type(Carry.NeverLost.Refuse) == "function", "0c CarryService.NeverLost présent")
end

-- Objet sorti posé sur le rayon d'événement `id` (emplacement 01), ou nil.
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

section("1. Rayon d'événement (camion) : objet sorti, inventaire plein")
local shelf = Heist.AddEventShelf({
	Id = "Truck_NeverLost",
	Zone = 1,
	Spots = { { CFrame = CFrame.new(40, 0.5, 44), Rarity = "Common" } },
	Lifetime = 600,
})
flush()
check(shelf ~= nil, "1a rayon d'événement posé")
moveTo(A, Vector3.new(40, 3, 47), Vector3.new(0, 0, -1))
flush()
fireOpen(A, "Truck_NeverLost/01")
local item = nil
for _ = 1, 80 do
	advance(0.25)
	item = shelf and eventItem(shelf)
	if item then
		break
	end
end
advance(1)
check(item ~= nil and item.Parent ~= nil, "1b objet sorti posé sur le rayon")
check(not Carry.IsCarrying(A), "1c Alice ne porte rien")
FULL_INVENTORY[A] = true
local hold = (item and grabTimeOf(item) or 0) + 0.05
local t1 = now()
grab(A, "Truck_NeverLost/01", hold)
local sent1 = #notifiesSince(MSG, t1, A)
if ON then
	check(not Carry.IsCarrying(A), "1d allumé : rien n'est pris")
	check(item ~= nil and item.Parent ~= nil and eventItem(shelf) == item, "1e allumé : l'objet reste sur son rayon")
	check(sent1 == 1, "1f allumé : un seul message pour le début et la fin du maintien (lu " .. sent1 .. ")")
	FULL_INVENTORY[A] = nil
	advance(3.1)
	local t2 = now()
	grab(A, "Truck_NeverLost/01", hold)
	check(Carry.IsCarrying(A), "1g place faite : Alice prend l'objet")
	check(#notifiesSince(MSG, t2, A) == 0, "1h place faite : aucun message")
else
	check(Carry.IsCarrying(A), "1d coupé : l'objet est pris, comme avant")
	check(sent1 == 0, "1f coupé : aucun message (lu " .. sent1 .. ")")
end

section("2. Objet au sol (pluie d'objets), inventaire plein")
local payload = { Kind = "NPCItem", ItemId = "Z1_ChocolatDeDubai", Rarity = "Common", Zone = 1, StoreId = "Truck_ItemRain", SlotId = "Truck_ItemRain/01", Luck = 1 }
local dropId = Carry.PlaceItemDrop(payload, Vector3.new(100, 0, 0), 60)
flush()
check(dropId ~= nil and Carry.GetDrop(dropId) ~= nil, "2a objet posé au sol")
check(Carry.IsFallenDrop(dropId) == true, "2b ramassable par GrabDropped (IsFallenDrop)")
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
local sent3 = #notifiesSince(MSG, t3, B)
if ON then
	check(not Carry.IsCarrying(B), "2c allumé : rien n'est ramassé")
	check(Carry.GetDrop(dropId) ~= nil, "2d allumé : l'objet reste au sol")
	check(sent3 == 1, "2e allumé : un seul message (lu " .. sent3 .. ")")
	FULL_INVENTORY[B] = nil
	advance(3.1)
	local t4 = now()
	grabDropped(B)
	check(Carry.IsCarrying(B) and Carry.GetDrop(dropId) == nil, "2f place faite : Bob le ramasse")
	check(#notifiesSince(MSG, t4, B) == 0, "2g place faite : aucun message")
else
	check(Carry.IsCarrying(B) and Carry.GetDrop(dropId) == nil, "2c coupé : ramassé, comme avant")
	check(sent3 == 0, "2e coupé : aucun message (lu " .. sent3 .. ")")
end
check(Bat ~= nil, "2h BatService chargé")
summary("banc carrynotlost prise " .. CN_PASS)
