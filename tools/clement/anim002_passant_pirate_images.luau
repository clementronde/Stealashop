-- ANIM-002 (10/12) : images de contrôle du passant pirate, EN EDIT (pas de Play), à rejouer image par image.
-- Généré par StealAShop-Art/Guards/_scripts/passant_pirate_studio_luau.py (poses de passants_data.py, 30 i/s).
-- Rejouable : changer SHOT (1 à 6), lancer, faire la capture d'écran (720 px de haut au moins, visage visible),
-- recommencer. SHOT = 0 : efface la copie et remet la caméra en Fixed. Rien d'autre n'est touché.
--   1-3 : Walk image 6 (avant, avant gauche, dos)     4-6 : Shout image 8 (avant, avant gauche, dos)
-- L'original (Workspace/_PROTO_PNJ/PROTO_Passant_Pirate) ne bouge pas : cutOutside coupe toute soudure vers l'extérieur
-- avant le PivotTo de la copie, puis un assert vérifie le pivot de l'original (piège des « bras doublés » du 01/12).
-- Jeton LAB demandé au Chef de projet avant de lancer ; une ligne dans docs/claude/journal-studio.md après.
local SHOT = 1
local MODEL = "PROTO_Passant_Pirate"
local SHOTS = {
	{name = "PassantPirate_Walk_f6_avant", pose = {LowerTorso={0,0,0,0,-0.002,0}, UpperTorso={3,0,0,0,0,0}, Head={0,0,0,0,0,0}, RightUpperArm={2,0,6,0,0,0}, RightLowerArm={12,0,0,0,0,0}, RightHand={0,0,0,0,0,0}, LeftUpperArm={4,0,-6,0,0,0}, LeftLowerArm={16,0,0,0,0,0}, LeftHand={0,0,0,0,0,0}, RightUpperLeg={4,0,0,0,0,0}, RightLowerLeg={-4,0,0,0,0,0}, RightFoot={0,0,0,0,0,0}, LeftUpperLeg={14,0,0,0,0,0}, LeftLowerLeg={-50,0,0,0,0,0}, LeftFoot={18,0,0,0,0,0}}, eye = Vector3.new(8, 4.4, -10), at = Vector3.new(0, 2.6, -0.4)},  -- 1
	{name = "PassantPirate_Walk_f6_avant_gauche", pose = {LowerTorso={0,0,0,0,-0.002,0}, UpperTorso={3,0,0,0,0,0}, Head={0,0,0,0,0,0}, RightUpperArm={2,0,6,0,0,0}, RightLowerArm={12,0,0,0,0,0}, RightHand={0,0,0,0,0,0}, LeftUpperArm={4,0,-6,0,0,0}, LeftLowerArm={16,0,0,0,0,0}, LeftHand={0,0,0,0,0,0}, RightUpperLeg={4,0,0,0,0,0}, RightLowerLeg={-4,0,0,0,0,0}, RightFoot={0,0,0,0,0,0}, LeftUpperLeg={14,0,0,0,0,0}, LeftLowerLeg={-50,0,0,0,0,0}, LeftFoot={18,0,0,0,0,0}}, eye = Vector3.new(-8, 4.4, -10), at = Vector3.new(0, 2.6, -0.4)},  -- 2
	{name = "PassantPirate_Walk_f6_dos", pose = {LowerTorso={0,0,0,0,-0.002,0}, UpperTorso={3,0,0,0,0,0}, Head={0,0,0,0,0,0}, RightUpperArm={2,0,6,0,0,0}, RightLowerArm={12,0,0,0,0,0}, RightHand={0,0,0,0,0,0}, LeftUpperArm={4,0,-6,0,0,0}, LeftLowerArm={16,0,0,0,0,0}, LeftHand={0,0,0,0,0,0}, RightUpperLeg={4,0,0,0,0,0}, RightLowerLeg={-4,0,0,0,0,0}, RightFoot={0,0,0,0,0,0}, LeftUpperLeg={14,0,0,0,0,0}, LeftLowerLeg={-50,0,0,0,0,0}, LeftFoot={18,0,0,0,0,0}}, eye = Vector3.new(2.5, 5.5, 10.0), at = Vector3.new(0.0, 3.2, -0.5)},  -- 3
	{name = "PassantPirate_Shout_f8_avant", pose = {LowerTorso={0,0,0,0,-0.001,0}, UpperTorso={12,0,0,0,0,0}, Head={22,0,0,0,0,0}, RightUpperArm={130,30,0,0,0,0}, RightLowerArm={20,0,0,0,0,0}, RightHand={0,0,0,0,0,0}, LeftUpperArm={8,0,-34,0,0,0}, LeftLowerArm={96,0,0,0,0,0}, LeftHand={0,0,0,0,0,0}, RightUpperLeg={0,0,2,0,0,0}, RightLowerLeg={0,0,0,0,0,0}, RightFoot={0,0,-2,0,0,0}, LeftUpperLeg={0,0,-2,0,0,0}, LeftLowerLeg={0,0,0,0,0,0}, LeftFoot={0,0,2,0,0,0}}, eye = Vector3.new(8, 4.4, -10), at = Vector3.new(0, 2.6, -0.4)},  -- 4
	{name = "PassantPirate_Shout_f8_avant_gauche", pose = {LowerTorso={0,0,0,0,-0.001,0}, UpperTorso={12,0,0,0,0,0}, Head={22,0,0,0,0,0}, RightUpperArm={130,30,0,0,0,0}, RightLowerArm={20,0,0,0,0,0}, RightHand={0,0,0,0,0,0}, LeftUpperArm={8,0,-34,0,0,0}, LeftLowerArm={96,0,0,0,0,0}, LeftHand={0,0,0,0,0,0}, RightUpperLeg={0,0,2,0,0,0}, RightLowerLeg={0,0,0,0,0,0}, RightFoot={0,0,-2,0,0,0}, LeftUpperLeg={0,0,-2,0,0,0}, LeftLowerLeg={0,0,0,0,0,0}, LeftFoot={0,0,2,0,0,0}}, eye = Vector3.new(-8, 4.4, -10), at = Vector3.new(0, 2.6, -0.4)},  -- 5
	{name = "PassantPirate_Shout_f8_dos", pose = {LowerTorso={0,0,0,0,-0.001,0}, UpperTorso={12,0,0,0,0,0}, Head={22,0,0,0,0,0}, RightUpperArm={130,30,0,0,0,0}, RightLowerArm={20,0,0,0,0,0}, RightHand={0,0,0,0,0,0}, LeftUpperArm={8,0,-34,0,0,0}, LeftLowerArm={96,0,0,0,0,0}, LeftHand={0,0,0,0,0,0}, RightUpperLeg={0,0,2,0,0,0}, RightLowerLeg={0,0,0,0,0,0}, RightFoot={0,0,-2,0,0,0}, LeftUpperLeg={0,0,-2,0,0,0}, LeftLowerLeg={0,0,0,0,0,0}, LeftFoot={0,0,2,0,0,0}}, eye = Vector3.new(2.5, 5.5, 10.0), at = Vector3.new(0.0, 3.2, -0.5)},  -- 6
}
local TMP = "_TMP_ChefAnim_Pirate"
local old = workspace:FindFirstChild(TMP)
if old then old:Destroy() end
local function resetCamera()
	task.delay(1, function() workspace.CurrentCamera.CameraType = Enum.CameraType.Fixed end)
