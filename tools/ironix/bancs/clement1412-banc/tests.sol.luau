--!nocheck
-- Banc clement1412, partie « sol » (Clément 14/12 : « Laisser objet infiniment au sol quand attraper par guard » ;
-- Features.GuardDropForever / GuardDropForeverDev) : vrais CarryService, StoreHeistService, GuardService, BatService sur le
-- faux Roblox du banc a202 (comme carrynotlost). Alice porte un objet sorti d'un colis (NPCItem), elle est attrapée
-- (CarryService.Fail « Caught », l'appel de GuardService à la capture) : l'objet tombe. Allumé (S_PASS = "on") : il est
-- encore au sol après 16 s et après 10 min ; Alice (étourdie) ne peut pas le reprendre tout de suite, Bob le ramasse.
-- Coupé ("off") : au sol 14 s, parti à 16 s (Bat.DroppedLifetime = 15). Dans les deux passes, un objet tombé d'un coup de
-- batte (CarryService.Drop) part toujours à 16 s. Attentes en littéraux.
local ON = S_PASS == "on"
moduleScript(SERVICES, "DisplayService", "stub/DisplayServiceRoom")
startAll(true)
local Features = sharedModule("Config/Features")
local A = player("Alice", Vector3.new(100, 3, 2))
local B = player("Bob", Vector3.new(104, 3, 2))
flush()

section("0. Réglages (" .. S_PASS .. ")")
check(Features.GuardDropForever == ON and Features.GuardDropForeverDev == ON, "0a GuardDropForever et …Dev = " .. tostring(ON))
check(BatCfg.DroppedLifetime == 90, "0b Bat.DroppedLifetime = 90 (Cantin 18/12) (lu " .. tostring(BatCfg.DroppedLifetime) .. ")")
check(type(Carry._DropForever) == "function" and Carry._DropForever() == ON, "0c CarryService._DropForever() = " .. tostring(ON))

local function payloadOf(n)
	return { Kind = "NPCItem", ItemId = "Z1_ChocolatDeDubai", Rarity = "Common", Zone = 1, StoreId = "Truck_ItemRain", SlotId = "Truck_ItemRain/0" .. n, Luck = 1 }
end

section("1. Capture d'un porteur d'objet : l'objet tombe")
local payload = payloadOf(1)
check(Carry.StartCarry(A, payload) == true, "1a Alice porte l'objet")
flush()
local t0 = now()
check(Carry.Fail(A, "Caught") == true, "1b capture : Fail « Caught » renvoie vrai")
flush()
local dropId = Carry.DropIdOf(payload)
check(not Carry.IsCarrying(A), "1c Alice ne porte plus rien")
check(dropId ~= nil and Carry.GetDrop(dropId) == payload, "1d l'objet est au sol")
check(dropId ~= nil and Carry.IsFallenDrop(dropId) == true, "1e ramassable par GrabDropped (IsFallenDrop)")
check(dropId ~= nil and Carry.PickUpDrop(A, dropId) == false, "1f Alice, étourdie, ne le reprend pas tout de suite")

section("2. Durée au sol")
advance(89 - (now() - t0))
check(dropId ~= nil and Carry.GetDrop(dropId) ~= nil, "2a encore au sol à 89 s")
advance(2)
if ON then
	check(Carry.GetDrop(dropId) ~= nil, "2b allumé : encore au sol à 91 s")
	advance(600)
	check(Carry.GetDrop(dropId) ~= nil, "2c allumé : encore au sol après 10 min")
	local folder = Workspace:FindFirstChild("CarryDrops")
	check(folder ~= nil and folder:FindFirstChild(dropId) ~= nil, "2d allumé : son modèle est toujours dans Workspace/CarryDrops")
	check(Carry.PickUpDrop(B, dropId) == true and Carry.IsCarrying(B) and Carry.GetDrop(dropId) == nil, "2e allumé : Bob le ramasse, il quitte le sol")
	check(folder == nil or folder:FindFirstChild(dropId) == nil, "2f allumé : modèle retiré au ramassage")
	Carry.Consume(B)
	flush()
else
	check(Carry.GetDrop(dropId) == nil, "2b coupé : parti à 91 s, comme avant")
end

section("3. Coup de batte (pas une capture) : inchangé")
local p2 = payloadOf(2)
check(Carry.StartCarry(A, p2) == true, "3a Alice porte un autre objet")
flush()
local t1 = now()
local batDrop = Carry.Drop(A, Vector3.new(100, 0, 2))
flush()
check(batDrop ~= nil and Carry.GetDrop(batDrop) == p2, "3b batte : l'objet tombe")
advance(89 - (now() - t1))
check(Carry.GetDrop(batDrop) ~= nil, "3c batte : encore au sol à 89 s")
advance(2)
check(Carry.GetDrop(batDrop) == nil, "3d batte : parti à 91 s, allumé comme coupé")

section("4. Autre raison que « Caught » : inchangé")
local p3 = payloadOf(3)
check(Carry.StartCarry(A, p3) == true, "4a Alice porte un troisième objet")
flush()
check(Carry.Fail(A, "Died") == true and Carry.DropIdOf(p3) == nil, "4b mort (« Died ») : rien ne tombe, comme avant")
summary("banc clement1412 sol " .. S_PASS)
