-- Banc momentsons2512 : voir run.sh.
local checks, fails = 0, 0
local function check(cond, label, detail)
	checks += 1
	if not cond then fails += 1 print("ÉCHEC " .. label .. (if detail ~= nil then " (" .. tostring(detail) .. ")" else "")) elseif VERBOSE then print("ok    " .. label) end
end
local NOW = 100
local warnings = 0
-- Un monde neuf : sons posés (nom -> dossier), interrupteur.
local function world(sounds, on)
	local w = { played = {}, on = on, handlers = {}, delays = {} }
	local function signal(name) return { Connect = function(_, f) w.handlers[name] = f end } end
	local folders = {}
	local function find(name)
		local folder = sounds[name]
		if not folder then return nil end
		folders[folder] = folders[folder] or { Name = folder }
		return { Name = name, Parent = folders[folder] }
	end
	local MarkerSounds = {
		find = find,
		playSound = function(template, at)
			local s = { Name = template.Name, at = at }
			function s:Destroy() self.gone = true end
			table.insert(w.played, s)
			return s
		end,
	}
	function MarkerSounds.play(name, at)
		local t = find(name)
		if t == nil then warnings += 1 return nil end
		return MarkerSounds.playSound(t, at)
	end
	local function node(name, value)
		return { Name = name, value = value, IsA = function() return true end }
	end
	local shared = {}
	local modules = { LiveFeatures = node("LiveFeatures", { On = function(name) return name == "MomentSounds" and w.on end }) }
	local anim = { WaitForChild = function() return node("MarkerSounds", MarkerSounds) end }
	local net = { WaitForChild = function() return node("Net", { Client = { MarkerSound = signal("MarkerSound"), CatchScene = signal("CatchScene") } }) end }
	function shared:WaitForChild(name) return if name == "Anim" then anim elseif name == "Net" then net else modules[name] end
	function shared:FindFirstChild(name) return modules[name] end
	w.anchors = {}
	local env = {
		script = { Parent = shared }, require = function(m) return m.value end,
		game = { GetService = function(_, name)
			if name == "Workspace" then return { Terrain = "Terrain" } end
			if name == "ReplicatedStorage" then return { WaitForChild = function() return shared end } end
			if name == "ContentProvider" then return { PreloadAsync = function(_, l) w.preloaded = (w.preloaded or 0) + #l end } end
			return { AddItem = function() end }
		end },
		Vector3 = {}, print = print, setmetatable = setmetatable, tostring = tostring, ipairs = ipairs,
		Instance = { new = function() local a = { Destroy = function(self) self.gone = true end } table.insert(w.anchors, a) return a end },
		os = { clock = function() return NOW end }, math = math, type = type, tostring = tostring, pcall = pcall, table = table, string = string,
		typeof = function(v) return if type(v) == "table" and v.X then "Vector3" elseif type(v) == "table" then "Instance" else type(v) end,
		task = { spawn = function(f, ...) f(...) end, delay = function(_, f) f() end }, warn = function() warnings += 1 end,
	}
	local function run(key, extra)
		local e = setmetatable(extra or {}, { __index = env })
		local chunk, err = loadstring(SOURCES[key], key)
		assert(chunk, err)
		setfenv(chunk, e)
		return chunk()
	end
	w.run = run
	w.moments = run("moments")
	modules.MomentSounds = node("MomentSounds", w.moments)
	w.relay = run("relais")
	w.relay.Start()
	w.sounds = MarkerSounds
	function w.names() local t = {} for _, s in w.played do if not s.gone then table.insert(t, s.Name) end end return table.concat(t, ",") end
	return w
end
local AT = { X = 1 }
local V = { X = 0 }

-- 1. Le module.
local w = world({}, true)
check(w.moments.Play("Zone_Enter") == nil and w.moments.PlayAt("Heist_Alarm", V) == nil and #w.played == 0, "son absent : rien")
check(#w.anchors == 0 and warnings == 0, "son absent : ni attache ni avertissement", warnings)
w = world({ Zone_Enter = "UI", Heist_Alarm = "Heist" }, true)
check(w.moments.Play("Zone_Enter") ~= nil and w.names() == "Zone_Enter" and w.played[1].at == nil, "son posé : joué une fois, en 2D")
check(w.moments.Play("Zone_Enter") == nil and #w.played == 1, "redemandé au même moment : une seule lecture")
NOW += 0.1
check(w.moments.Play("Zone_Enter") ~= nil, "redemandé après 0,1 s : joué")
w.moments.PlayAt("Heist_Alarm", V)
check(w.played[3].at == w.anchors[1] and w.anchors[1].Parent == "Terrain" and w.anchors[1].WorldPosition == V, "PlayAt : son 3D à l'endroit")
w.moments.Play("Heist_Alarm", AT); w.moments.Play("Heist_Alarm", { X = 2 })
check(#w.played == 5, "deux sources 3D en même temps : les deux")
w = world({ Zone_Enter = "UI" }, false)
check(w.moments.Play("Zone_Enter") == nil and not w.moments.Has("Zone_Enter") and #w.played == 0, "coupé : rien")

-- 2. Le coup de l'arme (marqueur Impact d'AnimationController).
local function hit(world_, sound, toolId)
	world_.run("coup", { entry = { Sound = sound }, moments = world_.moments, MarkerSounds = world_.sounds, rootPart = function() return AT end,
		player = { Character = { FindFirstChildOfClass = function() return if toolId then { GetAttribute = function() return toolId end } else nil end } } })
end
local BASE = { HitWindow_Impact = "Tools", HitWindowHeavy_Impact = "Tools", SwingBat_Impact = "Tools", FryingPan_Hit = "Weapons", Shovel_Hit = "Tools" }
for _, case in {
	{ "HitWindow_Impact", "FryingPan", true, "FryingPan_Hit", "poêle, son posé : le sien" },
	{ "HitWindowHeavy_Impact", "FryingPan", true, "FryingPan_Hit", "coup lourd : le sien aussi" },
	{ "HitWindow_Impact", "Wrench", true, "HitWindow_Impact", "clé, son absent : le son commun" },
	{ "HitWindow_Impact", "Shovel", true, "HitWindow_Impact", "même nom hors du dossier Weapons : le son commun" },
	{ "HitWindow_Impact", nil, true, "HitWindow_Impact", "rien en main : le son commun" },
	{ "SwingBat_Impact", "FryingPan", true, "SwingBat_Impact", "souffle de la batte : inchangé" },
	{ "HitWindow_Impact", "FryingPan", false, "HitWindow_Impact", "coupé : le son commun" },
} do
	w = world(BASE, case[3])
	hit(w, case[1], case[2])
	check(w.names() == case[4], case[5], w.names())
end
w = world(BASE, true)
w.moments.PrepareWeapon("FryingPan") w.moments.PrepareWeapon("FryingPan") w.moments.PrepareWeapon("Wrench") w.moments.PrepareWeapon(nil)
check(w.preloaded == 1, "son d'arme chargé d'avance, une fois", w.preloaded)

-- 3. L'arrivée en zone safe.
local function arrive(world_)
	world_.run("arrivee", { moments = world_.moments, SAFE = { Sounds = { "Heist_SafeFlash", "Heist_Escape" }, SoundGap = 0.12 }, soundDelay = 0,
		Motion = { PlaySound = function(name) if world_.sounds.find(name) then world_.sounds.play(name) end end } })
end
w = world({ Heist_SafeFlash = "Heist", Heist_Escape = "Heist" }, true) arrive(w)
check(w.names() == "Heist_Escape", "zone safe : Heist_Escape seul", w.names())
w = world({ Heist_SafeFlash = "Heist" }, true) arrive(w)
check(w.names() == "Heist_SafeFlash", "Heist_Escape absent : l'ancien reste", w.names())
w = world({ Heist_SafeFlash = "Heist", Heist_Escape = "Heist" }, false) arrive(w)
check(w.names() == "Heist_SafeFlash,Heist_Escape", "coupé : les deux, comme avant", w.names())

-- 4. Attrapé : Catch_Slam seul chez lui.
local CATCH = { Catch_Impact = "Guard", Arrested_Grab = "Player", Catch_Slam = "Player" }
local function impact(world_) world_.handlers.MarkerSound("Catch_Impact", V, nil) end
w = world(CATCH, true) impact(w)
check(w.names() == "Catch_Impact", "un autre joueur est attrapé près de lui : le choc s'entend", w.names())
w.handlers.CatchScene()
check(w.names() == "", "attrapé au même coup : le choc s'arrête", w.names())
hit(w, "Arrested_Grab", nil)
check(w.names() == "", "attrapé : pas de Arrested_Grab", w.names())
impact(w)
check(w.names() == "", "choc arrivé après la scène : pas joué", w.names())
NOW += 3
impact(w) hit(w, "Arrested_Grab", nil)
check(w.names() == "Catch_Impact,Arrested_Grab", "3 s plus tard : comme avant", w.names())
NOW += 1
w.handlers.CatchScene()
check(w.names() == "Catch_Impact,Arrested_Grab", "un choc plus ancien n'est pas coupé", w.names())
w = world({ Catch_Impact = "Guard", Arrested_Grab = "Player" }, true) impact(w) w.handlers.CatchScene() hit(w, "Arrested_Grab", nil)
check(w.names() == "Catch_Impact,Arrested_Grab", "Catch_Slam absent : rien n'est coupé", w.names())
w = world(CATCH, false) impact(w) w.handlers.CatchScene() hit(w, "Arrested_Grab", nil)
check(w.names() == "Catch_Impact,Arrested_Grab", "coupé : tout comme avant", w.names())
check(warnings == 0, "aucun avertissement de tout le banc", warnings)
print(string.format("%d vérification(s), %d échec(s)", checks, fails))
