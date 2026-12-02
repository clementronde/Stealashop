--!nocheck
-- zone1_retouches.luau — corrections de la zone 1 « le marché » après la relecture du Chef de projet (01/12, accord de
-- Clément), sur Workspace/_PROTO_ZONE1_LONG (200 de long, 240 entre façades), sans toucher à la place des magasins.
-- À lancer après zone1_marche.luau. Relançable : chaque partie refait son propre dossier.
--   1. Chaussée : lignes de voies en tirets, bande centrale hachurée, îlot refuge au passage piéton, plaques d'égout,
--      « SLOW » et « MARKET » peints à l'entrée, un petit chantier (cônes, panneau) au bord. Rien ne dépasse de
--      0,35 stud sauf les cônes et le panneau, au bord d'une voie : la course reste libre.
--   2. Bout de la zone : amorce du port sur 64 studs dans le sens de la course (benchmark du 01/12) : poissonnerie de
--      jonction, langues de sable sur la chaussée côté mer avec quelques pavés isolés, tablier de planches, premier
--      palmier, bornes d'amarrage ; au fond, la mer, un galion et un phare en silhouette, qui annoncent la zone 2.
--   3. Fanions : mâts déplacés au bord du trottoir, à côté des lampadaires, et finis (socle, couleur sombre, pommeau or).
--      Les bulles (FX_Bulles, copiées du pilote d'origine, effet du chef VFX devant les vitrines) flottaient à 30 studs
--      derrière les étals depuis l'élargissement : rangées en sauvegarde.
--   4. Étals variés : poissonnier, fleuriste, fromager, vêtements, bric-à-brac, boulanger, primeur ; auvent, marchandise
--      et ardoise propres à chacun ; une lumière chaude sous chaque auvent (#FFD7A1, portée 14, sans ombre).
--   5. Trottoirs : terre cuite soutenue en dalles alternées au lieu du rose très pâle, bordure claire pour guider la fuite.
-- Sans script, tag ni Highlight. Petit décor sans ombre.
local P = _G.Z1R or {}
local L = workspace[P.NAME or "_PROTO_ZONE1_LONG"]
local OX = L:GetAttribute("OX") or 2400
local LEN = L:GetAttribute("LEN") or 200
local FAC = L:GetAttribute("FACADE") or 120
local X1 = 30 + LEN -- fin de la zone (x de la map)
local function hex(h) return Color3.fromHex(h) end
local STUD_MAT, STUD_VAR = Enum.Material.Plastic, ""
for _, d in workspace.Map:GetDescendants() do
	if d:IsA("BasePart") and d.MaterialVariant ~= "" and d.MaterialVariant:lower():match("stud") then STUD_MAT, STUD_VAR = d.Material, d.MaterialVariant break end
end
local function part(parent, name, size, cf, color, opt)
	opt = opt or {}
	local p = Instance.new(opt.wedge and "WedgePart" or "Part")
	p.Name = name p.Size = size p.CFrame = typeof(cf) == "Vector3" and CFrame.new(cf) or cf p.Color = color
	p.Material = opt.mat or Enum.Material.Plastic
	if opt.studs then p.Material = STUD_MAT p.MaterialVariant = STUD_VAR end
	if opt.shape then p.Shape = opt.shape end
	p.Anchored = true p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth
	p.CastShadow = opt.shadow == true
	p.CanCollide = opt.collide ~= false
	if opt.t then p.Transparency = opt.t end
	p.Parent = parent
	return p
end
local function W(x, y, z) return Vector3.new(OX + x, y, z) end
local function label(p, text, face, color, font, ppu)
	local g = Instance.new("SurfaceGui")
	g.Face = face g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud = ppu or 30 g.MaxDistance = 120 g.LightInfluence = 0.3
	g.Parent = p
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1) t.BackgroundTransparency = 1
	t.Text = text t.TextScaled = true t.TextWrapped = true t.Font = font or Enum.Font.FredokaOne t.TextColor3 = color t.Parent = g
	return t
end
local function folder(name)
	local old = L:FindFirstChild(name) if old then old:Destroy() end
	local f = Instance.new("Folder") f.Name = name f.Parent = L
	return f
end
local report = {}
local ROAD_Y = 0 -- dessus de la chaussée
local WHITE, YEL = hex("f4f1ff"), hex("ffd23f")

-- repères lus dans le pilote
local cross = L.Street_Zone1.Ground:FindFirstChild("PassagePieton")
local cx = 130
if cross then local n, s = 0, 0 for _, p in cross:GetDescendants() do if p:IsA("BasePart") then n += 1 s += p.Position.X end end if n > 0 then cx = s / n - OX end end

-- 1. chaussée ----------------------------------------------------------------------------------------------------------
do
	local R = folder("Chaussee_Marquage")
	-- lignes de voies en tirets (z ±32)
	for _, z in { -32, 32 } do
		for x = 36, X1 - 8, 16 do
			if math.abs(x + 4 - cx) > 8 then part(R, "Tiret", Vector3.new(8, 0.04, 0.6), W(x + 4, ROAD_Y + 0.02, z), WHITE, { mat = Enum.Material.SmoothPlastic, collide = false }) end
		end
	end
	-- bande centrale hachurée : deux lignes et des hachures à 45°
	for _, z in { -4, 4 } do
		for _, seg in { { 40, cx - 8 }, { cx + 8, X1 - 6 } } do
			part(R, "Bande_Centre_Ligne", Vector3.new(seg[2] - seg[1], 0.04, 0.5), W((seg[1] + seg[2]) / 2, ROAD_Y + 0.02, z), WHITE, { mat = Enum.Material.SmoothPlastic, collide = false })
		end
	end
	for x = 44, X1 - 10, 8 do
		if math.abs(x - cx) > 10 then
			part(R, "Hachure", Vector3.new(0.6, 0.03, 9.6), CFrame.new(W(x, ROAD_Y + 0.015, 0)) * CFrame.Angles(0, math.rad(45), 0), WHITE, { mat = Enum.Material.SmoothPlastic, collide = false })
		end
	end
	-- îlot refuge au passage piéton
	part(R, "Ilot", Vector3.new(10, 0.35, 8), W(cx, ROAD_Y + 0.175, 0), hex("9aa0ab"), { studs = true })
	for _, s in { -1, 1 } do
		part(R, "Ilot_Bord", Vector3.new(10.2, 0.4, 0.5), W(cx, ROAD_Y + 0.2, s * 3.9), YEL, { mat = Enum.Material.SmoothPlastic })
		part(R, "Borne", Vector3.new(0.7, 1.6, 0.7), W(cx + s * 4.3, ROAD_Y + 0.35 + 0.8, 0), YEL, { mat = Enum.Material.SmoothPlastic })
		part(R, "Borne_Bande", Vector3.new(0.74, 0.3, 0.74), W(cx + s * 4.3, ROAD_Y + 0.35 + 1.2, 0), hex("1e1e22"), { mat = Enum.Material.SmoothPlastic, collide = false })
	end
	-- plaques d'égout
	for _, m in { { 62, -44 }, { 98, 20 }, { 150, -20 }, { 182, 46 }, { 82, 50 }, { 205, -50 }, { 120, -54 } } do
		part(R, "Plaque", Vector3.new(0.08, 3, 3), CFrame.new(W(m[1], ROAD_Y + 0.04, m[2])) * CFrame.Angles(0, 0, math.rad(90)), hex("3a3f45"), { shape = Enum.PartType.Cylinder, mat = Enum.Material.DiamondPlate, collide = false })
	end
	-- « SLOW » et « MARKET » peints à l'entrée, lisibles en arrivant de la safe zone
	for _, w in { { "SLOW", 18 }, { "MARKET", -18 } } do
		-- texte en travers de la rue, haut du mot vers la sortie (vérifié en capture le 01/12)
		local p = part(R, "Peinture_" .. w[1], Vector3.new(8, 0.03, 16), CFrame.lookAt(W(50, ROAD_Y + 0.015, w[2]), W(50, ROAD_Y + 0.015, w[2] + 1)), WHITE, { collide = false, t = 1 })
		label(p, w[1], Enum.NormalId.Top, WHITE, Enum.Font.GothamBlack, 12)
	end
	-- petit chantier au bord d'une voie : 4 cônes et un panneau autour d'une plaque
	local wx, wz = 182, 52
	for _, o in { { -2.2, -2.2 }, { 2.2, -2.2 }, { -2.2, 2.2 }, { 2.2, 2.2 } } do
		part(R, "Cone", Vector3.new(1.2, 0.2, 1.2), W(wx + o[1], ROAD_Y + 0.1, wz + o[2]), hex("1e1e22"), { mat = Enum.Material.SmoothPlastic, collide = false })
		part(R, "Cone", Vector3.new(1.6, 0.8, 0.8), CFrame.new(W(wx + o[1], ROAD_Y + 0.6, wz + o[2])) * CFrame.Angles(0, 0, math.rad(90)), hex("ff7a1c"), { shape = Enum.PartType.Cylinder, mat = Enum.Material.SmoothPlastic, collide = false })
		part(R, "Cone_Haut", Vector3.new(0.8, 0.5, 0.5), CFrame.new(W(wx + o[1], ROAD_Y + 1.4, wz + o[2])) * CFrame.Angles(0, 0, math.rad(90)), hex("f4f1ff"), { shape = Enum.PartType.Cylinder, mat = Enum.Material.SmoothPlastic, collide = false })
	end
	local sign = part(R, "Panneau_Chantier", Vector3.new(2.6, 2.2, 0.15), W(wx - 4.2, ROAD_Y + 1.6, wz), hex("ffd23f"), { mat = Enum.Material.SmoothPlastic })
	part(R, "Panneau_Chantier_Pied", Vector3.new(0.2, 1.2, 0.2), W(wx - 4.2, ROAD_Y + 0.6, wz), hex("1e1e22"), { collide = false })
	label(sign, "ROAD WORK", Enum.NormalId.Front, hex("1e1e22"), Enum.Font.GothamBlack)
	local n = 0 for _, d in R:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
	table.insert(report, "chaussée : " .. n .. " pièces (passage piéton à x " .. math.floor(cx) .. ")")
end
task.wait()

-- 2. bout de la zone : amorce du port ----------------------------------------------------------------------------------
do
	local R = folder("Amorce_Port")
	local SAND, SAND_D = hex("f3d9a0"), hex("e3c27e")
	local WATER, WATER_D = hex("2ec4d6"), hex("1b9aaa")
	local WOOD, WOOD_D = hex("b07a45"), hex("7a5230")
	-- sol : la chaussée continue (une seule dalle), le trottoir sud continue en pavés, le nord devient sable puis quai
	-- la chaussée continue déjà (FondEtRessaut/Sol_Suite) ; son trottoir nord gris est rangé pour laisser la place à la mer
	for _, d in L.FondEtRessaut:GetDescendants() do
		if d:IsA("BasePart") and d.Name == "Sol_Trottoir" and d.Position.Z > 0 then
			local MB = game.ServerStorage.MapBackups
			local f = MB:FindFirstChild("2026-12-01_zone1_retouches") or Instance.new("Folder")
			f.Name = "2026-12-01_zone1_retouches" f.Parent = MB
			d:SetAttribute("_Parent", d.Parent:GetFullName()) d.Parent = f
		end
	end
	part(R, "Trottoir_Sud_Suite", Vector3.new(60, 0.48, FAC - 65.3), W(X1 + 30, 0.24, -(65.3 + (FAC - 65.3) / 2)), hex("a8673f"), { studs = true })
	part(R, "Plage_Sud", Vector3.new(140, 0.5, FAC - 64), W(X1 + 130, 0.25, -(64 + (FAC - 64) / 2)), SAND, { studs = true })
	part(R, "Plage_Sud_Fond", Vector3.new(200, 0.5, 180), W(X1 + 100, 0.24, -(FAC + 90)), SAND, { studs = true })
	-- 0..20 : poissonnerie de jonction (sud, sur le trottoir), caisses et bornes
	do
		local m = Instance.new("Model") m.Name = "Poissonnerie"
		local x0, z0 = X1 + 10, -(FAC - 14)
		part(m, "Mur", Vector3.new(14, 9, 9), W(x0, 0.48 + 4.5, z0 - 2), hex("e8eef5"), { studs = true, shadow = true })
		part(m, "Toit", Vector3.new(15.5, 0.8, 10.5), W(x0, 0.48 + 9.4, z0 - 2), hex("2f6fa3"), { studs = true, shadow = true })
		for i = 1, 6 do
			part(m, "Auvent", Vector3.new(14.4 / 6, 0.12, 3.6), CFrame.new(W(x0 - 7.2 + (i - 0.5) * 2.4, 0.48 + 7.6, z0 + 3.6)) * CFrame.Angles(math.rad(18), 0, 0), i % 2 == 0 and hex("f7f7f2") or hex("2f6fa3"), { mat = Enum.Material.Fabric, collide = false })
		end
		part(m, "Etal_Glace", Vector3.new(12, 3, 3), W(x0, 0.48 + 1.5, z0 + 3.4), hex("dfe8ee"), { mat = Enum.Material.SmoothPlastic })
		part(m, "Glace", Vector3.new(11.6, 0.3, 2.6), W(x0, 0.48 + 3.15, z0 + 3.4), hex("f7fbff"), { mat = Enum.Material.Ice })
		for i = 0, 5 do
			local fx = x0 - 5 + i * 2
			part(m, "Poisson", Vector3.new(1.7, 0.35, 0.6), CFrame.new(W(fx, 0.48 + 3.5, z0 + 3.2 + (i % 2) * 0.5)) * CFrame.Angles(0, math.rad(i % 2 == 0 and 12 or -10), 0), i % 3 == 0 and hex("e8936a") or hex("8fa3b8"), { mat = Enum.Material.SmoothPlastic, collide = false })
		end
		local sign = part(m, "Enseigne", Vector3.new(10, 2.2, 0.4), W(x0, 0.48 + 11.2, z0 + 2.6), hex("1b9aaa"), { mat = Enum.Material.SmoothPlastic })
		label(sign, "FISH MARKET", Enum.NormalId.Back, hex("ffffff"))
		for i = 0, 2 do part(m, "Caisse", Vector3.new(2.4, 1.4, 2.4), CFrame.new(W(x0 + 9 + i * 0.4, 0.48 + 0.7 + i * 1.4, z0 + 2)) * CFrame.Angles(0, math.rad(i * 14), 0), hex("c98a4b"), { mat = Enum.Material.WoodPlanks }) end
		m.Parent = R
	end
	-- 20..44 : trois langues de sable sur la chaussée côté mer (nord), dalles isolées dans le sable du trottoir
	for i, t in ipairs({ { X1 + 24, 30, 14 }, { X1 + 32, 42, 10 }, { X1 + 40, 24, 16 } }) do
		local depth = 64 - t[2]
		part(R, "Langue_Sable", Vector3.new(t[3], 0.12 + i * 0.03, depth), CFrame.new(W(t[1], ROAD_Y + 0.06 + i * 0.015, t[2] + depth / 2)) * CFrame.Angles(0, math.rad(i * 9 - 18), 0), i % 2 == 0 and SAND_D or SAND, { studs = true, collide = false })
	end
	part(R, "Trottoir_Nord_Sable", Vector3.new(44, 0.5, FAC - 65.3), W(X1 + 22, 0.25 + 0.04, 65.3 + (FAC - 65.3) / 2), SAND, { studs = true })
	for i, d in ipairs({ { 6, 72 }, { 11, 88 }, { 16, 76 }, { 3, 101 }, { 19, 95 }, { 26, 110 } }) do
		part(R, "Dalle_Isolee", Vector3.new(3.6, 0.2, 3.6), CFrame.new(W(X1 + d[1], 0.62 + i * 0.005, d[2])) * CFrame.Angles(0, math.rad(i * 23), 0), hex("c4906e"), { studs = true })
	end
	-- 44..64 : tablier de planches qui prolonge le trottoir nord, premier palmier, bornes d'amarrage
	part(R, "Quai_Planches", Vector3.new(26, 0.6, FAC - 65.3), W(X1 + 57, 0.3, 65.3 + (FAC - 65.3) / 2), WOOD, { mat = Enum.Material.WoodPlanks })
	for i = 0, 5 do part(R, "Quai_Joint", Vector3.new(0.3, 0.62, FAC - 65.3), W(X1 + 46 + i * 4.4, 0.31, 65.3 + (FAC - 65.3) / 2), WOOD_D, { mat = Enum.Material.WoodPlanks, collide = false }) end
	for i = 0, 2 do
		part(R, "Borne_Amarrage", Vector3.new(1.4, 2, 1.4), CFrame.new(W(X1 + 48 + i * 8, 0.6 + 1, FAC - 2)) * CFrame.Angles(0, 0, math.rad(90)), hex("2b2f33"), { shape = Enum.PartType.Cylinder, mat = Enum.Material.Metal, shadow = true })
	end
	local palm
	for _, d in workspace.Map:GetDescendants() do if d:IsA("Model") and d.Name:match("^Palm") and not d.Name:match("Roof") then palm = d break end end
	local function palmAt(x, z, rot)
		if not palm then return end
		local c = palm:Clone()
		for _, d in c:GetDescendants() do if d:IsA("LuaSourceContainer") then d:Destroy() else for _, t in d:GetTags() do d:RemoveTag(t) end end end
		local cf, s = c:GetBoundingBox()
		local off = cf:ToObjectSpace(c:GetPivot())
		c:PivotTo(CFrame.new(W(x, 0.5 + s.Y / 2, z)) * CFrame.Angles(0, math.rad(rot), 0) * off)
		c.Name = "Palmier" c.Parent = R
	end
	palmAt(X1 + 52, 100, 30)
	palmAt(X1 + 62, -96, 140)
	palmAt(X1 + 110, -100, 250)
	-- au fond : la mer côté nord, un galion et un phare en silhouette (repères de loin de la zone 2)
	part(R, "Mer", Vector3.new(360, 1, 420), W(X1 + 220, -0.7, 64 + 210), WATER, { mat = Enum.Material.SmoothPlastic })
	part(R, "Mer_Large", Vector3.new(400, 1, 600), W(X1 + 330, -0.75, 0), WATER_D, { mat = Enum.Material.SmoothPlastic })
	part(R, "Ecume", Vector3.new(80, 0.1, 1.2), W(X1 + 104, -0.15, 64.8), hex("ffffff"), { mat = Enum.Material.SmoothPlastic, collide = false })
	do
		local m = Instance.new("Model") m.Name = "Galion_Silhouette"
		local base = CFrame.new(W(X1 + 130, 0, FAC + 60)) * CFrame.Angles(0, math.rad(-20), 0)
		local function p(n, size, off, col, opt) return part(m, n, size, base * off, col, opt or { studs = true, shadow = true }) end
		p("Coque", Vector3.new(56, 12, 16), CFrame.new(0, 4, 0), hex("6b3f22"))
		p("Coque_Bande", Vector3.new(56.4, 1.6, 16.4), CFrame.new(0, 8.6, 0), hex("d8342c"))
		p("Coque_Or", Vector3.new(56.6, 0.6, 16.6), CFrame.new(0, 9.7, 0), hex("f5b82e"), { mat = Enum.Material.SmoothPlastic, shadow = false })
		p("Chateau_Arriere", Vector3.new(14, 8, 15), CFrame.new(-20, 14, 0), hex("7a4a2a"))
		p("Proue", Vector3.new(10, 6, 8), CFrame.new(31, 7, 0), hex("6b3f22"), { wedge = true, studs = true, shadow = true })
		for i, mx in ipairs({ -6, 12 }) do
			local h = i == 1 and 40 or 34
			p("Mat", Vector3.new(1.4, h, 1.4), CFrame.new(mx, 10 + h / 2, 0), hex("5a3a24"))
			for k, sw in ipairs({ 22, 18 }) do
				local sy = 10 + h * (k == 1 and 0.45 or 0.78)
				for st = 0, 3 do
					p("Voile", Vector3.new(sw / 4, h * 0.26, 0.4), CFrame.new(mx - sw / 2 + (st + 0.5) * sw / 4, sy, 0.8), st % 2 == 0 and hex("f4ebd0") or hex("d8342c"), { mat = Enum.Material.Fabric, shadow = false })
				end
			end
		end
		p("Pavillon", Vector3.new(5, 3, 0.2), CFrame.new(-3.5, 10 + 40 + 1.5, 0), hex("1e1e22"), { mat = Enum.Material.Fabric, shadow = false })
		m.Parent = R
	end
	do
		local m = Instance.new("Model") m.Name = "Phare_Silhouette"
		local x, z = X1 + 170, -(FAC + 40)
		part(m, "Socle", Vector3.new(16, 4, 16), W(x, 2.5, z), hex("c9c2b2"), { studs = true, shadow = true })
		for k = 0, 5 do
			part(m, "Tour", Vector3.new(8, 10 - k * 0.5, 10 - k * 0.5), CFrame.new(W(x, 4.5 + 4 + k * 8, z)) * CFrame.Angles(0, 0, math.rad(90)), k % 2 == 0 and hex("f4f1ff") or hex("d8342c"), { shape = Enum.PartType.Cylinder, studs = true, shadow = true })
		end
		part(m, "Lanterne", Vector3.new(4, 5, 5), CFrame.new(W(x, 4.5 + 48 + 2, z)) * CFrame.Angles(0, 0, math.rad(90)), hex("fff2b0"), { shape = Enum.PartType.Cylinder, mat = Enum.Material.Neon })
		part(m, "Chapeau", Vector3.new(1.5, 7, 7), CFrame.new(W(x, 4.5 + 48 + 4.8, z)) * CFrame.Angles(0, 0, math.rad(90)), hex("1e1e22"), { shape = Enum.PartType.Cylinder, mat = Enum.Material.SmoothPlastic })
		m.Parent = R
	end
	local n = 0 for _, d in R:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
	table.insert(report, "amorce du port : " .. n .. " pièces")
end
task.wait()

-- 3. fanions finis, bulles rangées ---------------------------------------------------------------------------------------
do
	local M = L:FindFirstChild("Marche")
	local F = M and M:FindFirstChild("Fanions")
	if F then F:Destroy() end
	local m = Instance.new("Model") m.Name = "Fanions"
	local COLS = { hex("e8443a"), hex("ffd23f"), hex("2f6fa3"), hex("3fae49"), hex("ff6fa8"), hex("f7f7f2") }
	local POLE, GOLD = hex("2b4a3a"), hex("f5b82e")
	local lamps = {}
	for _, d in L:GetDescendants() do if d:IsA("Model") and d.Name:match("^Lamp") then table.insert(lamps, d:GetPivot().Position.X - OX) end end
	for _, x0 in { 55, 205 } do -- 95 et 165 passaient devant les vitres (règle de Clément du 01/12 : rien devant la vitre)
		local x = x0
		for _, lx in lamps do if math.abs(lx - x) < 3 then x = lx - 3.2 end end
		local zp, h = 66.9, 16.5
		part(m, "Corde", Vector3.new(0.12, 0.12, 2 * zp), W(x, h, 0), hex("3a3a3a"), { mat = Enum.Material.SmoothPlastic, collide = false })
		local k = 0
		for z = -zp + 3, zp - 3, 4 do
			k += 1
			part(m, "Fanion", Vector3.new(0.08, 1.6, 1.6), CFrame.new(W(x, h - 0.8, z)) * CFrame.Angles(math.rad(180), 0, 0), COLS[(k - 1) % #COLS + 1], { wedge = true, mat = Enum.Material.Fabric, collide = false })
		end
		for _, s in { -1, 1 } do
			part(m, "Mat_Socle", Vector3.new(1.4, 1, 1.4), W(x, 0.48 + 0.5, s * zp), POLE, { mat = Enum.Material.SmoothPlastic })
			part(m, "Mat_Fanions", Vector3.new(0.5, h + 0.4, 0.5), W(x, 0.48 + (h + 0.4) / 2, s * zp), POLE, { mat = Enum.Material.SmoothPlastic })
			part(m, "Mat_Pommeau", Vector3.new(0.9, 0.9, 0.9), W(x, 0.48 + h + 0.85, s * zp), GOLD, { shape = Enum.PartType.Ball, mat = Enum.Material.SmoothPlastic, collide = false })
		end
	end
	m.Parent = M or L
	local B = L:FindFirstChild("FX_Bulles")
	if B then
		local MB = game.ServerStorage.MapBackups
		local f = MB:FindFirstChild("2026-12-01_zone1_bulles") or Instance.new("Folder")
		f.Name = "2026-12-01_zone1_bulles" f:SetAttribute("Note", "FX_Bulles du pilote _PROTO_ZONE1_LONG (copie de l'effet du chef VFX devant les vitrines) : après l'élargissement, elles flottaient à 30 studs derrière les étals.") f.Parent = MB
		B.Parent = f
		table.insert(report, "bulles rangées dans MapBackups/2026-12-01_zone1_bulles")
	end
end

-- 4. étals variés et lumière sous les auvents ----------------------------------------------------------------------------
do
	local M = L.Marche
	local TYPES = {
		{ key = "FISH", sign = "FRESH FISH", awn = hex("2f6fa3") },
		{ key = "FLOWERS", sign = "FLOWERS", awn = hex("3fae49") },
		{ key = "CHEESE", sign = "CHEESE", awn = hex("e8b53a") },
		{ key = "CLOTHES", sign = "T-SHIRTS $5", awn = hex("8e5cd6") },
		{ key = "BRIC", sign = "SECOND HAND", awn = hex("ff9f1c") },
		{ key = "BREAD", sign = "FRESH BREAD", awn = hex("e8443a") },
		{ key = "FRUIT", sign = "APPLES $1", awn = hex("d8342c") },
		{ key = "VEG", sign = "FRESH VEG", awn = hex("2b8a3e") },
	}
	local list = {}
	for _, s in M:GetChildren() do if s.Name:match("^Etal_") and s:FindFirstChild("Table") then table.insert(list, s) end end
	table.sort(list, function(a, b) local A, B = a.Table.Position, b.Table.Position if A.Z * B.Z < 0 then return A.Z > B.Z end return A.X < B.X end)
	local lights = 0
	for i, s in ipairs(list) do
		local T = TYPES[(i - 1) % #TYPES + 1]
		local tb = s.Table
		local side = tb.Position.Z > 0 and 1 or -1
		local top = tb.Position.Y + tb.Size.Y / 2
		local cx, cz = tb.Position.X, tb.Position.Z + side * 0.2
		for _, d in s:GetChildren() do if d.Name == "Cagette" or d.Name == "Fruit" or d.Name == "Marchandise" or d.Name:match("^Bien_") then d:Destroy() end end
		for _, d in s:GetChildren() do if d.Name == "Store" and d.Color ~= hex("f7f7f2") then d.Color = T.awn end end
		local t = s:FindFirstChild("Ardoise") and s.Ardoise:FindFirstChildWhichIsA("SurfaceGui")
		t = t and t:FindFirstChildWhichIsA("TextLabel")
		if t then t.Text = T.sign end
		local function g(n, size, off, col, opt) return part(s, "Bien_" .. n, size, CFrame.new(cx, top, cz) * off, col, opt or { mat = Enum.Material.SmoothPlastic, collide = false }) end
		if T.key == "FISH" then
			g("Glace", Vector3.new(7.4, 0.35, 3), CFrame.new(0, 0.18, 0), hex("f7fbff"), { mat = Enum.Material.Ice, collide = false })
			for k = 0, 5 do g("Poisson", Vector3.new(1.6, 0.35, 0.55), CFrame.new(-3 + k * 1.2, 0.5, (k % 2 - 0.5) * 0.9) * CFrame.Angles(0, math.rad(k % 2 == 0 and 15 or -12), 0), k % 3 == 0 and hex("e8936a") or hex("8fa3b8")) end
			for k = 0, 1 do g("Citron", Vector3.new(0.6, 0.6, 0.6), CFrame.new(2.8 - k * 0.7, 0.55, 1), hex("ffe14a"), { shape = Enum.PartType.Ball, mat = Enum.Material.SmoothPlastic, collide = false }) end
		elseif T.key == "FLOWERS" then
			local cols = { hex("ff4f8b"), hex("ffd23f"), hex("e8443a"), hex("ffffff") }
			for k = -1, 1 do
				g("Seau", Vector3.new(1.3, 1.5, 1.5), CFrame.new(k * 2.5, 0.65, 0) * CFrame.Angles(0, 0, math.rad(90)), hex("9aa0ab"), { shape = Enum.PartType.Cylinder, mat = Enum.Material.Metal, collide = false })
				g("Tiges", Vector3.new(0.8, 1.2, 0.8), CFrame.new(k * 2.5, 1.9, 0), hex("3fae49"))
				for f = 0, 2 do g("Fleur", Vector3.new(0.7, 0.7, 0.7), CFrame.new(k * 2.5 + (f - 1) * 0.4, 2.7 + (f % 2) * 0.3, (f - 1) * 0.3), cols[(k + f + 2) % #cols + 1], { shape = Enum.PartType.Ball, mat = Enum.Material.SmoothPlastic, collide = false }) end
			end
		elseif T.key == "CHEESE" then
			for k = -1, 1 do g("Meule", Vector3.new(0.8, 1.8, 1.8), CFrame.new(k * 2.4, 0.4, 0.3) * CFrame.Angles(0, 0, math.rad(90)), hex("f2c14e"), { shape = Enum.PartType.Cylinder, mat = Enum.Material.SmoothPlastic, collide = false }) end
			for k = 0, 1 do g("Part_Fromage", Vector3.new(1, 0.7, 1.4), CFrame.new(-1.2 + k * 2.4, 0.35, -1), hex("ffe08a"), { wedge = true, mat = Enum.Material.SmoothPlastic, collide = false }) end
		elseif T.key == "CLOTHES" then
			g("Tringle", Vector3.new(7, 0.15, 0.15), CFrame.new(0, 3.2, 0), hex("2b2f33"))
			for _, dx in { -3.4, 3.4 } do g("Tringle_Pied", Vector3.new(0.15, 3.2, 0.15), CFrame.new(dx, 1.6, 0), hex("2b2f33")) end
			local cols = { hex("e8443a"), hex("2f6fa3"), hex("ffd23f"), hex("3fae49"), hex("ff6fa8") }
			for k = 0, 4 do g("Tshirt", Vector3.new(1.2, 1.5, 0.12), CFrame.new(-2.6 + k * 1.3, 2.3, 0), cols[k + 1], { mat = Enum.Material.Fabric, collide = false }) end
			g("Pile", Vector3.new(2, 0.6, 1.4), CFrame.new(0, 0.3, -1), hex("cdb8ee"), { mat = Enum.Material.Fabric, collide = false })
		elseif T.key == "BRIC" then
			g("Lampe_Pied", Vector3.new(0.3, 1.6, 0.3), CFrame.new(-2.8, 0.8, 0), hex("c9a86a"))
			g("Lampe_Abat", Vector3.new(1.2, 1.6, 1.6), CFrame.new(-2.8, 1.9, 0) * CFrame.Angles(0, 0, math.rad(90)), hex("f2deb0"), { shape = Enum.PartType.Cylinder, mat = Enum.Material.Fabric, collide = false })
			for k = 0, 2 do g("Livre", Vector3.new(1.6, 0.35, 1.1), CFrame.new(-0.8, 0.18 + k * 0.36, 0) * CFrame.Angles(0, math.rad(k * 9), 0), ({ hex("8e3b2a"), hex("2f6fa3"), hex("3f9a76") })[k + 1]) end
			g("Vase", Vector3.new(1.4, 0.9, 0.9), CFrame.new(1, 0.7, 0) * CFrame.Angles(0, 0, math.rad(90)), hex("1b9aaa"), { shape = Enum.PartType.Cylinder, mat = Enum.Material.SmoothPlastic, collide = false })
			g("Pendule", Vector3.new(0.3, 1.4, 1.4), CFrame.new(2.6, 0.75, 0) * CFrame.Angles(0, math.rad(90), 0), hex("f5b82e"), { shape = Enum.PartType.Cylinder, mat = Enum.Material.SmoothPlastic, collide = false })
			g("Radio", Vector3.new(1.4, 0.9, 0.8), CFrame.new(1.2, 0.45, -1), hex("6b4a2e"))
		elseif T.key == "BREAD" then
			g("Corbeille", Vector3.new(6, 0.5, 2.4), CFrame.new(0, 0.25, 0), hex("c98a4b"), { mat = Enum.Material.WoodPlanks, collide = false })
			for k = 0, 4 do g("Baguette", Vector3.new(2.6, 0.35, 0.35), CFrame.new(-2.2 + k * 1.1, 0.7, -0.5) * CFrame.Angles(0, math.rad(70 + k * 4), 0), hex("d9a05b")) end
			for k = 0, 2 do g("Miche", Vector3.new(1.2, 1.2, 1.2), CFrame.new(-1.5 + k * 1.5, 0.8, 0.6), hex("c58a4a"), { shape = Enum.PartType.Ball, mat = Enum.Material.SmoothPlastic, collide = false }) end
		else
			local col = T.key == "FRUIT" and hex("e8443a") or hex("3fae49")
			for k = -1, 1 do
				g("Cagette", Vector3.new(2.3, 0.7, 2.4), CFrame.new(k * 2.6, 0.35, 0), hex("c98a4b"), { mat = Enum.Material.WoodPlanks, collide = false })
				local c2 = (k == 0) and (T.key == "FRUIT" and hex("ff9f1c") or hex("e8443a")) or col
				for a = -1, 1, 2 do for b = -1, 1, 2 do g("Fruit", Vector3.new(0.8, 0.8, 0.8), CFrame.new(k * 2.6 + a * 0.5, 1.05, b * 0.5), c2, { shape = Enum.PartType.Ball, mat = Enum.Material.SmoothPlastic, collide = false }) end end
			end
		end
		-- lumière chaude sous l'auvent
		local st = s:FindFirstChild("Store")
		if st then
			local mid = nil
			for _, d in s:GetChildren() do if d.Name == "Store" and (not mid or math.abs(d.Position.X - cx) < math.abs(mid.Position.X - cx)) then mid = d end end
			local l = Instance.new("SurfaceLight") l.Face = Enum.NormalId.Bottom l.Color = hex("ffd7a1") l.Range = 14 l.Brightness = 1.2 l.Angle = 100 l.Shadows = false l.Parent = mid
			lights += 1
		end
	end
	table.insert(report, string.format("étals variés : %d (8 commerces), %d lumières sous les auvents", #list, lights))
end
task.wait()

-- 5. trottoirs plus soutenus ---------------------------------------------------------------------------------------------
do
	local A, B, KERB = hex("a8673f"), hex("98593a"), hex("efe6da") -- c4906e restait trop rose (01/12)
	local n = 0
	for _, p in L.Street_Zone1.Ground:GetChildren() do
		if p:IsA("BasePart") then
			if p.Name:match("^Pavement_") then
				local i = tonumber(p.Name:match("(%d+)")) or 0
				p.Color = (i % 2 == 0) and A or B
				p.Material = STUD_MAT p.MaterialVariant = STUD_VAR
				n += 1
			elseif p.Name:match("^Kerb") then p.Color = KERB n += 1 end
		end
	end
	for _, p in L.Sol_Greybox:GetDescendants() do if p:IsA("BasePart") and p.Name:match("^Side_") then p.Color = B n += 1 end end
	local sq = L:FindFirstChild("Decor_Allonge") and L.Decor_Allonge:FindFirstChild("Square_N")
	if sq and sq:FindFirstChild("Dalles") then sq.Dalles.Color = A n += 1 end
	if L:FindFirstChild("Sol_Hub_Repere") then for _, p in L.Sol_Hub_Repere:GetChildren() do if p.Name:match("Side") then p.Color = B n += 1 end end end
	for _, p in L.FondEtRessaut:GetDescendants() do if p:IsA("BasePart") and p.Name:match("Trottoir") then p.Color = A n += 1 end end
	table.insert(report, "trottoirs recolorés : " .. n .. " pièces (terre cuite c4906e / b8825f, bordure efe6da)")
end

local total = 0 for _, d in L:GetDescendants() do if d:IsA("BasePart") then total += 1 end end
table.insert(report, "pilote : " .. total .. " pièces")
return table.concat(report, "\n")
