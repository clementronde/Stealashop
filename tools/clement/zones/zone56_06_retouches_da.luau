--!nocheck
-- zone56_06 : 4 RETOUCHES DE DA sur les zones 5 (Espace) et 6 (Grece), validees par le Chef de projet le 10/12.
--   1. ZONE 5, blocs des cotes (Skyline/Proche_N_* et Proche_S_*, poses par zone5_01) : les 2 rangees de petits hublots noirs (Hublot<i> et Hublot_Cadre<i>) sont RANGEES dans la sauvegarde ;
--      chaque bloc recoit 1 grand hublot rond a facettes (cadre a 8 pans + verre sombre a 8 pans), 2 pour les blocs de 34 de large ou plus tant que le budget le permet, sur la face qui regarde la rue,
--      et un liseré d'accent lime #9BFF3A ou orange #F28C28 en alternance, juste sous le toit. Neon sur 1 bloc sur 2 au plus, jamais une grande surface.
--   2. ZONE 5, blocs granuleux de chaque cote d'UFO Mart (Masse_Flanc_G_Bas / _D_Bas du modele STORE_Z5_UfoMart, Aile_G_Corps / _D_Corps de Retouches_02/Magasin_UfoMart/Ailes) :
--      matiere SmoothPlastic, couleur gardee (Z606_OrigMat et Z606_OrigColor sur la piece pour RESTAURER).
--   3. ZONE 6, amphores en cubes de zone6_01 (grappes A a D et colonnes brisees de Transition ; pas celles des magasins ni de la grappe E de zone6_03) : les 8 pieces de chaque amphore
--      (<nom>_Pied, _VentreA, _VentreB, _Bande, _Col, _Levre, _AnseG, _AnseD) sont RANGEES et remplacees, au meme repere et a la meme echelle, par une amphore a facettes
--      (panse a 8, 10 et 12 pans etages, bande, col, levre, 2 anses en blocs fins, pied) en terre cuite #C8643C avec une bande noire #2A2420 (les amphores noires gardent leur corps noir et une bande terre cuite).
--   4. ZONE 6, portiques blancs des cotes (Skyline/Portique{O,E}_{N,S}_Mur, sous le toit orange) : une frise bleue #2E6FD0 de 1,2 de haut sous la corniche, collee au mur a 0,03 devant,
--      avec des carres dores #B8923A tous les 6 studs.
-- MODE "POSER" ou "RESTAURER". DRY_RUN = true d'abord : tout est construit dans Workspace/_Z56_06_BUILD, controle (C1 a C8), puis DETRUIT ; rien n'est ecrit dans Map.
-- ECRITURE : sauvegarde ServerStorage/MapBackups/2026-12-10_zone56_06 (Ranges : chaque objet range porte OrigParent et OrigColor ; Materiaux : une fiche par piece changee de matiere),
-- puis Map/Zone_5/Retouches_06 et Map/Zone_6/Retouches_06 (nos dossiers). Idempotent : [DEJA] si c'est deja pose. RESTAURER remet tout et detruit seulement nos dossiers Retouches_06.
-- Edit seulement, place DEV seulement, jamais Lighting, aucun Script, aucun Highlight, aucune lumiere. Rien de neuf dans les salles ni devant les vitres. Au plus 600 pieces neuves.
-- A lancer en Edit, SANS Play, par l'executant Studio avec le jeton, apres zone5_04, zone6_03 et zone56_05.

