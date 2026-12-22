local checks, fails = 0, 0
local function check(cond: any, label: string)
	checks += 1
	if not cond then
		fails += 1
		print("ÉCHEC " .. label)
	end
end
local function near(a: number?, b: number): boolean
	return a ~= nil and math.abs(a - b) < 1e-6
end

local S = CAMERA.Carry
local C = LOGIC

check(C.MaxFor(S, 5, 250) == 250, "petit objet : maximum inchangé")
check(C.MaxFor(S, 110, 250) == 400, "objet de 110 studs : 400")
check(C.MaxFor(S, 1000, 250) == 600, "borne du dézoom : 600")
check(C.MaxFor(S, 1000, 700) == 700, "jamais sous le maximum d'avant")
check(C.AutoFor(S, 50, 12) == 60, "recul : 60 pour 50 studs")
check(C.AutoFor(S, 500, 12) == 150, "recul borné à 150")
check(C.AutoFor(S, 15, 30) == 30, "jamais plus près que le joueur")

local function step(session, dt, size, distance, zoomed)
	return C.Step(S, session, { Dt = dt, Size = size, Distance = distance, UserZoomed = zoomed == true, BaseMin = 0.5, BaseMax = 250 })
end
local s, min, max = step(nil, 0.1, 5, 12)
check(s == nil and min == nil and max == nil, "petit objet : rien d'écrit")
check(step(nil, 0.1, 50, 0.5) == nil, "première personne : rien")

-- Porté puis déposé sans toucher au zoom.
s, min, max = step(nil, 0.5, 50, 12)
check(near(min, 36) and near(max, 310), "recul à mi-course : 36, maximum 310")
s, min, max = step(s, 0.5, 50, 36)
check(near(min, 60) and near(max, 310), "recul fini : 60")
s, min, max = step(s, 0.5, 50, 60)
check(near(min, 0.5) and near(max, 310), "porté : minimum d'avant rendu, le joueur zoome librement")
s, min, max = step(s, 0.5, 0, 60)
check(s ~= nil and near(min, 0.5) and near(max, 36), "dépôt : retour à mi-course")
s, min, max = step(s, 0.5, 0, 36)
check(s ~= nil and near(max, 12), "dépôt : revenu à 12")
s, min, max = step(s, 0.1, 0, 12)
check(s == nil and near(min, 0.5) and near(max, 250), "séance finie : bornes d'avant")

-- Recul gêné par un mur au dépôt (distance vue plus courte) : le retour part quand même de la distance demandée.
s = step(nil, 1, 50, 12)
s = step(s, 1, 50, 60)
s, min, max = step(s, 0.5, 0, 20)
check(near(max, 36), "mur : retour depuis 60, pas depuis la distance vue")

-- Le joueur zoome pendant le portage : plus aucun mouvement du jeu, son réglage reste au dépôt.
s = step(nil, 1, 50, 12)
s, min, max = step(s, 0.1, 50, 40, true)
check(near(min, 0.5) and near(max, 310), "joueur : ses bornes, sans recul")
s, min, max = step(s, 0.5, 0, 40)
check(s == nil and near(min, 0.5) and near(max, 250), "joueur : sa distance de 40 gardée au dépôt")

-- Il zoome pendant le recul : le recul s'arrête net.
s = step(nil, 0.2, 50, 12)
s, min, max = step(s, 0.2, 50, 15, true)
check(near(min, 0.5), "zoom pendant le recul : recul arrêté")

-- Il a dézoomé plus loin que le maximum d'avant : ramené en douceur à 250.
s = step(nil, 1, 110, 12)
s = step(s, 0.1, 110, 400, true)
s, min, max = step(s, 0.5, 0, 400)
check(s ~= nil and near(max, 325), "au-delà du maximum : mi-course 325")
s, min, max = step(s, 0.5, 0, 325)
check(near(max, 250), "au-delà du maximum : 250")
s = step(s, 0.1, 0, 250)
check(s == nil, "au-delà du maximum : séance finie")

-- Repris pendant le retour : repart d'où il en est, garde la distance du joueur.
s = step(nil, 1, 50, 12)
s = step(s, 0.5, 0, 60)
s, min = step(s, 1, 50, 36)
check(near(min, 60) and s.Saved == 12, "repris pendant le retour : 60, distance d'avant 12")

-- Contrôleur : interrupteurs et conditions d'arrêt.
local function signal()
	local list = {}
	return { list = list, Connect = function(_, f) table.insert(list, f) end }
