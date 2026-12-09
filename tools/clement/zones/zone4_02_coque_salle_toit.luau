--!nocheck
-- Zone 4 Prehistoire : coque, salle garnie, toits, defenses et crane de mammouth
-- Zone 4 Prehistoire (MAP-011, etape 4), script 02. Genere par tools/clement/zones/_src_zone4/build.py : ne pas editer ici, changer les fragments *.lua de _src_zone4.
-- Coordonnees DE LA MAP (repere du placement MAP-012) : la zone 4 va de x 998 (fin de la neige de la zone 3) a x 1448 ; rue en z = 0 ; dessus du sol y = 0.
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, dans l'ordre (voir MAP-011.md). DRY_RUN = true par defaut : tout est calcule et compte, rien n'est ecrit.
-- Garde DEV par PlaceId. Sauvegarde du pilote dans ServerStorage/MapBackups/<date>_zone4_02_coque_salle_toit avant toute ecriture. ChangeHistoryService.
-- Ne touche que Workspace/_PROTO_ZONE4_PREHISTOIRE. Aucun Script, aucun Highlight, aucun tag, Lighting / Terrain / 4 dossiers d'Ironix intacts.
local DRY_RUN = true
local DATE = "2026-12-09"
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE4_PREHISTOIRE"
local X0, X1, XC = 998, 1448, 1223          -- debut, fin, centre des magasins (vitres x 1184,5 a 1261,5)
local STEP_ID, STEP_NAME = "02", "coque_salle_toit"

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

-- ---------------------------------------------------------------- aides des maillages Blender (importes a la main par Clement, voir MAP-011)
-- FBX : StealAShop-Art/Env/Zone4_Prehistoire/ENV_Z4_<Lot>.fbx (Volcan, Os, Fougeres, Falaises), Importateur 3D, reglages par defaut.
-- Chaque FBX arrive dans Workspace en un Model « ENV_Z4_<Lot> » ; ce script cherche les racines par NOM (jamais par ordre ni par pivot) :
-- d'abord dans ServerStorage/Assets/Env/Zone4_Prehistoire, puis dans Workspace. Le calibrage (taille, pied, sens) est fait sur les boites des MeshParts.
local COLORS = {
	Volcan_Roche = "6B3E34", Volcan_Lave = "FF5A1F", Os = "EBDCB4", Crane = "EBDCB4", Defense = "EBDCB4", Base = "EBDCB4", Orbites = "4E3F36",
	Cote = "EBDCB4", Coque = "EBDCB4", Taches = "8C6B45", Nid = "8A5A2B", Trunk = "8A5A2B", Fronds = "2E8B4F", Crosse = "62BC52",
	Roche = "82523F", Bord = "C98A5E", Eau = "2BB5A6",
}
local missing = {}
local function envFolder()
	local a = SS:FindFirstChild("Assets")
	local e = a and a:FindFirstChild("Env")
	return e and e:FindFirstChild("Zone4_Prehistoire")
end
local function findRoot(name)
	local env = envFolder()
	if env then
		local m = env:FindFirstChild(name, true)
		if m and m:IsA("Model") then return m end
	end
	for _, c in workspace:GetChildren() do
		if c.Name:match("^ENV_Z4_") and c:IsA("Model") then
			local m = (c.Name == name) and c or c:FindFirstChild(name, true)
			if m and m:IsA("Model") then return m end
		end
	end
	return nil
