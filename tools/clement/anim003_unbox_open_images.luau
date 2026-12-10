-- ANIM-003 (10/12) : images de contrôle de Unbox_Open (le joueur arrache le couvercle), EN EDIT (pas de Play).
-- Généré par StealAShop-Art/Guards/_scripts/open_studio_luau.py (poses de open_data.py, 30 i/s, mêmes courbes que l'export).
-- Rejouable : changer SHOT (1 à 8), lancer, faire la capture (720 px de haut au moins, visage visible), recommencer.
-- SHOT = 0 : efface le dossier temporaire et remet la caméra en Fixed. Rien d'autre n'est touché.
--   1-2 : image 8 (prise), 3-4 : image 16 (effort), 5-6 : image 20 (Impact), 7-8 : image 28 (recul) ; impairs = 3/4 avant droit, pairs = profil gauche
-- Un R15 standard neuf (HumanoidDescription par défaut, sans accessoire) et un colis témoin 1,6 x 1,1 x 1,3 (dessus à 1,1,
-- comme Unbox_Hammer v3c), centre à 3,2 studs devant lui, dans Workspace/_TMP_ChefAnim_Open, à (0, 400, 0).
-- Jeton LAB demandé au Chef de projet avant de lancer ; une ligne dans docs/claude/journal-studio.md après.
local SHOT = 1
local SHOTS = {
	{name = "Unbox_Open_f8_prise_avant", pose = {LowerTorso={-65, 0, 0, 0, -0.151, -0.6}, UpperTorso={0, 0, 0, 0, 0, 0}, Head={-18, 0, 0, 0, 0, 0}, RightUpperArm={37.059, 31.854, -14.295, 0, 0, 0}, RightLowerArm={52.993, 0, 0, 0, 0, 0}, RightHand={0, 0, 0, 0, 0, 0}, LeftUpperArm={37.054, -31.648, 14.697, 0, 0, 0}, LeftLowerArm={52.981, 0, 0, 0, 0, 0}, LeftHand={0, 0, 0, 0, 0, 0}, RightUpperLeg={97.936, 0, 12.754, 0, 0, 0}, RightLowerLeg={-33.352, 0, 0, 0, 0, 0}, RightFoot={0.955, 0, -5.354, 0, 0, 0}, LeftUpperLeg={60.232, 0, -2.98, 0, 0, 0}, LeftLowerLeg={-26.564, 0, 0, 0, 0, 0}, LeftFoot={31.354, 0, 1.474, 0, 0, 0}}, eye = Vector3.new(7.0, 4.6, -11.0), at = Vector3.new(0.0, 1.8, -1.7)},  -- 1
	{name = "Unbox_Open_f8_prise_profil_gauche", pose = {LowerTorso={-65, 0, 0, 0, -0.151, -0.6}, UpperTorso={0, 0, 0, 0, 0, 0}, Head={-18, 0, 0, 0, 0, 0}, RightUpperArm={37.059, 31.854, -14.295, 0, 0, 0}, RightLowerArm={52.993, 0, 0, 0, 0, 0}, RightHand={0, 0, 0, 0, 0, 0}, LeftUpperArm={37.054, -31.648, 14.697, 0, 0, 0}, LeftLowerArm={52.981, 0, 0, 0, 0, 0}, LeftHand={0, 0, 0, 0, 0, 0}, RightUpperLeg={97.936, 0, 12.754, 0, 0, 0}, RightLowerLeg={-33.352, 0, 0, 0, 0, 0}, RightFoot={0.955, 0, -5.354, 0, 0, 0}, LeftUpperLeg={60.232, 0, -2.98, 0, 0, 0}, LeftLowerLeg={-26.564, 0, 0, 0, 0, 0}, LeftFoot={31.354, 0, 1.474, 0, 0, 0}}, eye = Vector3.new(-11.0, 2.6, -1.7), at = Vector3.new(0.0, 1.7, -1.7)},  -- 2
	{name = "Unbox_Open_f16_effort_avant", pose = {LowerTorso={-55, 0, 0, 0, -0.451, -0.2}, UpperTorso={0, 0, -3, 0, 0, 0}, Head={-26, 0, 2, 0, 0, 0}, RightUpperArm={54.309, 46.848, -21.036, 0, 0, 0}, RightLowerArm={35.792, 0, 0, 0, 0, 0}, RightHand={0, 0, 0, 0, 0, 0}, LeftUpperArm={53.841, -39.515, 18.099, 0, 0, 0}, LeftLowerArm={34.019, 0, 0, 0, 0, 0}, LeftHand={0, 0, 0, 0, 0, 0}, RightUpperLeg={113.144, 0, 31.878, 0, 0, 0}, RightLowerLeg={-52.342, 0, 0, 0, 0, 0}, RightFoot={-1.466, 0, -17.638, 0, 0, 0}, LeftUpperLeg={88.732, 0, -3.811, 0, 0, 0}, LeftLowerLeg={-78.664, 0, 0, 0, 0, 0}, LeftFoot={44.95, 0, 3.088, 0, 0, 0}}, eye = Vector3.new(7.0, 4.6, -11.0), at = Vector3.new(0.0, 1.8, -1.7)},  -- 3
	{name = "Unbox_Open_f16_effort_profil_gauche", pose = {LowerTorso={-55, 0, 0, 0, -0.451, -0.2}, UpperTorso={0, 0, -3, 0, 0, 0}, Head={-26, 0, 2, 0, 0, 0}, RightUpperArm={54.309, 46.848, -21.036, 0, 0, 0}, RightLowerArm={35.792, 0, 0, 0, 0, 0}, RightHand={0, 0, 0, 0, 0, 0}, LeftUpperArm={53.841, -39.515, 18.099, 0, 0, 0}, LeftLowerArm={34.019, 0, 0, 0, 0, 0}, LeftHand={0, 0, 0, 0, 0, 0}, RightUpperLeg={113.144, 0, 31.878, 0, 0, 0}, RightLowerLeg={-52.342, 0, 0, 0, 0, 0}, RightFoot={-1.466, 0, -17.638, 0, 0, 0}, LeftUpperLeg={88.732, 0, -3.811, 0, 0, 0}, LeftLowerLeg={-78.664, 0, 0, 0, 0, 0}, LeftFoot={44.95, 0, 3.088, 0, 0, 0}}, eye = Vector3.new(-11.0, 2.6, -1.7), at = Vector3.new(0.0, 1.7, -1.7)},  -- 4
	{name = "Unbox_Open_f20_Impact_avant", pose = {LowerTorso={-8, 0, 0, 0, -0.301, -0.35}, UpperTorso={8, 0, 0, 0, 0, 0}, Head={10, 0, 0, 0, 0, 0}, RightUpperArm={37.572, 21.661, -10.872, 0, 0, 0}, RightLowerArm={16.987, 0, 0, 0, 0, 0}, RightHand={0, 0, 0, 0, 0, 0}, LeftUpperArm={37.282, -22.749, 10.383, 0, 0, 0}, LeftLowerArm={17.043, 0, 0, 0, 0, 0}, LeftHand={0, 0, 0, 0, 0, 0}, RightUpperLeg={55.371, 0, 2.558, 0, 0, 0}, RightLowerLeg={-43.256, 0, 0, 0, 0, 0}, RightFoot={-4.103, 0, -2.54, 0, 0, 0}, LeftUpperLeg={27.694, 0, -2.319, 0, 0, 0}, LeftLowerLeg={-60.547, 0, 0, 0, 0, 0}, LeftFoot={40.82, 0, 3.035, 0, 0, 0}}, eye = Vector3.new(7.0, 4.6, -11.0), at = Vector3.new(0.0, 1.8, -1.7)},  -- 5
	{name = "Unbox_Open_f20_Impact_profil_gauche", pose = {LowerTorso={-8, 0, 0, 0, -0.301, -0.35}, UpperTorso={8, 0, 0, 0, 0, 0}, Head={10, 0, 0, 0, 0, 0}, RightUpperArm={37.572, 21.661, -10.872, 0, 0, 0}, RightLowerArm={16.987, 0, 0, 0, 0, 0}, RightHand={0, 0, 0, 0, 0, 0}, LeftUpperArm={37.282, -22.749, 10.383, 0, 0, 0}, LeftLowerArm={17.043, 0, 0, 0, 0, 0}, LeftHand={0, 0, 0, 0, 0, 0}, RightUpperLeg={55.371, 0, 2.558, 0, 0, 0}, RightLowerLeg={-43.256, 0, 0, 0, 0, 0}, RightFoot={-4.103, 0, -2.54, 0, 0, 0}, LeftUpperLeg={27.694, 0, -2.319, 0, 0, 0}, LeftLowerLeg={-60.547, 0, 0, 0, 0, 0}, LeftFoot={40.82, 0, 3.035, 0, 0, 0}}, eye = Vector3.new(-11.0, 2.6, -1.7), at = Vector3.new(0.0, 1.7, -1.7)},  -- 6
	{name = "Unbox_Open_f28_recul_avant", pose = {LowerTorso={3, 0, 0, 0, -0.151, -0.12}, UpperTorso={6, 0, 0, 0, 0, 0}, Head={4, 0, 0, 0, 0, 0}, RightUpperArm={37.508, 28.746, -21.933, 0, 0, 0}, RightLowerArm={21.771, 0, 0, 0, 0, 0}, RightHand={0, 0, 0, 0, 0, 0}, LeftUpperArm={37.163, -30.541, 20.887, 0, 0, 0}, LeftLowerArm={21.826, 0, 0, 0, 0, 0}, LeftHand={0, 0, 0, 0, 0, 0}, RightUpperLeg={51.121, 0, 2.576, 0, 0, 0}, RightLowerLeg={-75.361, 0, 0, 0, 0, 0}, RightFoot={21.214, 0, -2.759, 0, 0, 0}, LeftUpperLeg={16.678, 0, -2.178, 0, 0, 0}, LeftLowerLeg={-44.882, 0, 0, 0, 0, 0}, LeftFoot={25.182, 0, 2.404, 0, 0, 0}}, eye = Vector3.new(7.0, 4.6, -11.0), at = Vector3.new(0.0, 1.8, -1.7)},  -- 7
	{name = "Unbox_Open_f28_recul_profil_gauche", pose = {LowerTorso={3, 0, 0, 0, -0.151, -0.12}, UpperTorso={6, 0, 0, 0, 0, 0}, Head={4, 0, 0, 0, 0, 0}, RightUpperArm={37.508, 28.746, -21.933, 0, 0, 0}, RightLowerArm={21.771, 0, 0, 0, 0, 0}, RightHand={0, 0, 0, 0, 0, 0}, LeftUpperArm={37.163, -30.541, 20.887, 0, 0, 0}, LeftLowerArm={21.826, 0, 0, 0, 0, 0}, LeftHand={0, 0, 0, 0, 0, 0}, RightUpperLeg={51.121, 0, 2.576, 0, 0, 0}, RightLowerLeg={-75.361, 0, 0, 0, 0, 0}, RightFoot={21.214, 0, -2.759, 0, 0, 0}, LeftUpperLeg={16.678, 0, -2.178, 0, 0, 0}, LeftLowerLeg={-44.882, 0, 0, 0, 0, 0}, LeftFoot={25.182, 0, 2.404, 0, 0, 0}}, eye = Vector3.new(-11.0, 2.6, -1.7), at = Vector3.new(0.0, 1.7, -1.7)},  -- 8
}
local TMP = "_TMP_ChefAnim_Open"
local old = workspace:FindFirstChild(TMP)
if old then old:Destroy() end
if SHOT == 0 then
	task.delay(1, function() workspace.CurrentCamera.CameraType = Enum.CameraType.Fixed end)
	return "dossier effacé ; caméra remise en Fixed dans 1 s (vérifier CameraType par inspect_instance)"
end
local shot = assert(SHOTS[SHOT], "SHOT hors liste")
local f = Instance.new("Folder")
f.Name = TMP
f.Parent = workspace
local desc = Instance.new("HumanoidDescription")  -- couleurs claires du R15 classique (la description vide sort noire, 10/12)
desc.HeadColor, desc.LeftArmColor, desc.RightArmColor = Color3.fromRGB(245, 205, 48), Color3.fromRGB(245, 205, 48), Color3.fromRGB(245, 205, 48)
desc.TorsoColor = Color3.fromRGB(13, 105, 172)
desc.LeftLegColor, desc.RightLegColor = Color3.fromRGB(164, 189, 71), Color3.fromRGB(164, 189, 71)
local m = game:GetService("Players"):CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
for _, d in m:GetDescendants() do if d:IsA("LuaSourceContainer") then d:Destroy() end end
m.Parent = f
local BASE = CFrame.new(0, 400, 0)
local hrp = m.HumanoidRootPart
m:PivotTo(BASE * CFrame.new(0, m.Humanoid.HipHeight + hrp.Size.Y / 2, 0))
-- En Edit les AnimationConstraint ne bougent pas les pièces : Part1 = Part0 * C0 * pose * C1:Inverse()
local motors = {}
for _, j in m:GetDescendants() do
	if j:IsA("Motor6D") and j.Part0 and j.Part1 then motors[j.Part1] = {Part0 = j.Part0, C0 = j.C0, C1 = j.C1}
	elseif j:IsA("AnimationConstraint") and j.Attachment0 and j.Attachment1 then
		motors[j.Attachment1.Parent] = {Part0 = j.Attachment0.Parent, C0 = j.Attachment0.CFrame, C1 = j.Attachment1.CFrame}
	end
end
for _, j in m:GetDescendants() do
	if j:IsA("JointInstance") or j:IsA("Constraint") or j:IsA("WeldConstraint") then j:Destroy() end
end
for _, p in m:GetDescendants() do if p:IsA("BasePart") then p.Anchored = true end end
local done = {[hrp] = true}
for _ = 1, 20 do
	for p1, j in motors do
		if not done[p1] and done[j.Part0] then
			local v = shot.pose[p1.Name] or {0, 0, 0, 0, 0, 0}
			local T = CFrame.new(v[4], v[5], v[6]) * CFrame.Angles(0, 0, math.rad(v[3])) * CFrame.Angles(math.rad(v[1]), 0, 0) * CFrame.Angles(0, math.rad(v[2]), 0)
			p1.CFrame = j.Part0.CFrame * j.C0 * T * j.C1:Inverse()
			done[p1] = true
		end
	end
end
local function part(name, size, cf, color)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Anchored = name, size, BASE * cf, color, true
	p.Material = Enum.Material.WoodPlanks
	p.Parent = f
	return p
end
part("Colis", Vector3.new(1.6, 1.1, 1.3), CFrame.new(0, 0.55, -3.2), Color3.fromHex("#B07A3E"))
part("Sol", Vector3.new(14, 0.2, 14), CFrame.new(0, -0.1, -1.5), Color3.fromHex("#9AA3AD")).Material = Enum.Material.SmoothPlastic
local cam = workspace.CurrentCamera
cam.CameraType = Enum.CameraType.Scriptable
cam.CFrame = CFrame.lookAt((BASE * CFrame.new(shot.eye)).Position, (BASE * CFrame.new(shot.at)).Position)
cam.Focus = BASE * CFrame.new(shot.at)
cam.FieldOfView = 39.6  -- objectif de 50 mm de l'aperçu (capteur 36 mm)
return "posé : " .. shot.name .. " ; capturer, puis SHOT suivant ; SHOT = 0 à la fin"
