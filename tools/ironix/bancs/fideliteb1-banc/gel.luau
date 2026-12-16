-- Banc fideliteb1, partie « gel » (chantier de fidélité, F-027) : vrai AnimationController (démarré sur un faux personnage :
-- piste TreadmillRun du tapis et piste Walk de Roblox), vrais Shared/Anim/StrikeFeel, Config/AnimFeel, Features, DeepFreeze et
-- Contract/Animations ; faux AnimPlayer, MarkerSounds et LiveFeatures (GEL_MODE "on" : AnimFreezeFactor allumé ; "off" :
-- coupé). Horloge de task.delay à la main.
-- Scénario (casse de vitrine pendant le tapis) : le rythme du tapis règle TreadmillRun à 1,5 ; arrêt sur image de 0,06 s
-- (AnimationController.FreezePlayer, ou l'arrêt d'avant de ShatterController s'il n'existe pas : StrikeFeel.hold sur chaque
-- piste) ; à 0,03 s le rythme passe à 2,2 (AnimationController.AdjustPlayer) ; attendu : piste figée jusqu'à la fin de l'arrêt,
-- puis 2,2 (la vitesse de son propriétaire), Walk rendue à 1.
local ON = GEL_MODE == "on"
local checks, fails = 0, 0
local function check(ok, label)
	checks += 1
	if ok then
		if VERBOSE then
			print("ok    " .. label)
		end
	else
		fails += 1
		print("ÉCHEC " .. label)
	end
end
local function near(a, b)
	return type(a) == "number" and math.abs(a - b) < 1e-9
end

---------------------------------------------------------------- horloge
local now = 0
local timers = {}
local fakeTask = {
	delay = function(d, f, ...)
		table.insert(timers, { at = now + d, f = f, args = table.pack(...) })
	end,
	spawn = function(f, ...)
		f(...)
	end,
	defer = function(f, ...)
		f(...)
	end,
}
local function advance(dt)
	local target = now + dt
	while true do
		local best, index = nil, nil
		for i, t in timers do
			if t.at <= target and (best == nil or t.at < best.at) then
				best, index = t, i
			end
		end
		if best == nil then
			break
		end
		table.remove(timers, index)
		now = best.at
		best.f(table.unpack(best.args, 1, best.args.n))
	end
	now = target
end

---------------------------------------------------------------- faux objets
local function signal()
	local s = { fns = {} }
	function s:Connect(fn)
		table.insert(self.fns, fn)
		return { Disconnect = function() end }
	end
	function s:Once(fn)
		return self:Connect(fn)
	end
	return s
end
local function track(name)
	local t = { Name = name, Speed = 1, IsPlaying = true, Length = 1, Stopped = signal() }
	function t:AdjustSpeed(s)
		self.Speed = s
	end
	return t
end
local RUN, WALK = track("TreadmillRun"), track("Walk")
local animator = { ClassName = "Animator" }
function animator:IsA(c)
	return c == "Animator"
end
function animator:GetPlayingAnimationTracks()
	local out = {}
	for _, t in { RUN, WALK } do
		if t.IsPlaying then
			table.insert(out, t)
		end
	end
	return out
end
local humanoid = { ClassName = "Humanoid", Running = signal() }
function humanoid:IsA(c)
	return c == "Humanoid"
end
function humanoid:FindFirstChildOfClass(c)
	return if c == "Animator" then animator else nil
end
animator.Parent = humanoid
local character = { ClassName = "Model", ChildAdded = signal(), ChildRemoved = signal() }
function character:FindFirstChildOfClass(c)
	return if c == "Humanoid" then humanoid else nil
end
function character:FindFirstChild(_name)
	return nil
end
function character:GetChildren()
	return {}
end
local attributes = { TrainingMachine = "Treadmill" }
local player = { Name = "Ironix", Character = character, CharacterAdded = signal(), CharacterRemoving = signal() }
function player:GetAttribute(k)
	return attributes[k]
end
function player:GetAttributeChangedSignal(_k)
	return signal()
end

---------------------------------------------------------------- faux arbre et require
local function node(name, class, source, parent)
	local n = setmetatable({ Name = name, ClassName = class, Source = source, Children = {}, Parent = parent }, {
		__index = function(t, k)
			return rawget(t, "Children")[k]
		end,
	})
	function n:FindFirstChild(child)
		return self.Children[child]
	end
	function n:WaitForChild(child)
		local c = self.Children[child]
		assert(c, "WaitForChild sans réponse : " .. child)
		return c
	end
	function n:IsA(c)
		return self.ClassName == c
	end
	if parent then
		parent.Children[name] = n
	end
	return n
end

