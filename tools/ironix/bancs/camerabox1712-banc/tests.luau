-- Banc camerabox1712 : Shared/CameraWall.BoxExit et l'interrupteur CameraStoreWalls (voir run.sh).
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
local function near(a, b)
	return a ~= nil and b ~= nil and math.abs(a - b) < 1e-6
end

local CameraWall = assert(loadstring(WALL_SOURCE, "CameraWall"))()
local DeepFreeze = assert(loadstring(DEEPFREEZE_SOURCE, "DeepFreeze"))()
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

check("BoxExit existe", type(CameraWall.BoxExit) == "function")
local R = 0.45 -- Config/Camera.WallClearance
-- Un magasin des zones 2 à 6 (lecture DEV 17/12) : Bounds 67,5 x 14,04 x 94,5 ; vitrine face z = -47,25 (RexCo : +47,25).
local function store(side)
	return { HX = 33.75, HY = 7.02, HZ = 47.25, HoleSide = side, HoleX1 = -23.1, HoleX2 = 23.1, HoleY1 = -6.7, HoleY2 = 13.7 }
end
local box = store(-1)
local O = { 0, -2, 0 } -- tête d'un joueur debout au milieu (sol à -7,02, tête à ~5 studs)
local function exit(b, o, d)
	return CameraWall.BoxExit(b, o[1], o[2], o[3], d[1], d[2], d[3], R)
end

-- Murs et plafond : la caméra s'arrête à R de la face (33,75 - 0,45 = 33,3 ; plafond : 7,02 - 0,45 + 2 = 8,57).
check("mur latéral +X : 33,3", near(exit(box, O, { 1, 0, 0 }), 33.3), exit(box, O, { 1, 0, 0 }))
check("mur latéral -X : 33,3", near(exit(box, O, { -1, 0, 0 }), 33.3), exit(box, O, { -1, 0, 0 }))
check("plafond : 8,57", near(exit(box, O, { 0, 1, 0 }), 8.57), exit(box, O, { 0, 1, 0 }))
check("mur du fond (+Z, côté opposé à la vitrine) : 46,8", near(exit(box, O, { 0, 0, 1 }), 46.8), exit(box, O, { 0, 0, 1 }))
-- Oblique 0,6 / 0,8 : X à 33,3 / 0,6 = 55,5 avant Z à 46,8 / 0,8 = 58,5.
check("oblique : la face atteinte d'abord (55,5)", near(exit(box, O, { 0.6, 0, 0.8 }), 55.5), exit(box, O, { 0.6, 0, 0.8 }))
-- Diagonale vers le haut (dézoom typique) : plafond à 8,57 / 0,6 = 14,283 avant le mur (46,8 / 0,8 = 58,5).
check("dézoom vers le haut et l'arrière : plafond (8,57 / 0,6 = 14,283)", near(exit(box, O, { 0, 0.6, 0.8 }), 8.57 / 0.6), exit(box, O, { 0, 0.6, 0.8 }))