local MODE = "POSER"            -- "POSER" ou "RESTAURER"
local DRY_RUN = true
local DATE = "2026-12-10"
local STEP = "zone56_06"
local BK_NAME = "2026-12-10_zone56_06"
local DEV_PLACE_ID = 131580149465482
local RFN = "Retouches_06"
local TMP = "_Z56_06_BUILD"
local ZW = 120.375                   -- plan de la vitre
local PLAN = -0.375                  -- plan de facade
local MAX_PIECES = 600
local STEP_E = 0.03                  -- ecart entre faces de meme sens (0,025 au moins)
local ECART_MIN = 0.025
local GAP = 40
local Z5 = { x0 = 1448, x1 = 1938, xc = 1693 }
local Z6 = { x0 = 1938, x1 = 2468, xc = 2203 }

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f(n) return n and ("%.2f"):format(n) or "-" end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[Z56 06] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
if MODE ~= "POSER" and MODE ~= "RESTAURER" then note("ARRET : MODE doit valoir POSER ou RESTAURER."); return fin() end
if game:GetService("RunService"):IsRunning() then note("[Z56 06] ARRET : Play en cours, le script ne tourne qu'en Edit."); return fin() end
local SS = game:GetService("ServerStorage")
local CH = game:GetService("ChangeHistoryService")
local Tags = game:GetService("CollectionService")
local map = workspace:FindFirstChild("Map")
local z5 = map and map:FindFirstChild("Zone_5")
local z6 = map and map:FindFirstChild("Zone_6")
if not (z5 and z6) then note("[Z56 06] ARRET : Map/Zone_5 ou Map/Zone_6 absent."); return fin() end
note(("[Z56 06] retouches de DA zones 5 et 6 : %s, %s"):format(MODE, DRY_RUN and "DRY_RUN (rien n'est ecrit dans Map)" or "ECRITURE"))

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
	local nR, perdus, nM = 0, 0, 0
	if bk and bk:FindFirstChild("Ranges") then
		for _, o in bk.Ranges:GetChildren() do
			local p = resoudre(o:GetAttribute("OrigParent"))
			if p and p ~= workspace then nR += 1 else perdus += 1 end
		end
	end
	for _, z in { z5, z6 } do
		for _, d in z:GetDescendants() do if d:IsA("BasePart") and d:GetAttribute("Z606_OrigMat") then nM += 1 end end
	end
	local d5, d6 = z5:FindFirstChild(RFN), z6:FindFirstChild(RFN)
	note(("sauvegarde : %s ; %d objet(s) a remettre, %d sans parent d'origine retrouve ; %d piece(s) a remettre en matiere d'origine ; dossiers a detruire (les notres) : Zone_5/%s %s, Zone_6/%s %s."):format(
		bk and ("MapBackups/" .. bk.Name) or "AUCUNE", nR, perdus, nM, RFN, d5 and "oui" or "absent", RFN, d6 and "oui" or "absent"))
	if DRY_RUN then note("[Z56 06] DRY_RUN termine : la restauration remettrait ces objets."); return fin() end
	CH:SetWaypoint("zone56_06 restaurer debut")
	if bk and bk:FindFirstChild("Ranges") then
		for _, o in bk.Ranges:GetChildren() do
			local p = resoudre(o:GetAttribute("OrigParent"))
			if p and p ~= workspace then
				local c = o:GetAttribute("OrigColor")
				if c and o:IsA("BasePart") then o.Color = c end
				o:SetAttribute("OrigParent", nil); o:SetAttribute("OrigColor", nil); o:SetAttribute("Z606_Raison", nil)
				o.Parent = p
			end
		end
	end
	for _, z in { z5, z6 } do
		for _, d in z:GetDescendants() do
			if d:IsA("BasePart") and d:GetAttribute("Z606_OrigMat") then
				d.Material = Enum.Material[d:GetAttribute("Z606_OrigMat")]
				local c = d:GetAttribute("Z606_OrigColor")
				if c then d.Color = c end
				d:SetAttribute("Z606_OrigMat", nil); d:SetAttribute("Z606_OrigColor", nil)
			end
		end
	end
	if d5 then d5:Destroy() end
	if d6 then d6:Destroy() end
	if bk then bk:SetAttribute("Restaure", true) end
	CH:SetWaypoint("zone56_06 restaurer fin")
	note("[Z56 06] RESTAURATION terminee (la sauvegarde reste, marquee Restaure).")
	return fin()
end

-- PRELIMINAIRES -------------------------------------------------------------------------------------------------------------------------------------------------------
local deja5, deja6 = z5:FindFirstChild(RFN) ~= nil, z6:FindFirstChild(RFN) ~= nil
if deja5 then note("[DEJA] Zone_5/Retouches_06 existe : retouche 1 (blocs des cotes) non refaite.") end
if deja6 then note("[DEJA] Zone_6/Retouches_06 existe : retouches 3 et 4 (amphores, frises) non refaites.") end
local ancienTmp = workspace:FindFirstChild(TMP)
if ancienTmp then ancienTmp:Destroy() end
local tmp = Instance.new("Folder"); tmp.Name = TMP; tmp.Parent = workspace
local rf5 = Instance.new("Folder"); rf5.Name = RFN; rf5.Parent = tmp
local rf6 = Instance.new("Folder"); rf6.Name = RFN; rf6.Parent = tmp
local function abort(msg) note("[Z56 06] ARRET : " .. msg); tmp:Destroy(); return fin() end

local STORES = {
	{ key = "UfoMart", z = z5, zi = Z5, name = "STORE_Z5_UfoMart", sg = 1 },
	{ key = "Lab51", z = z5, zi = Z5, name = "STORE_Z5_Lab51", sg = -1 },
	{ key = "Olympus", z = z6, zi = Z6, name = "STORE_Z6_Olympus", sg = 1 },
	{ key = "Sparte", z = z6, zi = Z6, name = "STORE_Z6_Sparte", sg = -1 },
}
for _, st in STORES do
	st.model = st.z:FindFirstChild(st.name)
	if not st.model then return abort(st.name .. " introuvable.") end
end

