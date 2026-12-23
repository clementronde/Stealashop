-- L-186 : la pluie d'objets. Carte aux mesures de la place DEV du 22/12 (Bounds des 12 magasins, une seule pièce « Street »
-- en zone 1). Vrais ItemRainService, EventService, LiveEvents, ItemRain, SafeZone. ON : ItemRainGround allumé.
local DROPS, NOTIFIES = {}, {}
local none = function() end
local stub = { OnCarryStarted = none, OnCarryEnded = none, GetDrop = function(id) return DROPS[id] end }
function stub.PlaceItemDrop(payload, ground, lifetime)
	local id = "D" .. (#DROPS + 1)
	table.insert(DROPS, { Zone = payload.Zone, At = ground, Lifetime = lifetime })
	return id, nil -- ramassé tout de suite : le plafond ne joue pas ici
end
local REACH: number? = nil -- 23/12 (Shared/EventReach, règle vérifiée par le banc portee) : nil, un joueur de la zone 6 est là
local get = mountAll({
	["shared/EventReach"] = { Last = function() return REACH end, Keep = function(zones)
		local kept = {}
		for _, zone in zones do if REACH == nil or zone <= REACH then table.insert(kept, zone) end end
		return kept
	end },
	["shared/Config/ProductIds"] = { IsDev = true, Environment = "Dev" },
	["shared/Net/Net"] = { Server = { Notify = { FireAll = function(_, message) table.insert(NOTIFIES, message) end } } },
	["server/Services/CarryService"] = stub,
	["server/Services/NightCycleService"] = { IsNight = function() return false end, IsInCorridor = function(p) return p.X > 27 end },
	["server/Services/StoreHeistService"] = { DrawForZone = function(zone) return { ItemId = "X" .. zone, Rarity = "Common" }, 1 end },
	["server/Services/TelemetryService"] = { LogEvent = none },
	["server/Services/DisplayService"] = { GetIncomeMultiplier = function() return 1 end },
	["server/Services/MonetizationService"] = { GetTemporaryIncomeMultiplier = function() return 1 end },
	["server/Services/TrainingService"] = { GetGainMultiplier = function() return 1 end },
})
local Map = newInstance("Folder", { Name = "Map", Parent = Workspace })
addTag(box("SafeZone", Map, -127.5, 75, 0, 303, 170, 550, { Transparency = 1, CanCollide = false }), "SafeZone")
-- Zones : { centre x, sol, quart de tour } ; magasins à ±112, Bounds 68 × 14 × 94, bas à 0.
-- Zone 6 : volontairement tournée d'un quart (et écartée pour ça), pour couvrir les façades le long de Z.
local CENTERS = { 84.28, 238, 430, 643, 871, 1500 }
local floors = {}
local function store(zone, x, z, turned)
	local model = newInstance("Model", { Name = "STORE_Z" .. zone, Pivot = Vector3.new(x, 0, z) })
	model:SetAttribute("Zone", zone)
	local size = if turned then { 94, 14, 68 } else { 68, 14, 94 }
	box("Bounds", model, x, 7, z, size[1], size[2], size[3], { Transparency = 1, CanCollide = false, CanQuery = zone == 1 })
	model.Parent = Map
	addTag(model, "NPCStore")
end
for zone, x in CENTERS do
	if zone == 6 then
		store(zone, x - 112, 0, true) -- magasins face à face le long de X
		store(zone, x + 112, 0, true)
		floors[zone] = box("Dalle_Sol", Map, x, -0.82, 0, 400, 2, 160)
	else
		store(zone, x, 112)
		store(zone, x, -112)
		floors[zone] = if zone == 1 then box("Street", Map, x, -1, 0, 107.76, 2, 129) else box("Sol", Map, x, -1, 0, 180, 2, 330)
	end
end
box("Mur", Map, 238, 5, 0, 60, 10, 0.4) -- zone 2 : mur mince en travers, posé sur la rue
box("Neige", Map, 430, 0.05, 0, 160, 0.1, 129, { CanCollide = false }) -- zone 3 : neige sans collision sur toute la rue
box("Volume", Map, 643, 10, 0, 200, 30, 200, { Transparency = 1, CanCollide = false }) -- zone 4 : volume invisible
box("Auvent", Map, 871, 28, 30, 68, 1, 20, { CanCollide = false }) -- zone 5 : auvent sans collision, z de 20 à 40

local Rain, Events, LiveEvents = get("server/Services/ItemRainService"), get("server/Services/EventService"), get("shared/Config/LiveEvents")
Events.Init()
Rain.Init()
local thread = nil
taskLib.wait = function()
	coroutine.yield()
	return 0
end
thread = coroutine.create(Rain.Start)
coroutine.resume(thread)
local function run(seconds)
	for _ = 1, seconds * 2 do
		simTime += 0.5
		coroutine.resume(thread)
	end
end

local ok, message = Events.Launch("ItemRain", "banc")
check(ok == true and Workspace:GetAttribute("LiveEvent") == "ItemRain", `lancement accepté ({message})`)
run(890)
check(#NOTIFIES == 1 and string.find(NOTIFIES[1], "ITEM RAIN!", 1, true) == 1, "annoncée une fois aux joueurs")
local per = { 0, 0, 0, 0, 0, 0 }
local bad = {}
for _, drop in DROPS do
	local p, zone = drop.At, 0
	for index, x in CENTERS do
		-- Espace attendu, calculé à la main : largeur des façades (68), 15 studs de marge devant les magasins (65 − 15 = 50).
		local dx, dz = math.abs(p.X - x), math.abs(p.Z)
		if index == 1 and dx <= 38.88 + 1e-6 and dz <= 49.5 + 1e-6 or index > 1 and index < 6 and dx <= 34 + 1e-6 and dz <= 50 + 1e-6 or index == 6 and dx <= 50 + 1e-6 and dz <= 34 + 1e-6 then
			zone = index
		end
	end
	if zone == 0 or zone ~= drop.Zone then
		table.insert(bad, `hors de la rue de sa zone : {p.X}, {p.Z}, zone {drop.Zone}`)
		continue
	end
	per[zone] += 1
	local level = if zone == 6 then 0.18 else 0
	if math.abs(p.Y - level) > 1e-6 then
		table.insert(bad, `pas sur le sol en zone {zone} : y {p.Y}`)
	elseif zone == 2 and math.abs(p.X - 238) < 30 and math.abs(p.Z) < 4 then
		table.insert(bad, `contre le mur : z {p.Z}`)
	elseif zone == 5 and p.Z > 16 and p.Z < 44 then
		table.insert(bad, `sous l'auvent : z {p.Z}`)
	end
end
check(#bad == 0, `chaque objet au sol, dans la rue de sa zone, ni contre un mur ni sous un toit ({bad[1] or "0 faute"})`)
check(#DROPS >= 100, `un objet toutes les 5 s environ ({#DROPS} en 890 s)`)
if ON then
	for zone = 1, 6 do
		check(per[zone] >= 5, `il pleut en zone {zone} ({per[zone]} objets)`)
	end
else
	check(per[1] == #DROPS, `coupé : zone 1 seulement, comme avant ({per[1]} sur {#DROPS})`)
end
Events.Stop("banc")
run(2)

-- 23/12 : zones neuves ouvertes, personne ne peut braquer plus loin que la zone 2 : il ne pleut qu'en zones 1 et 2.
if ON then
	REACH = 2
	simTime += 1000
	local first = #DROPS + 1
	check(Events.Launch("ItemRain", "banc") == true, "à portée : lancée")
	run(400)
	local count = { 0, 0, 0, 0, 0, 0 }
	for index = first, #DROPS do count[DROPS[index].Zone] += 1 end
	check(count[1] >= 5 and count[2] >= 5 and count[1] + count[2] == #DROPS - first + 1, `à portée : zones 1 et 2 seulement ({table.concat(count, ", ")})`)
	Events.Stop("banc")
	run(2)
	REACH = nil
end

-- Plus aucun sol : impossible.
for _, floor in floors do
	floor.Parent = nil
end
MAP_CHANGED()
simTime += 1000
local before, dropsBefore = #NOTIFIES, #DROPS
ok, message = Events.Launch("ItemRain", "banc")
if ON then
	check(ok == false and message == "ITEM RAIN can't start: no free ground found in the street.", `sans sol : refusé avec sa raison ({message})`)
	check(Workspace:GetAttribute("LiveEvent") == nil, "sans sol : aucun événement en cours")
	run(5)
	check(#NOTIFIES == before, "sans sol : rien n'est annoncé aux joueurs")
	local other = Events.Launch("SaleNight", "banc")
	check(other == true, "un autre événement se lance toujours")
else
	run(5)
	check(ok == true and #NOTIFIES == before + 1 and #DROPS == dropsBefore, "coupé : annoncé sans rien faire tomber, comme avant")
end
check(logs("tour :", "WARN") == 0, "aucune erreur")
print(`  mesure : {string.format("%.1f", RAYS / math.max(#DROPS, 1))} rayons par objet`)
finish("pluie")
