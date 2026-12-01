-- Steal a Shop, chef 3D (01/12) : PNJ par zone, prototypes 3D dans le LAB (Workspace/_PROTO_PNJ), en Edit, SANS Play.
-- Planche de silhouettes validée par Clément (« Ok pour les planches »). Rien dans Assets avant son oui sur le rendu.
-- Fait comme le vigile actuel Guard_Z1 : rig R15 standard créé par HumanoidDescription (couleurs par pièce du corps),
-- Humanoid + Animator, dossier Animations VIDE (pour le chef anim), aucun script (le LocalScript Animate du rig est retiré),
-- tenue en accessoires faits de Parts soudées (Accessory + Handle + Attachment du corps + soudures « AccessoryPartWeld »).
-- Échelle ×1,0 comme Guard_Z1 dans Assets (le code agrandit les vigiles à ×1,5 en jeu).
--   - PROTO_Passant_Marche : passant de la zone 1 (marché), casquette ; il pousse ENV_Z1_Caddie ;
--   - ENV_Z1_Caddie : le caddie, modèle à part (sans socle), poignée « HandleBar » avec deux Attachments LeftGrip et
--     RightGrip ; un Attachment CartAnchor dans CartRoot marque la place du HumanoidRootPart du passant (le code soude le
--     caddie au HumanoidRootPart en alignant CartAnchor sur lui) ; ici, CartRoot est ancré à sa place, sans soudure ;
--   - PROTO_Passant_Pirate : bandana, marinière, gilet, ceinture rouge, barbe courte, boucle d'oreille ;
--   - PROTO_Guard_Pirate : nom de prototype en attendant Guard_Z2 (ordre des zones à confirmer) ; tricorne à tête de mort,
--     cache-oeil, barbe, manteau marine à galons, épaulettes, baudrier, ceinture, basques, sabre ; JAMBE DE BOIS à gauche :
--     LeftLowerLeg et LeftFoot sont rendus invisibles et un pilon (accessoire soudé à LeftLowerLeg) les remplace, de la
--     même longueur (du genou à la semelle) : les hanches restent droites et le rig ne change pas.
-- Plus un R15 de référence et une copie du vigile actuel Guard_Z1, pour la planche.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Y = 600.5 -- dessus du sol de la planche
local Z = 600
local old = workspace:FindFirstChild("_PROTO_PNJ")
if old then old:Destroy() end
local F = Instance.new("Folder")
F.Name = "_PROTO_PNJ"
F.Parent = workspace

-- une pièce qui doit exister (rig R15 standard) : arrêt net avec son nom si elle manque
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
	p.Parent = parent
	return p
end

-- un PNJ : rig R15 standard, couleurs par pièce, sans script, debout sur le sol, face à +Z (vers la caméra)
local function npc(name: string, x: number, colors: { [string]: string }): Model
	local desc = Instance.new("HumanoidDescription")
	local rig = Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
	rig.Name = name
	for _, d in rig:GetDescendants() do
		if d:IsA("LuaSourceContainer") then d:Destroy() end
	end
	for part, col in colors do
		local p = rig:FindFirstChild(part)
		if p and p:IsA("BasePart") then p.Color = hex(col) end
	end
	local hum = rig:FindFirstChildOfClass("Humanoid")
	assert(hum, name .. " : pas de Humanoid")
	-- comme Guard_Z1 : pas de BodyColors (il repeint tout le corps en noir dès qu'on clone le modèle, comme le fait le
	-- code en jeu) et une HumanoidDescription aux couleurs du corps
	local bc = rig:FindFirstChildOfClass("BodyColors")
	if bc then bc:Destroy() end
	local hd = hum:FindFirstChildOfClass("HumanoidDescription")
	if hd then
		local function c(part: string): Color3
			local p = rig:FindFirstChild(part)
			return if p and p:IsA("BasePart") then p.Color else Color3.new(0.64, 0.64, 0.64)
		end
		hd.HeadColor, hd.TorsoColor = c("Head"), c("UpperTorso")
		hd.LeftArmColor, hd.RightArmColor = c("LeftUpperArm"), c("RightUpperArm")
		hd.LeftLegColor, hd.RightLegColor = c("LeftUpperLeg"), c("RightUpperLeg")
	end
	if not hum:FindFirstChildOfClass("Animator") then Instance.new("Animator").Parent = hum end
	local anims = Instance.new("Folder")
	anims.Name = "Animations"
	anims.Parent = rig
	rig.Parent = F
	local hrp = need(rig, "HumanoidRootPart") :: BasePart
	hrp.Anchored = true
	rig:PivotTo(CFrame.new(x, Y + 4, Z) * CFrame.Angles(0, math.pi, 0))
	local cf, size = rig:GetBoundingBox()
	rig:PivotTo(rig:GetPivot() + Vector3.new(0, Y - (cf.Position.Y - size.Y / 2), 0))
	return rig
