--!strict
-- TutorialArrows (Clément via Cantin, 11/12 : « Retirer les flèches après le tuto quand on braque ») : le nettoyage des
-- flèches est-il allumé chez ce client, et le tuto est-il en cours ? Lu par TutorialController (flèche au sol, repère,
-- contour jaune) et TensionController (chevrons du braquage, qui ne sont pas des flèches du tuto mais des guides au sol).
--   Features.TutorialArrowsCleanup = true                : partout (PROD comprise) ;
--   Features.TutorialArrowsCleanupDev = true, jeu DEV    : Config/ProductIds.IsDev (comme TutorialArrowModelDev).
-- Éteint : tout reste comme avant.
--
--   TutorialArrows.Enabled() -> boolean
--   TutorialArrows.Active(stepAttribute) -> boolean   tuto en cours d'après l'attribut Player « TutorialStep » (posé par
--       TutorialService : le step envoyé, 0 à la fin, absent pour un joueur qui n'a jamais eu de tuto) : vrai si > 0.

local Features = require(script.Parent.Config.Features) :: any

local isDev = (function(): boolean
	local module = script.Parent.Config:FindFirstChild("ProductIds")
	if module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" then
			return (result :: any).IsDev == true
		end
	end
	return false
end)()

local TutorialArrows = {}

function TutorialArrows.Enabled(): boolean
	return Features.TutorialArrowsCleanup == true or (Features.TutorialArrowsCleanupDev == true and isDev)
end

function TutorialArrows.Active(stepAttribute: any): boolean
	return type(stepAttribute) == "number" and stepAttribute > 0
end

return TutorialArrows
