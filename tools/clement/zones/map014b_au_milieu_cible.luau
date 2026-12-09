--!nocheck
-- MAP-014 v3 (09/12) : LES MAGASINS AU MILIEU DE LEUR ZONE, version CIBLEE (ecrite par l'executant Studio sur demande du Chef).
-- Meme mesure (ZoneGate, vitres), memes groupes, memes controles et meme sauvegarde que map014_magasins_au_milieu.luau (v2), mais :
--   * le resolveur general est remplace par des REGLES explicites par zone (RULES) : seules les pieces nommees peuvent etre poussees ou rangees ;
--   * le sol ne bouge jamais (PIN_PATTERNS) ; un contact avec le sol ne compte pas s'il entre aussi profond qu'avant (GROUND) ;
--   * zone 2 : les rives de sable Rive_Ouest_N|S (bord est +dx) et Rive_Est_N|S (bord ouest +dx) sont etirees en explicite ;
--   * zone 3 : les congeres Z3_Repasse.Congeres restent en place, rangees (OrigParent) si elles tombent dans un magasin ;
--   * zone 1 : Immeuble_N|S_Hub_1 reculent de 3 studs au plus ; Maison_S_Entree_2_PHARMACY et RangeVelos_Retrait sont pousses, sinon ranges.
-- Une zone n'est ecrite que si elle n'a ni chevauchement nouveau, ni z-fighting nouveau, ni point A LA MAIN (ALLOW_PARTIAL = false).
-- Sauvegarde de chaque zone ecrite : ServerStorage/MapBackups/<date>_zone<n>_map014 ; rangement : ServerStorage/_ANCIENNES_ZONES/<date>_zone<n>_map014_ranges.
-- A lancer en Edit dans le DEV, SANS Play. DRY_RUN et ZONES se changent ici (une zone a la fois : 2, puis 3, puis 1).
local DRY_RUN = true
local DATE = "2026-12-09"
local DEV_PLACE_ID = 131580149465482
local ZONES = { 2 }
local TOL_FINAL = 0.5          -- ecart admis entre vitre et milieu apres le script
local EPS = 0.05
local FLANK_TOL = 3            -- un Model (flanc, coque) qui depasse de 3 studs l'etendue du magasin en fait encore partie
local BACK_TOL = 7             -- moulures et saillies : un voisin de groupe commence au plus 7 studs devant le plan de la vitre
local STRETCH_MIN = 14         -- longueur mini d'un bloc droit etirable
local TOUCH = 0.6              -- une piece voisine touche la face du groupe si elle s'arrete a 0,6 stud au plus avant elle
local TOUCH_IN = 3             -- ... ou la penetre d'au plus 3 studs (epaisseur d'un flanc)
local FRONT_CLEAR = 12         -- studs libres devant la vitre
local RAYS_NX, RAYS_NY = 21, 15
local STASH_FRONT = true       -- ranger le decor qui tombe devant une vitre
local ALLOW_PARTIAL = false    -- ecrire une zone meme si des unites sont « A LA MAIN »
local BASIN = { [2] = true }   -- zones dont le navire a un bassin a deplacer avec lui
local CONTRACT_NAMES = { "Window", "WindowFractured", "Shutter", "Door", "Bounds", "GuardSpawn", "SignPart", "InfoPoint", "ReqSignPoint" }
local PROT_TAGS = { "NightPatrol", "ZoneGate", "TruckSpawn", "NightWall", "SafeZone", "FortuneVaultSpawn" }
local PROT_NAMES = { WitnessPaths = true, Witnesses = true, Figurants = true }
-- v3 : pieces qui ne bougent jamais (chemin complet contenant le motif) ; GROUND_ONLY = parmi elles, celles dont le contact compte par profondeur
local PIN_PATTERNS = { [1] = { "Street_Zone1.Ground", "Immeubles_Arriere.Ruelle" }, [3] = { "Z3_Repasse.Congeres" } }
local GROUND_PATTERNS = { [1] = { "Street_Zone1.Ground", "Immeubles_Arriere.Ruelle" } }
local PIN_EXCEPT = { "Ground.TachesMouillees" }   -- les taches d'eau suivent la vitrine
-- v3 : seules ces entites peuvent etre poussees d'un bloc (push, max = recul total en studs) ou rangees (stash) quand un groupe entre dedans
local RULES = {
	[1] = {
		{ pat = "Immeuble_N_Hub_1", push = true, max = 3 },
		{ pat = "Immeuble_S_Hub_1", push = true, max = 3 },
		{ pat = "Maison_S_Entree_2_PHARMACY", push = true, stash = true },
		{ pat = "RangeVelos_Retrait", push = true, stash = true },
	},
	[3] = { { pat = "Z3_Repasse.Congeres", stash = true } },
}

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP014] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local CS = game:GetService("ChangeHistoryService")
local SSv = game:GetService("ServerStorage")
local Tags = game:GetService("CollectionService")
local LogService = game:GetService("LogService")
local SSS = game:GetService("ServerScriptService")
note(("[MAP014] magasins au milieu des zones : %s"):format(DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRITURE"))

-- PURE-BEGIN
local function ovl(a0, a1, b0, b1) return math.min(a1, b1) - math.max(a0, b0) end

-- Gauchissement d'une unite voisine (immeuble, haie, flanc...) quand le groupe-magasin recule ou avance de dx.
-- items : { {id=, x0=, x1=, st=bool}, ... } (st = bloc droit etirable ; les autres sont des modules, jamais deformes)
-- side "W" : le groupe est a l'est de l'unite (bout fixe = ouest) ; "E" : le groupe est a l'ouest (bout fixe = est).
-- Les modules glissent d'un bloc ; les blocs droits sont etires ; l'ecart se repartit dans les trous entre modules.
-- retourne { moves = { {it=, x0=, x1=} } , wsum = } ou nil, raison
local function warpUnit(items, side, dx, lo, hi)
	if #items == 0 then return nil, "vide" end
	local W = side == "W"
	local adx = math.abs(dx)
	local compress = (W and dx < 0) or ((not W) and dx > 0)
	local u0, u1 = math.huge, -math.huge
	local mods, nBlocks = {}, 0
	for _, it in items do
		u0 = math.min(u0, it.x0)
		u1 = math.max(u1, it.x1)
		if it.st then nBlocks += 1 else mods[#mods + 1] = it end
	end
	table.sort(mods, function(a, b) return a.x0 < b.x0 end)
	local merged = {}
	for _, m in mods do
		local last = merged[#merged]
		if last and m.x0 <= last[2] + 0.3 then last[2] = math.max(last[2], m.x1) else merged[#merged + 1] = { m.x0, m.x1 } end
	end
	local gaps, cur = {}, u0
	for _, m in merged do
		if m[1] - cur >= 0.3 then gaps[#gaps + 1] = { cur, m[1] } end
		cur = math.max(cur, m[2])
	end
	if u1 - cur >= 0.3 then gaps[#gaps + 1] = { cur, u1 } end
	local wsum = 0
	for _, g in gaps do wsum += g[2] - g[1] end
	local function G(x)
		local s = 0
		for _, g in gaps do s += (g[2] - g[1]) * math.clamp((x - g[1]) / (g[2] - g[1]), 0, 1) end
		return s
	end
	local function F(x)
		local f = wsum > 0 and G(x) / wsum or 0
		return W and f or (1 - f)
	end
	local rigid = false
	if wsum < 0.5 then
		if nBlocks == 0 then rigid = true else return nil, "modules joints, aucun trou pour absorber " .. string.format("%.1f", adx) end
	elseif compress and adx > 0.7 * wsum then
		return nil, string.format("trous trop etroits (%.1f au total, decalage %.1f)", wsum, adx)
	end
	local moves = {}
	for _, it in items do
		local x0, x1
		if rigid then
			x0, x1 = it.x0 + dx, it.x1 + dx
		elseif it.st then
			x0, x1 = it.x0 + dx * F(it.x0), it.x1 + dx * F(it.x1)
			local L, nL = it.x1 - it.x0, x1 - x0
			if nL < math.max(0.3 * L, 1) or nL > 3 * L then return nil, "bloc trop deforme" end
		else
			local s = dx * F(it.x0)
			x0, x1 = it.x0 + s, it.x1 + s
		end
		if x0 < lo - 0.05 or x1 > hi + 0.05 then return nil, string.format("sort des bornes (%.1f..%.1f pour %.1f..%.1f)", x0, x1, lo, hi) end
		if math.abs(x0 - it.x0) > 0.01 or math.abs(x1 - it.x1) > 0.01 then moves[#moves + 1] = { it = it, x0 = x0, x1 = x1 } end
	end
	return { moves = moves, wsum = wsum, rigid = rigid }
end

-- grappes de boites qui se touchent (ecart <= tol) ; boxes[i] = {x0,x1,y0,y1,z0,z1}
local function clusters(boxes, tol)
	local n = #boxes
	local cl, out = {}, {}
	for i = 1, n do
		if not cl[i] then
			local list = { i }
			cl[i] = #out + 1
			local head = 1
			while head <= #list do
				local a = boxes[list[head]]
				head += 1
				for j = 1, n do
					if not cl[j] then
						local b = boxes[j]
						if ovl(a[1], a[2], b[1], b[2]) >= -tol and ovl(a[3], a[4], b[3], b[4]) >= -tol and ovl(a[5], a[6], b[5], b[6]) >= -tol then
							cl[j] = cl[i]
							list[#list + 1] = j
						end
					end
				end
			end
			out[#out + 1] = list
		end
	end
	return out
end
-- PURE-END

-- ---------------------------------------------------------------- outils
local function bounds(p)
	local c, s = p.CFrame, p.Size
	local r, u, l = c.RightVector, c.UpVector, c.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	local q = c.Position
	return { q.X - hx, q.X + hx, q.Y - hy, q.Y + hy, q.Z - hz, q.Z + hz }
end
local function leafParts(root)
	local t = {}
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") and not d:IsA("Terrain") then t[#t + 1] = d end
	end
	return t
end
local function isCont(i) return i:IsA("Folder") or i:IsA("Model") end
local function stretchable(p, b)
	if p.ClassName ~= "Part" or p.Shape ~= Enum.PartType.Block then return false end
	local c = p.CFrame
	local function ax(v) return math.abs(v) > 0.9995 or math.abs(v) < 0.0005 end
	local r, u, l = c.RightVector, c.UpVector, c.LookVector
	if not (ax(r.X) and ax(r.Y) and ax(r.Z) and ax(u.X) and ax(u.Y) and ax(u.Z) and ax(l.X) and ax(l.Y) and ax(l.Z)) then return false end
	return (b[2] - b[1]) >= STRETCH_MIN
end
local function resizeX(p, nx0, nx1)
	local c, s = p.CFrame, p.Size
	local nl = nx1 - nx0
	if math.abs(c.RightVector.X) > 0.999 then p.Size = Vector3.new(nl, s.Y, s.Z)
	elseif math.abs(c.UpVector.X) > 0.999 then p.Size = Vector3.new(s.X, nl, s.Z)
	else p.Size = Vector3.new(s.X, s.Y, nl) end
	p.CFrame = p.CFrame + Vector3.new((nx0 + nx1) / 2 - c.Position.X, 0, 0)
end
local function shiftInst(i, dx)
	local v = Vector3.new(dx, 0, 0)
	if i:IsA("Model") then i:PivotTo(i:GetPivot() + v) elseif i:IsA("BasePart") then i.CFrame = i.CFrame + v end
end
local function pathOf(i) return (i:GetFullName():gsub("^Workspace%.Map%.", "")) end


-- ---------------------------------------------------------------- 1. limites des zones (ZoneGate)
local map = workspace:FindFirstChild("Map")
if not map then note("ARRET : Workspace/Map absent."); return fin() end
local gateX, gateN = {}, {}
local function addGate(k, x) gateX[k] = (gateX[k] or 0) + x; gateN[k] = (gateN[k] or 0) + 1 end
for _, g in Tags:GetTagged("ZoneGate") do
	if g:IsDescendantOf(workspace) then
		local k = g:GetAttribute("Zone")
		local a = g
		while not k and a and a ~= workspace do k = tonumber(string.match(a.Name, "^ZoneGate_(%d+)$")); a = a.Parent end
		if k then
			if g:IsA("Model") then addGate(k, (g:GetBoundingBox()).Position.X) elseif g:IsA("BasePart") then addGate(k, g.Position.X) end
		end
	end
end
for k = 1, 6 do
	if gateX[k] then gateX[k] = gateX[k] / gateN[k] end
end
local gl = {}
for k = 1, 6 do gl[#gl + 1] = ("ZoneGate_%d x %s"):format(k, gateX[k] and ("%.2f"):format(gateX[k]) or "ABSENTE") end
note("1. limites mesurees : " .. table.concat(gl, " ; "))

-- ---------------------------------------------------------------- outils de zone
local function sideZ(e, zs) if zs > 0 then return e[5], e[6] end return -e[6], -e[5] end

local planZone, applyZone

planZone = function(n)
	local zf = map:FindFirstChild("Zone_" .. n)
	local P = { n = n, zf = zf, ok = false, hand = {}, info = {} }
	local function L(s) note(("   [zone %d] %s"):format(n, s)) end
	if not zf then L("Map/Zone_" .. n .. " absent : rien a faire."); return P end
	local B0, B1 = gateX[n], gateX[n + 1]
	if not B0 or not B1 then L(("ZoneGate %d ou %d introuvable : zone ignoree."):format(n, n + 1)); return P end
	P.B0, P.B1, P.mid = B0, B1, (B0 + B1) / 2
	local stores = {}
	for _, m in Tags:GetTagged("NPCStore") do
		if m:IsDescendantOf(zf) and m:GetAttribute("Zone") == n then stores[#stores + 1] = m end
	end
	table.sort(stores, function(a, b) return a.Name < b.Name end)
	if #stores ~= 2 then L(("%d magasin(s) NPCStore avec Zone = %d (2 attendus) : zone ignoree."):format(#stores, n)); return P end

	local allParts = leafParts(zf)
	local box = {}
	for _, p in allParts do box[p] = bounds(p) end
	P.allParts, P.box = allParts, box
	local storeSet, owner = {}, {}
	for _, m in stores do storeSet[m] = true end

	-- pieces protegees (reperes de jeu) : jamais deplacees ni etirees
	local protSet, protAnc = {}, {}
	for _, p in allParts do
		local pr = false
		for _, t in PROT_TAGS do if Tags:HasTag(p, t) then pr = true break end end
		if not pr then
			local a = p.Parent
			while a and a ~= zf do if PROT_NAMES[a.Name] or Tags:HasTag(a, "NightPatrol") then pr = true break end a = a.Parent end
		end
		if pr then
			protSet[p] = true
			local a = p.Parent
			while a and a ~= zf do protAnc[a] = true; a = a.Parent end
		end
	end
	P.protSet = protSet
	-- v3 : pieces epinglees (le sol, les congeres) et sol
	local function matchAny(list, full)
		for _, pt in list or {} do if full:find(pt, 1, true) then return true end end
		return false
	end
	local pinned, groundSet = {}, {}
	for _, p in allParts do
		local full = p:GetFullName()
		if not matchAny(PIN_EXCEPT, full) then
			if matchAny(PIN_PATTERNS[n], full) then pinned[p] = true end
			if matchAny(GROUND_PATTERNS[n], full) then groundSet[p] = true end
		end
	end

	-- etendues memorisees (x, y, z) de chaque instance
	local extMemo = {}
	local function ext(inst)
		local m = extMemo[inst]
		if m ~= nil then return m or nil end
		local r
		if inst:IsA("BasePart") then
			local b = box[inst]
			if b then r = { b[1], b[2], b[3], b[4], b[5], b[6] } end
		elseif isCont(inst) then
			for _, c in inst:GetChildren() do
				local e = ext(c)
				if e then
					if not r then r = { e[1], e[2], e[3], e[4], e[5], e[6] }
					else
						r[1] = math.min(r[1], e[1]); r[2] = math.max(r[2], e[2]); r[3] = math.min(r[3], e[3])
						r[4] = math.max(r[4], e[4]); r[5] = math.min(r[5], e[5]); r[6] = math.max(r[6], e[6])
					end
				end
			end
		end
		extMemo[inst] = r or false
		return r
	end

	local unitSet = {}
	local Ss = {}
	-- ---------------- groupes
	for _, m in stores do
		local win = m:FindFirstChild("Window")
		if not win or not win:IsA("BasePart") then L(m.Name .. " : pas de Window (BasePart) : zone ignoree."); return P end
		local wb = bounds(win)
		local S = {
			store = m, win = win, zs = win.Position.Z >= 0 and 1 or -1, plane = math.abs(win.Position.Z),
			wx = (wb[1] + wb[2]) / 2, units = {}, leaves = {}, wits = {}, ops = {}, hand = {},
		}
		S.dx = P.mid - S.wx
		Ss[#Ss + 1] = S
		S.units[1] = m
		unitSet[m] = true
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") then S.leaves[#S.leaves + 1] = d; owner[d] = S end
		end
		local e0, e1, zmax = math.huge, -math.huge, 0
		local function acc(p)
			local b = box[p]
			e0 = math.min(e0, b[1]); e1 = math.max(e1, b[2])
			local _, zh = sideZ(b, S.zs)
			zmax = math.max(zmax, zh)
		end
		for _, p in S.leaves do acc(p) end
		if BASIN[n] then
			local sol = zf:FindFirstChild("Sol_Z2")
			local suf = S.zs > 0 and "_N" or "_S"
			if sol then
				for _, fn in { "Eau", "Quai", "Rivage" } do
					local f = sol:FindFirstChild(fn)
					if f then
						for _, d in f:GetDescendants() do
							if d:IsA("BasePart") and d.Name:sub(-2) == suf and not owner[d] then
								S.units[#S.units + 1] = d; unitSet[d] = true; owner[d] = S; S.leaves[#S.leaves + 1] = d; acc(d)
							end
						end
					end
				end
			end
		end
		S.E0s, S.E1s, S.zMax = e0, e1, zmax
	end
	P.Ss, P.owner, P.unitSet, P.storeSet = Ss, owner, unitSet, storeSet

	-- units voisins du dessus (coques, flancs, toits, enseignes...) : parcours de la zone
	for _, S in Ss do
		local function visit(inst)
			if storeSet[inst] or owner[inst] or unitSet[inst] then return end
			if inst:IsA("BasePart") and (protSet[inst] or pinned[inst]) then return end
			local e = ext(inst)
			if not e then return end
			local zlo, zhi = sideZ(e, S.zs)
			local sideOK = zlo >= S.plane - BACK_TOL and zhi <= S.zMax + 3
			local model = inst:IsA("Model")
			local within = (e[1] >= S.E0s - 0.3 and e[2] <= S.E1s + 0.3) or (model and e[1] >= S.E0s - FLANK_TOL and e[2] <= S.E1s + FLANK_TOL)
			if within and sideOK and not protAnc[inst] and not inst:IsA("Folder") then
				S.units[#S.units + 1] = inst; unitSet[inst] = true
				if inst:IsA("BasePart") then S.leaves[#S.leaves + 1] = inst; owner[inst] = S
				else for _, d in inst:GetDescendants() do if d:IsA("BasePart") then S.leaves[#S.leaves + 1] = d; owner[d] = S end end end
				return
			end
			if e[2] <= S.E0s - FLANK_TOL or e[1] >= S.E1s + FLANK_TOL then return end
			if isCont(inst) then for _, c in inst:GetChildren() do visit(c) end end
		end
		for _, c in zf:GetChildren() do visit(c) end
		local e0, e1, zm = math.huge, -math.huge, 0
		for _, p in S.leaves do
			local b = box[p]
			e0 = math.min(e0, b[1]); e1 = math.max(e1, b[2])
		end
		S.E0, S.E1 = e0, e1
		local zl = S.plane - BACK_TOL
		for _, p in S.leaves do zl = math.min(zl, (sideZ(box[p], S.zs))) end
		-- zone a bassin : les rives de sable (z des 74 aux 296) font partie du voisinage, donc pas de plafond
		S.zLo = BASIN[n] and zl or math.max(zl, S.plane - 60)
		-- temoins du magasin
		for _, d in zf:GetDescendants() do
			if d:IsA("Model") and d.Name:match("^NPC_Witness") then
				local w = d:GetAttribute("WatchedStore")
				local px = d:GetPivot().Position
				local match = false
				if type(w) == "string" and w ~= "" then match = (w == S.store.Name) or S.store.Name:find(w, 1, true) ~= nil or w:find(S.store.Name, 1, true) ~= nil end
				if not match and (w == nil or w == "") then match = (px.Z * S.zs > 0) end
				if match and px.X >= S.E0 - 5 and px.X <= S.E1 + 5 and (px.Z * S.zs > 0) then S.wits[#S.wits + 1] = d end
			end
		end
	end

	-- ---------------- bilan par magasin
	local worst = 0
	for _, S in Ss do
		local nU = #S.units
		local new0, new1 = S.E0 + S.dx, S.E1 + S.dx
		L(("%s : vitre x %.2f, milieu de zone %.2f, ecart %+.2f ; groupe : %d unites, %d pieces, x %.1f..%.1f -> %.1f..%.1f ; %d temoin(s) a suivre"):format(
			S.store.Name, S.wx, P.mid, S.dx, nU, #S.leaves, S.E0, S.E1, new0, new1, #S.wits))
		if new0 < B0 - EPS or new1 > B1 + EPS then
			L(("%s : le groupe sortirait de la zone (%.1f..%.1f pour %.1f..%.1f) : zone ignoree."):format(S.store.Name, new0, new1, B0, B1))
			return P
		end
		for k = 2, #S.units do
			local u = S.units[k]
			if k <= 40 or #S.units <= 60 then L(("      + avec le magasin : %s"):format(pathOf(u))) end
		end
		worst = math.max(worst, math.abs(S.dx))
	end
	if worst < TOL_FINAL then L("deja centre (ecart <= 0,5) : rien a faire."); P.done = true; return P end
	if zf:GetAttribute("Map014") and worst >= TOL_FINAL then L("ATTENTION : attribut Map014 deja pose (" .. tostring(zf:GetAttribute("Map014")) .. ") mais ecart encore de " .. ("%.2f"):format(worst) .. " : verifier avant de relancer.") end

	-- ---------------- voisins : unites qui touchent une face du groupe
	local newBox = {}   -- piece -> boite apres
	local function setBox(p, x0, x1)
		local b = newBox[p] or { table.unpack(box[p]) }
		b[1], b[2] = x0, x1
		newBox[p] = b
	end
	for _, S in Ss do
		for _, p in S.leaves do setBox(p, box[p][1] + S.dx, box[p][2] + S.dx) end
	end
	local opsAll = {}
	-- v3, zone 2 : rives de sable etirees en explicite ; le bord eloigne de chaque rive reste fixe
	if n == 2 then
		local solf = zf:FindFirstChild("Sol_Z2")
		local sable = solf and solf:FindFirstChild("Sable")
		for _, S in Ss do
			local suf = S.zs > 0 and "_N" or "_S"
			for _, spec in { { "Rive_Ouest", 0, 1 }, { "Rive_Est", 1, 0 } } do
				local rv = sable and sable:FindFirstChild(spec[1] .. suf)
				if rv and rv:IsA("BasePart") and box[rv] then
					local b = box[rv]
					local nx0, nx1 = b[1] + spec[2] * S.dx, b[2] + spec[3] * S.dx
					opsAll[#opsAll + 1] = { p = rv, kind = "resize", x0 = nx0, x1 = nx1 }
					setBox(rv, nx0, nx1)
					L(("      rive %s%s : x %.2f..%.2f -> %.2f..%.2f (bord eloigne fixe)"):format(spec[1], suf, b[1], b[2], nx0, nx1))
				else
					P.hand[#P.hand + 1] = ("rive %s%s introuvable"):format(spec[1], suf)
				end
			end
		end
	end
	local function touches(p, S, side)
		local b = box[p]
		local zlo, zhi = sideZ(b, S.zs)
		if math.min(zhi, S.zMax + 3) - math.max(zlo, S.zLo) <= 0.5 then return false end
		if side == "W" then return b[2] >= S.E0 - TOUCH and b[2] <= S.E0 + TOUCH_IN end
		return b[1] <= S.E1 + TOUCH and b[1] >= S.E1 - TOUCH_IN
	end
	for _, S in Ss do
		for _, side in { "W", "E" } do
			local rlo, rhi, lo, hi
			if side == "W" then rlo, rhi, lo, hi = B0, S.E0, B0, S.E0 + S.dx + TOUCH_IN else rlo, rhi, lo, hi = S.E1, B1, S.E1 + S.dx - TOUCH_IN, B1 end
			local rlo2, rhi2 = rlo - (side == "E" and TOUCH_IN or 0), rhi + (side == "W" and TOUCH_IN or 0)
			local nodes = {}
			local function walk(inst)
				if storeSet[inst] or unitSet[inst] or owner[inst] then return end
				if inst:IsA("BasePart") and (protSet[inst] or pinned[inst]) then return end
				local e = ext(inst)
				if not e then return end
				local zlo, zhi = sideZ(e, S.zs)
				if zhi < S.zLo then return end
				if e[2] <= rlo + EPS or e[1] >= rhi - EPS then return end
				if e[1] >= rlo2 - EPS and e[2] <= rhi2 + EPS and zlo >= S.zLo - 0.05 and not protAnc[inst] and not inst:IsA("Folder") then
					nodes[#nodes + 1] = inst
					return
				end
				if isCont(inst) then for _, c in inst:GetChildren() do walk(c) end end
			end
			for _, c in zf:GetChildren() do walk(c) end
			-- unites : chaque Model seul ; les pieces isolees par grappes
			local units, loose, looseBoxes = {}, {}, {}
			for _, nd in nodes do
				if nd:IsA("BasePart") then loose[#loose + 1] = nd; looseBoxes[#looseBoxes + 1] = box[nd]
				else
					local lv = {}
					for _, d in nd:GetDescendants() do if d:IsA("BasePart") and not protSet[d] and not owner[d] and not pinned[d] then lv[#lv + 1] = d end end
					if #lv > 0 then units[#units + 1] = { name = pathOf(nd), leaves = lv } end
				end
			end
			if #loose > 0 then
				for _, idxs in clusters(looseBoxes, 0.1) do
					local lv = {}
					for _, i in idxs do lv[#lv + 1] = loose[i] end
					units[#units + 1] = { name = (#lv == 1 and pathOf(lv[1]) or ("grappe de %d pieces autour de %s"):format(#lv, pathOf(lv[1]))), leaves = lv }
				end
			end
			local nTouch = 0
			for _, u in units do
				local t = false
				for _, p in u.leaves do if touches(p, S, side) then t = true break end end
				if t then
					nTouch += 1
					local items = {}
					for _, p in u.leaves do
						local b = box[p]
						items[#items + 1] = { id = p, x0 = b[1], x1 = b[2], st = stretchable(p, b) }
					end
					local plan, why = warpUnit(items, side, S.dx, lo, hi)
					if plan then
						local nm, ns = 0, 0
						for _, mv in plan.moves do
							local p = mv.it.id
							if mv.it.st then
								opsAll[#opsAll + 1] = { p = p, kind = "resize", x0 = mv.x0, x1 = mv.x1 }; ns += 1
							else
								opsAll[#opsAll + 1] = { p = p, kind = "shift", d = mv.x0 - mv.it.x0 }; nm += 1
							end
							setBox(p, mv.x0, mv.x1)
						end
						L(("      voisin %s (%s) : %s -> %d module(s) glisse(s), %d bloc(s) droit(s) etire(s)/raccourci(s)%s"):format(
							side == "W" and "ouest" or "est", S.store.Name, u.name, nm, ns, plan.rigid and " (d'un bloc)" or ""))
					elseif (side == "W" and S.dx < 0) or (side == "E" and S.dx > 0) then
						-- le magasin se rapproche de ce voisin et celui-ci ne peut pas se gauchir : il reste en place ; s'il gene, la
						-- resolution plus bas le pousse d'un bloc ou le range dans _ANCIENNES_ZONES
						L(("      voisin %s (%s) : %s reste en place (%s) ; controle par chevauchements plus bas"):format(
							side == "W" and "ouest" or "est", S.store.Name, u.name, tostring(why)))
					else
						S.hand[#S.hand + 1] = u.name .. " : " .. tostring(why)
						P.hand[#P.hand + 1] = ("%s (%s, cote %s) : %s"):format(u.name, S.store.Name, side == "W" and "ouest" or "est", tostring(why))
					end
				end
			end
			L(("   %s, cote %s : %d unite(s) voisines examinees, %d touchent le groupe"):format(S.store.Name, side == "W" and "ouest" or "est", #units, nTouch))
		end
	end
	P.newBox, P.ops = newBox, opsAll
	P.ext = ext

	-- ---------------- chevauchements nouveaux (compares a l'etat d'avant) et resolution des conflits residuels
	local CELL = 16
	local gone = {}      -- pieces rangees dans _ANCIENNES_ZONES (hors de la scene apres ecriture)
	local ord = {}
	for i, p in allParts do ord[p] = i end
	local function buildGrid(getBox)
		local g = {}
		for _, p in allParts do
			if not gone[p] then
				local b = getBox(p)
				for cx = math.floor(b[1] / CELL), math.floor(b[2] / CELL) do
					for cz = math.floor(b[5] / CELL), math.floor(b[6] / CELL) do
						local k = cx * 100003 + cz
						local c = g[k]
						if not c then c = {}; g[k] = c end
						c[#c + 1] = p
					end
				end
			end
		end
		return g
	end
	local function ovl(a0, a1, b0, b1) return math.min(a1, b1) - math.max(a0, b0) end
	local function changedPieces()
		local t = {}
		for p in newBox do if not gone[p] then t[#t + 1] = p end end
		table.sort(t, function(a, b) return ord[a] < ord[b] end)
		return t
	end
	-- v3 : un contact avec le sol ne compte pas si la piece n'y entre pas plus profond qu'avant
	local gridBeforeRef
	local function gDepth(nn, getBox, grid)
		local b = getBox(nn)
		local best = 0
		for cx = math.floor(b[1] / CELL), math.floor(b[2] / CELL) do
			for cz = math.floor(b[5] / CELL), math.floor(b[6] / CELL) do
				for _, g in grid[cx * 100003 + cz] or {} do
					if groundSet[g] and not gone[g] and g ~= nn then
						local bg = getBox(g)
						if ovl(b[1], b[2], bg[1], bg[2]) > 0.1 and ovl(b[5], b[6], bg[5], bg[6]) > 0.1 then
							local d = math.min(b[4], bg[4]) - math.max(b[3], bg[3])
							if d > best then best = d end
						end
					end
				end
			end
		end
		return best
	end
	local function groundOK(c, o, getBox, grid)
		local gc, go = groundSet[c] == true, groundSet[o] == true
		if gc == go then return false end
		local nn = gc and o or c
		return gDepth(nn, getBox, grid) <= gDepth(nn, function(p) return box[p] end, gridBeforeRef) + 0.05
	end
	local function analyse(getBox, grid, list)
		local res = {}
		for _, c in list do
			if not gone[c] then
				local bc = getBox(c)
				local seen = {}
				for cx = math.floor(bc[1] / CELL), math.floor(bc[2] / CELL) do
					for cz = math.floor(bc[5] / CELL), math.floor(bc[6] / CELL) do
						local cell = grid[cx * 100003 + cz]
						if cell then
							for _, o in cell do
								if o ~= c and not seen[o] and not gone[o] then
									seen[o] = true
									local so, sc = owner[o], owner[c]
									if not (so and so == sc) and not (newBox[o] and ord[o] < ord[c]) then
										local bo = getBox(o)
										if ovl(bc[1], bc[2], bo[1], bo[2]) > 0.1 and ovl(bc[3], bc[4], bo[3], bo[4]) > 0.1 and ovl(bc[5], bc[6], bo[5], bo[6]) > 0.1 and not groundOK(c, o, getBox, grid) then
											local zf_ = false
											for i = 1, 5, 2 do
												if math.abs(bc[i] - bo[i]) < 0.01 or math.abs(bc[i + 1] - bo[i + 1]) < 0.01 then zf_ = true end
											end
											local t = res[c]
											if not t then t = {}; res[c] = t end
											t[o] = zf_ and 2 or 1
										end
									end
								end
							end
						end
					end
				end
			end
		end
		return res
	end
	local function boxBefore(p) return box[p] end
	local function boxAfter(p) return newBox[p] or box[p] end
	local gridBefore = buildGrid(boxBefore)
	gridBeforeRef = gridBefore

	-- outils de resolution : decalage absolu d'une piece depuis sa place d'origine
	local opOf = {}
	for _, op in opsAll do opOf[op.p] = op end
	local function shiftOf(p) local b = newBox[p]; return b and (b[1] - box[p][1]) or 0 end
	local function setShift(p, d)
		local op = opOf[p]
		if op then op.dead = true; opOf[p] = nil end
		if math.abs(d) < 0.005 then
			newBox[p] = nil
		else
			local b = { table.unpack(box[p]) }
			b[1] += d; b[2] += d
			newBox[p] = b
			local nop = { p = p, kind = "shift", d = d }
			opOf[p] = nop
			opsAll[#opsAll + 1] = nop
		end
	end
	-- « entite » d'une piece : la maison ou l'immeuble (Model de 60 studs au plus) qui la contient ; sinon la grappe des pieces
	-- voisines (contact) du meme dossier (toit en deux pans, congeres, cadeaux...)
	local NOSTASH = { Immeubles_Arriere = true, Arriere_Magasins = true, Sol_Greybox = true, MurDeVille = true, Chaussee_Marquage = true, Sol_Z2 = true, Neighborhood_Ground = true, Street_Zone1 = true }
	local entOfPiece = {}
	local function entityOf(o)
		local m = entOfPiece[o]
		if m then return m end
		local ent = { parts = {}, pushed = 0, tries = 0 }
		local u = o
		while u.Parent and u.Parent ~= zf and u.Parent:IsA("Model") and not storeSet[u.Parent] and not protAnc[u.Parent] do
			local e = ext(u.Parent)
			if e and (e[2] - e[1]) <= 60 and (e[6] - e[5]) <= 60 then u = u.Parent else break end
		end
		if u ~= o then
			ent.top = u
			for _, d in u:GetDescendants() do
				if d:IsA("BasePart") and not owner[d] and not protSet[d] then ent.parts[#ent.parts + 1] = d end
			end
		else
			local bo = box[o]
			if (bo[2] - bo[1]) > 40 or (bo[6] - bo[5]) > 40 then
				ent.big = true
				ent.parts[1] = o
			else
				local cand, cb = { o }, { bo }
				for _, s in (o.Parent or zf):GetChildren() do
					if s ~= o and s:IsA("BasePart") and not owner[s] and not protSet[s] and not gone[s] and box[s] then
						local bs = box[s]
						if (bs[2] - bs[1]) <= 40 and (bs[6] - bs[5]) <= 40 and math.abs((bs[1] + bs[2]) / 2 - (bo[1] + bo[2]) / 2) <= 80 and math.abs((bs[5] + bs[6]) / 2 - (bo[5] + bo[6]) / 2) <= 80 then
							cand[#cand + 1] = s; cb[#cb + 1] = bs
						end
					end
				end
				for _, idxs in clusters(cb, 0.1) do
					if table.find(idxs, 1) then
						for _, i in idxs do if #ent.parts < 80 then ent.parts[#ent.parts + 1] = cand[i] end end
						break
					end
				end
				if #ent.parts == 0 then ent.parts[1] = o end
			end
		end
		for _, p in ent.parts do entOfPiece[p] = ent end
		entOfPiece[o] = ent
		return ent
	end
	local function stashable(ent)
		if ent.big or #ent.parts > 250 then return false end
		local top = ent.top or ent.parts[1]
		local a = top.Parent
		while a and a ~= zf do
			if NOSTASH[a.Name] then return false end
			a = a.Parent
		end
		if ent.top then
			if ent.top:FindFirstChildWhichIsA("Humanoid", true) then return false end
			for _, nm in CONTRACT_NAMES do if ent.top:FindFirstChild(nm, true) then return false end end
		end
		for _, p in ent.parts do
			if protSet[p] or Tags:HasTag(p, "NPCStore") then return false end
		end
		return true
	end
	P.stash2 = {}
	local rlog, stats = {}, { push = 0, stash = 0, follow = 0, cancel = 0 }
	local function RL(s) if #rlog < 80 then rlog[#rlog + 1] = s end end
	local function addShift(p, d)
		local op = opOf[p]
		if op and op.kind == "resize" then
			op.x0 += d; op.x1 += d
			local nb = newBox[p]; nb[1] += d; nb[2] += d
		else
			setShift(p, shiftOf(p) + d)
		end
	end
	local function undoPush(ent)
		for _, p in ent.parts do addShift(p, -ent.pushed) end
		ent.pushed = 0
	end
	local function stashEntity(ent, why)
		if not stashable(ent) then return false end
		if ent.pushed ~= 0 then undoPush(ent) end
		for _, p in ent.parts do setShift(p, 0); gone[p] = true end
		if ent.top then P.stash2[#P.stash2 + 1] = ent.top else for _, p in ent.parts do P.stash2[#P.stash2 + 1] = p end end
		stats.stash += 1
		RL(("   RANGE dans _ANCIENNES_ZONES : %s (%s)"):format(ent.top and pathOf(ent.top) or (#ent.parts == 1 and pathOf(ent.parts[1]) or ("%d pieces autour de %s"):format(#ent.parts, pathOf(ent.parts[1]))), why))
		return true
	end
	local pushedBy = {}
	local function pushEntity(ent, push, maxP)
		if maxP and math.abs(ent.pushed + push) > maxP + 0.001 then return false end
		for _, p in ent.parts do
			local b = newBox[p] or box[p]
			if b[1] + push < B0 + 0.05 or b[2] + push > B1 - 0.05 then return false end
		end
		for _, p in ent.parts do addShift(p, push); pushedBy[p] = ent end
		ent.pushed += push
		stats.push += 1
		RL(("   POUSSE d'un bloc de %+.2f : %s"):format(push, ent.top and pathOf(ent.top) or (#ent.parts == 1 and pathOf(ent.parts[1]) or ("%d pieces autour de %s"):format(#ent.parts, pathOf(ent.parts[1])))))
		return true
	end

	local before, after, gridAfter
	local pAtt = {}
	for round = 1, 14 do
		local list = changedPieces()
		before = analyse(boxBefore, gridBefore, list)
		gridAfter = buildGrid(boxAfter)
		after = analyse(boxAfter, gridAfter, list)
		local prs = {}
		for c, t in after do
			for o, f in t do
				if not (before[c] and before[c][o]) then prs[#prs + 1] = { c, o } end
			end
		end
		if #prs == 0 or round == 14 then break end
		table.sort(prs, function(a, b) if ord[a[1]] ~= ord[b[1]] then return ord[a[1]] < ord[b[1]] end return ord[a[2]] < ord[b[2]] end)
		local acted = 0
		for _, pr in prs do
			local c, o = pr[1], pr[2]
			if owner[o] and not owner[c] then c, o = o, c end
			if not gone[c] and not gone[o] and not (owner[c] and owner[o]) then
				local bc, bo = newBox[c] or box[c], newBox[o] or box[o]
				local stillOverlap = ovl(bc[1], bc[2], bo[1], bo[2]) > 0.1 and ovl(bc[3], bc[4], bo[3], bo[4]) > 0.1 and ovl(bc[5], bc[6], bo[5], bo[6]) > 0.1
				local key = ord[o] * 100000 + ord[c]
				pAtt[key] = (pAtt[key] or 0) + 1
				if stillOverlap and pAtt[key] <= 14 and not protSet[o] and not protSet[c] then
					if owner[c] then
						-- le groupe du magasin entre dans une maison voisine : on pousse la maison d'un bloc (jamais le groupe)
						local ent = entityOf(o)
						-- v3 : seules les entites nommees dans RULES peuvent bouger ou etre rangees
						local rule
						local ep = pathOf(ent.top or ent.parts[1]) .. " " .. pathOf(o)
						for _, r in RULES[n] or {} do if ep:find(r.pat, 1, true) then rule = r break end end
						if not rule then
							RL("   SANS REGLE : " .. pathOf(o) .. " (le groupe y entre, aucune regle ne l'autorise a bouger)")
						else
							ent.tries += 1
							local px = ovl(bc[1], bc[2], bo[1], bo[2])
							local sgn = ((bo[1] + bo[2]) < (bc[1] + bc[2])) and -1 or 1
							local ok = false
							if rule.push and ent.tries <= 40 and (ent.pushed == 0 or (ent.pushed > 0) == (sgn > 0)) then ok = pushEntity(ent, sgn * (px + 0.1), rule.max) end
							if not ok and rule.stash then ok = stashEntity(ent, "plus de place a cote du magasin deplace") end
							if not ok then RL("   A LA MAIN : " .. pathOf(o) .. " (ne peut ni bouger ni etre range)") end
							if ok then acted += 1 end
						end
					elseif pushedBy[c] or pushedBy[o] then
						-- une maison poussee tombe sur autre chose : d'abord on laisse en place l'autre piece si elle n'avait glisse que
						-- par gauchissement, sinon on range la maison poussee
						local ent = pushedBy[c] or pushedBy[o]
						local other = pushedBy[c] and o or c
						if not pushedBy[other] and shiftOf(other) ~= 0 and pAtt[key] <= 2 then
							setShift(other, 0)
							stats.cancel += 1
							RL(("   RESTE EN PLACE : %s (gauchissement annule, il gene %s, poussee)"):format(pathOf(other), pathOf(ent.top or ent.parts[1])))
							acted += 1
						else
							local ok = stashEntity(ent, "poussee, elle rentre dans un autre decor")
							if not ok then RL("   A LA MAIN : " .. pathOf(ent.top or ent.parts[1]) .. " (poussee, rentre dans un autre decor)") else acted += 1 end
						end
					else
						local famC, famO = c.Name:match("^([^_]+_[^_]+)"), o.Name:match("^([^_]+_[^_]+)")
						local sameFam = c.Parent == o.Parent and famC ~= nil and famC == famO
						if sameFam then
							-- deux pieces d'un meme ensemble (toit en deux pans...) separees par le gauchissement : l'une suit l'autre
							local sc, so = shiftOf(c), shiftOf(o)
							local follower, leader = o, c
							if math.abs(sc) < math.abs(so) then follower, leader = c, o end
							setShift(follower, shiftOf(leader))
							stats.follow += 1
							RL(("   SUIT : %s suit %s (%+.2f)"):format(pathOf(follower), pathOf(leader), shiftOf(leader)))
							acted += 1
						else
							local back = (shiftOf(c) ~= 0 and not owner[c]) and c or ((shiftOf(o) ~= 0 and not owner[o]) and o or nil)
							if back then
								setShift(back, 0)
								stats.cancel += 1
								RL(("   RESTE EN PLACE : %s (gauchissement annule, il gene %s)"):format(pathOf(back), pathOf(back == c and o or c)))
								acted += 1
							end
						end
					end
				end
			end
		end
		if acted == 0 then break end
	end
	local nNew, nZf, sample = 0, 0, {}
	for c, t in after do
		for o, f in t do
			if not (before[c] and before[c][o]) then
				nNew += 1
				if f == 2 then nZf += 1 end
				if #sample < 14 then sample[#sample + 1] = ("%s <-> %s%s"):format(pathOf(c), pathOf(o), f == 2 and " [z-fighting]" or "") end
			end
		end
	end
	local finalList = changedPieces()
	P.before, P.nNew, P.nZf = before, nNew, nZf
	P.analyse = function(getBox) return analyse(getBox, buildGrid(getBox), finalList) end
	P.gone = gone
	local liveOps = {}
	for _, op in opsAll do if not op.dead then liveOps[#liveOps + 1] = op end end
	P.ops = liveOps
	L(("resolution des conflits : %d maison(s) poussee(s) d'un bloc, %d rangee(s) dans _ANCIENNES_ZONES, %d piece(s) qui suivent leur ensemble, %d gauchissement(s) annule(s)"):format(stats.push, stats.stash, stats.follow, stats.cancel))
	for _, s in rlog do L(s) end
	L(("chevauchements NOUVEAUX apres decalage (pieces changees contre les autres, volume commun > 0,1) : %d dont %d avec une face commune (z-fighting)"):format(nNew, nZf))
	for _, s in sample do L("      " .. s) end
	if nNew > 0 then P.hand[#P.hand + 1] = ("%d chevauchement(s) nouveau(x) : voir la liste ci-dessus"):format(nNew) end

	-- ---------------- 12 studs libres devant chaque vitre
	P.stash = {}
	local stashSet = {}
	for _, S in Ss do
		local wb = box[S.win]
		local x0, x1 = wb[1] + S.dx, wb[2] + S.dx
		local zA, zB
		if S.zs > 0 then zA, zB = S.plane - FRONT_CLEAR, S.plane - 0.6 else zA, zB = -(S.plane - 0.6), -(S.plane - FRONT_CLEAR) end
		local yTop = wb[4]
		local hits, seen = {}, {}
		for cx = math.floor(x0 / CELL), math.floor(x1 / CELL) do
			for cz = math.floor(zA / CELL), math.floor(zB / CELL) do
				for _, o in gridAfter[cx * 100003 + cz] or {} do
					if not seen[o] then
						seen[o] = true
						if not owner[o] and not protSet[o] and o.Transparency < 0.95 then
							local bo = boxAfter(o)
							if bo[4] > 1.2 and ovl(x0, x1, bo[1], bo[2]) > 0.05 and ovl(zA, zB, bo[5], bo[6]) > 0.05 and ovl(0.3, yTop, bo[3], bo[4]) > 0.05 then hits[#hits + 1] = o end
						end
					end
				end
			end
		end
		local units, nHand = {}, 0
		for _, p in hits do
			local u = p
			while u.Parent and u.Parent ~= zf and u.Parent:IsA("Model") and not storeSet[u.Parent] do
				local e = ext(u.Parent)
				if e and (e[2] - e[1]) <= 40 and (e[6] - e[5]) <= 40 then u = u.Parent else break end
			end
			local e = ext(u)
			local bigOrNpc = (e and ((e[2] - e[1]) > 40 or (e[6] - e[5]) > 40)) or (u:IsA("Model") and u:FindFirstChildWhichIsA("Humanoid", true) ~= nil)
			if bigOrNpc then
				if not stashSet[u] then stashSet[u] = true; nHand += 1; P.hand[#P.hand + 1] = ("devant la vitre de %s : %s (trop grand ou PNJ, a deplacer a la main)"):format(S.store.Name, pathOf(u)) end
			elseif not stashSet[u] then
				stashSet[u] = true
				units[#units + 1] = u
			end
		end
		for _, u in units do P.stash[#P.stash + 1] = u end
		L(("%s : devant la vitre (x %.1f..%.1f, %d studs) : %d piece(s) en travers, %d objet(s) a ranger, %d a la main"):format(S.store.Name, x0, x1, FRONT_CLEAR, #hits, #units, nHand))
		for k, u in units do if k <= 10 then L("      a ranger : " .. pathOf(u)) end end
	end

	-- ---------------- reperes (WitnessPaths, TruckSpawn, NightPatrol) qui tomberaient dans un magasin
	local inShop = 0
	local function pointIn(S, pt)
		for _, p in S.leaves do
			local b = newBox[p] or box[p]
			if pt.X > b[1] and pt.X < b[2] and pt.Y > b[3] and pt.Y < b[4] and pt.Z > b[5] and pt.Z < b[6] and p.Transparency < 1 then return p end
		end
	end
	for p in protSet do
		local pts = { p.Position }
		for _, a in p:GetChildren() do if a:IsA("Attachment") then pts[#pts + 1] = a.WorldPosition end end
		for _, pt in pts do
			for _, S in Ss do
				if math.abs(pt.Z) >= S.plane - 2 and pt.Z * S.zs > 0 then
					local hit = pointIn(S, pt)
					if hit then inShop += 1; L(("repere %s tomberait dans %s (%s)"):format(pathOf(p), S.store.Name, pathOf(hit))); P.hand[#P.hand + 1] = "repere dans un magasin : " .. pathOf(p) end
				end
			end
		end
	end
	L(("reperes de jeu proteges examines : %d (tombant dans un magasin : %d)"):format((function() local c = 0 for _ in protSet do c += 1 end return c end)(), inShop))

	-- ---------------- contrat avant
	for _, S in Ss do
		S.cBefore = {}
		for _, nm in CONTRACT_NAMES do
			local c = 0
			for _, d in S.store:GetDescendants() do if d.Name == nm then c += 1 end end
			S.cBefore[nm] = c
		end
	end
	local nShift, nRes = 0, 0
	for _, op in P.ops do if op.kind == "shift" then nShift += 1 else nRes += 1 end end
	L(("plan : %d pieces deplacees avec les groupes, %d module(s) voisin(s) glisses, %d bloc(s) droit(s) voisins etires/raccourcis, %d decor(s) a ranger devant les vitres, %d objet(s) ranges dans _ANCIENNES_ZONES, %d point(s) A LA MAIN"):format(
		(function() local c = 0 for _, S in Ss do c += #S.leaves end return c end)(), nShift, nRes, #P.stash, #P.stash2, #P.hand))
	for _, h in P.hand do L("   A LA MAIN : " .. h) end
	P.ok = true
	return P
end

-- ---------------------------------------------------------------- rayons de la rue vers la vitre
local function rayCheck(S)
	local wb = bounds(S.win)
	local x0, x1, y0, y1 = wb[1] + 0.5, wb[2] - 0.5, wb[3] + 1, wb[4] - 1
	local z = S.win.Position.Z
	local startZ = z - S.zs * 60
	local len = 60 - 0.55
	local blocked, total, names = 0, 0, {}
	for i = 0, RAYS_NX - 1 do
		for j = 0, RAYS_NY - 1 do
			local x = x0 + (x1 - x0) * i / (RAYS_NX - 1)
			local y = y0 + (y1 - y0) * j / (RAYS_NY - 1)
			total += 1
			local origin = Vector3.new(x, y, startZ)
			local dir = Vector3.new(0, 0, S.zs * len)
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			local ignore = {}
			params.FilterDescendantsInstances = ignore
			local hitPart
			for _ = 1, 6 do
				local r = workspace:Raycast(origin, dir, params)
				if not r then break end
				if r.Instance.Transparency >= 0.95 then
					ignore[#ignore + 1] = r.Instance
					params.FilterDescendantsInstances = ignore
				else
					hitPart = r.Instance
					break
				end
			end
			if hitPart then
				blocked += 1
				local nm = hitPart.Name
				if #names < 6 and not table.find(names, nm) then names[#names + 1] = nm end
			end
		end
	end
	return total, blocked, names
end

-- ---------------------------------------------------------------- ecriture d'une zone
applyZone = function(P)
	local n, zf = P.n, P.zf
	local function L(s) note(("   [zone %d] %s"):format(n, s)) end
	CS:SetWaypoint(("MAP014 zone %d avant"):format(n))
	local mb = SSv:FindFirstChild("MapBackups")
	if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SSv end
	local nm, k = ("%s_zone%d_map014"):format(DATE, n), 1
	local base = nm
	while mb:FindFirstChild(nm) do k += 1; nm = base .. "_" .. k end
	local bk = zf:Clone()
	bk.Name = nm
	local nTags = 0
	for _, d in bk:GetDescendants() do
		local t = Tags:GetTags(d)
		if #t > 0 then
			d:SetAttribute("Map014_Tags", table.concat(t, ","))
			for _, tg in t do Tags:RemoveTag(d, tg) end
			nTags += 1
		end
	end
	bk.Parent = mb
	L(("[0] sauvegarde ServerStorage/MapBackups/%s (%d pieces ; tags du contrat retires du clone sur %d objets, notes dans Map014_Tags)."):format(nm, #leafParts(bk), nTags))
	-- groupes, temoins
	for _, S in P.Ss do
		for _, u in S.units do shiftInst(u, S.dx) end
		for _, w in S.wits do shiftInst(w, S.dx) end
		S.store:SetAttribute("Map014_dx", S.dx)
	end
	L(("[1] groupes deplaces : %s"):format((function() local t = {} for _, S in P.Ss do t[#t + 1] = ("%s %+.2f"):format(S.store.Name, S.dx) end return table.concat(t, " ; ") end)()))
	-- voisins
	for _, op in P.ops do
		if not op.dead then
			if op.kind == "shift" then shiftInst(op.p, op.d) else resizeX(op.p, op.x0, op.x1) end
		end
	end
	L(("[2] voisins : %d piece(s) glissee(s) ou etiree(s)."):format(#P.ops))
	-- maisons et decors qui n'ont plus de place : rangees dans ServerStorage/_ANCIENNES_ZONES (attribut OrigParent)
	if #P.stash2 > 0 then
		local an = SSv:FindFirstChild("_ANCIENNES_ZONES")
		if not an then an = Instance.new("Folder"); an.Name = "_ANCIENNES_ZONES"; an.Parent = SSv end
		local sf2 = Instance.new("Folder")
		sf2.Name = nm .. "_ranges"
		for _, u in P.stash2 do
			u:SetAttribute("OrigParent", u.Parent and u.Parent:GetFullName() or "")
			u.Parent = sf2
		end
		sf2.Parent = an
		L(("[2b] %d objet(s) ranges dans ServerStorage/_ANCIENNES_ZONES/%s (attribut OrigParent)."):format(#P.stash2, sf2.Name))
	end
	-- decor devant les vitres
	if STASH_FRONT and #P.stash > 0 then
		local sf = Instance.new("Folder")
		sf.Name = nm .. "_devant_vitres"
		for _, u in P.stash do
			u:SetAttribute("OrigParent", u.Parent and u.Parent:GetFullName() or "")
			u.Parent = sf
		end
		sf.Parent = mb
		L(("[3] %d objet(s) de decor ranges dans MapBackups/%s (attribut OrigParent)."):format(#P.stash, sf.Name))
	end
	zf:SetAttribute("Map014", DATE)
	CS:SetWaypoint(("MAP014 zone %d apres"):format(n))

	-- ---------------- controles apres
	local okAll = true
	for _, S in P.Ss do
		local wb = bounds(S.win)
		local wx = (wb[1] + wb[2]) / 2
		local ecart = P.mid - wx
		local good = math.abs(ecart) <= TOL_FINAL
		if not good then okAll = false end
		L(("[C] %s : vitre x %.2f, milieu %.2f, ecart %+.2f %s"):format(S.store.Name, wx, P.mid, ecart, good and "ok" or "ECART TROP GRAND"))
		local tagged = Tags:HasTag(S.store, "NPCStore") and S.store:GetAttribute("Zone") == n
		local diffs = {}
		for _, name in CONTRACT_NAMES do
			local c = 0
			for _, d in S.store:GetDescendants() do if d.Name == name then c += 1 end end
			if c ~= S.cBefore[name] then diffs[#diffs + 1] = ("%s %d->%d"):format(name, S.cBefore[name], c) end
		end
		L(("[C] %s : tag NPCStore et attribut Zone %s ; objets du contrat %s"):format(S.store.Name, tagged and "conserves" or "PERDUS", #diffs == 0 and "tous presents" or ("DIFFERENTS : " .. table.concat(diffs, ", "))))
		if not tagged or #diffs > 0 then okAll = false end
		local total, blocked, names = rayCheck(S)
		L(("[C] %s : %d rayons de la rue vers la vitre, %d arretes (avant : %d)%s"):format(S.store.Name, total, blocked, S.rBefore or 0, blocked > 0 and (" (" .. table.concat(names, ", ") .. ")") or ""))
		if blocked > (S.rBefore or 0) then okAll = false end
	end
	-- chevauchements apres, vraies boites
	local fresh = {}
	for _, p in P.allParts do fresh[p] = bounds(p) end
	local aft = P.analyse(function(p) return fresh[p] end)
	local nNew, nZf = 0, 0
	for c, t in aft do for o, f in t do if not (P.before[c] and P.before[c][o]) then nNew += 1; if f == 2 then nZf += 1 end end end end
	L(("[C] chevauchements nouveaux mesures apres ecriture : %d dont %d z-fighting (predits : %d et %d)"):format(nNew, nZf, P.nNew, P.nZf))
	if nNew > 0 then okAll = false end
	return okAll
end

-- ---------------------------------------------------------------- deroulement
local plans = {}
for _, n in ZONES do
	note(("2. zone %d"):format(n))
	local ok, res = pcall(planZone, n)
	if not ok then
		note(("   [zone %d] ERREUR pendant la mesure : %s"):format(n, tostring(res)))
	else
		plans[#plans + 1] = res
	end
end

-- rayons avant (information)
for _, P in plans do
	if P.ok and not P.done then
		for _, S in P.Ss do
			local total, blocked, names = rayCheck(S)
			note(("   [zone %d] etat actuel : %s, %d rayons, %d arretes%s"):format(P.n, S.store.Name, total, blocked, blocked > 0 and (" (pieces touchees : " .. table.concat(names, ", ") .. ")") or ""))
			S.rBefore = blocked
		end
	end
end

-- zone 4 : verification seule
if ZONES then
	local B0, B1 = gateX[4], gateX[5]
	if B0 and B1 then
		local mid = (B0 + B1) / 2
		local found = 0
		for _, m in Tags:GetTagged("NPCStore") do
			if m:IsDescendantOf(workspace) and m:GetAttribute("Zone") == 4 then
				local w = m:FindFirstChild("Window")
				if w and w:IsA("BasePart") then found += 1; note(("4. zone 4 : %s vitre x %.2f, milieu %.2f, ecart %+.2f"):format(m.Name, w.Position.X, mid, mid - w.Position.X)) end
			end
		end
		if found == 0 then
			note(("4. zone 4 : pas encore de magasin NPCStore Zone = 4 dans la map ; milieu mesure %.2f ((%.2f + %.2f) / 2) ; les scripts zone4_* centrent les vitres a XC = 1223 (X0 998, X1 1448) : %s"):format(mid, B0, B1, math.abs(mid - 1223) < 0.5 and "coherent" or "ECART avec 1223 : prevenir le Chef"))
		end
	else
		note("4. zone 4 : ZoneGate 4 ou 5 absent, rien a verifier.")
	end
end

-- bilan du plan
local blockers = 0
for _, P in plans do
	if P.ok and not P.done and #P.hand > 0 then blockers += #P.hand end
end
note(("BILAN DU PLAN : %d zone(s) a ecrire, %d point(s) A LA MAIN en tout."):format((function() local c = 0 for _, P in plans do if P.ok and not P.done then c += 1 end end return c end)(), blockers))

if DRY_RUN then
	note("[MAP014] DRY_RUN termine : rien n'a ete ecrit. Lire les listes, recopier le rapport dans MAP-014 et le journal de Studio. S'arreter et prevenir le Chef si : un magasin n'est pas trouve, un groupe sortirait de la zone, un point A LA MAIN apparait, des chevauchements nouveaux > 0, un repere tomberait dans un magasin. Sinon DRY_RUN = false et relancer.")
else
	local done = 0
	for _, P in plans do
		if P.ok and not P.done then
			if #P.hand > 0 and not ALLOW_PARTIAL then
				note(("[zone %d] NON ECRITE : %d point(s) A LA MAIN (voir plus haut)."):format(P.n, #P.hand))
			else
				local ok, res = pcall(applyZone, P)
				if not ok then note(("[zone %d] ERREUR pendant l'ecriture : %s ; annuler (Ctrl+Z, waypoint MAP014 zone %d avant) ou remettre la sauvegarde."):format(P.n, tostring(res), P.n))
				else done += 1; note(("[zone %d] ecrite : controles %s."):format(P.n, res and "ok" or "A REGARDER (voir [C])")) end
			end
		end
	end
	note(("[MAP014] %d zone(s) ecrite(s). save_place, ligne du journal de Studio, captures (vue haute par zone + vue au sol de chaque magasin)."):format(done))
end

-- ContractChecker (lecture)
note("--- ContractChecker ---")
local lines = {}
local conn = LogService.MessageOut:Connect(function(msg, kind)
	if string.find(msg, "[Contrat]", 1, true) then lines[#lines + 1] = { msg = msg, kind = kind } end
end)
local mod = SSS:FindFirstChild("ContractChecker", true)
if not mod then
	conn:Disconnect()
	note("ContractChecker introuvable dans ServerScriptService.")
else
	local ok, err = pcall(function() require(mod).Start() end)
	task.wait(0.5)
	conn:Disconnect()
	if not ok then note("ContractChecker : erreur d'execution : " .. tostring(err)) end
	local red, last = 0, nil
	for _, l in lines do
		local warn = l.kind == Enum.MessageType.MessageWarning or l.kind == Enum.MessageType.MessageError
		if warn then red += 1 end
		if string.find(l.msg, "Contrat :", 1, true) then last = l.msg end
		if warn then note("  ROUGE/ORANGE " .. l.msg) end
	end
	note(("lignes [Contrat] lues : %d ; en rouge ou orange : %d (cible : 0 rouge) ; derniere ligne : %s"):format(#lines, red, last or "(aucune)"))
end
return fin()
