--!nocheck
-- Zone 1 pilote, coque côté Superette, v4 (28/11). Dans la copie Workspace/_PROTO_ZONE1 seulement (après zone1_pilote.luau).
-- Demandes : Clément (« retire les contours blancs, inspire-toi des autres zones »), chef DA (da-zone1-coque-palette.md
-- section 7, da-relecture-coque-v3.md), Chef de projet (immeuble au nu de la façade du magasin ; la bande au-dessus de la
-- vitrine devient le premier étage, sans toucher SignPart, la course du Shutter, la porte ni la vitrine).
-- Façon de construire de New York et Paris : murs Plastic + variante « Studs », bandes de vitres bleu nuit #2e3a48 en
-- retrait derrière des meneaux, une vitre sur quatre allumée #ffd68c, piliers en saillie de 0,5 tous les 2 ou 3 fenêtres,
-- corniches en gradin à 2 marches (arête claire dessus), appuis clairs, fer forgé #1e1e22, réservoirs en bois, zinc.
-- Aucun blanc pur. La tuile ne reste que sur le château d'eau. Un objet différent par toit.
-- Gardé : hauteurs 70 / 60 / 80 / 60 / 70, largeurs 18 / 27 / 22 / 30 / 21,8, château d'eau sur le toit (derrière T2),
-- magasin intact (cadre de vitrine de la copie en bleu nuit), voie libre. CanQuery et CanTouch coupés. Relançable.
local root = workspace:FindFirstChild("_PROTO_ZONE1")
if not root then return "_PROTO_ZONE1 absent : lancer d'abord zone1_pilote.luau" end
local rgb = Color3.fromRGB
local function hex(h) return Color3.fromHex(h) end
local IRON, GLASS, LIT = hex("1e1e22"), hex("2e3a48"), hex("f2b45a") -- allumées : une sur 6, SmoothPlastic (relecture v4 du chef DA)
local WOOD, ZINC, CREME = hex("845c3c"), hex("76808a"), hex("efd9b0")
local SOCLE, SOCLE_A = hex("3b3f58"), hex("565b7a")
-- palette : mur, relief sombre, arête claire
local PAL = {
	Hub = { "c8553d", "9e3f2c", "d9735a" }, T1 = { "f2c14e", "c99a32", "f7d27a" }, T2 = { "ef7f6e", "c45f50", "f59d8f" },
	T3 = { "4fbf9f", "36957a", "74d3b7" }, T4 = { "3a9cc4", "2a7ea6", "59c9f2" }, T5 = { "9e3f2c", "7a2f20", "b84c36" },
	Londres = { "f0b83f", "c58f27", "f5cc6d" }, Magasin = { "f2d9a6", "b59a6c", "fbe9c2" },
}
local old = root:FindFirstChild("CoqueNord") if old then old:Destroy() end
local C = Instance.new("Model") C.Name = "CoqueNord"
local function P(parent, name, size, cf, color, opt)
	opt = opt or {}
	local p = Instance.new("Part") p.Name = name p.Anchored = true p.Size = size
	p.CFrame = typeof(cf) == "CFrame" and cf or CFrame.new(cf)
	p.Color = color p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth
	if opt.shape then p.Shape = opt.shape end
	if opt.mat then p.Material = opt.mat
	elseif opt.studs then p.Material = Enum.Material.Plastic p.MaterialVariant = "Studs"
	else p.Material = Enum.Material.SmoothPlastic end
	if opt.noShadow then p.CastShadow = false end
	p.Parent = parent return p
end
local function Bx(parent, name, x0, y0, z0, x1, y1, z1, color, opt)
	return P(parent, name, Vector3.new(math.abs(x1 - x0), math.abs(y1 - y0), math.abs(z1 - z0)), Vector3.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), color, opt)
end
local function vcyl(parent, name, x, y0, y1, z, dia, color, opt)
	opt = opt or {} opt.shape = Enum.PartType.Cylinder
	return P(parent, name, Vector3.new(y1 - y0, dia, dia), CFrame.new(x, (y0 + y1) / 2, z) * CFrame.Angles(0, 0, math.rad(90)), color, opt)
end
local rng = Random.new(2815)
local litAt = {}
local function wantLit(x, y)
	local kx, ky = math.floor(x / 3 + 0.5), math.floor(y / 7 + 0.5)
	for _, d in { { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 } } do if litAt[(kx + d[1]) .. ":" .. (ky + d[2])] then return false end end
	if rng:NextNumber() < 1 / 6 then litAt[kx .. ":" .. ky] = true return true end
	return false
