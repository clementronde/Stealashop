--!nocheck
-- L-679 / MAP-020 (09/12) : les points des vigiles de nuit des zones 1, 2 et 3 (marche, pirate, Noel), tels que L-679 les decrit.
-- Par zone : 9 points `NightPatrol` (Part 3 x 0,2 x 3 au sol, ancree, CanCollide faux, invisible, attribut Zone) :
--   Magasin A (le plus proche du lobby ; a egalite de x : celui du nord, z > 0) : NightPatrol_Z<n>_MagasinA_01 a _04 aux 4 coins exterieurs, dans l'ordre du tour
--     (01 avant-gauche, 02 avant-droit, 03 arriere-droit, 04 arriere-gauche, gauche et droite vus de la rue, face au magasin), Route = "Z<n>_MagasinA", Mode = "Loop" ;
--   Magasin B : pareil, Route = "Z<n>_MagasinB" ;
--   Milieu de la route : NightPatrol_Z<n>_Milieu_01, Route = "Z<n>_Milieu", Mode = "Post", Look = cap vers le NightWall (Orientation Y de la piece recopiee dans Look).
--   Pause = 2,5 s sur les coins (entre les 2 et 3 s de Night.RoutePauseMin / Max).
-- Les coins sont a environ 5 studs des murs (6 des Bounds), jamais dans Bounds. Chaque point est cherche autour de sa place nominale (anneaux de 1,5 stud jusqu'a 7) :
--   sol present (a +-3 de la chaussee, pas d'eau ni de vide), rien (piece visible ou solide) dans un cylindre de rayon 2,6 entre +0,8 et +6 au-dessus du sol.
-- Si un magasin n'a pas de tour libre (falaise, eau, voisin colle, chemin impossible) : variante de L-679, seulement 01 et 02 devant, Mode = "PingPong" sur 01. Dit dans le rapport.
-- Chemins : PathfindingService (rayon 2,5, hauteur 6,5, sans saut) entre deux points qui se suivent ; accepte si Success, trajet <= 1,6 x la ligne droite + 8, aucun
--   point de passage dans un Bounds. Si le service ne repond pas en Edit (essai de verification), repli : la ligne droite echantillonnee tous les 2 studs (meme test que les points).
-- Anciens points : tous les NightPatrol (tag) de la zone (attribut Zone = n, ou dans Workspace/Map/Zone_n), hors Greybox des zones 4 a 6, hors _PROTO_*, sont retires SEULEMENT en
--   ecriture, et seulement si les 3 rondes de la zone sont valides ; ils sont gardes dans ServerStorage/MapBackups/2026-12-09_l679_nightpatrol/Zone_<n>/.
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, apres l'accord du Chef. DRY_RUN = true par defaut (rien n'est ecrit, tout est mesure et liste).
-- RESTAURER = true : retire les dossiers Workspace/Map/Zone_n/Rondes_Nuit de ce script et remet les anciens points (tags compris) depuis la sauvegarde.
-- Zones 4 a 6 : non traitees (la 4 n'est pas encore dans Map, MAP-015 ; les 5 et 6 n'existent pas). Jamais touches : Lighting, magasins, Bounds, _PROTO_*.

local DRY_RUN = true
local RESTAURER = false

local DATE = "2026-12-09"
local ETIQUETTE = "l679_nightpatrol"
local DEV_PLACE_ID = 131580149465482
local ZONES = { 1, 2, 3 }
local MARGE = 6          -- des Bounds (environ 5 des murs)
local RAYON_RECHERCHE = 7
local PAS_RECHERCHE = 1.5
local PAUSE_COIN = 2.5
local RAYON_AGENT, HAUTEUR_AGENT = 2.5, 6.5
local MARQUE = "L679_Rondes"
local TAG = "NightPatrol"

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local nOk, nEchec = 0, 0
local function check(cond, msg)
	if cond then nOk += 1; note("[OK] " .. msg) else nEchec += 1; note("[ECHEC] " .. msg) end
	return cond
end

if game.PlaceId ~= DEV_PLACE_ID then
	note(("[L679] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local SS = game:GetService("ServerStorage")
local CS = game:GetService("ChangeHistoryService")
local CollectionService = game:GetService("CollectionService")
local PathfindingService = game:GetService("PathfindingService")
local function waypoint(s) pcall(function() CS:SetWaypoint(s) end) end
note(("[L679] points NightPatrol des zones 1 a 3 : %s%s"):format(RESTAURER and "RESTAURER" or "pose", DRY_RUN and " en DRY_RUN (rien n'est ecrit)" or " en ECRITURE"))

local map = workspace:FindFirstChild("Map")
if not map then note("ARRET : Workspace/Map introuvable."); return fin() end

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
local function chemin(inst)   -- "Workspace.Greybox.Corridor.Zone_1"
	return inst:GetFullName()
end
local function resoudre(nom)
	local c = game
	for seg in string.gmatch(nom, "[^%.]+") do
		c = c and c:FindFirstChild(seg)
	end
	return c
end

-- les points d'avant : tout NightPatrol (tag) de la map jouee pour la zone n, hors nos nouveaux points
local function anciensPoints(n)
	local liste = {}
	local zoneMap = map:FindFirstChild("Zone_" .. n)
	for _, p in CollectionService:GetTagged(TAG) do
		if p:IsDescendantOf(workspace) and not p:GetAttribute(MARQUE) then
			local enZone = (p:GetAttribute("Zone") == n) or (zoneMap ~= nil and p:IsDescendantOf(zoneMap))
			local travail = false
			local x = p
			while x and x ~= workspace do
				if string.sub(x.Name, 1, 1) == "_" then travail = true end
				x = x.Parent
			end
			if enZone and not travail then liste[#liste + 1] = p end
		end
	end
	return liste
end

-- =========================================================== RESTAURER
if RESTAURER then
	local dossier = dossierSauvegarde(false)
	waypoint("L679 avant restauration")
	for _, n in ZONES do
		local zoneMap = map:FindFirstChild("Zone_" .. n)
		local d = zoneMap and zoneMap:FindFirstChild("Rondes_Nuit")
		if d and d:GetAttribute(MARQUE) then
			note(("Zone %d : dossier Rondes_Nuit (%d points) %s"):format(n, #d:GetChildren(), DRY_RUN and "serait retire" or "retire"))
			if not DRY_RUN then d:Destroy() end
		end
		local sauv = dossier and dossier:FindFirstChild("Zone_" .. n)
		if sauv then
			for _, c in sauv:GetChildren() do
				local parentPath = c:GetAttribute("ParentPath")
				local parent = type(parentPath) == "string" and resoudre(parentPath) or nil
				if parent then
					note(("Zone %d : %s remis dans %s%s"):format(n, c.Name, parentPath, DRY_RUN and " (simule)" or ""))
					if not DRY_RUN then
						local copie = c:Clone()
						local tags = copie:GetAttribute("TagsSauvegarde")
						if type(tags) == "string" then
							for t in string.gmatch(tags, "[^,]+") do CollectionService:AddTag(copie, t) end
						end
						copie:SetAttribute("TagsSauvegarde", nil)
						copie:SetAttribute("ParentPath", nil)
						copie.Parent = parent
					end
				else
					check(false, ("Zone %d : %s : parent %s introuvable"):format(n, c.Name, tostring(parentPath)))
				end
			end
		else
			note(("Zone %d : pas de sauvegarde de points"):format(n))
		end
	end
	waypoint("L679 apres restauration")
	note(("[L679] RESTAURER termine : %d [OK], %d [ECHEC]"):format(nOk, nEchec))
	return fin()
end

-- =========================================================== MESURES
local RP_SOL = RaycastParams.new()
RP_SOL.FilterType = Enum.RaycastFilterType.Exclude
RP_SOL.RespectCanCollide = true
RP_SOL.IgnoreWater = true
local OP = OverlapParams.new()
OP.FilterType = Enum.RaycastFilterType.Exclude
OP.FilterDescendantsInstances = {}

local function solEn(x, z)
	local r = workspace:Raycast(Vector3.new(x, 14, z), Vector3.new(0, -60, 0), RP_SOL)
	if r then return r.Position.Y end
	return nil
end

-- boites Bounds des magasins (en monde, alignees sur les axes) de la zone
local function boite(part)
	local cf, s = part.CFrame, part.Size
	local minX, maxX, minZ, maxZ = math.huge, -math.huge, math.huge, -math.huge
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			local p = cf:PointToWorldSpace(Vector3.new(sx * s.X / 2, 0, sz * s.Z / 2))
			minX = math.min(minX, p.X); maxX = math.max(maxX, p.X)
			minZ = math.min(minZ, p.Z); maxZ = math.max(maxZ, p.Z)
		end
	end
	return { minX = minX, maxX = maxX, minZ = minZ, maxZ = maxZ, cx = (minX + maxX) / 2, cz = (minZ + maxZ) / 2 }
end
local function dansBoite(b, x, z, m)
	return x > b.minX - m and x < b.maxX + m and z > b.minZ - m and z < b.maxZ + m
end

-- Un point est libre : sol a chaussee +-3, hors de tout Bounds (+3), et rien dans le cylindre de l'agent.
local function libre(x, z, boites, chausseeY)
	local gy = solEn(x, z)
	if gy == nil then return false, "vide ou eau" end
	if math.abs(gy - chausseeY) > 3 then return false, ("sol a y %.1f (chaussee %.1f)"):format(gy, chausseeY) end
	for _, b in boites do
		if dansBoite(b, x, z, 3) then return false, "trop pres d'un Bounds" end
	end
	local parts = workspace:GetPartBoundsInBox(CFrame.new(x, gy + 3.4, z), Vector3.new(2 * 2.6, 5.2, 2 * 2.6), OP)
	for _, p in parts do
		if p:IsA("BasePart") and (p.CanCollide or p.Transparency < 0.95) and not CollectionService:HasTag(p, TAG) then
			return false, "decor : " .. p:GetFullName()
		end
	end
	return true, gy
end

-- Cherche le point libre le plus proche de la place nominale.
local ANNEAUX = {}
do
	local lst = {}
	local k = math.floor(RAYON_RECHERCHE / PAS_RECHERCHE)
	for i = -k, k do
		for j = -k, k do
			local dx, dz = i * PAS_RECHERCHE, j * PAS_RECHERCHE
			local d = math.sqrt(dx * dx + dz * dz)
			if d <= RAYON_RECHERCHE + 0.01 then lst[#lst + 1] = { dx, dz, d } end
		end
	end
	table.sort(lst, function(a, b) return a[3] < b[3] end)
	ANNEAUX = lst
end
local function chercher(x0, z0, boites, chausseeY, accepte)
	local derniere = nil
	for _, o in ANNEAUX do
		local x, z = x0 + o[1], z0 + o[2]
		if accepte == nil or accepte(x, z) then
			local ok, gy = libre(x, z, boites, chausseeY)
			if ok then return x, z, gy, o[3] end
			derniere = gy
		end
	end
	return nil, nil, nil, derniere
end

-- Ligne droite echantillonnee tous les 2 studs : sol continu, rien dans le cylindre, hors Bounds.
local function ligneLibre(a, b, boites, chausseeY)
	local d = (Vector3.new(b.X, 0, b.Z) - Vector3.new(a.X, 0, a.Z))
	local longueur = d.Magnitude
	local n = math.max(1, math.ceil(longueur / 2))
	local precedent = nil
	for i = 0, n do
		local x, z = a.X + d.X * i / n, a.Z + d.Z * i / n
		local ok, gy = libre(x, z, boites, chausseeY)
		if not ok then return false, gy end
		if precedent and math.abs(gy - precedent) > 1.6 then return false, "marche de plus de 1,6" end
		precedent = gy
	end
	return true
end

-- PathfindingService : disponible en Edit ?
local pathDispo = nil     -- nil : pas encore essaye ; true / false
local function calculerChemin(a, b)
	local path = PathfindingService:CreatePath({ AgentRadius = RAYON_AGENT, AgentHeight = HAUTEUR_AGENT, AgentCanJump = false, AgentCanClimb = false, WaypointSpacing = 6 })
	local ok, err = pcall(function() path:ComputeAsync(a + Vector3.new(0, 1.5, 0), b + Vector3.new(0, 1.5, 0)) end)
	if not ok then return nil, "erreur " .. tostring(err) end
	if path.Status ~= Enum.PathStatus.Success then return nil, tostring(path.Status) end
	local pts = path:GetWaypoints()
	local long = 0
	for i = 2, #pts do long += (pts[i].Position - pts[i - 1].Position).Magnitude end
	return { pts = pts, longueur = long }
end
local function verifierPathfinding(a, b)    -- essai sur deux points de la chaussee, une fois
	if pathDispo ~= nil then return pathDispo end
	local r, err = calculerChemin(a, b)
	pathDispo = r ~= nil
	note(pathDispo and "[INFO] PathfindingService repond en Edit : les chemins sont verifies par lui"
		or ("[INFO] PathfindingService ne repond pas en Edit (" .. tostring(err) .. ") : repli sur la ligne droite echantillonnee tous les 2 studs"))
	return pathDispo
end

-- Un segment A -> B : (ok, texte)
local function segmentLibre(a, b, boites, chausseeY)
	local droite = (Vector3.new(b.X, 0, b.Z) - Vector3.new(a.X, 0, a.Z)).Magnitude
	if pathDispo then
		local r, err = calculerChemin(a, b)
		if r == nil then return false, "pas de chemin (" .. tostring(err) .. ")" end
		for _, w in r.pts do
			for _, bx in boites do
				if dansBoite(bx, w.Position.X, w.Position.Z, -0.5) then return false, "le chemin passe dans un Bounds" end
			end
		end
		if r.longueur > 1.6 * droite + 8 then return false, ("chemin de %.0f pour %.0f en ligne droite"):format(r.longueur, droite) end
		return true, ("chemin %.0f / droite %.0f"):format(r.longueur, droite)
	end
	local ok, why = ligneLibre(a, b, boites, chausseeY)
	if not ok then return false, tostring(why) end
	return true, ("ligne libre %.0f"):format(droite)
end

-- =========================================================== NightWall
local function murDeNuit(n)
	local liste = {}
	for _, w in CollectionService:GetTagged("NightWall") do
		if w:IsA("PVInstance") and w:IsDescendantOf(map) then liste[#liste + 1] = w end
	end
	table.sort(liste, function(a, b) return a.Name < b.Name end)
	for _, w in liste do
		if w:GetAttribute("Zone") == n then return w end
	end
	return liste[1]
end

-- Rayon libre en ignorant les pieces invisibles et les arches ZoneGate.
local function rayonLibre(o, cible)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local filtre = {}
	for _, g in CollectionService:GetTagged("ZoneGate") do filtre[#filtre + 1] = g end
	for _ = 1, 12 do
		params.FilterDescendantsInstances = filtre
		local r = workspace:Raycast(o, cible - o, params)
		if r == nil or (r.Position - cible).Magnitude < 0.2 then return true end
		if r.Instance:IsA("BasePart") and r.Instance.Transparency >= 0.95 then
			filtre[#filtre + 1] = r.Instance
		else
			return false, r.Instance
		end
	end
	return false
end

-- =========================================================== TRAVAIL PAR ZONE
local nouveaux = {}     -- zone -> liste { nom, pos, cf, attrs }
local aSupprimer = {}   -- zone -> anciens points
local zoneValide = {}

for _, n in ZONES do
	note(("=== Zone %d"):format(n))
	local magasins = {}
	for _, s in CollectionService:GetTagged("NPCStore") do
		if s:IsA("Model") and s:IsDescendantOf(map) and s:GetAttribute("Zone") == n then magasins[#magasins + 1] = s end
	end
	if not check(#magasins == 2, ("zone %d : 2 magasins NPCStore trouves (%d)"):format(n, #magasins)) then continue end
	local liste = {}
	for _, s in magasins do
		local b = s:FindFirstChild("Bounds")
		if b and b:IsA("BasePart") then liste[#liste + 1] = { magasin = s, b = boite(b) } end
	end
	if not check(#liste == 2, ("zone %d : les 2 magasins ont un Bounds"):format(n)) then continue end
	table.sort(liste, function(p, q)
		if math.abs(p.b.cx - q.b.cx) > 1 then return p.b.cx < q.b.cx end
		return p.b.cz > q.b.cz
	end)
	local boites = { liste[1].b, liste[2].b }
	local cx = (liste[1].b.cx + liste[2].b.cx) / 2
	local chausseeY = solEn(cx, 0)
	if not check(chausseeY ~= nil, ("zone %d : sol de la chaussee trouve en (%.1f ; 0)"):format(n, cx)) then continue end
	note(("zone %d : chaussee a y %.2f ; A = %s (x %.1f, z %.1f) ; B = %s (x %.1f, z %.1f)"):format(n, chausseeY,
		liste[1].magasin.Name, liste[1].b.cx, liste[1].b.cz, liste[2].magasin.Name, liste[2].b.cx, liste[2].b.cz))
	local pts = {}
	local routesOk = 0
	local milieuPos = nil

	-- le milieu de la route d'abord (il sert d'essai pour PathfindingService)
	local meilleur, scoreMax = nil, -1
	local mur = murDeNuit(n)
	local cibles = {}
	if mur then
		local bcf, bsz = mur:GetBoundingBox()
		local monte = mur:GetAttribute("RiseHeight")
		local xFace = bcf.Position.X + bsz.X / 2 + 2
		for _, dz in { -20, -10, 0, 10, 20 } do cibles[#cibles + 1] = Vector3.new(xFace, chausseeY + 4, dz) end
		note(("zone %d : NightWall %s, face couloir a x %.1f (RiseHeight %s)"):format(n, mur.Name, xFace - 2, tostring(monte)))
	else
		check(false, ("zone %d : aucun NightWall trouve dans Map"):format(n))
	end
	local function scoreLOS(x, z, gy)
		local s = 0
		for _, c in cibles do
			if rayonLibre(Vector3.new(x, gy + 4, z), c) then s += 1 end
		end
		return s
	end
	for _, dz in { 0, 3, -3, 6, -6, 9, -9 } do
		local x, z, gy = chercher(cx, dz, boites, chausseeY, function(_, zz) return math.abs(zz) <= 12 end)
		if x then
			local s = scoreLOS(x, z, gy)
			if s > scoreMax then scoreMax = s; meilleur = { x = x, z = z, gy = gy } end
			if s == #cibles then break end
		end
	end
	if meilleur then
		milieuPos = Vector3.new(meilleur.x, meilleur.gy, meilleur.z)
		note(("zone %d : milieu de la route en (%.2f ; %.2f), vue sur le mur : %d rayons sur %d"):format(n, meilleur.x, meilleur.z, scoreMax, #cibles))
		verifierPathfinding(milieuPos, milieuPos + Vector3.new(24, 0, 0))
	else
		check(false, ("zone %d : aucun point libre pour le milieu de la route"):format(n))
	end

	-- les deux magasins
	local etiquettes = { "MagasinA", "MagasinB" }
	for i, entree in liste do
		local b = entree.b
		local versRue = (b.cz > 0) and -1 or 1            -- sens z de la facade vers la rue
		-- vu de la rue, face au magasin : f = -versRue en z ; droite = f x haut = (-f.z, 0, 0)
		local fz = -versRue
		local droiteX = -fz                               -- +1 : la droite est du cote +x
		local demiX = (b.maxX - b.minX) / 2 + MARGE
		local demiZ = (b.maxZ - b.minZ) / 2 + MARGE
		local xD, xG = b.cx + droiteX * demiX, b.cx - droiteX * demiX
		local zAv, zAr = b.cz + versRue * demiZ, b.cz - versRue * demiZ
		local nominaux = { { xG, zAv, "avant-gauche" }, { xD, zAv, "avant-droit" }, { xD, zAr, "arriere-droit" }, { xG, zAr, "arriere-gauche" } }
		local trouves = {}
		local manque = {}
		for k, nom in nominaux do
			local x, z, gy, d = chercher(nom[1], nom[2], boites, chausseeY)
			if x then
				trouves[k] = Vector3.new(x, gy, z)
				note(("  %s %s : point (%.2f ; %.2f), decale de %.1f de sa place nominale"):format(etiquettes[i], nom[3], x, z, d))
			else
				manque[#manque + 1] = nom[3]
				note(("  %s %s : AUCUN point libre pres de (%.1f ; %.1f) : %s"):format(etiquettes[i], nom[3], nom[1], nom[2], tostring(d)))
			end
		end
		local mode, utiles = nil, nil
		if #manque == 0 then
			local tourOk = true
			if milieuPos then verifierPathfinding(milieuPos, milieuPos + Vector3.new(24, 0, 0)) end
			for k = 1, 4 do
				local a, c = trouves[k], trouves[k % 4 + 1]
				local ok, txt = segmentLibre(a, c, boites, chausseeY)
				note(("  %s segment %d -> %d : %s (%s)"):format(etiquettes[i], k, k % 4 + 1, ok and "libre" or "BLOQUE", txt))
				if not ok then tourOk = false end
			end
			if tourOk then mode, utiles = "Loop", { 1, 2, 3, 4 } end
		end
		if mode == nil then
			note(("  %s : pas de tour libre (%s) -> variante 01-02 en PingPong devant le magasin"):format(etiquettes[i], (#manque > 0) and ("pas de place : " .. table.concat(manque, ", ")) or "chemin bloque"))
			if trouves[1] and trouves[2] then
				local ok, txt = segmentLibre(trouves[1], trouves[2], boites, chausseeY)
				note(("  %s segment 01 -> 02 devant : %s (%s)"):format(etiquettes[i], ok and "libre" or "BLOQUE", txt))
				if ok then mode, utiles = "PingPong", { 1, 2 } end
			end
		end
		if mode then
			routesOk += 1
			for idx, k in utiles do
				local p = trouves[k]
				local suivant = trouves[utiles[idx % #utiles + 1]]
				local cf = CFrame.lookAt(Vector3.new(p.X, p.Y + 0.1, p.Z), Vector3.new(suivant.X, p.Y + 0.1, suivant.Z))
				pts[#pts + 1] = {
					nom = ("NightPatrol_Z%d_%s_%02d"):format(n, etiquettes[i], idx),
					pos = p, cf = cf,
					attrs = { Zone = n, Route = ("Z%d_%s"):format(n, etiquettes[i]), Mode = mode, Pause = PAUSE_COIN },
					route = etiquettes[i], mode = mode,
				}
			end
		else
			check(false, ("zone %d %s : aucune ronde possible"):format(n, etiquettes[i]))
		end
	end

	-- le point du milieu (Post)
	if milieuPos and mur then
		local d = Vector3.new(mur:GetPivot().Position.X - milieuPos.X, 0, mur:GetPivot().Position.Z - milieuPos.Z)
		local cap = math.deg(math.atan2(-d.X, -d.Z))
		local cf = CFrame.new(milieuPos.X, milieuPos.Y + 0.1, milieuPos.Z) * CFrame.fromOrientation(0, math.rad(cap), 0)
		local oy = math.round(select(2, cf:ToOrientation()) * 1800 / math.pi) / 10   -- Orientation Y en degres, 0,1 pres
		pts[#pts + 1] = {
			nom = ("NightPatrol_Z%d_Milieu_01"):format(n),
			pos = milieuPos, cf = cf,
			attrs = { Zone = n, Route = ("Z%d_Milieu"):format(n), Mode = "Post", Look = oy },
			route = "Milieu", mode = "Post",
		}
		routesOk += 1
		note(("zone %d : Milieu tourne vers le NightWall, Orientation Y = Look = %.1f"):format(n, oy))
	end

	nouveaux[n] = pts
	zoneValide[n] = (routesOk == 3)
	aSupprimer[n] = anciensPoints(n)
	note(("zone %d : %d points a poser (%d rondes sur 3) ; %d anciens points NightPatrol a retirer"):format(n, #pts, routesOk, #aSupprimer[n]))
	for _, a in aSupprimer[n] do note("    ancien : " .. chemin(a)) end
	-- restes nommes NightPatrol_* mais sans le tag : inertes pour le code, laisses en place
	local zm = map:FindFirstChild("Zone_" .. n)
	if zm then
		local sansTag = 0
		for _, d in zm:GetDescendants() do
			if d:IsA("BasePart") and string.match(d.Name, "^NightPatrol_") and not CollectionService:HasTag(d, TAG) and not d:GetAttribute(MARQUE) then sansTag += 1 end
		end
		if sansTag > 0 then note(("zone %d : %d pieces nommees NightPatrol_* SANS tag dans Map/Zone_%d (inertes, non touchees)"):format(n, sansTag, n)) end
	end
end

if DRY_RUN then
	local total = 0
	for _, n in ZONES do total += #(nouveaux[n] or {}) end
	note(("[L679] termine en DRY_RUN : %d points prevus, %d [OK], %d [ECHEC] (relancer avec DRY_RUN = false pour ecrire)"):format(total, nOk, nEchec))
	return fin()
end

-- =========================================================== ECRITURE
waypoint("L679 avant")
local dossier = dossierSauvegarde(true)
for _, n in ZONES do
	local pts = nouveaux[n]
	if not pts then continue end
	local zoneMap = map:FindFirstChild("Zone_" .. n)
	if not zoneMap then check(false, ("zone %d : Workspace/Map/Zone_%d introuvable"):format(n, n)); continue end

	-- sauvegarde des anciens points (une fois : la premiere est gardee)
	local sauv = dossier:FindFirstChild("Zone_" .. n)
	if not sauv then
		sauv = Instance.new("Folder"); sauv.Name = "Zone_" .. n; sauv.Parent = dossier
		for _, a in aSupprimer[n] do
			local copie = a:Clone()
			local tags = CollectionService:GetTags(a)
			copie:SetAttribute("TagsSauvegarde", table.concat(tags, ","))
			for _, t in CollectionService:GetTags(copie) do CollectionService:RemoveTag(copie, t) end
			copie:SetAttribute("ParentPath", chemin(a.Parent))
			copie.Name = a.Name
			copie.Parent = sauv
		end
		note(("zone %d : %d anciens points sauvegardes dans %s"):format(n, #aSupprimer[n], sauv:GetFullName()))
	else
		note(("zone %d : sauvegarde des anciens points deja la (la premiere est gardee)"):format(n))
	end

	-- nouveau dossier
	local ancienDossier = zoneMap:FindFirstChild("Rondes_Nuit")
	if ancienDossier then ancienDossier:Destroy() end
	local dos = Instance.new("Folder")
	dos.Name = "Rondes_Nuit"
	dos:SetAttribute(MARQUE, true)
	dos.Parent = zoneMap
	for _, d in pts do
		local p = Instance.new("Part")
		p.Name = d.nom
		p.Size = Vector3.new(3, 0.2, 3)
		p.CFrame = d.cf
		p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
		p.Transparency = 1
		p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
		for k, v in d.attrs do p:SetAttribute(k, v) end
		p:SetAttribute(MARQUE, true)
		p.Parent = dos
		CollectionService:AddTag(p, TAG)
	end

	-- anciens points : retires seulement si les 3 rondes de la zone sont valides
	if zoneValide[n] then
		local nb = 0
		for _, a in aSupprimer[n] do
			if a.Parent then a:Destroy(); nb += 1 end
		end
		note(("zone %d : %d anciens points retires (gardes dans la sauvegarde)"):format(n, nb))
	else
		note(("zone %d : les 3 rondes ne sont pas toutes valides : les anciens points sont GARDES"):format(n))
	end
end

-- =========================================================== CONTROLES
local rayonsLOS = 0
for _, n in ZONES do
	local pts = nouveaux[n]
	if not pts then continue end
	local zoneMap = map:FindFirstChild("Zone_" .. n)
	local dos = zoneMap and zoneMap:FindFirstChild("Rondes_Nuit")
	if not dos then check(false, ("zone %d : dossier Rondes_Nuit absent"):format(n)); continue end
	local magasins = {}
	for _, s in CollectionService:GetTagged("NPCStore") do
		if s:IsA("Model") and s:IsDescendantOf(map) and s:GetAttribute("Zone") == n and s:FindFirstChild("Bounds") then
			magasins[#magasins + 1] = boite(s.Bounds)
		end
	end
	local chausseeY = solEn((magasins[1] and magasins[1].cx) or 0, 0) or 0
	local compte = { MagasinA = 0, MagasinB = 0, Milieu = 0 }
	local tousBons, horsBounds, libres = true, true, true
	for _, p in dos:GetChildren() do
		local ok = p:IsA("BasePart") and p.Size == Vector3.new(3, 0.2, 3) and p.Anchored and not p.CanCollide and p.Transparency == 1
			and CollectionService:HasTag(p, TAG) and p:GetAttribute("Zone") == n and type(p:GetAttribute("Route")) == "string"
		if not ok then tousBons = false end
		local r = string.match(p.Name, "^NightPatrol_Z%d_(%a+)_%d%d$")
		if r then compte[r] = (compte[r] or 0) + 1 else tousBons = false end
		for _, b in magasins do
			if dansBoite(b, p.Position.X, p.Position.Z, 0) then horsBounds = false end
		end
		local gy = solEn(p.Position.X, p.Position.Z)
		local parts = workspace:GetPartBoundsInBox(CFrame.new(p.Position.X, (gy or 0) + 3.4, p.Position.Z), Vector3.new(5.2, 5.2, 5.2), OP)
		for _, q in parts do
			if q:IsA("BasePart") and q ~= p and (q.CanCollide or q.Transparency < 0.95) and not CollectionService:HasTag(q, TAG) then libres = false end
		end
	end
	check(tousBons, ("zone %d : tous les points : Part 3 x 0,2 x 3, ancree, sans collision, invisible, tag %s, attribut Zone, Route"):format(n, TAG))
	check(horsBounds, ("zone %d : aucun point dans un Bounds"):format(n))
	check(libres, ("zone %d : aucun point dans un decor (cylindre de 2,6 de rayon)"):format(n))
	note(("zone %d : points par ronde : A %d, B %d, Milieu %d (total %d)"):format(n, compte.MagasinA, compte.MagasinB, compte.Milieu, #dos:GetChildren()))
	check(compte.Milieu == 1 and (compte.MagasinA == 4 or compte.MagasinA == 2) and (compte.MagasinB == 4 or compte.MagasinB == 2),
		("zone %d : 9 points, ou 7 / 5 avec la variante PingPong d'un magasin ou des deux"):format(n))
	-- la vue du Milieu sur le NightWall
	local milieu = dos:FindFirstChild(("NightPatrol_Z%d_Milieu_01"):format(n))
	local mur = murDeNuit(n)
	if milieu and mur then
		local bcf, bsz = mur:GetBoundingBox()
		local xFace = bcf.Position.X + bsz.X / 2 + 2
		local vus = 0
		for _, dz in { -20, -10, 0, 10, 20 } do
			rayonsLOS += 1
			if rayonLibre(milieu.Position + Vector3.new(0, 3.9, 0), Vector3.new(xFace, chausseeY + 4, dz)) then vus += 1 end
		end
		check(vus >= 3, ("zone %d : le Milieu voit le NightWall : %d rayons sur 5 arrivent devant sa face"):format(n, vus))
		local d = Vector3.new(mur:GetPivot().Position.X - milieu.Position.X, 0, mur:GetPivot().Position.Z - milieu.Position.Z).Unit
		local look = milieu.CFrame.LookVector
		local ecart = math.deg(math.acos(math.clamp(Vector3.new(look.X, 0, look.Z).Unit:Dot(d), -1, 1)))
		check(ecart < 3 and math.abs(milieu.Orientation.Y - (milieu:GetAttribute("Look") or 1e9)) < 0.2,
			("zone %d : le Milieu est tourne vers le mur (ecart %.1f degres) et Look = Orientation Y (%.1f)"):format(n, ecart, milieu.Orientation.Y))
	else
		check(false, ("zone %d : Milieu ou NightWall introuvable pour le controle"):format(n))
	end
	-- les chemins entre points qui se suivent, relus sur les pieces posees
	local routes = {}
	for _, p in dos:GetChildren() do
		local r = p:GetAttribute("Route")
		routes[r] = routes[r] or {}
		table.insert(routes[r], p)
	end
	for r, liste in routes do
		table.sort(liste, function(a, b) return a.Name < b.Name end)
		local mode = liste[1]:GetAttribute("Mode")
		if #liste >= 2 then
			local segs = (mode == "Loop") and #liste or (#liste - 1)
			local bons = 0
			for k = 1, segs do
				local a, c = liste[k], liste[k % #liste + 1]
				local ok = segmentLibre(Vector3.new(a.Position.X, a.Position.Y - 0.1, a.Position.Z), Vector3.new(c.Position.X, c.Position.Y - 0.1, c.Position.Z), magasins, chausseeY)
				if ok then bons += 1 end
			end
			check(bons == segs, ("zone %d ronde %s (%s) : %d segments sur %d libres (%s)"):format(n, r, tostring(mode), bons, segs, pathDispo and "PathfindingService" or "ligne echantillonnee"))
		end
	end
	-- anciens points
	local restes = 0
	for _, a in anciensPoints(n) do
		if not a:IsDescendantOf(dos) then restes += 1 end
	end
	if zoneValide[n] then
		check(restes == 0, ("zone %d : plus aucun ancien point NightPatrol dans la zone"):format(n))
	else
		note(("zone %d : %d anciens points gardes (rondes incompletes)"):format(n, restes))
	end
end
note(("[L679] points tires : %d rayons de vue sur le mur (controle final)"):format(rayonsLOS))
waypoint("L679 apres")
note(("[L679] termine : %d [OK], %d [ECHEC]"):format(nOk, nEchec))
return fin()
