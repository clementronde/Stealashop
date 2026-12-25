--!nocheck
-- Banc lot I, partie F-030 (boucle des objets exposés : phase tirée de la position). Le contrôleur réel (SOURCE, posé par
-- run.sh) tourne dans un faux Roblox minimal ; PASS = "off" (ItemLoopPhase et Dev coupés), "on" (ItemLoopPhase = true),
-- "dev" (seulement ItemLoopPhaseDev, IsDev vrai), "devprod" (ItemLoopPhaseDev, IsDev faux).
-- "sanscache" : "on" avec AnimTrackCache coupé (une piste neuve à chaque retour, comme avant le 18/12).
local CHECKS, FAILS = 0, 0
local function check(cond, label)
	CHECKS += 1
	if not cond then
		FAILS += 1
		print("ÉCHEC : " .. label)
	elseif VERBOSE then
		print("ok : " .. label)
	end
end

local function signal()
	local handlers = {}
	local s = {}
	function s.Connect(_, fn)
		local c = { fn = fn }
		table.insert(handlers, c)
		function c.Disconnect()
			c.dead = true
		end
		return c
	end
	function s.Fire()
		for _, c in handlers do
			if not c.dead then
				c.fn()
			end
		end
	end
	return s
end

-- Noeuds de l'arbre de faux modules et de faux modèles.
local function node(class, name, value)
	local n = { ClassName = class, Name = name, value = value, kids = {}, Parent = nil }
	function n:IsA(c)
		return self.ClassName == c
	end
	function n:FindFirstChild(k)
		return self.kids[k]
	end
	function n:WaitForChild(k)
		return self.kids[k]
	end
	function n:FindFirstChildOfClass(c)
		for _, kid in self.kids do
			if kid.ClassName == c then
				return kid
			end
		end
		return nil
	end
	function n:FindFirstChildWhichIsA() -- L-1018 : le contrôleur y cherche un Motor6D, ces modèles n'en ont pas
		return nil
	end
	function n:add(kid)
		self.kids[kid.Name] = kid
		kid.Parent = self
		return kid
	end
	return n
end

local function v3(x, y, z)
	return setmetatable({ X = x, Y = y, Z = z, Magnitude = math.sqrt(x * x + y * y + z * z) }, {
		__sub = function(a, b)
			return v3(a.X - b.X, a.Y - b.Y, a.Z - b.Z)
		end,
	})
end

local LOOP_LENGTH = 5
local tracks = {}
local function newTrack(length)
	local t = { Length = length, TimePosition = 0, Looped = false, Playing = false, lengthSignal = signal() }
	function t:Play()
		self.Playing = true
		self.TimePosition = 0 -- comme Roblox : une piste relancée repart du début
	end
	function t:Stop()
		self.Playing = false
	end
	function t:Destroy() end
	function t:GetPropertyChangedSignal()
		return self.lengthSignal
	end
	return t
end

local PHASED = PASS == "on" or PASS == "dev" or PASS == "sanscache"
local cfgRoot = node("Folder", "Config")
local shared = node("Folder", "Shared")
shared:add(cfgRoot)
local contract = shared:add(node("Folder", "Contract"))
contract:add(node("ModuleScript", "Animations", { FolderName = "Animations", ItemLoop = { Name = "Boucle" } }))
cfgRoot:add(node("ModuleScript", "ItemIdle", { LoopEnabled = true, LoopMaxDistance = 100, LoopCheckInterval = 0.5 }))
local OFF = PASS == "off"
cfgRoot:add(node("ModuleScript", "Features", {
	ItemLoopPhase = PASS == "on" or PASS == "sanscache",
	ItemLoopPhaseDev = PASS == "dev" or PASS == "devprod",
	AnimTrackCache = PASS ~= "sanscache", -- allumé partout depuis le 18/12 (0ee7e8ad)
}))
local trackCache = shared:add(node("Folder", "Anim")):add(node("ModuleScript", "TrackCache"))
cfgRoot:add(node("ModuleScript", "Settings", { UltraPerf = function() return false end })) -- ULTRA PERFORMANCE (Cantin 25/12), éteint : banc ultraperf2512
cfgRoot:add(node("ModuleScript", "ProductIds", { IsDev = PASS == "dev" }))

