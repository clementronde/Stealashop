--!nocheck
-- MAP-009, script 05 : les deux PNJ pirates de la zone 2 (passant et vigile a jambe de bois) posees en figurants dans le DEV (map-zones, 08/12).
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio. Methode LAB -> DEV : COPIE du script de construction du LAB (tools/clement/pnj_zones_lab_build.luau,
-- les memes fonctions npc / accessory / P et les memes pieces : PROTO_Passant_Pirate et PROTO_Guard_Pirate), qui accepte le DEV et construit dans un dossier
-- temporaire (_MAP009_PNJ_TMP) avant de poser chaque PNJ sur le sable. Rien ne passe par le MCP, aucun fichier serialise.
-- Figurants : rig R15 (CreateHumanoidModelFromDescription), couleurs par piece, accessoires en Parts soudees, jambe de bois du vigile, Humanoid + Animator, dossier
-- Animations VIDE (les animations du passant pirate ne sont pas encore publiees, ANIM-002), tout ANCRE, sans collision, sans script, sans tag, sans Highlight.
-- Poses : voie libre de la chaussee respectee (|z| >= 12), sur les lignes de trajet de MAP-002 (passant a z -30 cote nord, vigile a z +30 cote sud), hors du couloir
-- des vitres des navires (centre x 2805, 53,5 de chaque cote), jamais dans une piece existante. Le vrai deplacement reste au code d'Ironix.
-- Sauvegarde : ServerStorage/MapBackups/2026-12-08_MAP009_pnj_pirates (le dossier Figurants s'il existe, sinon rien : le script n'ajoute qu'un dossier).
-- Un second lancement ne fait rien (attribut MAP009_Z2_PNJ).
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE2_PIRATE_V6"
local DATE = "2026-12-08"
local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP009 05] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local pilote = workspace:FindFirstChild(PILOTE)
if not (pilote and pilote:FindFirstChild("Sol_Z2")) then
	note("[MAP009 05] ARRET : pilote de la zone 2 introuvable. Rien n'a ete touche.")
	return fin()
end
if pilote:GetAttribute("MAP009_Z2_PNJ") then
	note("[MAP009 05] deja fait (attribut MAP009_Z2_PNJ) : rien a faire.")
	return fin()
