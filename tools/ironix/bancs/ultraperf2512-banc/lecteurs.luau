--!nocheck
-- Les contrôleurs qui lisent Settings.UltraPerf : la vraie fonction touchée, prise dans le vrai fichier, jouée sans le mode, avec,
-- puis sans de nouveau. Autour d'elle, le strict nécessaire (env) ; attentes écrites à la main.
SOURCES = {}
--@@SOURCES
local checks, fails = 0, 0
local function check(ok, label)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC " .. label)
	end
end

local Vec = {}
Vec.__index = function(v, key)
	return if key == "Magnitude" then math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z) else nil
end
local function vec(x, y, z)
	return setmetatable({ X = x, Y = y, Z = z }, Vec)
end
Vec.__sub = function(a, b)
	return vec(a.X - b.X, a.Y - b.Y, a.Z - b.Z)
end

local ada = { attributes = {} }
function ada:GetAttribute(name)
	return self.attributes[name]
end
local function ultra(on)
	ada.attributes.UltraPerfMode = on
end
local function run(source, name, env)
	local fn = assert(loadstring(source, "=" .. name))
	setfenv(fn, setmetatable(env, { __index = _G }))
	return fn()
end
local Settings = run(SOURCES["shared/Config/Settings.luau"], "Settings", {
	script = { Parent = {} },
	require = function()
		return setmetatable({ VolumeAttribute = "MusicVolume" }, { __call = function(_, t)
			return t
		end })
	end,
	Enum = setmetatable({}, { __index = function()
		return setmetatable({}, { __index = function(_, key)
			return key
		end })
	end }),
})
-- La fonction `head` du contrôleur, telle quelle ; ses variables extérieures viennent de env.
local function take(file, head, env)
	local source = SOURCES["client/Controllers/" .. file .. ".luau"]
	local from = assert(string.find(source, "\n" .. head, 1, true), file .. " : " .. head .. " introuvable")
	local to = assert(string.find(source, "\nend\n", from, true))
	local body = string.sub(source, from + 1, to + 4)
	local name = string.match(head, "function ([%w_%.]+)%(")
	env.Settings = env.Settings or Settings
	env.Players = { LocalPlayer = ada }
	env.localPlayer, env.player = ada, ada
	return run(body .. "\nreturn " .. name, file, env)
end
local camera = { CFrame = { Position = vec(0, 0, 0) } }