local models = {}
local lateLength = false
local function makeModel(name, position)
	local model = node("Model", name)
	function model:GetPivot()
		return { Position = self.pos }
	end
	function model:IsDescendantOf()
		return true
	end
	model.pos = position
	local folder = model:add(node("Folder", "Animations"))
	folder:add(node("Animation", "Boucle", nil)).AnimationId = "rbxassetid://1"
	local controller = model:add(node("AnimationController", "AnimationController"))
	local animator = controller:add(node("Animator", "Animator"))
	animator.Destroying, animator.AncestryChanged = signal(), signal() -- lus par TrackCache
	function animator:LoadAnimation()
		local t = newTrack(if lateLength then 0 else LOOP_LENGTH)
		table.insert(tracks, t)
		model.lastTrack = t
		return t
	end
	table.insert(models, model)
	return model
end

local tagged = { DisplayItem = {}, CarriedItem = {} }
local added = { DisplayItem = signal(), CarriedItem = signal() }
local coroutineLoop
local addedHandlers = {}
local env = {
	game = {
		GetService = function(_, name)
			if name == "CollectionService" then
				return {
					GetInstanceAddedSignal = function(_, tag)
						return { Connect = function(_, fn) addedHandlers[tag] = fn end }
					end,
					GetInstanceRemovedSignal = function()
						return { Connect = function() end }
					end,
					GetTagged = function(_, tag)
						return tagged[tag]
					end,
				}
			elseif name == "ReplicatedStorage" then
				return { WaitForChild = function(_, k) return shared end }
			elseif name == "Workspace" then
				return { CurrentCamera = { CFrame = { Position = v3(0, 0, 0) } } }
			end
			if name == "Players" then
				return { LocalPlayer = {} }
			end
			error("service inattendu " .. name)
		end,
	},
	script = {},
	require = function(m)
		return m.value
	end,
	task = {
		spawn = function(fn)
			coroutineLoop = coroutine.create(fn)
			coroutine.resume(coroutineLoop)
		end,
		wait = function()
			coroutine.yield()
		end,
	},
	math = math, pcall = pcall, type = type, typeof = typeof, error = error, rawequal = rawequal, table = table, string = string,
	tostring = tostring, pairs = pairs, ipairs = ipairs, next = next, setmetatable = setmetatable, warn = print, print = print,
}
-- model:IsDescendantOf(Workspace) : le faux Workspace est le même objet à chaque appel
local ws = env.game.GetService(nil, "Workspace")
env.game.GetService = (function(orig)
	return function(self, name)
		if name == "Workspace" then
			return ws
		end
		return orig(self, name)
	end
end)(env.game.GetService)

local cacheFn = loadstring(TRACKCACHE)
setfenv(cacheFn, env)
trackCache.value = cacheFn()

local fn = loadstring(SOURCE)
setfenv(fn, env)
local Controller = fn()

local function startWith(list)
	for _, m in list do
		table.insert(tagged.DisplayItem, m)
	end
	Controller.Start()
end

-- Phases de référence calculées à part (littéraux) : position (3, 1, 5), (10, 1, 5), (3.2, 1, 5) (même demi-stud que le premier).
local P_A, P_B = 0.6703451855864841, 0.4714748695369053

check(math.abs(Controller.PhaseOf(v3(3, 1, 5)) - P_A) < 1e-6, "PhaseOf(3, 1, 5) = 0,67034518...")
check(math.abs(Controller.PhaseOf(v3(10, 1, 5)) - P_B) < 1e-6, "PhaseOf(10, 1, 5) = 0,47147486...")
check(Controller.PhaseOf(v3(3.2, 1, 5)) == Controller.PhaseOf(v3(3, 1, 5)), "même demi-stud : même phase")
local seen, inRange = {}, true
for x = 0, 9 do
	for z = 0, 9 do
		local p = Controller.PhaseOf(v3(x * 1.5, 1, z * 1.5))
		if p < 0 or p >= 1 then
			inRange = false
		end
		seen[math.floor(p * 1000)] = true
	end
