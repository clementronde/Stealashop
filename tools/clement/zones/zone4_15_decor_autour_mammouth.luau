--!nocheck
-- Zone 4 Prehistoire : salle et decor autour du Mammouth v11 pose (bouchons des pots, marges du decor, rien devant la vitre)
-- Zone 4 Prehistoire (MAP-011, etape 4), script 15. Genere par tools/clement/zones/_src_zone4/build.py : ne pas editer ici, changer les fragments *.lua de _src_zone4.
-- Coordonnees DE LA MAP (repere du placement MAP-012) : la zone 4 va de x 998 (fin de la neige de la zone 3) a x 1448 ; rue en z = 0 ; dessus du sol y = 0.
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, dans l'ordre (voir MAP-011.md). DRY_RUN = true par defaut : tout est calcule et compte, rien n'est ecrit.
-- Garde DEV par PlaceId. Sauvegarde du pilote dans ServerStorage/MapBackups/<date>_zone4_15_decor_autour_mammouth avant toute ecriture. ChangeHistoryService.
-- Ne touche que Workspace/_PROTO_ZONE4_PREHISTOIRE. Aucun Script, aucun Highlight, aucun tag, Lighting / Terrain / 4 dossiers d'Ironix intacts.
local DRY_RUN = true
local DATE = "2026-12-09"
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE4_PREHISTOIRE"
local X0, X1, XC = 998, 1448, 1223          -- debut, fin, centre des magasins (vitres x 1184,5 a 1261,5)
local STEP_ID, STEP_NAME = "15", "decor_autour_mammouth"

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
-- 15 (MAP-016, 10/12) : decor et salle autour du MAMMOTH MART v11 pose (revue DA et repasse du 10/12). Le Mammouth (maillages Maillages, Collision_Coque) et le Rex ne sont JAMAIS touches.
--   a. SALLE : les 4 bouchons des pots (Pot_NN_Bouchon) depassent de 0,5 sous la planche du dessus depuis que zone4_14 a resserre les planches (3,9 / 11 / 18,1) : le pot (5,6) et son
--      bouchon (0,8) font 6,4 pour un jour de 5,9. Chaque bouchon est aminci pour finir JEU_PLANCHE sous la planche (0,25 d'epaisseur) : plus de chevauchement, rien ne bouge d'autre.
--   b. DECOR : Canyon_Devant_NO_B, Cycas_A/B/C, Mare, Rocher_C2 sont mesures SOMMET PAR SOMMET contre les maillages du Mammouth (la repasse 07, ligne 12, compare la boite de TOUT le magasin,
--      qui englobe les defenses : faux positifs). Rien n'est deplace automatiquement : un sommet DANS une piece du decor, ou une marge sous MARGE_DECOR, est signale « A LA MAIN ».
--   c. Information : enfoncement des Coutures du dos de la hutte dans Canyon_Fond_N2_B et N3_A (attendu : 0,5 au plus, cache dans la roche).
--   d. Rien devant la vitre : 330 rayons de la rue vers la vitre (decor seulement : les maillages du Mammouth sont CanQuery faux, leurs rayons sont ceux de zone4_14, 6b) et les 12 studs
--      libres (decor par boite, sommets du Mammouth un par un). Avant et apres l'ecriture.
-- Sauvegarde : MapBackups/<date>_zone4_15_decor_autour_mammouth (copie de Nord/Salle, la seule chose ecrite). DRY_RUN par defaut. Relancer zone4_07 apres : ligne 6 attendue 14.
DATE = "2026-12-10"
local AS = game:GetService("AssetService")
local NOM_NORD = "GAB_Magasin_Nord"
local JEU_PLANCHE = 0.05                 -- le bouchon finit 0,05 sous la planche du dessus
local EPAISSEUR_MIN = 0.15               -- en dessous, le bouchon n'a plus de sens : A LA MAIN
local MARGE_DECOR = 3                    -- distance minimale souhaitee entre un sommet du Mammouth et la boite orientee d'une piece du decor
local ENFONCEMENT_OK = 1.0               -- enfoncement toleré des Coutures dans la falaise du fond (cache derriere la hutte)
local CIBLES = { "Canyon_Devant_NO_B", "Cycas_A", "Cycas_B", "Cycas_C", "Mare", "Rocher_C2" }
local FALAISES = { "Canyon_Fond_N2_B", "Canyon_Fond_N3_A" }

local pilote = workspace:FindFirstChild(PILOTE)
if not pilote then
	note("[Z4 15] ARRET : pilote absent. Rien n'a ete touche.")
	return fin()
end
local nord = pilote:FindFirstChild(NOM_NORD)
local salle = nord and nord:FindFirstChild("Salle")
local maillages = nord and nord:FindFirstChild("Maillages")
local fen = nord and nord:FindFirstChild("Window")
if not (salle and maillages and fen) then
	note("[Z4 15] ARRET : le Nord n'a pas Salle, Maillages et Window (le Mammouth v11 n'est pas pose ?). Rien n'a ete touche.")
	return fin()
end
if not (maillages:FindFirstChild("ENV_Z4_Mammoth_Os")) then
	note("[Z4 15] ARRET : Maillages sans ENV_Z4_Mammoth_Os (ce n'est pas le Mammouth v11). Rien n'a ete touche.")
	return fin()
end

-- ---------------------------------------------------------------- a. bouchons de la salle
local planches = {}
for _, p in salle:GetChildren() do
	if p:IsA("BasePart") and p.Name:match("^Etagere_Planche_%d$") then planches[#planches + 1] = p end
end
local function ov(a0, a1, b0, b1) return math.min(a1, b1) - math.max(a0, b0) end
-- bouchons dont le haut entre dans une planche situee au-dessus (meme critere que la repasse 07 : plus de 0,35 sur les trois axes, plus la liste des corrections a faire)
local function bouchons()
	local n, liste = 0, {}
	for _, c in salle:GetChildren() do
		if c:IsA("BasePart") and c.Name:match("^Pot_%d+_Bouchon$") then
			local bc = bounds(c)
			for _, p in planches do
				local bp = bounds(p)
				local ox, oy, oz = ov(bc[1], bc[2], bp[1], bp[2]), ov(bc[3], bc[4], bp[3], bp[4]), ov(bc[5], bc[6], bp[5], bp[6])
				if ox > 0 and oz > 0 and bc[3] < bp[3] and bc[4] > bp[3] - JEU_PLANCHE + 0.001 then
					if oy > 0.35 and ox > 0.35 and oz > 0.35 then n += 1 end
					liste[#liste + 1] = { c = c, bas = bc[3], haut = bp[3] - JEU_PLANCHE, planche = p.Name, pen = oy }
				end
			end
		end
	end
	return n, liste
end
local nAvantB, aCorriger = bouchons()
note(("a. bouchons de pots qui entrent dans la planche du dessus : %d (liste a corriger : %d)."):format(nAvantB, #aCorriger))
local actions, aLaMain = {}, {}
for _, e in aCorriger do
	local h = e.haut - e.bas
	note(("   %s : bas %.2f, entre de %.2f dans %s -> epaisseur %.2f (au lieu de %.2f)."):format(e.c.Name, e.bas, e.pen, e.planche, h, e.c.Size.Y))
	if h >= EPAISSEUR_MIN then
		actions[#actions + 1] = function()
			local s, q = e.c.Size, e.c.Position
			e.c.Size = Vector3.new(s.X, h, s.Z)
			e.c.Position = Vector3.new(q.X, e.bas + h / 2, q.Z)
		end
	else
		aLaMain[#aLaMain + 1] = e.c.Name .. " (epaisseur " .. ("%.2f"):format(h) .. ")"
	end
end
if #aLaMain > 0 then note("   A LA MAIN : " .. table.concat(aLaMain, ", ")) end

-- ---------------------------------------------------------------- sommets du Mammouth (EditableMesh ; si l'API est refusee : le dit, et rien n'est mesure)
local meshOK, meshErr = true, nil
local V, VN = {}, {}            -- sommets en repere du monde, et le nom de la piece de chaque sommet
for _, mp in maillages:GetChildren() do
	if mp:IsA("MeshPart") and mp.Name ~= "ENV_Z4_Mammoth_CoqueInterieur" and meshOK then
		local ok, res = pcall(function()
			local em = AS:CreateEditableMeshAsync(Content.fromUri(mp.MeshId))
			local v = {}
			for _, vid in em:GetVertices() do v[#v + 1] = em:GetPosition(vid) end
			em:Destroy()
			return v
		end)
		if not ok then
			meshOK = false
			meshErr = tostring(res)
		else
			local mn, mx = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
			for _, p in res do
				mn = Vector3.new(math.min(mn.X, p.X), math.min(mn.Y, p.Y), math.min(mn.Z, p.Z))
				mx = Vector3.new(math.max(mx.X, p.X), math.max(mx.Y, p.Y), math.max(mx.Z, p.Z))
			end
			local cen, ext = (mn + mx) / 2, mx - mn
			local sc = Vector3.new(ext.X > 1e-6 and mp.Size.X / ext.X or 1, ext.Y > 1e-6 and mp.Size.Y / ext.Y or 1, ext.Z > 1e-6 and mp.Size.Z / ext.Z or 1)
			for _, p in res do
				V[#V + 1] = mp.CFrame:PointToWorldSpace((p - cen) * sc)
				VN[#VN + 1] = mp.Name
			end
		end
	end
end
if meshOK then
	note(("sommets du Mammouth lus : %d (20 maillages sauf CoqueInterieur)."):format(#V))
else
	note("sommets du Mammouth NON LISIBLES (reglage « Allow mesh & image APIs » ?) : " .. tostring(meshErr) .. " ; b, c et le test des 12 studs par sommets ne sont pas mesures.")
end

-- ---------------------------------------------------------------- b. et c. decor contre les sommets du Mammouth
local function trouve(nom)
	local m = pilote:FindFirstChild(nom, true)
	if m and (m:IsA("Model") or m:IsA("BasePart")) then return m end
	return nil
end
local function partiesDe(m)
	if m:IsA("BasePart") then return { m } end
	local t = {}
	for _, d in m:GetDescendants() do if d:IsA("BasePart") then t[#t + 1] = d end end
	return t
end
-- pour une piece de decor : sommets du Mammouth dedans (boite orientee), enfoncement maximal, plus petite distance des autres
local function mesure(nom)
	local m = trouve(nom)
	if not m then return nil end
	local dedans, prof, pieces, dmin, qui = 0, 0, {}, math.huge, ""
	for _, part in partiesDe(m) do
		local h = part.Size / 2
		local inv = part.CFrame:Inverse()
		for i, p in V do
			local l = inv * p
			local ax, ay, az = math.abs(l.X) - h.X, math.abs(l.Y) - h.Y, math.abs(l.Z) - h.Z
			if ax < 0 and ay < 0 and az < 0 then
				dedans += 1
				prof = math.max(prof, -math.max(ax, ay, az))     -- distance a la face la plus proche
				pieces[VN[i]] = true
			else
				local d = math.sqrt(math.max(ax, 0) ^ 2 + math.max(ay, 0) ^ 2 + math.max(az, 0) ^ 2)
				if d < dmin then dmin = d; qui = VN[i] end
			end
		end
	end
	local noms = {}
	for k in pieces do noms[#noms + 1] = k end
	table.sort(noms)
	return { dedans = dedans, prof = prof, dmin = dmin, qui = qui, pieces = table.concat(noms, ",") }
end
local function rapportDecor()
	local lignes, signales = {}, 0
	if not meshOK then return { "(non mesure : sommets illisibles)" }, 0 end
	for _, nom in CIBLES do
		local r = mesure(nom)
		if not r then
			lignes[#lignes + 1] = ("   %s : introuvable"):format(nom)
			signales += 1
		else
			local verdict = "OK"
			if r.dedans > 0 then verdict = "CHEVAUCHEMENT REEL : A LA MAIN"; signales += 1
			elseif r.dmin < MARGE_DECOR then verdict = ("marge sous %d : A LA MAIN"):format(MARGE_DECOR); signales += 1 end
			lignes[#lignes + 1] = ("   %s : %d sommet(s) du Mammouth dans sa boite (%s), marge mini %.1f (%s) -> %s"):format(nom, r.dedans, r.pieces, r.dmin == math.huge and -1 or r.dmin, r.qui, verdict)
		end
	end
	return lignes, signales
end
local lignesAvant, signalesAvant = rapportDecor()
note("b. decor contre les sommets du Mammouth (la boite orientee de chaque piece est plus large que sa forme : la marge est une borne basse) :")
for _, l in lignesAvant do note(l) end
note(("   => %d piece(s) signalee(s) (0 attendu : zone4_14 6e donnait 0 sommet dedans ; la ligne 12 de la repasse 07 compare la boite du magasin entier, defenses comprises : faux positif)."):format(signalesAvant))
if meshOK then
	note("c. Coutures du dos de la hutte dans la falaise du fond (information) :")
	for _, nom in FALAISES do
		local r = mesure(nom)
		if r then
			local verdict = (r.dedans == 0 or r.prof <= ENFONCEMENT_OK) and "cache dans la roche, derriere la hutte : accepte" or "profond : A LA MAIN (reculer la falaise de quelques studs ou raboter les X)"
			note(("   %s : %d sommet(s) dedans (%s), enfoncement max %.2f, marge mini %.1f -> %s"):format(nom, r.dedans, r.pieces, r.prof, r.dmin == math.huge and -1 or r.dmin, verdict))
		else
			note("   " .. nom .. " : introuvable")
		end
	end
end

-- ---------------------------------------------------------------- d. rien devant la vitre
local XC_V, YC_V, ZC_V = fen.Position.X, fen.Position.Y, fen.Position.Z
local DEMI_L, DEMI_H = fen.Size.X / 2, fen.Size.Y / 2
local function devantVitre()
	-- 330 rayons : 33 origines (11 x de la chaussee et du trottoir x 3 profondeurs, yeux a 5,4) vers 10 points de la vitre, 0,3 devant le verre
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	local ex = {}
	for _, nm in { "Window", "WindowFractured", "Shutter", "Door" } do
		local o = nord:FindFirstChild(nm)
		if o then ex[#ex + 1] = o end
	end
	rp.FilterDescendantsInstances = ex
	local plan = ZC_V - fen.Size.Z / 2 - 0.3        -- le Nord est du cote z positif : la rue est vers z plus petit
	local lances, arretes, premiers = 0, 0, {}
	for ix = -5, 5 do
		for _, oz in { 60, 80, 100 } do
			local o = Vector3.new(XC_V + ix * 15, 5.4, oz)
			for ty = 1, 2 do
				for tx = 1, 5 do
					local cible = Vector3.new(XC_V + (tx - 3) * DEMI_L * 0.45, YC_V + (ty == 1 and -1 or 1) * DEMI_H * 0.7, plan)
					local d = cible - o
					local hit = workspace:Raycast(o, d, rp)
					lances += 1
					if hit then
						arretes += 1
						if #premiers < 4 then premiers[#premiers + 1] = hit.Instance:GetFullName() end
					end
				end
			end
		end
	end
	-- 12 studs libres : boite devant la vitre, decor par boite (hors Nord), sommets du Mammouth un par un (tolerance 0,02)
	local cf = CFrame.new(XC_V, YC_V, ZC_V - fen.Size.Z / 2 - 6)
	local ov2 = OverlapParams.new()
	ov2.FilterType = Enum.RaycastFilterType.Exclude
	ov2.FilterDescendantsInstances = { nord }
	local dedansDecor = workspace:GetPartBoundsInBox(cf, Vector3.new(fen.Size.X - 0.2, fen.Size.Y - 0.2, 12 - 0.2), ov2)
	local nomsDecor = {}
	for _, p in dedansDecor do
		if p:IsDescendantOf(pilote) and p.Transparency < 0.95 then nomsDecor[#nomsDecor + 1] = p.Name end
	end
	local sommetsDevant = 0
	if meshOK then
		local z0, z1 = ZC_V - fen.Size.Z / 2 - 12, ZC_V - fen.Size.Z / 2
		for _, p in V do
			if p.X > XC_V - DEMI_L + 0.02 and p.X < XC_V + DEMI_L - 0.02 and p.Y > YC_V - DEMI_H + 0.02 and p.Y < YC_V + DEMI_H - 0.02 and p.Z > z0 + 0.02 and p.Z < z1 - 0.02 then sommetsDevant += 1 end
		end
	end
	return lances, arretes, premiers, #nomsDecor, nomsDecor, sommetsDevant
end
local function noteDevant(etiq)
	local lances, arretes, premiers, nDecor, nomsDecor, nSom = devantVitre()
	note(("d. %s : %d rayons rue -> vitre, %d arrete(s) par le decor %s ; 12 studs devant la vitre : %d piece(s) du decor %s, %d sommet(s) du Mammouth %s (attendu 0, 0, 0)."):format(
		etiq, lances, arretes, #premiers > 0 and ("(" .. table.concat(premiers, " ; ") .. ")") or "", nDecor, #nomsDecor > 0 and ("(" .. table.concat(nomsDecor, ", ", 1, math.min(#nomsDecor, 4)) .. ")") or "", nSom, meshOK and "" or "(non mesures)"))
	return arretes + nDecor + nSom
end
local gene0 = noteDevant("avant")

-- ---------------------------------------------------------------- ecriture
if DRY_RUN then
	note(("[Z4 15] DRY_RUN termine : %d bouchon(s) a amincir, %d piece(s) du decor a revoir a la main, rien n'a ete ecrit."):format(#actions, signalesAvant))
	return fin()
end
if #actions == 0 then
	note("[Z4 15] rien a ecrire (aucun bouchon a corriger).")
	return fin()
end
local pBefore, sBefore, hBefore = stats(pilote)
local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local base = ("%s_zone4_%s_%s"):format(DATE, STEP_ID, STEP_NAME)
local nm, k = base, 1
while mb:FindFirstChild(nm) do k += 1; nm = base .. "_" .. k end
local bk = Instance.new("Folder"); bk.Name = nm; bk.Parent = mb
local copie = salle:Clone(); copie.Name = "Salle_Nord_avant"; copie.Parent = bk
note(("   sauvegarde : MapBackups/%s (copie de Nord/Salle, %d pieces)"):format(nm, #copie:GetDescendants()))
local rec = CS:TryBeginRecording("Z4_15_decor_autour_mammouth")
for _, f in actions do f() end
if rec then CS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
local nApresB = bouchons()
local pAfter, sAfter, hAfter = stats(pilote)
note(("a. apres : %d bouchon(s) dans une planche (avant %d). Pilote : %d pieces (avant %d), %d script(s), %d Highlight (avant %d et %d)."):format(nApresB, nAvantB, pAfter, pBefore, sAfter, hAfter, sBefore, hBefore))
local gene1 = noteDevant("apres")
note(("[Z4 15] %d bouchon(s) amincis. Controles : bouchons %d -> %d ; devant la vitre %d -> %d. Relancer zone4_07 : ligne 6 attendue 14."):format(#actions, nAvantB, nApresB, gene0, gene1))
return fin()
