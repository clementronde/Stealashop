--!nocheck
-- NOTE 13/12 (MAP-036, plan v2) : pour le couloir (zones 1 a 6) ce script est REMPLACE par tools/clement/map/bounds_serres.luau (murs serres sur les facades et les immeubles, 6 studs d epaisseur, au-dessus des toits atteignables). Il reste valable pour mesurer le hub et les bords hors couloir.
-- MAP-021 (L-675) : MURS INVISIBLES EN BORDURE DE MAP (map-zones, 10/12).
-- Ferme les endroits ou un joueur peut sortir de la map ou tomber derriere (derriere les navires de la zone 2 en premier).
-- Ce script MESURE les bords au lancement (jamais de coordonnees en dur) : il lance des rayons vers le bas sur une grille de CELL studs
-- dans Workspace/Map, repere les cases sans sol (vide), garde les aretes ou du sol touche du vide, puis teste chaque arete avec des rayons
-- horizontaux (3 rayons x 6 hauteurs) : si un vrai mur ou un decor solide la ferme deja jusqu'en haut, rien n'est pose. Les aretes ouvertes
-- sont fusionnees en murs droits (Parts invisibles) rangees dans Workspace/Map/Bounds_Invisible/<Hub|Zone_n>.
-- Hauteur : saut du jeu lu dans StarterPlayer au lancement (le code n'a aucune valeur de saut : defaut Roblox R15, JumpHeight 7,2) + MARGIN.
-- DRY_RUN = true par defaut : releve + murs prevus, rien n'est ecrit. Garde DEV, Edit seulement (jamais de Play).
-- Ne touche NI aux pilotes _PROTO_*, NI au Lighting, NI aux 4 dossiers d'Ironix, NI a un tag ou un script. Seul dossier ecrit : Map/Bounds_Invisible.
-- Relancable : le dossier est sauvegarde (ServerStorage/MapBackups/<date>_bounds_invisible) puis refait, jamais de doublon.
-- Sortie : lignes [BORDS] ; le script renvoie le texte complet. Aides : _G.BOUNDS_VISIBLE(true) rend les murs visibles (0,5) pour une capture, (false) les remet a 1.
local DRY_RUN = true

local DEV_PLACE_ID = 131580149465482
local FOLDER = "Bounds_Invisible"
local CELL = 4              -- pas de la grille (studs)
local SCAN_TOP = 30         -- le rayon part de cette hauteur (au-dessus du sol et du petit decor, sous les toits)
local SCAN_BOTTOM = -80
local MARGIN = 18           -- studs ajoutes au saut : un joueur debout sur un banc, une caisse ou un trottoir de 3, ou projete
local WALL_BELOW = 20       -- le mur descend sous le sol le plus bas du troncon (eau, bassin)
local WALL_THICK = 6        -- 140 studs/s au plus (Balance.Stats) = 2,3 par image : 6 ne se traverse pas
local CLEAR = 4             -- distance mini entre un mur et un point de ronde, de temoin, de camion ou de vigile
local WALL_HOLES = false    -- trous enfermes (fosse au milieu du sol) : releves seulement ; true = aussi des murs
local MAX_WALLS = 600
local YIELD_EVERY = 4000
local ZONE_FALLBACK_X = { 30.4, 210, 610, 998, 1448, 1938 } -- seulement si un ZoneGate manque (L-669)
local MAX_LIST = 70

local RunService = game:GetService("RunService")
local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
local Tags = game:GetService("CollectionService")

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function fmt(n) return string.format("%.1f", n) end

if game.PlaceId ~= DEV_PLACE_ID then
	note(("[BORDS] ARRET : ce n'est pas le DEV (PlaceId %d), rien n'a ete touche."):format(game.PlaceId))
	return fin()
end
if RunService:IsRunning() then
	note("[BORDS] ARRET : Play en cours. Le script ne tourne qu'en Edit.")
	return fin()
end
local Map = workspace:FindFirstChild("Map")
if not Map then
	note("[BORDS] ARRET : Workspace/Map absent.")
	return fin()
end
note(("[BORDS] %s ; grille %d, MARGIN %d, epaisseur %d."):format(DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRITURE", CELL, MARGIN, WALL_THICK))

-- ---------------------------------------------------------------- 0. hauteur
local SP = game:GetService("StarterPlayer")
local g = workspace.Gravity
local jump, jumpSource
if SP.CharacterUseJumpPower then
	jump = SP.CharacterJumpPower * SP.CharacterJumpPower / (2 * g)
	jumpSource = ("StarterPlayer.CharacterJumpPower %s, gravite %s"):format(fmt(SP.CharacterJumpPower), fmt(g))
else
	jump = SP.CharacterJumpHeight
	jumpSource = ("StarterPlayer.CharacterJumpHeight %s"):format(fmt(SP.CharacterJumpHeight))
end
local ABOVE = math.ceil(jump + MARGIN)
note(("[BORDS] HAUTEUR : saut %s (%s) + marge %d = mur de %d studs au-dessus du sol local, %d en dessous. Source du saut : aucune valeur dans src/ (Config, services), donc le reglage de la place."):format(fmt(jump), jumpSource, MARGIN, ABOVE, WALL_BELOW))

-- ---------------------------------------------------------------- 1. rayons : quoi interroger
local oldFolder = Map:FindFirstChild(FOLDER)
local include = { workspace.Terrain }
for _, c in Map:GetChildren() do
	if c ~= oldFolder and c.Name ~= "Skyline" then include[#include + 1] = c end
end
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Include
rp.FilterDescendantsInstances = include
rp.RespectCanCollide = true
rp.IgnoreWater = true
local op = OverlapParams.new()
op.FilterType = Enum.RaycastFilterType.Include
op.FilterDescendantsInstances = include
op.RespectCanCollide = true

local function aabb(p)
	local c, s = p.CFrame, p.Size
	local r, u, l = c.RightVector, c.UpVector, c.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	local q = c.Position
	return q.X - hx, q.X + hx, q.Y - hy, q.Y + hy, q.Z - hz, q.Z + hz
end

-- emprise : pieces solides de la map (hors Skyline, hors notre dossier), pieces demesurees ignorees
local minx, maxx, minz, maxz = math.huge, -math.huge, math.huge, -math.huge
local nSolid = 0
for _, c in include do
	if c ~= workspace.Terrain then
		for _, d in c:GetDescendants() do
			if d:IsA("BasePart") and d.CanCollide and d.Size.Magnitude < 3000 then
				local x0, x1, _, _, z0, z1 = aabb(d)
				minx, maxx = math.min(minx, x0), math.max(maxx, x1)
				minz, maxz = math.min(minz, z0), math.max(maxz, z1)
				nSolid += 1
			end
		end
	end
end
if nSolid == 0 then
	note("[BORDS] ARRET : aucune piece solide dans Workspace/Map.")
	return fin()
end
local GX0, GZ0 = minx - CELL * 2, minz - CELL * 2
local NX = math.ceil((maxx - minx) / CELL) + 4
local NZ = math.ceil((maxz - minz) / CELL) + 4
note(("[BORDS] EMPRISE (pieces solides, %d) : x %s a %s, z %s a %s ; grille %d x %d = %d cases."):format(nSolid, fmt(minx), fmt(maxx), fmt(minz), fmt(maxz), NX, NZ, NX * NZ))
local function key(i, j) return (i - 1) * NZ + j end
local function cellX(i) return GX0 + (i - 0.5) * CELL end
local function cellZ(j) return GZ0 + (j - 0.5) * CELL end

-- ---------------------------------------------------------------- 2. sol / vide
local fy = {}        -- key -> y du premier sol touche (absent = vide)
local rays = 0
local histo = {}
local function down(x, z)
	rays += 1
	if rays % YIELD_EVERY == 0 then task.wait() end
	return workspace:Raycast(Vector3.new(x, SCAN_TOP, z), Vector3.new(0, SCAN_BOTTOM - SCAN_TOP, 0), rp)
end
local off = CELL / 4
for i = 2, NX - 1 do
	for j = 2, NZ - 1 do
		local x, z = cellX(i), cellZ(j)
		local h = down(x, z)
		if not h then h = down(x + off, z + off) end
		if not h then h = down(x - off, z + off) end
		if not h then h = down(x + off, z - off) end
		if not h then h = down(x - off, z - off) end
		if h then
			fy[key(i, j)] = h.Position.Y
			local b = math.floor(h.Position.Y / 5) * 5
			histo[b] = (histo[b] or 0) + 1
		end
	end
end
local nGround = 0
for _ in fy do nGround += 1 end
local hb = {}
for b, n in histo do hb[#hb + 1] = b end
table.sort(hb)
local hs = {}
for _, b in hb do hs[#hs + 1] = ("%d:%d"):format(b, histo[b]) end
note(("[BORDS] SOL : %d cases avec sol sur %d (%d rayons). Hauteur du sol (tranches de 5 studs : cases) %s"):format(nGround, NX * NZ, rays, table.concat(hs, "  ")))

-- vide exterieur (relie au bord de la grille) ou trou enferme
local outer = {}
do
	local queue, head = { key(1, 1) }, 1
	outer[key(1, 1)] = true
	while head <= #queue do
		local k = queue[head]; head += 1
		local i = (k - 1) // NZ + 1
		local j = (k - 1) % NZ + 1
		for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
			local ni, nj = i + d[1], j + d[2]
			if ni >= 1 and ni <= NX and nj >= 1 and nj <= NZ then
				local nk = key(ni, nj)
				if not fy[nk] and not outer[nk] then outer[nk] = true; queue[#queue + 1] = nk end
			end
		end
	end
end

local function floorY(i, j)
	local m = fy[key(i, j)]
	for di = -1, 1 do
		for dj = -1, 1 do
			local v = fy[key(i + di, j + dj)]
			if v and v < m then m = v end
		end
	end
	return m
end

-- ---------------------------------------------------------------- 3. aretes : sol contre vide, fermees ou ouvertes
local DIRS = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }
local DNAME = { "Xp", "Xm", "Zp", "Zm" }
local layers = { 1.5, 6.5, 11.5, 16.5, 21.5, ABOVE - 1 }
local function famName(inst)
	local parts, cur = {}, inst
	while cur and cur ~= Map and cur ~= workspace do
		table.insert(parts, 1, cur.Name)
		cur = cur.Parent
	end
	return (parts[1] or "?") .. (parts[2] and ("/" .. parts[2]) or "")
end
local function solidBlock(inst)
	return inst:IsA("Part") and inst.CanCollide and inst.Shape == Enum.PartType.Block
end
-- Une arete est fermee si, a chaque hauteur et a 3 decalages le long du bord, un rayon venu du dehors, un rayon venu du dedans
-- ou une sonde ponctuelle dans une Part droite solide trouve de quoi bloquer (un mur dont l'origine du rayon serait dans l'epaisseur est vu par la sonde).
local function closedEdge(i, j, d, y)
	local nxv, nzv = DIRS[d][1], DIRS[d][2]
	local ex, ez = cellX(i) + nxv * CELL / 2, cellZ(j) + nzv * CELL / 2
	local tx, tz = -nzv, nxv
	local dirIn = Vector3.new(-nxv * CELL * 1.5, 0, -nzv * CELL * 1.5)
	local dirOut = Vector3.new(nxv * CELL * 1.5, 0, nzv * CELL * 1.5)
	local first
	for _, h in layers do
		for _, o in { 0, -CELL / 3, CELL / 3 } do
			local px, pz = ex + tx * o, ez + tz * o
			rays += 1
			if rays % YIELD_EVERY == 0 then task.wait() end
			local hit = workspace:Raycast(Vector3.new(px + nxv * CELL * 0.75, y + h, pz + nzv * CELL * 0.75), dirIn, rp)
			if not hit then
				hit = workspace:Raycast(Vector3.new(px - nxv * CELL * 0.75, y + h, pz - nzv * CELL * 0.75), dirOut, rp)
			end
			local inst = hit and hit.Instance
			if not inst then
				for _, q in workspace:GetPartBoundsInRadius(Vector3.new(px, y + h, pz), 0.5, op) do
					if solidBlock(q) then inst = q; break end
				end
			end
			if not inst then return false end
			if not first then first = inst end
		end
	end
	return true, first
end

local edges = {}           -- { i, j, d, outer, y, closed, by }
for i = 2, NX - 1 do
	for j = 2, NZ - 1 do
		local k = key(i, j)
		if fy[k] then
			for d = 1, 4 do
				local ni, nj = i + DIRS[d][1], j + DIRS[d][2]
				local nk = key(ni, nj)
				if not fy[nk] then
					local y = floorY(i, j)
					local isOuter = outer[nk] == true
					local closed, by = false, nil
					if isOuter or WALL_HOLES then closed, by = closedEdge(i, j, d, y) end
					edges[#edges + 1] = { i = i, j = j, d = d, outer = isOuter, y = y, closed = closed, by = by }
				end
			end
		end
	end
end

-- ZoneGate : debuts de zones
local gateX = {}
local gateBoxes = {}
for _, inst in Tags:GetTagged("ZoneGate") do
	local z = inst:GetAttribute("Zone")
	local cf, sz
	if inst:IsA("Model") then cf, sz = inst:GetBoundingBox() elseif inst:IsA("BasePart") then cf, sz = inst.CFrame, inst.Size end
	if cf then
		if type(z) == "number" then gateX[z] = cf.Position.X end
		gateBoxes[#gateBoxes + 1] = { name = inst.Name, x0 = cf.Position.X - sz.X / 2, x1 = cf.Position.X + sz.X / 2, y0 = cf.Position.Y - sz.Y / 2, y1 = cf.Position.Y + sz.Y / 2, z0 = cf.Position.Z - sz.Z / 2, z1 = cf.Position.Z + sz.Z / 2 }
	end
end
local startX = {}
local missing = {}
for k = 1, 6 do
	if gateX[k] then startX[k] = gateX[k] else startX[k] = ZONE_FALLBACK_X[k]; missing[#missing + 1] = k end
end
if #missing > 0 then note(("[BORDS] ATTENTION : ZoneGate absent ou sans attribut Zone pour la zone %s : limite de repli utilisee."):format(table.concat(missing, ", "))) end
local function zoneOf(x)
	local k = 0
	for n = 1, 6 do if x >= startX[n] then k = n end end
	return k == 0 and "Hub" or ("Zone_" .. k)
end
local ZNAMES = { "Hub", "Zone_1", "Zone_2", "Zone_3", "Zone_4", "Zone_5", "Zone_6" }

-- releve par zone
local stat = {}
for _, n in ZNAMES do stat[n] = { outer = 0, closed = 0, open = 0, hole = 0, by = {} } end
for _, e in edges do
	local zn = zoneOf(cellX(e.i))
	local s = stat[zn]
	if not e.outer then s.hole += 1 end
	if e.outer then
		s.outer += 1
		if e.closed then
			s.closed += 1
			local f = e.by and famName(e.by) or "?"
			s.by[f] = (s.by[f] or 0) + 1
		else
			s.open += 1
		end
	end
end
note(("[BORDS] %d aretes sol/vide (rayons au total %d)."):format(#edges, rays))
for _, n in ZNAMES do
	local s = stat[n]
	if s.outer > 0 or s.hole > 0 then
		local by = {}
		for f, c in s.by do by[#by + 1] = { f = f, c = c } end
		table.sort(by, function(a, b) return a.c > b.c end)
		local bs = {}
		for q = 1, math.min(5, #by) do bs[#bs + 1] = ("%s %d"):format(by[q].f, by[q].c) end
		note(("[BORDS] RELEVE %s : %d aretes de bord (x %d studs) : %d deja fermees (%s), %d OUVERTES ; %d aretes de trous enfermes."):format(n, s.outer, CELL, s.closed, #bs > 0 and table.concat(bs, ", ") or "-", s.open, s.hole))
	end
end

-- ---------------------------------------------------------------- 4. fusion en murs
local groups = {}   -- groups[d][line] = { { t, y } ... }
for d = 1, 4 do groups[d] = {} end
for _, e in edges do
	if (e.outer or WALL_HOLES) and not e.closed then
		local line, t
		if e.d <= 2 then line, t = e.i, e.j else line, t = e.j, e.i end
		local gl = groups[e.d][line]
		if not gl then gl = {}; groups[e.d][line] = gl end
		gl[#gl + 1] = { t = t, y = e.y }
	end
end
local function median(a)
	table.sort(a)
	return a[(#a + 1) // 2]
end
local runs = {}
for d = 1, 4 do
	for line, gl in groups[d] do
		table.sort(gl, function(a, b) return a.t < b.t end)
		local cur
		for _, c in gl do
			if cur and c.t == cur.t1 + 1 and math.abs(c.y - cur.lastY) <= 3 then
				cur.t1 = c.t; cur.lastY = c.y; cur.ys[#cur.ys + 1] = c.y
			else
				cur = { d = d, line = line, t0 = c.t, t1 = c.t, lastY = c.y, ys = { c.y } }
				runs[#runs + 1] = cur
			end
		end
	end
end
local walls = {}
for _, r in runs do
	local ymin = math.huge
	for _, v in r.ys do ymin = math.min(ymin, v) end
	local ymed = median(r.ys)
	local top, bot = ymed + ABOVE, ymin - WALL_BELOW
	local H = top - bot
	local cx, cz, sx, sz
	local along0 = ((r.d <= 2) and GZ0 or GX0) + (r.t0 - 1) * CELL - WALL_THICK / 2
	local along1 = ((r.d <= 2) and GZ0 or GX0) + r.t1 * CELL + WALL_THICK / 2
	local mid, len = (along0 + along1) / 2, along1 - along0
	if r.d == 1 then
		cx = GX0 + r.line * CELL + WALL_THICK / 2; cz = mid; sx = WALL_THICK; sz = len
	elseif r.d == 2 then
		cx = GX0 + (r.line - 1) * CELL - WALL_THICK / 2; cz = mid; sx = WALL_THICK; sz = len
	elseif r.d == 3 then
		cz = GZ0 + r.line * CELL + WALL_THICK / 2; cx = mid; sz = WALL_THICK; sx = len
	else
		cz = GZ0 + (r.line - 1) * CELL - WALL_THICK / 2; cx = mid; sz = WALL_THICK; sx = len
	end
	walls[#walls + 1] = {
		d = r.d, zone = zoneOf(cx), cx = cx, cy = (top + bot) / 2, cz = cz, sx = sx, sy = H, sz = sz,
		x0 = cx - sx / 2, x1 = cx + sx / 2, y0 = bot, y1 = top, z0 = cz - sz / 2, z1 = cz + sz / 2, cells = r.t1 - r.t0 + 1,
	}
end

-- ---------------------------------------------------------------- 5. ce que le jeu utilise : jamais ferme
local points = {}   -- { name, x, y, z }
local function addPoint(inst)
	local p
	if inst:IsA("BasePart") then p = inst.Position
	elseif inst:IsA("Attachment") then p = inst.WorldPosition
	elseif inst:IsA("Model") then p = inst:GetPivot().Position end
	if p then points[#points + 1] = { name = inst:GetFullName(), x = p.X, y = p.Y, z = p.Z } end
end
for _, tg in { "NightPatrol", "TruckSpawn" } do
	for _, inst in Tags:GetTagged(tg) do addPoint(inst) end
end
for _, d in Map:GetDescendants() do
	local n = d.Name
	if n == "GuardSpawn" or n:match("^WitnessPath") or n:match("^GuardPatrol_") then addPoint(d) end
end
local nightWalls = {}
for _, inst in Tags:GetTagged("NightWall") do
	local cf, sz
	if inst:IsA("Model") then cf, sz = inst:GetBoundingBox() elseif inst:IsA("BasePart") then cf, sz = inst.CFrame, inst.Size end
	if cf then nightWalls[#nightWalls + 1] = { name = inst.Name, x0 = cf.Position.X - sz.X / 2, x1 = cf.Position.X + sz.X / 2, y0 = cf.Position.Y - sz.Y / 2, y1 = cf.Position.Y + sz.Y / 2, z0 = cf.Position.Z - sz.Z / 2, z1 = cf.Position.Z + sz.Z / 2 } end
end
local function overlap(a0, a1, b0, b1) return math.min(a1, b1) - math.max(a0, b0) end
local keep, conflicts = {}, {}
for _, w in walls do
	local why
	for _, p in points do
		if p.x > w.x0 - CLEAR and p.x < w.x1 + CLEAR and p.z > w.z0 - CLEAR and p.z < w.z1 + CLEAR and p.y > w.y0 and p.y < w.y1 then
			why = "point " .. p.name; break
		end
	end
	if not why then
		for _, gb in gateBoxes do
			if overlap(w.x0, w.x1, gb.x0, gb.x1) > 1 and overlap(w.y0, w.y1, gb.y0, gb.y1) > 1 and overlap(w.z0, w.z1, gb.z0, gb.z1) > 1 then why = "ZoneGate " .. gb.name; break end
		end
	end
	if not why then
		for _, nb in nightWalls do
			if overlap(w.x0, w.x1, nb.x0, nb.x1) > 1 and overlap(w.y0, w.y1, nb.y0, nb.y1) > 1 and overlap(w.z0, w.z1, nb.z0, nb.z1) > 1 then why = "NightWall " .. nb.name; break end
		end
	end
	if why then
		w.why = why
		conflicts[#conflicts + 1] = w
	else
		keep[#keep + 1] = w
	end
end
table.sort(keep, function(a, b) if a.zone ~= b.zone then return a.zone < b.zone end if a.d ~= b.d then return a.d < b.d end return (a.cx + a.cz) < (b.cx + b.cz) end)

local perZone = {}
for _, n in ZNAMES do perZone[n] = 0 end
for _, w in keep do perZone[w.zone] += 1 end
note(("[BORDS] MURS PREVUS : %d (%d troncons fusionnes, %d refuses car ils touchent un point du jeu)."):format(#keep, #walls, #conflicts))
for _, n in ZNAMES do
	if perZone[n] > 0 then note(("[BORDS]   %s : %d murs"):format(n, perZone[n])) end
end
for q = 1, math.min(MAX_LIST, #keep) do
	local w = keep[q]
	note(("[BORDS]   mur %02d %s %s : centre (%s ; %s ; %s), taille %s x %s x %s, %d cases, y %s a %s"):format(q, w.zone, DNAME[w.d], fmt(w.cx), fmt(w.cy), fmt(w.cz), fmt(w.sx), fmt(w.sy), fmt(w.sz), w.cells, fmt(w.y0), fmt(w.y1)))
end
if #keep > MAX_LIST then note(("[BORDS]   ... %d autres murs non listes."):format(#keep - MAX_LIST)) end
for q, w in conflicts do
	note(("[BORDS] A DECIDER %02d : troncon %s %s centre (%s ; %s ; %s) taille %s x %s x %s ; touche : %s. NON pose."):format(q, w.zone, DNAME[w.d], fmt(w.cx), fmt(w.cy), fmt(w.cz), fmt(w.sx), fmt(w.sy), fmt(w.sz), w.why))
end
if #keep > MAX_WALLS then
	note(("[BORDS] ARRET : %d murs prevus, plus que MAX_WALLS (%d). Grille trop fine ou bord trop decoupe : regarder la liste."):format(#keep, MAX_WALLS))
	return fin()
end

-- trous enfermes
do
	local nh = 0
	local hx0, hx1, hz0, hz1 = math.huge, -math.huge, math.huge, -math.huge
	for _, e in edges do
		if not e.outer then
			nh += 1
			local x, z = cellX(e.i), cellZ(e.j)
			hx0, hx1, hz0, hz1 = math.min(hx0, x), math.max(hx1, x), math.min(hz0, z), math.max(hz1, z)
		end
	end
	if nh > 0 then
		note(("[BORDS] TROUS ENFERMES : %d aretes sol/vide autour de trous (vide qui ne touche pas le dehors), x %s a %s, z %s a %s. %s"):format(nh, fmt(hx0), fmt(hx1), fmt(hz0), fmt(hz1), WALL_HOLES and "Murs poses aussi." or "Releves seulement (WALL_HOLES = false) : a regarder, souvent l'interieur d'un magasin sans sol."))
	end
end

-- couverture : chaque arete ouverte du dehors doit tomber dans un mur prevu ou dans un troncon A DECIDER
do
	local function inBox(w, x, z) return x > w.x0 - 0.01 and x < w.x1 + 0.01 and z > w.z0 - 0.01 and z < w.z1 + 0.01 end
	local nOpen, nCov, nConf = 0, 0, 0
	for _, e in edges do
		if e.outer and not e.closed then
			nOpen += 1
			local x = cellX(e.i) + DIRS[e.d][1] * (CELL / 2 + 1)
			local z = cellZ(e.j) + DIRS[e.d][2] * (CELL / 2 + 1)
			local found = false
			for _, w in keep do if inBox(w, x, z) then found = true; break end end
			if found then nCov += 1 else
				for _, w in conflicts do if inBox(w, x, z) then nConf += 1; found = true; break end end
			end
		end
	end
	note(("[BORDS] COUVERTURE : %d aretes ouvertes, %d couvertes par un mur, %d dans un troncon A DECIDER, %d non couvertes."):format(nOpen, nCov, nConf, nOpen - nCov - nConf))
end
note("[BORDS] Z-FIGHTING : 0 (Transparency 1, aucune surface rendue ; les murs de deux directions se croisent seulement aux angles).")

if DRY_RUN then
	note("[BORDS] DRY_RUN : fin, rien n'a ete ecrit. Mettre DRY_RUN = false pour poser les murs.")
	_G.BOUNDS_PLAN = keep
	return fin()
end

-- ---------------------------------------------------------------- 6. ecriture
local okRec, rec = pcall(function() return CS:TryBeginRecording("MAP-021 murs invisibles") end)
if not okRec then rec = nil end
local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local bname = os.date("%Y-%m-%d") .. "_bounds_invisible"
local bk = bname
local n = 1
while mb:FindFirstChild(bk) do n += 1; bk = bname .. "_" .. n end
local backup = Instance.new("Folder")
backup.Name = bk
backup:SetAttribute("Note", "MAP-021 : copie de Workspace/Map/Bounds_Invisible avant relance (vide si le dossier n'existait pas)")
if oldFolder then
	local c = oldFolder:Clone()
	c.Name = FOLDER .. "_avant"
	c.Parent = backup
end
backup.Parent = mb
note(("[BORDS] SAUVEGARDE : ServerStorage/MapBackups/%s (%s)."):format(bk, oldFolder and ("ancien dossier copie, " .. #oldFolder:GetDescendants() .. " descendants") or "aucun dossier avant"))
if oldFolder then oldFolder:Destroy() end

local root = Instance.new("Folder")
root.Name = FOLDER
local zf = {}
local built = 0
for q, w in keep do
	local f = zf[w.zone]
	if not f then f = Instance.new("Folder"); f.Name = w.zone; f.Parent = root; zf[w.zone] = f end
	local p = Instance.new("Part")
	p.Name = ("Bnd_%s_%s_%02d"):format(w.zone, DNAME[w.d], q)
	p.Anchored = true
	p.CanCollide = true
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Transparency = 1
	p.Material = Enum.Material.SmoothPlastic
	p.Color = Color3.fromRGB(255, 60, 60)
	p.Locked = true
	p.Size = Vector3.new(w.sx, w.sy, w.sz)
	p.CFrame = CFrame.new(w.cx, w.cy, w.cz)
	p.Parent = f
	built += 1
end
root.Parent = Map
if rec then pcall(function() CS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end) end

-- controle final : proprietes, pas de tag, pas de script, pas de Highlight
local bad, nTag, nScript, nHl = 0, 0, 0, 0
for _, d in root:GetDescendants() do
	if d:IsA("BasePart") then
		if not (d.Anchored and d.CanCollide and d.Transparency == 1 and not d.CanQuery and not d.CanTouch and not d.CastShadow) then bad += 1 end
		if #Tags:GetTags(d) > 0 then nTag += 1 end
	end
	if d:IsA("BaseScript") then nScript += 1 end
	if d:IsA("Highlight") then nHl += 1 end
end
note(("[BORDS] ECRIT : %d murs dans Workspace/Map/%s (%d dossiers de zone) ; proprietes fausses %d, tags %d, scripts %d, Highlight %d."):format(built, FOLDER, #root:GetChildren(), bad, nTag, nScript, nHl))

_G.BOUNDS_VISIBLE = function(on)
	local f = Map:FindFirstChild(FOLDER)
	if not f then return 0 end
	local c = 0
	for _, d in f:GetDescendants() do
		if d:IsA("BasePart") then d.Transparency = on and 0.5 or 1; c += 1 end
	end
	return c
end
note("[BORDS] _G.BOUNDS_VISIBLE(true) rend les murs visibles (0,5) pour une capture ; _G.BOUNDS_VISIBLE(false) les remet a 1. Verifier ensuite : aucun mur a Transparency 0,5.")
return fin()
