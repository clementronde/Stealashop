-- MAP-033 : MOTEUR COMMUN des scripts map033_z1 a z6 (option B de Clement, 12/12 : zones 150, 300, 300, 330, 360, 390). v2 « COUPE DE BANDE ».
-- Script autonome genere par map033_build.py a partir de map033_engine.luau (gabarit : ne pas le coller tel quel dans Studio).
--
-- PRINCIPE (une zone, dans le DEV, jamais la PROD, Edit sans Play) :
--   La zone garde son entree (ZoneGate_n) ou elle est ; elle se raccourcit de R = L - TARGET studs par la COUPE DE BANDES en x, loin des magasins :
--   wE studs avant le bloc des magasins et wX apres, tels que les vitrines tombent au milieu EXACT de la zone neuve :
--     wE = (cx - B0) - TARGET/2, wX = (B1 - cx) - TARGET/2 (cx = centre x des deux vitrines, mesure ; B0 et B1 = ZoneGate de la zone et de la suivante, ou fin du sol).
--   Pour chaque cote le script CHOISIT 1, 2 ou 3 bandes (largeur totale = le retrait) la ou il y a le moins de decor a perdre, entre les grappes :
--   cout d'une bande = nombre de pieces du decor non contractuel qui touche la bande (plus GAPMIN/2 de chaque cote, pour que ce qui reste
--   ne se touche pas apres la fermeture) ; les repères (les LANDMARKS plus gros decors de la zone) coutent 50 fois plus : on les garde.
--   Tout ce qui touche une bande est RETIRE en entier (la sauvegarde avant_z<n> garde tout, on le retrouve par RESTAURER) :
--   arbres, bancs, caisses, lampadaires, rochers, petites facades et maisons (groupes de pieces qui se touchent, 60 studs au plus).
--   Les sols et pieces longues qui traversent la bande (Part droite : sol, trottoirs, marquages longs, murs tres longs) sont COUPES et se recollent
--   sans trou ; le reste glisse d'un bloc vers l'entree de la zone. Fonds (falaises, skyline, ciel) et reperes (NightPatrol, TruckSpawn, PNJ...) glissent d'apres
--   leur centre sans etre retires. JAMAIS touches : magasins (STORE_*, tag NPCStore), ZoneGate, NightPatrol, TruckSpawn, FortuneVaultSpawn, PlayerPlot, fin de map,
--   PNJ (modeles a Humanoid), tout objet qui chevauche le bloc des magasins ou l'entree/la fin fixes de la zone (ils glissent d'un bloc).
--   Les ZoneGate, NightPatrol_Zn_A/B, murs invisibles et les zones suivantes : map033_translation_suite.luau (apres les scripts de zone).
-- DRY_RUN = true par defaut : rien n'est ecrit (ni sauvegarde). Sauvegarde : ServerStorage/MapBackups/2026-12-12_MAP033_avant_z<n> (tags retires du clone, notes
-- dans l'attribut Map033_Tags). Retour : MODE = "RESTAURER". Attribut Map033_Z<n> sur la zone contre le double passage.
-- Jamais de Lighting, de Script, de Highlight, ni les 4 dossiers d'Ironix, ni les _BENCH_*.
-- ZONE 1 (Marche) : cible 150 studs. Genere par map033_build.py : ne pas modifier ici.
local CFG = { ZONE = 1, TARGET = 150, GAPMIN = 6, FIXED_ENTRY = { "Entree_Londres" }, FIXED_EXIT = { "Amorce_Port" }, SOFT = {  }, SPLIT = { "Immeuble_", "Maison_" } }

local DRY_RUN = true
local MODE = "APPLIQUER"            -- "APPLIQUER" | "RESTAURER"
local ALLOW_TEARS = false           -- true : ecrire meme s'il reste des pieces voisines qui glissent differemment
local ALLOW_NEW_OVERLAPS = false    -- true : ecrire meme avec des chevauchements nouveaux
local ALLOW_LANDMARK_LOSS = false  -- true : ecrire meme si un grand repere est retire
local ALLOW_HEAVY = false           -- true : ecrire meme si plus de MAX_REMOVED_FRAC des pieces du decor sont retirees
local MAX_REMOVED_FRAC = CFG.MAX_REMOVED_FRAC or 0.45
local DEV_PLACE_ID = 131580149465482
local DATE = "2026-12-12"
local MAX_LIST = 40

local N = CFG.ZONE
local TARGET = CFG.TARGET
local GAPMIN = CFG.GAPMIN or 10          -- vide mini entre deux decors voisins apres la fermeture d'une bande (m = GAPMIN / 2 de chaque cote)
local ATOMIC_MAX = CFG.ATOMIC_MAX or 80
local CONT_MIN = CFG.CONT_MIN or 14
local CONT_TALL = CFG.CONT_TALL or 120   -- longueur mini d'une piece HAUTE (mur) coupee et recollee ; en dessous, un mur haut est un decor retirable
local STRUCT_MAX = CFG.STRUCT_MAX or 60  -- taille mini max d'un groupe de pieces qui se touchent (une maison, un decor) : retire en entier
local BAND_MAX_N = CFG.BAND_MAX_N or 3   -- nombre maximal de bandes par cote
local MIN_SEP = CFG.MIN_SEP or 20        -- studs mini entre deux bandes
local APRON = CFG.APRON or 12            -- distance mini entre une bande et le bloc des magasins
local LANDMARKS = CFG.LANDMARKS or 8
local FIXED_WINDOW = CFG.FIXED_WINDOW or 150
local FRONT_CLEAR = 12
local RAYS_NX, RAYS_NY = 21, 15
local TOUCH = 0.3
local CELL = 16
local ATT = "Map033_Z" .. N

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f1(x) return string.format("%.1f", x) end
local function f2(x) return string.format("%.2f", x) end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP033 z%d] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(N, game.PlaceId, DEV_PLACE_ID))
	return fin()
end
if game:GetService("RunService"):IsRunning() then
	note(("[MAP033 z%d] ARRET : Play en cours (Edit seulement)."):format(N))
	return fin()
end
local CS = game:GetService("ChangeHistoryService")
local SSv = game:GetService("ServerStorage")
local Tags = game:GetService("CollectionService")
local mapF = workspace:FindFirstChild("Map")
local zf = mapF and mapF:FindFirstChild("Zone_" .. N)
if not zf then note(("[MAP033 z%d] ARRET : Workspace/Map/Zone_%d absent."):format(N, N)); return fin() end
local BK_NAME = ("%s_MAP033_avant_z%d"):format(DATE, N)