end
local WALL = { IsA = function() return true end } -- module CameraWallController
local function run(features: any, opts: any)
	local writes, lowestMax, frames = 0, math.huge, 0
	local state = { CameraMinZoomDistance = 0.5, CameraMaxZoomDistance = 250 }
	local model = {
		IsA = function() return true end,
		IsDescendantOf = function() return opts.carrier == nil end, -- porté (CarryVisualOutside) : hors du personnage
		GetAttribute = function(_, name) return if name == "CarrierUserId" then opts.carrier else nil end,
		GetExtentsSize = function() return { X = 20, Y = 50, Z = 10 } end,
	}
	local player = setmetatable({
		Character = {},
		UserId = 7,
		GetAttribute = function() return opts.step end,
	}, {
		__index = state,
		__newindex = function(_, key, value)
			writes += 1
			state[key] = value
			if key == "CameraMaxZoomDistance" then
				lowestMax = math.min(lowestMax, value)
			end
		end,
	})
	local render, wheel = signal(), signal()
	local camera = {
		CameraType = opts.cameraType or "Custom",
		CFrame = { Position = 12 },
		Focus = { Position = 0 },
	}
	-- |CFrame.Position - Focus.Position| : un faux vecteur à une dimension.
	camera.CFrame.Position = setmetatable({}, { __sub = function() return { Magnitude = opts.seen or 12 } end })
	local services = {
		CollectionService = { GetTagged = function() return if opts.dropAfter and frames > opts.dropAfter then {} else { model } end },
		Players = { LocalPlayer = player },
		RunService = { RenderStepped = render },
		UserInputService = { InputChanged = wheel, TouchPinch = signal(), InputBegan = signal() },
	}
	local folder
	folder = setmetatable({}, { __index = function(_, key)
		if key == "FindFirstChild" then
			return function(_, name)
				return if name == "CameraWallController" and opts.wanted then WALL else nil
			end
		end
		if key == "WaitForChild" then
			return function(_, name)
				if name == "Features" then return "Features" end
				if name == "ProductIds" then return "ProductIds" end
				if name == "CarryZoom" then return "CarryZoom" end
				if name == "Camera" then return "Camera" end
				if name == "Reveal" then return "Reveal" end
				if name == "HudMask" then return "HudMask" end
				return folder
			end
		end
		return nil
	end })
	services.ReplicatedStorage = folder
	local modules = {
		Features = features,
		ProductIds = { IsDev = opts.dev == true },
		CarryZoom = LOGIC,
		Camera = CAMERA,
		Reveal = { MaskKey = "Reveal" },
		HudMask = { IsActive = function(key) return opts.mask == key end },
	}
	local Enum = {
		CameraType = { Custom = "Custom" },
		UserInputType = { MouseWheel = "Wheel" },
		KeyCode = { I = "I", O = "O", ButtonR3 = "R3" },
	}
	local game = { GetService = function(_, name) return services[name] end }
	modules[WALL] = { WantedDistance = function() return opts.wanted end }
	local controller = CONTROLLER(game, function(name) return modules[name] end, { Parent = folder }, Enum, { CurrentCamera = camera })
	controller.Start()
	for _, f in render.list do
		for _ = 1, opts.frames or 20 do
			frames += 1
			f(0.1)
		end
	end
	return writes, state, #render.list, lowestMax
end
local on = { CarryZoom = true, CarryZoomDev = true }
local writes, state, hooks = run({ CarryZoom = false, CarryZoomDev = false }, { dev = true })
check(writes == 0 and hooks == 0, "coupé : aucune connexion, aucune écriture")
writes, state, hooks = run({ CarryZoom = false, CarryZoomDev = true }, { dev = false })
check(hooks == 0, "variante Dev hors DEV : coupé")
writes, state = run(on, {})
check(near(state.CameraMaxZoomDistance, 310) and near(state.CameraMinZoomDistance, 0.5) and writes > 0, "allumé : maximum 310 avec 50 studs")
writes, state = run(on, { carrier = 7 })
check(writes > 0 and near(state.CameraMaxZoomDistance, 310), "objet porté rangé hors du personnage (Workspace/CarryVisuals) : dézoom")
-- 23/12 : dos à un mur à la prise, la caméra est vue à 3 studs alors que le joueur l'a réglée à 20 : 20 est rendu au dépôt.
local lowest
writes, state, hooks, lowest = run(on, { seen = 3, wanted = 20, dropAfter = 20, frames = 60 })
check(writes > 0 and near(lowest, 20), `mur à la prise : jamais sous les 20 studs du joueur ({lowest})`)
writes, state, hooks, lowest = run(on, { seen = 12, dropAfter = 20, frames = 60 })
check(near(lowest, 12), `sans mur : sa distance de 12 rendue ({lowest})`)
check(run(on, { carrier = 8 }) == 0, "objet porté par un autre joueur : rien")
check(run(on, { step = 3 }) == 0, "tuto : rien")
check(run(on, { cameraType = "Scriptable" }) == 0, "cinématique : rien")
check(run(on, { mask = "Reveal" }) == 0, "ouverture (masque Reveal) : rien")

print(`banc carryzoom : {checks} vérification(s), {fails} échec(s)`)
