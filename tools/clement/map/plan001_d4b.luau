--!nocheck
-- PLAN-001, point D4b (suite de D4), version 2 (14/12 apres l'essai rate du lot 10) : classements de la semaine (Money/s This Week, Steals This Week), hub.
--   Corrections de la v1 : (1) les decors du jardin ont CanQuery = false : les requetes spatiales et les rayons de Studio ne les voient pas. Ils sont maintenant
--   trouves en PARCOURANT leurs pieces (Map/Hub/Garden/Decor/*/ENV_*) et en testant les boites (CFrame + Size) : rayon contre boite orientee de chaque piece,
--   boite contre boite pour « touche » et « volume libre ». Les rayons de Studio ne servent plus que pour le sol et le reste du hub. (2) Les statues sont
--   REDUITES (ScaleTo, STATUE_SCALE) avant d'etre posees au sol, pour rester plus petites que le panneau et garder l'etiquette entiere dans le cadre.
--   1. Les 2 statues du n 1 (ENV_Hub_LeaderboardStatue, Stat = WeeklyIncome / WeeklySteals) quittent le haut du mur ouest (y 39, x -281), sont reduites a
--      STATUE_SCALE et posees AU SOL a cote de leur panneau (meme x que lui, GAP_STATUE studs de vide apres le toit, cote exterieur), tournees comme lui (+x).
--   2. Les decors du jardin (ENV_Nature_Tree / Bush / Flower / Mushroom) qui TOUCHENT un panneau ou une statue (1 stud), sont dans les CLEAR_DEPTH studs libres
--      devant l'ecran / l'etiquette, ou arretent un rayon de la place du joueur, sont DEPLACES (premiere place libre sur des anneaux de 6 a 48 studs, de
--      preference le long de la berme, meme jardin, sol a 3 studs pres) ; faute de place, RETIRES (clone sauvegarde ; jamais un decor tague).
--      Rochers, barrieres, lampadaires, bancs : jamais deplaces, signales par « ! ».
--   Rayons : 5 x 3 places du joueur (x -245 a -200, +-14 en z autour du panneau, yeux a 4 studs) vers 63 points de l'ecran de chaque panneau et vers 21 points
--   de l'etiquette + tete et torse de chaque statue. Le DRY_RUN simule l'apres : decors deplaces exclus, destinations testees contre chaque rayon.
-- Garde : DEV (place 131580149465482) ou LAB (univers 10779757060), Edit seulement, jamais PROD. DRY_RUN = true : mesure et liste, AUCUNE ecriture.
-- Ecriture : DRY_RUN = false. Sauvegarde ServerStorage/MapBackups/2026-12-14_PLAN001_D4b (ObjectValue « Rec » = ancien pivot (et echelle, pour les statues) de
--   chaque statue et de chaque decor deplace ; clones sans tags des decors retires). Repere Map.Plan001_D4b : un second passage est refuse.
-- Retour : MODE = "RESTAURER" (statues remises a leur echelle et a leur place, decors remis, decors retires rendus ; sauvegarde renommee « ..._restaure »).
-- Ne touche JAMAIS : Lighting, scripts, src, les 4 dossiers d'Ironix, Map/Bounds_Invisible, Map/LimitesInvisibles, les 4 classements, rochers, barrieres...
--   (les tags des statues et des decors deplaces restent ; un decor tague n'est jamais retire). Aucun Highlight, aucun script ajoute.
-- ATTENTION Cantin : LeaderboardStatueService remet l'avatar du n 1 a Config/WeeklyLeaderboard.Statue.Height (18 studs) quel que soit l'echelle du modele :
--   a ramener a 18 x STATUE_SCALE (liaison, voir MAP-036). Apres l'ecriture (executant) : ContractChecker en Edit, save_place, journal, captures.
local DRY_RUN = true
local MODE = "APPLIQUER" -- ou "RESTAURER"
local DATE_BK = "2026-12-14"
local POINT = "D4b"
local DEV_PLACE_ID = 131580149465482
local LAB_UNIVERSE_ID = 10779757060

local STATS = { WeeklyIncome = true, WeeklySteals = true }
-- statues
local STATUE_SCALE = 0.55 -- echelle ABSOLUE du modele (1 = taille d'origine : socle + avatar = 27 studs ; 0,55 : environ 15 studs, moins de la moitie du panneau)
local GAP_STATUE = 3 -- studs de vide entre le bord du panneau (toit compris) et le socle
local STATUE_DX = { 0, 1.5, -1.5, 3, -3, 4.5, 6, 7.5, 9, 10.5, 12, 13.5 } -- decalages essayes en x (+ = vers le hub) ; le plus petit d'abord
local STATUE_DZ = { 0, 2, 4, 6, 8, 10, 12 } -- decalages essayes vers l'exterieur en z
local SOL_MAX = 4.5 -- le sol sous le socle doit etre plus bas que ca
local FOOT_TOL = 0.8 -- ecart de sol tolere sous les coins du socle (et sous un decor deplace : 1,0)
-- libre devant
local CLEAR_DEPTH = 8 -- profondeur du volume qui doit rester libre devant l'ecran / l'etiquette
local TOUCH_MARGIN = 1.0 -- un decor a moins de 1 stud d'une piece du panneau ou de la statue « touche »
-- rayons
local VIEW_X = { -245, -235, -225, -215, -200 }
local VIEW_DZ = { -14, 0, 14 }
local EYE = 4
local NU, NV = 9, 7 -- points sur l'ecran d'un panneau
local NU2, NV2 = 7, 3 -- points sur l'etiquette d'une statue
-- decors deplacables
local MOBILES = { "ENV_Nature_Tree", "ENV_Nature_Bush", "ENV_Nature_Flower", "ENV_Nature_Mushroom" }
local SI_PAS_DE_PLACE = "RETIRER" -- ou "GARDER" (le decor reste, signale par « ! »)
local DEST_RINGS = { 6, 9, 12, 16, 20, 26, 32, 40, 48 }
local DEST_ANGLES = 24
local DEST_DY_MAX = 3
local REGION = { x0 = -330, x1 = -150, z0 = -150, z1 = 150 } -- decors du jardin pris en compte (pivot dans cette zone)

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local Tags = game:GetService("CollectionService")
local SSv = game:GetService("ServerStorage")
local CHS = game:GetService("ChangeHistoryService")

if game.PlaceId ~= DEV_PLACE_ID and game.GameId ~= LAB_UNIVERSE_ID then note("[D4b] ARRET : ni le DEV ni le LAB, rien touche."); return fin() end
if game:GetService("RunService"):IsRunning() then note("[D4b] ARRET : Play en cours, Edit seulement."); return fin() end
local MAP = workspace:FindFirstChild("Map")
if not MAP then note("[D4b] ARRET : Workspace.Map absent."); return fin() end
local HUB = MAP:FindFirstChild("Hub")
local ZONES = HUB and HUB:FindFirstChild("Zones")
local GARDEN = HUB and HUB:FindFirstChild("Garden")
local DECOR = GARDEN and GARDEN:FindFirstChild("Decor")
local GRASS = DECOR and DECOR:FindFirstChild("Grass")
if not (ZONES and GARDEN and DECOR) then note("[D4b] ARRET : Map/Hub/Zones ou Map/Hub/Garden/Decor absent."); return fin() end
local WRITE = (not DRY_RUN) and MODE == "APPLIQUER"
note(("[D4b] %s : %s"):format(MODE, MODE == "RESTAURER" and "RESTAURATION" or (WRITE and "ECRITURE" or "DRY_RUN (rien n'est ecrit)")))

-- ---------------------------------------------------------------- sauvegardes (meme mecanique que plan001_corrections.luau)
local MB = SSv:FindFirstChild("MapBackups")
local BK_NAME = DATE_BK .. "_PLAN001_" .. POINT
local function bkGet() return MB and MB:FindFirstChild(BK_NAME) end
local function bkCreate()
	if not MB then MB = Instance.new("Folder"); MB.Name = "MapBackups"; MB.Parent = SSv end
	local f = Instance.new("Folder"); f.Name = BK_NAME; f.Parent = MB
	return f
end
local function stripTags(root)
	local list = { root }
	for _, d in ipairs(root:GetDescendants()) do list[#list + 1] = d end
	for _, d in ipairs(list) do
		local t = Tags:GetTags(d)
		if #t > 0 then
			d:SetAttribute("Plan001_Tags", table.concat(t, ","))
			for _, tg in ipairs(t) do Tags:RemoveTag(d, tg) end
		end
	end
end
local function retag(root)
	local list = { root }
	for _, d in ipairs(root:GetDescendants()) do list[#list + 1] = d end
	for _, d in ipairs(list) do
		local t = d:GetAttribute("Plan001_Tags")
		if t then
			for tg in t:gmatch("[^,]+") do Tags:AddTag(d, tg) end
			d:SetAttribute("Plan001_Tags", nil)
		end
	end
end
local function recPivot(bk, inst, withScale)
	local rec = Instance.new("ObjectValue")
	rec.Name = "Rec"
	rec.Value = inst
	rec:SetAttribute("Kind", "MPIVOT")
	rec:SetAttribute("CF", inst:GetPivot())
	if withScale then rec:SetAttribute("Scale", inst:GetScale()) end
	rec.Parent = bk
end
local function recClone(bk, inst)
	local c = inst:Clone()
	stripTags(c)
	local pr = Instance.new("ObjectValue"); pr.Name = "__Parent"; pr.Value = inst.Parent; pr.Parent = c
	c.Parent = bk
end

if MODE == "RESTAURER" then
	local bk = bkGet()
	if not bk then note(("[D4b] pas de sauvegarde %s : rien a restaurer."):format(BK_NAME)); return fin() end
	if DRY_RUN then
		note(("[D4b] DRY_RUN restauration : sauvegarde %s presente (%d entrees). DRY_RUN = false pour restaurer."):format(BK_NAME, #bk:GetChildren()))
		return fin()
	end
	CHS:SetWaypoint("D4b restaurer debut")
	local nRec, nClone, nLost = 0, 0, 0
	for _, rec in ipairs(bk:GetChildren()) do
		if rec:IsA("ObjectValue") and rec.Name == "Rec" then
			local t = rec.Value
			if t then
				local sc = rec:GetAttribute("Scale")
				if sc then t:ScaleTo(sc) end
				t:PivotTo(rec:GetAttribute("CF"))
				nRec += 1
			else nLost += 1 end
		else
			local pr = rec:FindFirstChild("__Parent")
			if pr and pr.Value then
				local parent = pr.Value
				pr:Destroy()
				retag(rec)
				rec.Parent = parent
				nClone += 1
			else nLost += 1 end
		end
	end
	MAP:SetAttribute("Plan001_" .. POINT, nil)
	bk.Name = BK_NAME .. "_restaure"
	CHS:SetWaypoint("D4b restaurer fin")
	note(("[D4b] restaure : %d pivots (et echelles) remis, %d decors rendus, %d introuvables ; sauvegarde renommee %s. save_place, journal de Studio."):format(nRec, nClone, nLost, bk.Name))
	return fin()
end

if MAP:GetAttribute("Plan001_" .. POINT) then note(("[D4b] deja ecrit (Map.Plan001_%s) : restaurer d'abord."):format(POINT)); return fin() end
if WRITE and bkGet() then note(("[D4b] ARRET : la sauvegarde %s existe deja (deplacer ou renommer d'abord)."):format(BK_NAME)); return fin() end

-- ---------------------------------------------------------------- aides
local function f1(x) return string.format("%.1f", x) end
local function aabbOf(cf, s)
	local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	return cf.Position - Vector3.new(hx, hy, hz), cf.Position + Vector3.new(hx, hy, hz)
end
local function union(items) -- BasePart ou { cf =, size = }
	local mn, mx
	for _, it in ipairs(items) do
		local cf, s
		if typeof(it) == "Instance" then cf, s = it.CFrame, it.Size else cf, s = it.cf, it.size end
		local a, b = aabbOf(cf, s)
		mn = mn and Vector3.new(math.min(mn.X, a.X), math.min(mn.Y, a.Y), math.min(mn.Z, a.Z)) or a
		mx = mx and Vector3.new(math.max(mx.X, b.X), math.max(mx.Y, b.Y), math.max(mx.Z, b.Z)) or b
	end
	return mn, mx
end
local function visibleParts(root)
	local t = {}
	local list = root:IsA("BasePart") and { root } or root:GetDescendants()
	for _, d in ipairs(list) do
		if d:IsA("BasePart") and d.Transparency < 0.99 then t[#t + 1] = d end
	end
	return t
end
local function overlap(a0, a1, b0, b1)
	return a0.X < b1.X and a1.X > b0.X and a0.Y < b1.Y and a1.Y > b0.Y and a0.Z < b1.Z and a1.Z > b0.Z
end
local function segBox(r, mn, mx) -- r = { ax, ay, az, dx, dy, dz } ; segment (t de 0 a 1) contre une boite alignee
	local t0, t1 = 0, 1
	local d = r[4]
	if math.abs(d) < 1e-9 then
		if r[1] < mn.X or r[1] > mx.X then return false end
	else
		local inv = 1 / d
		local ta, tb = (mn.X - r[1]) * inv, (mx.X - r[1]) * inv
		if ta > tb then ta, tb = tb, ta end
		if ta > t0 then t0 = ta end
		if tb < t1 then t1 = tb end
		if t0 > t1 then return false end
	end
	d = r[5]
	if math.abs(d) < 1e-9 then
		if r[2] < mn.Y or r[2] > mx.Y then return false end
	else
		local inv = 1 / d
		local ta, tb = (mn.Y - r[2]) * inv, (mx.Y - r[2]) * inv
		if ta > tb then ta, tb = tb, ta end
		if ta > t0 then t0 = ta end
		if tb < t1 then t1 = tb end
		if t0 > t1 then return false end
	end
	d = r[6]
	if math.abs(d) < 1e-9 then
		if r[3] < mn.Z or r[3] > mx.Z then return false end
	else
		local inv = 1 / d
		local ta, tb = (mn.Z - r[3]) * inv, (mx.Z - r[3]) * inv
		if ta > tb then ta, tb = tb, ta end
		if ta > t0 then t0 = ta end
		if tb < t1 then t1 = tb end
		if t0 > t1 then return false end
	end
	return true
end
local function segOBB(r, cf, size) -- segment contre une piece orientee (CFrame + Size)
	local o = cf:PointToObjectSpace(Vector3.new(r[1], r[2], r[3]))
	local d = cf:VectorToObjectSpace(Vector3.new(r[4], r[5], r[6]))
	return segBox({ o.X, o.Y, o.Z, d.X, d.Y, d.Z }, -size / 2, size / 2)
end
-- 14/12 (Chef de projet) : les tags purement décoratifs (WindSway : balancement du feuillage, pas lu par le code, L-322)
-- n'empêchent pas de retirer un arbre qui cache un classement ; tout autre tag le protège toujours.
local TAGS_DECO = { WindSway = true }
local function hasContractTag(inst)
	local list = { inst }
	for _, d in ipairs(inst:GetDescendants()) do list[#list + 1] = d end
	for _, d in ipairs(list) do
		for _, tg in ipairs(Tags:GetTags(d)) do
			if not TAGS_DECO[tg] then return d end
		end
	end
	return nil
end

-- decors du jardin : l'« item » d'une piece est l'enfant d'un sous-dossier de Garden/Decor (Berms, Terraces, Back, Front...)
local function itemOf(p)
	if not p:IsDescendantOf(DECOR) then return nil end
	local a = p
	while a.Parent and a.Parent.Parent ~= DECOR do
		if a.Parent == DECOR then return nil end
		a = a.Parent
	end
	return a
end
local function isEnv(item) return item ~= nil and item.Name:match("^ENV_") ~= nil end
local function isMobile(item)
	if not (item and item:IsA("Model")) then return false end
	for _, pre in ipairs(MOBILES) do if item.Name:sub(1, #pre) == pre then return true end end
	return false
end
local function pivotPos(it) return it:IsA("Model") and it:GetPivot().Position or it.Position end
local ENV_ITEMS, ENV_REGION = {}, {}
for _, sub in ipairs(DECOR:GetChildren()) do
	for _, it in ipairs(sub:GetChildren()) do
		if it.Name:match("^ENV_") then
			ENV_ITEMS[#ENV_ITEMS + 1] = it
			local p = pivotPos(it)
			if p.X >= REGION.x0 and p.X <= REGION.x1 and p.Z >= REGION.z0 and p.Z <= REGION.z1 then ENV_REGION[#ENV_REGION + 1] = it end
		end
	end
end
-- boites des pieces d'un decor (parcours des descendants : CanQuery est sans effet) ; le cache est vide apres une ecriture
local infoCache = {}
local function infoOf(it)
	local c = infoCache[it]
	if c then return c end
	local parts = {}
	for _, p in ipairs(visibleParts(it)) do
		local a, b = aabbOf(p.CFrame, p.Size)
		parts[#parts + 1] = { cf = p.CFrame, size = p.Size, mn = a, mx = b }
	end
	local mn, mx
	for _, q in ipairs(parts) do
		mn = mn and Vector3.new(math.min(mn.X, q.mn.X), math.min(mn.Y, q.mn.Y), math.min(mn.Z, q.mn.Z)) or q.mn
		mx = mx and Vector3.new(math.max(mx.X, q.mx.X), math.max(mx.Y, q.mx.Y), math.max(mx.Z, q.mx.Z)) or q.mx
	end
	c = { parts = parts, mn = mn, mx = mx }
	infoCache[it] = c
	return c
end
local function label(inst)
	local it = itemOf(inst)
	if it then return ("%s@(%.0f ; %.0f)"):format(it.Name, pivotPos(it).X, pivotPos(it).Z) end
	return (inst:GetFullName():gsub("^Workspace%.", ""))
end
-- decors (ENV_REGION) dont une piece recoupe la boite [bmn, bmx] ; skip(it) -> true pour ignorer un decor
local function envOverlapList(bmn, bmx, skip)
	local res = {}
	for _, it in ipairs(ENV_REGION) do
		if not (skip and skip(it)) then
			local inf = infoOf(it)
			if inf.mn and overlap(bmn, bmx, inf.mn, inf.mx) then
				for _, q in ipairs(inf.parts) do
					if overlap(bmn, bmx, q.mn, q.mx) then res[#res + 1] = it break end
				end
			end
		end
	end
	return res
end
-- premier decor (ENV_REGION) qui arrete le segment r ; skipSet = { [decor] = true } ignores
local function envBlocker(r, skipSet)
	for _, it in ipairs(ENV_REGION) do
		if not (skipSet and skipSet[it]) then
			local inf = infoOf(it)
			if inf.mn and segBox(r, inf.mn, inf.mx) then
				for _, q in ipairs(inf.parts) do
					if segOBB(r, q.cf, q.size) then return it end
				end
			end
		end
	end
	return nil
end

local function baseExclude()
	local list = {}
	for _, n in ipairs({ "LimitesInvisibles", "Bounds_Invisible" }) do
		local f = MAP:FindFirstChild(n)
		if f then list[#list + 1] = f end
	end
	if GRASS then list[#list + 1] = GRASS end
	return list
end
local function mkRP(list)
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = list
	rp.IgnoreWater = true
	return rp
end
local function mkOP(list)
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = list
	return op
end
-- le sol : tout sauf les decors ENV_ du jardin, l'herbe et les murs invisibles (+ extra)
local function groundList(extra)
	local list = baseExclude()
	for _, it in ipairs(ENV_ITEMS) do list[#list + 1] = it end
	if extra then for _, e in ipairs(extra) do list[#list + 1] = e end end
	return list
end
local function groundAt(x, z, rp, yFrom)
	local y = yFrom or 60
	for _ = 1, 12 do
		local r = workspace:Raycast(Vector3.new(x, y, z), Vector3.new(0, -120, 0), rp)
		if not r then return nil end
		if r.Instance.Transparency < 0.95 then return r end
		y = r.Position.Y - 0.02
	end
	return nil
end
local function castRay(rp, r)
	local origin = Vector3.new(r[1], r[2], r[3])
	local dir = Vector3.new(r[4], r[5], r[6])
	local goal = origin + dir
	local cur = origin
	local remaining = dir
	for _ = 1, 8 do
		local h = workspace:Raycast(cur, remaining, rp)
		if not h then return nil end
		if h.Instance.Transparency < 0.95 then return h.Instance end
		cur = h.Position + remaining.Unit * 0.02
		remaining = goal - cur
		if remaining.Magnitude < 0.05 then return nil end
	end
	return nil
end
-- boite de la scene hors decors ENV_ (pour les obstacles du hub) : renvoie la premiere piece visible hors jardin
local function hubObstacle(bmn, bmx, excludeList)
	local op = mkOP(excludeList)
	for _, h in ipairs(workspace:GetPartBoundsInBox(CFrame.new((bmn + bmx) / 2), bmx - bmn, op)) do
		if h.Transparency < 0.95 then
			local it = itemOf(h)
			if it == nil and not h:IsDescendantOf(GARDEN) then return h end
		end
	end
	return nil
end

-- ---------------------------------------------------------------- les 2 panneaux et les 2 statues
local boards, statues = {}, {}
for _, m in ipairs(ZONES:GetChildren()) do
	if m:IsA("Model") and m.Name == "ENV_Hub_Leaderboard" and STATS[tostring(m:GetAttribute("Stat"))] then boards[tostring(m:GetAttribute("Stat"))] = m end
	if m:IsA("Model") and m.Name == "ENV_Hub_LeaderboardStatue" and STATS[tostring(m:GetAttribute("Stat"))] then statues[tostring(m:GetAttribute("Stat"))] = m end
end
note(("[D4b] panneaux de la semaine trouves : %s ; statues : %s ; %d decors ENV_ dans le jardin, %d dans la zone x %d a %d, z %d a %d."):format(
	(boards.WeeklyIncome and "WeeklyIncome " or "") .. (boards.WeeklySteals and "WeeklySteals" or ""),
	(statues.WeeklyIncome and "WeeklyIncome " or "") .. (statues.WeeklySteals and "WeeklySteals" or ""), #ENV_ITEMS, #ENV_REGION, REGION.x0, REGION.x1, REGION.z0, REGION.z1))

local groups = {} -- { kind, stat, own, targets, zc, volumes = { {mn, mx} }, touch = { {mn, mx} }, rays }
local statuePlans = {}
local statueBoxes = {} -- boites des statues a leur nouvelle place (interdites aux decors deplaces)
local nbProbleme = 0
local MARGIN3 = Vector3.new(TOUCH_MARGIN, TOUCH_MARGIN, TOUCH_MARGIN)

for stat, m in pairs(boards) do
	local scr = m:FindFirstChild("Screen")
	if not (scr and scr:IsA("BasePart")) then
		note(("  panneau %s : ! pas de Screen, non traite."):format(stat)); nbProbleme += 1
	else
		local cf = scr.CFrame
		local n, rv, uv = cf.LookVector, cf.RightVector, cf.UpVector
		local faceC = scr.Position + n * (scr.Size.Z / 2)
		local targets = {}
		for i = 1, NU do
			for j = 1, NV do
				targets[#targets + 1] = faceC + n * 0.05 + rv * (scr.Size.X * 0.9 * ((i - 0.5) / NU - 0.5)) + uv * (scr.Size.Y * 0.9 * ((j - 0.5) / NV - 0.5))
			end
		end
		local vcf = CFrame.new(faceC + n * (CLEAR_DEPTH / 2)) * (cf - cf.Position)
		local vmn, vmx = aabbOf(vcf, Vector3.new(scr.Size.X + 2, scr.Size.Y + 2, CLEAR_DEPTH))
		local touch = {}
		for _, p in ipairs(m:GetDescendants()) do
			if p:IsA("BasePart") and p.Transparency < 0.99 then
				local a, b = aabbOf(p.CFrame, p.Size)
				touch[#touch + 1] = { mn = a - MARGIN3, mx = b + MARGIN3 }
			end
		end
		groups[#groups + 1] = { kind = "panneau", stat = stat, own = m, targets = targets, zc = scr.Position.Z, volumes = { { mn = vmn, mx = vmx } }, touch = touch }
	end
end

local function planStatue(stat, st)
	local board = boards[stat]
	local ped = st:FindFirstChild("Pedestal")
	local body = ped and ped:FindFirstChild("Body")
	if not (board and ped and body and body:IsA("BasePart")) then
		note(("  statue %s : ! panneau, Pedestal ou Pedestal/Body absent, non traitee."):format(stat)); nbProbleme += 1
		return
	end
	local pv = st:GetPivot()
	local f = STATUE_SCALE / st:GetScale() -- facteur a appliquer a la geometrie actuelle
	local pedParts = {}
	for _, c in ipairs(ped:GetChildren()) do if c:IsA("BasePart") then pedParts[#pedParts + 1] = c end end
	local pMn, pMx = union(pedParts)
	local half = (pMx - pMn) / 2 * f
	local offC = ((pMn + pMx) / 2 - pv.Position) * f -- centre du socle par rapport au pivot, a l'echelle visee
	local sMn, sMx = union(visibleParts(st))
	local H = (sMx.Y - pMn.Y) * f -- hauteur totale socle + statue a l'echelle visee
	local bparts = {}
	for _, p in ipairs(board:GetDescendants()) do if p:IsA("BasePart") and p.Transparency < 0.99 then bparts[#bparts + 1] = p end end
	local bMn, bMx = union(bparts)
	local bZ = (bMn.Z + bMx.Z) / 2
	local sgn = (pv.Position.Z - bZ) >= 0 and 1 or -1
	local zBase = (sgn > 0 and bMx.Z or bMn.Z) + sgn * (GAP_STATUE + half.Z) - offC.Z
	local xBase = board:GetPivot().Position.X - offC.X
	local cands = {}
	for _, dx in ipairs(STATUE_DX) do
		for _, dz in ipairs(STATUE_DZ) do cands[#cands + 1] = { dx = dx, dz = dz, k = dx * dx + dz * dz } end
	end
	table.sort(cands, function(a, b) return a.k < b.k end)
	local rpG = mkRP(groundList({ st }))
	local exB = baseExclude(); exB[#exB + 1] = st
	local chosen, rejets = nil, { sol = 0, bloc = 0 }
	for _, c in ipairs(cands) do
		local px, pz = xBase + c.dx, zBase + sgn * c.dz
		local cx, cz = px + offC.X, pz + offC.Z
		local pts = { { cx, cz } }
		for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do pts[#pts + 1] = { cx + sx * (half.X - 0.3), cz + sz * (half.Z - 0.3) } end end
		local lo, hi, ok = math.huge, -math.huge, true
		for _, p in ipairs(pts) do
			local r = groundAt(p[1], p[2], rpG)
			if r then lo = math.min(lo, r.Position.Y); hi = math.max(hi, r.Position.Y) else ok = false end
		end
		if not ok or hi - lo > FOOT_TOL or hi > SOL_MAX or hi < -1 then
			rejets.sol += 1
		else
			local sol = hi
			local boxMn = Vector3.new(cx - half.X, sol + 0.6, cz - half.Z)
			local boxMx = Vector3.new(cx + half.X, sol + H, cz + half.Z)
			-- obstacle : hub (rayons / requetes de Studio) ou decor non deplacable (boites) ; les decors deplacables partiront
			local bloc = hubObstacle(boxMn, boxMx, exB) ~= nil or #envOverlapList(boxMn, boxMx, isMobile) > 0
			if not bloc then chosen = { px = px, pz = pz, sol = sol, c = c } break else rejets.bloc += 1 end
		end
	end
	if not chosen then
		note(("  statue %s : ! aucune place libre au sol trouvee (%d refus de sol, %d refus d'obstacle) : a placer a la main."):format(stat, rejets.sol, rejets.bloc)); nbProbleme += 1
		return
	end
	local newPos = Vector3.new(chosen.px, chosen.sol - (pMn.Y - pv.Position.Y) * f, chosen.pz) -- le dessous du socle se pose sur le sol
	local function xf(p) return newPos + (p - pv.Position) * f end
	local newPivot = CFrame.new(newPos) * (pv - pv.Position)
	note(("  statue %s : echelle %.2f (hauteur socle + avatar %.1f -> %.1f), pivot (%s ; %s ; %s) -> (%s ; %s ; %s) (decalage x %+.1f, z %+.1f vers l'exterieur, sol %.2f), socle %.1f x %.1f, face vers (%.0f ; %.0f)."):format(
		stat, STATUE_SCALE, (sMx.Y - pMn.Y), H, f1(pv.Position.X), f1(pv.Position.Y), f1(pv.Position.Z), f1(newPos.X), f1(newPos.Y), f1(newPos.Z), chosen.c.dx, chosen.c.dz, chosen.sol, half.X * 2, half.Z * 2, pv.LookVector.X, pv.LookVector.Z))
	statuePlans[#statuePlans + 1] = { model = st, newPivot = newPivot, stat = stat }
	statueBoxes[#statueBoxes + 1] = { mn = Vector3.new(chosen.px + offC.X - half.X - 2, chosen.sol - 1, chosen.pz + offC.Z - half.Z - 2), mx = Vector3.new(chosen.px + offC.X + half.X + 2, chosen.sol + H + 1, chosen.pz + offC.Z + half.Z + 2) }
	-- cibles : etiquette (Plate = face avant du Body) + tete et torse du Rig, a la nouvelle place et a la nouvelle echelle
	local cf = body.CFrame
	local n, rv, uv = cf.LookVector, cf.RightVector, cf.UpVector
	local bsz = body.Size * f
	local faceC = xf(body.Position + n * (body.Size.Z / 2))
	local targets = {}
	for i = 1, NU2 do
		for j = 1, NV2 do
			targets[#targets + 1] = faceC + n * 0.05 + rv * (bsz.X * 0.9 * ((i - 0.5) / NU2 - 0.5)) + uv * (bsz.Y * 0.9 * ((j - 0.5) / NV2 - 0.5))
		end
	end
	local rig = st:FindFirstChild("Rig")
	for _, nm in ipairs({ "Head", "UpperTorso" }) do
		local part = rig and rig:FindFirstChild(nm)
		if part and part:IsA("BasePart") then targets[#targets + 1] = xf(part.Position) + n * (part.Size.Z / 2 * f + 0.05) end
	end
	local vcf = CFrame.new(faceC + n * (CLEAR_DEPTH / 2)) * (cf - cf.Position)
	local vmn, vmx = aabbOf(vcf, Vector3.new(bsz.X + 2, bsz.Y + 2, CLEAR_DEPTH))
	local touch = {}
	for _, p in ipairs(st:GetDescendants()) do
		if p:IsA("BasePart") and p.Transparency < 0.99 then
			local a, b = aabbOf(CFrame.new(xf(p.Position)) * (p.CFrame - p.Position), p.Size * f)
			touch[#touch + 1] = { mn = a - MARGIN3, mx = b + MARGIN3 }
		end
	end
	groups[#groups + 1] = { kind = "statue", stat = stat, own = st, targets = targets, zc = xf(body.Position).Z, volumes = { { mn = vmn, mx = vmx } }, touch = touch }
end
for _, stat in ipairs({ "WeeklyIncome", "WeeklySteals" }) do
	if statues[stat] then planStatue(stat, statues[stat]) else note(("  statue %s : absente (facultative), rien a faire."):format(stat)) end
end

-- ---------------------------------------------------------------- places du joueur et rayons
local rpView = mkRP(groundList())
local exView = baseExclude()
local viewerCache = {}
local function viewerAt(vx, z)
	local key = vx .. "|" .. z
	if viewerCache[key] ~= nil then return viewerCache[key] or nil end
	local res = false
	local r = groundAt(vx, z, rpView)
	if r and r.Position.Y > -2 and r.Position.Y < 8 then
		local g = r.Position.Y
		local bmn, bmx = Vector3.new(vx - 1, g + 0.5, z - 1), Vector3.new(vx + 1, g + 5.5, z + 1)
		if hubObstacle(bmn, bmx, exView) == nil and #envOverlapList(bmn, bmx) == 0 then res = Vector3.new(vx, g + EYE, z) end
	end
	viewerCache[key] = res
	return res or nil
end
local totalRays = 0
for _, g in ipairs(groups) do
	g.rays, g.viewers = {}, 0
	for _, vx in ipairs(VIEW_X) do
		for _, dz in ipairs(VIEW_DZ) do
			local v = viewerAt(vx, g.zc + dz)
			if v then
				g.viewers += 1
				for _, t in ipairs(g.targets) do g.rays[#g.rays + 1] = { v.X, v.Y, v.Z, t.X - v.X, t.Y - v.Y, t.Z - v.Z } end
			end
		end
	end
	totalRays += #g.rays
	note(("  %s %s : %d places du joueur valides sur %d, %d points a voir, %d rayons."):format(g.kind, g.stat, g.viewers, #VIEW_X * #VIEW_DZ, #g.targets, #g.rays))
	if g.viewers == 0 then note(("  %s %s : ! aucune place du joueur valide (sol hors -2 a 8 ou decor sur place) : rayons non mesures."):format(g.kind, g.stat)); nbProbleme += 1 end
end

-- un rayon est arrete par : le hub (rayons de Studio, decors ENV_ exclus) ou un decor ENV_ (boites, simMoved ignores)
local function castGroup(g, simMoved)
	local ex = groundList({ g.own }) -- baseExclude + tous les decors ENV_ + le modele lui-meme
	local rp = mkRP(ex)
	local blocked, by = 0, {}
	for _, r in ipairs(g.rays) do
		local h = castRay(rp, r)
		local key = h
		if not h then key = envBlocker(r, simMoved) end
		if key then
			blocked += 1
			by[key] = (by[key] or 0) + 1
		end
	end
	return blocked, by
end
local function reportBy(g, blocked, by, prefix)
	local rows = {}
	for k, n in pairs(by) do rows[#rows + 1] = { k = k, n = n } end
	table.sort(rows, function(a, b) return a.n > b.n end)
	local parts = {}
	for i, r in ipairs(rows) do if i <= 8 then parts[#parts + 1] = ("%s x%d"):format(label(r.k), r.n) end end
	note(("  %s %s %s : %d rayons arretes sur %d%s"):format(prefix, g.kind, g.stat, blocked, #g.rays, #parts > 0 and (" par " .. table.concat(parts, ", ")) or ""))
end

-- AVANT
local mobiles = {} -- [item] = { raison = n }
local nonMobiles = {} -- [instance] = { raison = n }
local function addReason(it, why, n)
	local t = isMobile(it) and mobiles or nonMobiles
	t[it] = t[it] or {}
	t[it][why] = (t[it][why] or 0) + (n or 1)
end
local avantBloque = 0
for _, g in ipairs(groups) do
	local blocked, by = castGroup(g, nil)
	avantBloque += blocked
	reportBy(g, blocked, by, "AVANT")
	for k, n in pairs(by) do
		local it = itemOf(k)
		if it and isEnv(it) then addReason(it, "rayons", n) else nonMobiles[k] = nonMobiles[k] or {}; nonMobiles[k].rayons = (nonMobiles[k].rayons or 0) + n end
	end
	for _, v in ipairs(g.volumes) do
		for _, it in ipairs(envOverlapList(v.mn, v.mx)) do addReason(it, "volume libre") end
		local h = hubObstacle(v.mn, v.mx, (function() local l = baseExclude(); l[#l + 1] = g.own; return l end)())
		if h then nonMobiles[h] = nonMobiles[h] or {}; nonMobiles[h]["volume libre"] = 1 end
	end
	for _, t in ipairs(g.touch) do
		for _, it in ipairs(envOverlapList(t.mn, t.mx)) do addReason(it, "touche") end
	end
end

local liste = {}
for it, why in pairs(mobiles) do liste[#liste + 1] = { it = it, why = why } end
table.sort(liste, function(a, b) local pa, pb = pivotPos(a.it), pivotPos(b.it); if pa.Z ~= pb.Z then return pa.Z < pb.Z end return pa.X < pb.X end)
local function whyStr(w) local t = {} for k, n in pairs(w) do t[#t + 1] = k .. (n > 1 and (" x" .. n) or "") end table.sort(t) return table.concat(t, ", ") end
note(("[D4b] decors deplacables concernes : %d."):format(#liste))
local mobileSet = {}
for _, e in ipairs(liste) do
	mobileSet[e.it] = true
	local inf = infoOf(e.it)
	note(("  a deplacer : %s, boite (%s ; %s ; %s)-(%s ; %s ; %s), %d pieces, raison : %s%s"):format(label(e.it), f1(inf.mn.X), f1(inf.mn.Y), f1(inf.mn.Z), f1(inf.mx.X), f1(inf.mx.Y), f1(inf.mx.Z), #inf.parts, whyStr(e.why), hasContractTag(e.it) and " (tague : deplace, jamais retire)" or ""))
end
local nbNon = 0
for k, w in pairs(nonMobiles) do
	nbNon += 1
	if nbNon <= 12 then note(("  ! non deplacable : %s (%s)"):format(label(k), whyStr(w))) end
end
if nbNon > 12 then note(("  ... et %d autres non deplacables."):format(nbNon - 12)) end
if nbNon > 0 then nbProbleme += 1 end

-- DESTINATIONS
local volBoxes = {}
for _, g in ipairs(groups) do for _, v in ipairs(g.volumes) do volBoxes[#volBoxes + 1] = v end end
for _, b in ipairs(statueBoxes) do volBoxes[#volBoxes + 1] = b end
local allRays = {}
for _, g in ipairs(groups) do for _, r in ipairs(g.rays) do allRays[#allRays + 1] = r end end
local occupied = {}
local plan = {} -- { it, dx, dy, dz } ou { it, retirer = true }
local simMoved = {}
local exHub = baseExclude()
local function skipMoving(it) return mobileSet[it] == true end
for _, e in ipairs(liste) do
	local it = e.it
	local inf = infoOf(it)
	if #inf.parts == 0 then
		note(("  ! %s : aucune piece visible, non traite."):format(label(it)))
	else
		local mn, mx = inf.mn, inf.mx
		local cx, cz = (mn.X + mx.X) / 2, (mn.Z + mx.Z) / 2
		local rpD = mkRP(groundList({ it }))
		local r0 = groundAt(cx, cz, rpD)
		local found = nil
		if not r0 then
			note(("  ! %s : pas de sol sous le decor, non traite."):format(label(it)))
			nbProbleme += 1
		else
			local g0 = r0.Position.Y
			local cands = {}
			for _, ring in ipairs(DEST_RINGS) do
				for k = 0, DEST_ANGLES - 1 do
					local ang = k * 2 * math.pi / DEST_ANGLES
					local dx, dz = ring * math.cos(ang), ring * math.sin(ang)
					cands[#cands + 1] = { dx = dx, dz = dz, key = ring + 0.35 * math.abs(dx) } -- de preference le long de la berme (z)
				end
			end
			table.sort(cands, function(a, b) return a.key < b.key end)
			for _, c in ipairs(cands) do
				local dx, dz = c.dx, c.dz
				local r1 = groundAt(cx + dx, cz + dz, rpD)
				if r1 and r1.Instance:IsDescendantOf(GARDEN) and math.abs(r1.Position.Y - g0) <= DEST_DY_MAX then
					local g1 = r1.Position.Y
					local dy = g1 - g0
					local nmn, nmx = mn + Vector3.new(dx, dy, dz), mx + Vector3.new(dx, dy, dz)
					local okG = true
					local hx, hz = (nmx.X - nmn.X) * 0.3, (nmx.Z - nmn.Z) * 0.3
					for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
						local rr = groundAt((nmn.X + nmx.X) / 2 + sx * hx, (nmn.Z + nmx.Z) / 2 + sz * hz, rpD)
						if not rr or math.abs(rr.Position.Y - g1) > 1.0 then okG = false end
					end end
					local okV = okG
					-- hors des volumes libres, des statues et des autres decors deplaces
					if okV then for _, v in ipairs(volBoxes) do if overlap(nmn, nmx, v.mn, v.mx) then okV = false break end end end
					if okV then for _, o in ipairs(occupied) do if overlap(nmn, nmx, o.mn, o.mx) then okV = false break end end end
					-- hors des rayons (boite entiere d'abord, puis piece par piece, boites orientees)
					if okV then
						local touchRay = false
						for _, r in ipairs(allRays) do if segBox(r, nmn, nmx) then touchRay = true break end end
						if touchRay then
							local sh = Vector3.new(dx, dy, dz)
							for _, q in ipairs(inf.parts) do
								local qcf = q.cf + sh
								for _, r in ipairs(allRays) do if segOBB(r, qcf, q.size) then okV = false break end end
								if not okV then break end
							end
						end
					end
					-- rien dessous ni autour : boite de l'emprise relevee de 0,8 (le sol du jardin ne compte pas) ; decors par boites, hub par requete
					if okV then
						local bmn = Vector3.new(nmn.X, g1 + 0.8, nmn.Z)
						local bmx = Vector3.new(nmx.X, math.max(nmx.Y, g1 + 1.5), nmx.Z)
						local autres = envOverlapList(bmn, bmx, function(o) return o == it or skipMoving(o) end)
						if #autres > 0 or hubObstacle(bmn, bmx, exHub) ~= nil then okV = false end
					end
					if okV then found = { dx = dx, dy = dy, dz = dz, mn = nmn, mx = nmx, g1 = g1 } break end
				end
			end
		end
		if found then
			plan[#plan + 1] = { it = it, dx = found.dx, dy = found.dy, dz = found.dz }
			occupied[#occupied + 1] = { mn = found.mn - Vector3.new(0.5, 0, 0.5), mx = found.mx + Vector3.new(0.5, 0, 0.5) }
			simMoved[it] = true
			note(("  deplacer %s : de (%s ; %s) a (%s ; %s) (decalage %+.1f ; %+.1f ; %+.1f, sol %.2f)"):format(label(it), f1(cx), f1(cz), f1(cx + found.dx), f1(cz + found.dz), found.dx, found.dy, found.dz, found.g1))
		elseif r0 then
			if SI_PAS_DE_PLACE == "RETIRER" and not hasContractTag(it) then
				plan[#plan + 1] = { it = it, retirer = true }
				simMoved[it] = true
				note(("  ! retirer %s : aucune place libre sur les anneaux de %d a %d studs (clone sauvegarde)."):format(label(it), DEST_RINGS[1], DEST_RINGS[#DEST_RINGS]))
			else
				note(("  ! %s : aucune place libre%s, GARDE."):format(label(it), hasContractTag(it) and " (decor tague, jamais retire)" or ""))
				nbProbleme += 1
			end
		end
	end
end

-- APRES (simule : decors deplaces ou retires exclus ; les destinations ont ete testees contre chaque rayon)
local apresBloque = 0
for _, g in ipairs(groups) do
	local blocked, by = castGroup(g, simMoved)
	apresBloque += blocked
	reportBy(g, blocked, by, "APRES (simule)")
end
local nDep, nRet = 0, 0
for _, p in ipairs(plan) do if p.retirer then nRet += 1 else nDep += 1 end end
note(("[D4b] bilan : %d rayons ; arretes avant %d, apres (simule) %d ; %d decors deplaces, %d retires ; %d statues a poser (echelle %.2f) ; %d points a lire (lignes « ! »)."):format(totalRays, avantBloque, apresBloque, nDep, nRet, #statuePlans, STATUE_SCALE, nbProbleme))
if #groups < 4 then note("[D4b] ! moins de 4 groupes (2 panneaux + 2 statues) : lire les lignes plus haut avant d'ecrire.") end
if #liste == 0 then note("[D4b] ! aucun decor concerne : si l'image montre encore un arbre dans un panneau, signaler (zone REGION, noms MOBILES).") end

-- ---------------------------------------------------------------- ecriture
if WRITE then
	CHS:SetWaypoint("D4b debut")
	local bk = bkCreate()
	for _, sp in ipairs(statuePlans) do
		recPivot(bk, sp.model, true)
		sp.model:ScaleTo(STATUE_SCALE)
		sp.model:PivotTo(sp.newPivot)
	end
	local fait, retires = 0, 0
	for _, p in ipairs(plan) do
		if p.retirer then
			recClone(bk, p.it)
			p.it:Destroy()
			retires += 1
		else
			recPivot(bk, p.it, false)
			p.it:PivotTo(p.it:GetPivot() + Vector3.new(p.dx, p.dy, p.dz))
			fait += 1
		end
	end
	MAP:SetAttribute("Plan001_" .. POINT, DATE_BK)
	CHS:SetWaypoint("D4b fin")
	note(("[D4b] ECRIT : %d statues reduites (x %.2f) et posees au sol, %d decors deplaces, %d retires (sauvegarde %s)."):format(#statuePlans, STATUE_SCALE, fait, retires, BK_NAME))
	-- controle reel : on relit les boites des decors (cache vide) et on refait les rayons
	infoCache = {}
	local live = {}
	for _, it in ipairs(ENV_REGION) do if it.Parent then live[#live + 1] = it end end
	ENV_REGION = live
	local reel = 0
	for _, g in ipairs(groups) do
		local blocked, by = castGroup(g, nil)
		reel += blocked
		reportBy(g, blocked, by, "APRES (reel)")
	end
	note(("[D4b] controle reel : %d rayons, %d arretes."):format(totalRays, reel))
	note("[D4b] a faire ensuite : ContractChecker en Edit (require(...).Start()), save_place, ligne du journal de Studio, captures depuis (-225 ; 6 ; 0) et (-240 ; 6 ; +-30), couleur et gris (voir MAP-036, section PLAN-001 carte).")
else
	note("[D4b] DRY_RUN fini : lire les lignes « ! » et le bilan, puis DRY_RUN = false pour ecrire.")
end
return fin()
