--!nocheck
-- MAP-013 (10/12), script 01 : la vitre des deux navires de la zone 2 passe de 77 x 22,85 a 77 x 34 (comme le contrat et la zone 3).
--
-- CE QUE LA LECTURE DES FICHIERS A MONTRE (le DEV n'etait pas relie) : l'ouverture de la COQUE est deja de 77 x 34 (tunnel du cutter Blender : z 1 a 35,
-- mesure sur les vrais triangles par map013b_navire_rayons.py : tunnel libre, 0 rayon arrete sur 315). Ce qui limite la vitre a 22,85, ce sont des PARTS
-- de la salle (Salle_Z2) et les pieces posees par MAP-013 / MAP-020 : Mur_Devant_G/D (haut a 23,85), Vitrine_Fond_Haut (panneau sombre de 23,85 a 35,04,
-- devant le verre), Rideau_Cache (dalle de 9,89 qui cachait la herse levee dans le haut du tunnel), Window et son Shutter. Aucun maillage a retoucher.
--
-- Ce que fait ce script, pour STORE_Z2_NavireNord et STORE_Z2_NavireSud, et rien d'autre :
--   1. Window : meme plan, meme largeur, bas fixe a y 1,0, hauteur 34 (haut a 35,0). Modifiee en place (attributs et enfants gardes).
--   2. WindowFractured : les 36 morceaux repris EN PLACE a l'echelle de la nouvelle hauteur (facteur 34 / ancienne hauteur), comme la premiere mise a l'echelle.
--   3. Shutter : refait en Model a la boite 77 x 34 x 0,5, position OUVERTE (bas a y 35,0 = haut de la vitre, meme plan que l'ancienne herse). ATTENTION, limite de la coque :
--      le flanc plein s'arrete vers y 52 (le bordage rentre ensuite, mesure Blender : au-dessus de y 53, 143 rayons sur 156 arrivent au plan de la herse). Un rideau PLEIN de
--      34 depasserait donc du bordage quand il est leve (35 a 69). Le Model est donc : une piece INVISIBLE « Boite_Chute » 77 x 34 x 0,5 (elle donne la boite et la hauteur de
--      chute lues par StoreHeistService, et elle bloque le passage une fois baissee) + la herse VISIBLE (25 pieces, barreaux et bandes de fer) sur les 17 studs du bas :
--      baissee, elle ferme le bas de l'ouverture (y 1 a 18) et la partie haute reste la vitre sur son panneau de bois ; levee, elle est cachee dans la coque pleine (y 35 a 52).
--      Si Clement veut un rideau visible sur les 34, il faut ajouter un abri de herse au-dessus du bordage : a trancher (voir la tache).
--   4. Rideau_Cache : retiree (la dalle ne sert plus : le tunnel n'a plus de haut a boucher).
--   5. Vitrine_Fond_Haut : le panneau sombre passe DERRIERE le verre (il etait devant, il aurait cache le haut de la vitre) et s'elargit a 80.
--   6. Bounds, GuardSpawn, ShelfSlot, Door, SignPart, tags et attributs : NON touches (Bounds = volume de la salle, plafond a 23,85 : il ne change pas).
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio (jeton DEV). DRY_RUN = true : tout est mesure, rien n'est ecrit.
-- Sauvegarde (clones des seuls objets touches, tags retires) : ServerStorage/MapBackups/<DATE>_map013_01_vitre34/<navire>/. ChangeHistoryService : Ctrl+Z.
-- Aucun Script, aucun Highlight, aucune lumiere. Ni Lighting, ni les 4 dossiers d'Ironix, ni les zones 1, 3 et 4.
local DRY_RUN = true
local DATE = "2026-12-10"
local ETAPE = "map013_01_vitre34"
local DEV_PLACE_ID = 131580149465482
local H_NEW = 34.0 -- hauteur de la vitre (contrat 77 x 34)
local BAS = 1.0 -- bas de la vitre : haut du rebord Mur_Devant_Appui
local PANNEAU_LARGEUR = 80
local MAX_PIECES_HERSE = 30
local H_HERSE_VISIBLE = 17.0 -- hauteur de la herse visible (en bas du Model) ; levee, elle reste sous y 52, dans la coque pleine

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
note(("[MAP013C %s] vitre des navires a 77 x 34 : %s"):format(ETAPE, DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRITURE"))

local map = workspace:FindFirstChild("Map")
if not map then note("ARRET : Workspace/Map absent."); return fin() end
local SHIPS = { "STORE_Z2_NavireNord", "STORE_Z2_NavireSud" }
local ships = {}
for _, n in SHIPS do
	local s = map:FindFirstChild(n, true)
	if not s then note(("ARRET : %s introuvable dans Map."):format(n)); return fin() end
	ships[n] = s
end

-- helpers ---------------------------------------------------------------------------------------------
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
local function halfY(p) -- demi-etendue en y d'une piece, rotation comprise
	local c, s = p.CFrame, p.Size
	return (math.abs(c.RightVector.Y) * s.X + math.abs(c.UpVector.Y) * s.Y + math.abs(c.LookVector.Y) * s.Z) / 2
end
local function extentY(container)
	local lo, hi = math.huge, -math.huge
	for _, d in container:GetDescendants() do
		if d:IsA("BasePart") then
			local h = halfY(d)
			lo = math.min(lo, d.Position.Y - h)
			hi = math.max(hi, d.Position.Y + h)
		end
	end
	return lo, hi
end
local function piece(parent, base, nom, sx, sy, sz, lx, ly, lz, col, mat)
	local p = Instance.new("Part")
	p.Name = nom
	p.Size = Vector3.new(sx, sy, sz)
	p.CFrame = base * CFrame.new(lx, ly, lz)
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Color = Color3.fromHex(col)
	p.Material = mat
	p.Parent = parent
	return p
end
-- herse : meme dessin que l682_rideaux_z2_z3.luau (bois sombre, 21 barreaux de 2,0 espaces de 1,75, 2 bandes de fer, poutres), a la hauteur H.
local function construireHerse(modele, base, W, H, T)
	piece(modele, base, "Poutre_Haut", W, 1.8, T, 0, H / 2 - 0.9, 0, "#3B2A1F", Enum.Material.Wood)
	piece(modele, base, "Poutre_Bas", W, 1.4, T, 0, -H / 2 + 0.7, 0, "#2D2F33", Enum.Material.Metal)
	local yb, yt = -H / 2 + 1.4, H / 2 - 1.8
	local zone = yt - yb
	local n, w = 21, 2.0
	local g = (W - n * w) / (n - 1)
	for i = 1, n do
		local x = -W / 2 + w / 2 + (i - 1) * (w + g)
		piece(modele, base, ("Barreau_%02d"):format(i), w, zone, 0.38, x, (yb + yt) / 2, 0, (i % 2 == 0) and "#4A3424" or "#41301F", Enum.Material.Wood)
	end
	piece(modele, base, "Bande_Fer_1", W, 0.9, T, 0, yb + zone / 3, 0, "#2D2F33", Enum.Material.Metal)
	piece(modele, base, "Bande_Fer_2", W, 0.9, T, 0, yb + 2 * zone / 3, 0, "#2D2F33", Enum.Material.Metal)
	return g
end

-- plan -------------------------------------------------------------------------------------------------
local plans = {}
local problemes = 0
for _, n in SHIPS do
	local ship = ships[n]
	note("--- " .. n)
	local P = { ship = ship, name = n }
	for _, nm in { "Window", "WindowFractured", "Shutter", "Door", "Bounds", "SignPart" } do
		local c = count(ship, nm)
		if not check(c == 1, ("%s : un seul objet nomme %s (%d trouve)"):format(n, nm, c)) then problemes += 1 end
		P[nm] = ship:FindFirstChild(nm, true)
	end
	P.appui = ship:FindFirstChild("Mur_Devant_Appui", true)
	P.panneau = ship:FindFirstChild("Vitrine_Fond_Haut", true)
	P.cache = ship:FindFirstChild("Rideau_Cache", true)
	if not check(P.appui ~= nil, n .. " : Mur_Devant_Appui trouve (repere du bas de la vitre)") then problemes += 1 end
	if P.Window and not P.Window:IsA("BasePart") then check(false, n .. " : Window n'est pas une Part"); problemes += 1 end
	plans[n] = P
end
if problemes > 0 then
	note(("ARRET : %d probleme(s) de structure, rien n'est ecrit."):format(problemes))
	return fin()
end

for _, n in SHIPS do
	local P = plans[n]
	local win, wf, sh, appui = P.Window, P.WindowFractured, P.Shutter, P.appui
	local s = (appui.Position.Z > 0) and 1 or -1 -- Nord = +1
	local cx, frontZ = appui.Position.X, appui.Position.Z
	P.s, P.cx, P.frontZ = s, cx, frontZ
	local bottom = appui.Position.Y + appui.Size.Y / 2
	P.bottom = bottom
	local H1 = win.Size.Y
	P.H1 = H1
	note(("%s : cote %s ; Window %.2f x %.2f x %.2f, bas %.2f, haut %.2f ; bas de vitre (appui) %.2f"):format(
		n, s > 0 and "Nord" or "Sud", win.Size.X, H1, win.Size.Z, win.Position.Y - H1 / 2, win.Position.Y + H1 / 2, bottom))
	check(math.abs(bottom - BAS) < 0.06, ("%s : le bas de la vitre est a y %.2f (attendu %.2f)"):format(n, bottom, BAS))
	P.winDone = math.abs(H1 - H_NEW) < 0.05
	P.rot = CFrame.Angles(0, s > 0 and 0 or math.pi, 0)

	-- morceaux
	local shards = {}
	for _, c in wf:GetChildren() do if c:IsA("BasePart") then shards[#shards + 1] = c end end
	P.shards = shards
	local slo, shi = extentY(wf)
	local sh1 = shi - slo
	P.wfDone = math.abs(sh1 - H_NEW) < 1.0
	check(#shards >= 30, ("%s : WindowFractured a %d morceaux (au moins 30)"):format(n, #shards))
	note(("  WindowFractured : hauteur des morceaux %.2f (%s)"):format(sh1, P.wfDone and "deja a 34" or "a mettre a 34"))

	-- herse
	local shLo, shHi
	if sh:IsA("Model") then shLo, shHi = extentY(sh) else shLo, shHi = sh.Position.Y - sh.Size.Y / 2, sh.Position.Y + sh.Size.Y / 2 end
	P.shDone = math.abs((shHi - shLo) - H_NEW) < 0.1 and (sh:IsA("Model") and sh:FindFirstChild("Boite_Chute") ~= nil)
	note(("  Shutter (%s) : y %.2f a %.2f (%s)"):format(sh.ClassName, shLo, shHi, P.shDone and "deja a 34" or "a refaire a 34"))
	P.shBase = CFrame.new(cx, BAS + 1.5 * H_NEW, frontZ - s * 0.775) * P.rot
	local oldPos = sh:IsA("Model") and sh:GetBoundingBox().Position or sh.Position
	check(math.abs(oldPos.Z - (frontZ - s * 0.775)) < 0.2 and math.abs(oldPos.X - cx) < 0.5,
		("%s : l'ancien Shutter est bien dans le plan prevu (ecart z %.2f, x %.2f)"):format(n, oldPos.Z - (frontZ - s * 0.775), oldPos.X - cx))

	-- cache et panneau
	if P.cache then
		local top = P.cache.Position.Y + halfY(P.cache)
		note(("  Rideau_Cache : %.2f x %.2f x %.2f, haut a y %.2f : %s"):format(P.cache.Size.X, P.cache.Size.Y, P.cache.Size.Z, top,
			top <= BAS + H_NEW + 0.1 and "a retirer" or "DEPASSE le haut de la vitre : a regarder a la main"))
	else
		note("  Rideau_Cache : absent (rien a retirer)")
	end
	if P.panneau then
		local zNew = win.Position.Z + s * (win.Size.Z / 2 + 0.05 + P.panneau.Size.Z / 2)
		P.panneauZ = zNew
		note(("  Vitrine_Fond_Haut : z %.3f -> %.3f (derriere le verre, dos du verre a %.3f), largeur %.2f -> %d, y %.2f a %.2f"):format(
			P.panneau.Position.Z, zNew, win.Position.Z + s * win.Size.Z / 2, P.panneau.Size.X, PANNEAU_LARGEUR,
			P.panneau.Position.Y - P.panneau.Size.Y / 2, P.panneau.Position.Y + P.panneau.Size.Y / 2))
		-- ce qui gene derriere le panneau (hors maillages de coque)
		local op = OverlapParams.new()
		op.FilterType = Enum.RaycastFilterType.Exclude
		op.FilterDescendantsInstances = { P.panneau, win }
		local box = CFrame.new(cx, P.panneau.Position.Y, zNew)
		local hits = {}
		for _, h in workspace:GetPartBoundsInBox(box, Vector3.new(PANNEAU_LARGEUR, P.panneau.Size.Y, P.panneau.Size.Z), op) do
			if not string.find(h.Name, "^ENV_Z2_Navire_") and h.Transparency < 0.95 then hits[#hits + 1] = h:GetFullName() end
		end
		note(("  panneau a sa nouvelle place : %d piece(s) visible(s) dans sa boite (hors coque)%s"):format(#hits, #hits > 0 and (" : " .. table.concat(hits, ", ", 1, math.min(#hits, 5))) or ""))
	else
		note("  Vitrine_Fond_Haut : ABSENT (la salle n'est pas la 1d ?) : le haut du verre montrera le vide de la coque, a regarder.")
	end
end

-- ecriture ---------------------------------------------------------------------------------------------
if DRY_RUN then
	note(("DRY_RUN termine : %d [OK], %d [ECHEC]. Rien n'a ete ecrit. Mettre DRY_RUN = false pour ecrire."):format(nOk, nEchec))
	return fin()
end
if nEchec > 0 then
	note("ARRET : au moins un [ECHEC] avant l'ecriture, rien n'est ecrit. Rendre le rapport au Chef.")
	return fin()
end

waypoint("MAP013C 01 avant")
local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local bname = ("%s_%s"):format(DATE, ETAPE)
if mb:FindFirstChild(bname) then bname = bname .. "_" .. os.date("%H%M") end
local bfold = Instance.new("Folder"); bfold.Name = bname; bfold.Parent = mb
for _, n in SHIPS do
	local P = plans[n]
	local f = Instance.new("Folder"); f.Name = n; f.Parent = bfold
	for _, o in { P.Window, P.WindowFractured, P.Shutter, P.cache, P.panneau } do
		if o then
			local c = o:Clone()
			rangerTags(c)
			c:SetAttribute("BackupParent", o.Parent:GetFullName())
			c.Parent = f
		end
	end
end
note("sauvegarde : ServerStorage/MapBackups/" .. bname)

for _, n in SHIPS do
	local P = plans[n]
	local win, s, bottom = P.Window, P.s, P.bottom
	note("--- ecriture " .. n)
	-- 2. morceaux (avant Window : ils sont mesures dans le repere de l'ancienne vitre)
	if not P.wfDone then
		local k = H_NEW / P.H1
		local oldCF = win.CFrame
		local newCF = CFrame.new(win.Position.X, bottom + H_NEW / 2, win.Position.Z) * (oldCF - oldCF.Position)
		for _, shard in P.shards do
			local rel = oldCF:Inverse() * shard.CFrame
			local p = rel.Position
			local rotOnly = rel - p
			shard.Size = Vector3.new(shard.Size.X, shard.Size.Y * k, shard.Size.Z)
			shard.CFrame = newCF * (CFrame.new(p.X, p.Y * k, p.Z) * rotOnly)
		end
		note(("  WindowFractured : %d morceaux mis a l'echelle x%.4f en hauteur"):format(#P.shards, k))
	end
	-- 1. vitre
	if not P.winDone then
		local oldCF = win.CFrame
		win.Size = Vector3.new(win.Size.X, H_NEW, win.Size.Z)
		win.CFrame = CFrame.new(win.Position.X, bottom + H_NEW / 2, win.Position.Z) * (oldCF - oldCF.Position)
		note(("  Window : %.2f x %.2f, bas %.2f, haut %.2f"):format(win.Size.X, win.Size.Y, win.Position.Y - win.Size.Y / 2, win.Position.Y + win.Size.Y / 2))
	end
	-- 3. herse
	if not P.shDone then
		local ancien = P.Shutter
		local attrs = ancien:GetAttributes()
		local modele = Instance.new("Model")
		modele.Name = "Shutter"
		local boite = piece(modele, P.shBase, "Boite_Chute", win.Size.X, H_NEW, 0.5, 0, 0, 0, "#3B2A1F", Enum.Material.Wood)
		boite.Transparency = 1
		local g = construireHerse(modele, P.shBase * CFrame.new(0, -H_NEW / 2 + H_HERSE_VISIBLE / 2, 0), win.Size.X, H_HERSE_VISIBLE, 0.5)
		local np = 0
		for _, d in modele:GetDescendants() do if d:IsA("BasePart") then np += 1 end end
		check(np >= 10 and np <= MAX_PIECES_HERSE, ("%s : Shutter de %d pieces (Boite_Chute invisible + herse visible de %.0f), barreaux espaces de %.2f"):format(n, np, H_HERSE_VISIBLE, g))
		for k2, v in attrs do modele:SetAttribute(k2, v) end
		modele:SetAttribute("MAP013C_H", H_NEW)
		ancien:Destroy()
		modele.Parent = P.ship
		local bcf, bsz = modele:GetBoundingBox()
		modele.WorldPivot = bcf
		check(math.abs(bsz.X - win.Size.X) < 0.02 and math.abs(bsz.Y - H_NEW) < 0.02 and math.abs(bsz.Z - 0.5) < 0.02,
			("%s : boite de la herse %.2f x %.2f x %.2f"):format(n, bsz.X, bsz.Y, bsz.Z))
		check(math.abs((bcf.Position.Y - bsz.Y / 2) - (win.Position.Y + win.Size.Y / 2)) < 0.05,
			("%s : bas de la herse ouverte a y %.2f = haut de la vitre %.2f"):format(n, bcf.Position.Y - bsz.Y / 2, win.Position.Y + win.Size.Y / 2))
	end
	-- 4. cache
	if P.cache and P.cache.Parent then
		local top = P.cache.Position.Y + halfY(P.cache)
		if top <= BAS + H_NEW + 0.1 then P.cache:Destroy(); note("  Rideau_Cache retire") end
	end
	-- 5. panneau
	if P.panneau then
		P.panneau.Size = Vector3.new(PANNEAU_LARGEUR, P.panneau.Size.Y, P.panneau.Size.Z)
		P.panneau.Position = Vector3.new(P.cx, P.panneau.Position.Y, P.panneauZ)
		note(("  Vitrine_Fond_Haut : z %.3f, largeur %d"):format(P.panneau.Position.Z, PANNEAU_LARGEUR))
	end
end

-- controles apres ecriture -----------------------------------------------------------------------------
note("--- controles")
for _, n in SHIPS do
	local ship = ships[n]
	local win = ship:FindFirstChild("Window", true)
	check(math.abs(win.Size.X - 77) < 0.05 and math.abs(win.Size.Y - H_NEW) < 0.05, ("%s : Window %.2f x %.2f"):format(n, win.Size.X, win.Size.Y))
	check(math.abs((win.Position.Y - win.Size.Y / 2) - BAS) < 0.05, ("%s : bas de la vitre a y %.2f"):format(n, win.Position.Y - win.Size.Y / 2))
	local lo, hi = extentY(ship:FindFirstChild("WindowFractured", true))
	check(lo >= BAS - 0.6 and hi <= BAS + H_NEW + 0.6, ("%s : morceaux de y %.2f a %.2f (vitre 1,0 a 35,0)"):format(n, lo, hi))
	local shNew = ship:FindFirstChild("Shutter", true)
	check(count(ship, "Shutter") == 1 and shNew ~= nil and shNew:IsA("Model"), n .. " : un seul Shutter, un Model")
	check(count(ship, "Rideau_Cache") == 0, n .. " : plus de Rideau_Cache")
	local bad = 0
	for _, d in ship:GetDescendants() do
		if d:IsA("LuaSourceContainer") or d:IsA("Highlight") then bad += 1 end
	end
	check(bad == 0, n .. " : aucun script ni Highlight dans le navire")
	check(CollectionService:HasTag(ship, "NPCStore") and type(ship:GetAttribute("Zone")) == "number", n .. " : tag NPCStore et attribut Zone gardes")
end
waypoint("MAP013C 01 apres")
note(("[MAP013C %s] termine : %d [OK], %d [ECHEC]"):format(ETAPE, nOk, nEchec))
return fin()
