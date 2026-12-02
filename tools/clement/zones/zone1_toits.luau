--!nocheck
-- zone1_toits.luau — demande de Clément du 01/12 (soir) sur _PROTO_ZONE1_LONG, après zone1_vitrines.luau :
-- « enlever l'effet vide au-dessus des boutiques : augmenter le toit au niveau du sol des appartements et allonger
-- les appartements ; retirer une rangée de stands ».
--   1. Toit des deux magasins monté au sol des maisons (TOP, lu sur la façade) : murs de côté et du fond prolongés,
--      nouvelle dalle de toit ; l'intérieur et son plafond ne bougent pas (Bounds inchangé).
--   2. Chaque maison au-dessus du magasin est prolongée vers l'arrière jusqu'au fond du magasin : volume de sa couleur,
--      2 studs plus bas que sa façade, fenêtres sur les faces vues (fond, et côtés des maisons d'angle), rebord de toit.
--      Les blocs de clim de l'ancien toit montent sur les nouveaux toits.
--   3. Château d'eau : sa cuve reste à sa hauteur ; ses pieds partent du toit de la maison où il se pose (pièces
--      plus basses rangées).
--   4. La rangée d'étals la plus proche des vitrines (Etal_R2_*) est rangée : la vitrine se voit mieux.
-- Pièces retirées : ServerStorage/MapBackups/2026-12-01_zone1_toits. Sans script, tag ni Highlight.
local L = workspace._PROTO_ZONE1_LONG
if L:GetAttribute("TOITS") then return "déjà fait" end
local OX = L:GetAttribute("OX") or 2400
local function hex(h) return Color3.fromHex(h) end
local MB = game.ServerStorage.MapBackups
local BK = MB:FindFirstChild("2026-12-01_zone1_toits") or Instance.new("Folder")
BK.Name = "2026-12-01_zone1_toits" BK.Parent = MB
local function stash(i) i:SetAttribute("_Parent", i.Parent:GetFullName()) i.Parent = BK end
local STUD_MAT, STUD_VAR = Enum.Material.Plastic, ""
for _, d in workspace.Map:GetDescendants() do
	if d:IsA("BasePart") and d.MaterialVariant ~= "" and d.MaterialVariant:lower():match("stud") then STUD_MAT, STUD_VAR = d.Material, d.MaterialVariant break end
end
local function blk(parent, name, x0, x1, y0, y1, z0, z1, col, mat, var)
	local p = Instance.new("Part") p.Name = name p.Anchored = true
	p.Size = Vector3.new(math.abs(x1 - x0), math.abs(y1 - y0), math.abs(z1 - z0))
	p.CFrame = CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)
	p.Color = col p.Material = mat or STUD_MAT p.MaterialVariant = var or (mat and "" or STUD_VAR)
	p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end
local report = {}
local WIN, FRAME = hex("27304a"), hex("f4efe6")

