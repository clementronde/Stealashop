--!nocheck
-- Banc correctifsvol, partie « evenement » : voir run.sh. Vrais StoreHeistService, CarryService, FortuneTowerService sur le
-- faux Roblox du banc a202. CV_PASS = "on" (HeistFixes2212 allumé) ou "off" (coupé : comportement d'avant).
-- B1 : rayon d'événement (Lifetime = 60) et ouverture commencée avant l'heure ; C3 : erreur au milieu de StartCarry.
-- Attentes en littéraux : 60 s de vie, montée 0,6 + 2 s au plus, réserve 5 s, maintien d'un Commun lu dans Config.
local ON = CV_PASS == "on"
moduleScript(SERVICES, "FortuneTowerService", "server/Services/FortuneTowerService.luau")
local spot = make("Part", { Name = "FVSpot", Anchored = true, Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(300, 0, 0), CanCollide = false, CanQuery = false, Transparency = 1 }, MAP)
addTag(spot, "FortuneVaultSpawn")
startAll(true)
local Features = sharedModule("Config/Features")
local Fortune = serverModule("FortuneTowerService")
local Stats = serverModule("StatsService")
local A = player("Ana", Vector3.new(400, 3, -40))
local B = player("Bob", Vector3.new(440, 3, -40))
flush()

section("0. Réglages (" .. CV_PASS .. ")")
if ON then
	check(Features.HeistFixes2212 == true and Features.HeistFixes2212Dev == true, "0a HeistFixes2212 et …Dev allumés")
else
	check(not Features.HeistFixes2212 and not Features.HeistFixes2212Dev, "0a HeistFixes2212 et …Dev coupés (ou absents)")
end
check(SO.ReserveTime == 5 and SO.FlapsTime == 0.6 and SO.RiseMax == 2, "0b réserve 5 s, rabats 0,6 s, montée 2 s au plus")

local function shelfOf(id)
	for _, m in CollectionService:GetTagged("EventShelf") do
		if m:GetAttribute("StoreId") == id and m.Parent ~= nil and not isDestroyed(m) then
			return m
		end
	end
	return nil
end
local count = 0
-- Rayon neuf de 3 caisses Communes, 60 s de vie. Rend l'id, le modèle et l'heure de sa fin.
local function newShelf()
	count += 1
	local id = "Truck_CV" .. count
	local spots = {}
	for i = 1, 3 do
		spots[i] = { CFrame = CFrame.new(400 + 6 * i, 0.5, -20), Rarity = "Common" }
	end
	local model = Heist.AddEventShelf({ Id = id, Zone = 1, Spots = spots, Lifetime = 60 })
	flush()
	return id, model, now() + 60
end
local function till(t)
	if t > now() then
		advance(t - now())
	end
end
local HOLD = sharedModule("Config/ShelfBoxes").GrabTime("Common") + 0.05
-- `p` ouvre la caisse n° 1 : maintien fini `before` s avant la fin du rayon, chance ×30 (montée de 2 s).
local function openLate(p, shelf, ends, before)
	Heist.AdminLuckBoost = function()
		return 30
	end
	standAt(p, shelf, 1)
	till(ends - before - HOLD)
	local box = openBox(p, shelf, 1)
	Heist.AdminLuckBoost = nil
	return box
end
-- Prise de l'objet du rayon n° 1 ; false aussi quand le rayon n'existe plus.
local take = takeItem
local function takeItem(p, store, n)
	return store.Parent ~= nil and not isDestroyed(store) and take(p, store, n)
end
local function drop(p)
	if Carry.IsCarrying(p) then
		Carry.Consume(p)
	end
	flush()
end

section("1. B1 : ouverture commencée 1 s avant la fin du rayon")
local id, shelf, ends = newShelf()
local box = openLate(A, shelf, ends, 1)
check(isOpening(box) and box:GetAttribute("ShelfOpenBy") == A.UserId, "1a la caisse s'ouvre avant l'heure")
local revealAt = box:GetAttribute("ShelfRevealAt") - box:GetAttribute("ShelfOpenAt")
check(revealAt > 1.5 and revealAt <= 2.6 + 1e-6, `1b l'objet sort après l'heure du rayon ({revealAt} s de montée)`)
till(ends + 0.4)
if ON then
	check(shelfOf(id) ~= nil and boxAt(shelf, 1) == box, "1c à l'heure : la caisse en cours d'ouverture reste")
	check(boxAt(shelf, 2) == nil and boxAt(shelf, 3) == nil, "1d à l'heure : les caisses fermées partent, comme prévu")
	moveTo(B, Vector3.new(412, 3, -23), Vector3.new(0, 0, 1))
	fireAs(B, "OpenShelfBox", id .. "/02", "Begin")
	advance(HOLD)
	fireAs(B, "OpenShelfBox", id .. "/02", "End")
	flush()
	check(itemCount(shelf) == 0 and boxCount(shelf) <= 1, "1e après l'heure : aucune ouverture neuve pour Bob")
	till(ends + 2.4)
	local item = itemAt(shelf, 1)
	check(item ~= nil and item:GetAttribute("ShelfReservedBy") == A.UserId, "1f l'objet sort, réservé à Ana")
	local shown = item and item:GetAttribute("ItemId")
	check(takeItem(A, shelf, 1), "1g Ana prend son objet")
	local payload = Carry.GetPayload(A)
	check(payload ~= nil and shown ~= nil and payload.ItemId == shown, "1h elle porte l'objet qu'elle a vu (" .. tostring(shown) .. ")")
	advance(0.6)
	check(shelfOf(id) == nil, "1i objet pris : le rayon disparaît")
	check(Carry.IsCarrying(A), "1j l'objet reste porté après le retrait du rayon")
else
	check(shelfOf(id) == nil, "1c coupé : rayon retiré pendant l'ouverture, comme avant (le défaut)")
	advance(3)
	check(not Carry.IsCarrying(A) and itemCount(shelf) == 0, "1d coupé : Ana n'a rien, comme avant")
end
drop(A)

section("2. B1 : objet déjà sorti, maintien de la prise en cours à l'heure du retrait")
id, shelf, ends = newShelf()
openLate(A, shelf, ends, 3)
till(ends - 0.1)
check(itemAt(shelf, 1) ~= nil, "2a objet sorti avant l'heure, encore réservé")
local got = takeItem(A, shelf, 1)
check(got == ON, if ON then "2b la prise commencée aboutit" else "2b coupé : la prise échoue, comme avant")
drop(A)
advance(0.6)
check(shelfOf(id) == nil, "2c le rayon disparaît")

section("3. B1 : personne n'ouvre, le rayon part à l'heure")
id, shelf, ends = newShelf()
till(ends - 0.2)
check(shelfOf(id) ~= nil and boxCount(shelf) == 3, "3a 0,2 s avant : 3 caisses")
till(ends + 0.05)
check(shelfOf(id) == nil, "3b à l'heure : retiré tout de suite")

section("4. B1 : attente bornée")
id, shelf, ends = newShelf()
openLate(A, shelf, ends, 0.5)
till(ends + 2.6 + 5 + 0.6)
check(shelfOf(id) == nil and not Carry.IsCarrying(A), "4a objet jamais pris : retiré à la fin des 5 s de réserve")
id, shelf, ends = newShelf()
openLate(A, shelf, ends, 0.5)
A.Character:FindFirstChild("Humanoid").Health = 0
till(ends + 2.6 + 5 + 0.6)
check(shelfOf(id) == nil and not Carry.IsCarrying(A), "4b ouvreuse morte : retiré, rien de donné")
spawnCharacter(A, Vector3.new(400, 3, -40))
flush()
local C = player("Cleo", Vector3.new(400, 3, -40))
flush()
id, shelf, ends = newShelf()
openLate(C, shelf, ends, 0.5)
till(ends + 0.2)
check((shelfOf(id) ~= nil) == ON, "4c ouvreuse présente : " .. (if ON then "le rayon l'attend" else "coupé, déjà retiré"))
leave(C)
advance(0.6)
check(shelfOf(id) == nil, "4d ouvreuse partie du serveur : retiré tout de suite")
-- Ouverture qui ne finit jamais (montée de 600 s) : le plafond retire le rayon.
local realDelay = SOS.revealDelay
SOS.revealDelay = function()
	return 600
end
id, shelf, ends = newShelf()
local stuck = openLate(A, shelf, ends, 0.5)
SOS.revealDelay = realDelay
check(isOpening(stuck), "4e ouverture bloquée en cours")
till(ends + 20)
check(shelfOf(id) == nil, "4f ouverture bloquée : retiré au plus tard 20 s après l'heure")

section("5. B1 : la nuit et le retrait demandé par l'événement")
id, shelf, ends = newShelf()
openLate(A, shelf, ends, 0.5)
till(ends + 0.3)
Heist.RemoveEventShelvesWhere(function()
	return true
end)
flush()
check(shelfOf(id) == nil, "5a la nuit retire tout de suite, même pendant l'attente")
id, shelf, ends = newShelf()
openLate(A, shelf, ends, 30)
check(Heist.RemoveEventShelf(id) == true, "5b RemoveEventShelf rend true")
flush()
if ON then
	check(shelfOf(id) ~= nil and boxCount(shelf) == 1, "5c l'ouverture en cours est attendue, les autres caisses partent")
	check(Heist.RemoveEventShelf(id) == true and shelfOf(id) ~= nil, "5d un 2e appel ne coupe pas l'attente")
	advance(2.7)
	check(takeItem(A, shelf, 1), "5e l'objet est donné")
	advance(0.6)
	check(shelfOf(id) == nil, "5f puis le rayon disparaît")
else
	check(shelfOf(id) == nil, "5c coupé : retiré tout de suite, comme avant")
end
drop(A)

section("6. B1 : la Fortune Tower (vraie), ouverture 1 s avant son retrait")
local okS = Fortune.Force("Spawn")
flush()
local okO, msg = Fortune.Force("Open")
flush()
local opened = now()
local number = okS and okO and string.match(msg, "%d+")
id = "Truck_Fortune_" .. tostring(number)
shelf = shelfOf(id)
check(shelf ~= nil and boxCount(shelf) == 6, "6a coffre ouvert, 6 caisses")
local vault = nil
for _, m in Workspace:GetDescendants() do
	if m:GetAttribute("OpenedAt") ~= nil and m:IsA("Model") then
		vault = m
	end
end
local rarity = boxAt(shelf, 1):GetAttribute("BoxRarity")
local hold = sharedModule("Config/ShelfBoxes").GrabTime(rarity) + 0.05
standAt(A, shelf, 1)
till(opened + 60 - 0.3 - hold)
box = openBox(A, shelf, 1)
check(isOpening(box), "6b caisse ouverte 0,3 s avant l'heure")
till(opened + 60.05)
check(vault ~= nil and isDestroyed(vault), "6c le coffre part à l'heure (60 s), comme avant")
waitFor(function()
	return itemAt(shelf, 1) ~= nil
end, 3)
check((itemAt(shelf, 1) ~= nil) == ON, "6d l'objet " .. (if ON then "sort quand même" else "ne sort pas, comme avant"))
check(takeItem(A, shelf, 1) == ON, "6e l'objet " .. (if ON then "est donné" else "est perdu, comme avant"))
drop(A)
advance(0.6)
check(shelfOf(id) == nil, "6f rayon retiré")

section("7. C3 : StartCarry échoue après avoir inscrit le portage")
-- Erreur provoquée dans le vrai CarryService : StatsService.SetSpeedModifier (clé « Carry ») lève une erreur.
local realSet = Stats.SetSpeedModifier
local broken = false
Stats.SetSpeedModifier = function(p, key, value, ...)
	if broken and key == "Carry" and value ~= nil then
		error("panne provoquée par le banc")
	end
	return realSet(p, key, value, ...)
end
local function copies(p, store, n)
	return (if Carry.IsCarrying(p) then 1 else 0) + (if itemAt(store, n) ~= nil then 1 else 0)
end
id, shelf, ends = newShelf()
openLate(A, shelf, ends, 40)
advance(2.7)
broken = true
takeItem(A, shelf, 1)
broken = false
check(copies(A, shelf, 1) == (if ON then 1 else 2), `7a rayon d'événement : {copies(A, shelf, 1)} exemplaire(s) ({if ON then "1 attendu" else "coupé : 2, le défaut"})`)
if ON then
	check(not Carry.IsCarrying(A) and A:GetAttribute("Carrying") == nil, "7b Ana ne porte rien, mains libres")
	check(takeItem(A, shelf, 1) and copies(A, shelf, 1) == 1, "7c nouvel essai : elle le prend, un seul exemplaire")
end
drop(A)
Heist.RemoveEventShelvesWhere(function()
	return true
end)
-- Même panne à la fin de la cinématique d'un magasin (finishReveal).
local window = STORE_A:FindFirstChild("Window")
for _ = 1, 30 do
	if STORE_A:GetAttribute("HeistOpen") == true then
		break
	end
	equipCasse(A)
	moveTo(A, Vector3.new(window.Position.X, 3, window.Position.Z - 3), Vector3.new(0, 0, 1))
	fireAs(A, "HitWindow", window:GetAttribute("WindowId"))
	advance(0.3)
end
check(STORE_A:GetAttribute("HeistOpen") == true, "7d magasin A cassé")
advance(0.5)
local _, ev = startReveal(A, STORE_A, 1)
check(ev ~= nil, "7e cinématique lancée")
if ev then
	broken = true
	advance(0.3)
	revealDone(A, ev.args[10])
	broken = false
	check(copies(A, STORE_A, 1) == (if ON then 1 else 2), `7f magasin : {copies(A, STORE_A, 1)} exemplaire(s) ({if ON then "1 attendu" else "coupé : 2, le défaut"})`)
	if ON then
		check(not Carry.IsCarrying(A) and itemAt(STORE_A, 1):GetAttribute("ShelfReservedBy") == A.UserId, "7g l'objet attend Ana sur le rayon, réservé")
	end
end
summary("banc correctifsvol evenement " .. CV_PASS)
