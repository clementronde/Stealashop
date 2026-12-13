--!nocheck
-- MAP-036 suite plan v2 (13/12) : COMPRESSER UNE ZONE EN x PAR REDUCTION D'ECHELLE (au lieu d'une coupe), puis decaler tout ce qui suit. Remplace map036_progression.luau (qui cherchait des
-- tranches libres : une piece rigide en traversait toujours une). Meme methode pour la zone 2 (navire) et pour les zones 3 a 6 : on lance UNE ZONE A LA FOIS (regle « une zone a la fois »), dans
-- l'ordre 2, 3, 4, 5, 6, en changeant ZONE ci-dessous (la cible vient de TARGETS).
-- Demande de Clement (13/12) : « retrecir encore la zone 2, c'est possible de reduire encore » ; « tout est scalable, reduis l'echelle » ; chef : « par reduction d'echelle (navire et decor de la zone, autour
-- de leur centre), en gardant la vitre au bord de la route et la meme salle que les autres magasins, plutot qu'une coupe qui traverse des pieces rigides ».
-- La fonction G(x) (la meme pour toute la zone et tout ce qui suit), L = ZoneGate de la zone, R = ZoneGate suivante (ou fin du couloir), s = TARGET / (R - L), delta = TARGET - (R - L) :
--     x <= L : G(x) = x        L <= x <= R : G(x) = L + s (x - L)        x >= R : G(x) = x + delta
--   y et z ne changent JAMAIS : la face de la vitre reste a |z| = 64, la rue de 128, les hauteurs. Seules les longueurs en x se reduisent. Classement des pieces de la zone :
--   MAGASIN   piece d'un NPCStore : RIGIDE (decalee de G(x de la vitre) - x de la vitre) : Window, Shutter, Door, Bounds, ShelfSlot, GuardSpawn, interieur, plots : la salle ne change pas d'un stud.
--             Exception, magasin de la zone 2 (navire) : les 31 maillages ENV_Z2_Navire_* du modele sont REDIMENSIONNES en x par G (alignes sur les axes : la coque est mise a l'echelle), et les murs
--             invisibles Salle_Z2/Collision_Coque sont refaits par leurs EXTREMITES (chaque mur garde son epaisseur, change d'angle et de longueur : le contour reste ferme) ;
--   SOL       piece plate (epaisseur <= 6, dessus <= 10), alignee : REDIMENSIONNEE en x par G (sols, sable, eau, chaussee, bandes, rivage, tirets) ; Map/LimitesInvisibles pareil ;
--   UNITE     modele ou dossier d'au plus UNIT_MAX studs en x (un immeuble, une grappe de decor, un PNJ) : RIGIDE, decale de G(centre) - centre ; sa taille ne change pas. Un conteneur plus long est
--             ouvert, ses enfants sont classes un par un ; une piece seule qui n'est pas un sol est une unite ;
--   ce qui suit (zones > ZONE, Map et Greybox/Corridor) : decale de delta, rien d'autre. Les WorldPivot des modeles sans PrimaryPart sont recales (x par G, ancien pivot dans Map036_PivotAvant).
-- Un decor rigide ne change pas de taille mais se rapproche : le DRY_RUN compte les NOUVEAUX recouvrements entre unites (boites alignees, plus de 0,5 stud sur les 3 axes, qui ne se recouvraient pas
-- avant) et ARRETE l'ecriture au-dela de OVERLAP_MAX. Si une zone ne passe pas : monter TARGET d'un cran, ou reduire d'echelle les facades en cause (map036_trop_gros.luau, apres accord de Clement).
-- Hors perimetre : Map/Hub, Map/Entry (NightWall), Map/Bounds_Invisible (refait par tools/clement/map/bounds_serres.luau), Lighting, src/, scripts. Aucun nom, aucun tag, aucun enfant du contrat.
-- Les circuits des temoins, les rondes de nuit, les temoins : relances APRES par map036_pnj_recaler.luau (les ancres suivent G, leurs points y sont recales).
-- DRY_RUN = true ET ALLOW_WRITE = false par defaut. Sauvegarde ServerStorage/MapBackups/<date>_map036_z<ZONE>_avant (clones sans tags, attribut Map036_Tags). MODE = "RESTAURER" remet les dossiers.
-- Garde : DEV (131580149465482) ou LAB (univers 10779757060), Edit seulement.
local DRY_RUN = true
local ALLOW_WRITE = false
local MODE = "COMPRESSER" -- ou "RESTAURER"
local ZONE = 2
local TARGETS = { [2] = 190, [3] = 205, [4] = 220, [5] = 235, [6] = 250 } -- progression croissante apres la zone 1 (108)
local HULL_FACTOR = nil   -- zone 2 : facteur x des maillages du navire ; nil = s (coherent avec le decor autour : le navire ne chevauche pas sa plage). 0,9 = navire moins trapu, plus de recouvrements.
local UNIT_MAX = 90
local FLAT_T, FLAT_TOP = 6, 10
local OVERLAP_MAX = 60
local DATE = "2026-12-13"
local DEV_PLACE_ID = 131580149465482
local LAB_UNIVERSE_ID = 10779757060
local ABS_VEC = { ShutterClosedPivot = true, Map032_Avant = true, Map036_Orig_ShutterClosedPivot = false }
local ABS_X = { OrigX = true, Map033_OrigX = true }

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f1(x) return string.format("%.1f", x) end
local function f2(x) return string.format("%.2f", x) end
local Tags = game:GetService("CollectionService")
local SSv = game:GetService("ServerStorage")
local CHS = game:GetService("ChangeHistoryService")

if game.PlaceId ~= DEV_PLACE_ID and game.GameId ~= LAB_UNIVERSE_ID then note("[ZONE] ARRET : ni le DEV ni le LAB, rien touche."); return fin() end
if game:GetService("RunService"):IsRunning() then note("[ZONE] ARRET : Play en cours, Edit seulement."); return fin() end
local mapF = workspace:FindFirstChild("Map")
local corr = workspace:FindFirstChild("Greybox") and workspace.Greybox:FindFirstChild("Corridor")
if not mapF or not corr then note("[ZONE] ARRET : Map ou Greybox/Corridor absent."); return fin() end
local TARGET = TARGETS[ZONE]
if MODE == "COMPRESSER" and not TARGET then note(("[ZONE] ARRET : pas de cible pour la zone %s (zones 2 a 6)."):format(tostring(ZONE))); return fin() end
local WRITE = (not DRY_RUN) and ALLOW_WRITE
local BK_NAME = ("%s_map036_z%d_avant"):format(DATE, ZONE)
local MB = SSv:FindFirstChild("MapBackups")
note(("[ZONE] zone %d, %s : %s"):format(ZONE, MODE, MODE == "RESTAURER" and "RESTAURATION" or (WRITE and "ECRITURE" or "DRY_RUN (rien n'est ecrit)")))

-- ---------------------------------------------------------------- RESTAURER
local function pathOf(key)
	local cur = workspace
	for seg in key:gmatch("[^/]+") do cur = cur and cur:FindFirstChild(seg) end
	return cur
end
if MODE == "RESTAURER" then
	local bk = MB and MB:FindFirstChild(BK_NAME)
	if not bk then note("ARRET : sauvegarde " .. BK_NAME .. " absente."); return fin() end
	local n = 0
	for _, c in bk:GetChildren() do
		local key = c:GetAttribute("Map036_Src")
		local cur = key and pathOf(key)
		local parent = cur and cur.Parent
		if parent then
			note(("restaure %s (%d descendants)"):format(key, #c:GetDescendants()))
			if WRITE then
				local nm = cur.Name
				local back = c:Clone()
				back.Name = nm
				local function retag(d) local t = d:GetAttribute("Map036_Tags"); if t then for tg in t:gmatch("[^,]+") do Tags:AddTag(d, tg) end d:SetAttribute("Map036_Tags", nil) end end
				retag(back)
				for _, d in back:GetDescendants() do retag(d) end
				back:SetAttribute("Map036_Src", nil)
				cur:Destroy()
				back.Parent = parent
				n += 1
			end
		else note("! " .. tostring(key) .. " : cible introuvable") end
	end
	note(("[ZONE] RESTAURER %s : %d dossiers remis."):format(WRITE and "fait" or "(simulation)", n))
	return fin()
end

-- ---------------------------------------------------------------- mesures : portes, bornes de la zone
local gateX = {}
for _, t in Tags:GetTagged("ZoneGate") do
	local z = t:GetAttribute("Zone")
	if type(z) == "number" and t:IsDescendantOf(workspace) then
		local cf
		if t:IsA("Model") then cf = t:GetBoundingBox() elseif t:IsA("BasePart") then cf = t.CFrame end
		if cf then gateX[z] = cf.Position.X end
	end
end
local function bx(p)
	local c, s = p.CFrame, p.Size
	local r, u, l = c.RightVector, c.UpVector, c.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	return c.Position.X - hx, c.Position.X + hx, c.Position.Y - hy, c.Position.Y + hy, c.Position.Z - hz, c.Position.Z + hz
end
for k = 1, 6 do if not gateX[k] then note(("[ZONE] ARRET : ZoneGate de la zone %d absente."):format(k)); return fin() end end
local cfin = mapF.Zone_6:FindFirstChild("Collision_Fin", true)
if not (cfin and cfin:IsA("BasePart")) then note("[ZONE] ARRET : Collision_Fin absent (fin du couloir)."); return fin() end
local _, finX = bx(cfin)
gateX[7] = finX
local L, R = gateX[ZONE], gateX[ZONE + 1]
local len = R - L
local s = TARGET / len
local delta = TARGET - len
if len <= TARGET + 0.5 then note(("[ZONE] ARRET : la zone %d fait deja %s (cible %d)."):format(ZONE, f1(len), TARGET)); return fin() end
local function G(x)
	if x <= L then return x elseif x >= R then return x + delta end
	return L + s * (x - L)
end
local gl = {}
for k = 1, 7 do gl[#gl + 1] = ("%s %s -> %s"):format(k <= 6 and ("ZoneGate_" .. k) or "fin", f1(gateX[k]), f1(G(gateX[k]))) end
note(("[ZONE] zone %d : L = %s, R = %s, longueur %s -> %d (s = %s, delta = %s). Portes : %s"):format(ZONE, f1(L), f1(R), f1(len), TARGET, f2(s), f1(delta), table.concat(gl, " ; ")))
local HF = HULL_FACTOR or s

-- ---------------------------------------------------------------- inventaire
local roots = {}
for k = ZONE, 6 do
	local a, b = mapF:FindFirstChild("Zone_" .. k), corr:FindFirstChild("Zone_" .. k)
	if a then roots[#roots + 1] = { inst = a, key = "Map/Zone_" .. k, zone = k } end
	if b then roots[#roots + 1] = { inst = b, key = "Greybox/Corridor/Zone_" .. k, zone = k } end
end
local lim = mapF:FindFirstChild("LimitesInvisibles")
local stores = {}
for _, m in Tags:GetTagged("NPCStore") do
	if m:IsDescendantOf(mapF) then
		local zr = m:FindFirstAncestorWhichIsA("Folder")
		local zk = tonumber(m:GetAttribute("Zone"))
		if zk and zk >= ZONE then stores[#stores + 1] = m end
	end
end
table.sort(stores, function(a, b) return a:GetFullName() < b:GetFullName() end)
local storeOf = {}      -- piece -> magasin
for _, m in stores do for _, d in m:GetDescendants() do if d:IsA("BasePart") then storeOf[d] = m end end end
local winX = {}
for _, m in stores do local w = m:FindFirstChild("Window"); if w and w:IsA("BasePart") then winX[m] = w.Position.X end end
local npcSet = {}
for _, r in roots do for _, d in r.inst:GetDescendants() do if d:IsA("Humanoid") and d.Parent and d.Parent:IsA("Model") then npcSet[d.Parent] = true end end end
local function inNPC(inst) local p = inst; while p and p ~= workspace do if npcSet[p] then return true end p = p.Parent end return false end
local function aligned(p)
	local c = p.CFrame
	local vecs = { c.RightVector, c.UpVector, c.LookVector }
	local map = {}
	for w = 1, 3 do
		local found
		for i = 1, 3 do
			local v = vecs[i]
			local d = w == 1 and v.X or (w == 2 and v.Y or v.Z)
			if math.abs(d) > 0.999 then found = i end
		end
		if not found then return nil end
		map[w] = found
	end
	if map[1] == map[2] or map[1] == map[3] or map[2] == map[3] then return nil end
	return map
end
local function comp(sz, i) return i == 1 and sz.X or (i == 2 and sz.Y or sz.Z) end
local function isFlat(p, map)
	if not map then return false end
	local _, _, by0, by1 = bx(p)
	local th = math.min(p.Size.X, p.Size.Y, p.Size.Z)
	return th <= FLAT_T and by1 <= FLAT_TOP
end

-- classement : floors (redimensionnes), units (rigides)
local floors, units, walls, hull = {}, {}, {}, {}
local counts = { SOL = 0, UNITE = 0, MAGASIN = 0, COQUE = 0, MURS_COQUE = 0, PNJ = 0, SUIT = 0 }
local extMemo = {}
local function ext(inst)
	local m = extMemo[inst]
	if m then return m[1], m[2] end
	local a, b = math.huge, -math.huge
	if inst:IsA("BasePart") then
		local x0, x1 = bx(inst); a, b = x0, x1
	end
	for _, c in inst:GetChildren() do
		if c:IsA("BasePart") or c:IsA("Model") or c:IsA("Folder") then
			local ca, cb = ext(c)
			if ca < a then a = ca end
			if cb > b then b = cb end
		end
	end
	extMemo[inst] = { a, b }
	return a, b
end
local function hasStore(inst)
	if Tags:HasTag(inst, "NPCStore") then return true end
	for _, c in inst:GetChildren() do if (c:IsA("Model") or c:IsA("Folder")) and hasStore(c) then return true end end
	return false
end
local function partsOf(inst, list)
	list = list or {}
	if inst:IsA("BasePart") then list[#list + 1] = inst end
	for _, d in inst:GetDescendants() do if d:IsA("BasePart") then list[#list + 1] = d end end
	return list
end
local function box(list)
	local a, b, c0, c1, d0, d1 = math.huge, -math.huge, math.huge, -math.huge, math.huge, -math.huge
	for _, p in list do
		local x0, x1, y0, y1, z0, z1 = bx(p)
		a, b, c0, c1, d0, d1 = math.min(a, x0), math.max(b, x1), math.min(c0, y0), math.max(c1, y1), math.min(d0, z0), math.max(d1, z1)
	end
	return { a, b, c0, c1, d0, d1 }
end
local function addUnit(inst, kind)
	local list = partsOf(inst)
	if #list == 0 then return end
	local bb = box(list)
	units[#units + 1] = { inst = inst, kind = kind, parts = list, bb = bb, shift = G((bb[1] + bb[2]) / 2) - (bb[1] + bb[2]) / 2 }
	counts[kind] = (counts[kind] or 0) + 1
end
local function classifyContainer(inst, rootInst)
	for _, c in inst:GetChildren() do
		if c:IsA("BasePart") then
			if not inNPC(c) then
				local map = aligned(c)
				if isFlat(c, map) then floors[#floors + 1] = c; counts.SOL += 1
				else addUnit(c, "UNITE") end
			end
		elseif c:IsA("Model") or c:IsA("Folder") then
			if npcSet[c] then addUnit(c, "PNJ")
			elseif Tags:HasTag(c, "NPCStore") then
				-- magasin : pieces rigides, sauf le navire de la zone 2
				local ship = (tonumber(c:GetAttribute("Zone")) == 2) or c.Name:find("Navire") ~= nil
				local wx = winX[c] or ((ext(c)) + (select(2, ext(c)))) / 2
				local sh = G(wx) - wx
				local rigid = {}
				for _, d in c:GetDescendants() do
					if d:IsA("BasePart") then
						if ship and d.Parent == c and d.Name:match("^ENV_Z2_Navire_") and aligned(d) then hull[#hull + 1] = { p = d, wx = wx }; counts.COQUE += 1
						elseif ship and d.Parent and d.Parent.Name == "Collision_Coque" then walls[#walls + 1] = { p = d, wx = wx }; counts.MURS_COQUE += 1
						else rigid[#rigid + 1] = d end
					end
				end
				if #rigid > 0 then
					units[#units + 1] = { inst = c, kind = "MAGASIN", parts = rigid, bb = box(rigid), shift = sh }
					counts.MAGASIN += 1
				end
			else
				local a, b = ext(c)
				if b - a <= UNIT_MAX and not hasStore(c) then addUnit(c, "UNITE")
				else classifyContainer(c, rootInst) end
			end
		end
	end
end
for _, r in roots do
	if r.zone == ZONE then classifyContainer(r.inst, r.inst) end
end
if lim then
	for _, w in lim:GetChildren() do
		if w:IsA("BasePart") and w.Position.X > L - 1 then
			local map = aligned(w)
			if map and w.Position.X < R then floors[#floors + 1] = w; counts.SOL += 1
			else
				local x0, x1 = bx(w)
				units[#units + 1] = { inst = w, kind = "SUIT", parts = { w }, bb = box({ w }), shift = G((x0 + x1) / 2) - (x0 + x1) / 2 }
				counts.SUIT += 1
			end
		end
	end
end
-- ce qui suit : decalage de delta
local follow = {}
for _, r in roots do
	if r.zone > ZONE then for _, d in r.inst:GetDescendants() do if d:IsA("BasePart") and not inNPC(d) then follow[#follow + 1] = d end end end
end
note(("1. Classement zone %d : SOL (redimensionnes en x) %d, UNITES rigides %d, MAGASINS rigides %d, maillages de navire redimensionnes %d, murs de coque refaits %d, PNJ %d, LimitesInvisibles decalees %d ; zones suivantes : %d pieces decalees de %s."):format(ZONE, counts.SOL, counts.UNITE, counts.MAGASIN, counts.COQUE, counts.MURS_COQUE, counts.PNJ, counts.SUIT, #follow, f1(delta)))

-- ---------------------------------------------------------------- contrats : face des vitres, Bounds
note("2. Magasins de la zone (face de la vitre et Bounds avant / apres : ils ne changent pas, seul x bouge) :")
for _, m in stores do
	if tonumber(m:GetAttribute("Zone")) == ZONE then
		local w, b = m:FindFirstChild("Window"), m:FindFirstChild("Bounds")
		if w and b then
			local _, _, _, _, z0, z1 = bx(w)
			note(("   %-26s vitre x %s -> %s, face |z| %s (inchangee), Bounds %s x %s x %s (inchange)"):format(m.Name, f1(w.Position.X), f1(G(w.Position.X)), f2(math.min(math.abs(z0), math.abs(z1))), f1(b.Size.X), f1(b.Size.Y), f1(b.Size.Z)))
		end
	end
end

-- ---------------------------------------------------------------- recouvrements nouveaux entre unites
local function boxAfter(u) return { u.bb[1] + u.shift, u.bb[2] + u.shift, u.bb[3], u.bb[4], u.bb[5], u.bb[6] } end
local function ov(a1, a2, b1, b2) return math.min(a2, b2) - math.max(a1, b1) end
local cand = {}
for _, u in units do if u.kind ~= "SUIT" and (u.bb[4] - u.bb[3]) >= 3 and (u.bb[2] - u.bb[1]) > 1 then cand[#cand + 1] = u end end
table.sort(cand, function(a, b) return a.bb[1] < b.bb[1] end)
local newOverlap, exOv = 0, {}
for i = 1, #cand do
	local a = cand[i]
	local aa, ab_ = a.bb, boxAfter(a)
	for j = i + 1, #cand do
		local b = cand[j]
		if b.bb[1] > aa[2] + math.abs(delta) + 30 and b.bb[1] + b.shift > ab_[2] + 1 then break end
		if not (a.kind == "MAGASIN" and b.kind == "MAGASIN" and a.inst == b.inst) then
			local ba = boxAfter(b)
			local after = ov(ab_[1], ab_[2], ba[1], ba[2]) > 0.5 and ov(ab_[3], ab_[4], ba[3], ba[4]) > 0.5 and ov(ab_[5], ab_[6], ba[5], ba[6]) > 0.5
			if after then
				local before = ov(aa[1], aa[2], b.bb[1], b.bb[2]) > 0.5 and ov(aa[3], aa[4], b.bb[3], b.bb[4]) > 0.5 and ov(aa[5], aa[6], b.bb[5], b.bb[6]) > 0.5
				if not before then
					newOverlap += 1
					if #exOv < 25 then exOv[#exOv + 1] = ("%s <-> %s (recouvrement x %s)"):format((a.inst:GetFullName():gsub("^Workspace%.", "")), (b.inst:GetFullName():gsub("^Workspace%.", "")), f1(ov(ab_[1], ab_[2], ba[1], ba[2]))) end
				end
			end
		end
	end
end
note(("3. NOUVEAUX recouvrements entre unites rigides (boites alignees) : %d (limite %d)%s"):format(newOverlap, OVERLAP_MAX, #exOv > 0 and ("\n   " .. table.concat(exOv, "\n   ")) or ""))
if newOverlap > OVERLAP_MAX then note(("[ZONE] ARRET : %d recouvrements, au-dela de %d. Monter TARGETS[%d], ou reduire d'echelle les facades en cause (map036_trop_gros.luau)."):format(newOverlap, OVERLAP_MAX, ZONE)); return fin() end

-- ---------------------------------------------------------------- 4. fonction de placement des pieces redimensionnees (pure)
local function resized(p, f)
	local map = aligned(p)
	local c = p.CFrame.Position
	local sz = p.Size
	local ws = { comp(sz, map[1]), comp(sz, map[2]), comp(sz, map[3]) }
	local x0, x1 = c.X - ws[1] / 2, c.X + ws[1] / 2
	local n0, n1 = f(x0), f(x1)
	if n1 < n0 then n0, n1 = n1, n0 end
	local nws = { math.max(n1 - n0, 0.05), ws[2], ws[3] }
	local ns = {}
	for i = 1, 3 do for w = 1, 3 do if map[w] == i then ns[i] = nws[w] end end end
	return Vector3.new((n0 + n1) / 2, c.Y, c.Z), Vector3.new(ns[1], ns[2], ns[3])
end
local function hullFn(wx) return function(x) return G(wx) + HF * (x - wx) end end
local minHull, maxHull = math.huge, -math.huge
for _, h in hull do local x0, x1 = bx(h.p); minHull, maxHull = math.min(minHull, hullFn(h.wx)(x0)), math.max(maxHull, hullFn(h.wx)(x1)) end
if #hull > 0 then note(("4. Navire(s) : %d maillages redimensionnes par pas de %s en x autour de la vitre ; coque apres de x %s a %s (zone apres : %s a %s)."):format(#hull, f2(HF), f1(minHull), f1(maxHull), f1(L), f1(L + TARGET))) end
local function wall(p, wx) -- mur invisible tourne : extremites mappees
	local c = p.CFrame
	if math.abs(c.UpVector.Y) < 0.99 then return nil end
	local longX = p.Size.X >= p.Size.Z
	local dir = longX and c.RightVector or c.LookVector
	local half = (longX and p.Size.X or p.Size.Z) / 2
	local a = c.Position + dir * half
	local b = c.Position - dir * half
	local f = hullFn(wx)
	a = Vector3.new(f(a.X), a.Y, a.Z)
	b = Vector3.new(f(b.X), b.Y, b.Z)
	local d = a - b
	local flat = Vector3.new(d.X, 0, d.Z)
	if flat.Magnitude < 0.01 then return nil end
	local u = flat.Unit
	local nc = (a + b) / 2
	local frame
	if longX then frame = CFrame.fromMatrix(nc, u, Vector3.yAxis) else frame = CFrame.fromMatrix(nc, Vector3.yAxis:Cross(-u), Vector3.yAxis, -u) end
	local nsz = longX and Vector3.new(flat.Magnitude, p.Size.Y, p.Size.Z) or Vector3.new(p.Size.X, p.Size.Y, flat.Magnitude)
	return frame, nsz
end
local nWallBad = 0
for _, w in walls do if not wall(w.p, w.wx) then nWallBad += 1 end end
if #walls > 0 then note(("   murs de coque : %d refaits par leurs extremites, %d non plats (laisses, decales avec le magasin)."):format(#walls - nWallBad, nWallBad)) end

if not WRITE then
	note("[ZONE] DRY_RUN termine : rien n'a ete ecrit. Pour ecrire : DRY_RUN = false ET ALLOW_WRITE = true, apres lecture (recouvrements, navire, portes). Ensuite : zone suivante.")
	return fin()
end

-- ---------------------------------------------------------------- 5. ECRITURE
CHS:SetWaypoint("MAP036 zone avant")
MB = MB or Instance.new("Folder"); MB.Name = "MapBackups"; MB.Parent = SSv
if MB:FindFirstChild(BK_NAME) then note("ARRET : la sauvegarde " .. BK_NAME .. " existe deja (RESTAURER d'abord)."); return fin() end
local bk = Instance.new("Folder"); bk.Name = BK_NAME; bk.Parent = MB
local function untag(d)
	local t = Tags:GetTags(d)
	if #t > 0 then d:SetAttribute("Map036_Tags", table.concat(t, ",")); for _, tg in t do Tags:RemoveTag(d, tg) end end
end
local function saveRoot(inst, key)
	local c = inst:Clone()
	c.Name = key:gsub("/", "__")
	c:SetAttribute("Map036_Src", key)
	untag(c)
	for _, d in c:GetDescendants() do untag(d) end
	c.Parent = bk
end
for _, r in roots do saveRoot(r.inst, r.key) end
if lim then saveRoot(lim, "Map/LimitesInvisibles") end
note(("5. Sauvegarde : ServerStorage/MapBackups/%s (%d dossiers)."):format(BK_NAME, #bk:GetChildren()))

local pivots = {}
for _, r in roots do for _, d in r.inst:GetDescendants() do if d:IsA("Model") and d.PrimaryPart == nil and not npcSet[d] and not inNPC(d) then pivots[d] = d:GetPivot() end end end
local absList = {}
for _, r in roots do
	for _, d in r.inst:GetDescendants() do
		for name, v in d:GetAttributes() do
			local t = typeof(v)
			if (ABS_VEC[name] and (t == "Vector3" or t == "CFrame")) or (ABS_X[name] and t == "number") then absList[#absList + 1] = { d, name, v } end
		end
	end
end
local function move(p, dx) p.CFrame = p.CFrame + Vector3.new(dx, 0, 0) end
for _, f in floors do
	local c = f.CFrame
	local np, ns = resized(f, G)
	f.Size = ns
	f.CFrame = CFrame.new(np) * (c - c.Position)
end
for _, u in units do
	if u.kind == "PNJ" then u.inst:PivotTo(u.inst:GetPivot() + Vector3.new(u.shift, 0, 0))
	else for _, p in u.parts do move(p, u.shift) end end
end
for _, h in hull do
	local c = h.p.CFrame
	local np, ns = resized(h.p, hullFn(h.wx))
	h.p.Size = ns
	h.p.CFrame = CFrame.new(np) * (c - c.Position)
end
for _, w in walls do
	local fr, sz = wall(w.p, w.wx)
	if fr then w.p.Size = sz; w.p.CFrame = fr else move(w.p, G(w.wx) - w.wx) end
end
for _, p in follow do move(p, delta) end
for _, r in roots do
	if r.zone > ZONE then for _, d in r.inst:GetDescendants() do if d:IsA("Model") and npcSet[d] then d:PivotTo(d:GetPivot() + Vector3.new(delta, 0, 0)) end end end
end
local nPiv = 0
for m, pv in pivots do
	if m.Parent then
		m:SetAttribute("Map036_PivotAvant", pv)
		m.WorldPivot = CFrame.new(G(pv.Position.X), pv.Position.Y, pv.Position.Z) * (pv - pv.Position)
		nPiv += 1
	end
end
for _, e in absList do
	local d, name, v = e[1], e[2], e[3]
	d:SetAttribute("Map036_Orig_" .. name, v)
	if typeof(v) == "Vector3" then d:SetAttribute(name, Vector3.new(G(v.X), v.Y, v.Z))
	elseif typeof(v) == "CFrame" then d:SetAttribute(name, CFrame.new(G(v.Position.X), v.Position.Y, v.Position.Z) * (v - v.Position))
	else d:SetAttribute(name, G(v)) end
end
CHS:SetWaypoint("MAP036 zone apres")
note(("6. ECRITURE faite : %d sols redimensionnes, %d unites decalees, %d maillages et %d murs de coque, %d pieces des zones suivantes decalees de %s, %d pivots, %d attributs."):format(#floors, #units, #hull, #walls, #follow, f1(delta), nPiv, #absList))

-- ---------------------------------------------------------------- 7. controles apres
local ok = true
local gl2 = {}
for k = 1, 6 do
	local t = nil
	for _, tg in Tags:GetTagged("ZoneGate") do
		if tg:GetAttribute("Zone") == k and tg:IsDescendantOf(workspace) then local cf = tg:IsA("Model") and tg:GetBoundingBox() or tg.CFrame; t = cf.Position.X; break end
	end
	gl2[#gl2 + 1] = ("%d : %s"):format(k, t and f1(t) or "?")
end
note("7. Portes apres : " .. table.concat(gl2, " ; "))
for _, m in stores do
	if tonumber(m:GetAttribute("Zone")) == ZONE then
		local w, b = m:FindFirstChild("Window"), m:FindFirstChild("Bounds")
		if w and b then
			local _, _, _, _, z0, z1 = bx(w)
			local face = math.min(math.abs(z0), math.abs(z1))
			local good = math.abs(face - 64) <= 0.5 and math.abs(b.Size.Z - 94.5) <= 0.5 and math.abs(b.Size.X - 67.5) <= 0.5
			if not good then ok = false end
			note(("   %-26s vitre x %s (milieu de zone %s), face |z| %s, Bounds %s x %s : %s"):format(m.Name, f1(w.Position.X), f1(L + TARGET / 2), f2(face), f1(b.Size.X), f1(b.Size.Z), good and "ok" or "A REVOIR"))
		end
		for _, nm in { "Window", "WindowFractured", "Shutter", "Door", "Bounds", "GuardSpawn", "SignPart" } do if not m:FindFirstChild(nm) then ok = false; note(("   ! %s : enfant %s absent"):format(m.Name, nm)) end end
	end
end
note(("[ZONE] ECRITURE terminee : %s. A faire : zone suivante, puis map036_pnj_recaler.luau, bounds_serres.luau, map036_99_controle.luau, ContractChecker, save_place, journal, planche de 4 vues. Retour : MODE = \"RESTAURER\"."):format(ok and "controles OK" or "CONTROLES A REVOIR"))
return fin()
