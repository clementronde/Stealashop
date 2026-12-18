--!nocheck
-- Banc nuitnettoie (Cantin 18/12, Features.NightClearsCorridor / …Dev) : à la tombée de la nuit, tout objet au sol non
-- porté côté couloir disparaît comme à la fin de sa durée de vie, ainsi que les rayons d'événement côté couloir. Harnais
-- d'a426 (zone safe : x de −425 à 25 ; couloir : x > 25 ; pas de mur de nuit : côté = volumes SafeZone).
--   Recensés (couloir) : objet de la pluie (PlaceItemDrop, 60 s), objet tombé à une capture (Fail « Caught », sans limite
--   avec GuardDropForever), objet tombé d'un coup de batte (Drop, 15 s), rayon d'événement (camion, fourgon, Fortune Tower :
--   AddEventShelf). Gardés : objet au sol dans la zone safe, objet au sol dans une boutique, rayon d'événement côté safe,
--   objet porté dans la zone safe, objet porté dans le couloir (noteleport : pas de téléportation).
--   on / noteleport : les quatre recensés disparaissent (OnDropExpired pour les trois objets, rien en double, rien au profil).
--   off : rien ne disparaît (comme avant).

startServer()
setStrict(true)
local Features = sharedModule("Config/Features")
local Items = sharedModule("Config/Items")
local S = SCENARIO
local CLEARS = S ~= "off"
local TELEPORT = S ~= "noteleport"

section(`C0 Réglages ({S})`)
check(Features.NightClearsCorridor == CLEARS, `C0a Features.NightClearsCorridor = {Features.NightClearsCorridor}`)
check(Features.NightTeleportHome == TELEPORT, `C0b Features.NightTeleportHome = {Features.NightTeleportHome}`)
check(Features.GuardDropForever == false, "C0c Features.GuardDropForever = false (Cantin 18/12 : 90 s au sol puis retour)")

local ada = join("Ada", newProfile())
local bobData = newProfile()
local bob = join("Bob", bobData)
local cara = join("Cara", newProfile())
local dan = join("Dan", newProfile())
advance(1)

local item = Items.List[1]
local n = 0
local function payload()
	n += 1
	return {
		Kind = "NPCItem",
		ItemId = item.Id,
		Rarity = item.Rarity,
		Zone = 1,
		StoreId = "BancNuitNettoie", -- aucun magasin : ni vigile de jour, ni retour sur un vrai rayon
		SlotId = `BancNuitNettoie/{n}`,
		Luck = 1,
	}
end

local expired = {}
Carry.OnDropExpired(function(dropId)
	expired[dropId] = (expired[dropId] or 0) + 1
end)

-- Objets au sol côté couloir.
local rainPayload = payload()
local rainId = Carry.PlaceItemDrop(rainPayload, Vector3.new(160, 0, 10), 60)
place(bob, Vector3.new(130, 3, -10))
place(dan, Vector3.new(200, 3, 5))
place(ada, Vector3.new(230, 3, -5))
place(cara, HUB_CENTER)
settle()
local caughtPayload = payload()
check(Carry.StartCarry(bob, caughtPayload) == true, "C0d Bob porte un objet")
Carry.Fail(bob, "Caught")
local caughtId = Carry.DropIdOf(caughtPayload)
local batPayload = payload()
check(Carry.StartCarry(dan, batPayload) == true, "C0e Dan porte un objet")
local batId = Carry.Drop(dan, Vector3.new(200, 0, 5))
-- Objets au sol côté safe : zone safe, boutique.
local safePayload = payload()
local safeId = Carry.PlaceItemDrop(safePayload, Vector3.new(-150, 0, 25), 60)
local shopPoint = SHOPS[1].S.center - Vector3.new(0, 3, 0)
local shopPayload = payload()
local shopId = Carry.PlaceItemDrop(shopPayload, shopPoint, 60)
-- Objets portés : Cara dans la zone safe, Ada dans le couloir.
local caraPayload = payload()
check(Carry.StartCarry(cara, caraPayload) == true, "C0f Cara porte un objet (zone safe)")
local adaPayload = payload()
check(Carry.StartCarry(ada, adaPayload) == true, "C0g Ada porte un objet (couloir)")
-- Rayons d'événement : un côté couloir (camion), un côté safe (témoin du filtre).
local function shelf(id, at)
	return Heist.AddEventShelf({
		Id = id,
		Zone = 1,
		Spots = { { CFrame = CFrame.new(at), Rarity = item.Rarity } },
		Lifetime = 600,
	})
end
local truckShelf = shelf("Truck_BancNettoie", Vector3.new(170, 0, -15))
local safeShelf = shelf("Truck_BancSafe", Vector3.new(-150, 0, -20))