end
local function need(name)
	local m = findRoot(name)
	if not m then missing[#missing + 1] = name end
	return m
end
local function meshParts(m)
	local t = {}
	for _, d in m:GetDescendants() do if d:IsA("BasePart") then t[#t + 1] = d end end
	return t
end
local function aabbOf(list)
	local mn, mx = Vector3.new(1e9, 1e9, 1e9), Vector3.new(-1e9, -1e9, -1e9)
	for _, p in list do
		local b = bounds(p)
		mn = Vector3.new(math.min(mn.X, b[1]), math.min(mn.Y, b[3]), math.min(mn.Z, b[5]))
		mx = Vector3.new(math.max(mx.X, b[2]), math.max(mx.Y, b[4]), math.max(mx.Z, b[6]))
	end
	return mn, mx
end
local function centerOf(m, partName)
	local p = m:FindFirstChild(partName, true)
	if not p then return nil end
	local b = bounds(p)
	return Vector3.new((b[1] + b[2]) / 2, (b[3] + b[4]) / 2, (b[5] + b[6]) / 2)
end
-- sens du maillage : direction horizontale (x, z) du centre de la piece « marque » par rapport au centre de la piece « base », unitaire
local function dirXZ(m, markName, baseName)
	local a, b = centerOf(m, markName), centerOf(m, baseName)
	if not (a and b) then return nil end
	local v = Vector3.new(a.X - b.X, 0, a.Z - b.Z)
	if v.Magnitude < 1e-3 then return nil end
	return v.Unit
end
local function angleOf(v) return math.atan2(v.X, v.Z) end
-- habille un clone : couleur par nom, mat, ni collision ni ombre (decor), CollisionFidelity Box
local function style(m, colorsOverride)
	for _, d in m:GetDescendants() do
		if d:IsA("MeshPart") then
			local base = d.Name:gsub("%.%d+$", "")   -- 09/12 : Blender suffixe les doublons (Fronds.001, Roche.003) : on cherche la couleur sans le suffixe
			local hx = (colorsOverride and (colorsOverride[d.Name] or colorsOverride[base])) or COLORS[d.Name] or COLORS[base] or "B3A08C"
			d.Color = hex(hx)
			d.Material = (d.Name == "Volcan_Lave") and Enum.Material.Neon or Enum.Material.SmoothPlastic
			d.TextureID = ""
			d.Anchored = true
			d.CanCollide = false
			d.CanTouch = false
			d.CastShadow = false
			d.CollisionFidelity = Enum.CollisionFidelity.Box
			for _, c in d:GetChildren() do if c:IsA("SurfaceAppearance") then c:Destroy() end end
		end
	end
end
-- pose une copie : pied (x, y, z), lacet yaw (radians), taille voulue par opt.h (hauteur), opt.len (longueur en x), opt.wid (largeur en z) ou opt.k (echelle)
-- opt.anchor = nom d'une piece dont le centre (x, z) sert de pied (defenses) ; opt.drop = enfoncement en y ; opt.colors = surcharge de couleurs
local function place(tpl, parent, name, x, y, z, yaw, opt)
	opt = opt or {}
	local m = tpl:Clone()
	m.Name = name
	local mn, mx = aabbOf(meshParts(m))
	local k = opt.k or 1
	if opt.h then k = opt.h / (mx.Y - mn.Y) elseif opt.len then k = opt.len / (mx.X - mn.X) elseif opt.wid then k = opt.wid / (mx.Z - mn.Z) end
	m:ScaleTo(k * m:GetScale())
	mn, mx = aabbOf(meshParts(m))
	local bc = Vector3.new((mn.X + mx.X) / 2, mn.Y, (mn.Z + mx.Z) / 2)
	if opt.anchor then
		local c = centerOf(m, opt.anchor)
		if c then bc = Vector3.new(c.X, mn.Y, c.Z) end
	end
	local piv = m:GetPivot()
	local rot = piv - piv.Position
	m:PivotTo(CFrame.new(x, y - (opt.drop or 0), z) * CFrame.Angles(0, yaw or 0, 0) * CFrame.new(-(bc - piv.Position)) * rot)
	local base = m:FindFirstChild("Base", true)
	if base and opt.anchor == "Base" then base:Destroy() end       -- la marque de pied n'est plus utile
	style(m, opt.colors)
	m.Parent = parent
	return m
end
-- range les imports (Workspace/ENV_Z4_*) dans ServerStorage/Assets/Env/Zone4_Prehistoire apres usage (hors DRY_RUN)
local function storeImports()
	local moved = 0
	for _, c in workspace:GetChildren() do
		if c.Name:match("^ENV_Z4_") and c:IsA("Model") then
			local a = SS:FindFirstChild("Assets")
			if not a then a = Instance.new("Folder"); a.Name = "Assets"; a.Parent = SS end
			local e = a:FindFirstChild("Env")
			if not e then e = Instance.new("Folder"); e.Name = "Env"; e.Parent = a end
			local z = e:FindFirstChild("Zone4_Prehistoire")
			if not z then z = Instance.new("Folder"); z.Name = "Zone4_Prehistoire"; z.Parent = e end
			c.Parent = z
			moved += 1
		end
	end
	return moved
end

-- Coque (murs, plafond), salle (etageres garnies derriere la vitre, lanternes) et toit des deux magasins ; defenses et crane de mammouth (maillages) sur MAMMOTH MART.
-- A lancer APRES zone4_01 (et apres l'import du FBX ENV_Z4_Os : sans lui, defenses et crane manquent, le reste est pose).
local pilote = workspace:FindFirstChild(PILOTE)
local realN = pilote and pilote:FindFirstChild("GAB_Magasin_Nord")
local realS = pilote and pilote:FindFirstChild("GAB_Magasin_Sud")
if not DRY_RUN and not (realN and realS) then
	note("[Z4 02] ARRET : GAB_Magasin_Nord / Sud absents : lancer zone4_01_vitrines.luau d'abord. Rien n'a ete touche.")
	return fin()
end
if DRY_RUN and not (realN and realS) then note("DRY_RUN : zone4_01 pas encore lance, les magasins sont simules dans un conteneur jetable.") end
local BONE, SHADE, FUR1, FUR2, WOOD, WOOD2, DARK = "EBDCB4", "C9B48A", "6B4A33", "5A3E2A", "8A5A2B", "5A3E2A", "4E3F36"

-- ---------------------------------------------------------------- coque et salle
local function coque(S, M, cfg)
	local F = fold(M, "Coque")
	local function p(name, u, y, d, su, sy, sd, col, mat, o) return S.p(F, name, u, y, d, su, sy, sd, col, mat, o) end
	-- flancs pleins de 23,75 (de u 56,25 a 80) : leur face interne est le mur de la salle (Bounds 112,5), leur face externe est le flanc du magasin
	p("Mur_Flanc_G", -68.125, 25.2, 79.5, 23.75, 50.4, 156, "8C7B6B", "L", { coll = true, shadow = true })
	p("Mur_Flanc_D", 68.125, 25.2, 79.5, 23.75, 50.4, 156, "8C7B6B", "L", { coll = true, shadow = true })
	p("Mur_Fond", 0, 25.2, 158.5, 160, 50.4, 2, FUR1, "L", { coll = true })
	p("Plafond", 0, 51.4, 80.5, 160, 2, 158, "B3A08C", "L", { coll = true })
	-- flancs « mur nu » : un revetement mince, de la couleur de la facade
	p("Revet_Flanc_G", -80.25, 25.2, 79.75, 0.5, 50.4, 159.5, cfg.coat, cfg.cmat)
	p("Revet_Flanc_D", 80.25, 25.2, 79.75, 0.5, 50.4, 159.5, cfg.coat, cfg.cmat)
	p("Revet_Fond", 0, 25.2, 159.75, 161, 50.4, 0.5, cfg.coat, cfg.cmat)
end

local function salle(S, M, cfg)
	local F = fold(M, "Salle")
	local function p(name, u, y, d, su, sy, sd, col, mat, o) return S.p(F, name, u, y, d, su, sy, sd, col, mat, o) end
	-- etagere : fond (d 14 a 15,2), trois planches, deux montants ; les 10 ShelfSlot sont a d 9, y 6 et 20, u -30 a 30
	p("Etagere_Fond", 0, 18.45, 14.6, 80, 36, 1.2, WOOD2, "W")
	local tops = { 4.5, 18.5, 31.6 }
	for i, y in { 3.9, 17.9, 31.0 } do
		p(("Etagere_Planche_%d"):format(i), 0, y, 10, 76, 1.2, 8, WOOD, "W", { coll = true })
	end
	p("Etagere_Montant_G", -37.8, 18.45, 10, 0.8, 36, 8, WOOD2, "W")
	p("Etagere_Montant_D", 37.8, 18.45, 10, 0.8, 36, 8, WOOD2, "W")
	-- produits du theme entre les emplacements (les colis sont poses par le code sur les ShelfSlot) : jamais sur un emplacement
	local n = 0
	for L = 1, 3 do
		local ty = tops[L]
		local us = (L < 3) and { -22.5, -7.5, 7.5, 22.5 } or { -30, -15, 0, 15, 30 }
		for i, u in us do
			n += 1
			local kind = (i + L + (cfg.shift or 0)) % 3
			local id = ("%02d"):format(n)
			local isEgg = cfg.eggs and kind == 0
			local isPot = (cfg.eggs and kind == 1) or ((not cfg.eggs) and kind == 0)
			local isSkull = (not cfg.eggs) and kind == 1
			if isEgg then
				p("Oeuf_" .. id, u, ty + 2.8, 10, 4.2, 5.6, 4.2, "EBDCB4", "S", { ry = 20 })
				p("Oeuf_" .. id .. "_Tache_A", u - 0.7, ty + 3.4, 7.75, 1.4, 1.4, 0.3, "8C6B45", "S")
				p("Oeuf_" .. id .. "_Tache_B", u + 0.9, ty + 2.2, 7.75, 1.2, 1.2, 0.3, "2BB5A6", "S")
			elseif isPot then
				p("Pot_" .. id, u, ty + 2.8, 10, 4.6, 5.6, 4.6, "B5693A", "L", { ry = 22 })
				p("Pot_" .. id .. "_Bouchon", u, ty + 6.0, 10, 2.6, 0.8, 2.6, DARK, "S")
			elseif isSkull then
				p("Crane_Petit_" .. id, u, ty + 2.2, 10, 5.6, 4.4, 5.2, BONE, "S", { ry = 10 })
				p("Crane_Petit_" .. id .. "_Orbite_G", u - 1.4, ty + 2.6, 7.2, 1.2, 1.2, 0.4, DARK, "S")
				p("Crane_Petit_" .. id .. "_Orbite_D", u + 1.4, ty + 2.6, 7.2, 1.2, 1.2, 0.4, DARK, "S")
			else
				p("Fourrure_" .. id, u, ty + 1.8, 10, 6, 3.6, 5, FUR1, "F", { ry = -12 })
				p("Fourrure_" .. id .. "_Os", u + 1, ty + 4.4, 10, 1.6, 5, 1.6, BONE, "S", { rz = 25 })
			end
		end
	end
	-- deux lanternes pendues (neon + PointLight orange) : les seules lumieres des deux magasins
	for _, s in { -1, 1 } do
		local nm = s == -1 and "G" or "D"
		p("Lanterne_Corde_" .. nm, s * 33, 40.4, 3.0, 0.4, 20, 0.4, DARK, "S")
		local lant = p("Lanterne_" .. nm, s * 33, 28.4, 3.0, 2.8, 3.6, 2.8, "FF8A3D", "N", { ry = 45 })
		local l = Instance.new("PointLight")
		l.Name = "Lumiere_" .. nm
		l.Color = hex("FFA860")
		l.Brightness = 1.2
		l.Range = 34
		l.Shadows = false
		l.Parent = lant
	end
end

-- ---------------------------------------------------------------- toit de MAMMOTH MART : pente de fourrure raide a l'avant (faite a d 30, y 86), pente douce a l'arriere
local function toitMammoth(S, M)
	local F = fold(M, "Toit")
	local function p(name, u, y, d, su, sy, sd, col, mat, o) return S.p(F, name, u, y, d, su, sy, sd, col, mat, o) end
	-- remplissage des flancs (y 50,4 a 52,4) et pignons : u +-81, epaisseur 2 (hors du plafond u +-80)
	for _, s in { -1, 1 } do
		local nm = s == -1 and "G" or "D"
		p("Pignon_Plein_" .. nm, s * 81, 51.4, 77, 2, 2, 166, FUR1, "F")
		S.gable(F, "Pignon_Av_" .. nm, s * 81, 52.4, -6, 30, 33.6, 2, FUR1, "F")
		S.gable(F, "Pignon_Ar_" .. nm, s * 81, 52.4, 160, 30, 33.6, 2, FUR1, "F")
	end
	p("Pignon_Facade", 0, 54.2, 0.75, 160, 7.6, 1.5, FUR1, "F")          -- ferme le vide entre le haut de la facade et la pente
	for i, u in { -63, -21, 21, 63 } do
		S.beam(F, ("Toit_Av_%d"):format(i), u, 42, -6, 52.4, 30, 86, 2.4, (i % 2 == 1) and FUR1 or FUR2, "F", 1.5)
		S.beam(F, ("Toit_Ar_%d"):format(i), u, 42, 30, 86, 160, 52.4, 2.4, (i % 2 == 1) and FUR2 or FUR1, "F", 1.5)
	end
	p("Toit_Faite", 0, 87.7, 30, 168, 3.0, 4.5, FUR2, "F")
	-- franges de fourrure au bord du toit : 20 pointes (carres tournes), au-dessus de l'enseigne
	for k = 0, 19 do
		p(("Frange_%02d"):format(k + 1), -79.8 + k * 8.4, 51.4, -6.2, 4.5, 4.5, 1.4, (k % 2 == 0) and FUR2 or FUR1, "F", { rz = 45 })
	end
end

-- ---------------------------------------------------------------- toit de REX & CO. : crane qui monte de la face (y 66) a la crete (d 34, y 80) puis redescend (d 160, y 70)
local function toitRex(S, M)
	local F = fold(M, "Toit")
	local function p(name, u, y, d, su, sy, sd, col, mat, o) return S.p(F, name, u, y, d, su, sy, sd, col, mat, o) end
	for _, s in { -1, 1 } do
		local nm = s == -1 and "G" or "D"
		p("Flanc_Plein_" .. nm, s * 81, 51.4, 77, 2, 2, 166, BONE, "S")
		p("Flanc_Av_" .. nm, s * 81, 59.2, 17, 2, 13.6, 34, BONE, "S")                 -- y 52,4 a 66
		S.gable(F, "Flanc_Av_Pente_" .. nm, s * 81, 66, 0, 34, 14, 2, BONE, "S")
		p("Flanc_Ar_" .. nm, s * 81, 61.2, 97, 2, 17.6, 126, BONE, "S")               -- y 52,4 a 70
		S.gable(F, "Flanc_Ar_Pente_" .. nm, s * 81, 70, 160, 34, 10, 2, BONE, "S")
	end
	for i, u in { -61.5, -20.5, 20.5, 61.5 } do
		S.beam(F, ("Crane_Toit_Av_%d"):format(i), u, 41, 0, 66, 34, 80, 2.4, (i % 2 == 1) and BONE or "F4EBD0", "S", 1.5)
		S.beam(F, ("Crane_Toit_Ar_%d"):format(i), u, 41, 34, 80, 160, 70, 2.4, (i % 2 == 1) and "F4EBD0" or BONE, "S", 1.5)
	end
	p("Pignon_Fond", 0, 61.2, 160, 160, 17.6, 1, BONE, "S")
end

local cfgN = { coat = "C9915A", cmat = "F", shift = 0, eggs = false }
local cfgS = { coat = "EBDCB4", cmat = "S", shift = 1, eggs = true }

local function build(MN, MS)
	local N, Sd = newShop(1), newShop(-1)
	coque(N, MN, cfgN); salle(N, MN, cfgN); toitMammoth(N, MN)
	coque(Sd, MS, cfgS); salle(Sd, MS, cfgS); toitRex(Sd, MS)
end

local target = DRY_RUN and Instance.new("Folder") or pilote
local MN = DRY_RUN and Instance.new("Model") or realN
local MS = DRY_RUN and Instance.new("Model") or realS
if not DRY_RUN then
	CS:SetWaypoint("zone4_02 debut")
	local nm, n = backup(pilote)
	note(("sauvegarde : MapBackups/%s (%d descendants)."):format(nm, n))
	for _, m in { MN, MS } do
		for _, f in { "Coque", "Salle", "Toit", "Decor_Mesh" } do
			local o = m:FindFirstChild(f)
			if o then o:Destroy() end
		end
	end
end
local before = nParts
build(MN, MS)
note(("1. coque, salle et toit : %d pieces (2 magasins)."):format(nParts - before))

-- ---------------------------------------------------------------- defenses (une de chaque sens) et crane de mammouth sur la fourrure de MAMMOTH MART
local tuskA, tuskB, skull = need("ENV_Z4_Defense_A"), need("ENV_Z4_Defense_B"), need("ENV_Z4_CraneMammouth")
local function curveDir(m)
	local a, b = centerOf(m, "Defense"), centerOf(m, "Base")
	if not (a and b) then return 0 end
	return (a.X - b.X) > 0 and 1 or -1
end
local N = newShop(1)
local meshBox = Instance.new("Folder"); meshBox.Name = "Decor_Mesh"
local placed = 0
if tuskA and tuskB then
	local cdA = curveDir(tuskA)
	local toEast = (cdA < 0) and tuskA or tuskB      -- defense qui se courbe vers -x : a poser a l'est (u +80), elle se referme vers le centre
	local toWest = (cdA < 0) and tuskB or tuskA
	-- pied a u +-78, d 20 : sur la pente avant (y de la ligne = 52,4 + 33,6 * (20 + 6) / 36 = 76,7), enfonce de 2
	local yRoof = 52.4 + 33.6 * (20 + 6) / 36
	place(toEast, meshBox, "Defense_Est", XC + 78, yRoof, N.z(20), 0, { anchor = "Base", len = nil, k = 1.25, drop = 2 })
	place(toWest, meshBox, "Defense_Ouest", XC - 78, yRoof, N.z(20), 0, { anchor = "Base", k = 1.25, drop = 2 })
	placed += 2
end
if skull then
	-- crane au faite (y 87,7 + 1,5 de dessus), face a la rue (-z) : yaw d'apres la direction des orbites
	local face = dirXZ(skull, "Orbites", "Crane")
	local yaw = face and (angleOf(Vector3.new(0, 0, -1)) - angleOf(face)) or 0
	place(skull, meshBox, "Crane_Mammouth", XC, 89.2, N.z(28), yaw, { len = nil, k = 1.9, drop = 0.4 })
	placed += 1
end
if #missing > 0 then
	note(("2. maillages absents (importer ENV_Z4_Os.fbx, voir MAP-011) : %s. Defenses et crane non poses."):format(table.concat(missing, ", ")))
else
	note(("2. %d maillages poses sur MAMMOTH MART (defenses incurvees vers l'interieur, crane face a la rue)."):format(placed))
end

if DRY_RUN then
	meshBox:Destroy()
	note("[Z4 02] DRY_RUN termine : rien n'a ete ecrit.")
else
	if #meshBox:GetChildren() > 0 then meshBox.Parent = MN else meshBox:Destroy() end
	local moved = storeImports()
	if moved > 0 then note(("   %d import(s) ENV_Z4_* ranges dans ServerStorage/Assets/Env/Zone4_Prehistoire."):format(moved)) end
	CS:SetWaypoint("zone4_02 fin")
	note(("3. pilote : %d pieces, %d script, %d Highlight, %d tag."):format(stats(pilote)))
	note("[Z4 02] fait. Sauvegarder le .rbxl, ajouter la ligne du journal de Studio.")
end
return fin()