do -- objets exposés : flottement et rotation
	local applied, restored = {}, 0
	local evaluate = take("ItemIdleController", "local function evaluate(", {
		ItemIdle = { MaxDistance = 60, NearDistance = 30, FarInterval = 0.1 }, DisplayMotion = { MaxDistance = 80 }, clock = 5,
		apply = function(entry, _t, still)
			table.insert(applied, still)
			entry.parked = still
		end,
		restore = function(entry)
			restored += 1
			entry.moved = false
		end,
		isOnScreen = function()
			return true
		end,
	})
	local idle = { center = vec(10, 0, 0), float = false, moved = true, far = false, phase = 0 }
	local floating = { center = vec(10, 0, 0), float = true, moved = true, parked = false, far = false, phase = 0 }
	evaluate(idle, camera)
	evaluate(floating, camera)
	check(idle.active and floating.active and restored == 0 and #applied == 0, "objet exposé : animé sans le mode")
	ultra(true)
	for _ = 1, 3 do
		evaluate(idle, camera)
		evaluate(floating, camera)
	end
	check(not idle.active and restored == 1, "objet exposé au repos en ULTRA, reposé une fois")
	check(not floating.active and #applied == 1 and applied[1] == true, "objet qui flotte : posé immobile, une fois")
	ultra(nil)
	evaluate(idle, camera)
	evaluate(floating, camera)
	check(idle.active and floating.active, "objet exposé : animé de nouveau")
end

do -- boucles des objets
	local playing = {}
	local function model(x)
		return {
			IsDescendantOf = function()
				return true
			end,
			GetPivot = function()
				return { Position = vec(x, 0, 0) }
			end,
		}
	end
	local near = model(5)
	local entries = { [near] = { jointed = false }, [model(6)] = { jointed = true } }
	local env = {
		Workspace = { CurrentCamera = camera }, ItemIdle = { LoopMaxDistance = 40 }, entries = entries,
		nearestJointed = function(eye)
			local all = {}
			for m, entry in entries do
				all[m] = eye ~= nil and entry.jointed
			end
			return all
		end,
		play = function(entry)
			playing[entry] = true
		end,
		stop = function(entry)
			playing[entry] = nil
		end,
	}
	local refresh = take("ItemLoopController", "local function refresh(", env)
	local function count()
		refresh()
		local n = 0
		for _ in playing do
			n += 1
		end
		return n
	end
	check(count() == 2, "boucles des objets : jouées sans le mode")
	ultra(true)
	check(count() == 0, "boucles des objets arrêtées en ULTRA")
	ultra(nil)
	check(count() == 2, "boucles des objets : reprises")
end

do -- mutations : l'effet reste posé, le mouvement s'arrête
	local updates, texts, dropped = 0, 0, 0
	local anchor = { CFrame = "A" }
	local fx = { shown = true, onScreen = true, bursting = false, lastAnchor = nil, anchor = anchor }
	local onHeartbeat = take("MutationFxController", "local function onHeartbeat(", {
		sinceCheck = 0, MutationFx = { DistanceCheckInterval = 1e9 }, entries = { { fx = fx } }, checkEntries = function()
			dropped += 1
		end,
		updateFx = function(target)
			updates += 1
			target.lastAnchor = target.anchor.CFrame
		end,
		updateTexts = function()
			texts += 1
		end,
	})
	local function beats(n)
		updates, texts = 0, 0
		for _ = 1, n do
			onHeartbeat(0.016)
		end
		return updates
	end
	check(beats(10) == 10 and texts == 10, "mutation : animée à chaque image sans le mode")
	fx.lastAnchor = nil
	ultra(true)
	check(beats(10) == 1 and texts == 0, "mutation en ULTRA : posée une fois, puis immobile")
	check(fx.shown and dropped == 0, "mutation en ULTRA : son effet et ses couleurs restent")
	anchor.CFrame = "B"
	check(beats(10) == 1, "mutation en ULTRA : replacée quand l'objet bouge")
	fx.bursting = true
	check(beats(4) == 4, "mutation en ULTRA : un saut commencé va au bout")
	fx.bursting = false
	ultra(nil)
	check(beats(10) == 10 and texts == 10, "mutation : animée de nouveau")
end

do -- invite E : visible, lisible, maintien montré ; seul le geste s'arrête
	local gestures = { Enter = { From = 1.15, To = 1, Time = 0.2 }, Press = { To = 0.92, Time = 0.1 } }
	local stepEntry = take("PromptDynamicController", "local function stepEntry(", {
		PlayerSettings = Settings, OnGlass = { FadeIn = 0.1, FadeOut = 0.1 }, PRESS_TIME = 0.1, RELEASE_TIME = 0.1,
		TweenService = { GetValue = function(_, k)
			return k
		end },
	})
	local function entry()
		return {
			Gesture = gestures.Enter, GestureAt = 0, GestureFrom = 1.15, Scale = 1.15, Fade = 0, Holding = false, HoldTime = 0, Progress = 0, From = 0,
			Press = 0, Released = 0, Prompt = { HoldDuration = 1 },
		}
	end
	local shown = entry()
	stepEntry(shown, 0.05)
	check(shown.Scale == 1.15, "invite : grossit en entrant sans le mode")
	ultra(true)
	shown = entry()
	stepEntry(shown, 0.05)
	check(shown.Scale == 1 and shown.Fade == 0.5, "invite en ULTRA : à sa taille tout de suite, elle apparaît comme avant")
	stepEntry(shown, 0.05)
	check(shown.Fade == 1, "invite en ULTRA : bien visible")
	shown.Holding = true
	for _ = 1, 10 do
		stepEntry(shown, 0.05)
	end
	check(math.abs(shown.Progress - 0.5) < 1e-9, "invite en ULTRA : l'anneau du maintien avance (la moitié à 0,5 s)")
	ultra(nil)
end

do -- contours des éléments et des colis
	local released = {}
	local highlight = { Enabled = false }
	local slot = { Highlight = highlight, Focus = false }
	local target = { Parent = true, IsDescendantOf = function()
		return true
	end }
	local candidate = { Target = target, Kind = "Box", Focus = false }
	local env = {
		refreshStand = function() end, pinnedOn = false, candidates = { [target] = candidate }, shownPrompts = {}, Workspace = {}, HIDDEN_IN_OWN_SHOP = {},
		Outlines = { MaxDistance = 40, MaxOutlines = 10, DecorFix = true }, slots = { slot }, focusLook = 1, normalLook = 2,
		inOwnShop = function()
			return false
		end,
		positionOf = function()
			return vec(5, 0, 0)
		end,
		isHidden = function()
			return false
		end,
		applyLook = function() end, sortByFocusThenDistance = function(a, b)
			return a.Distance < b.Distance
		end,
		release = function(one)
			table.insert(released, one)
			one.Slot.Candidate = nil
			one.Slot = nil
		end,
	}
	local refresh = take("OutlineController", "local function refresh(", env)
	refresh(vec(0, 0, 0))
	check(highlight.Enabled == true, "contour d'un élément : allumé sans le mode")
	ultra(true)
	refresh(vec(0, 0, 0))
	check(highlight.Enabled == false and #released == 1, "contour d'un élément : éteint en ULTRA")
	ultra(nil)
	refresh(vec(0, 0, 0))
	check(highlight.Enabled == true, "contour d'un élément : rallumé")

	local box = { Enabled = false, IsDescendantOf = function()
		return true
	end }
	local refreshBoxes = take("ShelfBoxController", "local function refreshOutlines(", {
		outlines = { [box] = true }, farOutlines = {}, labels = {}, reserved = {}, FAR_SKIP = false, FAR_TOLERANCE = 2, Workspace = {},
		ShelfBoxes = { OutlineMaxDistance = 40, MaxOutlines = 25 }, positionOf = function()
			return vec(5, 0, 0)
		end,
	})
	refreshBoxes(vec(0, 0, 0), 0)
	check(box.Enabled == true, "contour d'un colis : allumé sans le mode")
	ultra(true)
	refreshBoxes(vec(0, 0, 0), 0)
	check(box.Enabled == false, "contour d'un colis : éteint en ULTRA")
	ultra(nil)
	refreshBoxes(vec(0, 0, 0), 0)
	check(box.Enabled == true, "contour d'un colis : rallumé")
end

do -- foule, creux de la vitre, secousses, éclats
	local formed, carved = 0, 0
	local crowdOff = take("WitnessCrowdController", "local function crowdOff(", {
		CROWD = { AtNight = false }, NIGHT_PHASE = "NightPhase", Workspace = { GetAttribute = function()
			return nil
		end },
	})
	local form = take("WitnessCrowdController", "local function form(", {
		lastAt = {}, crowds = {}, CROWD = { Cooldown = 10, MaxCrowds = 3 }, crowdOff = crowdOff, crowdOf = function()
			return nil
		end,
		lowEnd = function()
			return false
		end,
		rootOf = function()
			formed += 1 -- la suite (création des personnes) n'est pas jouée ici
			return nil
		end,
		Workspace = {},
	})
	form("magasin", ada, 0, true)
	ultra(true)
	form("magasin", ada, 0, true)
	check(formed == 1, "foule : refusée en ULTRA, formée sans")
	ultra(nil)

	local carveHit = take("ShatterController", "local function carveHit(", {
		brokenWindows = {}, carveState = function()
			carved += 1
			return nil
		end,
	})
	carveHit("vitre", vec(0, 0, 0))
	ultra(true)
	carveHit("vitre", vec(0, 0, 0))
	check(carved == 1, "vitre : creusée sans le mode, jamais en ULTRA")
	local choice = assert(string.match(SOURCES["client/Controllers/ShatterController.luau"], "pickShards%(starts, impact, (if full.-)%)\n"), "nombre d'éclats introuvable")
	local function shards(full)
		return run("return " .. choice, "shards", { full = full, starts = table.create(40, 0), LowEnd = { Shards = 10 }, Settings = Settings, player = ada })
	end
	check(shards(false) == 4, "éclats : 4 en ULTRA")
	ultra(nil)
	check(shards(false) == 10 and shards(true) == 40, "éclats : 10 ou 40 sans le mode")

	local shaken = {}
	local shaker = { Scope = { Break = true } }
	function shaker.On()
		return true
	end
	local add = take("UI/CameraShake", "function CameraShake.Add(", {
		CameraShake = shaker, shakes = shaken, bind = function() end, rng = { NextNumber = function()
			return 1
		end }, os = { clock = function()
			return 0
		end },
	})
	add("Build", { Duration = 1 })
	add("Break", { Duration = 1 })
	check(#shaken == 2, "secousses : jouées sans le mode")
	ultra(true)
	check(add("Build", { Duration = 1 }) == true and add("Break", { Duration = 1 }) == true and #shaken == 2, "secousses : aucune en ULTRA, quelle que soit la source")
	ultra(nil)
end

do -- cadeaux du hub, caisse exclusive, halos
	local moved, luck, culled = 0, 0, 0
	local pose = setmetatable({ Position = vec(5, 0, 0) }, { __mul = function(a)
		return a
	end })
	local poses = { new = function()
		return pose
	end, Angles = function()
		return pose
	end }
	local thing = { Parent = true, IsA = function(_, class)
		return class == "Model"
	end, PivotTo = function()
		moved += 1
	end }
	local stepGifts = take("HubController", "local function stepGifts(", {
		Hub = { Gift = { FloatPeriod = 2, AnimDistance = 100, OnScreenOnly = false, FloatHeight = 1, SpinSpeed = 30 } }, Workspace = { CurrentCamera = camera },
		gifts = { [thing] = { phase = 0, base = pose, radius = 1 } }, CFrame = poses,
	})
	local animate = take("ExclusiveShowcaseController", "local function animate(", {
		clock = 0, luckAsleep = true, readable = function()
			return true
		end, runStep = function()
			luck += 1
		end, SHOWCASE = { SpinPeriod = 5, FloatHeight = 1, FloatPeriod = 2, AnimDistance = 100 }, Workspace = { CurrentCamera = camera }, CFrame = poses,
		showcases = { { crate = thing, rel = pose, axis = vec(5, 0, 0) } }, SHOWCASE_VIEW_RADIUS = 5, PerfLite = { OffScreen = function()
			return false
		end },
	})
	stepGifts(0.1)
	animate(0.1)
	check(moved == 2 and luck == 1, "cadeau et caisse : animés sans le mode")
	ultra(true)
	stepGifts(0.1)
	animate(0.1)
	check(moved == 2 and luck == 2, "cadeau et caisse : immobiles en ULTRA, chances de la caisse à jour")
	ultra(nil)
	stepGifts(0.1)
	animate(0.1)
	check(moved == 4, "cadeau et caisse : animés de nouveau")

	local ray = { angle = 0, radius = 1, attachment = {} }
	local halos = take("DisplayController", "local function animate(", {
		settings = Settings, Workspace = { CurrentCamera = camera }, nextCull = 0, HaloConfig = { EffectsInterval = 0, RaysOnScreenOnly = false },
		cullEffects = function()
			culled += 1
		end, ANIMATION_DISTANCE = 100, RAYS_TURN_SPEED = 1, Vector3 = { new = vec }, os = os,
		animated = { [thing] = { halo = { Parent = true, Position = vec(5, 0, 0) }, center = { Position = vec(5, 0, 0) }, rays = { ray }, rainbow = false, reach = 1 } },
	})
	Vec.__add = function(a, b)
		return vec(a.X + b.X, a.Y + b.Y, a.Z + b.Z)
	end
	halos()
	check(ray.attachment.Position ~= nil and culled == 1, "halos : tournent sans le mode")
	ray.attachment.Position = nil
	ultra(true)
	halos()
	check(ray.attachment.Position == nil and culled == 2, "halos : plus tournés en ULTRA, tri des lumières gardé")
	ultra(nil)
end

do -- suivi du réglage : plus aucun lecteur n'écoute VISUAL EFFECTS seul
	local heard = {}
	local fake = { GetAttributeChangedSignal = function(_, name)
		return { Connect = function(_, fn)
			heard[name] = fn
		end }
	end }
	local called = 0
	Settings.OnVfxChanged(fake, function()
		called += 1
	end)
	heard.VfxEnabled()
	heard.UltraPerfMode()
	check(called == 2, "OnVfxChanged : VISUAL EFFECTS et ULTRA PERFORMANCE")
	for name, source in SOURCES do
		if string.find(source, "GetAttributeChangedSignal(Settings.VfxAttribute)", 1, true) and not string.find(name, "SettingsController", 1, true) then
			local both = string.find(name, "shared/Config/Settings", 1, true) ~= nil or string.find(source, 'toggle.Key == "Ultra"', 1, true) ~= nil -- CosmeticController
			check(both, name .. " : n'écoute que VISUAL EFFECTS")
		end
	end
end
print(`{checks} vérification(s), {fails} échec(s)`)
