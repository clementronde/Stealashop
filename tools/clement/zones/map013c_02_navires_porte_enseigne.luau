--!nocheck
-- MAP-013 (10/12), script 02 : une porte de bord et une banniere a drapeau noir (sans lettres) sur les deux navires de la zone 2.
--
-- CE QUE LA LECTURE DES FICHIERS A MONTRE : la coque (maillages publies) a deja le cadre or de la porte (Door_Cadre_*), ses 4 petits carreaux, ses deux lanternes
-- et le cadre de l'enseigne (bordures creme, lisere or, bouts or) ; le vantail de la porte et le panneau de l'enseigne (SKIP_EXACT de export_navire_v6b.py)
-- n'ont pas ete exportes : ils devaient etre les Parts Door et SignPart. MAP-013 a pose ces deux Parts en reperes invisibles, la porte du mauvais cote
-- (celui du mur G, 47,2 au lieu de 51 de l'autre) et l'enseigne trop bas (y 31,85 au lieu de 43, centre du cadre). Resultat : un cadre vide.
-- Ce script remet les deux Parts a leur place d'origine (celle du dessin Blender : ship.py sign_and_door) et les habille :
--   * Door (meme nom, meme Part) : vantail de planches 9 x 14,4 x 1,2, a la place de la porte du dessin (vue de la rue : a DROITE de la vitre, a 51 du centre,
--     jamais devant), + 2 lattes verticales et 2 sangles de fer = Model « Porte_Pirate » (4 pieces).
--   * SignPart (meme nom, meme Part, InfoPoint garde dessus) : panneau de bois patine 83 x 12 x 1,6 dans le cadre de l'enseigne, + Model « Enseigne_Pirate » :
--     espar, drapeau noir a frange, tete de mort et os croises creme (pas de texte en lettres) = 25 pieces.
-- Repere : P = pivot du navire = centre du verre du dessin Blender = (cx, 18, frontZ - s * 1,295) tourne de 0 (Nord) ou 180 degres (Sud) ; x local = x Roblox du Blender
-- inverse (la porte est a x local -51 : a droite vu de la rue), y local = hauteur - 18, z local = profondeur dans le navire. Le script verifie le repere par le mur G.
-- Rien devant la vitre : tout est AU-DESSUS (enseigne, y 37 a 49) ou a COTE (porte, x local -55,5 a -46,5 ; la vitre va de -38,5 a +38,5). Verifie par le script 04.
-- Pieces : CanCollide, CanQuery, CanTouch et CastShadow coupes (decor), aucune lumiere, aucun Script, aucun Highlight, que des Parts.
-- DRY_RUN = true par defaut. Sauvegarde ServerStorage/MapBackups/<DATE>_map013_02_porte_enseigne/<navire>/ (clones de Door et SignPart, InfoPoint compris).
-- A lancer APRES map013c_01 (l'enseigne se cale sur le haut de la vitre a 35). Edit, sans Play, jeton DEV. Ctrl+Z possible (ChangeHistoryService).
local DRY_RUN = true
local DATE = "2026-12-10"
local ETAPE = "map013_02_porte_enseigne"
local DEV_PLACE_ID = 131580149465482
local PIVOT_Y = 18.0
local PIVOT_D = 1.295 -- profondeur du plan de la vitre Studio (Mur_Devant_*) depuis le pivot
local PORTE_X = 51.0 -- decalage de la porte par rapport au centre de la vitre (dessin Blender : door = 166, centre 115)

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local nOk, nEchec = 0, 0
local function check(cond, msg)
	if cond then nOk += 1; note("[OK] " .. msg) else nEchec += 1; note("[ECHEC] " .. msg) end
	return cond
end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP013C %s] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(ETAPE, game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local SS = game:GetService("ServerStorage")
local CS = game:GetService("ChangeHistoryService")
local CollectionService = game:GetService("CollectionService")
local function waypoint(s) pcall(function() CS:SetWaypoint(s) end) end
note(("[MAP013C %s] porte de bord et banniere : %s"):format(ETAPE, DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRITURE"))

local map = workspace:FindFirstChild("Map")
if not map then note("ARRET : Workspace/Map absent."); return fin() end
local SHIPS = { "STORE_Z2_NavireNord", "STORE_Z2_NavireSud" }

local function count(ship, name)
	local c = 0
	for _, d in ship:GetDescendants() do if d.Name == name then c += 1 end end
	return c
end
local function rangerTags(racine)
	local liste = { racine }
	for _, d in racine:GetDescendants() do liste[#liste + 1] = d end
	for _, x in liste do
		local tags = CollectionService:GetTags(x)
		if #tags > 0 then
			x:SetAttribute("TagsSauvegarde", table.concat(tags, ","))
			for _, t in tags do CollectionService:RemoveTag(x, t) end
		end
	end
end

local created = 0
local function deco(parent, nom, forme, taille, cf, hex, mat)
	local p = Instance.new("Part")
	p.Name = nom
	if forme == "ball" then p.Shape = Enum.PartType.Ball elseif forme == "cyl" then p.Shape = Enum.PartType.Cylinder end
	p.Size = taille
	p.CFrame = cf
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Color = Color3.fromHex(hex)
	p.Material = mat
	p:SetAttribute("MAP013C", ETAPE)
	p.Parent = parent
	created += 1
	return p
end

-- construit le contenu d'un navire ; ecrit=false : ne fait que mesurer et annoncer
local function traiter(n, ecrire, bfold)
	local ship = map:FindFirstChild(n, true)
	if not ship then check(false, n .. " : introuvable"); return end
	note("--- " .. n)
	for _, nm in { "Door", "SignPart", "Window", "Mur_Devant_G", "Mur_Devant_Appui" } do
		if not check(count(ship, nm) == 1, ("%s : un seul %s"):format(n, nm)) then return end
	end
	local door, sign, win = ship:FindFirstChild("Door", true), ship:FindFirstChild("SignPart", true), ship:FindFirstChild("Window", true)
	local g, appui = ship:FindFirstChild("Mur_Devant_G", true), ship:FindFirstChild("Mur_Devant_Appui", true)
	if not (door:IsA("BasePart") and sign:IsA("BasePart") and win:IsA("BasePart")) then check(false, n .. " : Door, SignPart et Window doivent etre des Parts"); return end
	local s = (appui.Position.Z > 0) and 1 or -1
	local P = CFrame.new(appui.Position.X, PIVOT_Y, appui.Position.Z - s * PIVOT_D) * CFrame.Angles(0, s > 0 and 0 or math.pi, 0)
	-- le repere : le mur G est a x local +47,215 (zone2_navire_salle_pirate.luau) ; sinon on le dit et on s'arrete
	local gx = P:PointToObjectSpace(g.Position).X
	if not check(math.abs(math.abs(gx) - 47.215) < 0.3, ("%s : repere du pivot verifie, Mur_Devant_G a x local %.3f (attendu +-47,215)"):format(n, gx)) then return end
	local doorLX = (gx > 0) and -PORTE_X or PORTE_X -- la porte du dessin est du cote OPPOSE au mur G, dans le repere du modele
	local topWin = win.Position.Y + win.Size.Y / 2
	if not check(math.abs(topWin - 35.0) < 0.1, ("%s : la vitre monte a y %.2f (script 01 lance ? attendu 35,0)"):format(n, topWin)) then return end
	local function F(lx, absY, d) return P * CFrame.new(lx, absY - PIVOT_Y, d) end

	-- ce que le dessin Blender prevoyait, compare a ce qui est la
	local doorCF = F(doorLX, 0.8 + 7.2, -1.7)
	local signCF = F(0, 43.0, -2.5)
	note(("  Door : etait en (%.2f ; %.2f ; %.2f) taille %s, transparence %.2f ; sera en (%.2f ; %.2f ; %.2f) 9 x 14,4 x 1,2 visible"):format(
		door.Position.X, door.Position.Y, door.Position.Z, tostring(door.Size), door.Transparency, doorCF.X, doorCF.Y, doorCF.Z))
	note(("  SignPart : etait en (%.2f ; %.2f ; %.2f) taille %s, transparence %.2f ; sera en (%.2f ; %.2f ; %.2f) 83 x 12 x 1,6 visible"):format(
		sign.Position.X, sign.Position.Y, sign.Position.Z, tostring(sign.Size), sign.Transparency, signCF.X, signCF.Y, signCF.Z))
	note(("  porte : x monde %.2f, x local %d (vitre de %.1f a %.1f)"):format(doorCF.X, doorLX, -win.Size.X / 2, win.Size.X / 2))
	-- le cote de la porte doit etre loin de la vitre (jamais devant) : la vitre va de x local -38,5 a +38,5
	check(PORTE_X - 4.5 > win.Size.X / 2 + 1.0, ("%s : la porte (x local %d +- 4,5) est a cote de la vitre (demi-largeur %.1f), pas devant"):format(n, doorLX, win.Size.X / 2))
	local infoPt = sign:FindFirstChild("InfoPoint")
	note("  InfoPoint sur SignPart : " .. (infoPt and "present (suit le panneau)" or "ABSENT (le panneau d'approche se posera au-dessus de Window, facultatif)"))
	-- pieces deja posees par une relance
	for _, nm in { "Porte_Pirate", "Enseigne_Pirate" } do
		if ship:FindFirstChild(nm) then note(("  %s existe deja : il sera refait"):format(nm)) end
	end
	if not ecrire then return end

	-- sauvegarde
	local f = Instance.new("Folder"); f.Name = n; f.Parent = bfold
	for _, o in { door, sign } do
		local c = o:Clone()
		rangerTags(c)
		c:SetAttribute("BackupParent", o.Parent:GetFullName())
		c.Parent = f
	end
	for _, nm in { "Porte_Pirate", "Enseigne_Pirate" } do
		local old = ship:FindFirstChild(nm)
		if old then old:Destroy() end
	end

	-- 1. porte : la Part Door reste la Part Door
	door.Size = Vector3.new(9.0, 14.4, 1.2)
	door.CFrame = doorCF
	door.Transparency = 0
	door.Material = Enum.Material.WoodPlanks
	door.Color = Color3.fromHex("#4A2E1B")
	door.CanCollide = false
	door.CanQuery = false
	door.CastShadow = false
	local porte = Instance.new("Model"); porte.Name = "Porte_Pirate"
	local dz = -2.42 -- plan des lattes (devant le vantail, derriere les carreaux du maillage qui sont a -2,4 a -2,7)
	local function PL(lx, absY, d) return P * CFrame.new(doorLX + lx, absY - PIVOT_Y, d) end
	deco(porte, "Latte_G", "block", Vector3.new(0.5, 13.2, 0.25), PL(-3.9, 8.0, dz), "#2B1B14", Enum.Material.Wood)
	deco(porte, "Latte_D", "block", Vector3.new(0.5, 13.2, 0.25), PL(3.9, 8.0, dz), "#2B1B14", Enum.Material.Wood)
	deco(porte, "Sangle_1", "block", Vector3.new(9.0, 0.7, 0.25), PL(0, 3.2, dz - 0.05), "#2B2D33", Enum.Material.Metal)
	deco(porte, "Sangle_2", "block", Vector3.new(9.0, 0.7, 0.25), PL(0, 5.8, dz - 0.05), "#2B2D33", Enum.Material.Metal)
	porte.Parent = ship

	-- 2. enseigne : la Part SignPart reste la Part SignPart (InfoPoint dessus)
	sign.Size = Vector3.new(83.0, 12.0, 1.6)
	sign.CFrame = signCF
	sign.Transparency = 0
	sign.Material = Enum.Material.WoodPlanks
	sign.Color = Color3.fromHex("#7A5A3A")
	sign.CanCollide = false
	sign.CanQuery = false
	sign.CastShadow = false
	local ens = Instance.new("Model"); ens.Name = "Enseigne_Pirate"
	local NOIR, CREME = "#17171C", "#E3D2A0"
	-- espar (cylindre d'axe x) et ses deux bouts de bronze terne
	deco(ens, "Espar", "cyl", Vector3.new(62.0, 0.7, 0.7), F(0, 47.0, -3.95), "#3E2518", Enum.Material.Wood)
	deco(ens, "Espar_Bout_G", "ball", Vector3.new(1.1, 1.1, 1.1), F(-31.3, 47.0, -3.95), "#C39443", Enum.Material.Metal)
	deco(ens, "Espar_Bout_D", "ball", Vector3.new(1.1, 1.1, 1.1), F(31.3, 47.0, -3.95), "#C39443", Enum.Material.Metal)
	-- drapeau : corps 54 x 5,8 (y 40,9 a 46,7) et frange de 10 pans (y 39,3 a 40,9)
	deco(ens, "Drapeau", "block", Vector3.new(54.0, 5.8, 0.3), F(0, 43.8, -3.55), NOIR, Enum.Material.Fabric)
	for i = 1, 10 do
		local x = -24.3 + (i - 1) * 5.4
		deco(ens, ("Frange_%02d"):format(i), "block", Vector3.new(4.4, 1.6, 0.3), F(x, 40.1, -3.55), NOIR, Enum.Material.Fabric)
	end
	-- os croises (2 barres inclinees de 25 degres) et leurs 4 bouts
	local a = math.rad(25)
	deco(ens, "Os_A", "block", Vector3.new(9.0, 1.0, 0.2), F(0, 43.6, -3.72) * CFrame.Angles(0, 0, a), CREME, Enum.Material.SmoothPlastic)
	deco(ens, "Os_B", "block", Vector3.new(9.0, 1.0, 0.2), F(0, 43.6, -3.72) * CFrame.Angles(0, 0, -a), CREME, Enum.Material.SmoothPlastic)
	local ex, ey = 4.5 * math.cos(a), 4.5 * math.sin(a)
	deco(ens, "Os_Bout_1", "block", Vector3.new(1.4, 1.4, 0.2), F(ex, 43.6 + ey, -3.72), CREME, Enum.Material.SmoothPlastic)
	deco(ens, "Os_Bout_2", "block", Vector3.new(1.4, 1.4, 0.2), F(-ex, 43.6 - ey, -3.72), CREME, Enum.Material.SmoothPlastic)
	deco(ens, "Os_Bout_3", "block", Vector3.new(1.4, 1.4, 0.2), F(ex, 43.6 - ey, -3.72), CREME, Enum.Material.SmoothPlastic)
	deco(ens, "Os_Bout_4", "block", Vector3.new(1.4, 1.4, 0.2), F(-ex, 43.6 + ey, -3.72), CREME, Enum.Material.SmoothPlastic)
	-- tete de mort : crane (cylindre d'axe z, tourne de 90 degres autour de y), machoire, orbites, nez
	deco(ens, "Crane", "cyl", Vector3.new(0.2, 4.0, 4.0), F(0, 44.3, -3.78) * CFrame.Angles(0, math.pi / 2, 0), CREME, Enum.Material.SmoothPlastic)
	deco(ens, "Machoire", "block", Vector3.new(2.8, 1.3, 0.2), F(0, 41.7, -3.78), CREME, Enum.Material.SmoothPlastic)
	deco(ens, "Orbite_G", "block", Vector3.new(1.1, 1.1, 0.1), F(-0.95, 44.2, -3.92), NOIR, Enum.Material.SmoothPlastic)
	deco(ens, "Orbite_D", "block", Vector3.new(1.1, 1.1, 0.1), F(0.95, 44.2, -3.92), NOIR, Enum.Material.SmoothPlastic)
	deco(ens, "Nez", "block", Vector3.new(0.5, 0.8, 0.1), F(0, 43.0, -3.92), NOIR, Enum.Material.SmoothPlastic)
	ens.Parent = ship

	-- controles
	local nPorte, nEns = #porte:GetChildren(), #ens:GetChildren()
	check(nPorte == 4 and nEns == 25, ("%s : Porte_Pirate %d pieces (4 attendues), Enseigne_Pirate %d pieces (25 attendues) + Door + SignPart"):format(n, nPorte, nEns))
	check(count(ship, "Door") == 1 and count(ship, "SignPart") == 1, n .. " : un seul Door, un seul SignPart")
	check(sign:FindFirstChild("InfoPoint") == infoPt, n .. " : InfoPoint toujours enfant de SignPart")
	local bad = 0
	for _, d in ship:GetDescendants() do if d:IsA("LuaSourceContainer") or d:IsA("Highlight") then bad += 1 end end
	check(bad == 0, n .. " : aucun script ni Highlight")
	-- hors vitre : aucune piece neuve dans x local de la vitre a hauteur de la vitre
	local dans = 0
	for _, m in { porte, ens } do
		for _, p in m:GetChildren() do
			local lp = P:PointToObjectSpace(p.Position)
			local absY = lp.Y + PIVOT_Y
			if math.abs(lp.X) < win.Size.X / 2 + 1 and absY < 36 then dans += 1 end
		end
	end
	check(dans == 0, n .. " : 0 piece neuve devant la vitre (x local +-39,5, hauteur sous 36)")
end

if DRY_RUN then
	for _, n in SHIPS do traiter(n, false, nil) end
	note(("DRY_RUN termine : %d [OK], %d [ECHEC]. Rien n'a ete ecrit. Mettre DRY_RUN = false pour ecrire."):format(nOk, nEchec))
	return fin()
end
-- une premiere passe de mesure : on n'ecrit que si tout est OK
for _, n in SHIPS do traiter(n, false, nil) end
if nEchec > 0 then
	note("ARRET : au moins un [ECHEC] a la mesure, rien n'est ecrit. Rendre le rapport au Chef.")
	return fin()
end
waypoint("MAP013C 02 avant")
local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local bname = ("%s_%s"):format(DATE, ETAPE)
if mb:FindFirstChild(bname) then bname = bname .. "_" .. os.date("%H%M") end
local bfold = Instance.new("Folder"); bfold.Name = bname; bfold.Parent = mb
note("sauvegarde : ServerStorage/MapBackups/" .. bname)
for _, n in SHIPS do traiter(n, true, bfold) end
waypoint("MAP013C 02 apres")
note(("[MAP013C %s] termine : %d [OK], %d [ECHEC], %d pieces creees"):format(ETAPE, nOk, nEchec, created))
return fin()