-- OUTILS ---------------------------------------------------------------------------------------------------------------------------------------------------------------
local function rad(d) return math.rad(d) end
local NEW = {}
local GRP = "Divers"
local function fold(name, parent) local d = Instance.new("Folder"); d.Name = name; d.Parent = parent; return d end
local function mk(parent, name, shape, cf, size, col, mat, o)
	o = o or {}
	local p = Instance.new("Part")
	p.Shape = Enum.PartType[shape or "Block"]
	p.Name = name; p.Anchored = true; p.Size = size; p.CFrame = cf
	p.Color = Color3.fromHex(col); p.Material = Enum.Material[mat or "SmoothPlastic"]
	p.CanCollide = false; p.CanTouch = false; p.CanQuery = false; p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if o.tr then p.Transparency = o.tr end
	p.Parent = parent
	NEW[#NEW + 1] = { p = p, grp = GRP, neon = mat == "Neon" }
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
local function poly(parent, nm, cf, n, dia, thick, col, mat, o)
	local s = dia * math.tan(math.pi / n)
	for k = 0, n // 2 - 1 do
		local t = math.max(thick - 2 * STEP_E * k, 0.06)
		mk(parent, nm .. "_" .. k, "Block", cf * CFrame.Angles(0, rad(k * 360 / n), 0), Vector3.new(s, t, dia), col, mat, o)
	end
end
-- anneau de n blocs (axe Y local) ; les blocs pairs sont un peu moins epais des DEUX cotes (aucune face commune avec les impairs)
local function ringBlocks(parent, nm, cf, n, rc, rw, h, col, mat, o)
	local chord = 2 * rc * math.tan(math.pi / n) * 1.06
	for i = 1, n do
		local a = (i - 1) / n * 2 * math.pi
		local hh = (i % 2 == 0) and (h - 2 * STEP_E) or h
		mk(parent, nm .. i, "Block", cf * CFrame.new(rc * math.cos(a), 0, rc * math.sin(a)) * CFrame.Angles(0, math.pi / 2 - a, 0), Vector3.new(chord, hh, rw), col, mat, o)
	end
end

-- Objets du contrat, des zones validees et tags : jamais touches, jamais ranges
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
-- contrat : instantane avant / apres (pieces et reperes du contrat, NextZoneWall, Collision_Fin, epee plasma)
local function dansContrat(d, root)
	local p = d
	while p and p ~= root do
		if PROT[p.Name] and p.Name ~= "Interieur" and p.Name ~= "Retouches_03" and p.Name ~= "Retouches_04" or p.Name:match("^ShelfSlot_") or p.Name:match("^Epee_") then return true end
		p = p.Parent
	end
	return false
end
local function snapshot(root, tag)
	local s, n = {}, 0
	for _, d in root:GetDescendants() do
		if (d:IsA("BasePart") or d:IsA("Attachment")) and dansContrat(d, root) then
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
local function snapshotTout()
	local a, na = snapshot(z5, "Z5")
	local b, nb = snapshot(z6, "Z6")
	for k, v in b do a[k] = v end
	return a, na + nb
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

-- objets a ranger (sauvegarde) et pieces a changer de matiere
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
local matPlan = {}

local n1 = { modules = 0, hublots = 0, grands = 0, accents = 0, neon = 0 }
local n2 = { cibles = 0, deja = 0, autres = {} }
local n3 = { amph = 0, pieces = 0, noires = 0 }
local n4 = { portiques = 0, carres = 0 }

-- ===================================================================================================================================================================
-- 1. ZONE 5 : blocs des cotes (Skyline/Proche_*) : petits hublots ranges, grand hublot rond a facettes, liseré d'accent
-- ===================================================================================================================================================================
local portholeBase = 0
local function buildR1()
	GRP = "Z5_Blocs"
	local sky = z5:FindFirstChild("Skyline")
	if not sky then note("! retouche 1 : Map/Zone_5/Skyline introuvable"); return end
	local mods = {}
	for _, m in sky:GetChildren() do
		if not m:IsA("BasePart") and m.Name:match("^Proche_[NS]_%d+$") then mods[#mods + 1] = m end
	end
	table.sort(mods, function(a, b) return a.Name < b.Name end)
	local g = fold("Blocs_Cotes", rf5)
	local plans = {}
	for idx, m in mods do
		local corps = m:FindFirstChild("Corps")
		if not (corps and corps:IsA("BasePart")) then
			note(("! retouche 1 : %s sans Corps, ignore."):format(m.Name))
			continue
		end
		local x0, x1, _, h, za, zb = aabb(corps)
		local sg = (za + zb) / 2 > 0 and 1 or -1
		local zf = sg > 0 and za or zb               -- plan de la face qui regarde la rue
		local out_ = -sg                              -- direction de la rue
		local w, xc = x1 - x0, (x0 + x1) / 2
		n1.modules += 1
		for _, d in m:GetChildren() do
			if d:IsA("BasePart") and (d.Name:match("^Hublot%d+$") or d.Name:match("^Hublot_Cadre%d+$")) and not protege(d, z5) then
				addRange(d, "petit hublot noir d'un bloc de cote (retouche 1 de zone56_06)")
				n1.hublots += 1
			end
		end
		-- hauteur du grand hublot : au milieu du vide entre Bande2 (bas) et Bande (haut)
		local yc = 0.45 * h
		local b1, b2 = m:FindFirstChild("Bande"), m:FindFirstChild("Bande2")
		if b1 and b2 and b1:IsA("BasePart") and b2:IsA("BasePart") then
			local _, _, _, t2 = aabb(b2)
			local _, _, bb1 = aabb(b1)
			yc = (t2 + bb1) / 2
		end
		plans[#plans + 1] = { m = m, idx = idx, xc = xc, w = w, h = h, zf = zf, out = out_, yc = yc, mf = fold(m.Name, g) }
	end
	-- budget : un grand hublot par bloc obligatoire (8 + 4 pieces), un 2e pour les blocs de 34 de large ou plus tant que le budget global le permet
	portholeBase = #plans
	local function porthole(pl, j, x)
		local gg = fold("Hublot" .. j, pl.mf)
		local cfF = CFrame.new(x, pl.yc, pl.zf + pl.out * 0.375) * CFrame.Angles(math.pi / 2, 0, 0)
		ringBlocks(gg, "Cadre", cfF, 8, 4.3, 1.2, 0.85, "#3A3F52", "Metal", {})
		local cfG = CFrame.new(x, pl.yc, pl.zf + pl.out * 0.18) * CFrame.Angles(math.pi / 2, 0, 0)
		poly(gg, "Verre", cfG, 8, 8.0, 0.4, "#0E1830", "Glass", {})
		n1.grands += 1
	end
	for _, pl in plans do
		porthole(pl, 1, pl.xc)
		-- liseré d'accent sous le toit : lime / orange en alternance ; Neon sur 1 bloc sur 2 au plus (les deux premiers de chaque groupe de 4), petite surface
		local k = pl.idx - 1
		local lime = (k % 2 == 0)
		local neon = (k % 4) < 2
		local za, zb = pl.zf - pl.out * 0.04, pl.zf + pl.out * 0.30
		mk(pl.mf, "Accent_Lisere", "Block", CFrame.new(pl.xc, pl.h - 2.7, (za + zb) / 2), Vector3.new(pl.w - 3, 0.6, math.abs(zb - za)), lime and "#9BFF3A" or "#F28C28", neon and "Neon" or "SmoothPlastic", {})
		n1.accents += 1
		if neon then n1.neon += 1 end
	end
	return plans, porthole
end

-- ===================================================================================================================================================================
-- 2. ZONE 5 : blocs granuleux de chaque cote d'UFO Mart -> SmoothPlastic
-- ===================================================================================================================================================================
local GRAN = { [Enum.Material.Concrete] = true, [Enum.Material.Granite] = true, [Enum.Material.Slate] = true, [Enum.Material.Basalt] = true, [Enum.Material.Pebble] = true }
local function buildR2()
	local racines = {}
	racines[#racines + 1] = z5:FindFirstChild("STORE_Z5_UfoMart")
	local r02 = z5:FindFirstChild("Retouches_02")
	racines[#racines + 1] = r02 and r02:FindFirstChild("Magasin_UfoMart")
	local r04 = z5:FindFirstChild("Retouches_04")
	racines[#racines + 1] = r04 and r04:FindFirstChild("UfoMart")
	local vus = {}
	for _, r in racines do
		for _, d in r:GetDescendants() do
			if d:IsA("BasePart") and not vus[d] and d.Transparency < 0.5 and not (d.Name == "Floor") then
				vus[d] = true
				local sz = d.Size
				local big = math.max(sz.X, sz.Y, sz.Z) >= 12
				local c = d.Position
				local u = c.X - Z5.xc
				local proche = c.Z > 0 and c.Z <= 200 and math.abs(u) >= 50 and math.abs(u) <= 100
				-- hors salle : jamais l'Interieur, la Collision_Coque ni le contrat
				local interdit = false
				local a = d
				while a and a ~= z5 do
					if a.Name == "Interieur" or a.Name == "Collision_Coque" or PROT[a.Name] and a.Name ~= "Retouches_04" or a.Name:match("^ShelfSlot_") or a.Name:match("^Shard_") then interdit = true; break end
					a = a.Parent
				end
				if big and proche and not interdit and (GRAN[d.Material] or d:GetAttribute("Z606_OrigMat")) then
					if d:GetAttribute("Z606_OrigMat") then
						n2.deja += 1
						note(("[DEJA] %s deja en SmoothPlastic (Z606_OrigMat)."):format(d:GetFullName()))
					else
						n2.cibles += 1
						matPlan[#matPlan + 1] = d
						note(("    retouche 2 : %s (%s, %s, taille %.0f x %.0f x %.0f, x %.1f, z %.1f)"):format(d:GetFullName(), d.Material.Name, "#" .. d.Color:ToHex(), sz.X, sz.Y, sz.Z, c.X, c.Z))
					end
				elseif big and GRAN[d.Material] and c.Z > 0 and c.Z <= 200 and math.abs(u) < 130 and not interdit then
					n2.autres[#n2.autres + 1] = ("%s (%s)"):format(d.Name, d.Material.Name)
				end
			end
		end
	end
end

-- ===================================================================================================================================================================
-- 3. ZONE 6 : amphores en cubes -> amphores a facettes
-- ===================================================================================================================================================================
local TERRE, NOIR = "#C8643C", "#2A2420"
local AMPH_MAT = "SmoothPlastic"
local function amphora(parent, nm, cf0, s, body, band)
	local function L(name, y0, y1, dia, n, col)
		poly(parent, nm .. "_" .. name, cf0 * CFrame.new(0, (y0 + y1) / 2 * s, 0), n, dia * s, (y1 - y0) * s, col, AMPH_MAT, {})
	end
	L("Pied", 0, 0.8, 1.6, 8, band)
	L("PanseA", 0.8, 1.7, 2.6, 8, body)
	L("PanseB", 1.7, 3.5, 3.4, 12, body)
	L("Bande", 2.75, 3.3, 3.8, 12, band) -- v2 : 3,56 -> 3,8 (C5 : faces de la bande a moins de 0,02 de la panse sur 2 pans)
	L("Epaule", 3.5, 4.4, 2.6, 8, body)
	L("Col", 4.4, 6.2, 1.4, 8, body)
	L("Levre", 6.2, 6.6, 2.2, 8, band)
	for _, sx in { -1, 1 } do
		local q = sx < 0 and "G" or "D"
		mk(parent, nm .. "_Anse" .. q, "Block", cf0 * CFrame.new(sx * 1.12 * s, 5.15 * s, 0), Vector3.new(0.3 * s, 1.7 * s, 0.45 * s), body, AMPH_MAT, {})
		mk(parent, nm .. "_AnseHaut" .. q, "Block", cf0 * CFrame.new(sx * 0.82 * s, 5.95 * s, 0), Vector3.new(0.84 * s, 0.3 * s, 0.40 * s), body, AMPH_MAT, {})
	end
end
local function boxLocal(parts, inv)
	local mn = Vector3.new(math.huge, math.huge, math.huge)
	local mx = Vector3.new(-math.huge, -math.huge, -math.huge)
	for _, p in parts do
		local cf, h = inv * p.CFrame, p.Size / 2
		for _, a in { -1, 1 } do for _, b in { -1, 1 } do for _, c in { -1, 1 } do
			local q = cf * Vector3.new(a * h.X, b * h.Y, c * h.Z)
			mn = Vector3.new(math.min(mn.X, q.X), math.min(mn.Y, q.Y), math.min(mn.Z, q.Z))
			mx = Vector3.new(math.max(mx.X, q.X), math.max(mx.Y, q.Y), math.max(mx.Z, q.Z))
		end end end
	end
	return mx - mn
end
local AMPH_RATIOS = {}
local AMPH_GROUPS = {}
local function buildR3()
	GRP = "Z6_Amphores"
	local g = fold("Amphores", rf6)
	local liste = {}
	for _, d in z6:GetDescendants() do
		if d:IsA("BasePart") and d.Name:match("_Pied$") and d.Parent then
			local nm = d.Name:match("^(.*)_Pied$")
			local par = d.Parent
			local noms = { "Pied", "VentreA", "VentreB", "Bande", "Col", "Levre", "AnseG", "AnseD" }
			local parts, ok = {}, true
			for _, k in noms do
				local o = par:FindFirstChild(nm .. "_" .. k)
				if o and o:IsA("BasePart") then parts[#parts + 1] = o else ok = false end
			end
			if ok and not protege(d, z6) and not d:IsDescendantOf(rf6) and not isRanged(d) then liste[#liste + 1] = { nm = nm, par = par, parts = parts, pied = d } end
		end
	end
	table.sort(liste, function(a, b) return (a.par:GetFullName() .. a.nm) < (b.par:GetFullName() .. b.nm) end)
	for _, a in liste do
		local pied = a.pied
		local s = pied.Size.X / 1.6
		local cf0 = pied.CFrame * CFrame.new(0, -0.4 * s, 0)
		local vA = a.par:FindFirstChild(a.nm .. "_VentreA")
		local c = vA.Color
		local noire = (c.R + c.G + c.B) < 0.7
		local body, band = TERRE, NOIR
		if noire then body, band = NOIR, TERRE; n3.noires += 1 end
		for _, o in a.parts do addRange(o, "amphore en cubes remplacee par une amphore a facettes (retouche 3 de zone56_06)") end
		local gg = fold(a.par.Name .. "_" .. a.nm, g)
		amphora(gg, a.nm, cf0, s, body, band)
		n3.amph += 1
		AMPH_GROUPS[#AMPH_GROUPS + 1] = { nom = a.par.Name .. "/" .. a.nm, folder = gg, orig = a.parts, cf0 = cf0, s = s }
	end
	for _, A in AMPH_GROUPS do
		local nw = {}
		for _, d in A.folder:GetChildren() do nw[#nw + 1] = d end
		n3.pieces += #nw
		local inv = A.cf0:Inverse()
		local bo, bn = boxLocal(A.orig, inv), boxLocal(nw, inv)
		AMPH_RATIOS[#AMPH_RATIOS + 1] = { A.nom, bn.X / bo.X, bn.Y / bo.Y, bn.Z / bo.Z, A.s }
	end
end

-- ===================================================================================================================================================================
-- 4. ZONE 6 : frise bleue sous le toit des portiques blancs des cotes
-- ===================================================================================================================================================================
local function buildR4()
	GRP = "Z6_Frises"
	local sky = z6:FindFirstChild("Skyline")
	if not sky then note("! retouche 4 : Map/Zone_6/Skyline introuvable"); return end
	local g = fold("Frises", rf6)
	local murs = {}
	for _, d in sky:GetChildren() do
		if d:IsA("BasePart") and d.Name:match("^Portique%a_%a_Mur$") then murs[#murs + 1] = d end
	end
	table.sort(murs, function(a, b) return a.Name < b.Name end)
	local FY0, FY1 = 14.8, 16.0
	for _, mur in murs do
		local x0, x1, y0, y1, za, zb = aabb(mur)
		local sg = (za + zb) / 2 > 0 and 1 or -1
		local zf = sg > 0 and za or zb            -- face du mur qui regarde la rue
		local out_ = -sg
		if FY0 < y0 or FY1 > y1 then note(("! %s : la frise (y %.1f a %.1f) sort du mur (y %.1f a %.1f)"):format(mur.Name, FY0, FY1, y0, y1)); continue end
		local nm = mur.Name:gsub("_Mur$", "")
		local gg = fold(nm, g)
		local za1, zb1 = zf + out_ * 0.03, zf + out_ * 0.23           -- 0,03 devant le mur, 0,2 d'epaisseur
		mk(gg, "Frise_Bleue", "Block", CFrame.new((x0 + x1) / 2, (FY0 + FY1) / 2, (za1 + zb1) / 2), Vector3.new(x1 - x0 - 0.6, FY1 - FY0, math.abs(zb1 - za1)), "#2E6FD0", "SmoothPlastic", {})
		local L = x1 - x0 - 0.6
		local n = math.floor((L - 4) / 6) + 1
		local zc0, zc1 = zf + out_ * 0.20, zf + out_ * 0.33
		for i = 1, n do
			local x = (x0 + x1) / 2 + (i - (n + 1) / 2) * 6
			mk(gg, "Carre_Dore" .. i, "Block", CFrame.new(x, (FY0 + FY1) / 2, (zc0 + zc1) / 2), Vector3.new(0.9, 0.9, math.abs(zc1 - zc0)), "#B8923A", "SmoothPlastic", {})
			n4.carres += 1
		end
		n4.portiques += 1
	end
end

-- ===================================================================================================================================================================
-- CONSTRUCTION
-- ===================================================================================================================================================================
local plans5
if not deja5 then plans5 = nil; local a, b = buildR1(); plans5 = { a, b } end
buildR2()
if not deja6 then buildR3(); buildR4() end

-- 2e grand hublot : seulement pour les blocs de 34 de large ou plus, tant que le budget global (MAX_PIECES) reste respecte avec 6 pieces de marge
local nSecond = 0
if plans5 and plans5[1] then
	local porthole = plans5[2]
	for _, pl in plans5[1] do
		if pl.w >= 34 and #NEW + 12 <= MAX_PIECES - 6 then
			GRP = "Z5_Blocs"
			-- les deux grands hublots sont a +- w/4 du centre : le premier est deja pose au centre, on recentre donc le groupe 1 et on pose le 2
			local g1 = pl.mf:FindFirstChild("Hublot1")
			if g1 then
				for _, d in g1:GetDescendants() do
					if d:IsA("BasePart") then d.CFrame = d.CFrame + Vector3.new(-pl.w / 4, 0, 0) end
				end
			end
			porthole(pl, 2, pl.xc + pl.w / 4)
			nSecond += 1
		end
	end
	note(("    retouche 1 : %d bloc(s) de 34 de large ou plus recoivent un 2e grand hublot (budget)."):format(nSecond))
end

-- ===================================================================================================================================================================
-- CONTROLES
-- ===================================================================================================================================================================
local problemes = 0
local function bad(s) problemes += 1; note("  ! " .. s) end
note("-- controles --")

-- pieces existantes (non rangees, hors de nous)
local EXIST = {}
for _, z in { z5, z6 } do
	for _, d in z:GetDescendants() do if d:IsA("BasePart") and not isRanged(d) then EXIST[#EXIST + 1] = d end end
end

-- comptes par retouche
note(("R1. zone 5, blocs des cotes : %d bloc(s) Proche_* trouves, %d petit(s) hublot(s) a ranger, %d grand(s) hublot(s) a facettes (dont %d en 2e), %d liseré(s) d'accent dont %d en Neon."):format(
	n1.modules, n1.hublots, n1.grands, nSecond, n1.accents, n1.neon))
if not deja5 then
	if n1.modules == 0 then bad("R1 : 0 bloc Proche_* trouve (Skyline/Proche_N_* et Proche_S_*)") end
	if n1.hublots == 0 then bad("R1 : 0 petit hublot trouve a ranger") end
	if n1.grands == 0 then bad("R1 : 0 grand hublot pose") end
	if n1.neon * 2 > n1.accents then bad("R1 : Neon sur plus d'1 bloc sur 2") end
end
note(("R2. zone 5, blocs granuleux d'UFO Mart : %d piece(s) a passer en SmoothPlastic, %d deja faite(s) ; autres grosses pieces granuleuses proches, laissees : %s."):format(
	n2.cibles, n2.deja, #n2.autres > 0 and table.concat(n2.autres, ", ", 1, math.min(#n2.autres, 8)) or "aucune"))
if n2.cibles + n2.deja == 0 then bad("R2 : 0 bloc granuleux trouve a gauche ni a droite d'UFO Mart (Masse_Flanc_*_Bas, Aile_*_Corps attendus)") end
note(("R3. zone 6, amphores : %d amphore(s) en cubes trouvee(s) (dont %d noire(s)), %d piece(s) neuves, %d piece(s) rangee(s)."):format(n3.amph, n3.noires, n3.pieces, n3.amph * 8))
for _, r in AMPH_RATIOS do
	note(("    %s : echelle %.2f, taille neuve / ancienne : x %.2f, y %.2f, z %.2f"):format(r[1], r[5], r[2], r[3], r[4]))
	for k = 2, 4 do if r[k] < 0.9 or r[k] > 1.1 then bad(("R3 %s : taille hors de +-10 %% (%.2f)"):format(r[1], r[k])); break end end
end
if not deja6 and n3.amph == 0 then bad("R3 : 0 amphore trouvee (zone6_01 : Amph1.. dans Grappe_A a D, Brisee*_Amph dans Transition)") end
note(("R4. zone 6, portiques blancs : %d portique(s) recoivent une frise bleue, %d carre(s) dore(s)."):format(n4.portiques, n4.carres))
if not deja6 and n4.portiques == 0 then bad("R4 : 0 portique Portique*_Mur trouve (Skyline)") end

-- C1. budget, scripts, Highlight, lumieres, tailles, collisions
do
	local scripts, hl, lum, coll, query, col2 = 0, 0, 0, 0, 0, 0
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
	note(("C1. %d pieces neuves (%d au plus) : %s ; %d piece(s) rangee(s) ; %d objet(s) range(s) en tout ; scripts %d, Highlight %d, lumieres %d, CanCollide vrai %d, CanQuery vrai %d (0 attendu partout)."):format(
		#NEW, MAX_PIECES, table.concat(t, ", "), #ranged, #ranged, scripts, hl, lum, coll, query))
	if #NEW > MAX_PIECES then bad("budget de pieces depasse") end
	if scripts > 0 or hl > 0 or lum > 0 or coll > 0 or query > 0 then bad("script, Highlight, lumiere, collision ou requete present sur nos pieces") end
	for _, r in NEW do
		if r.neon then
			local sz = r.p.Size
			local a = math.max(sz.X * sz.Y, sz.X * sz.Z, sz.Y * sz.Z)
			if a > 60 then bad(("surface Neon de %.0f (60 au plus) : %s"):format(a, r.p.Name)) end
		end
	end
end

-- C2. emprise des zones
do
	local hors = {}
	for _, r in NEW do
		local a, b = aabb(r.p)
		local zi = r.grp:match("^Z5") and Z5 or Z6
		if a < zi.x0 - 0.05 or b > zi.x1 + 0.05 then hors[#hors + 1] = r.p:GetFullName() .. (" [%s..%s]"):format(f(a), f(b)) end
	end
	note(("C2. emprise (zone 5 : x 1448 a 1938, zone 6 : x 1938 a 2468) : %d piece(s) neuve(s) hors emprise %s (0 attendu)."):format(#hors, table.concat(hors, " ; ", 1, math.min(#hors, 4))))
	if #hors > 0 then bad("pieces hors emprise") end
end

-- C3. contrat des magasins : instantane avant / apres (relance apres l'ecriture)
local snapAvant, nContrat = snapshotTout()
local function verifContrat(etat)
	local snap, n = snapshotTout()
	local diff, ex = 0, {}
	for k, v in snapAvant do if snap[k] ~= v then diff += 1; if #ex < 3 then ex[#ex + 1] = k end end end
	for k in snap do if snapAvant[k] == nil then diff += 1; if #ex < 3 then ex[#ex + 1] = k end end end
	local manq = 0
	for _, st in STORES do manq += #contratStructure(st) end
	note(("C3. contrat %s : %d pieces et reperes compares (Window, WindowFractured, Shutter, Door, Bounds, SignPart, Floor, ShelfSlot, GuardSpawn, InfoPoint, ReqSignPoint, Collision_Coque, NextZoneWall, Collision_Fin, epee plasma), %d difference(s) %s, %d element(s) manquant(s), tag NPCStore verifie."):format(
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
	for _, d in matPlan do if #Tags:GetTags(d) > 0 then nTag += 1 end end
	if nTag > 0 then bad(("%d objet(s) tague(s) parmi ceux a ranger ou changer"):format(nTag)) end
end

-- C4. rien de neuf dans les 12 studs devant chaque vitre (boite x +-38,5, y 1 a 35, z 12 devant la vitre)
do
	local tot = 0
	for _, st in STORES do
		local sg = st.sg
		local zlo, zhi = sg * (ZW - 12), sg * (ZW + PLAN)
		if zlo > zhi then zlo, zhi = zhi, zlo end
		local vx0, vx1 = st.zi.xc - 38.485, st.zi.xc + 38.485
		local dedans = {}
		for _, r in NEW do
			local a, b, c, d2, e, g = aabb(r.p)
			if a < vx1 and b > vx0 and c < 35.037 and d2 > 1.037 and e < zhi and g > zlo then dedans[#dedans + 1] = r.p:GetFullName() end
		end
		tot += #dedans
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
	local function boite(p, neuf)
		if p:IsA("Part") and p.Shape == Enum.PartType.Block and p.Transparency < 1 and aligned(p.CFrame) then
			local a, b, c, d, e, g = aabb(p)
			return { p = p, a, b, c, d, e, g, neuf = neuf }
		end
	end
	for _, r in NEW do
		local B = boite(r.p, true)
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
		local B = boite(p, false)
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
	note(("C5. %d blocs alignes neufs controles contre eux-memes et %d blocs existants : %d paire(s) de faces coplanaires de meme sens a moins de 0,025 (0 attendu) %s. Lattes et anneaux : epaisseurs decalees de 0,03 par construction."):format(
		#blocsNeufs, nEx, #zf, table.concat(zf, " | ", 1, math.min(#zf, 20))))
	if #zf > 0 then bad("z-fighting possible : voir la liste ci-dessus") end
end

-- C7. rien de neuf dans les salles : Bounds de chaque magasin elargie de 2 en x et z ; les pieces ranges ne sont pas concernees
do
	local nMien = 0
	for _, st in STORES do
		local b = st.model:FindFirstChild("Bounds")
		if b then
			local bx0, bx1, by0, by1, bz0, bz1 = aabb(b)
			bx0, bx1, bz0, bz1 = bx0 - 2, bx1 + 2, bz0 - 2, bz1 + 2
			local n = 0
			for _, r in NEW do
				local a, c, d2, e, g, h = aabb(r.p)
				if a < bx1 and c > bx0 and d2 < by1 and e > by0 and g < bz1 and h > bz0 then n += 1; nMien += 1; bad(("C7 %s : piece neuve dans les Bounds : %s"):format(st.key, r.p:GetFullName())) end
			end
			-- aucune amphore, aucun hublot range ne vient des salles : la protection (Interieur, STORE_*) l'ecarte, controle ici sur la liste rangee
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
	note(("C7. rien de neuf dans les salles (Bounds + 2 des 4 magasins) : %d piece(s) neuve(s) dedans (0 attendu)."):format(nMien))
end

-- C8. sol vide d'au moins 40 autour des grappes existantes : aucune piece neuve au sol (y < 2,5) hors amphores remplacees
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
	for _, c in z6:GetChildren() do if c.Name:match("^Grappe_") then ajoute(c) end end
	local r03 = z6:FindFirstChild("Retouches_03")
	if r03 then for _, c in r03:GetChildren() do if c.Name:match("^Grappe_") then ajoute(c) end end end
	local nSol, pires = 0, math.huge
	for _, r in NEW do
		if r.grp ~= "Z6_Amphores" then
			local a, b, c, _, e, g = aabb(r.p)
			if c < 2.5 then
				nSol += 1
				for _, o in boxes do
					local dx = math.max(0, a - o[2], o[1] - b)
					local dz = math.max(0, e - o[6], o[5] - g)
					local dd = math.sqrt(dx * dx + dz * dz)
					if dd < pires then pires = dd end
				end
				if pires < GAP then bad(("C8 : piece neuve au sol a %.1f d'une grappe : %s"):format(pires, r.p:GetFullName())) end
			end
		end
	end
	note(("C8. sol vide autour des grappes (%d pieces de grappes comparees) : %d piece(s) neuve(s) au sol hors amphores remplacees (0 attendu, 40 d'ecart si elles existent)."):format(#boxes, nSol))
end

note(("RESULTAT DES CONTROLES : %d probleme(s)."):format(problemes))
if DRY_RUN then
	tmp:Destroy()
	note(("[Z56 06] DRY_RUN termine : %d pieces neuves, %d objet(s) a ranger, %d piece(s) a changer de matiere, rien n'est ecrit dans Map."):format(#NEW, #ranged, #matPlan))
	return fin()
end
if problemes > 0 then
	tmp:Destroy()
	note("[Z56 06] ARRET : des controles sont rouges, rien n'est ecrit (relire les lignes « ! » ci-dessus).")
	return fin()
end
if #NEW == 0 and #matPlan == 0 and #ranged == 0 then
	tmp:Destroy()
	note("[Z56 06] [DEJA] rien a poser ni a ranger.")
	return fin()
end

-- ECRITURE ---------------------------------------------------------------------------------------------------------------------------------------------------------
CH:SetWaypoint("zone56_06 debut")
local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local nmB, kB = BK_NAME, 1
while mb:FindFirstChild(nmB) do kB += 1; nmB = BK_NAME .. "_" .. kB end
local bk = Instance.new("Folder")
bk.Name = nmB
bk:SetAttribute("Etape", STEP)
bk:SetAttribute("Horodatage", os.time())
local rg = Instance.new("Folder"); rg.Name = "Ranges"; rg.Parent = bk
local mt = Instance.new("Folder"); mt.Name = "Materiaux"; mt.Parent = bk
for _, r in ranged do
	local o = r.obj
	o:SetAttribute("OrigParent", o.Parent:GetFullName())
	if o:IsA("BasePart") then o:SetAttribute("OrigColor", o.Color) end
	o:SetAttribute("Z606_Raison", r.why)
	o.Parent = rg
end
for _, d in matPlan do
	local fiche = Instance.new("Folder"); fiche.Name = d.Name; fiche.Parent = mt
	fiche:SetAttribute("OrigParent", d:GetFullName())
	fiche:SetAttribute("OrigMat", d.Material.Name)
	fiche:SetAttribute("OrigColor", d.Color)
	d:SetAttribute("Z606_OrigMat", d.Material.Name)
	d:SetAttribute("Z606_OrigColor", d.Color)
	d.Material = Enum.Material.SmoothPlastic
end
bk.Parent = mb
if #rf5:GetDescendants() > 0 then rf5.Parent = z5 end
if #rf6:GetDescendants() > 0 then rf6.Parent = z6 end
tmp:Destroy()
CH:SetWaypoint("zone56_06 fin")
note(("sauvegarde : MapBackups/%s/Ranges (%d objet(s) ranges avec OrigParent et OrigColor), Materiaux (%d fiche(s))."):format(nmB, #ranged, #matPlan))
if verifContrat("apres") > 0 then note("  ! contrat modifie apres l'ecriture : MODE = \"RESTAURER\" puis relire.") end
note(("[Z56 06] ECRITURE terminee : Map/Zone_5/Retouches_06 et Map/Zone_6/Retouches_06 (%d pieces neuves). Retour en arriere : MODE = \"RESTAURER\". Ensuite : ContractChecker, puis planche de 4 vues."):format(#NEW))
return fin()
