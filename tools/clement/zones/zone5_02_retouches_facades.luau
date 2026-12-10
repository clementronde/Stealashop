--!nocheck
-- MAP-022 : ZONE 5 « ESPACE », retouches apres la DA (map-zones, 10/12). A passer APRES zone5_01_construire.luau (Map/Zone_5 doit exister, attribut Map022Z5).
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, avec le jeton. DRY_RUN = true par defaut : une copie de Map/Zone_5 est retouchee dans un dossier temporaire
-- (_Z5_RETOUCHE_BUILD), controlee, puis DETRUITE ; rien n'est ecrit dans Map. Lire la sortie (viser 0 probleme), puis DRY_RUN = false.
-- ECRITURE : sauvegarde ServerStorage/MapBackups/<date>_zone5_02_retouches (copie de Zone_5 avant retouches, tags notes dans TagsSauvegarde), puis Map/Zone_5 est remplace par la copie retouchee.
-- REJOUABLE : si Map/Zone_5 porte deja l'attribut R02, la copie repart de la sauvegarde (Zone_5_avant) : la relance remplace les retouches, elle ne les empile pas.
-- MODE = "RESTAURER" remet Zone_5_avant de la derniere sauvegarde zone5_02 non restauree.
-- Ne touche QUE Map/Zone_5 (et MapBackups). Il ne detruit que son propre dossier (Retouches_02). Aucun Script, aucun Highlight, aucune lumiere, jamais Lighting ni Sky.
-- JAMAIS touches : Window, WindowFractured, Shutter, Door, Bounds, SignPart, ShelfSlot, GuardSpawn, InfoPoint, ReqSignPoint, Floor, Collision_Coque (controle par instantane avant/apres).
--
-- CE QUE FAIT LE SCRIPT (MODE = "POSER"), par ordre de priorite :
--  1. Hublots des deux facades : chaque disque devient un verre bleu nuit (Glass) en retrait de 0,8 ; anneau a facettes (10 blocs, 1,5 de large, 1,0 de saillie) en argent chaud autour.
--  2. Corniche de 86 x 4 x 6,4 au-dessus du rideau (y 69,2 a 73,2 : elle ne cache ni la vitre ni le Shutter ouvert, qui occupe y 35 a 69), 4 consoles Wedge dessous (hors de la largeur du
--     rideau), un auvent de porte (u 42 a 57, y 15,3) avec 2 consoles ; un seul liseré de 0,5 (or terne) sur la corniche. Rien de neuf dans les 12 studs devant la vitre.
--  3. Bloc brise : deux ailes en retrait de 3 studs (hautes de 12 et de 18) de chaque cote du magasin, 2 tuyaux a 8 pans (Ø 3), un panneau a facettes, bandeaux d'etage (y 18 et y 40).
--  4. Couleurs : tout jaune vif (lime neon) devient or terne #B8963E ou cyan doux ; un seul liseré ; orange / corail sur les enseignes ; Sol.Bord_* en cyan doux.
--  5. Fond : 20 tours a dome / antenne / disque de 104 a 150 derriere les modules proches (pas de recouvrement avec le decor de zone5_01) ; grande planete a anneaux a facettes et lune
--     sur l'axe de la rue (x 1850, y 128, z 0), visible de x 1460, sans depasser x 1938.
--  6. Chaussee : joints longitudinaux, plaques claires (tops <= 0,125), 3 regards lumineux plats (Neon, sans lumiere) sur les trottoirs.
local MODE = "POSER"            -- "POSER" ou "RESTAURER"
local DRY_RUN = true
local DATE = "2026-12-10"
local STEP = "zone5_02"
local NOM_SAUVEGARDE = "zone5_02_retouches"
local DEV_PLACE_ID = 131580149465482
local X0, X1, XC = 1448, 1938, 1693
local ZW = 120.375                   -- plan de la vitre
local PLAN = -0.375                  -- plan de facade (depuis la vitre)
local TMP = "_Z5_RETOUCHE_BUILD"
local RFN = "Retouches_02"

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f(n) return n and ("%.2f"):format(n) or "-" end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[Z5 02] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
if MODE ~= "POSER" and MODE ~= "RESTAURER" then note("ARRET : MODE doit valoir POSER ou RESTAURER."); return fin() end
if game:GetService("RunService"):IsRunning() then note("[Z5 02] ARRET : Play en cours, le script ne tourne qu'en Edit."); return fin() end
local SS = game:GetService("ServerStorage")
local CS = game:GetService("ChangeHistoryService")
local Tags = game:GetService("CollectionService")
local map = workspace:FindFirstChild("Map")
if not map then note("[Z5 02] ARRET : Workspace/Map est absent."); return fin() end
local z5 = map:FindFirstChild("Zone_5")
if not z5 or not z5:GetAttribute("Map022Z5") then
	note("[Z5 02] ARRET : Map/Zone_5 absent ou sans l'attribut Map022Z5 (passer zone5_01 d'abord).")
	return fin()
end
note(("[Z5 02] zone 5 Espace, retouches : %s, %s"):format(MODE, DRY_RUN and "DRY_RUN (rien n'est ecrit dans Map)" or "ECRITURE"))

local function backupsFolder()
	local mb = SS:FindFirstChild("MapBackups")
	if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
	return mb
end
local function sansTags(root)
	local n = 0
	for _, d in root:GetDescendants() do
		local t = Tags:GetTags(d)
		if #t > 0 then d:SetAttribute("TagsSauvegarde", table.concat(t, ",")); for _, x in t do Tags:RemoveTag(d, x) end; n += 1 end
	end
	return n
end
local function remetTags(root)
	for _, d in root:GetDescendants() do
		local t = d:GetAttribute("TagsSauvegarde")
		if t then for x in string.gmatch(t, "[^,]+") do Tags:AddTag(d, x) end; d:SetAttribute("TagsSauvegarde", nil) end
	end
