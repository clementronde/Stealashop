--!nocheck
-- Banc clicpose : interrupteur de la passe (CLICPOSE_PASS, posé par run.sh), Dev coupé dans les deux passes (le harnais
-- n'est pas le jeu DEV) ; faux TutorialController (GetState().Hint = son champ Hint, posé par les tests), ajouté au
-- dossier des contrôleurs après le démarrage du client (le chargeur ne le lance pas).
setFeature("ClickToPlace", CLICPOSE_PASS == "on")
setFeature("ClickToPlaceDev", false)
SOURCES["stub/TutorialController"] = [==[
local T = { Hint = nil, Step = 0 }
function T.GetState()
	return { Step = T.Step, Hint = T.Hint }
end
return T
]==]
