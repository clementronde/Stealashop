--!nocheck
-- Zone 4 Prehistoire : les 2 chevauchements laisses par la repasse 07 (cycas A, module de devant nord)
-- Zone 4 Prehistoire (MAP-011, etape 4), script 12. Genere par tools/clement/zones/_src_zone4/build.py : ne pas editer ici, changer les fragments *.lua de _src_zone4.
-- Coordonnees DE LA MAP (repere du placement MAP-012) : la zone 4 va de x 998 (fin de la neige de la zone 3) a x 1448 ; rue en z = 0 ; dessus du sol y = 0.
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, dans l'ordre (voir MAP-011.md). DRY_RUN = true par defaut : tout est calcule et compte, rien n'est ecrit.
-- Garde DEV par PlaceId. Sauvegarde du pilote dans ServerStorage/MapBackups/<date>_zone4_12_chevauchements avant toute ecriture. ChangeHistoryService.
-- Ne touche que Workspace/_PROTO_ZONE4_PREHISTOIRE. Aucun Script, aucun Highlight, aucun tag, Lighting / Terrain / 4 dossiers d'Ironix intacts.
local DRY_RUN = true
local DATE = "2026-12-09"
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE4_PREHISTOIRE"
local X0, X1, XC = 998, 1448, 1223          -- debut, fin, centre des magasins (vitres x 1184,5 a 1261,5)
local STEP_ID, STEP_NAME = "12", "chevauchements"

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
-- 12 (MAP-019, 10/12) : les 2 chevauchements laisses par la repasse 07 du lot v2065.
--   a. Canyon_Angle_NO_D <> Cycas_A : le grand cycas de la grappe A est ecarte du canyon sur l'axe le plus court
--      (penetration + MARGE), en restant dans sa grappe (x <= 1146, z >= 104). Sinon : A LA MAIN.
--   b. Canyon_Devant_NO_B <> GAB_Magasin_Nord : le module de devant glisse vers l'ouest jusqu'a MARGE du magasin,
--      seulement s'il reste accole a l'angle (aucun trou dans le mur). Sinon : A LA MAIN (on ne retaille pas un maillage).
-- Rien d'autre n'est touche. Relancer zone4_07 apres : attendu 0 chevauchement de maillages pour ces 2 paires.
local MARGE = 2
local pilote = workspace:FindFirstChild(PILOTE)
if not pilote then
	note("[Z4 12] ARRET : pilote absent. Rien n'a ete touche.")
	return fin()
end
local function trouve(nom)
	local m = pilote:FindFirstChild(nom, true)
	if m and (m:IsA("Model") or m:IsA("BasePart")) then return m end
	return nil
end
local function boite(m)
	if m:IsA("BasePart") then
		local b = bounds(m)
		return Vector3.new(b[1], b[3], b[5]), Vector3.new(b[2], b[4], b[6])
	end
	return aabbOf(meshParts(m))
end
local function recouvre(aMn, aMx, bMn, bMx)
	return Vector3.new(
		math.min(aMx.X, bMx.X) - math.max(aMn.X, bMn.X),
		math.min(aMx.Y, bMx.Y) - math.max(aMn.Y, bMn.Y),
		math.min(aMx.Z, bMx.Z) - math.max(aMn.Z, bMn.Z))
end
local function txt(v) return ("x %.1f y %.1f z %.1f"):format(v.X, v.Y, v.Z) end