end
if SHOT == 0 then
	resetCamera()
	return "copie effacée ; caméra remise en Fixed dans 1 s (vérifier CameraType par inspect_instance)"
end
local shot = assert(SHOTS[SHOT], "SHOT hors liste")
local src = workspace._PROTO_PNJ[MODEL]
local f = Instance.new("Folder")
f.Name = TMP
f.Parent = workspace
local srcPivot = src:GetPivot()
local function cutOutside(copy)
	for _, j in copy:GetDescendants() do
		local a, b
		if j:IsA("JointInstance") or j:IsA("WeldConstraint") then a, b = j.Part0, j.Part1
		elseif j:IsA("Constraint") then a, b = j.Attachment0 and j.Attachment0.Parent, j.Attachment1 and j.Attachment1.Parent end
		if (a and not a:IsDescendantOf(copy)) or (b and not b:IsDescendantOf(copy)) then j:Destroy() end
	end
end
local m = src:Clone()
m.Parent = f
cutOutside(m)
m:PivotTo(srcPivot * CFrame.new(30, 0, 0))
assert((src:GetPivot().Position - srcPivot.Position).Magnitude < 1e-3, "l'original a bougé : on arrête")
-- Accessoires : position relative à la partie du corps qui les porte, relevée avant de poser. La liaison est soit un
-- AccessoryWeld (ancien), soit une AccessoryRigidConstraint (10/12 : cas du LAB) ; la pièce du corps est celle hors de l'accessoire.
local function bodyOf(acc)
	for _, c in acc:GetDescendants() do
		if c:IsA("JointInstance") then
			for _, p in {c.Part0, c.Part1} do if p and not p:IsDescendantOf(acc) then return p end end
		elseif c:IsA("Constraint") and (c:IsA("RigidConstraint") or c.ClassName == "AccessoryRigidConstraint") then
			for _, a in {c.Attachment0, c.Attachment1} do
				if a and not a:IsDescendantOf(acc) and a.Parent:IsA("BasePart") then return a.Parent end
			end
		end
	end
	return nil
end
local offs = {}
for _, acc in m:GetChildren() do
	if acc:IsA("Accessory") then
		local body = bodyOf(acc)
		assert(body, "accessoire sans liaison au corps (ni AccessoryWeld ni AccessoryRigidConstraint) : " .. acc.Name)
		for _, p in acc:GetDescendants() do
			if p:IsA("BasePart") then offs[p] = {body, body.CFrame:ToObjectSpace(p.CFrame)} end
		end
	end
end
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
local done = {[m.HumanoidRootPart] = true}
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
for p, o in offs do p.CFrame = o[1].CFrame * o[2] end
assert((src:GetPivot().Position - srcPivot.Position).Magnitude < 1e-3, "l'original a bougé après la pose : on arrête")
local hrp = m.HumanoidRootPart
local floor = hrp.CFrame * CFrame.new(0, -(m.Humanoid.HipHeight + hrp.Size.Y / 2), 0)
local cam = workspace.CurrentCamera
cam.CameraType = Enum.CameraType.Scriptable
cam.CFrame = CFrame.lookAt(floor * shot.eye, floor * shot.at)
cam.Focus = CFrame.new(floor * shot.at)
cam.FieldOfView = 39.6  -- objectif de 50 mm de l'aperçu (capteur 36 mm)
return "posé : " .. shot.name .. " (original intact, pivot vérifié) ; capturer, puis SHOT suivant ; SHOT = 0 à la fin"