-- Vitrine : on la traverse comme au Mini Mart (verre transparent, Poppercam ne s'y arrête pas).
check("vers la vitrine, au milieu : pas de limite (nil)", exit(box, O, { 0, 0, -1 }) == nil)
check("vitrine de l'autre côté (+Z) : le mur -Z arrête (46,8)", near(exit(store(1), O, { 0, 0, -1 }), 46.8))
check("face de la vitrine hors du verre (x = 30) : le mur de façade arrête (46,8)", near(exit(box, { 30, -2, 0 }, { 0, 0, -1 }), 46.8))
check("bord du verre à moins de R (x = 22,9) : arrête (46,8)", near(exit(box, { 22.9, -2, 0 }, { 0, 0, -1 }), 46.8))
check("dans le verre à plus de R du bord (x = 22,5) : pas de limite", exit(box, { 22.5, -2, 0 }, { 0, 0, -1 }) == nil)
check("sans vitrine (HoleSide 0) : la face arrête aussi", near(exit(store(0), O, { 0, 0, -1 }), 46.8))
-- Vers le haut à travers la façade au-dessus du plafond : sortie par le plafond d'abord (le trou ne compte que sur la face Z).
check("vers le haut et la vitrine : plafond d'abord (14,283)", near(exit(box, O, { 0, 0.6, -0.8 }), 8.57 / 0.6), exit(box, O, { 0, 0.6, -0.8 }))

-- Hors du magasin : rien.
check("tête hors du volume (dehors, z = -50) : nil", exit(box, { 0, -2, -50 }, { 0, 0, 1 }) == nil)
check("tête au-dessus du toit (y = 9) : nil", exit(box, { 0, 9, 0 }, { 0, 1, 0 }) == nil)
-- Joueur qui passe la vitrine cassée (tête entre la face et R) : vers la rue, libre ; vers le côté, le mur.
check("dans l'ouverture de la vitrine, vers la rue : nil", exit(box, { 0, -2, -47.0 }, { 0, 0, -1 }) == nil)
check("dans l'ouverture de la vitrine, vers le côté : 33,3", near(exit(box, { 0, -2, -47.0 }, { 1, 0, 0 }), 33.3))
check("tête à moins de R d'un mur, vers lui : 0, jamais négatif", exit(box, { 33.5, -2, 0 }, { 1, 0, 0 }) == 0)

-- Jamais négatif, jamais au-delà du volume (balayage).
local worst, outside = math.huge, 0
for i = 0, 71 do
	for _, pitch in { -0.3, 0, 0.3, 0.7 } do
		local a = i / 72 * 2 * math.pi
		local c = math.cos(pitch)
		local d = { math.cos(a) * c, math.sin(pitch), math.sin(a) * c }
		local t = exit(store(0), O, d)
		if t ~= nil then
			worst = math.min(worst, t)
			local p = { O[1] + d[1] * t, O[2] + d[2] * t, O[3] + d[3] * t }
			if math.abs(p[1]) > 33.3 + 1e-6 or math.abs(p[2]) > 6.57 + 1e-6 or math.abs(p[3]) > 46.8 + 1e-6 then
				outside += 1
			end
		else
			outside += 1
		end
	end
end
check("balayage : la sphère reste toujours dans le volume, sans vitrine", outside == 0 and worst >= 0, outside)

-- Interrupteur.
local Features = configOf(FEATURES_SOURCE, "Features")
check("Features : CameraStoreWalls allumé en PROD aussi (17/12 tard, plus de différence DEV / PROD), CameraStoreWallsDev allumé", Features.CameraStoreWalls == true and Features.CameraStoreWallsDev == true)

-- Contrôleur (texte : le banc n'a pas de caméra).
local c = CONTROLLER_SOURCE
check("contrôleur : interrupteur CameraStoreWalls / …Dev avec IsDev", c:find("Features.CameraStoreWalls == true", 1, true) ~= nil and c:find("Features.CameraStoreWallsDev ~= true", 1, true) ~= nil)
check("contrôleur : coupé, aucun magasin suivi (GetTagged seulement si storeWallsOn())", (function()
	local on = c:find("if storeWallsOn() then", 1, true)
	local tagged = c:find("CollectionService:GetTagged(STORE_TAG)", 1, true)
	return on ~= nil and tagged ~= nil and on < tagged
end)())
check("contrôleur : sans magasin suivi, la caméra garde le résultat de Resolve", c:find("if next(stores) ~= nil then", 1, true) ~= nil)
check("contrôleur : la limite ne fait que rapprocher (limit < resolved)", c:find("if limit ~= nil and limit < resolved then", 1, true) ~= nil)
check("contrôleur : volume Bounds et vitrine Window du contrat, tag NPCStore", c:find('"Bounds"', 1, true) ~= nil and c:find('"Window"', 1, true) ~= nil and c:find('"NPCStore"', 1, true) ~= nil)
check("contrôleur : ne touche ni CanQuery, ni Transparency, ni CanCollide", c:find("CanQuery =", 1, true) == nil and c:find("Transparency =", 1, true) == nil and c:find("[^t]CanCollide =") == nil)

print(`banc camerabox1712 : {CHECKS} vérification(s), {FAILS} échec(s)`)