for _, spec in { { "PROTO_Z1_Superette", "CoqueNord" }, { "PROTO_Z1_Kiosque", "CoqueSud" } } do
	local S, C = L[spec[1]], L[spec[2]]
	local b = S.Bounds
	local zs = (S.Window.Position - b.Position).Z > 0 and 1 or -1 -- vers la rue
	local fx0, fx1 = b.Position.X - b.Size.X / 2, b.Position.X + b.Size.X / 2
	-- emprise du magasin : murs de côté et du fond
	local sw = S.Facade:FindFirstChild("SideWall_L")
	local swR = S.Facade:FindFirstChild("SideWall_R")
	if sw.Position.X > swR.Position.X then sw, swR = swR, sw end -- le Kiosque est en miroir
	local bw = S.Facade:FindFirstChild("BackWall")
	local X0, X1 = sw.Position.X - sw.Size.X / 2, swR.Position.X + swR.Size.X / 2
	local zFront = sw.Position.Z + zs * sw.Size.Z / 2 -- côté rue des murs de côté
	local zBack = bw.Position.Z - zs * bw.Size.Z / 2 -- dos du mur du fond (dehors)
	local TOP = S.Vitrine_Agrandie.Bandeau_Enseigne.Position.Y + S.Vitrine_Agrandie.Bandeau_Enseigne.Size.Y / 2
	local wallCol = sw.Color
	local M = Instance.new("Model") M.Name = "Volume_Toit" M.Parent = S
	-- 1. murs prolongés et dalle
	local y0 = 24
	blk(M, "Mur_Haut_L", X0, sw.Position.X + sw.Size.X / 2, y0, TOP, zFront, zBack, wallCol)
	blk(M, "Mur_Haut_R", swR.Position.X - swR.Size.X / 2, X1, y0, TOP, zFront, zBack, wallCol)
	blk(M, "Mur_Haut_Fond", X0, X1, y0, TOP, bw.Position.Z - bw.Size.Z / 2, bw.Position.Z + bw.Size.Z / 2, wallCol)
	blk(M, "Toit_Dalle", X0, X1, TOP - 1.2, TOP, zFront, zBack, hex("9aa3ae"))
	for _, n in { "Parapet_B", "Parapet_L", "Parapet_R" } do local p = S.Roof:FindFirstChild(n) if p then stash(p) end end
	-- bandeau rouge du haut des murs, comme les TopBand d'origine
	local band = S.Facade:FindFirstChild("TopBand_L")
	if band then
		blk(M, "Bandeau_Haut_L", X0 - 0.3, X0, TOP - 2.6, TOP - 1, zFront, zBack, band.Color)
		blk(M, "Bandeau_Haut_R", X1, X1 + 0.3, TOP - 2.6, TOP - 1, zFront, zBack, band.Color)
		blk(M, "Bandeau_Haut_Fond", X0 - 0.3, X1 + 0.3, TOP - 2.6, TOP - 1, zBack, zBack + zs * -0.3, band.Color)
	end
	-- 2. maisons prolongées
	local houses = {}
	for _, m in C:GetChildren() do
		if m:IsA("Model") and not m.Name:match("^Voisin") and not m.Name:match("^Piliers") then
			local cf, sz = m:GetBoundingBox()
			if cf.Position.X - sz.X / 2 > X0 - 6 and cf.Position.X + sz.X / 2 < X1 + 6 then table.insert(houses, m) end
		end
	end
	table.sort(houses, function(a, c) return a:GetBoundingBox().Position.X < c:GetBoundingBox().Position.X end)
	local nWin = 0
	local roofs = {}
	for i, m in ipairs(houses) do
		local cf, sz = m:GetBoundingBox()
		local hx0, hx1 = math.max(cf.Position.X - sz.X / 2, X0), math.min(cf.Position.X + sz.X / 2, X1)
		-- corps de la maison : la plus grosse pièce
		local big, bv = nil, 0
		for _, p in m:GetDescendants() do if p:IsA("BasePart") then local v = p.Size.X * p.Size.Y * p.Size.Z if v > bv then big, bv = p, v end end end
		local bodyTop = big.Position.Y + big.Size.Y / 2
		local hTop = bodyTop - 2
		local hBack = cf.Position.Z - zs * sz.Z / 2 -- dos de la maison
		local E = Instance.new("Model") E.Name = "Prolongement_" .. m.Name E.Parent = M
		local eb = blk(E, "Corps", hx0 + 0.15, hx1 - 0.15, TOP, hTop, hBack + zs * 0.4, zBack + zs * 0.15, big.Color, big.Material, big.MaterialVariant)
		blk(E, "Rebord", hx0, hx1, hTop, hTop + 0.8, hBack + zs * 0.4, zBack - zs * 0.15, hex("e9e4da"), Enum.Material.SmoothPlastic)
		table.insert(roofs, { x0 = hx0, x1 = hx1, y = hTop + 0.8, z0 = hBack, z1 = zBack })
		-- fenêtres : fond, et côté extérieur des maisons d'angle
		local function winRow(face)
			for y = TOP + 4, hTop - 5, 8.6 do
				if face == "back" then
					local n = math.max(1, math.floor((hx1 - hx0) / 7))
					for k = 1, n do
						local x = hx0 + (k - 0.5) * (hx1 - hx0) / n
						local zf = zBack + zs * 0.15
						blk(E, "Fenetre_Cadre", x - 2, x + 2, y, y + 5.2, zf, zf - zs * 0.2, FRAME, Enum.Material.SmoothPlastic).CastShadow = false
						blk(E, "Fenetre", x - 1.6, x + 1.6, y + 0.4, y + 4.8, zf - zs * 0.2, zf - zs * 0.3, WIN, Enum.Material.SmoothPlastic).CastShadow = false
						nWin += 2
					end
				else
					local xf = face == "L" and hx0 + 0.15 or hx1 - 0.15
					local dir = face == "L" and -1 or 1
					local z0, z1 = hBack - zs * 6, zBack + zs * 4
					local n = math.max(1, math.floor(math.abs(z1 - z0) / 10))
					for k = 1, n do
						local z = z0 + (z1 - z0) * (k - 0.5) / n
						blk(E, "Fenetre_Cadre", xf, xf + dir * 0.2, y, y + 5.2, z - 2, z + 2, FRAME, Enum.Material.SmoothPlastic).CastShadow = false
						blk(E, "Fenetre", xf + dir * 0.2, xf + dir * 0.3, y + 0.4, y + 4.8, z - 1.6, z + 1.6, WIN, Enum.Material.SmoothPlastic).CastShadow = false
						nWin += 2
					end
				end
			end
		end
		winRow("back")
		if i == 1 then winRow("L") end
		if i == #houses then winRow("R") end
	end
	-- blocs de clim de l'ancien toit sur les nouveaux toits
	local moved = 0
	for _, p in S.Roof:GetChildren() do
		if p:IsA("BasePart") and p.Name:match("^AC_") then
			for _, r in roofs do
				local zl, zh = math.min(r.z0, r.z1), math.max(r.z0, r.z1)
				if p.Position.X > r.x0 + 2 and p.Position.X < r.x1 - 2 and p.Position.Z > zl and p.Position.Z < zh then
					p.CFrame = p.CFrame + Vector3.new(0, r.y - 25.2, 0) moved += 1 break
				end
			end
		end
	end
	-- 3. château d'eau (nord seulement)
	if spec[2] == "CoqueNord" and L:FindFirstChild("ChateauDEau") then
		local T = L.ChateauDEau
		local cuve = T:FindFirstChild("Cuve")
		local cx = cuve.Position.X
		local base = TOP
		for _, r in roofs do if cx >= r.x0 and cx <= r.x1 then base = r.y end end
		local cut, cutN = cuve.Position.Y - cuve.Size.Y / 2, 0
		for _, p in T:GetChildren() do
			if p:IsA("BasePart") then
				local py0, py1 = p.Position.Y - p.Size.Y / 2, p.Position.Y + p.Size.Y / 2
				if p.Name:match("^Pied") then
					p.Size = Vector3.new(p.Size.X, py1 - base, p.Size.Z)
					p.CFrame = CFrame.new(p.Position.X, (base + py1) / 2, p.Position.Z) * (p.CFrame - p.CFrame.Position)
				elseif py1 < base + 0.5 then stash(p) cutN += 1 end
			end
		end
		table.insert(report, string.format("château d'eau : pieds depuis %.1f (cuve à %.1f), %d pièces rangées", base, cut, cutN))
	end
	table.insert(report, string.format("%s : toit à %.1f, %d maisons prolongées jusqu'au fond (z %.0f), %d fenêtres, %d clims montées", spec[1], TOP, #houses, zBack, nWin / 2, moved))
end
-- 4. une rangée d'étals en moins
local n = 0
for _, s in L.Marche:GetChildren() do if s.Name:match("^Etal_R2_") then stash(s) n += 1 end end
table.insert(report, n .. " étals de la rangée près des vitrines rangés")
L:SetAttribute("TOITS", true)
return table.concat(report, "\n")
