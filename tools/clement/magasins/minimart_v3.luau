--!nocheck
-- minimart_v3.luau — intérieur du Mini Mart, v3 (29/11, retour de Clément sur la planche v2 :
-- « les box sont encore trop cachées », « il te faut d'autres textures »).
--   1. Les colis sautent aux yeux : chaque tête de gondole tournée vers l'entrée devient un présentoir à colis
--      (socle blanc de 4,3, colis posé dessus à l'air libre, grand fond jaune uni jusqu'à 9,6, liseré lumineux, spot).
--      Les gondoles descendent à 4 studs : les colis et leurs fonds dépassent des rayons, on les compte depuis le seuil.
--   2. Les rayons se calment : produits en tons doux, métal gris clair, plus d'enseignes saturées au-dessus des gondoles ;
--      les panneaux d'allée deviennent blancs, le bandeau des murs bleu nuit. Le jaune est réservé aux colis.
--   3. Textures variées (tuiles locales du chef 3D) : posées par minimart_v3_textures.luau quand elles sont livrées.
-- Refait seulement Interior/Mobilier et Interior/Habillage_Haut de Workspace/_PROTO_MAGASINS/PROTO_MAG_MiniMart ;
-- les ShelfSlot_01 à _10 sont gardés (rangés sur Floor puis reposés). Allées de 8 et ronde (x = ±24) libres.
-- Sans Highlight, sans script. Idempotent.
local function hex(h) return Color3.fromHex(h) end
local m = workspace._PROTO_MAGASINS.PROTO_MAG_MiniMart
local P0 = m:GetPivot().Position
local C_CEIL = 24
local NF = Enum.NormalId

-- ShelfSlots : on les met à l'abri sur Floor avant de refaire le mobilier
local SLOTS = {}
for _, d in m:GetDescendants() do
	if d:IsA("Attachment") and d.Name:match("^ShelfSlot_%d+$") then
		local n = tonumber(d.Name:match("%d+"))
		local wc = d.WorldCFrame
		SLOTS[n] = { a = d, r = wc - wc.Position }
		d.Parent = m.Floor
		d.WorldCFrame = wc
	end
end
for _, nm in { "Mobilier", "Habillage_Haut" } do local o = m.Interior:FindFirstChild(nm) if o then o:Destroy() end end
local ap = m:FindFirstChild("_Colis_Apercu") if ap then ap:Destroy() end

local PARENT
local function P(name, x0, y0, z0, x1, y1, z1, color, opt)
	opt = opt or {}
	local p = Instance.new("Part") p.Name = name p.Anchored = true
	p.Size = Vector3.new(math.max(0.05, math.abs(x1 - x0)), math.max(0.05, math.abs(y1 - y0)), math.max(0.05, math.abs(z1 - z0)))
	p.CFrame = CFrame.new(P0 + Vector3.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2))
	p.Color = color p.Material = opt.mat or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth
	if opt.tr then p.Transparency = opt.tr end
	if opt.deco then p.CanCollide = false p.CastShadow = false p.CanTouch = false end
	p.Parent = opt.parent or PARENT
	return p
end
local function PC(name, size, cf, color, opt)
	opt = opt or {}
	local p = Instance.new("Part") p.Name = name p.Anchored = true p.Size = size
	p.CFrame = CFrame.new(P0) * cf
	p.Color = color p.Material = opt.mat or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth
	if opt.shape then p.Shape = opt.shape end
	if opt.deco then p.CanCollide = false p.CastShadow = false p.CanTouch = false end
	p.Parent = opt.parent or PARENT
	return p
end
local function vcyl(name, x, y0, y1, z, dia, color, opt) return PC(name, Vector3.new(y1 - y0, dia, dia), CFrame.new(x, (y0 + y1) / 2, z) * CFrame.Angles(0, 0, math.rad(90)), color, opt) end
local function ball(name, x, y, z, d, color, opt) opt = opt or {} opt.shape = Enum.PartType.Ball return PC(name, Vector3.new(d, d, d), CFrame.new(x, y, z), color, opt) end
local function slot(n, part, x, y, z)
	local s = SLOTS[n] if not s then return end
	s.a.Parent = part
	s.a.WorldCFrame = CFrame.new(P0 + Vector3.new(x, y, z)) * s.r
