--!nocheck
-- zone5_07 : 2 RETOUCHES DE DA sur la zone 5 (Espace, x 1448 a 1938), validees par le Chef de projet le 10/12 (revue des captures v5).
--   1. Les blocs des cotes (Skyline/Proche_N_* et Proche_S_*, poses par zone5_01, retouches par zone56_06) se repetent a l'identique : 8 des 12 recoivent un couronnement different,
--      en alternance, sans toucher a leur corps (Corps, Bande, Bande2, grand hublot et liseré de zone56_06 restent en place) :
--        silhouette A : toit en dome bas a facettes (2 etages a 10 puis 8 pans, argent #D4D1CB et lilas #A98CB0) avec une antenne a pointe d'accent ;
--        silhouette B : toit en gradins (3 marches en retrait, indigo #5B4A8A, lilas #A98CB0, argent #D4D1CB) avec une petite parabole inclinee vers la rue ;
--        les 4 autres blocs gardent leur toit actuel. Pour les 8 blocs changes, les anciens elements de toit de zone5_01 (Dome, Dome_Socle, Antenne, Antenne_Pointe, Etage, Cuve, Disque, Pied,
--        Disque_Dome) sont RANGES dans la sauvegarde : ils se chevaucheraient avec le nouveau couronnement.
--      Rien ne depasse l'emprise du bloc (x et z) plus 2. Neon seulement sur une petite pointe d'antenne (accent lime ou orange), jamais en grande surface.
--   2. Les petits tas de cubes violets (Sol/Roche_<i>_<k> de zone5_01 : 3 blocs Granite indigo ou lilas par tas, qui jurent avec le decor lisse) sont RANGES dans la sauvegarde ;
--      chaque bloc est remplace par UN rocher a facettes (base inclinee, facette tournee de 28 degres, flanc en biseau) de meme emprise a +-20 %, en indigo #5B4A8A / #4E4078 et lilas #A98CB0,
--      matiere Slate ou Basalt. Ne touche pas aux rochers des grappes A et B de zone5_04 (Retouches_04/Grappe_B/Rocher*, Roche8_*), ni au cratere, ni a l'epee plasma.
-- MODE "POSER" ou "RESTAURER". DRY_RUN = true d'abord : tout est construit dans Workspace/_Z5_07_BUILD, controle (C1 a C8), puis DETRUIT ; rien n'est ecrit dans Map.
-- ECRITURE : sauvegarde ServerStorage/MapBackups/2026-12-10_zone5_07 (dossier Ranges : chaque objet range porte OrigParent et OrigColor), puis Map/Zone_5/Retouches_07 (notre dossier).
-- Idempotent : [DEJA] si Retouches_07 existe. RESTAURER remet les objets ranges et detruit seulement Zone_5/Retouches_07.
-- Edit seulement, place DEV seulement, jamais Lighting, aucun Script, aucun Highlight, aucune lumiere. Rien dans les salles ni devant les vitres. Au plus 200 pieces neuves.
-- A lancer en Edit, SANS Play, par l'executant Studio avec le jeton, apres zone5_04 et zone56_06.

local MODE = "POSER"            -- "POSER" ou "RESTAURER"
local DRY_RUN = true
local DATE = "2026-12-10"
local STEP = "zone5_07"
local BK_NAME = "2026-12-10_zone5_07"
local DEV_PLACE_ID = 131580149465482
local RFN = "Retouches_07"
local TMP = "_Z5_07_BUILD"
local ZW = 120.375                   -- plan de la vitre
local PLAN = -0.375                  -- plan de facade
local MAX_PIECES = 200
local STEP_E = 0.03                  -- ecart entre faces de meme sens (0,025 au moins)
local ECART_MIN = 0.025
local GAP = 40
local Z5 = { x0 = 1448, x1 = 1938, xc = 1693 }

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f(n) return n and ("%.2f"):format(n) or "-" end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[Z5 07] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
if MODE ~= "POSER" and MODE ~= "RESTAURER" then note("ARRET : MODE doit valoir POSER ou RESTAURER."); return fin() end
if game:GetService("RunService"):IsRunning() then note("[Z5 07] ARRET : Play en cours, le script ne tourne qu'en Edit."); return fin() end
local SS = game:GetService("ServerStorage")
local CH = game:GetService("ChangeHistoryService")
local Tags = game:GetService("CollectionService")
local map = workspace:FindFirstChild("Map")
local z5 = map and map:FindFirstChild("Zone_5")
if not z5 then note("[Z5 07] ARRET : Map/Zone_5 absent."); return fin() end
note(("[Z5 07] zone 5 : silhouettes des blocs des cotes et rochers a facettes : %s, %s"):format(MODE, DRY_RUN and "DRY_RUN (rien n'est ecrit dans Map)" or "ECRITURE"))

local function resoudre(chemin)
	local cible = workspace
	for nom in string.gmatch(tostring(chemin or ""), "[^%.]+") do
		if nom ~= "Workspace" and cible then cible = cible:FindFirstChild(nom) end
	end
	return cible
end
local function derniereSauvegarde()
	local mb = SS:FindFirstChild("MapBackups")
	local best, bt = nil, -1
	if mb then
		for _, b in mb:GetChildren() do
			if b:GetAttribute("Etape") == STEP and not b:GetAttribute("Restaure") and (b:GetAttribute("Horodatage") or 0) > bt then best, bt = b, b:GetAttribute("Horodatage") or 0 end
		end
	end
	return best
end

-- RESTAURER ----------------------------------------------------------------------------------------------------------------------------------------------------------
if MODE == "RESTAURER" then
	local bk = derniereSauvegarde()
	local nR, perdus = 0, 0
	if bk and bk:FindFirstChild("Ranges") then
		for _, o in bk.Ranges:GetChildren() do
			local p = resoudre(o:GetAttribute("OrigParent"))
			if p and p ~= workspace then nR += 1 else perdus += 1 end
		end
	end
	local d5 = z5:FindFirstChild(RFN)
	note(("sauvegarde : %s ; %d objet(s) a remettre, %d sans parent d'origine retrouve ; dossier a detruire (le notre) : Zone_5/%s %s."):format(
		bk and ("MapBackups/" .. bk.Name) or "AUCUNE", nR, perdus, RFN, d5 and "oui" or "absent"))
	if DRY_RUN then note("[Z5 07] DRY_RUN termine : la restauration remettrait ces objets."); return fin() end
	CH:SetWaypoint("zone5_07 restaurer debut")
	if bk and bk:FindFirstChild("Ranges") then
		for _, o in bk.Ranges:GetChildren() do
			local p = resoudre(o:GetAttribute("OrigParent"))
			if p and p ~= workspace then
				local c = o:GetAttribute("OrigColor")
				if c and o:IsA("BasePart") then o.Color = c end
				o:SetAttribute("OrigParent", nil); o:SetAttribute("OrigColor", nil); o:SetAttribute("Z507_Raison", nil)
				o.Parent = p
			end
		end
	end
	if d5 then d5:Destroy() end
	if bk then bk:SetAttribute("Restaure", true) end
	CH:SetWaypoint("zone5_07 restaurer fin")
	note("[Z5 07] RESTAURATION terminee (la sauvegarde reste, marquee Restaure).")
	return fin()
end

-- PRELIMINAIRES -------------------------------------------------------------------------------------------------------------------------------------------------------
if z5:FindFirstChild(RFN) then
	note("[DEJA] Zone_5/Retouches_07 existe : couronnements et rochers deja poses, rien a refaire (RESTAURER d'abord pour rejouer).")
	return fin()
end
local ancienTmp = workspace:FindFirstChild(TMP)
if ancienTmp then ancienTmp:Destroy() end
local tmp = Instance.new("Folder"); tmp.Name = TMP; tmp.Parent = workspace
local rf = Instance.new("Folder"); rf.Name = RFN; rf.Parent = tmp
local function abort(msg) note("[Z5 07] ARRET : " .. msg); tmp:Destroy(); return fin() end

local STORES = {
	{ key = "UfoMart", name = "STORE_Z5_UfoMart", sg = 1 },
	{ key = "Lab51", name = "STORE_Z5_Lab51", sg = -1 },
}
for _, st in STORES do
	st.model = z5:FindFirstChild(st.name)
	if not st.model then return abort(st.name .. " introuvable.") end
end

-- OUTILS ---------------------------------------------------------------------------------------------------------------------------------------------------------------
local rng = Random.new(5757)
local function R(a, b) return rng:NextNumber(a, b) end
local function rad(d) return math.rad(d) end
local NEW = {}
local GRP = "Divers"
local CURLIM = nil               -- emprise permise (x0, x1, z0, z1) de la piece en cours de creation (couronnements)
local function fold(name, parent) local d = Instance.new("Folder"); d.Name = name; d.Parent = parent; return d end
local function mk(parent, name, shape, cf, size, col, mat, o)
	o = o or {}
	local p
	if shape == "Wedge" then p = Instance.new("WedgePart") else p = Instance.new("Part"); p.Shape = Enum.PartType[shape or "Block"] end
	p.Name = name; p.Anchored = true; p.Size = size; p.CFrame = cf
	p.Color = Color3.fromHex(col); p.Material = Enum.Material[mat or "SmoothPlastic"]
	p.CanCollide = false; p.CanTouch = false; p.CanQuery = false; p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	NEW[#NEW + 1] = { p = p, grp = GRP, neon = mat == "Neon", lim = CURLIM }
	return p
end
local function aabb(p)
	local c, s = p.CFrame, p.Size
	local r, u, l = c.RightVector, c.UpVector, c.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	local q = c.Position
	return q.X - hx, q.X + hx, q.Y - hy, q.Y + hy, q.Z - hz, q.Z + hz
end
-- n-gone plein (n pair) : n/2 lattes de largeur = cote, tournees de 360/n autour de Y local, epaisseur le long de Y ; epaisseurs decalees de STEP_E (pas de faces coplanaires)
local function poly(parent, nm, cf, n, dia, thick, col, mat)
	local s = dia * math.tan(math.pi / n)
	for k = 0, n // 2 - 1 do
		local t = math.max(thick - 2 * STEP_E * k, 0.06)
		mk(parent, nm .. "_" .. k, "Block", cf * CFrame.Angles(0, rad(k * 360 / n), 0), Vector3.new(s, t, dia), col, mat)
	end
end

-- Objets du contrat et tags : jamais touches, jamais ranges
local PROT = { Window = true, WindowFractured = true, Shutter = true, Door = true, Bounds = true, SignPart = true, GuardSpawn = true, InfoPoint = true, ReqSignPoint = true,
	HealthBarPoint = true, Floor = true, Collision_Coque = true, Interieur = true, NextZoneWall = true, Collision_Fin = true, Retouches_03 = true, Retouches_04 = true }
local function protege(inst, top)
	local a = inst
	while a and a ~= top do
		if PROT[a.Name] or a.Name:match("^Shard_") or a.Name:match("^ShelfSlot_") or a.Name:match("^Epee_") or a.Name:match("^STORE_") or #Tags:GetTags(a) > 0 then return true end
		a = a.Parent
	end
	return false
end
local function dansContrat(d, root)
	local p = d
	while p and p ~= root do
		if PROT[p.Name] and p.Name ~= "Interieur" and p.Name ~= "Retouches_03" and p.Name ~= "Retouches_04" or p.Name:match("^ShelfSlot_") or p.Name:match("^Epee_") then return true end
		p = p.Parent
	end
	return false
end
-- contrat : instantane avant / apres (pieces et reperes du contrat, NextZoneWall, Collision_Fin, epee plasma, et toute piece taguee)
local function snapshot(root, tag)
	local s, n = {}, 0
	for _, d in root:GetDescendants() do
		if (d:IsA("BasePart") or d:IsA("Attachment")) and (dansContrat(d, root) or (d:IsA("BasePart") and #Tags:GetTags(d) > 0)) then
			local path, p = d.Name, d.Parent
			while p and p ~= root do path = p.Name .. "/" .. path; p = p.Parent end
			path = tag .. ":" .. path
			if d:IsA("BasePart") then
				local c, sz, col = d.CFrame, d.Size, d.Color
				s[path] = ("%.3f,%.3f,%.3f|%.3f,%.3f,%.3f|%.3f,%.3f,%.3f|%d|%s|%.2f"):format(c.X, c.Y, c.Z, sz.X, sz.Y, sz.Z, col.R, col.G, col.B, d.Material.Value, tostring(d.Anchored), d.Transparency)
			else
				local c = d.WorldCFrame
				s[path] = ("%.3f,%.3f,%.3f"):format(c.X, c.Y, c.Z)
			end
			n += 1
		end
	end
	return s, n
end
local function contratStructure(st)
	local m, manq = st.model, {}
	for _, nm in { "Window", "WindowFractured", "Shutter", "Door", "Bounds", "GuardSpawn", "SignPart", "InfoPoint", "ReqSignPoint", "Floor" } do
		if not m:FindFirstChild(nm, true) then manq[#manq + 1] = nm end
	end
	for i = 1, 10 do
		local nm = ("ShelfSlot_%02d"):format(i)
		if not m:FindFirstChild(nm, true) then manq[#manq + 1] = nm end
	end
	local wf, nShard = m:FindFirstChild("WindowFractured"), 0
	if wf then for _, d in wf:GetChildren() do if d.Name:match("^Shard_%d%d$") then nShard += 1 end end end
	if nShard < 40 then manq[#manq + 1] = ("Shard x%d"):format(nShard) end
	if not Tags:HasTag(m, "NPCStore") then manq[#manq + 1] = "tag NPCStore" end
	return manq
end

-- objets a ranger (sauvegarde)
local ranged, rangedSet = {}, {}
local function addRange(obj, why)
	if rangedSet[obj] then return end
	rangedSet[obj] = true
	ranged[#ranged + 1] = { obj = obj, why = why }
end
local function isRanged(inst)
	local p = inst
	while p and p ~= workspace do
		if rangedSet[p] then return true end
		p = p.Parent
	end
	return false
end

local n1 = { modules = 0, A = 0, B = 0, gardes = 0, toits = 0, noms = {} }
local n2 = { tas = 0, blocs = 0, rochers = 0, ratios = {} }

-- ===================================================================================================================================================================
-- 1. ZONE 5 : couronnements des blocs des cotes (Skyline/Proche_*)
-- ===================================================================================================================================================================
local ARGENT, INDIGO, LILAS, LIME, ORANGE, GUN = "#D4D1CB", "#5B4A8A", "#A98CB0", "#9BFF3A", "#F28C28", "#3A3F52"
local ANCIENS_TOITS = { Dome = true, Dome_Socle = true, Antenne = true, Antenne_Pointe = true, Etage = true, Cuve = true, Disque = true, Pied = true, Disque_Dome = true }
-- motif en alternance : A = dome bas, B = gradins, "-" = toit actuel ; 6 blocs par rangee (Proche_N_1..6 puis Proche_S_1..6), les deux rangees decalees
local MOTIF = { N = { "A", "B", "-", "A", "B", "-" }, S = { "B", "-", "A", "B", "-", "A" } }

local function couronneA(g, xc, zc, h, dmax, accent)
	local D1 = math.clamp(dmax * 0.82, 12, 24)
	local y0 = h - 0.04                                   -- la base entre de 0,04 dans le toit du corps : aucune face commune
	poly(g, "Etage1", CFrame.new(xc, y0 + 1.6, zc), 10, D1, 3.2, ARGENT, "Metal")
	local top1 = y0 + 3.2
	local y1 = top1 - 0.12
	poly(g, "Etage2", CFrame.new(xc, y1 + 1.3, zc), 8, D1 * 0.55, 2.6, LILAS, "SmoothPlastic")
	local top2 = y1 + 2.6
	mk(g, "Antenne", "Block", CFrame.new(xc, top2 - 0.1 + 2.5, zc), Vector3.new(0.6, 5, 0.6), GUN, "Metal")
	mk(g, "Antenne_Pointe", "Block", CFrame.new(xc, top2 + 4.9 + 0.5, zc) * CFrame.Angles(0, rad(45), 0), Vector3.new(1.2, 1.2, 1.2), accent, "Neon")
end
local function couronneB(g, xc, zc, h, w, dpt, sg, accent)
	local fr = { 0.82, 0.62, 0.42 }
	local hs = { 3.4, 3.0, 2.6 }
	local cols = { INDIGO, LILAS, ARGENT }
	local mats = { "SmoothPlastic", "SmoothPlastic", "Metal" }
	local y, top, zj = h - 0.04, h, zc
	for j = 1, 3 do
		zj = zc + sg * 1.4 * (j - 1)                      -- chaque marche recule d'un cran vers l'arriere (loin de la rue)
		mk(g, "Marche" .. j, "Block", CFrame.new(xc, y + hs[j] / 2, zj), Vector3.new(w * fr[j], hs[j], dpt * fr[j]), cols[j], mats[j])
		top = y + hs[j]
		y = top - 0.1
	end
	mk(g, "Parabole_Pied", "Block", CFrame.new(xc, top - 0.1 + 1.3, zj), Vector3.new(1.2, 2.6, 1.2), GUN, "Metal")
	local pedTop = top - 0.1 + 2.6
	local dish = CFrame.new(xc, pedTop + 1.2, zj) * CFrame.Angles(-sg * rad(35), 0, 0)      -- Y local = axe de la parabole, incline vers la rue
	poly(g, "Parabole", dish, 8, 6.4, 0.7, ARGENT, "Metal")
	poly(g, "Parabole_Fond", dish * CFrame.new(0, -0.6, 0), 6, 3.2, 0.7, GUN, "Metal")
	mk(g, "Parabole_Cornet", "Block", dish * CFrame.new(0, 1.9, 0), Vector3.new(0.4, 3.4, 0.4), GUN, "Metal")
	mk(g, "Parabole_Pointe", "Block", dish * CFrame.new(0, 3.7, 0) * CFrame.Angles(0, rad(45), 0), Vector3.new(0.9, 0.9, 0.9), accent, "SmoothPlastic")
end

local function buildR1()
	GRP = "Z5_Couronnements"
	local sky = z5:FindFirstChild("Skyline")
	if not sky then note("! retouche 1 : Map/Zone_5/Skyline introuvable"); return end
	local mods = {}
	for _, m in sky:GetChildren() do
		local sd, ix = m.Name:match("^Proche_([NS])_(%d+)$")
		if sd and not m:IsA("BasePart") then mods[#mods + 1] = { m = m, sd = sd, ix = tonumber(ix) } end
	end
	table.sort(mods, function(a, b) if a.sd ~= b.sd then return a.sd < b.sd end return a.ix < b.ix end)
	local g = fold("Couronnements", rf)
	local nA, nB = 0, 0
	for _, e in mods do
		local m = e.m
		local corps = m:FindFirstChild("Corps")
		if not (corps and corps:IsA("BasePart")) then
			note(("! retouche 1 : %s sans Corps, ignore."):format(m.Name))
			continue
		end
		n1.modules += 1
		local kind = MOTIF[e.sd][(e.ix - 1) % 6 + 1]
		local x0, x1, _, h, za, zb = aabb(corps)
		local xc, zc, w, dpt = (x0 + x1) / 2, (za + zb) / 2, x1 - x0, zb - za
		local sg = zc > 0 and 1 or -1
		if kind == "-" then
			n1.gardes += 1
			note(("    %s : garde son toit actuel."):format(m.Name))
			continue
		end
		-- anciens elements de toit (zone5_01) : ranges, ils se chevaucheraient avec le couronnement
		local vieux = {}
		for _, d in m:GetChildren() do
			if d:IsA("BasePart") and ANCIENS_TOITS[d.Name] and not protege(d, z5) then
				addRange(d, "ancien toit d'un bloc de cote, remplace par un couronnement (zone5_07)")
				vieux[#vieux + 1] = d.Name
				n1.toits += 1
			end
		end
		local dmax = math.min(w, dpt) - 4
		CURLIM = { x0 - 2, x1 + 2, math.min(za, zb) - 2, math.max(za, zb) + 2 }
		local accent = (e.ix % 2 == 0) and ORANGE or LIME
		local gg = fold(m.Name .. "_" .. kind, g)
		local avant = #NEW
		if kind == "A" then couronneA(gg, xc, zc, h, dmax, accent); nA += 1 else couronneB(gg, xc, zc, h, w, dpt, sg, accent); nB += 1 end
		CURLIM = nil
		note(("    %s : silhouette %s (corps %.0f x %.0f, h %.1f), %d piece(s) neuve(s), toit(s) range(s) : %s."):format(m.Name, kind, w, dpt, h, #NEW - avant, #vieux > 0 and table.concat(vieux, ", ") or "aucun"))
	end
	n1.A, n1.B = nA, nB
end

-- ===================================================================================================================================================================
-- 2. ZONE 5 : petits tas de cubes violets (Roche_<i>_<k>) -> rochers a facettes
-- ===================================================================================================================================================================
local ROCHES_COL = { "#5B4A8A", "#4E4078", "#A98CB0" }
local ROCHES_MAT = { "Slate", "Basalt" }
local function buildR2()
	GRP = "Z5_Rochers"
	local tas = {}
	for _, d in z5:GetDescendants() do
		if d:IsA("BasePart") then
			local i, k = d.Name:match("^Roche_(%d+)_(%d+)$")
			-- v2 (lecture par rayons depuis la camera de z5_ufo_mart_v2_recul) : les cubes violets VUS au pied des facades sont les bords de cratere
			-- Sol/Crater_<n>_Bord<k> (Granite ou Slate lilas et indigo) ; ils passent en premier (cle negative), les Roche_* (z 250 a 300, peu vus) ensuite si le budget le permet
			if not i then
				local ci, ck = d.Name:match("^Crater_(%d+)_Bord(%d+)$")
				if ci and (d.Material == Enum.Material.Granite or d.Material == Enum.Material.Slate) then i, k = tostring(-tonumber(ci)), ck end
			end
			-- seulement les tas de zone5_01 (pas Meteo_Roche_*, pas Roche8_*, rien dans nos dossiers ni dans Retouches_04)
			if i and not d:IsDescendantOf(rf) and not d:IsDescendantOf(tmp) and not protege(d, z5) then
				local cle = d.Parent:GetFullName() .. "#" .. i
				tas[cle] = tas[cle] or { i = tonumber(i), parent = d.Parent, blocs = {} }
				table.insert(tas[cle].blocs, d)
			end
		end
	end
	local liste = {}
	for _, t in tas do liste[#liste + 1] = t end
	table.sort(liste, function(a, b) return a.i < b.i end)
	local g = fold("Rochers", rf)
	local j = 0
	for _, t in liste do
		table.sort(t.blocs, function(a, b) return a.Name < b.Name end)
		if #NEW + 4 * #t.blocs > MAX_PIECES then
			note(("    tas %d (%d bloc(s)) laisse tel quel : budget de %d pieces atteint."):format(t.i, #t.blocs, MAX_PIECES))
			continue
		end
		n2.tas += 1
		local gg = fold("Tas" .. t.i, g)
		-- emprise du tas avant (x et z)
		local ax0, ax1, az0, az1 = math.huge, -math.huge, math.huge, -math.huge
		for _, b in t.blocs do
			local a, c, _, _, e, h2 = aabb(b)
			ax0, ax1, az0, az1 = math.min(ax0, a), math.max(ax1, c), math.min(az0, e), math.max(az1, h2)
			addRange(b, "tas de cubes violets remplace par des rochers a facettes (zone5_07)")
		end
		local nouv0 = #NEW
		for n, b in t.blocs do
			j += 1
			n2.blocs += 1
			local sz = b.Size
			local cpos = b.Position
			local _, yaw = b.CFrame:ToEulerAnglesXYZ()
			local _, _, _, ytop = aabb(b)
			local Ht = math.max(ytop, 1.8)
			local u = R(0.9, 1.08)
			local Hb = 0.64 * Ht
			local colA, colB = ROCHES_COL[j % 3 + 1], ROCHES_COL[(j + 1) % 3 + 1]
			local matA, matB = ROCHES_MAT[j % 2 + 1], ROCHES_MAT[(j + 1) % 2 + 1]
			local base = CFrame.new(cpos.X, (Hb - 0.5) / 2, cpos.Z) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(rad(R(-3, 3)), 0, rad(R(-3, 3)))
			local nm = ("Rocher%d"):format(n)
			mk(gg, nm .. "_Base", "Block", base, Vector3.new(sz.X * u, Hb + 0.5, sz.Z * u), colA, matA)           -- enterre de 0,5 : aucune face commune avec le sol
			local fac = CFrame.new(cpos.X + R(-0.04, 0.04) * sz.X, Hb + 0.25 * Ht - 0.45, cpos.Z + R(-0.04, 0.04) * sz.Z) * CFrame.Angles(0, yaw + rad(28), 0) * CFrame.Angles(rad(R(-6, 6)), 0, rad(R(-6, 6)))
			mk(gg, nm .. "_Facette", "Block", fac, Vector3.new(sz.X * u * 0.64, 0.5 * Ht, sz.Z * u * 0.64), colB, matB)
			local flanc = base * CFrame.new(sz.X * u * 0.27, (Hb + 0.5) / 2 + 0.17 * Ht - 0.3, 0)
			mk(gg, nm .. "_Flanc", "Wedge", flanc, Vector3.new(sz.X * u * 0.42, 0.34 * Ht, sz.Z * u * 0.5), ROCHES_COL[2], "Slate")
			n2.rochers += 1
		end
		-- emprise du tas apres : doit rester a +-20 % de l'ancienne
		local bx0, bx1, bz0, bz1 = math.huge, -math.huge, math.huge, -math.huge
		for k = nouv0 + 1, #NEW do
			local a, c, _, _, e, h2 = aabb(NEW[k].p)
			bx0, bx1, bz0, bz1 = math.min(bx0, a), math.max(bx1, c), math.min(bz0, e), math.max(bz1, h2)
		end
		local rx, rz = (bx1 - bx0) / (ax1 - ax0), (bz1 - bz0) / (az1 - az0)
		n2.ratios[#n2.ratios + 1] = { ("Tas%d"):format(t.i), #t.blocs, rx, rz, (ax0 + ax1) / 2, (az0 + az1) / 2 }
	end
end

-- ===================================================================================================================================================================
-- CONSTRUCTION
-- ===================================================================================================================================================================
buildR1()
buildR2()

-- ===================================================================================================================================================================
-- CONTROLES
-- ===================================================================================================================================================================
local problemes = 0
local function bad(s) problemes += 1; note("  ! " .. s) end
note("-- controles --")

-- pieces existantes (non rangees, hors de nous)
local EXIST = {}
for _, d in z5:GetDescendants() do if d:IsA("BasePart") and not isRanged(d) then EXIST[#EXIST + 1] = d end end

-- comptes par retouche
note(("R1. blocs des cotes : %d bloc(s) Proche_* trouves, %d en silhouette A (dome bas), %d en silhouette B (gradins + parabole), %d gardent leur toit, %d ancien(s) element(s) de toit range(s)."):format(
	n1.modules, n1.A, n1.B, n1.gardes, n1.toits))
if n1.modules == 0 then bad("R1 : 0 bloc Proche_* trouve (Skyline/Proche_N_* et Proche_S_*)") end
if n1.A == 0 then bad("R1 : 0 silhouette A posee") end
if n1.B == 0 then bad("R1 : 0 silhouette B posee") end
if n1.A + n1.B < 2 then bad("R1 : moins de 2 silhouettes differentes") end
note(("R2. petits tas de cubes violets (Sol/Roche_<i>_<k>) : %d tas, %d cube(s) range(s), %d rocher(s) a facettes neuf(s)."):format(n2.tas, n2.blocs, n2.rochers))
if n2.tas == 0 then bad("R2 : 0 tas Roche_<i>_<k> trouve") end
for _, r in n2.ratios do
	note(("    %s : %d bloc(s), emprise neuve / ancienne : x %.2f, z %.2f (a %.0f, %.0f)"):format(r[1], r[2], r[3], r[4], r[5], r[6]))
	if r[3] < 0.8 or r[3] > 1.2 or r[4] < 0.8 or r[4] > 1.2 then bad(("R2 %s : emprise hors de +-20 %% (x %.2f, z %.2f)"):format(r[1], r[3], r[4])) end
end

-- C1. budget, scripts, Highlight, lumieres, collisions
do
	local scripts, hl, lum, coll, query = 0, 0, 0, 0, 0
	for _, d in tmp:GetDescendants() do
		if d:IsA("LuaSourceContainer") then scripts += 1 end
		if d:IsA("Highlight") then hl += 1 end
		if d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight") then lum += 1 end
		if d:IsA("BasePart") then
			if d.CanCollide then coll += 1 end
			if d.CanQuery then query += 1 end
		end
	end
	local gr = {}
	for _, r in NEW do gr[r.grp] = (gr[r.grp] or 0) + 1 end
	local t = {}
	for k, v in gr do t[#t + 1] = ("%s %d"):format(k, v) end
	table.sort(t)
	note(("C1. %d pieces neuves (%d au plus) : %s ; %d objet(s) range(s) ; scripts %d, Highlight %d, lumieres %d, CanCollide vrai %d, CanQuery vrai %d (0 attendu partout)."):format(
		#NEW, MAX_PIECES, table.concat(t, ", "), #ranged, scripts, hl, lum, coll, query))
	if #NEW > MAX_PIECES then bad("budget de pieces depasse") end
	if #NEW == 0 then bad("aucune piece neuve") end
	if scripts > 0 or hl > 0 or lum > 0 or coll > 0 or query > 0 then bad("script, Highlight, lumiere, collision ou requete present sur nos pieces") end
	for _, r in NEW do
		if r.neon then
			local sz = r.p.Size
			local a = math.max(sz.X * sz.Y, sz.X * sz.Z, sz.Y * sz.Z)
			if a > 60 then bad(("surface Neon de %.0f (60 au plus) : %s"):format(a, r.p:GetFullName())) end
		end
	end
end

-- C2. emprise de la zone (x 1448 a 1938) et emprise de chaque bloc + 2 pour les couronnements
do
	local hors, horsBloc = {}, {}
	for _, r in NEW do
		local a, b, _, _, e, g = aabb(r.p)
		if a < Z5.x0 - 0.05 or b > Z5.x1 + 0.05 then hors[#hors + 1] = r.p:GetFullName() .. (" [%s..%s]"):format(f(a), f(b)) end
		if r.lim and (a < r.lim[1] or b > r.lim[2] or e < r.lim[3] or g > r.lim[4]) then horsBloc[#horsBloc + 1] = r.p:GetFullName() end
	end
	note(("C2. emprise (zone 5 : x 1448 a 1938) : %d piece(s) hors zone %s ; emprise de chaque bloc + 2 : %d piece(s) de couronnement qui depassent %s (0 attendu)."):format(
		#hors, table.concat(hors, " ; ", 1, math.min(#hors, 3)), #horsBloc, table.concat(horsBloc, " ; ", 1, math.min(#horsBloc, 3))))
	if #hors > 0 then bad("pieces hors emprise de la zone") end
	if #horsBloc > 0 then bad("couronnement hors de l'emprise du bloc + 2") end
end

-- C3. contrat des magasins : instantane avant / apres (relance apres l'ecriture)
local snapAvant, nContrat = snapshot(z5, "Z5")
local function verifContrat(etat)
	local snap, n = snapshot(z5, "Z5")
	local diff, ex = 0, {}
	for k, v in snapAvant do if snap[k] ~= v then diff += 1; if #ex < 3 then ex[#ex + 1] = k end end end
	for k in snap do if snapAvant[k] == nil then diff += 1; if #ex < 3 then ex[#ex + 1] = k end end end
	local manq = 0
	for _, st in STORES do manq += #contratStructure(st) end
	note(("C3. contrat %s : %d pieces et reperes compares (Window, WindowFractured, Shutter, Door, Bounds, SignPart, Floor, ShelfSlot, GuardSpawn, InfoPoint, ReqSignPoint, Collision_Coque, NextZoneWall, Collision_Fin, epee plasma, pieces taguees), %d difference(s) %s, %d element(s) manquant(s), tag NPCStore verifie."):format(
		etat, nContrat, diff, table.concat(ex, " ; "), manq))
	return diff + manq + (n ~= nContrat and 1 or 0)
end
if verifContrat("avant") > 0 then bad("contrat modifie ou incomplet") end
do
	local nTag = 0
	for _, o in ranged do
		if #Tags:GetTags(o.obj) > 0 then nTag += 1 end
		for _, d in o.obj:GetDescendants() do if #Tags:GetTags(d) > 0 then nTag += 1 end end
	end
	if nTag > 0 then bad(("%d objet(s) tague(s) parmi ceux a ranger"):format(nTag)) end
end

-- C4. rien de neuf dans les 12 studs devant chaque vitre (boite x +-38,5, y 1 a 35, z 12 devant la vitre)
do
	for _, st in STORES do
		local sg = st.sg
		local zlo, zhi = sg * (ZW - 12), sg * (ZW + PLAN)
		if zlo > zhi then zlo, zhi = zhi, zlo end
		local vx0, vx1 = Z5.xc - 38.485, Z5.xc + 38.485
		local dedans = {}
		for _, r in NEW do
			local a, b, c, d2, e, g = aabb(r.p)
			if a < vx1 and b > vx0 and c < 35.037 and d2 > 1.037 and e < zhi and g > zlo then dedans[#dedans + 1] = r.p:GetFullName() end
		end
		note(("C4. %s : %d piece(s) neuve(s) dans les 12 studs devant la vitre (0 attendu) %s."):format(st.key, #dedans, table.concat(dedans, " ; ", 1, math.min(#dedans, 3))))
		if #dedans > 0 then bad(st.key .. " : quelque chose devant la vitre") end
	end
end

-- C5. z-fighting : faces coplanaires de meme sens (ecart < 0,025) entre blocs alignes (neuf contre neuf et neuf contre existant)
do
	local cell = 40
	local grid, blocsNeufs = {}, {}
	local function aligned(cf)
		local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
		local function ax(v) return (math.abs(v.X) > 0.9999 or math.abs(v.Y) > 0.9999 or math.abs(v.Z) > 0.9999) end
		return ax(r) and ax(u) and ax(l)
	end
	local function boite(p)
		if p:IsA("Part") and p.Shape == Enum.PartType.Block and p.Transparency < 1 and aligned(p.CFrame) then
			local a, b, c, d, e, g = aabb(p)
			return { p = p, a, b, c, d, e, g }
		end
	end
	for _, r in NEW do
		local B = boite(r.p)
		if B then
			blocsNeufs[#blocsNeufs + 1] = B
			for gx = math.floor(B[1] / cell), math.floor(B[2] / cell) do
				for gz = math.floor(B[5] / cell), math.floor(B[6] / cell) do
					local k = gx * 100003 + gz
					grid[k] = grid[k] or {}
					table.insert(grid[k], B)
				end
			end
		end
	end
	local zf, seen = {}, {}
	local function paire(A, B)
		if seen[A] and seen[A][B] then return end
		seen[A] = seen[A] or {}; seen[A][B] = true
		local ov = {}
		for k = 0, 2 do ov[k] = math.min(A[k * 2 + 2], B[k * 2 + 2]) - math.max(A[k * 2 + 1], B[k * 2 + 1]) end
		for k = 0, 2 do
			local o1, o2 = ov[(k + 1) % 3], ov[(k + 2) % 3]
			if o1 > 0.05 and o2 > 0.05 and ov[k] > -ECART_MIN then
				local mn = math.abs(A[k * 2 + 1] - B[k * 2 + 1]) < ECART_MIN
				local mx = math.abs(A[k * 2 + 2] - B[k * 2 + 2]) < ECART_MIN
				if mn or mx then zf[#zf + 1] = A.p:GetFullName() .. " ~ " .. B.p:GetFullName() end
			end
		end
	end
	for _, list in grid do
		for i = 1, #list do for j = i + 1, #list do paire(list[i], list[j]) end end
	end
	local nEx = 0
	for _, p in EXIST do
		local B = boite(p)
		if B then
			local vus = {}
			for gx = math.floor(B[1] / cell), math.floor(B[2] / cell) do
				for gz = math.floor(B[5] / cell), math.floor(B[6] / cell) do
					local lst = grid[gx * 100003 + gz]
					if lst then for _, N in lst do if not vus[N] then vus[N] = true; paire(N, B) end end end
				end
			end
			nEx += 1
		end
	end
	note(("C5. %d blocs alignes neufs controles contre eux-memes et %d blocs existants : %d paire(s) de faces coplanaires de meme sens a moins de 0,025 (0 attendu) %s. Lattes : epaisseurs decalees de 0,03 par construction ; bases enfoncees de 0,04 (toits) et 0,5 (sol)."):format(
		#blocsNeufs, nEx, #zf, table.concat(zf, " | ", 1, math.min(#zf, 20))))
	if #zf > 0 then bad("z-fighting possible : voir la liste ci-dessus") end
end

-- C6. chevauchement objet par objet : un couronnement ne doit toucher (a plus de 0,1 sur les 3 axes) aucune piece existante non rangee, hors le toit du Corps de son propre bloc
do
	local hautes = {}
	for _, p in EXIST do
		if p.Transparency < 1 then
			local a, b, c, d, e, g = aabb(p)
			if d > 30 then hautes[#hautes + 1] = { p, a, b, c, d, e, g } end
		end
	end
	local chev = {}
	for _, r in NEW do
		if r.grp == "Z5_Couronnements" then
			local a, b, c, d, e, g = aabb(r.p)
			for _, o in hautes do
				local ox = math.min(b, o[3]) - math.max(a, o[2])
				local oy = math.min(d, o[5]) - math.max(c, o[4])
				local oz = math.min(g, o[7]) - math.max(e, o[6])
				if ox > 0.1 and oy > 0.1 and oz > 0.1 then chev[#chev + 1] = r.p:GetFullName() .. " x " .. o[1]:GetFullName() end
			end
		end
	end
	note(("C6. couronnements contre %d piece(s) existante(s) hautes (y > 30) : %d chevauchement(s) d'AABB de plus de 0,1 (0 attendu) %s."):format(#hautes, #chev, table.concat(chev, " | ", 1, math.min(#chev, 4))))
	if #chev > 0 then bad("un couronnement chevauche une piece existante") end
end

-- C7. rien de neuf dans les salles : Bounds de chaque magasin elargie de 2 en x et z ; les pieces rangees ne sont pas concernees
do
	local nMien = 0
	for _, st in STORES do
		local b = st.model:FindFirstChild("Bounds")
		if b then
			local bx0, bx1, by0, by1, bz0, bz1 = aabb(b)
			bx0, bx1, bz0, bz1 = bx0 - 2, bx1 + 2, bz0 - 2, bz1 + 2
			for _, r in NEW do
				local a, c, d2, e, g, h = aabb(r.p)
				if a < bx1 and c > bx0 and d2 < by1 and e > by0 and g < bz1 and h > bz0 then nMien += 1; bad(("C7 %s : piece neuve dans les Bounds : %s"):format(st.key, r.p:GetFullName())) end
			end
			for _, o in ranged do
				if o.obj:IsA("BasePart") then
					local a, c, d2, e, g, h = aabb(o.obj)
					if a < bx1 and c > bx0 and d2 < by1 and e > by0 and g < bz1 and h > bz0 then bad(("C7 %s : objet a ranger dans les Bounds : %s"):format(st.key, o.obj:GetFullName())) end
				end
			end
		else
			bad(st.key .. " : Bounds introuvable (C7)")
		end
	end
	note(("C7. rien de neuf dans les salles (Bounds + 2 des 2 magasins) : %d piece(s) neuve(s) dedans (0 attendu)."):format(nMien))
end

-- C8. sol vide d'au moins 40 autour des grappes A et B (et des autres grappes) : aucun rocher neuf au sol a moins de 40
do
	local boxes = {}
	local function ajoute(root)
		if not root then return end
		for _, d in root:GetDescendants() do
			if d:IsA("BasePart") and d.Transparency < 1 and not isRanged(d) then
				local a, b, c, d2, e, g = aabb(d)
				boxes[#boxes + 1] = { a, b, c, d2, e, g }
			end
		end
	end
	ajoute(z5:FindFirstChild("Grappes"))
	local r04 = z5:FindFirstChild("Retouches_04")
	if r04 then ajoute(r04:FindFirstChild("Grappe_A")); ajoute(r04:FindFirstChild("Grappe_B")) end
	local nSol, pires = 0, math.huge
	for _, r in NEW do
		local a, b, c, _, e, g = aabb(r.p)
		if c < 2.5 then
			nSol += 1
			local mini = math.huge
			for _, o in boxes do
				local dx = math.max(0, a - o[2], o[1] - b)
				local dz = math.max(0, e - o[6], o[5] - g)
				local dd = math.sqrt(dx * dx + dz * dz)
				if dd < mini then mini = dd end
			end
			if mini < pires then pires = mini end
			if mini < GAP then bad(("C8 : piece neuve au sol a %.1f d'une grappe : %s"):format(mini, r.p:GetFullName())) end
		end
	end
	note(("C8. sol vide autour des grappes (%d pieces de grappes comparees) : %d piece(s) neuve(s) au sol, la plus proche a %s d'une grappe (40 attendus au moins)."):format(#boxes, nSol, pires == math.huge and "-" or f(pires)))
end

note(("RESULTAT DES CONTROLES : %d probleme(s)."):format(problemes))
if DRY_RUN then
	tmp:Destroy()
	note(("[Z5 07] DRY_RUN termine : %d pieces neuves, %d objet(s) a ranger, rien n'est ecrit dans Map."):format(#NEW, #ranged))
	return fin()
end
if problemes > 0 then
	tmp:Destroy()
	note("[Z5 07] ARRET : des controles sont rouges, rien n'est ecrit (relire les lignes « ! » ci-dessus).")
	return fin()
end
if #NEW == 0 and #ranged == 0 then
	tmp:Destroy()
	note("[Z5 07] [DEJA] rien a poser ni a ranger.")
	return fin()
end

-- ECRITURE ---------------------------------------------------------------------------------------------------------------------------------------------------------
CH:SetWaypoint("zone5_07 debut")
local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local nmB, kB = BK_NAME, 1
while mb:FindFirstChild(nmB) do kB += 1; nmB = BK_NAME .. "_" .. kB end
local bk = Instance.new("Folder")
bk.Name = nmB
bk:SetAttribute("Etape", STEP)
bk:SetAttribute("Horodatage", os.time())
local rg = Instance.new("Folder"); rg.Name = "Ranges"; rg.Parent = bk
for _, r in ranged do
	local o = r.obj
	o:SetAttribute("OrigParent", o.Parent:GetFullName())
	if o:IsA("BasePart") then o:SetAttribute("OrigColor", o.Color) end
	o:SetAttribute("Z507_Raison", r.why)
	o.Parent = rg
end
bk.Parent = mb
rf.Parent = z5
tmp:Destroy()
CH:SetWaypoint("zone5_07 fin")
note(("sauvegarde : MapBackups/%s/Ranges (%d objet(s) ranges avec OrigParent et OrigColor)."):format(nmB, #ranged))
if verifContrat("apres") > 0 then note("  ! contrat modifie apres l'ecriture : MODE = \"RESTAURER\" puis relire.") end
note(("[Z5 07] ECRITURE terminee : Map/Zone_5/Retouches_07 (%d pieces neuves). Retour en arriere : MODE = \"RESTAURER\". Ensuite : ContractChecker, puis planche de 4 vues."):format(#NEW))
return fin()