end

-- un accessoire : pièces données dans le repère de la pièce du corps `bodyPart` (sa face avant est -Z), la première est la
-- Handle ; attaché à l'Attachment `attName` du corps (ou soudé directement si attName est nil)
type Piece = { n: string, s: Vector3, o: CFrame, c: string, shape: Enum.PartType?, m: Enum.Material? }
local function accessory(rig: Model, name: string, bodyPartName: string, attName: string?, pieces: { Piece })
	local body = need(rig, bodyPartName) :: BasePart
	local acc = Instance.new("Accessory")
	acc.Name = name
	local handle
	for i, pc in pieces do
		local p = block(acc, if i == 1 then "Handle" else pc.n, pc.s, body.CFrame * pc.o, pc.c, pc.shape, pc.m)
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
	local bodyAtt = attName and body:FindFirstChild(attName)
	if bodyAtt and bodyAtt:IsA("Attachment") then
		local a = Instance.new("Attachment")
		a.Name = attName :: string
		a.CFrame = handle.CFrame:ToObjectSpace(bodyAtt.WorldCFrame)
		a.Parent = handle
	end
	local w = Instance.new("Weld")
	w.Name = "AccessoryWeld"
	w.Part0 = handle
	w.Part1 = body
	w.C0 = handle.CFrame:ToObjectSpace(body.CFrame)
	w.Parent = handle
	acc.Parent = rig
	return acc
end

local function P(n, sx, sy, sz, ox, oy, oz, c, rx, ry, rz, shape, m): Piece
	return { n = n, s = Vector3.new(sx, sy, sz), o = CFrame.new(ox, oy, oz) * CFrame.Angles(math.rad(rx or 0), math.rad(ry or 0), math.rad(rz or 0)), c = c, shape = shape, m = m }
end

local out = {}

-- ------------------------------------------------------------------ R15 de référence et vigile actuel
local ref = npc("REF_R15", 646, {})
for _, d in ref:GetDescendants() do if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then d.Color = hex("#E8EAEE") end end
local g1 = RS.Assets:FindFirstChild("Guards") and RS.Assets.Guards:FindFirstChild("Guard_Z1")
if g1 then
	local c = g1:Clone()
	for _, d in c:GetDescendants() do if d:IsA("LuaSourceContainer") then d:Destroy() end end
	c.Name = "REF_Guard_Z1"
	c.Parent = F
	c.HumanoidRootPart.Anchored = true
	c:PivotTo(CFrame.new(651, Y + 4, Z) * CFrame.Angles(0, math.pi, 0))
	local cf, size = c:GetBoundingBox()
	c:PivotTo(c:GetPivot() + Vector3.new(0, Y - (cf.Position.Y - size.Y / 2), 0))
end

