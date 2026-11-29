-- zone1_coque_sud.luau — coque des immeubles côté Kiosque (rangée sud) dans _PROTO_ZONE1.
-- Palette et types de façade : chef DA, da-zone1-coque-palette.md §8 (28/11).
-- Construit dans le repère de la rangée nord (façade à z = +51,9, profondeur vers +z),
-- puis chaque pièce est retournée en miroir sur z = 0 (façade du Kiosque à z = −51,9).
-- Idempotent : détruit CoqueSud et range MurDeVille/Residence_S_* dans ServerStorage/MapBackups.
local root = workspace:FindFirstChild("_PROTO_ZONE1")
if not root then return "_PROTO_ZONE1 absent" end
local rgb = Color3.fromRGB
local function hex(h) return Color3.fromHex(h) end
local IRON, GLASS, LIT = hex("1e1e22"), hex("2e3a48"), hex("f2b45a")
local WOOD, ZINC, CREME = hex("845c3c"), hex("76808a"), hex("efd9b0")
local SOCLE, SOCLE_A = hex("3b3f58"), hex("565b7a")
local POTERIE, FEUILLE = hex("be5f3c"), hex("3fae49")
local PAL = {
	Hub = { "cbb89a", "a8946f", "e0d2b8" }, T1 = { "f39c5a", "cf7c3d", "f7b984" }, T2 = { "c65d7e", "a04663", "d97f9b" },
	T3 = { "4a5590", "353f72", "6470a8" }, -- tons poudrés (relecture DA du 29/11) T4 = { "8fae6b", "6f8d50", "aac58a" }, T5 = { "a85a32", "874426", "c27448" },
	Londres = { "2f6b55", "22513f", "4a8a71" },
}
local old = root:FindFirstChild("CoqueSud") if old then old:Destroy() end
do -- résidences du fond sud, cachées par la coque : rangées, pas détruites
	local MV = root:FindFirstChild("MurDeVille")
	if MV then
		local SS = game:GetService("ServerStorage")
		local MB = SS:FindFirstChild("MapBackups")
		if not MB then MB = Instance.new("Folder") MB.Name = "MapBackups" MB.Parent = SS end
		local B = MB:FindFirstChild("PROTO_ZONE1_Residences_S_2026-11-28")
		if not B then B = Instance.new("Folder") B.Name = "PROTO_ZONE1_Residences_S_2026-11-28" B.Parent = MB end
		for _, r in MV:GetChildren() do if r.Name:match("^Residence_S_") then r.Parent = B end end
	end
end
local C = Instance.new("Model") C.Name = "CoqueSud"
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
local rng = Random.new(4417)
local litAt = {}
local function wantLit(x, y)
	local kx, ky = math.floor(x / 3 + 0.5), math.floor(y / 7 + 0.5)
	for _, d in { { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 } } do if litAt[(kx + d[1]) .. ":" .. (ky + d[2])] then return false end end
	if rng:NextNumber() < 1 / 6 then litAt[kx .. ":" .. ky] = true return true end
	return false
end
local function glass(M, x0, y0, z0, x1, y1, z1, lit)
	return Bx(M, "Vitre", x0, y0, z0, x1, y1, z1, lit and LIT or GLASS, { mat = lit and Enum.Material.SmoothPlastic or Enum.Material.Glass })
