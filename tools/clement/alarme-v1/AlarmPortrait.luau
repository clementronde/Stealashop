-- AlarmPortrait.luau : l'avatar du joueur, une batte à la main, dans les bandes de l'alarme (à reprendre côté client, avec DuelBandes.luau).
--	Portrait.remplir(Duel, tilt, "Broken" ou "DawnWon", { modele = Character, arme = Tool tenu ou batte de base }, souffle)
-- DuelBandes.portrait compte en pixels (Offset) ; nos cadres sont en Scale : on le fait dans un cadre provisoire, puis on transvase.
local Portrait = {}
local v2 = Vector2.new
Portrait.POSES = {
	DawnWon = { boite = { -406, -113, 234, 173 }, haut = "1F6FE0", yaw = 30, main = "Right", pps = 46.7, tete = v2(-281.7, -37.9), a = { Head = { 4, 6, 0 }, RightUpperArm = { -1, -53, 28 }, RightLowerArm = { 84, 0, 0 }, RightHand = { 9, 0, 1 }, LeftUpperArm = { -6, 0, -16 }, LeftLowerArm = { 16, 0, 0 }, Arme = { 30, 0, 0 } } },
	Broken = { boite = { 56, -85.5, 250, 179.5 }, haut = "1F6FE0", yaw = -30, main = "Left", pps = 52.3, tete = v2(178.9, -9.4), a = { Head = { 4, -6, 0 }, LeftUpperArm = { -1, 53, -28 }, LeftLowerArm = { 84, 0, 0 }, LeftHand = { 9, 0, -1 }, RightUpperArm = { -6, 0, 16 }, RightLowerArm = { 16, 0, 0 }, Arme = { 30, 0, 0 } } },
}
function Portrait.remplir(Duel, tilt, moment, joueur, souffle)
	local pose, vrai = Portrait.POSES[moment], tilt.Portrait
	local b, angle = pose.boite, Duel.ANGLE
	local cadre = Instance.new("ViewportFrame")
	cadre.Position, cadre.Size = UDim2.fromOffset(b[1], b[2]), UDim2.fromOffset(b[3], b[4])
	Duel.ANGLE = 0 -- ici l'avatar penche avec la bande, comme sur le dessin validé
	local ok, err = pcall(Duel.portrait, cadre, joueur, pose, souffle or function() end)
	Duel.ANGLE = angle
	if ok then
		vrai:ClearAllChildren()
		local cam = cadre.CurrentCamera
		for _, x in cadre:GetChildren() do x.Parent = vrai end
		vrai.CurrentCamera = cam
	end
	cadre:Destroy()
	return ok, err
end
return Portrait
