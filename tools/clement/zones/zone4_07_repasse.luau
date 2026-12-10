--!nocheck
-- Zone 4 Prehistoire : repasse complete (lecture seule)
-- Zone 4 Prehistoire (MAP-011, etape 4), script 07. Genere par tools/clement/zones/_src_zone4/build.py : ne pas editer ici, changer les fragments *.lua de _src_zone4.
-- Coordonnees DE LA MAP (repere du placement MAP-012) : la zone 4 va de x 998 (fin de la neige de la zone 3) a x 1448 ; rue en z = 0 ; dessus du sol y = 0.
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, dans l'ordre (voir MAP-011.md). DRY_RUN = true par defaut : tout est calcule et compte, rien n'est ecrit.
-- Garde DEV par PlaceId. Sauvegarde du pilote dans ServerStorage/MapBackups/<date>_zone4_07_repasse avant toute ecriture. ChangeHistoryService.
-- Ne touche que Workspace/_PROTO_ZONE4_PREHISTOIRE. Aucun Script, aucun Highlight, aucun tag, Lighting / Terrain / 4 dossiers d'Ironix intacts.
local DRY_RUN = true
local DATE = "2026-12-09"
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE4_PREHISTOIRE"
local X0, X1, XC = 998, 1448, 1223          -- debut, fin, centre des magasins (vitres x 1184,5 a 1261,5)
local STEP_ID, STEP_NAME = "07", "repasse"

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

-- REPASSE de la zone 4 : lecture seule, rien n'est ecrit (DRY_RUN sans effet). A lancer apres les scripts 00 a 06.
-- Contrat des 2 magasins, comptes, rayons de la rue vers chaque vitre (>= 300 par vitre), 12 studs libres, reserve plate, z-fighting (faces confondues),
-- chevauchements objet par objet, pieces qui flottent, hors zone, textes d'enseigne, Highlight, scripts, lumieres, collisions et ombres du decor.
-- 10/12 (MAP-019 suites) : mesure « grille » pour le volcan et les defenses, 13 = horizon ferme (rayons depuis la chaussee : 0 vers l eau ou le vide).
local pilote = workspace:FindFirstChild(PILOTE)
if not pilote then
	note("[Z4 07] ARRET : pilote absent.")
	return fin()
end
local function isGlass(p)
	local n = p.Name
	if n == "Window" or n == "Shutter" or n:sub(1, 6) == "Shard_" then return true end
	local a = p.Parent
	while a and a ~= pilote do
		if a.Name == "WindowFractured" then return true end
		a = a.Parent
	end
	return false
end
local function topName(d)
	local a = d
	while a.Parent and a.Parent ~= pilote do a = a.Parent end
	return a.Name
