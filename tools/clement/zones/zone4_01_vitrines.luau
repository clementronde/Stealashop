--!nocheck
-- Zone 4 Prehistoire : les deux magasins (contrat, facades, enseignes) MAMMOTH MART et REX & CO.
-- Zone 4 Prehistoire (MAP-011, etape 4), script 01. Genere par tools/clement/zones/_src_zone4/build.py : ne pas editer ici, changer les fragments *.lua de _src_zone4.
-- Coordonnees DE LA MAP (repere du placement MAP-012) : la zone 4 va de x 998 (fin de la neige de la zone 3) a x 1448 ; rue en z = 0 ; dessus du sol y = 0.
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, dans l'ordre (voir MAP-011.md). DRY_RUN = true par defaut : tout est calcule et compte, rien n'est ecrit.
-- Garde DEV par PlaceId. Sauvegarde du pilote dans ServerStorage/MapBackups/<date>_zone4_01_vitrines avant toute ecriture. ChangeHistoryService.
-- Ne touche que Workspace/_PROTO_ZONE4_PREHISTOIRE. Aucun Script, aucun Highlight, aucun tag, Lighting / Terrain / 4 dossiers d'Ironix intacts.
local DRY_RUN = true
local DATE = "2026-12-09"
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE4_PREHISTOIRE"
local X0, X1, XC = 998, 1448, 1223          -- debut, fin, centre des magasins (vitres x 1184,5 a 1261,5)
local STEP_ID, STEP_NAME = "01", "vitrines"

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[Z4 %s] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(STEP_ID, game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
local CollectionService = game:GetService("CollectionService")
note(("[Z4 %s] %s : %s"):format(STEP_ID, STEP_NAME, DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRITURE"))

local function hex(h) return Color3.fromHex(h) end
local MATS = {
	S = Enum.Material.SmoothPlastic, F = Enum.Material.Fabric, W = Enum.Material.Wood, G = Enum.Material.Grass, D = Enum.Material.Ground,
	L = Enum.Material.Slate, B = Enum.Material.Basalt, N = Enum.Material.Neon, Gl = Enum.Material.Glass, SD = Enum.Material.Sandstone, P = Enum.Material.Plastic,
}
local nParts = 0
-- mk : une piece. o = { cf, rx, ry, rz (degres), tr, coll, shadow, query, wedge }
local function mk(parent, name, cx, cy, cz, sx, sy, sz, col, mat, o)
	o = o or {}
	local p = Instance.new(o.wedge and "WedgePart" or "Part")
	p.Name = name
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = Vector3.new(sx, sy, sz)
	p.CFrame = o.cf or (CFrame.new(cx, cy, cz) * CFrame.Angles(0, math.rad(o.ry or 0), 0) * CFrame.Angles(math.rad(o.rx or 0), 0, math.rad(o.rz or 0)))
	p.Color = hex(col)
	p.Material = MATS[mat] or mat
	p.Transparency = o.tr or 0
	p.CanCollide = o.coll == true
	p.CastShadow = o.shadow == true
	p.CanQuery = o.query ~= false
	p.CanTouch = false
	p.Parent = parent
	nParts += 1
	return p
end
local function fold(parent, name)
	local f = Instance.new("Folder"); f.Name = name; f.Parent = parent
	return f
end
local function bounds(p)
	local c, s = p.CFrame, p.Size
	local r, u, l = c.RightVector, c.UpVector, c.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	local q = c.Position
	return { q.X - hx, q.X + hx, q.Y - hy, q.Y + hy, q.Z - hz, q.Z + hz }
end
local function backup(pilote)
	local mb = SS:FindFirstChild("MapBackups")
	if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
	local base = ("%s_zone4_%s_%s"):format(DATE, STEP_ID, STEP_NAME)
	local nm, k = base, 1
	while mb:FindFirstChild(nm) do k += 1; nm = base .. "_" .. k end
	local bk = pilote:Clone(); bk.Name = nm; bk.Parent = mb
	return nm, #bk:GetDescendants()
end
local function stats(root)
	local parts, scripts, highlights, tags = 0, 0, 0, 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then parts += 1 end
		if d:IsA("LuaSourceContainer") then scripts += 1 end
		if d:IsA("Highlight") then highlights += 1 end
		if #CollectionService:GetTags(d) > 0 then tags += 1 end
	end
	return parts, scripts, highlights, tags
end

-- ---------------------------------------------------------------- aides des magasins
-- Repere local d'un magasin : u = decalage en x depuis XC (est > 0), y = hauteur, d = profondeur depuis le plan de la facade (z = sg * (120 + d)).
-- sg = +1 : magasin NORD (MAMMOTH MART), la rue est du cote -z ; sg = -1 : magasin SUD (REX & CO.), la rue est du cote +z.
-- L'orientation propre de chaque piece n'est PAS miroir : les pieces tournees sont symetriques en u, ou ne servent que sur le magasin Sud (orbites).
local WEDGE_HIGH = 1           -- cote haut d'un WedgePart a plat : +Z (1) ou -Z (-1) ; mesure par detectWedge() hors DRY_RUN
local function detectWedge()
	local ok, res = pcall(function()
		local t = Instance.new("WedgePart")
		t.Anchored = true; t.Size = Vector3.new(2, 2, 2); t.CFrame = CFrame.new(0, 6000, 0); t.Parent = workspace
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Include
		rp.FilterDescendantsInstances = { t }
		local a = workspace:Raycast(Vector3.new(0, 6010, 0.7), Vector3.new(0, -20, 0), rp)
		local b = workspace:Raycast(Vector3.new(0, 6010, -0.7), Vector3.new(0, -20, 0), rp)
		t:Destroy()
		if a and b then return a.Position.Y > b.Position.Y and 1 or -1 end
		return nil
	end)
	if ok and res then return res end
	return 1
end
if not DRY_RUN then WEDGE_HIGH = detectWedge() end
note(("coin (WedgePart) : cote haut a %sZ%s."):format(WEDGE_HIGH == 1 and "+" or "-", DRY_RUN and " (suppose, mesure hors DRY_RUN)" or " (mesure)"))

-- triangle rectangle plein, extrude sur x (epaisseur th), base a y0, sommet vertical (hauteur h) du cote zHigh
local function gable(parent, name, x, y0, zLow, zHigh, h, th, col, mat)
	local len = math.abs(zHigh - zLow)
	local zc = (zLow + zHigh) / 2
	local highPlus = zHigh > zLow
	local same = (highPlus and WEDGE_HIGH == 1) or ((not highPlus) and WEDGE_HIGH == -1)
	local cf = CFrame.new(x, y0 + h / 2, zc) * (same and CFrame.identity or CFrame.Angles(0, math.pi, 0))
	return mk(parent, name, 0, 0, 0, th, h, len, col, mat, { wedge = true, cf = cf })
end

local FRONT = { [1] = "Front", [-1] = "Back" }
local function newShop(sg)
	local S = { sg = sg }
	function S.z(d) return sg * (120 + d) end
	function S.p(parent, name, u, y, d, su, sy, sd, col, mat, o)
		o = o or {}
		local o2 = {}
		for k, v in o do o2[k] = v end
		o2.cf = CFrame.new(XC + u, y, sg * (120 + d)) * CFrame.Angles(0, math.rad(o.ry or 0), 0) * CFrame.Angles(math.rad(o.rx or 0), 0, math.rad(o.rz or 0))
		return mk(parent, name, 0, 0, 0, su, sy, sd, col, mat, o2)
	end
	-- dalle inclinee dans le plan (d, y) : du point (d1, y1) au point (d2, y2), epaisseur t posee AU-DESSUS de la ligne ; ext = longueur ajoutee
	function S.beam(parent, name, u, su, d1, y1, d2, y2, t, col, mat, ext, o)
		local dd, dy = d2 - d1, y2 - y1
		local L = math.sqrt(dd * dd + dy * dy)
		local nd, ny = -dy / L, dd / L
		if ny < 0 then nd, ny = -nd, -ny end
		local md, my = (d1 + d2) / 2 + nd * t / 2, (y1 + y2) / 2 + ny * t / 2
		local dirw = Vector3.new(0, dy, sg * dd).Unit
		local pos = Vector3.new(XC + u, my, sg * (120 + md))
		local o2 = {}
		for k, v in (o or {}) do o2[k] = v end
		o2.cf = CFrame.lookAt(pos, pos + dirw)
		return mk(parent, name, 0, 0, 0, su, t, L + (ext or 0), col, mat, o2)
	end
	-- pignon lateral (coin) entre deux profondeurs ; le sommet est du cote dHigh
	function S.gable(parent, name, u, y0, dLow, dHigh, h, th, col, mat)
		return gable(parent, name, XC + u, y0, sg * (120 + dLow), sg * (120 + dHigh), h, th, col, mat)
	end
	return S
end

-- Les deux magasins face a face : MAMMOTH MART (nord) et REX & CO. (sud), choisis par Clement le 09/12.
-- Ce script pose : les pieces du CONTRAT (Window, WindowFractured, Shutter, Door, Bounds, Floor + ShelfSlot_01..10, GuardSpawn, SignPart, InfoPoint, ReqSignPoint)
-- et la facade (ailes, cadre d'os, enseigne, machoire et dents de REX). Le script 02 ajoute coque, salle, toit, defenses, crane.
-- Les modeles s'appellent GAB_Magasin_Nord / GAB_Magasin_Sud comme dans la zone 3 (gabarits : ni tag ni attribut, le portage les posera).
local pilote = workspace:FindFirstChild(PILOTE)
if not pilote or not pilote:FindFirstChild("Sol") then
	note("[Z4 01] ARRET : pilote absent ou sans sol : lancer zone4_00_sol_et_rue.luau d'abord. Rien n'a ete touche.")
	return fin()
end
local BONE, SHADE = "EBDCB4", "C9B48A"

local function shopModel(nom)
	local M = Instance.new("Model")
	M.Name = nom
	return M
end

local function signGui(sp, texte, ink, sg)
	local g = Instance.new("SurfaceGui")
	g.Name = "Gui_Enseigne"
	g.Face = Enum.NormalId[FRONT[sg]]
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = 10.9
	g.LightInfluence = 0.2
	g.MaxDistance = 700
	g.Parent = sp
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Position = UDim2.fromScale(0.5, 0.5)
	l.Size = UDim2.fromScale(0.9, 0.78)
	l.Text = texte
	l.TextScaled = true
	l.TextWrapped = true
	l.Font = Enum.Font.FredokaOne
	l.TextColor3 = hex(ink)
	l.Parent = g
end

local function contract(S, M, cfg)
	local sg = S.sg
	local function p(name, u, y, d, su, sy, sd, col, mat, o) return S.p(M, name, u, y, d, su, sy, sd, col, mat, o) end
	p("Facade_G", -59.2425, 25.2, 0.75, 41.515, 50.4, 1.5, cfg.wing, cfg.wmat, { coll = true, shadow = true })
	p("Facade_D", 59.2425, 25.2, 0.75, 41.515, 50.4, 1.5, cfg.wing, cfg.wmat, { coll = true, shadow = true })
	p("Facade_Haut", 0, 42.718, 0.75, 76.97, 15.363, 1.5, cfg.haut, cfg.wmat, { coll = true, shadow = true })
	p("Facade_Allege", 0, 0.5185, 0.75, 76.97, 1.037, 1.5, cfg.allege, cfg.wmat, { coll = true, shadow = true })
	p("Window", 0, 18.037, 0.375, 76.97, 34, 0.9, "BFE6FF", "Gl", { tr = 0.55, coll = true })
	local sign = p("SignPart", 0, cfg.signY, -0.45, 82.97, 12, 0.9, cfg.signCol, "SD", { coll = true })
	signGui(sign, cfg.text, cfg.ink, sg)
	p("Door", 49, 7.2, -0.4, 9, 14.4, 0.8, cfg.door, "W", { coll = true })
	p("Shutter", 0, 18.037, -0.4, 76.97, 34, 0.5, "FFFFFF", "S", { tr = 1, query = false })
	local bnd = p("Bounds", 0, 12.15, 80.25, 112.5, 23.4, 157.5, "FFFFFF", "S", { tr = 1, query = false })
	local floor = p("Floor", 0, -0.225, 79.5, 112.5, 1.35, 156, cfg.floor, "L", { coll = true })
	-- Attachments du contrat
	local function att(parentPart, name, u, y, d)
		local a = Instance.new("Attachment")
		a.Name = name
		a.Parent = parentPart
		a.CFrame = parentPart.CFrame:ToObjectSpace(CFrame.new(XC + u, y, sg * (120 + d)))
	end
	for k = 1, 10 do
		att(floor, ("ShelfSlot_%02d"):format(k), -30 + 15 * ((k - 1) % 5), k <= 5 and 6 or 20, 9)
	end
	att(floor, "GuardSpawn", 49, 1.3, 15)
	att(sign, "InfoPoint", 0, cfg.signY + 11, -4)
	att(bnd, "ReqSignPoint", -54, 3, -10)
	-- vitre pre-cassee : 36 eclats clones du magasin de la zone 1 (meme vitre 77 x 34), sinon grille de 36 pieces
	local wf
	-- 09/12 (Chef) : la zone 1 est dans Map/Zone_1 depuis MAP-013 (magasin renomme STORE_Z1_Superette) ; ancien nom garde en repli
	local mapz1 = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Zone_1")
	local z1 = workspace:FindFirstChild("_PROTO_ZONE1_LONG")
	local sup = (mapz1 and mapz1:FindFirstChild("STORE_Z1_Superette", true)) or (z1 and z1:FindFirstChild("PROTO_Z1_Superette"))
	local src = sup and sup:FindFirstChild("WindowFractured")
	if src and #src:GetChildren() >= 30 then
		wf = src:Clone()
		wf.Name = "WindowFractured"
		wf:PivotTo(CFrame.new(XC, 1.0372, sg * 120.375) * (sg == 1 and CFrame.identity or CFrame.Angles(0, math.pi, 0)))
		note(("   %s : WindowFractured clone du magasin de la zone 1 (%d eclats)."):format(M.Name, #wf:GetChildren()))
	else
		wf = Instance.new("Model"); wf.Name = "WindowFractured"
		for i = 1, 36 do
			local col, row = (i - 1) % 9, (i - 1) // 9
			local s = Instance.new("Part")
			s.Name = ("Shard_%02d"):format(i)
			s.Anchored = true; s.CanCollide = false; s.CanTouch = false; s.CanQuery = false; s.CastShadow = false; s.Transparency = 1
			s.Material = Enum.Material.Glass; s.Color = hex("BFE6FF")
			s.Size = Vector3.new(76.97 / 9, 34 / 4, 0.9)
			s.CFrame = CFrame.new(XC - 38.485 + (col + 0.5) * 76.97 / 9, 1.037 + (row + 0.5) * 8.5, sg * 120.375)
			s.Parent = wf
		end
		note(("   %s : zone 1 introuvable, WindowFractured en grille de 36 pieces (a remplacer par les eclats modeles)."):format(M.Name))
	end
	wf.Parent = M
end

-- ---------------------------------------------------------------- MAMMOTH MART (nord) : hutte de fourrure, cadre d'os autour de la vitre
local function mammoth(S, M)
	local F = fold(M, "Decor_Facade")
	local function p(name, u, y, d, su, sy, sd, col, mat, o) return S.p(F, name, u, y, d, su, sy, sd, col, mat, o) end
	-- coutures de peau (ouest : -72, -60, -47 ; est : 59, 66,5, 74, a droite de la porte) et lacets d'os croises
	local seams = { -72, -60, -47, 59, 66.5, 74 }
	for i, u in seams do
		p(("Couture_%02d"):format(i), u, 25.2, -0.25, 1.0, 50.4, 0.5, "5A3E2A", "F")
		for k, y in { 8, 18, 28, 38, 47 } do
			p(("Lacet_%02d_%d"):format(i, k), u, y, -0.85, 2.2, 2.2, 0.6, BONE, "S", { rz = 45 })
		end
	end
	-- cadre d'os : deux montants a bouts renfles (hors du verre : |u| > 38,485) et un linteau au-dessus du verre
	for _, s in { -1, 1 } do
		local nm = s == -1 and "G" or "D"
		p("Cadre_Pied_" .. nm, s * 41.6, 2.9, -3.0, 5.6, 5.6, 5.6, BONE, "S")
		p("Cadre_Montant_" .. nm, s * 41.6, 19.8, -3.0, 4.0, 28.2, 4.4, BONE, "S")
		p("Cadre_Tete_" .. nm, s * 41.6, 36.7, -3.0, 5.6, 5.6, 5.6, BONE, "S")
	end
	p("Cadre_Linteau", 0, 37.25, -3.0, 77.6, 3.5, 4.4, BONE, "S")
	-- bordure d'os de l'enseigne (haut et deux cotes ; le bas est le linteau)
	p("Enseigne_Bord_Haut", 0, 49.64, -0.6, 85.37, 1.2, 1.2, BONE, "S")
	p("Enseigne_Bord_G", -42.085, 44.32, -0.6, 1.2, 9.44, 1.2, BONE, "S")
	p("Enseigne_Bord_D", 42.085, 44.32, -0.6, 1.2, 9.44, 1.2, BONE, "S")
	-- taches de peau sur les ailes (plaques plates, a 0,05 de la facade)
	p("Peau_Tache_G", -62, 30, -0.2, 12, 16, 0.3, "A5703F", "F", { rz = 8 })
	p("Peau_Tache_D", 66, 30, -0.2, 10, 14, 0.3, "A5703F", "F", { rz = -8 })
end

-- ---------------------------------------------------------------- REX & CO. (sud) : facade de crane, la vitre est la gueule
local function rex(S, M)
	local F = fold(M, "Decor_Facade")
	local function p(name, u, y, d, su, sy, sd, col, mat, o) return S.p(F, name, u, y, d, su, sy, sd, col, mat, o) end
	-- machoire haute en avant de la vitre : tout au-dessus de y 41,5 ; les dents s'arretent a y 35,6 (le verre finit a 35,04) : rien devant la vitre
	p("Machoire_Haute", 0, 46.75, -4.5, 152, 10.5, 9, BONE, "S")
	for k = 0, 28 do
		p(("Dent_%02d"):format(k + 1), -72 + 5 * k, 38.6, -6, 4.2, 4.2, 2.4, "F4EBD0", "S", { rz = 45 })
	end
	-- face du crane : orbites inclinees (regard mauvais), narines
	p("Crane_Face", 0, 58.2, 0.75, 160, 15.6, 1.5, BONE, "S", { coll = true, shadow = true })
	p("Orbite_G", -46, 59, -0.35, 20, 10, 0.7, "4E3F36", "S", { rz = -10 })
	p("Orbite_D", 46, 59, -0.35, 20, 10, 0.7, "4E3F36", "S", { rz = 10 })
	p("Narine_G", -9, 62.5, -0.3, 3.6, 6, 0.6, "4E3F36", "S")
	p("Narine_D", 9, 62.5, -0.3, 3.6, 6, 0.6, "4E3F36", "S")
	-- pommettes (facettes en relief sur les ailes) ; la porte est a l'est, a gauche de la pommette est
	p("Pommette_G", -62, 28, -0.4, 14, 18, 0.8, SHADE, "S", { rz = 8 })
	p("Pommette_D", 68, 28, -0.4, 14, 18, 0.8, SHADE, "S", { rz = -8 })
	-- deux piliers d'os portent l'enseigne, posee sur la crete (y 81 a 93)
	p("Pilier_Enseigne_G", -34, 75, 2.2, 4.5, 17, 4, BONE, "S")
	p("Pilier_Enseigne_D", 34, 75, 2.2, 4.5, 17, 4, BONE, "S")
end

local function build(target)
	local N = newShop(1)
	local MN = shopModel("GAB_Magasin_Nord")
	contract(N, MN, { wing = "C9915A", haut = "B88049", allege = "7A4C28", wmat = "F", signY = 43.037, signCol = "E8D6A8", ink = "4A2E1C", text = "MAMMOTH MART", door = "6B4A33", floor = "8C7B6B" })
	mammoth(N, MN)
	MN:SetAttribute("Note", "MAMMOTH MART : hutte de fourrure a defenses (MAP-011). Gabarit : ni tag ni attribut de jeu.")
	MN.Parent = target
	local Sd = newShop(-1)
	local MS = shopModel("GAB_Magasin_Sud")
	contract(Sd, MS, { wing = "EBDCB4", haut = "EBDCB4", allege = "C9B48A", wmat = "S", signY = 87, signCol = "E8D6A8", ink = "4A2E1C", text = "REX & CO.", door = "6B4A33", floor = "8C7B6B" })
	rex(Sd, MS)
	MS:SetAttribute("Note", "REX & CO. : crane de T-Rex, la vitre est la gueule (MAP-011). Gabarit : ni tag ni attribut de jeu.")
	MS.Parent = target
end

local box = Instance.new("Folder")
build(box)
local mn, ms = box.GAB_Magasin_Nord, box.GAB_Magasin_Sud
local function cnt(m, nm) local n = 0; for _, d in m:GetDescendants() do if d.Name == nm then n += 1 end end; return n end
for _, m in { mn, ms } do
	local bad = {}
	for _, nm in { "Window", "WindowFractured", "Shutter", "Door", "Bounds", "GuardSpawn", "SignPart", "InfoPoint", "ReqSignPoint" } do
		if cnt(m, nm) ~= 1 then bad[#bad + 1] = nm .. "=" .. cnt(m, nm) end
	end
	for i = 1, 10 do
		local nm = ("ShelfSlot_%02d"):format(i)
		if cnt(m, nm) ~= 1 then bad[#bad + 1] = nm end
	end
	local shards = 0
	for _, s in m.WindowFractured:GetChildren() do if s.Name:match("^Shard_%d%d$") then shards += 1 end end
	note(("1. %s : contrat %s ; %d eclats ; Window %s."):format(m.Name, #bad == 0 and "complet, noms uniques" or ("ANOMALIES " .. table.concat(bad, " ")), shards, tostring(m.Window.Size)))
end
-- les dents de REX s'arretent au-dessus du verre ; le cadre de MAMMOTH est hors du verre
local worstTooth = math.huge
for _, d in ms:GetDescendants() do
	if d.Name:match("^Dent_") then worstTooth = math.min(worstTooth, bounds(d)[3]) end
end
note(("2. dents de REX : bas le plus bas y %.2f (verre jusqu'a 35,04 : %s)."):format(worstTooth, worstTooth >= 35.2 and "ok" or "ENCORE DEVANT LA VITRE"))
local cadreMin = math.huge
for _, d in mn:GetDescendants() do
	if d.Name:match("^Cadre_") and d.Name ~= "Cadre_Linteau" then
		local b = bounds(d)
		cadreMin = math.min(cadreMin, math.abs(((b[1] + b[2]) / 2) - XC) - (b[2] - b[1]) / 2)
	end
end
note(("2. cadre d'os de MAMMOTH : bord interne le plus proche de l'axe a |u| = %.2f (verre a 38,485 : %s)."):format(cadreMin, cadreMin >= 38.5 and "ok" or "DANS LE VERRE"))
local parts, scripts, highlights, tags = stats(box)
note(("3. 2 magasins : %d pieces, %d script, %d Highlight, %d tag."):format(parts, scripts, highlights, tags))

if DRY_RUN then
	box:Destroy()
	note("[Z4 01] DRY_RUN termine : rien n'a ete ecrit.")
else
	CS:SetWaypoint("zone4_01 debut")
	local nm, n = backup(pilote)
	note(("   sauvegarde : MapBackups/%s (%d descendants)."):format(nm, n))
	for _, old in { "GAB_Magasin_Nord", "GAB_Magasin_Sud" } do
		local o = pilote:FindFirstChild(old)
		if o then o:Destroy() end
	end
	mn.Parent = pilote
	ms.Parent = pilote
	box:Destroy()
	CS:SetWaypoint("zone4_01 fin")
	note("[Z4 01] magasins poses. Lancer zone4_02 (coque, salle, toit). Sauvegarder le .rbxl, ajouter la ligne du journal de Studio.")
end
return fin()
