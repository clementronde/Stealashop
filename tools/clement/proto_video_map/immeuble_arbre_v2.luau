-- immeuble_arbre_v2.luau — v2 (29/11, oui de Clément) : grandes fenêtres bleu ciel à 2 traverses, piliers d'angle
-- gris foncé, double bordure de toit rouge puis orange ; puis _G.ZFight (tools/clement/zfight_check.luau) corrige le z-fighting.
-- v1 : propositions « style vidéo de map » de Clément (29/11) : 1 immeuble + 1 arbre.
-- Dossier Workspace/_PROTO_VIDEO_MAP, loin de tout (origine -2000, 0, 3000). Idempotent. Rien n'est publié.
-- Textures locales du chef 3D : rbxasset://textures/StealAShopStuds/Brique_4x4.png (façades)
-- et Tenon_L_4x4.png (tuile à coin en L retenue par Clément). Calques transparents : la couleur vient de la pièce.
-- Pas de studs (chef 3D) : Gros 4 (trottoirs, places), Moyen 2 (toits, bordures, socles, feuillage), GrandeBrique 8.
local O = Vector3.new(-2000, 0, 3000)
local BRIQUE = "rbxasset://textures/StealAShopStuds/Brique_4x4.png"
local TUILE_L = "rbxasset://textures/StealAShopStuds/Tenon_L_4x4.png"
local function hex(h) return Color3.fromHex(h) end

local old = workspace:FindFirstChild("_PROTO_VIDEO_MAP") if old then old:Destroy() end
local F = Instance.new("Folder") F.Name = "_PROTO_VIDEO_MAP"

local function P(parent, name, x0, y0, z0, x1, y1, z1, color, opt)
	opt = opt or {}
	local p = Instance.new("Part") p.Name = name p.Anchored = true
	p.Size = Vector3.new(math.abs(x1 - x0), math.abs(y1 - y0), math.abs(z1 - z0))
	p.CFrame = CFrame.new(O + Vector3.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2))
	p.Color = color p.Material = opt.mat or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth
	if opt.refl then p.Reflectance = opt.refl end
	if opt.noShadow then p.CastShadow = false end
	p.Parent = parent
	return p
end
-- pose une texture teintée sur des faces ; tile = studs par motif
local function tex(p, img, tile, faces, tint)
	for _, f in faces do
		local t = Instance.new("Texture") t.Name = "Tex_" .. f.Name
		t.Texture = img t.Face = f t.StudsPerTileU = tile t.StudsPerTileV = tile
		t.Color3 = tint or Color3.new(1, 1, 1)
		t.Parent = p
	end
end
local N = Enum.NormalId
local SIDES = { N.Front, N.Back, N.Left, N.Right }

-- ===== sol : place en tuiles en L, chaussée bleu-gris devant =====
local S = Instance.new("Model") S.Name = "Sol"
local sol = P(S, "Trottoir", -25, -1, -14, 60, 0, 40, hex("c4c7cd"))
tex(sol, TUILE_L, 4, { N.Top })
local bord = P(S, "Bordure", -25, -1, -16, 60, 0.3, -14, hex("8e939b"))
tex(bord, TUILE_L, 4, { N.Top, N.Front })
local route = P(S, "Chaussee", -25, -1.4, -44, 60, -0.6, -16, hex("4b5878"))
for k = 0, 8 do P(S, "Marquage", -22 + k * 10, -0.6, -30.4, -17 + k * 10, -0.55, -29.6, hex("e9ecef"), { noShadow = true }) end
S.Parent = F

-- ===== immeuble : 6 niveaux, 72 studs, briques rouges =====
local B = Instance.new("Model") B.Name = "Immeuble_Briques_Rouge_72"
local BRICK, DARK, FRAME, GLASS = hex("cf4f3e"), hex("8e2f25"), hex("2a1c1f"), hex("8ccaf0")
local PILIER = hex("4a4d57") -- piliers d'angle gris foncé
local W, D, H = 30, 24, 72
local corps = P(B, "Corps", 0, 0, 0, W, H, D, BRICK)
tex(corps, BRIQUE, 8, SIDES)
-- piliers d'angle sombres, en briques eux aussi
for _, c in { { 0, 0 }, { W, 0 }, { 0, D }, { W, D } } do
	local pl = P(B, "Pilier_Angle", c[1] - 1.1, 0, c[2] - 1.1, c[1] + 1.1, H, c[2] + 1.1, PILIER)
	tex(pl, BRIQUE, 8, SIDES)