-- ------------------------------------------------------------------ passant du marché (zone 1)
local SKIN = "#F2C9A0"
local shop = npc("PROTO_Passant_Marche", 656, {
	Head = SKIN, LeftHand = SKIN, RightHand = SKIN, LeftLowerArm = SKIN, RightLowerArm = SKIN,
	UpperTorso = "#FF7A3D", LeftUpperArm = "#FF7A3D", RightUpperArm = "#FF7A3D",
	LowerTorso = "#2C3E74", LeftUpperLeg = "#3C5BA8", RightUpperLeg = "#3C5BA8", LeftLowerLeg = "#3C5BA8", RightLowerLeg = "#3C5BA8",
	LeftFoot = "#2C2F36", RightFoot = "#2C2F36",
})
accessory(shop, "ACC_Z1_Casquette_Passant", "Head", "HatAttachment", {
	-- repasse 8 angles : la casquette s'enfonce sur la tête (elle flottait au-dessus du crâne arrondi), visière au-dessus
	-- des yeux (tête 1,16 × 1,18 × 1,16 ; yeux vers y +0,32, bouche vers -0,08)
	P("Crown", 1.24, 0.36, 1.24, 0, 0.55, 0, "#2FA36B"),
	P("Visor", 1.0, 0.08, 0.62, 0, 0.40, -0.86, "#1F7A4D"), -- 0,40 : dessous pas dans le plan de la calotte (z-fighting)
	P("Button", 0.14, 0.08, 0.14, 0, 0.76, 0, "#1F7A4D"),
})
accessory(shop, "ACC_Z1_Col_Passant", "UpperTorso", "BodyFrontAttachment", {
	P("Collar", 1.0, 0.12, 0.06, 0, 0.78, -0.52, "#F3F3F3"),
	P("Logo", 0.5, 0.36, 0.04, 0.42, 0.25, -0.52, "#FFC21A"),
})

