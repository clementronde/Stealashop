-- Steal a Shop, chef 3D (01/12) : rangement dans le DEV du passant de la zone 1 (marché) et de son caddie, validés par
-- Clément (« Ok les 3 », planche des 8 angles). En Edit, SANS Play, SANS caméra ; ne touche que ReplicatedStorage/Assets.
-- Même construction que le prototype du LAB (tools/clement/pnj_zones_lab_build.luau, repasse 8 angles et contrôle des
-- traversées du 01/12), rangée comme les ouvriers et la foule (Assets/Workers/NPC_Worker_NN, Assets/Crowd/Models) :
--   ReplicatedStorage/Assets/Passersby/Models/NPC_Passerby_Z1_01 : rig R15 standard ×1,0 (HumanoidDescription, couleurs par
--     pièce, pas de BodyColors), Humanoid + Animator, dossier Animations VIDE (le chef anim y mettra les siennes), aucun
--     script, pièces non ancrées (comme NPC_Worker_01), pivot à l'origine, face -Z ; accessoires ACC_Z1_Casquette_Passant
--     et ACC_Z1_Col_Passant (Accessory + Handle + Attachment du corps).
--   ReplicatedStorage/Assets/Passersby/Props/ENV_Z1_Caddie : le caddie, modèle à part, sans socle ; PrimaryPart CartRoot
--     (invisible) avec l'Attachment CartAnchor = place du HumanoidRootPart du passant (le code soude le caddie au
--     HumanoidRootPart en posant CartAnchor sur lui) ; poignée HandleBar avec LeftGrip et RightGrip (mains, à ±0,9) ;
--     pièces non ancrées, soudées à CartRoot (WeldConstraint) ; posé à l'origine, CartAnchor sur le HumanoidRootPart du
--     passant rangé. Pas de soudure au passant ici (c'est le code qui la fait).
-- Pas de tag ni d'attribut : les noms au contrat, c'est Cantin. Rejouable : un ancien dossier Passersby est d'abord copié
-- dans ServerStorage/MapBackups/2026-12-01_Assets_Passersby_avant.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local Assets = RS:FindFirstChild("Assets")
assert(Assets, "ReplicatedStorage/Assets manquant")

local out = {}
local old = Assets:FindFirstChild("Passersby")
if old then
	local backups = SS:FindFirstChild("MapBackups")
	assert(backups, "ServerStorage/MapBackups manquant")
	local prev = backups:FindFirstChild("2026-12-01_Assets_Passersby_avant")
	if prev then prev:Destroy() end
	local b = old:Clone()
	b.Name = "2026-12-01_Assets_Passersby_avant"
	b.Parent = backups
	old:Destroy()
	table.insert(out, "ancien Passersby sauvegardé dans MapBackups/2026-12-01_Assets_Passersby_avant")
end
local Root = Instance.new("Folder")
Root.Name = "Passersby"
local Models = Instance.new("Folder")
Models.Name = "Models"
Models.Parent = Root
local Props = Instance.new("Folder")
Props.Name = "Props"
Props.Parent = Root

local function need(parent: Instance, name: string): any
	local c = parent:FindFirstChild(name)
	assert(c, `{parent:GetFullName()} : {name} manquant`)
	return c
end
local function hex(h: string): Color3
	return Color3.fromHex(h)
end
local function block(parent: Instance, name: string, size: Vector3, cf: CFrame, color: string, shape: Enum.PartType?, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = hex(color)
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Massless = true
	p.Anchored = false
	p.Parent = parent
	return p
end
type Piece = { n: string, s: Vector3, o: CFrame, c: string }
local function P(n, sx, sy, sz, ox, oy, oz, c): Piece
	return { n = n, s = Vector3.new(sx, sy, sz), o = CFrame.new(ox, oy, oz), c = c }
end
local function accessory(rig: Model, name: string, bodyPartName: string, attName: string, pieces: { Piece })
	local body = need(rig, bodyPartName) :: BasePart
	local acc = Instance.new("Accessory")
	acc.Name = name
	local handle
	for i, pc in pieces do
		local p = block(acc, if i == 1 then "Handle" else pc.n, pc.s, body.CFrame * pc.o, pc.c)
		if i == 1 then
			handle = p
		else
			local w = Instance.new("Weld")
			w.Name = "AccessoryPartWeld"
			w.Part0 = handle
			w.Part1 = p
			w.C0 = handle.CFrame:ToObjectSpace(p.CFrame)
			w.Parent = p
		end
	end
	local bodyAtt = need(body, attName) :: Attachment
	local a = Instance.new("Attachment")
	a.Name = attName
	a.CFrame = handle.CFrame:ToObjectSpace(bodyAtt.WorldCFrame)
	a.Parent = handle
	local w = Instance.new("Weld")
	w.Name = "AccessoryWeld"
	w.Part0 = handle
	w.Part1 = body
	w.C0 = handle.CFrame:ToObjectSpace(body.CFrame)
	w.Parent = handle
	acc.Parent = rig
end

-- ------------------------------------------------------------------ le passant
local SKIN = "#F2C9A0"
local COLORS = {
	Head = SKIN, LeftHand = SKIN, RightHand = SKIN, LeftLowerArm = SKIN, RightLowerArm = SKIN,
	UpperTorso = "#FF7A3D", LeftUpperArm = "#FF7A3D", RightUpperArm = "#FF7A3D",
	LowerTorso = "#2C3E74", LeftUpperLeg = "#3C5BA8", RightUpperLeg = "#3C5BA8", LeftLowerLeg = "#3C5BA8", RightLowerLeg = "#3C5BA8",
	LeftFoot = "#2C2F36", RightFoot = "#2C2F36",
}
local rig = Players:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
rig.Name = "NPC_Passerby_Z1_01"
for _, d in rig:GetDescendants() do
	if d:IsA("LuaSourceContainer") then d:Destroy() end
end
for part, col in COLORS do
	local p = rig:FindFirstChild(part)
	if p and p:IsA("BasePart") then p.Color = hex(col) end
end
local hum = need(rig, "Humanoid") :: Humanoid
local bc = rig:FindFirstChildOfClass("BodyColors")
if bc then bc:Destroy() end
local hd = hum:FindFirstChildOfClass("HumanoidDescription")
if hd then
	hd.HeadColor, hd.TorsoColor = hex(SKIN), hex("#FF7A3D")
	hd.LeftArmColor, hd.RightArmColor = hex("#FF7A3D"), hex("#FF7A3D")
	hd.LeftLegColor, hd.RightLegColor = hex("#3C5BA8"), hex("#3C5BA8")
end
if not hum:FindFirstChildOfClass("Animator") then Instance.new("Animator").Parent = hum end
local anims = Instance.new("Folder")
anims.Name = "Animations"
anims.Parent = rig
local hrp = need(rig, "HumanoidRootPart") :: BasePart
-- au sol à y 0, pivot au centre (comme NPC_Worker_01 : pivot (0 ; 3,19 ; 0)), face -Z
rig:PivotTo(CFrame.new(0, 4, 0))
local bcf, bsize = rig:GetBoundingBox()
rig:PivotTo(rig:GetPivot() + Vector3.new(0, -(bcf.Position.Y - bsize.Y / 2), 0))
accessory(rig, "ACC_Z1_Casquette_Passant", "Head", "HatAttachment", {
	P("Crown", 1.24, 0.36, 1.24, 0, 0.55, 0, "#2FA36B"),
	P("Visor", 1.0, 0.08, 0.62, 0, 0.40, -0.86, "#1F7A4D"),
	P("Button", 0.14, 0.08, 0.14, 0, 0.76, 0, "#1F7A4D"),
})
accessory(rig, "ACC_Z1_Col_Passant", "UpperTorso", "BodyFrontAttachment", {
	P("Collar", 1.0, 0.12, 0.06, 0, 0.78, -0.52, "#F3F3F3"),
	P("Logo", 0.5, 0.36, 0.04, 0.42, 0.25, -0.52, "#FFC21A"),
})
for _, d in rig:GetDescendants() do
	if d:IsA("BasePart") then d.Anchored = false end
end
rig.Parent = Models

-- ------------------------------------------------------------------ le caddie
local cart = Instance.new("Model")
cart.Name = "ENV_Z1_Caddie"
local base = CFrame.new(hrp.Position.X, 0, hrp.Position.Z) * (hrp.CFrame - hrp.CFrame.Position)
local function at(x, y, z) return base * CFrame.new(x, y, z) end
local root = block(cart, "CartRoot", Vector3.new(1.6, 0.1, 2.6), at(0, 0.05, -3.35), "#C9CFD8")
root.Transparency = 1
cart.PrimaryPart = root
local anchor = Instance.new("Attachment")
anchor.Name = "CartAnchor"
anchor.Parent = root
anchor.WorldCFrame = hrp.CFrame
local CART = "#C9CFD8"
local hy, hz = 2.9, -1.45
local bar = block(cart, "HandleBar", Vector3.new(2.0, 0.16, 0.16), at(0, hy, hz), "#E8413C")
for _, side in { { "LeftGrip", -0.9 }, { "RightGrip", 0.9 } } do
	local a = Instance.new("Attachment")
	a.Name = side[1]
	a.Parent = bar
	a.Position = Vector3.new(side[2], 0, 0)
end
local y0, y1, zb, zt = hz - 0.45, hz - 3.05, 1.1, 2.5
for _, sx in { -0.9, 0.9 } do
	local a, b = at(sx, hy, hz).Position, at(sx * 0.95, zt, y0).Position
	block(cart, "BarArm", Vector3.new(0.08, 0.08, (b - a).Magnitude + 0.08), CFrame.lookAt((a + b) / 2, b), CART, nil, Enum.Material.Metal)
end
local len = math.abs(y1 - y0)
block(cart, "Floor", Vector3.new(1.7, 0.08, len), at(0, zb, (y0 + y1) / 2), CART, nil, Enum.Material.Metal)
for _, sx in { -0.85, 0.85 } do
	for k = 0, 6 do block(cart, "Rod", Vector3.new(0.06, zt - zb, 0.06), at(sx, (zb + zt) / 2, y0 + (y1 - y0) * k / 6), CART, nil, Enum.Material.Metal) end
	for _, zz in { zb, (zb + zt) / 2, zt } do block(cart, "Rail", Vector3.new(0.06, 0.06, len), at(sx, zz, (y0 + y1) / 2), CART, nil, Enum.Material.Metal) end
end
for _, yy in { y0, y1 } do
	for k = 0, 5 do block(cart, "Rod", Vector3.new(0.06, zt - zb, 0.06), at(-0.85 + 1.7 * k / 5, (zb + zt) / 2, yy), CART, nil, Enum.Material.Metal) end
	block(cart, "Rail", Vector3.new(1.76, 0.06, 0.06), at(0, zt, yy), CART, nil, Enum.Material.Metal)
end
for _, sx in { -0.7, 0.7 } do
	block(cart, "Chassis", Vector3.new(0.08, 0.08, len * 0.9), at(sx, 0.45, (y0 + y1) / 2), CART, nil, Enum.Material.Metal)
	for _, yy in { y0 - 0.15, y1 + 0.15 } do
		block(cart, "Leg", Vector3.new(0.08, 0.85, 0.08), at(sx, 0.85, yy), CART, nil, Enum.Material.Metal)
		block(cart, "Wheel", Vector3.new(0.14, 0.4, 0.4), at(sx, 0.2, yy), "#1B1B24", Enum.PartType.Cylinder)
	end
end
local mid = (y0 + y1) / 2
block(cart, "Groceries", Vector3.new(1.5, 0.5, 2.2), at(0, 1.4, mid), "#F6D365")
block(cart, "Salad", Vector3.new(0.5, 0.7, 0.5), at(-0.4, 1.95, mid + 0.5), "#7BC950")
block(cart, "Box", Vector3.new(0.6, 0.5, 0.4), at(0.35, 1.9, mid - 0.4), "#E8413C")
block(cart, "Bottle", Vector3.new(0.25, 0.7, 0.25), at(0.5, 2.0, mid + 0.6), "#2F9BFF")
local n = 0
for _, p in cart:GetChildren() do
	if p:IsA("BasePart") then
		n += 1
		if p ~= root then
			local w = Instance.new("WeldConstraint")
			w.Part0 = root
			w.Part1 = p
			w.Parent = p
		end
	end
end
cart.Parent = Props
Root.Parent = Assets

-- Hors de Workspace, le moteur ne pose pas les articulations du rig (AnimationConstraint) : les pièces restent à 3-8 cm
-- de leur place et le passant à 0,18 trop bas (constaté le 01/12). On les pose par le calcul depuis le HumanoidRootPart,
-- puis les accessoires depuis leur pièce du corps, on remet la semelle à y 0 et CartAnchor sur le HumanoidRootPart.
do
	local joints = {}
	for _, d in rig:GetDescendants() do
		if d:IsA("AnimationConstraint") or d:IsA("Motor6D") then table.insert(joints, d) end
	end
	local done = { [hrp] = true }
	local changed = true
	while changed do
		changed = false
		for _, j in joints do
			local p0, p1 = (j :: any).Part0, (j :: any).Part1
			if p0 and p1 and done[p0] and not done[p1] then
				p1.CFrame = p0.CFrame * (j :: any).C0 * (j :: any).C1:Inverse()
				done[p1] = true
				changed = true
			end
		end
	end
	for _, acc in rig:GetChildren() do
		if acc:IsA("Accessory") then
			local h = need(acc, "Handle") :: BasePart
			local w = need(h, "AccessoryWeld") :: Weld
			h.CFrame = (w.Part1 :: BasePart).CFrame * w.C1 * w.C0:Inverse()
			for _, p in acc:GetChildren() do
				if p:IsA("BasePart") and p ~= h then
					local pw = need(p, "AccessoryPartWeld") :: Weld
					p.CFrame = h.CFrame * pw.C0 * pw.C1:Inverse()
				end
			end
		end
	end
	local foot = need(rig, "RightFoot") :: BasePart
	local dy = -(foot.Position.Y - foot.Size.Y / 2)
	for _, d in rig:GetDescendants() do
		if d:IsA("BasePart") then d.CFrame += Vector3.new(0, dy, 0) end
	end
	anchor.WorldCFrame = hrp.CFrame
end

-- contrôle
local scripts = 0
for _, d in Root:GetDescendants() do if d:IsA("LuaSourceContainer") then scripts += 1 end end
local rf = need(rig, "RightFoot") :: BasePart
table.insert(out, ("NPC_Passerby_Z1_01 : pied à %.2f, Animator %s, Animations %s ; ENV_Z1_Caddie : %d pièces, CartAnchor à %.3f du HumanoidRootPart ; %d script"):format(
	rf.Position.Y - rf.Size.Y / 2, tostring(hum:FindFirstChildOfClass("Animator") ~= nil), tostring(rig:FindFirstChild("Animations") ~= nil),
	n, (anchor.WorldPosition - hrp.Position).Magnitude, scripts))
return table.concat(out, "\n")