end
-- bande de fenêtres d'un étage entre x0 et x1 : vitres en retrait, meneaux et linteau en relief sombre, appui clair
local function band(M, x0, x1, y, h, zf, pal, n, sill)
	local dark, light = hex(pal[2]), hex(pal[3])
	local w = (x1 - x0 - (n + 1) * 0.5) / n
	for k = 0, n - 1 do
		local gx0 = x0 + 0.5 + k * (w + 0.5)
		local on = wantLit(gx0 + w / 2, y)
		Bx(M, "Vitre", gx0, y, zf - 0.05, gx0 + w, y + h, zf, on and LIT or GLASS, { mat = on and Enum.Material.SmoothPlastic or Enum.Material.Glass })
	end
	for k = 0, n do local mx = x0 + k * (w + 0.5) Bx(M, "Meneau", mx, y, zf - 0.4, mx + 0.5, y + h, zf, dark) end
	Bx(M, "Linteau", x0, y + h, zf - 0.45, x1, y + h + 0.6, zf, dark)
	if sill ~= false then Bx(M, "Appui", x0 - 0.2, y - 0.45, zf - 0.6, x1 + 0.2, y, zf, light) end
end
-- fenêtre en arc (menthe) : tableau sombre en rect + disque, vitre devant, appui clair, clé sombre
local function winArc(M, x, y, zf, w, h, pal)
	local dark, light = hex(pal[2]), hex(pal[3])
	local on = wantLit(x, y)
	local g, gm = on and LIT or GLASS, on and Enum.Material.SmoothPlastic or Enum.Material.Glass
	Bx(M, "Tableau", x - w / 2 - 0.45, y - 0.1, zf - 0.08, x + w / 2 + 0.45, y + h, zf, dark)
	P(M, "Tableau_Arc", Vector3.new(0.08, w + 0.9, w + 0.9), CFrame.new(x, y + h, zf - 0.04) * CFrame.Angles(0, math.pi / 2, 0), dark, { shape = Enum.PartType.Cylinder })
	Bx(M, "Vitre", x - w / 2, y, zf - 0.14, x + w / 2, y + h, zf - 0.08, g, { mat = gm })
	P(M, "Vitre_Arc", Vector3.new(0.06, w, w), CFrame.new(x, y + h, zf - 0.11) * CFrame.Angles(0, math.pi / 2, 0), g, { shape = Enum.PartType.Cylinder, mat = gm })
	Bx(M, "Cle", x - 0.35, y + h + w / 2 - 0.2, zf - 0.35, x + 0.35, y + h + w / 2 + 0.6, zf, dark)
	Bx(M, "Appui", x - w / 2 - 0.6, y - 0.45, zf - 0.6, x + w / 2 + 0.6, y - 0.05, zf, light)
end
-- fenêtre haute séparée à la parisienne : jambages et linteau sombres, appui clair, balconnet en fer fleuri au choix
local function winTall(M, x, y, zf, w, h, pal, balconnet)
	local dark, light = hex(pal[2]), hex(pal[3])
	local on = wantLit(x, y)
	Bx(M, "Vitre", x - w / 2, y, zf - 0.05, x + w / 2, y + h, zf, on and LIT or GLASS, { mat = on and Enum.Material.SmoothPlastic or Enum.Material.Glass })
	Bx(M, "Jambage", x - w / 2 - 0.5, y, zf - 0.4, x - w / 2, y + h, zf, dark)
	Bx(M, "Jambage", x + w / 2, y, zf - 0.4, x + w / 2 + 0.5, y + h, zf, dark)
	Bx(M, "Linteau", x - w / 2 - 0.6, y + h, zf - 0.5, x + w / 2 + 0.6, y + h + 0.7, zf, dark)
	if balconnet then
		Bx(M, "Balconnet", x - w / 2 - 0.5, y - 0.35, zf - 1.2, x + w / 2 + 0.5, y, zf, light)
		Bx(M, "Balconnet_Rampe", x - w / 2 - 0.45, y + 1.2, zf - 1.2, x + w / 2 + 0.45, y + 1.35, zf - 1.05, IRON)
		for _, bx in { x - w / 2 - 0.35, x, x + w / 2 + 0.35 } do Bx(M, "Balconnet_Barreau", bx - 0.06, y, zf - 1.18, bx + 0.06, y + 1.2, zf - 1.07, IRON, { noShadow = true }) end
		Bx(M, "Jardiniere", x - w / 2, y, zf - 0.95, x + w / 2, y + 0.45, zf - 0.55, hex("8a5a3c"))
		Bx(M, "Fleur", x - w / 2 + 0.1, y + 0.45, zf - 0.9, x - 0.1, y + 0.95, zf - 0.6, hex("ff4f8b"))
		Bx(M, "Fleur", x + 0.1, y + 0.45, zf - 0.9, x + w / 2 - 0.1, y + 0.95, zf - 0.6, hex("ffd23f"))
	else
		Bx(M, "Appui", x - w / 2 - 0.6, y - 0.45, zf - 0.6, x + w / 2 + 0.6, y - 0.05, zf, light)
	end