end
local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
CS:SetWaypoint("map009_05 debut")
local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local figFolder = pilote:FindFirstChild("Figurants")
if figFolder then
	local bname = DATE .. "_MAP009_pnj_pirates"
	local nm, kk = bname, 1
	while mb:FindFirstChild(nm) do kk += 1; nm = bname .. "_" .. kk end
	local bk = figFolder:Clone(); bk.Name = nm; bk.Parent = mb
	note(("[MAP009 05] sauvegarde de Figurants : MapBackups/%s (%d descendants)."):format(nm, #bk:GetDescendants()))
else
	figFolder = Instance.new("Folder")
	figFolder.Name = "Figurants"
	figFolder.Parent = pilote
	note("[MAP009 05] dossier Figurants cree (rien a sauvegarder : le script n'ajoute que ce dossier).")
end
local old = workspace:FindFirstChild("_MAP009_PNJ_TMP")
if old then old:Destroy() end

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Y = 700.5 -- dessus du sol de la zone de construction temporaire (loin de tout)
local Z = 1800
local F = Instance.new("Folder")
F.Name = "_MAP009_PNJ_TMP"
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

-- ------------------------------------------------------------------ pose sur le sable de la zone 2
local TMP_FOLDER = F

-- ---------------------------------------------------------------- pose des figurants (bloc commun aux scripts PNJ de MAP-009)
-- Un figurant : ancre, sans script, sans collision, pieds sur le sol du pilote, hors de la voie libre (|z| < 12 : l'axe de la chaussee),
-- hors du couloir des vitres (12 studs libres + demi-largeur de la vitre = 53,5 studs de chaque cote de leur centre, pour |z| > 20),
-- jamais dans une piece existante (emprise de 4,4 x 4,4 sur 5,4 de haut), jamais sur l'eau.
local WINDOWS_X = { 2805 }
local CORRIDOR = 53.5
local function yRange(p)
	local _, y, _, r00, r01, r02, r10, r11, r12 = p.CFrame:GetComponents()
	local s = p.Size
	local hy = (math.abs(r10) * s.X + math.abs(r11) * s.Y + math.abs(r12) * s.Z) / 2
	return y - hy, y + hy
end
local function lowestY(model)
	local low = math.huge
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" and p.Transparency < 0.95 then
			local h = p.Size / 2
			for _, sx in { -1, 1 } do
				for _, sy in { -1, 1 } do
					for _, sz in { -1, 1 } do
						local y = p.CFrame:PointToWorldSpace(Vector3.new(h.X * sx, h.Y * sy, h.Z * sz)).Y
						if y < low then low = y end
					end
				end
			end
		end
	end
	return low
end
local function finalizeFig(model)
	for _, d in model:GetDescendants() do
		if d:IsA("LuaSourceContainer") or d:IsA("Highlight") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanTouch = false
		end
	end
	local hum = model:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	end
end
local function tryPlace(model, x, z, facing)
	if math.abs(z) < 12 then return false, "axe de la chaussee" end
	for _, wx in WINDOWS_X do
		if math.abs(x - wx) <= CORRIDOR and math.abs(z) > 20 then return false, "couloir d'une vitre" end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { TMP_FOLDER }
	local r = workspace:Raycast(Vector3.new(x, 8, z), Vector3.new(0, -16, 0), params)
	if not r or not r.Instance:IsDescendantOf(pilote) or r.Instance:IsDescendantOf(figFolder) then return false, "pas de sol du pilote" end
	if r.Normal.Y < 0.95 or r.Material == Enum.Material.Water or r.Instance.Name:match("^Eau") or r.Instance.Name:match("^Fond_Bassin") then return false, "sol non plat ou eau" end
	local gy = r.Position.Y
	local ovp = OverlapParams.new()
	ovp.FilterType = Enum.RaycastFilterType.Exclude
	ovp.FilterDescendantsInstances = { TMP_FOLDER }
	for _, p in workspace:GetPartBoundsInBox(CFrame.new(x, gy + 2.7, z), Vector3.new(4.4, 5.4, 4.4), ovp) do
		if p.Transparency < 0.95 then
			local lo, hi = yRange(p)
			if hi > gy + 0.4 and lo < gy + 5.4 then return false, "occupe par " .. p:GetFullName() end
		end
	end
	model:PivotTo(CFrame.lookAt(Vector3.new(x, gy, z), Vector3.new(x, gy, z) + facing))
	local low = lowestY(model)
	model:PivotTo(model:GetPivot() + Vector3.new(0, gy - low, 0))
	finalizeFig(model)
	model.Parent = figFolder
	return true, gy
end
local function placeFirst(model, cands, label)
	local why = {}
	for _, c in cands do
		local ok, info = tryPlace(model, c[1], c[2], c[3] or Vector3.xAxis)
		if ok then
			local hrp = model:FindFirstChild("HumanoidRootPart")
			note(("   %s pose a x %.1f, z %.1f (sol y %.2f, pieds a %+.3f du sol), face vers %s, ancre."):format(label, c[1], c[2], info, lowestY(model) - info, tostring(c[3] or Vector3.xAxis)))
			return true
		end
		why[#why + 1] = ("(%.0f, %.0f) %s"):format(c[1], c[2], tostring(info))
	end
	note(("   %s : NON POSE, %d candidat(s) refuse(s) : %s"):format(label, #cands, table.concat(why, " ; ", 1, math.min(5, #why))))
	model:Destroy()
	return false
end
-- candidats pris sur les trajets deja marques (Trajets/Passants), tries du plus proche au plus loin du centre des vitres
local function markerCands(prefixes, centerX)
	local list, seen = {}, {}
	local tr = pilote:FindFirstChild("Trajets")
	local folder = tr and tr:FindFirstChild("Passants")
	if folder then
		for _, m in folder:GetChildren() do
			local pre = m.Name:match("^(Passant_[NS]%d)_%d+$")
			if pre and table.find(prefixes, pre) and m:IsA("BasePart") then
				local x, z = m.Position.X, m.Position.Z
				local key = math.floor(x / 2) .. "_" .. math.floor(z / 2)
				if not seen[key] then
					seen[key] = true
					list[#list + 1] = { x, z, Vector3.new(x < centerX and 1 or -1, 0, 0) }
				end
			end
		end
	end
	table.sort(list, function(a, b) return math.abs(a[1] - centerX) < math.abs(b[1] - centerX) end)
	return list
end

note("[MAP009 05] figurants de la zone 2 :")
local XP = Vector3.xAxis
placeFirst(pir, { { 2735, -30, XP }, { 2722, -30, XP }, { 2745, -32, XP }, { 2700, -30, XP }, { 2690, -34, XP } }, "PROTO_Passant_Pirate")
placeFirst(guard, { { 2878, 30, -XP }, { 2890, 30, -XP }, { 2905, 32, -XP }, { 2870, 34, -XP }, { 2930, 30, -XP } }, "PROTO_Guard_Pirate")
F:Destroy()
-- controles
local nFig, nScript, nHl, nTag, nUnanch = 0, 0, 0, 0, 0
local CollectionService = game:GetService("CollectionService")
for _, m in figFolder:GetChildren() do
	nFig += 1
	for _, d in m:GetDescendants() do
		if d:IsA("LuaSourceContainer") then nScript += 1 end
		if d:IsA("Highlight") then nHl += 1 end
		if d:IsA("BasePart") and not d.Anchored then nUnanch += 1 end
	end
	local hum = m:FindFirstChildOfClass("Humanoid")
	local cf, size = m:GetBoundingBox()
	note(("   %s : hauteur %.2f, Animator %s, dossier Animations %s (%d animation), %d piece(s)."):format(m.Name, size.Y, tostring(hum ~= nil and hum:FindFirstChildOfClass("Animator") ~= nil), tostring(m:FindFirstChild("Animations") ~= nil), m:FindFirstChild("Animations") and #m.Animations:GetChildren() or 0, #m:GetDescendants()))
end
note(("[MAP009 05] fait : %d figurant(s) dans _PROTO_ZONE2_PIRATE_V6/Figurants ; scripts %d, Highlight %d, pieces non ancrees %d (tout doit etre 0 sauf les figurants). Animations du passant pirate : pas encore publiees (ANIM-002)."):format(nFig, nScript, nHl, nUnanch))
pilote:SetAttribute("MAP009_Z2_PNJ", true)
CS:SetWaypoint("map009_05 fin")
return fin()
