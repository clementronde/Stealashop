-- Banc abuseaction : voir run.sh. Attentes en littéraux : vagues à 10, 120 et 230 s du début, 3 au plus ; caisses 3 s après le
-- début d'une vague de DISCO, retirées 75 s plus tard ; météore touchable après 2,5 s, parti à 62,5 s ; 30 coups par joueur
-- présent partagés entre les météores (1 pour 2 joueurs) ; 5 coups pour avoir droit à une caisse.
for zone, x in { [2] = 200, [3] = 330, [6] = 600 } do
	buildStore(`STORE_Z{zone}_Nord`, zone, x, 1)
	buildStore(`STORE_Z{zone}_Sud`, zone, x, -1)
end
for _, store in STORES do -- largeur des vrais volumes Bounds (67,5 studs, relevé DEV du 23/12)
	local bounds = store:FindFirstChild("Bounds")
	bounds.Size = Vector3.new(67.5, bounds.Size.Y, bounds.Size.Z)
end
-- Pièges de placement : une zone safe sur la moitié est de la rue de la zone 2, un magasin sans toit sur celle de la zone 3.
local trap = make("Part", { Name = "SafeZoneZ2", Anchored = true, CanCollide = false, CanQuery = false, Transparency = 1, Size = Vector3.new(40, 30, 60), CFrame = CFrame.new(221, 10, 0) }, MAP)
addTag(trap, "SafeZone")
local third = make("Model", { Name = "STORE_Z3_Milieu" }, MAP)
third.PrimaryPart = make("Part", { Name = "Floor", Anchored = true, Size = Vector3.new(14, 1, 34), CFrame = CFrame.new(338, -0.49, 0) }, third)
make("Part", { Name = "Bounds", Anchored = true, CanCollide = false, CanQuery = false, Transparency = 1, Size = Vector3.new(14, 12, 34), CFrame = CFrame.new(338, 6, 0) }, third)
third:SetAttribute("Zone", 3)
addTag(third, "NPCStore")
moduleScript(SERVICES, "AdminAbuseService", "stub/AdminAbuseService")
moduleScript(SERVICES, "TelemetryService", "stub/TelemetryService")
moduleScript(SERVICES, "ItemRainService", "server/Services/ItemRainService.luau")
moduleScript(SERVICES, "EventActionsService", "server/Services/EventActionsService.luau")
startAll(true)
local Night = serverModule("NightCycleService")
local Actions = serverModule("EventActionsService")
local Rain = serverModule("ItemRainService")
local Zones = sharedModule("Config/Zones")
Workspace:SetAttribute("NightFallsAt", Workspace:GetServerTimeNow() + 1e6)

local function join(name, zone, x)
	local p = player(name, Vector3.new(x or 400, 3, 0))
	PROFILES[p].BestHeistZone = zone
	return p
end
local A, B, C, D = join("Ana", 0), join("Bob", 3), join("Cid", 6), join("Dan", 1)
flush()

local function launch(theme, ago, seconds)
	local at = Workspace:GetServerTimeNow() - (ago or 0)
	THEME = { Theme = theme, StartsAt = at }
	Workspace:SetAttribute("AdminAbuseTheme", theme)
	Workspace:SetAttribute("AdminAbuseThemeEndsAt", at + (seconds or 360))
	return at
end
local function stop()
	THEME = nil
	Workspace:SetAttribute("AdminAbuseTheme", nil)
	Workspace:SetAttribute("AdminAbuseThemeEndsAt", nil)
	advance(1)
end
local function till(t)
	local left = t - Workspace:GetServerTimeNow()
	if left > 0 then
		advance(left)
	end
end
local function shelves()
	local list = {}
	for _, m in CollectionService:GetTagged("EventShelf") do
		if m.Parent ~= nil and not isDestroyed(m) and string.find(m:GetAttribute("StoreId"), "Truck_EventAction_", 1, true) == 1 then
			table.insert(list, m)
		end
	end
	return list
end
local function zoneOfShelf(shelf)
	local box = boxAt(shelf, 1)
	return if box then box:GetAttribute("BoxZone") or 1 else nil
end
local function shelvesOf(zone)
	local list = {}
	for _, shelf in shelves() do
		if zoneOfShelf(shelf) == zone then
			table.insert(list, shelf)
		end
	end
	return list