end
-- corniche plus foncée à chaque étage, en anneau
local function anneau(y, h, out)
	P(B, "Corniche", -out, y, -out, W + out, y + h, 0, DARK)
	P(B, "Corniche", -out, y, D, W + out, y + h, D + out, DARK)
	P(B, "Corniche", -out, y, 0, 0, y + h, D, DARK)
	P(B, "Corniche", W, y, 0, W + out, y + h, D, DARK)
end
local FLOORS = { 12, 23, 34, 45, 56 }
for _, y in FLOORS do anneau(y - 0.45, 0.9, 0.7) end
anneau(H - 1.6, 1.6, 1.2)
-- fenêtres : cadre sombre épais en saillie, vitre au nu du mur (elle paraît en retrait dans le cadre)
-- face = "front" (z = 0, vers la rue), "left" (x = 0), "right" (x = W)
local function fenetre(face, u, y, w, h)
	local t, e = 0.45, 0.55 -- épaisseur du cadre, saillie
	local function box(nm, a0, b0, a1, b1, d0, d1, col, opt)
		if face == "front" then return P(B, nm, a0, b0, -d1, a1, b1, -d0, col, opt)
		elseif face == "left" then return P(B, nm, -d1, b0, a0, -d0, b1, a1, col, opt)
		else return P(B, nm, W + d0, b0, a0, W + d1, b1, a1, col, opt) end
	end
	box("Vitre", u - w / 2, y, u + w / 2, y + h, 0, 0.05, GLASS, { refl = 0.05 })
	box("Cadre", u - w / 2 - t, y + h, u + w / 2 + t, y + h + t, 0, e, FRAME)
	box("Cadre", u - w / 2 - t, y - t, u + w / 2 + t, y, 0, e, FRAME)
	box("Cadre", u - w / 2 - t, y, u - w / 2, y + h, 0, e, FRAME)
	box("Cadre", u + w / 2, y, u + w / 2 + t, y + h, 0, e, FRAME)
	box("Montant", u - 0.14, y, u + 0.14, y + h, 0.05, 0.32, FRAME)
	for k = 1, 2 do local ty = y + k * h / 3 box("Traverse", u - w / 2, ty - 0.14, u + w / 2, ty + 0.14, 0.05, 0.32, FRAME) end
	box("Appui", u - w / 2 - t - 0.2, y - t - 0.35, u + w / 2 + t + 0.2, y - t, 0, e + 0.3, DARK)
end
for _, y in FLOORS do
	local wy = y + 1.8
	for _, u in { 6.2, 15, 23.8 } do fenetre("front", u, wy, 6, 7.2) end
	for _, u in { 7, 17 } do fenetre("left", u, wy, 6, 7.2) fenetre("right", u, wy, 6, 7.2) end
end
-- rez-de-chaussée : deux vitrines et une porte dans un bandeau sombre
P(B, "Socle", -0.3, 0, -0.3, W + 0.3, 1, 0, FRAME)
for _, v in { { 2.2, 12.6 }, { 17.4, 27.8 } } do
	P(B, "Vitrine", v[1], 1.4, -0.05, v[2], 9.2, 0, GLASS, { refl = 0.08 })
	P(B, "Vitrine_Cadre", v[1] - 0.5, 9.2, -0.7, v[2] + 0.5, 9.8, 0, FRAME)
	P(B, "Vitrine_Cadre", v[1] - 0.5, 1, -0.7, v[2] + 0.5, 1.4, 0, FRAME)
	P(B, "Vitrine_Cadre", v[1] - 0.5, 1.4, -0.7, v[1], 9.2, 0, FRAME)
	P(B, "Vitrine_Cadre", v[2], 1.4, -0.7, v[2] + 0.5, 9.2, 0, FRAME)
	for k = 1, 2 do local m = v[1] + k * (v[2] - v[1]) / 3 P(B, "Vitrine_Meneau", m - 0.15, 1.4, -0.4, m + 0.15, 9.2, 0, FRAME) end
