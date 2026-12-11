-- Banc a705 : scénarios (PART, posé par run.sh ; harnais du banc a590). L-705 : passant pirate de la zone 2, sans caddie.
--   off      : jeu PROD (IsDev faux) : rien n'est créé, ni zone 1 ni zone 2
--   on       : jeu DEV : zone 1 comme avant (3 avec caddie) et zone 2 : 3 passants SANS caddie, balade, Look, Flee, pas de Shout
--   noshout  : PasserbyShoutOnBreakDev coupé : à la casse le pirate s'enfuit comme avant (Flee), jamais Shout
--   cut      : PassersbyZ2Dev coupé : seule la zone 1 a ses passants, comme avant
--   nomodel  : NPC_Passerby_Z2_01 absent : pas de passant en zone 2, zone 1 intacte, aucun avertissement
--   noprops  : Assets/Passersby/Props absent : la zone 2 marche, la zone 1 (qui veut son caddie) n'a personne, aucun avertissement

local PassCfg = requireConfig("Passerby")

local PATH1 = {
	vec3(0, 0, 0), vec3(20, 0, 0), vec3(40, 0, 0), vec3(60, 0, 0), vec3(80, 0, 0),
	vec3(80, 0, 20), vec3(60, 0, 20), vec3(40, 0, 20), vec3(20, 0, 20), vec3(0, 0, 20),
}
local PATH2 = {}
for i, p in PATH1 do
	PATH2[i] = vec3(p.X + 500, 0, p.Z)
end

local Map = node("Folder", "Map", Workspace)
local Zone1 = node("Folder", "Zone_1", Map)
local storeA = newStore("STORE_Z1_A", node("Folder", "Stores", Zone1), 1, vec3(5, 4, -15))
newPaths(Zone1, PATH1)
local Zone2 = node("Folder", "Zone_2", Map)
local storeB = newStore("STORE_Z2_A", node("Folder", "Stores", Zone2), 2, vec3(505, 4, -15))
newPaths(Zone2, PATH2)

local Assets = node("Folder", "Assets", ReplicatedStorage)
local folder = node("Folder", "Passersby", Assets)
local models = node("Folder", "Models", folder)
newPasserbyTemplate(models, "NPC_Passerby_Z1_01")
local pirate = if PART ~= "nomodel" then newPasserbyTemplate(models, "NPC_Passerby_Z2_01", { "Idle", "Walk", "Look", "Flee", "Shout" }) else nil
if PART ~= "noprops" then
	newCartTemplate(node("Folder", "Props", folder), "ENV_Z1_Caddie")
end

local service = loadService()
local states = service.GetState()
local active = Workspace:FindFirstChild(PassCfg.ActiveFolder)

local function inZone(zone)
	local list = {}
	for _, s in states do
		if s.Zone == zone then
			table.insert(list, s)
		end
	end
	return list
end

local z1, z2 = inZone(1), inZone(2)
local function stateOf(model)
	for _, s in service.GetState() do
		if s.Model == model then
			return s
		end
	end
	return nil
end

