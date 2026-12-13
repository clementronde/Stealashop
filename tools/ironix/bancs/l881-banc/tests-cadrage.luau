--!nocheck
-- Banc l881, partie cadrage et billboards (L-881 points 2 et 3). SOURCES[chemin] = texte (sans \r), posé par cadrage.sh.
-- Point 2 : Reveal/CrateFit.Back, de combien reculer la caméra quand la caisse remplit l'image (attentes en littéraux,
-- géométrie faite à la main). Point 3 : syncOdds de RevealController, extrait tel quel de la source et joué sur un faux
-- état de scène. Câblage dans RevealController : lu dans la source.

local checks, fails = 0, 0
local function check(cond, label)
	checks += 1
	if not cond then
		fails += 1
		print("ÉCHEC " .. label)
	elseif VERBOSE then
		print("ok    " .. label)
	end
end
local function near(a, b, eps)
	return type(a) == "number" and math.abs(a - b) < (eps or 1e-3)
end
local function src(name)
	local s = SOURCES[name]
	assert(type(s) == "string" and #s > 10, "source absente : " .. name)
	return s
end
local function count(name, needle)
	local n, from = 0, 1
	while true do
		local a, b = string.find(src(name), needle, from, true)
		if a == nil then
			return n
		end
		n += 1
		from = b + 1
	end
end

-- Vector3 minimal (ce que CrateFit.Back utilise : -, Dot).
local V = {}
V.__index = V
local function vec(x, y, z)
	return setmetatable({ X = x, Y = y, Z = z }, V)
end
V.__sub = function(a, b)
	return vec(a.X - b.X, a.Y - b.Y, a.Z - b.Z)
end
function V.Dot(a, b)
	return a.X * b.X + a.Y * b.Y + a.Z * b.Z
end

-- Charge Reveal/CrateFit avec un faux ReplicatedStorage : Features et ProductIds donnés.
local function loadFit(features, isDev)
	local mods = {
		Features = { value = features },
		ProductIds = { value = { IsDev = isDev } },
	}
	for _, m in mods do
		m.IsA = function(_, c)
			return c == "ModuleScript"
		end
	end
	local config = {
		WaitForChild = function(_, n)
			return mods[n]
		end,
		FindFirstChild = function(_, n)
			return mods[n]
		end,
	}
	local shared = { WaitForChild = function()
		return config
	end }
	local rs = { WaitForChild = function()
		return shared
	end }
	local env = setmetatable({
		game = { GetService = function()
			return rs
		end },
		require = function(m)
			return m.value
		end,
	}, { __index = _G })
	local fn = assert(loadstring(src("client/Controllers/Reveal/CrateFit.luau"), "CrateFit"))
	setfenv(fn, env)
	return fn()
end

------------------------------------------------------------------------ interrupteur
local file = src("shared/Config/Features.luau")
check(string.find(file, "\n\tRewardsUnboxTidy = true,", 1, true) ~= nil, "F1 fichier : RewardsUnboxTidy = true (T-817 passé, Cantin 14/12)")
check(string.find(file, "\n\tRewardsUnboxTidyDev = true,", 1, true) ~= nil, "F2 fichier : RewardsUnboxTidyDev = true (DEV)")
check(loadFit({ RewardsUnboxTidy = false, RewardsUnboxTidyDev = true }, false).Enabled() == false, "F3 PROD (pas DEV) : coupé")
check(loadFit({ RewardsUnboxTidy = false, RewardsUnboxTidyDev = true }, true).Enabled() == true, "F4 jeu DEV : allumé")
check(loadFit({ RewardsUnboxTidy = true, RewardsUnboxTidyDev = false }, false).Enabled() == true, "F5 X allumé : partout")
check(loadFit({ RewardsUnboxTidy = false, RewardsUnboxTidyDev = false }, true).Enabled() == false, "F6 X et XDev coupés : coupé")

------------------------------------------------------------------------ point 2 : CrateFit.Back
local Fit = loadFit({}, false)
-- Caméra à l'origine, visée +Z, droite +X, haut +Y ; tan(champ / 2) = 1 (90°), image carrée (aspect 1) sauf mention.
local O, LOOK, RIGHT, UP = vec(0, 0, 0), vec(0, 0, 1), vec(1, 0, 0), vec(0, 1, 0)
local function cube(side, cz)
	local h = side / 2
	local out = {}
	for _, sx in { -h, h } do
		for _, sy in { -h, h } do
			for _, sz in { -h, h } do
				table.insert(out, vec(sx, sy, cz + sz))
			end
		end
	end
	return out
end
-- Cube de 2 centré à 3 : face avant à 2, coins à ±1 → ±0,5 de l'image, largeur 0,5 ≤ 0,6 : rien.
check(Fit.Back(O, LOOK, RIGHT, UP, cube(2, 3), 1, 1) == 0, "C1 caisse à 50 % de la largeur : la caméra ne bouge pas")
-- Cube de 2,4 centré à 3 : face avant à 1,8, coins ±1,2 → ±0,6667, largeur 0,6667 > 0,6 ; recul = 3 × (0,6667 / 0,55 − 1)
-- = 0,6364 studs.
check(near(Fit.Back(O, LOOK, RIGHT, UP, cube(2.4, 3), 1, 1), 0.6364), "C2 caisse à 67 % : recul de 0,636 stud (vers 55 %)")
-- Cube de 8 centré à 6 : face avant à 2, coins ±4 → ±2, largeur 2 ; recul voulu 6 × (2 / 0,55 − 1) = 15,8, borné à 2 × 6 = 12.
check(near(Fit.Back(O, LOOK, RIGHT, UP, cube(8, 6), 1, 1), 12), "C3 caisse énorme : recul borné à 2 × sa distance (12)")
-- Téléphone (aspect 844 / 370 = 2,281) : cube de 2 centré à 3, largeur 0,5 / 2,281 = 0,219, hauteur 0,5 : rien.
check(Fit.Back(O, LOOK, RIGHT, UP, cube(2, 3), 1, 844 / 370) == 0, "C4 téléphone, caisse à 22 % de la largeur : rien")
-- Téléphone, cube de 3,2 centré à 3 : face avant à 1,4, coins ±1,6 → hauteur ±1,1429 (1,1429 > 0,8), largeur 0,501 :
-- la hauteur borne, recul = 3 × (1,1429 / 0,75 − 1) = 1,5714.
check(near(Fit.Back(O, LOOK, RIGHT, UP, cube(3.2, 3), 1, 844 / 370), 1.5714), "C5 téléphone, caisse plus haute que l'image : recul de 1,571 (vers 75 % de la hauteur)")
-- Après le recul de C2, la caisse tient : plus rien à faire (pas d'aller-retour d'une image à l'autre).
local back = Fit.Back(O, LOOK, RIGHT, UP, cube(2.4, 3), 1, 1)
check(Fit.Back(vec(0, 0, -back), LOOK, RIGHT, UP, cube(2.4, 3), 1, 1) == 0, "C6 une fois reculée, la caméra reste (stable)")
check(Fit.Back(O, LOOK, RIGHT, UP, {}, 1, 1) == 0 and Fit.Back(O, LOOK, RIGHT, UP, cube(2, -3), 1, 1) == 0, "C7 sans coins ou caisse derrière : rien")

------------------------------------------------------------------------ point 2 : câblage
local RC = "client/Controllers/RevealController.luau"
check(count(RC, "local okFit, fitted = pcall(fitCrate, scene, camera, result) -- L-881 point 2") == 1, "W1 updateCamera passe par fitCrate (scène allumée seulement)")
check(count(RC, "if scene.tidy then") >= 1 and count(RC, "scene.tidy = okTidy and tidy == true") == 1, "W2 interrupteur lu au début de la scène")
check(count(RC, "scene.mode == \"Anim\"") >= 1 and count(RC, "pcall(Unbox.Clear, unbox, from, center)") == 1, "W3 rig CAM_Reveal laissé tel quel ; Unbox.Clear après le recul (murs)")

------------------------------------------------------------------------ point 3 : syncOdds
check(count(RC, "syncOdds(scene) -- L-881 point 3") == 3, "W4 syncOdds appelé à la pose du texte du colis, à son retrait et à la pose de la carte")
local s = src(RC)
local a = string.find(s, "local function syncOdds(scene: Scene)", 1, true)
local b = a and string.find(s, "\nend\n", a, true)
check(a ~= nil and b ~= nil, "W5 syncOdds trouvé")
if a and b then
	local fn = assert(loadstring("type Scene = any\n" .. string.sub(s, a, b + 4) .. "\nreturn syncOdds", "syncOdds"))
	local syncOdds = fn()
	local function board()
		return {
			Enabled = true,
			Parent = {},
			IsA = function(_, c)
				return c == "BillboardGui"
			end,
		}
	end
	local odds = board()
	local scene = { tidy = true, unbox = { board = odds }, crateBoard = nil, board = nil, oddsHidden = nil }
	syncOdds(scene)
	check(odds.Enabled == true, "S1 rien d'autre : BB_UnboxOdds reste")
	scene.crateBoard = {}
	syncOdds(scene)
	check(odds.Enabled == false and scene.oddsHidden == odds, "S2 texte du colis posé : BB_UnboxOdds éteint")
	scene.crateBoard = nil
	syncOdds(scene)
	check(odds.Enabled == true and scene.oddsHidden == nil, "S3 texte du colis retiré (défilement) : BB_UnboxOdds rallumé")
	scene.board = {}
	syncOdds(scene)
	check(odds.Enabled == false, "S4 carte de l'objet posée : BB_UnboxOdds éteint")
	local off = board()
	local sceneOff = { tidy = false, unbox = { board = off }, crateBoard = {}, board = {}, oddsHidden = nil }
	syncOdds(sceneOff)
	check(off.Enabled == true, "S5 interrupteur coupé : rien ne change (les deux à la fois, comme avant)")
	local hidden = board()
	hidden.Enabled = false
	local sceneHidden = { tidy = true, unbox = { board = hidden }, crateBoard = {}, board = nil, oddsHidden = nil }
	syncOdds(sceneHidden)
	sceneHidden.crateBoard = nil
	syncOdds(sceneHidden)
	check(hidden.Enabled == false, "S6 éteint par un autre : jamais rallumé par syncOdds")
end

print(string.format("banc l881-cadrage : %d vérification(s), %d échec(s)", checks, fails))