end
local D = { deco = true }

local MOB = Instance.new("Model") MOB.Name = "Mobilier"
PARENT = MOB
-- palette calme pour les rayons ; le jaune et le blanc vif sont pour les colis
local METAL, METAL_D, BOARD = hex("c8cdd3"), hex("5b6470"), hex("e9ecef")
-- tons moyens (29/11 : les pastels d'abord essayés donnaient des rayons qui paraissaient vides sous la lumière bleutée)
local CALM = { hex("d9a87c"), hex("7fa9c9"), hex("8fbf7f"), hex("d98f8a"), hex("d4bd6e"), hex("a493cf"), hex("e9e2d2"), hex("79b3a6") }
local STRIP = { hex("b9c4ce"), hex("c9bfae"), hex("b8c7b5"), hex("cbb8b8") }
local YEL, YEL_L, WHITE, SPOT = hex("ffd23f"), hex("fff3b0"), hex("f7f5ef"), hex("fff1c9")
local seed = 11
local function rnd() seed = (seed * 1103515245 + 12345) % 2147483648 return seed / 2147483648 end
local function pick(t) return t[1 + math.floor(rnd() * #t) % #t] end

-- rangée de produits bas (tablettes de gondole basse), face en x = xf tournée vers s, le long de z
local function rangee(xf, s, y, z0, z1, kind, depth, hmax)
	local xa, xb = xf - s * 0.1, xf - s * (0.1 + depth)
	local z = z0 + 0.15
	while z < z1 - 0.6 do
		local col = pick(CALM)
		if kind == "bocaux" then
			local d = 0.95
			if z + d > z1 - 0.1 then break end
			vcyl("Produit_Bocal", (xa + xb) / 2, y, y + math.min(hmax, 0.9 + math.floor(rnd() * 3) * 0.15), z + d / 2, d, col, D)
			z += d + 0.15
		else
			local w = kind == "sachets" and (1.6 + math.floor(rnd() * 2) * 0.4) or (1.0 + math.floor(rnd() * 3) * 0.25)
			if z + w > z1 - 0.1 then w = z1 - 0.1 - z if w < 0.7 then break end end
			local h = kind == "sachets" and math.min(hmax, 0.7 + rnd() * 0.2) or math.min(hmax, 1.0 + math.floor(rnd() * 3) * 0.15)
			P("Produit_" .. (kind == "sachets" and "Sachet" or "Boite"), math.min(xa, xb), y, z, math.max(xa, xb), y + h, z + w, col, D)
			if kind == "boites" and rnd() < 0.5 then
				P("Produit_Bandeau", xf - s * 0.06, y + h * 0.5, z + 0.12, xf - s * 0.1, y + h * 0.72, z + w - 0.12, WHITE, D)
			end
			z += w + 0.12
		end
	end
end
local function bordPrix(xf, s, y, z0, z1, col)
	P("Etiquettes_Prix", math.min(xf, xf + s * 0.08), y - 0.3, z0, math.max(xf, xf + s * 0.08), y, z1, col, D)
end
-- présentoir à colis : socle blanc, colis à l'air libre, grand fond jaune, liseré lumineux, spot ; face −z en z = z0
local function presentoir(n, x0, x1, z0, depth, top)
	local cx = (x0 + x1) / 2
	top = top or 4.3
	local socle = P("Presentoir_Socle", x0, 0.45, z0, x1, top, z0 + depth, WHITE)
	P("Presentoir_Plinthe", x0 - 0.05, 0.45, z0 - 0.08, x1 + 0.05, 0.95, z0 + depth, METAL_D, D)
	P("Presentoir_Bord", x0 - 0.08, top - 0.35, z0 - 0.1, x1 + 0.08, top, z0 + depth, YEL, D)
	P("Presentoir_Liseré", x0 + 0.1, top - 0.5, z0 - 0.14, x1 - 0.1, top - 0.38, z0 - 0.08, YEL_L, { deco = true, mat = Enum.Material.Neon })
	-- grand fond uni à l'arrière du socle, cadre blanc
	P("Presentoir_Fond", x0 + 0.15, top, z0 + depth - 0.3, x1 - 0.15, 9.6, z0 + depth, YEL)
	P("Presentoir_Fond_Cadre", x0 + 0.05, 9.6, z0 + depth - 0.35, x1 - 0.05, 9.9, z0 + depth, WHITE, D)
	for _, x in { x0 + 0.05, x1 - 0.25 } do P("Presentoir_Fond_Cadre", x, top, z0 + depth - 0.35, x + 0.2, 9.6, z0 + depth - 0.3, WHITE, D) end
	-- spot sur une potence, au-dessus du colis
	P("Presentoir_Potence", cx - 0.1, 8.9, z0 + 0.9, cx + 0.1, 9.1, z0 + depth - 0.3, METAL_D, D)
	local lamp = P("Presentoir_Spot", cx - 0.35, 8.6, z0 + 0.7, cx + 0.35, 9.1, z0 + 1.3, METAL_D, D)
	local sp = Instance.new("SpotLight") sp.Face = NF.Bottom sp.Angle = 55 sp.Range = 8 sp.Brightness = 3 sp.Color = SPOT sp.Shadows = false sp.Parent = lamp
	P("Presentoir_Spot_Lampe", cx - 0.25, 8.5, z0 + 0.8, cx + 0.25, 8.6, z0 + 1.2, SPOT, { deco = true, mat = Enum.Material.Neon })
	-- étiquette jaune sur la face avant du socle
	P("Presentoir_Etiquette", cx - 0.9, 2.4, z0 - 0.1, cx + 0.9, 3.3, z0, YEL, D)
	slot(n, socle, cx, top, z0 + 1.1)
	return socle
end
-- gondole basse double (4 de large, 4 de haut), présentoir à colis sur la tête avant si n
local LEVELS = { 1.0, 2.5 }
local KINDS = { "sachets", "bocaux", "boites" }
local function gondole(x0, x1, z0, z1, ci, n)
	local cx = (x0 + x1) / 2
	local depthCap = 2.6
	local zA = n and (z0 + depthCap) or z0
	P("Gondole_Socle", x0, 0.45, zA, x1, 1.0, z1, METAL_D)
	P("Gondole_Dos", cx - 0.15, 1.0, zA, cx + 0.15, 4.0, z1, METAL)
	P("Gondole_Dessus", x0, 3.85, zA, x1, 4.0, z1, METAL)
	for _, s in { -1, 1 } do
		local xf = s < 0 and x0 or x1
		local xIn = cx + s * 0.15
		for i, y in LEVELS do
			if i > 1 then P("Gondole_Tablette", math.min(xf, xIn), y - 0.15, zA, math.max(xf, xIn), y, z1, BOARD) end
			bordPrix(xf, s, y, zA, z1, i == 1 and METAL_D or STRIP[ci])
			rangee(xf, s, y, zA, z1, KINDS[(i + (s > 0 and 1 or 0) + ci) % 3 + 1], 1.55, 1.3)
		end
	end
	P("Gondole_Joue", x0, 1.0, z1 - 0.25, x1, 4.0, z1, METAL)
	if n then presentoir(n, x0, x1, z0, depthCap)
	else P("Gondole_Joue", x0, 1.0, z0, x1, 4.0, z0 + 0.25, METAL) end
end
local GX = { { -20, -16 }, { -8, -4 }, { 4, 8 }, { 16, 20 } }
for i, g in GX do
	gondole(g[1], g[2], -20, -4, i, 1 + i)          -- colis 02 à 05, présentoirs vus de l'entrée
	gondole(g[1], g[2], 4, 22, (i % 4) + 1, 5 + i)   -- colis 06 à 09, présentoirs vus par-dessus les gondoles basses
	task.wait()
end

-- frigos le long des murs (gauche et fond), inox et verre, bouteilles en tons doux
local INOX, NEON = hex("a9b1ba"), hex("eef7ff")
local BOT = { hex("6f9fc4"), hex("d49a6a"), hex("7fb874"), hex("d4857f"), hex("9c8cc8") }
local function frigo(u0, u1, along)
	local function B(nm, a0, y0, b0, a1, y1, b1, col, opt)
		if along == "z" then return P(nm, -34.5 - b1, y0, a0, -34.5 - b0, y1, a1, col, opt) end
		return P(nm, a0, y0, 49.5 + b0, a1, y1, 49.5 + b1, col, opt)
	end
	B("Frigo_Montant", u0, 0.45, 0, u0 + 0.4, 12.2, 2.9, INOX)
	B("Frigo_Socle", u0 + 0.4, 0.45, 0, u1, 1.3, 2.9, METAL_D)
	B("Frigo_Fronton", u0 + 0.4, 11.4, -0.3, u1, 13, 2.9, INOX)
	B("Frigo_Lumiere", u0 + 0.6, 11.1, 0.3, u1 - 0.2, 11.35, 2.4, NEON, { deco = true, mat = Enum.Material.Neon })
	B("Frigo_Fond", u0 + 0.4, 1.3, 2.6, u1, 11.4, 2.9, hex("e3e8ec"))
	local col = BOT[1]
	for j, y in { 1.3, 3.8, 6.3, 8.8 } do
		if j > 1 then B("Frigo_Etagere", u0 + 0.4, y - 0.15, 0.2, u1, y, 2.6, hex("c7ced5")) end
		local k = 0
		for a = u0 + 0.9, u1 - 1.1, 1.75 do
			k += 1
			if k % 3 == 1 then col = pick(BOT) end
			local bx, bz
			if along == "z" then bx, bz = -36, a + 0.5 else bx, bz = a + 0.5, 50.9 end
			vcyl("Frigo_Bouteille", bx, y, y + 1.8, bz, 1.0, col, D)
			vcyl("Frigo_Bouchon", bx, y + 1.8, y + 2.15, bz, 0.45, col:Lerp(Color3.new(0, 0, 0), 0.3), D)
		end
	end
	B("Frigo_Porte", u0 + 0.4, 1.3, -0.15, u1, 11.4, 0, hex("dff3fb"), { tr = 0.75 })
	B("Frigo_Poignee", u1 - 1, 4.5, -0.45, u1 - 0.7, 8.5, -0.15, INOX)
end
for i = 0, 7 do frigo(-36 + i * 10, -26 + i * 10, "z") end
P("Frigo_Montant", -37.4, 0.45, 43.6, -34.5, 12.2, 44, INOX)
task.wait()
for i = 0, 3 do frigo(-30 + i * 10, -20 + i * 10, "x") end
P("Frigo_Montant", 9.6, 0.45, 49.5, 10, 12.2, 52.4, INOX)
task.wait()

-- étagères murales à droite (métal, produits doux) ; devant la 5e travée, le présentoir du colis 10
for i = 0, 7 do
	local z0, z1 = -24 + i * 8, -16 + i * 8
	P("Etagere_Mur_Dos", 37, 0.45, z0, 37.4, 9, z1, METAL)
	P("Etagere_Mur_Montant", 34.6, 0.45, z0, 37, 9, z0 + 0.3, METAL_D)
	P("Etagere_Mur_Socle", 34.6, 0.45, z0 + 0.3, 37, 1.0, z1, METAL_D)
	P("Etagere_Mur_Fronton", 34.3, 9, z0, 37.4, 10.4, z1, METAL_D)
	for j, y in { 1.0, 3.3, 5.6, 7.6 } do
		if j > 1 then P("Etagere_Mur_Tablette", 34.6, y - 0.15, z0 + 0.3, 37, y, z1, BOARD) end
		bordPrix(34.6, -1, y, z0 + 0.3, z1, j == 1 and METAL_D or STRIP[(i % 4) + 1])
		rangee(34.6, -1, y, z0 + 0.3, z1, y < 7.6 and KINDS[(i + j) % 3 + 1] or "sachets", 1.9, 1.85)
	end
end
P("Etagere_Mur_Montant", 34.6, 0.45, 39.7, 37, 9, 40, METAL_D)
-- présentoir du colis 10 : socle devant la 5e travée, fond jaune contre l'étagère (hors de la ronde x 20..28)
do
	local s0 = P("Presentoir_Socle", 30.6, 0.45, 10.4, 33.6, 4.3, 13.6, WHITE)
	P("Presentoir_Bord", 30.52, 3.95, 10.32, 33.68, 4.3, 13.68, YEL, D)
	P("Presentoir_Liseré", 30.44, 3.8, 10.6, 30.5, 3.92, 13.4, YEL_L, { deco = true, mat = Enum.Material.Neon })
	P("Presentoir_Fond", 33.9, 4.3, 9.6, 34.25, 9.6, 14.4, YEL)
	P("Presentoir_Fond_Cadre", 33.85, 9.6, 9.5, 34.25, 9.9, 14.5, WHITE, D)
	local lamp = P("Presentoir_Spot", 31.8, 8.6, 11.65, 32.4, 9.1, 12.35, METAL_D, D)
	P("Presentoir_Potence", 32.4, 8.9, 11.9, 33.9, 9.1, 12.1, METAL_D, D)
	local sp = Instance.new("SpotLight") sp.Face = NF.Bottom sp.Angle = 55 sp.Range = 8 sp.Brightness = 3 sp.Color = SPOT sp.Shadows = false sp.Parent = lamp
	P("Presentoir_Etiquette", 30.5, 2.4, 11.2, 30.6, 3.3, 12.8, YEL, D)
	slot(10, s0, 32.1, 4.3, 12)
end
task.wait()

-- étal de fruits contre la façade (les fruits gardent leurs couleurs naturelles, plus douces)
local WOOD, WOOD_D = hex("c79a68"), hex("8e6a44")
local FRUITS = { { hex("f0a560"), hex("f6bf80") }, { hex("9fcf7a"), hex("b7dc95") }, { hex("e0796e"), hex("ec958b") }, { hex("efd27a"), hex("f4df9c") }, { hex("a98ccc"), hex("bea6da") }, { hex("7fba76"), hex("99c991") } }
P("Etal_Table", -34, 0.45, -51.8, -13, 2.4, -47.6, WOOD_D)
P("Etal_Gradin", -34, 2.4, -51.8, -13, 3.6, -49.9, WOOD_D)
P("Etal_Fronton", -34.2, 7.6, -52.2, -12.8, 8.8, -51.6, hex("7fa38a"))
for _, x in { -34, -13.3 } do P("Etal_Poteau", x, 0.45, -52.2, x + 0.3, 7.6, -51.8, WOOD_D) end
local fi = 0
for _, row in { { y = 2.4, z0 = -49.7, z1 = -47.8 }, { y = 3.6, z0 = -51.6, z1 = -50.0 } } do
	for x = -33.7, -16, 3.5 do
		fi = fi % #FRUITS + 1
		local f = FRUITS[fi]
		P("Cageot", x, row.y, row.z0, x + 3.3, row.y + 0.9, row.z1, WOOD)
		P("Cageot_Fruits", x + 0.15, row.y + 0.9, row.z0 + 0.15, x + 3.15, row.y + 1.1, row.z1 - 0.15, f[1], D)
		for k = 0, 2 do ball("Fruit", x + 0.7 + k * 0.95, row.y + 1.3, (row.z0 + row.z1) / 2 + (k % 2) * 0.35 - 0.15, 0.85, f[2], D) end
	end
end

-- le premier colis derrière la vitre : podium bas jaune, éclairé, dans l'axe de la vitrine (vu de la rue)
local pod = P("Podium_Vitrine", -3, 0.45, -50, 3, 1.6, -45.5, YEL)
P("Podium_Bord", -3.2, 1.6, -50.2, 3.2, 1.75, -45.3, WHITE)
local lamp = P("Podium_Spot", -0.5, C_CEIL - 0.6, -48.3, 0.5, C_CEIL - 0.15, -47.3, METAL_D)
local spot = Instance.new("SpotLight") spot.Face = NF.Bottom spot.Angle = 50 spot.Range = 26 spot.Brightness = 3 spot.Color = SPOT spot.Parent = lamp
slot(1, pod, 0, 1.75, -47.75)

-- caisse ouverte près de la porte (comptoir en bois stratifié), petit présentoir de friandises
P("Caisse_Comptoir", 26, 0.45, -46, 33, 3.45, -30, hex("a9774a"))
P("Caisse_Dessus", 25.8, 3.45, -46.2, 33.2, 3.7, -29.8, hex("e9e4da"))
P("Caisse_Tapis", 26.6, 3.7, -45.4, 28.8, 3.85, -36.5, hex("2a2d33"))
P("Caisse_Machine", 30.4, 3.7, -40.5, 32.6, 5.2, -38.3, hex("4a4f58"))
P("Caisse_Ecran", 30.8, 5.2, -40.2, 32.2, 6.4, -39.9, hex("1f2a36"))
P("Caisse_Tiroir", 25.1, 2.7, -41, 26, 3.25, -38, hex("4a4f58"))
P("Caisse_Billets", 25.2, 3.25, -40.8, 25.9, 3.4, -38.2, hex("7fa38a"))
P("Caisse_Presentoir", 25.2, 0.45, -36.2, 26, 5.2, -31, METAL_D)
for _, y in { 1.2, 2.6, 4.0 } do
	P("Caisse_Presentoir_Tablette", 24.6, y - 0.12, -36.2, 25.2, y, -31, BOARD)
	for z = -36, -32, 1.05 do P("Friandise", 24.65, y, z, 25.15, y + 0.9, z + 0.9, pick(CALM), D) end
end
for k = 0, 2 do local y = 0.45 + k * 0.5 P("Panier", 12, y, -50.5, 14.6, y + 0.5, -48.6, hex("c95b52")) end
P("Panier_Anse", 12.2, 2.0, -49.65, 14.4, 2.15, -49.45, hex("2a2d33"))
-- cartons de réassort empilés près de la réserve
for _, c in { { 2, 45, 0 }, { 5, 45.5, 0 }, { 3, 45.3, 1 } } do P("Carton", c[1], 0.45 + c[3] * 2, c[2], c[1] + 2.6, 2.45 + c[3] * 2, c[2] + 2.6, hex("c8a06a")) end
MOB.Parent = m.Interior
task.wait()

-- habillage du haut, calmé : rampes lumineuses, panneaux d'allée blancs, bandeau bleu nuit
local H = Instance.new("Model") H.Name = "Habillage_Haut"
PARENT = H
local CEIL = 23.85
for _, x in { -24, -12, 0, 12, 24 } do
	P("Rampe_Boitier", x - 0.6, CEIL - 2.3, -44, x + 0.6, CEIL - 1.9, 44, hex("dfe6ee"), D)
	local n = P("Rampe_Neon", x - 0.45, CEIL - 2.45, -43.8, x + 0.45, CEIL - 2.3, 43.8, hex("f4fbff"), { deco = true, mat = Enum.Material.Neon })
	for _, z in { -40, 0, 40 } do P("Rampe_Tige", x - 0.05, CEIL - 1.9, z - 0.05, x + 0.05, CEIL, z + 0.05, hex("8a8f99"), D) end
	local sl = Instance.new("SurfaceLight") sl.Face = NF.Bottom sl.Range = 16 sl.Brightness = 0.6 sl.Angle = 110 sl.Color = hex("f4fbff") sl.Shadows = false sl.Parent = n
end
for _, x in { -12, 0, 12 } do
	for _, z in { -12, 13 } do
		P("Panneau_Allee", x - 3.2, 12.6, z - 0.2, x + 3.2, 15.0, z + 0.2, hex("f2f4f6"), D)
		P("Panneau_Allee_Bord", x - 3.4, 15.0, z - 0.25, x + 3.4, 15.3, z + 0.25, hex("5b6470"), D)
		P("Panneau_Allee_Bandeau", x - 2.6, 13.4, z - 0.25, x + 2.6, 14.2, z + 0.25, hex("b9c4ce"), D)
		for _, dx in { -2.6, 2.6 } do P("Panneau_Allee_Cable", x + dx - 0.04, 15.3, z - 0.04, x + dx + 0.04, CEIL, z + 0.04, hex("8a8f99"), D) end
	end
end
local function bande(x0, z0, x1, z1)
	P("Bandeau_Mur", x0, 14.5, z0, x1, 17.5, z1, hex("2b3a5a"), D)
	P("Bandeau_Mur_Lisere", x0, 17.5, z0, x1, 18.0, z1, hex("f2f4f6"), D)
	P("Bandeau_Mur_Lisere", x0, 14.0, z0, x1, 14.5, z1, hex("f2f4f6"), D)
end
bande(-37.45, -52, -37.2, 52)
bande(37.2, -40, 37.45, 40)
bande(-37.2, 52.2, 11.8, 52.45)
H.Parent = m.Interior

-- colis d'aperçu sur chaque ShelfSlot (sans Highlight, renommés pour que le ContractChecker ne les lise pas)
local CS = game:GetService("CollectionService")
local RAR = { "BOX_Common", "BOX_Uncommon", "BOX_Rare", "BOX_Epic", "BOX_Common", "BOX_Rare", "BOX_Legendary", "BOX_Uncommon", "BOX_Mythic", "BOX_Common" }
local BOXES = game.ReplicatedStorage.Assets.Boxes
local f = Instance.new("Folder") f.Name = "_Colis_Apercu"
for n, s in SLOTS do
	local tpl = BOXES:FindFirstChild(RAR[n]) or BOXES:FindFirstChild("BOX_Common")
	local b = tpl:Clone()
	for _, d in b:GetDescendants() do
		for _, t in CS:GetTags(d) do CS:RemoveTag(d, t) end
		if d:IsA("Highlight") or d:IsA("LuaSourceContainer") then d:Destroy() elseif d:IsA("BasePart") then d.Anchored = true d.CanCollide = false end
	end
	for _, t in CS:GetTags(b) do CS:RemoveTag(b, t) end
	local c, sz = b:GetBoundingBox()
	local wc = s.a.WorldCFrame
	b:PivotTo(CFrame.new(wc.Position) * (wc - wc.Position) * c:ToObjectSpace(b:GetPivot()) + Vector3.new(0, sz.Y / 2, 0))
	b.Name = "PROTO_" .. b.Name
	b.Parent = f
end
f.Parent = m
for _ = 1, 5 do if _G.ZFightSafe then _G.ZFightSafe(m, true) end end
local parts, mob, sl = 0, 0, {}
for _, d in m:GetDescendants() do if d:IsA("BasePart") then parts += 1 end end
for _, d in MOB:GetDescendants() do if d:IsA("BasePart") then mob += 1 end end
for n, s in SLOTS do table.insert(sl, string.format("%02d@%s", n, s.a.Parent.Name)) end
table.sort(sl)
return string.format("Mini Mart v3 : %d pièces (mobilier %d) ; slots %s ; z-fight %s", parts, mob, table.concat(sl, " "), tostring(_G.ZFight and _G.ZFight(m, false)))
