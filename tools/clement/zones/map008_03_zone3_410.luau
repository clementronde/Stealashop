--!nocheck
-- MAP-008, script 03 : zone 3 de Noel de 314 a 410 de long (map-zones, 08/12). A lancer en Edit dans le DEV, SANS Play, apres les scripts 01 et 02.
-- Les deux magasins (GAB_Magasin_Nord et _Sud) et tout ce qui est leur voisinage immediat (sapin, patinoire, etals, maisons...) ne changent ni de forme ni de contenu :
-- ils glissent d'un seul bloc de +28. La rue est prolongee de 48 a l'ouest (entre l'arche et le sapin) et de 46 a l'est (apres le marche), la zone finit a x 3398 (arche a x 2990).
--   Zone 2 (script 02) : x 2620-2990. Zone 3 : debut de l'arche x 2990 (etendue des pieces 2989 a 3399 = 410), sol de neige x 3010 a 3398.
-- Trois decalages (x ancien -> x nouveau) :
--   entree (arche, damier, transition sable-neige, mot VILLAGE, lampadaire / banc / poubelle / guirlande A du debut)      : -20  (restent contre la zone 2)
--   coeur (magasins, sapin, patinoire, maisons, etals, interieurs, trajets, tout le reste)                                : +28
--   fin (guirlande B, lampadaires, banc, bonhomme de neige de la fin)                                                     : +74  (restent au bout de la zone)
-- Ce que le script fait, dans l'ordre :
--   1. pieces plates qui touchent une limite (sol de neige, flancs, sol de fond, emetteur de neige) : etirees, jamais coupees ;
--   2. rangees de dalles (chaussee, trottoirs) : prolongees avec des dalles tirees au hasard dans la rangee, meme marge au bord qu'avant ;
--   3. rangees regulieres (tirets, bornes de rive) : prolongees au meme pas ;
--   4. maisons voisines et immeubles du fond (facade + toit) : les trous des deux bouts sont remplis par des copies d'autres maisons du meme cote (aucune horloge, un seul clocher) ;
--   5. lampadaires (un tous les 40 environ), un etal de plus de chaque cote au bout du marche, bergees (copie d'une tranche), deux trajets de passants en plus ;
--   6. trajets de nuit (NightPatrol) : premier point a l'entree, dernier a la fin, les autres suivent les magasins.
-- Rien devant les vitres : tout ce qui est cree est a plus de 60 studs des vitres. Pieces du contrat : seulement translatees.
-- Sauvegarde : ServerStorage/MapBackups/<date>_MAP008_zone3_410. Deuxieme lancement : refuse (attribut MAP008_LEN) ; pour rejouer, restaurer la sauvegarde.
-- Ni Script, ni Highlight, ni tag, ni attribut de jeu (seul attribut : MAP008_LEN). Ne touche que Workspace/_PROTO_ZONE3_NOEL. Lighting intact. Pas de pack.
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE3_NOEL"
local SH_W, SH_C, SH_E = -20, 28, 74
local OLD0, OLD1 = 3010, 3324          -- limites d'origine de la zone
local NEW0, NEW1 = 2990, 3398          -- limites nouvelles (l'etendue des pieces fait NEW1 - NEW0 + 2 de debord = 410 pour la mesure du Chef)
local WEST_LIM, EAST_LIM = 3031, 3323  -- une piece plate qui touche l'une de ces limites est etiree
local SEUIL_ENTREE, SEUIL_FIN = 3045, 3300
local SILH0, SILH1 = 3115, 3275        -- silhouette des magasins apres decalage (x 3195 +-80) : pas de lampadaire ajoute a travers
local MAX_CLONES = 3500
local MARGE_MAX = 70                   -- une rangee n'est prolongee a un bout que si elle commence a moins de 70 studs de ce bout
local DATE = os.date("!%Y-%m-%d")

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP008 03] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local pilote = workspace:FindFirstChild(PILOTE)
if not pilote or not pilote:FindFirstChild("GAB_Magasin_Nord") or not pilote:FindFirstChild("GAB_Magasin_Sud") or not pilote:FindFirstChild("Z3_Decor") or not pilote:FindFirstChild("Z3_Facades") then
	note("[MAP008 03] ARRET : pilote de la zone 3 incomplet. Rien n'a ete touche.")
	return fin()
end
if pilote:GetAttribute("MAP008_LEN") then
	note("[MAP008 03] ARRET : deja applique (MAP008_LEN = " .. tostring(pilote:GetAttribute("MAP008_LEN")) .. "). Pour rejouer, restaurer la sauvegarde ..._MAP008_zone3_410.")
	return fin()
end
local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
CS:SetWaypoint("map008_03 debut")

-- ---------------------------------------------------------------- sauvegarde
local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local bname = ("%s_MAP008_zone3_410"):format(DATE)
local nm, kk = bname, 1
while mb:FindFirstChild(nm) do kk += 1; nm = bname .. "_" .. kk end
local bk = pilote:Clone(); bk.Name = nm; bk.Parent = mb
note(("[MAP008 03] sauvegarde : MapBackups/%s (%d descendants)."):format(nm, #bk:GetDescendants()))

-- ---------------------------------------------------------------- outils
local function aabb(p)
	local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = p.CFrame:GetComponents()
	local s = p.Size
	local hx = (math.abs(r00) * s.X + math.abs(r01) * s.Y + math.abs(r02) * s.Z) / 2
	local hy = (math.abs(r10) * s.X + math.abs(r11) * s.Y + math.abs(r12) * s.Z) / 2
	local hz = (math.abs(r20) * s.X + math.abs(r21) * s.Y + math.abs(r22) * s.Z) / 2
	return x - hx, x + hx, y - hy, y + hy, z - hz, z + hz
end
local rng = Random.new(808)
local STN, STS = pilote.GAB_Magasin_Nord, pilote.GAB_Magasin_Sud
local infos, byPart = {}, {}
for _, p in pilote:GetDescendants() do
	if p:IsA("BasePart") then
		local xa, xb, ya, yb, za, zb = aabb(p)
		local i = { p = p, xa = xa, xb = xb, ya = ya, yb = yb, za = za, zb = zb, cx = (xa + xb) / 2, cz = (za + zb) / 2,
			store = p:IsDescendantOf(STN) or p:IsDescendantOf(STS), mode = "shift", dx = SH_C, cls = "core" }
		infos[#infos + 1] = i
		byPart[p] = i
	end
end
local partsAvant = #infos
note(("[MAP008 03] avant : %d pieces dans le pilote."):format(partsAvant))

-- pieces plates alignees (dalles, sols, tirets) : yaw 0 ou 180, mince, au ras du sol, sans interface ni decalque
local function isFlat(i)
	if i.store then return false end
	local p = i.p
	if not p:IsA("Part") or p.Shape ~= Enum.PartType.Block then return false end
	local cf = p.CFrame
	if math.abs(cf.UpVector.Y) < 0.999 or math.abs(cf.RightVector.X) < 0.999 then return false end
	if p.Size.Y > 2.5 or i.yb > 3.5 then return false end
	for _, c in p:GetChildren() do
		if c:IsA("SurfaceGui") or c:IsA("Decal") or c:IsA("Texture") or c:IsA("SurfaceAppearance") then return false end
	end
	return true
end
for _, i in infos do i.flat = isFlat(i) end

-- ---------------------------------------------------------------- cles d'unite (nom -> famille) et classes
local function keyOf(name)
	local h = name:match("^(Maison_%a%d+)") or name:match("^(Immeuble_%a%d+)")
	if h then return h, "house" end
	if name:match("^Clocher") or name:match("^Cl_") then return "Clocher", "clocher" end
	local g = name:match("^(Guirlande_%a)_")
	if g then return g, "decor" end
	local l = name:match("^(Lampadaire%d+)")
	if l then return l, "lamp" end
	local e = name:match("^(Etal%d+)")
	if e then return e, "stall" end
	local b = name:match("^(Bonhomme%a)_")
	if b then return b, "decor" end
	local bc = name:match("^(Banc%d+)") or name:match("^(Poubelle%d+)")
	if bc then return bc, "decor" end
	return nil, nil
end
local units = {}   -- cle -> { key, kind, parts, xa, xb, zsum }
for _, i in infos do
	if not i.store then
		local key, kind = keyOf(i.p.Name)
		if key then
			i.key, i.kind = key, kind
			local u = units[key]
			if not u then u = { key = key, kind = kind, parts = {}, xa = math.huge, xb = -math.huge, zs = 0 }; units[key] = u end
			u.parts[#u.parts + 1] = i
			if i.xa < u.xa then u.xa = i.xa end
			if i.xb > u.xb then u.xb = i.xb end
			u.zs += i.cz
		end
	end
end
for _, u in units do u.cx = (u.xa + u.xb) / 2; u.side = (u.zs / #u.parts) >= 0 and 1 or -1; u.w = u.xb - u.xa; u.cls = "core" end

local ENTRY_FOLDERS = { Transition = true, Transition_Douce = true, Arche = true }
local function inEntryFolder(p)
	local a = p.Parent
	while a and a ~= pilote do
		if ENTRY_FOLDERS[a.Name] then return true end
		a = a.Parent
	end
	return false
end
local function entryByName(n)
	return n:match("^Arche") or n:match("^Marque_Damier") or n:match("^Neige_Tache") or n:match("^Langue_Sable") or n:lower():find("village", 1, true)
end
local movers = {}   -- unites decor decalees a l'entree ou a la fin
for _, u in units do
	if u.kind == "lamp" or u.kind == "decor" then
		if u.cx <= SEUIL_ENTREE then u.cls = "entree"
		elseif u.cx >= SEUIL_FIN then u.cls = "fin" end
		if u.cls ~= "core" then movers[#movers + 1] = u end
	end
end
local nEntree, nFin, nProx = 0, 0, 0
for _, i in infos do
	if not i.store then
		if i.key and units[i.key].cls ~= "core" then
			i.cls = units[i.key].cls
		elseif inEntryFolder(i.p) or entryByName(i.p.Name) then
			i.cls = "entree"
		elseif not i.key and not i.flat and (i.xb - i.xa) <= 14 and (i.zb - i.za) <= 14 then
			-- petite piece sans nom connu (congere, couronne...) collee a un decor d'entree ou de fin : elle le suit
			for _, u in movers do
				local a, b = u.xa - 2.5, u.xb + 2.5
				if i.cx >= a and i.cx <= b then
					local uz0, uz1 = math.huge, -math.huge
					for _, q in u.parts do
						if q.za < uz0 then uz0 = q.za end
						if q.zb > uz1 then uz1 = q.zb end
					end
					if i.cz >= uz0 - 2.5 and i.cz <= uz1 + 2.5 then i.cls = u.cls; nProx += 1; break end
				end
			end
		end
	end
	if i.cls == "entree" then i.dx = SH_W; nEntree += 1 elseif i.cls == "fin" then i.dx = SH_E; nFin += 1 end
end

-- trajets de nuit et emetteur de neige
for _, i in infos do
	local n = i.p.Name
	local idx = n:match("^NightPatrol_.*_(%d+)$")
	if idx then
		idx = tonumber(idx)
		if idx == 1 then i.dx = (NEW0 + 22) - i.cx; i.cls = "entree"
		elseif idx == 6 then i.dx = (3314 + SH_E) - i.cx; i.cls = "fin" end
	end
end

-- 1. pieces plates qui touchent une limite : etirees
local nStretch = 0
for _, i in infos do
	if i.flat and i.cls == "core" and (i.xb - i.xa) >= 20 and (i.xa <= WEST_LIM or i.xb >= EAST_LIM) then
		i.mode = "stretch"
		i.na = (i.xa <= WEST_LIM) and (i.xa + SH_W) or (i.xa + SH_C)
		i.nb = (i.xb >= EAST_LIM) and (i.xb + SH_E) or (i.xb + SH_C)
		nStretch += 1
	end
	if i.p.Name == "Neige_Emetteur" and i.p:IsA("Part") and math.abs(i.p.CFrame.RightVector.X) > 0.999 then
		i.mode = "stretch"; i.na = NEW0 + 20; i.nb = NEW1; nStretch += 1
	end
end

-- 2 et 3. rangees : reperage sur l'ancienne geometrie
local function r1(x) return math.floor(x * 10 + 0.5) end
local tileGroups, regGroups = {}, {}
for _, i in infos do
	if i.flat and i.cls == "core" and i.mode == "shift" and not i.store then
		local p = i.p
		local sx = p.Size.X
		if sx >= 1.5 and sx <= 24 then
			local k = table.concat({ p.Parent:GetFullName(), r1(i.cz), r1(p.Size.Z), r1(sx), math.floor(p.Position.Y * 100 + 0.5), p.Material.Name, p.MaterialVariant }, "|")
			local g = tileGroups[k]
			if not g then g = { sx = sx, items = {} }; tileGroups[k] = g end
			g.items[#g.items + 1] = i
		end
	end
end
local tileRows, used = {}, {}
for _, g in tileGroups do
	if #g.items >= 5 then
		table.sort(g.items, function(a, b) return a.cx < b.cx end)
		local good, tot = 0, 0
		for n = 2, #g.items do
			local d = g.items[n].cx - g.items[n - 1].cx
			local m = d / g.sx
			tot += 1
			if m > 0.8 and math.abs(m - math.floor(m + 0.5)) * g.sx < 0.25 then good += 1 end
		end
		if tot > 0 and good / tot >= 0.8 then
			tileRows[#tileRows + 1] = g
			for _, i in g.items do used[i] = true end
		end
	end
end
for _, i in infos do
	if i.flat and i.cls == "core" and i.mode == "shift" and not used[i] then
		local p = i.p
		local stem = p.Name:gsub("[%d%-]+", "#")
		local k = table.concat({ p.Parent:GetFullName(), stem, r1(p.Size.X), r1(p.Size.Y), r1(p.Size.Z), r1(i.cz), math.floor(p.Position.Y * 100 + 0.5), p.Color:ToHex(), p.Material.Name }, "|")
		local g = regGroups[k]
		if not g then g = { items = {} }; regGroups[k] = g end
		g.items[#g.items + 1] = i
	end
end
local regRows = {}
for _, g in regGroups do
	if #g.items >= 4 then
		table.sort(g.items, function(a, b) return a.cx < b.cx end)
		local pitch = math.huge
		for n = 2, #g.items do
			local d = g.items[n].cx - g.items[n - 1].cx
			if d < pitch then pitch = d end
		end
		local ok = pitch >= 1
		if ok then
			for n = 2, #g.items do
				local m = (g.items[n].cx - g.items[n - 1].cx) / pitch
				if math.abs(m - math.floor(m + 0.5)) * pitch > 0.3 then ok = false break end
			end
		end
		if ok then g.pitch = pitch; regRows[#regRows + 1] = g end
	end
end

-- 4. maisons : pool par genre (Maison / Immeuble) et par cote
local pools = {}
for _, u in units do
	if u.kind == "house" then
		local genre = u.key:match("^(%a+)_")
		local k = genre .. (u.side > 0 and "+" or "-")
		pools[k] = pools[k] or {}
		table.insert(pools[k], u)
	end
end

-- ---------------------------------------------------------------- application des decalages
for _, i in infos do
	local p = i.p
	if i.mode == "stretch" then
		local s = p.Size
		local nw = i.nb - i.na
		if nw < 0.05 then nw = 0.05 end
		p.Size = Vector3.new(nw, s.Y, s.Z)
		p.CFrame = p.CFrame + Vector3.new((i.na + i.nb) / 2 - i.cx, 0, 0)
	elseif math.abs(i.dx) > 0.0001 then
		p.CFrame = p.CFrame + Vector3.new(i.dx, 0, 0)
	end
end
note(("[MAP008 03] decalage : %d pieces plates etirees, %d pieces d'entree (-20), %d de fin (+74, dont %d suiveuses), le reste +28."):format(nStretch, nEntree, nFin, nProx))

-- ---------------------------------------------------------------- clones
local clones = 0
local function cloneOf(p, dxTo, newName, size)
	if clones >= MAX_CLONES then return nil end
	local c = p:Clone()
	if size then c.Size = size end
	c.CFrame = p.CFrame + Vector3.new(dxTo, 0, 0)
	if newName then c.Name = newName end
	c.Parent = p.Parent
	clones += 1
	return c
end
local function curX(p) return p.Position.X end

-- 2. rangees de dalles
local nTile = 0
for _, g in tileRows do
	local m = g.items
	table.sort(m, function(a, b) return curX(a.p) < curX(b.p) end)
	local sx = g.sx
	local L, R = curX(m[1].p) - sx / 2, curX(m[#m].p) + sx / 2
	local Tw = NEW0 + ((L - SH_C) - OLD0)
	local Te = NEW1 - (OLD1 - (R - SH_C))
	local okW, okE = ((L - SH_C) - OLD0) <= MARGE_MAX, (OLD1 - (R - SH_C)) <= MARGE_MAX   -- une rangee qui ne commence pas pres d'un bout n'y est pas prolongee
	local nw = okW and math.floor((L - Tw) / sx + 1e-6) or 0
	for k = 1, nw do
		local s = m[rng:NextInteger(1, #m)]
		if cloneOf(s.p, (curX(m[1].p) - k * sx) - curX(s.p)) then nTile += 1 end
	end
	local rw = (L - Tw) - math.max(nw, 0) * sx
	if okW and rw > 0.6 and nw >= 0 then
		local s = m[rng:NextInteger(1, #m)]
		if cloneOf(s.p, (L - math.max(nw, 0) * sx - rw / 2) - curX(s.p), nil, Vector3.new(rw, s.p.Size.Y, s.p.Size.Z)) then nTile += 1 end
	end
	local ne = okE and math.floor((Te - R) / sx + 1e-6) or 0
	for k = 1, ne do
		local s = m[rng:NextInteger(1, #m)]
		if cloneOf(s.p, (curX(m[#m].p) + k * sx) - curX(s.p)) then nTile += 1 end
	end
	local re = (Te - R) - math.max(ne, 0) * sx
	if okE and re > 0.6 and ne >= 0 then
		local s = m[rng:NextInteger(1, #m)]
		if cloneOf(s.p, (R + math.max(ne, 0) * sx + re / 2) - curX(s.p), nil, Vector3.new(re, s.p.Size.Y, s.p.Size.Z)) then nTile += 1 end
	end
end
-- 3. rangees regulieres
local nReg = 0
for _, g in regRows do
	local m = g.items
	table.sort(m, function(a, b) return curX(a.p) < curX(b.p) end)
	local first, last = m[1].p, m[#m].p
	local half = first.Size.X / 2
	local Tw = NEW0 + ((curX(first) - half - SH_C) - OLD0)
	local Te = NEW1 - (OLD1 - (curX(last) + half - SH_C))
	local okW = ((curX(first) - half - SH_C) - OLD0) <= MARGE_MAX
	local okE = (OLD1 - (curX(last) + half - SH_C)) <= MARGE_MAX
	local k = 1
	while okW and curX(first) - k * g.pitch - half >= Tw - 0.001 do
		if cloneOf(first, -k * g.pitch) then nReg += 1 else break end
		k += 1
	end
	k = 1
	while okE and curX(last) + k * g.pitch + half <= Te + 0.001 do
		if cloneOf(last, k * g.pitch) then nReg += 1 else break end
		k += 1
	end
end
note(("[MAP008 03] rangees : %d rangees de dalles (+%d pieces), %d rangees regulieres (+%d pieces)."):format(#tileRows, nTile, #regRows, nReg))

-- 4. maisons voisines et immeubles du fond : les trous des deux bouts
local nHouse, nHouseUnits = 0, 0
local function newX(u) return u.cx + SH_C end   -- les maisons sont toutes du coeur (+28)
local function fillRow(pool, A, B, label)
	local W = B - A
	if W < 8 or #pool == 0 then return 0 end
	local minw = math.huge
	for _, u in pool do if u.w < minw then minw = u.w end end
	local chosen, sum, tries = {}, 0, 0
	while tries < 40 do
		tries += 1
		local u = pool[rng:NextInteger(1, #pool)]
		if sum + u.w + 0.6 * (#chosen + 1) <= W and chosen[#chosen] ~= u then
			chosen[#chosen + 1] = u
			sum += u.w
		end
		if W - sum - 0.6 * (#chosen + 1) < minw then break end
	end
	if #chosen == 0 then return 0 end
	local gap = (W - sum) / (#chosen + 1)
	local cursor = A + gap
	for _, u in chosen do
		local dxu = (cursor - (u.xa + SH_C))
		nHouseUnits += 1
		for _, i in u.parts do
			local newName = (i.p.Name:gsub("^" .. u.key, u.key .. "w" .. tostring(nHouseUnits), 1))
			if cloneOf(i.p, dxu, newName) then nHouse += 1 end
		end
		cursor += u.w + gap
	end
	return #chosen
end
local fills = {}
for k, pool in pools do
	local first, last = math.huge, -math.huge
	for _, u in pool do
		if u.xa + SH_C < first then first = u.xa + SH_C end
		if u.xb + SH_C > last then last = u.xb + SH_C end
	end
	-- on ne remplit que si le rang a deja une maison a chaque bout (sinon on ne sait pas ou il finissait)
	local A1 = NEW0 + ((first - SH_C) - OLD0)
	local n1 = fillRow(pool, A1, first - 0.2, k .. " ouest")
	local B2 = NEW1 - (OLD1 - (last - SH_C))
	local n2 = fillRow(pool, last + 0.2, B2, k .. " est")
	fills[#fills + 1] = ("%s : +%d a l'ouest (x %.1f a %.1f), +%d a l'est (x %.1f a %.1f)"):format(k, n1, A1, first, n2, last, B2)
end
note(("[MAP008 03] maisons : %d unites copiees (%d pieces)."):format(nHouseUnits, nHouse))
for _, l in fills do note("   " .. l) end

-- 5. lampadaires, etals, berges, passants
local nDecor = 0
local function cloneUnit(u, dxTo, newKey)
	local c = 0
	for _, i in u.parts do
		local newName = (i.p.Name:gsub("^" .. u.key, newKey, 1))
		if cloneOf(i.p, dxTo, newName) then c += 1 end
	end
	return c
end
local function unitNewX(u)
	local d = SH_C
	if u.cls == "entree" then d = SH_W elseif u.cls == "fin" then d = SH_E end
	return u.cx + d
end
local lampsBySide = { [1] = {}, [-1] = {} }
local stallsBySide = { [1] = {}, [-1] = {} }
for _, u in units do
	if u.kind == "lamp" then table.insert(lampsBySide[u.side], u) end
	if u.kind == "stall" then table.insert(stallsBySide[u.side], u) end
end
local lampN = 0
for side, list in lampsBySide do
	table.sort(list, function(a, b) return unitNewX(a) < unitNewX(b) end)
	for n = 1, #list - 1 do
		local p, q = list[n], list[n + 1]
		local x0, x1 = unitNewX(p), unitNewX(q)
		local outside = not (x0 < SILH1 and x1 > SILH0 and not (x1 <= SILH0 + 12 or x0 >= SILH1 - 12))
		if outside and (x1 - x0) > 60 then
			local k = math.floor((x1 - x0) / 40 + 0.5) - 1
			for j = 1, k do
				lampN += 1
				nDecor += cloneUnit(p, (x0 + (x1 - x0) * j / (k + 1)) - x0, p.key .. "w" .. lampN)
			end
		end
	end
end
local stallN = 0
for side, list in stallsBySide do
	table.sort(list, function(a, b) return unitNewX(a) < unitNewX(b) end)
	local lastU = list[#list]
	if lastU and unitNewX(lastU) + 22 <= NEW1 - 28 then
		stallN += 1
		nDecor += cloneUnit(lastU, 22, lastU.key .. "w" .. stallN)
	end
end
-- berges (bancs de neige le long de la chaussee) : copie d'une tranche de chaque bout
local nBerge = 0
local bergesW, bergesE = {}, {}
for _, i in infos do
	if i.p.Name:match("^Berge_") and i.cls == "core" and i.mode == "shift" then
		if i.cx >= 3038 and i.cx < 3086 then table.insert(bergesW, i) end
		if i.cx >= 3262 and i.cx < 3300 then table.insert(bergesE, i) end
	end
end
for _, i in bergesW do if cloneOf(i.p, -48) then nBerge += 1 end end
for _, i in bergesE do if cloneOf(i.p, SH_E - SH_C) then nBerge += 1 end end
-- passants : deux trajets de plus (un a l'ouest au nord, un a l'est au sud), copies des trajets N2 et S2
local nPass = 0
do
	local pf = pilote:FindFirstChild("Trajets") and pilote.Trajets:FindFirstChild("Passants")
	if pf then
		local function group(prefix)
			local g = {}
			for _, c in pf:GetChildren() do if c:IsA("BasePart") and c.Name:sub(1, #prefix) == prefix then table.insert(g, c) end end
			table.sort(g, function(a, b) return a.Position.X < b.Position.X end)
			return g
		end
		for _, spec in { { "Passant_N2_", "Passant_N3_", 3026 }, { "Passant_S2_", "Passant_S3_", 3318 } } do
			local g = group(spec[1])
			if #g > 0 then
				local d = spec[3] - g[1].Position.X
				for _, c in g do
					if cloneOf(c, d, (c.Name:gsub("^" .. spec[1], spec[2], 1))) then nPass += 1 end
				end
			end
		end
	end
end
note(("[MAP008 03] decor : %d pieces de lampadaires et d'etals copiees, %d berges, %d points de passants (2 trajets) ; %d pieces creees en tout (plafond %d)."):format(nDecor, nBerge, nPass, clones, MAX_CLONES))

-- ---------------------------------------------------------------- mesures apres
pilote:SetAttribute("MAP008_LEN", 410)
local function spanOfNames(names)
	local xa, xb = math.huge, -math.huge
	for _, n in names do
		local f = pilote:FindFirstChild(n)
		if f then
			for _, d in f:GetDescendants() do
				if d:IsA("BasePart") then
					local a, b = aabb(d)
					if a < xa then xa = a end
					if b > xb then xb = b end
				end
			end
		end
	end
	return xa, xb
end
local sa, sb = spanOfNames({ "Sol" })
local ua, ub = spanOfNames({ "Sol", "Z3_Rue", "Z3_Facades", "Z3_Toits", "Z3_Decor" })
local nTotal, nScript, nHl = 0, 0, 0
for _, d in pilote:GetDescendants() do
	if d:IsA("BasePart") then nTotal += 1 end
	if d:IsA("LuaSourceContainer") then nScript += 1 end
	if d:IsA("Highlight") then nHl += 1 end
end
note(("[MAP008 03] apres : sol de neige x %.1f a %.1f ; etendue Sol + Z3_Rue + Z3_Facades + Z3_Toits + Z3_Decor x %.1f a %.1f = %.1f (cible 410 +-1)."):format(sa, sb, ua, ub, ub - ua))
note(("   pieces : %d (avant %d, +%d) ; scripts : %d ; Highlight : %d (doivent etre 0)."):format(nTotal, partsAvant, nTotal - partsAvant, nScript, nHl))
CS:SetWaypoint("map008_03 fin")
return fin()
