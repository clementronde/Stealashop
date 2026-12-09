--!nocheck
-- MAP-009, script 13 : zone 2 (pirate), on desencombre la plage (quatrieme passe, map-zones, 09/12).
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, APRES le script 12 (et 00 ensuite).
-- Retour de Clement (09/12, captures de la passe 3) : « Evite de trop en mettre des elements dans les zones ».
-- Ce que fait le script : il RETIRE des pieces, il n'en ajoute AUCUNE. Resultat vise : moins de grappes, mais plus nettes ; chaque grappe garde un grand element
-- et 2 ou 3 petits autour ; du sable vide entre les grappes.
-- GARDE (jamais touche) : palmiers (V2 et V3), cabines, grands parasols, tour de maitre-nageur, barques et epaves, filet de volley, ligne de bouees au bord de l'eau
--   (Ligne_Bouees_*), bouees de lagune (Bouee_n_*), tout le dossier V3 Reperes et Palmiers, sable mouille (Sol_Mouille) et rides du sol (Sol_Rides), navires, sol, figurants.
-- RETIRE :
--   * le semis de petits objets : serviettes, seaux, pelles, coquillages, etoiles de mer, crabes, petits ballons, petites bouees posees, chateaux, herbes et dunes, caisses,
--     cordages, bois flotte, transats. Dans chaque grappe gardee on laisse 1 a 3 petits objets (de familles differentes), environ un tiers de ce qu'il y avait.
--   * les grappes sans grand element (petits objets seuls) ; les grappes a grand element « faible » (rochers, coffre, tonneaux, ancre) trop pres d'une autre (< 20 studs) ;
--     les grappes V1 (Decor_Plage) a moins de 16 studs d'un repere (grappe V2 a grand element, palmiers ou reperes V3).
--   * la bande basse V3 (Bande_Basse, |z| 20 a 44) : elle se vide presque entierement ; on garde au plus 3 chateaux de sable, pres des grappes, et 3 petits objets espaces.
-- Sauvegarde : ServerStorage/MapBackups/2026-12-09_MAP009_desencombrer (copie de chaque piece retiree, rangee dans le meme chemin que l'original).
-- Un second lancement ne fait rien (attribut MAP009_Z2_DESENCOMBRER sur le pilote). Aucun script, aucun Highlight, rien hors des trois dossiers Decor_Plage* touche.
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE2_PIRATE_V6"
local DATE = "2026-12-09"
local ATTR = "MAP009_Z2_DESENCOMBRER"
local MIN_V1_FROM_LANDMARK = 16
local MIN_WEAK_FROM_ANY = 20
local MAX_CASTLES, CASTLE_SPACING, CASTLE_THIRD_MAXD = 3, 90, 26
local MAX_OTHERS, OTHERS_SPACING = 3, 120

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP009 13] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local pilote = workspace:FindFirstChild(PILOTE)
if not (pilote and pilote:FindFirstChild("Sol_Z2") and pilote:FindFirstChild("Navires")) then
	note("[MAP009 13] ARRET : pilote de la zone 2 incomplet. Rien n'a ete touche.")
	return fin()
end
if pilote:GetAttribute(ATTR) then
	note("[MAP009 13] deja fait (attribut " .. ATTR .. ") : rien a faire.")
	return fin()
end
local v1 = pilote:FindFirstChild("Decor_Plage")
local v2 = pilote:FindFirstChild("Decor_Plage_V2")
local v3 = pilote:FindFirstChild("Decor_Plage_V3")
if not (v1 or v2 or v3) then
	note("[MAP009 13] ARRET : aucun dossier Decor_Plage* dans le pilote. Rien n'a ete touche.")
	return fin()
end
if not v3 then note("[MAP009 13] ATTENTION : pas de Decor_Plage_V3 (script 12 non lance ?) ; on traite ce qui existe.") end

local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
CS:SetWaypoint("map009_13 debut")

-- ---------------------------------------------------------------- aides
local function countParts(root)
	local n = 0
	for _, d in root:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
	return n
end
local function dist2(a, b) return math.sqrt((a.X - b.X) ^ 2 + (a.Z - b.Z) ^ 2) end
local function centerOf(list)
	local s, n = Vector3.zero, 0
	for _, p in list do s += p.Position; n += 1 end
	if n == 0 then return Vector3.zero end
	return s / n
end