end
P(B, "Porte", 13.4, 1, -0.3, 16.6, 9.4, 0, FRAME)
P(B, "Porte_Vitre", 13.9, 4.6, -0.35, 16.1, 8.8, -0.3, GLASS, { refl = 0.08 })
P(B, "Porte_Linteau", 13, 9.4, -0.8, 17, 10.1, 0, DARK)
-- toit gris en tuiles en L, bordure épaisse orange
local toit = P(B, "Toit", 0, H, 0, W, H + 0.3, D, hex("a3a8b0"))
tex(toit, TUILE_L, 2, { N.Top })
local ROUGE, ORANGE = hex("d8342c"), hex("f39a3c")
local function bordure(nm, e0, e1, h, col)
	for _, r in { { e0, e0, W - e0, e1 }, { e0, D - e1, W - e0, D - e0 }, { e0, e1, e1, D - e1 }, { W - e1, e1, W - e0, D - e1 } } do
		local b = P(B, nm, r[1], H, r[2], r[3], H + h, r[4], col)
		tex(b, TUILE_L, 2, { N.Top, N.Front, N.Back, N.Left, N.Right })
	end
end
bordure("Toit_Bordure_Rouge", -1.2, 0.4, 2.0, ROUGE) -- anneau extérieur, plus haut
bordure("Toit_Bordure_Orange", 0.4, 1.4, 1.1, ORANGE) -- anneau intérieur, une marche plus bas
local edic = P(B, "Toit_Edicule", 19, H + 0.3, 14, 25, H + 4.3, 20, hex("8a8f98"))
tex(edic, TUILE_L, 2, { N.Top, N.Front, N.Back, N.Left, N.Right })
P(B, "Toit_Edicule_Porte", 20.5, H + 0.3, 13.9, 22.5, H + 3.3, 14, FRAME)
local clim = P(B, "Clim", 5, H + 0.3, 8, 8.4, H + 2.3, 11, hex("b9bec6"))
tex(clim, TUILE_L, 2, { N.Top })
B.Parent = F

-- ===== arbre : tronc court, feuillage en gros cubes décalés, 3 verts =====
local A = Instance.new("Model") A.Name = "Arbre_Cubes"
local ax, az = 40, -6
local V1, V2, V3 = hex("4fb23a"), hex("3e9a2e"), hex("6cc94f")
local bac = P(A, "Pied_Tuiles", ax - 3, 0, az - 3, ax + 3, 0.25, az + 3, hex("9ea3aa"))
tex(bac, TUILE_L, 4, { N.Top })
for _, r in { { -3.5, -3.5, 3.5, -3 }, { -3.5, 3, 3.5, 3.5 }, { -3.5, -3, -3, 3 }, { 3, -3, 3.5, 3 } } do
	local b = P(A, "Pied_Bordure", ax + r[1], 0, az + r[2], ax + r[3], 0.55, az + r[4], hex("7d828a"))
	tex(b, TUILE_L, 2, { N.Top })
end
P(A, "Tronc", ax - 0.8, 0.25, az - 0.8, ax + 0.8, 5.2, az + 0.8, hex("7a4b2a"))
P(A, "Branche", ax - 0.45, 4.2, az - 0.45, ax + 2.4, 5, az + 0.45, hex("6b4024"))
local cubes = {
	{ 0, 7.2, 0, 7, 5, 7, V1 },
	{ 2.6, 6.4, 1.6, 4.4, 3.8, 4.4, V2 },
	{ -2.8, 6.8, -1.2, 4.6, 4.2, 4.6, V2 },
	{ 0.8, 10.2, -0.6, 5, 3.6, 5, V3 },
	{ -1.6, 9.4, 2.4, 3.8, 3.2, 3.8, V1 },
	{ 2.4, 8.8, -2.6, 3.4, 3, 3.4, V3 },
	{ -0.4, 12.4, 0.4, 3, 2.4, 3, V1 },
}
for i, c in cubes do
	local x, y, z, sx, sy, sz, col = table.unpack(c)
	local p = P(A, "Feuillage_" .. i, ax + x - sx / 2, y - sy / 2, az + z - sz / 2, ax + x + sx / 2, y + sy / 2, az + z + sz / 2, col)
	tex(p, TUILE_L, 2, { N.Top, N.Front, N.Back, N.Left, N.Right })
end
A.Parent = F

F.Parent = workspace
local n, t = 0, 0
for _, d in F:GetDescendants() do if d:IsA("BasePart") then n += 1 elseif d:IsA("Texture") then t += 1 end end
return string.format("_PROTO_VIDEO_MAP : %d pièces, %d textures (immeuble, arbre, sol)", n, t)
