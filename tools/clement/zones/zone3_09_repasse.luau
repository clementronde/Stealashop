--!nocheck
-- Zone 3 Noel, script 09 : REPASSE complete apres la construction du 08/12 (map-zones, MAP-007).
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, apres zone3_02 a zone3_07. Rejouable : sauvegarde le pilote entier dans
--   ServerStorage/MapBackups/<date>_zone3_09_repasse, puis refait SES pieces (dossier Z3_Repasse et pieces RepIn_* des deux interieurs).
-- Ne touche que Workspace/_PROTO_ZONE3_NOEL. Aucun script, aucun Highlight, aucun tag, aucun attribut de jeu. Lighting, Terrain, Workspace/Map,
--   les prototypes des autres sessions et les 4 dossiers d'Ironix intacts. Les scripts 02 a 07 ne sont pas modifies.
-- Ce que fait ce script, dans l'ordre (chaque point est compte dans le compte rendu) :
--   1. mesures AVANT : rayons de la rue vers les deux vitres poursuivis derriere le verre (ou finissent-ils : mur, rayon, plafond, ciel ?), z-fighting, chevauchements ;
--   2. reperes (Trajets : passants, patrouilles, camion) : invisibles, sans collision ni requete, conserves (ce sont des donnees) ;
--   3. sol de neige : blanc casse bleute (jamais #FFFFFF), dalles a tenons (Plastic + Studs), conqueres le long des facades, des lampadaires, des bancs, traces de pas ;
--   4. mots peints SLOW et VILLAGE : plaque sombre + texte clair, plus grands, sens du mot regle par TEXTE_SOL_YAW ;
--   5. mobilier de rue : tas de cadeaux, bancs enneiges, boites aux lettres, traineaux, hors des 12 studs devant les vitres et des trajets des passants ;
--   6. interieurs : mur du fond de la vitrine decore (Atelier : papier raye rouge/creme, lambris sapin ; Poste : casiers de tri), pancartes avec pictogrammes OPAQUES
--      (un SurfaceGui derriere le verre ne s'affiche pas), objets sur le dessus des rayons, produits detailles ; PAS de colis fixes (le code pose les BOX_ sur ShelfSlot_01..10) ;
--   7. pieces jamais vues : interieur derriere la paroi, retire du pilote (reste dans la sauvegarde) si RETIRER_CACHES ; les murs du fond, des cotes, le plafond, la paroi et le sol restent ;
--   8. z-fighting : les faces confondues de couleurs differentes sont decalees de 0,03 (la plus petite piece) ; pieces du contrat protegees ;
--   9. mesures APRES, pieces qui flottent, textes presents, budget de pieces.
-- Pas de pack, pas de sucre d'orge ni de sucrerie (decision de Clement du 07/12), or du decor #C39443 (jamais #FFC21A).
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE3_NOEL"
local RETIRER_CACHES = true      -- false : seulement compter les pieces cachees
local TEXTE_SOL_YAW = -90        -- rotation (degres, autour de Y) des mots peints ; 90 pour les lire dans l'autre sens
local XC, ZF = 3167, 120
local SNOW_BASE = "B4C4E2"       -- neige du sol : blanc casse bleute (pas de #FFFFFF : la lumiere de jour la brule)
local DALLE_A, DALLE_B = "C6D4EC", "BACBE6"
local DATE = os.date("!%Y-%m-%d")

local out = {}
local function note(s) table.insert(out, s) end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[Z3 09] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local pilote = workspace:FindFirstChild(PILOTE)
if not pilote or not pilote:FindFirstChild("GAB_Magasin_Nord") or not pilote:FindFirstChild("GAB_Magasin_Sud") or not pilote:FindFirstChild("Z3_Decor") then
	note("[Z3 09] ARRET : pilote incomplet (lancer zone3_02 a 07 d'abord). Rien n'a ete touche.")
	return fin()
end
local CS = game:GetService("ChangeHistoryService")
local MS = game:GetService("MaterialService")
local SS = game:GetService("ServerStorage")
CS:SetWaypoint("zone3_09 debut")

-- ---------------------------------------------------------------- sauvegarde du pilote
local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local bname = ("%s_zone3_09_repasse"):format(DATE)
local nm, kk = bname, 1
while mb:FindFirstChild(nm) do kk += 1; nm = bname .. "_" .. kk end
local bk = pilote:Clone(); bk.Name = nm; bk.Parent = mb
note(("sauvegarde : MapBackups/%s (%d descendants)."):format(nm, #bk:GetDescendants()))

local function countParts()
	local n = 0
	for _, d in pilote:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
	return n
end
local partsAvant = countParts()

-- ---------------------------------------------------------------- nettoyage de ce que ce script refait
local old = pilote:FindFirstChild("Z3_Repasse")
if old then old:Destroy() end
local R = Instance.new("Folder"); R.Name = "Z3_Repasse"; R.Parent = pilote
local function sub(n) local f = Instance.new("Folder"); f.Name = n; f.Parent = R; return f end
local fSol, fCong, fTraces, fTextes, fMob = sub("Sol_Dalles"), sub("Congeres"), sub("Traces"), sub("Textes_Sol"), sub("Mobilier")
local STORES = {
	{ s = 1, name = "GAB_Magasin_Nord", kind = "A", label = "Atelier" },
	{ s = -1, name = "GAB_Magasin_Sud", kind = "P", label = "Poste" },
}
for _, st in STORES do
	st.model = pilote[st.name]
	st.int = st.model:FindFirstChild("Interior")
	if not st.int then st.int = Instance.new("Model"); st.int.Name = "Interior"; st.int.Parent = st.model end
	for _, c in st.int:GetChildren() do
		if c.Name:sub(1, 6) == "RepIn_" then c:Destroy() end
	end
end

-- ---------------------------------------------------------------- aides de construction
local STUDS_OK = MS:FindFirstChild("Studs") ~= nil
local function hex(h) return Color3.fromHex(h) end
local NEW = 0
local function paint(p, col, m)
	p.Color = hex(col)
	if m == "T" then
		p.Material = Enum.Material.Plastic
		if STUDS_OK then p.MaterialVariant = "Studs" end
	elseif m == "N" then p.Material = Enum.Material.Neon
	elseif m == "W" then p.Material = Enum.Material.Snow
	else p.Material = Enum.Material.SmoothPlastic end
end
-- o : collide, shadow, query (faux pour couper), tr, ball
local function mk(parent, name, size, cf, col, m, o)
	o = o or {}
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size
	p.CFrame = cf
	p.CanCollide = o.collide == true
	p.CastShadow = o.shadow == true
	p.CanTouch = false
	p.CanQuery = o.query ~= false
	p.Transparency = o.tr or 0
	if o.ball then p.Shape = Enum.PartType.Ball end
	paint(p, col, m)
	p.Parent = parent
	NEW += 1
	return p
end
-- boite en repere de magasin : u (le long de la facade, 0 = axe de la vitre), v (profondeur derriere la facade), h (hauteur) ; s = +1 nord (Atelier), -1 sud (Poste)
local function bx(parent, name, s, u0, u1, v0, v1, h0, h1, col, m, o)
	return mk(parent, name, Vector3.new(u1 - u0, h1 - h0, v1 - v0), CFrame.new(XC + (u0 + u1) / 2, (h0 + h1) / 2, s * (ZF + (v0 + v1) / 2)), col, m, o)
end

-- obstacles pour poser du decor : tout le decor existant, les facades, les magasins, les berges, et ce que ce script pose lui-meme
local opObst = OverlapParams.new()
opObst.FilterType = Enum.RaycastFilterType.Include
local berges = pilote.Z3_Rue:FindFirstChild("Rue") and pilote.Z3_Rue.Rue:FindFirstChild("Berges")
local obstRoots = { pilote.Z3_Decor, pilote.Z3_Facades, pilote.GAB_Magasin_Nord, pilote.GAB_Magasin_Sud, fMob, fCong }
if berges then table.insert(obstRoots, berges) end
opObst.FilterDescendantsInstances = obstRoots
local function bloque(cx, cy, cz, sx, sy, sz)
	return #workspace:GetPartBoundsInBox(CFrame.new(cx, cy, cz), Vector3.new(sx, sy, sz), opObst) > 0
end
-- taches de neige et langues de sable (hauteurs 0,045 a 0,21) : on ne pose rien dessus
local trans = {}
local transF = pilote:FindFirstChild("Transition")
if transF then
	for _, p in transF:GetChildren() do
		if p:IsA("BasePart") and (p.Name:sub(1, 12) == "Langue_Sable" or p.Name:sub(1, 11) == "Neige_Tache") then
			local c, s = p.CFrame, p.Size
			local hx = (math.abs(c.RightVector.X) * s.X + math.abs(c.UpVector.X) * s.Y + math.abs(c.LookVector.X) * s.Z) / 2
			local hz = (math.abs(c.RightVector.Z) * s.X + math.abs(c.UpVector.Z) * s.Y + math.abs(c.LookVector.Z) * s.Z) / 2
			table.insert(trans, { c.Position.X - hx, c.Position.X + hx, c.Position.Z - hz, c.Position.Z + hz })
		end
	end
end
local function surTransition(cx, cz, sx, sz)
	for _, t in trans do
		if cx + sx / 2 > t[1] and cx - sx / 2 < t[2] and cz + sz / 2 > t[3] and cz - sz / 2 < t[4] then return true end
	end
	return false
end
-- zone interdite au decor : les rayons de la rue vers les vitres (x 3118 a 3216) et les 12 studs devant chaque vitre, les trajets des passants (|z| 69 a 82), la porte (x 3204 a 3228 pres de la facade)
local function zoneInterdite(cx, cz, sx, sz)
	local az = math.abs(cz)
	if cx + sx / 2 > XC - 49 and cx - sx / 2 < XC + 49 then return true end
	if az + sz / 2 > 69 and az - sz / 2 < 82 then return true end
	if cx + sx / 2 > 3204 and cx - sx / 2 < 3228 and az > 96 then return true end
	return false
end

-- ---------------------------------------------------------------- bibliotheque de mesure (partagee par zone3_08 et zone3_09)
local function axisOk(p)
	local c = p.CFrame
	local function ax(v) return math.abs(v.X) > 0.9995 or math.abs(v.Y) > 0.9995 or math.abs(v.Z) > 0.9995 end
	return ax(c.RightVector) and ax(c.UpVector) and ax(c.LookVector)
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
local function isGlass(p)
	local n = p.Name
	if n == "Window" or n == "Shutter" or n:sub(1, 6) == "Shard_" then return true end
	local a = p.Parent
	while a do
		if a.Name == "WindowFractured" then return true end
		a = a.Parent
	end
	return false
end
-- pieces du contrat et pieces qu'on ne pousse jamais
local function isProtected(p)
	local n = p.Name
	if isGlass(p) or n == "SignPart" or n == "Door" or n == "Bounds" or n == "Floor" then return true end
	return false
end
-- pieces rectangulaires alignees sur les axes, visibles, hors sol continu (Sol, Transition, Trajets, NeigeFX)
local function collectBoxes(pilote, onlyUnder)
	local items = {}
	local skipTop = { Sol = true, Transition = true, Trajets = true, Z3_NeigeFX = true }
	for _, d in pilote:GetDescendants() do
		if d:IsA("Part") and d.Shape == Enum.PartType.Block and d.Transparency < 0.95 and axisOk(d) then
			local top = d
			while top.Parent and top.Parent ~= pilote do top = top.Parent end
			if not skipTop[top.Name] and (not onlyUnder or onlyUnder(d)) then
				local b = bounds(d)
				table.insert(items, { p = d, b = b, v = (b[2] - b[1]) * (b[4] - b[3]) * (b[6] - b[5]) })
			end
		end
	end
	return items
end
local function scanPairs(items, cb)
	local grid = {}
	for i, it in items do
		local b = it.b
		for ix = math.floor(b[1] / 20), math.floor(b[2] / 20) do
			for iz = math.floor(b[5] / 20), math.floor(b[6] / 20) do
				local k = ix * 64 + (iz + 32)
				local g = grid[k]
				if not g then g = {}; grid[k] = g end
				table.insert(g, i)
			end
		end
	end
	local seen = {}
	for _, g in grid do
		for a = 1, #g - 1 do
			for c = a + 1, #g do
				local i, j = g[a], g[c]
				if i > j then i, j = j, i end
				local key = i * 10000 + j
				if not seen[key] then
					seen[key] = true
					cb(items[i], items[j])
				end
			end
		end
	end
end
local function colDiff(a, b) return math.abs(a.R - b.R) + math.abs(a.G - b.G) + math.abs(a.B - b.B) end
-- z-fighting : deux faces confondues (a 0,012 pres), de meme sens, qui se recouvrent, sur des pieces de couleur ou de matiere differente
local function zfightPair(a, b)
	local A, B = a.b, b.b
	local ov = {}
	for k = 0, 2 do
		ov[k] = math.min(A[k * 2 + 2], B[k * 2 + 2]) - math.max(A[k * 2 + 1], B[k * 2 + 1])
	end
	for k = 0, 2 do
		local o1, o2 = (k + 1) % 3, (k + 2) % 3
		if ov[o1] > 0.05 and ov[o2] > 0.05 and ov[k] > 0.0 then
			if math.abs(A[k * 2 + 2] - B[k * 2 + 2]) < 0.012 then return k, 1 end
			-- les dessous au ras du sol ne se voient pas : ignores
			if math.abs(A[k * 2 + 1] - B[k * 2 + 1]) < 0.012 and not (k == 1 and A[3] < 0.6) then return k, -1 end
		end
	end
	return nil
end
local function growPart(p, k, sgn, d)
	local c = p.CFrame
	local axes = { c.RightVector, c.UpVector, c.LookVector }
	for j = 1, 3 do
		local v = axes[j]
		local comp = (k == 0 and v.X) or (k == 1 and v.Y) or v.Z
		if math.abs(comp) > 0.999 then
			local s = p.Size
			p.Size = Vector3.new(j == 1 and s.X + d or s.X, j == 2 and s.Y + d or s.Y, j == 3 and s.Z + d or s.Z)
			p.CFrame = p.CFrame + Vector3.new(k == 0 and sgn * d / 2 or 0, k == 1 and sgn * d / 2 or 0, k == 2 and sgn * d / 2 or 0)
			return true
		end
	end
	return false
end
-- renvoie le nombre de paires, la liste des 10 premieres, le nombre de pieces poussees (si fix)
local function zfightScan(pilote, fix)
	local items = collectBoxes(pilote)
	local pairsFound, names, fixed = 0, {}, 0
	scanPairs(items, function(a, b)
		local k, sgn = zfightPair(a, b)
		if not k then return end
		if colDiff(a.p.Color, b.p.Color) < 0.02 and a.p.Material == b.p.Material then return end
		pairsFound += 1
		if #names < 10 then table.insert(names, a.p:GetFullName():gsub("^Workspace%._PROTO_ZONE3_NOEL%.", "") .. " <> " .. b.p.Name) end
		if fix then
			local small = a.v <= b.v and a or b
			if not isProtected(small.p) then
				if growPart(small.p, k, sgn, 0.03) then fixed += 1 end
			else
				local big = small == a and b or a
				if not isProtected(big.p) and growPart(big.p, k, sgn, 0.03) then fixed += 1 end
			end
		end
	end)
	return pairsFound, names, fixed, #items
end
-- chevauchements objet par objet : deux objets de noms differents qui s'interpenetrent de plus de 0,35 sur les trois axes
local function objKey(n)
	local k = n:match("^([^_]+)_")
	if k then return k end
	return (n:gsub("%d+$", ""))
end
local function overlapScan(pilote, under)
	local items = collectBoxes(pilote, under)
	local n, list = 0, {}
	scanPairs(items, function(a, b)
		local ka, kb = objKey(a.p.Name), objKey(b.p.Name)
		if ka == kb or ka == "Neige" or kb == "Neige" or ka == "Cong" or kb == "Cong" then return end
		local A, B = a.b, b.b
		local d = math.huge
		for k = 0, 2 do d = math.min(d, math.min(A[k * 2 + 2], B[k * 2 + 2]) - math.max(A[k * 2 + 1], B[k * 2 + 1])) end
		if d > 0.35 then
			n += 1
			if #list < 12 then table.insert(list, ("%s <> %s (%.1f)"):format(a.p.Name, b.p.Name, d)) end
		end
	end)
	return n, list, #items
end
-- sondes : parts a interroger (tout le pilote sauf les verres) ; rayons de la rue vers une vitre, poursuivis derriere
local function nonGlassParts(pilote)
	local t = {}
	for _, d in pilote:GetDescendants() do
		if d:IsA("BasePart") and not isGlass(d) then table.insert(t, d) end
	end
	return t
end
local STREET_ORIGINS = {}
for _, oz in { 92, 70, 30, 0, -30, -60, -92 } do
	for ox = -45, 45, 15 do table.insert(STREET_ORIGINS, Vector3.new(3167 + ox, math.abs(oz) < 90 and 5.4 or 5.8, oz)) end
end
-- ---------------------------------------------------------------- 1. mesures AVANT
local function skyProbe(label)
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = nonGlassParts(pilote)
	local lines = {}
	for _, st in STORES do
		local w = st.model:FindFirstChild("Window")
		if not w then table.insert(lines, st.label .. " : Window absente"); continue end
		local hx = w.Size.X / 2 - 1.0
		local tally, tot, ciel = {}, 0, 0
		for _, o in STREET_ORIGINS do
			local oo = Vector3.new(o.X, o.Y, o.Z)
			for i = 0, 11 do
				for j = 0, 3 do
					local t = Vector3.new(XC - hx + 2 * hx * i / 11, w.Position.Y - w.Size.Y / 2 + 0.8 + (w.Size.Y - 1.6) * j / 3, w.Position.Z)
					local d = (t - oo)
					if math.sign(d.Z) == st.s then
						tot += 1
						local res = workspace:Raycast(oo, d.Unit * 700, rp)
						if not res then ciel += 1
						else
							local g = res.Instance.Name:gsub("%d+", "#")
							if g:sub(1, 6) == "Neige_" then g = "Neige_*" end
							tally[g] = (tally[g] or 0) + 1
						end
					end
				end
			end
		end
		local top = {}
		for g, n in tally do table.insert(top, { g, n }) end
		table.sort(top, function(a, b) return a[2] > b[2] end)
		local parts = {}
		for i = 1, math.min(7, #top) do table.insert(parts, ("%s %d"):format(top[i][1], top[i][2])) end
		table.insert(lines, ("%s : %d rayons derriere le verre, %d finissent dans le ciel ; arrivees : %s"):format(st.label, tot, ciel, table.concat(parts, ", ")))
	end
	return lines
end
local skyAvant = skyProbe("avant")
note("1. rayons de la rue derriere le verre, AVANT :")
for _, l in skyAvant do note("   " .. l) end
local zfAvant, zfAvantNames = zfightScan(pilote, false)
local ovScope = function(d)
	local a = d
	while a and a ~= pilote do
		if a.Name == "Z3_Decor" then return true end
		a = a.Parent
	end
	return false
end
local ovAvant, ovAvantList = overlapScan(pilote, ovScope)
note(("   z-fighting AVANT : %d paire(s) %s ; chevauchements du decor AVANT : %d %s"):format(zfAvant, #zfAvantNames > 0 and ("(" .. table.concat(zfAvantNames, " ; ", 1, math.min(4, #zfAvantNames)) .. ")") or "", ovAvant,
	#ovAvantList > 0 and ("(" .. table.concat(ovAvantList, " ; ", 1, math.min(4, #ovAvantList)) .. ")") or ""))

-- ---------------------------------------------------------------- 2. reperes : invisibles, sans collision ni requete, conserves (donnees pour Cantin et pour les trajets)
local nRep = 0
local trajets = pilote:FindFirstChild("Trajets")
if trajets then
	for _, d in trajets:GetDescendants() do
		if d:IsA("BasePart") then
			if d:GetAttribute("Z3_TransparenceAvant") == nil then d:SetAttribute("Z3_TransparenceAvant", d.Transparency) end
			d.Transparency = 1
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			d.CastShadow = false
			nRep += 1
		end
	end
end
-- aides du gabarit qui auraient survecu (volumes reserves, enveloppes) : meme traitement
local nAide = 0
for _, d in pilote:GetDescendants() do
	if d:IsA("BasePart") then
		local n = d.Name
		if n == "Zone12_Libre" or n == "Decor_Interdit" or n == "Salle_Volume" or n == "Enveloppe_Silhouette" or n == "Sapin_Geant_Volume" or n == "Patinoire_Reserve" then
			d.Transparency = 1; d.CanCollide = false; d.CanQuery = false; d.CanTouch = false; d.CastShadow = false
			nAide += 1
		end
	end
end
note(("2. reperes invisibles : %d pieces de Trajets (passants, patrouilles, camion) + %d aide(s) du gabarit ; conserves, rien supprime."):format(nRep, nAide))

-- ---------------------------------------------------------------- 3. sol de neige
-- 3a. neige de base : blanc casse bleute
local nBase = 0
local solF = pilote:FindFirstChild("Sol")
if solF then
	for _, p in solF:GetChildren() do
		if p:IsA("BasePart") and p.Name:sub(1, 5) == "Neige" then p.Color = hex(SNOW_BASE); nBase += 1 end
	end
end
local fondF = pilote.Z3_Facades:FindFirstChild("Sol_Fond")
if fondF then
	for _, p in fondF:GetChildren() do
		if p:IsA("BasePart") and p.Name:sub(1, 5) == "Neige" then p.Color = hex(SNOW_BASE); nBase += 1 end
	end
end
if transF then
	for _, p in transF:GetChildren() do
		if p:IsA("BasePart") and p.Name:sub(1, 11) == "Neige_Tache" then p.Color = hex("CBD8EE"); nBase += 1 end
	end
end
-- 3b. dalles de neige tassee, a tenons, sur les deux trottoirs (|z| 68,4 a 118,6) ; jamais sur le sable, le decor ou les berges ; 0,6 stud de joint
local ROWS = { { 68.4, 81.4 }, { 82.0, 95.0 }, { 95.6, 108.6 }, { 109.2, 118.6 } }
local nDalle, nDalleSkip = 0, 0
for _, s in { 1, -1 } do
	for r, row in ROWS do
		for ix = 0, 18 do
			local cx = 3038 + 15 * ix
			local sx = 14.4
			local cz = s * (row[1] + row[2]) / 2
			local sz = row[2] - row[1]
			if surTransition(cx, cz, sx, sz) or bloque(cx, 0.3, cz, sx, 0.5, sz) then
				nDalleSkip += 1
			else
				local ton = ((ix + r + (s > 0 and 0 or 1)) % 2 == 0) and DALLE_A or DALLE_B
				mk(fSol, ("Neige_Dalle_%03d"):format(nDalle + 1), Vector3.new(sx, 0.2, sz), CFrame.new(cx, 0.15, cz), ton, "T", { query = true })
				nDalle += 1
			end
		end
	end
end
-- 3c. congeres : trois blocs empiles (voxel), le long des facades hors vitre, devant les maisons voisines, autour des lampadaires et des bancs
local function congere(name, cx, cz, len, dep, h, yaw)
	local cf0 = CFrame.new(cx, 0, cz) * CFrame.Angles(0, math.rad(yaw or 0), 0)
	local function at(dy) return cf0 * CFrame.new(0, dy, 0) end
	mk(fCong, name .. "_a", Vector3.new(len, 0.55 * h, dep), at(0.275 * h), "D2DFF2", "T")
	mk(fCong, name .. "_b", Vector3.new(len * 0.72, 0.30 * h, dep * 0.7), at(0.70 * h), "DDE8F6", "T")
	mk(fCong, name .. "_c", Vector3.new(len * 0.36, 0.15 * h, dep * 0.45), at(0.925 * h), "E8F0FA", "T")
end
local nCong, nCongSkip = 0, 0
local function tryCongere(name, cx, cz, len, dep, h, yaw)
	if bloque(cx, h / 2, cz, len, h, dep) then nCongSkip += 1; return end
	congere(("Neige_Cong_%s"):format(name), cx, cz, len, dep, h, yaw)
	nCong += 1
end
for _, s in { 1, -1 } do
	local t = s > 0 and "N" or "S"
	-- pied de facade des magasins, hors de la vitre (x 3118 a 3216), de la porte et des 12 studs devant la vitre
	for i, a in { { 3101, 22, 3.0, 3.6 }, { 3238, 18, 3.0, 3.2 } } do
		tryCongere(("Fac%s%d"):format(t, i), a[1], s * 117.3, a[2], a[3], a[4])
	end
	-- devant les maisons voisines (facades a 138), sur les terrasses
	for i, cx in { 3041, 3058, 3075, 3260, 3276, 3292, 3308 } do
		tryCongere(("Vois%s%d"):format(t, i), cx, s * 135.6, 13, 3.2, 3.0 + (i % 3) * 0.6)
	end
end
local lampF = pilote.Z3_Decor.Decor:FindFirstChild("Lampadaires")
local nLamp = 0
if lampF then
	for _, p in lampF:GetChildren() do
		local id = p.Name:match("^Lampadaire(%d+)_Socle$")
		if id then
			local top = p.Position.Y + p.Size.Y / 2
			local h = math.clamp(top * 0.62, 0.7, 1.5)
			local w = math.max(p.Size.X, p.Size.Z) + 3.4
			-- pas de test d'obstacle : le monticule entoure volontairement le pied du lampadaire
			congere("Neige_Cong_Lamp" .. id, p.Position.X, p.Position.Z, w, w, h)
			nCong += 1; nLamp += 1
		end
	end
end
local rueF = pilote.Z3_Decor.Decor:FindFirstChild("Rue")
local nBanc = 0
if rueF then
	for _, p in rueF:GetChildren() do
		local id = p.Name:match("^Banc(%d+)_Assise$")
		if id then
			-- couche de neige sur l'assise et un monticule a chaque bout
			mk(fMob, "Neige_BancCap" .. id, Vector3.new(p.Size.X, 0.3, p.Size.Z), p.CFrame * CFrame.new(0, p.Size.Y / 2 + 0.15, 0), "E6EEF9", "T")
			for _, sg in { -1, 1 } do
				local c = p.CFrame * CFrame.new(sg * (p.Size.X / 2 + 1.3), 0, 0)
				congere(("Neige_Cong_Banc%s%s"):format(id, sg > 0 and "D" or "G"), c.Position.X, c.Position.Z, 2.6, 2.6, 1.6, math.deg(math.atan2(-p.CFrame.LookVector.X, -p.CFrame.LookVector.Z)))
				nCong += 1
			end
			nBanc += 1
		end
	end
end
note(("3. sol : %d pieces de neige recolorees (blanc casse bleute #%s, jamais #FFFFFF) ; %d dalles a tenons posees (%d ecartees : sable, decor, berges) ; %d congeres (dont %d lampadaires, %d bancs, %d ecartees)."):format(
	nBase, SNOW_BASE, nDalle, nDalleSkip, nCong, nLamp, nBanc, nCongSkip))
-- 3d. traces de pas : deux files par trottoir (hors passants : ce sont des empreintes, pas des reperes), et un chemin vers la porte
local nTrace = 0
local function trace(name, cx, cz, yaw)
	if surTransition(cx, cz, 1.6, 2.4) or bloque(cx, 0.3, cz, 1.6, 0.4, 2.4) then return end
	mk(fTraces, "Neige_Trace_" .. name, Vector3.new(1.4, 0.04, 2.2), CFrame.new(cx, 0.27, cz) * CFrame.Angles(0, math.rad(yaw), 0), "98ABD2", "S")
	nTrace += 1
end
for _, s in { 1, -1 } do
	local t = s > 0 and "N" or "S"
	for i = 0, 22 do
		local cx = 3090 + i * 7.3
		trace(("%s%d"):format(t, i), cx, s * (86.5 + ((i % 2 == 0) and -0.9 or 0.9)), 90)
	end
	for i = 0, 8 do
		trace(("%sP%d"):format(t, i), 3216 + ((i % 2 == 0) and -0.8 or 0.8), s * (87 + i * 3.4), 0)
	end
end
note(("   %d traces de pas (disques 1,4 x 2,2, hauteur 0,27, au-dessus des dalles)."):format(nTrace))

-- ---------------------------------------------------------------- 4. mots peints : plaque sombre + texte clair, plus grands
local marques = pilote.Z3_Rue:FindFirstChild("Rue") and pilote.Z3_Rue.Rue:FindFirstChild("Marques")
local nMots = 0
for _, w in { { "Slow", "SLOW", 20, 8.5, 3128, -26 }, { "Village", "VILLAGE", 34, 8.5, 3086, 22 } } do
	local x, z = w[5], w[6]
	local o = marques and marques:FindFirstChild("Marque_Mot_" .. w[1])
	if o then x, z = o.Position.X, o.Position.Z; o:Destroy() end
	local rot = CFrame.Angles(0, math.rad(TEXTE_SOL_YAW), 0)
	local function at(y) return CFrame.new(x, y, z) * rot end
	-- couches : plaque sombre (0,100 a 0,140), bord clair (0,115 a 0,160), fond sombre (0,130 a 0,180), texte transparent (0,185 a 0,215) ; chaque face a au moins 0,015 des autres
	mk(fTextes, "Plaque_" .. w[1], Vector3.new(w[3] + 2.4, 0.04, w[4] + 1.8), at(0.12), "1B2A4A", "S")
	mk(fTextes, "Plaque_Bord_" .. w[1], Vector3.new(w[3] + 1.4, 0.045, w[4] + 0.8), at(0.1375), "F4F6FA", "S")
	mk(fTextes, "Plaque_Fond_" .. w[1], Vector3.new(w[3] + 0.6, 0.05, w[4]), at(0.155), "1B2A4A", "S")
	local tp = mk(fTextes, "Texte_" .. w[1], Vector3.new(w[3], 0.03, w[4]), at(0.2), "F4F6FA", "S", { tr = 1, query = false })
	local g = Instance.new("SurfaceGui")
	g.Name = "Gui_Top"; g.Face = Enum.NormalId.Top
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = 14; g.LightInfluence = 0.3; g.MaxDistance = 700
	g.Parent = tp
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.AnchorPoint = Vector2.new(0.5, 0.5); l.Position = UDim2.fromScale(0.5, 0.5); l.Size = UDim2.fromScale(0.92, 0.84)
	l.Text = w[2]; l.TextScaled = true; l.TextWrapped = true
	l.Font = Enum.Font.GothamBlack; l.TextColor3 = hex("F4F6FA")
	l.Parent = g
	nMots += 1
end
note(("4. mots peints : %d (SLOW 20 x 8,5 et VILLAGE 34 x 8,5 studs, blanc sur plaque bleu nuit avec bord clair ; ancien texte de 8 x 16 retire). Sens des lettres : TEXTE_SOL_YAW = %d."):format(nMots, TEXTE_SOL_YAW))

-- ---------------------------------------------------------------- 5. mobilier de rue (sans sucre d'orge ni sucrerie : choix de Clement du 07/12)
local nMob, nMobSkip = 0, 0
local function placer(name, cx, cz, fx, fz, builder)
	if zoneInterdite(cx, cz, fx, fz) or surTransition(cx, cz, fx, fz) or bloque(cx, 2.5, cz, fx, 5, fz) then nMobSkip += 1; return false end
	builder(cx, cz)
	nMob += 1
	return true
end
local PAL_CADEAU = { { "C8281F", "F2E9C9" }, { "2A6FE0", "F2E9C9" }, { "36B04A", "C8281F" }, { "EE7420", "1B2A4A" }, { "E4609A", "F2E9C9" } }
local function cadeau(par, name, cx, y0, cz, w, h, d, pal)
	mk(par, name .. "_Boite", Vector3.new(w, h, d), CFrame.new(cx, y0 + h / 2, cz), pal[1], "T")
	mk(par, name .. "_RubanA", Vector3.new(0.9, h, d + 0.3), CFrame.new(cx, y0 + h / 2 + 0.06, cz), pal[2], "S")
	mk(par, name .. "_RubanB", Vector3.new(w + 0.3, h, 0.9), CFrame.new(cx, y0 + h / 2 + 0.06, cz), pal[2], "S")
end
local function tasCadeaux(id, cx, cz)
	local par = Instance.new("Folder"); par.Name = "Cadeaux" .. id; par.Parent = fMob
	local k = id % #PAL_CADEAU
	cadeau(par, "Cadeau" .. id .. "_1", cx, 0, cz, 5.2, 3.2, 5.2, PAL_CADEAU[k + 1])
	cadeau(par, "Cadeau" .. id .. "_2", cx + 0.5, 3.2, cz - 0.4, 3.8, 2.4, 3.8, PAL_CADEAU[(k + 1) % #PAL_CADEAU + 1])
	cadeau(par, "Cadeau" .. id .. "_3", cx - 0.3, 5.6, cz + 0.2, 2.6, 1.8, 2.6, PAL_CADEAU[(k + 2) % #PAL_CADEAU + 1])
	mk(par, "Cadeau" .. id .. "_Neige", Vector3.new(3.0, 0.35, 3.0), CFrame.new(cx - 0.3, 7.4 + 0.18, cz + 0.2), "E6EEF9", "T")
	mk(par, "Cadeau" .. id .. "_NeigeBas", Vector3.new(6.2, 0.9, 6.2), CFrame.new(cx, 0.4, cz), "D2DFF2", "T")
end
local function banc(id, cx, cz, s)
	local par = Instance.new("Folder"); par.Name = "Banc" .. id .. "N"; par.Parent = fMob
	local bz = s * 0.9    -- dossier cote facade (la rue est du cote de z = 0)
	for _, dx in { -2.5, 2.5 } do
		mk(par, ("BancN%d_Pied%s"):format(id, dx < 0 and "G" or "D"), Vector3.new(0.5, 1.5, 2.0), CFrame.new(cx + dx, 0.75, cz), "22252C", "S")
	end
	mk(par, "BancN" .. id .. "_Assise", Vector3.new(6.6, 0.5, 2.2), CFrame.new(cx, 1.75, cz), "8A5A3B", "T")
	mk(par, "BancN" .. id .. "_Dossier", Vector3.new(6.6, 1.8, 0.45), CFrame.new(cx, 2.95, cz + bz), "5E3B26", "T")
	mk(par, "BancN" .. id .. "_NeigeA", Vector3.new(6.4, 0.3, 2.0), CFrame.new(cx, 2.15, cz), "E6EEF9", "T")
	mk(par, "BancN" .. id .. "_NeigeD", Vector3.new(6.4, 0.3, 0.6), CFrame.new(cx, 3.99, cz + bz), "E6EEF9", "T")
	congere(("Neige_Cong_BancN%dG"):format(id), cx - 4.6, cz, 2.6, 2.6, 1.4)
	congere(("Neige_Cong_BancN%dD"):format(id), cx + 4.6, cz, 2.6, 2.6, 1.4)
end
local function boite(id, cx, cz)
	local par = Instance.new("Folder"); par.Name = "Boite" .. id; par.Parent = fMob
	mk(par, "Boite" .. id .. "_Pied", Vector3.new(0.7, 4.2, 0.7), CFrame.new(cx, 2.1, cz), "22252C", "S")
	mk(par, "Boite" .. id .. "_Corps", Vector3.new(2.8, 2.4, 2.2), CFrame.new(cx, 5.4, cz), "C8281F", "T")
	mk(par, "Boite" .. id .. "_Toit", Vector3.new(3.1, 0.5, 2.5), CFrame.new(cx, 6.85, cz), "9B1C14", "S")
	mk(par, "Boite" .. id .. "_Fente", Vector3.new(1.8, 0.25, 0.2), CFrame.new(cx, 5.9, cz - 1.15), "1B2A4A", "S")
	mk(par, "Boite" .. id .. "_Neige", Vector3.new(2.6, 0.35, 2.1), CFrame.new(cx, 7.28, cz), "E6EEF9", "T")
end
local function traineau(id, cx, cz)
	local par = Instance.new("Folder"); par.Name = "Traineau" .. id; par.Parent = fMob
	for _, dz in { -1.3, 1.3 } do
		mk(par, ("Traineau%d_Patin%s"):format(id, dz < 0 and "G" or "D"), Vector3.new(6.6, 0.3, 0.5), CFrame.new(cx, 0.3, cz + dz), "22252C", "S")
		mk(par, ("Traineau%d_Cambre%s"):format(id, dz < 0 and "G" or "D"), Vector3.new(0.5, 1.0, 0.5), CFrame.new(cx + 3.3, 0.8, cz + dz), "22252C", "S")
	end
	mk(par, "Traineau" .. id .. "_Plateau", Vector3.new(5.8, 0.5, 3.2), CFrame.new(cx - 0.2, 0.85, cz), "C8281F", "T")
	mk(par, "Traineau" .. id .. "_Dos", Vector3.new(0.5, 1.8, 3.0), CFrame.new(cx - 2.9, 1.9, cz), "9B1C14", "T")
	cadeau(par, "Traineau" .. id .. "_C1", cx - 0.6, 1.1, cz - 0.7, 2.2, 1.8, 1.7, PAL_CADEAU[2])
	cadeau(par, "Traineau" .. id .. "_C2", cx + 1.4, 1.1, cz + 0.6, 1.8, 1.4, 1.6, PAL_CADEAU[3])
end
local nId = 0
for _, s in { 1, -1 } do
	for _, g in { { 3098, 104 }, { 3236, 104 }, { 3252, 94 }, { 3290, 92 }, { 3306, 108 }, { 3078, 96 }, { 3104, 112 } } do
		nId += 1
		placer("Cadeaux" .. nId, g[1], s * g[2], 7, 7, function(cx, cz) tasCadeaux(nId, cx, cz) end)
	end
	for _, b in { { 3262, 93 }, { 3294, 100 }, { 3106, 90 } } do
		nId += 1
		placer("Banc" .. nId, b[1], s * b[2], 11, 4, function(cx, cz) banc(nId, cx, cz, s) end)
	end
end
placer("Boite1", 3256, -106, 4, 4, function(cx, cz) boite(1, cx, cz) end)
placer("Boite2", 3112, -112, 4, 4, function(cx, cz) boite(2, cx, cz) end)
placer("Traineau1", 3270, 106, 8, 6, function(cx, cz) traineau(1, cx, cz) end)
placer("Traineau2", 3102, 98, 8, 6, function(cx, cz) traineau(2, cx, cz) end)
note(("5. mobilier de rue : %d ensembles poses (cadeaux, bancs enneiges, boites aux lettres, traineaux), %d emplacements ecartes (decor, sable, rayons des vitres, trajets des passants)."):format(nMob, nMobSkip))

-- ---------------------------------------------------------------- 6. interieurs : mur du fond de la vitrine, pictogrammes opaques, dessus des rayons, produits
-- La salle fait 157,5 de profondeur ; le fond (Int_Fond), les flancs, le plafond, la paroi (Int_Paroi a v 12,4) et le sol (Floor) la ferment deja.
-- Ce qu'on voit derriere la vitre, c'est la vitrine (12 de profondeur) : etageres, paroi, pancartes. La paroi est donc le « mur du fond » a decorer.
local nInt = {}
do
	local LAYER = { [0] = { 29.55, 30.0 }, [1] = { 29.2, 29.55 }, [2] = { 28.9, 29.2 } }
	local PIC = {
		A = {
			{ -- ours (pancarte rouge)
				{ -2.6, 2.6, 39.2, 43.8, "C98F5A", 0 }, { -3.4, -1.6, 43.8, 45.4, "C98F5A", 0 }, { 1.6, 3.4, 43.8, 45.4, "C98F5A", 0 }, { -1.5, 1.5, 39.2, 41.6, "EFE3C2", 1 },
				{ -0.6, 0.6, 40.6, 41.6, "22252C", 2 }, { -2.0, -1.0, 42.2, 43.2, "22252C", 1 }, { 1.0, 2.0, 42.2, 43.2, "22252C", 1 },
			},
			{ -- train (pancarte bleue)
				{ -5.5, 1.5, 40.3, 43.8, "EFE3C2", 0 }, { 1.5, 5.5, 40.3, 45.0, "C8281F", 0 }, { -4.5, -2.7, 43.8, 45.4, "22252C", 0 }, { -4.5, -2.7, 38.6, 40.3, "22252C", 0 },
				{ -0.7, 1.1, 38.6, 40.3, "22252C", 0 }, { 2.9, 4.7, 38.6, 40.3, "22252C", 0 }, { 2.3, 4.7, 42.6, 44.2, "8FD0F0", 1 },
			},
			{ -- cadeau (pancarte verte)
				{ -3.4, 3.4, 39.0, 43.6, "C8281F", 0 }, { -0.6, 0.6, 39.0, 43.6, "F2E9C9", 1 }, { -3.4, 3.4, 40.8, 42.0, "F2E9C9", 2 }, { -2.2, -0.2, 43.6, 44.9, "F2E9C9", 0 }, { 0.2, 2.2, 43.6, 44.9, "F2E9C9", 0 },
			},
		},
		P = {
			{ -- colis (pancarte rouge)
				{ -4.0, 4.0, 39.0, 44.0, "C98F5A", 0 }, { -0.4, 0.4, 39.0, 44.0, "22252C", 1 }, { -4.0, 4.0, 41.2, 41.8, "22252C", 2 }, { 1.0, 3.4, 42.2, 43.6, "F2E9C9", 1 },
			},
			{ -- lettre (pancarte creme)
				{ -4.6, 4.6, 39.4, 44.6, "1F43A3", 0 }, { -0.9, 0.9, 41.2, 43.0, "C8281F", 1 }, { -3.4, 0.4, 40.0, 40.5, "F2E9C9", 1 }, { -3.4, 2.0, 40.7, 41.1, "F2E9C9", 1 }, { 2.4, 4.0, 42.8, 44.2, "EE7420", 1 },
			},
			{ -- timbre (pancarte orange)
				{ -3.4, 3.4, 38.9, 44.9, "F4F6FA", 0 }, { -2.6, 2.6, 39.7, 44.1, "C8281F", 1 }, { -1.3, 1.3, 41.0, 42.8, "1B2A4A", 2 },
			},
		},
	}
	-- objets poses sur le dessus des rayons (h 29 a 35, u -46 a 46, v 6,3 a 11,6) : {u0, u1, v0, v1, h0, h1, couleur}
	local TOP = {
		A = {
			{ -37, -31, 6.6, 11.2, 29.0, 32.2, "C98F5A" }, { -36.4, -31.6, 7.1, 10.7, 32.2, 34.2, "C98F5A" }, { -36.4, -35.2, 7.6, 8.8, 34.2, 35.0, "C98F5A" }, { -32.8, -31.6, 7.6, 8.8, 34.2, 35.0, "C98F5A" },
			{ -35.2, -32.8, 6.6, 7.1, 32.6, 33.6, "EFE3C2" }, { -34.4, -33.6, 6.3, 6.6, 33.0, 33.6, "22252C" }, { -35.4, -32.6, 6.3, 6.6, 30.6, 31.6, "C8281F" },
			{ -35.9, -35.3, 6.8, 7.1, 33.2, 33.8, "22252C" }, { -32.7, -32.1, 6.8, 7.1, 33.2, 33.8, "22252C" },
			{ -11.2, -4.8, 6.8, 11.2, 29.0, 31.4, "36B04A" }, { -10.2, -5.8, 7.3, 10.7, 31.4, 33.4, "C8281F" }, { -9.2, -6.8, 7.8, 10.2, 33.4, 34.9, "2A6FE0" },
			{ -8.4, -7.6, 6.6, 11.4, 29.05, 31.5, "F2E9C9" }, { -8.4, -7.6, 7.1, 10.9, 31.45, 33.5, "F2E9C9" },
			{ 12.4, 15.6, 7.4, 10.4, 29.0, 30.8, "2A6FE0" }, { 12.2, 15.8, 7.2, 10.6, 30.8, 33.2, "C8281F" }, { 12.1, 15.9, 7.1, 10.7, 31.6, 32.2, "C39443" },
			{ 12.8, 15.2, 7.6, 10.2, 33.2, 34.3, "EFE3C2" }, { 12.6, 15.4, 7.4, 10.4, 34.3, 35.0, "22252C" },
			{ 29.2, 39.2, 6.8, 7.4, 29.0, 29.4, "22252C" }, { 29.2, 39.2, 10.0, 10.6, 29.0, 29.4, "22252C" }, { 29.8, 38.6, 6.8, 10.6, 29.4, 30.4, "C8281F" }, { 29.4, 30.2, 6.8, 10.6, 30.4, 32.2, "9B1C14" },
			{ 31.6, 34.6, 7.4, 10.0, 30.4, 32.8, "EE7420" }, { 35.4, 37.8, 7.6, 9.8, 30.4, 32.2, "36B04A" }, { 32.7, 33.5, 7.2, 10.2, 30.45, 32.9, "F2E9C9" }, { 35.9, 36.7, 7.4, 10.0, 30.45, 32.3, "F2E9C9" },
		},
		P = {
			{ -37.4, -30.6, 6.8, 11.2, 29.0, 31.6, "C98F5A" }, { -36.4, -31.6, 7.2, 10.8, 31.6, 33.8, "B87D48" }, { -34.4, -33.6, 6.6, 11.4, 29.05, 31.7, "22252C" }, { -34.4, -33.6, 7.0, 11.0, 31.65, 33.9, "22252C" },
			{ -36.4, -34.8, 6.5, 6.8, 30.0, 31.2, "F2E9C9" },
			{ -11.6, -4.4, 6.6, 11.0, 29.0, 32.6, "2A6FE0" }, { -9.4, -6.6, 7.6, 10.0, 32.6, 33.8, "59616D" }, { -9.6, -6.4, 7.4, 10.2, 33.8, 34.4, "C8281F" }, { -9.8, -6.2, 6.3, 6.6, 30.2, 31.8, "F2E9C9" },
			{ 10.4, 17.6, 7.2, 10.8, 29.0, 29.9, "F2E9C9" }, { 10.7, 17.9, 7.0, 10.6, 29.9, 30.8, "F4F6FA" }, { 10.2, 17.4, 7.3, 10.9, 30.8, 31.7, "F2E9C9" }, { 10.6, 17.8, 7.1, 10.7, 31.7, 32.6, "DDE8F6" },
			{ 11.6, 12.8, 8.0, 9.2, 32.6, 32.75, "C8281F" }, { 14.0, 15.4, 7.6, 9.0, 32.6, 32.75, "1F43A3" },
			{ 31.6, 36.4, 6.8, 10.6, 29.0, 33.2, "C8281F" }, { 31.3, 36.7, 6.6, 10.8, 33.2, 33.8, "9B1C14" }, { 32.4, 35.6, 6.5, 6.8, 31.6, 32.0, "1B2A4A" }, { 31.5, 36.5, 6.8, 10.6, 33.8, 34.15, "E6EEF9" },
		},
	}
	local BULB = { "FF5A4A", "FFD7A1", "47D16C", "5AA9FF" }
	for _, st in STORES do
		local s, kind, int = st.s, st.kind, st.int
		local cnt = 0
		local function ib(name, u0, u1, v0, v1, h0, h1, col, m, o)
			cnt += 1
			return bx(int, "RepIn_" .. name, s, u0, u1, v0, v1, h0, h1, col, m, o)
		end
		-- mur du fond : devant la paroi (face de la paroi a v 12,4), epaisseur 0,5
		local lightHost
		if kind == "A" then
			ib("MurLambris", -52, 52, 11.9, 12.4, 0.45, 6.2, "12603F", "T")
			ib("MurFrise", -52, 52, 11.8, 12.4, 6.2, 7.1, "C39443", "T")
			for i = 0, 12 do
				ib("MurRaie" .. i, -52 + i * 8, -44 + i * 8, 11.9, 12.4, 7.1, 29.3, (i % 2 == 0) and "C8281F" or "EFE3C2", "T")
			end
			lightHost = ib("MurCimaise", -52, 52, 11.8, 12.4, 29.3, 30.4, "C39443", "T")
			for i = 0, 15 do
				ib("MurAmpoule" .. i, -48 + i * 6.4 - 0.45, -48 + i * 6.4 + 0.45, 11.0, 11.9, 28.0, 28.9, BULB[i % 4 + 1], "N")
			end
		else
			lightHost = ib("MurPlaque", -52, 52, 11.9, 12.4, 0.45, 30.4, "EFE3C2", "T")
			for row = 0, 4 do
				local h0 = 1.6 + row * 5.7
				for col = 0, 11 do
					local u0 = -50.4 + col * 8.4
					ib(("MurCase%d_%d"):format(row, col), u0, u0 + 7.0, 11.5, 11.9, h0, h0 + 4.4, "1B2A4A", "T")
					if (row + col) % 3 == 0 then
						ib(("MurEtiq%d_%d"):format(row, col), u0 + 1.8, u0 + 5.2, 11.1, 11.5, h0 + 0.9, h0 + 2.4, ({ "C8281F", "F2E9C9", "1FC0BE" })[(row + col) % 3 + 1])
					end
				end
			end
			ib("MurCimaise", -52.3, 52.3, 11.8, 12.3, 29.4, 30.5, "C39443", "T")
		end
		local pl = Instance.new("PointLight")
		pl.Color = hex("FFD7A1"); pl.Range = 26; pl.Brightness = 1.1; pl.Shadows = false
		pl.Parent = lightHost
		-- pictogrammes opaques sur les trois pancartes (u -34, 0, 34), devant leur face (v 30)
		for k, uu in { -34, 0, 34 } do
			for q, r in PIC[kind][k] do
				local lay = LAYER[r[6]]
				ib(("Pic%d_%d"):format(k, q), uu + r[1], uu + r[2], lay[1], lay[2], r[3], r[4], r[5], "S")
			end
		end
		-- dessus des rayons
		for q, r in TOP[kind] do
			ib("Dessus" .. q, r[1], r[2], r[3], r[4], r[5], r[6], r[7], ((r[2] - r[1]) >= 3 and (r[6] - r[5]) >= 1.5) and "T" or "S")
		end
		-- produits detailles (6 positions par rang : u = -37,5 a 37,5 ; rangs a h 1 et 15 ; le type suit (k + rang) % 3 comme dans zone3_06)
		for r = 0, 1 do
			local hb = (r == 0) and 1.0 or 15.0
			for k = 0, 5 do
				local uu = -37.5 + 15 * k
				local t = (k + r) % 3
				local id = ("%d%d"):format(r, k)
				if kind == "A" then
					if t == 0 then
						ib("OursOreille1_" .. id, uu - 1.8, uu - 0.6, 7.6, 8.8, hb + 7.6, hb + 8.6, "C98F5A", "S")
						ib("OursOreille2_" .. id, uu + 0.6, uu + 1.8, 7.6, 8.8, hb + 7.6, hb + 8.6, "C98F5A", "S")
						ib("OursNoeud" .. id, uu - 1.6, uu + 1.6, 6.0, 6.4, hb + 3.0, hb + 4.1, "C8281F", "S")
						ib("OursOeil1_" .. id, uu - 1.1, uu - 0.5, 6.5, 6.8, hb + 6.5, hb + 7.1, "22252C", "S")
						ib("OursOeil2_" .. id, uu + 0.5, uu + 1.1, 6.5, 6.8, hb + 6.5, hb + 7.1, "22252C", "S")
						ib("OursMuseau" .. id, uu - 1.0, uu + 1.0, 6.4, 6.8, hb + 5.2, hb + 6.2, "C98F5A", "S")
					elseif t == 1 then
						ib("TrainRoue1_" .. id, uu - 2.0, uu - 0.8, 6.3, 6.6, hb + 0.2, hb + 1.4, "22252C", "S")
						ib("TrainRoue2_" .. id, uu - 0.6, uu + 0.6, 6.3, 6.6, hb + 0.2, hb + 1.4, "22252C", "S")
						ib("TrainRoue3_" .. id, uu + 0.8, uu + 2.0, 6.3, 6.6, hb + 0.2, hb + 1.4, "22252C", "S")
						ib("TrainCheminee" .. id, uu - 1.9, uu - 0.9, 7.4, 8.4, hb + 5.4, hb + 6.6, "22252C", "S")
						ib("TrainCadeau" .. id, uu + 0.9, uu + 1.9, 7.4, 8.4, hb + 4.6, hb + 5.8, "36B04A", "S")
					else
						ib("CasseCeinture" .. id, uu - 1.9, uu + 1.9, 6.7, 7.0, hb + 2.8, hb + 3.6, "C39443", "S")
						ib("CasseOeil1_" .. id, uu - 1.0, uu - 0.4, 6.9, 7.2, hb + 7.2, hb + 7.8, "22252C", "S")
						ib("CasseOeil2_" .. id, uu + 0.4, uu + 1.0, 6.9, 7.2, hb + 7.2, hb + 7.8, "22252C", "S")
						ib("CasseBande" .. id, uu - 2.3, uu + 2.3, 6.7, 7.0, hb + 8.4, hb + 9.0, "C39443", "S")
					end
				else
					if t == 0 then
						ib("LettreTimbre1_" .. id, uu - 1.6, uu - 0.4, 7.2, 8.6, hb + 3.8, hb + 3.95, "C8281F", "S")
						ib("LettreTimbre2_" .. id, uu + 0.2, uu + 1.4, 8.0, 9.4, hb + 3.8, hb + 3.95, "1F43A3", "S")
						ib("LettreEtiq" .. id, uu - 0.8, uu + 0.8, 5.8, 6.0, hb + 1.2, hb + 2.4, "F2E9C9", "S")
					elseif t == 1 then
						ib("SacEtiq" .. id, uu - 1.5, uu + 1.5, 5.9, 6.2, hb + 2.0, hb + 4.0, "F2E9C9", "S")
						ib("SacPastille" .. id, uu - 0.5, uu + 0.5, 5.7, 5.9, hb + 2.8, hb + 3.4, "C8281F", "S")
					else
						ib("PaquetFicelle" .. id, uu - 2.6, uu + 2.6, 6.1, 6.4, hb + 1.8, hb + 2.4, "22252C", "S")
						ib("PaquetEtiq" .. id, uu + 0.8, uu + 2.2, 6.2, 6.4, hb + 2.9, hb + 4.0, "C8281F", "S")
					end
				end
			end
		end
		nInt[st.label] = cnt
	end
end
note(("6. interieurs : %d pieces RepIn_* dans l'Atelier, %d dans la Poste (mur du fond, pictogrammes opaques sur les 3 pancartes, dessus des rayons, produits) ; 1 PointLight chaude par magasin. Aucun colis fixe."):format(nInt.Atelier or 0, nInt.Poste or 0))

-- ---------------------------------------------------------------- 7. pieces jamais vues de la rue ni du trottoir (rayons : 49 origines x 7 points par piece ; une piece est vue si un rayon l'atteint en premier)
local KEEP = { Int_Fond = true, Int_FlancG = true, Int_FlancD = true, Int_Plafond = true, Int_Paroi = true }
local function sees(p, rp)
	local c, s = p.CFrame, p.Size
	local pts = { c.Position }
	for _, o in { Vector3.new(0.4 * s.X, 0, 0), Vector3.new(-0.4 * s.X, 0, 0), Vector3.new(0, 0.4 * s.Y, 0), Vector3.new(0, -0.4 * s.Y, 0), Vector3.new(0, 0, 0.4 * s.Z), Vector3.new(0, 0, -0.4 * s.Z) } do
		table.insert(pts, (c * CFrame.new(o)).Position)
	end
	for _, pt in pts do
		for _, o in STREET_ORIGINS do
			local d = pt - o
			local res = workspace:Raycast(o, d.Unit * (d.Magnitude + 0.5), rp)
			if res and res.Instance == p then return true end
		end
	end
	return false
end
local rpV = RaycastParams.new()
rpV.FilterType = Enum.RaycastFilterType.Include
rpV.FilterDescendantsInstances = nonGlassParts(pilote)
local caches, cachesRep, nTest, tallyH = {}, 0, 0, {}
for _, st in STORES do
	for i, p in st.int:GetChildren() do
		if p:IsA("BasePart") and not KEEP[p.Name] then
			nTest += 1
			if nTest % 30 == 0 then task.wait() end
			if not sees(p, rpV) then
				if p.Name:sub(1, 6) == "RepIn_" then cachesRep += 1
				else
					table.insert(caches, p)
					local g = p.Name:gsub("%d+", "#"):gsub("^(%a+).*", "%1")
					tallyH[g] = (tallyH[g] or 0) + 1
				end
			end
		end
	end
end
local th = {}
for g, n in tallyH do table.insert(th, ("%s %d"):format(g, n)) end
table.sort(th)
local nRetire = 0
if RETIRER_CACHES then
	for _, p in caches do p:Destroy(); nRetire += 1 end
end
note(("7. pieces d'interieur jamais vues : %d sur %d testees (%s) ; %s ; %d piece(s) RepIn_ non vue(s) (a regarder : gardees). Gardes : fond, flancs, plafond, paroi, sol."):format(
	#caches, nTest, table.concat(th, ", "), RETIRER_CACHES and (nRetire .. " retirees du pilote, toujours dans la sauvegarde") or "AUCUNE retiree (RETIRER_CACHES = false)", cachesRep))

-- ---------------------------------------------------------------- 8. z-fighting : decalage de 0,03 de la plus petite piece (pieces du contrat protegees)
local zfN, zfNames, zfFixed, zfItems = zfightScan(pilote, true)
local zfApres, zfApresNames = zfightScan(pilote, false)
note(("8. z-fighting : %d paire(s) de faces confondues et de couleurs differentes sur %d pieces ; %d piece(s) decalee(s) de 0,03 ; APRES : %d paire(s) %s. Premieres : %s"):format(
	zfN, zfItems, zfFixed, zfApres, #zfApresNames > 0 and ("(" .. table.concat(zfApresNames, " ; ", 1, math.min(4, #zfApresNames)) .. ")") or "", #zfNames > 0 and table.concat(zfNames, " ; ", 1, math.min(5, #zfNames)) or "aucune"))
local ovN, ovList, ovItems = overlapScan(pilote, ovScope)
note(("   chevauchements du decor (objet par objet, plus de 0,35 sur les 3 axes) : AVANT %d, APRES %d sur %d pieces. %s"):format(ovAvant, ovN, ovItems, #ovList > 0 and ("Premiers : " .. table.concat(ovList, " ; ", 1, math.min(6, #ovList))) or ""))

-- ---------------------------------------------------------------- 9. controles apres : rayons vers les vitres, 12 studs, ciel, pieces qui flottent, textes, budget
local skyApres = skyProbe("apres")
note("9. rayons de la rue derriere le verre, APRES :")
for _, l in skyApres do note("   " .. l) end
local ignorePat = { "^Window$", "^WindowFractured$", "^Shard_", "^Shutter$", "^Cadre", "^Sign_B", "^Marque", "^Trace", "^Egout", "^Passant_", "^Floor$" }
local function ignored(p)
	for _, pat in ignorePat do if p.Name:match(pat) then return true end end
	local a = p.Parent
	while a and a ~= pilote do
		if a.Name == "WindowFractured" then return true end
		a = a.Parent
	end
	return false
end
local excl = {}
for _, d in pilote:GetDescendants() do if d:IsA("BasePart") and ignored(d) then table.insert(excl, d) end end
local rp2 = RaycastParams.new()
rp2.FilterType = Enum.RaycastFilterType.Exclude
rp2.FilterDescendantsInstances = excl
local tot, bad, bnames = 0, 0, {}
local hxw = 76.97 / 2 - 1.0
for _, s in { 1, -1 } do
	for _, o in STREET_ORIGINS do
		for i = 0, 11 do
			for j = 0, 3 do
				local t = Vector3.new(XC - hxw + 2 * hxw * i / 11, 1.84 + (34 - 1.6) * j / 3, s * 120.375)
				local d = t - o
				tot += 1
				local res = workspace:Raycast(o, d.Unit * (d.Magnitude - 0.05), rp2)
				if res then bad += 1; if #bnames < 6 then table.insert(bnames, res.Instance:GetFullName()) end end
			end
		end
	end
end
note(("   rayons de la rue vers les deux vitres : %d lances, %d arrete(s) %s"):format(tot, bad, #bnames > 0 and ("(" .. table.concat(bnames, " ; ") .. ")") or ""))
local opP = OverlapParams.new()
opP.FilterType = Enum.RaycastFilterType.Include
opP.FilterDescendantsInstances = { pilote }
for _, s in { 1, -1 } do
	local found = {}
	for _, p in workspace:GetPartBoundsInBox(CFrame.new(XC, 17.65, s * 113.9), Vector3.new(76.6, 34.7, 11.8), opP) do
		if not ignored(p) and p.Name:sub(1, 5) ~= "Neige" and p.Transparency < 0.95 then table.insert(found, p:GetFullName()) end
	end
	note(("   12 studs devant la vitre %s : %d objet(s) %s"):format(s == 1 and "nord (Atelier)" or "sud (Poste)", #found, table.concat(found, " ; ", 1, math.min(#found, 4))))
end
-- pieces qui flottent : bas a plus de 0,4 et rien qui les touche (fils de guirlandes et lumieres exclus)
local flot, flotN = {}, 0
local function flotteur(d)
	if not d:IsA("BasePart") or d.Transparency >= 0.95 then return end
	local n = d.Name
	if n:find("Guirlande") or n:find("Fil") or n:find("Lumiere") or n:find("Ampoule") or n:find("Etoile") then return end
	local b = bounds(d)
	if b[3] < 0.4 then return end
	local hits = workspace:GetPartBoundsInBox(d.CFrame, d.Size + Vector3.new(0.3, 0.3, 0.3), opP)
	for _, h in hits do if h ~= d then return end end
	flotN += 1
	if #flot < 8 then table.insert(flot, (d:GetFullName():gsub("^Workspace%._PROTO_ZONE3_NOEL%.", ""))) end
end
for _, d in pilote.Z3_Decor:GetDescendants() do
	local a, skip = d, false
	while a and a ~= pilote do if a.Name == "Guirlandes" then skip = true end; a = a.Parent end
	if not skip then flotteur(d) end
end
for _, d in R:GetDescendants() do flotteur(d) end
for _, st in STORES do for _, d in st.int:GetChildren() do flotteur(d) end end
note(("   pieces qui flottent (decor, mobilier, interieurs) : %d %s"):format(flotN, #flot > 0 and ("(" .. table.concat(flot, " ; ") .. ")") or ""))
-- textes
local texts, seenT = {}, {}
for _, d in pilote:GetDescendants() do
	if d:IsA("TextLabel") and not seenT[d.Text] then seenT[d.Text] = true; table.insert(texts, d.Text) end
end
table.sort(texts)
note(("   textes presents (%d, anglais court, a relire pour les fautes et le ton IA) : %s"):format(#texts, table.concat(texts, " | ")))
local partsApres = countParts()
local gui, lights, emit, scr, hl, tg = 0, 0, 0, 0, 0, 0
local CollectionService = game:GetService("CollectionService")
for _, d in pilote:GetDescendants() do
	if d:IsA("SurfaceGui") then gui += 1 end
	if d:IsA("PointLight") then lights += 1 end
	if d:IsA("ParticleEmitter") then emit += 1 end
	if d:IsA("LuaSourceContainer") then scr += 1 end
	if d:IsA("Highlight") then hl += 1 end
	if #CollectionService:GetTags(d) > 0 then tg += 1 end
end
note(("   budget : %d pieces avant, %d apres (+%d posees par ce script, -%d retirees) ; %d SurfaceGui, %d PointLight, %d ParticleEmitter ; %d script, %d Highlight, %d tag."):format(
	partsAvant, partsApres, NEW, nRetire, gui, lights, emit, scr, hl, tg))
CS:SetWaypoint("zone3_09 fin")
note("[Z3 09] fait. Relancer zone3_08_controles.luau (attendu : 0 rayon arrete, 0 piece en double, 0 gene), puis refaire les 5 captures dans Zone3_noel/repasse_dev/.")
return fin()