end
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
local function winTall(M, x, y, zf, w, h, pal, opt)
	opt = opt or {}
	local dark, light = hex(pal[2]), hex(pal[3])
	glass(M, x - w / 2, y, zf - 0.05, x + w / 2, y + h, zf, wantLit(x, y))
	Bx(M, "Jambage", x - w / 2 - 0.5, y, zf - 0.4, x - w / 2, y + h, zf, dark)
	Bx(M, "Jambage", x + w / 2, y, zf - 0.4, x + w / 2 + 0.5, y + h, zf, dark)
	Bx(M, "Linteau", x - w / 2 - 0.6, y + h, zf - 0.5, x + w / 2 + 0.6, y + h + 0.7, zf, dark)
	if opt.volets then
		for _, sx in { -1, 1 } do
			local a = x + sx * (w / 2 + 0.5)
			Bx(M, "Volet", math.min(a, a + sx * 1.2), y, zf - 0.3, math.max(a, a + sx * 1.2), y + h, zf - 0.1, dark, { studs = true })
		end
	end
	if opt.balconnet then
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
-- bow-window en saillie de 1,5 sur plusieurs étages
local function bow(M, x, w, rows, h, zf, pal)
	local fond, dark, light = hex(pal[1]), hex(pal[2]), hex(pal[3])
	local d = 1.5
	local y0, y1 = rows[1] - 0.6, rows[#rows] + h + 0.4
	Bx(M, "Bow_Socle", x - w / 2 - 0.3, y0 - 0.6, zf - d - 0.3, x + w / 2 + 0.3, y0, zf, light)
	Bx(M, "Bow_Toit", x - w / 2 - 0.3, y1, zf - d - 0.3, x + w / 2 + 0.3, y1 + 0.7, zf, dark)
	for _, sx in { -1, 1 } do
		Bx(M, "Bow_Montant", x + sx * w / 2 - 0.2, y0, zf - d, x + sx * w / 2 + 0.2, y1, zf - d + 0.4, dark)
	end
	for i, y in rows do
		local on = wantLit(x, y)
		glass(M, x - w / 2 + 0.2, y, zf - d + 0.1, x + w / 2 - 0.2, y + h, zf - d + 0.2, on)
		Bx(M, "Bow_Meneau", x - 0.15, y, zf - d + 0.05, x + 0.15, y + h, zf - d + 0.25, dark)
		for _, sx in { -1, 1 } do glass(M, x + sx * w / 2 - 0.05, y, zf - d + 0.4, x + sx * w / 2 + 0.05, y + h, zf, on) end
		if i < #rows then Bx(M, "Bow_Allege", x - w / 2 + 0.2, y + h, zf - d + 0.05, x + w / 2 - 0.2, rows[i + 1], zf - d + 0.25, fond, { studs = true }) end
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
local function clim(M, x, y, zf) Bx(M, "Clim", x - 1.1, y - 0.8, zf - 1.2, x + 1.1, y + 0.8, zf - 0.4, hex("b9bec6")) Bx(M, "Clim_Grille", x - 0.8, y - 0.55, zf - 1.26, x + 0.8, y + 0.55, zf - 1.2, hex("7d838e")) end
local function linge(M, x0, x1, y, zf)
	Bx(M, "Fil", x0, y - 0.04, zf - 1.44, x1, y + 0.04, zf - 1.36, hex("8a8f99"))
	local cols = { CREME, hex("59c9f2"), CREME, hex("ffd23f") }
	local n = math.max(3, math.floor((x1 - x0) / 2.6))
	for k = 0, n - 1 do local lx = x0 + (k + 0.5) * (x1 - x0) / n Bx(M, "Linge", lx - 0.55, y - 1.45, zf - 1.45, lx + 0.55, y - 0.05, zf - 1.35, cols[k % 4 + 1]) end
end
local function drain(M, x, y0, y1, zf) Bx(M, "Gouttiere", x - 0.22, y0, zf - 0.7, x + 0.22, y1, zf - 0.26, hex("8a8f99")) end
local function antenna(M, x, y, z)
	Bx(M, "Antenne_Mat", x - 0.18, y, z - 0.18, x + 0.18, y + 8, z + 0.18, IRON)
	Bx(M, "Antenne_Barre", x - 1.8, y + 5.6, z - 0.12, x + 1.8, y + 5.85, z + 0.12, IRON)
	P(M, "Antenne_Feu", Vector3.new(0.6, 0.6, 0.6), Vector3.new(x, y + 8.3, z), rgb(255, 60, 50), { shape = Enum.PartType.Ball, mat = Enum.Material.Neon, noShadow = true })
end
local function chimney(M, x, y, z, col, pots)
	Bx(M, "Cheminee", x - 0.9, y, z - 0.7, x + 0.9, y + 4.6, z + 0.7, col, { studs = true })
	if pots then
		for _, dx in { -0.45, 0.45 } do vcyl(M, "Cheminee_Pot", x + dx, y + 4.6, y + 6, z, 0.6, POTERIE) end
	else
		Bx(M, "Cheminee_Pots", x - 0.75, y + 4.6, z - 0.45, x + 0.75, y + 5.3, z + 0.45, POTERIE)
	end
end
local function mur(M, x0, x1, y0, y1, zf, depth, pal) Bx(M, "Mur", x0, y0, zf, x1, y1, zf + depth, hex(pal[1]), { studs = true }) end

local BASE, FRONT = 34.3, 51.9
-- ordre (29/11) : abricot, indigo, framboise, sauge, Sienne ; la framboise passe au-dessus de l'enseigne KIOSK
local W = { 20, 30, 23, 24, 21.8 }
local H = { 70, 80, 60, 60, 70 }
local POS_INDIGO, POS_FRAMBOISE = 2, 3
local cuts = { 1636.6 } for i = 1, 5 do cuts[i + 1] = cuts[i] + W[i] end
local ROWS = { 37.4, 44.4, 51.4 }
local BLADE_X = 1640.5 -- enseigne drapeau du Kiosque (x 1639,9 à 1641,1, z jusqu'à 56,5 dans ce repère)

do -- T1 abricot 70, bow-windows, en retrait derrière l'enseigne drapeau
	local pal, x0, x1, zf, h = PAL.T1, cuts[1], cuts[2], 57, H[1]
	local M = Instance.new("Model") M.Name = "T1_Abricot_70_BowWindows" M.Parent = C
	mur(M, x0, x1, BASE, h, zf, 9, pal) socle(M, x0, x1, BASE, zf, 9)
	for _, x in { x0 + 7.2, x1 - 0.6 } do pilier(M, x, BASE + 2.35, h - 1.6, zf, pal) end
	for _, c in { x0 + 10.4, x0 + 16.2 } do
		for _, dx in { -1.1, 1.1 } do winTall(M, c + dx, ROWS[1], zf, 1.6, 4.6, pal) end
		store(M, c - 2.3, c + 2.3, ROWS[1] + 6.9, zf, hex("d94f7a"))
		bow(M, c, 4.4, { 44.4, 51.4 }, 5, zf, pal)
		for _, dx in { -1.1, 1.1 } do winTall(M, c + dx, 58.4, zf, 1.6, 4.6, pal) end
		for _, dx in { -1.1, 1.1 } do winTall(M, c + dx, 64.6, zf, 1.6, 2.4, pal) end
	end
	-- pan aveugle derrière l'enseigne drapeau : seulement une gouttière et un cordon
	Bx(M, "Cordon", x0, 50.3, zf - 0.3, x0 + 6.6, 50.8, zf, hex(pal[3]))
	drain(M, x0 + 6, BASE + 2.4, h - 1.6, zf)
	cornice(M, x0, x1, h, zf, 9, pal) parapet(M, x0, x1, h, zf, 9, pal)
	chimney(M, x0 + 4, h + 1.2, zf + 6, hex(pal[2]))
	clim(M, x0 + 3.4, 58.4, zf)
end
do -- T2 framboise 60, pignon à redents, fenêtres hautes, linge
	local pal, x0, x1, zf, h = PAL.T2, cuts[POS_FRAMBOISE], cuts[POS_FRAMBOISE + 1], FRONT, H[POS_FRAMBOISE]
	local M = Instance.new("Model") M.Name = "T3_Framboise_60_Redents" M.Parent = C
	local cx = (x0 + x1) / 2
	mur(M, x0, x1, BASE, h, zf, 9, pal) socle(M, x0, x1, BASE, zf, 9)
	for f, y in ipairs(ROWS) do
		for k, x in { x0 + 3, x0 + 8.4, x1 - 8.4, x1 - 3 } do winTall(M, x, y, zf, 2.2, 5.2, pal, { balconnet = (f + k) % 3 == 0 }) end
	end
	linge(M, x0 + 1.6, x1 - 1.6, ROWS[2] + 6.6, zf)
	Bx(M, "Cordon", x0 - 0.2, h - 0.8, zf - 0.6, x1 + 0.2, h, zf + 9, hex(pal[2]))
	local step, rise = 2.6, 2.4
	for k = 0, 3 do
		local a0, a1, yb = x0 + k * step, x1 - k * step, h + k * rise
		Bx(M, "Pignon", a0, yb, zf, a1, yb + rise, zf + 1.4, hex(pal[1]), { studs = true })
		Bx(M, "Pignon_Couvre", a0 - 0.25, yb + rise, zf - 0.35, a1 + 0.25, yb + rise + 0.45, zf + 1.6, hex(pal[3]))
	end
	P(M, "Oculus_Tableau", Vector3.new(0.1, 3.4, 3.4), CFrame.new(cx, h + 4.2, zf - 0.05) * CFrame.Angles(0, math.pi / 2, 0), hex(pal[2]), { shape = Enum.PartType.Cylinder })
	local on = wantLit(cx, h + 4)
	P(M, "Vitre_Oculus", Vector3.new(0.06, 2.4, 2.4), CFrame.new(cx, h + 4.2, zf - 0.12) * CFrame.Angles(0, math.pi / 2, 0), on and LIT or GLASS, { shape = Enum.PartType.Cylinder, mat = on and Enum.Material.SmoothPlastic or Enum.Material.Glass })
	parapet(M, x0, x1, h, zf + 1.4, 7.6, pal)
	drain(M, x1 - 0.4, BASE + 2.4, h - 0.8, zf)
end
do -- T3 indigo 80, arcs, loggia à colonnes sur les 2 derniers étages
	local pal, x0, x1, zf, h = PAL.T3, cuts[POS_INDIGO], cuts[POS_INDIGO + 1], FRONT, H[POS_INDIGO]
	local M = Instance.new("Model") M.Name = "T2_Indigo_80_Loggia" M.Parent = C
	local cx = (x0 + x1) / 2
	local dark, light = hex(pal[2]), hex(pal[3])
	mur(M, x0, x1, BASE, 64, zf, 9, pal) socle(M, x0, x1, BASE, zf, 9)
	for _, x in { x0 + 0.6, cx, x1 - 0.6 } do pilier(M, x, BASE + 2.35, 62.4, zf, pal) end
	for _, y in { 37.4, 44.4, 51.4, 58.0 } do
		for i = 0, 7 do
			local x = x0 + 2.6 + i * 3.55
			if math.abs(x - cx) > 1.2 then winArc(M, x, y, zf, 2.1, y == 58.0 and 3 or 3.6, pal) end
		end
	end
	cornice(M, x0, x1, 64, zf, 9, pal)
	-- loggia : mur du fond en retrait de 3, colonnes claires devant
	local zl = zf + 3
	Bx(M, "Loggia_Sol", x0, 63.6, zf - 0.2, x1, 64.3, zl, light)
	mur(M, x0 + 1, x1 - 1, 64.3, 77.4, zl, 6, pal)
	for _, y in { 65.6, 71.4 } do for i = 0, 6 do winArc(M, x0 + 3.2 + i * 3.93, y, zl, 2, 3.2, pal) end end
	Bx(M, "Loggia_Joue", x0, 64.3, zf, x0 + 1, 77.4, zf + 9, hex(pal[1]), { studs = true })
	Bx(M, "Loggia_Joue", x1 - 1, 64.3, zf, x1, 77.4, zf + 9, hex(pal[1]), { studs = true })
	Bx(M, "Loggia_Garde", x0 + 1, 64.3, zf, x1 - 1, 65.5, zf + 0.5, dark)
	Bx(M, "Loggia_Main", x0 + 1, 65.5, zf - 0.1, x1 - 1, 65.8, zf + 0.6, light)
	Bx(M, "Loggia_Plancher", x0 + 1, 70.6, zf, x1 - 1, 71.0, zl, dark)
	Bx(M, "Loggia_Garde", x0 + 1, 71.0, zf, x1 - 1, 72.1, zf + 0.4, dark)
	for i = 0, 7 do
		local x = x0 + 1.9 + i * (x1 - x0 - 3.8) / 7
		vcyl(M, "Colonne", x, 64.3, 76.6, zf + 0.6, 1.0, light)
		Bx(M, "Colonne_Chapiteau", x - 0.7, 76.6, zf - 0.1, x + 0.7, 77.4, zf + 1.3, light)
	end
	Bx(M, "Entablement", x0 - 0.2, 77.4, zf - 0.5, x1 + 0.2, 78.4, zf + 9, dark)
	mur(M, x0, x1, 78.4, h, zf, 9, pal)
	cornice(M, x0, x1, h, zf, 9, pal) parapet(M, x0, x1, h, zf, 9, pal)
	antenna(M, cx + 6, h + 1.2, zf + 6)
	clim(M, x0 + 4, 50.4, zf)
end
do -- T4 vert sauge 60, fenêtres à volets, toit-terrasse avec pergola
	local pal, x0, x1, zf, h = PAL.T4, cuts[4], cuts[5], FRONT, H[4]
	local M = Instance.new("Model") M.Name = "T4_Sauge_60_Pergola" M.Parent = C
	mur(M, x0, x1, BASE, h, zf, 9, pal) socle(M, x0, x1, BASE, zf, 9)
	for _, x in { x0 + 0.6, x1 - 0.6 } do pilier(M, x, BASE + 2.35, h - 1.6, zf, pal) end
	for _, y in ROWS do for _, x in { x0 + 4, x0 + 9.4, x1 - 9.4, x1 - 4 } do winTall(M, x, y, zf, 2, 5, pal, { volets = true }) end end
	cornice(M, x0, x1, h, zf, 9, pal) parapet(M, x0, x1, h, zf, 9, pal)
	local a0, a1, b0, b1 = x0 + 2.4, x1 - 2.4, zf + 1.4, zf + 7.6
	for _, px in { a0, (a0 + a1) / 2, a1 } do for _, pz in { b0, b1 } do Bx(M, "Pergola_Poteau", px - 0.25, h, pz - 0.25, px + 0.25, h + 5.4, pz + 0.25, WOOD) end end
	for _, pz in { b0, b1 } do Bx(M, "Pergola_Poutre", a0 - 0.6, h + 5.4, pz - 0.3, a1 + 0.6, h + 5.9, pz + 0.3, WOOD) end
	for k = 0, 9 do local sx = a0 + k * (a1 - a0) / 9 Bx(M, "Pergola_Latte", sx - 0.15, h + 5.9, b0 - 0.8, sx + 0.15, h + 6.2, b1 + 0.8, WOOD) end
	for k = 0, 10 do
		local bx = a0 + k * (a1 - a0) / 10
		local sag = 0.6 * math.sin(math.pi * (k % 5) / 5)
		P(M, "Guirlande_Ampoule", Vector3.new(0.45, 0.45, 0.45), Vector3.new(bx, h + 5.1 - sag, b0 - 0.1), hex("ffd68c"), { shape = Enum.PartType.Ball, mat = Enum.Material.Neon, noShadow = true })
	end
	for _, px in { a0 + 1.2, (a0 + a1) / 2 + 2.4, a1 - 1 } do
		Bx(M, "Pot", px - 0.7, h, b0 + 0.4, px + 0.7, h + 1.2, b0 + 1.8, POTERIE)
		Bx(M, "Plante", px - 0.9, h + 1.2, b0 + 0.2, px + 0.9, h + 2.8, b0 + 2, FEUILLE, { studs = true })
	end
end
do -- T5 terre de Sienne 70, briques vernissées en bandes, fenêtres hautes, stores vert bouteille
	local pal, x0, x1, zf, h = PAL.T5, cuts[5], cuts[6], FRONT, H[5]
	local M = Instance.new("Model") M.Name = "T5_Sienne_70_Vernissee" M.Parent = C
	mur(M, x0, x1, BASE, h, zf, 9, pal) socle(M, x0, x1, BASE, zf, 9)
	for _, x in { x0 + 0.6, x1 - 0.6 } do pilier(M, x, BASE + 2.35, h - 1.6, zf, pal) end
	local rows = { 37.4, 44.4, 51.4, 58.4 }
	for _, y in rows do for _, x in { x0 + 3.4, x0 + 8.4, x1 - 8.4, x1 - 3.4 } do winTall(M, x, y, zf, 2.2, 5, pal) end end
	for _, y in { 50.25, 64.25 } do
		Bx(M, "Bande_Vernissee", x0 + 1.2, y, zf - 0.25, x1 - 1.2, y + 0.9, zf, hex("3f4c8f"), { studs = true })
	end
	for _, x in { x0 + 3.4, x0 + 8.4, x1 - 8.4, x1 - 3.4 } do store(M, x - 1.5, x + 1.5, rows[1] + 7.6, zf, hex("2f6b55")) end
	for _, x in { x0 + 5.9, x1 - 5.9 } do winArc(M, x, 65.4, zf, 2, 2.2, pal) end
	cornice(M, x0, x1, h, zf, 9, pal) parapet(M, x0, x1, h, zf, 9, pal)
	chimney(M, x0 + 5, h + 1.2, zf + 6, hex(pal[2])) chimney(M, x1 - 4, h + 1.2, zf + 6.4, hex(pal[2]))
	drain(M, x1 - 0.3, BASE + 2.4, h - 1.6, zf)
end
do -- voisins
	local zf = 62
	local pal, x0, x1 = PAL.Hub, 1626, 1636.6
	local M = Instance.new("Model") M.Name = "Voisin_Hub_Pierre_80_PanCoupe" M.Parent = C
	local r = 3
	Bx(M, "Pied", x0, 0, zf - 0.3, x1, 1, zf + 14, hex("2b2e40"))
	Bx(M, "Mur", x0 + r, 0, zf, x1, 72, zf + 14, hex(pal[1]), { studs = true })
	Bx(M, "Mur", x0, 0, zf + r, x0 + r, 72, zf + 14, hex(pal[1]), { studs = true })
	vcyl(M, "Angle_Arrondi", x0 + r, 0, 72, zf + r, 2 * r, hex(pal[1]), { studs = true })
	socle(M, x0 + r, x1, 1, zf, 14)
	vcyl(M, "Angle_Socle", x0 + r, 1, 3, zf + r, 2 * r + 0.6, SOCLE, { studs = true })
	for y = 5, 61, 7 do for _, x in { x0 + 5, x0 + 8.3 } do winArc(M, x, y, zf, 2, 3.8, pal) end end
	pilier(M, x1 - 0.6, 3.4, 70.4, zf, pal)
	cornice(M, x0 + r, x1, 72, zf, 14, pal)
	vcyl(M, "Angle_Corniche", x0 + r, 70.4, 72, zf + r, 2 * r + 1, hex(pal[3]))
	Bx(M, "Attique", x0 + r + 0.4, 72, zf + 1.8, x1 - 0.4, 78, zf + 12, hex(pal[1]), { studs = true })
	parapet(M, x0 + r + 0.4, x1 - 0.4, 78, zf + 1.8, 10.2, pal)
	vcyl(M, "Coupole_Tambour", x0 + r, 72, 77.6, zf + r, 2 * r - 0.6, hex(pal[2]), { studs = true })
	P(M, "Coupole", Vector3.new(2 * r, 2 * r, 2 * r), Vector3.new(x0 + r, 77.6, zf + r), ZINC, { shape = Enum.PartType.Ball })
	Bx(M, "Coupole_Epi", x0 + r - 0.15, 80.4, zf + r - 0.15, x0 + r + 0.15, 82.4, zf + r + 0.15, IRON)
	local pal2, a0, a1 = PAL.Londres, 1755.4, 1762
	local N = Instance.new("Model") N.Name = "Voisin_Londres_Bouteille_60_Victorienne" N.Parent = C
	local cx = (a0 + a1) / 2
	Bx(N, "Pied", a0, 0, zf - 0.3, a1, 1, zf + 14, hex("2b2e40"))
	Bx(N, "Mur", a0, 0, zf, a1, 60, zf + 14, hex(pal2[1]), { studs = true })
	Bx(N, "Boutique_Vitrine", a0 + 1.2, 1.4, zf - 0.1, a1 - 1.2, 10.4, zf, GLASS, { mat = Enum.Material.Glass })
	Bx(N, "Boutique_Bandeau", a0 + 0.6, 10.4, zf - 0.8, a1 - 0.6, 12.6, zf, hex(pal2[2]))
	Bx(N, "Boutique_Corniche", a0 + 0.3, 12.6, zf - 1.2, a1 - 0.3, 13.2, zf, hex(pal2[3]))
	for _, x in { a0 + 0.6, a1 - 0.6 } do Bx(N, "Pilastre", x - 0.6, 0, zf - 0.6, x + 0.6, 58.4, zf, hex(pal2[2]), { studs = true }) end
	for y = 15, 51, 7 do winTall(N, cx, y, zf, 2.2, 4.6, pal2) end
	cornice(N, a0, a1, 60, zf, 14, pal2) parapet(N, a0, a1, 60, zf, 14, pal2)
	chimney(N, cx - 1.4, 61.2, zf + 7, hex(pal2[2]), true) chimney(N, cx + 1.6, 61.2, zf + 10, hex(pal2[2]), true)
end
local pil = Instance.new("Model") pil.Name = "Piliers_Joints" pil.Parent = C
local ORDER = { PAL.T1, PAL.T3, PAL.T2, PAL.T4, PAL.T5 }
for i = 3, 5 do pilier(pil, cuts[i], BASE + 2.35, math.min(H[i - 1], H[i]) - 1.6, FRONT, ORDER[i]) end

-- miroir sur z = 0 : position z → −z ; rotation S·R·Lx (S = diag(1,1,−1), Lx = diag(−1,1,1))
local n, lit, white = 0, 0, 0
for _, p in C:GetDescendants() do
	if p:IsA("BasePart") then
		local c = p.CFrame
		local pos, rv, uv, bv = c.Position, c.RightVector, c.UpVector, -c.LookVector
		p.CFrame = CFrame.fromMatrix(Vector3.new(pos.X, pos.Y, -pos.Z), Vector3.new(-rv.X, -rv.Y, rv.Z), Vector3.new(uv.X, uv.Y, -uv.Z), Vector3.new(bv.X, bv.Y, -bv.Z))
		p.CanQuery = false p.CanTouch = false
		n += 1
		if p.Color == LIT and p.Name:match("^Vitre") then lit += 1 end
		if p.Color == Color3.new(1, 1, 1) then white += 1 end
	end
end
C.Parent = root
local vit = 0 for _, p in C:GetDescendants() do if p:IsA("BasePart") and p.Name:match("^Vitre") then vit += 1 end end
local tot = 0 for _, d in root:GetDescendants() do if d:IsA("BasePart") then tot += 1 end end
return string.format("coque sud : %d pièces (blanc %d) ; vitres allumées %d sur %d ; _PROTO_ZONE1 : %d parts", n, white, lit, vit, tot)