-- ------------------------------------------------------------------ le caddie, modèle à part, soudé au HumanoidRootPart
do
	local hrp = need(shop, "HumanoidRootPart") :: BasePart
	local cart = Instance.new("Model")
	cart.Name = "ENV_Z1_Caddie"
	-- repère du caddie : celui du passant (face -Z en local), sol à Y
	local base = CFrame.new(hrp.Position.X, Y, hrp.Position.Z) * (hrp.CFrame - hrp.CFrame.Position)
	local function at(x, y, z) return base * CFrame.new(x, y, z) end
	local root = block(cart, "CartRoot", Vector3.new(1.6, 0.1, 2.6), at(0, 0.05, -3.35), "#C9CFD8")
	root.Transparency = 1
	cart.PrimaryPart = root
	local anchor = Instance.new("Attachment")
	anchor.Name = "CartAnchor" -- place du HumanoidRootPart du passant
	anchor.Parent = root
	anchor.WorldCFrame = hrp.CFrame
	local CART = "#C9CFD8"
	-- repasse 8 angles : poignée plus haute et plus près (2,9 studs du sol, 1,45 devant le HumanoidRootPart) : l'épaule
	-- est à 4,04 du sol et le bras fait 1,87 de l'épaule à la prise ; mains à ±0,9, bras presque tendus, comme on pousse
	local hy, hz = 2.9, -1.45
	local bar = block(cart, "HandleBar", Vector3.new(2.0, 0.16, 0.16), at(0, hy, hz), "#E8413C")
	for _, side in { { "LeftGrip", -0.9 }, { "RightGrip", 0.9 } } do
		local a = Instance.new("Attachment")
		a.Name = side[1]
		a.Parent = bar
		a.Position = Vector3.new(side[2], 0, 0)
	end
	local y0, y1, zb, zt = hz - 0.45, hz - 3.05, 1.1, 2.5
	-- montants de la poignée : de la poignée au coin haut du panier (ils flottaient au-dessus du panier)
	for _, sx in { -0.9, 0.9 } do
		local a, b = at(sx, hy, hz).Position, at(sx * 0.95, zt, y0).Position
		local arm = block(cart, "BarArm", Vector3.new(0.08, 0.08, (b - a).Magnitude + 0.08), CFrame.lookAt((a + b) / 2, b), CART, nil, Enum.Material.Metal)
		arm.Name = "BarArm"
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
	for _, p in cart:GetChildren() do
		if p:IsA("BasePart") and p ~= root then
			local w = Instance.new("WeldConstraint")
			w.Part0 = root
			w.Part1 = p
			w.Parent = p
		end
	end
	cart.Parent = F
	-- aperçu : CartRoot ancré à sa place, sans soudure vers le passant. Une soudure « PreviewWeldToHRP » vers le
	-- HumanoidRootPart faisait qu'une copie du caddie, déplacée, emmenait le passant d'origine (01/12 : le passant
	-- d'origine, en pose de repos, se superposait à la copie posée du chef anim : les « bras doublés » vus par Clément).
	root.Anchored = true
	local n = 0
	for _, p in cart:GetChildren() do if p:IsA("BasePart") then n += 1 end end
	table.insert(out, ("ENV_Z1_Caddie : %d pièces"):format(n))
end

-- ------------------------------------------------------------------ passant pirate
local PSKIN = "#E8B48A"
local pir = npc("PROTO_Passant_Pirate", 662, {
	Head = PSKIN, LeftHand = PSKIN, RightHand = PSKIN, LeftLowerArm = PSKIN, RightLowerArm = PSKIN,
	UpperTorso = "#F3F3F3", LeftUpperArm = "#F3F3F3", RightUpperArm = "#F3F3F3",
	LowerTorso = "#B3262D", LeftUpperLeg = "#2B2525", RightUpperLeg = "#2B2525", LeftLowerLeg = "#2B2525", RightLowerLeg = "#2B2525",
	LeftFoot = "#1B1B24", RightFoot = "#1B1B24",
})
-- repasse 8 angles : le bandana descendait sur les yeux (yeux vers y +0,32) ; il coiffe maintenant le haut du crâne,
-- noué derrière, les deux pans posés sur la nuque (ils flottaient)
accessory(pir, "ACC_Pirate_Bandana", "Head", "HatAttachment", {
	P("Band", 1.22, 0.3, 1.22, 0, 0.55, 0, "#D7263D"),
	P("Top", 1.0, 0.1, 1.0, 0, 0.72, 0, "#D7263D"),
	P("Knot", 0.3, 0.24, 0.14, -0.3, 0.5, 0.67, "#B3262D"),
	P("TailA", 0.16, 0.4, 0.06, -0.24, 0.22, 0.62, "#D7263D", 0, 0, -10),
	P("TailB", 0.16, 0.34, 0.06, -0.4, 0.25, 0.62, "#D7263D", 0, 0, 14),
})
-- repasse 8 angles : la barbe était un pavé posé devant la bouche, qui sortait de 0,24 de profil ; elle colle au menton
-- (sous la bouche, vers y -0,08), avec deux favoris sur les joues
accessory(pir, "ACC_Pirate_Barbe", "Head", "FaceFrontAttachment", {
	-- la tête est arrondie en bas : au menton, sa face avant recule vers z -0,5 ; pas de favoris (des plaques de profil)
	P("Beard", 0.92, 0.26, 0.12, 0, -0.44, -0.53, "#5A3520"), -- devant à -0,59 : pas dans le plan du visage (-0,58)
	-- contrôle des traversées : le menton entrait de 0,08 dans le haut du torse (la tête et le torse se chevauchent au cou)
	P("Chin", 0.6, 0.1, 0.12, 0, -0.52, -0.47, "#5A3520"),
	P("Earring", 0.14, 0.14, 0.14, 0.62, -0.02, 0, "#FFC21A", 0, 0, 0, Enum.PartType.Ball),
})
accessory(pir, "ACC_Pirate_Ceinture", "LowerTorso", "WaistCenterAttachment", {
	P("Sash", 2.0, 0.26, 1.04, 0, 0.08, 0, "#B3262D"), -- 2,0 : pas plus large que LowerTorso (1,99), sinon dans les bras
	-- nœud derrière la hanche droite : devant, le genou montait dedans en course (-0,45, mesure du chef anim)
	P("Knot", 0.3, 0.3, 0.08, 0.6, 0.02, 0.55, "#8E1C22"),
})
accessory(pir, "ACC_Pirate_Mariniere", "UpperTorso", "BodyFrontAttachment", {
	-- 1,95 : UpperTorso fait 1,94 et les bras commencent à ±0,97 (à 1,98, les rayures entraient dans les bras)
	P("Stripe1", 1.955, 0.13, 1.04, 0, 0.45, 0, "#1E3F8A"),
	P("Stripe2", 1.955, 0.13, 1.04, 0, 0.1, 0, "#1E3F8A"),
	P("Stripe3", 1.955, 0.13, 1.04, 0, -0.25, 0, "#1E3F8A"),
	P("Stripe4", 1.955, 0.13, 1.04, 0, -0.6, 0, "#1E3F8A"),
})
accessory(pir, "ACC_Pirate_Gilet", "UpperTorso", "BodyBackAttachment", {
	-- 1,62 de haut : le bas du gilet tombait dans le plan du haut de la ceinture rouge (z-fighting)
	P("Back", 2.0, 1.62, 0.06, 0, 0.02, 0.54, "#6B3E1F"),
	P("FrontL", 0.62, 1.62, 0.06, -0.69, 0.02, -0.54, "#6B3E1F"),
	P("FrontR", 0.62, 1.62, 0.06, 0.69, 0.02, -0.54, "#6B3E1F"),
	-- repasse 8 angles : plus de flancs (ils passaient dans les bras, x ±0,97) ; deux épaules relient le devant au dos
	-- hors de la tête (±0,58) : elles entraient de 0,06 dans le bas de la tête
	P("ShoulderL", 0.36, 0.06, 1.1, -0.78, 0.86, 0, "#6B3E1F"),
	P("ShoulderR", 0.36, 0.06, 1.1, 0.78, 0.86, 0, "#6B3E1F"),
})

-- ------------------------------------------------------------------ vigile pirate, jambe de bois à gauche
local GN = "#1E2F5A"
local guard = npc("PROTO_Guard_Pirate", 668, {
	Head = PSKIN, LeftHand = PSKIN, RightHand = PSKIN,
	UpperTorso = GN, LeftUpperArm = GN, RightUpperArm = GN, LeftLowerArm = GN, RightLowerArm = GN,
	LowerTorso = "#1B1B24", LeftUpperLeg = "#26365F", RightUpperLeg = "#26365F", RightLowerLeg = "#1B1B24", RightFoot = "#1B1B24",
})
for _, n in { "LeftLowerLeg", "LeftFoot" } do (need(guard, n) :: BasePart).Transparency = 1 end
-- repasse 8 angles (01/12) : l'ancien tricorne flottait au-dessus du crâne (vu en contre-plongée) et ne se lisait pas
-- (une boîte et trois lattes). Le nouveau : calotte ronde enfoncée sur la tête, trois bords relevés vers l'extérieur
-- en triangle, côté plat devant (au-dessus des yeux) avec la tête de mort, pointe derrière, galon doré en haut des bords.
-- Repère de la tête : 1,16 × 1,18 × 1,16, face avant -Z, yeux vers y +0,32, bouche vers -0,08.
local function piece(n: string, s: Vector3, o: CFrame, c: string, shape: Enum.PartType?): Piece
	return { n = n, s = s, o = o, c = c, shape = shape }
end
do
	local HAT, GOLD = "#1B1B24", "#D9A93A"
	local pcs: { Piece } = { piece("Crown", Vector3.new(0.56, 1.26, 1.26), CFrame.new(0, 0.7, 0.05) * CFrame.Angles(0, 0, math.rad(90)), HAT, Enum.PartType.Cylinder) }
	local SIDE, CZ, Y0, H, TILT = 2.4, 0.05, 0.42, 0.5, math.rad(22)
	local R = SIDE / math.sqrt(3)
	local tri = { Vector2.new(-SIDE / 2, CZ - R / 2), Vector2.new(SIDE / 2, CZ - R / 2), Vector2.new(0, CZ + R) } -- côté plat devant
	local centroid = Vector2.new(0, CZ)
	for i = 1, 3 do
		local a, b = tri[i], tri[i % 3 + 1]
		local m, d = (a + b) / 2, (b - a).Unit
		local nrm = Vector2.new(d.Y, -d.X)
		if nrm:Dot(m - centroid) < 0 then nrm = -nrm end
		local out3 = Vector3.new(nrm.X, 0, nrm.Y)
		local up = Vector3.new(0, math.cos(TILT), 0) + out3 * math.sin(TILT)
		local right = Vector3.new(d.X, 0, d.Y)
		local base = Vector3.new(m.X, Y0, m.Y)
		local wall = CFrame.fromMatrix(base + up * (H / 2), right, up)
		table.insert(pcs, piece("Brim" .. i, Vector3.new((b - a).Magnitude + 0.1, H, 0.1), wall, HAT))
		table.insert(pcs, piece("Trim" .. i, Vector3.new((b - a).Magnitude + 0.12, 0.07, 0.12), CFrame.fromMatrix(base + up * (H - 0.03), right, up), GOLD))
		if i == 1 then -- le bord de devant : tête de mort sur sa face extérieure
			local f = CFrame.fromMatrix(base + up * (H / 2) + out3 * 0.06, right, up)
			local zs = if f.LookVector:Dot(out3) > 0 then -1 else 1 -- placer la plaque du côté extérieur
			table.insert(pcs, piece("Skull", Vector3.new(0.3, 0.26, 0.03), f * CFrame.new(0, 0.02, 0), "#F3F3F3"))
			table.insert(pcs, piece("SkullEyeL", Vector3.new(0.07, 0.07, 0.03), f * CFrame.new(-0.07, 0.05, zs * 0.02), HAT))
			table.insert(pcs, piece("SkullEyeR", Vector3.new(0.07, 0.07, 0.03), f * CFrame.new(0.07, 0.05, zs * 0.02), HAT))
			table.insert(pcs, piece("BoneA", Vector3.new(0.42, 0.05, 0.03), f * CFrame.new(0, -0.14, 0) * CFrame.Angles(0, 0, math.rad(25)), "#F3F3F3"))
			table.insert(pcs, piece("BoneB", Vector3.new(0.42, 0.05, 0.03), f * CFrame.new(0, -0.14, 0) * CFrame.Angles(0, 0, math.rad(-25)), "#F3F3F3"))
		end
	end
	-- fond du bord : vu de dessus (la caméra du jeu est au-dessus), le chapeau était creux entre la calotte et les bords ;
	-- le triangle est coupé en deux triangles rectangles (deux coins, Part en forme Wedge) par la hauteur arrière
	local zf, d, h = CZ - R / 2, 1.5 * R, SIDE / 2
	table.insert(pcs, piece("BrimFloorL", Vector3.new(0.06, h, d), CFrame.fromMatrix(Vector3.new(-h / 2, Y0 + 0.03, zf + d / 2), Vector3.new(0, -1, 0), Vector3.new(-1, 0, 0)), HAT, Enum.PartType.Wedge))
	table.insert(pcs, piece("BrimFloorR", Vector3.new(0.06, h, d), CFrame.fromMatrix(Vector3.new(h / 2, Y0 + 0.03, zf + d / 2), Vector3.new(0, 1, 0), Vector3.new(1, 0, 0)), HAT, Enum.PartType.Wedge))
	accessory(guard, "ACC_Pirate_Tricorne", "Head", "HatAttachment", pcs)
end
-- repasse 8 angles : le bandeau était une plaque de 1,22 × 1,22 qui traversait la tête et le cache sous l'oeil ; le cache
-- couvre l'oeil droit (y +0,30), deux lanières fines collées au visage filent sous le chapeau. La barbe colle au menton.
local function strap(n: string, a: Vector2, b: Vector2, z: number): Piece
	local m, d = (a + b) / 2, b - a
	return piece(n, Vector3.new(d.Magnitude, 0.05, 0.03), CFrame.new(m.X, m.Y, z) * CFrame.Angles(0, 0, math.atan2(d.Y, d.X)), "#1B1B24")
end
accessory(guard, "ACC_Pirate_CacheOeil", "Head", "FaceFrontAttachment", {
	piece("Patch", Vector3.new(0.3, 0.28, 0.05), CFrame.new(0.21, 0.3, -0.595), "#1B1B24"),
	strap("StrapA", Vector2.new(0.08, 0.42), Vector2.new(-0.56, 0.5), -0.59),
	strap("StrapB", Vector2.new(0.36, 0.36), Vector2.new(0.56, 0.42), -0.59),
	P("Beard", 0.96, 0.3, 0.12, 0, -0.43, -0.53, "#3A2215"),
	P("Chin", 0.7, 0.1, 0.12, 0, -0.52, -0.46, "#3A2215"), -- il entrait de 0,11 dans le haut du torse
	-- la bouche du visage par défaut est vers y -0,35 (mesuré de face) : la moustache coiffe le haut de la barbe
	P("Moustache", 0.66, 0.1, 0.1, 0, -0.25, -0.55, "#3A2215"),
})
accessory(guard, "ACC_Pirate_Manteau", "UpperTorso", "BodyFrontAttachment", {
	-- chemise et revers décalés en profondeur : leurs faces tombaient dans le même plan (z-fighting)
	P("Shirt", 0.5, 1.4, 0.03, 0, 0.05, -0.515, "#F3F3F3"),
	P("LapelL", 0.16, 1.6, 0.06, -0.33, 0, -0.535, "#D9A93A"),
	P("LapelR", 0.16, 1.6, 0.06, 0.33, 0, -0.535, "#D9A93A"),
	P("Btn1", 0.12, 0.12, 0.05, -0.62, 0.4, -0.53, "#FFC21A"), P("Btn2", 0.12, 0.12, 0.05, -0.62, 0, -0.53, "#FFC21A"),
	P("Btn3", 0.12, 0.12, 0.05, -0.62, -0.4, -0.53, "#FFC21A"), P("Btn4", 0.12, 0.12, 0.05, 0.62, 0.4, -0.53, "#FFC21A"),
	P("Btn5", 0.12, 0.12, 0.05, 0.62, 0, -0.53, "#FFC21A"), P("Btn6", 0.12, 0.12, 0.05, 0.62, -0.4, -0.53, "#FFC21A"),
	P("Baldric", 2.3, 0.25, 0.06, 0, 0, -0.57, "#D7263D", 0, 0, 35),
})
-- épaulettes un peu moins larges que le bras (0,98 ; ses côtés à 1,0 tombaient dans leur plan) : à 1,1, elles entraient de 0,05 dans le torse ; posées sur le dessus du bras
-- (y 0,70) pour que leurs côtés ne tombent pas dans le plan des côtés du bras (z-fighting)
accessory(guard, "ACC_Pirate_EpauletteL", "LeftUpperArm", "LeftShoulderAttachment", { P("Epaulette", 0.98, 0.18, 1.1, 0, 0.70, 0, "#D9A93A") })
accessory(guard, "ACC_Pirate_EpauletteR", "RightUpperArm", "RightShoulderAttachment", { P("Epaulette", 0.98, 0.18, 1.1, 0, 0.70, 0, "#D9A93A") })
accessory(guard, "ACC_Pirate_Ceinture", "LowerTorso", "WaistCenterAttachment", {
	P("Belt", 2.0, 0.24, 1.04, 0, 0, 0, "#1B1B24"),
	P("Buckle", 0.36, 0.2, 0.05, 0, 0, -0.53, "#FFC21A"),
	-- repasse 8 angles : le sabre passait dans la main gauche (x -1,08 sur la hanche) ; il pend derrière la hanche gauche,
	-- hors de la jambe (face extérieure -0,995) et derrière le bras (z > 0,5), par-dessus les basques
	-- fourreau raccourci de 0,05 : son bout touchait le manchon du pilon en marche (1 à 2 cm, mesure du chef anim)
	P("Scabbard", 0.14, 1.25, 0.22, -1.07, -0.695, 0.78, "#3A2E2E"),
	P("Tip", 0.16, 0.08, 0.24, -1.07, -1.35, 0.78, "#D9A93A"),
	P("Guard", 0.3, 0.1, 0.32, -1.07, 0.0, 0.78, "#FFC21A"),
	P("Grip", 0.12, 0.32, 0.12, -1.07, 0.21, 0.78, "#4A2A16"),
	P("Pommel", 0.16, 0.16, 0.16, -1.07, 0.42, 0.78, "#FFC21A", 0, 0, 0, Enum.PartType.Ball),
})
accessory(guard, "ACC_Pirate_Basques", "LowerTorso", "WaistBackAttachment", {
	-- contrôle des traversées (01/12) : les pans de côté entraient dans les mains (-0,10) et dans les cuisses, et le pan
	-- arrière, qui descendait au genou, prenait la cuisse et le pilon quand la jambe part en arrière (mesures du chef anim).
	-- Plus de pans de côté ; un seul pan arrière, plus court et plus loin du corps.
	-- en Fabric : incliné vers le ciel, le plastique lisse renvoyait le ciel et le pan virait au mauve de dos
	-- cotes du chef anim (simulées sur toutes les animations du vigile) : pan droit en z 0,85, 0,75 de haut, centre y -0,57 ;
	-- un empiècement (Yoke) le relie à la ceinture pour qu'il ne flotte pas
	P("Tail", 1.96, 0.75, 0.08, 0, -0.57, 0.85, GN, 0, 0, 0, nil, Enum.Material.Fabric),
	P("Yoke", 1.96, 0.06, 0.37, 0, -0.18, 0.69, GN, 0, 0, 0, nil, Enum.Material.Fabric),
	P("Hem", 1.98, 0.08, 0.1, 0, -0.92, 0.85, "#D9A93A"),
})
do -- jambe de bois : du genou à la semelle, la longueur exacte de LeftLowerLeg + LeftFoot
	local ll = need(guard, "LeftLowerLeg") :: BasePart
	local foot = need(guard, "LeftFoot") :: BasePart
	local knee = (need(ll, "LeftKneeRigAttachment") :: Attachment).WorldPosition
	local sole = foot.Position.Y - foot.Size.Y / 2
	local L = knee.Y - sole
	local top = knee.Y - ll.Position.Y -- en repère de la pièce
	local V = CFrame.Angles(0, 0, math.rad(90)) -- un cylindre Roblox a son axe en X : on le met debout
	local function cyl(n, len, r, ycenter, c)
		return { n = n, s = Vector3.new(len, 2 * r, 2 * r), o = CFrame.new(0, ycenter, 0) * V, c = c, shape = Enum.PartType.Cylinder } :: Piece
	end
	local y = top
	local pcs = {}
	table.insert(pcs, cyl("Socket", 0.42, 0.46, y - 0.21, "#7A4A24"))
	table.insert(pcs, cyl("Strap1", 0.08, 0.48, y - 0.1, "#4A2A16"))
	table.insert(pcs, cyl("Strap2", 0.08, 0.48, y - 0.32, "#4A2A16"))
	local rest = L - 0.42 - 0.07
	table.insert(pcs, cyl("Peg1", rest * 0.45, 0.25, y - 0.42 - rest * 0.225, "#B5793C"))
	table.insert(pcs, cyl("Peg2", rest * 0.35, 0.2, y - 0.42 - rest * 0.45 - rest * 0.175, "#B5793C"))
	table.insert(pcs, cyl("Peg3", rest * 0.2, 0.16, y - 0.42 - rest * 0.8 - rest * 0.1, "#A0682F"))
	table.insert(pcs, cyl("Tip", 0.07, 0.18, y - L + 0.035, "#3A2E2E"))
	-- un accessoire SANS Attachment est recollé sur la tête par le Humanoid dès qu'on clone le modèle (comme le fait le
	-- code en jeu) : le pilon a son Attachment « PegLegAttachment », au genou, dans LeftLowerLeg et dans la Handle
	local peg = Instance.new("Attachment")
	peg.Name = "PegLegAttachment"
	peg.Parent = ll
	peg.Position = Vector3.new(0, top, 0)
	accessory(guard, "ACC_Pirate_JambeDeBois", "LeftLowerLeg", "PegLegAttachment", pcs)
	table.insert(out, ("jambe de bois : %.3f studs du genou à la semelle (LeftLowerLeg + LeftFoot)"):format(L))
end

-- contrôle : aucun script, Animator et dossier Animations présents, hauteurs
for _, m in { shop, pir, guard } do
	local scripts = 0
	for _, d in m:GetDescendants() do if d:IsA("LuaSourceContainer") then scripts += 1 end end
	local hum = m:FindFirstChildOfClass("Humanoid")
	local cf, size = m:GetBoundingBox()
	table.insert(out, ("%s : %d scripts, Animator %s, Animations %s, hauteur %.2f, bas à %.2f"):format(m.Name, scripts,
		tostring(hum and hum:FindFirstChildOfClass("Animator") ~= nil), tostring(m:FindFirstChild("Animations") ~= nil), size.Y, cf.Position.Y - size.Y / 2 - Y))
end
return table.concat(out, "\n")
