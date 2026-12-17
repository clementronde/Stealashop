-- Banc spawncam (L-956, Clément 17/12) : SpawnCameraController.Aim (direction de la caméra à l'apparition du tuto) et
-- branchements lus dans les sources. SOURCES[chemin] = texte (sans \r), VERBOSE, CONTROLLER (fonction qui charge le
-- contrôleur) : posés par run.sh. Attentes écrites à la main (littéraux).
local checks, fails = 0, 0
local function check(cond: any, label: string)
	checks += 1
	if cond then
		if VERBOSE then
			print("ok    " .. label)
		end
	else
		fails += 1
		print("ÉCHEC " .. label)
	end
end
local function has(name: string, needle: string): boolean
	local text = SOURCES[name]
	return text ~= nil and string.find(text, needle, 1, true) ~= nil
end
local function near(a: number?, b: number): boolean
	return a ~= nil and math.abs(a - b) < 1e-4
end

local C = CONTROLLER()
local V = Vector3.new

-- 1. Aim : regard vers +X, caméra actuelle inclinée vers le bas (y = -0,3) et tournée vers la zone sûre (-Z).
local a = C.Aim(V(0, -0.3, -0.953939), V(4, 0, 0))
check(a ~= nil and near(a.X, 0.953939) and near(a.Y, -0.3) and near(a.Z, 0), "Aim : vers +X, inclinaison -0,3 gardée")
-- Regard en diagonale avec une composante verticale (ignorée) : (3, 5, 4) → horizontale (0,6 ; 0 ; 0,8).
local b = C.Aim(V(0, 0, 1), V(3, 5, 4))
check(b ~= nil and near(b.X, 0.6) and near(b.Y, 0) and near(b.Z, 0.8), "Aim : regard aplati, caméra à plat")
-- Caméra presque verticale : inclinaison bornée à 0,95.
local c = C.Aim(V(0, -1, 0), V(0, 0, -2))
check(c ~= nil and near(c.Y, -0.95) and near(c.Z, -math.sqrt(1 - 0.95 * 0.95)), "Aim : inclinaison bornée à -0,95")
-- Regard sans composante horizontale : rien.
check(C.Aim(V(0, -0.3, 1), V(0, 3, 0)) == nil, "Aim : regard vertical → nil")

-- 2. Interrupteurs : éteint en PROD, allumé en DEV.
check(has("shared/Config/Features.luau", "\tTutorialSpawnCamera = true,"), "Features.TutorialSpawnCamera = true (PROD, alignement du 17/12 tard)")
check(has("shared/Config/Features.luau", "\tTutorialSpawnCameraDev = true,"), "Features.TutorialSpawnCameraDev = true")
check(has("client/Controllers/SpawnCameraController.luau", "Features.TutorialSpawnCamera == true"), "client : lit TutorialSpawnCamera")
check(has("client/Controllers/SpawnCameraController.luau", "Features.TutorialSpawnCameraDev ~= true"), "client : lit la variante Dev")

-- 3. Même attribut des deux côtés, posé seulement interrupteur allumé, à l'apparition du tuto.
local S = "server/Services/TutorialService.luau"
check(has(S, 'local SPAWN_LOOK_ATTRIBUTE = "TutorialSpawnLook"'), "serveur : attribut TutorialSpawnLook")
check(has("client/Controllers/SpawnCameraController.luau", 'local LOOK_ATTRIBUTE = "TutorialSpawnLook"'), "client : même attribut")
check(has(S, 'auditOn("TutorialSpawnCamera")') and has(S, "character:SetAttribute(SPAWN_LOOK_ATTRIBUTE, look)"), "serveur : posé sous l'interrupteur")
do -- posé dans l'accroche d'apparition, juste avant de rendre le point et le regard
	local text = SOURCES[S] or ""
	local spawnAt = string.find(text, 'milestone(session, "SpawnSafe")', 1, true)
	local setAt = string.find(text, "character:SetAttribute(SPAWN_LOOK_ATTRIBUTE, look)", 1, true)
	local returnAt = spawnAt and string.find(text, "return point, look", spawnAt, true)
	check(spawnAt ~= nil and setAt ~= nil and returnAt ~= nil and spawnAt < setAt and setAt < returnAt, "serveur : dans GetSpawnOverride, avant le retour")
end
check(has("shared/Contract/Attributes.luau", 'Name = "TutorialSpawnLook"'), "contrat : attribut déclaré")
-- Une seule fois par session, et seulement caméra Custom (une cinématique garde la main).
check(has("client/Controllers/SpawnCameraController.luau", "done = true"), "client : une seule fois")
check(has("client/Controllers/SpawnCameraController.luau", "camera.CameraType ~= Enum.CameraType.Custom"), "client : Custom seulement")

print(`banc spawncam : {checks} vérification(s), {fails} échec(s)`)
