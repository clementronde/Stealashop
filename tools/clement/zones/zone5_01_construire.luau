--!nocheck
-- MAP-022 : ZONE 5 « ESPACE » construite EN PARTS dans Workspace/Map/Zone_5 (map-zones, 10/12). Choix du Chef de projet : comme les zones 1 a 3, aucun maillage a publier.
-- Emprise x 1448 a 1938 (490), rue dans l'axe z 0 (chaussee de 128, trottoirs jusqu'a 120, facades a 120), a la suite de la zone 4 (ZoneGate_5 deja a 1448 dans Greybox).
-- Recette v3 (references_web_v3.md) : sol a plaques et cratères, 7 couches de profondeur, skyline arriere de 80 a 120, magasins de 70, facades en etages a hublots,
-- >= 8 teintes, >= 6 matieres, planete et ciel EN PARTS (jamais Lighting ni Sky), enseignes en SYMBOLES (aucune lettre).
--
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, avec le jeton. DRY_RUN = true par defaut : tout est construit dans un dossier temporaire du Workspace
-- (_Z5_BUILD), controle, puis DETRUIT ; rien n'est ecrit dans Map. Lire la sortie, puis DRY_RUN = false.
-- ECRITURE : sauvegarde ServerStorage/MapBackups/<date>_zone5_01_construire (copie de l'ancien Map/Zone_5 s'il existe, tags notes dans TagsSauvegarde), puis Map/Zone_5 est
-- (re)construit. REJOUABLE : une relance remplace Map/Zone_5 (a condition qu'il porte l'attribut Map022Z5). MODE = "RESTAURER" retire Map/Zone_5 et remet l'ancien s'il y en avait un.
--
-- CE QUE FAIT LE SCRIPT (MODE = "POSER") :
--   Sol (dalle, chaussee, bords lime, plaques de trottoir, cratères) ; transition depuis la zone 4 (fondu de 28 studs, x 1434 a 1462, plaques minces posees sur le sol de la zone 4
--   SANS le toucher) ; meteorite et cratère au joint ; 4 grappes (A soucoupe ecrasee + 3 plantes + epee plasma ; B tete d'alien + robot + pistolet laser ; C fusee sur son pas de tir ;
--   D rover + cosmonaute) ; skyline en 3 rangs (rang proche, rang arriere de 80 a 120, domes et tours de cote) ; planete a anneaux, trou noir, etoile, asteroides, 70 etoiles en Parts ;
--   2 magasins STORE_Z5_UfoMart (Nord, z +) et STORE_Z5_Lab51 (Sud, z -) : facade de 70 de haut, salle exacte 112,5 x 157,5 x 23,4, Collision_Coque, 10 presentoirs, contrat complet ;
--   WitnessPaths (6 points), TruckSpawn (Zone = 5), NightPatrol Zone = 5 (crees seulement s'il en manque : ceux de Greybox comptent).
-- NE TOUCHE A RIEN HORS DE Map/Zone_5 (et de MapBackups). Aucun Script, aucun Highlight, 4 lumieres au plus, jamais Lighting.
local MODE = "POSER"            -- "POSER" ou "RESTAURER"
local DRY_RUN = true
local DATE = "2026-12-10"
local STEP = "zone5_01"
local NOM_SAUVEGARDE = "zone5_01_construire"
local DEV_PLACE_ID = 131580149465482
local ZONE = 5
local X0, X1, XC = 1448, 1938, 1693
local XT = 1434                      -- debut du fondu sur la zone 4
local ZW = 120.375                   -- plan de la vitre
local PLAN = -0.375                  -- plan de facade (depuis la vitre)
local MAX_LUM = 4
local TMP = "_Z5_BUILD"

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f(n) return n and ("%.2f"):format(n) or "-" end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[Z5 01] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
if MODE ~= "POSER" and MODE ~= "RESTAURER" then note("ARRET : MODE doit valoir POSER ou RESTAURER."); return fin() end
if game:GetService("RunService"):IsRunning() then note("[Z5 01] ARRET : Play en cours, le script ne tourne qu'en Edit."); return fin() end
local SS = game:GetService("ServerStorage")
local CS = game:GetService("ChangeHistoryService")
local Tags = game:GetService("CollectionService")
local map = workspace:FindFirstChild("Map")
if not map then note("[Z5 01] ARRET : Workspace/Map est absent."); return fin() end
note(("[Z5 01] zone 5 Espace : %s, %s"):format(MODE, DRY_RUN and "DRY_RUN (rien n'est ecrit dans Map)" or "ECRITURE"))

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

-- RESTAURER --------------------------------------------------------------------------------------------------------------------------------------------------------
if MODE == "RESTAURER" then
	local mb = SS:FindFirstChild("MapBackups")
	local bk, bt = nil, -1
	if mb then
		for _, b in mb:GetChildren() do
			if b:GetAttribute("Etape") == STEP and not b:GetAttribute("Restaure") and (b:GetAttribute("Horodatage") or 0) > bt then bk, bt = b, b:GetAttribute("Horodatage") or 0 end
		end
	end
	if not bk then note("ARRET : aucune sauvegarde zone5_01 non restauree dans ServerStorage/MapBackups."); return fin() end
	local vivant = map:FindFirstChild("Zone_5")
	if vivant and not vivant:GetAttribute("Map022Z5") then note("ARRET : Map/Zone_5 existe sans l'attribut Map022Z5 : pas a nous, rien touche."); return fin() end
	local avant = bk:FindFirstChild("Zone_5_avant")
	note(("sauvegarde choisie : MapBackups/%s ; ancien Zone_5 a remettre : %s ; Zone_5 actuel : %s."):format(bk.Name, avant and "oui" or "non (la zone n'existait pas)", vivant and "present (sera retire)" or "absent"))
	if DRY_RUN then note("[Z5 01] DRY_RUN termine : la restauration retirerait Map/Zone_5" .. (avant and " et remettrait l'ancien." or ".")); return fin() end
	CS:SetWaypoint("zone5_01 restaurer debut")
	if vivant then vivant:Destroy() end
	if avant then local c = avant:Clone(); c.Name = "Zone_5"; remetTags(c); c.Parent = map end
	local hz = bk:FindFirstChild("Horizon_Bout_Temporaire")
	if hz then
		local cible = workspace
		local chemin = tostring(hz:GetAttribute("OrigParent") or "")
		for nom in string.gmatch(chemin, "[^%.]+") do
			if nom ~= "Workspace" and cible then cible = cible:FindFirstChild(nom) end
		end
		if cible then hz:SetAttribute("OrigParent", nil); hz.Parent = cible; note("Horizon_Bout_Temporaire remis dans " .. chemin .. ".")
		else note("ATTENTION : parent d'origine introuvable (" .. chemin .. ") : Horizon_Bout_Temporaire reste dans la sauvegarde.") end
	end
	bk:SetAttribute("Restaure", true)
	CS:SetWaypoint("zone5_01 restaurer fin")
	note("[Z5 01] RESTAURATION terminee (la sauvegarde reste, marquee Restaure).")
	return fin()
end

local ancienZ5 = map:FindFirstChild("Zone_5")
if ancienZ5 and not ancienZ5:GetAttribute("Map022Z5") then
	note("ARRET : Map/Zone_5 existe deja et ne vient pas de ce script (pas d'attribut Map022Z5). Rien n'est touche.")
	return fin()
end
if workspace:FindFirstChild(TMP) then workspace[TMP]:Destroy() end

-- ===================================================================================================================================================================
-- OUTILS
-- ===================================================================================================================================================================
local rng = Random.new(5050)
local function R(a, b) return rng:NextNumber(a, b) end
local function rad(d) return math.rad(d) end
local C = {
	ag = "#D4D1CB", ag2 = "#B9B6B0", agD = "#A9BDB1", gun = "#3A3F52", gun2 = "#2B3040", nuit = "#1B2238", verre = "#14203A", lime = "#9BFF3A", cyan = "#7FE8FF",
	orange = "#F28A2E", corail = "#FF6F59", ordecor = "#C39443", lilas = "#A98CB0", indigo = "#5B4A8A", indigo2 = "#4E4078", lune = "#8D8A93", lune2 = "#A29FAA",
	lune3 = "#74707F", route = "#4A4856", crat = "#3C3846", brule = "#2A2430", braise = "#FF6F2E", vert = "#6FCF4A", pla = "#E8833A", pla2 = "#B8693A", ciel = "#FFF1C9",
	suit = "#C9C2DA", panneau = "#1F3A6B", noir = "#0B0F1E", bleu = "#2B3553",
}
local REG = {}                    -- toutes les pieces : { p, cat }
local CAT = "Divers"
local root = Instance.new("Folder")
root.Name = TMP
root:SetAttribute("Map022Z5", true)
root.Parent = workspace

local function fold(name, parent)
	local d = Instance.new("Folder"); d.Name = name; d.Parent = parent or root; return d
end
local function mk(parent, name, shape, cf, size, col, mat, o)
	o = o or {}
	local p
	if shape == "Wedge" then p = Instance.new("WedgePart") else p = Instance.new("Part"); p.Shape = Enum.PartType[shape or "Block"] end
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = Color3.fromHex(col)
	p.Material = Enum.Material[mat or "SmoothPlastic"]
	p.CanCollide = o.col == true
	p.CanTouch = false
	p.CanQuery = o.q ~= false
	p.CastShadow = o.sh == true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if o.tr then p.Transparency = o.tr end
	p.Parent = parent
	REG[#REG + 1] = { p = p, cat = o.cat or CAT, ov = o.ov }
	return p
end
local function WB(parent, name, x0, x1, y0, y1, z0, z1, col, mat, o)
	return mk(parent, name, "Block", CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), Vector3.new(x1 - x0, y1 - y0, z1 - z0), col, mat, o)
end
local function WCylV(parent, name, x, y, z, dia, h, col, mat, o)      -- axe vertical, y = centre
	return mk(parent, name, "Cylinder", CFrame.new(x, y, z) * CFrame.Angles(0, 0, rad(90)), Vector3.new(h, dia, dia), col, mat, o)
end
local function WCylZ(parent, name, x, y, z, dia, len, col, mat, o)     -- axe le long de z
	return mk(parent, name, "Cylinder", CFrame.new(x, y, z) * CFrame.Angles(0, rad(90), 0), Vector3.new(len, dia, dia), col, mat, o)
end
local function WCylX(parent, name, x, y, z, dia, len, col, mat, o)     -- axe le long de x
	return mk(parent, name, "Cylinder", CFrame.new(x, y, z), Vector3.new(len, dia, dia), col, mat, o)
end
local function WBall(parent, name, x, y, z, sx, sy, sz, col, mat, o)
	return mk(parent, name, "Ball", CFrame.new(x, y, z), Vector3.new(sx, sy or sx, sz or sx), col, mat, o)
end
local function WR(parent, name, shape, x, y, z, sx, sy, sz, rx, ry, rz, col, mat, o)
	return mk(parent, name, shape, CFrame.new(x, y, z) * CFrame.Angles(rad(rx), rad(ry), rad(rz)), Vector3.new(sx, sy, sz), col, mat, o)
end
local function lerpC(a, b, t)
	local A, B = Color3.fromHex(a), Color3.fromHex(b)
	return A:Lerp(B, t)
end
local function hexOf(c3) return "#" .. c3:ToHex() end

-- repere d'un magasin : u = x - XC (la porte est a +49 des DEUX cotes, le Sud est le Nord miroite en z), d = profondeur depuis le plan de la vitre (z = sg * (ZW + d))
local function LP(st, u, y, d) return Vector3.new(XC + u, y, st.sg * (ZW + d)) end
local function SB(st, parent, name, u0, u1, y0, y1, d0, d1, col, mat, o)
	local sg = st.sg
	local za, zb = ZW + d0, ZW + d1
	if sg < 0 then za, zb = -zb, -za end
	return WB(parent, name, XC + u0, XC + u1, y0, y1, za, zb, col, mat, o)
end
local function SCylV(st, parent, name, u, y, d, dia, h, col, mat, o) local p = LP(st, u, y, d); return WCylV(parent, name, p.X, p.Y, p.Z, dia, h, col, mat, o) end
local function SCylD(st, parent, name, u, y, d, dia, len, col, mat, o) local p = LP(st, u, y, d); return WCylZ(parent, name, p.X, p.Y, p.Z, dia, len, col, mat, o) end
local function SBall(st, parent, name, u, y, d, sx, sy, sz, col, mat, o) local p = LP(st, u, y, d); return WBall(parent, name, p.X, p.Y, p.Z, sx, sy, sz, col, mat, o) end
local function SR(st, parent, name, shape, u, y, d, su, sy, sd, rx, ry, rz, col, mat, o)
	local sg = st.sg
	local cf = CFrame.new(LP(st, u, y, d)) * CFrame.Angles(rad(rx * sg), rad(ry * sg), rad(rz))
	if shape == "Wedge" and sg < 0 then cf = cf * CFrame.Angles(0, math.pi, 0) end
	return mk(parent, name, shape, cf, Vector3.new(su, sy, sd), col, mat, o)
end

-- ===================================================================================================================================================================
-- 1. SOL : dalle, chaussee, bords lime, plaques de trottoir, cratères
-- ===================================================================================================================================================================
local solF = fold("Sol")
local function crater(parent, nm, x, z, r, rimCol)
	local cat0 = CAT
	WCylV(parent, nm .. "_Fond", x, 0.17, z, r * 2, 0.26, C.crat, "Basalt", { ov = true })
	local n = math.max(8, math.floor(r * 0.7))
	for i = 1, n do
		local a = (i / n) * math.pi * 2 + R(-0.12, 0.12)
		local h = R(1.2, 2.6) + r * 0.05
		local w = (2 * math.pi * (r + 1.2) / n) * R(0.85, 1.05)
		WR(parent, nm .. "_Bord" .. i, "Block", x + math.cos(a) * (r + 1.0), h / 2, z + math.sin(a) * (r + 1.0), w, h, R(2.2, 3.4), 0, -math.deg(a) + 90 + R(-6, 6), R(-4, 4),
			(i % 3 == 0) and C.indigo or C.lilas, (i % 2 == 0) and "Granite" or "Slate", { sh = false })
	end
	CAT = cat0
end
local function buildSol()
	CAT = "Sol"
	WB(solF, "Dalle_Sol", X0, X1, -4, 0, -430, 430, C.lune3, "Slate", { col = true, ov = true })
	WB(solF, "Chaussee", X0 + 0.05, X1 - 0.05, -0.5, 0.05, -64, 64, C.route, "Concrete", { col = true, ov = true })
	for _, s in { -1, 1 } do
		WB(solF, "Bord_Lime_" .. (s < 0 and "S" or "N"), X0 + 14, X1, 0.07, 0.13, s < 0 and -63.6 or 62.6, s < 0 and -62.6 or 63.6, C.lime, "Neon", { ov = true })   -- taille positive des deux cotes ; dessous a 0,07 (pas de face commune avec les joints a 0,05)
		WB(solF, "Trottoir_Bordure_" .. (s < 0 and "S" or "N"), X0 + 14, X1, 0, 0.45, s < 0 and -65.2 or 64, s < 0 and -64 or 65.2, C.lilas, "Concrete", { ov = true })
	end
	for i = 0, 22 do
		WB(solF, "Rue_Joint_" .. i, X0 + 24 + i * 20.5, X0 + 24.4 + i * 20.5, 0.05, 0.09, -64, 64, C.gun2, "Concrete", { ov = true })
	end
	for i = 0, 11 do
		WB(solF, "Rue_Axe_" .. i, X0 + 20 + i * 40, X0 + 32 + i * 40, 0.07, 0.1, -0.3, 0.3, C.cyan, "SmoothPlastic", { ov = true })
	end
	-- plaques de trottoir : 15 colonnes x 2 rangees x 2 trottoirs, hauteurs et teintes variees (a partir de x 1462, apres le fondu)
	local n, xs, xe = 15, X0 + 14, X1
	local w = (xe - xs) / n
	local teintes = { C.lune, C.lune2, "#9791A3", "#857F92" }
	for ix = 0, n - 1 do
		for _, s in { -1, 1 } do
			for iz = 0, 1 do
				local z0 = 65.4 + iz * 27.4
				local top = 0.18 + ({ 0, 0.03, 0.06 })[(ix + iz + (s > 0 and 1 or 0)) % 3 + 1]
				WB(solF, ("Plaque_%s_%02d_%d"):format(s < 0 and "S" or "N", ix, iz), xs + ix * w + 0.3, xs + (ix + 1) * w - 0.3, 0, top,
					s < 0 and -(z0 + 26.8) or z0, s < 0 and -z0 or (z0 + 26.8), teintes[(ix * 3 + iz * 2 + (s > 0 and 1 or 0)) % #teintes + 1], (iz == 0) and "Concrete" or "Slate", { col = true, ov = true })
			end
		end
	end
	-- cratères : sur les trottoirs (hors des 12 studs devant les vitres) et derriere
	local cr = { { 1500, -100, 12 }, { 1625, -102, 13 }, { 1775, 100, 15 }, { 1915, -100, 13 }, { 1898, 98, 10 }, { 1693, 303, 13 }, { 1693, -303, 13 },
		{ 1470, 290, 18 }, { 1914, -295, 18 }, { 1560, -290, 16 }, { 1830, 290, 16 } }
	for i, c in cr do crater(solF, "Crater_" .. i, c[1], c[2], c[3]) end
	-- roches isolees derriere (3 blocs a facettes chacune) : sol vide entre elles
	local roc = { { 1475, 250 }, { 1560, 290 }, { 1840, 288 }, { 1915, 300 }, { 1470, -250 }, { 1920, -252 }, { 1810, -300 } }
	for i, rr in roc do
		for k = 1, 3 do
			WR(solF, ("Roche_%d_%d"):format(i, k), "Block", rr[1] + R(-6, 6), R(1.5, 3), rr[2] + R(-6, 6), R(7, 13), R(4, 8), R(6, 11), R(-8, 8), R(0, 90), R(-8, 8), (k % 2 == 0) and C.indigo or C.lilas, "Granite", { ov = true })
		end
	end
end

-- ===================================================================================================================================================================
-- 2. TRANSITION depuis la zone 4 : fondu de 28 studs (x 1434 a 1462), plaques minces posees SUR le sol de la zone 4 (rien n'y est deplace), meteorite et cratère
-- ===================================================================================================================================================================
local transF = fold("Transition")
local function sol4(x, z)
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	local ign = { root }
	for _ = 1, 4 do
		rp.FilterDescendantsInstances = ign
		local r = workspace:Raycast(Vector3.new(x, 80, z), Vector3.new(0, -160, 0), rp)
		if not r then return nil end
		local s = r.Instance.Size
		if r.Instance.Transparency < 0.9 and (math.max(s.X, s.Z) > 40) and s.Y < 30 then return r.Position.Y, r.Instance.Color end
		ign[#ign + 1] = r.Instance
	end
	return nil
end
local function buildTransition()
	CAT = "Transition"
	local nT, nSkip = 0, 0
	for ix = 0, 6 do
		for iz = 0, 14 do
			local x0 = XT + ix * 4
			local z0 = -120 + iz * 16
			local xm, zm = x0 + 2, z0 + 8
			local t = (xm - XT) / 28
			t = t * t * (3 - 2 * t)
			local target = (math.abs(zm) < 64) and C.route or C.lune
			local gy, gc
			if xm < X0 then gy, gc = sol4(xm, zm) else gy, gc = 0, Color3.fromHex(target) end
			if gy == nil then nSkip += 1; continue end
			local col = gc:Lerp(Color3.fromHex(target), t)
			local jit = R(-0.045, 0.045)
			col = Color3.new(math.clamp(col.R + jit, 0, 1), math.clamp(col.G + jit, 0, 1), math.clamp(col.B + jit, 0, 1))
			local top = gy + 0.10 + R(0, 0.06)
			local p = WB(transF, ("Fondu_%d_%02d"):format(ix, iz), x0 + 0.15, x0 + 3.85, gy + 0.02, top, z0 + 0.15, z0 + 15.85, "#808080", "Concrete", { cat = "Transition", ov = true })
			p.Color = col
			nT += 1
		end
	end
	note(("transition : %d plaques de fondu posees (%d cases sans sol de zone 4 : laissees vides), x %d a %d."):format(nT, nSkip, XT, XT + 28))
	-- meteorite et cratère au joint (trottoir nord, entierement en zone 5), eclats sur la zone 4
	local mx, mz = 1472, 92
	WCylV(transF, "Meteo_Crater_Fond", mx, 0.45, mz, 46, 0.2, C.brule, "Basalt", { cat = "Transition", ov = true })
	WCylV(transF, "Meteo_Crater_Cendre", mx, 0.58, mz, 30, 0.12, C.crat, "Basalt", { cat = "Transition", ov = true })
	for i = 1, 14 do
		local a = (i / 14) * math.pi * 2
		local h = R(2, 4.6)
		WR(transF, "Meteo_Bord" .. i, "Block", mx + math.cos(a) * 24.5, h / 2, mz + math.sin(a) * 24.5, 11, h, R(3, 5), 0, -math.deg(a) + 90 + R(-6, 6), R(-5, 5),
			(i % 2 == 0) and C.brule or C.indigo2, "Granite", { cat = "Transition" })
	end
	WR(transF, "Meteo_Roche_1", "Block", mx, 9, mz, 17, 18, 15, 8, 25, 6, C.brule, "Basalt", { sh = true, col = true, cat = "Transition" })
	WR(transF, "Meteo_Roche_2", "Block", mx + 8, 6, mz - 6, 11, 12, 10, -10, 50, 10, C.gun2, "Basalt", { sh = true, col = true, cat = "Transition" })
	WR(transF, "Meteo_Roche_3", "Block", mx - 7, 5, mz + 7, 10, 10, 11, 12, 70, -9, C.brule, "Basalt", { sh = true, col = true, cat = "Transition" })
	WR(transF, "Meteo_Roche_4", "Wedge", mx + 1, 17.6, mz + 1, 9, 6, 9, 0, 40, 0, C.indigo2, "Basalt", { cat = "Transition" })
	for i = 1, 6 do
		local a = i * 1.05
		WR(transF, "Meteo_Braise" .. i, "Block", mx + math.cos(a) * 6.5, 7 + (i % 3) * 3, mz + math.sin(a) * 6.5, 3.4, 0.35, 3.4, R(-25, 25), math.deg(a), R(-25, 25), C.braise, "Neon", { cat = "Transition" })
	end
	for i = 1, 8 do                                   -- eclats brules sur la zone 4 (x 1436 a 1447), au-dela du trottoir
		local x, z = R(XT + 1, 1446), (i % 2 == 0 and 1 or -1) * R(70, 112)
		local gy = sol4(x, z)
		if gy then
			WR(transF, "Meteo_Eclat" .. i, "Block", x, gy + R(0.7, 1.6), z, R(2, 5), R(1.2, 3), R(2, 5), R(-20, 20), R(0, 90), R(-20, 20), (i % 3 == 0) and C.braise or C.brule, (i % 3 == 0) and "Neon" or "Basalt", { cat = "Transition" })
		end
	end
	CAT = "Sol"
end

-- ===================================================================================================================================================================
-- 3. CIEL EN PARTS : planete a anneaux, trou noir, etoile, asteroides, etoiles (jamais Lighting ni Sky)
-- ===================================================================================================================================================================
local cielF = fold("Ciel")
local function anneau(parent, nm, cx, cy, cz, r, n, lenR, thick, rx, rz, cols, mat)
	local base = CFrame.new(cx, cy, cz) * CFrame.Angles(rad(rx), 0, rad(rz))
	for i = 1, n do
		local a = (i / n) * math.pi * 2
		local cf = base * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, r)
		mk(parent, nm .. i, "Block", cf, Vector3.new(2 * math.pi * r / n * 1.04, thick, lenR), cols[(i % #cols) + 1], mat, { q = false })
	end
end
local function buildCiel()
	CAT = "Ciel"
	-- grande planete orange (nord), anneaux tilt ; reste entierement entre x 1478 et x 1908
	WBall(cielF, "Planete", 1693, 330, 740, 250, 250, 250, C.pla, "SmoothPlastic", { q = false })
	for i, dy in { -62, -22, 24, 66 } do               -- bandes : ellipsoides a plat poses sur la sphere (rayon 125), seul le milieu depasse
		local zb = 740 - math.sqrt(125 * 125 - dy * dy)
		WBall(cielF, "Planete_Bande" .. i, 1693 + R(-10, 10), 330 + dy, zb, 150 - math.abs(dy), 15, 14, (i % 2 == 0) and C.pla2 or "#F4A261", "SmoothPlastic", { q = false })
	end
	anneau(cielF, "Planete_Anneau", 1693, 330, 740, 205, 32, 38, 2.4, 70, 14, { "#E9B07A", "#B8693A", "#D99A5E" }, "SmoothPlastic")
	-- petite planete bleue (sud)
	WBall(cielF, "Planete_Bleue", 1560, 250, -680, 120, 120, 120, "#3E5FA8", "SmoothPlastic", { q = false })
	WBall(cielF, "Planete_Bleue_Lune", 1640, 330, -640, 26, 26, 26, C.lilas, "SmoothPlastic", { q = false })
	-- trou noir : disque noir, anneaux orange de 3 largeurs
	WBall(cielF, "TrouNoir", 1790, 220, -560, 56, 56, 56, C.noir, "SmoothPlastic", { q = false })
	anneau(cielF, "TrouNoir_Anneau1", 1790, 220, -560, 52, 22, 12, 1.4, 78, 8, { C.orange, "#FFB366" }, "Neon")
	anneau(cielF, "TrouNoir_Anneau2", 1790, 220, -560, 70, 26, 14, 1.4, 78, 8, { "#C65A1E", C.orange }, "Neon")
	anneau(cielF, "TrouNoir_Halo", 1790, 220, -560, 92, 28, 8, 1, 78, 8, { "#5B4A8A", "#7A5FB0" }, "Neon")
	-- etoile a quatre pointes (nord) : deux longues lames en croix, deux diagonales courtes, coeur
	local sx, sy, sz = 1510, 250, 560
	WB(cielF, "Etoile_H", sx - 45, sx + 45, sy - 3, sy + 3, sz - 3, sz + 3, C.ciel, "Neon", { q = false })
	WB(cielF, "Etoile_V_Haut", sx - 3, sx + 3, sy + 3, sy + 45, sz - 3, sz + 3, C.ciel, "Neon", { q = false })   -- branche verticale coupee en deux : elle ne traverse plus l'horizontale
	WB(cielF, "Etoile_V_Bas", sx - 3, sx + 3, sy - 45, sy - 3, sz - 3, sz + 3, C.ciel, "Neon", { q = false })
	WR(cielF, "Etoile_D1", "Block", sx, sy, sz, 54, 4, 4, 0, 0, 45, C.ciel, "Neon", { q = false })
	WR(cielF, "Etoile_D2", "Block", sx, sy, sz, 54, 4, 4, 0, 0, -45, C.ciel, "Neon", { q = false })
	WBall(cielF, "Etoile_Coeur", sx, sy, sz, 14, 14, 14, "#FFFFFF", "Neon", { q = false })
	-- asteroides proches (couche 6)
	local ast = { { 1600, 160, 420, 24 }, { 1760, 190, 480, 18 }, { 1880, 140, 400, 30 }, { 1520, 170, -430, 22 }, { 1700, 210, -470, 16 }, { 1850, 150, -400, 26 } }
	for i, a in ast do
		WR(cielF, "Asteroide_" .. i, "Block", a[1], a[2], a[3], a[4], a[4] * 0.7, a[4] * 0.85, R(0, 40), R(0, 90), R(0, 40), (i % 2 == 0) and C.indigo or C.lune3, "Basalt", { q = false, sh = false })
		WR(cielF, "Asteroide_Pointe_" .. i, "Wedge", a[1] + 2, a[2] + a[4] * 0.5, a[3], a[4] * 0.5, a[4] * 0.4, a[4] * 0.5, R(0, 40), R(0, 90), 0, C.lilas, "Basalt", { q = false })
	end
	-- etoiles : petits triangles Neon pales, derriere la skyline
	for i = 1, 70 do
		local s = (i % 2 == 0) and 1 or -1
		WR(cielF, "Etoile_" .. i, "Wedge", R(1456, 1930), R(130, 420), s * R(430, 780), R(1.6, 3.4), R(1.6, 3.4), 0.4, R(0, 360), R(0, 360), R(0, 360), (i % 5 == 0) and C.cyan or C.ciel, "Neon", { q = false })
	end
end

-- ===================================================================================================================================================================
-- 4. SKYLINE : rang proche, rang arriere de 80 a 120, domes et tours de cote
-- ===================================================================================================================================================================
local skyF = fold("Skyline")
local function moduleSky(nm, x, zf, sg, w, dpt, h, kind, colB, mat, collide)
	local g = fold(nm, skyF)
	local za, zb = sg * zf, sg * (zf + dpt)
	local zmin, zmax = math.min(za, zb), math.max(za, zb)
	local body = WB(g, "Corps", x - w / 2, x + w / 2, 0, h, zmin, zmax, colB, mat, { col = collide, sh = true, ov = true })
	local function devant(thick)                      -- tranche collee sur la face qui regarde la rue
		local a, b = sg * (zf - thick), sg * zf
		return math.min(a, b), math.max(a, b)
	end
	local zA, zB = devant(0.7)
	WB(g, "Bande", x - w / 2 + 1, x + w / 2 - 1, h * 0.6, h * 0.6 + 1.6, zA, zB, (kind % 2 == 0) and C.lime or C.cyan, "Neon", {})
	WB(g, "Bande2", x - w / 2 + 1, x + w / 2 - 1, h * 0.3, h * 0.3 + 0.8, zA, zB, C.gun2, "Metal", {})
	local nh = math.max(2, math.floor((w - 6) / 9))
	for i = 1, nh do
		local hx = x - w / 2 + 3 + (i - 0.5) * (w - 6) / nh
		WCylZ(g, "Hublot" .. i, hx, h * 0.45, sg * (zf - 0.2), 4, 0.9, (i + kind) % 3 == 0 and C.cyan or C.verre, (i + kind) % 3 == 0 and "Neon" or "Glass", {})
		WCylZ(g, "Hublot_Cadre" .. i, hx, h * 0.8, sg * (zf - 0.15), 4, 0.8, (i + kind) % 2 == 0 and C.lime or C.verre, (i + kind) % 2 == 0 and "Neon" or "Glass", {})
	end
	local zc = sg * (zf + dpt / 2)
	if kind == 1 then
		WBall(g, "Dome", x, h, zc, w * 0.75, w * 0.75, w * 0.75, C.cyan, "Glass", { tr = 0.4 })
		WCylV(g, "Dome_Socle", x, h + 0.4, zc, w * 0.78, 1.6, C.ag, "Metal", {})
	elseif kind == 2 then
		WB(g, "Antenne", x - 0.6, x + 0.6, h, h + h * 0.45, zc - 0.6, zc + 0.6, C.gun2, "Metal", {})
		WBall(g, "Antenne_Pointe", x, h + h * 0.45, zc, 3, 3, 3, C.corail, "Neon", {})
	elseif kind == 3 then
		WB(g, "Etage", x - w * 0.3, x + w * 0.3, h, h + h * 0.22, zc - dpt * 0.3, zc + dpt * 0.3, C.ag2, "Metal", { ov = true })
		WCylV(g, "Cuve", x + w * 0.1, h + h * 0.22 + 6, zc, w * 0.3, 12, C.orange, "Metal", {})
	else
		WCylV(g, "Disque", x, h + 7, zc, w * 1.05, 2.6, C.agD, "Metal", {})
		WB(g, "Pied", x - 2, x + 2, h, h + 6, zc - 2, zc + 2, C.gun, "Metal", {})
		WBall(g, "Disque_Dome", x, h + 8.2, zc, w * 0.4, w * 0.4, w * 0.4, C.cyan, "Glass", { tr = 0.3 })
	end
	return body
end
local function domeSky(nm, x, z, dia, sg)
	local g = fold(nm, skyF)
	WBall(g, "Dome", x, 0, z, dia, dia, dia, C.cyan, "Glass", { tr = 0.45, sh = false })
	WCylV(g, "Socle", x, 1, z, dia + 3, 2, C.ag, "Metal", { col = true })
	WBall(g, "Lampe", x, dia * 0.12, z, 6, 6, 6, C.lime, "Neon", {})
	WB(g, "Cote_Rib", x - 0.6, x + 0.6, 0, dia / 2, z - dia * 0.08, z + dia * 0.08, C.gun, "Metal", {})
end
local function buildSkyline()
	CAT = "Skyline"
	local mats = { "Metal", "Concrete", "Basalt", "Slate" }
	local cols = { C.ag2, C.gun, C.lilas, C.indigo2, C.agD, C.bleu }
	-- rang proche (z 138) : hors de l'emprise des magasins (x 1600 a 1790)
	local xsP = { 1472, 1520, 1572, 1815, 1866, 1914 }
	for i, x in xsP do
		for _, sg in { -1, 1 } do
			local k = i + (sg > 0 and 2 or 0)
			moduleSky(("Proche_%s_%d"):format(sg < 0 and "S" or "N", i), x, 140, sg, R(30, 38), R(26, 36), R(40, 62), k % 4 + 1, cols[(k + i) % #cols + 1], mats[k % #mats + 1], true)
		end
	end
	-- rang arriere (80 a 120) a 40 derriere le dos des magasins (z 281)
	for i = 0, 8 do
		local x = 1478 + i * 52
		for _, sg in { -1, 1 } do
			local k = i * 2 + (sg > 0 and 1 or 0)
			moduleSky(("Arriere_%s_%d"):format(sg < 0 and "S" or "N", i), x, 322 + (i % 3) * 10, sg, R(38, 52), R(34, 46), R(80, 120), k % 4 + 1, cols[k % #cols + 1], mats[(k + 1) % #mats + 1], false)
		end
	end
	-- rang de cote : domes (mi-hauteur) et tours d'energie
	local doms = { { 1500, 215, 56 }, { 1562, 200, 44 }, { 1850, 225, 60 }, { 1895, 205, 46 } }
	for i, d in doms do
		domeSky("Dome_N_" .. i, d[1], d[2], d[3], 1)
		domeSky("Dome_S_" .. i, d[1] + 12, -(d[2] + 10), d[3] * 0.9, -1)
	end
	for i, x in { 1540, 1880 } do
		for _, sg in { -1, 1 } do
			local g = fold(("Tour_%s_%d"):format(sg < 0 and "S" or "N", i), skyF)
			local zc = sg * 260
			WB(g, "Fut", x - 4, x + 4, 0, 78, zc - 4, zc + 4, C.gun, "Metal", { col = false })
			WCylV(g, "Anneau1", x, 52, zc, 17, 3, C.lime, "Neon", {})
			WCylV(g, "Anneau2", x, 66, zc, 13, 3, C.cyan, "Neon", {})
			WBall(g, "Tete", x, 84, zc, 12, 12, 12, C.corail, "Neon", {})
		end
	end
end

-- ===================================================================================================================================================================
-- 5. GRAPPES : A soucoupe ecrasee + plantes + epee plasma ; B tete d'alien + robot + pistolet ; C fusee ; D rover + cosmonaute (sol vide entre elles)
-- ===================================================================================================================================================================
local grapF = fold("Grappes")
local function plante(g, nm, x, z, h, bulbCol)
	local lean = R(-7, 7)
	WR(g, nm .. "_Tige", "Block", x, h / 2, z, 1.5, h, 1.5, 0, 0, lean, C.indigo2, "SmoothPlastic", {})
	WBall(g, nm .. "_Bulbe", x - math.sin(rad(lean)) * h * 0.5, h + 1.6, z, h * 0.62, h * 0.62, h * 0.62, bulbCol, "Neon", {})
	WR(g, nm .. "_Feuille1", "Wedge", x + 2.6, h * 0.35, z, 1, h * 0.55, 3.4, 0, 0, -18, C.lilas, "SmoothPlastic", {})
	WR(g, nm .. "_Feuille2", "Wedge", x - 2.6, h * 0.3, z, 1, h * 0.5, 3.4, 0, 180, 18, C.indigo, "SmoothPlastic", {})
end
local function grappeA()
	local g = fold("A_Soucoupe_Ecrasee", grapF)
	local x, z = 1565, 92
	local tilt = CFrame.Angles(rad(9), 0, rad(90))
	mk(g, "Coque", "Cylinder", CFrame.new(x, 6.5, z) * tilt, Vector3.new(7, 44, 44), C.ag, "Metal", { sh = true, col = true })
	mk(g, "Coque_Dessous", "Cylinder", CFrame.new(x, 3.2, z) * tilt, Vector3.new(4, 34, 34), C.agD, "Metal", {})
	mk(g, "Coque_Lisere", "Cylinder", CFrame.new(x, 6.9, z) * CFrame.Angles(rad(9), 0, rad(90)), Vector3.new(1.4, 45, 45), C.cyan, "Neon", {})
	WBall(g, "Dome", x + 1, 12.5, z, 20, 18, 20, C.cyan, "Glass", { tr = 0.3 })
	for i = 1, 6 do
		local a = i * 1.047
		WBall(g, "Lampe" .. i, x + math.cos(a) * 19.5, 6.3 + math.sin(a) * 1.6, z + math.sin(a) * 19.5, 2.6, 2.6, 2.6, (i % 2 == 0) and C.lime or C.orange, "Neon", {})
	end
	for i = 1, 3 do                                        -- sillon creuse derriere elle
		WB(g, "Sillon" .. i, x - 52 + i * 11, x - 41 + i * 11, 0.15, 0.31, z - 7 + i * 1.5, z + 6 + i * 1.5, C.crat, "Basalt", { ov = true })
	end
	for i = 1, 4 do
		WR(g, "Debris" .. i, "Block", x - 26 + i * 9, 1.2, z + (i % 2 == 0 and 14 or -13), R(3, 6), R(1.6, 3), R(3, 6), R(-15, 15), R(0, 90), R(-15, 15), (i % 2 == 0) and C.ag2 or C.agD, "Metal", {})
	end
	plante(g, "Plante1", x - 33, z + 14, 12, C.lime)
	plante(g, "Plante2", x + 32, z + 12, 9, C.corail)
	plante(g, "Plante3", x + 30, z - 16, 14, C.lime)
	-- epee plasma : poignee a facettes, garde en croissant, lame lime large (dessin a nous), plantee dans un rocher
	local sx, sz = 1614, 100
	WR(g, "Epee_Rocher", "Block", sx, 2.6, sz, 9, 5.2, 8, 4, 25, -3, C.indigo, "Granite", { col = true })
	WR(g, "Epee_Rocher2", "Block", sx + 4.5, 1.6, sz + 3, 6, 3.2, 5, -6, 60, 4, C.lilas, "Slate", {})
	local by = 5.2
	WCylV(g, "Epee_Poignee", sx, by + 4.5, sz, 1.5, 9, C.gun, "Metal", {})
	WBall(g, "Epee_Pommeau", sx, by - 0.3, sz, 2.4, 2.4, 2.4, C.ordecor, "Metal", {})
	for i = 1, 7 do                                        -- croissant : arc de 7 pieces, pointes vers le haut
		local th = (i - 4) * 24
		local ax, ay = 5.2 * math.sin(rad(th)), 5.2 * (1 - math.cos(rad(th)))
		WR(g, "Epee_Garde" .. i, "Block", sx + ax, by + 9.4 + ay, sz, 2.6, 1.3, 1.6, 0, 0, -th, C.ordecor, "Metal", {})
	end
	WB(g, "Epee_Lame", sx - 1.5, sx + 1.5, by + 10.6, by + 31, sz - 0.3, sz + 0.3, C.lime, "Neon", {})
	WR(g, "Epee_Pointe", "Wedge", sx, by + 33, sz, 0.6, 4.4, 3, 0, 0, 0, C.lime, "Neon", {})
end
local function grappeB()
	local g = fold("B_Alien_Robot_Pistolet", grapF)
	local x, z = 1830, -96
	WB(g, "Socle", x - 17, x + 17, 0, 3.2, z - 15, z + 15, C.lune2, "Concrete", { col = true, ov = true })
	WB(g, "Cou", x - 4.5, x + 4.5, 3.2, 10, z - 4.5, z + 4.5, C.gun, "Metal", { col = true })
	WBall(g, "Tete", x, 24, z, 30, 36, 26, C.vert, "SmoothPlastic", { col = true, sh = true })
	WR(g, "Tete_Arete1", "Wedge", x, 42, z, 4, 8, 14, 0, 0, 0, "#58B83C", "SmoothPlastic", {})
	for _, s in { -1, 1 } do
		WR(g, "Oeil" .. (s < 0 and "G" or "D"), "Ball", x + s * 7.6, 25.5, z + 11.6, 10, 16, 3.6, 0, 0, -s * 28, C.noir, "Glass", {})
		WBall(g, "Oeil_Reflet" .. (s < 0 and "G" or "D"), x + s * 6, 29, z + 13.1, 1.8, 1.8, 1, C.cyan, "Neon", {})
	end
	WB(g, "Bouche", x - 3, x + 3, 13.6, 14.4, z + 12, z + 13, C.gun2, "SmoothPlastic", {})
	-- robot
	local rx, rz = 1862, -80
	WB(g, "Robot_JambeG", rx - 3.4, rx - 0.8, 0.2, 5.5, rz - 1.6, rz + 1.6, C.gun, "Metal", {})
	WB(g, "Robot_JambeD", rx + 0.8, rx + 3.4, 0.2, 5.5, rz - 1.6, rz + 1.6, C.gun, "Metal", {})
	WB(g, "Robot_Torse", rx - 4.6, rx + 4.6, 5.5, 12.5, rz - 3.2, rz + 3.2, C.ag, "Metal", { col = true })
	WB(g, "Robot_Panneau", rx - 2, rx + 2, 8, 10.2, rz + 3.2, rz + 3.5, C.cyan, "Neon", {})
	WB(g, "Robot_Tete", rx - 3.2, rx + 3.2, 12.5, 17.5, rz - 2.6, rz + 2.6, C.ag2, "Metal", {})
	WB(g, "Robot_Visiere", rx - 2.4, rx + 2.4, 14.4, 15.8, rz + 2.6, rz + 2.9, C.cyan, "Neon", {})
	WB(g, "Robot_Antenne", rx - 0.3, rx + 0.3, 17.5, 21, rz - 0.3, rz + 0.3, C.gun2, "Metal", {})
	WBall(g, "Robot_Antenne_Bout", rx, 21.4, rz, 1.6, 1.6, 1.6, C.corail, "Neon", {})
	WB(g, "Robot_BrasG", rx - 7, rx - 4.6, 6.5, 12, rz - 1, rz + 1, C.gun, "Metal", {})
	WB(g, "Robot_BrasD", rx + 4.6, rx + 7, 6.5, 12, rz - 1, rz + 1, C.gun, "Metal", {})
	-- pistolet laser dessine par nous (canon fin, boitier, ailette orange), pose sur un rocher
	local px, pz = 1796, -84
	WR(g, "Pistolet_Rocher", "Block", px, 2.2, pz, 11, 4.4, 8, 3, 30, 0, C.lilas, "Slate", { col = true })
	local py = 6.6
	WB(g, "Pistolet_Canon", px - 7, px - 2.6, py + 0.4, py + 2.4, pz - 0.9, pz + 0.9, C.ag, "Metal", {})   -- le canon s'arrete au boitier (la partie cachee dedans est retiree)
	WB(g, "Pistolet_Canon_Cul", px + 2.6, px + 4, py + 0.4, py + 2.4, pz - 0.9, pz + 0.9, C.ag, "Metal", {})
	WB(g, "Pistolet_Boitier", px - 2.6, px + 2.6, py - 0.8, py + 3.2, pz - 1.6, pz + 1.6, C.corail, "SmoothPlastic", {})
	WR(g, "Pistolet_Crosse", "Block", px - 1.6, py - 2.8, pz, 2, 4, 2.4, 0, 0, 14, C.gun, "SmoothPlastic", {})
	WR(g, "Pistolet_Ailette", "Wedge", px + 0.5, py + 4.4, pz, 0.8, 2.6, 5, 0, 0, 0, C.orange, "SmoothPlastic", {})
	WBall(g, "Pistolet_Bouche", px - 7.6, py + 1.4, pz, 2, 2, 2, C.lime, "Neon", {})
	for i = 1, 3 do WCylX(g, "Pistolet_Bobine" .. i, px - 4.4 + i * 2.6, py + 1.4, pz, 2.6, 0.5, C.cyan, "Neon", {}) end
end
local function grappeC()
	local g = fold("C_Fusee", grapF)
	local x, z = 1850, 94
	WB(g, "Pas_de_tir", x - 21, x + 21, 0, 1.5, z - 21, z + 21, C.lune3, "Concrete", { col = true, ov = true })
	WB(g, "Pas_Lisere_N", x - 20, x + 20, 1.5, 1.6, z - 20.2, z - 19.4, C.orange, "Neon", { ov = true })
	WB(g, "Pas_Lisere_S", x - 20, x + 20, 1.5, 1.6, z + 19.4, z + 20.2, C.orange, "Neon", { ov = true })
	local y = 1.5
	local function seg(nm, dia, h, col, mat)
		WCylV(g, nm, x, y + h / 2, z, dia, h, col, mat or "Metal", { col = true, sh = true })
		y += h
	end
	seg("Tuyere", 9, 8, C.gun2); seg("Corps1", 16, 28, C.ag); seg("Bande1", 16.6, 4, C.orange, "SmoothPlastic"); seg("Corps2", 16, 26, C.ag2)
	seg("Bande2", 16.6, 3, C.corail, "SmoothPlastic"); seg("Nez1", 14, 8, C.ag); seg("Nez2", 10.5, 7, C.ag2); seg("Nez3", 7, 6, C.ag)
	WBall(g, "Pointe", x, y + 2, z, 5.6, 5.6, 5.6, C.corail, "Neon", {})
	for i = 1, 2 do
		WCylZ(g, "Hublot_Cadre" .. i, x, 46 + i * 7, z - 7.9, 5.4, 0.8, C.gun, "Metal", {})
		WCylZ(g, "Hublot" .. i, x, 46 + i * 7, z - 8.2, 4, 0.8, C.cyan, "Glass", {})
	end
	for k, s in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
		local cx, cz = x + s[1] * 11.5, z + s[2] * 11.5
		if s[1] ~= 0 then WR(g, "Aileron" .. k, "Block", cx, 12, cz, 7, 15, 1.6, 0, 0, -s[1] * 18, C.corail, "SmoothPlastic", { sh = true })
		else WR(g, "Aileron" .. k, "Block", cx, 12, cz, 1.6, 15, 7, s[2] * 18, 0, 0, C.corail, "SmoothPlastic", { sh = true }) end
	end
	-- tour de lancement : 4 montants, 5 planchers, passerelle, balise
	local tx, tz = x + 26, z
	for _, a in { { -5, -4 }, { 5, -4 }, { -5, 4 }, { 5, 4 } } do WB(g, "Tour_Montant", tx + a[1] - 1, tx + a[1] + 1, 1.5, 73.85, tz + a[2] - 1, tz + a[2] + 1, C.gun, "Metal", { col = true }) end
	for i = 1, 5 do WB(g, "Tour_Plancher" .. i, tx - 7, tx + 7, 8 + i * 13, 9 + i * 13, tz - 5.5, tz + 5.5, C.agD, "DiamondPlate", {}) end
	WB(g, "Tour_Passerelle", x + 8, tx - 7, 66, 67.5, tz - 1.6, tz + 1.6, C.ag2, "DiamondPlate", {})
	WBall(g, "Tour_Balise", tx, 77, tz, 4, 4, 4, C.corail, "Neon", {})
end
local function grappeD()
	local g = fold("D_Rover_Cosmonaute", grapF)
	local x, z = 1530, -92
	WB(g, "Rover_Chassis", x - 10, x + 10, 3.4, 4.8, z - 4.6, z + 4.6, C.gun, "Metal", { col = true })
	WB(g, "Rover_Caisse", x - 8, x + 7, 4.8, 8.6, z - 3.8, z + 3.8, C.ag, "Metal", { col = true, sh = true })
	WB(g, "Rover_Lisere", x - 8, x + 7, 6.3, 6.9, z - 3.9, z - 3.8, C.orange, "Neon", {})
	for i, wx in { -7.5, 0, 7.5 } do
		for _, s in { -1, 1 } do
			WCylZ(g, ("Rover_Roue%d%s"):format(i, s < 0 and "S" or "N"), x + wx, 2.7, z + s * 6.4, 5.4, 2, C.gun2, "SmoothPlastic", {})
			WCylZ(g, ("Rover_Moyeu%d%s"):format(i, s < 0 and "S" or "N"), x + wx, 2.7, z + s * 7.5, 2.4, 0.3, C.lime, "Neon", {})
		end
	end
	WB(g, "Rover_Mat", x + 5.6, x + 6.8, 8.6, 15.4, z - 0.6, z + 0.6, C.gun2, "Metal", {})
	WB(g, "Rover_Camera", x + 4.6, x + 8, 15.4, 17.4, z - 1.4, z + 1.4, C.ag2, "Metal", {})
	WB(g, "Rover_Objectif", x + 8, x + 8.4, 15.9, 16.9, z - 0.6, z + 0.6, C.cyan, "Neon", {})
	WCylV(g, "Rover_Parabole", x - 5, 11.6, z + 1.8, 5.6, 0.5, C.ag, "Metal", {})
	WR(g, "Rover_Panneau", "Block", x - 3.5, 10.2, z - 1.6, 12, 0.35, 7, 0, 0, 12, C.panneau, "Glass", {})
	WR(g, "Rover_Bras", "Block", x - 11.6, 5.2, z - 2, 5, 0.9, 0.9, 0, 0, -28, C.agD, "Metal", {})
	-- cosmonaute (combinaison gris-lilas, pastille orange, visiere sombre, drapeau lime)
	local cx, cz = 1568, -86
	WB(g, "Cosmo_JambeG", cx - 2.6, cx - 0.3, 1.4, 5.4, cz - 1.5, cz + 1.5, C.suit, "SmoothPlastic", {})
	WB(g, "Cosmo_JambeD", cx + 0.3, cx + 2.6, 1.4, 5.4, cz - 1.5, cz + 1.5, C.suit, "SmoothPlastic", {})
	WB(g, "Cosmo_BotteG", cx - 2.8, cx - 0.2, 0.2, 1.4, cz - 1.9, cz + 2.1, C.gun, "SmoothPlastic", {})
	WB(g, "Cosmo_BotteD", cx + 0.2, cx + 2.8, 0.2, 1.4, cz - 1.9, cz + 2.1, C.gun, "SmoothPlastic", {})
	WB(g, "Cosmo_Torse", cx - 3.4, cx + 3.4, 5.4, 11.8, cz - 2.2, cz + 2.2, C.suit, "SmoothPlastic", { col = true })
	WB(g, "Cosmo_Pastille", cx - 1.6, cx + 1.6, 8.4, 10.4, cz + 2.2, cz + 2.4, C.orange, "SmoothPlastic", {})
	WB(g, "Cosmo_Sac", cx - 2.8, cx + 2.8, 6, 11.4, cz - 4.2, cz - 2.2, C.ag2, "Metal", {})
	WB(g, "Cosmo_BrasG", cx - 5.4, cx - 3.4, 6.4, 11.4, cz - 1.1, cz + 1.1, C.suit, "SmoothPlastic", {})
	WB(g, "Cosmo_BrasD", cx + 3.4, cx + 5.4, 6.4, 11.4, cz - 1.1, cz + 1.1, C.suit, "SmoothPlastic", {})
	WBall(g, "Cosmo_Casque", cx, 14.6, cz, 6.8, 6.8, 6.8, C.suit, "SmoothPlastic", {})
	WBall(g, "Cosmo_Visiere", cx, 14.6, cz + 2, 5, 3.8, 2.6, C.noir, "Glass", {})
	WB(g, "Cosmo_Hampe", cx + 8, cx + 8.4, 0.2, 16, cz - 0.2, cz + 0.2, C.gun, "Metal", {})
	WB(g, "Cosmo_Drapeau", cx + 8.4, cx + 14, 12, 16, cz - 0.1, cz + 0.1, C.lime, "Neon", {})
end

-- ===================================================================================================================================================================
-- 6. MAGASINS : contrat commun (core), puis facade et toit propres a chaque theme
-- ===================================================================================================================================================================
local STORES = {
	{ key = "UfoMart", name = "STORE_Z5_UfoMart", sg = 1, W = 80, pal = { m1 = C.ag, m2 = C.agD, dk = C.nuit, ac = C.cyan, ac2 = C.lime, mat1 = "Metal", door = "#7FA8A0", slat = "#B9B6B0",
		wall = C.bleu, floor = C.lune3, line = C.cyan, top = C.nuit } },
	{ key = "Lab51", name = "STORE_Z5_Lab51", sg = -1, W = 70, pal = { m1 = C.gun, m2 = "#4A5068", dk = C.gun2, ac = C.lime, ac2 = C.cyan, mat1 = "Metal", door = "#2F5D3A", slat = "#6F7688",
		wall = "#2F3B3A", floor = "#5A5E6B", line = C.lime, top = C.gun2 } },
}
local PEDESTALS = {}          -- empreintes (u0,u1,d0,d1) par magasin, pour le controle des allees

local function core(st)
	local sg, pal = st.sg, st.pal
	local m = Instance.new("Model"); m.Name = st.name; m.Parent = root
	st.model = m
	local fac, roof, int, col = fold("Facade", m), fold("Roof", m), fold("Interieur", m), fold("Collision_Coque", m)
	st.fac, st.roof, st.int = fac, roof, int
	local W = st.W
	local d1, dEnd = 1.125, 158.625
	-- mur de facade autour de la vitre et de la porte (epaisseur 1,5 : d de -0,375 a 1,125)
	CAT = st.key .. " dehors"
	local function F(nm, u0, u1, y0, y1) return SB(st, fac, nm, u0, u1, y0, y1, PLAN, d1, pal.m1, pal.mat1, { sh = true }) end
	F("Mur_JambeG", -58.25, -38.485, 0, 35.037)
	F("Mur_JambeD_1", 38.485, 44.5, 0, 35.037)
	F("Mur_JambeD_2", 53.5, 58.25, 0, 35.037)
	F("Mur_Linteau_Porte", 44.5, 53.5, 14.4, 35.037)
	F("Mur_Appui", -38.485, 38.485, 0, 1.037)
	F("Mur_Haut", -58.25, 58.25, 35.037, 70)
	-- masses de flanc (hors salle) et masse de toit au-dessus du plafond
	for _, s in { -1, 1 } do
		SB(st, fac, "Masse_Flanc_" .. (s < 0 and "G" or "D") .. "_Bas", s < 0 and -W or 58.25, s < 0 and -58.25 or W, 0, 35.037, PLAN, 160.625, pal.m2, "Concrete", { sh = true, ov = true })
		SB(st, fac, "Masse_Flanc_" .. (s < 0 and "G" or "D") .. "_Haut", s < 0 and -W or 58.25, s < 0 and -58.25 or W, 35.037, 70, PLAN, 160.625, pal.m1, pal.mat1, { sh = true, ov = true })
	end
	SB(st, fac, "Masse_Toit", -58.25, 58.25, 25.85, 70, d1, 160.625, pal.top, "Concrete", { ov = true })
	SB(st, roof, "Toit_Dalle", -W, W, 70, 71, PLAN, 160.625, pal.m2, "DiamondPlate", { ov = true })
	for _, p in { { "Av", PLAN, 1.8, -W, W }, { "Ar", 158.8, 160.625, -W, W } } do
		SB(st, roof, "Toit_Garde_" .. p[1], p[4], p[5], 71, 73, p[2], p[3], pal.m1, pal.mat1, {})
	end
	for _, s in { -1, 1 } do SB(st, roof, "Toit_Garde_" .. (s < 0 and "G" or "D"), s < 0 and -W or W - 1.8, s < 0 and -W + 1.8 or W, 71, 73, 1.8, 158.8, pal.m1, pal.mat1, {}) end
	-- corniche et soubassement (hors du volume devant la vitre : u > 39,9, y > 35,04)
	for _, s in { -1, 1 } do
		SB(st, fac, "Corniche_" .. (s < 0 and "G" or "D"), s < 0 and -W + 0.03 or 40.3, s < 0 and -40.3 or W - 0.03, 35.2, 36.7, -1.7, PLAN + 0.03, pal.dk, "Metal", {})
		SB(st, fac, "Plinthe_" .. (s < 0 and "G" or "D"), s < 0 and -(W - 3.5) or 58.25, s < 0 and -58.25 or (W - 3.5), 0, 1.6, -1.3, PLAN, pal.dk, "Metal", {})
	end
	-- cadre de vitre fin (0,3 devant le verre) : feuillure
	SB(st, fac, "Cadre_G", -40.1, -38.485, 0.9, 36.4, -0.675, PLAN, pal.ac, "Neon", {})
	SB(st, fac, "Cadre_D", 38.485, 40.1, 0.9, 36.4, -0.675, PLAN, pal.ac, "Neon", {})
	SB(st, fac, "Cadre_Haut", -38.485, 38.485, 35.037, 36.4, -0.675, PLAN, pal.ac, "Neon", {})
	SB(st, fac, "Cadre_Bas", -38.485, 38.485, 0.9, 1.03, -0.675, PLAN, pal.ac, "Neon", {})
	-- hublots a cadre sur les flancs et le mur du haut (hors volume de vitre et hors zone du rideau ouvert)
	local hub = { { -55, 52 }, { -46, 52 }, { 46, 52 }, { 55, 52 }, { 49, 25 }, { -49, 25 } }
	for _, s in { -1, 1 } do
		for k, uu in { 62, 70 } do
			if uu + 3 < W then
				table.insert(hub, { s * uu, 52 }); table.insert(hub, { s * uu, 26 }); table.insert(hub, { s * uu, 10 })
			end
		end
	end
	for i, h in hub do
		SCylD(st, fac, "Hublot_Cadre" .. i, h[1], h[2], PLAN - 0.1, 6.6, 0.7, pal.dk, "Metal", {})
		SCylD(st, fac, "Hublot" .. i, h[1], h[2], PLAN - 0.35, 4.8, 0.7, i % 3 == 0 and pal.ac or C.verre, i % 3 == 0 and "Neon" or "Glass", {})
	end
	-- coque interieure (la salle exacte : 112,5 x 157,5 x 23,4)
	CAT = st.key .. " dedans"
	SB(st, int, "Plafond_Dalle", -56.25, 56.25, 23.85, 25.85, d1, dEnd, pal.wall, "Concrete", {})
	for _, s in { -1, 1 } do
		SB(st, int, "Mur_Flanc_" .. (s < 0 and "G" or "D"), s < 0 and -58.25 or 56.25, s < 0 and -56.25 or 58.25, 0, 25.85, d1, 160.625, pal.wall, "Concrete", { ov = true })
		SB(st, int, "Ligne_Flanc_" .. (s < 0 and "G" or "D"), s < 0 and -56.25 or 56.05, s < 0 and -56.05 or 56.25, 11.8, 12.3, 34, 152, pal.line, "Neon", {})
	end
	SB(st, int, "Mur_Fond", -56.25, 56.25, 0, 25.85, dEnd, 160.625, pal.wall, "Concrete", { ov = true })
	SB(st, int, "Ligne_Fond", -50, 50, 11.8, 12.3, dEnd - 0.2, dEnd, pal.line, "Neon", {})
	for i = 1, 3 do SB(st, int, "Ligne_Sol" .. i, -36 + i * 18 - 0.25, -36 + i * 18 + 0.25, 0.45, 0.5, 30, 150, pal.line, "Neon", {}) end
	-- contrat ------------------------------------------------------------------------------------------------------------------------------------------------------
	CAT = st.key .. " contrat"
	local function cp(nm, u, y, d, su, sy, sd, color, mat, o) local p = mk(m, nm, "Block", CFrame.new(LP(st, u, y, d)), Vector3.new(su, sy, sd), color, mat, o); return p end
	local win = cp("Window", 0, 18.037, 0, 76.97, 34, 0.9, "#BFE6FF", "Glass", { col = true, tr = 0.55 })
	cp("Bounds", 0, 12.15, 79.875, 112.5, 23.4, 157.5, "#808080", "SmoothPlastic", { tr = 1, q = false })
	local floor = cp("Floor", 0, -0.225, 79.875, 112.5, 1.35, 157.5, pal.floor, "Slate", { col = true })
	cp("SignPart", 0, 50, -0.825, 82.97, 12, 0.9, "#808080", "SmoothPlastic", { tr = 1, q = false })
	local door = cp("Door", 49, 7.2, -0.775, 9, 14.4, 0.8, pal.door, "Metal", { col = true })
	for _, e in { { "Porte_Cadre_G", 44.1, 44.5 }, { "Porte_Cadre_D", 53.5, 53.9 } } do
		SB(st, fac, e[1], e[2], e[3], 0, 14.4, -1.2, PLAN, pal.ac2, "Neon", {})   -- montants jusqu'a 14,4 : ils ne recouvrent plus le cadre du haut
	end
	SB(st, fac, "Porte_Cadre_Haut", 44.1, 53.9, 14.4, 14.8, -1.2, PLAN, pal.ac2, "Neon", {})
	-- (pas d'auvent : il arretait des rayons de la rue vers la vitre)
	-- eclats de la vitre pre-fracturee : 8 x 5 = 40 pieces transparentes dans le plan du verre
	local wf = Instance.new("Model"); wf.Name = "WindowFractured"
	local k = 0
	for r = 0, 4 do
		for c = 0, 7 do
			k += 1
			local w, h = 76.97 / 8, 34 / 5
			local s = mk(wf, ("Shard_%02d"):format(k), "Block", CFrame.new(LP(st, -38.485 + (c + 0.5) * w, 1.037 + (r + 0.5) * h, 0)), Vector3.new(w - 0.05, h - 0.05, 0.9), "#BFE6FF", "Glass", { tr = 1, q = false })
		end
	end
	wf.Parent = m
	wf.WorldPivot = CFrame.new(LP(st, 0, 1.037, 0))
	-- rideau : Model visible, 10 lattes en position OUVERTE (au-dessus de la vitre : y 35,04 a 69,04), il descend de 34 pour fermer
	local sh = Instance.new("Model"); sh.Name = "Shutter"
	for i = 1, 10 do
		mk(sh, "Latte_" .. ("%02d"):format(i), "Block", CFrame.new(LP(st, 0, 35.037 + 1.7 + (i - 1) * 3.4, -0.875)), Vector3.new(76.97, 3.3, 0.3), (i % 2 == 0) and pal.slat or hexOf(lerpC(pal.slat, "#000000", 0.12)), "Metal", { q = false })
	end
	mk(sh, "Poignee", "Block", CFrame.new(LP(st, 0, 35.037 + 0.5, -1.1)), Vector3.new(8, 0.7, 0.5), pal.ac2, "Neon", { q = false })
	sh.Parent = m
	sh.WorldPivot = CFrame.new(LP(st, 0, 35.037, -0.875))
	-- reperes du code (Attachments) : emplacements, vigile, panneau
	local function att(parent, nm, u, y, d) local a = Instance.new("Attachment"); a.Name = nm; a.Parent = parent; a.WorldCFrame = CFrame.new(LP(st, u, y, d)); a.Visible = false; return a end
	local slots = {}
	local U1, U2 = { -30, -15, 0, 15, 30 }, { -22.5, -7.5, 7.5, 22.5, 37.5 }
	for i = 1, 5 do slots[i] = { u = U1[i], y = 0.45 + 2.2, d = 8.625 } end
	for i = 1, 5 do slots[5 + i] = { u = U2[i], y = 0.45 + 3.05, d = 21.625 } end
	for i, s in slots do att(floor, ("ShelfSlot_%02d"):format(i), s.u, s.y, s.d) end
	st.slots = slots
	att(floor, "GuardSpawn", 49, 1.3, 14.625)
	att(m.SignPart, "InfoPoint", 0, 61, -4.375)
	att(floor, "ReqSignPoint", -54, 3, -10.375)
	-- collisions invisibles (zone4_13) : flancs, fond, dalle de plafond, facade en pieces ; masses de flanc au-dela de la salle
	local function box(nm, u0, u1, y0, y1, d0, d1)
		local a, b = ZW + d0, ZW + d1
		if sg < 0 then a, b = -b, -a end
		local p = Instance.new("Part"); p.Name = nm; p.Anchored = true; p.Size = Vector3.new(u1 - u0, y1 - y0, b - a); p.CFrame = CFrame.new(XC + (u0 + u1) / 2, (y0 + y1) / 2, (a + b) / 2)
		p.Transparency = 1; p.CanCollide = true; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false; p.Parent = col
	end
	local E, HAUT = 2, 26
	box("Mur_Flanc_G", -58.25, -56.25, 0, HAUT, d1, dEnd + E); box("Mur_Flanc_D", 56.25, 58.25, 0, HAUT, d1, dEnd + E)
	box("Mur_Fond", -58.25, 58.25, 0, HAUT, dEnd, dEnd + E); box("Mur_Dalle_Plafond", -58.25, 58.25, 23.85, HAUT, d1, dEnd + E)
	box("Mur_Facade_G", -58.25, -38.485, 0, HAUT, PLAN, d1); box("Mur_Facade_D", 38.485, 58.25, 0, HAUT, PLAN, d1); box("Mur_Facade_Appui", -38.485, 38.485, 0, 1.037, PLAN, d1)
	box("Masse_G", -W, -58.25, 0, 30, PLAN, 160.625); box("Masse_D", 58.25, W, 0, 30, PLAN, 160.625)
	-- lumiere de salle (1 par magasin) : pas d'ombre, portee 60
	local lp = mk(int, "Lumiere_Salle", "Block", CFrame.new(LP(st, 0, 22.4, 78)), Vector3.new(1, 1, 1), "#808080", "SmoothPlastic", { tr = 1, q = false })
	local pl = Instance.new("PointLight"); pl.Color = Color3.fromHex(st.key == "UfoMart" and "#BFD6FF" or "#D4FFB0"); pl.Range = 60; pl.Brightness = 0.9; pl.Shadows = false; pl.Parent = lp
	-- 10 presentoirs : dessus EXACTEMENT a la hauteur du ShelfSlot, allees de 5 studs
	CAT = st.key .. " dedans"
	PEDESTALS[st.key] = {}
	for i, s in slots do
		local T = s.y
		if st.key == "UfoMart" then
			SCylV(st, int, "Presentoir_Pied" .. i, s.u, (0.45 + T - 0.5) / 2, s.d, 4.4, T - 0.95, pal.m2, "Metal", {})
			SCylV(st, int, "Presentoir_Anneau" .. i, s.u, T - 0.55, s.d, 6.4, 0.35, pal.ac, "Neon", {})
			SCylV(st, int, "Presentoir_Plateau" .. i, s.u, T - 0.2, s.d, 7, 0.4, pal.m1, "Metal", {})
			table.insert(PEDESTALS[st.key], { s.u - 3.5, s.u + 3.5, s.d - 3.5, s.d + 3.5, T })
		else
			SB(st, int, "Presentoir_Base" .. i, s.u - 2.8, s.u + 2.8, 0.45, T - 0.35, s.d - 2.1, s.d + 2.1, pal.m2, "Metal", {})
			SB(st, int, "Presentoir_Plateau" .. i, s.u - 3.5, s.u + 3.5, T - 0.35, T, s.d - 2.4, s.d + 2.4, pal.m1, "Slate", {})
			SB(st, int, "Presentoir_Lisere" .. i, s.u - 2.5, s.u + 2.5, T - 0.28, T - 0.1, s.d - 2.55, s.d - 2.4, pal.ac, "Neon", {})
			table.insert(PEDESTALS[st.key], { s.u - 3.5, s.u + 3.5, s.d - 2.4, s.d + 2.4, T })
		end
	end
	Tags:AddTag(m, "NPCStore")
	m:SetAttribute("Zone", ZONE)
	m:SetAttribute("Map022Z5", true)
	m.WorldPivot = CFrame.new(XC, 0, sg * (ZW + 79.875))
	return m
end

local function facadeUfo(st)
	local fac, roof = st.fac, st.roof
	CAT = "UfoMart dehors"
	-- flancs : joints de panneaux, ailerons, liseres cyan (reliefs <= 2,5 devant le plan)
	for _, s in { -1, 1 } do
		local nm = s < 0 and "G" or "D"
		local u0, u1 = s < 0 and -76.5 or 58.25, s < 0 and -58.25 or 76.5
		for i, y in { 17, 35.5, 44 } do SB(st, fac, ("Joint_%s_%d"):format(nm, i), u0, u1, y, y + 0.5, -0.9, PLAN, "#8A9A92", "Metal", {}) end
		SB(st, fac, "Aileron_" .. nm, s < 0 and -80 or 76.5, s < 0 and -76.5 or 80, 0, 70, -2.4, PLAN, C.agD, "Metal", {})
		SB(st, fac, "Lisere_" .. nm, u0, u1, 62, 63, -1.1, PLAN, C.cyan, "Neon", {})
	end
	-- icone de soucoupe sur les murs du haut (|u| 46 a 56) : symbole, pas de lettre
	for _, s in { -1, 1 } do
		SCylD(st, fac, "Icone_Disque" .. (s < 0 and "G" or "D"), s * 51, 63.2, PLAN - 0.25, 11, 0.5, C.cyan, "Neon", {})
		SBall(st, fac, "Icone_Dome" .. (s < 0 and "G" or "D"), s * 51, 64.6, PLAN - 0.35, 5, 3.4, 1.4, C.ag, "Metal", {})
	end
	-- soucoupe sur le toit : coque, dessous sombre, liseré, dome, 8 lampes, 4 piliers
	CAT = "UfoMart dehors"
	local cu, cy, cd = 0, 84, 70
	for _, p in { { -30, -30 }, { 30, -30 }, { -30, 30 }, { 30, 30 } } do SB(st, roof, "Pilier", cu + p[1] - 3, cu + p[1] + 3, 71, 78.5, cd + p[2] - 3, cd + p[2] + 3, C.gun, "Metal", { col = true }) end
	SCylV(st, roof, "Soucoupe_Dessous", cu, 78.6, cd, 70, 3, C.nuit, "Metal", {})
	SCylV(st, roof, "Soucoupe_Coque_Bas", cu, 81.6, cd, 150, 3.6, C.agD, "Metal", { sh = true })
	SCylV(st, roof, "Soucoupe_Lisere", cu, 83.9, cd, 152, 1.2, C.cyan, "Neon", {})
	SCylV(st, roof, "Soucoupe_Coque_Haut", cu, 87, cd, 132, 5, C.ag, "Metal", { sh = true })
	SCylV(st, roof, "Soucoupe_Socle_Dome", cu, 90.4, cd, 56, 2, C.ag, "Metal", {})
	SBall(st, roof, "Soucoupe_Dome", cu, 90, cd, 50, 26, 50, C.cyan, "Glass", { tr = 0.35 })
	local lampe = SBall(st, roof, "Soucoupe_Coeur", cu, 94, cd, 9, 9, 9, C.lime, "Neon", {})
	local pl = Instance.new("PointLight"); pl.Color = Color3.fromHex(C.cyan); pl.Range = 70; pl.Brightness = 0.8; pl.Shadows = false; pl.Parent = lampe
	for i = 1, 8 do
		local a = (i - 1) * math.pi / 4
		SBall(st, roof, "Soucoupe_Lampe" .. i, cu + math.cos(a) * 69, 84, cd + math.sin(a) * 69, 5.4, 5.4, 5.4, (i % 2 == 0) and C.lime or C.orange, "Neon", {})
	end
end

local function facadeLab(st)
	local fac, roof = st.fac, st.roof
	CAT = "Lab51 dehors"
	for _, s in { -1, 1 } do
		local nm = s < 0 and "G" or "D"
		local u0, u1 = s < 0 and -66.5 or 58.25, s < 0 and -58.25 or 66.5
		for i, y in { 17, 35.5, 44 } do SB(st, fac, ("Joint_%s_%d"):format(nm, i), u0, u1, y, y + 0.5, -0.9, PLAN, C.lime, "Neon", {}) end
		SB(st, fac, "Aileron_" .. nm, s < 0 and -70 or 66.5, s < 0 and -66.5 or 70, 0, 70, -2.4, PLAN, "#4A5068", "Metal", {})
		for i = 1, 3 do SB(st, fac, ("Event_%s_%d"):format(nm, i), s * 61 - 3, s * 61 + 3, 56.5 + i * 3.5, 58.3 + i * 3.5, -0.7, PLAN, C.gun2, "Metal", {}) end
	end
	-- toit : cuves, parabole, panneaux solaires, antennes, et le tube a alien (le symbole de l'enseigne)
	for i, uu in { -52, -34, 40 } do
		SCylV(st, roof, "Cuve" .. i, uu, 84, 120, 14, 26, C.ag2, "Metal", { col = true })
		SCylV(st, roof, "Cuve_Bande" .. i, uu, 88, 120, 14.6, 3, C.orange, "SmoothPlastic", {})
		SCylV(st, roof, "Cuve_Couvercle" .. i, uu, 97.3, 120, 12, 1.6, C.gun, "Metal", {})
	end
	SB(st, roof, "Parabole_Pied", -34, -26, 71, 86, 60, 68, C.gun, "Metal", { col = true })
	mk(roof, "Parabole_Coupelle", "Cylinder", CFrame.new(LP(st, -30, 94, 64)) * CFrame.Angles(rad(-35 * st.sg), 0, rad(90)), Vector3.new(3.4, 56, 56), C.ag, "Metal", { sh = true })
	mk(roof, "Parabole_Bord", "Cylinder", CFrame.new(LP(st, -30, 94, 64)) * CFrame.Angles(rad(-35 * st.sg), 0, rad(90)), Vector3.new(1, 58, 58), C.lime, "Neon", {})
	SBall(st, roof, "Parabole_Foyer", -30, 105, 55, 3.4, 3.4, 3.4, C.corail, "Neon", {})
	for i = 1, 2 do
		SR(st, roof, "Panneau_Solaire" .. i, "Block", 30 + i * 14, 76, 40, 16, 0.5, 22, 22, 0, 0, C.panneau, "Glass", {})
		SB(st, roof, "Panneau_Pied" .. i, 30 + i * 14 - 1, 30 + i * 14 + 1, 71, 75, 38, 42, C.gun, "Metal", {})
	end
	for i, uu in { -62, 62 } do
		SB(st, roof, "Antenne" .. i, uu - 0.6, uu + 0.6, 71, 110, 130 - 0.6, 130 + 0.6, C.gun2, "Metal", {})
		SBall(st, roof, "Antenne_Pointe" .. i, uu, 111, 130, 3, 3, 3, C.corail, "Neon", {})
	end
	-- tube a extraterrestre (centre, devant : au-dessus de y 71, rien devant la vitre)
	local tu, td = 0, 14
	SCylV(st, roof, "Tube_Base", tu, 73, td, 34, 4, C.gun, "Metal", { col = true })
	SCylV(st, roof, "Tube_Verre", tu, 97, td, 28, 44, "#B9F58A", "Glass", { tr = 0.55, sh = false })
	SCylV(st, roof, "Tube_Liquide", tu, 95, td, 24, 40, C.lime, "Neon", { tr = 0.6 })
	SCylV(st, roof, "Tube_Couvercle", tu, 120.5, td, 32, 4, C.gun, "Metal", {})
	SCylV(st, roof, "Tube_Anneau_Bas", tu, 75.6, td, 30, 1.4, C.lime, "Neon", {})
	SBall(st, roof, "Alien_Tete", tu, 96, td, 15, 19, 14, C.vert, "SmoothPlastic", {})
	for _, s in { -1, 1 } do
		SR(st, roof, "Alien_Oeil" .. (s < 0 and "G" or "D"), "Ball", tu + s * 4, 97, td - 6.2, 5.4, 8.4, 2, 0, 0, -s * 28, C.noir, "Glass", {})
	end
	SB(st, roof, "Alien_Cou", tu - 2.2, tu + 2.2, 80, 86.5, td - 2.2, td + 2.2, "#58B83C", "SmoothPlastic", {})
	for _, p in { -1, 1 } do SB(st, roof, "Tube_Barre" .. (p < 0 and "G" or "D"), p * 42 - 1.5, p * 42 + 1.5, 73, 97, 0.4, 1.6, C.lime, "Neon", {}) end
	local lp = mk(roof, "Tube_Lumiere", "Block", CFrame.new(LP(st, tu, 98, td)), Vector3.new(1, 1, 1), "#808080", "SmoothPlastic", { tr = 1, q = false })
	local pl = Instance.new("PointLight"); pl.Color = Color3.fromHex(C.lime); pl.Range = 50; pl.Brightness = 0.7; pl.Shadows = false; pl.Parent = lp
end

-- ===================================================================================================================================================================
-- 7. CONTRAT DE ZONE : WitnessPaths, TruckSpawn, NightPatrol
-- ===================================================================================================================================================================
local function contratZone()
	CAT = "Contrat zone"
	local wp = fold("WitnessPaths")
	local anc = Instance.new("Part"); anc.Name = "Ancre"; anc.Anchored = true; anc.CanCollide = false; anc.CanQuery = false; anc.CanTouch = false; anc.CastShadow = false
	anc.Transparency = 1; anc.Size = Vector3.new(1, 1, 1); anc.CFrame = CFrame.new(XC, 3, 0); anc.Parent = wp
	local SPAN, SZ = 70, 92
	local pts = { Vector3.new(XC - SPAN, 3, SZ), Vector3.new(XC, 3, SZ), Vector3.new(XC + SPAN, 3, SZ), Vector3.new(XC + SPAN, 3, -SZ), Vector3.new(XC, 3, -SZ), Vector3.new(XC - SPAN, 3, -SZ) }
	for i, p in pts do local a = Instance.new("Attachment"); a.Name = ("WitnessPath_%02d"):format(i); a.Visible = false; a.Parent = anc; a.WorldPosition = p end
	local tr = Instance.new("Part"); tr.Name = "TruckSpawn_Repere"; tr.Anchored = true; tr.CanCollide = false; tr.CanQuery = false; tr.CanTouch = false; tr.CastShadow = false
	tr.Transparency = 1; tr.Size = Vector3.new(12.6, 0.2, 34); tr.CFrame = CFrame.new(XC, 0.3, 0) * CFrame.Angles(0, rad(-60), 0); tr.Color = Color3.fromHex("#F59E0B"); tr.Parent = root
	Tags:AddTag(tr, "TruckSpawn"); tr:SetAttribute("Zone", ZONE)
	-- NightPatrol : ceux de Greybox (Zone = 5) comptent ; on ne cree que ce qui manque, au quart et aux trois quarts de la zone
	local deja = 0
	for _, p in Tags:GetTagged("NightPatrol") do
		if p:IsDescendantOf(workspace) and p:GetAttribute("Zone") == ZONE and not p:IsDescendantOf(root) then deja += 1 end
	end
	local crees = 0
	if deja < 2 then
		local dossier = fold("Rondes_Nuit")
		for i, x in { X0 + 490 * 0.25, X0 + 490 * 0.75 } do
			if crees + deja >= 2 then break end
			local p = Instance.new("Part"); p.Name = i == 1 and "NightPatrol_Z5_A" or "NightPatrol_Z5_B"; p.Anchored = true; p.CanCollide = false; p.CanTouch = false; p.CastShadow = false
			p.Transparency = 1; p.Size = Vector3.new(3, 0.13, 3); p.CFrame = CFrame.new(x, 0.015, 0); p.Color = Color3.fromHex("#2878A0")
			Tags:AddTag(p, "NightPatrol"); p:SetAttribute("Zone", ZONE); p.Parent = dossier
			crees += 1
		end
	end
	note(("NightPatrol Zone 5 : %d deja present(s) (Greybox) ; %d cree(s) ici ; total %d (2 attendus). TruckSpawn : 1 (Zone = 5). WitnessPaths : 6 points, trottoirs z = +-%d, x %d a %d."):format(deja, crees, deja + crees, SZ, XC - SPAN, XC + SPAN))
	return deja + crees
end

-- ===================================================================================================================================================================
-- CONSTRUCTION
-- ===================================================================================================================================================================
buildSol()
buildTransition()
buildCiel()
buildSkyline()
CAT = "Grappes"
grappeA(); grappeB(); grappeC(); grappeD()
for _, st in STORES do core(st) end
facadeUfo(STORES[1])
facadeLab(STORES[2])
local nNight = contratZone()
note(("construit : %d pieces enregistrees dans %s."):format(#REG, TMP))

-- ===================================================================================================================================================================
-- CONTROLES (lecture seule sur ce qui vient d'etre construit)
-- ===================================================================================================================================================================
local function aabb(p)
	local c, s = p.CFrame, p.Size
	local r, u, l = c.RightVector, c.UpVector, c.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	local q = c.Position
	return q.X - hx, q.X + hx, q.Y - hy, q.Y + hy, q.Z - hz, q.Z + hz
end
local problemes = 0
local function bad(s) problemes += 1; note("  ! " .. s) end
note("-- controles --")

-- C1. comptes : pieces par categorie, scripts, Highlight, lumieres, triangles estimes
do
	local cats, total = {}, 0
	local scripts, highlights, lights = 0, 0, 0
	for _, d in root:GetDescendants() do
		if d:IsA("LuaSourceContainer") then scripts += 1 end
		if d:IsA("Highlight") then highlights += 1 end
		if d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight") then lights += 1 end
	end
	local wTri = { Block = 12, Wedge = 8, Cylinder = 48, Ball = 160 }
	local tri = {}
	for _, r in REG do
		total += 1
		cats[r.cat] = (cats[r.cat] or 0) + 1
		local k = r.p:IsA("WedgePart") and "Wedge" or r.p.Shape.Name
		tri[r.cat] = (tri[r.cat] or 0) + (wTri[k] or 12)
	end
	local keys = {}
	for k in cats do keys[#keys + 1] = k end
	table.sort(keys)
	local t = {}
	for _, k in keys do t[#t + 1] = ("%s %d (~%d tri)"):format(k, cats[k], tri[k]) end
	note(("C1. %d pieces au total ; par categorie : %s"):format(total, table.concat(t, " ; ")))
	note(("    scripts %d (0 attendu), Highlight %d (0 attendu), lumieres %d (%d au plus)."):format(scripts, highlights, lights, MAX_LUM))
	if scripts > 0 or highlights > 0 then bad("script ou Highlight present") end
	if lights > MAX_LUM then bad("trop de lumieres") end
	for _, st in STORES do
		local dehors, dedans = (tri[st.key .. " dehors"] or 0) + (tri[st.key .. " contrat"] or 0), tri[st.key .. " dedans"] or 0
		note(("    %s : ~%d tri dehors (12 000 au plus), ~%d tri dedans (15 000 au plus)."):format(st.key, dehors, dedans))
		if dehors > 12000 or dedans > 15000 then bad(st.key .. " : budget de triangles depasse") end
	end
end

-- C2. emprise : rien au-dela de x 1938 ni avant 1448, sauf la transition (x >= 1434)
do
	local hors, trans = {}, 0
	for _, r in REG do
		local a, b = aabb(r.p)
		if r.cat == "Transition" then
			if a < XT - 0.05 or b > X1 + 0.05 then hors[#hors + 1] = r.p:GetFullName() end
			if a < X0 then trans += 1 end
		elseif a < X0 - 0.05 or b > X1 + 0.05 then
			if #hors < 8 then hors[#hors + 1] = r.p:GetFullName() .. (" [%s..%s]"):format(f(a), f(b)) end
			problemes += 1
		end
	end
	note(("C2. emprise x %d a %d : %d piece(s) hors emprise %s ; %d plaques/eclats de la transition sur la zone 4 (x %d a %d, prevu)."):format(X0, X1, #hors, table.concat(hors, " ; ", 1, math.min(#hors, 4)), trans, XT, X0))
end

-- C3. salle mesuree par rayons depuis l'interieur, sur la coque et le sol (inclusion), pour chaque magasin
-- roches provisoires de fin de monde de la zone 4 : la zone 5 les rend inutiles, elles seront rangees dans la sauvegarde a l'ecriture, donc ignorees ici
local function horizonTmp()
	local z4 = map:FindFirstChild("Zone_4")
	local rel = z4 and z4:FindFirstChild("Z4_Relief")
	return rel and rel:FindFirstChild("Horizon_Bout_Temporaire") or nil
end
local HORIZON = horizonTmp()
local function filtreContrat(st)
	local ex = {}
	if HORIZON then ex[#ex + 1] = HORIZON end
	for _, nm in { "Window", "WindowFractured", "Shutter", "Bounds", "SignPart" } do
		local o = st.model:FindFirstChild(nm)
		if o then ex[#ex + 1] = o end
	end
	return ex
end
for _, st in STORES do
	local sg = st.sg
	local inc = RaycastParams.new(); inc.FilterType = Enum.RaycastFilterType.Include
	local list = { st.model.Floor }
	for _, d in st.int:GetChildren() do if d.Name:match("^Mur_") or d.Name == "Plafond_Dalle" then list[#list + 1] = d end end
	for _, d in st.fac:GetChildren() do if d.Name:match("^Mur_") then list[#list + 1] = d end end
	inc.FilterDescendantsInstances = list
	local function tir(u, y, d, du, dy, dd)
		local o = LP(st, u, y, d)
		local dir = Vector3.new(du, dy, dd * sg).Unit * 400
		local r = workspace:Raycast(o, dir, inc)
		return r and (r.Position - o).Magnitude or nil
	end
	local o = { 0, 12, 80 }
	local gx, dx = tir(o[1], o[2], o[3], -1, 0, 0), tir(o[1], o[2], o[3], 1, 0, 0)
	local fondD, avD = tir(o[1], o[2], o[3], 0, 0, 1), tir(-50, 10, o[3], 0, 0, -1)
	local haut, bas = tir(o[1], 12, o[3], 0, 1, 0), tir(o[1], 12, o[3], 0, -1, 0)
	if gx and dx and fondD and avD and haut and bas then
		local larg = gx + dx
		local prof = (o[3] + fondD) - (o[3] - avD)
		local h = haut + bas
		local ok = math.abs(larg - 112.5) < 0.5 and math.abs(prof - 157.5) < 0.5 and math.abs(h - 23.4) < 0.5
		note(("C3. salle de %s mesuree : %s x %s x %s (112,5 x 157,5 x 23,4 attendu) : %s."):format(st.key, f(larg), f(prof), f(h), ok and "ok" or "ECART"))
		if not ok then bad(st.key .. " : salle hors gabarit") end
	else
		bad(st.key .. " : mesure de la salle impossible (un rayon n'a rien touche)")
	end
end

-- C4. 12 studs libres devant chaque vitre (boites des pieces, puis requete du monde) + rayons de la rue vers la vitre
for _, st in STORES do
	local sg = st.sg
	local da, db = ZW - 12, ZW + PLAN
	local zlo, zhi = sg * da, sg * db
	if zlo > zhi then zlo, zhi = zhi, zlo end
	local vx0, vx1, vy0, vy1 = XC - 38.485, XC + 38.485, 1.037, 35.037
	local dedans = {}
	local skip = { Window = true, Floor = true, Bounds = true, SignPart = true }
	local shut, wfm = st.model:FindFirstChild("Shutter"), st.model:FindFirstChild("WindowFractured")
	for _, r in REG do
		local p = r.p
		if skip[p.Name] or p:IsDescendantOf(shut) or p:IsDescendantOf(wfm) or p.Transparency >= 1 then continue end
		local a, b, c, d2, e, g = aabb(p)
		if a < vx1 - 0.001 and b > vx0 + 0.001 and c < vy1 - 0.001 and d2 > vy0 + 0.001 and e < zhi - 0.001 and g > zlo + 0.001 then dedans[#dedans + 1] = p:GetFullName() end
	end
	local op = OverlapParams.new(); op.FilterType = Enum.RaycastFilterType.Exclude; op.FilterDescendantsInstances = HORIZON and { root, HORIZON } or { root }
	local autres = workspace:GetPartBoundsInBox(CFrame.new((vx0 + vx1) / 2, (vy0 + vy1) / 2, (zlo + zhi) / 2), Vector3.new(vx1 - vx0, vy1 - vy0, zhi - zlo), op)
	local nAut = 0
	for _, p in autres do if p.Transparency < 0.95 then nAut += 1 end end
	note(("C4. %s : %d piece(s) de la zone dans les 12 studs devant la vitre (0 attendu) %s ; %d autre(s) piece(s) du monde (0 attendu)."):format(st.key, #dedans, table.concat(dedans, " ; ", 1, math.min(#dedans, 3)), nAut))
	if #dedans > 0 or nAut > 0 then bad(st.key .. " : quelque chose devant la vitre") end
	-- rayons : origines dans la rue et sur les trottoirs (les deux cotes), cibles = 6 x 3 points de la vitre (a 1 stud du bord)
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = filtreContrat(st)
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
	-- rayons de la rue vers chaque ShelfSlot, par la vitre (on ne compte que ceux qui traversent le verre a 1 stud du bord)
	local valid, blocked, sansVue = 0, 0, {}
	for i, s in st.slots do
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
	note(("C4c. %s : %d rayons de la rue vers les 10 ShelfSlot (par la vitre), %d arretes ; emplacements sans aucune vue : %s (aucun attendu)."):format(st.key, valid, blocked, #sansVue > 0 and table.concat(sansVue, " ") or "aucun"))
	if blocked > 0 or #sansVue > 0 then bad(st.key .. " : rayons vers les ShelfSlot arretes") end
end

-- C5. contrat recursif, hauteurs des emplacements, allees de 5 studs, vigile
for _, st in STORES do
	local m = st.model
	local attendu = { { "Window", "BasePart" }, { "WindowFractured", "Model" }, { "Shutter", "Model" }, { "Door", "BasePart" }, { "Bounds", "BasePart" }, { "SignPart", "BasePart" },
		{ "GuardSpawn", "Attachment" }, { "InfoPoint", "Attachment" }, { "ReqSignPoint", "Attachment" }, { "Floor", "BasePart" } }
	for i = 1, 10 do attendu[#attendu + 1] = { ("ShelfSlot_%02d"):format(i), "Attachment" } end
	local mal = {}
	for _, a in attendu do
		local n, premier = 0, nil
		for _, d in m:GetDescendants() do if d.Name == a[1] then n += 1; premier = premier or d end end
		if n ~= 1 then mal[#mal + 1] = a[1] .. "=" .. n elseif not premier:IsA(a[2]) then mal[#mal + 1] = a[1] .. " (" .. premier.ClassName .. ")" end
	end
	local shards = 0
	for _, s in m.WindowFractured:GetChildren() do if s.Name:match("^Shard_%d%d$") then shards += 1 end end
	if shards ~= 40 then mal[#mal + 1] = "Shard=" .. shards end
	if not Tags:HasTag(m, "NPCStore") or m:GetAttribute("Zone") ~= ZONE then mal[#mal + 1] = "tag ou Zone" end
	local anc = m
	while anc and anc ~= game do if anc.Name:sub(1, 1) == "_" and anc ~= root then mal[#mal + 1] = "ancetre en _" end; anc = anc.Parent end
	local win = m.Window
	local okW = math.abs(win.Size.X - 76.97) < 0.05 and math.abs(win.Size.Y - 34) < 0.05
	local hmax = 0
	for _, s in st.slots do hmax = math.max(hmax, s.y - 0.45) end
	-- allees : ecart entre empreintes de presentoirs, et entre presentoirs et le couloir du vigile (x +49)
	local P, ecart = PEDESTALS[st.key], math.huge
	for i = 1, #P do
		for j = i + 1, #P do
			local a, b = P[i], P[j]
			local gx = math.max(a[1] - b[2], b[1] - a[2], 0)
			local gd = math.max(a[3] - b[4], b[3] - a[4], 0)
			ecart = math.min(ecart, math.sqrt(gx * gx + gd * gd))
		end
	end
	local gUmin = math.huge
	for _, a in P do gUmin = math.min(gUmin, 44.5 - a[2]) end
	note(("C5. %s : contrat %s ; vitre %s ; 40 eclats ; emplacements a %s au plus au-dessus du sol (8 au plus) ; ecart minimal entre presentoirs %s (5 au moins) ; degagement entre le dernier presentoir et la porte (u 44,5) : %s."):format(
		st.key, #mal == 0 and "complet (recursif)" or ("ANOMALIES " .. table.concat(mal, " ")), okW and "77 x 34" or "TAILLE HORS GABARIT", f(hmax), f(ecart), f(gUmin)))
	if #mal > 0 or not okW or hmax > 8 or ecart < 5 then bad(st.key .. " : contrat, vitre, hauteur ou allees") end
end

-- C6. z-fighting (faces coplanaires de meme sens qui se recouvrent) et chevauchements de masses, pieces en blocs alignes, par grille
do
	local cell = 40
	local grid, blocs = {}, {}
	local function aligned(cf)
		local r = cf.RightVector; local u = cf.UpVector; local l = cf.LookVector
		local function ax(v) return (math.abs(v.X) > 0.9999 or math.abs(v.Y) > 0.9999 or math.abs(v.Z) > 0.9999) end
		return ax(r) and ax(u) and ax(l)
	end
	for _, r in REG do
		local p = r.p
		if p:IsA("Part") and p.Shape == Enum.PartType.Block and aligned(p.CFrame) and p.Transparency < 1 then
			local a, b, c, d, e, g = aabb(p)
			local B = { p = p, a, b, c, d, e, g, ov = r.ov }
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
	local seen, zf, ch = {}, {}, {}
	for _, list in grid do
		for i = 1, #list do
			for j = i + 1, #list do
				local A, B = list[i], list[j]
				if seen[A] and seen[A][B] then continue end
				seen[A] = seen[A] or {}; seen[A][B] = true
				local ov = {}
				for k = 0, 2 do
					local lo, hi = math.max(A[k * 2 + 1], B[k * 2 + 1]), math.min(A[k * 2 + 2], B[k * 2 + 2])
					ov[k] = hi - lo
				end
				-- chevauchement volumique net (>0,3 sur les 3 axes) entre deux pieces ni ov ni de petite taille
				if ov[0] > 0.3 and ov[1] > 0.3 and ov[2] > 0.3 and not A.ov and not B.ov then
					local sa, sb = A.p.Size, B.p.Size
					if math.min(sa.X, sa.Y, sa.Z) >= 1.5 and math.min(sb.X, sb.Y, sb.Z) >= 1.5 then ch[#ch + 1] = A.p:GetFullName() .. " <> " .. B.p:GetFullName() end
				end
				-- z-fighting : sur un axe, deux faces de meme sens a la meme cote (+-0,004), et recouvrement de surface > 0,05 sur les deux autres
				for k = 0, 2 do
					local o1, o2 = ov[(k + 1) % 3], ov[(k + 2) % 3]
					if o1 > 0.05 and o2 > 0.05 then
						local mn = math.abs(A[k * 2 + 1] - B[k * 2 + 1]) < 0.004 and not (k == 1 and math.abs(A[3]) < 0.01)   -- dessous a y = 0 : poses sur le sol, invisibles
						local mx = math.abs(A[k * 2 + 2] - B[k * 2 + 2]) < 0.004
						if mn or mx then zf[#zf + 1] = A.p:GetFullName() .. " ~ " .. B.p:GetFullName() end
					end
				end
			end
		end
	end
	note(("C6. %d blocs alignes testes : %d paire(s) de faces coplanaires de meme sens qui se recouvrent (z-fighting, 0 attendu) %s ; %d chevauchement(s) net(s) de masses (pieces de 1,5 et plus, hors sol et masses marquees) %s."):format(
		#blocs, #zf, table.concat(zf, " | ", 1, math.min(#zf, 4)), #ch, table.concat(ch, " | ", 1, math.min(#ch, 4))))
	if #zf > 0 then bad("z-fighting possible : voir la liste ci-dessus (a corriger avant l'ecriture)") end
end

-- C7. repere de couloir : ZoneGate_5 (lecture seule), NightPatrol, TruckSpawn
do
	local gate = nil
	for _, g in Tags:GetTagged("ZoneGate") do if g:IsDescendantOf(workspace) and g:GetAttribute("Zone") == ZONE then gate = g end end
	local gx = gate and (gate:IsA("Model") and gate:GetPivot().Position.X or gate.Position.X)
	note(("C7. ZoneGate_5 : %s ; NightPatrol Zone 5 au total : %d ; TruckSpawn Zone 5 : 1."):format(gate and ("x " .. f(gx) .. (math.abs(gx - X0) <= 2 and " (ok, 1448)" or " (ECART)")) or "introuvable (tag ZoneGate + Zone = 5 ?)", nNight))
end

-- ===================================================================================================================================================================
-- FIN : DRY_RUN detruit tout ; ECRITURE sauvegarde l'ancien Zone_5 puis installe le nouveau
-- ===================================================================================================================================================================
note(("RESULTAT DES CONTROLES : %d probleme(s)."):format(problemes))
if DRY_RUN then
	root:Destroy()
	note("[Z5 01] DRY_RUN termine : tout a ete construit et mesure dans " .. TMP .. ", puis detruit ; rien n'est ecrit dans Map.")
	return fin()
end
if problemes > 0 then
	root:Destroy()
	note("[Z5 01] ARRET : des controles sont rouges, rien n'est ecrit (relire les lignes « ! » ci-dessus).")
	return fin()
end
CS:SetWaypoint("zone5_01 debut")
local mb = backupsFolder()
local base = ("%s_%s"):format(DATE, NOM_SAUVEGARDE)
local nmB, kB = base, 1
while mb:FindFirstChild(nmB) do kB += 1; nmB = base .. "_" .. kB end
local bk = Instance.new("Folder")
bk.Name = nmB
bk:SetAttribute("Etape", STEP)
bk:SetAttribute("Horodatage", os.time())
-- Horizon_Bout_Temporaire (zone 4) : range dans la sauvegarde avec son parent d'origine, jamais detruit ; RESTAURER le remet
if HORIZON then
	HORIZON:SetAttribute("OrigParent", HORIZON.Parent:GetFullName())
	HORIZON.Parent = bk
	note(("Horizon_Bout_Temporaire (zone 4) range dans MapBackups/%s (attribut OrigParent = %s)."):format(nmB, HORIZON:GetAttribute("OrigParent")))
end
if ancienZ5 then
	local copie = ancienZ5:Clone(); copie.Name = "Zone_5_avant"
	local n = sansTags(copie)
	copie.Parent = bk
	note(("sauvegarde : MapBackups/%s (ancien Map/Zone_5 copie, %d objets avec tags notes)."):format(nmB, n))
	ancienZ5:Destroy()
else
	note(("sauvegarde : MapBackups/%s (la zone 5 n'existait pas : RESTAURER la retirera)."):format(nmB))
end
bk.Parent = mb
root.Name = "Zone_5"
root.Parent = map
CS:SetWaypoint("zone5_01 fin")
note(("[Z5 01] ECRITURE terminee : Map/Zone_5 en place (%d pieces). Prochaine etape : relancer tools/clement/map/bounds_invisible.luau (murs de couloir) et le ContractChecker. Retour en arriere : MODE = \"RESTAURER\"."):format(#REG))
return fin()
