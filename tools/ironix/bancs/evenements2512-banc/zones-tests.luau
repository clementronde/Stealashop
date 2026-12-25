-- Points 11 et 12 : voir run.sh. Attentes en littéraux : la boule repart à 10, 32, 54, 76 et 98 s, puis 120… ; elle met distance ÷ 150 s,
-- entre 3 et 8, s'ouvre en 1 s et lâche ; caisses dans les rues de 10 et 32 s ; 30 coups à la force du panneau.
if string.sub(SCENARIO, 1, 4) == "mut-" then -- un mutant s'arrête à la première attente ratée
	local plain = check
	check = function(ok, label)
		plain(ok, label)
		if not ok then error("mutant vu", 0) end
	end
end
ROAD.Size, ROAD.CFrame = Vector3.new(2000, 1, 60), CFrame.new(930, -0.5, 0)
local STREET = { [1] = 65 }
for zone = 2, 12 do
	STREET[zone] = 200 + 130 * (zone - 2) -- 200, 330, 460 … 1500
	buildStore(`STORE_Z{zone}_Nord`, zone, STREET[zone], 1)
	buildStore(`STORE_Z{zone}_Sud`, zone, STREET[zone], -1)
end
for _, store in STORES do
	local bounds = store:FindFirstChild("Bounds")
	bounds.Size = Vector3.new(67.5, bounds.Size.Y, bounds.Size.Z)
end
if MODE ~= "sans" then
	fauxModeles(CFrame.new(-1000, 0, 0) * CFrame.Angles(0, math.rad(-90), 0))