end
local function sauvegardes(oldestFirst)
	local mb = SS:FindFirstChild("MapBackups")
	local liste = {}
	if mb then
		for _, b in mb:GetChildren() do
			if b:GetAttribute("Etape") == STEP and not b:GetAttribute("Restaure") and b:FindFirstChild("Zone_5_avant") then liste[#liste + 1] = b end
		end
	end
	table.sort(liste, function(a, b)
		local ta, tb = a:GetAttribute("Horodatage") or 0, b:GetAttribute("Horodatage") or 0
		if oldestFirst then return ta < tb end
		return ta > tb
	end)
	return liste[1]
end

-- RESTAURER --------------------------------------------------------------------------------------------------------------------------------------------------------
if MODE == "RESTAURER" then
	local bk = sauvegardes(false)
	if not bk then note("ARRET : aucune sauvegarde zone5_02 non restauree dans ServerStorage/MapBackups."); return fin() end
	note(("sauvegarde choisie : MapBackups/%s ; Zone_5 actuel sera remplace par Zone_5_avant."):format(bk.Name))
	if DRY_RUN then note("[Z5 02] DRY_RUN termine : la restauration remplacerait Map/Zone_5 par la version d'avant les retouches."); return fin() end
	CS:SetWaypoint("zone5_02 restaurer debut")
	z5:Destroy()
	local c = bk.Zone_5_avant:Clone(); c.Name = "Zone_5"; remetTags(c); c.Parent = map
	bk:SetAttribute("Restaure", true)
	CS:SetWaypoint("zone5_02 restaurer fin")
	note("[Z5 02] RESTAURATION terminee (la sauvegarde reste, marquee Restaure).")
	return fin()
end

-- SOURCE : Zone_5 actuel, ou (relance) la sauvegarde d'avant les retouches ----------------------------------------------------------------------------------------
if workspace:FindFirstChild(TMP) then workspace[TMP]:Destroy() end
local tmp = Instance.new("Folder"); tmp.Name = TMP; tmp.Parent = workspace
local relance = z5:GetAttribute("R02") == true
local cand, bkExistant = nil, nil
local function tagCount(root)
	local t = {}
	for _, d in root:GetDescendants() do for _, x in Tags:GetTags(d) do t[x] = (t[x] or 0) + 1 end end
	for _, x in Tags:GetTags(root) do t[x] = (t[x] or 0) + 1 end
	return t
end
if relance then
	bkExistant = sauvegardes(true)
	if not bkExistant then tmp:Destroy(); note("[Z5 02] ARRET : Zone_5 est deja retouche (R02) et aucune sauvegarde zone5_02 n'existe : rien touche."); return fin() end
	cand = bkExistant.Zone_5_avant:Clone(); cand.Name = "Zone_5"; remetTags(cand)
	note(("relance : la copie repart de MapBackups/%s (Zone_5_avant), les retouches precedentes sont remplacees (toute autre modif faite depuis dans Zone_5 serait perdue)."):format(bkExistant.Name))
else
	cand = z5:Clone(); cand.Name = "Zone_5"
	local a, b = tagCount(z5), tagCount(cand)
	for k, v in a do if b[k] ~= v then tmp:Destroy(); note("[Z5 02] ARRET : la copie ne garde pas les tags (" .. k .. ") : rien touche."); return fin() end end
end
cand.Parent = tmp
local old = cand:FindFirstChild(RFN); if old then old:Destroy() end

-- ===================================================================================================================================================================
-- OUTILS
-- ===================================================================================================================================================================
local rng = Random.new(5151)
local function R(a, b) return rng:NextNumber(a, b) end
local function rad(d) return math.rad(d) end
local SILVER, SILVER2, GOLD, NAVY, DEEP, CORAIL, ORANGE, CYAN = "#D6CDB8", "#B5AC98", "#B8963E", "#2A4A8C", "#14203A", "#FF6F59", "#F28A2E", "#8FD3DE"
local NEW = {}
local CAT = "Divers"
local rf = Instance.new("Folder"); rf.Name = RFN; rf:SetAttribute("Map022Z5_02", true); rf.Parent = cand
local function fold(name, parent) local d = Instance.new("Folder"); d.Name = name; d.Parent = parent or rf; return d end
local function mk(parent, name, shape, cf, size, col, mat, o)
	o = o or {}
	local p
	if shape == "Wedge" then p = Instance.new("WedgePart") else p = Instance.new("Part"); p.Shape = Enum.PartType[shape or "Block"] end
	p.Name = name; p.Anchored = true; p.Size = size; p.CFrame = cf
	p.Color = Color3.fromHex(col); p.Material = Enum.Material[mat or "SmoothPlastic"]
	p.CanCollide = false; p.CanTouch = false; p.CanQuery = o.q ~= false; p.CastShadow = o.sh == true
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if o.tr then p.Transparency = o.tr end
	p.Parent = parent
	NEW[#NEW + 1] = { p = p, cat = o.cat or CAT }
	return p
end
local function WB(parent, name, x0, x1, y0, y1, z0, z1, col, mat, o)
	return mk(parent, name, "Block", CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), Vector3.new(x1 - x0, y1 - y0, z1 - z0), col, mat, o)
end
local function WCylV(parent, name, x, y, z, dia, h, col, mat, o)
	return mk(parent, name, "Cylinder", CFrame.new(x, y, z) * CFrame.Angles(0, 0, rad(90)), Vector3.new(h, dia, dia), col, mat, o)
end
local function WCylZ(parent, name, x, y, z, dia, len, col, mat, o)
	return mk(parent, name, "Cylinder", CFrame.new(x, y, z) * CFrame.Angles(0, rad(90), 0), Vector3.new(len, dia, dia), col, mat, o)
end
local function WBall(parent, name, x, y, z, sx, sy, sz, col, mat, o)
	return mk(parent, name, "Ball", CFrame.new(x, y, z), Vector3.new(sx, sy or sx, sz or sx), col, mat, o)
end
-- repere d'un magasin : u = x - XC, d = profondeur depuis le plan de la vitre (z = sg * (ZW + d)), meme convention que zone5_01
local function LP(st, u, y, d) return Vector3.new(XC + u, y, st.sg * (ZW + d)) end
local function SB(st, parent, name, u0, u1, y0, y1, d0, d1, col, mat, o)
	local za, zb = ZW + d0, ZW + d1
	if st.sg < 0 then za, zb = -zb, -za end
	return WB(parent, name, XC + u0, XC + u1, y0, y1, za, zb, col, mat, o)
end
-- console triangulaire (Wedge) : angle droit en haut du mur (d = dWall), sort de `depth` vers la rue, haute de hgt sous yTop
local function bracket(st, parent, name, u, yTop, dWall, w, hgt, depth, col, mat)
	local pos = LP(st, u, yTop - hgt / 2, dWall - depth / 2)
	local cf = CFrame.new(pos) * CFrame.Angles(0, st.sg < 0 and math.pi or 0, 0) * CFrame.Angles(0, 0, math.pi)
	return mk(parent, name, "Wedge", cf, Vector3.new(w, hgt, depth), col, mat, {})
end
-- prisme a 8 pans (dia = entre-plats) : 4 blocs tournes de 45 degres, hauteurs decalees de 0,03 (pas de faces coplanaires)
local function oct(parent, name, x, z, y0, y1, dia, col, mat, step)
	step = step or 0.03
	local s = dia * math.tan(math.pi / 8)
	for k = 0, 3 do
		mk(parent, name .. "_" .. k, "Block", CFrame.new(x, (y0 + y1) / 2, z) * CFrame.Angles(0, rad(45 * k), 0), Vector3.new(s, (y1 - y0) - 2 * step * k, dia), col, mat, {})
	end
end
-- anneau a facettes dans le plan de la facade (n blocs), de rIn a rOut, de d0 (devant) a d1 (dans le mur) ; blocs pairs reculés de 0,03
local function ring(st, parent, nm, u, y, rIn, rOut, n, d0, d1, col, mat)
	local rc, rw = (rIn + rOut) / 2, rOut - rIn
	local chord = 2 * rc * math.tan(math.pi / n)
	for i = 1, n do
		local a = (i - 0.5) / n * 2 * math.pi
		local dd0 = d0 + ((i % 2 == 0) and 0.03 or 0)
		mk(parent, nm .. i, "Block", CFrame.new(LP(st, u + rc * math.cos(a), y + rc * math.sin(a), (dd0 + d1) / 2)) * CFrame.Angles(0, 0, a + math.pi / 2),
			Vector3.new(chord * 1.06, rw, d1 - dd0), col, mat, {})
	end
end

local CONTRACT = { Window = true, WindowFractured = true, Shutter = true, Door = true, Bounds = true, SignPart = true, Floor = true, Collision_Coque = true,
	ShelfSlot_01 = true, GuardSpawn = true, InfoPoint = true, ReqSignPoint = true }
local function dansContrat(d, root)
	local p = d
	while p and p ~= root do
		if CONTRACT[p.Name] or p.Name:match("^ShelfSlot_") then return true end
		p = p.Parent
	end
	return false
end
local function snapshot(root)
	local s, n = {}, 0
	for _, d in root:GetDescendants() do
		if (d:IsA("BasePart") or d:IsA("Attachment")) and dansContrat(d, root) then
			local path, p = d.Name, d.Parent
			while p and p ~= root do path = p.Name .. "/" .. path; p = p.Parent end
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
local snapAvant, nContrat = snapshot(cand)
local nLumAvant = 0
for _, d in cand:GetDescendants() do if d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight") then nLumAvant += 1 end end

local STORES = {
	{ key = "UfoMart", name = "STORE_Z5_UfoMart", sg = 1, W = 80, hL = 12, hR = 18, wing = "#6C7A96", wing2 = "#8794B0", orn = ORANGE, lit = "#8FDDE8", dk = "#1B2238", corn = "#7D8AA3" },
	{ key = "Lab51", name = "STORE_Z5_Lab51", sg = -1, W = 70, hL = 18, hR = 12, wing = "#7A6F8C", wing2 = "#9A8FAE", orn = CORAIL, lit = "#FF9A72", dk = "#2B3040", corn = "#CFC6B2" },
}
for _, st in STORES do
	st.model = cand:FindFirstChild(st.name)
	if not st.model then tmp:Destroy(); note("[Z5 02] ARRET : " .. st.name .. " introuvable dans Map/Zone_5."); return fin() end
	st.rf = fold("Magasin_" .. st.key)
end

-- ===================================================================================================================================================================
-- 4. COULEURS : le jaune vif (lime neon) devient or terne ou cyan doux (fait en premier, sur l'existant)
-- ===================================================================================================================================================================
local LIME = Color3.fromHex("#9BFF3A")
local function estLime(c)
	local dr, dg, db = c.R - LIME.R, c.G - LIME.G, c.B - LIME.B
	return math.sqrt(dr * dr + dg * dg + db * db) < 0.10
end
local function ancetre(d, nom)
	local p = d.Parent
	while p and p ~= cand do if p.Name == nom then return true end; p = p.Parent end
	return false
end
local function recolor()
	local nOr, nCy, nAut = 0, 0, 0
	for _, d in cand:GetDescendants() do
		if d:IsA("BasePart") and estLime(d.Color) and not dansContrat(d, cand) and not d:IsDescendantOf(rf) then
			if d.Name:match("^Tube_Liquide") then d.Color = Color3.fromHex("#7EE08A"); nAut += 1
			elseif d.Name == "Soucoupe_Coeur" then d.Color = Color3.fromHex("#FF8A4C"); d.Material = Enum.Material.Neon; nAut += 1
			elseif d.Name == "Lampe" then d.Color = Color3.fromHex(CORAIL); d.Material = Enum.Material.Neon; nAut += 1
			elseif ancetre(d, "Grappes") or ancetre(d, "Sol") then d.Color = Color3.fromHex(CYAN); d.Material = Enum.Material.Neon; nCy += 1
			else d.Color = Color3.fromHex(GOLD); d.Material = Enum.Material.Metal; nOr += 1 end
		end
	end
	note(("4. couleurs : %d pieces jaune vif -> or terne %s (Metal), %d -> cyan doux (grappes et Sol.Bord_*), %d cas particuliers (coeur de soucoupe, lampes de dome, liquide du tube)."):format(nOr, GOLD, nCy, nAut))
end
recolor()
local nIcone = 0
for _, st in STORES do
	for _, d in st.model.Facade:GetChildren() do
		if d.Name:match("^Icone_Disque") then d.Color = Color3.fromHex(st.orn); nIcone += 1 end
	end
end

-- ===================================================================================================================================================================
-- 1. HUBLOTS : verre bleu nuit en retrait, anneau a facettes argent chaud (1,5 de large, 1 de saillie)
-- ===================================================================================================================================================================
local function hublots(st)
	local list = {}
	for _, d in st.model.Facade:GetChildren() do
		local i = d.Name:match("^Hublot(%d+)$")
		if i and d:IsA("BasePart") then list[#list + 1] = { d = d, i = tonumber(i) } end
	end
	table.sort(list, function(a, b) return a.i < b.i end)
	local g = fold("Hublots_Anneaux", st.rf)
	CAT = st.key .. " dehors"
	for _, h in list do
		local d = h.d
		local u, y = d.Position.X - XC, d.Position.Y
		d.Size = Vector3.new(0.45, 3.4, 3.4)
		d.CFrame = d.CFrame + Vector3.new(0, 0, st.sg * 0.375)
		if h.i % 3 == 0 then d.Color = Color3.fromHex(st.lit); d.Material = Enum.Material.Neon
		else d.Color = Color3.fromHex(NAVY); d.Material = Enum.Material.Glass; d.Reflectance = 0.1 end
		ring(st, g, ("Anneau%02d_"):format(h.i), u, y, 1.9, 3.4, 10, PLAN - 1.0, PLAN + 0.1, SILVER, "Metal")
	end
	return #list
end

-- ===================================================================================================================================================================
-- 2. CORNICHE, AUVENT DE PORTE, CONSOLES ; bandeaux d'etage ; enseignes orange / corail
-- ===================================================================================================================================================================
local function corniche(st)
	CAT = st.key .. " dehors"
	local g = fold("Corniche_Auvent", st.rf)
	local dB = PLAN + 0.05
	-- au-dessus du rideau ouvert (qui monte jusqu'a y 69,04) : ne le cache pas
	SB(st, g, "Corniche_Dalle", -43, 43, 69.2, 73.2, -6.4, dB, st.corn, "Metal", { sh = true })
	SB(st, g, "Corniche_Lisere", -42.6, 42.6, 71.2, 71.7, -6.45, -6.3, GOLD, "Metal", {})      -- l'unique liseré de 0,5
	for i, u in { -42, -39.4, 39.4, 42 } do bracket(st, g, "Corniche_Console" .. i, u, 69.2, dB, 1.6, 5.5, 5.2, st.dk, "Metal") end
	-- auvent de porte (au-dessus de la porte, hors de la largeur de la vitre)
	-- (auvent de porte retire le 10/12 : ses consoles tombaient sous y 14 dans les 12 studs devant la vitre et arretaient un rayon (C4, C4b))
	-- bandeaux d'etage : y 18 et y 40, du mur de la porte jusqu'a l'aileron (jamais devant la vitre ni le rideau)
	local uEnd = st.W - 3.5 - 0.1
	for _, s in { -1, 1 } do
		for k, yy in { 18.0, 40.0 } do
			SB(st, g, ("Bandeau%d_%s"):format(k, s < 0 and "G" or "D"), s > 0 and 40.3 or -uEnd, s > 0 and uEnd or -40.3, yy, yy + 1.4, -1.0, PLAN + 0.2, SILVER2, "Metal", {})
		end
	end
	-- enseignes : anneau orange / corail autour des symboles des murs du haut
	for _, s in { -1, 1 } do
		local nm = s < 0 and "G" or "D"
		if st.key == "UfoMart" then
			ring(st, g, "Enseigne_Anneau" .. nm .. "_", s * 51, 63.2, 5.75, 6.5, 12, PLAN - 0.9, PLAN + 0.1, CORAIL, "SmoothPlastic")
		else
			ring(st, g, "Enseigne_Anneau" .. nm .. "_", s * 51, 63.2, 4.0, 5.6, 12, PLAN - 0.9, PLAN + 0.1, CORAIL, "SmoothPlastic")
			local p = LP(st, s * 51, 63.2, PLAN - 0.15)
			WCylZ(g, "Enseigne_Oeil" .. nm, p.X, p.Y, p.Z, 7.4, 0.5, DEEP, "Glass", {})
			local q = LP(st, s * 51, 63.2, PLAN - 0.4)
			WCylZ(g, "Enseigne_Pupille" .. nm, q.X, q.Y, q.Z, 2.8, 0.5, ORANGE, "Neon", {})
		end
	end
end

-- ===================================================================================================================================================================
-- 3. BLOC BRISE : ailes en retrait de 3 (12 et 18), tuyaux a 8 pans, panneau a facettes
-- ===================================================================================================================================================================
local function ailes(st)
	CAT = st.key .. " dehors"
	local g = fold("Ailes", st.rf)
	local d0, d1 = PLAN + 3.0, 44
	for _, s in { -1, 1 } do
		local H = s < 0 and st.hL or st.hR
		local nm = s < 0 and "G" or "D"
		local ua, ub = s > 0 and (st.W + 0.03) or -(st.W + 16.03), s > 0 and (st.W + 16.03) or -(st.W + 0.03)
		local uc = (ua + ub) / 2
		SB(st, g, "Aile_" .. nm .. "_Corps", ua, ub, 0, H, d0, d1, st.wing, "Concrete", { sh = true })
		SB(st, g, "Aile_" .. nm .. "_Corniche", s > 0 and ua or ua - 0.5, s > 0 and ub + 0.5 or ub, H, H + 0.9, d0 - 0.5, d1 + 0.3, st.wing2, "Metal", {})
		for k, du in { -4, 4 } do
			SB(st, g, ("Aile_%s_Fenetre%d"):format(nm, k), uc + du - 2.5, uc + du + 2.5, (H == 18 and 15.4 or 7.0) - 1.3, (H == 18 and 15.4 or 7.0) + 1.3, d0 - 0.15, d0 + 0.35, NAVY, "Glass", {})
		end
		-- tuyau a 8 pans (Ø 3) dans l'angle exterieur, au-dessus de l'aile, avec colliers et chapeau
		local pu = s > 0 and (ub - 1.7) or (ua + 1.7)
		local p = LP(st, pu, 0, d0 - 1.45)
		oct(g, "Tuyau_" .. nm, p.X, p.Z, 0.03, H + 6, 3, SILVER, "Metal") -- pied a 0,03 (seuil C5 : 0,02) : pas dans le plan du dessous de l'aile (y 0)
		for k, yy in { H * 0.35, H * 0.75 } do oct(g, ("Tuyau_%s_Collier%d"):format(nm, k), p.X, p.Z, yy, yy + 0.8, 3.8, st.dk, "Metal", 0.03) end
		oct(g, "Tuyau_" .. nm .. "_Chapeau", p.X, p.Z, H + 6, H + 6.8, 3.7, st.dk, "Metal", 0.03)
		-- panneau a facettes (3 pans en zigzag) sur l'aile haute
		if H == 18 then
			local fc = LP(st, uc, 9, d0 - 0.65)
			for k = 1, 3 do
				mk(g, "Panneau_Facette" .. k, "Block", CFrame.new(fc.X + (k - 2) * 3.0, fc.Y, fc.Z) * CFrame.Angles(0, rad((k % 2 == 1) and 28 or -28), 0),
					Vector3.new(3.4, 9, 0.7), (k % 2 == 1) and st.orn or st.wing2, "SmoothPlastic", {})
			end
		end
	end
end

-- ===================================================================================================================================================================
-- 5. FOND : tours derriere les modules proches, grande planete sur l'axe de la rue
-- ===================================================================================================================================================================
local fondF = fold("Fond")
local PAL = { "#8B84A6", "#6F7FA6", "#A7A1B6", "#5E5A86", "#9AA6BC", "#7A6F8C" }
local occ = {}
local function addOcc(x0, x1, z0, z1, m) m = m or 0; occ[#occ + 1] = { x0 - m, x1 + m, math.min(z0, z1) - m, math.max(z0, z1) + m } end
local function aabb(p)
	local c, s = p.CFrame, p.Size
	local r, u, l = c.RightVector, c.UpVector, c.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	local q = c.Position
	return q.X - hx, q.X + hx, q.Y - hy, q.Y + hy, q.Z - hz, q.Z + hz
end
local function fondOcc()
	local sky = cand:FindFirstChild("Skyline")
	if sky then
		for _, g in sky:GetChildren() do
			local a0, a1, c0, c1 = math.huge, -math.huge, math.huge, -math.huge
			for _, p in g:GetDescendants() do
				if p:IsA("BasePart") then local x0, x1, _, _, z0, z1 = aabb(p); a0, a1, c0, c1 = math.min(a0, x0), math.max(a1, x1), math.min(c0, z0), math.max(c1, z1) end
			end
			if a0 < math.huge then addOcc(a0, a1, c0, c1, 3) end
		end
	end
	local sol = cand:FindFirstChild("Sol")
	if sol then
		for _, p in sol:GetChildren() do
			if p:IsA("BasePart") and (p.Name:match("_Fond$") or p.Name:match("^Roche_")) then local x0, x1, _, _, z0, z1 = aabb(p); addOcc(x0, x1, z0, z1, p.Name:match("_Fond$") and 6 or 2) end
		end
	end
	for _, st in STORES do addOcc(XC - st.W - 18, XC + st.W + 18, st.sg * 118, st.sg * 284, 2) end
end
local nTours = 0
local TOURS = {}
local function tower(parent, nm, x, zf, sg, w, dpt, h, kind, ci)
	local g = fold(nm, parent)
	local za, zb = sg * zf, sg * (zf + dpt)
	local zmin, zmax = math.min(za, zb), math.max(za, zb)
	local col = PAL[ci % #PAL + 1]
	local mat = (ci % 2 == 0) and "Concrete" or "Metal"
	WB(g, "Corps", x - w / 2, x + w / 2, 0, h, zmin, zmax, col, mat, {})
	local function slab(front, back)                             -- tranche collee sur la face qui regarde la rue (enfoncee de 0,05 dans le corps, ou de back)
		local a, b = za - sg * front, za + sg * (back or 0.05)
		return math.min(a, b), math.max(a, b)
	end
	local y, k = 8, 0
	while y + 4 < h - 4 do
		k += 1
		local b0, b1 = slab(0.34)
		WB(g, "Bande" .. k, x - w / 2 + 0.3, x + w / 2 - 0.3, y - 2, y - 0.8, b0, b1, SILVER2, "Metal", {})
		local w0, w1 = slab(0.30)
		WB(g, "Fenetre" .. k, x - w / 2 + 2, x + w / 2 - 2, y, y + 3.4, w0, w1, NAVY, "Glass", {})
		if k % 3 == 1 then
			local lx = x + R(-w / 2 + 4, w / 2 - 4)
			local l0, l1 = slab(0.38, 0.02) -- dos a 0,02 : jamais dans le plan du dos de la fenetre (0,05)
			WB(g, "Lumiere" .. k, lx - 1.5, lx + 1.5, y + 0.6, y + 2.8, l0, l1, "#8FDDE8", "Neon", {})
		end
		y += 16
	end
	local zc = sg * (zf + dpt / 2)
	if kind == 1 then
		WCylV(g, "Dome_Socle", x, h + 0.6, zc, w * 0.85, 1.2, SILVER, "Metal", {})
		WBall(g, "Dome", x, h + 1.2, zc, w * 0.75, w * 0.75, w * 0.75, "#7FE8FF", "Glass", { tr = 0.4 })
		WBall(g, "Dome_Lampe", x, h + 1.4, zc, 4, 4, 4, ORANGE, "Neon", {})
	elseif kind == 2 then
		WB(g, "Antenne", x - 0.6, x + 0.6, h, h + 26, zc - 0.6, zc + 0.6, "#2B3040", "Metal", {})
		WBall(g, "Antenne_Pointe", x, h + 26.5, zc, 3, 3, 3, CORAIL, "Neon", {})
		WB(g, "Antenne_Traverse", x - 4, x + 4, h + 17, h + 17.6, zc - 0.3, zc + 0.3, "#2B3040", "Metal", {})
	elseif kind == 3 then
		WB(g, "Pied", x - 2, x + 2, h, h + 5, zc - 2, zc + 2, "#2B3040", "Metal", {})
		WCylV(g, "Disque", x, h + 6.2, zc, w * 1.0, 2.4, SILVER, "Metal", {})
		WBall(g, "Disque_Dome", x, h + 7.2, zc, w * 0.4, w * 0.35, w * 0.4, "#7FE8FF", "Glass", { tr = 0.35 })
		WCylV(g, "Disque_Lisere", x, h + 6.2, zc, w * 1.02, 0.6, CORAIL, "Neon", {})
	else
		WB(g, "Etage", x - w * 0.35, x + w * 0.35, h, h + h * 0.14, zc - dpt * 0.35, zc + dpt * 0.35, PAL[(ci + 2) % #PAL + 1], "Metal", {})
		WB(g, "Etage_Antenne", x - 0.5, x + 0.5, h + h * 0.14, h + h * 0.14 + 16, zc - 0.5, zc + 0.5, "#2B3040", "Metal", {})
		WBall(g, "Etage_Pointe", x, h + h * 0.14 + 16.5, zc, 2.6, 2.6, 2.6, ORANGE, "Neon", {})
	end
	return { x = x, zf = zf, sg = sg, h = h, w = w }
end
local function buildTours()
	CAT = "Fond tours"
	fondOcc()
	local g = fold("Tours", fondF)
	local liste = {
		[1] = { { 1460, 22 }, { 1494, 24 }, { 1528, 22 }, { 1560, 24 }, { 1594, 22 }, { 1802, 26 }, { 1836, 24 }, { 1870, 26 }, { 1905, 24 }, { 1928, 18 } },
		[-1] = { { 1462, 22 }, { 1500, 26 }, { 1540, 22 }, { 1576, 24 }, { 1604, 18 }, { 1790, 24 }, { 1824, 26 }, { 1860, 24 }, { 1896, 26 }, { 1926, 20 } },
	}
	local ci = 0
	for _, sg in { 1, -1 } do
		for i, c in liste[sg] do
			ci += 1
			local x, w = c[1], c[2]
			local dpt = math.floor(w * 0.95)
			local zf, ok = 188, false
			while zf <= 304 do
				local z0, z1 = math.min(sg * zf, sg * (zf + dpt)), math.max(sg * zf, sg * (zf + dpt))
				local lib = x - w / 2 >= X0 + 0.5 and x + w / 2 <= X1 - 0.5
				for _, o in occ do
					if lib and x + w / 2 > o[1] and x - w / 2 < o[2] and z1 > o[3] and z0 < o[4] then lib = false; break end
				end
				if lib then ok = true; break end
				zf += 6
			end
			if ok then
				local h = math.floor(math.clamp(8 + 0.57 * zf + R(0, 10), 104, 150))
				local t = tower(g, ("Tour_%s_%02d"):format(sg > 0 and "N" or "S", i), x, zf, sg, w, dpt, h, (ci - 1) % 4 + 1, ci)
				addOcc(x - w / 2, x + w / 2, sg * zf, sg * (zf + dpt), 3)
				TOURS[#TOURS + 1] = t
				nTours += 1
			end
		end
	end
	note(("5. fond : %d tours posees sur 20 voulues (les autres n'avaient pas de place sans recouvrir le decor de zone5_01), hauteurs %d a %d."):format(nTours,
		(function() local m = 999; for _, t in TOURS do m = math.min(m, t.h) end; return m end)(), (function() local m = 0; for _, t in TOURS do m = math.max(m, t.h) end; return m end)()))
end
local PLAN_X, PLAN_Y, PLAN_Z, PLAN_R = 1700, 190, 330, 56 -- regle de Clement (10/12) : pas de fond dans l axe de la rue ; planete sur le cote Nord, au-dessus des toits
local function buildPlanete()
	CAT = "Fond planete"
	local g = fold("Planete", fondF)
	local o = { q = false }
	WBall(g, "Planete", PLAN_X, PLAN_Y, PLAN_Z, PLAN_R * 2, PLAN_R * 2, PLAN_R * 2, "#E8833A", "SmoothPlastic", o)
	local bandes = { { -34, 6, "#B8693A" }, { -12, 4, "#F4A261" }, { 12, 7, "#C9763C" }, { 30, 5, "#9E5A34" } }
	for i, b in bandes do
		local dia = 2 * math.sqrt(PLAN_R * PLAN_R - b[1] * b[1]) + 1.2
		WCylV(g, "Bande" .. i, PLAN_X, PLAN_Y + b[1], PLAN_Z, dia, b[2], b[3], "SmoothPlastic", o)
	end
	-- anneaux a facettes (36 blocs), inclines : ne depassent jamais 86,2 du centre (x max 1936,2)
	local base = CFrame.new(PLAN_X, PLAN_Y, PLAN_Z) * CFrame.Angles(rad(12), 0, rad(35))
	local function anneau(nm, r, lenR, thick, col, n)
		for i = 1, n do
			local a = (i / n) * math.pi * 2
			mk(g, nm .. i, "Block", base * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, r), Vector3.new(2 * math.pi * r / n * 1.05, thick, lenR), (i % 2 == 0) and col or "#D9A06A", "SmoothPlastic", o)
		end
	end
	anneau("Anneau_A_", 68, 12, 1.6, "#E9B07A", 36)
	anneau("Anneau_B_", 81, 9, 1.4, "#C98E5C", 36)
	WBall(g, "Lune", 1650, 175, -300, 14, 14, 14, "#A98CB0", "SmoothPlastic", o)
	WBall(g, "Lune_Cratere", 1643, 177, -300, 5, 5, 3, "#74707F", "SmoothPlastic", o)
	note(("5. planete : boule de %d de diametre en (%d, %d, %d), 4 bandes, 2 anneaux de 36 blocs, 1 lune ; x max %.1f (limite %d)."):format(PLAN_R * 2, PLAN_X, PLAN_Y, PLAN_Z, PLAN_X + 86.2, X1))
end

-- ===================================================================================================================================================================
-- 6. CHAUSSEE : joints longitudinaux, plaques claires, 3 regards lumineux plats sur les trottoirs
-- ===================================================================================================================================================================
local function buildRue()
	CAT = "Chaussee"
	local g = fold("Chaussee_Plaques")
	local nJ, nP = 0, 0
	for _, zz in { -42.7, -21.3, 21.3, 42.7 } do
		WB(g, "Joint_Long", X0 + 16, X1 - 1, 0.0, 0.125, zz - 0.15, zz + 0.15, "#2B3040", "Concrete", {}); nJ += 1
	end
	for i = 0, 21 do
		local xa, xb = X0 + 24.6 + i * 20.5, X0 + 24 + (i + 1) * 20.5 - 0.2
		for l, lane in { { 21.7, 42.3 }, { 43.1, 62.4 }, { -42.3, -21.7 }, { -62.4, -43.1 } } do
			if (i + l) % 2 == 0 then WB(g, "Plaque", xa, xb, 0.0, 0.095, lane[1], lane[2], "#58566A", "Concrete", {}); nP += 1 end -- dessus a 0,095 : 0,045 au-dessus de Sol.Chaussee (0,05), 0,03 sous les joints (0,125)
		end
	end
	-- regards lumineux plats : 2 octogones empiles (cadre sombre, disque Neon), poses sur le sol du trottoir (mesure par rayon)
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Include; rp.FilterDescendantsInstances = { cand:FindFirstChild("Sol") }
	local nR = 0
	for i, p in { { 1695, 84 }, { 1650, -82 }, { 1745, -82 } } do
		local r = workspace:Raycast(Vector3.new(p[1], 5, p[2]), Vector3.new(0, -10, 0), rp)
		local gy = r and r.Position.Y or 0.24
		oct(g, "Regard_Cadre" .. i, p[1], p[2], gy, gy + 0.2, 6.4, "#2B3040", "Metal", 0.015)
		oct(g, "Regard_Lumiere" .. i, p[1], p[2], gy + 0.2, gy + 0.32, 5, "#7FE8FF", "Neon", 0.012)
		nR += 1
	end
	note(("6. chaussee : %d joints longitudinaux, %d plaques (tops <= 0,125 pour une chaussee a 0,05), %d regards lumineux (Neon, sans lumiere)."):format(nJ, nP, nR))
end

-- ===================================================================================================================================================================
-- CONSTRUCTION
-- ===================================================================================================================================================================
for _, st in STORES do
	local nh = hublots(st)
	corniche(st)
	ailes(st)
	note(("%s : %d hublots (verre + anneau), corniche + auvent + 4 consoles, 2 ailes, 2 tuyaux, 1 panneau, 4 bandeaux, %d icones recolores."):format(st.key, nh, st.key == "UfoMart" and nIcone or 0))
end
buildTours()
buildPlanete()
buildRue()
note(("construit : %d pieces neuves dans %s/Zone_5/%s."):format(#NEW, TMP, RFN))

-- ===================================================================================================================================================================
-- CONTROLES
-- ===================================================================================================================================================================
local problemes = 0
local function bad(s) problemes += 1; note("  ! " .. s) end
note("-- controles --")
local function estNeuf(p) return p:IsDescendantOf(rf) end

-- C1. scripts, Highlight, lumieres, triangles par magasin
do
	local scripts, hl, lum = 0, 0, 0
	for _, d in cand:GetDescendants() do
		if d:IsA("LuaSourceContainer") then scripts += 1 end
		if d:IsA("Highlight") then hl += 1 end
		if d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight") then lum += 1 end
	end
	note(("C1. scripts %d (0 attendu), Highlight %d (0 attendu), lumieres %d (%d avant, aucune ajoutee)."):format(scripts, hl, lum, nLumAvant))
	if scripts > 0 or hl > 0 or lum ~= nLumAvant then bad("script, Highlight ou lumiere en trop") end
	local function tri(p)
		if p:IsA("WedgePart") then return 8 end
		if p:IsA("Part") then if p.Shape == Enum.PartType.Ball then return 160 elseif p.Shape == Enum.PartType.Cylinder then return 48 end end
		return 12
	end
	for _, st in STORES do
		local n = 0
		for _, d in st.model:GetDescendants() do
			if d:IsA("BasePart") and not d:IsDescendantOf(st.model.Interieur) and not d:IsDescendantOf(st.model.Collision_Coque) and not d:IsDescendantOf(st.rf) then n += tri(d) end
		end
		local nNeuf = 0
		for _, d in st.rf:GetDescendants() do if d:IsA("BasePart") then nNeuf += tri(d) end end
		note(("    %s : ~%d tri dehors (dont ~%d de retouches), 12 000 au plus."):format(st.key, n + nNeuf, nNeuf))
		if n + nNeuf > 12000 then bad(st.key .. " : budget de triangles depasse") end
	end
end

-- C2. emprise : aucune piece neuve hors de x 1448 a 1938
do
	local hors = {}
	for _, r in NEW do
		local a, b = aabb(r.p)
		if a < X0 - 0.05 or b > X1 + 0.05 then hors[#hors + 1] = r.p:GetFullName() .. (" [%s..%s]"):format(f(a), f(b)) end
	end
	note(("C2. emprise x %d a %d : %d piece(s) neuve(s) hors emprise %s."):format(X0, X1, #hors, table.concat(hors, " ; ", 1, math.min(#hors, 4))))
	if #hors > 0 then bad("pieces hors emprise") end
end

-- C3. pieces du contrat intactes (instantane avant/apres)
do
	local apres, n2 = snapshot(cand)
	local diff = 0
	local ex = {}
	for k, v in snapAvant do if apres[k] ~= v then diff += 1; if #ex < 3 then ex[#ex + 1] = k end end end
	for k in apres do if snapAvant[k] == nil then diff += 1; if #ex < 3 then ex[#ex + 1] = k end end end
	note(("C3. contrat : %d pieces et reperes (Window, WindowFractured, Shutter, Door, Bounds, SignPart, Floor, ShelfSlot, GuardSpawn, InfoPoint, ReqSignPoint, Collision_Coque) comparees avant/apres : %d difference(s) %s."):format(nContrat, diff, table.concat(ex, " ; ")))
	if diff > 0 or n2 ~= nContrat then bad("une piece du contrat a change") end
end

-- C4. 12 studs libres devant chaque vitre ; rayons vers la vitre et vers les ShelfSlot
local rpBase = {}
for _, st in STORES do
	local sg = st.sg
	local da, db = ZW - 12, ZW + PLAN
	local zlo, zhi = sg * da, sg * db
	if zlo > zhi then zlo, zhi = zhi, zlo end
	local vx0, vx1, vy0, vy1 = XC - 38.485, XC + 38.485, 1.037, 35.037
	local dedans, joueur = {}, {}
	for _, p in cand:GetDescendants() do
		if p:IsA("BasePart") and p.Transparency < 1 and not dansContrat(p, cand) then
			local a, b, c, d2, e, g = aabb(p)
			if a < vx1 - 0.001 and b > vx0 + 0.001 and c < vy1 - 0.001 and d2 > vy0 + 0.001 and e < zhi - 0.001 and g > zlo + 0.001 then dedans[#dedans + 1] = p:GetFullName() end
			if estNeuf(p) and a < XC + 46 and b > XC - 46 and c < 14 and e < zhi and g > zlo then joueur[#joueur + 1] = p:GetFullName() end
		end
	end
	local op = OverlapParams.new(); op.FilterType = Enum.RaycastFilterType.Exclude; op.FilterDescendantsInstances = { tmp, z5 }
	local autres = workspace:GetPartBoundsInBox(CFrame.new((vx0 + vx1) / 2, (vy0 + vy1) / 2, (zlo + zhi) / 2), Vector3.new(vx1 - vx0, vy1 - vy0, zhi - zlo), op)
	local nAut = 0
	for _, p in autres do if p.Transparency < 0.95 then nAut += 1 end end
	note(("C4. %s : %d piece(s) dans les 12 studs devant la vitre (0 attendu) %s ; %d piece neuve a hauteur de joueur (y < 14, u +-46) dans les 12 studs (0 attendu) ; %d autre(s) du monde (0 attendu)."):format(
		st.key, #dedans, table.concat(dedans, " ; ", 1, math.min(#dedans, 3)), #joueur, nAut))
	if #dedans > 0 or #joueur > 0 or nAut > 0 then bad(st.key .. " : quelque chose devant la vitre") end
	local ex = { z5 }
	for _, nm in { "Window", "WindowFractured", "Shutter", "Bounds", "SignPart" } do local o = st.model:FindFirstChild(nm); if o then ex[#ex + 1] = o end end
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = ex
	rpBase[st.key] = rp
	local total, stop, noms = 0, 0, {}
	local hx = 76.97 / 2 - 1
	for ox = -75, 75, 25 do
		for _, oz in { -90, -60, -30, 0, 30, 60, 90 } do
			local o = Vector3.new(XC + ox, math.abs(oz) < 66 and 5.4 or 5.8, oz)
			for i = 0, 5 do
				for j = 0, 2 do
					local t = Vector3.new(XC - hx + 2 * hx * i / 5, 4 + 14 * j, sg * ZW)
					local dv = t - o
					total += 1
					local r = workspace:Raycast(o, dv.Unit * (dv.Magnitude - 0.05), rp)
					if r then stop += 1; if #noms < 4 then noms[#noms + 1] = r.Instance:GetFullName() end end
				end
			end
		end
	end
	note(("C4b. %s : %d rayons de la rue vers la vitre, %d arretes %s (0 attendu)."):format(st.key, total, stop, #noms > 0 and ("(" .. table.concat(noms, " ; ") .. ")") or ""))
	if stop > 0 then bad(st.key .. " : des rayons vers la vitre sont arretes") end
	local slots = {}
	local U1, U2 = { -30, -15, 0, 15, 30 }, { -22.5, -7.5, 7.5, 22.5, 37.5 }
	for i = 1, 5 do slots[i] = { u = U1[i], y = 0.45 + 2.2, d = 8.625 } end
	for i = 1, 5 do slots[5 + i] = { u = U2[i], y = 0.45 + 3.05, d = 21.625 } end
	local valid, blocked, sansVue = 0, 0, {}
	for i, s in slots do
		local tgt = LP(st, s.u, s.y + 1, s.d)
		local vues, bl = 0, 0
		for ox = -75, 75, 25 do
			for _, oz in { 10, 35, 60, 90 } do
				local o = Vector3.new(XC + ox, 5.4, sg * oz)
				local dv = tgt - o
				local tcross = (sg * ZW - o.Z) / dv.Z
				local cx, cy = o.X + dv.X * tcross, o.Y + dv.Y * tcross
				if tcross > 0 and tcross < 1 and math.abs(cx - XC) < 37.5 and cy > 2 and cy < 34 then
					valid += 1; vues += 1
					local r = workspace:Raycast(o, dv.Unit * (dv.Magnitude - 0.05), rp)
					if r then blocked += 1; bl += 1 end
				end
			end
		end
		if vues == 0 or bl == vues then sansVue[#sansVue + 1] = ("ShelfSlot_%02d"):format(i) end
	end
	note(("C4c. %s : %d rayons de la rue vers les 10 ShelfSlot (par la vitre), %d arretes ; sans aucune vue : %s (aucun attendu)."):format(st.key, valid, blocked, #sansVue > 0 and table.concat(sansVue, " ") or "aucun"))
	if blocked > 0 or #sansVue > 0 then bad(st.key .. " : rayons vers les ShelfSlot arretes") end
end

-- C5. z-fighting : faces coplanaires de meme sens (ecart < 0,02) entre une piece neuve et une autre (blocs alignes), recouvrement > 0,05
do
	local cell = 40
	local grid, blocs = {}, {}
	local function aligned(cf)
		local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
		local function ax(v) return (math.abs(v.X) > 0.9999 or math.abs(v.Y) > 0.9999 or math.abs(v.Z) > 0.9999) end
		return ax(r) and ax(u) and ax(l)
	end
	for _, p in cand:GetDescendants() do
		if p:IsA("Part") and p.Shape == Enum.PartType.Block and p.Transparency < 1 and aligned(p.CFrame) then
			local a, b, c, d, e, g = aabb(p)
			local B = { p = p, a, b, c, d, e, g, neuf = estNeuf(p) }
			blocs[#blocs + 1] = B
			for gx = math.floor(a / cell), math.floor(b / cell) do
				for gz = math.floor(e / cell), math.floor(g / cell) do
					local k = gx * 100003 + gz
					grid[k] = grid[k] or {}
					table.insert(grid[k], B)
				end
			end
		end
	end
	local seen, zf, nNeufAlign = {}, {}, 0
	for _, B in blocs do if B.neuf then nNeufAlign += 1 end end
	for _, list in grid do
		for i = 1, #list do
			for j = i + 1, #list do
				local A, B = list[i], list[j]
				if (A.neuf or B.neuf) and not (seen[A] and seen[A][B]) then
					seen[A] = seen[A] or {}; seen[A][B] = true
					local ov = {}
					for k = 0, 2 do ov[k] = math.min(A[k * 2 + 2], B[k * 2 + 2]) - math.max(A[k * 2 + 1], B[k * 2 + 1]) end
					for k = 0, 2 do
						local o1, o2 = ov[(k + 1) % 3], ov[(k + 2) % 3]
						if o1 > 0.05 and o2 > 0.05 and ov[k] > -0.02 then
							local mn = math.abs(A[k * 2 + 1] - B[k * 2 + 1]) < 0.02
							local mx = math.abs(A[k * 2 + 2] - B[k * 2 + 2]) < 0.02
							if mn or mx then zf[#zf + 1] = A.p:GetFullName() .. " ~ " .. B.p:GetFullName() end
						end
					end
				end
			end
		end
	end
	note(("C5. %d blocs alignes (dont %d neufs) : %d paire(s) de faces coplanaires de meme sens a moins de 0,02 (z-fighting, 0 attendu) %s. Les blocs tournes (anneaux, pans) sont decales de 0,03 par construction."):format(#blocs, nNeufAlign, #zf, table.concat(zf, " | ", 1, math.min(#zf, 40))))
	if #zf > 0 then bad("z-fighting possible : voir la liste ci-dessus") end
end

-- C6. chaussee : rien ne depasse de plus de 0,1 (sommet <= 0,15)
do
	local haut, n = 0, 0
	for _, r in NEW do
		if r.cat == "Chaussee" and r.p.Name ~= "Regard_Cadre" and not r.p.Name:match("^Regard_") then
			local _, _, _, y1 = aabb(r.p); haut = math.max(haut, y1); n += 1
		end
	end
	note(("C6. chaussee : %d pieces neuves, sommet le plus haut a y %.3f (chaussee a 0,05 : saillie %.3f, 0,1 au plus)."):format(n, haut, haut - 0.05))
	if haut - 0.05 > 0.1 then bad("chaussee : une piece depasse de plus de 0,1") end
end

-- C7. fond visible de la rue : tours et planete (rayons depuis la chaussee, y 6)
do
	local ex = { z5 }
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude
	for _, st in STORES do for _, nm in { "Window", "WindowFractured", "Shutter" } do local o = st.model:FindFirstChild(nm); if o then ex[#ex + 1] = o end end end
	rp.FilterDescendantsInstances = ex
	local yeux = { Vector3.new(1460, 6, 0), Vector3.new(1520, 6, 0), Vector3.new(1580, 6, 0), Vector3.new(1640, 6, 0), Vector3.new(1720, 6, 0), Vector3.new(1800, 6, 0) }
	local vu, vuEntree = 0, 0
	for _, t in TOURS do
		local cible = Vector3.new(t.x, t.h - 1.5, t.sg * (t.zf - 0.5))
		local ok, okE = false, false
		for k, e in yeux do
			local dv = cible - e
			if not workspace:Raycast(e, dv.Unit * (dv.Magnitude - 0.1), rp) then ok = true; if k == 1 then okE = true end end
		end
		if ok then vu += 1 end
		if okE then vuEntree += 1 end
	end
	note(("C7. tours du fond : %d sur %d visibles de la chaussee (sommet de la face, 6 points de vue), dont %d depuis l'entree de la zone (x 1460)."):format(vu, #TOURS, vuEntree))
	if vu < math.floor(#TOURS * 0.6) then bad("moins de 60 % des tours du fond sont visibles de la rue") end
	local pts = { Vector3.new(PLAN_X, PLAN_Y, PLAN_Z), Vector3.new(PLAN_X - PLAN_R * 0.9, PLAN_Y, PLAN_Z), Vector3.new(PLAN_X - PLAN_R * 0.6, PLAN_Y + PLAN_R * 0.6, PLAN_Z),
		Vector3.new(PLAN_X - PLAN_R * 0.6, PLAN_Y - PLAN_R * 0.6, PLAN_Z), Vector3.new(PLAN_X - PLAN_R * 0.6, PLAN_Y, PLAN_Z + PLAN_R * 0.6), Vector3.new(PLAN_X - PLAN_R * 0.6, PLAN_Y, PLAN_Z - PLAN_R * 0.6) }
	local total, arret, centreOk = 0, 0, false
	for ie, e in { Vector3.new(1460, 6, 0), Vector3.new(1460, 6, 30), Vector3.new(1460, 6, -30) } do
		for ip, p in pts do
			local dv = p - e
			total += 1
			if workspace:Raycast(e, dv.Unit * (dv.Magnitude - 0.1), rp) then arret += 1 elseif ie == 1 and ip == 1 then centreOk = true end
		end
	end
	local ang = math.deg(math.atan2(PLAN_Y + PLAN_R - 6, PLAN_X - 1460))
	note(("C7b. planete : %d rayons depuis l'entree (x 1460, z 0 et +-30) vers 6 points de la boule, %d arretes ; centre visible de (1460, 6, 0) : %s ; sommet a %.0f degres au-dessus de l'horizon ; elle est a x %d a %d."):format(
		total, arret, centreOk and "oui" or "NON", ang, PLAN_X - PLAN_R, PLAN_X + 86))
	if not centreOk then note("   (info) centre de la planete cache depuis l entree : normal depuis le 10/12, elle est sur le cote Nord et se voit en avancant dans la rue") end
end

-- ===================================================================================================================================================================
-- FIN : DRY_RUN detruit tout ; ECRITURE sauvegarde l'ancien Zone_5 puis installe la copie retouchee
-- ===================================================================================================================================================================
note(("RESULTAT DES CONTROLES : %d probleme(s)."):format(problemes))
if DRY_RUN then
	tmp:Destroy()
	note("[Z5 02] DRY_RUN termine : la copie a ete retouchee et mesuree dans " .. TMP .. ", puis detruite ; rien n'est ecrit dans Map.")
	return fin()
end
if problemes > 0 then
	tmp:Destroy()
	note("[Z5 02] ARRET : des controles sont rouges, rien n'est ecrit (relire les lignes « ! » ci-dessus).")
	return fin()
end
CS:SetWaypoint("zone5_02 debut")
if not relance then
	local mb = backupsFolder()
	local base = ("%s_%s"):format(DATE, NOM_SAUVEGARDE)
	local nmB, kB = base, 1
	while mb:FindFirstChild(nmB) do kB += 1; nmB = base .. "_" .. kB end
	local bk = Instance.new("Folder")
	bk.Name = nmB
	bk:SetAttribute("Etape", STEP)
	bk:SetAttribute("Horodatage", os.time())
	local copie = z5:Clone(); copie.Name = "Zone_5_avant"
	local n = sansTags(copie)
	copie.Parent = bk
	bk.Parent = mb
	note(("sauvegarde : MapBackups/%s (Zone_5 d'avant les retouches, %d objets avec tags notes)."):format(nmB, n))
end
cand:SetAttribute("R02", true)
z5:Destroy()
cand.Parent = map
tmp:Destroy()
CS:SetWaypoint("zone5_02 fin")
note(("[Z5 02] ECRITURE terminee : Map/Zone_5 retouche (%d pieces neuves). Retour en arriere : MODE = \"RESTAURER\". Ensuite : ContractChecker, puis planche de 4 vues."):format(#NEW))
return fin()
