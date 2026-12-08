--!nocheck
-- Zone 3 Noel, script 08 : CONTROLES de la repasse (map-zones, 08/12). LECTURE SEULE : ne cree, ne deplace et ne supprime rien.
-- A lancer en Edit dans le DEV, sans Play, apres zone3_02 a zone3_07. Rejouable. Donne le meme genre de chiffres que Zone3_noel/controle_z3_suite.txt (calcules hors Studio), mais sur les vraies pieces.
-- Contenu : contrat des deux magasins (noms uniques, 10 ShelfSlot, GuardSpawn, >= 30 eclats), pieces et triangles, rayons de la rue vers chaque vitre (4 704),
--   12 studs libres devant chaque vitre, pieces en double (z-fighting exact), passants hors du decor, scripts / Highlight / tags,
--   puis (repasse MAP-007, 08/12) : z-fighting par faces confondues et chevauchements du decor objet par objet (sections 6 et 7, mesure seule, rien n'est decale ici),
--   puis (retouches du tour 2, apres zone3_10) : sable dans les 30 premiers studs, disques au meme niveau, sens des mots peints, pieces qui flottent, haut des vitrines, chaussee et #FFFFFF (sections 8 a 13).
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE3_NOEL"
local XC = 3167
local out = {}
local function note(s) table.insert(out, s) end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then note("[Z3 08] ARRET : ce n'est pas le DEV."); return fin() end
local pilote = workspace:FindFirstChild(PILOTE)
if not pilote then note("[Z3 08] ARRET : pilote absent."); return fin() end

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
		local c = count(M, nm)
		if c ~= 1 then table.insert(bad, nm .. "=" .. c) end
	end
	for i = 1, 10 do
		local c = count(M, ("ShelfSlot_%02d"):format(i))
		if c ~= 1 then table.insert(bad, ("ShelfSlot_%02d=%d"):format(i, c)) end
	end
	local wf = M:FindFirstChild("WindowFractured")
	local shards = 0
	if wf then for _, s in wf:GetChildren() do if s.Name:match("^Shard_%d%d$") then shards += 1 end end end
	local win = M:FindFirstChild("Window")
	note(("1. %s : contrat %s ; %d eclats ; Window %s ; Bounds transparent : %s."):format(sn, #bad == 0 and "complet, noms uniques" or ("ANOMALIES " .. table.concat(bad, " ")), shards,
		win and tostring(win.Size) or "?", tostring(M:FindFirstChild("Bounds") and M.Bounds.Transparency == 1)))
end

-- ---------------------------------------------------------------- 2. pieces, triangles, scripts, Highlight, tags
local CollectionService = game:GetService("CollectionService")
local parts, wedges, scripts, highlights, tags, lights, emitters, guis = 0, 0, 0, 0, 0, 0, 0, 0
local seen, dup = {}, 0
for _, d in pilote:GetDescendants() do
	if d:IsA("LuaSourceContainer") then scripts += 1 end
	if d:IsA("Highlight") then highlights += 1 end
	if d:IsA("PointLight") then lights += 1 end
	if d:IsA("ParticleEmitter") then emitters += 1 end
	if d:IsA("SurfaceGui") then guis += 1 end
	if #CollectionService:GetTags(d) > 0 then tags += 1 end
	if d:IsA("BasePart") then
		parts += 1
		if d:IsA("WedgePart") then wedges += 1 end
		local p, s = d.Position, d.Size
		local rv, uv = d.CFrame.RightVector, d.CFrame.UpVector
		local key = ("%.2f,%.2f,%.2f|%.2f,%.2f,%.2f|%.2f,%.2f,%.2f,%.2f,%.2f,%.2f"):format(p.X, p.Y, p.Z, s.X, s.Y, s.Z, rv.X, rv.Y, rv.Z, uv.X, uv.Y, uv.Z)   -- orientation comprise : les bras de l'etoile du sapin (meme centre, meme taille, tournes) ne sont pas des doublons
		if seen[key] and d.Name:sub(1, 5) ~= "Shard" then dup += 1 end
		seen[key] = true
	end
end
note(("2. pilote : %d pieces dont %d coins, environ %d triangles ; %d SurfaceGui, %d PointLight, %d ParticleEmitter ; %d script, %d Highlight, %d tag ; %d piece(s) en double."):format(
	parts, wedges, (parts - wedges) * 12 + wedges * 8, guis, lights, emitters, scripts, highlights, tags, dup))

-- ---------------------------------------------------------------- 3. rayons de la rue vers chaque vitre (yeux a 5,4 ; 49 origines x 48 points de verre x 2 vitres = 4 704)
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
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.FilterDescendantsInstances = excl
local tot, bad, names = 0, 0, {}
local hx = 76.97 / 2 - 1.0
for _, s in { 1, -1 } do
	for _, oz in { 92, 70, 30, 0, -30, -60, -92 } do
		for ox = -45, 45, 15 do
			local o = Vector3.new(XC + ox, math.abs(oz) < 90 and 5.4 or 5.8, oz)
			for i = 0, 11 do
				for j = 0, 3 do
					local t = Vector3.new(XC - hx + 2 * hx * i / 11, 1.84 + (34 - 1.6) * j / 3, s * 120.375)
					local d = t - o
					tot += 1
					local res = workspace:Raycast(o, d.Unit * (d.Magnitude - 0.05), rp)
					if res then
						bad += 1
						if #names < 8 then table.insert(names, res.Instance:GetFullName()) end
					end
				end
			end
		end
	end
end
note(("3. rayons de la rue vers les deux vitres : %d lances, %d arretes %s"):format(tot, bad, #names > 0 and ("(premiers : " .. table.concat(names, " ; ") .. ")") or ""))

-- ---------------------------------------------------------------- 4. 12 studs libres devant chaque vitre (boite x +-38,3 ; de z 108 a 119,8 : la facade commence a 120, un frolement de bord n'est pas un obstacle ; y 0,3 a 35)
local op = OverlapParams.new()
op.FilterType = Enum.RaycastFilterType.Include
op.FilterDescendantsInstances = { pilote }
for _, s in { 1, -1 } do
	local found = {}
	for _, p in workspace:GetPartBoundsInBox(CFrame.new(XC, 17.65, s * 113.9), Vector3.new(76.6, 34.7, 11.8), op) do
		if not ignored(p) and p.Name:sub(1, 5) ~= "Neige" and p.Transparency < 0.95 then table.insert(found, p:GetFullName()) end
	end
	note(("4. 12 studs devant la vitre %s : %d objet(s) %s"):format(s == 1 and "nord (Atelier)" or "sud (Poste)", #found, table.concat(found, " ; ", 1, math.min(#found, 5))))
end

-- ---------------------------------------------------------------- 5. passants : rien dans un rayon de 1,6 autour des reperes
local ps = pilote:FindFirstChild("Trajets") and pilote.Trajets:FindFirstChild("Passants")
if ps then
	local blocked = {}
	for _, m in ps:GetChildren() do
		for _, p in workspace:GetPartBoundsInRadius(m.Position + Vector3.new(0, 2, 0), 1.6, op) do
			if not p:IsDescendantOf(ps) and p.Name:sub(1, 5) ~= "Neige" and p.Name:sub(1, 5) ~= "Berge" then table.insert(blocked, m.Name .. " : " .. p.Name) end
		end
	end
	note(("5. passants : %d reperes, %d gene(s) %s"):format(#ps:GetChildren(), #blocked, table.concat(blocked, " ; ", 1, math.min(#blocked, 4))))
else
	note("5. passants : dossier Trajets/Passants absent (zone3_05 pas lance).")
end
-- ---------------------------------------------------------------- 6. z-fighting : faces confondues (0,012 pres), de meme sens, qui se recouvrent, sur des pieces de couleur ou de matiere differente (mesure seule)
local zfN, zfNames, _, zfItems = zfightScan(pilote, false)
note(("6. z-fighting : %d paire(s) sur %d pieces rectangulaires %s"):format(zfN, zfItems, #zfNames > 0 and ("(premieres : " .. table.concat(zfNames, " ; ", 1, math.min(8, #zfNames)) .. ")") or ""))
-- ---------------------------------------------------------------- 7. chevauchements du decor, objet par objet (noms de familles differents, plus de 0,35 sur les trois axes ; Z3_Decor et Z3_Repasse)
local function ovScope(d)
	local a = d
	while a and a ~= pilote do
		if a.Name == "Z3_Decor" or a.Name == "Z3_Repasse" then return true end
		a = a.Parent
	end
	return false
end
local ovN, ovList, ovItems = overlapScan(pilote, ovScope)
note(("7. chevauchements du decor : %d sur %d pieces %s"):format(ovN, ovItems, #ovList > 0 and ("(premiers : " .. table.concat(ovList, " ; ", 1, math.min(8, #ovList)) .. ")") or ""))
-- ---------------------------------------------------------------- 8. sable : seulement dans les 30 premiers studs apres l'arche (axe 3014, bord est 3018,3 : x <= 3048,3)
local SABLE_X_MAX = 3048.3
local sableMax, nSable, sableDehors = -math.huge, 0, {}
for _, d in pilote:GetDescendants() do
	if d:IsA("BasePart") and d.Material == Enum.Material.Sand and not d:IsDescendantOf(pilote.GAB_Magasin_Nord) and not d:IsDescendantOf(pilote.GAB_Magasin_Sud) then
		local b = bounds(d)
		nSable += 1
		sableMax = math.max(sableMax, b[2])
		if b[2] > SABLE_X_MAX and #sableDehors < 5 then table.insert(sableDehors, d.Name) end
	end
end
note(("8. sable : %d pieces en Material.Sand hors interieurs, bord est le plus loin a x %.1f (limite %.1f) -> %s %s"):format(nSable, nSable > 0 and sableMax or 0, SABLE_X_MAX,
	(sableMax <= SABLE_X_MAX) and "dans les 30 premiers studs" or "TROP LOIN", table.concat(sableDehors, ", ")))

-- ---------------------------------------------------------------- 9. disques de la transition : deux disques qui se recouvrent ne sont jamais au meme niveau (0,012 pres)
local disques = {}
local tf = pilote:FindFirstChild("Z3_Retouches") and pilote.Z3_Retouches:FindFirstChild("Transition_Douce")
if tf then
	for _, d in tf:GetChildren() do
		if d:IsA("Part") and d.Shape == Enum.PartType.Cylinder then
			table.insert(disques, { x = d.Position.X, z = d.Position.Z, R = math.max(d.Size.Y, d.Size.Z) / 2, top = d.Position.Y + d.Size.X / 2 })
		end
	end
end
local nMeme, nSup = 0, 0
for i = 1, #disques - 1 do
	for j = i + 1, #disques do
		local a, b = disques[i], disques[j]
		if math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2) < a.R + b.R then
			nSup += 1
			if math.abs(a.top - b.top) < 0.012 then nMeme += 1 end
		end
	end
end
note(("9. transition douce : %d disques, %d paires proches (cercles englobants qui se touchent), %d au meme niveau a 0,012 pres."):format(#disques, nSup, nMeme))

-- ---------------------------------------------------------------- 10. sens des mots peints : pour qui arrive de la zone 2 (il marche vers +X), le texte court vers +Z et le haut des lettres pointe vers +X
-- (face Top : la lecture suit le LookVector de la piece, le haut des lettres suit -RightVector ; constate sur les captures g, h, i du tour 1)
local nTxt = 0
local tx = pilote:FindFirstChild("Z3_Retouches") and pilote.Z3_Retouches:FindFirstChild("Textes_Sol")
if tx then
	for _, tp in tx:GetChildren() do
		if tp.Name:sub(1, 6) == "Texte_" then
			nTxt += 1
			local lv, rv = tp.CFrame.LookVector, tp.CFrame.RightVector
			local g = tp:FindFirstChildWhichIsA("SurfaceGui")
			local lab = g and g:FindFirstChildWhichIsA("TextLabel")
			local bon = lv.Z > 0.99 and -rv.X > 0.99 and g ~= nil and g.Face == Enum.NormalId.Top
			note(("10. mot %s : plaque %.0f x %.0f studs, lecture (%.2f, %.2f, %.2f), haut des lettres (%.2f, %.2f, %.2f) -> %s"):format(lab and lab.Text or tp.Name, tp.Size.Z, tp.Size.X,
				lv.X, lv.Y, lv.Z, -rv.X, -rv.Y, -rv.Z, bon and "A L'ENDROIT pour qui marche vers +X" or "A REVOIR"))
		end
	end
end
if nTxt == 0 then note("10. mots peints : aucune piece Texte_* dans Z3_Retouches/Textes_Sol (zone3_10 pas lance).") end

-- ---------------------------------------------------------------- 11. pieces qui flottent : bas a plus de 0,4 de haut et rien qui les touche (a 0,3 pres) ; fils, guirlandes, lumieres, ampoules et bras d'etoile exclus
local function flotte(d)
	if not d:IsA("BasePart") or d.Transparency >= 0.95 then return false end
	local n = d.Name
	if n:find("Guirlande") or n:find("Fil") or n:find("Lumiere") or n:find("Ampoule") or n:find("Etoile") then return false end
	if bounds(d)[3] < 0.4 then return false end
	for _, h in workspace:GetPartBoundsInBox(d.CFrame, d.Size + Vector3.new(0.3, 0.3, 0.3), op) do
		if h ~= d then return false end
	end
	return true
end
local flot, flotN = {}, 0
local function scanFlot(list)
	for _, d in list do
		if flotte(d) then
			flotN += 1
			if #flot < 8 then table.insert(flot, d.Name) end
		end
	end
end
for _, nmf in { "Z3_Decor", "Z3_Repasse", "Z3_Retouches" } do
	if pilote:FindFirstChild(nmf) then scanFlot(pilote[nmf]:GetDescendants()) end
end
for _, sn in { "GAB_Magasin_Nord", "GAB_Magasin_Sud" } do
	local it = pilote[sn]:FindFirstChild("Interior")
	if it then scanFlot(it:GetChildren()) end
end
note(("11. pieces qui flottent (decor, mobilier, retouches, interieurs) : %d %s"):format(flotN, #flot > 0 and ("(" .. table.concat(flot, " ; ") .. ")") or ""))

-- ---------------------------------------------------------------- 12. haut des vitrines : ou finissent les rayons de la rue vers les rangees h 31,5 / 33,2 / 34,6 (attendu : plafond de vitrine ou mur RepIn*, jamais le ciel ni la salle claire Int_*)
local solides = {}
for _, d in nonGlassParts(pilote) do if d.Transparency < 0.95 then table.insert(solides, d) end end
local rpH = RaycastParams.new()
rpH.FilterType = Enum.RaycastFilterType.Include
rpH.FilterDescendantsInstances = solides
for _, s in { 1, -1 } do
	local tally, tot2, ciel, salle = {}, 0, 0, 0
	for _, o in STREET_ORIGINS do
		for i = 0, 11 do
			for _, hh in { 31.5, 33.2, 34.6 } do
				local t = Vector3.new(XC - hx + 2 * hx * i / 11, hh, s * 120.375)
				local dv = t - o
				tot2 += 1
				local res = workspace:Raycast(o, dv.Unit * 700, rpH)
				if not res then ciel += 1
				else
					local g = res.Instance.Name:gsub("%d+", "#")
					tally[g] = (tally[g] or 0) + 1
					if res.Instance.Name:sub(1, 4) == "Int_" then salle += 1 end
				end
			end
		end
	end
	local top = {}
	for g, n in tally do table.insert(top, { g, n }) end
	table.sort(top, function(a, b) return a[2] > b[2] end)
	local parts5 = {}
	for i = 1, math.min(5, #top) do table.insert(parts5, ("%s %d"):format(top[i][1], top[i][2])) end
	note(("12. haut de la vitrine %s : %d rayons, %d dans le ciel, %d sur la salle claire (Int_*) ; arrivees : %s"):format(s == 1 and "Atelier" or "Poste", tot2, ciel, salle, table.concat(parts5, ", ")))
end

-- ---------------------------------------------------------------- 13. chaussee de neige tassee a tenons ; aucune piece visible a #FFFFFF hors interieurs
local nBlanc, blancs = 0, {}
for _, d in pilote:GetDescendants() do
	if d:IsA("BasePart") and d.Transparency < 0.95 and not d:IsDescendantOf(pilote.GAB_Magasin_Nord) and not d:IsDescendantOf(pilote.GAB_Magasin_Sud) then
		local c = d.Color
		if c.R > 0.999 and c.G > 0.999 and c.B > 0.999 then
			nBlanc += 1
			if #blancs < 5 then table.insert(blancs, d.Name) end
		end
	end
end
local nRoute, nTenons = 0, 0
local rt = pilote:FindFirstChild("Z3_Retouches") and pilote.Z3_Retouches:FindFirstChild("Route")
if rt then
	for _, d in rt:GetChildren() do
		nRoute += 1
		if d.MaterialVariant == "Studs" then nTenons += 1 end
	end
end
note(("13. chaussee : %d dalles de neige tassee (%d avec tenons) ; pieces visibles a #FFFFFF hors interieurs : %d %s"):format(nRoute, nTenons, nBlanc, #blancs > 0 and ("(" .. table.concat(blancs, ", ") .. ")") or ""))
note("[Z3 08] fait (lecture seule).")
return fin()