local FLAGS = { AnimFreezeFactor = ON }
local replicated = node("ReplicatedStorage", "ReplicatedStorage")
local shared = node("Shared", "Folder", nil, replicated)
local config = node("Config", "Folder", nil, shared)
local contract = node("Contract", "Folder", nil, shared)
local anim = node("Anim", "Folder", nil, shared)
node("AnimFeel", "ModuleScript", ANIMFEEL_SOURCE, config)
node("DeepFreeze", "ModuleScript", FREEZE_SOURCE, config)
node("Features", "ModuleScript", FEAT_SOURCE, config)
node("Animations", "ModuleScript", ANIMS_SOURCE, contract)
local strikeNode = node("StrikeFeel", "ModuleScript", STRIKE_SOURCE, anim)
node("AnimPlayer", "ModuleScript", nil, anim).Value = (function()
	local AP = {}
	function AP.playerFolder()
		return nil
	end
	function AP.waitForAnimator(_model)
		return animator
	end
	function AP.preload()
		return 0
	end
	function AP.new()
		local self = { tracks = { TreadmillRun = RUN } }
		function self:LoadAll()
			return 1
		end
		function self:OnMarker()
			return function() end
		end
		function self:Play(name)
			local t = self.tracks[name]
			if t then
				t.IsPlaying = true
			end
			return t
		end
		function self:Stop() end
		function self:IsPlaying(name)
			local t = self.tracks[name]
			return t ~= nil and t.IsPlaying
		end
		function self:Destroy() end
		return self
	end
	return AP
end)()
node("MarkerSounds", "ModuleScript", nil, anim).Value = { Player = {}, check = function() end, play = function() end }
node("LiveFeatures", "ModuleScript", nil, shared).Value = {
	On = function(name)
		return FLAGS[name] == true
	end,
}
local controllers = node("Controllers", "Folder")
local ctrlNode = node("AnimationController", "ModuleScript", CTRL_SOURCE, controllers)

local fakeGame = {}
function fakeGame:GetService(name)
	if name == "Players" then
		return { LocalPlayer = player }
	elseif name == "ReplicatedStorage" then
		return replicated
	elseif name == "RunService" then
		return { IsStudio = function()
			return false
		end }
	end
	error("service absent : " .. name)
end
function fakeGame:IsLoaded()
	return true
end

local cache = {}
local function req(mod)
	if cache[mod] ~= nil then
		return cache[mod]
	end
	local value
	if mod.Value ~= nil then
		value = mod.Value
	else
		local fn = assert(loadstring(mod.Source, mod.Name))
		setfenv(fn, setmetatable({ script = mod, require = req, task = fakeTask, game = fakeGame, warn = function() end }, { __index = _G }))
		value = fn()
	end
	cache[mod] = value
	return value
end

---------------------------------------------------------------- 0. interrupteurs du fichier
local Features = req(config.Features)
check(Features.AnimFreezeFactor == false and Features.AnimFreezeFactorDev == true, "Features : AnimFreezeFactor éteint en PROD, AnimFreezeFactorDev allumé")

---------------------------------------------------------------- 1. scénario
local Strike = req(strikeNode)
local Ctrl = req(ctrlNode)
Ctrl.Start()
check(RUN.IsPlaying and Ctrl.AdjustPlayer("TreadmillRun", 1.5) == true and near(RUN.Speed, 1.5), "rythme du tapis : TreadmillRun à 1,5")

local function freeze(duration)
	if type(Ctrl.FreezePlayer) == "function" and Ctrl.FreezePlayer(duration) then
		return "AnimationController"
	end
	for _, t in animator:GetPlayingAnimationTracks() do -- arrêt d'avant de ShatterController (StrikeFeel.hold)
		Strike.hold(t, duration)
	end
	return "ShatterController"
end
local by = freeze(0.06)
if ON then
	check(by == "AnimationController", "allumé : l'arrêt sur image est tenu par AnimationController.FreezePlayer")
else
	check(by == "ShatterController", "coupé : FreezePlayer refuse, l'arrêt d'avant de ShatterController joue")
end
check(near(RUN.Speed, 0) and near(WALK.Speed, 0), "arrêt sur image : toutes les pistes figées")
advance(0.03)
Ctrl.AdjustPlayer("TreadmillRun", 2.2)
if ON then
	check(near(RUN.Speed, 0), `le rythme change pendant l'arrêt : la piste reste figée (vitesse {RUN.Speed})`)
else
	check(near(RUN.Speed, 2.2), "coupé : le rythme écrit tout de suite, comme avant")
end
advance(0.05)
if ON then
	check(near(RUN.Speed, 2.2), `fin de l'arrêt : TreadmillRun à 2,2, la vitesse de son propriétaire (lue {RUN.Speed})`)
else
	check(near(RUN.Speed, 1.5), "coupé : la vitesse notée au départ revient, comme avant (1,5)")
end
check(near(WALK.Speed, 1), "Walk rendue à 1")

---------------------------------------------------------------- 2. arrêt au marqueur Impact pendant l'arrêt de la casse
if ON then
	Strike.hold(RUN, 0.1) -- arrêt au marqueur Impact (StrikeFeel.impact), plus long
	freeze(0.06)
	advance(0.03)
	Ctrl.AdjustPlayer("TreadmillRun", 1.8)
	advance(0.05)
	check(near(RUN.Speed, 0), "arrêts cumulés : la casse finie, l'arrêt Impact tient encore la piste")
	advance(0.05)
	check(near(RUN.Speed, 1.8), `les deux arrêts finis : 1,8, la dernière vitesse du rythme (lue {RUN.Speed})`)
	FLAGS.AnimFreezeFactor = false
	check(type(Ctrl.FreezePlayer) == "function" and Ctrl.FreezePlayer(0.06) == false and near(RUN.Speed, 1.8), "rallumable sans republier : coupé à chaud, FreezePlayer refuse et ne touche rien")
end

print(`banc fideliteb1 gel {GEL_MODE} : {checks} vérification(s), {fails} échec(s)`)
