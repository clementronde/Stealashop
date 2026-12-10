--!nocheck
-- MAP-022 (suite) : zone 5 « Espace », mise a niveau de finition (revue DA du 10/12, validee par le Chef), au niveau des zones 2 et 4.
-- A lancer en Edit dans le DEV, SANS Play, APRES zone5_02 (attribut R02) et zone5_03 (attribut Z503), par l'executant Studio avec le jeton.
-- DRY_RUN = true par defaut : tout est construit dans Workspace/_Z5_04_BUILD, controle, puis DETRUIT ; rien n'est ecrit dans Map.
-- ECRITURE (DRY_RUN = false, seulement si 0 ligne « ! ») : sauvegarde ServerStorage/MapBackups/2026-12-10_zone5_04 (dossier Ranges : chaque objet range porte OrigParent),
-- puis Map/Zone_5/Retouches_04 est pose et l'attribut Z504 est ecrit. Idempotent : une 2e passe s'arrete (RESTAURER d'abord).
-- MODE = "RESTAURER" : remet les objets rages a leur OrigParent, detruit Retouches_04 (notre dossier) et retire Z504.
-- Rien n'est jamais detruit sauf nos propres objets (Retouches_04, dossier temporaire). Aucun Script, aucun Highlight, aucune lumiere, jamais Lighting.
--
-- CE QUE FAIT LE SCRIPT (POSER) :
--  1. UFO MART : soucoupe-auvent de ~53 (anneaux de blocs a facettes, dome de verre cyan #7EC8F0, UNE couronne de 12 hublots Neon lime #9BFF3A), au-dessus de la vitre,
--     fond a y 39 (rien sous y 36), face arriere a d = -1,7 (devant le rideau), face avant a |z| > 64,5 (jamais au-dessus de la chaussee), aucun pied.
--     LAB 51 : avancee a facettes de 6 au-dessus de la vitre (5 pans, pentes differentes), attaches aux jambages hors du rideau.
--     Les deux : enseigne de 40 x 8 au bord du toit (sur la corniche de zone5_02), bandes #5B4A8A et #D4D1CB, symbole sans lettre. LAB 51 : UN anneau Neon lime (autour de la tete d'alien).
--  2. Rue : 11 chevrons de 2 plaques sombres 20 x 8 dans l'allee, joints #5B4A8A en lattes minces (hauteurs decalees de 0,025), 2 trottoirs de 12 de large
--     (z 65,6 a 77,6, x 1606 a 1786) avec joints transversaux et un liseré lime.
--  3. Grappes : A (soucoupe ecrasee de 55 inclinee de 20 degres + 2 plantes bulbeuses de 20 ; l'epee plasma de zone5_01 reste) et B (cratere de meteorite + rover + 2 rochers de 8).
--     Les petits objets de zone5_01 qui gênent (ancienne soucoupe et ses plantes, rover et cosmonaute, cratères de sol a moins de 40) sont ranges dans la sauvegarde.
--  4. Cotes : les 10 « boites lilas » de Retouches_02/Fond/Tours sont rangees et remplacees, dans la meme emprise, par 3 gabarits : dome (30), tour a anneau (45), parabole (70).
--  C7 : toute piece de Zone_5 hors du modele d'un magasin qui entre dans les Bounds (marge 2) : « ! » si elle vient de ce script, rangee dans la sauvegarde sinon.
local MODE = "POSER"            -- "POSER" ou "RESTAURER"
local DRY_RUN = true
local DATE = "2026-12-10"
local STEP = "zone5_04"
local DEV_PLACE_ID = 131580149465482
local X0, X1, XC = 1448, 1938, 1693
local ZW = 120.375                   -- plan de la vitre
local PLAN = -0.375                  -- plan de facade (depuis la vitre)
local TMP = "_Z5_04_BUILD"
local RFN = "Retouches_04"
local MAX_PIECES, MAX_TRI, GAP = 900, 12000, 40

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f(n) return n and ("%.2f"):format(n) or "-" end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[Z5 04] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
if MODE ~= "POSER" and MODE ~= "RESTAURER" then note("ARRET : MODE doit valoir POSER ou RESTAURER."); return fin() end
if game:GetService("RunService"):IsRunning() then note("[Z5 04] ARRET : Play en cours, le script ne tourne qu'en Edit."); return fin() end
local SS = game:GetService("ServerStorage")
local CS = game:GetService("ChangeHistoryService")
local Tags = game:GetService("CollectionService")
local map = workspace:FindFirstChild("Map")
local z5 = map and map:FindFirstChild("Zone_5")
if not z5 then note("[Z5 04] ARRET : Map/Zone_5 absent."); return fin() end
note(("[Z5 04] zone 5 Espace, mise a niveau : %s, %s"):format(MODE, DRY_RUN and "DRY_RUN (rien n'est ecrit dans Map)" or "ECRITURE"))

local function backupsFolder()
	local mb = SS:FindFirstChild("MapBackups")
	if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
	return mb
end
local function derniereSauvegarde()
	local mb = SS:FindFirstChild("MapBackups")
	local best, bt = nil, -1
	if mb then
		for _, b in mb:GetChildren() do
			if b:GetAttribute("Etape") == STEP and not b:GetAttribute("Restaure") and b:FindFirstChild("Ranges") and (b:GetAttribute("Horodatage") or 0) > bt then best, bt = b, b:GetAttribute("Horodatage") or 0 end
		end
	end
	return best
end
local function resoudre(chemin)
	local cible = workspace
	for nom in string.gmatch(tostring(chemin or ""), "[^%.]+") do
		if nom ~= "Workspace" and cible then cible = cible:FindFirstChild(nom) end
	end
	return cible
end

-- RESTAURER ----------------------------------------------------------------------------------------------------------------------------------------------------------
if MODE == "RESTAURER" then
	local bk = derniereSauvegarde()
	if not bk then note("ARRET : aucune sauvegarde zone5_04 non restauree dans ServerStorage/MapBackups."); return fin() end
	local n, perdus = 0, 0
	for _, o in bk:FindFirstChild("Ranges"):GetChildren() do
		local p = resoudre(o:GetAttribute("OrigParent"))
		if p and p ~= workspace then n += 1 else perdus += 1 end
	end
	note(("sauvegarde choisie : MapBackups/%s ; %d objet(s) a remettre, %d sans parent d'origine retrouve."):format(bk.Name, n, perdus))
	if DRY_RUN then note("[Z5 04] DRY_RUN termine : la restauration remettrait ces objets et detruirait Retouches_04."); return fin() end
	CS:SetWaypoint("zone5_04 restaurer debut")
	for _, o in bk:FindFirstChild("Ranges"):GetChildren() do
		local p = resoudre(o:GetAttribute("OrigParent"))
		if p and p ~= workspace then o:SetAttribute("OrigParent", nil); o.Parent = p end
	end
	local mien = z5:FindFirstChild(RFN)
	if mien then mien:Destroy() end
	z5:SetAttribute("Z504", nil)
	bk:SetAttribute("Restaure", true)
	CS:SetWaypoint("zone5_04 restaurer fin")
	note("[Z5 04] RESTAURATION terminee (la sauvegarde reste, marquee Restaure).")
	return fin()
end

-- PRELIMINAIRES -------------------------------------------------------------------------------------------------------------------------------------------------------
if not z5:GetAttribute("R02") then note("[Z5 04] ARRET : Zone_5 sans l'attribut R02 (passer zone5_02 d'abord)."); return fin() end
if not z5:GetAttribute("Z503") then note("[Z5 04] ARRET : Zone_5 sans l'attribut Z503 (passer zone5_03 d'abord)."); return fin() end
if z5:GetAttribute("Z504") then note("[Z5 04] deja pose (attribut Z504) : rien a faire. MODE = \"RESTAURER\" d'abord pour rejouer."); return fin() end
if z5:FindFirstChild(RFN) then note("[Z5 04] ARRET : Retouches_04 existe sans l'attribut Z504 : RESTAURER d'abord."); return fin() end
if workspace:FindFirstChild(TMP) then workspace:FindFirstChild(TMP):Destroy() end
local tmp = Instance.new("Folder"); tmp.Name = TMP; tmp.Parent = workspace
local rf = Instance.new("Folder"); rf.Name = RFN; rf:SetAttribute("Map022Z5_04", true); rf.Parent = tmp
local function abort(msg) note("[Z5 04] ARRET : " .. msg); tmp:Destroy(); return fin() end

local STORES = {
	{ key = "UfoMart", name = "STORE_Z5_UfoMart", sg = 1, W = 80 },
	{ key = "Lab51", name = "STORE_Z5_Lab51", sg = -1, W = 70 },
}
for _, st in STORES do
	st.model = z5:FindFirstChild(st.name)
	if not st.model then return abort(st.name .. " introuvable dans Map/Zone_5.") end
end
local r02 = z5:FindFirstChild("Retouches_02")
local grappes = z5:FindFirstChild("Grappes")
local solF = z5:FindFirstChild("Sol")
if not (r02 and grappes and solF) then return abort("Retouches_02, Grappes ou Sol introuvable dans Zone_5.") end

-- ===================================================================================================================================================================
-- OUTILS
-- ===================================================================================================================================================================
local rng = Random.new(5454)
local function R(a, b) return rng:NextNumber(a, b) end
local function rad(d) return math.rad(d) end
local C = {
	ag = "#D4D1CB", ag2 = "#B9B6B0", agD = "#A9BDB1", indigo = "#5B4A8A", indigo2 = "#4E4078", lilas = "#A98CB0", cyan = "#8FD3DE", verre = "#7EC8F0",
	lime = "#9BFF3A", orT = "#B8963E", dark = "#3A3552", brule = "#2A2430", crat = "#3C3846", gun = "#3A3F52", gun2 = "#2B3040", panneau = "#1F3A6B", noir = "#14203A",
}
local NEW = {}
local GRP = "Divers"
local function fold(name, parent) local d = Instance.new("Folder"); d.Name = name; d.Parent = parent or rf; return d end
local function mk(parent, name, shape, cf, size, col, mat, o)
	o = o or {}
	local p
	if shape == "Wedge" then p = Instance.new("WedgePart") else p = Instance.new("Part"); p.Shape = Enum.PartType[shape or "Block"] end
	p.Name = name; p.Anchored = true; p.Size = size; p.CFrame = cf
	p.Color = Color3.fromHex(col); p.Material = Enum.Material[mat or "SmoothPlastic"]
	p.CanCollide = o.col == true; p.CanTouch = false; p.CanQuery = o.q ~= false; p.CastShadow = o.sh == true
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if o.tr then p.Transparency = o.tr end
	p.Parent = parent
	NEW[#NEW + 1] = { p = p, grp = GRP, neon = o.neon == true }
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
-- repere d'un magasin : u = x - XC, d = profondeur depuis le plan de la vitre (z = sg * (ZW + d)), meme convention que zone5_01 et zone5_02
local function LP(st, u, y, d) return Vector3.new(XC + u, y, st.sg * (ZW + d)) end
local function SB(st, parent, name, u0, u1, y0, y1, d0, d1, col, mat, o)
	local za, zb = ZW + d0, ZW + d1
	if st.sg < 0 then za, zb = -zb, -za end
	return mk(parent, name, "Block", CFrame.new(XC + (u0 + u1) / 2, (y0 + y1) / 2, (za + zb) / 2), Vector3.new(u1 - u0, y1 - y0, zb - za), col, mat, o)
end
-- n-gone plein (n pair) : n/2 lattes de largeur = cote, tournees de 360/n, epaisseur le long de Y local ; epaisseurs decalees (pas de faces coplanaires)
local function poly(parent, nm, cf, n, dia, thick, col, mat, o, step)
	step = step or 0.02
	local s = dia * math.tan(math.pi / n)
	for k = 0, n // 2 - 1 do
		local t = math.max(thick - 2 * step * k, 0.06)
		mk(parent, nm .. "_" .. k, "Block", cf * CFrame.Angles(0, rad(k * 360 / n), 0), Vector3.new(s, t, dia), col, mat, o)
	end
end
local function prisme(parent, nm, x, z, y0, y1, dia, n, col, mat, o)
	poly(parent, nm, CFrame.new(x, (y0 + y1) / 2, z), n, dia, y1 - y0, col, mat, o or {}, 0.02)
end
-- anneau de n blocs (axe Y local), blocs pairs un peu plus bas
local function ringBlocks(parent, nm, cf, n, rc, rw, h, col, mat, o, phase)
	phase = phase or 0
	local chord = 2 * rc * math.tan(math.pi / n) * 1.06
	for i = 1, n do
		local a = (i - 1) / n * 2 * math.pi + phase
		local hh, dy = h, 0
		if i % 2 == 0 then hh, dy = h - 0.04, -0.02 end
		mk(parent, nm .. i, "Block", cf * CFrame.new(rc * math.cos(a), dy, rc * math.sin(a)) * CFrame.Angles(0, math.pi / 2 - a, 0), Vector3.new(chord, hh, rw), col, mat, o)
	end
end

-- soucoupe a facettes : repere cf (Y en haut), echelle k (1 = rebord a 26,7 d'apothème) ; o.hub = { couleur, matiere } ; o.col = collisions sur les gros volumes
local function soucoupe(g, nm, cf, k, o)
	local function layer(name, y0, y1, dia, n, col, mat, oo)
		poly(g, nm .. "_" .. name, cf * CFrame.new(0, (y0 + y1) / 2 * k, 0), n, dia * k, (y1 - y0) * k, col, mat, oo or {}, 0.02)
	end
	local solid = o.col and { col = true } or {}
	layer("Fond", -3.4, -1.6, 18, 12, C.agD, "Metal", {})
	layer("Ventre", -1.6, 0.4, 38, 12, C.agD, "Metal", solid)
	local rc, rw = 23.5 * k, 6.4 * k
	ringBlocks(g, nm .. "_Rebord", cf * CFrame.new(0, 0.4 * k, 0), 12, rc, rw, 2.4 * k, C.ag, "Metal", solid, 0)
	layer("Pont", 0.4, 2.6, 39, 12, C.ag, "Metal", solid)
	layer("Pont2", 2.6, 3.8, 30, 12, C.ag2, "Metal", {})
	layer("Dome1", 3.8, 6.2, 20, 8, C.verre, "Glass", { tr = 0.35 })
	layer("Dome2", 6.2, 8.4, 15, 8, C.verre, "Glass", { tr = 0.35 })
	layer("Dome3", 8.4, 10.0, 8, 8, C.verre, "Glass", { tr = 0.35 })
	mk(g, nm .. "_Antenne", "Block", cf * CFrame.new(0, 11.3 * k, 0), Vector3.new(0.7 * k, 2.6 * k, 0.7 * k), C.ag, "Metal", {})
	local r = rc + rw / 2 + 0.25 * k
	for i = 1, 12 do
		local a = (i - 1) / 12 * 2 * math.pi
		mk(g, nm .. "_Hublot" .. i, "Block", cf * CFrame.new(r * math.cos(a), 0.4 * k, r * math.sin(a)) * CFrame.Angles(0, math.pi / 2 - a, 0),
			Vector3.new(3.0 * k, 1.2 * k, 0.5 * k), o.hub[1], o.hub[2], { neon = o.hub[2] == "Neon" })
	end
end

-- ===================================================================================================================================================================
-- 1. FACADES : soucoupe-auvent d'UFO MART, avancee de LAB 51, enseignes de 40 x 8
-- ===================================================================================================================================================================
local function enseigne(st, g, kind)
	local gs = fold("Enseigne", g)
	local y0 = 73.2                                  -- pose sur la corniche de zone5_02 (dessus a y 73,2), au bord du toit
	SB(st, gs, "Enseigne_Fond", -20, 20, y0, y0 + 8, -5.9, -5.3, C.dark, "Metal", {})
	SB(st, gs, "Enseigne_Bande_Haut", -19.4, 19.4, y0 + 4.2, y0 + 7.6, -6.25, -5.9, C.indigo, "SmoothPlastic", {})
	SB(st, gs, "Enseigne_Bande_Bas", -19.4, 19.4, y0 + 0.4, y0 + 3.8, -6.25, -5.9, C.ag, "SmoothPlastic", {})
	if kind == "soucoupe" then
		SB(st, gs, "Symbole_Disque", -7, 7, y0 + 4.8, y0 + 6.1, -6.55, -6.25, C.ag, "SmoothPlastic", {})
		SB(st, gs, "Symbole_Dome", -3.2, 3.2, y0 + 6.1, y0 + 7.3, -6.55, -6.25, C.cyan, "SmoothPlastic", {})
		for i, u in { -4.5, 0, 4.5 } do SB(st, gs, "Symbole_Feu" .. i, u - 0.6, u + 0.6, y0 + 4.2, y0 + 4.8, -6.55, -6.25, C.orT, "Metal", {}) end
		for i, u in { -15, -9, -3, 3, 9, 15 } do SB(st, gs, "Motif_Carre" .. i, u - 1.2, u + 1.2, y0 + 1.3, y0 + 3.7, -6.55, -6.25, C.indigo, "SmoothPlastic", {}) end
	else
		local pos = LP(st, 0, y0 + 4, -6.725)       -- anneau Neon unique de LAB 51, dans le plan de la facade
		ringBlocks(gs, "Anneau_Neon", CFrame.new(pos) * CFrame.Angles(math.pi / 2, 0, 0), 12, 3.2, 0.7, 0.35, C.lime, "Neon", { neon = true }, 0)
		SB(st, gs, "Symbole_Tete", -1.7, 1.7, y0 + 2.4, y0 + 6.0, -6.55, -6.25, C.brule, "SmoothPlastic", {})
		SB(st, gs, "Symbole_Menton", -0.9, 0.9, y0 + 1.7, y0 + 2.4, -6.55, -6.25, C.brule, "SmoothPlastic", {})
		for i, s in { -1, 1 } do
			mk(gs, "Symbole_Oeil" .. i, "Block", CFrame.new(LP(st, s * 0.85, y0 + 4.4, -6.6)) * CFrame.Angles(0, 0, -s * rad(24)), Vector3.new(1.2, 0.6, 0.3), C.verre, "SmoothPlastic", {})
		end
	end
end
local function avancee(st, g)
	local segs = { { -20, 20, 6.0 }, { -30.5, -20, 4.6 }, { 20, 30.5, 4.6 }, { -40.1, -30.5, 3.2 }, { 30.5, 40.1, 3.2 } }
	local y0, y1, hw = 37.0, 38.4, 5.0
	local rot = st.sg < 0 and CFrame.Angles(0, math.pi, 0) or CFrame.new()
	for i, s in segs do
		local dep = s[3]
		SB(st, g, "Avancee_Dalle" .. i, s[1], s[2], y0, y1, -(1.7 + dep), -1.7, C.indigo, "Metal", {})
		mk(g, "Avancee_Pente" .. i, "Wedge", CFrame.new(LP(st, (s[1] + s[2]) / 2, y1 + hw / 2, -1.7 - dep / 2)) * rot, Vector3.new(s[2] - s[1], hw, dep), C.ag, "Metal", {})
	end
	for _, e in { { "G", -40.1, -38.9 }, { "D", 38.9, 40.1 } } do
		SB(st, g, "Avancee_Attache_" .. e[1], e[2], e[3], y0, 43.4, -1.7, PLAN, C.indigo, "Metal", {})
	end
end
local function buildFacades()
	local ufo, lab = STORES[1], STORES[2]
	GRP = "UfoMart"
	local g = fold("UfoMart")
	local k = 0.97                                   -- rebord a 26,7 x k, hublots a 27,2 x k
	local dc = -(1.7 + 27.2 * k)                     -- face arriere de la soucoupe a d = -1,7 (devant le rideau, qui est a d -1,35 au plus)
	soucoupe(g, "Auvent", CFrame.new(XC, 42.3, ufo.sg * (ZW + dc)), k, { hub = { C.lime, "Neon" } })
	enseigne(ufo, g, "soucoupe")
	GRP = "Lab51"
	local g2 = fold("Lab51")
	avancee(lab, g2)
	enseigne(lab, g2, "alien")
end

-- ===================================================================================================================================================================
-- 2. RUE : chevrons de plaques sombres 20 x 8, joints indigo en lattes, trottoirs de 12 avec liseré lime
-- ===================================================================================================================================================================
local function buildRue()
	GRP = "Rue"
	local g = fold("Rue")
	local ch = fold("Chevrons", g)
	local th = rad(35)
	local SL = { 0.115, 0.14, 0.165, 0.19 }          -- sommets des lattes : 0,025 d'ecart entre elles et au moins 0,065 au-dessus de la chaussee (0,05)
	for i = 0, 10 do
		local xa = 1502 + 40 * i                     -- pointe du chevron, entre deux tirets de l'axe (x 1468 + 40 j, longueur 12)
		for arm = 1, 2 do
			local sgz = arm == 1 and 1 or -1
			local dx, dz = -math.cos(th), sgz * math.sin(th)
			local cx, cz = xa + 10 * dx, 10 * dz
			local rot = CFrame.Angles(0, sgz * th, 0)
			local top = arm == 1 and 0.22 or 0.245
			mk(ch, ("Plaque_%d_%d"):format(i, arm), "Block", CFrame.new(cx, (0.02 + top) / 2, cz) * rot, Vector3.new(20, top - 0.02, 8), C.dark, "Concrete", {})
			local px, pz = -dz, dx
			for j, s in { -1, 1 } do
				local st = SL[(arm - 1) * 2 + j]
				mk(ch, ("Latte_%d_%d_%d"):format(i, arm, j), "Block", CFrame.new(cx + s * 4.17 * px, (0.03 + st) / 2, cz + s * 4.17 * pz) * rot, Vector3.new(20.2, st - 0.03, 0.35), C.indigo, "SmoothPlastic", {})
			end
		end
	end
	local XA, XB = 1606, 1786
	for _, s in { 1, -1 } do
		local nm = s > 0 and "N" or "S"
		local za, zb = 65.6, 77.6
		local cz = s * (za + zb) / 2
		local tr = fold("Trottoir12_" .. nm, g)
		mk(tr, "Dalle", "Block", CFrame.new((XA + XB) / 2, (0.16 + 0.285) / 2, cz), Vector3.new(XB - XA, 0.125, zb - za), C.ag, "Concrete", { col = true })
		local tops = { 0.31, 0.335, 0.36 }
		for j = 1, 8 do
			local x = XA + 20 * j
			local t = tops[j % 3 + 1]
			mk(tr, "Joint" .. j, "Block", CFrame.new(x, (0.25 + t) / 2, cz), Vector3.new(0.4, t - 0.25, zb - za - 0.2), C.indigo, "SmoothPlastic", {})
		end
		local zl = s * (zb - 0.5)
		mk(tr, "Lisere_Lime", "Block", CFrame.new((XA + XB) / 2, (0.20 + 0.40) / 2, zl), Vector3.new(XB - XA - 1, 0.20, 0.5), C.lime, "Neon", {})
	end
end

-- ===================================================================================================================================================================
-- 3. GRAPPES A (soucoupe ecrasee) et B (cratere + rover)
-- ===================================================================================================================================================================
local function plante(g, nm, x, z, H)
	local s = H / 20
	local function L(name, y0, y1, dia, col) prisme(g, nm .. "_" .. name, x, z, 0.1 + y0 * s, 0.1 + y1 * s, dia * s, 8, col, "SmoothPlastic", {}) end
	L("Tige", 0, 13, 2.4, C.indigo)
	L("Bulbe1", 11, 13.5, 6.4, C.lilas)
	L("Bulbe2", 13.5, 16.8, 10.4, C.lilas)
	L("Bulbe3", 16.8, 19, 8, C.lilas)
	L("Pointe", 19, 20.2, 3.6, C.cyan)
	mk(g, nm .. "_Feuille1", "Wedge", CFrame.new(x + 2.6 * s, 0.1 + 3.6 * s, z) * CFrame.Angles(0, 0, rad(-14)), Vector3.new(0.9, 7 * s, 3.6 * s), C.indigo, "SmoothPlastic", {})
	mk(g, nm .. "_Feuille2", "Wedge", CFrame.new(x - 2.6 * s, 0.1 + 3.2 * s, z) * CFrame.Angles(0, math.pi, rad(14)), Vector3.new(0.9, 6 * s, 3.4 * s), C.lilas, "SmoothPlastic", {})
end
local function rocher(g, nm, x, z, w, h, d, yaw, col, mat, col2)
	mk(g, nm .. "_Base", "Block", CFrame.new(x, h / 2 + 0.1, z) * CFrame.Angles(rad(R(-4, 4)), yaw, rad(R(-4, 4))), Vector3.new(w, h, d), col, mat, {})
	mk(g, nm .. "_Facette", "Block", CFrame.new(x + R(-0.8, 0.8), h + 0.5, z + R(-0.8, 0.8)) * CFrame.Angles(rad(R(-9, 9)), yaw + rad(28), rad(R(-9, 9))),
		Vector3.new(w * 0.6, h * 0.5, d * 0.62), col2 or col, mat, {})
end
local function purge(grp)
	local kept, n = {}, 0
	for _, r in NEW do
		if r.grp == grp then
			local _, _, _, y1 = aabb(r.p)
			if y1 < 0.3 then r.p:Destroy(); n += 1; continue end
		end
		kept[#kept + 1] = r
	end
	NEW = kept
	return n
end
local GA, GB = { x = 1574, z = 94 }, { x = 1556, z = -90 } -- v2 : grappe B + 8 en x (C8 : 36,1 de la meteorite de la transition, 40 attendus)
local nEnfouis = 0
local function buildGrappeA()
	GRP = "A"
	local g = fold("Grappe_A")
	soucoupe(g, "Soucoupe", CFrame.new(GA.x, 4.5, GA.z) * CFrame.Angles(rad(20), 0, 0), 1.02, { hub = { C.noir, "Glass" }, col = true })
	nEnfouis = purge("A")                            -- les pieces entierement sous le sol (y < 0,3) ne se voient pas : retirees
	plante(g, "Plante1", 1549, 112, 20)
	plante(g, "Plante2", 1599, 111, 20)
end
local function buildGrappeB()
	GRP = "B"
	local g = fold("Grappe_B")
	local x, z = GB.x, GB.z
	prisme(g, "Creux", x, z, 0.20, 0.32, 30, 12, C.brule, "Basalt", {})
	ringBlocks(g, "Pente", CFrame.new(x, 0.575, z), 12, 16.6, 3.2, 0.75, C.crat, "Basalt", {}, 0)
	local mats = { "Granite", "Slate", "Basalt" }
	local cols = { C.indigo, C.indigo2, C.lilas }
	for i = 1, 12 do
		local a = (i - 1) / 12 * 2 * math.pi + R(-0.08, 0.08)
		local h = R(2.6, 4.4)
		rocher(g, "Rocher" .. i, x + 19.5 * math.cos(a), z + 19.5 * math.sin(a), 7.2, h, 5.4, math.pi / 2 - a + R(-0.12, 0.12), cols[i % 3 + 1], mats[i % 3 + 1], cols[(i + 1) % 3 + 1])
	end
	-- rover d'exploration (cap +x) : chassis, caisse, 6 roues, mat, camera, parabole, panneau
	local cx, cz = GB.x - 41, -93 -- v2 : rover lie a la grappe (1507 en v1)
	mk(g, "Rover_Chassis", "Block", CFrame.new(cx, 2.9, cz), Vector3.new(18, 1.4, 8), C.gun, "Metal", {})
	mk(g, "Rover_Caisse", "Block", CFrame.new(cx - 1, 5.4, cz), Vector3.new(14, 3.6, 6.8), C.ag, "Metal", {})
	mk(g, "Rover_Panneau", "Block", CFrame.new(cx - 2, 7.6, cz) * CFrame.Angles(rad(14), 0, 0), Vector3.new(10, 0.35, 6), C.panneau, "SmoothPlastic", {})
	mk(g, "Rover_Mat", "Block", CFrame.new(cx + 5.5, 10.2, cz), Vector3.new(0.9, 6, 0.9), C.gun2, "Metal", {})
	mk(g, "Rover_Camera", "Block", CFrame.new(cx + 5.9, 13.6, cz), Vector3.new(3, 1.8, 2.4), C.ag2, "Metal", {})
	mk(g, "Rover_Objectif", "Block", CFrame.new(cx + 7.6, 13.6, cz), Vector3.new(0.4, 1, 0.9), C.verre, "SmoothPlastic", {})
	mk(g, "Rover_Parabole", "Cylinder", CFrame.new(cx - 5, 8.6, cz - 2.4) * CFrame.Angles(0, 0, rad(70)), Vector3.new(0.4, 4, 4), C.ag, "Metal", {})
	for i, wx in { -6.5, 0, 6.5 } do
		for j, s in { -1, 1 } do
			mk(g, ("Rover_Roue%d_%d"):format(i, j), "Cylinder", CFrame.new(cx + wx, 2.2, cz + s * 4.9) * CFrame.Angles(0, math.pi / 2, 0), Vector3.new(1.4, 4.4, 4.4), C.gun2, "SmoothPlastic", {})
			mk(g, ("Rover_Moyeu%d_%d"):format(i, j), "Cylinder", CFrame.new(cx + wx, 2.2, cz + s * 5.7) * CFrame.Angles(0, math.pi / 2, 0), Vector3.new(0.3, 1.8, 1.8), C.cyan, "SmoothPlastic", {})
		end
	end
	rocher(g, "Roche8_1", 1530, -113, 8, 3.6, 6, rad(30), C.indigo, "Granite", C.lilas)
	rocher(g, "Roche8_2", 1572, -108, 8, 3.2, 6, rad(-20), C.indigo2, "Slate", C.indigo)
end

-- ===================================================================================================================================================================
-- 4. COTES : 3 gabarits a la place des boites lilas de Retouches_02/Fond/Tours
-- ===================================================================================================================================================================
local ranged, rangedSet, rangedObjs = {}, {}, {}
local function addRange(obj, why)
	if rangedSet[obj] then return end
	rangedSet[obj] = true
	ranged[#ranged + 1] = { obj = obj, why = why }
	rangedObjs[#rangedObjs + 1] = obj
end
local function isRanged(inst)
	local p = inst
	while p and p ~= z5 do
		if rangedSet[p] then return true end
		p = p.Parent
	end
	return false
end
local EYES = {}
for _, ex in { 1470, 1560, 1650, 1740, 1830, 1920 } do for _, ez in { -60, 0, 60 } do EYES[#EYES + 1] = Vector3.new(ex, 5.4, ez) end end
-- nombre de points de vue de la rue qui voient `target` (les pieces transparentes sont traversees)
local function vu(target, extra)
	local base = {}
	for _, o in rangedObjs do base[#base + 1] = o end
	for _, o in extra or {} do base[#base + 1] = o end
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude
	local n = 0
	for _, e in EYES do
		local dv = target - e
		local filt = table.clone(base)
		local libre = true
		for _ = 1, 6 do
			rp.FilterDescendantsInstances = filt
			local r = workspace:Raycast(e, dv.Unit * (dv.Magnitude - 0.1), rp)
			if not r then break end
			if r.Instance.Transparency >= 0.9 then filt[#filt + 1] = r.Instance else libre = false; break end
		end
		if libre then n += 1 end
	end
	return n
end
local SLOTS = {}
local function lireSlots()
	local fond = r02:FindFirstChild("Fond")
	local tours = fond and fond:FindFirstChild("Tours")
	if not tours then return end
	for _, t in tours:GetChildren() do
		local corps = t:FindFirstChild("Corps")
		if corps and corps:IsA("BasePart") then
			local a, b, _, _, c, d = aabb(corps)
			local zc = (c + d) / 2
			SLOTS[#SLOTS + 1] = { folder = t, x = (a + b) / 2, zc = zc, w = b - a, dpt = d - c, sg = zc > 0 and 1 or -1, nom = t.Name }
		end
	end
	table.sort(SLOTS, function(p, q) return p.nom < q.nom end)
end
local function gabarit(kind, g, s)
	local x, zc, sg = s.x, s.zc, s.sg
	local D = math.clamp(math.min(s.w, s.dpt) - 2, 12, 20)
	local fdir = -sg                                  -- direction de la rue
	local top = 0
	if kind == "dome" then
		prisme(g, "Base", x, zc, 0, 11, D, 8, C.lilas, "Concrete")
		prisme(g, "Bande", x, zc, 5.2, 6.4, D + 1.2, 8, C.ag, "Metal")
		for i, ux in { -3.5, 3.5 } do
			mk(g, "Fenetre" .. i, "Block", CFrame.new(x + ux, 8.2, zc + fdir * (D / 2 + 0.2)), Vector3.new(3, 2.4, 0.5), C.cyan, "SmoothPlastic", {})
		end
		local L = { { 11, 15.6, 0.92 }, { 15.6, 20, 0.74 }, { 20, 24, 0.48 }, { 24, 26.4, 0.22 } }
		for i, l in L do prisme(g, "Dome" .. i, x, zc, l[1], l[2], D * l[3], 8, C.verre, "Glass", { tr = 0.35 }) end
		mk(g, "Antenne", "Block", CFrame.new(x, 28.2, zc), Vector3.new(0.6, 3.6, 0.6), C.ag, "Metal", {})
		top = 30
	elseif kind == "anneau" then
		prisme(g, "Base", x, zc, 0, 4, D, 8, C.indigo, "Concrete")
		prisme(g, "Fut", x, zc, 4, 38, math.max(6, 0.42 * D), 8, C.lilas, "Concrete")
		prisme(g, "Collier", x, zc, 27.6, 30.4, 0.6 * D, 8, C.ag, "Metal")
		ringBlocks(g, "Anneau", CFrame.new(x, 29, zc), 12, 0.40 * D, 2.6, 1.2, C.ag, "Metal", {}, 0)
		prisme(g, "Nacelle", x, zc, 38, 43, 0.62 * D, 8, C.indigo, "Concrete")
		mk(g, "Antenne", "Block", CFrame.new(x, 44, zc), Vector3.new(0.6, 2, 0.6), C.ag, "Metal", {})
		top = 45
	else
		local Rd = math.min(11, D * 0.55)
		local el = rad(40)
		local yd = 70 - 1.9 - 0.793 * Rd - 0.3
		prisme(g, "Base", x, zc, 0, 3, D, 8, C.indigo, "Concrete")
		prisme(g, "Piedestal", x, zc, 3, yd - 3.5, math.max(5.5, 0.34 * D), 8, C.lilas, "Concrete")
		mk(g, "Chape", "Block", CFrame.new(x, yd - 2, zc), Vector3.new(2.4, 3, 2.4), C.gun, "Metal", {})
		local c0 = Vector3.new(x, yd, zc)
		local n = Vector3.new(0, math.sin(el), fdir * math.cos(el))
		local fr = CFrame.lookAt(c0, c0 + n) * CFrame.Angles(-math.pi / 2, 0, 0)   -- Y local = axe de la parabole
		for i, pl in { { 0, 0.30 }, { 1.2, 0.65 }, { 2.5, 1.0 } } do
			poly(g, "Plateau" .. i, fr * CFrame.new(0, pl[1], 0), 12, 2 * Rd * pl[2], 0.9, (i == 3) and C.ag or C.ag2, "Metal", {}, 0.02)
		end
		mk(g, "Tige", "Block", fr * CFrame.new(0, 6.2, 0), Vector3.new(0.5, 7.5, 0.5), C.gun, "Metal", {})
		mk(g, "Cornet", "Block", fr * CFrame.new(0, 10.2, 0), Vector3.new(2.2, 1.3, 2.2), C.cyan, "SmoothPlastic", {})
		top = 70
	end
	return top
end
local function buildCotes()
	GRP = "Cotes"
	local g = fold("Cotes")
	local n = #SLOTS
	if n == 0 then return end
	local H = { dome = 29, anneau = 44, parabole = 69 }
	for _, s in SLOTS do addRange(s.folder, "boite lilas remplacee par un gabarit de cote") end
	for _, s in SLOTS do
		s.v = {}
		for kind, h in H do s.v[kind] = vu(Vector3.new(s.x, h, s.zc - s.sg * s.dpt / 2), { rf }) end
	end
	local nD = n // 3
	local nA = n // 3
	local reste = {}
	for _, s in SLOTS do reste[#reste + 1] = s end
	table.sort(reste, function(p, q) if p.v.dome ~= q.v.dome then return p.v.dome > q.v.dome end return p.nom < q.nom end)
	for i = 1, nD do reste[i].kind = "dome" end
	local suite = {}
	for i = nD + 1, #reste do suite[#suite + 1] = reste[i] end
	table.sort(suite, function(p, q) if p.v.anneau ~= q.v.anneau then return p.v.anneau > q.v.anneau end return p.nom < q.nom end)
	for i = 1, #suite do suite[i].kind = (i <= nA) and "anneau" or "parabole" end
	for _, s in SLOTS do
		-- v2 : un emplacement que la rue ne voit a aucune hauteur (meme 69) n'est pas reconstruit (sa boite reste rangee) : C9 v1 l'a trouve pour Tour_N_09 et Tour_N_10
		if s.v.parabole == 0 and s.v.anneau == 0 and s.v.dome == 0 then
			s.skip = true
			note(("    %s : invisible de la rue a toute hauteur, boite rangee sans gabarit."):format(s.nom))
		else
			local gg = fold(("%s_%s"):format(s.kind, s.nom), g)
			s.top = gabarit(s.kind, gg, s)
			s.group = gg
		end
	end
end

-- ===================================================================================================================================================================
-- CONSTRUCTION
-- ===================================================================================================================================================================
lireSlots()
buildFacades()
buildRue()
buildGrappeA()
buildGrappeB()
-- objets de zone5_01 remplaces ou qui gênent
do
	local a = grappes:FindFirstChild("A_Soucoupe_Ecrasee")
	if a then for _, c in a:GetChildren() do if not c.Name:match("^Epee_") then addRange(c, "ancienne soucoupe ecrasee, plantes, lampes (remplacees par la grappe A)") end end end
	local d = grappes:FindFirstChild("D_Rover_Cosmonaute")
	if d then addRange(d, "ancien rover et cosmonaute (remplaces par la grappe B)") end
end
buildCotes()

-- petits objets de sol (cratères, roches) a moins de GAP d'une grappe : ranges
local function dist2d(a, b)
	local dx = math.max(0, a[1] - b[2], b[1] - a[2])
	local dz = math.max(0, a[5] - b[6], b[5] - a[6])
	return math.sqrt(dx * dx + dz * dz)
end
local function boxes(grp)
	local t = {}
	for _, r in NEW do if r.grp == grp then local a, b, c, d, e, g = aabb(r.p); t[#t + 1] = { a, b, c, d, e, g } end end
	return t
end
local BA, BB = boxes("A"), boxes("B")
local function minDist(list, other)
	local m = math.huge
	for _, o in list do for _, b in other do local v = dist2d(o, b); if v < m then m = v end end end
	return m
end
do
	local groupes = {}
	for _, p in solF:GetChildren() do
		local k = p.Name:match("^(Crater_%d+)_") or p.Name:match("^(Roche_%d+)_")
		if k and p:IsA("BasePart") and not p.Name:match("_Fond$") then groupes[k] = groupes[k] or {}; table.insert(groupes[k], p) end
		if k and p.Name:match("_Fond$") then groupes[k] = groupes[k] or {}; table.insert(groupes[k], p) end
	end
	local nG = 0
	for k, parts in groupes do
		local bx = {}
		for _, p in parts do local a, b, c, d, e, g = aabb(p); bx[#bx + 1] = { a, b, c, d, e, g } end
		local m = math.min(minDist(BA, bx), minDist(BB, bx))
		if m < GAP then
			nG += 1
			for _, p in parts do addRange(p, ("%s a %.0f d'une grappe (moins de %d)"):format(k, m, GAP)) end
		end
	end
	note(("construit : %d pieces neuves ; %d piece(s) enfouie(s) retirees de la soucoupe A ; %d objet(s) a ranger (dont %d groupe(s) de sol a moins de %d d'une grappe)."):format(#NEW, nEnfouis, #ranged, nG, GAP))
end

-- ===================================================================================================================================================================
-- CONTROLES
-- ===================================================================================================================================================================
local problemes = 0
local function bad(s) problemes += 1; note("  ! " .. s) end
note("-- controles --")
local rpOK = function() local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; return rp end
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
	if m:GetAttribute("Zone") ~= 5 then manq[#manq + 1] = "attribut Zone" end
	return manq
end
local snapAvant, nContrat = snapshot(z5)
for _, st in STORES do
	local m = contratStructure(st)
	if #m > 0 then bad(st.key .. " : contrat incomplet avant : " .. table.concat(m, ", ")) end
end
local nLumAvant = 0
for _, d in z5:GetDescendants() do if d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight") then nLumAvant += 1 end end

-- pieces existantes (non rangees) : liste unique
local EXIST = {}
for _, d in z5:GetDescendants() do if d:IsA("BasePart") and not isRanged(d) then EXIST[#EXIST + 1] = d end end
local function estMien(p) return p:IsDescendantOf(rf) end

-- C7. rien de Zone_5, hors du modele d'un magasin, ne doit entrer dans les Bounds (marge 2 en x et z ; pas de marge en y : le sol Dalle_Sol est sous y 0,45)
do
	local nMien, nRanges, nR02, ex = 0, 0, 0, {}
	for _, st in STORES do
		local b = st.model:FindFirstChild("Bounds")
		if b then
			local bx0, bx1, by0, by1, bz0, bz1 = aabb(b)
			bx0, bx1, bz0, bz1 = bx0 - 2, bx1 + 2, bz0 - 2, bz1 + 2
			local function dedans(p)
				local a, c, d2, e, g, h = aabb(p)
				return a < bx1 and c > bx0 and d2 < by1 and e > by0 and g < bz1 and h > bz0
			end
			for _, p in EXIST do
				if not p:IsDescendantOf(STORES[1].model) and not p:IsDescendantOf(STORES[2].model) and dedans(p) and not rangedSet[p] then
					if r02 and p:IsDescendantOf(r02) then nR02 += 1 end
					addRange(p, "piece de zone 5 dans les Bounds de " .. st.key)
					nRanges += 1
					if #ex < 4 then ex[#ex + 1] = p:GetFullName() end
				end
			end
			for _, r in NEW do
				if dedans(r.p) then nMien += 1; bad(("C7 %s : piece du script dans les Bounds : %s"):format(st.key, r.p:GetFullName())) end
			end
		else
			bad(st.key .. " : Bounds introuvable (C7)")
		end
	end
	note(("C7. pieces de Zone_5 hors modele dans les Bounds (marge 2) : %d rangee(s) dans la sauvegarde (dont %d de Retouches_02) %s ; %d piece(s) de ce script dedans (0 attendu)."):format(nRanges, nR02, table.concat(ex, " ; "), nMien))
	if nRanges > 0 then
		local nE = {}
		for _, d in EXIST do if not isRanged(d) then nE[#nE + 1] = d end end
		EXIST = nE
	end
end

-- C1. budget, scripts, Highlight, lumieres, triangles par magasin
local function tri(p)
	if p:IsA("WedgePart") then return 8 end
	if p:IsA("Part") then if p.Shape == Enum.PartType.Ball then return 160 elseif p.Shape == Enum.PartType.Cylinder then return 48 end end
	return 12
end
do
	local scripts, hl, lum = 0, 0, 0
	for _, d in rf:GetDescendants() do
		if d:IsA("LuaSourceContainer") then scripts += 1 end
		if d:IsA("Highlight") then hl += 1 end
		if d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight") then lum += 1 end
	end
	local gr = {}
	for _, r in NEW do gr[r.grp] = (gr[r.grp] or 0) + 1 end
	local t = {}
	for k, v in gr do t[#t + 1] = ("%s %d"):format(k, v) end
	table.sort(t)
	note(("C1. %d pieces neuves (%d au plus) : %s ; scripts %d, Highlight %d, lumieres ajoutees %d (0 attendu partout)."):format(#NEW, MAX_PIECES, table.concat(t, ", "), scripts, hl, lum))
	if #NEW > MAX_PIECES then bad("budget de pieces depasse") end
	if scripts > 0 or hl > 0 or lum > 0 then bad("script, Highlight ou lumiere ajoute") end
	for _, st in STORES do
		local n, nNeuf = 0, 0
		for _, d in st.model:GetDescendants() do
			if d:IsA("BasePart") and not d:IsDescendantOf(st.model:FindFirstChild("Interieur") or st.model) and not d:IsDescendantOf(st.model:FindFirstChild("Collision_Coque") or st.model) then n += tri(d) end
		end
		local m2 = r02:FindFirstChild("Magasin_" .. st.key)
		if m2 then for _, d in m2:GetDescendants() do if d:IsA("BasePart") then n += tri(d) end end end
		for _, r in NEW do if r.grp == st.key then nNeuf += tri(r.p) end end
		note(("    %s : ~%d tri en facade en comptant l'existant (dont ~%d neufs), %d au plus."):format(st.key, n + nNeuf, nNeuf, MAX_TRI))
		if n + nNeuf > MAX_TRI then bad(st.key .. " : budget de triangles depasse") end
	end
	local nNeon = {}
	for _, r in NEW do if r.neon then nNeon[r.grp] = (nNeon[r.grp] or 0) + 1 end end
	note(("    anneaux Neon neufs par facade : UfoMart %d pieces (1 couronne de 12), Lab51 %d pieces (1 anneau de 12) ; liseré de trottoir : hors facade."):format(nNeon.UfoMart or 0, nNeon.Lab51 or 0))
	if (nNeon.UfoMart or 0) ~= 12 or (nNeon.Lab51 or 0) ~= 12 then bad("un seul anneau de Neon (12 pieces) attendu par facade") end
end

-- C2. emprise
do
	local hors = {}
	for _, r in NEW do
		local a, b = aabb(r.p)
		if a < X0 - 0.05 or b > X1 + 0.05 then hors[#hors + 1] = r.p:GetFullName() .. (" [%s..%s]"):format(f(a), f(b)) end
	end
	note(("C2. emprise x %d a %d : %d piece(s) neuve(s) hors emprise %s."):format(X0, X1, #hors, table.concat(hors, " ; ", 1, math.min(#hors, 4))))
	if #hors > 0 then bad("pieces hors emprise") end
end

-- C3. contrat des magasins : intact (structure, tags, attribut, instantane des pieces du contrat) ; relance apres l'ecriture
local function verifContrat(etat)
	local snap, n = snapshot(z5)
	local diff, ex = 0, {}
	for k, v in snapAvant do if snap[k] ~= v then diff += 1; if #ex < 3 then ex[#ex + 1] = k end end end
	for k in snap do if snapAvant[k] == nil then diff += 1; if #ex < 3 then ex[#ex + 1] = k end end end
	local manq = 0
	for _, st in STORES do manq += #contratStructure(st) end
	note(("C3. contrat %s : %d pieces et reperes compares (Window, WindowFractured, Shutter, Door, Bounds, SignPart, Floor, ShelfSlot_01 a 10, GuardSpawn, InfoPoint, ReqSignPoint, Collision_Coque), %d difference(s) %s, %d element(s) manquant(s), tags NPCStore et Zone 5 verifies."):format(
		etat, nContrat, diff, table.concat(ex, " ; "), manq))
	return diff + manq + (n ~= nContrat and 1 or 0)
end
if verifContrat("avant") > 0 then bad("contrat modifie ou incomplet") end

-- C4. 12 studs libres devant chaque vitre (boites), rien sous y 36 de nos pieces, rayons de la rue vers la vitre et vers les ShelfSlot
local rpBase = {}
for _, st in STORES do
	local sg = st.sg
	local zlo, zhi = sg * (ZW - 12), sg * (ZW + PLAN)
	if zlo > zhi then zlo, zhi = zhi, zlo end
	local vx0, vx1, vy0, vy1 = XC - 38.485, XC + 38.485, 1.037, 35.037
	local dedans, bas = {}, {}
	local function test(p, mien)
		if p.Transparency < 1 and not dansContrat(p, mien and rf or z5) then
			local a, b, c, d2, e, g = aabb(p)
			if a < vx1 - 0.001 and b > vx0 + 0.001 and c < vy1 - 0.001 and d2 > vy0 + 0.001 and e < zhi - 0.001 and g > zlo + 0.001 then dedans[#dedans + 1] = p:GetFullName() end
			if mien and a < vx1 and b > vx0 and e < zhi and g > zlo and c < 36 then bas[#bas + 1] = p:GetFullName() end
		end
	end
	for _, p in EXIST do test(p, false) end
	for _, r in NEW do test(r.p, true) end
	local op = OverlapParams.new(); op.FilterType = Enum.RaycastFilterType.Exclude; op.FilterDescendantsInstances = { tmp, z5 }
	local autres = workspace:GetPartBoundsInBox(CFrame.new((vx0 + vx1) / 2, (vy0 + vy1) / 2, (zlo + zhi) / 2), Vector3.new(vx1 - vx0, vy1 - vy0, zhi - zlo), op)
	local nAut = 0
	for _, p in autres do if p.Transparency < 0.95 then nAut += 1 end end
	note(("C4. %s : %d piece(s) dans les 12 studs devant la vitre (0 attendu) %s ; %d piece(s) neuve(s) sous y 36 dans ce volume (0 attendu) ; %d autre(s) du monde (0 attendu)."):format(
		st.key, #dedans, table.concat(dedans, " ; ", 1, math.min(#dedans, 3)), #bas, nAut))
	if #dedans > 0 or #bas > 0 or nAut > 0 then bad(st.key .. " : quelque chose devant la vitre") end
	local ex = {}
	for _, o in rangedObjs do ex[#ex + 1] = o end
	for _, nm in { "Window", "WindowFractured", "Shutter", "Bounds", "SignPart" } do local o = st.model:FindFirstChild(nm); if o then ex[#ex + 1] = o end end
	local rp = rpOK(); rp.FilterDescendantsInstances = ex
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
					if workspace:Raycast(o, dv.Unit * (dv.Magnitude - 0.05), rp) then blocked += 1; bl += 1 end
				end
			end
		end
		if vues == 0 or bl == vues then sansVue[#sansVue + 1] = ("ShelfSlot_%02d"):format(i) end
	end
	note(("C4c. %s : %d rayons de la rue vers les 10 ShelfSlot (par la vitre), %d arretes ; sans aucune vue : %s (aucun attendu)."):format(st.key, valid, blocked, #sansVue > 0 and table.concat(sansVue, " ") or "aucun"))
	if blocked > 0 or #sansVue > 0 then bad(st.key .. " : rayons vers les ShelfSlot arretes") end
end

-- C5. z-fighting : faces coplanaires de meme sens (ecart < 0,02), blocs alignes, une piece neuve contre nos pieces et contre Zone_5 (hors rangees)
do
	local cell = 40
	local grid, blocs = {}, {}
	local function aligned(cf)
		local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
		local function ax(v) return (math.abs(v.X) > 0.9999 or math.abs(v.Y) > 0.9999 or math.abs(v.Z) > 0.9999) end
		return ax(r) and ax(u) and ax(l)
	end
	local function ajoute(p, neuf)
		if p:IsA("Part") and p.Shape == Enum.PartType.Block and p.Transparency < 1 and aligned(p.CFrame) then
			local a, b, c, d, e, g = aabb(p)
			local B = { p = p, a, b, c, d, e, g, neuf = neuf }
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
	for _, p in EXIST do ajoute(p, false) end
	for _, r in NEW do ajoute(r.p, true) end
	local seen, zf, nNeuf = {}, {}, 0
	for _, B in blocs do if B.neuf then nNeuf += 1 end end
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
	note(("C5. %d blocs alignes (dont %d neufs) : %d paire(s) de faces coplanaires de meme sens a moins de 0,02 (z-fighting, 0 attendu) %s. Les blocs tournes (anneaux, facettes) sont decales de 0,02 a 0,04 par construction."):format(#blocs, nNeuf, #zf, table.concat(zf, " | ", 1, math.min(#zf, 30))))
	if #zf > 0 then bad("z-fighting possible : voir la liste ci-dessus") end
	-- chevauchements objet par objet (blocs alignes entre eux : penetration > 0,06 sur les trois axes) ; sol et rue exclus ; les boites de pieces tournees sont seulement comptees
	local nAl, nRot, exAl = 0, 0, {}
	local solN = z5:FindFirstChild("Transition")
	local function sol(p) return p:IsDescendantOf(solF) or (solN and p:IsDescendantOf(solN)) or p:IsDescendantOf(r02:FindFirstChild("Chaussee_Plaques") or solF) end
	local seen2 = {}
	for _, list in grid do
		for i = 1, #list do
			for j = i + 1, #list do
				local A, B = list[i], list[j]
				if A.neuf ~= B.neuf and not (seen2[A] and seen2[A][B]) then
					seen2[A] = seen2[A] or {}; seen2[A][B] = true
					local N, E = A.neuf and A or B, A.neuf and B or A
					if not sol(E.p) and N.p.Parent ~= nil and not (N.p:IsDescendantOf(rf) and N.p:FindFirstAncestor("Rue")) then
						local pen = true
						for k = 0, 2 do if math.min(N[k * 2 + 2], E[k * 2 + 2]) - math.max(N[k * 2 + 1], E[k * 2 + 1]) <= 0.06 then pen = false end end
						if pen then nAl += 1; if #exAl < 6 then exAl[#exAl + 1] = N.p:GetFullName() .. " x " .. E.p:GetFullName() end end
					end
				end
			end
		end
	end
	note(("C5b. chevauchements de blocs alignes (penetration > 0,06) entre une piece neuve et une piece existante (sol exclu) : %d %s (0 attendu)."):format(nAl, table.concat(exAl, " | ")))
	if nAl > 0 then bad("chevauchement de blocs alignes") end
end

-- C6. rien en travers de l'axe de la rue : seules les plaques plates (y < 0,3) entrent dans |z| < 25 ; rayons le long de l'axe
do
	local trav, haut = 0, {}
	for _, r in NEW do
		local _, _, _, y1, z0, z1 = aabb(r.p)
		if z0 < 25 and z1 > -25 and y1 > 0.3 then trav += 1; if #haut < 4 then haut[#haut + 1] = r.p:GetFullName() end end
	end
	local arr, ex = 0, {}
	for _, o in rangedObjs do ex[#ex + 1] = o end
	local rp = rpOK()
	for _, zz in { -20, -10, 0, 10, 20 } do
		local o, dirv = Vector3.new(X0 + 4, 1.5, zz), Vector3.new(X1 - X0 - 8, 0, 0)
		local filt = table.clone(ex)
		for _ = 1, 8 do
			rp.FilterDescendantsInstances = filt
			local r = workspace:Raycast(o, dirv, rp)
			if not r then break end
			if r.Instance.Transparency >= 0.9 then filt[#filt + 1] = r.Instance else arr += 1; note("    axe z " .. zz .. " arrete par " .. r.Instance:GetFullName()); break end
		end
	end
	note(("C6. axe de la rue : %d piece(s) neuve(s) plus haute(s) que 0,3 dans |z| < 25 %s (0 attendu) ; 5 rayons le long de l'axe (z -20 a 20, y 1,5) : %d arrete(s) (0 attendu)."):format(trav, table.concat(haut, " ; "), arr))
	if trav > 0 or arr > 0 then bad("quelque chose en travers de l'axe de la rue") end
end

-- C8. grappes : sol vide d'au moins 40 autour, hors de l'allee (|z| < 25), soucoupe d'auvent jamais au-dessus de la chaussee
do
	local prot = {}
	local function ajoute(nom, root)
		if not root then return end
		local t = {}
		local liste = root:GetDescendants()
		if root:IsA("BasePart") then liste[#liste + 1] = root end
		for _, d in liste do
			if d:IsA("BasePart") and not isRanged(d) and not d.Name:match("_Fond$") and d.Transparency < 1 then local a, b, c, d2, e, g = aabb(d); t[#t + 1] = { a, b, c, d2, e, g } end
		end
		prot[#prot + 1] = { nom = nom, boxes = t }
	end
	ajoute("fusee C", grappes:FindFirstChild("C_Fusee"))
	ajoute("alien B (zone5_01)", grappes:FindFirstChild("B_Alien_Robot_Pistolet"))
	ajoute("meteorite", z5:FindFirstChild("Transition"))
	for _, p in solF:GetChildren() do
		if (p.Name:match("^Crater_") or p.Name:match("^Roche_")) and not isRanged(p) then ajoute("sol " .. p.Name, p) end
	end
	local pb = {}
	for _, p in z5:GetDescendants() do
		if p.Name:match("^Epee_") and p:IsA("BasePart") and not isRanged(p) then local a, b, c, d2, e, g = aabb(p); pb[#pb + 1] = { a, b, c, d2, e, g } end
	end
	for nom, grp in { A = BA, B = BB } do
		local mn, qui = math.huge, ""
		for _, pr in prot do
			local m = minDist(grp, pr.boxes)
			if m < mn then mn, qui = m, pr.nom end
		end
		local axe = 0
		for _, b in grp do if b[5] < 25 and b[6] > -25 then axe += 1 end end
		note(("C8. grappe %s : sol vide le plus proche a %.1f (%s), 40 au moins attendu ; %d piece(s) dans |z| < 25 (0 attendu)."):format(nom, mn, qui, axe))
		if mn < GAP then bad(("grappe %s : %s a moins de %d"):format(nom, qui, GAP)) end
		if axe > 0 then bad("grappe " .. nom .. " dans l'allee centrale") end
	end
	note(("    epee plasma de zone5_01 conservee (%d pieces), a %.0f de la soucoupe A ; elle fait partie de la grappe A."):format(#pb, #pb > 0 and minDist(BA, pb) or -1))
	-- soucoupe d'UFO MART : face avant a |z| > 64,5, fond a y >= 36, hors de la largeur de la vitre aucune piece sous y 36
	local mnz, mny, mx, mxx = math.huge, math.huge, -math.huge, -math.huge
	for _, r in NEW do
		if r.grp == "UfoMart" and r.p.Name:match("^Auvent_") then
			local a, b, c, _, e, g = aabb(r.p)
			mnz = math.min(mnz, math.abs(e) < math.abs(g) and math.abs(e) or math.abs(g)); mny = math.min(mny, c); mx = math.max(mx, b - a); mxx = math.max(mxx, g - e)
		end
	end
	note(("    soucoupe-auvent : |z| minimal %.2f (64,5 au moins, chaussee a 64), bas a y %.2f (36 au moins), largeur max d'une piece %.1f."):format(mnz, mny, mx))
	if mnz < 64.5 then bad("soucoupe-auvent au-dessus de la chaussee") end
	if mny < 36 then bad("soucoupe-auvent sous y 36") end
end

-- C9. cotes : hauteurs (30, 45, 70), dans l'emprise de l'ancienne boite, visibles de la rue
do
	local nVis, lignes = 0, {}
	local nSkip = 0
	for _, s in SLOTS do
		if s.skip then nSkip += 1; lignes[#lignes + 1] = s.nom .. " non construit (invisible)"; continue end
		local top, a0, a1, z0, z1 = 0, math.huge, -math.huge, math.huge, -math.huge
		for _, d in s.group:GetDescendants() do
			if d:IsA("BasePart") then
				local a, b, _, y1, e, g = aabb(d)
				top = math.max(top, y1); a0 = math.min(a0, a); a1 = math.max(a1, b); z0 = math.min(z0, e); z1 = math.max(z1, g)
			end
		end
		local cible = ({ dome = 30, anneau = 45, parabole = 70 })[s.kind]
		local vis = vu(Vector3.new(s.x, top - 1, s.zc - s.sg * s.dpt / 2), { rf })
		if vis > 0 then nVis += 1 end
		lignes[#lignes + 1] = ("%s %s h %.1f vu de %d/%d"):format(s.nom, s.kind, top, vis, #EYES)
		if math.abs(top - cible) > 2.5 then bad(("%s : hauteur %.1f au lieu de %d"):format(s.nom, top, cible)) end
		if a0 < s.x - s.w / 2 - 2.8 or a1 > s.x + s.w / 2 + 2.8 or z0 < s.zc - s.dpt / 2 - 2.8 or z1 > s.zc + s.dpt / 2 + 2.8 then bad(s.nom .. " : gabarit hors de l'emprise de l'ancienne boite (marge 3)") end
	end
	note(("C9. cotes : %d gabarits (%d boite(s) lilas rangee(s), %d non reconstruite(s) car invisible(s)) ; %d visible(s) de la rue ; %s"):format(#SLOTS - nSkip, #SLOTS, nSkip, nVis, table.concat(lignes, " ; ")))
	if #SLOTS == 0 then bad("aucune tour de Retouches_02/Fond/Tours trouvee") end
	if #SLOTS > 0 and nVis < math.ceil(#SLOTS / 2) then bad(("moins de la moitie des gabarits de cote sont visibles de la rue (%d sur %d)"):format(nVis, #SLOTS)) end
end

-- C10. objets principaux visibles de la rue (soucoupe, enseignes, grappes)
do
	local function groupe(g, nm) for _, r in NEW do if r.grp == g and r.p.Name:match(nm) then return r.p end end end
	local cibles = {
		{ "soucoupe-auvent", groupe("UfoMart", "^Auvent_Dome1_0$"), { rf } },
		{ "enseigne UfoMart", groupe("UfoMart", "^Enseigne_Fond$"), { rf } },
		{ "enseigne Lab51", groupe("Lab51", "^Enseigne_Fond$"), { rf } },
		{ "avancee Lab51", groupe("Lab51", "^Avancee_Dalle1$"), { rf } },
		{ "soucoupe ecrasee A", groupe("A", "^Soucoupe_Dome1_0$"), { rf } },
		{ "plante A1", groupe("A", "^Plante1_Bulbe2_0$"), { rf } },
		{ "rocher de cratere B", groupe("B", "^Rocher1_Facette$"), { rf } },
		{ "rover B", groupe("B", "^Rover_Camera$"), { rf } },
	}
	for _, c in cibles do
		if not c[2] then bad("C10 : piece cible introuvable pour " .. c[1])
		else
			local v = vu(c[2].Position, c[3])
			note(("C10. %s : visible de %d points de vue de la rue sur %d."):format(c[1], v, #EYES))
			if v == 0 then bad(c[1] .. " : invisible depuis la rue") end
		end
	end
end

note(("RESULTAT DES CONTROLES : %d probleme(s)."):format(problemes))
if DRY_RUN then
	tmp:Destroy()
	note(("[Z5 04] DRY_RUN termine : %d pieces neuves, %d objet(s) a ranger, rien n'est ecrit dans Map."):format(#NEW, #ranged))
	return fin()
end
if problemes > 0 then
	tmp:Destroy()
	note("[Z5 04] ARRET : des controles sont rouges, rien n'est ecrit (relire les lignes « ! » ci-dessus).")
	return fin()
end

-- ECRITURE ---------------------------------------------------------------------------------------------------------------------------------------------------------
CS:SetWaypoint("zone5_04 debut")
local mb = backupsFolder()
local base = ("%s_%s"):format(DATE, STEP)
local nmB, kB = base, 1
while mb:FindFirstChild(nmB) do kB += 1; nmB = base .. "_" .. kB end
local bk = Instance.new("Folder")
bk.Name = nmB
bk:SetAttribute("Etape", STEP)
bk:SetAttribute("Horodatage", os.time())
local rg = Instance.new("Folder"); rg.Name = "Ranges"; rg.Parent = bk
local nTag = 0
for _, r in ranged do
	local o = r.obj
	if #Tags:GetTags(o) > 0 then nTag += 1 end
	for _, d in o:GetDescendants() do if #Tags:GetTags(d) > 0 then nTag += 1 end end
	o:SetAttribute("OrigParent", o.Parent:GetFullName())
	o:SetAttribute("Z504_Raison", r.why)
	o.Parent = rg
end
bk.Parent = mb
rf.Parent = z5
tmp:Destroy()
z5:SetAttribute("Z504", true)
CS:SetWaypoint("zone5_04 fin")
note(("sauvegarde : MapBackups/%s/Ranges (%d objet(s) ranges avec OrigParent ; %d avec tag : 0 attendu)."):format(nmB, #ranged, nTag))
if verifContrat("apres") > 0 then note("  ! contrat modifie apres l'ecriture : MODE = \"RESTAURER\" puis relire.") end
note(("[Z5 04] ECRITURE terminee : Map/Zone_5/Retouches_04 (%d pieces neuves). Retour en arriere : MODE = \"RESTAURER\". Ensuite : ContractChecker, puis planche de 4 vues."):format(#NEW))
return fin()