-- PURE-BEGIN
local function ovl(a0, a1, b0, b1) return math.min(a1, b1) - math.max(a0, b0) end

-- cout d'une fenetre [wa, wb] : somme des poids des decors qui la touchent ; un decor « keep » (contrat, magasins, fixes) = interdit (1e12)
local function windowCost(units, wa, wb)
	local c = 0
	for _, u in units do
		if u.xb > wa and u.xa < wb then
			if u.keep then return 1e12 end
			c += u.w
		end
	end
	return c
end

-- choisit 1 a nMax bandes de largeur totale `width`, fenetres [a - m, b + m] dans [lo, hi], separees d'au moins minSep ; cout minimal
local function chooseBands(units, lo, hi, width, m, minSep, nMax)
	if width <= 1e-9 then return { n = 0, bands = {}, cost = 0 } end
	local best
	for n = 1, nMax do
		local wi = width / n
		local chosen, total, ok = {}, 0, true
		for _ = 1, n do
			local bestA, bestC
			local a = lo + m
			while a + wi + m <= hi + 1e-9 do
				local wa, wb = a - m, a + wi + m
				local clash = false
				for _, c in chosen do
					if wa < c.b + m + minSep and wb > c.a - m - minSep then clash = true break end
				end
				if not clash then
					local c = windowCost(units, wa, wb)
					if not bestC or c < bestC - 1e-9 then bestA, bestC = a, c end
				end
				a += 1
			end
			if not bestA or bestC >= 1e11 then ok = false break end
			chosen[#chosen + 1] = { a = bestA, b = bestA + wi, cost = bestC }
			total += bestC
		end
		if ok and (not best or total < best.cost - 1e-9) then best = { n = n, bands = chosen, cost = total } end
	end
	return best
end

-- W(x) : x apres suppression des bandes (triees) ; une piece entierement dans une bande s'effondre sur son bord
local function makeW(bands)
	return function(x)
		local s = 0
		for _, b in bands do
			if x >= b.b then s += b.b - b.a elseif x > b.a then s += x - b.a end
		end
		return x - s
	end
end
-- somme des largeurs des bandes qui finissent avant x
local function cutBefore(bands, x)
	local s = 0
	for _, b in bands do if b.b <= x + 1e-9 then s += b.b - b.a end end
	return s
end
-- PURE-END

-- ---------------------------------------------------------------- outils
local function boundsOf(p)
	local c, s = p.CFrame, p.Size
	local r, u, l = c.RightVector, c.UpVector, c.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	local q = c.Position
	return { q.X - hx, q.X + hx, q.Y - hy, q.Y + hy, q.Z - hz, q.Z + hz }
end
local function isCont(i) return i:IsA("Folder") or i:IsA("Model") end
local function axisX(p)
	local c = p.CFrame
	local function ax(v) return math.abs(v) > 0.9995 or math.abs(v) < 0.0005 end
	local r, u, l = c.RightVector, c.UpVector, c.LookVector
	if not (ax(r.X) and ax(r.Y) and ax(r.Z) and ax(u.X) and ax(u.Y) and ax(u.Z) and ax(l.X) and ax(l.Y) and ax(l.Z)) then return nil end
	if math.abs(r.X) > 0.999 then return "X" elseif math.abs(u.X) > 0.999 then return "Y" elseif math.abs(l.X) > 0.999 then return "Z" end
	return nil
end
local function resizeX(p, nx0, nx1)
	local ax = axisX(p)
	local s, c = p.Size, p.CFrame
	local nl = nx1 - nx0
	if ax == "X" then p.Size = Vector3.new(nl, s.Y, s.Z) elseif ax == "Y" then p.Size = Vector3.new(s.X, nl, s.Z) else p.Size = Vector3.new(s.X, s.Y, nl) end
	p.CFrame = p.CFrame + Vector3.new((nx0 + nx1) / 2 - c.Position.X, 0, 0)
end
local function shiftInst(i, dx)
	local v = Vector3.new(dx, 0, 0)
	if i:IsA("Model") then i:PivotTo(i:GetPivot() + v) elseif i:IsA("BasePart") then i.CFrame = i.CFrame + v end
end
local function nameHas(name, list)
	if not list then return false end
	for _, pat in list do if name == pat or name:find(pat, 1, true) then return true end end
	return false
end
local function pathOf(i) return (i:GetFullName():gsub("^Workspace%.Map%.", "")) end
local function relPath(i)
	local t, a = {}, i
	while a and a ~= zf do t[#t + 1] = a.Name; a = a.Parent end
	return t
end
local function ancestorHas(i, list)
	local a = i
	while a and a ~= zf do
		if nameHas(a.Name, list) then return true end
		a = a.Parent
	end
	return false
end
local POINT_NAMES = { "WitnessPaths", "Witnesses", "Figurants", "Trajets", "Rondes_Nuit", "TruckSpawn", "FortuneVaultSpawn", "NightPatrol", "Passants", "ZoneGate" }
local PROT_TAGS = { "NightPatrol", "ZoneGate", "TruckSpawn", "NightWall", "SafeZone", "FortuneVaultSpawn" }
local CONTRACT_NAMES = { "Window", "WindowFractured", "Shutter", "Door", "Bounds", "GuardSpawn", "SignPart", "InfoPoint", "ReqSignPoint" }

-- ---------------------------------------------------------------- RESTAURER
local MB = SSv:FindFirstChild("MapBackups")
if MODE == "RESTAURER" then
	local bk = MB and MB:FindFirstChild(BK_NAME)
	if not bk then note(("[MAP033 z%d] RESTAURER : sauvegarde %s absente, rien fait."):format(N, BK_NAME)); return fin() end
	note(("[MAP033 z%d] RESTAURER : %s"):format(N, DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRITURE"))
	note(("   la zone actuelle (%d pieces) serait remplacee par la sauvegarde (%d pieces)."):format(#zf:GetDescendants(), #bk:GetDescendants()))
	if DRY_RUN then return fin() end
	CS:SetWaypoint("MAP033 restaurer avant")
	local cp = bk:Clone()
	cp.Name = "Zone_" .. N
	for _, d in cp:GetDescendants() do
		local t = d:GetAttribute("Map033_Tags")
		if t then
			for tg in string.gmatch(t, "[^,]+") do Tags:AddTag(d, tg) end
			d:SetAttribute("Map033_Tags", nil)
		end
	end
	local t0 = cp:GetAttribute("Map033_Tags")
	if t0 then for tg in string.gmatch(t0, "[^,]+") do Tags:AddTag(cp, tg) end; cp:SetAttribute("Map033_Tags", nil) end
	cp:SetAttribute(ATT, nil)
	zf:Destroy()
	cp.Parent = mapF
	CS:SetWaypoint("MAP033 restaurer apres")
	note("   zone restauree depuis la sauvegarde.")
	return fin()
end

note(("[MAP033 z%d] zone %d vers %d studs : %s"):format(N, N, TARGET, DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRITURE"))
if zf:GetAttribute(ATT) then
	note(("ARRET : deja applique (attribut %s = %s). Pour rejouer : MODE = \"RESTAURER\"."):format(ATT, tostring(zf:GetAttribute(ATT))))
	return fin()
end

-- ---------------------------------------------------------------- 1. bornes de la zone
local function gateOf(k)
	for _, g in Tags:GetTagged("ZoneGate") do
		if g:IsDescendantOf(workspace) and g:GetAttribute("Zone") == k then
			if g:IsA("Model") then return g:GetPivot().Position.X elseif g:IsA("BasePart") then return g.Position.X end
		end
	end
	for _, g in workspace:GetDescendants() do
		if g:IsA("Model") and g.Name == "ZoneGate_" .. k then return g:GetPivot().Position.X end
	end
	return nil
end
local B0 = gateOf(N)
local B1
if N < 6 then
	B1 = gateOf(N + 1)
else
	local cf = zf:FindFirstChild("Collision_Fin", true)
	if cf and cf:IsA("BasePart") then B1 = boundsOf(cf)[2] end
end
if not B0 or not B1 then note(("ARRET : ZoneGate %d ou fin de zone introuvable (B0 %s, B1 %s)."):format(N, tostring(B0), tostring(B1))); return fin() end
local L = B1 - B0
note(("1. bornes : ZoneGate_%d x %s ; fin x %s ; longueur mesuree %s (cible %d, a retirer %s)."):format(N, f2(B0), f2(B1), f2(L), TARGET, f2(L - TARGET)))
if L <= TARGET + 0.5 then note("   la zone est deja assez courte : rien a faire."); return fin() end

-- ---------------------------------------------------------------- 2. pieces, boites, magasins
local allParts, box = {}, {}
for _, d in zf:GetDescendants() do
	if d:IsA("BasePart") then allParts[#allParts + 1] = d; box[d] = boundsOf(d) end
end
local ord = {}
for i, p in allParts do ord[p] = i end
note(("2. %d pieces dans Map/Zone_%d."):format(#allParts, N))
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
local function isStore(m) return m:IsA("Model") and (Tags:HasTag(m, "NPCStore") or m.Name:match("^STORE_") ~= nil) end

local stores = {}
for _, m in Tags:GetTagged("NPCStore") do
	if m:IsDescendantOf(zf) and m:GetAttribute("Zone") == N then stores[#stores + 1] = m end
end
table.sort(stores, function(a, b) return a.Name < b.Name end)
if #stores ~= 2 then note(("ARRET : %d magasin(s) NPCStore avec Zone = %d (2 attendus)."):format(#stores, N)); return fin() end
local cxs, Sx0, Sx1 = {}, math.huge, -math.huge
local S = {}
for _, m in stores do
	local win = m:FindFirstChild("Window")
	if not win or not win:IsA("BasePart") then note("ARRET : " .. m.Name .. " sans Window (BasePart)."); return fin() end
	local wb = box[win]
	local e = ext(m)
	S[#S + 1] = { store = m, win = win, cx = (wb[1] + wb[2]) / 2, zs = win.Position.Z >= 0 and 1 or -1, plane = math.abs(win.Position.Z), ext = e, size = win.Size }
	cxs[#cxs + 1] = (wb[1] + wb[2]) / 2
	Sx0 = math.min(Sx0, e[1]); Sx1 = math.max(Sx1, e[2])
end
local cx = (cxs[1] + cxs[2]) / 2
note(("   magasins : %s vitre x %s (%s x %s x %s), %s vitre x %s ; ecart entre les deux %s ; bloc des magasins x %s a %s (%s de large)."):format(
	stores[1].Name, f2(cxs[1]), f2(S[1].size.X), f2(S[1].size.Y), f2(S[1].size.Z), stores[2].Name, f2(cxs[2]), f2(math.abs(cxs[1] - cxs[2])), f1(Sx0), f1(Sx1), f1(Sx1 - Sx0)))
if math.abs(cxs[1] - cxs[2]) > 0.6 then note("   ATTENTION : les deux vitrines ne sont pas alignees en x (> 0,6) : lire les cotes par leur position x (Kiosque en miroir).") end
local wE = (cx - B0) - TARGET / 2
local wX = (B1 - cx) - TARGET / 2
note(("   vitrines au centre x %s ; milieu actuel de la zone %s (ecart %+.2f) ; retrait necessaire : %s avant les magasins, %s apres (total %s)."):format(f2(cx), f2((B0 + B1) / 2), cx - (B0 + B1) / 2, f2(wE), f2(wX), f2(wE + wX)))
if wE < 0 or wX < 0 then note("ARRET : un retrait est negatif : la cible est trop longue pour cette zone decentree. Rien n'a ete touche."); return fin() end


-- ---------------------------------------------------------------- 3. classement des pieces en unites
local CONTRACT_TAGS = { "NPCStore", "PlayerPlot", "ZoneGate", "NightWall", "NightPatrol", "TruckSpawn", "FortuneVaultSpawn", "SafeZone", "Treadmill", "WeaponShop", "AuraShop", "RobuxShop", "PawnShop" }
local function contractTagged(i)
	for _, t in CONTRACT_TAGS do if Tags:HasTag(i, t) then return true end end
	return false
end
local function hasTag(i)
	for _, t in PROT_TAGS do if Tags:HasTag(i, t) then return true end end
	return false
end
local units = {}
local kinds = { store = 0, rigid = 0, cont = 0, soft = 0, point = 0, fix0 = 0, fixR = 0 }
local entryStart, exitEnd = B0, B1
local function addUnit(inst, kind, partsList)
	local e
	if partsList then
		for _, p in partsList do
			local b = box[p]
			if not e then e = { b[1], b[2], b[3], b[4], b[5], b[6] }
			else
				e[1] = math.min(e[1], b[1]); e[2] = math.max(e[2], b[2]); e[3] = math.min(e[3], b[3])
				e[4] = math.max(e[4], b[4]); e[5] = math.min(e[5], b[5]); e[6] = math.max(e[6], b[6])
			end
		end
	else
		e = ext(inst)
	end
	if not e then return nil end
	local u = { inst = inst, kind = kind, e = e, xa = e[1], xb = e[2], cxu = (e[1] + e[2]) / 2 }
	if partsList then u.parts = partsList
	elseif inst:IsA("BasePart") then u.parts = { inst }
	else
		u.parts = {}
		for _, d in inst:GetDescendants() do if d:IsA("BasePart") then u.parts[#u.parts + 1] = d end end
	end
	u.w = math.max(1, #u.parts)
	units[#units + 1] = u
	kinds[kind] += 1
	return u
end
local function isContPart(p, e)
	if p.ClassName ~= "Part" or p.Shape ~= Enum.PartType.Block then return false end
	if not axisX(p) then return false end
	if #Tags:GetTags(p) > 0 then return false end
	for _, c in p:GetChildren() do if c:IsA("SurfaceGui") or c:IsA("Decal") then return false end end
	local len, th = e[2] - e[1], e[4] - e[3]
	if len >= CONT_TALL then return true end                                  -- mur tres long : coupe et recolle
	if e[4] <= 4 and th <= 3 and len >= CONT_MIN then return true end        -- sol, trottoir, bordure basse
	if th <= 0.8 and e[4] <= 1.5 and len >= CONT_MIN then return true end    -- marquage long, dalle mince
	return false
end
-- reperes et PNJ : chaque piece (ou chaque modele a Humanoid) est un point qui glisse d'apres son centre
local function visitPoint(c)
	if c:IsA("BasePart") then addUnit(c, "point"); return end
	if not isCont(c) then return end
	if c:IsA("Model") and c:FindFirstChildWhichIsA("Humanoid", true) then addUnit(c, "point"); return end
	for _, d in c:GetChildren() do visitPoint(d) end
end
local loose = {}
local function visit(inst, mode)
	if inst:IsA("BasePart") then
		local e = ext(inst)
		if not e then return end
		if hasTag(inst) or nameHas(inst.Name, { "NightPatrol_", "TruckSpawn", "FortuneVaultSpawn" }) then addUnit(inst, "point"); return end
		if mode == "soft" then addUnit(inst, "soft"); return end
		if mode == "fix0" or mode == "fixR" then addUnit(inst, mode); return end
		if isContPart(inst, e) then addUnit(inst, "cont"); return end
		loose[#loose + 1] = inst
		return
	end
	if not isCont(inst) then return end
	local e = ext(inst)
	if not e then return end
	if isStore(inst) then addUnit(inst, "store"); return end
	if inst:IsA("Model") and inst:FindFirstChildWhichIsA("Humanoid", true) then addUnit(inst, "point"); return end
	local nm = inst.Name
	if mode == nil then
		if nameHas(nm, POINT_NAMES) then visitPoint(inst); return end
		if nameHas(nm, CFG.FIXED_ENTRY) and e[2] <= B0 + FIXED_WINDOW then mode = "fix0"
		elseif nameHas(nm, CFG.FIXED_EXIT) and e[1] >= B1 - FIXED_WINDOW then mode = "fixR"
		elseif nameHas(nm, CFG.SOFT) then mode = "soft" end
	end
	if mode == "fix0" or mode == "fixR" then
		if inst:IsA("Model") and (e[2] - e[1]) <= ATOMIC_MAX * 2 then addUnit(inst, mode); return end
		for _, c in inst:GetChildren() do visit(c, mode) end
		return
	end
	local split = nameHas(nm, CFG.SPLIT)
	if inst:IsA("Model") and not split and (e[2] - e[1]) <= ATOMIC_MAX then
		addUnit(inst, mode == "soft" and "soft" or "rigid")
		return
	end
	for _, c in inst:GetChildren() do visit(c, mode) end
end
for _, c in zf:GetChildren() do visit(c, nil) end

-- pieces isolees : groupes de pieces qui se touchent (une maison, un decor), 60 studs au plus
do
	local par, gx0, gx1, gz0, gz1 = {}, {}, {}, {}, {}
	local function find(i) while par[i] ~= i do par[i] = par[par[i]]; i = par[i] end return i end
	local grid = {}
	for i, p in loose do
		par[i] = i
		local b = box[p]
		gx0[i], gx1[i], gz0[i], gz1[i] = b[1], b[2], b[5], b[6]
		for cx2 = math.floor((b[1] - TOUCH) / CELL), math.floor((b[2] + TOUCH) / CELL) do
			for cz2 = math.floor((b[5] - TOUCH) / CELL), math.floor((b[6] + TOUCH) / CELL) do
				local key = cx2 * 100003 + cz2
				local c = grid[key]
				if not c then c = {}; grid[key] = c end
				c[#c + 1] = i
			end
		end
	end
	for i, p in loose do
		local b = box[p]
		local seen = {}
		for cx2 = math.floor((b[1] - TOUCH) / CELL), math.floor((b[2] + TOUCH) / CELL) do
			for cz2 = math.floor((b[5] - TOUCH) / CELL), math.floor((b[6] + TOUCH) / CELL) do
				for _, j in grid[cx2 * 100003 + cz2] or {} do
					if j > i and not seen[j] then
						seen[j] = true
						local bj = box[loose[j]]
						if ovl(b[1], b[2], bj[1], bj[2]) >= -TOUCH and ovl(b[3], b[4], bj[3], bj[4]) >= -TOUCH and ovl(b[5], b[6], bj[5], bj[6]) >= -TOUCH then
							local ri, rj = find(i), find(j)
							if ri ~= rj then
								local nx0, nx1 = math.min(gx0[ri], gx0[rj]), math.max(gx1[ri], gx1[rj])
								local nz0, nz1 = math.min(gz0[ri], gz0[rj]), math.max(gz1[ri], gz1[rj])
								if (nx1 - nx0) <= STRUCT_MAX and (nz1 - nz0) <= STRUCT_MAX * 2 then
									par[rj] = ri
									gx0[ri], gx1[ri], gz0[ri], gz1[ri] = nx0, nx1, nz0, nz1
								end
							end
						end
					end
				end
			end
		end
	end
	local groups = {}
	for i, p in loose do
		local r = find(i)
		local g = groups[r]
		if not g then g = {}; groups[r] = g end
		g[#g + 1] = p
	end
	for _, g in groups do
		if #g == 1 then addUnit(g[1], "rigid") else addUnit(nil, "rigid", g) end
	end
end
for _, u in units do
	if u.kind == "fix0" then entryStart = math.max(entryStart, u.xb) end
	if u.kind == "fixR" then exitEnd = math.min(exitEnd, u.xa) end
end
-- decors a ne jamais retirer (keep) : contrat, bloc des magasins, entree et fin fixes
local nKeep = 0
for _, u in units do
	u.keep = (u.kind == "store" or u.kind == "fix0" or u.kind == "fixR")
	if u.kind == "rigid" then
		if u.xb > Sx0 - 2 and u.xa < Sx1 + 2 then u.keep = true end
		if u.xa < entryStart + 1 or u.xb > exitEnd - 1 then u.keep = true end
		if not u.keep then
			for _, p in u.parts do if contractTagged(p) then u.keep = true break end end
		end
	end
	if u.keep and u.kind == "rigid" then nKeep += 1 end
end
-- reperes de la zone : les LANDMARKS plus gros decors comptent 50 fois plus
local rig = {}
for _, u in units do if u.kind == "rigid" and not u.keep then rig[#rig + 1] = u end end
local function volOf(u) return (u.e[2] - u.e[1]) * (u.e[6] - u.e[5]) * math.max(1, u.e[4]) end
table.sort(rig, function(a1, b1) return volOf(a1) > volOf(b1) end)
local landmarks = {}
for i = 1, math.min(LANDMARKS, #rig) do rig[i].w = rig[i].w * 50; rig[i].landmark = true; landmarks[#landmarks + 1] = rig[i] end
local function nameStem(u)
	local nm = u.inst and u.inst.Name or (u.parts[1] and u.parts[1].Name) or "?"
	return (nm:gsub("[_%d]+$", ""))
end
note(("3. unites : %d magasins, %d decors retirables ou fixes (%d « keep » : sur le bloc des magasins ou fixes), %d pieces longues coupables, %d decors de fond, %d reperes/PNJ, %d fixes a l'entree, %d fixes a la fin ; plage x %s a %s ; magasins x %s a %s."):format(
	kinds.store, kinds.rigid, nKeep, kinds.cont, kinds.soft, kinds.point, kinds.fix0, kinds.fixR, f1(entryStart), f1(exitEnd), f1(Sx0), f1(Sx1)))
do
	local t = {}
	for i = 1, math.min(6, #landmarks) do t[#t + 1] = ("%s (%d pieces, x %s a %s)"):format(nameStem(landmarks[i]), #landmarks[i].parts, f1(landmarks[i].xa), f1(landmarks[i].xb)) end
	note("   grands reperes gardes (jamais retires) : " .. table.concat(t, " ; "))
end

-- ---------------------------------------------------------------- 4. choix des bandes
local m = GAPMIN / 2
local costUnits = {}
for _, u in units do
	if u.kind == "rigid" or u.kind == "store" or u.kind == "fix0" or u.kind == "fixR" then
		costUnits[#costUnits + 1] = { xa = u.xa, xb = u.xb, w = u.w, keep = u.keep }
	end
end
local bandsE = chooseBands(costUnits, entryStart, Sx0 - APRON, wE, m, MIN_SEP, BAND_MAX_N)
local bandsX = chooseBands(costUnits, Sx1 + APRON, exitEnd, wX, m, MIN_SEP, BAND_MAX_N)
local function bandLine(label, r, w)
	if not r then return ("   %s : AUCUNE bande de %s studs possible sans toucher un decor interdit (plage trop etroite ou occupee par un repere)."):format(label, f1(w)) end
	local t = {}
	for _, b in r.bands do t[#t + 1] = ("x %s a %s (%s)"):format(f1(b.a), f1(b.b), f1(b.b - b.a)) end
	return ("   %s : %d bande(s) %s ; pieces de decor perdues (poids) %s"):format(label, r.n, table.concat(t, " ; "), f1(r.cost))
end
note("4. bandes choisies (plus bas cout, une fenetre de " .. f1(m) .. " studs de garde de chaque cote) :")
note(bandLine("avant les magasins", bandsE, wE))
note(bandLine("apres les magasins", bandsX, wX))
local bands = {}
local noBands = not bandsE or not bandsX
if not noBands then
	for _, b in bandsE.bands do bands[#bands + 1] = b end
	for _, b in bandsX.bands do bands[#bands + 1] = b end
	table.sort(bands, function(p1, p2) return p1.a < p2.a end)
end
local Lnew = L - wE - wX
local Wf = noBands and function(x) return x end or makeW(bands)

-- ---------------------------------------------------------------- 5. plan : retires, coupes, glissements
local shiftOf, resizeOf, dead = {}, {}, {}
local removedUnits, removedParts = {}, 0
local cutN, cutGone = 0, 0
local totalDecorParts = 0
for _, u in units do if u.kind == "rigid" then totalDecorParts += #u.parts end end
if not noBands then
	for _, u in units do
		local k = u.kind
		if k == "rigid" then
			local hit = false
			for _, b in bands do if u.xb > b.a - m and u.xa < b.b + m then hit = true break end end
			if hit and not u.keep then
				removedUnits[#removedUnits + 1] = u
				removedParts += #u.parts
				for _, p in u.parts do dead[p] = true end
			else
				u.s = -cutBefore(bands, u.cxu)
				for _, p in u.parts do shiftOf[p] = u.s end
			end
		elseif k == "store" then u.s = -cutBefore(bands, u.cxu); for _, p in u.parts do shiftOf[p] = u.s end
		elseif k == "fix0" then u.s = 0
		elseif k == "fixR" then u.s = -(wE + wX); for _, p in u.parts do shiftOf[p] = u.s end
		elseif k == "soft" or k == "point" then
			u.s = Wf(u.cxu) - u.cxu
			for _, p in u.parts do shiftOf[p] = u.s end
		elseif k == "cont" then
			local p = u.inst
			local nx0, nx1 = Wf(u.xa), Wf(u.xb)
			if nx1 - nx0 < 0.05 then
				dead[p] = true; cutGone += 1
			elseif math.abs(nx0 - u.xa) > 0.001 or math.abs(nx1 - u.xb) > 0.001 then
				resizeOf[p] = { nx0, nx1 }; cutN += 1
			end
		end
	end
end
-- liste de ce qui est retire (nom, nombre)
local agg, aggOrder = {}, {}
for _, u in removedUnits do
	local s = nameStem(u)
	local a2 = agg[s]
	if not a2 then a2 = { n = 0, parts = 0 }; agg[s] = a2; aggOrder[#aggOrder + 1] = s end
	a2.n += 1; a2.parts += #u.parts
end
table.sort(aggOrder, function(p1, p2) return agg[p1].parts > agg[p2].parts end)
local frac = totalDecorParts > 0 and removedParts / totalDecorParts or 0
note(("5. plan : %d decor(s) retire(s) (%d pieces sur %d de decor, %.0f %%) ; %d pieces de sol ou de mur coupees (rejointes), %d reduites a rien."):format(#removedUnits, removedParts, totalDecorParts, frac * 100, cutN, cutGone))
for i, s in aggOrder do
	if i <= 25 then note(("      retire : %s x %d (%d pieces)"):format(s, agg[s].n, agg[s].parts)) end
end
if #aggOrder > 25 then note(("      ... et %d autres noms"):format(#aggOrder - 25)) end

local lostLandmarks = 0
for _, u in removedUnits do if u.landmark then lostLandmarks += 1 end end
-- boites apres
local after = {}
local moved = {}
for _, p in allParts do
	local bb = box[p]
	if not dead[p] then
		local r = resizeOf[p]
		local s = shiftOf[p] or 0
		if r then after[p] = { r[1], r[2], bb[3], bb[4], bb[5], bb[6] }; moved[p] = true
		else
			after[p] = { bb[1] + s, bb[2] + s, bb[3], bb[4], bb[5], bb[6] }
			if math.abs(s) > 0.001 then moved[p] = true end
		end
	end
end

-- ---------------------------------------------------------------- 6. controles virtuels
local function buildGrid(getBox, filter)
	local g = {}
	for _, p in allParts do
		local bb = getBox(p)
		if bb and (not filter or filter(p)) then
			for cx2 = math.floor(bb[1] / CELL), math.floor(bb[2] / CELL) do
				for cz2 = math.floor(bb[5] / CELL), math.floor(bb[6] / CELL) do
					local key = cx2 * 100003 + cz2
					local c = g[key]
					if not c then c = {}; g[key] = c end
					c[#c + 1] = p
				end
			end
		end
	end
	return g
end
local function neighbours(g, bb)
	local seen, res = {}, {}
	for cx2 = math.floor(bb[1] / CELL), math.floor(bb[2] / CELL) do
		for cz2 = math.floor(bb[5] / CELL), math.floor(bb[6] / CELL) do
			for _, o in g[cx2 * 100003 + cz2] or {} do
				if not seen[o] then seen[o] = true; res[#res + 1] = o end
			end
		end
	end
	return res
end
local function relShift(p, q)
	local sp = resizeOf[p] and 1e6 or (shiftOf[p] or 0)
	local sq = resizeOf[q] and 1e6 or (shiftOf[q] or 0)
	return (resizeOf[p] ~= nil) or (resizeOf[q] ~= nil) or math.abs(sp - sq) > 0.01
end
local gridAfter = buildGrid(function(p) return after[p] end)
local gridBefore = buildGrid(function(p) return box[p] end)
local ownerOf = {}
for _, u in units do for _, p in u.parts do ownerOf[p] = u end end
local softKind = { soft = true, point = true }
local softOv = 0
local newOv, newZf, ovList = 0, 0, {}
local tears, tearList = 0, {}
for _, p in allParts do
	if moved[p] and after[p] then
		local ba = after[p]
		for _, q in neighbours(gridAfter, ba) do
			if q ~= p and after[q] and (not moved[q] or ord[q] > ord[p]) and ownerOf[p] ~= ownerOf[q] and relShift(p, q) then
				local qa = after[q]
				if ovl(ba[1], ba[2], qa[1], qa[2]) > 0.1 and ovl(ba[3], ba[4], qa[3], qa[4]) > 0.1 and ovl(ba[5], ba[6], qa[5], qa[6]) > 0.1 then
					local pb, qb = box[p], box[q]
					if not (ovl(pb[1], pb[2], qb[1], qb[2]) > 0.1 and ovl(pb[3], pb[4], qb[3], qb[4]) > 0.1 and ovl(pb[5], pb[6], qb[5], qb[6]) > 0.1) then
						local kp, kq = ownerOf[p] and ownerOf[p].kind, ownerOf[q] and ownerOf[q].kind
						if softKind[kp] or softKind[kq] then
							softOv += 1
							continue
						end
						newOv += 1
						local zfig = false
						for i = 1, 5, 2 do if math.abs(ba[i] - qa[i]) < 0.01 or math.abs(ba[i + 1] - qa[i + 1]) < 0.01 then zfig = true end end
						if zfig then newZf += 1 end
						if #ovList < MAX_LIST then ovList[#ovList + 1] = ("%s <-> %s%s"):format(pathOf(p), pathOf(q), zfig and " [z-fighting]" or "") end
					end
				end
			end
		end
	end
end
-- pieces « a cheval » : deux decors rigides qui se touchaient et ne glissent plus pareil
for _, p in allParts do
	local up = ownerOf[p]
	if up and (up.kind == "rigid" or up.kind == "store") and after[p] then
		local bb = box[p]
		for _, q in neighbours(gridBefore, bb) do
			local uq = ownerOf[q]
			if q ~= p and ord[q] > ord[p] and uq and uq ~= up and (uq.kind == "rigid" or uq.kind == "store") and after[q] then
				local qb = box[q]
				if ovl(bb[1], bb[2], qb[1], qb[2]) >= -TOUCH and ovl(bb[3], bb[4], qb[3], qb[4]) >= -TOUCH and ovl(bb[5], bb[6], qb[5], qb[6]) >= -TOUCH then
					if math.abs((shiftOf[p] or 0) - (shiftOf[q] or 0)) > 0.05 then
						tears += 1
						if #tearList < MAX_LIST then tearList[#tearList + 1] = ("%s (%+.2f) <-> %s (%+.2f)"):format(pathOf(p), shiftOf[p] or 0, pathOf(q), shiftOf[q] or 0) end
					end
				end
			end
		end
	end
end
note(("6. controles virtuels : chevauchements NOUVEAUX %d dont %d avec face commune (z-fighting) [%d autres avec du decor de fond ou un repere : informatif] ; pieces a cheval (2 decors qui se touchaient et glissent differemment) : %d."):format(newOv, newZf, softOv, tears))
for _, s in ovList do note("      chevauche : " .. s) end
for _, s in tearList do note("      a cheval : " .. s) end

-- 12 studs libres devant chaque vitre (nouveaux obstacles)
local frontNew = 0
for _, st in S do
	local wb = box[st.win]
	local sh = shiftOf[st.win] or 0
	local x0, x1 = wb[1] + sh, wb[2] + sh
	local zA, zB
	if st.zs > 0 then zA, zB = st.plane - FRONT_CLEAR, st.plane - 0.6 else zA, zB = -(st.plane - 0.6), -(st.plane - FRONT_CLEAR) end
	local hits = {}
	local probe = { x0, x1, 0.3, wb[4], zA, zB }
	for _, o in neighbours(gridAfter, probe) do
		local ob = after[o]
		if ob and not (ownerOf[o] and ownerOf[o].kind == "store") and o.Transparency < 0.95 and ob[4] > 1.2 and not hasTag(o) then
			if ovl(x0, x1, ob[1], ob[2]) > 0.05 and ovl(zA, zB, ob[5], ob[6]) > 0.05 and ovl(0.3, wb[4], ob[3], ob[4]) > 0.05 then
				if math.abs((shiftOf[o] or 0) - sh) > 0.01 or resizeOf[o] then hits[#hits + 1] = o end
			end
		end
	end
	frontNew += #hits
	note(("   devant la vitre de %s (x %s a %s, %d studs libres) : %d piece(s) nouvelle(s) en travers%s"):format(st.store.Name, f1(x0), f1(x1), FRONT_CLEAR, #hits, #hits > 0 and (" ex. " .. pathOf(hits[1])) or ""))
end
-- sol : trous (echantillons de la rue et des deux trottoirs)
local function holes(getBox, xa, xb)
	local n, list = 0, {}
	local g = buildGrid(getBox, function(p) local bb = getBox(p); return bb and bb[4] >= -2 and bb[4] <= 3.5 and (bb[2] - bb[1]) >= 6 and (bb[6] - bb[5]) >= 6 end)
	local x = xa + 1
	while x < xb do
		for _, z in { -90, -30, 0, 30, 90 } do
			local covered = false
			for _, o in g[math.floor(x / CELL) * 100003 + math.floor(z / CELL)] or {} do
				local bb = getBox(o)
				if bb and x >= bb[1] and x <= bb[2] and z >= bb[5] and z <= bb[6] then covered = true break end
			end
			if not covered then n += 1; if #list < 8 then list[#list + 1] = ("x %s z %d"):format(f1(x), z) end end
		end
		x += 2
	end
	return n, list
end
local hB, hBl = holes(function(p) return box[p] end, B0, B1)
local hA, hAl = holes(function(p) return after[p] end, B0, B0 + Lnew)
note(("   jonctions de sol : %d echantillon(s) sans sol avant (zone de %s), %d apres (zone de %s)%s"):format(hB, f1(L), hA, f1(Lnew), hA > hB and (" ; NOUVEAUX TROUS : " .. table.concat(hAl, ", ")) or " : pas de trou nouveau"))
for _, st in S do
	local newCx = st.cx + (shiftOf[st.win] or 0)
	local newMid = B0 + Lnew / 2
	note(("   centrage : %s vitre x %s -> %s ; milieu de la zone neuve %s ; ecart %+.2f %s"):format(st.store.Name, f2(st.cx), f2(newCx), f2(newMid), newMid - newCx, math.abs(newMid - newCx) <= 0.5 and "ok" or "HORS TOLERANCE"))
end

-- rayons de la rue vers la vitre (etat actuel = reference)
local function rayCheck(st)
	local wb = boundsOf(st.win)
	local x0, x1, y0, y1 = wb[1] + 0.5, wb[2] - 0.5, wb[3] + 1, wb[4] - 1
	local z = st.win.Position.Z
	local startZ = z - st.zs * 60
	local blocked, total = 0, 0
	for i = 0, RAYS_NX - 1 do
		for j = 0, RAYS_NY - 1 do
			local x = x0 + (x1 - x0) * i / (RAYS_NX - 1)
			local y = y0 + (y1 - y0) * j / (RAYS_NY - 1)
			total += 1
			local origin = Vector3.new(x, y, startZ)
			local dir = Vector3.new(0, 0, st.zs * (60 - 0.55))
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			local ignore = {}
			params.FilterDescendantsInstances = ignore
			local hitPart
			for _ = 1, 6 do
				local r = workspace:Raycast(origin, dir, params)
				if not r then break end
				if r.Instance.Transparency >= 0.95 then ignore[#ignore + 1] = r.Instance; params.FilterDescendantsInstances = ignore
				else hitPart = r.Instance; break end
			end
			if hitPart then blocked += 1 end
		end
	end
	return total, blocked
end
for _, st in S do
	local t, bl = rayCheck(st)
	st.rBefore = bl
	note(("   rayons avant (etat actuel) : %s, %d rayons de la rue vers la vitre, %d arretes."):format(st.store.Name, t, bl))
end
-- contrat avant
for _, st in S do
	st.cBefore = {}
	for _, nm in CONTRACT_NAMES do
		local c = 0
		for _, d in st.store:GetDescendants() do if d.Name == nm then c += 1 end end
		st.cBefore[nm] = c
	end
	st.nDesc = #st.store:GetDescendants()
	st.winSize = st.win.Size
	st.flo = st.store:FindFirstChild("Floor")
	st.floSize = st.flo and st.flo:IsA("BasePart") and st.flo.Size or nil
end

-- ---------------------------------------------------------------- 7. decision
local refus = {}
if noBands then refus[#refus + 1] = "aucune bande possible (plage trop etroite ou occupee par un repere)" end
if frac > MAX_REMOVED_FRAC and not ALLOW_HEAVY then refus[#refus + 1] = ("%.0f %% du decor retire (plus de %.0f %%, ALLOW_HEAVY = false)"):format(frac * 100, MAX_REMOVED_FRAC * 100) end
if lostLandmarks > 0 and not ALLOW_LANDMARK_LOSS then refus[#refus + 1] = ("%d grand(s) repere(s) retire(s)"):format(lostLandmarks) end
if tears > 0 and not ALLOW_TEARS then refus[#refus + 1] = ("%d piece(s) a cheval (ALLOW_TEARS = false)"):format(tears) end
if newOv > 0 and not ALLOW_NEW_OVERLAPS then refus[#refus + 1] = ("%d chevauchement(s) nouveau(x) (ALLOW_NEW_OVERLAPS = false)"):format(newOv) end
if frontNew > 0 then refus[#refus + 1] = ("%d piece(s) nouvelle(s) devant une vitre"):format(frontNew) end
if hA > hB then refus[#refus + 1] = "nouveaux trous dans le sol" end
note("7. decision : " .. (#refus == 0 and "ECRITURE possible." or ("ECRITURE REFUSEE : " .. table.concat(refus, " ; "))))
if DRY_RUN then
	note(("[MAP033 z%d] DRY_RUN termine : rien n'a ete ecrit."):format(N))
	return fin()
end
if #refus > 0 then
	note(("[MAP033 z%d] ARRET : rien n'a ete ecrit (raisons ci-dessus)."):format(N))
	return fin()
end

-- ---------------------------------------------------------------- 8. ECRITURE
CS:SetWaypoint(("MAP033 z%d avant"):format(N))
if not MB then MB = Instance.new("Folder"); MB.Name = "MapBackups"; MB.Parent = SSv end
local bkName, kk = BK_NAME, 1
while MB:FindFirstChild(bkName) do kk += 1; bkName = BK_NAME .. "_" .. kk end
local bk = zf:Clone()
bk.Name = bkName
local nTags = 0
local function untag(d)
	local t = Tags:GetTags(d)
	if #t > 0 then
		d:SetAttribute("Map033_Tags", table.concat(t, ","))
		for _, tg in t do Tags:RemoveTag(d, tg) end
		nTags += 1
	end
end
untag(bk)
for _, d in bk:GetDescendants() do untag(d) end
bk.Parent = MB
note(("8. sauvegarde : ServerStorage/MapBackups/%s (%d pieces ; tags retires du clone sur %d objets, notes dans Map033_Tags)."):format(bkName, #bk:GetDescendants(), nTags))
local nShift, nResize, nDel, nRem = 0, 0, 0, 0
local removedNames = {}
for _, s in aggOrder do removedNames[#removedNames + 1] = ("%s x%d"):format(s, agg[s].n) end
for _, u in removedUnits do
	if u.inst then
		if u.inst.Parent then u.inst:Destroy(); nRem += 1 end
	else
		for _, p in u.parts do if p.Parent then p:Destroy() end end
		nRem += 1
	end
end
for _, u in units do
	if u.kind ~= "cont" and u.kind ~= "rigid_removed" and not (u.parts[1] and dead[u.parts[1]]) and math.abs(u.s or 0) > 0.0005 then
		if u.inst then shiftInst(u.inst, u.s) else for _, p in u.parts do shiftInst(p, u.s) end end
		nShift += 1
	end
end
for p, r in resizeOf do resizeX(p, r[1], r[2]); nResize += 1 end
for p in dead do if p.Parent then p:Destroy(); nDel += 1 end end
zf:SetAttribute(ATT, f2(Lnew))
zf:SetAttribute("Map033_Lold", L)
zf:SetAttribute("Map033_B0", B0)
zf:SetAttribute("Map033_B1old", B1)
zf:SetAttribute("Map033_RetraitAvant", wE)
zf:SetAttribute("Map033_RetraitApres", wX)
zf:SetAttribute("Map033_Retires", table.concat(removedNames, ", "))
CS:SetWaypoint(("MAP033 z%d apres"):format(N))
note(("   %d unites glissees, %d pieces coupees et rejointes, %d decors retires (%d pieces de sol ou de mur supprimees)."):format(nShift, nResize, nRem, nDel))

-- controles apres
local okAll = true
local newMid = B0 + Lnew / 2
for _, st in S do
	local wb = boundsOf(st.win)
	local wx = (wb[1] + wb[2]) / 2
	local good = math.abs(newMid - wx) <= 0.5
	if not good then okAll = false end
	local diffs = {}
	for _, nm in CONTRACT_NAMES do
		local c = 0
		for _, d in st.store:GetDescendants() do if d.Name == nm then c += 1 end end
		if c ~= st.cBefore[nm] then diffs[#diffs + 1] = ("%s %d->%d"):format(nm, st.cBefore[nm], c) end
	end
	local tagOk = Tags:HasTag(st.store, "NPCStore") and st.store:GetAttribute("Zone") == N
	local sizeOk = (st.win.Size - st.winSize).Magnitude < 0.01 and ((not st.floSize) or (st.flo.Size - st.floSize).Magnitude < 0.01) and #st.store:GetDescendants() == st.nDesc
	local tt, bl = rayCheck(st)
	if not (tagOk and sizeOk and #diffs == 0) or bl > st.rBefore then okAll = false end
	note(("[C] %s : vitre x %s, milieu %s, ecart %+.2f %s ; tag et Zone %s ; contrat %s ; tailles et nombre de pieces %s ; %d rayons, %d arretes (avant %d)."):format(
		st.store.Name, f2(wx), f2(newMid), newMid - wx, good and "ok" or "HORS TOLERANCE", tagOk and "conserves" or "PERDUS",
		#diffs == 0 and "complet" or table.concat(diffs, ", "), sizeOk and "inchanges" or "DIFFERENTS", tt, bl, st.rBefore))
end
local fresh = {}
for _, p in allParts do if p.Parent then fresh[p] = boundsOf(p) end end
local nOv2 = 0
local gridNow = buildGrid(function(p) return fresh[p] end)
for _, p in allParts do
	if moved[p] and fresh[p] then
		local ba = fresh[p]
		for _, q in neighbours(gridNow, ba) do
			if q ~= p and fresh[q] and (not moved[q] or ord[q] > ord[p]) and ownerOf[p] ~= ownerOf[q] and relShift(p, q) then
				local qa = fresh[q]
				if ovl(ba[1], ba[2], qa[1], qa[2]) > 0.1 and ovl(ba[3], ba[4], qa[3], qa[4]) > 0.1 and ovl(ba[5], ba[6], qa[5], qa[6]) > 0.1 then
					local pb, qb = box[p], box[q]
					if not (ovl(pb[1], pb[2], qb[1], qb[2]) > 0.1 and ovl(pb[3], pb[4], qb[3], qb[4]) > 0.1 and ovl(pb[5], pb[6], qb[5], qb[6]) > 0.1) then nOv2 += 1 end
				end
			end
		end
	end
end
note(("[C] chevauchements nouveaux mesures apres ecriture : %d (predits : %d)."):format(nOv2, newOv))
if nOv2 > 0 then okAll = false end
local nHl, nSc = 0, 0
for _, d in zf:GetDescendants() do
	if d:IsA("Highlight") then nHl += 1 end
	if d:IsA("LuaSourceContainer") then nSc += 1 end
end
note(("[C] Highlight %d, scripts %d dans la zone (doivent rester a leur valeur d'avant : 0 et 0 attendus)."):format(nHl, nSc))
note(("[MAP033 z%d] ECRITURE faite, longueur %s : %s. Puis : save_place, map033_translation_suite.luau (quand les 5 zones sont faites), ligne du journal de Studio."):format(N, f2(Lnew), okAll and "controles OK" or "CONTROLES A REVOIR (voir [C])"))
return fin()