end
local allParts = {}
for _, d in pilote:GetDescendants() do if d:IsA("BasePart") then allParts[#allParts + 1] = d end end
local relief0 = pilote:FindFirstChild("Z4_Relief")
local tmpHorizon = relief0 and relief0:FindFirstChild("Horizon_Bout_Temporaire")      -- 10/12 : bout de rue provisoire (x 1448 a 1755), hors du compte « hors zone »

-- ---------------------------------------------------------------- 1. contrat
local function count(root, name)
	local n = 0
	for _, d in root:GetDescendants() do if d.Name == name then n += 1 end end
	return n
end
for _, sn in { "GAB_Magasin_Nord", "GAB_Magasin_Sud" } do
	local M = pilote:FindFirstChild(sn)
	if not M then note("1. " .. sn .. " ABSENT"); continue end
	local bad = {}
	for _, nm in { "Window", "WindowFractured", "Shutter", "Door", "Bounds", "GuardSpawn", "SignPart", "InfoPoint", "ReqSignPoint" } do
		if count(M, nm) ~= 1 then bad[#bad + 1] = nm .. "=" .. count(M, nm) end
	end
	for i = 1, 10 do
		local nm = ("ShelfSlot_%02d"):format(i)
		if count(M, nm) ~= 1 then bad[#bad + 1] = nm .. "=" .. count(M, nm) end
	end
	local wf, shards = M:FindFirstChild("WindowFractured"), 0
	if wf then for _, s in wf:GetChildren() do if s.Name:match("^Shard_%d%d$") then shards += 1 end end end
	local win = M:FindFirstChild("Window", true)
	note(("1. %s : contrat %s ; %d eclats ; Window %s."):format(sn, #bad == 0 and "complet, noms uniques" or ("ANOMALIES " .. table.concat(bad, " ")), shards, win and tostring(win.Size) or "?"))
end

-- ---------------------------------------------------------------- 2. comptes
local parts, wedges, meshes, scripts, highlights, tags, lights, emitters, guis, castShadow, collide = 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
local tri = 0
local collNames = {}
for _, d in pilote:GetDescendants() do
	if d:IsA("LuaSourceContainer") then scripts += 1 end
	if d:IsA("Highlight") then highlights += 1 end
	if d:IsA("PointLight") then lights += 1 end
	if d:IsA("ParticleEmitter") then emitters += 1 end
	if d:IsA("SurfaceGui") then guis += 1 end
	if #CollectionService:GetTags(d) > 0 then tags += 1 end
	if d:IsA("BasePart") then
		parts += 1
		if d:IsA("WedgePart") then wedges += 1 elseif d:IsA("MeshPart") then meshes += 1 end
		if d.CastShadow then castShadow += 1 end
		if d.CanCollide then
			collide += 1
			local t = topName(d)
			collNames[t] = (collNames[t] or 0) + 1
		end
	end
end
tri = (parts - wedges - meshes) * 12 + wedges * 8
local cl = {}
for k, v in collNames do cl[#cl + 1] = k .. "=" .. v end
note(("2. pilote : %d pieces dont %d coins et %d MeshPart (budget vise 2 500, plafond 3 000), ~%d triangles hors maillages (maillages : 316 volcan, 1 910 squelette, 3 fougeres de 1 700 a 1 900, falaises de 140 a 230, voir MAP-011) ; %d SurfaceGui, %d PointLight, %d ParticleEmitter ; %d script, %d Highlight, %d tag."):format(
	parts, wedges, meshes, tri, guis, lights, emitters, scripts, highlights, tags))
note(("   CanCollide vrai sur %d pieces (%s) ; CastShadow vrai sur %d."):format(collide, table.concat(cl, ", "), castShadow))
if lights > 4 then note("   ATTENTION : plus de 4 PointLight dans le pilote.") end

-- ---------------------------------------------------------------- 3. rayons de la rue vers chaque vitre (yeux a 5,4 ; 8 origines x z = 6 profondeurs ... 7 x 6 x 12 points = 504 par vitre)
local excl = {}
for _, p in allParts do if isGlass(p) or p.Name == "Bounds" then excl[#excl + 1] = p end end
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.FilterDescendantsInstances = excl
local total, stopped, names = 0, 0, {}
local hx = 76.97 / 2 - 1.0
for _, s in { 1, -1 } do
	local per, bad = 0, 0
	for ox = -75, 75, 25 do
		for _, oz in { -60, -30, 0, 30, 60, 100 } do
			local zz = s == 1 and oz or -oz              -- on tire depuis la chaussee ET le trottoir d'en face de chaque vitre
			local o = Vector3.new(XC + ox, math.abs(zz) < 90 and 5.4 or 5.8, zz)
			for i = 0, 5 do
				for j = 0, 1 do
					local t = Vector3.new(XC - hx + 2 * hx * i / 5, 4 + 28 * j, s * 120.375)
					local d = t - o
					total += 1; per += 1
					local res = workspace:Raycast(o, d.Unit * (d.Magnitude - 0.05), rp)
					if res then
						stopped += 1; bad += 1
						if #names < 8 then names[#names + 1] = res.Instance:GetFullName() end
					end
				end
			end
		end
	end
	note(("3. rayons de la rue vers la vitre %s : %d lances, %d arretes."):format(s == 1 and "nord (MAMMOTH MART)" or "sud (REX & CO.)", per, bad))
end
note(("   total %d rayons, %d arretes %s"):format(total, stopped, #names > 0 and ("(premiers : " .. table.concat(names, " ; ") .. ")") or ""))

-- ---------------------------------------------------------------- 4. 12 studs libres devant chaque vitre + reserve plate (x XC +-75, |z| 66 a 107,5, rien de plus de 2 de haut)
local op = OverlapParams.new()
op.FilterType = Enum.RaycastFilterType.Include
op.FilterDescendantsInstances = { pilote }
local okSkip = { Sol = true, Rue = true, Trajets = true, Figurants = true, Passants = true }
for _, s in { 1, -1 } do
	local found = {}
	for _, p in workspace:GetPartBoundsInBox(CFrame.new(XC, 17.65, s * 113.9), Vector3.new(76.6, 34.7, 11.8), op) do
		if not isGlass(p) and p.Transparency < 0.95 and not okSkip[topName(p)] then found[#found + 1] = p:GetFullName() end
	end
	note(("4. 12 studs devant la vitre %s : %d objet(s) %s"):format(s == 1 and "nord" or "sud", #found, table.concat(found, " ; ", 1, math.min(#found, 5))))
	local plate = {}
	for _, p in workspace:GetPartBoundsInBox(CFrame.new(XC, 51, s * 86.75), Vector3.new(150, 100, 41.5), op) do
		local b = bounds(p)
		if b[4] > 2 and not isGlass(p) and p.Transparency < 0.95 and not okSkip[topName(p)] and b[5] * s < 107.5 and b[6] * s > 66 then
			plate[#plate + 1] = p:GetFullName()
		end
	end
	note(("   reserve plate (x %d a %d, |z| 66 a 107,5) : %d piece(s) de plus de 2 de haut %s"):format(XC - 75, XC + 75, #plate, table.concat(plate, " ; ", 1, math.min(#plate, 5))))
end

-- ---------------------------------------------------------------- 5. z-fighting : faces confondues (0,012 pres), de meme sens, qui se recouvrent ; pieces rectangulaires alignees
local function axisOk(p)
	local c = p.CFrame
	local function ax(v) return math.abs(v) > 0.999 or math.abs(v) < 0.001 end
	return p.ClassName == "Part" and p.Shape == Enum.PartType.Block and ax(c.RightVector.X) and ax(c.RightVector.Y) and ax(c.RightVector.Z) and ax(c.UpVector.X) and ax(c.UpVector.Y) and ax(c.UpVector.Z)
end
local items = {}
for _, p in allParts do
	if axisOk(p) and p.Transparency < 0.95 and p.Name:sub(1, 5) ~= "Shard" then items[#items + 1] = { p = p, b = bounds(p) } end
end
local grid = {}
for i, it in items do
	local b = it.b
	for ix = math.floor(b[1] / 25), math.floor(b[2] / 25) do
		for iz = math.floor(b[5] / 25), math.floor(b[6] / 25) do
			local k = ix * 1000 + iz
			grid[k] = grid[k] or {}
			table.insert(grid[k], i)
		end
	end
end
local seenPair, zf, zfList = {}, 0, {}
local function ov(a0, a1, b0, b1) return math.min(a1, b1) - math.max(a0, b0) end
for _, g in grid do
	for a = 1, #g - 1 do
		for c = a + 1, #g do
			local i, j = g[a], g[c]
			if i > j then i, j = j, i end
			local key = i * 100000 + j
			if not seenPair[key] then
				seenPair[key] = true
				local A, B = items[i], items[j]
				local x, y, z = ov(A.b[1], A.b[2], B.b[1], B.b[2]), ov(A.b[3], A.b[4], B.b[3], B.b[4]), ov(A.b[5], A.b[6], B.b[5], B.b[6])
				local diff = A.p.Color ~= B.p.Color or A.p.Material ~= B.p.Material
				local function hit(a0, a1, b0, b1) return math.abs(a1 - b1) < 0.012 or math.abs(a0 - b0) < 0.012 end
				local hitX = hit(A.b[1], A.b[2], B.b[1], B.b[2]) and y > 0.05 and z > 0.05
				local hitY = hit(A.b[3], A.b[4], B.b[3], B.b[4]) and x > 0.05 and z > 0.05
				local hitZ = hit(A.b[5], A.b[6], B.b[5], B.b[6]) and x > 0.05 and y > 0.05
				if diff and (hitX or hitY or hitZ) then
					zf += 1
					if #zfList < 10 then zfList[#zfList + 1] = A.p.Name .. " <> " .. B.p.Name end
				end
			end
		end
	end
end
note(("5. z-fighting : %d paire(s) de faces confondues sur %d pieces rectangulaires %s"):format(zf, #items, #zfList > 0 and ("(premieres : " .. table.concat(zfList, " ; ") .. ")") or ""))

-- ---------------------------------------------------------------- 6. chevauchements objet par objet (plus de 0,35 sur les trois axes, familles de noms differentes) : listes, a juger un par un
local function family(n) return (n:gsub("_%d+", ""):gsub("_[GDNS]$", "")) end
local ovN, ovList = 0, {}
local intentional = { "^Pilier_", "^Pignon", "^Flanc_", "^Toit", "^Crane_Toit", "^Mur_", "^Plafond", "^Revet", "^Coque", "^Sol$", "^Herbe", "^Terre", "^Decor_Facade" }
local function skipName(n)
	for _, pat in intentional do if n:match(pat) then return true end end
	return false
end
for _, g in grid do
	for a = 1, #g - 1 do
		for c = a + 1, #g do
			local i, j = g[a], g[c]
			if i > j then i, j = j, i end
			local key = -(i * 100000 + j)
			if not seenPair[key] then
				seenPair[key] = true
				local A, B = items[i], items[j]
				local x, y, z = ov(A.b[1], A.b[2], B.b[1], B.b[2]), ov(A.b[3], A.b[4], B.b[3], B.b[4]), ov(A.b[5], A.b[6], B.b[5], B.b[6])
				if x > 0.35 and y > 0.35 and z > 0.35 and family(A.p.Name) ~= family(B.p.Name) and not skipName(A.p.Name) and not skipName(B.p.Name) then
					ovN += 1
					if #ovList < 12 then ovList[#ovList + 1] = ("%s <> %s (%.1f x %.1f x %.1f)"):format(A.p.Name, B.p.Name, x, y, z) end
				end
			end
		end
	end
end
note(("6. chevauchements (hors murs, toits et piliers voulus) : %d %s"):format(ovN, #ovList > 0 and ("(premiers : " .. table.concat(ovList, " ; ") .. ")") or ""))

-- ---------------------------------------------------------------- 7. pieces qui flottent : le bas est au-dessus de 0,5 et rien ne touche la piece (marge 0,3)
local float, floatList = 0, {}
for _, p in allParts do
	local b = bounds(p)
	if b[3] > 0.5 and not isGlass(p) and p.Name ~= "Bounds" and p.Transparency < 0.95 and not p:IsA("Terrain") then
		local hits = workspace:GetPartBoundsInBox(p.CFrame, p.Size + Vector3.new(0.6, 0.6, 0.6), op)
		local touch = false
		for _, h in hits do if h ~= p then touch = true; break end end
		if not touch then
			float += 1
			if #floatList < 10 then floatList[#floatList + 1] = p:GetFullName() end
		end
	end
end
note(("7. pieces qui flottent : %d %s"):format(float, #floatList > 0 and ("(premieres : " .. table.concat(floatList, " ; ") .. ")") or ""))

-- ---------------------------------------------------------------- 8. hors zone, jonction, enseignes
local outside, outList = 0, {}
local minX = math.huge
for _, p in allParts do
	local b = bounds(p)
	if not (tmpHorizon and p:IsDescendantOf(tmpHorizon)) then minX = math.min(minX, b[1]) end
	if (b[1] < X0 - 0.5 or b[2] > X1 + 0.5) and not (tmpHorizon and p:IsDescendantOf(tmpHorizon)) then
		outside += 1
		if #outList < 6 then outList[#outList + 1] = p:GetFullName() end
	end
end
note(("8. hors de x %d a %d : %d piece(s) %s ; plus petit x du pilote : %.2f (la neige de la zone 3 finit a 998)."):format(X0, X1, outside, #outList > 0 and ("(" .. table.concat(outList, " ; ") .. ")") or "", minX))
for _, d in pilote:GetDescendants() do
	if d:IsA("TextLabel") then note(("   texte d'enseigne sur %s : « %s » (a relire : pas de texte « IA »)."):format(d.Parent.Parent.Name, d.Text)) end
end
local couleurs = {}
for _, p in allParts do
	if p.Material ~= Enum.Material.Neon and p.Material ~= Enum.Material.Glass and p.Transparency < 0.95 then
		local c = p.Color
		local mx, mn = math.max(c.R, c.G, c.B), math.min(c.R, c.G, c.B)
		if mx - mn < 0.02 then couleurs[#couleurs + 1] = p.Name end      -- gris neutre : interdit (gris chauds R > G > B)
	end
end
note(("9. gris neutres (R = G = B) : %d %s"):format(#couleurs, table.concat(couleurs, ", ", 1, math.min(#couleurs, 6))))

-- aides locales (07 est assemble sans mesh.lua)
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

-- ---------------------------------------------------------------- 10. (MAP-017) le mur de canyon est-il continu ? rayons horizontaux depuis l'axe de la rue (z 0) vers +z et -z, a 3 hauteurs :
-- un rayon qui ne touche rien jusqu'a z +-450 est un trou ou la mer se voit ; un rayon arrete par un magasin, une falaise ou le volcan est ferme. Attendu : 0 trou.
local opW = RaycastParams.new()
opW.FilterType = Enum.RaycastFilterType.Include
opW.FilterDescendantsInstances = { pilote }
local gaps, gapList, nW = 0, {}, 0
for x = 1000, 1446, 6 do
	for _, y in { 8, 30, 60 } do
		for _, s in { 1, -1 } do
			nW += 1
			if not workspace:Raycast(Vector3.new(x, y, 0), Vector3.new(0, 0, s * 450), opW) then
				gaps += 1
				if #gapList < 10 then gapList[#gapList + 1] = ("x %d y %d %s"):format(x, y, s == 1 and "nord" or "sud") end
			end
		end
	end
end
note(("10. mur de canyon continu : %d rayons lances de l'axe vers les deux cotes, %d trou(s) %s"):format(nW, gaps, #gapList > 0 and ("(" .. table.concat(gapList, " ; ") .. ")") or "(attendu 0)"))

-- ---------------------------------------------------------------- 11. (MAP-017) chaque grand repere se voit-il depuis la chaussee ? 36 origines (x 1000 a 1440 tous les 40, z -40 / 0 / +40, yeux a 5,4), un point visee a 70 % de la hauteur du repere.
-- « vu » = le premier objet touche est le repere lui-meme (ou le rayon arrive a moins de 4 du point). Attendu : au moins 6 origines sur 36 par repere, au moins 12 pour le volcan et le squelette.
local function seenBy(model, tp)
	local n = 0
	for ox = 1000, 1440, 40 do
		for _, oz in { -40, 0, 40 } do
			local o = Vector3.new(ox, 5.4, oz)
			local d = tp - o
			local res = workspace:Raycast(o, d, opW)
			if not res or res.Instance:IsDescendantOf(model) or (res.Position - tp).Magnitude < 4 then n += 1 end
		end
	end
	return n
end
-- 10/12 : deux mesures. (1) « centre » (anciennes) : rayon vers le point a 70 % de la hauteur, au centre de la boite. (2) « grille » : 4 x 4 x 3 rayons vers des points de la boite du modele
-- (tranche de hauteur donnee), l'origine voit le modele si au moins 3 rayons le touchent EN PREMIER. La grille sert pour les defenses (le centre de la boite d'une defense courbe est dans
-- l'air, derriere le bord du nid : 0 vue a tort) et pour le volcan (seul son sommet depasse le mur : tranche 72 a 97 % de sa hauteur).
local function seenGrid(model, yLo, yHi)
	local mn, mx = aabbOf(meshParts(model))
	local n = 0
	for ox = 1000, 1440, 40 do
		for _, oz in { -40, 0, 40 } do
			local o = Vector3.new(ox, 5.4, oz)
			local hits = 0
			for ix = 1, 4 do
				for iz = 1, 4 do
					for k = 0, 2 do
						local tp = Vector3.new(mn.X + (mx.X - mn.X) * (ix - 0.5) / 4, mn.Y + (mx.Y - mn.Y) * (yLo + (yHi - yLo) * k / 2), mn.Z + (mx.Z - mn.Z) * (iz - 0.5) / 4)
						local res = workspace:Raycast(o, tp - o, opW)
						if res and res.Instance:IsDescendantOf(model) then hits += 1 end
					end
				end
			end
			if hits >= 3 then n += 1 end
		end
	end
	return n
end
local monuments = {}
local rel = pilote:FindFirstChild("Z4_Relief")
if rel and rel:FindFirstChild("Volcan") then monuments[#monuments + 1] = { "Volcan", rel.Volcan, 12, "grille", 0.72, 0.97 } end
local gr = pilote:FindFirstChild("Z4_Grappes")
if gr then
	for _, g in gr:GetChildren() do
		if g:IsA("Folder") then
			for _, m in g:GetChildren() do
				if m:IsA("Model") and not m.Name:match("^Rocher") and not m.Name:match("^Oeuf") then
					if m.Name:match("^Defense_") then
						monuments[#monuments + 1] = { m.Name, m, 12, "grille", 0.05, 0.95 }
					else
						monuments[#monuments + 1] = { m.Name, m, m.Name == "Squelette_Rex" and 12 or 6, "centre" }
					end
				end
			end
		end
	end
end
local weak = 0
for _, mo in monuments do
	local n
	if mo[4] == "grille" then
		n = seenGrid(mo[2], mo[5], mo[6])
	else
		local mn, mx = aabbOf(meshParts(mo[2]))
		local tp = Vector3.new((mn.X + mx.X) / 2, mn.Y + (mx.Y - mn.Y) * 0.7, (mn.Z + mx.Z) / 2)
		n = seenBy(mo[2], tp)
	end
	if n < mo[3] then weak += 1 end
	note(("11. repere %s : vu de %d origines sur 36 (minimum %d, mesure « %s »)%s."):format(mo[1], n, mo[3], mo[4], n < mo[3] and " : FAIBLE, a deplacer ou agrandir" or ""))
end
note(("   %d repere(s) trop peu visibles de la chaussee (attendu 0)."):format(weak))

-- ---------------------------------------------------------------- 12. (MAP-017) chevauchements objet par objet des maillages (boites reelles de chaque modele, plus de 3 sur les trois axes) :
-- grandes pieces entre elles, hors d'une meme grappe et hors des falaises entre elles (le mur se recouvre voulu). A juger un par un.
local items12 = {}
local function addItem(label, grp, parts_)
	if #parts_ == 0 then return end
	local mn, mx = aabbOf(parts_)
	items12[#items12 + 1] = { label = label, grp = grp, mn = mn, mx = mx }
end
if rel then
	for _, f in (rel:FindFirstChild("Falaises") and rel.Falaises:GetChildren() or {}) do addItem(f.Name, "Falaises", meshParts(f)) end
	if rel:FindFirstChild("Volcan") then addItem("Volcan", "Volcan", meshParts(rel.Volcan)) end
end
if gr then
	for _, g in gr:GetChildren() do
		if g:IsA("Folder") and g.Name:match("^Grappe") then
			for _, m in g:GetChildren() do if m:IsA("Model") then addItem(m.Name, g.Name, meshParts(m)) end end
		end
	end
end
for _, sn in { "GAB_Magasin_Nord", "GAB_Magasin_Sud" } do
	local M = pilote:FindFirstChild(sn)
	if M then
		local vis = {}
		for _, d in M:GetDescendants() do
			if d:IsA("BasePart") and d.Transparency < 0.95 and d.Name ~= "Bounds" and not isGlass(d) then vis[#vis + 1] = d end
		end
		addItem(sn, sn, vis)
	end
end
local n12, l12 = 0, {}
for i = 1, #items12 - 1 do
	for j = i + 1, #items12 do
		local A, B = items12[i], items12[j]
		if A.grp ~= B.grp then
			if not (A.grp == "Falaises" and B.grp == "Falaises") then
				local ox = math.min(A.mx.X, B.mx.X) - math.max(A.mn.X, B.mn.X)
				local oy = math.min(A.mx.Y, B.mx.Y) - math.max(A.mn.Y, B.mn.Y)
				local oz = math.min(A.mx.Z, B.mx.Z) - math.max(A.mn.Z, B.mn.Z)
				if ox > 3 and oy > 3 and oz > 3 then
					n12 += 1
					if #l12 < 14 then l12[#l12 + 1] = ("%s <> %s (%.0f x %.0f x %.0f)"):format(A.label, B.label, ox, oy, oz) end
				end
			end
		end
	end
end
note(("12. chevauchements de maillages entre objets de grappes ou de groupes differents : %d %s"):format(n12, #l12 > 0 and ("(" .. table.concat(l12, " ; ") .. ")") or ""))
-- (les falaises du fond et celles de devant ne sont comparees a rien : leur recouvrement est voulu ; falaise contre volcan ou contre magasin est liste ci-dessus et se juge sur la capture)

-- ---------------------------------------------------------------- 13. (MAP-019, 10/12) l'horizon est-il ferme ? la mer et le vide ne se voient nulle part.
-- Rayons depuis la chaussee (x 1000 a 1440 tous les 110, z -50 / 0 / 50) a 4 hauteurs d'yeux (5,4 ; 60 ; 100 ; 130), dans l'hemisphere est et les deux cotes (azimuts -85 a +85 degres
-- depuis +x, pas de 5), a 5 inclinaisons vers le bas ou a plat (-35, -12, -5, -2, 0 degres). Un rayon qui ne touche rien du pilote (mur, falaise, volcan, sol, bout de rue) finit dans
-- l'eau ou le vide : « ouvert ». Attendu : 0. Les pieces de Horizon_Bout_Temporaire comptent comme fermeture (le bout de rue est provisoire, voir 03).
do
	local nRay, nOpen, openList = 0, 0, {}
	for _, ox in { 1000, 1110, 1220, 1330, 1440 } do
		for _, oz in { -50, 0, 50 } do
			for _, oy in { 5.4, 60, 100, 130 } do
				for az = -85, 85, 5 do
					for _, el in { -35, -12, -5, -2, 0 } do
						local ce, se = math.cos(math.rad(el)), math.sin(math.rad(el))
						local d = Vector3.new(math.cos(math.rad(az)) * ce, se, math.sin(math.rad(az)) * ce)
						nRay += 1
						if not workspace:Raycast(Vector3.new(ox, oy, oz), d * 4000, opW) then
							nOpen += 1
							if #openList < 8 then openList[#openList + 1] = ("(x %d, y %.0f, z %d) azimut %d inclinaison %d"):format(ox, oy, oz, az, el) end
						end
					end
				end
			end
		end
	end
	note(("13. horizon ferme : %d rayons (60 origines, yeux jusqu'a y 130), %d ouvert(s) vers l'eau ou le vide (attendu 0) %s"):format(nRay, nOpen, #openList > 0 and ("(premiers : " .. table.concat(openList, " ; ") .. ")") or ""))
end

note("[Z4 07] repasse terminee (lecture seule). Captures a prendre par l'executant : voir MAP-017 et MAP-019.")
return fin()