end
local function ball()
	return Workspace:FindFirstChild("EventDiscoBall")
end
local function meteors()
	local list = {}
	for _, m in Workspace:GetChildren() do
		if m.Name == "EventMeteor" then
			table.insert(list, m)
		end
	end
	return list
end
local function targets()
	local n = 0
	for _, m in meteors() do
		n += if hasTag(m, "HitTarget") then 1 else 0
	end
	return n
end
local function drop(p)
	if Carry.IsCarrying(p) then
		Carry.Consume(p)
	end
	flush()
end
local function tries(p, shelf) -- la caisse s'ouvre-t-elle pour lui ?
	return isOpening(openBox(p, shelf, 1))
end
local function told(p, text, since)
	return #notifiesSince(text, since, p) > 0
end

if not ON then
	section("Coupé : comme avant")
	launch("Disco")
	advance(130)
	check(#shelves() == 0 and ball() == nil, "DISCO : ni boule, ni caisse")
	launch("MeteorShower")
	advance(130)
	check(#shelves() == 0 and #meteors() == 0 and targets() == 0, "METEOR SHOWER : ni météore, ni cible")
	check(#notifies("DISCO") == 0 and #notifies("METEOR") == 0, "aucun message")
	Heist.AddEventShelf({ Id = "Truck_7", Zone = 1, Spots = { { CFrame = CFrame.new(400, 0, -10), Rarity = "Common" } }, Lifetime = 60 })
	flush()
	check(tries(A, Workspace:FindFirstChild("EventShelf_Truck_7")), "une caisse de camion s'ouvre comme avant")
	summary("banc abuseaction off")
	return
end

section("1. Place : rue libre d'une zone, jamais en zone safe ni dans un magasin")
do
	local counts, bad = {}, {}
	for zone = 1, #Zones do
		counts[zone] = 0
		for _ = 1, 60 do
			local spot = Rain.FindSpotIn({ Zone = zone, Taken = {}, Spacing = 0, Clearance = 3 })
			if spot then
				counts[zone] += 1
				local x, z = spot.X, spot.Z
				if math.abs(z) > 17 then table.insert(bad, `façade {spot}`) end
				if zone == 2 and x >= 201 then table.insert(bad, `zone safe {spot}`) end
				if zone == 3 and x >= 331 and x <= 345 then table.insert(bad, `magasin {spot}`) end
			end
		end
	end
	check(counts[1] >= 50 and counts[2] >= 40 and counts[3] >= 40 and counts[6] >= 50, `1a des points en zones 1, 2, 3, 6 ({counts[1]}, {counts[2]}, {counts[3]}, {counts[6]} sur 60)`)
	check(counts[4] == 0 and counts[5] == 0, "1b rien en zones 4 et 5, sans magasin ici")
	check(#bad == 0, `1c aucun point interdit ({#bad} : {bad[1]})`)
end

section("2. DISCO, vague 1 : une caisse par joueur, chacun la sienne")
local at = launch("Disco")
till(at + 9)
check(ball() == nil and #shelves() == 0, "2a rien avant 10 s")
till(at + 11)
check(ball() ~= nil and #shelves() == 0, "2b la boule arrive d'abord")
check(#notifies("DISCO: the ball drops crates in Zone") == 1, "2c une annonce")
till(at + 15)
check(#shelves() == 4, `2d 4 joueurs, 4 caisses ({#shelves()})`)
check(#shelvesOf(1) == 2 and #shelvesOf(3) == 1 and #shelvesOf(6) == 1, "2e deux de zone 1, une de zone 3, une de zone 6")
do
	local pos = ball():GetPivot().Position
	local far, low = false, false
	for _, shelf in shelves() do
		local p = shelf.PrimaryPart.Position
		far = far or math.abs(p.X - pos.X) > 30.5 or math.abs(p.Z - pos.Z) > 30.5
		low = low or p.X < 27 or math.abs(p.Z) > 17
	end
	check(not far and not low, "2f toutes sous la boule, dans la rue")
	check(math.abs(pos.Y - 45) < 0.1, "2g boule à 45 studs au-dessus du sol")
end
local E = join("Eve", 1) -- arrive d'un autre serveur, vague commencée
local own = shelvesOf(1)
local t0 = now()
check(not tries(E, own[1]) and told(E, "This crate isn't yours", t0), "2h arrivée pendant la vague : refusée, prévenue")
t0 = now()
check(not tries(A, shelvesOf(6)[1]) and told(A, "This crate is from Zone 6. Yours is a Zone 1 crate.", t0), "2i un débutant n'ouvre pas la caisse de zone 6")
check(not tries(C, own[1]), "2j un joueur de zone 6 ne prend pas celle d'un débutant")
Heist.AdminLuckBoost = function()
	return 30
end
check(tries(A, own[1]), "2k Ana ouvre une caisse de zone 1")
Heist.AdminLuckBoost = nil
advance(0.2)
check(boxAt(own[1], 1) == nil or boxAt(own[1], 1):GetAttribute("ShelfLuck") == 1, "2l rareté fixe : aucune chance ×N montrée")
advance(2)
t0 = now()
check(not tries(A, own[2]) and told(A, "One crate per player each wave", t0), "2m sa deuxième caisse est refusée")
advance(3)
do
	local rarity = itemAt(own[1], 1):GetAttribute("BoxRarity")
	check(itemAt(own[1], 1):GetAttribute("Rarity") == rarity, "2n l'objet est de la rareté de la caisse")
	check(takeItem(A, own[1], 1), "2o Ana porte son objet")
	local payload = Carry.GetPayload(A)
	check(payload.Zone == 1 and string.find(payload.StoreId, "Truck_", 1, true) == 1, "2p objet de zone 1, origine d'événement (ni vigile, ni magasin)")
	drop(A)
end
check(not tries(A, own[2]), "2q objet rangé : toujours une seule caisse dans la vague")
check(tries(D, own[2]), "2r Dan ouvre la sienne")
do
	local six = shelvesOf(6)[1]
	check(tries(C, six), "2s Cid ouvre la caisse de zone 6")
	advance(3)
	takeItem(C, six, 1)
	local payload = Carry.GetPayload(C)
	check(payload ~= nil and payload.Zone == 6, "2t son objet est de zone 6")
	drop(C)
end
check(#shelvesOf(3) == 1, "2u celle de Bob l'attend encore")
Heist.AddEventShelf({ Id = "Truck_7", Zone = 1, Spots = { { CFrame = CFrame.new(400, 0, -10), Rarity = "Common" } }, Lifetime = 60 })
flush()
check(tries(E, Workspace:FindFirstChild("EventShelf_Truck_7")), "2v une caisse de camion reste ouverte à tous")
till(at + 90)
check(#shelves() == 0 and ball() ~= nil, "2w 75 s après : caisses parties, la boule reste")

section("3. Vague 2, départ d'un joueur, 3 vagues au plus")
till(at + 125)
check(#shelves() == 5 and #shelvesOf(1) == 3, `3a 5 joueurs, 5 caisses ({#shelves()})`)
leave(D)
check(#shelves() == 4 and #shelvesOf(1) == 2, "3b Dan parti : sa caisse aussi, les autres restent")
check(tries(A, shelvesOf(1)[1]), "3c nouvelle vague : Ana rouvre une caisse")
check(tries(E, shelvesOf(1)[1]), "3d Eve, là au début, a la sienne")
advance(3)
till(at + 235)
check(#shelves() == 4 and Actions.GetState().Wave == 3, "3e vague 3 à 230 s")
till(at + 350)
check(#shelves() == 0 and Actions.GetState().Wave == 3, "3f pas de 4e vague")
till(at + 362)
check(ball() == nil and Actions.GetState().Wave == 0, "3g fin du thème : boule retirée")

section("4. Nuit, arrêt, serveur qui démarre")
at = launch("Disco")
till(at + 15)
check(#shelves() == 4, "4a caisses posées")
Night._set("Night", 200)
flush()
check(#shelves() == 0, "4b la nuit tombe : tout est retiré")
till(at + 125)
check(#shelves() == 0, "4c aucune vague la nuit")
Night._set("Day", 1e6)
Workspace:SetAttribute("NightFallsAt", at + 260)
till(at + 235)
check(#shelves() == 0, "4d nuit dans moins de 45 s : pas de vague")
Workspace:SetAttribute("NightFallsAt", at + 1e6)
stop()
at = launch("Disco", 60)
advance(20)
check(#shelves() == 0, "4e serveur arrivé 50 s après la vague : il attend la suivante")
till(at + 125)
check(#shelves() == 4, "4f la suivante, à la même heure que partout")
stop()
check(#shelves() == 0 and ball() == nil, "4g arrêt par l'admin : tout part")
at = launch("Disco")
till(at + 15)
local before = #shelves()
at = launch("Disco")
advance(1)
check(before == 4 and #shelves() == 0, "4h relancé : on repart de zéro")
stop()

section("5. METEOR SHOWER : PV en coups partagés, une caisse par participant")
Heist.AdminLuckBoost = nil
at = launch("MeteorShower")
till(at + 11)
local list = meteors()
check(#list == 2, `5a 4 joueurs, 2 météores ({#list})`)
check(targets() == 0, "5b en chute : pas encore touchable")
till(at + 14)
check(targets() == 2, "5c au sol : touchable")
local M, M2 = list[1], list[2]
check(M:GetAttribute("MeteorMaxHits") == 60, `5d 30 coups × 4 joueurs / 2 météores ({M:GetAttribute("MeteorMaxHits")})`)
check((M:GetPivot().Position - M2:GetPivot().Position).Magnitude >= 22, "5e écartés de 22 studs au moins")
local function beside(p, model, back)
	local pos = model:GetPivot().Position
	moveTo(p, Vector3.new(pos.X, 3, pos.Z + (back or 7)), Vector3.new(0, 0, -1))
	equipCasse(p)
end
local function hit(p, model, n)
	for _ = 1, n do
		fireAs(p, "HitWindow", model:GetAttribute("WindowId"))
		advance(0.25)
	end
end
local function left(model)
	return model:GetAttribute("MeteorHits")
end
beside(B, M)
hit(B, M, 1)
check(left(M) == 59, `5f un gros frappeur retire 1 coup ({left(M)})`)
beside(A, M, 60)
hit(A, M, 3)
check(left(M) == 59, "5g trop loin : rien")
local F = join("Fay", 1)
advance(1)
beside(F, M)
hit(F, M, 3)
check(left(M) == 59, "5h arrivée pendant la vague : ses coups ne comptent pas")
beside(A, M)
hit(A, M, 5)
beside(C, M)
hit(C, M, 4)
check(left(M) == 50 and #shelves() == 0, "5i 5 coups d'Ana, 4 de Cid")
hit(B, M, 50)
check(isDestroyed(M) and #meteors() == 1, "5j cassé à plusieurs")
check(#shelves() == 2 and #shelvesOf(1) == 1 and #shelvesOf(3) == 1, `5k une caisse pour Ana et une pour Bob, rien pour 4 coups ({#shelves()})`)
check(#notifies("One of the crates is yours", A) == 1 and #notifies("One of the crates is yours", C) == 0, "5l seuls les ayants droit sont prévenus")
check(not tries(C, shelvesOf(1)[1]), "5m Cid n'en ouvre aucune")
check(tries(A, shelvesOf(1)[1]), "5n Ana ouvre la sienne")
advance(3)
till(at + 73.5)
check(isDestroyed(M2) and #meteors() == 0, "5o le météore pas cassé part 60 s après sa chute")
till(at + 124)
list = meteors()
check(#list == 3, `5p vague suivante, 5 joueurs : 3 météores ({#list})`)
check(left(list[1]) == 50, "5q 150 coups pour 3 météores")
for index = 1, 2 do
	beside(A, list[index])
	hit(A, list[index], 50)
end
check(#shelves() == 1, `5r Ana casse 2 météores seule : une seule caisse ({#shelves()})`)
stop()
check(#shelves() == 0 and #meteors() == 0 and targets() == 0, "5s arrêt : météores, cibles et caisses retirés")
at = launch("MeteorShower")
till(at + 13)
check(#meteors() == 3, "5t relancé")
Night._set("Night", 200)
flush()
check(#meteors() == 0, "5u la nuit les retire aussi")
summary("banc abuseaction " .. SCENARIO)
