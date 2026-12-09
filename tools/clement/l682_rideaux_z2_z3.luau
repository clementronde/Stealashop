--!nocheck
-- L-682 / MAP-020 (09/12) : un vrai rideau visible (Model "Shutter") sur les 4 magasins dont le rideau etait une Part invisible :
--   STORE_Z2_NavireNord, STORE_Z2_NavireSud (zone 2, pirate : herse en bois sombre a barreaux et bandes de fer)
--   STORE_Z3_MagasinNord, STORE_Z3_MagasinSud (zone 3, Noel : rideau metallique a lattes, neige sur la barre du haut).
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, apres l'accord du Chef. DRY_RUN = true par defaut : tout est mesure, rien n'est ecrit.
-- RESTAURER = true : remet les 4 Parts d'origine depuis la sauvegarde et retire les rideaux et les caches de ce script.
-- Sauvegarde : ServerStorage/MapBackups/2026-12-09_l682_rideaux/<magasin>/Shutter (clone de la Part d'origine).
--
-- CE QUE LE CODE ATTEND (lu dans origin/main : StoreHeistService.findShutter, StoreLockController) :
--   * "Shutter" = PVInstance (Part ou Model) cherche par FindFirstChild(nom, true) dans le magasin ;
--   * le serveur prend sa boite (Model:GetBoundingBox) : la chute = la HAUTEUR de la boite, ShutterClosed = pivot ouvert - cette hauteur ;
--     donc le Model garde exactement la boite de la Part (largeur x hauteur x 0,5) et le meme centre : aucune piece n'en depasse ;
--   * CanCollide d'origine memorise par piece (false ici, comme la Part) : le serveur les passe a true une fois le rideau en bas, puis les remet ;
--   * le client clone le vrai Shutter, ancre les pieces, remet LocalTransparencyModifier a 0 : la copie montre la Transparency de chaque piece
--     (la Part etait a 1 : copie invisible) ; elle detruit les scripts de la copie. ShutterClosedPivot est pose par le serveur : jamais touche ici.
--   * ShutterFallbackLookDev (habillage gris du code) s'efface tout seul des qu'une piece du Shutter est visible.
-- RIDEAU LEVE : il ne doit pas se voir. Comme en zone 1 (zone1_vitrines.luau : « Rideau_Cache », dalle en avant du rideau ouvert), le script mesure par
--   rayons (depuis la chaussee, 4 distances x 5 positions, vers 91 points du plan avant du rideau leve) combien du rideau leve se verrait ; si plus de
--   SEUIL_VISIBLE des rayons arrivent, il pose une dalle « Rideau_Cache » (0,1 d'epaisseur, juste devant le plan du rideau, derriere l'enseigne) sur la
--   bande de hauteur concernee, dans la couleur du mur de la zone, puis refait la mesure. CACHE = "auto" | "oui" | "non".
-- Jamais touches : Window, WindowFractured, Door, Bounds, SignPart, tags, attributs du magasin (dont ShutterClosedPivot), Lighting, Script (aucun cree).

local DRY_RUN = true
local RESTAURER = false
local CACHE = "auto"
local SEUIL_VISIBLE = 0.02

local DATE = "2026-12-09"
local ETIQUETTE = "l682_rideaux"
local DEV_PLACE_ID = 131580149465482
local MAX_PIECES = 30
local MARQUE = "L682_Rideau"

local STORES = {
	{ nom = "STORE_Z2_NavireNord", chemin = { "Zone_2", "Navires", "ENV_Z2_Navire_Maillages", "STORE_Z2_NavireNord" }, style = "herse" },
	{ nom = "STORE_Z2_NavireSud", chemin = { "Zone_2", "Navires", "ENV_Z2_Navire_Maillages", "STORE_Z2_NavireSud" }, style = "herse" },
	{ nom = "STORE_Z3_MagasinNord", chemin = { "Zone_3", "STORE_Z3_MagasinNord" }, style = "noel" },
	{ nom = "STORE_Z3_MagasinSud", chemin = { "Zone_3", "STORE_Z3_MagasinSud" }, style = "noel" },
}

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local nOk, nEchec = 0, 0
local function check(cond, msg)
	if cond then nOk += 1; note("[OK] " .. msg) else nEchec += 1; note("[ECHEC] " .. msg) end
	return cond
end

if game.PlaceId ~= DEV_PLACE_ID then
	note(("[L682] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local SS = game:GetService("ServerStorage")
local CS = game:GetService("ChangeHistoryService")
local CollectionService = game:GetService("CollectionService")
local function waypoint(s) pcall(function() CS:SetWaypoint(s) end) end
note(("[L682] rideaux visibles zones 2 et 3 : %s%s"):format(RESTAURER and "RESTAURER" or "construction", DRY_RUN and " en DRY_RUN (rien n'est ecrit)" or " en ECRITURE"))

local map = workspace:FindFirstChild("Map")
if not map then note("ARRET : Workspace/Map introuvable."); return fin() end

local function trouver(chemin)
	local c = map
	for _, n in chemin do
		c = c and c:FindFirstChild(n)
	end
	return c
end

local function dossierSauvegarde(creer)
	local mb = SS:FindFirstChild("MapBackups")
	if not mb then
		if not creer then return nil end
		mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS
	end
	local nom = DATE .. "_" .. ETIQUETTE
	local f = mb:FindFirstChild(nom)
	if not f and creer then f = Instance.new("Folder"); f.Name = nom; f.Parent = mb end
	return f
end

-- Les tags d'une copie de sauvegarde sont notes en attribut et retires (la sauvegarde n'est jamais lue comme un objet du jeu).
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
local function remettreTags(racine)
	local liste = { racine }
	for _, d in racine:GetDescendants() do liste[#liste + 1] = d end
	for _, x in liste do
		local s = x:GetAttribute("TagsSauvegarde")
		if type(s) == "string" then
			for t in string.gmatch(s, "[^,]+") do CollectionService:AddTag(x, t) end
			x:SetAttribute("TagsSauvegarde", nil)
		end
	end
end

-- =========================================================== RESTAURER
if RESTAURER then
	local dossier = dossierSauvegarde(false)
	if not dossier then
		note("ARRET : aucune sauvegarde " .. DATE .. "_" .. ETIQUETTE .. " dans ServerStorage/MapBackups.")
		return fin()
	end
	waypoint("L682 avant restauration")
	for _, spec in STORES do
		local magasin = trouver(spec.chemin)
		local sauv = dossier:FindFirstChild(spec.nom)
		local ancien = sauv and sauv:FindFirstChild("Shutter")
		if not magasin then
			check(false, spec.nom .. " : magasin introuvable")
		elseif not ancien then
			check(false, spec.nom .. " : pas de Shutter dans la sauvegarde")
		else
			note(("%s : Shutter d'origine (Part %s, transparence %.2f) %s"):format(spec.nom, tostring(ancien.Size), ancien.Transparency, DRY_RUN and "serait remis" or "remis"))
			if not DRY_RUN then
				for _, c in magasin:GetChildren() do
					if c.Name == "Shutter" or c.Name == "Rideau_Cache" then c:Destroy() end
				end
				local copie = ancien:Clone()
				remettreTags(copie)
				copie.Name = "Shutter"
				copie.Parent = magasin
				local nouveau = magasin:FindFirstChild("Shutter")
				check(nouveau ~= nil and nouveau:IsA("BasePart") and nouveau.Transparency == 1 and nouveau.CFrame == ancien.CFrame,
					spec.nom .. " : Shutter redevenu la Part invisible d'origine, meme CFrame")
			end
		end
	end
	waypoint("L682 apres restauration")
	note(("[L682] RESTAURER termine : %d [OK], %d [ECHEC]"):format(nOk, nEchec))
	return fin()
end

-- =========================================================== CONSTRUCTION
local function couleur(h) return Color3.fromHex(h) end

-- Cree une piece dans le repere local `base` (celui de l'ancienne Part : x largeur, y hauteur, z epaisseur).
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
	p.Massless = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Color = col
	p.Material = mat
	p.Parent = parent
	return p
end

-- Herse des navires : bois sombre a barreaux, deux bandes de fer, poutres haut et bas. 25 pieces. Barreaux de 2,0 espaces de 1,75 : un perso (2 de large) ne passe pas.
local function construireHerse(modele, base, W, H, T, fz)
	local bois1, bois2 = couleur("#4A3424"), couleur("#41301F")
	local fer = couleur("#2D2F33")
	piece(modele, base, "Poutre_Haut", W, 1.8, T, 0, H / 2 - 0.9, 0, couleur("#3B2A1F"), Enum.Material.Wood)
	piece(modele, base, "Poutre_Bas", W, 1.4, T, 0, -H / 2 + 0.7, 0, fer, Enum.Material.Metal)
	local yb, yt = -H / 2 + 1.4, H / 2 - 1.8
	local zone = yt - yb
	local n, w = 21, 2.0
	local g = (W - n * w) / (n - 1)
	for i = 1, n do
		local x = -W / 2 + w / 2 + (i - 1) * (w + g)
		piece(modele, base, ("Barreau_%02d"):format(i), w, zone, 0.38, x, (yb + yt) / 2, 0, (i % 2 == 0) and bois1 or bois2, Enum.Material.Wood)
	end
	piece(modele, base, "Bande_Fer_1", W, 0.9, T, 0, yb + zone / 3, 0, fer, Enum.Material.Metal)
	piece(modele, base, "Bande_Fer_2", W, 0.9, T, 0, yb + 2 * zone / 3, 0, fer, Enum.Material.Metal)
	return g
end

-- Rideau de Noel : lattes d'acier, barre rouge en bas avec poignee, caisson sombre en haut, neige sur la barre du haut. 15 pieces.
local function construireNoel(modele, base, W, H, T, fz)
	piece(modele, base, "Neige_Haut", W, 1.2, T, 0, H / 2 - 0.6, 0, couleur("#F3F7FB"), Enum.Material.Snow)
	piece(modele, base, "Barre_Haut", W, 1.6, T, 0, H / 2 - 2.0, 0, couleur("#2B3138"), Enum.Material.Metal)
	local yb, yt = -H / 2 + 1.4, H / 2 - 2.8
	local zone = yt - yb
	piece(modele, base, "Fond_Sombre", W, zone, 0.2, 0, (yb + yt) / 2, -fz * 0.15, couleur("#20262C"), Enum.Material.SmoothPlastic)
	local n = 10
	local h = zone / n
	for i = 1, n do
		local y = yt - h / 2 - (i - 1) * h
		piece(modele, base, ("Latte_%02d"):format(i), W, h - 0.1, 0.3, 0, y, fz * 0.10, (i % 2 == 0) and couleur("#7C8893") or couleur("#8E9AA5"), Enum.Material.Metal) -- 09/12 : CorrugatedMetal n existe pas (relevé par l executant)
	end
	piece(modele, base, "Barre_Bas", W, 1.4, 0.4, 0, -H / 2 + 0.7, 0, couleur("#8E1B1B"), Enum.Material.Metal)
	piece(modele, base, "Poignee", 5, 0.7, T, 0, -H / 2 + 0.7, 0, couleur("#D9DDE1"), Enum.Material.Metal)
end

-- Mesure par rayons : combien du plan avant du rideau LEVE se verrait depuis la chaussee.
-- Origines : 4 distances (12, 40, 80, 118 depuis la facade, vers l'axe de la rue) x 5 decalages en x (-60 a 60), a 5 studs de haut.
-- Cibles : grille 13 x 7 sur le plan avant (0,27 devant le rideau). Les pieces du rideau (CanQuery faux) n'arretent pas les rayons : on mesure ce qui est devant.
local function rayonLibre(o, cible, base)
	-- vrai si rien de visible (transparence < 0,95) n'est entre l'origine et la cible ; les pieces invisibles (Bounds, reperes) sont traversees
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local filtre = table.clone(base)
	for _ = 1, 12 do
		params.FilterDescendantsInstances = filtre
		local r = workspace:Raycast(o, cible - o, params)
		if r == nil or (r.Position - cible).Magnitude < 0.05 then return true end
		if r.Instance:IsA("BasePart") and r.Instance.Transparency >= 0.95 then
			filtre[#filtre + 1] = r.Instance
		else
			return false
		end
	end
	return false
end

local function mesureVisible(base, W, H, fz, ignorer)
	local filtreBase = ignorer or {}
	local sens = (base.Position.Z > 0) and -1 or 1       -- de la facade vers l'axe de la rue (la rue est centree sur z = 0)
	local total, visibles = 0, 0
	local ymin, ymax = math.huge, -math.huge
	local nx, ny = 13, 7
	local dy = (H - 2) / (ny - 1)
	for iy = 0, ny - 1 do
		local ly = -H / 2 + 1 + iy * dy
		for ix = 0, nx - 1 do
			local lx = -W / 2 + 1 + ix * (W - 2) / (nx - 1)
			local cible = (base * CFrame.new(lx, ly, fz * 0.27)).Position
			local vu = false
			for _, d in { 12, 40, 80, 118 } do
				for _, dx in { -60, -30, 0, 30, 60 } do
					local o = Vector3.new(base.Position.X + dx, 5, base.Position.Z + sens * d)
					total += 1
					if rayonLibre(o, cible, filtreBase) then
						visibles += 1
						vu = true
					end
				end
			end
			if vu then
				ymin = math.min(ymin, ly); ymax = math.max(ymax, ly)
			end
		end
	end
	return visibles, total, ymin, ymax, dy
end

local function comptes(modele)
	local pieces, scripts, lumieres = 0, 0, 0
	for _, d in modele:GetDescendants() do
		if d:IsA("BasePart") then pieces += 1 end
		if d:IsA("LuaSourceContainer") then scripts += 1 end
		if d:IsA("Highlight") or d:IsA("Light") then lumieres += 1 end
	end
	return pieces, scripts, lumieres
end

local dossier = (not DRY_RUN) and dossierSauvegarde(true) or dossierSauvegarde(false)
if not DRY_RUN then waypoint("L682 avant") end

for _, spec in STORES do
	note("--- " .. spec.nom .. " (" .. spec.style .. ")")
	local magasin = trouver(spec.chemin)
	if not check(magasin ~= nil, spec.nom .. " : magasin trouve") then continue end
	local ancien = magasin:FindFirstChild("Shutter")
	if not check(ancien ~= nil, spec.nom .. " : Shutter present") then continue end

	local dejaFait = ancien:IsA("Model") and ancien:GetAttribute(MARQUE) == true
	local sauv = dossier and dossier:FindFirstChild(spec.nom)
	local ref = ancien                                         -- la Part d'origine : ici, ou dans la sauvegarde si deja remplacee
	if dejaFait then
		ref = sauv and sauv:FindFirstChild("Shutter")
		note(spec.nom .. " : rideau deja pose par ce script, il est refait a partir de la Part sauvegardee")
		if not check(ref ~= nil, spec.nom .. " : Part d'origine retrouvee dans la sauvegarde") then continue end
	elseif not check(ancien:IsA("BasePart"), spec.nom .. " : le Shutter actuel est la Part d'origine (" .. ancien.ClassName .. ")") then
		continue
	end

	local base, taille = ref.CFrame, ref.Size
	local W, H, T = taille.X, taille.Y, taille.Z
	local avant = Vector3.new(0, 0, (base.Position.Z > 0) and -1 or 1)      -- vers la rue
	local fz = (base:VectorToObjectSpace(avant).Z > 0) and 1 or -1           -- sens local de la face de la rue
	note(("%s : Part d'origine %.2f x %.2f x %.2f en (%.2f ; %.2f ; %.2f), face de la rue = z local %+d"):format(spec.nom, W, H, T, base.X, base.Y, base.Z, fz))

	-- 1. mesure du rideau leve AVANT (sur le plan avant de l'ancienne Part)
	local v0, t0, ymin, ymax, dy = mesureVisible(base, W, H, fz, { ancien })
	note(("%s : rideau leve, %d rayons sur %d arrivent au plan avant (%.1f %%)"):format(spec.nom, v0, t0, 100 * v0 / t0))
	local besoinCache = (CACHE == "oui") or (CACHE == "auto" and v0 / t0 > SEUIL_VISIBLE)

	-- 2. sauvegarde
	if not DRY_RUN then
		if not dossier then dossier = dossierSauvegarde(true) end
		sauv = dossier:FindFirstChild(spec.nom)
		if not sauv then
			sauv = Instance.new("Folder"); sauv.Name = spec.nom; sauv.Parent = dossier
			local copie = ancien:Clone()
			rangerTags(copie)
			copie.Name = "Shutter"
			copie.Parent = sauv
			sauv:SetAttribute("ParentPath", magasin:GetFullName())
			note(spec.nom .. " : Part d'origine sauvegardee dans " .. sauv:GetFullName())
		else
			note(spec.nom .. " : sauvegarde deja la (la premiere est gardee)")
		end
	end

	-- 3. le nouveau rideau
	local modele = Instance.new("Model")
	modele.Name = "Shutter"
	if spec.style == "herse" then
		local g = construireHerse(modele, base, W, H, T, fz)
		note(("%s : herse, barreaux espaces de %.2f studs"):format(spec.nom, g))
	else
		construireNoel(modele, base, W, H, T, fz)
	end
	local nPieces, nScripts, nLum = comptes(modele)
	check(nPieces >= 10 and nPieces <= MAX_PIECES, ("%s : %d pieces (au plus %d)"):format(spec.nom, nPieces, MAX_PIECES))
	check(nScripts == 0 and nLum == 0, spec.nom .. " : aucun script, aucune lumiere, aucun Highlight")

	-- boite du modele hors du monde : celle que le serveur lit
	local ancre = Instance.new("Folder")
	modele.Parent = ancre
	local bcf, bsz = modele:GetBoundingBox()
	check(math.abs(bsz.X - W) < 0.02 and math.abs(bsz.Y - H) < 0.02 and math.abs(bsz.Z - T) < 0.02,
		("%s : boite du rideau %.2f x %.2f x %.2f = celle de la Part d'origine"):format(spec.nom, bsz.X, bsz.Y, bsz.Z))
	check((bcf.Position - base.Position).Magnitude < 0.05, spec.nom .. " : meme centre que la Part d'origine")

	-- 4. dalle de cache si besoin
	local cacheDesc = nil
	if besoinCache and ymax >= ymin then
		local y0 = math.max(-H / 2, ymin - dy / 2 - 0.2)
		local y1 = math.min(H / 2, ymax + dy / 2 + 0.2)
		cacheDesc = { y0 = y0, y1 = y1 }
		note(("%s : dalle Rideau_Cache prevue de y local %.2f a %.2f (hauteur %.2f), 0,1 d'epaisseur"):format(spec.nom, y0, y1, y1 - y0))
	elseif besoinCache then
		note(spec.nom .. " : cache demande mais rien de visible : pas de dalle")
	else
		note(spec.nom .. " : le rideau leve est deja cache (ou CACHE = non) : pas de dalle")
	end

	if DRY_RUN then
		modele:Destroy(); ancre:Destroy()
		continue
	end

	-- 5. pose : le Model remplace la Part
	modele.Parent = nil
	ancre:Destroy()
	modele:SetAttribute(MARQUE, true)
	for _, c in magasin:GetChildren() do
		if c.Name == "Shutter" or c.Name == "Rideau_Cache" then c:Destroy() end
	end
	modele.Parent = magasin
	if cacheDesc then
		local col, mat = couleur("#3A2A1E"), Enum.Material.WoodPlanks
		if spec.style == "noel" then
			local mur = magasin:FindFirstChild("Facade") and magasin.Facade:FindFirstChild("Facade_Gh")
			col = mur and mur.Color or couleur("#B80D03")
			mat = mur and mur.Material or Enum.Material.Plastic
		end
		local h = cacheDesc.y1 - cacheDesc.y0
		local c = Instance.new("Part")
		c.Name = "Rideau_Cache"
		c.Size = Vector3.new(W, h, 0.1)
		c.CFrame = base * CFrame.new(0, (cacheDesc.y0 + cacheDesc.y1) / 2, fz * 0.34)
		c.Anchored = true; c.CanCollide = false; c.CanTouch = false; c.CanQuery = true; c.CastShadow = false
		c.TopSurface = Enum.SurfaceType.Smooth; c.BottomSurface = Enum.SurfaceType.Smooth
		c.Color = col; c.Material = mat
		c.Parent = magasin
	end

	-- 6. controles apres pose
	local nom = 0
	for _, c in magasin:GetDescendants() do if c.Name == "Shutter" then nom += 1 end end
	check(nom == 1, spec.nom .. " : un seul objet nomme Shutter dans le magasin")
	local nouveau = magasin:FindFirstChild("Shutter", true)
	check(nouveau == modele and nouveau:IsA("Model"), spec.nom .. " : FindFirstChild(\"Shutter\", true) rend le Model")
	local visible = false
	local ancrees, collisionOK = true, true
	for _, d in modele:GetDescendants() do
		if d:IsA("BasePart") then
			if d.Transparency < 1 then visible = true end
			if not d.Anchored then ancrees = false end
			if d.CanCollide then collisionOK = false end
		end
	end
	check(visible, spec.nom .. " : au moins une piece visible (le gris de secours du code s'efface)")
	check(ancrees and collisionOK, spec.nom .. " : pieces ancrees, CanCollide faux au repos (comme la Part)")
	local bcf2, bsz2 = modele:GetBoundingBox()
	check(math.abs(bsz2.Y - H) < 0.02 and (bcf2.Position - base.Position).Magnitude < 0.05,
		("%s : boite posee dans le magasin : hauteur de chute %.2f (attendu %.2f), centre a %.3f"):format(spec.nom, bsz2.Y, H, (bcf2.Position - base.Position).Magnitude))
	local v1, t1 = mesureVisible(base, W, H, fz, { modele })
	check(v1 / t1 <= SEUIL_VISIBLE, ("%s : rideau leve apres pose : %d rayons sur %d arrivent au plan avant (%.1f %%, seuil %.0f %%)"):format(spec.nom, v1, t1, 100 * v1 / t1, 100 * SEUIL_VISIBLE))
	local pivotAttr = magasin:GetAttribute("ShutterClosedPivot")
	note(spec.nom .. " : ShutterClosedPivot " .. (pivotAttr ~= nil and "present, non touche" or "absent en Edit (le serveur le pose au Play), non touche"))
end

if not DRY_RUN then waypoint("L682 apres") end
note(("[L682] termine : %d [OK], %d [ECHEC]%s"):format(nOk, nEchec, DRY_RUN and " (DRY_RUN : relancer avec DRY_RUN = false pour ecrire)" or ""))
return fin()