end
moduleScript(SERVICES, "AdminAbuseService", "stub/AdminAbuseService")
moduleScript(SERVICES, "TelemetryService", "stub/TelemetryService")
moduleScript(SERVICES, "ItemRainService", "server/Services/ItemRainService.luau")
moduleScript(SERVICES, "EventActionsService", "server/Services/EventActionsService.luau")
startAll(true)
local Actions = serverModule("EventActionsService")
local Tool = serverModule("ToolService")
local Reach = sharedModule("EventReach")
local Zones = sharedModule("Config/Zones")
local Config = sharedModule("Config/EventActions")
Workspace:SetAttribute("NightFallsAt", Workspace:GetServerTimeNow() + 1e6)
check(#Zones == 12, `0a douze zones ouvertes dans ce banc ({#Zones})`)

local FORCE = {} -- dégâts d'un coup, au lieu de l'arme en main
Tool.GetHitDamage = function(p)
	return FORCE[p] or 1
end
local REACH = {}
Reach.Of = function(p) -- portée écrite ici ; la vraie règle (panneaux) a son banc (portee)
	return REACH[p] or 1
end
local function join(name, best, reach, x)
	local p = player(name, Vector3.new(x, 3, 0))
	PROFILES[p].BestHeistZone = best
	REACH[p] = reach
	return p
end
local function launch(theme, seconds)
	local at = Workspace:GetServerTimeNow()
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
local function crateZone(shelf)
	local box = boxAt(shelf, 1)
	return if box then box:GetAttribute("BoxZone") or 1 else nil
end
local function streetOf(x) -- rue la plus proche, à 34 studs près
	for zone, middle in STREET do
		if math.abs(x - middle) <= 34 then
			return zone
		end
	end
	return 0
end
local function named(name)
	local list = {}
	for _, m in Workspace:GetChildren() do
		if m.Name == name then
			table.insert(list, m)
		end
	end
	return list
end
local function scene()
	return ReplicatedStorage:FindFirstChild("EventScene")
end
local function near(a, b, eps)
	return math.abs(a - b) <= (eps or 1e-3)
end
local function near3(v, x, y, z, eps)
	return near(v.X, x, eps) and near(v.Y, y, eps) and near(v.Z, z, eps)
end
-- Rue de la boule, avec ou sans décor.
local function ballStreet()
	if scene() then
		local to = scene():GetAttribute("BallTo")
		return if to then streetOf(to.X) else nil
	end
	local ball = named("EventDiscoBall")[1]
	return if ball then streetOf(ball:GetPivot().Position.X) else nil
end

-- Ana débute (zone 1, portée 1) ; Bob zone 3, portée 5 ; Cid zone 12, portée 12, debout dans la dernière rue.
local A, B, C = join("Ana", 0, 1, 190), join("Bob", 3, 5, 330), join("Cid", 12, 12, 1500)
flush()

if MODE == "off" then
	section("Coupé : comme avant")
	local at = launch("Disco")
	till(at + 17)
	local list = shelves()
	local places = {}
	for _, shelf in list do
		places[crateZone(shelf)] = streetOf(shelf:GetPivot().Position.X)
	end
	check(#list == 3 and places[1] == 2 and places[3] == 3 and places[12] == 12, `la caisse de chacun tombe dans la rue où il se tient ({places[1]}, {places[3]}, {places[12]})`)
	check(scene():GetAttribute("BallTo") == nil and scene():GetAttribute("BallAt") == nil, "rien de publié sur une promenade")
	check(#notifies("above your street") > 0 and #notifies("just dropped in Zone") == 0, "messages d'avant")
	stop()
	at = launch("MeteorShower")
	till(at + 17)
	local rocks = named("EventMeteor")
	check(#rocks == 2 and rocks[1]:GetAttribute("MeteorMaxHits") == 45, `3 joueurs, 2 météores de 45 coups ({#rocks})`)
	check(rocks[1]:GetAttribute("MeteorHP") == nil and rocks[1]:GetAttribute("MeteorZone") == nil and rocks[1]:GetAttribute("MeteorLanded") == nil, "aucun attribut neuf")
	FORCE[A] = 1e12
	local pos = rocks[1]:GetPivot().Position
	moveTo(A, Vector3.new(pos.X, 3, pos.Z + 7), Vector3.new(0, 0, -1))
	equipCasse(A)
	fireAs(A, "HitWindow", rocks[1]:GetAttribute("WindowId"))
	advance(0.3)
	check(rocks[1]:GetAttribute("MeteorHits") == 44, "un coup = 1, quelle que soit la force")
	stop()
	summary("banc evenements2512 zones " .. SCENARIO)
	return
end

section("1. Tirage de la rue : plus loin, plus rare ; jamais la même deux fois ; zones ouvertes seulement")
do
	local middles = {}
	for zone = 1, 12 do
		middles[zone] = Vector3.zero
	end
	local function shares(last, except)
		local n, counts = 40000, {}
		for zone = 0, 12 do
			counts[zone] = 0
		end
		for _ = 1, n do
			counts[Actions._DrawStreet(middles, last, except)] += 1
		end
		for zone, count in counts do
			counts[zone] = count / n * 100
		end
		return counts
	end
	-- 100, 75, 56, 42, 32, 24, 18, 13, 10, 8, 6, 4 sur 388 ; sur 329 à six zones
	local twelve, six = shares(12, 0), shares(6, 0)
	local bad = {}
	for zone, want in { 25.77, 19.33, 14.43, 10.82, 8.25, 6.19, 4.64, 3.35, 2.58, 2.06, 1.55, 1.03 } do
		if math.abs(twelve[zone] - want) > 1 then table.insert(bad, `z{zone} {twelve[zone]} au lieu de {want}`) end
	end
	for zone, want in { 30.4, 22.8, 17.02, 12.77, 9.73, 7.29 } do
		if math.abs(six[zone] - want) > 1 then table.insert(bad, `6 zones, z{zone} {six[zone]} au lieu de {want}`) end
	end
	check(#bad == 0, `1a parts de chaque zone, 12 puis 6 zones ouvertes ({table.concat(bad, " ; ")})`)
	check(six[7] + six[12] + six[0] == 0, "1b jamais une zone au-delà de la dernière permise")
	local other = shares(12, 1)
	check(other[1] == 0 and near(other[2], 26.04, 1), `1c jamais deux fois la même rue de suite ({other[1]} %, puis {other[2]} %)`)
	check(shares(1, 1)[1] == 100, "1d une seule rue possible : elle y reste")
	middles[2] = nil
	check(shares(3, 1)[3] == 100, "1e une zone sans rue dans la map n'est jamais tirée")
end

section("2. DISCO : une boule qui voyage, une caisse par joueur et par vague, au hasard de sa route")
local total, streets, wrongZone, tooFar, late = 0, {}, 0, {}, 0
local route = {}
local EVENTS = if string.sub(SCENARIO, 1, 4) == "mut-" then 8 else 3
for event = 1, EVENTS do
	local at = launch("Disco")
	till(at + 5)
	if event == 1 then
		check(ballStreet() ~= nil and #shelves() == 0, `2a dès le début la boule est au-dessus d'une rue (zone {ballStreet()})`)
	end
	local seen = {}
	for wave = 0, 2 do
		for leg = 0, 4 do
			local start = at + 10 + wave * 110 + leg * 22
			till(start + 0.8)
			table.insert(seen, ballStreet())
			if event == 1 and wave == 0 and leg == 0 then
				check(#notifies("DISCO: the ball is travelling") == 1, `2b une annonce à tout le serveur ({#notifies("DISCO: the ball is travelling")})`)
				if MODE == "on" then
					local s = scene()
					local span = (s:GetAttribute("BallTo") - s:GetAttribute("BallFrom")).Magnitude
					check(near(s:GetAttribute("BallTime"), math.clamp(span / 150, 3, 8)) and s:GetAttribute("BallAt") - at >= 10 and s:GetAttribute("BallAt") - at <= 10.6, `2c départ à 10 s, 150 studs par seconde entre 3 et 8 s ({span} studs, {s:GetAttribute("BallTime")} s)`)
					check(#named("EventDiscoBall") == 0, "2d pas de boule du serveur avec le décor")
				else
					check(#named("EventDiscoBall") == 1 and near(named("EventDiscoBall")[1]:GetPivot().Position.Y, 45, 0.01), `2d sans décor : la boule du code voyage, à 45 studs ({#named("EventDiscoBall")}, {named("EventDiscoBall")[1] and named("EventDiscoBall")[1]:GetPivot().Position})`)
				end
			end
			if leg <= 1 then
				local before = {}
				for _, shelf in shelves() do before[shelf] = true end
				till(start + 9.8) -- 8 s de trajet et 1 s d'ouverture au plus
				local fresh = {}
				for _, shelf in shelves() do
					if not before[shelf] then
						table.insert(fresh, shelf)
						total += 1
						local street = streetOf(shelf:GetPivot().Position.X)
						streets[street] = (streets[street] or 0) + 1
						if street ~= ballStreet() then wrongZone += 1 end
						if crateZone(shelf) == 1 and street > 3 then table.insert(tooFar, `Ana, zone {street}`) end
						if crateZone(shelf) == 3 and street > 5 then table.insert(tooFar, `Bob, zone {street}`) end
					end
				end
				if leg == 1 and #shelves() ~= 3 then
					late += 1
				end
			end
		end
	end
	for i = 2, #seen do
		if seen[i] == seen[i - 1] then table.insert(route, `événement {event}, arrêt {i} : encore zone {seen[i]}`) end
	end
	if event == 1 then
		check(#seen == 15, "2e quinze rues en un événement")
	end
	till(at + 362)
	advance(5)
end
check(#route == 0, `2f elle change de rue à chaque fois ({route[1]})`)
check(total == 3 * 3 * EVENTS and late == 0, `2g toujours 3 caisses par joueur et par événement ({total} caisses pour {EVENTS} événements à 3 joueurs, {late} vague incomplète)`)
check(wrongZone == 0, `2h chaque caisse tombe dans la rue où est la boule ({wrongZone} ailleurs)`)
check(#tooFar == 0, `2i jamais plus loin que ce que son joueur peut atteindre, zone 3 au moins ({tooFar[1]})`)
check((streets[12] or 0) < 4, `2j Cid, debout dans la dernière rue, n'y reçoit plus sa caisse à chaque vague ({streets[12] or 0} sur {3 * EVENTS})`)
check(#named("EventDiscoBall") == 0 and scene() == nil, "2k fin du thème : la boule part")

section("3. Droits : chacun la sienne, et le message de celui qui attend")
do
	local found = false
	for _ = 1, 40 do -- jusqu'à une vague où Ana est servie avant Bob
		local at = launch("Disco")
		till(at + 20)
		local mine
		for _, shelf in shelves() do
			if crateZone(shelf) == 1 then mine = shelf end
		end
		if mine and #shelves() < 3 then
			local waiting
			for p, zone in { [B] = 3, [C] = 12 } do
				local has = false
				for _, shelf in shelves() do has = has or crateZone(shelf) == zone end
				if not has then waiting = p end
			end
			local t0 = now()
			standAt(waiting, mine, 1)
			check(not isOpening(openBox(waiting, mine, 1)) and #notifiesSince("still inside the ball", t0, waiting) == 1, "3a sa caisse n'est pas encore tombée : refusé, et il sait pourquoi")
			check(#notifies(`Your crate just dropped in Zone {ballStreet()}: run!`, A) >= 1, "3b Ana est prévenue, avec la zone")
			standAt(A, mine, 1)
			check(isOpening(openBox(A, mine, 1)), "3c Ana ouvre la sienne")
			found = true
			stop()
			advance(20)
			break
		end
		stop()
	end
	check(found, "3d une telle vague s'est présentée")
	if serverModule("CarryService").IsCarrying(A) then serverModule("CarryService").Consume(A) end
end

if MODE == "on" then
	section("3 bis. La boule ne s'ouvre jamais à vide")
	-- Un événement de 480 s : vagues à 10, 120 et 230 s, la 2e sautée (nuit dans 10 s) ; ensuite plus aucune vague, la boule voyage toujours.
	local at = launch("Disco", 480)
	Workspace:SetAttribute("NightFallsAt", at + 130)
	local opened, before, empty, moves = {}, nil, {}, 0
	local lastAt = nil
	while Workspace:GetServerTimeNow() < at + 478 do
		local count = #shelves()
		advance(0.5)
		if Workspace:GetServerTimeNow() > at + 128 then Workspace:SetAttribute("NightFallsAt", at + 1e6) end
		local open, ballAt = scene():GetAttribute("OpenAt"), scene():GetAttribute("BallAt")
		if ballAt ~= lastAt then moves += 1 end
		lastAt = ballAt
		if open ~= before then
			before = open
			table.insert(opened, math.round(open - at))
			till(open + 1.2)
			if #shelves() <= count then table.insert(empty, math.round(open - at)) end
		end
	end
	check(#empty == 0, `3e à chaque ouverture, une caisse tombe (à vide à {table.concat(empty, ", ")} s ; ouvertures à {table.concat(opened, ", ")} s)`)
	check(#opened >= 2 and #opened <= 4 and opened[#opened] <= 262, `3f ouverte seulement pour les vagues 1 et 3 ({table.concat(opened, ", ")} s)`)
	check(moves >= 22, `3g elle voyage jusqu'au bout ({moves} rues)`)
	stop()
	advance(20)
end

section("4. METEOR SHOWER : trois rues, plus dur plus loin")
local ADVISED = {} -- forces conseillées de Config/Zones, relevées : les attentes de PV sont écrites à la main plus bas
for zone = 1, 12 do ADVISED[zone] = Zones[zone].AdvisedDamage end
local M1
do
	local farther, firsts, twice, hpBad, landedBad = 0, {}, 0, {}, 0
	for round = 1, 6 do
		local at = launch("MeteorShower")
		till(at + 16)
		local list = named("EventMeteor")
		local seen = {}
		local weakest = 99
		for _, m in list do
			local zone = m:GetAttribute("MeteorZone")
			if streetOf(m:GetPivot().Position.X) ~= zone then table.insert(hpBad, "rue") end
			if seen[zone] then twice += 1 end
			seen[zone] = true
			weakest = math.min(weakest, zone)
			if zone > 3 then farther += 1 end
			if m:GetAttribute("MeteorMaxHits") ~= 30 or m:GetAttribute("MeteorHits") ~= 30 then table.insert(hpBad, `coups {m:GetAttribute("MeteorMaxHits")}`) end
			if not near(m:GetAttribute("MeteorMaxHP") / ADVISED[zone], 30, 0.51 / ADVISED[zone]) or m:GetAttribute("MeteorHP") ~= m:GetAttribute("MeteorMaxHP") then table.insert(hpBad, `PV {m:GetAttribute("MeteorMaxHP")} en zone {zone}`) end
			if m:GetAttribute("MeteorLanded") ~= true or not hasTag(m, "HitTarget") then landedBad += 1 end
		end
		if #list ~= 3 then table.insert(hpBad, `{#list} météores`) end
		if not seen[1] then table.insert(firsts, round) end
		stop()
	end
	check(#hpBad == 0, `4a trois météores, 30 coups chacun à la force de leur zone, PV = 30 × cette force ({table.concat(hpBad, " ; ")})`)
	check(twice == 0, `4b un par rue ({twice} rues en double)`)
	check(#firsts == 0, `4c toujours un à la portée du plus faible des présents, zone 1 ici ({#firsts} fois sans)`)
	check(farther >= 4, `4d les autres tombent partout, pas où sont les joueurs ({farther} sur 12 au-delà de la zone 3)`)
	check(landedBad == 0, "4e au sol : MeteorLanded et frappable")
	check(#notifies("meteors are falling everywhere") > 0, "4f annonce")
end
do
	local at = launch("MeteorShower")
	till(at + 16)
	local byZone = {}
	for _, m in named("EventMeteor") do byZone[m:GetAttribute("MeteorZone")] = m end
	M1 = byZone[1]
	local far
	for zone, m in byZone do
		if zone > 1 and (far == nil or zone > far:GetAttribute("MeteorZone")) then far = m end
	end
	local function beside(p, m)
		local pos = m:GetPivot().Position
		moveTo(p, Vector3.new(pos.X, 3, pos.Z + 7), Vector3.new(0, 0, -1))
		equipCasse(p)
	end
	local function hit(p, m, n)
		local done = 0
		for _ = 1, n do
			if isDestroyed(m) or m:GetAttribute("MeteorOpen") == true then break end
			fireAs(p, "HitWindow", m:GetAttribute("WindowId"))
			done += 1
			advance(0.25)
		end
		return done
	end
	check(ADVISED[1] == 1 and M1:GetAttribute("MeteorMaxHP") == 30, `4g zone 1 : 30 PV ({M1:GetAttribute("MeteorMaxHP")})`)
	local zone = far:GetAttribute("MeteorZone")
	beside(B, far)
	FORCE[B] = ADVISED[zone] / 3 -- trois fois trop faible
	hit(B, far, 6)
	check(far:GetAttribute("MeteorHits") == 28 and near(far:GetAttribute("MeteorHP") / ADVISED[zone], 28, 1), `4h trois fois trop faible en zone {zone} : 6 coups en valent 2 ({far:GetAttribute("MeteorHits")})`)
	FORCE[B] = ADVISED[zone]
	hit(B, far, 4)
	check(far:GetAttribute("MeteorHits") == 24, `4i à la force du panneau : 1 coup = 1 ({far:GetAttribute("MeteorHits")})`)
	FORCE[B] = ADVISED[zone] * 1e6
	local need = hit(B, far, 30)
	check(need == 12, `4j un million de fois trop fort : 2 par coup au plus, 12 coups pour les 24 qui restent ({need})`)
	FORCE[A] = 1
	beside(A, M1)
	local n = hit(A, M1, 60)
	check(n == 30, `4k une débutante casse celui de la zone 1 en 30 coups ({n})`)
	advance(1)
	local list = shelves()
	local got = {}
	for _, shelf in list do table.insert(got, crateZone(shelf)) end
	table.sort(got)
	check(#list == 2 and got[1] == 1 and got[2] == 3, `4l une caisse pour Ana (zone 1) et une pour Bob (zone 3), rien pour Cid ({table.concat(got, ", ")})`)
	stop()
	advance(20)
end

if MODE == "on" then
	section("5. Client : une seule boule, elle va d'une rue à l'autre avec ses reflets")
	moveTo(A, Vector3.new(190, 3, 0))
	flush()
	local cl = decorClient(A)
	local function st() return cl.Decor.GetState() end
	local function count(root, class, name)
		local n = 0
		for _, d in (if root then root:GetDescendants() else {}) do
			if d.ClassName == class and (name == nil or d.Name == name) then n += 1 end
		end
		return n
	end
	local function beatTill(t)
		while Workspace:GetServerTimeNow() < t do cl.beat(0.1) end
	end
	local at = launch("Disco")
	cl.beat(3)
	local F = named("EventDecorDisco")[1]
	local first = scene():GetAttribute("BallTo")
	local ball = F:FindFirstChild("ENV_Event_DiscoBall")
	check(st().Errors == 0 and near3(ball:FindFirstChild("Ballons").Position, first.X, first.Y + 62 + 128.628, first.Z, 0.01), `5a au départ : au-dessus de la rue tirée par le serveur, pas de celle du joueur ({st().Errors} erreur)`)
	check(count(F, "Part", "Projecteur") == 4, "5b quatre projecteurs de toit")
	while scene():GetAttribute("BallTo") == first do cl.beat(0.1) end
	local leaveAt, trip, to = scene():GetAttribute("BallAt"), scene():GetAttribute("BallTime"), scene():GetAttribute("BallTo")
	beatTill(leaveAt + trip / 2)
	do
		local u = (Workspace:GetServerTimeNow() - leaveAt) / trip
		local x = first.X + (to.X - first.X) * u * u * (3 - 2 * u)
		check(near(ball:FindFirstChild("Ballons").Position.X, x, 0.05) and near(ball:FindFirstChild("Calotte").Position.X, x, 0.05), `5c à mi-chemin : ballons et boule au même endroit ({ball:FindFirstChild("Ballons").Position.X} pour {x})`)
		local spot
		for _, d in F:GetDescendants() do
			if d.ClassName == "Beam" and d.Name == "Nappe" and spot == nil then spot = (d.Attachment0.WorldCFrame.Position + d.Attachment1.WorldCFrame.Position) / 2 end
		end
		check(spot ~= nil and near(spot.X, x, 0.05), `5d les reflets au sol la suivent ({spot and spot.X})`)
		check(count(F, "Part", "Projecteur") == 0, "5e projecteurs éteints pendant le trajet")
	end
	beatTill(leaveAt + trip + 0.3)
	check(near3(ball:FindFirstChild("Ballons").Position, to.X, to.Y + 62 + 128.628, to.Z, 0.01) and count(F, "Part", "Projecteur") == 4, "5f arrivée : au-dessus de sa nouvelle rue, projecteurs rallumés")
	check(named("EventDecorDisco")[1] == F and st().Errors == 0, "5g jamais reconstruite pour un voyage : pas de calcul de façades en plus")
	A:SetAttribute(sharedModule("Config/Settings").VfxAttribute, false)
	cl.beat(1.5)
	F = named("EventDecorDisco")[1]
	local here = scene():GetAttribute("BallTo")
	beatTill(at + 33)
	local later = scene():GetAttribute("BallTo")
	beatTill(at + 32.6 + 9)
	check(later ~= here and near(F:FindFirstChild("ENV_Event_DiscoBall"):FindFirstChild("Ballons").Position.X, later.X, 0.01) and near(F:FindFirstChild("ENV_Event_DiscoBall"):FindFirstChild("Calotte").Position.X, later.X, 0.01) and count(F, "Beam") == 0, "5h VISUAL EFFECTS OFF : la boule voyage aussi, sans reflets")
	stop()
	cl.beat(4)
	check(#named("EventDecorDisco") == 0 and st().Errors == 0 and cl.live() == cl.idle, "5i STOP : tout part")
end

section("6. Avant et après : ce que reçoit un joueur en un événement (mesure)")
do
	local Items = sharedModule("Config/Items")
	local Formulas = sharedModule("Config/Formulas")
	local Everywhere = sharedModule("ZoneBoxEverywhere")
	local Rewards = sharedModule("Config/Rewards")
	local rng = Random.new(7)
	local income = {} -- moyenne des objets de la zone et de la rareté, au poids de leur tirage
	for _, item in Items.List do
		if item.Zone ~= nil and item.DrawWeight > 0 then
			local entry = income[`{item.Zone}/{item.Rarity}`] or { 0, 0 }
			income[`{item.Zone}/{item.Rarity}`] = entry
			entry[1] += Formulas.ItemIncome(item.Id) * item.DrawWeight
			entry[2] += item.DrawWeight
		end
	end
	for zone = 1, 12 do
		local sum, n = 0, 4000
		for _ = 1, n do
			local entry = income[`{zone}/{Everywhere.DrawRarity(Rewards.ZoneBox.Zone, zone, rng)}`]
			sum += if entry then entry[1] / entry[2] else 0
		end
		print(string.format("  MESURE joueur de zone %d : un objet rapporte %.3g $/s en moyenne", zone, sum / n))
	end
	for zone = 1, 12 do print(`  MESURE force conseillée zone {zone} : {ADVISED[zone]} ; PV du météore : {ADVISED[zone] * 30}`) end
	for zone = 1, 12 do print(`  MESURE caisses tombées en zone {zone} : {streets[zone] or 0} sur {total}`) end
end
summary("banc evenements2512 zones " .. SCENARIO)