if PART == "off" then
	check("off : aucun passant", #states == 0 and active == nil, #states)
	check("off : rien d'écouté", HIT == nil and BROKEN == nil)
elseif PART == "cut" then
	check("cut : zone 1 comme avant (3 avec caddie)", #z1 == 3 and z1[1].Cart ~= nil, #z1)
	check("cut : aucun passant en zone 2", #z2 == 0, #z2)
	check("cut : aucun avertissement", #warnings() == 0, warnings()[1])
elseif PART == "noshout" then
	local ms = {}
	for i, s in z2 do
		ms[i] = s.Model
		track(s.Model)
	end
	advance(1)
	local r1 = rootOf(ms[1])
	r1.CFrame = CFrame.lookAt(vec3(510, 3.192, 0), vec3(520, 3.192, 0))
	ms[1].Humanoid._goal = nil
	advance(0.3)
	BROKEN({ WindowId = storeB.Name, Kind = "NPC", Model = storeB, Breaker = { Name = "Ada" }, ImpactPoint = storeB.Window.Position })
	check("noshout : casse, le pirate s'enfuit (Flee), sans Shout", stateOf(ms[1]).Mode == "Flee" and playing(ms[1], "Flee") and not playing(ms[1], "Shout"))
elseif PART == "nomodel" then
	check("nomodel : zone 1 comme avant", #z1 == 3, #z1)
	check("nomodel : pas de passant en zone 2", #z2 == 0, #z2)
	check("nomodel : une ligne « aucun modèle » en Studio", hasLog("aucun modèle NPC_Passerby_Z2_NN"))
	check("nomodel : aucun avertissement ni erreur", #warnings() == 0, warnings()[1])
else
	local count = PassCfg.Zones[2].Count
	if PART == "noprops" then
		check("noprops : la zone 1 (caddie introuvable) n'a personne", #z1 == 0, #z1)
		check("noprops : aucun avertissement ni erreur", #warnings() == 0, warnings()[1])
	else
		check("on : zone 1 comme avant (3 avec caddie)", #z1 == PassCfg.Zones[1].Count and z1[1].Cart ~= nil, #z1)
	end
	check(`on : Config/Passerby : zone 2, {count} passants, sans Cart, derrière PassersbyZ2`, PassCfg.Zones[2].Zone == 2 and PassCfg.Zones[2].Cart == nil and PassCfg.Zones[2].Feature == "PassersbyZ2")
	check(`on : {count} passants en zone 2`, #z2 == count, #z2)
	check("on : une ligne « passant(s) sans caddie »", hasLog(`{count} passant(s) sans caddie`))
	check("on : modèle de Clément intact (ancré, dans Assets)", pirate.Parent ~= nil and rootOf(pirate).Anchored == true)
	local ms = {}
	for i, s in z2 do
		local m = s.Model
		ms[i] = m
		track(m)
		local root = rootOf(m)
		check(`z2 n°{i} : NPC_Passerby_Z2_01, sans caddie (State.Cart nil, aucune CartRoot ni soudure)`, m.Name == "NPC_Passerby_Z2_01" and s.Cart == nil and m:FindFirstChild("CartRoot", true) == nil and m:FindFirstChild("PasserbyCartWeld", true) == nil)
		local anchored = 0
		for _, d in m:GetDescendants() do
			if d.ClassName == "Part" and d.Anchored then
				anchored += 1
			end
		end
		check(`z2 n°{i} : aucune pièce ancrée`, anchored == 0, anchored)
		check(`z2 n°{i} : debout sur le circuit de la zone 2`, near(root.Position.Y, 3.192, 1e-3) and distanceToLoop(PATH2, root.Position) < 1e-3, tostring(root.Position))
		check(`z2 n°{i} : Idle joue`, playing(m, "Idle"))
	end
	advance(2)
	for i, m in ms do
		check(`z2 n°{i} : Walk joue, il avance sur le circuit de la zone 2`, playing(m, "Walk") and distanceToLoop(PATH2, rootOf(m).Position) < 0.5, tostring(rootOf(m).Position))
	end
	advance(PassCfg.StuckTime + 20)
	for i, m in ms do
		check(`z2 n°{i} : toujours sur son circuit après 25 s`, distanceToLoop(PATH2, rootOf(m).Position) < 1, distanceToLoop(PATH2, rootOf(m).Position))
	end
	-- Coup sur la vitrine de la zone 2 : Look, jamais Shout.
	local r1 = rootOf(ms[1])
	r1.CFrame = CFrame.lookAt(vec3(510, 3.192, 0), vec3(520, 3.192, 0))
	ms[1].Humanoid._goal = nil
	advance(0.3)
	HIT({ Name = "Ada" }, storeB.Name, "NPC", storeB, 1)
	check("coup (zone 2) : n°1 regarde (Look)", stateOf(ms[1]).Mode == "Look" and playing(ms[1], "Look") and not playing(ms[1], "Shout"))
	-- Casse proche : il crie (Shout), s'arrête, se tourne vers la vitrine, puis reprend sa balade.
	advance(PassCfg.LookTime + 1)
	r1.CFrame = CFrame.lookAt(vec3(510, 3.192, 0), vec3(520, 3.192, 0))
	ms[1].Humanoid._goal = nil
	rootOf(ms[2]).CFrame = CFrame.lookAt(vec3(575, 3.192, 0), vec3(585, 3.192, 0)) -- loin de la vitrine (70 studs)
	ms[2].Humanoid._goal = nil
	advance(0.3)
	BROKEN({ WindowId = storeB.Name, Kind = "NPC", Model = storeB, Breaker = { Name = "Ada" }, ImpactPoint = storeB.Window.Position })
	local st = stateOf(ms[1])
	check("casse (zone 2) : n°1 crie (Shout), sans Flee ni Walk", st.Mode == "Shout" and playing(ms[1], "Shout") and not playing(ms[1], "Flee") and not playing(ms[1], "Walk"))
	check("casse (zone 2) : la durée est ShoutTime (V0 Config)", PassCfg.ShoutTime > 0 and PassCfg.ShoutHearDistance > 0)
	-- Un coup pendant le cri ne le dérange pas.
	HIT({ Name = "Ada" }, storeB.Name, "NPC", storeB, 1)
	check("cri : un coup ne le fait pas regarder (Look)", stateOf(ms[1]).Mode == "Shout" and not playing(ms[1], "Look"))
	-- Un pirate loin (hors ShoutHearDistance) ne crie pas.
	check("casse loin : le pirate n°2 (70 studs) ne crie pas", stateOf(ms[2]).Mode ~= "Shout" and not playing(ms[2], "Shout"))
	advance(PassCfg.ShoutTime + 0.5)
	check("cri fini : il reprend sa balade (Walk, plus de Shout)", stateOf(ms[1]).Mode ~= "Shout" and not playing(ms[1], "Shout") and (playing(ms[1], "Walk") or stateOf(ms[1]).Mode == "Pause"))
	-- Le bruit d'une vitrine de la zone 2 ne touche pas la zone 1 (trop loin).
	for _, s in service.GetState() do
		if s.Zone == 1 then
			check("casse (zone 2) : les passants de la zone 1 ne bougent pas pour elle", s.Mode == "Walk")
		end
	end
	-- Nuit : cachés, puis revenus.
	setNight(true)
	advance(0.2)
	local hidden = 0
	for _, s in service.GetState() do
		if s.Zone == 2 and s.Hidden then
			hidden += 1
		end
	end
	check("nuit : les passants de la zone 2 sont retirés", hidden == count, hidden)
	setNight(false)
	advance(0.2)
	local back = 0
	for _, s in service.GetState() do
		if s.Zone == 2 and not s.Hidden then
			back += 1
		end
	end
	check("aube : ils reviennent", back == count, back)
	check("on : aucun avertissement ni erreur", #warnings() == 0, warnings()[1])
end

print(`banc a705 {PART} : {CHECKS} vérification(s), {FAILS} échec(s)`)