end
local function pilier(M, x, y0, y1, zf, pal) Bx(M, "Pilier", x - 0.6, y0, zf - 0.5, x + 0.6, y1, zf, hex(pal[2]), { studs = true }) end
local function cornice(M, x0, x1, y, zf, depth, pal)
	Bx(M, "Corniche_Marche1", x0 - 0.2, y - 1.6, zf - 0.8, x1 + 0.2, y - 0.8, zf + depth, hex(pal[2]))
	Bx(M, "Corniche_Marche2", x0 - 0.4, y - 0.8, zf - 1.4, x1 + 0.4, y, zf + depth, hex(pal[3]))
end
local function parapet(M, x0, x1, y, zf, depth, pal)
	Bx(M, "Parapet", x0, y, zf - 0.2, x1, y + 1.2, zf + 0.6, hex(pal[2]), { studs = true })
	Bx(M, "Parapet_Fond", x0, y, zf + depth - 0.6, x1, y + 1.2, zf + depth, hex(pal[2]), { studs = true })
end
local function socle(M, x0, x1, y0, zf, depth)
	Bx(M, "Socle", x0, y0, zf - 0.3, x1, y0 + 2, zf + depth, SOCLE, { studs = true })
	Bx(M, "Socle_Arete", x0 - 0.1, y0 + 2, zf - 0.45, x1 + 0.1, y0 + 2.35, zf, SOCLE_A)
end
-- store bombé : saillie 1,5, chute 2, rayures de 0,5
local function store(M, x0, x1, ytop, zf, c1)
	local n = math.max(2, math.floor((x1 - x0) / 0.5 + 0.5))
	local sw = (x1 - x0) / n
	local run, drop = 1.5, 2
	local len, ang = math.sqrt(run * run + drop * drop), math.atan2(drop, run)
	for i = 0, n - 1 do
		P(M, "Store", Vector3.new(sw, 0.12, len), CFrame.new(x0 + (i + 0.5) * sw, ytop - drop / 2, zf - run / 2) * CFrame.Angles(-ang, 0, 0), i % 2 == 0 and c1 or CREME)
	end
	Bx(M, "Store_Joue", x0 - 0.05, ytop - drop, zf - run, x0 + 0.05, ytop, zf, c1)
	Bx(M, "Store_Joue", x1 - 0.05, ytop - drop, zf - run, x1 + 0.05, ytop, zf, c1)
end
local function ironBalcony(M, x0, x1, y, zf, pal, flowers)
	Bx(M, "Balcon", x0, y - 0.4, zf - 1.6, x1, y, zf, hex(pal[3]))
	Bx(M, "Balcon_Rampe", x0 + 0.05, y + 1.35, zf - 1.6, x1 - 0.05, y + 1.5, zf - 1.45, IRON)
	local nb = math.max(2, math.floor((x1 - x0) / 1.6))
	for k = 0, nb do local bx = x0 + 0.15 + k * (x1 - x0 - 0.3) / nb Bx(M, "Balcon_Barreau", bx - 0.06, y, zf - 1.58, bx + 0.06, y + 1.35, zf - 1.47, IRON, { noShadow = true }) end
	if flowers then
		Bx(M, "Jardiniere", x0 + 0.4, y, zf - 1.4, x1 - 0.4, y + 0.5, zf - 0.9, hex("8a5a3c"))
		Bx(M, "Feuillage", x0 + 0.5, y + 0.5, zf - 1.35, x1 - 0.5, y + 0.85, zf - 0.95, hex("3fae49"))
		for k = 0, 3 do local fx = x0 + (k + 0.5) * (x1 - x0) / 4 Bx(M, "Fleur", fx - 0.35, y + 0.85, zf - 1.3, fx + 0.35, y + 1.35, zf - 1.0, k % 2 == 0 and hex("ff4f8b") or hex("ffd23f")) end
	end
end
local function clim(M, x, y, zf) Bx(M, "Clim", x - 1.1, y - 0.8, zf - 1.2, x + 1.1, y + 0.8, zf - 0.4, hex("b9bec6")) Bx(M, "Clim_Grille", x - 0.8, y - 0.55, zf - 1.26, x + 0.8, y + 0.55, zf - 1.2, hex("7d838e")) end
local function linge(M, x0, x1, y, zf)
	Bx(M, "Fil", x0, y - 0.04, zf - 1.44, x1, y + 0.04, zf - 1.36, hex("8a8f99"))
	local cols = { CREME, hex("ff7a59"), hex("59c9f2"), hex("ffd23f") }
	local n = math.max(3, math.floor((x1 - x0) / 2.6))
	for k = 0, n - 1 do local lx = x0 + (k + 0.5) * (x1 - x0) / n Bx(M, "Linge", lx - 0.55, y - 1.45, zf - 1.45, lx + 0.55, y - 0.05, zf - 1.35, cols[k % 4 + 1]) end
