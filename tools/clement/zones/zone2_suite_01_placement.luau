--!nocheck
-- Zone 2 pirate a la suite de la zone 1, phase 2a, script 01 : PLACEMENT (map-zones, 07/12).
-- A lancer en Edit dans le DEV (barre de commande ou MCP), SANS Play, en premier. Rejouable : un 2e lancement ne double rien.
--
-- Ce qu'il fait (et uniquement cela) :
--   1. L'ancien gabarit gris v2 (Workspace/_PROTO_ZONE2_PIRATE, x 5980 a 6260) part dans ServerStorage/MapBackups/2026-12-07_Gabarit_Z2_v2 (jamais supprime).
--   2. Il cree le pilote Workspace/_PROTO_ZONE2_PIRATE_V6 (nom volontairement different : les anciens scripts de gabarit
--      zone2_bateau_gabarit_v1/v2 detruisent _PROTO_ZONE2_PIRATE s'ils sont relances par erreur ; ici ils ne touchent plus rien).
--   3. Il DEPLACE (PivotTo, rien n'est refait) Workspace/_INBOX_CLEMENT/ENV_Z2_Navire_Maillages dans _PROTO_ZONE2_PIRATE_V6/Navires, de sorte que
--      les pivots (centre des deux vitres) soient en (2825, 18, +118,6) pour Navire1 et (2825, 18, -118,6) pour Navire2 (tourne de 180).
--      Salle_Z2 est dans chaque navire : elle suit. La zone 2 va de x = 2640 a 3010 (370).
--   4. Il deplace dans ServerStorage/MapBackups/2026-12-07_Amorce_Port_sous_Z2 ce qui, dans _PROTO_ZONE1_LONG/Amorce_Port et FondEtRessaut,
--      tombe dans l'emprise de la zone 2 et devient faux (mer, plage, silhouettes du port, quai, dalles, bornes, palmiers, poissonnerie,
--      route et trottoir qui continuaient jusqu'a x 2773). Les 3 Langue_Sable (le sable qui s'avance sur la chaussee, valide) sont GARDEES :
--      deplacees dans le pilote V6/Transition_Z1, avec une copie dans la sauvegarde.
--   5. Il liste tout ce qui, hors du pilote V6, touche encore la boite de la zone 2 (lecture seule).
-- Ne touche jamais : _PROTO_ZONE1_LONG240, Lighting, Terrain, les 4 dossiers d'Ironix, Workspace/Map. Aucun script, Highlight ni tag pose.
-- Les tours d'Entree_Londres (x 2631 a 2639,5, z +-130) restent en place, juste avant la limite : DEPLACER_TOURS = true les met aussi en sauvegarde.
local L, LONG = 2640, 370
local XC = L + LONG / 2          -- 2825
local ZV = 118.6
local Y_PIVOT = 18
local DATE = "2026-12-07"
local PILOTE = "_PROTO_ZONE2_PIRATE_V6"
local DEPLACER_TOURS = false
local DEV_PLACE_ID = 131580149465482

local out = {}
local function note(s) table.insert(out, s) end
local function fin()
	local r = table.concat(out, "\n")
	print(r)
	return r
end

if game.PlaceId ~= DEV_PLACE_ID then
	note(("[Z2 suite 01] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end

local SS = game:GetService("ServerStorage")

-- ---------------------------------------------------------------- outils (lecture seule)
local function boite(inst)
	local x0, x1, y0, y1, z0, z1, n = math.huge, -math.huge, math.huge, -math.huge, math.huge, -math.huge, 0
	local function ajoute(p)
		local cf, s = p.CFrame, p.Size
		local hx = math.abs(cf.RightVector.X) * s.X / 2 + math.abs(cf.UpVector.X) * s.Y / 2 + math.abs(cf.LookVector.X) * s.Z / 2
		local hy = math.abs(cf.RightVector.Y) * s.X / 2 + math.abs(cf.UpVector.Y) * s.Y / 2 + math.abs(cf.LookVector.Y) * s.Z / 2
		local hz = math.abs(cf.RightVector.Z) * s.X / 2 + math.abs(cf.UpVector.Z) * s.Y / 2 + math.abs(cf.LookVector.Z) * s.Z / 2
		local c = cf.Position
		x0, x1 = math.min(x0, c.X - hx), math.max(x1, c.X + hx)
		y0, y1 = math.min(y0, c.Y - hy), math.max(y1, c.Y + hy)
		z0, z1 = math.min(z0, c.Z - hz), math.max(z1, c.Z + hz)
		n += 1
	end
	if inst:IsA("BasePart") then ajoute(inst) end
	for _, d in inst:GetDescendants() do
		if d:IsA("BasePart") then ajoute(d) end
	end
	return x0, x1, y0, y1, z0, z1, n
end
local function fmt(x0, x1, y0, y1, z0, z1, n)
	if n == 0 then return "(vide)" end
	return ("%d pieces, x %.1f a %.1f, z %.1f a %.1f, y %.1f a %.1f"):format(n, x0, x1, z0, z1, y0, y1)
end

local mb = SS:FindFirstChild("MapBackups")
if not mb then
	mb = Instance.new("Folder")
	mb.Name = "MapBackups"
	mb.Parent = SS
end
local function sauv(nom)
	local f = mb:FindFirstChild(nom)
	if not f then
		f = Instance.new("Folder")
		f.Name = nom
		f.Parent = mb
	end
	return f
end

local z240 = workspace:FindFirstChild("_PROTO_ZONE1_LONG240")
local n240 = z240 and #z240:GetDescendants() or -1

-- ---------------------------------------------------------------- 1. l'ancien gabarit v2 part en sauvegarde
local ancien = workspace:FindFirstChild("_PROTO_ZONE2_PIRATE")
if ancien then
	local x0, x1, y0, y1, z0, z1, n = boite(ancien)
	ancien.Parent = sauv(DATE .. "_Gabarit_Z2_v2")
	note(("1. ancien gabarit gris v2 deplace dans MapBackups/%s_Gabarit_Z2_v2 : %s"):format(DATE, fmt(x0, x1, y0, y1, z0, z1, n)))
else
	note("1. pas d'ancien gabarit _PROTO_ZONE2_PIRATE dans le Workspace (deja range ou absent).")
end

-- ---------------------------------------------------------------- 2. le pilote
local pilote = workspace:FindFirstChild(PILOTE)
if not pilote then
	pilote = Instance.new("Folder")
	pilote.Name = PILOTE
	pilote.Parent = workspace
end
pilote:SetAttribute("Z2Suite", "phase2a")
pilote:SetAttribute("Note", "Zone 2 pirate a la suite de la zone 1 (MAP-002 phase 2a). Pilote jamais lu par le jeu. Limite zone 1 / zone 2 : x = 2640, longueur 370.")
pilote:SetAttribute("LimiteX", L)
pilote:SetAttribute("LongueurZone", LONG)
local dNav = pilote:FindFirstChild("Navires")
if not dNav then
	dNav = Instance.new("Folder")
	dNav.Name = "Navires"
	dNav.Parent = pilote
end
local dTrans = pilote:FindFirstChild("Transition_Z1")
if not dTrans then
	dTrans = Instance.new("Folder")
	dTrans.Name = "Transition_Z1"
	dTrans.Parent = pilote
end
note("2. pilote : Workspace/" .. PILOTE .. " (Navires, Transition_Z1 ; Sol_Z2 vient du script 02).")

-- ---------------------------------------------------------------- 3. les navires : PivotTo, rien n'est refait
local inbox = workspace:FindFirstChild("_INBOX_CLEMENT")
local neuf = inbox and inbox:FindFirstChild("ENV_Z2_Navire_Maillages")
local deja = dNav:FindFirstChild("ENV_Z2_Navire_Maillages")
local racine
if neuf then
	if deja then
		deja.Parent = sauv(DATE .. "_Navires_ancien_emplacement")
		note("3. un ancien ENV_Z2_Navire_Maillages etait deja dans le pilote : range dans MapBackups/" .. DATE .. "_Navires_ancien_emplacement (le neuf, venu de _INBOX_CLEMENT, le remplace).")
	end
	neuf.Parent = dNav
	racine = neuf
	note("3. ENV_Z2_Navire_Maillages deplace de _INBOX_CLEMENT dans " .. PILOTE .. "/Navires.")
else
	racine = deja
end
if not racine then
	note("3. ARRET : ENV_Z2_Navire_Maillages est introuvable (ni dans _INBOX_CLEMENT ni dans le pilote). Lancer l'assembleur puis relancer ce script.")
	return fin()
end
local n1, n2 = racine:FindFirstChild("Navire1"), racine:FindFirstChild("Navire2")
if not (n1 and n2) then
	note("3. ARRET : Navire1 ou Navire2 manque dans ENV_Z2_Navire_Maillages.")
	return fin()
end
local c1, c2 = n1:GetPivot(), n2:GetPivot()
local p1, p2 = c1.Position, c2.Position
note(("3. pivots avant : Navire1 (%.2f, %.2f, %.2f), Navire2 (%.2f, %.2f, %.2f)"):format(p1.X, p1.Y, p1.Z, p2.X, p2.Y, p2.Z))
local ok = math.abs(p1.Y - Y_PIVOT) < 0.05 and math.abs(p2.Y - Y_PIVOT) < 0.05 and math.abs(p1.Z - ZV) < 0.05 and math.abs(p2.Z + ZV) < 0.05
	and math.abs(p1.X - p2.X) < 0.05 and c1.RightVector.X > 0.99 and c2.RightVector.X < -0.99
if not ok then
	note("3. ARRET : les pivots ne sont pas ceux de l'assembleur (y 18, z +-118,6, meme x, Navire2 tourne de 180). Rien n'a ete deplace.")
	return fin()
end
local dx = XC - p1.X
if math.abs(dx) > 0.001 then
	n1:PivotTo(c1 + Vector3.new(dx, 0, 0))
	n2:PivotTo(c2 + Vector3.new(dx, 0, 0))
end
p1, p2 = n1:GetPivot().Position, n2:GetPivot().Position
note(("   deplacement de %.2f en x ; pivots apres : Navire1 (%.2f, %.2f, %.2f), Navire2 (%.2f, %.2f, %.2f)"):format(dx, p1.X, p1.Y, p1.Z, p2.X, p2.Y, p2.Z))
for i, n in { n1, n2 } do
	local x0, x1, y0, y1, z0, z1, k = boite(n)
	note(("   Navire%d : %s"):format(i, fmt(x0, x1, y0, y1, z0, z1, k)))
	note(("   Navire%d dans la zone [%d, %d] : debordement a l'ouest %.2f, a l'est %.2f (cordage du greement : < 0,2 attendu)"):format(
		i, L, L + LONG, math.max(0, L - x0), math.max(0, x1 - (L + LONG))))
end

-- ---------------------------------------------------------------- 4. l'amorce du port de la zone 1 : ce qui devient faux part en sauvegarde
local zone1 = workspace:FindFirstChild("_PROTO_ZONE1_LONG")
if not zone1 then
	note("4. _PROTO_ZONE1_LONG absent du Workspace : rien a deplacer.")
else
	local bak = sauv(DATE .. "_Amorce_Port_sous_Z2")
	local BAK_AMORCE = bak:FindFirstChild("Amorce_Port")
	if not BAK_AMORCE then
		BAK_AMORCE = Instance.new("Folder")
		BAK_AMORCE.Name = "Amorce_Port"
		BAK_AMORCE.Parent = bak
	end
	local A_DEPLACER = {
		Mer = "mer de 490 x 784 (x 2670 a 3160) qui noierait les navires",
		Plage_Sud = "plage sud (x 2690 a 2830, z -120 a -64) sous le bassin du navire 2",
		Plage_Sud_Fond = "fond de sable (x 2630 a 2830, z -300 a -120) sous le navire 2",
		Trottoir_Nord_Sable = "trottoir de sable nord (z 65 a 120) dans le bassin du navire 1",
		Quai_Planches = "ancien quai (x 2674 a 2700) qui mene a l'ancienne mer",
		Quai_Joint = "joints de l'ancien quai",
		Dalle_Isolee = "dalles qui menent a l'ancien quai",
		Borne_Amarrage = "bornes de l'ancien quai (z 118)",
		Palmier = "palmiers dans les bassins (z +-100)",
		Poissonnerie = "poissonnerie (x 2632 a 2648, z -113) dans le bassin du navire 2",
		Galion_Silhouette = "silhouette de galion (x 2763, z 181) : remplacee par les vrais navires",
		Phare_Silhouette = "silhouette de phare (x 2800, z -160) : dans le navire 2",
		Ecume = "ecume de l'ancienne mer",
	}
	local GARDER = { Langue_Sable = true }
	local amorce = zone1:FindFirstChild("Amorce_Port")
	if not amorce then
		note("4. Amorce_Port absent de _PROTO_ZONE1_LONG (deja traite).")
	else
		local comptes, inconnus, copies = {}, {}, 0
		for _, c in amorce:GetChildren() do
			local nm = c.Name
			if GARDER[nm] then
				local cp = c:Clone()
				local dossierCopie = bak:FindFirstChild("Amorce_Port_gardees_copie")
				if not dossierCopie then
					dossierCopie = Instance.new("Folder")
					dossierCopie.Name = "Amorce_Port_gardees_copie"
					dossierCopie.Parent = bak
				end
				cp.Parent = dossierCopie
				copies += 1
				c.Parent = dTrans
			elseif A_DEPLACER[nm] then
				local x0, x1, _, _, z0, z1, n = boite(c)
				comptes[nm] = comptes[nm] or { n = 0, x0 = math.huge, x1 = -math.huge, z0 = math.huge, z1 = -math.huge, k = 0 }
				local r = comptes[nm]
				r.k += 1
				r.n += n
				r.x0, r.x1, r.z0, r.z1 = math.min(r.x0, x0), math.max(r.x1, x1), math.min(r.z0, z0), math.max(r.z1, z1)
				c.Parent = BAK_AMORCE
			else
				table.insert(inconnus, nm)
			end
		end
		note(("4. Amorce_Port : %d Langue_Sable gardees (deplacees dans %s/Transition_Z1, copie dans MapBackups/%s_Amorce_Port_sous_Z2/Amorce_Port_gardees_copie)"):format(copies, PILOTE, DATE))
		local noms = {}
		for nm in comptes do table.insert(noms, nm) end
		table.sort(noms)
		for _, nm in noms do
			local r = comptes[nm]
			note(("   en sauvegarde : %s x%d (%d pieces, x %.0f a %.0f, z %.0f a %.0f) : %s"):format(nm, r.k, r.n, r.x0, r.x1, r.z0, r.z1, A_DEPLACER[nm]))
		end
		if #inconnus > 0 then
			note("   NON TRAITES (nom inconnu, laisses en place) : " .. table.concat(inconnus, ", "))
		end
	end
	local fer = zone1:FindFirstChild("FondEtRessaut")
	if fer then
		local x0, x1, y0, y1, z0, z1, n = boite(fer)
		fer.Parent = bak
		note(("   en sauvegarde : FondEtRessaut (route Sol_Route et trottoir Sol_Trottoir qui continuaient la rue de la zone 1 jusqu'a x 2773) : %s"):format(fmt(x0, x1, y0, y1, z0, z1, n)))
		note("   (le script 02 pose a la place Route_Transition : 50 studs de route, x 2630 a 2680, avec des taches de sable dessus)")
	else
		note("   FondEtRessaut absent (deja deplace).")
	end
	local tours = zone1:FindFirstChild("Entree_Londres")
	if tours then
		local x0, x1, y0, y1, z0, z1, n = boite(tours)
		if DEPLACER_TOURS then
			tours.Parent = bak
			note(("   en sauvegarde (DEPLACER_TOURS = true) : Entree_Londres : %s"):format(fmt(x0, x1, y0, y1, z0, z1, n)))
		else
			note(("   GARDE en place : Entree_Londres (tours d'horloge a z +-130, entree de Londres de l'ancien plan) : %s ; la limite L = %d est juste derriere. A trancher par Clement : les garder comme porte de sortie du marche ou les remplacer par un portique pirate."):format(
				fmt(x0, x1, y0, y1, z0, z1, n), L))
		end
	end
end

-- ---------------------------------------------------------------- 5. ce qui touche encore la boite de la zone 2 hors du pilote V6 (lecture seule)
local BX0, BX1, BZ = L - 0.001, L + LONG + 30, 320
local intrus, ordre = {}, {}
for _, d in workspace:GetDescendants() do
	if d:IsA("BasePart") and not d:IsA("Terrain") and not d:IsDescendantOf(pilote) then
		local cf, s = d.CFrame, d.Size
		local hx = math.abs(cf.RightVector.X) * s.X / 2 + math.abs(cf.UpVector.X) * s.Y / 2 + math.abs(cf.LookVector.X) * s.Z / 2
		local hz = math.abs(cf.RightVector.Z) * s.X / 2 + math.abs(cf.UpVector.Z) * s.Y / 2 + math.abs(cf.LookVector.Z) * s.Z / 2
		local c = cf.Position
		if c.X + hx > BX0 and c.X - hx < BX1 and c.Z + hz > -BZ and c.Z - hz < BZ and c.Y > -20 and c.Y < 200 then
			local a = d.Parent
			local niveaux = {}
			while a and a ~= workspace do
				table.insert(niveaux, 1, a.Name)
				a = a.Parent
			end
			local cle = table.concat(niveaux, "/", 1, math.min(#niveaux, 2))
			if not intrus[cle] then
				intrus[cle] = { n = 0, x0 = math.huge, x1 = -math.huge }
				table.insert(ordre, cle)
			end
			local r = intrus[cle]
			r.n += 1
			r.x0, r.x1 = math.min(r.x0, c.X - hx), math.max(r.x1, c.X + hx)
		end
	end
end
if #ordre == 0 then
	note(("5. boite x %d a %d, z +-%d : aucune autre piece que celles du pilote V6."):format(L, L + LONG + 30, BZ))
else
	table.sort(ordre)
	note(("5. boite x %d a %d, z +-%d : pieces encore presentes hors du pilote V6 :"):format(L, L + LONG + 30, BZ))
	for _, cle in ordre do
		local r = intrus[cle]
		note(("   %s : %d pieces, x %.1f a %.1f"):format(cle, r.n, r.x0, r.x1))
	end
end

-- ---------------------------------------------------------------- 6. garde-fous
local z240b = workspace:FindFirstChild("_PROTO_ZONE1_LONG240")
local n240b = z240b and #z240b:GetDescendants() or -1
note(("6. _PROTO_ZONE1_LONG240 : %d descendants avant, %d apres (inchange : %s)"):format(n240, n240b, tostring(n240 == n240b)))
note("   Lighting, Terrain, Workspace/Map et les 4 dossiers d'Ironix : non touches. Aucun script, Highlight ni tag pose.")
note("   Etape suivante : zone2_suite_02_sol.luau (sable, route de transition, eau, quais, rivage).")
return fin()
