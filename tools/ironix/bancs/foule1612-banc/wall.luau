-- Banc foule1612, partie wall : Shared/CameraWall.Resolve (pur) et les réglages de caméra (L-933, Clément 16/12 : on voit à
-- travers les murs de certains magasins quand on est collé au mur et qu'on tourne la caméra).
CHECKS, FAILS = 0, 0
local function check(label, cond, detail)
	CHECKS += 1
	if cond then
		if VERBOSE then
			print("ok    " .. label)
		end
	else
		FAILS += 1
		print("ÉCHEC " .. label .. (if detail ~= nil then " (" .. tostring(detail) .. ")" else ""))
	end
end

local function load(source, name)
	return assert(loadstring(source, name))()
end
local CameraWall = load(WALL_SOURCE, "CameraWall")
-- Config/Camera et Features passent par DeepFreeze (require simulé).
local DeepFreeze = load(DEEPFREEZE_SOURCE, "DeepFreeze")
local function configOf(source, name)
	local env = setmetatable({
		script = { Parent = { DeepFreeze = DeepFreeze } },
		require = function(m)
			return m
		end,
	}, { __index = getfenv(1) })
	local fn = assert(loadstring(source, name))
	setfenv(fn, env)
	return fn()
end
local Camera = configOf(CAMERA_SOURCE, "Camera")

-- Un faux monde : une liste de contacts triés, avec ce qui se cache ou non.
local function world(contacts)
	local casts = 0
	local function cast(ignored)
		casts += 1
		for _, c in contacts do
			if not table.find(ignored, c.Instance) then
				return c
			end
		end
		return nil
	end
	return cast, function()
		return casts
	end
end
local function part(name, hides)
	return { Name = name, hides = hides }
end
local function hides(instance)
	return instance.hides == true
end
local MIN, CHECKS_MAX = Camera.WallMinDistance, Camera.WallMaxChecks

do
	local cast = world({})
	check("rien sur le trajet : la distance ne change pas", CameraWall.Resolve(12, MIN, CHECKS_MAX, cast, hides) == 12)
end
do
	local wall = part("Mur", true)
	local cast = world({ { Instance = wall, Distance = 3.2 } })
	check("un mur à 3,2 studs : la caméra y est ramenée", CameraWall.Resolve(12, MIN, CHECKS_MAX, cast, hides) == 3.2)
end
do
	local wall = part("Mur", true)
	local cast = world({ { Instance = wall, Distance = 15 } })
	check("un mur au-delà de la caméra : rien ne change", CameraWall.Resolve(12, MIN, CHECKS_MAX, cast, hides) == 12)
end
do
	local wall = part("Mur", true)
	local cast = world({ { Instance = wall, Distance = 0.2 } })
	check("mur collé : jamais plus près que WallMinDistance", CameraWall.Resolve(12, MIN, CHECKS_MAX, cast, hides) == MIN)
end
do
	local glass, wall = part("Verre", false), part("Mur", true)
	local cast = world({ { Instance = glass, Distance = 2 }, { Instance = wall, Distance = 5 } })
	check("une pièce qui ne cache pas (verre, personnage) est écartée : le mur derrière compte", CameraWall.Resolve(12, MIN, CHECKS_MAX, cast, hides) == 5)
end
do
	local inside, wall = part("Pièce déjà touchée au départ", true), part("Mur", true)
	local cast = world({ { Instance = inside, Distance = 0 }, { Instance = wall, Distance = 4 } })
	check("pièce touchée dès le départ (distance 0) : écartée, le mur compte", CameraWall.Resolve(12, MIN, CHECKS_MAX, cast, hides) == 4)
end
do
	local contacts = {}
	for i = 1, CHECKS_MAX + 2 do
		contacts[i] = { Instance = part("V" .. i, false), Distance = i }
	end
	contacts[CHECKS_MAX + 2].Instance.hides = true
	local cast, count = world(contacts)
	check("au plus WallMaxChecks lancers par image, puis la caméra de Roblox", CameraWall.Resolve(12, MIN, CHECKS_MAX, cast, hides) == 12 and count() == CHECKS_MAX, count())
end
do
	local cast, count = world({ { Instance = part("Mur", true), Distance = 0.1 } })
	check("caméra déjà à la tête (première personne) : aucun lancer", CameraWall.Resolve(MIN, MIN, CHECKS_MAX, cast, hides) == MIN and count() == 0)
end
do
	-- Jamais plus loin : le résultat ne dépasse pas la distance donnée.
	local wall = part("Mur", true)
	local worst = 0
	for d = 0, 30, 0.5 do
		local cast = world({ { Instance = wall, Distance = d } })
		worst = math.max(worst, CameraWall.Resolve(12, MIN, CHECKS_MAX, cast, hides) - 12)
	end
	check("la caméra ne s'éloigne jamais du joueur", worst <= 0, worst)
end

-- Réglages.
check("Config/Camera : rayon de sphère au-dessus du plan proche (0,1), sous le zoom minimal (0,5)", Camera.WallClearance > 0.1 and Camera.WallClearance < 0.5, Camera.WallClearance)
check("Config/Camera : le zoom arrière reste à 250", Camera.MaxZoomDistance == 250)
check("Config/Camera : transparence ignorée comme Poppercam (0,25)", Camera.WallIgnoreTransparency == 0.25)
local Features = configOf(FEATURES_SOURCE, "Features")
check("Features : CameraWallFix et CameraWallFixDev allumés (Cantin 17/12)", Features.CameraWallFix == true and Features.CameraWallFixDev == true)

-- Le contrôleur (lecture du texte : le banc n'a pas de caméra) : mêmes règles que Poppercam, cinématiques exclues.
local c = CONTROLLER_SOURCE
check("contrôleur : interrupteur CameraWallFix / CameraWallFixDev avec IsDev", c:find("Features.CameraWallFix == true", 1, true) ~= nil and c:find("Features.CameraWallFixDev ~= true", 1, true) ~= nil and c:find("ProductIds.IsDev == true", 1, true) ~= nil)
check("contrôleur : coupé, rien n'est lié (retour avant BindToRenderStep)", (function()
	local off = c:find("if not featureOn() then", 1, true)
	local bind = c:find("BindToRenderStep(", 1, true)
	return off ~= nil and bind ~= nil and off < bind
end)())
check("contrôleur : seulement la caméra Custom (jamais Scriptable : CatchScene, Reveal, Cinema)", c:find("camera.CameraType ~= Enum.CameraType.Custom", 1, true) ~= nil)
check("contrôleur : lancer de sphère, collisions respectées, personnage exclu", c:find("Spherecast", 1, true) ~= nil and c:find("RespectCanCollide = true", 1, true) ~= nil and c:find("player.Character", 1, true) ~= nil)
check("contrôleur : après la caméra de Roblox (RenderPriority.Camera + 1)", c:find("Enum.RenderPriority.Camera.Value + 1", 1, true) ~= nil)
check("contrôleur : ne touche ni CanQuery, ni Transparency, ni CanCollide", c:find("CanQuery =", 1, true) == nil and c:find("Transparency =", 1, true) == nil and c:find("[^t]CanCollide =") == nil)

print(`banc foule1612 wall : {CHECKS} vérification(s), {FAILS} échec(s)`)
