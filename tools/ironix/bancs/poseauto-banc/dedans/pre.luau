--!nocheck
-- Banc poseauto, passe « dedans » (Cantin 18/12, correctif : la pose automatique seulement DANS sa boutique) : AutoFloorPlace
-- allumé (Dev à false : le harnais n'est pas le jeu DEV), ClickToPlace allumé comme dans le jeu ; faux TutorialController
-- (même que clicpose), ajouté au dossier des contrôleurs après le démarrage du client.
setFeature("AutoFloorPlace", true)
setFeature("AutoFloorPlaceDev", false)
setFeature("ClickToPlace", true)
setFeature("ClickToPlaceDev", false)
SOURCES["stub/TutorialController"] = [==[
local T = { Hint = nil, Step = 0 }
function T.GetState()
	return { Step = T.Step, Hint = T.Hint }
end
return T
]==]
-- Faux CFrame du harnais : GetComponents (lu par Shared/AutoFloorSpot.Collect), absent d'a51 ; x, y, z puis la rotation
-- ligne par ligne, comme Roblox.
do
	local mt = getmetatable(CFrame.identity)
	local base = mt.__index
	mt.__index = function(c, k)
		if k == "GetComponents" then
			return function(self)
				local r = self.r
				return self.p.X, self.p.Y, self.p.Z, r[1], r[2], r[3], r[4], r[5], r[6], r[7], r[8], r[9]
			end
		end
		return base(c, k)
	end
end