end
local function drain(M, x, y0, y1, zf) Bx(M, "Gouttiere", x - 0.22, y0, zf - 0.7, x + 0.22, y1, zf - 0.26, hex("8a8f99")) end
local function antenna(M, x, y, z)
	Bx(M, "Antenne_Mat", x - 0.18, y, z - 0.18, x + 0.18, y + 8, z + 0.18, IRON)
	Bx(M, "Antenne_Barre", x - 1.8, y + 5.6, z - 0.12, x + 1.8, y + 5.85, z + 0.12, IRON)
	P(M, "Antenne_Feu", Vector3.new(0.6, 0.6, 0.6), Vector3.new(x, y + 8.3, z), rgb(255, 60, 50), { shape = Enum.PartType.Ball, mat = Enum.Material.Neon, noShadow = true })
end
local function chimney(M, x, y, z, col)
	Bx(M, "Cheminee", x - 0.9, y, z - 0.7, x + 0.9, y + 4.6, z + 0.7, col, { studs = true })
	Bx(M, "Cheminee_Pots", x - 0.75, y + 4.6, z - 0.45, x + 0.75, y + 5.3, z + 0.45, hex("b84c36"))
end
local function waterTank(M, x, y, z)
	for _, c in { { -2.2, -2.2 }, { 2.2, -2.2 }, { -2.2, 2.2 }, { 2.2, 2.2 } } do Bx(M, "Reservoir_Pied", x + c[1] - 0.2, y, z + c[2] - 0.2, x + c[1] + 0.2, y + 4.8, z + c[2] + 0.2, IRON) end
	Bx(M, "Reservoir_Plancher", x - 3, y + 4.8, z - 3, x + 3, y + 5.2, z + 3, IRON)
	vcyl(M, "Reservoir", x, y + 5.2, y + 11.2, z, 5.4, WOOD, { studs = true })
	vcyl(M, "Reservoir_Cercle", x, y + 7.1, y + 7.4, z, 5.6, IRON)
	vcyl(M, "Reservoir_Cercle", x, y + 9.4, y + 9.7, z, 5.6, IRON)
	vcyl(M, "Reservoir_Toit", x, y + 11.2, y + 11.8, z, 5.9, IRON)
end
local function mur(M, x0, x1, y0, y1, zf, depth, pal) Bx(M, "Mur", x0, y0, zf, x1, y1, zf + depth, hex(pal[1]), { studs = true }) end
local BASE = 34.3
local FRONT = 51.9 -- au nu de la façade du magasin (UpperFacade)
local W = { 18, 27, 22, 30, 21.8 }
local H = { 70, 60, 80, 60, 70 }
local cuts = { 1636.6 } for i = 1, 5 do cuts[i + 1] = cuts[i] + W[i] end
local ROWS = { 37.4, 44.4, 51.4 } -- étages de 7 studs à partir du socle
-- T1 beurre : piliers, bandes de 3 fenêtres, balcon filant fleuri, stores bleus bombés, dernier étage en retrait (attique)
do
	local pal, x0, x1, zf = PAL.T1, cuts[1], cuts[2], FRONT
	local M = Instance.new("Model") M.Name = "T1_Beurre_70_Attique" M.Parent = C
	mur(M, x0, x1, BASE, 62, zf, 9, pal) socle(M, x0, x1, BASE, zf, 9)
	for _, x in { x0 + 4.2, x1 - 0.6 } do pilier(M, x, BASE + 2.35, 60.4, zf, pal) end
	band(M, x0 + 4.8, x1 - 1.2, ROWS[1], 5, zf, pal, 3)
	store(M, x0 + 4.8, x1 - 1.2, ROWS[1] + 7.6, zf, hex("2e86de"))
	ironBalcony(M, x0 + 4.8, x1 - 1.2, ROWS[2], zf, pal, true)
	band(M, x0 + 4.8, x1 - 1.2, ROWS[2] + 0.2, 5.4, zf, pal, 3, false)
	band(M, x0 + 4.8, x1 - 1.2, ROWS[3], 5, zf, pal, 3)
	band(M, x0 + 0.6, x0 + 3.6, ROWS[1], 5, zf, pal, 1) band(M, x0 + 0.6, x0 + 3.6, ROWS[3], 5, zf, pal, 1)
	cornice(M, x0, x1, 62, zf, 9, pal)
	mur(M, x0 + 0.4, x1 - 0.4, 62, 70, zf + 1.8, 7.2, pal)
	band(M, x0 + 2, x1 - 2, 63.4, 4.6, zf + 1.8, pal, 4)
	parapet(M, x0 + 0.4, x1 - 0.4, 70, zf + 1.8, 7.2, pal)
	chimney(M, x0 + 4, 71.2, zf + 6, hex(pal[2])) chimney(M, x1 - 3, 71.2, zf + 6.5, hex(pal[2]))
	drain(M, x0 + 0.3, BASE + 2.4, 62, zf)
