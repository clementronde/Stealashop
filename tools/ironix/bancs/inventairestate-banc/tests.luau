--!nocheck
-- Banc du renvoi de l'état d'inventaire (13/12, audit I2x). Scénarios « lost » (interrupteur allumé) et « off » (coupé).
-- Attentes en littéraux : 2 chocolats Z1_ChocolatDeDubai au profil, 1 envoi InventoryStateText par arrivée, +1 au plus après la demande.
moduleScript(CONTROLLERS, "InventoryStateController", "client/Controllers/InventoryStateController.luau")

local InventoryState = sharedModule("InventoryState")
advance(1000)
startServer()

local function sends()
	return #remotes("InventoryStateText")
end
local function cans(player)
	local n = 0
	for _, e in InventoryState.Decode(player:GetAttribute(InventoryState.Attribute)).Items do
		if e.ItemId == "Z1_ChocolatDeDubai" then
			n += 1
		end
	end
	return n
end

section("premier envoi perdu : le client arrive après")
local data = newProfile()
addItem(data, "b1", "Z1_ChocolatDeDubai", nil, 1, 2)
addItem(data, "b2", "Z1_ChocolatDeDubai", nil, 1, 3)
local ada = join("Ada", data)
advance(1.5)
check(sends() == 1, "un envoi à l'arrivée (attendu 1)")
check(ada:GetAttribute(InventoryState.Attribute) == nil, "client pas encore là : rien reçu")
startClient(ada)
advance(1.5)
if SCENARIO == "lost" then
	check(cans(ada) == 2, "après le démarrage du client : ses 2 chocolats sont là (attendu 2)")
	check(sends() == 2, "un seul envoi de plus (attendu 2)")
	fireAs(ada, "InventoryStateAsk")
	advance(1.5)
	check(sends() == 2, "deuxième demande : ignorée (attendu 2)")
else
	check(cans(ada) == 0, "coupé : l'envoi perdu reste perdu (attendu 0)")
	check(sends() == 1, "coupé : aucun renvoi (attendu 1)")
end

section("un changement ensuite part normalement")
addItem(dataOf(ada), "b3", "Z1_ChocolatDeDubai", nil, 1, 4)
InventoryService.Refresh(ada)
advance(1.5)
if SCENARIO == "lost" then
	check(cans(ada) == 3, "3 chocolats après l'ajout (attendu 3)")
	check(sends() == 3, "un envoi pour le changement (attendu 3)")
else
	check(cans(ada) == 3, "3 chocolats après l'ajout (attendu 3)")
	check(sends() == 2, "un envoi pour le changement (attendu 2)")
end

section("un autre joueur qui arrive : un seul envoi pour lui")
local data2 = newProfile()
addItem(data2, "c1", "Z1_ChocolatDeDubai", nil, 1, 2)
local before = sends()
local bob = join("Bob", data2)
advance(1.5)
check(sends() == before + 1, "Bob : un seul envoi (attendu un de plus que avant)")

summary(`scénario {SCENARIO}`)