local angle, cycas = trouve("Canyon_Angle_NO_D"), trouve("Cycas_A")
local devant, gab = trouve("Canyon_Devant_NO_B"), trouve("GAB_Magasin_Nord")
local manque = {}
for nom, v in { Canyon_Angle_NO_D = angle, Cycas_A = cycas, Canyon_Devant_NO_B = devant, GAB_Magasin_Nord = gab } do
	if not v then manque[#manque + 1] = nom end
end
if #manque > 0 then
	note("[Z4 12] ARRET : introuvable(s) dans le pilote : " .. table.concat(manque, ", ") .. ". Rien n'a ete touche.")
	return fin()
end

local actions = {}
-- a. cycas
do
	local aMn, aMx = boite(angle)
	local cMn, cMx = boite(cycas)
	local o = recouvre(aMn, aMx, cMn, cMx)
	note(("a. Canyon_Angle_NO_D %s -> %s ; Cycas_A %s -> %s ; recouvrement %s."):format(txt(aMn), txt(aMx), txt(cMn), txt(cMx), txt(o)))
	if o.X <= 0 or o.Y <= 0 or o.Z <= 0 then
		note("   plus de recouvrement : rien a faire.")
	else
		-- deplacement candidat sur x et sur z, dans le sens qui eloigne le cycas du centre du canyon
		local cc, ac = (cMn + cMx) / 2, (aMn + aMx) / 2
		local cands = {}
		local sx = (cc.X >= ac.X) and 1 or -1
		local sz = (cc.Z >= ac.Z) and 1 or -1
		cands[#cands + 1] = Vector3.new(sx * (o.X + MARGE), 0, 0)
		cands[#cands + 1] = Vector3.new(0, 0, sz * (o.Z + MARGE))
		table.sort(cands, function(p, q) return p.Magnitude < q.Magnitude end)
		-- 10/12 (2e passage) : la regle de grappe se juge sur le CENTRE DE LA BOITE (point de pose 1056, 120 dans body_04),
		-- pas sur le pivot du maillage, qui est ailleurs : c'est ce qui donnait A LA MAIN au 1er passage.
		local ok
		for _, d in cands do
			local c = cc + d
			if c.X <= 1146 and c.Z >= 104 then ok = d break end
		end
		if ok then
			note(("   Cycas_A deplace de %s (centre de la boite -> %s)."):format(txt(ok), txt(cc + ok)))
			actions[#actions + 1] = function() cycas:PivotTo(cycas:GetPivot() + ok) end
		else
			note(("   A LA MAIN : ecarter Cycas_A de %.1f (x) ou %.1f (z) le sortirait de sa grappe (centre x <= 1146, z >= 104 ; centre actuel %s)."):format(o.X + MARGE, o.Z + MARGE, txt(cc)))
		end
	end
end
-- b. module de devant
do
	local dMn, dMx = boite(devant)
	local gMn, gMx = boite(gab)
	local aMn, aMx = boite(angle)
	local o = recouvre(dMn, dMx, gMn, gMx)
	note(("b. Canyon_Devant_NO_B %s -> %s ; GAB_Magasin_Nord %s -> %s ; recouvrement %s."):format(txt(dMn), txt(dMx), txt(gMn), txt(gMx), txt(o)))
	if o.X <= 0 or o.Y <= 0 or o.Z <= 0 then
		note("   plus de recouvrement : rien a faire.")
	else
		local recul = dMx.X - (gMn.X - MARGE)            -- glissement vers l'ouest pour finir a MARGE du magasin
		local accole = aMx.X - dMn.X                     -- longueur deja dans l'angle : on peut glisser jusqu'a la
		note(("   glissement vers l'ouest necessaire : %.1f ; recouvrement avec l'angle disponible : %.1f."):format(recul, accole))
		-- le module part du bout de l'angle (x0 = fin de l'angle) : en glissant vers l'ouest il passe derriere l'angle, au meme z,
		-- donc le mur reste continu ; son bout est s'arrete a MARGE du magasin (que le Mammouth recouvre).
		if recul <= 0 then
			note("   rien a faire.")
		elseif dMn.X - recul < X0 then
			note(("   A LA MAIN : le module sortirait de la zone a l'ouest (x %.1f < %d)."):format(dMn.X - recul, X0))
		else
			note(("   Canyon_Devant_NO_B glisse de %.1f vers l'ouest (bord est a x %.1f)."):format(recul, dMx.X - recul))
			actions[#actions + 1] = function() devant:PivotTo(devant:GetPivot() - Vector3.new(recul, 0, 0)) end
		end
	end
end

-- c. (10/12, 2e passage) le module de devant, glisse derriere l'angle, a sa face avant dans le meme plan que celle de l'angle
--    sur la longueur du recouvrement (21,7) : risque de z-fighting. On le recule de RECUL_Z (vers le fond, loin de la rue).
local RECUL_Z = 0.6
do
	local dMn, dMx = boite(devant)
	local aMn, aMx = boite(angle)
	local rx = math.min(dMx.X, aMx.X) - math.max(dMn.X, aMn.X)
	-- cote nord : la rue est en z = 0, la face avant d'un mur nord est son z le plus petit
	local dz = math.abs(dMn.Z - aMn.Z)
	note(("c. Canyon_Devant_NO_B et Canyon_Angle_NO_D : recouvrement en x %.1f ; faces avant a z %.2f et %.2f."):format(rx, dMn.Z, aMn.Z))
	if rx > 0.5 and dz < 0.3 then
		note(("   faces avant dans le meme plan : le module recule de %.1f vers le fond (z + %.1f)."):format(RECUL_Z, RECUL_Z))
		actions[#actions + 1] = function() devant:PivotTo(devant:GetPivot() + Vector3.new(0, 0, RECUL_Z)) end
	else
		note("   rien a faire.")
	end
end

if DRY_RUN then
	note(("[Z4 12] DRY_RUN termine : %d deplacement(s) prevu(s), rien n'a ete ecrit."):format(#actions))
	return fin()
end
if #actions == 0 then
	note("[Z4 12] rien a ecrire.")
	return fin()
end
local nm = backup(pilote)
note("   sauvegarde : MapBackups/" .. nm)
local rec = CS:TryBeginRecording("Z4_12_chevauchements")
for _, f in actions do f() end
if rec then CS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
note(("[Z4 12] %d deplacement(s) ecrit(s). Relancer zone4_07 : ces 2 paires ne doivent plus sortir au point 12."):format(#actions))
return fin()