local LANDMARK = { Palmier = true, Tour = true, Cabine = true, Parasol = true, Barque = true, Volley = true, Filet = true, Epave = true, Cabane = true, Mat = true }
local WEAK = { Rocher = true, Coffre = true, Piece = true, Tonneau = true, Ancre = true }
local SMALLFAM = {
	Serviette = "Serviette", Seau = "Seau", Pelle = "Pelle", Coquillage = "Coquillage", Etoile = "Etoile", Crabe = "Crabe", Ballon = "Ballon",
	Chateau = "Chateau", Bouee = "Bouee", Herbe = "Dune", Dune = "Dune", Bois = "Bois", Cordage = "Cordage", Caisse = "Caisse", Transat = "Transat",
}
-- ordre de preference des petits objets gardes (les plus colores et lisibles d'abord)
local PRIO = { "Ballon", "Seau", "Serviette", "Transat", "Etoile", "Crabe", "Coquillage", "Bouee", "Pelle", "Caisse", "Cordage", "Bois", "Dune" }
local RANK = {}
for i, f in PRIO do RANK[f] = i end
local unknown = {}
-- retourne "landmark" | "weak" | "small", famille
local function classify(p)
	local pre = p.Name:match("^([^_%d]+)") or p.Name
	if pre == "Ballon" and p.Size.X > 3.0 then return "weak", "BallonGrand" end
	if LANDMARK[pre] then return "landmark", pre end
	if WEAK[pre] then return "weak", pre end
	if SMALLFAM[pre] then return "small", SMALLFAM[pre] end
	unknown[pre] = (unknown[pre] or 0) + 1
	return "weak", pre   -- inconnu : on le garde, par prudence
end

-- regroupe des pieces d'une meme famille en objets (pieces qui se touchent ou presque)
local function clusterParts(list)
	local parent, rad = {}, {}
	for i, p in list do parent[i] = i; rad[i] = p.Size.Magnitude / 2 end
	local function find(i)
		while parent[i] ~= i do parent[i] = parent[parent[i]]; i = parent[i] end
		return i
	end
	for i = 1, #list do
		for j = i + 1, #list do
			if (list[i].Position - list[j].Position).Magnitude < rad[i] + rad[j] + 0.2 then parent[find(i)] = find(j) end
		end
	end
	local groups = {}
	for i, p in list do
		local r = find(i)
		groups[r] = groups[r] or {}
		table.insert(groups[r], p)
	end
	local res = {}
	for _, g in groups do res[#res + 1] = g end
	return res
end

local function collectGrappe(folder, src)
	local g = { folder = folder, src = src, parts = {}, lm = {}, wk = {}, fam = {}, inst = {} }
	for _, d in folder:GetDescendants() do
		if d:IsA("BasePart") then
			g.parts[#g.parts + 1] = d
			local kind, fam = classify(d)
			if kind == "landmark" then g.lm[#g.lm + 1] = d
			elseif kind == "weak" then g.wk[#g.wk + 1] = d
			else
				g.fam[fam] = g.fam[fam] or {}
				table.insert(g.fam[fam], d)
			end
		end
	end
	for fam, list in g.fam do
		for _, grp in clusterParts(list) do table.insert(g.inst, { fam = fam, parts = grp, c = centerOf(grp) }) end
	end
	table.sort(g.inst, function(a, b) return a.c.X < b.c.X end)
	if #g.lm > 0 then g.kind = "landmark"; g.c = centerOf(g.lm)
	elseif #g.wk > 0 then g.kind = "weak"; g.c = centerOf(g.wk)
	else g.kind = "none"; g.c = centerOf(g.parts) end
	return g
end

-- ---------------------------------------------------------------- 1. relevé
local grappes = {}
if v1 then
	for _, f in v1:GetChildren() do
		if f:IsA("Folder") and f.Name:match("^Grappe_") then grappes[#grappes + 1] = collectGrappe(f, "V1") end
	end
end
if v2 then
	for _, f in v2:GetChildren() do
		if f:IsA("Folder") and f.Name:match("^%d+_K%d+_[NS]_x") then grappes[#grappes + 1] = collectGrappe(f, "V2") end
	end
end
-- reperes V3 (jamais retires) : ils servent d'ancres
local anchors = {}
local v3Anchors = 0
if v3 then
	for _, sn in { "Reperes", "Palmiers" } do
		local sf = v3:FindFirstChild(sn)
		if sf then
			for _, f in sf:GetChildren() do
				local ps = {}
				for _, d in f:GetDescendants() do if d:IsA("BasePart") then ps[#ps + 1] = d end end
				if #ps > 0 then anchors[#anchors + 1] = centerOf(ps); v3Anchors += 1 end
			end
		end
	end
end
-- bande basse V3
local basse = {}
if v3 then
	local bf = v3:FindFirstChild("Bande_Basse")
	if bf then
		for _, f in bf:GetChildren() do
			local ps = {}
			for _, d in f:GetDescendants() do if d:IsA("BasePart") then ps[#ps + 1] = d end end
			if #ps > 0 then
				basse[#basse + 1] = { folder = f, parts = ps, c = centerOf(ps), kind = f.Name:match("^%d+_(%a+)_") or "?" }
			end
		end
	end
end

local zoneBefore = countParts(pilote)
local rootBefore = { V1 = v1 and countParts(v1) or 0, V2 = v2 and countParts(v2) or 0, V3 = v3 and countParts(v3) or 0 }
local smallBefore = #basse
for _, g in grappes do for _, i in g.inst do smallBefore += 1 end end
note(("[MAP009 13] zone 2 AVANT : %d pieces (Decor_Plage %d, V2 %d, V3 %d) ; %d grappes (V1 + V2) ; %d petits objets (instances, bande basse comprise)."):format(
	zoneBefore, rootBefore.V1, rootBefore.V2, rootBefore.V3, #grappes, smallBefore))

-- ---------------------------------------------------------------- 2. quelles grappes restent
local function nearest(c)
	local best = math.huge
	for _, a in anchors do
		local d = dist2(a, c)
		if d < best then best = d end
	end
	return best
end
local keep = {}   -- g -> true
for _, g in grappes do
	if g.src == "V2" and g.kind == "landmark" then keep[g] = true; anchors[#anchors + 1] = g.c end
end
local byX = function(a, b) return a.c.X < b.c.X end
local v1lm, weak = {}, {}
for _, g in grappes do
	if g.src == "V1" and g.kind == "landmark" then v1lm[#v1lm + 1] = g end
	if g.kind == "weak" then weak[#weak + 1] = g end
end
table.sort(v1lm, byX)
table.sort(weak, byX)
local dropped = {}
for _, g in v1lm do
	if nearest(g.c) >= MIN_V1_FROM_LANDMARK then keep[g] = true; anchors[#anchors + 1] = g.c
	else dropped[#dropped + 1] = ("%s (grand element trop pres d'un repere : %.0f studs)"):format(g.folder.Name, nearest(g.c)) end
end
for _, g in weak do
	if nearest(g.c) >= MIN_WEAK_FROM_ANY then keep[g] = true; anchors[#anchors + 1] = g.c
	else dropped[#dropped + 1] = ("%s (rochers, coffre ou tonneaux a %.0f studs d'une autre grappe)"):format(g.folder.Name, nearest(g.c)) end
end
for _, g in grappes do
	if g.kind == "none" then dropped[#dropped + 1] = ("%s (petits objets seuls)"):format(g.folder.Name) end
end

-- ---------------------------------------------------------------- 3. chateaux et petits objets gardes a part
local castles = {}
for _, g in grappes do
	for _, i in g.inst do if i.fam == "Chateau" then castles[#castles + 1] = { c = i.c, parts = i.parts, where = g.folder.Name } end end
end
for _, b in basse do
	if b.kind == "chateau" then castles[#castles + 1] = { c = b.c, parts = b.parts, where = "Bande_Basse/" .. b.folder.Name } end
end
for _, c in castles do c.d = nearest(c.c) end
table.sort(castles, function(a, b) return a.d < b.d end)
local keepParts = {}   -- piece -> true (a ne pas retirer)
local pickedCastles = {}
for _, c in castles do
	if #pickedCastles < MAX_CASTLES then
		local ok = true
		for _, p in pickedCastles do if dist2(p.c, c.c) < CASTLE_SPACING then ok = false; break end end
		if ok and #pickedCastles >= 2 and c.d > CASTLE_THIRD_MAXD then ok = false end
		if ok then pickedCastles[#pickedCastles + 1] = c end
	end
end
for _, c in pickedCastles do for _, p in c.parts do keepParts[p] = true end end
-- bande basse : 3 petits objets colores, espaces, pres des grappes
local others = {}
for _, b in basse do
	if b.kind == "serviette" or b.kind == "seau" or b.kind == "bouee" or b.kind == "etoile" then
		b.d = nearest(b.c)
		others[#others + 1] = b
	end
end
table.sort(others, function(a, b) return a.d < b.d end)
local pickedOthers = {}
for _, b in others do
	if #pickedOthers < MAX_OTHERS then
		local ok = true
		for _, p in pickedOthers do if dist2(p.c, b.c) < OTHERS_SPACING then ok = false; break end end
		for _, p in pickedCastles do if dist2(p.c, b.c) < 30 then ok = false; break end end
		if ok then pickedOthers[#pickedOthers + 1] = b end
	end
end
for _, b in pickedOthers do for _, p in b.parts do keepParts[p] = true end end

-- ---------------------------------------------------------------- 4. liste des pieces retirees
local toRemove = {}      -- piece -> raison
local removedOrder = {}
local function mark(p, why)
	if not toRemove[p] then toRemove[p] = why; removedOrder[#removedOrder + 1] = p end
end
local keptSmall, keptGrappes = 0, 0
for _, g in grappes do
	if not keep[g] then
		for _, p in g.parts do mark(p, "grappe retiree") end
	else
		keptGrappes += 1
		-- petits objets (sauf chateaux) : 1 a 3 gardes, familles variees
		local pool = {}
		for _, i in g.inst do if i.fam ~= "Chateau" then pool[#pool + 1] = i end end
		table.sort(pool, function(a, b)
			local ra, rb = RANK[a.fam] or 99, RANK[b.fam] or 99
			if ra ~= rb then return ra < rb end
			return a.c.X < b.c.X
		end)
		local n = #pool
		local keepN = n == 0 and 0 or (n <= 2 and 1 or (n <= 6 and 2 or 3))
		local kept, used = {}, {}
		for _, i in pool do
			if #kept < keepN and not used[i.fam] then kept[i] = true; used[i.fam] = true; used.n = (used.n or 0) + 1 end
		end
		local count = 0
		for _ in kept do count += 1 end
		if count < keepN then
			for _, i in pool do
				if count < keepN and not kept[i] then kept[i] = true; count += 1 end
			end
		end
		keptSmall += count
		for _, i in g.inst do
			if not kept[i] then for _, p in i.parts do mark(p, "petit objet") end end
		end
	end
end
for _, b in basse do
	for _, p in b.parts do mark(p, "bande basse") end
end
-- exceptions : chateaux et petits objets gardes a part
local saved = 0
for p in keepParts do
	if toRemove[p] then toRemove[p] = nil; saved += 1 end
end
local finalList = {}
for _, p in removedOrder do if toRemove[p] then finalList[#finalList + 1] = p end end

-- controle : on ne retire que des pieces de Decor_Plage* et jamais un repere
local bad = 0
for _, p in finalList do
	local okRoot = (v1 and p:IsDescendantOf(v1)) or (v2 and p:IsDescendantOf(v2)) or (v3 and p:IsDescendantOf(v3))
	local inProtected = false
	if v3 then
		for _, n in { "Reperes", "Palmiers", "Sol_Mouille", "Sol_Rides" } do
			local f = v3:FindFirstChild(n)
			if f and p:IsDescendantOf(f) then inProtected = true end
		end
	end
	if v2 then
		for _, f in v2:GetChildren() do if f.Name:match("^Ligne_Bouees") and p:IsDescendantOf(f) then inProtected = true end end
	end
	if v1 then
		for _, f in v1:GetChildren() do if f.Name:match("^Bouee_") and p:IsDescendantOf(f) then inProtected = true end end
	end
	if not okRoot or inProtected or not p:IsA("BasePart") then bad += 1 end
end
if bad > 0 then
	note(("[MAP009 13] ARRET : %d piece(s) a retirer sont hors des dossiers Decor_Plage* ou protegees. Rien n'a ete touche."):format(bad))
	return fin()
end

-- ---------------------------------------------------------------- 5. sauvegarde puis retrait
local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local bname = DATE .. "_MAP009_desencombrer"
local bnm, kk = bname, 1
while mb:FindFirstChild(bnm) do kk += 1; bnm = bname .. "_" .. kk end
local bk = Instance.new("Folder")
bk.Name = bnm
bk:SetAttribute("Source", "MAP-009 script 13 : pieces retirees de " .. PILOTE)
local function sub(parent, name)
	local f = parent:FindFirstChild(name)
	if not f then f = Instance.new("Folder"); f.Name = name; f.Parent = parent end
	return f
end
local rootsList = {}
if v1 then rootsList[#rootsList + 1] = v1 end
if v2 then rootsList[#rootsList + 1] = v2 end
if v3 then rootsList[#rootsList + 1] = v3 end
for _, p in finalList do
	local names, cur, rootInst = {}, p.Parent, nil
	while cur and cur ~= pilote do
		for _, r in rootsList do if cur == r then rootInst = r end end
		if rootInst then break end
		table.insert(names, 1, cur.Name)
		cur = cur.Parent
	end
	local dest = sub(bk, rootInst and rootInst.Name or "?")
	for _, nme in names do dest = sub(dest, nme) end
	local c = p:Clone()
	c.Parent = dest
end
bk.Parent = mb
local bkParts = countParts(bk)
note(("[MAP009 13] sauvegarde : MapBackups/%s (%d pieces retirees copiees)."):format(bnm, bkParts))
if bkParts ~= #finalList then
	note(("[MAP009 13] ARRET : la sauvegarde (%d) ne correspond pas a la liste (%d). Rien n'a ete retire."):format(bkParts, #finalList))
	return fin()
end

local touchedFolders = {}
for _, p in finalList do touchedFolders[p.Parent] = true end
for _, p in finalList do p:Destroy() end
-- dossiers vides (jamais de piece detruite en plus : un dossier sans piece n'en compte aucune)
local foldersGone = 0
local function prune(f)
	if f and f.Parent and f:IsA("Folder") and f ~= v1 and f ~= v2 and f ~= v3 and f ~= pilote then
		local hasPart = false
		for _, d in f:GetDescendants() do if d:IsA("BasePart") then hasPart = true; break end end
		if not hasPart then
			local up = f.Parent
			f:Destroy()
			foldersGone += 1
			prune(up)
		end
	end
end
for f in touchedFolders do prune(f) end

pilote:SetAttribute(ATTR, true)
CS:SetWaypoint("map009_13 fin")

-- ---------------------------------------------------------------- 6. compte rendu
local zoneAfter = countParts(pilote)
local rootAfter = { V1 = v1 and countParts(v1) or 0, V2 = v2 and countParts(v2) or 0, V3 = v3 and countParts(v3) or 0 }
local smallAfter = keptSmall + #pickedCastles + #pickedOthers
local nScript, nHl = 0, 0
for _, d in pilote:GetDescendants() do
	if d:IsA("LuaSourceContainer") then nScript += 1 end
	if d:IsA("Highlight") then nHl += 1 end
end
note(("[MAP009 13] zone 2 : %d -> %d pieces (%d retirees, %d%%) ; Decor_Plage %d -> %d, V2 %d -> %d, V3 %d -> %d."):format(
	zoneBefore, zoneAfter, zoneBefore - zoneAfter, math.floor((zoneBefore - zoneAfter) / zoneBefore * 100 + 0.5),
	rootBefore.V1, rootAfter.V1, rootBefore.V2, rootAfter.V2, rootBefore.V3, rootAfter.V3))
note(("   petits objets : %d -> %d (environ %d%% en moins) ; chateaux gardes : %d ; petits objets de la bande basse gardes : %d."):format(
	smallBefore, smallAfter, math.floor((smallBefore - smallAfter) / math.max(1, smallBefore) * 100 + 0.5), #pickedCastles, #pickedOthers))
note(("   grappes : %d -> %d (V1 + V2) ; %d reperes et groupes de palmiers V3 intacts ; %d dossier(s) vide(s) supprime(s)."):format(#grappes, keptGrappes, v3Anchors, foldersGone))
for _, c in pickedCastles do note(("   chateau garde : x %.0f, z %.0f (%s), a %.0f studs d'une grappe."):format(c.c.X, c.c.Z, c.where, c.d)) end
for _, b in pickedOthers do note(("   petit objet garde : %s x %.0f, z %.0f."):format(b.kind, b.c.X, b.c.Z)) end
for _, d in dropped do note("   grappe retiree : " .. d) end
local uk = {}
for k, v in unknown do uk[#uk + 1] = ("%s x%d"):format(k, v) end
if #uk > 0 then note("   prefixes inconnus (gardes par prudence) : " .. table.concat(uk, ", ")) end
note(("   controles : %d piece(s) hors dossier ou protegee, %d script, %d Highlight, 0 piece ajoutee ; attribut %s pose."):format(bad, nScript, nHl, ATTR))
note("   A faire ensuite : relancer map009_00_controles.luau, save_place, captures 05, 06 et 27 en _v4 (memes cadrages que les _v3).")
return fin()