end
-- T2 corail (château d'eau derrière) : bandes de 3 entre piliers, cornet en saillie sur potence, toit plat et parasol
do
	local pal, x0, x1, zf, h = PAL.T2, cuts[2], cuts[3], FRONT, H[2]
	local M = Instance.new("Model") M.Name = "T2_Corail_60" M.Parent = C
	mur(M, x0, x1, BASE, h, zf, 9, pal) socle(M, x0, x1, BASE, zf, 9)
	for _, x in { x0 + 9.4, x0 + 18.6 } do pilier(M, x, BASE + 2.35, h - 1.6, zf, pal) end
	for f, y in ipairs(ROWS) do
		for k, x in { x0 + 2.4, x0 + 6.4, x0 + 12, x0 + 16.4 } do winTall(M, x, y, zf, 2.2, 5.4, pal, (f + k) % 3 == 0) end
		if f ~= 2 then winTall(M, x0 + 21, y, zf, 2.2, 5.4, pal, false) end
	end
	cornice(M, x0, x1, h, zf, 9, pal) parapet(M, x0, x1, h, zf, 9, pal)
	local px, py, pz = x1 - 3.4, 40.5, zf - 3
	Bx(M, "Potence", px - 0.2, py + 10.6, zf - 3.2, px + 0.2, py + 11, zf, IRON)
	Bx(M, "Potence_Console", px - 0.2, py + 9, zf - 0.8, px + 0.2, py + 10.6, zf, IRON)
	Bx(M, "Potence_Tige", px - 0.15, py + 10.2, pz - 0.15, px + 0.15, py + 10.6, pz + 0.15, IRON)
	for i, s in { 1.2, 2, 2.8, 3.6 } do Bx(M, "Cornet", px - s / 2, py + (i - 1) * 1.6, pz - s / 2, px + s / 2, py + i * 1.6, pz + s / 2, i % 2 == 0 and hex("c98f55") or hex("d9a066"), { studs = true }) end
	Bx(M, "Boule", px - 2.3, py + 6.4, pz - 2.3, px + 2.3, py + 9, pz + 2.3, hex("ff4f8b"), { studs = true })
	Bx(M, "Boule_Haut", px - 1.6, py + 9, pz - 1.6, px + 1.6, py + 10.2, pz + 1.6, hex("fff4e6"), { studs = true })
	Bx(M, "Parasol_Mat", x0 + 6.85, h + 1.2, zf + 3.35, x0 + 7.15, h + 5.6, zf + 3.65, IRON)
	vcyl(M, "Parasol", x0 + 7, h + 5.6, h + 6.1, zf + 3.5, 7, hex("e63946"))
	vcyl(M, "Parasol_Haut", x0 + 7, h + 6.1, h + 6.5, zf + 3.5, 3.6, CREME)
end
-- T3 menthe : au nu de la façade en bas, gradins en haut (62, 72, 80), bandes verticales, linge, climatiseurs, antenne
do
	local pal, x0, x1, zf, h = PAL.T3, cuts[3], cuts[4], FRONT, H[3]
	local M = Instance.new("Model") M.Name = "T3_Menthe_80_Gradins" M.Parent = C
	local cx = (x0 + x1) / 2
	mur(M, x0, x1, BASE, 62, zf, 9, pal) socle(M, x0, x1, BASE, zf, 9)
	for _, x in { x0 + 0.6, cx - 3.6, cx + 3.6, x1 - 0.6 } do pilier(M, x, BASE + 2.35, 60.4, zf, pal) end
	for _, y in ROWS do
		for _, x in { x0 + 2.4, x0 + 5.6, cx - 1.6, cx + 1.6, x1 - 5.6, x1 - 2.4 } do winArc(M, x, y, zf, 2.2, 3.6, pal) end
	end
	cornice(M, x0, x1, 62, zf, 9, pal)
	mur(M, x0 + 2.5, x1 - 2.5, 62, 72, zf + 2, 7, pal)
	for _, x in { x0 + 5, cx - 1.6, cx + 1.6, x1 - 5 } do winArc(M, x, 64.2, zf + 2, 2.2, 3.6, pal) end
	cornice(M, x0 + 2.5, x1 - 2.5, 72, zf + 2, 7, pal)
	mur(M, x0 + 5, x1 - 5, 72, h, zf + 4, 5, pal)
	for _, x in { cx - 3.2, cx, cx + 3.2 } do winArc(M, x, 73.8, zf + 4, 2, 3, pal) end
	parapet(M, x0 + 5, x1 - 5, h, zf + 4, 5, pal)
	linge(M, x0 + 1.4, cx - 4.4, ROWS[3] - 0.3, zf)
	clim(M, cx + 7.4, ROWS[2] - 1.4, zf) clim(M, x0 + 3.4, ROWS[1] - 1.6, zf)
	antenna(M, cx, h + 1.2, zf + 6.5)
end
-- T4 bleu ciel foncé (#3a9cc4) : cordon, balcon filant en fer, grandes bandes de 4, ampoules, sucette sur potence,
-- réservoir d'eau en bois sur le toit plat
do
	local pal, x0, x1, zf, h = PAL.T4, cuts[4], cuts[5], FRONT, H[4]
	local M = Instance.new("Model") M.Name = "T4_BleuCiel_60" M.Parent = C
	mur(M, x0, x1, BASE, h, zf, 9, pal) socle(M, x0, x1, BASE, zf, 9)
	for _, x in { x0 + 0.6, x0 + 10.6, x0 + 20.4, x1 - 0.6 } do pilier(M, x, BASE + 2.35, h - 1.6, zf, pal) end
	for _, seg in { { x0 + 1.2, x0 + 10 }, { x0 + 11.2, x0 + 19.8 }, { x0 + 21, x1 - 6.5 } } do
		band(M, seg[1], seg[2], ROWS[1], 5, zf, pal, (seg[2] - seg[1] > 6) and 3 or 1)
		band(M, seg[1], seg[2], ROWS[2] + 0.2, 5.6, zf, pal, (seg[2] - seg[1] > 6) and 3 or 1, false)
		band(M, seg[1], seg[2], ROWS[3] + 0.4, 4.4, zf, pal, (seg[2] - seg[1] > 6) and 3 or 1)
	end
	Bx(M, "Cordon", x0, ROWS[2] - 0.9, zf - 0.3, x1, ROWS[2] - 0.4, zf, hex(pal[3]))
	ironBalcony(M, x0 + 1.2, x0 + 19.8, ROWS[2] + 0.2, zf, pal, false)
	cornice(M, x0, x1, h, zf, 9, pal) parapet(M, x0, x1, h, zf, 9, pal)
	for k = 0, 9 do P(M, "Ampoule", Vector3.new(0.6, 0.6, 0.6), Vector3.new(x0 + 2 + k * (x1 - x0 - 4) / 9, h - 2.2, zf - 0.6), LIT, { shape = Enum.PartType.Ball, mat = Enum.Material.Neon, noShadow = true }) end
	local px, py, pz = x1 - 3.4, 45, zf - 3
	Bx(M, "Potence", px - 0.2, py + 7.4, zf - 3.2, px + 0.2, py + 7.8, zf, IRON)
	Bx(M, "Potence_Console", px - 0.2, py + 5.8, zf - 0.8, px + 0.2, py + 7.4, zf, IRON)
	Bx(M, "Potence_Tige", px - 0.15, py + 6.2, pz - 0.15, px + 0.15, py + 7.4, pz + 0.15, IRON)
	Bx(M, "Sucette_Baton", px - 0.3, py - 1, pz - 0.3, px + 0.3, py + 2, pz + 0.3, CREME)
	P(M, "Sucette", Vector3.new(0.9, 4.4, 4.4), CFrame.new(px, py + 4, pz) * CFrame.Angles(0, math.pi / 2, 0), hex("ff4f8b"), { shape = Enum.PartType.Cylinder })
	P(M, "Sucette_Spirale", Vector3.new(1, 2.4, 2.4), CFrame.new(px, py + 4, pz) * CFrame.Angles(0, math.pi / 2, 0), CREME, { shape = Enum.PartType.Cylinder })
	P(M, "Sucette_Coeur", Vector3.new(1.1, 1, 1), CFrame.new(px, py + 4, pz) * CFrame.Angles(0, math.pi / 2, 0), hex("ffd23f"), { shape = Enum.PartType.Cylinder })
	waterTank(M, x0 + 21, h + 1.2, zf + 5)
end
-- T5 brique foncée (#9e3f2c) : escalier de secours en fer, linge, parabole, toit mansardé en zinc à lucarnes
do
	local pal, x0, x1, zf, h = PAL.T5, cuts[5], cuts[6], FRONT, H[5]
	local M = Instance.new("Model") M.Name = "T5_Brique_70_Mansarde" M.Parent = C
	local cx = (x0 + x1) / 2
	local rows = { 37.4, 44.4, 51.4, 58.4 }
	mur(M, x0, x1, BASE, 64, zf, 9, pal) socle(M, x0, x1, BASE, zf, 9)
	for _, x in { x0 + 0.6, cx + 1.8, x1 - 0.6 } do pilier(M, x, BASE + 2.35, 62.4, zf, pal) end
	for f, y in ipairs(rows) do
		band(M, x0 + 1.2, cx + 1.2, y, 5, zf, pal, 3)
		for k, x in { cx + 4, cx + 8 } do winTall(M, x, y, zf, 2.2, 5, pal, (f + k) % 2 == 0) end
	end
	local ex0, ex1 = x0 + 1.2, cx + 1.2
	for i, y in rows do
		Bx(M, "Secours_Palier", ex0, y - 0.35, zf - 2, ex1, y - 0.15, zf - 0.4, IRON)
		Bx(M, "Secours_Rampe", ex0, y + 1.6, zf - 2.05, ex1, y + 1.75, zf - 1.9, IRON)
		if i < #rows then
			local run, rise = 4.2, rows[i + 1] - y
			local len = math.sqrt(run * run + rise * rise)
			local sx = (i % 2 == 1) and (ex1 - 0.5 - run / 2) or (ex0 + 0.5 + run / 2)
			P(M, "Secours_Escalier", Vector3.new(len, 0.15, 1), CFrame.new(sx, y - 0.25 + rise / 2, zf - 1.2) * CFrame.Angles(0, 0, math.atan2(rise, run) * ((i % 2 == 1) and -1 or 1)), IRON)
		end
	end
	for _, x in { ex0, ex1 - 0.15 } do Bx(M, "Secours_Poteau", x, rows[1] - 0.35, zf - 2.05, x + 0.15, rows[#rows] + 1.75, zf - 1.9, IRON) end
	linge(M, cx + 2.6, x1 - 1.4, rows[3] - 0.4, zf)
	Bx(M, "Parabole_Bras", x1 - 3, rows[2] + 5.6, zf - 1.2, x1 - 2.7, rows[2] + 5.9, zf, IRON)
	P(M, "Parabole", Vector3.new(0.3, 2.4, 2.4), CFrame.new(x1 - 2.9, rows[2] + 5.8, zf - 1.4) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0, 0, math.rad(-20)), hex("b9bec6"), { shape = Enum.PartType.Cylinder })
	cornice(M, x0, x1, 64, zf, 9, pal)
	P(M, "Mansarde", Vector3.new(x1 - x0, h - 64, 3), CFrame.new(cx, (64 + h) / 2, zf + 1.5), ZINC, { shape = Enum.PartType.Wedge, studs = true })
	Bx(M, "Toit_Terrasson", x0, 64, zf + 3, x1, h - 0.4, zf + 9, ZINC:Lerp(IRON, 0.25), { studs = true })
	for _, dx in { 5.5, 16 } do
		local lx = x0 + dx
		Bx(M, "Lucarne", lx - 1.3, 64.6, zf + 0.6, lx + 1.3, 68.4, zf + 2.6, hex(pal[2]), { studs = true })
		Bx(M, "Lucarne_Vitre", lx - 0.8, 65, zf + 0.54, lx + 0.8, 67.6, zf + 0.6, GLASS, { mat = Enum.Material.Glass })
		P(M, "Lucarne_Fronton", Vector3.new(1.4, 2.8, 2.8), CFrame.new(lx, 68.4, zf + 1.6) * CFrame.Angles(0, math.rad(90), 0), ZINC, { shape = Enum.PartType.Cylinder })
	end
	chimney(M, x0 + 11, h - 1, zf + 6, hex(pal[2]))
end
-- voisins, du sol au toit, derrière les colonnes des portes de zone (z 62)
do
	local pal, x0, x1, zf = PAL.Hub, 1626, 1636.6, 62
	local M = Instance.new("Model") M.Name = "Voisin_Hub_Brique_80_Attique" M.Parent = C
	Bx(M, "Pied", x0, 0, zf - 0.3, x1, 1, zf + 14, hex("2b2e40"))
	mur(M, x0, x1, 0, 72, zf, 14, pal) socle(M, x0, x1, 1, zf, 14)
	pilier(M, x1 - 0.6, 3.4, 70.4, zf, pal)
	for y = 5, 64, 7 do band(M, x0 + 1, x1 - 1.4, y, 5, zf, pal, 2) end
	ironBalcony(M, x0 + 0.8, x1 - 1.4, 26, zf, pal, true)
	cornice(M, x0, x1, 72, zf, 14, pal)
	mur(M, x0 + 0.4, x1 - 0.4, 72, 80, zf + 1.8, 12, pal)
	band(M, x0 + 1.4, x1 - 1.4, 73.6, 4.6, zf + 1.8, pal, 2)
	parapet(M, x0 + 0.4, x1 - 0.4, 80, zf + 1.8, 12, pal)
	waterTank(M, (x0 + x1) / 2, 81.2, zf + 8)
	local pal2, a0, a1 = PAL.Londres, 1755.4, 1762
	local N = Instance.new("Model") N.Name = "Voisin_Londres_Beurre_60" N.Parent = C
	Bx(N, "Pied", a0, 0, zf - 0.3, a1, 1, zf + 14, hex("2b2e40"))
	mur(N, a0, a1, 0, 60, zf, 14, pal2) socle(N, a0, a1, 1, zf, 14)
	for k, y in { 5, 12, 19, 26, 33, 40, 47 } do
		band(N, a0 + 0.8, a1 - 0.8, y, 5, zf, pal2, 1)
		if k % 2 == 0 then store(N, a0 + 0.8, a1 - 0.8, y + 6.8, zf, hex("e63946")) end
	end
	cornice(N, a0, a1, 60, zf, 14, pal2) parapet(N, a0, a1, 60, zf, 14, pal2)
	antenna(N, (a0 + a1) / 2, 61.2, zf + 7)
end
-- premier étage de l'immeuble sur la bande de la Superette (fenêtres posées devant la façade, hors enseigne, porte,
-- vitrine et course du rideau)
do
	local pal = PAL.Magasin
	local M = Instance.new("Model") M.Name = "Superette_PremierEtage" M.Parent = C
	band(M, 1643.6, 1665.6, 18.2, 5.4, FRONT, pal, 3)
	band(M, 1731.2, 1753.2, 18.2, 5.4, FRONT, pal, 3)
	ironBalcony(M, 1643.6, 1665.6, 18.2, FRONT, pal, true)
end
-- piliers aux joints des tranches (relief de la tranche de droite)
local pil = Instance.new("Model") pil.Name = "Piliers_Joints" pil.Parent = C
local ORDER = { PAL.T1, PAL.T2, PAL.T3, PAL.T4, PAL.T5 }
for i = 2, 5 do pilier(pil, cuts[i], BASE + 2.35, math.min(H[i - 1], H[i]) - 1.6, FRONT, ORDER[i]) end
local n = 0
for _, p in C:GetDescendants() do if p:IsA("BasePart") then p.CanQuery = false p.CanTouch = false n += 1 end end
C.Parent = root
-- cadre de vitrine de la Superette (copie) en bleu nuit
local S = root:FindFirstChild("PROTO_Z1_Superette")
if S then for _, nm in { "Frame_L", "Frame_R", "Frame_T", "Frame_B" } do local f = S.Facade:FindFirstChild(nm, true) if f then f.Color = hex("1d2440") end end end
-- résidences nord et château d'eau (une seule fois, comme la v1)
local MV = root:FindFirstChild("MurDeVille")
if MV then for _, m in MV:GetChildren() do if m.Name:match("^Residence_N") or m.Name == "Sol_Mur_N" then m:Destroy() end end end
local T = root:FindFirstChild("ChateauDEau")
if T and T:FindFirstChild("Cuve") and T.Cuve.Position.Z > 100 then
	local c0 = T.Cuve.Position
	T:PivotTo(T:GetPivot() + (Vector3.new(1671.6, c0.Y, 75) - c0))
	for _, p in T:GetDescendants() do if p:IsA("BasePart") then
		local cf, s = p.CFrame, p.Size
		local hy = math.abs(cf.RightVector.Y) * s.X / 2 + math.abs(cf.UpVector.Y) * s.Y / 2 + math.abs(cf.LookVector.Y) * s.Z / 2
		local b, t = cf.Y - hy, cf.Y + hy
		if p.Name:match("^Pied") and b < BASE then p.Size = Vector3.new(s.X, t - BASE, s.Z) p.CFrame = cf - cf.Position + Vector3.new(cf.X, (BASE + t) / 2, cf.Z)
		elseif (p.Name:match("^Croisillon") or p.Name:match("^Anneau")) and b < BASE - 0.1 then p:Destroy() end
	end end
end
local white = 0 for _, p in C:GetDescendants() do if p:IsA("BasePart") and p.Color == Color3.new(1, 1, 1) then white += 1 end end
local tot = 0 for _, d in root:GetDescendants() do if d:IsA("BasePart") then tot += 1 end end
return string.format("coque v4 : %d pièces (blanc pur %d) ; _PROTO_ZONE1 : %d parts", n, white, tot)