check(rainId ~= nil and caughtId ~= nil and batId ~= nil and safeId ~= nil and shopId ~= nil, "C0h cinq objets au sol")
check(truckShelf ~= nil and truckShelf.Parent == Workspace and safeShelf ~= nil, "C0i deux rayons d'événement posés")
local dropsFolder = Workspace:FindFirstChild("CarryDrops")
local function onGround(id)
	return id ~= nil and Carry.GetDrop(id) ~= nil and dropsFolder:FindFirstChild(id) ~= nil
end
local function goneClean(id)
	return id ~= nil and Carry.GetDrop(id) == nil and dropsFolder:FindFirstChild(id) == nil
end
local itemsBefore = 0
for _ in bobData.Items do
	itemsBefore += 1
end

Night.SkipTo("Night", 60)
advance(2) -- moins que les 15 s d'un coup de batte : rien n'expire de lui-même

section(`C1 Tombée de la nuit ({S})`)
check(Night.IsNight(), "C1a c'est la nuit")
if CLEARS then
	for _, case in { { "pluie", rainId }, { "capture (sans limite)", caughtId }, { "coup de batte", batId } } do
		check(goneClean(case[2]), `C1b objet {case[1]} retiré du sol et du dossier CarryDrops`)
		check(expired[case[2]] == 1, `C1c objet {case[1]} : OnDropExpired une fois (lu {expired[case[2]]})`)
	end
	check(truckShelf.Parent == nil, "C1d rayon d'événement côté couloir retiré")
	check(Workspace:FindFirstChild("EventShelf_Truck_BancNettoie") == nil, "C1e plus de modèle EventShelf_Truck_BancNettoie")
	check(logCount("couloir vidé : 3 objet(s) au sol, 1 rayon(s) d'événement") == 1, "C1f journal de la nuit : 3 objets, 1 rayon")
else
	for _, case in { { "pluie", rainId }, { "capture", caughtId }, { "coup de batte", batId } } do
		check(onGround(case[2]), `C1b objet {case[1]} toujours au sol (coupé : comme avant)`)
		check(expired[case[2]] == nil, `C1c objet {case[1]} : pas d'OnDropExpired`)
	end
	check(truckShelf.Parent == Workspace, "C1d rayon d'événement côté couloir toujours là (coupé)")
	check(logCount("couloir vidé") == 0, "C1f aucun nettoyage au journal")
end

section(`C2 Ce qui ne bouge pas ({S})`)
check(onGround(safeId) and expired[safeId] == nil, "C2a objet au sol dans la zone safe : toujours là")
check(onGround(shopId) and expired[shopId] == nil, "C2b objet au sol dans une boutique : toujours là")
check(safeShelf.Parent == Workspace, "C2c rayon d'événement côté safe : toujours là")
check(Carry.IsCarrying(cara) and Carry.GetPayload(cara) == caraPayload, "C2d Cara (zone safe) porte toujours son objet")
if TELEPORT then
	check(not Carry.IsCarrying(ada), "C2e Ada téléportée chez elle : portage perdu (NightTeleportHome, règle d'avant)")
else
	check(Carry.IsCarrying(ada) and Carry.GetPayload(ada) == adaPayload, "C2e Ada (couloir, sans téléportation) porte toujours son objet")
	check(Carry.DropIdOf(adaPayload) == nil, "C2f objet d'Ada jamais posé au sol")
end
local itemsAfter = 0
for _ in bobData.Items do
	itemsAfter += 1
end
check(itemsAfter == itemsBefore, `C2g aucun objet ajouté au profil de Bob ({itemsBefore} → {itemsAfter})`)

section(`C3 Après ({S})`)
advance(20)
if CLEARS then
	for _, id in { rainId, caughtId, batId } do
		check(expired[id] == 1 and goneClean(id), `C3a {id} : pas de seconde expiration, pas de retour au sol`)
	end
	check(Carry.DropIdOf(rainPayload) == nil and Carry.DropIdOf(caughtPayload) == nil and Carry.DropIdOf(batPayload) == nil, "C3b aucun payload encore au sol")
	-- Un payload retiré peut de nouveau être posé (plus « tenu »), preuve qu'aucun fantôme ne reste côté serveur.
	check(Carry.PlaceItemDrop(rainPayload, Vector3.new(160, 0, 10), 60) ~= nil, "C3c objet de la pluie plus tenu (aucun fantôme)")
else
	check(onGround(caughtId), "C3a coupé : l'objet de capture (sans limite) est toujours au sol")
end

summary(`scénario nuitnettoie {S}`)
