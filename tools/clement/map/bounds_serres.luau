--!nocheck
-- MAP-036 suite plan v2 (13/12) : MURS INVISIBLES SERRES sur la nouvelle emprise. Remplace bounds_invisible.luau POUR LE COULOIR (zones 1 a 6) ; le Hub n'est pas touche.
-- Demande de Clement : « refaire aussi les murs invisibles ». bounds_invisible.luau suivait le bord du SOL qui existe encore (sols de fond non retrecis) : murs a |z| 183 a 255, bien plus loin
-- que le dos des magasins (|z| ~ 159). Ici, rien n'est devine sur le sol : les murs viennent de la GEOMETRIE du couloir, mesuree au lancement (jamais de coordonnee en dur) :
--   1. FLANCS (un mur Nord, un mur Sud par zone) : face interieure a GAP studs derriere le point le plus profond des pieces solides des magasins de la zone (Bounds et pieces CanCollide du
--      modele NPCStore, donc Collision_Coque des navires), epaisseur WALL_THICK. Le mur ferme tout ce qui est derriere les facades : ruelles, dos des immeubles, sols de fond. Rien du jeu n'est derriere.
--   2. BOUTS : mur de fin derriere Collision_Fin (x de fin du couloir), sur toute la largeur. Le debut est le mur est du hub (solide, x 28,75) : les flancs de la zone 1 partent de GATE1 - 8,
--      ils recouvrent le mur du hub sans trou. Entre deux zones, les flancs se recouvrent de WALL_THICK : aucune fente.
--   3. HAUTEUR (« au-dessus des toits atteignables ») : du sol le plus bas du troncon - WALL_BELOW jusqu'au point le plus haut de toute piece solide de la zone entre la chaussee et le mur + saut du jeu
--      (lu dans StarterPlayer) + MARGIN. Un joueur monte sur un toit bas ou un balcon : il ne peut pas passer par-dessus.
--   4. LimitesInvisibles : les anciens murs du couloir (Mur_N#, Mur_S#, Mur_Est, centre en x >= debut de la zone 1) sont rangees dans la sauvegarde et retirees si REMPLACER_LIMITES = true : ils
--      doublent les murs d'ici et fixent des |z| de 165 a 255. NE SONT PAS touches : Mur_Ouest, Mur_N1, Mur_S1 (hub), Marche_*, Sol_AntiChute_* (sols anti-chute).
-- Un mur qui toucherait un point du jeu (NightPatrol, TruckSpawn, GuardSpawn, GuardPatrol_*, WitnessPath_*) a CLEAR studs ou moins n'est PAS pose et est liste « A DECIDER ».
-- DRY_RUN = true par defaut : mesures et murs prevus, rien n'est ecrit. Garde DEV, Edit seulement. Sauvegarde ServerStorage/MapBackups/<date>_bounds_serres. Seul dossier ecrit : Map/Bounds_Invisible
-- (dossiers Zone_1 a Zone_6 refaits ; Hub garde) et, si REMPLACER_LIMITES, les pieces citees de Map/LimitesInvisibles. Aucun tag, aucun script, aucun Highlight.
-- A lancer APRES map036_zone_compresser.luau (toutes les zones) et map036_pnj_recaler.luau : il lit les positions de portes et de magasins telles qu'elles sont.
local DRY_RUN = true
local REMPLACER_LIMITES = true

local DEV_PLACE_ID = 131580149465482
local FOLDER = "Bounds_Invisible"
local ZB = 64              -- bord de la chaussee
local GAP = 2              -- studs entre le point le plus profond des magasins et la face interieure du mur
local WALL_THICK = 6       -- 140 studs/s au plus = 2,3 par image : 6 ne se traverse pas
local WALL_BELOW = 20
local MARGIN = 18          -- ajoute au saut (un joueur debout sur un banc, une caisse, projete)
local CLEAR = 4
local SAMPLE = 8           -- pas des rayons vers le bas le long d'un mur (sol le plus bas)
local SCAN_TOP = 300
local TOP_CAP = 450
local HUB_OVERLAP = 8      -- les flancs de la zone 1 partent a GATE1 - HUB_OVERLAP (dans le mur du hub)

local RunService = game:GetService("RunService")
local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
local Tags = game:GetService("CollectionService")

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function fmt(n) return string.format("%.1f", n) end

if game.PlaceId ~= DEV_PLACE_ID then note(("[SERRES] ARRET : ce n'est pas le DEV (PlaceId %d), rien n'a ete touche."):format(game.PlaceId)); return fin() end
if RunService:IsRunning() then note("[SERRES] ARRET : Play en cours. Le script ne tourne qu'en Edit."); return fin() end
local Map = workspace:FindFirstChild("Map")
if not Map then note("[SERRES] ARRET : Workspace/Map absent."); return fin() end
note(("[SERRES] %s ; GAP %d, epaisseur %d, marge %d."):format(DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRITURE", GAP, WALL_THICK, MARGIN))

-- ---------------------------------------------------------------- 0. saut du jeu
local SP = game:GetService("StarterPlayer")
local g = workspace.Gravity
local jump = SP.CharacterUseJumpPower and (SP.CharacterJumpPower * SP.CharacterJumpPower / (2 * g)) or SP.CharacterJumpHeight
local ABOVE = math.ceil(jump + MARGIN)
note(("[SERRES] HAUTEUR : saut %s + marge %d = %d studs au-dessus du point le plus haut de la zone, %d sous le sol le plus bas."):format(fmt(jump), MARGIN, ABOVE, WALL_BELOW))

local function aabb(p)
	local c, s = p.CFrame, p.Size
	local r, u, l = c.RightVector, c.UpVector, c.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	local q = c.Position
	return q.X - hx, q.X + hx, q.Y - hy, q.Y + hy, q.Z - hz, q.Z + hz
end
local oldFolder = Map:FindFirstChild(FOLDER)
local function excluded(d)
	local p = d
	while p and p ~= Map do
		if p == oldFolder or p.Name == "Skyline" or p.Name == "Hub" or p.Name == "Entry" or p.Name == "LimitesInvisibles" then return true end
		p = p.Parent
	end
	return false
end

-- ---------------------------------------------------------------- 1. portes de zone, fin du couloir
local gateX = {}
for _, inst in Tags:GetTagged("ZoneGate") do
	local z = inst:GetAttribute("Zone")
	if type(z) == "number" and inst:IsDescendantOf(workspace) then
		local cf
		if inst:IsA("Model") then cf = inst:GetBoundingBox() elseif inst:IsA("BasePart") then cf = inst.CFrame end
		if cf then
			if gateX[z] and math.abs(gateX[z] - cf.Position.X) > 3 then note(("[SERRES] ATTENTION : deux ZoneGate de la zone %d a des x differents (%s et %s) : le dernier lu est garde."):format(z, fmt(gateX[z]), fmt(cf.Position.X))) end
			gateX[z] = cf.Position.X
		end
	end
end
for k = 1, 6 do if not gateX[k] then note(("[SERRES] ARRET : ZoneGate de la zone %d absente ou sans attribut Zone."):format(k)); return fin() end end
local xFin
do
	local z6 = Map:FindFirstChild("Zone_6")
	local cf = z6 and z6:FindFirstChild("Collision_Fin", true)
	if cf and cf:IsA("BasePart") then local _, x1 = aabb(cf); xFin = x1 end
end
if not xFin then xFin = gateX[6] + 250; note(("[SERRES] ATTENTION : Collision_Fin absent, fin supposee a x %s."):format(fmt(xFin))) end
local gl = {}
for k = 1, 6 do gl[#gl + 1] = ("%d : %s"):format(k, fmt(gateX[k])) end
note(("[SERRES] PORTES de zone (x) %s ; fin du couloir x %s."):format(table.concat(gl, " ; "), fmt(xFin)))

-- ---------------------------------------------------------------- 2. profondeur des magasins, par zone et par cote
local stores = {}
for _, m in Tags:GetTagged("NPCStore") do if m:IsDescendantOf(Map) then stores[#stores + 1] = m end end
table.sort(stores, function(a, b) return a:GetFullName() < b:GetFullName() end)
local zoneOfX = function(x) local k = 0; for n = 1, 6 do if x >= gateX[n] then k = n end end return math.max(k, 1) end
local back = {}  -- back[k] = { N = z max (>0), S = |z| max }
for k = 1, 6 do back[k] = { N = 0, S = 0, nN = 0, nS = 0 } end
for _, m in stores do
	local b = m:FindFirstChild("Bounds")
	local k = tonumber(m:GetAttribute("Zone")) or (b and zoneOfX(b.Position.X)) or 1
	if b and b:IsA("BasePart") and back[k] then
		local side = b.Position.Z >= 0 and "N" or "S"
		local deep = 0
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") and d.CanCollide and d.Size.Magnitude < 3000 then
				local _, _, _, _, z0, z1 = aabb(d)
				deep = math.max(deep, side == "N" and z1 or -z0)
			end
		end
		local _, _, _, _, bz0, bz1 = aabb(b)
		deep = math.max(deep, side == "N" and bz1 or -bz0)
		back[k][side] = math.max(back[k][side], deep)
		back[k]["n" .. side] += 1
		note(("[SERRES]   magasin %-26s zone %d cote %s : point le plus profond |z| = %s (Bounds jusqu'a %s)"):format(m.Name, k, side, fmt(deep), fmt(side == "N" and bz1 or -bz0)))
	end
end
for k = 1, 6 do
	if back[k].nN == 0 then back[k].N = back[k].S end
	if back[k].nS == 0 then back[k].S = back[k].N end
	if back[k].N == 0 then back[k].N = 160; back[k].S = 160; note(("[SERRES] ATTENTION : zone %d sans magasin mesure, profondeur de repli 160."):format(k)) end
end

-- ---------------------------------------------------------------- 3. hauteur : point le plus haut de chaque zone (pieces solides entre la chaussee et le mur)
local include = {}
for _, c in Map:GetChildren() do if not excluded(c) then include[#include + 1] = c end end
local topY, lowRoofs = {}, {}
for k = 1, 6 do topY[k] = 0 end
local nScan = 0
for _, c in include do
	for _, d in c:GetDescendants() do
		if d:IsA("BasePart") and d.CanCollide and d.Size.Magnitude < 3000 and not excluded(d) then
			local x0, x1, _, y1, z0, z1 = aabb(d)
			local cx = (x0 + x1) / 2
			if cx >= gateX[1] - HUB_OVERLAP and cx <= xFin then
				local k = zoneOfX(cx)
				local zc = (z0 + z1) / 2
				local lim = (zc >= 0 and back[k].N or back[k].S) + GAP + WALL_THICK
				local az0 = (z0 <= 0 and z1 >= 0) and 0 or math.min(math.abs(z0), math.abs(z1))
				local az1 = math.max(math.abs(z0), math.abs(z1))
				if az1 > ZB - 4 and az0 < lim then
					nScan += 1
					if y1 > topY[k] then topY[k] = y1 end
					if y1 > 2 and y1 < 30 and d.Size.X > 3 and d.Size.Z > 3 and #lowRoofs < 12 and math.abs((z0 + z1) / 2) > ZB then
						lowRoofs[#lowRoofs + 1] = ("%s (zone %d, haut %s, |z| %s)"):format((d:GetFullName():gsub("^Workspace%.Map%.", "")), k, fmt(y1), fmt(math.abs((z0 + z1) / 2)))
					end
				end
			end
		end
	end
end
note(("[SERRES] HAUTEUR mesuree sur %d pieces solides : point le plus haut par zone %s."):format(nScan, (function() local t = {} for k = 1, 6 do t[#t + 1] = ("%d : %s"):format(k, fmt(topY[k])) end return table.concat(t, " ; ") end)()))
if #lowRoofs > 0 then note("[SERRES]   toits ou terrasses bas atteignables (information, les murs les depassent de toute facon) : " .. table.concat(lowRoofs, " ; ")) end

-- ---------------------------------------------------------------- 4. sol le plus bas le long d'un mur
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Include
rp.FilterDescendantsInstances = include
rp.RespectCanCollide = true
rp.IgnoreWater = true
local function lowestGround(x0, x1, z)
	local low = math.huge
	local n = math.max(1, math.floor((x1 - x0) / SAMPLE))
	for i = 0, n do
		local x = x0 + (x1 - x0) * i / n
		local h = workspace:Raycast(Vector3.new(x, SCAN_TOP, z), Vector3.new(0, -SCAN_TOP - 120, 0), rp)
		if h then low = math.min(low, h.Position.Y) end
	end
	if low == math.huge then return nil end
	return low
end

-- ---------------------------------------------------------------- 5. les murs
local walls = {}
local function addWall(zoneName, name, cx, cy, cz, sx, sy, sz)
	walls[#walls + 1] = { zone = zoneName, name = name, cx = cx, cy = cy, cz = cz, sx = sx, sy = sy, sz = sz,
		x0 = cx - sx / 2, x1 = cx + sx / 2, y0 = cy - sy / 2, y1 = cy + sy / 2, z0 = cz - sz / 2, z1 = cz + sz / 2 }
end
local maxN, maxS = 0, 0
for k = 1, 6 do
	local xa = (k == 1) and (gateX[1] - HUB_OVERLAP) or gateX[k]
	local xb = (k == 6) and (xFin + WALL_THICK) or gateX[k + 1]
	if k < 6 then xb += WALL_THICK / 2 end
	if k > 1 then xa -= WALL_THICK / 2 end
	for _, side in { "N", "S" } do
		local dist = back[k][side] + GAP + WALL_THICK / 2
		local cz = side == "N" and dist or -dist
		local low = lowestGround(xa, xb, cz) or -2
		local bot = low - WALL_BELOW
		local top = math.min(topY[k] + ABOVE, TOP_CAP)
		if topY[k] == 0 then top = ABOVE + 40 end
		addWall(("Zone_%d"):format(k), ("Bnd_Zone_%d_%s"):format(k, side), (xa + xb) / 2, (top + bot) / 2, cz, xb - xa, top - bot, WALL_THICK)
		note(("[SERRES]   zone %d cote %s : x %s a %s, face interieure |z| %s, sol le plus bas %s, haut %s"):format(k, side, fmt(xa), fmt(xb), fmt(back[k][side] + GAP), fmt(low), fmt(top)))
	end
	maxN, maxS = math.max(maxN, back[k].N), math.max(maxS, back[k].S)
end
do -- mur de fin
	local zA, zB = -(back[6].S + GAP + WALL_THICK), back[6].N + GAP + WALL_THICK
	local low = lowestGround(xFin, xFin + WALL_THICK, 0) or -2
	local bot = low - WALL_BELOW
	local top = math.min(topY[6] + ABOVE, TOP_CAP)
	if topY[6] == 0 then top = ABOVE + 40 end
	addWall("Zone_6", "Bnd_Fin", xFin + WALL_THICK / 2, (top + bot) / 2, (zA + zB) / 2, WALL_THICK, top - bot, zB - zA)
	note(("[SERRES]   fin : x %s a %s, z %s a %s"):format(fmt(xFin), fmt(xFin + WALL_THICK), fmt(zA), fmt(zB)))
end

-- ---------------------------------------------------------------- 6. points du jeu : jamais un mur dessus
local points = {}
local function addPoint(inst)
	local p
	if inst:IsA("BasePart") then p = inst.Position elseif inst:IsA("Attachment") then p = inst.WorldPosition elseif inst:IsA("Model") then p = inst:GetPivot().Position end
	if p then points[#points + 1] = { name = inst:GetFullName(), x = p.X, y = p.Y, z = p.Z } end
end
for _, tg in { "NightPatrol", "TruckSpawn", "FortuneVaultSpawn" } do for _, inst in Tags:GetTagged(tg) do addPoint(inst) end end
for _, d in Map:GetDescendants() do
	local n = d.Name
	if n == "GuardSpawn" or n:match("^WitnessPath") or n:match("^GuardPatrol_") then addPoint(d) end
end
local keep, conflicts = {}, {}
for _, w in walls do
	local why
	for _, p in points do
		if p.x > w.x0 - CLEAR and p.x < w.x1 + CLEAR and p.z > w.z0 - CLEAR and p.z < w.z1 + CLEAR and p.y > w.y0 and p.y < w.y1 then why = "point " .. p.name; break end
	end
	if why then w.why = why; conflicts[#conflicts + 1] = w else keep[#keep + 1] = w end
end
note(("[SERRES] MURS PREVUS : %d (%d refuses : ils touchent un point du jeu, a decider)."):format(#keep, #conflicts))
for q, w in conflicts do note(("[SERRES] A DECIDER %02d : %s centre (%s ; %s ; %s) touche %s. NON pose."):format(q, w.name, fmt(w.cx), fmt(w.cy), fmt(w.cz), w.why)) end

-- ---------------------------------------------------------------- 7. controle de couverture : le long de chaque flanc, un rayon horizontal de la chaussee vers le mur touche bien le mur prevu
do -- continuite : sur chaque cote, les flancs se recouvrent ; le premier part dans le mur du hub, le dernier rejoint le mur de fin ; le mur de fin couvre toute la largeur
	local trous = 0
	for _, side in { "N", "S" } do
		local list = {}
		for _, q in keep do if q.name:match("_" .. side .. "$") then list[#list + 1] = q end end
		table.sort(list, function(a, b) return a.x0 < b.x0 end)
		for i = 2, #list do if list[i].x0 > list[i - 1].x1 - 1 then trous += 1; note(("[SERRES] ! fente entre %s et %s : x %s a %s"):format(list[i - 1].name, list[i].name, fmt(list[i - 1].x1), fmt(list[i].x0))) end end
		if #list < 6 then trous += 1; note(("[SERRES] ! cote %s : %d flancs seulement (6 attendus, un est a decider)"):format(side, #list)) end
		if #list > 0 and list[#list].x1 < xFin + WALL_THICK - 0.1 then trous += 1; note("[SERRES] ! cote " .. side .. " : le dernier flanc s'arrete avant le mur de fin") end
	end
	local fin_ = nil
	for _, q in keep do if q.name == "Bnd_Fin" then fin_ = q end end
	if not fin_ then trous += 1; note("[SERRES] ! mur de fin absent")
	elseif fin_.z0 > -(maxS + GAP) or fin_.z1 < (maxN + GAP) then trous += 1; note("[SERRES] ! le mur de fin ne couvre pas toute la largeur") end
	note(("[SERRES] COUVERTURE : %d fente(s) ou manque. Recouvrement entre zones %d studs ; la zone 1 recouvre le mur du hub de %d studs ; mur de fin de z %s a %s."):format(trous, WALL_THICK, HUB_OVERLAP, fmt(-(maxS + GAP + WALL_THICK)), fmt(maxN + GAP + WALL_THICK)))
end

-- ---------------------------------------------------------------- 8. anciens murs de LimitesInvisibles du couloir
local lim = Map:FindFirstChild("LimitesInvisibles")
local oldWalls = {}
if lim then
	for _, w in lim:GetChildren() do
		if w:IsA("BasePart") and (w.Name:match("^Mur_[NS]%d+$") or w.Name == "Mur_Est") and w.Position.X >= gateX[1] - 1 then oldWalls[#oldWalls + 1] = w end
	end
	for _, w in oldWalls do note(("[SERRES] ANCIEN MUR %s : centre (%s ; %s ; %s), taille %s x %s x %s : %s"):format(w.Name, fmt(w.Position.X), fmt(w.Position.Y), fmt(w.Position.Z), fmt(w.Size.X), fmt(w.Size.Y), fmt(w.Size.Z), REMPLACER_LIMITES and "sera range puis retire" or "laisse")) end
	local gardes = {}
	for _, w in lim:GetChildren() do
		if w:IsA("BasePart") and not table.find(oldWalls, w) then gardes[#gardes + 1] = w.Name end
	end
	note("[SERRES] LimitesInvisibles gardes : " .. (#gardes > 0 and table.concat(gardes, ", ") or "aucun"))
end

if DRY_RUN then
	note("[SERRES] DRY_RUN : fin, rien n'a ete ecrit. Mettre DRY_RUN = false pour poser les murs.")
	_G.SERRES_PLAN = keep
	return fin()
end

-- ---------------------------------------------------------------- 9. ecriture
local rec = CS:TryBeginRecording("MAP036 murs invisibles serres")
local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local bname = os.date("%Y-%m-%d") .. "_bounds_serres"
local bk, n = bname, 1
while mb:FindFirstChild(bk) do n += 1; bk = bname .. "_" .. n end
local backup = Instance.new("Folder")
backup.Name = bk
backup:SetAttribute("Note", "MAP-036 suite : Bounds_Invisible avant (dossiers Zone_n) et pieces retirees de LimitesInvisibles")
if oldFolder then local c = oldFolder:Clone(); c.Name = FOLDER .. "_avant"; c.Parent = backup end
if lim and REMPLACER_LIMITES then
	local lf = Instance.new("Folder"); lf.Name = "LimitesInvisibles_retirees"; lf.Parent = backup
	for _, w in oldWalls do local c = w:Clone(); c.Parent = lf end
end
backup.Parent = mb
note(("[SERRES] SAUVEGARDE : ServerStorage/MapBackups/%s"):format(bk))

local root = oldFolder
if not root then root = Instance.new("Folder"); root.Name = FOLDER; root.Parent = Map end
for k = 1, 6 do local f = root:FindFirstChild("Zone_" .. k); if f then f:Destroy() end end
local zf, built = {}, 0
for q, w in keep do
	local f = zf[w.zone]
	if not f then f = Instance.new("Folder"); f.Name = w.zone; f.Parent = root; zf[w.zone] = f end
	local p = Instance.new("Part")
	p.Name = w.name
	p.Anchored = true; p.CanCollide = true; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
	p.Transparency = 1; p.Material = Enum.Material.SmoothPlastic; p.Color = Color3.fromRGB(255, 60, 60); p.Locked = true
	p.Size = Vector3.new(w.sx, w.sy, w.sz)
	p.CFrame = CFrame.new(w.cx, w.cy, w.cz)
	p.Parent = f
	built += 1
end
local removed = 0
if lim and REMPLACER_LIMITES then for _, w in oldWalls do w:Destroy(); removed += 1 end end
if rec then pcall(function() CS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end) end

local bad, nTag, nScript, nHl = 0, 0, 0, 0
for _, d in root:GetDescendants() do
	if d:IsA("BasePart") then
		if not (d.Anchored and d.CanCollide and d.Transparency == 1 and not d.CanQuery and not d.CanTouch and not d.CastShadow) then bad += 1 end
		if #Tags:GetTags(d) > 0 then nTag += 1 end
	end
	if d:IsA("BaseScript") then nScript += 1 end
	if d:IsA("Highlight") then nHl += 1 end
end
note(("[SERRES] ECRIT : %d murs dans Map/%s (Zone_1 a Zone_6 refaits, Hub garde), %d anciens murs de LimitesInvisibles retires ; proprietes fausses %d, tags %d, scripts %d, Highlight %d."):format(built, FOLDER, removed, bad, nTag, nScript, nHl))
_G.BOUNDS_VISIBLE = function(on)
	local f = Map:FindFirstChild(FOLDER)
	if not f then return 0 end
	local c = 0
	for _, d in f:GetDescendants() do if d:IsA("BasePart") then d.Transparency = on and 0.5 or 1; c += 1 end end
	return c
end
note("[SERRES] _G.BOUNDS_VISIBLE(true) rend les murs visibles pour une capture ; _G.BOUNDS_VISIBLE(false) les remet a 1 (verifier : aucun mur a 0,5 ensuite).")
return fin()
