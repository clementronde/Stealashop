--!nocheck
-- PREUVES-1, T-474 (P0) : « Bouton Skip visible à 5 s : on entre tout de suite, les contrôles reviennent, aucune erreur, tuto
-- et gains hors ligne s'ouvrent normalement ». Vrais src/first/LoadingScreen.local.luau, LoadingConfig, LoadingFlow et
-- src/shared/LoadingGate.luau sur le faux Roblox d'a532 (définitions reprises de son tests.luau), interrupteurs de la passe
-- en vue PROD (PROD_FEATURES posé par run.sh d'après la copie : LoadingReal ; jeu PROD, IsDev faux).
-- Monde : jeu chargé à 1 s, profil et personnage jamais là (le chargement traîne : c'est là que Skip sert).
-- Attendus en littéraux : Skip caché à 4,9 s, visible à 5,05 s ; fondu 0,4 s.
local function prodReset()
	reset()
	FEATURES = PROD_FEATURES
	DEV = false
end

prodReset()
local w = makeWorld()
buildScreen(w)
buildAssets(w, 60)
PRELOAD_TIME = 2
plan(w, 1, nil, nil)
launch(w)
local gui = screenIn(w)
check(`T-474 ({P1_PASS}) écran de chargement affiché, contrôles coupés pendant le chargement (LoadingReal = {tostring(PROD_FEATURES.LoadingReal)})`, gui ~= nil and #CONTROLS >= 1 and CONTROLS[#CONTROLS].on == false, #CONTROLS)
local skip = gui and gui.Root.SkipButton
advance(4.9)
check(`T-474 ({P1_PASS}) Skip caché à 4,9 s`, skip ~= nil and skip.Visible == false)
check(`T-474 ({P1_PASS}) à 4,9 s le jeu n'est pas entré (LoadingDone absent)`, w.player:GetAttribute("LoadingDone") ~= true)
advance(0.15)
check(`T-474 ({P1_PASS}) Skip visible à 5 s`, skip ~= nil and skip.Visible == true)

-- Le vrai LoadingGate (lu par TutorialController et OfflineController) sur le même joueur, interrupteurs de la passe.
local function gate()
	local shared = node("Folder", "Shared")
	local config = node("Folder", "Config", shared)
	local f = node("ModuleScript", "Features", config)
	local ids = node("ModuleScript", "ProductIds", config)
	local gateScript = node("ModuleScript", "LoadingGate", shared)
	return loadSource("shared/LoadingGate.luau", {
		script = gateScript,
		require = function(m)
			if m == f then
				return PROD_FEATURES
			elseif m == ids then
				return { IsDev = false }
			end
			error("require inattendu")
		end,
		time = function() return NOW end,
	})
end
local Gate = gate()
check(`T-474 ({P1_PASS}) avant Skip : le tuto et les gains hors ligne attendent encore (LoadingGate.IsDone faux)`, Gate.IsDone(w.player, NOW) == false)

skip.Activated:Fire()
check(`T-474 ({P1_PASS}) clic sur Skip : entrée tout de suite (LoadingDone)`, w.player:GetAttribute("LoadingDone") == true)
check(`T-474 ({P1_PASS}) clic sur Skip : contrôles rendus`, CONTROLS[#CONTROLS] ~= nil and CONTROLS[#CONTROLS].on == true, #CONTROLS)
check(`T-474 ({P1_PASS}) clic sur Skip : le tuto et les gains hors ligne ne sont plus retenus (LoadingGate.IsDone vrai à {NOW} s, bien avant le secours de 60 s)`, Gate.IsDone(w.player, NOW) == true)
advance(0.45)
check(`T-474 ({P1_PASS}) écran détruit après le fondu`, screenIn(w) == nil)
advance(30)
check(`T-474 ({P1_PASS}) aucune erreur, rien écrit sur l'écran détruit`, ERRORS == 0 and #WRITES == 0, `{ERRORS} erreur(s), {#WRITES} écriture(s)`)
local enables = 0
for _, c in CONTROLS do
	if c.on then
		enables += 1
	end
end
check(`T-474 ({P1_PASS}) contrôles rendus une seule fois et jamais recoupés`, enables == 1 and CONTROLS[#CONTROLS].on == true, enables)

-- Branchements du tuto et des gains hors ligne (sources de la passe) : ils n'attendent que LoadingGate.
local tuto = SOURCES["client/Controllers/TutorialController.luau"]
local covered = string.match(tuto, "local function covered%(%): boolean\n(.-)\nend\n")
check(`T-474 ({P1_PASS}) tuto : bulle retenue seulement tant que LoadingGate n'est pas fini`, covered ~= nil and string.find(covered, "if not loadingDone() then", 1, true) ~= nil and string.find(tuto, "return LoadingGate == nil or LoadingGate.IsDone(", 1, true) ~= nil)
local offline = SOURCES["client/Controllers/OfflineController.luau"]
check(`T-474 ({P1_PASS}) gains hors ligne : ouverts dès LoadingGate fini (et le personnage là)`, string.find(offline, "localPlayer.Character ~= nil and loadingDone() then", 1, true) ~= nil and string.find(offline, "return LoadingGate == nil or LoadingGate.IsDone(Players.LocalPlayer)", 1, true) ~= nil)

print(`preuves1 chargement {P1_PASS} : {CHECKS} vérification(s), {FAILS} échec(s)`)
