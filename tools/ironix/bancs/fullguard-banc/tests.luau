--!nocheck
-- Banc fullguard (audit 13/12 n° 10) : inventaire plein (faux DisplayService.HasInventoryRoom = false) au moment
-- d'ouvrir un colis. Attendu, garde allumée : aucune ouverture (ni cinématique ni montée de la chance), colis resté sur
-- le rayon, message « Your inventory is full: make room before opening a box. » (un seul pour le début et la fin du
-- maintien) ; place faite : l'ouverture part. Coupée : comme avant (l'ouverture part, aucun message). Attentes en littéraux.
local ON = FULL_MODE ~= "coupe"
moduleScript(SERVICES, "DisplayService", "stub/DisplayServiceFull")
startAll(true)
local Features = sharedModule("Config/Features")
local ProductIds = sharedModule("Config/ProductIds")
local A = player("Alice", Vector3.new(60, 3, 10))
local C = player("Carol", Vector3.new(40, 3, 50))
flush()
local MSG = "Your inventory is full: make room before opening a box."

section("0. Réglages (" .. FULL_MODE .. ")")
check(ProductIds.IsDev == (FULL_MODE == "dev"), "0a ProductIds.IsDev = " .. tostring(FULL_MODE == "dev"))
if FULL_MODE == "on" then
	check(Features.UnboxFullInventoryGuard == true, "0b UnboxFullInventoryGuard = true")
else
	check(Features.UnboxFullInventoryGuard == false and Features.UnboxFullInventoryGuardDev == true, "0b UnboxFullInventoryGuard = false (remis par le banc), …Dev = true")
end
check(FILE_ON == true, "0d fichier tel quel : UnboxFullInventoryGuard = true (PROD = DEV, Cantin 17/12)")
check(SERVICES:FindFirstChild("DisplayService") ~= nil, "0c faux DisplayService posé")

section("1. Magasin PNJ, inventaire plein : ouverture du colis du rayon 1")
reopen(A, STORE_A)
FULL_INVENTORY[A] = true
local t1 = now()
local box1, ev1 = startReveal(A, STORE_A, 1)
check(box1 ~= nil, "1a un colis sur le rayon 1")
local sent1 = #notifiesSince(MSG, t1, A)
if ON then
	check(ev1 == nil and #revealsOf(A) == 0, "1b aucune cinématique (RevealStarted : " .. #revealsOf(A) .. ")")
	check(not protected(A) and not Carry.IsCarrying(A), "1c Alice ni protégée ni porteuse")
	check(boxAt(STORE_A, 1) == box1 and box1.Parent ~= nil, "1d colis toujours sur le rayon")
	check(sent1 == 1, "1e un seul message pour le début et la fin du maintien (lu " .. sent1 .. ")")
	section("2. Place faite : la même ouverture part")
	FULL_INVENTORY[A] = nil
	local t2 = now()
	local _, ev2 = startReveal(A, STORE_A, 1)
	check(ev2 ~= nil and #revealsOf(A) == 1, "2a cinématique lancée (RevealStarted : " .. #revealsOf(A) .. ")")
	check(#notifiesSince(MSG, t2, A) == 0, "2b aucun message")
else
	check(ev1 ~= nil and #revealsOf(A) == 1, "1b coupé : la cinématique part, comme avant (RevealStarted : " .. #revealsOf(A) .. ")")
	check(sent1 == 0, "1e coupé : aucun message (lu " .. sent1 .. ")")
end

section("3. Rayon d'événement (camion, fourgon, Fortune Tower), inventaire plein")
local shelf = Heist.AddEventShelf({
	Id = "Truck_FullGuard",
	Zone = 1,
	Spots = { { CFrame = CFrame.new(40, 0.5, 44), Rarity = "Common" } },
	Lifetime = 600,
})
flush()
check(shelf ~= nil, "3a rayon d'événement posé")
local eventBox = nil
if shelf then
	for _, m in shelf:FindFirstChild("ShelfBoxes"):GetChildren() do
		if m:GetAttribute("SlotId") == "Truck_FullGuard/01" then
			eventBox = m
		end
	end
end
check(eventBox ~= nil, "3b colis Truck_FullGuard/01 posé")
FULL_INVENTORY[C] = true
moveTo(C, Vector3.new(40, 3, 47), Vector3.new(0, 0, -1))
flush()
local t3 = now()
fireOpen(C, "Truck_FullGuard/01")
local sent3 = #notifiesSince(MSG, t3, C)
if ON then
	check(eventBox ~= nil and not isOpening(eventBox), "3c pas d'ouverture (ShelfOpenState : " .. tostring(eventBox and eventBox:GetAttribute("ShelfOpenState")) .. ")")
	check(sent3 == 1, "3d un seul message (lu " .. sent3 .. ")")
	FULL_INVENTORY[C] = nil
	local t4 = now()
	advance(3.1) -- au-delà de l'intervalle des messages : aucun message ne doit venir pour une autre raison
	fireOpen(C, "Truck_FullGuard/01")
	check(eventBox ~= nil and isOpening(eventBox), "3e place faite : l'ouverture part")
	check(#notifiesSince(MSG, t4, C) == 0, "3f aucun message")
else
	check(eventBox ~= nil and isOpening(eventBox), "3c coupé : l'ouverture part, comme avant")
	check(sent3 == 0, "3d coupé : aucun message (lu " .. sent3 .. ")")
end
summary("banc fullguard " .. FULL_MODE)