end
local distinct = 0
for _ in seen do
	distinct += 1
end
check(inRange, "100 positions : phase toujours dans [0, 1[")
check(distinct >= 80, `100 positions : au moins 80 phases distinctes au millième (trouvé {distinct})`)

local a = makeModel("ITM_A_1", v3(3, 1, 5))
local b = makeModel("ITM_A_2", v3(10, 1, 5))
startWith({ a, b })
local ta, tb = a.lastTrack, b.lastTrack
check(ta ~= nil and tb ~= nil and ta.Playing and tb.Playing, "deux copies : les deux boucles jouent")
local stats = Controller.GetStats()
check(stats.Tracked == 2 and stats.Playing == 2, "GetStats : 2 suivis, 2 joués")
if PHASED then
	check(math.abs(ta.TimePosition - P_A * LOOP_LENGTH) < 1e-6, `copie A : TimePosition = phase × durée (trouvé {ta.TimePosition})`)
	check(math.abs(tb.TimePosition - P_B * LOOP_LENGTH) < 1e-6, `copie B : TimePosition = phase × durée (trouvé {tb.TimePosition})`)
	check(math.abs(ta.TimePosition - tb.TimePosition) > 0.5, "les deux copies ne bougent plus ensemble")
	check(ta.Looped == true, "boucle gardée (Looped)")
else
	check(ta.TimePosition == 0 and tb.TimePosition == 0, `{PASS} : les deux copies partent à 0, comme avant`)
end

-- Reprise : l'objet s'éloigne (arrêt) puis revient (nouvelle piste), même position, même phase.
local cameraFar = ws.CurrentCamera
cameraFar.CFrame = { Position = v3(500, 0, 0) }
coroutine.resume(coroutineLoop)
check(not ta.Playing and not tb.Playing, "caméra lointaine : boucles arrêtées")
cameraFar.CFrame = { Position = v3(0, 0, 0) }
coroutine.resume(coroutineLoop)
local ta2 = a.lastTrack
if PASS == "sanscache" then
	check(ta2 ~= ta and ta2.Playing, "retour près de la caméra : nouvelle piste jouée")
else
	check(ta2 == ta and #tracks == 2 and ta2.Playing, "retour près de la caméra : la même piste reprend, rien de rechargé (AnimTrackCache)")
end
if PHASED then
	check(math.abs(ta2.TimePosition - P_A * LOOP_LENGTH) < 1e-6, "reprise : même position, même phase de départ")
else
	check(ta2.TimePosition == 0, "reprise : départ à 0, comme avant")
end

-- Durée connue en retard : la phase s'applique à l'arrivée de Length, une seule fois.
lateLength = true
local c = makeModel("ITM_A_3", v3(3, 1, 5))
table.insert(tagged.DisplayItem, c)
addedHandlers.DisplayItem(c)
coroutine.resume(coroutineLoop)
local tc = c.lastTrack
check(tc ~= nil and tc.Playing, "objet ajouté : boucle jouée avant que la durée soit connue")
check(tc.TimePosition == 0, "durée inconnue : pas de saut hasardeux")
tc.Length = LOOP_LENGTH
tc.lengthSignal.Fire()
if PHASED then
	check(math.abs(tc.TimePosition - P_A * LOOP_LENGTH) < 1e-6, "durée connue après coup : phase appliquée")
	tc.TimePosition = 1
	tc.lengthSignal.Fire()
	check(tc.TimePosition == 1, "signal déconnecté : phase appliquée une seule fois")
else
	check(tc.TimePosition == 0, "coupé : jamais de phase, même après la durée")
end
print(string.format("lot I, F-030 (passe %s) : %d vérification(s), %d échec(s)", PASS, CHECKS, FAILS))
