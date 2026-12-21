-- Banc reseau2112, partie PNJ : voir run.sh. Faux Roblox du banc a590 (harness.luau), vrais PasserbyService et FarPace.
local near_, farAway = nil, nil
local function liveOn(name) return FEATURES[name] == true or FEATURES[name .. "Dev"] == true end
local function loadFar(on)
	local fn = assert(loadstring(FARPACE, "FarPace"))
	local module = { On = function(n) return on and liveOn(n) end }
	local shared = { WaitForChild = function() return module end }
	setfenv(fn, setmetatable({
		require = function(m) return m end,
		game = { GetService = function(_, n) return if n == "Players" then Players else { WaitForChild = function() return shared end } end },
	}, { __index = getfenv(1) }))
	return fn()
end
local function player(position)
	local character = node("Model", "Joueur")
	local root = node("Part", "HumanoidRootPart", character)
	root.CFrame = CFrame.new(position)
	return { Character = character }
end
local people = {}
function Players.GetPlayers() return people end

---------------------------------------------------------------- FarPace et farStroll
local Far = loadFar(true)
people = { player(vec3(0, 0, 0)), { Character = nil } }
local at = Far.Players()
check("Players : nil si coupé, liste si allumé", (at ~= nil) == EXPECT_ON)
if at then
	check("Players : un joueur sans personnage est ignoré", #at == 1)
	check("loin (300), point à 50 : attend", Far.Skip(10, vec3(300, 0, 0), vec3(350, 0, 0), 10.1, at) == true)
	check("loin, 0,5 s passées : joué", Far.Skip(10, vec3(300, 0, 0), vec3(350, 0, 0), 10.5, at) == false)
	check("à 200 d'un joueur : joué", Far.Skip(10, vec3(200, 0, 0), vec3(250, 0, 0), 10.1, at) == false)
	check("point visé à 10 : joué", Far.Skip(10, vec3(300, 0, 0), vec3(310, 0, 0), 10.1, at) == false)
	check("aucun joueur : attend", Far.Skip(10, vec3(0, 0, 0), vec3(50, 0, 0), 10.1, {}) == true)
end
local stroll = (function()
	local fn = assert(loadstring(STROLL .. "\nreturn farStroll", "farStroll"))
	setfenv(fn, setmetatable({ FarPace = { Skip = function() return true end } }, { __index = getfenv(1) }))
	return fn()
end)()
local function witness(change)
	local w = { state = "Stroll", walking = true, laneReady = true, fleeUntil = 0, filming = false, approaching = false, avoiding = false,
		unstickUntil = 0, narrowWaitUntil = 0, steppedAt = 0, root = { Position = vec3(0, 0, 0) }, path = { vec3(50, 0, 0) }, pathIndex = 1 }
	for k, v in change do w[k] = v end
	return w
end
check("témoin en balade : peut attendre", stroll(witness({}), 1, {}) == true)
for name, change in { regard = { state = "Watch" }, appel = { state = "Call" }, arret = { walking = false }, voies = { laneReady = false },
	fuite = { fleeUntil = 5 }, photo = { filming = true }, approche = { approaching = true }, ecart = { avoiding = true },
	degagement = { unstickUntil = 5 }, passage = { narrowWaitUntil = 5 }, vide = { path = {} } } do
	check(`témoin, {name} : jamais ralenti`, stroll(witness(change), 1, {}) == false)
end

---------------------------------------------------------------- passants : un circuit de 4 points, un tour et demi
local zone = node("Folder", "Zone_1", node("Folder", "Map", Workspace))
newStore("STORE_Z1", zone, 1, vec3(40, 4, -30))
local loop = { vec3(0, 0, 0), vec3(80, 0, 0), vec3(80, 0, 40), vec3(0, 0, 40) }
newPaths(zone, loop)
local folder = node("Folder", "Passersby", node("Folder", "Assets", ReplicatedStorage))
newPasserbyTemplate(node("Folder", "Models", folder), "NPC_Passerby_Z1_01")
newCartTemplate(node("Folder", "Props", folder), "ENV_Z1_Caddie")
-- Le vrai FarPace dans l'arbre du service, avec un compteur de pas joués.
local real = loadFar(true)
local asked, waited = 0, 0
local slot = node("ModuleScript", "FarPace", game:FindFirstChild("Services"):FindFirstChild("Npc"))
slot._value = {
	Players = real.Players,
	Skip = function(...)
		local skip = real.Skip(...)
		asked += 1
		if skip then waited += 1 end
		return skip
	end,
}
people = { player(vec3(5000, 0, 0)) }
local service = loadService()
local list = service.GetState()
check("passants créés", #list == 3, #list)
for _, s in list do track(s.Model) end
local worst = 0
local visited = {}
for i in list do visited[i] = {} end
for _ = 1, 40 * 20 do
	advance(0.05)
	for i, s in list do
		local p = rootOf(s.Model).Position
		worst = math.max(worst, distanceToLoop(loop, p))
		for k, point in loop do
			if flatDistance(p, point) <= 2.5 then visited[i][k] = true end
		end
	end
end
check("loin de tout joueur : ils restent sur leur circuit", worst <= 2.5, worst)
local all = true
for i in list do
	local n = 0
	for _ in visited[i] do n += 1 end
	if n < 2 then all = false end
end
check("loin de tout joueur : ils avancent de point en point (au moins 2 en 40 s)", all)
if EXPECT_ON then
	check("loin : la plupart des pas attendent", asked > 0 and waited / asked > 0.5, `{waited} / {asked}`)
else
	check("coupé : FarPace n'est jamais consulté", asked == 0, asked)
end
print(`mesure passants loin : {waited} pas sur {asked} épargnés en 40 s`)
asked, waited = 0, 0
people = { player(vec3(40, 0, 20)) }
advance(10)
check("un joueur près : cadence d'avant", waited == 0, waited)
print(`{CHECKS} vérification(s), {FAILS} échec(s)`)
