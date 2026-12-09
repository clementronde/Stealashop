-- l671_z3_magasins.luau : voir docs/claude/taches/L-671.md (ordre, relectures, restauration)
local DRY_RUN = true             -- true : tout est mesure et compte, rien n'est ecrit. false : ecriture (apres relecture de l'executant)
local RESTAURER = false          -- true : remet les modeles de la derniere sauvegarde L671 de ce script a la place des modeles vivants
local AVEC_CHEMINS = true        -- PathfindingService:CreatePath en Edit (vigile, sans saut) ; false si l'outil depasse son delai
local DATE = "2026-12-09"
local DEV_PLACE_ID = 131580149465482

local out = {}
local function note(s) out[#out + 1] = s end
local function fin()
	local r = table.concat(out, "\n")
	print(r)
	return r
end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[L671] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
-- ================= OUTILS COMMUNS L-671 (meme texte dans les 4 scripts) =================
-- Repere du magasin S : x = lateral, y = hauteur (monde), z = profondeur (0 = centre de Bounds, facade en z negatif,
-- fond en z positif), quel que soit le sens du magasin (Kiosque tourne, zone 3 Sud en miroir de position).
-- Grille d'occupation de 0,5 stud : cases bloquees = pieces qui collisionnent entre sol + 0,4 et sol + 8,5 (la taille du vigile),
-- plus la distance de chaque case libre au bloc le plus proche (rayon libre). Un vigile (rayon 2,5) passe ou le rayon libre vaut au moins
-- 2,5 ; la grille a une precision de +-0,25 : le seuil de controle est 2,25 (largeur mesuree 4,5), et les ecarts entre meubles sont aussi
-- mesures exactement (boites alignees) la ou le script les connait.
local PathfindingService = game:GetService("PathfindingService")
local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
local CollectionService = game:GetService("CollectionService")

local CELL = 0.5
local IGNORE_RAYS = {}      -- instances retirees en essai (DRY_RUN) : les rayons les traversent
local SEUIL_GARDE = 2.25    -- rayon libre minimal d'une case pour le vigile (grille a +-0,25 : largeur 5 -> 2,5)
local R_JOUEUR = 1.2        -- rayon libre minimal pour qu'un perso R15 (2 de large) tienne debout
local PORTEE_COLIS = 7.5    -- Balance.Heist.GrabMaxDistance (8) - 0,5
local HAUT_COLIS_MAX = 8    -- hauteur maximale d'un colis au-dessus du sol ou se tient le joueur
local AGENT = { AgentRadius = 2.5, AgentHeight = 8.5, AgentCanJump = true, AgentCanClimb = false, WaypointSpacing = 4 }

local function f1(x) return string.format("%.1f", x) end
local function f2(x) return string.format("%.2f", x) end
local function trouver(chemin)
	local cur = game
	for seg in string.gmatch(chemin, "[^%.]+") do
		cur = cur:FindFirstChild(seg)
		if not cur then return nil end
	end
	return cur
end

-- ---------- sauvegarde et restauration ----------
-- Sauvegarde dans ServerStorage/MapBackups/<DATE>_L671_<etiquette> : un clone de chaque modele donne, tags retires (notes dans l'attribut
-- TagsSauvegarde), chemin d'origine dans l'attribut CheminOrigine. restaurer() remet ces clones a la place des modeles vivants.
local function sauvegarder(etiquette, modeles)
	local mb = SS:FindFirstChild("MapBackups")
	if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
	local base = ("%s_L671_%s"):format(DATE, etiquette)
	local nom, k = base, 1
	while mb:FindFirstChild(nom) do k += 1; nom = base .. "_" .. k end
	local bk = Instance.new("Folder")
	bk.Name = nom
	local nTags = 0
	for _, m in modeles do
		local c = m:Clone()
		if c then
			c:SetAttribute("CheminOrigine", m:GetFullName())
			local tous = c:GetDescendants()
			table.insert(tous, c)
			for _, d in tous do
				local t = CollectionService:GetTags(d)
				if #t > 0 then
					d:SetAttribute("TagsSauvegarde", table.concat(t, ","))
					for _, x in t do CollectionService:RemoveTag(d, x) end
					nTags += 1
				end
			end
			c.Parent = bk
		else
			note("ATTENTION : " .. m:GetFullName() .. " n'est pas clonable (Archivable faux), non sauvegarde.")
		end
	end
	bk.Parent = mb
	note(("sauvegarde : MapBackups/%s (%d descendants, tags retires du clone sur %d objets)."):format(nom, #bk:GetDescendants(), nTags))
	return bk, nom
end

local function restaurer(etiquette)
	local mb = SS:FindFirstChild("MapBackups")
	local base = ("%s_L671_%s"):format(DATE, etiquette)
	local choix
	if mb then
		for _, c in mb:GetChildren() do
			if c.Name:sub(1, #base) == base and (not choix or c.Name > choix.Name) then choix = c end
		end
	end
	if not choix then note("RESTAURER : aucune sauvegarde " .. base .. " dans MapBackups."); return false end
	CS:SetWaypoint("L671 restaurer debut")
	note("RESTAURER depuis MapBackups/" .. choix.Name)
	for _, c in choix:GetChildren() do
		local chemin = c:GetAttribute("CheminOrigine")
		local vivant = chemin and trouver(chemin)
		local pch = chemin and chemin:match("^(.*)%.[^%.]+$")
		local parent = (vivant and vivant.Parent) or (pch and trouver(pch))
		if parent then
			local copie = c:Clone()
			copie:SetAttribute("CheminOrigine", nil)
			local tous = copie:GetDescendants()
			table.insert(tous, copie)
			for _, d in tous do
				local t = d:GetAttribute("TagsSauvegarde")
				if t then
					for tag in string.gmatch(t, "[^,]+") do CollectionService:AddTag(d, tag) end
					d:SetAttribute("TagsSauvegarde", nil)
				end
			end
			if vivant then vivant:Destroy() end
			copie.Parent = parent
			note("   remis : " .. chemin)
		else
			note("   RESTAURER : parent introuvable pour " .. tostring(chemin))
		end
	end
	CS:SetWaypoint("L671 restaurer fin")
	return true
end

-- ---------- repere et boites ----------
local function repere(store)
	local b = store:FindFirstChild("Bounds")
	local w = store:FindFirstChild("Window")
	local bp = b.Position
	local look = b.CFrame.LookVector
	local wp = (w and w:IsA("BasePart")) and w.Position or (bp - look * 78)
	if (bp - wp):Dot(look) < 0 then look = -look end
	local zv = Vector3.new(look.X, 0, look.Z).Unit
	local xv = Vector3.yAxis:Cross(zv)
	return CFrame.fromMatrix(Vector3.new(bp.X, 0, bp.Z), xv, Vector3.yAxis, zv), b.Size.X, b.Size.Z
end

-- boite alignee sur les axes du repere S d'une piece
local function boiteS(inv, part)
	local rel = inv * part.CFrame
	local s = part.Size
	local r, u, l = rel.RightVector, rel.UpVector, rel.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	local p = rel.Position
	return { x0 = p.X - hx, x1 = p.X + hx, y0 = p.Y - hy, y1 = p.Y + hy, z0 = p.Z - hz, z1 = p.Z + hz, part = part }
end
-- union des boites S d'une liste de pieces (nil si vide)
local function unionS(inv, parts)
	local u
	for _, p in parts do
		local b = boiteS(inv, p)
		if not u then u = { x0 = b.x0, x1 = b.x1, y0 = b.y0, y1 = b.y1, z0 = b.z0, z1 = b.z1 }
		else
			u.x0 = math.min(u.x0, b.x0); u.x1 = math.max(u.x1, b.x1)
			u.y0 = math.min(u.y0, b.y0); u.y1 = math.max(u.y1, b.y1)
			u.z0 = math.min(u.z0, b.z0); u.z1 = math.max(u.z1, b.z1)
		end
	end
	return u
end

-- ---------- fonctions pures (testables hors Studio) ----------
-- distance (en cases) de chaque case au bloc le plus proche ; hors grille = bloque ; deux passes de chanfrein (1 ; 1,4142)
local function transformee(bloque, nx, nz)
	local d = table.create(nx * nz, 0)
	for i = 1, nx * nz do d[i] = bloque[i] and 0 or 1e9 end
	local function g(ix, iz)
		if ix < 1 or ix > nx or iz < 1 or iz > nz then return 0 end
		return d[(iz - 1) * nx + ix]
	end
	for iz = 1, nz do
		for ix = 1, nx do
			local i = (iz - 1) * nx + ix
			local v = d[i]
			if v > 0 then
				local a = g(ix - 1, iz) + 1; if a < v then v = a end
				a = g(ix, iz - 1) + 1; if a < v then v = a end
				a = g(ix - 1, iz - 1) + 1.4142; if a < v then v = a end
				a = g(ix + 1, iz - 1) + 1.4142; if a < v then v = a end
				d[i] = v
			end
		end
	end
	for iz = nz, 1, -1 do
		for ix = nx, 1, -1 do
			local i = (iz - 1) * nx + ix
			local v = d[i]
			if v > 0 then
				local a = g(ix + 1, iz) + 1; if a < v then v = a end
				a = g(ix, iz + 1) + 1; if a < v then v = a end
				a = g(ix + 1, iz + 1) + 1.4142; if a < v then v = a end
				a = g(ix - 1, iz + 1) + 1.4142; if a < v then v = a end
				d[i] = v
			end
		end
	end
	return d
end
-- composantes connexes (8 voisins) des cases dont le rayon libre est >= seuil
local function etiqueter(r, nx, nz, seuil)
	local lab = table.create(nx * nz, 0)
	local n = 0
	local pile = {}
	for start = 1, nx * nz do
		if lab[start] == 0 and r[start] >= seuil then
			n += 1
			lab[start] = n
			local top = 1
			pile[1] = start
			while top > 0 do
				local i = pile[top]
				top -= 1
				local ix = (i - 1) % nx + 1
				local iz = (i - 1) // nx + 1
				for dz = -1, 1 do
					for dx = -1, 1 do
						if dx ~= 0 or dz ~= 0 then
							local jx, jz = ix + dx, iz + dz
							if jx >= 1 and jx <= nx and jz >= 1 and jz <= nz then
								local j = (jz - 1) * nx + jx
								if lab[j] == 0 and r[j] >= seuil then
									lab[j] = n
									top += 1
									pile[top] = j
								end
							end
						end
					end
				end
			end
		end
	end
	return lab, n
end

-- ---------- grille d'un magasin ----------
-- ignorer : instances exclues de la grille (sert a simuler un etat "apres" en DRY_RUN)
local function grille(store, ignorer)
	local cf, sx, sz = repere(store)
	local inv = cf:Inverse()
	local fl = store:FindFirstChild("Floor")
	local sol
	if fl and fl:IsA("BasePart") then sol = fl.Position.Y + fl.Size.Y / 2
	else local b = store.Bounds; sol = b.Position.Y - b.Size.Y / 2 end
	local yBas, yHaut = sol + 0.6, sol + 8.5
	local nx, nz = math.ceil(sx / CELL), math.ceil(sz / CELL)
	local x0, z0 = -sx / 2, -sz / 2
	local bloque = table.create(nx * nz, false)
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = ignorer or {}
	op.RespectCanCollide = true
	local parts = workspace:GetPartBoundsInBox(cf * CFrame.new(0, (yBas + yHaut) / 2, 0), Vector3.new(sx + 1, yHaut - yBas, sz + 1), op)
	local boites = {}
	local hs = { yBas + 0.05, (yBas + yHaut) / 2, yHaut - 0.05 }
	for _, p in parts do
		if p.Name == "Bounds" or not p.CanCollide then continue end
		local bx = boiteS(inv, p)
		if bx.y1 < yBas or bx.y0 > yHaut then continue end
		boites[#boites + 1] = bx
		local ix0 = math.max(1, math.floor((bx.x0 - x0) / CELL) + 1)
		local ix1 = math.min(nx, math.ceil((bx.x1 - x0) / CELL))
		local iz0 = math.max(1, math.floor((bx.z0 - z0) / CELL) + 1)
		local iz1 = math.min(nz, math.ceil((bx.z1 - z0) / CELL))
		local pcf, half = p.CFrame, p.Size / 2
		for iz = iz0, iz1 do
			local cz = z0 + (iz - 0.5) * CELL
			for ix = ix0, ix1 do
				local i = (iz - 1) * nx + ix
				if not bloque[i] then
					local cx = x0 + (ix - 0.5) * CELL
					for _, hy in hs do
						local q = pcf:PointToObjectSpace(cf * Vector3.new(cx, hy, cz))
						if math.abs(q.X) <= half.X and math.abs(q.Y) <= half.Y and math.abs(q.Z) <= half.Z then
							bloque[i] = true
							break
						end
					end
				end
			end
		end
	end
	local d = transformee(bloque, nx, nz)
	local r = table.create(nx * nz, -1)
	for i = 1, nx * nz do
		if not bloque[i] then r[i] = (d[i] - 0.5) * CELL end
	end
	return { cf = cf, inv = inv, sx = sx, sz = sz, sol = sol, nx = nx, nz = nz, x0 = x0, z0 = z0, bloque = bloque, r = r, boites = boites }
end
local function celluleDe(G, x, z)
	local ix = math.clamp(math.floor((x - G.x0) / CELL) + 1, 1, G.nx)
	local iz = math.clamp(math.floor((z - G.z0) / CELL) + 1, 1, G.nz)
	return ix, iz
end
local function centreDe(G, ix, iz) return G.x0 + (ix - 0.5) * CELL, G.z0 + (iz - 0.5) * CELL end
local function rayonEn(G, x, z)
	local ix, iz = celluleDe(G, x, z)
	return G.r[(iz - 1) * G.nx + ix]
end
-- case la plus proche de (x, z) dont le rayon libre est >= rmin (et de composante lab[...] == etiquette si donnee), dans maxDist studs
local function plusProche(G, x, z, rmin, maxDist, lab, etiquette)
	local ix0, iz0 = celluleDe(G, x, z)
	local R = math.ceil(maxDist / CELL)
	local best, bix, biz = math.huge, nil, nil
	for iz = math.max(1, iz0 - R), math.min(G.nz, iz0 + R) do
		for ix = math.max(1, ix0 - R), math.min(G.nx, ix0 + R) do
			local i = (iz - 1) * G.nx + ix
			if G.r[i] >= rmin and (not lab or lab[i] == etiquette) then
				local cx, cz = centreDe(G, ix, iz)
				local dd = (cx - x) ^ 2 + (cz - z) ^ 2
				if dd < best then best, bix, biz = dd, ix, iz end
			end
		end
	end
	if bix then return bix, biz, math.sqrt(best) end
	return nil
end
-- passages etroits : cases de rayon libre entre 1,5 et SEUIL_GARDE qui relient deux composantes distinctes (largeur 3 a 4,5)
-- proche : tableau de booleens par case (a 3 studs ou moins d'une route du vigile) ; un passage est "sur route" si une de ses cases l'est
local function goulots(G, lab25, proche)
	local lab15 = etiqueter(G.r, G.nx, G.nz, 1.5)
	local res, vus = {}, {}
	for iz = 1, G.nz do
		for ix = 1, G.nx do
			local i = (iz - 1) * G.nx + ix
			local ri = G.r[i]
			if ri >= 1.5 and ri < SEUIL_GARDE then
				local a, b
				for dz = -6, 6, 2 do
					for dx = -6, 6, 2 do
						local jx, jz = ix + dx, iz + dz
						if jx >= 1 and jx <= G.nx and jz >= 1 and jz <= G.nz then
							local l = lab25[(jz - 1) * G.nx + jx]
							if l > 0 then
								if not a then a = l elseif l ~= a then b = l end
							end
						end
					end
				end
				if a and b then
					local cx, cz = centreDe(G, ix, iz)
					local sur = proche ~= nil and proche[i] == true
					local cle = math.floor(cx / 4) .. "_" .. math.floor(cz / 4) .. (sur and "R" or "P")
					if not vus[cle] then vus[cle] = true; res[#res + 1] = { x = cx, z = cz, r = ri, sur = sur } end
				end
			end
		end
	end
	return res
end

-- ---------- lecture des slots, ronde du code ----------
local function lireSlots(store)
	local t = {}
	for i = 1, 10 do
		t[i] = store:FindFirstChild(("ShelfSlot_%02d"):format(i), true)
	end
	return t
end
local function posDe(a)
	if a:IsA("Attachment") then return a.WorldPosition end
	return a.Position
end
-- Guard/DayPatrol.Points sans points poses : un point devant chaque slot, ShelfOffset (3,5) vers le centre de Bounds, garde a 2 des bords,
-- puis, si la place est prise, direction essayee autour (TURNS), SearchStep 1,5 plus loin, 3 tours
local TURNS = { 0, 45, -45, 90, -90, 135, -135, 180 }
local function pointRonde(G, sS)
	local dx, dz = -sS.X, -sS.Z
	local m = math.sqrt(dx * dx + dz * dz)
	if m < 0.01 then dx, dz, m = 0, 1, 1 end
	dx, dz = dx / m, dz / m
	local function clampXZ(x, z)
		return math.clamp(x, -G.sx / 2 + 2, G.sx / 2 - 2), math.clamp(z, -G.sz / 2 + 2, G.sz / 2 - 2)
	end
	for tour = 0, 3 do
		local dist = 3.5 + tour * 1.5
		for _, ang in TURNS do
			local a = math.rad(ang)
			local ux, uz = dx * math.cos(a) - dz * math.sin(a), dx * math.sin(a) + dz * math.cos(a)
			local x, z = clampXZ(sS.X + ux * dist, sS.Z + uz * dist)
			if rayonEn(G, x, z) >= SEUIL_GARDE then return x, z, true end
		end
	end
	local x, z = clampXZ(sS.X + dx * 3.5, sS.Z + dz * 3.5)
	return x, z, false
end

-- part du tour de ronde ou la lampe (4,8 au-dessus des pieds) voit le colis a 37 studs au plus, ligne libre (pieces solides)
local function partEnVue(G, pointsMonde, colisMonde)
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = IGNORE_RAYS
	rp.RespectCanCollide = true
	local nVu, nTot = 0, 0
	local n = #pointsMonde
	for k = 1, n do
		local a, b = pointsMonde[k], pointsMonde[k % n + 1]
		local len = (b - a).Magnitude
		local pas = math.max(1, math.floor(len / 2))
		for s = 0, pas - 1 do
			local p = a + (b - a) * (s / pas)
			local lampe = Vector3.new(p.X, G.sol + 4.8, p.Z)
			local cible = Vector3.new(colisMonde.X, colisMonde.Y + 1.0, colisMonde.Z)
			nTot += 1
			local v = cible - lampe
			if v.Magnitude <= 37 then
				local hit = workspace:Raycast(lampe, v, rp)
				if not hit or (hit.Position - lampe).Magnitude >= v.Magnitude - 0.8 then nVu += 1 end
			end
		end
	end
	return nTot > 0 and nVu / nTot or 0
end

-- chemin du vigile (agent du code : rayon 2,5, hauteur 8,5, saut permis, escalade coupee) : statut et longueur
local function cheminLongueur(depart, arrivee)
	local path = PathfindingService:CreatePath(AGENT)
	local ok, err = pcall(function() path:ComputeAsync(depart, arrivee) end)
	if not ok then return "ERREUR " .. tostring(err), nil end
	if path.Status ~= Enum.PathStatus.Success then return tostring(path.Status), nil end
	local wps = path:GetWaypoints()
	local L = 0
	for k = 2, #wps do L += (wps[k].Position - wps[k - 1].Position).Magnitude end
	return "Success", L
end

-- points du chemin PathfindingService (Vector3) ou nil
local function cheminPoints(depart, arrivee)
	local path = PathfindingService:CreatePath(AGENT)
	local ok = pcall(function() path:ComputeAsync(depart, arrivee) end)
	if not ok or path.Status ~= Enum.PathStatus.Success then return nil end
	local pts = {}
	for _, w in path:GetWaypoints() do pts[#pts + 1] = w.Position end
	return pts
end

-- plus court chemin du vigile sur la grille : cases de rayon libre >= SEUIL_GARDE, 8 voisins, un peu de poids contre les cases serrees
-- (le vigile ne rase pas les meubles). Renvoie la liste des indices de cases, ou nil.
local function cheminGrille(G, ix0, iz0, ix1, iz1)
	local nx, nz = G.nx, G.nz
	local r = G.r
	local function libre(ix, iz) return ix >= 1 and ix <= nx and iz >= 1 and iz <= nz and r[(iz - 1) * nx + ix] >= SEUIL_GARDE end
	if not libre(ix0, iz0) or not libre(ix1, iz1) then return nil end
	local depart, but = (iz0 - 1) * nx + ix0, (iz1 - 1) * nx + ix1
	local gcost, pere, ferme = { [depart] = 0 }, {}, {}
	local hf, hi, hn = {}, {}, 0
	local function push(f, i)
		hn += 1
		local k = hn
		hf[k], hi[k] = f, i
		while k > 1 do
			local p = k // 2
			if hf[p] <= hf[k] then break end
			hf[p], hf[k] = hf[k], hf[p]
			hi[p], hi[k] = hi[k], hi[p]
			k = p
		end
	end
	local function pop()
		local f, i = hf[1], hi[1]
		hf[1], hi[1] = hf[hn], hi[hn]
		hf[hn], hi[hn] = nil, nil
		hn -= 1
		local k = 1
		while true do
			local a, b, m = 2 * k, 2 * k + 1, k
			if a <= hn and hf[a] < hf[m] then m = a end
			if b <= hn and hf[b] < hf[m] then m = b end
			if m == k then break end
			hf[m], hf[k] = hf[k], hf[m]
			hi[m], hi[k] = hi[k], hi[m]
			k = m
		end
		return f, i
	end
	local function h(ix, iz)
		local dx, dz = math.abs(ix - ix1), math.abs(iz - iz1)
		return (math.max(dx, dz) + 0.4142 * math.min(dx, dz))
	end
	push(h(ix0, iz0), depart)
	while hn > 0 do
		local _, i = pop()
		if i == but then
			local liste = {}
			local c = i
			while c do liste[#liste + 1] = c; c = pere[c] end
			return liste
		end
		if not ferme[i] then
			ferme[i] = true
			local ix = (i - 1) % nx + 1
			local iz = (i - 1) // nx + 1
			for dz = -1, 1 do
				for dx = -1, 1 do
					if dx ~= 0 or dz ~= 0 then
						local jx, jz = ix + dx, iz + dz
						if libre(jx, jz) and not (dx ~= 0 and dz ~= 0 and (not libre(ix + dx, iz) or not libre(ix, iz + dz))) then
							local j = (jz - 1) * nx + jx
							if not ferme[j] then
								local pas = (dx ~= 0 and dz ~= 0) and 1.4142 or 1
								local gj = gcost[i] + pas * (1 + math.max(0, 3.5 - r[j]) * 0.3)
								if gcost[j] == nil or gj < gcost[j] then
									gcost[j] = gj
									pere[j] = i
									push(gj + h(jx, jz), j)
								end
							end
						end
					end
				end
			end
		end
	end
	return nil
end

-- routes du vigile : spawn -> devant la vitrine, spawn -> chaque point de ronde, chaque point -> le suivant (boucle fermee).
-- Renvoie proche (cases a 3 studs ou moins d'une route), le nombre de routes calculees et la liste de celles qui n'ont pas de chemin.
-- reels : true -> on ajoute les chemins du PathfindingService (agent du code) aux chemins de la grille.
local function routesGardien(G, spawnW, rondeW, devant, reels)
	local nx, nz = G.nx, G.nz
	local route = {}
	local nRoutes, sansChemin = 0, {}
	local function cellule(w)
		local s = G.inv * w
		local ix, iz = celluleDe(G, s.X, s.Z)
		if G.r[(iz - 1) * nx + ix] >= SEUIL_GARDE then return ix, iz end
		local jx, jz = plusProche(G, s.X, s.Z, SEUIL_GARDE, 8)
		return jx, jz
	end
	local function marquerSegment(a, b)
		local sa, sb = G.inv * a, G.inv * b
		local len = math.sqrt((sb.X - sa.X) ^ 2 + (sb.Z - sa.Z) ^ 2)
		local pas = math.max(1, math.ceil(len / (CELL * 0.8)))
		for k = 0, pas do
			local t = k / pas
			local ix, iz = celluleDe(G, sa.X + (sb.X - sa.X) * t, sa.Z + (sb.Z - sa.Z) * t)
			route[(iz - 1) * nx + ix] = true
		end
	end
	local function relier(wa, wb, nom)
		local ax, az = cellule(wa)
		local bx, bz = cellule(wb)
		local ok = false
		if ax and bx then
			local ch = cheminGrille(G, ax, az, bx, bz)
			if ch then
				for _, i in ch do route[i] = true end
				ok = true
			end
		end
		if reels then
			local pts = cheminPoints(wa, wb)
			if pts then
				for k = 2, #pts do marquerSegment(pts[k - 1], pts[k]) end
				ok = true
			end
		end
		if ok then nRoutes += 1 else sansChemin[#sansChemin + 1] = nom end
	end
	if devant then relier(spawnW, devant, "spawn -> vitrine") end
	for k, w in rondeW do relier(spawnW, w, ("spawn -> point %d"):format(k)) end
	local n = #rondeW
	for k = 1, n do relier(rondeW[k], rondeW[k % n + 1], ("point %d -> point %d"):format(k, k % n + 1)) end
	-- cases a 3 studs (6 cases) ou moins d'une route
	local proche = {}
	local R = math.ceil(3 / CELL)
	local nCases = 0
	for i in route do
		nCases += 1
		local ix = (i - 1) % nx + 1
		local iz = (i - 1) // nx + 1
		for dz = -R, R do
			for dx = -R, R do
				if dx * dx + dz * dz <= R * R then
					local jx, jz = ix + dx, iz + dz
					if jx >= 1 and jx <= nx and jz >= 1 and jz <= nz then proche[(jz - 1) * nx + jx] = true end
				end
			end
		end
	end
	return proche, nRoutes, sansChemin, nCases
end

-- ---------- noms des pieces qui serrent un passage ----------
local function nommer(G, x, z, n)
	local liste = {}
	for _, b in G.boites do
		if b.y1 > G.sol + 0.6 and b.y0 < G.sol + 8.5 then
			local dx = math.max(b.x0 - x, 0, x - b.x1)
			local dz = math.max(b.z0 - z, 0, z - b.z1)
			local d = math.sqrt(dx * dx + dz * dz)
			if d < 6 then liste[#liste + 1] = { d = d, p = b.part } end
		end
	end
	table.sort(liste, function(a, c) return a.d < c.d end)
	local noms, vus = {}, {}
	for _, e in liste do
		local pere = e.p.Parent
		local nom = (pere and pere.Name or "?") .. "/" .. e.p.Name
		if not vus[nom] then
			vus[nom] = true
			noms[#noms + 1] = ("%s (%s)"):format(nom, f1(e.d))
			if #noms >= n then break end
		end
	end
	return table.concat(noms, ", ")
end

-- ---------- elargir les passages : deplacer ou raccourcir (mise a l'echelle) les meubles mobiles ----------
local PASSAGE_CIBLE = 5.2      -- largeur libre voulue entre un meuble mobile et ce qui l'entoure
local PASSAGE_CONTACT = 2.0    -- en dessous, deux pieces se touchent ou ne laissent qu'une fente : ce n'est pas un passage (le jeu ne doit pas depasser 2,0 de ce cote)
local KMIN = 0.85              -- un meuble ne rapetisse pas de plus de 15 %
local DEP_MAX = 8              -- un meuble ne se deplace pas de plus de 8 studs

-- spec = { conteneurs = { noms sous Interior dont chaque Model enfant est un meuble mobile }, porte = { noms sous Interior dont les pieces suivent le meuble qui les porte } }
-- ignorer : instances retirees (deja absentes de G)
local function preparerMobiles(store, G, spec, ignorer)
	local it = store:FindFirstChild("Interior")
	local function retiree(p)
		for _, i in ignorer do
			if p == i or p:IsDescendantOf(i) then return true end
		end
		return false
	end
	local mobiles = {}
	for _, cn in spec.conteneurs do
		local c = it and it:FindFirstChild(cn)
		if c then
			for _, m in c:GetChildren() do
				if m:IsA("Model") then mobiles[#mobiles + 1] = { m = m, nom = cn .. "/" .. m.Name, ent = {}, portes = {}, slots = {}, A = 1, tx = 0, tz = 0 } end
			end
		end
	end
	local entrees, parPiece = {}, {}
	for _, b in G.boites do
		local e = { x0 = b.x0, x1 = b.x1, y0 = b.y0, y1 = b.y1, z0 = b.z0, z1 = b.z1, part = b.part }
		entrees[#entrees + 1] = e
		parPiece[b.part] = e
		for i, M in mobiles do
			if b.part:IsDescendantOf(M.m) then e.owner = i; M.ent[#M.ent + 1] = e; break end
		end
	end
	-- empreinte initiale (pour savoir qui porte quoi)
	local function empreinte(M)
		local fp
		for _, e in M.ent do
			if e.y1 > G.sol + 0.6 and e.y0 < G.sol + 8.5 then
				if not fp then fp = { x0 = e.x0, x1 = e.x1, z0 = e.z0, z1 = e.z1 }
				else
					fp.x0 = math.min(fp.x0, e.x0); fp.x1 = math.max(fp.x1, e.x1)
					fp.z0 = math.min(fp.z0, e.z0); fp.z1 = math.max(fp.z1, e.z1)
				end
			end
		end
		return fp
	end
	local fps = {}
	for i, M in mobiles do M.idx = i; fps[i] = empreinte(M); M.fp0 = fps[i] end
	local function proprietaire(x, y, z, marge)
		for i, M in mobiles do
			local fp = fps[i]
			if fp and x >= fp.x0 - marge and x <= fp.x1 + marge and z >= fp.z0 - marge and z <= fp.z1 + marge and y >= G.sol - 0.5 and y <= G.sol + 10 then return i end
		end
		return nil
	end
	-- pieces de l'interieur qui suivent le meuble (produits poses dessus)
	for _, cn in spec.porte do
		local c = it and it:FindFirstChild(cn)
		if c then
			for _, d in c:GetDescendants() do
				if d:IsA("BasePart") and not retiree(d) then
					local b = boiteS(G.inv, d)
					local i = proprietaire((b.x0 + b.x1) / 2, (b.y0 + b.y1) / 2, (b.z0 + b.z1) / 2, 0.6)
					if i then
						mobiles[i].portes[#mobiles[i].portes + 1] = d
						local e = parPiece[d]
						if e then e.owner = i; mobiles[i].ent[#mobiles[i].ent + 1] = e end
					end
				end
			end
		end
	end
	-- colis : leur support (Place_NNN) ou eux-memes suivent le meuble
	local deja = {}
	local slots = lireSlots(store)
	for k = 1, 10 do
		local a = slots[k]
		if a then
			local s = G.inv * posDe(a)
			local i = proprietaire(s.X, s.Y, s.Z, 1.0)
			if i then
				local pere = a.Parent
				local obj, estAtt = a, true
				if pere and pere:IsA("BasePart") and pere ~= store:FindFirstChild("Floor") and pere.Parent ~= store then obj, estAtt = pere, false end
				if not deja[obj] then
					deja[obj] = true
					mobiles[i].slots[#mobiles[i].slots + 1] = { obj = obj, att = estAtt, k = k }
				end
			end
		end
	end
	local gardes = {}
	for _, M in mobiles do
		if #M.ent > 0 and fps[M.idx] then gardes[#gardes + 1] = M end
	end
	return gardes, entrees
end

-- jeux libres autour d'un meuble (empreinte x, z contre les autres pieces dont la hauteur recoupe la marche du vigile)
local function ecartsDe(M, entrees, G)
	local fp
	for _, e in M.ent do
		if e.y1 > G.sol + 0.6 and e.y0 < G.sol + 8.5 then
			if not fp then fp = { x0 = e.x0, x1 = e.x1, z0 = e.z0, z1 = e.z1 }
			else
				fp.x0 = math.min(fp.x0, e.x0); fp.x1 = math.max(fp.x1, e.x1)
				fp.z0 = math.min(fp.z0, e.z0); fp.z1 = math.max(fp.z1, e.z1)
			end
		end
	end
	if not fp then return nil end
	local R = { fp = fp, xm = 1e9, xp = 1e9, zm = 1e9, zp = 1e9 }
	for _, e in entrees do
		if e.owner ~= M.idx and e.y1 > G.sol + 0.6 and e.y0 < G.sol + 8.5 then
			local oz = math.min(fp.z1, e.z1) - math.max(fp.z0, e.z0)
			local ox = math.min(fp.x1, e.x1) - math.max(fp.x0, e.x0)
			if oz > 0.5 then
				if e.x0 >= fp.x1 - 0.05 then
					if e.x0 - fp.x1 < R.xp then R.xp = e.x0 - fp.x1; R.nxp = e.part end
				elseif e.x1 <= fp.x0 + 0.05 then
					if fp.x0 - e.x1 < R.xm then R.xm = fp.x0 - e.x1; R.nxm = e.part end
				end
			end
			if ox > 0.5 then
				if e.z0 >= fp.z1 - 0.05 then
					if e.z0 - fp.z1 < R.zp then R.zp = e.z0 - fp.z1; R.nzp = e.part end
				elseif e.z1 <= fp.z0 + 0.05 then
					if fp.z0 - e.z1 < R.zm then R.zm = fp.z0 - e.z1; R.nzm = e.part end
				end
			end
		end
	end
	return R
end

-- deplacement d sur un axe (positif vers le cote "plus") pour que les deux jeux soient >= cible, apres reduction s de chaque cote ; nil si impossible
local function axeJeu(gm, gp, s)
	local lo, hi = -1e9, 1e9
	if gm < 1e8 then
		if gm < PASSAGE_CONTACT then hi = math.min(hi, PASSAGE_CONTACT - gm - s); lo = math.max(lo, -gm - s)
		else lo = math.max(lo, PASSAGE_CIBLE - gm - s) end
	end
	if gp < 1e8 then
		if gp < PASSAGE_CONTACT then lo = math.max(lo, gp + s - PASSAGE_CONTACT); hi = math.min(hi, gp + s)
		else hi = math.min(hi, gp + s - PASSAGE_CIBLE) end
	end
	if lo > hi + 1e-6 then return nil end
	return math.clamp(0, lo, hi)
end

-- transformation en memoire d'un meuble : echelle kr autour du centre (cx, cz) puis decalage (dx, dz) ; pieds au sol
local function transformerVirtuel(M, G, cx, cz, kr, dx, dz)
	for _, e in M.ent do
		e.x0, e.x1 = cx + kr * (e.x0 - cx) + dx, cx + kr * (e.x1 - cx) + dx
		e.z0, e.z1 = cz + kr * (e.z0 - cz) + dz, cz + kr * (e.z1 - cz) + dz
		e.y0, e.y1 = G.sol + kr * (e.y0 - G.sol), G.sol + kr * (e.y1 - G.sol)
	end
	M.tx = kr * (M.tx - cx) + cx + dx
	M.tz = kr * (M.tz - cz) + cz + dz
	M.A = M.A * kr
end
-- decalage reel du centre de l'empreinte par rapport a la place d'origine
local function decalageDe(M)
	return (M.A - 1) * M.cx0 + M.tx, (M.A - 1) * M.cz0 + M.tz
end
-- relaxation : chaque meuble se deplace puis, si sauvegarde (sansEchelle faux), rapetisse ; renvoie vrai si plus aucun meuble n'est irresoluble
local function relaxer(mobiles, entrees, G, sansEchelle)
	for _ = 1, 80 do
		local bouge = false
		for _, M in mobiles do
			if not M.irresolu then
				local R = ecartsDe(M, entrees, G)
				if R then
					local lx, lz = R.fp.x1 - R.fp.x0, R.fp.z1 - R.fp.z0
					local k = 1.0
					local dx, dz
					while k >= KMIN - 1e-9 do
						local s = 1 - k
						dx = axeJeu(R.xm, R.xp, s * lx / 2)
						dz = axeJeu(R.zm, R.zp, s * lz / 2)
						if dx and dz then break end
						if sansEchelle then break end
						k -= 0.005
					end
					if not (dx and dz) then
						M.irresolu = ("jeux x %s / %s, z %s / %s impossibles"):format(f1(R.xm), f1(R.xp), f1(R.zm), f1(R.zp))
						M.blocage = nommer(G, (R.fp.x0 + R.fp.x1) / 2, (R.fp.z0 + R.fp.z1) / 2, 4)
					elseif k < 1 - 1e-6 or math.abs(dx) > 1e-3 or math.abs(dz) > 1e-3 then
						local cx, cz = (R.fp.x0 + R.fp.x1) / 2, (R.fp.z0 + R.fp.z1) / 2
						local derive = math.sqrt(((cx + dx) - M.cx0) ^ 2 + ((cz + dz) - M.cz0) ^ 2)
						if M.A * k < KMIN - 1e-9 then
							M.irresolu = ("echelle %.2f en dessous de %.2f"):format(M.A * k, KMIN)
						elseif derive > DEP_MAX then
							M.irresolu = ("deplacement de %s au-dela de %s"):format(f1(derive), f1(DEP_MAX))
						else
							transformerVirtuel(M, G, cx, cz, k, dx, dz)
							bouge = true
						end
					end
				end
			end
		end
		if not bouge then break end
	end
	for _, M in mobiles do
		if M.irresolu then return false end
	end
	return true
end

-- uniforme vrai : tous les meubles rapetissent du meme facteur, le plus petit qui suffit (cherche de 1,00 a KMIN) ; faux : chacun du juste necessaire
local function elargir(mobiles, entrees, G, uniforme)
	local origine = {}
	for _, e in entrees do origine[e] = { e.x0, e.x1, e.y0, e.y1, e.z0, e.z1 } end
	local function remettre()
		for e, o in origine do e.x0, e.x1, e.y0, e.y1, e.z0, e.z1 = o[1], o[2], o[3], o[4], o[5], o[6] end
		for _, M in mobiles do
			M.A, M.tx, M.tz, M.irresolu, M.blocage = 1, 0, 0, nil, nil
			local R0 = ecartsDe(M, entrees, G)
			M.cx0 = R0 and (R0.fp.x0 + R0.fp.x1) / 2 or 0
			M.cz0 = R0 and (R0.fp.z0 + R0.fp.z1) / 2 or 0
		end
	end
	remettre()
	if not uniforme then
		relaxer(mobiles, entrees, G, false)
	else
		local k = 1.0
		local fait = false
		while k >= KMIN - 1e-9 do
			remettre()
			if k < 1 then
				for _, M in mobiles do transformerVirtuel(M, G, M.cx0, M.cz0, k, 0, 0) end
			end
			if relaxer(mobiles, entrees, G, true) then fait = true; break end
			k -= 0.01
		end
		if not fait then
			remettre()
			relaxer(mobiles, entrees, G, false)
		end
	end
	local changes, bloques = {}, {}
	for _, M in mobiles do
		local dx, dz = decalageDe(M)
		if M.irresolu then bloques[#bloques + 1] = M
		elseif M.A < 1 - 1e-6 or math.abs(dx) > 1e-3 or math.abs(dz) > 1e-3 then changes[#changes + 1] = M end
	end
	return changes, bloques
end

-- applique (ou rejoue) la transformation de chaque meuble sur les vraies pieces ; snap garde l'etat d'avant pour revenir exactement
local function appliquerMobiles(G, liste, snap)
	local nEchec = 0
	for _, M in liste do
		local A = M.A
		local function monde(P)
			local q = G.inv * P
			return G.cf * Vector3.new(A * q.X + M.tx, G.sol + A * (q.Y - G.sol), A * q.Z + M.tz)
		end
		local function poser(p, echelle)
			snap[#snap + 1] = { p = p, cf = p.CFrame, size = p.Size }
			local rot = p.CFrame - p.CFrame.Position
			p.CFrame = CFrame.new(monde(p.Position)) * rot
			if echelle and A ~= 1 then
				local ok = pcall(function() p.Size = p.Size * A end)
				if not ok then nEchec += 1 end
				for _, a in p:GetChildren() do
					if a:IsA("Attachment") then
						snap[#snap + 1] = { att = a, pos = a.Position }
						a.Position = a.Position * A
					end
				end
			end
		end
		for _, d in M.m:GetDescendants() do
			if d:IsA("BasePart") then poser(d, true) end
		end
		for _, d in M.portes do poser(d, true) end
		for _, s in M.slots do
			if s.att then
				snap[#snap + 1] = { attw = s.obj, wcf = s.obj.WorldCFrame }
				s.obj.WorldCFrame = CFrame.new(monde(s.obj.WorldPosition)) * (s.obj.WorldCFrame - s.obj.WorldCFrame.Position)
			else
				poser(s.obj, false)
			end
		end
	end
	return nEchec
end
local function revenirMobiles(snap)
	for k = #snap, 1, -1 do
		local e = snap[k]
		if e.p then e.p.CFrame = e.cf; e.p.Size = e.size
		elseif e.att then e.att.Position = e.pos
		elseif e.attw then e.attw.WorldCFrame = e.wcf end
		snap[k] = nil
	end
end
-- verification sur la vraie grille : jeux restants entre un meuble mobile et ce qui l'entoure (entre contact et cible)
local function verifierEcarts(store, G, spec, ignorer)
	local mobiles, entrees = preparerMobiles(store, G, spec, ignorer)
	local res = {}
	for _, M in mobiles do
		local R = ecartsDe(M, entrees, G)
		if R then
			for _, c in { { "x-", R.xm, R.nxm }, { "x+", R.xp, R.nxp }, { "z-", R.zm, R.nzm }, { "z+", R.zp, R.nzp } } do
				if c[2] >= PASSAGE_CONTACT and c[2] < PASSAGE_CIBLE - 0.05 then
					res[#res + 1] = ("%s cote %s : jeu de %s contre %s"):format(M.nom, c[1], f1(c[2]), c[3] and (c[3].Parent.Name .. "/" .. c[3].Name) or "?")
				end
			end
		end
	end
	return res, #mobiles
end

-- ---------- ronde posee a la main : points choisis pour que la lampe voie les colis ----------
local function evaluerRonde(G, pointsMonde, slots)
	local fr, mn, somme, n = {}, 2, 0, 0
	for i = 1, 10 do
		if slots[i] then
			local f = partEnVue(G, pointsMonde, posDe(slots[i]))
			fr[i] = f
			mn = math.min(mn, f); somme += f; n += 1
		end
	end
	return fr, (n > 0 and mn or 0), (n > 0 and somme / n or 0)
end
local function concevoirRonde(G, spawnW, slots)
	local lab = etiqueter(G.r, G.nx, G.nz, SEUIL_GARDE)
	local sS = G.inv * spawnW
	local ix0, iz0 = celluleDe(G, sS.X, sS.Z)
	local labSp = lab[(iz0 - 1) * G.nx + ix0]
	if labSp <= 0 then return nil, "GuardSpawn hors zone libre" end
	local cibles, nC = {}, 0
	for i = 1, 10 do
		if slots[i] then cibles[i] = posDe(slots[i]) + Vector3.new(0, 1, 0); nC += 1 end
	end
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = IGNORE_RAYS
	rp.RespectCanCollide = true
	local cands = {}
	for iz = 3, G.nz - 2, 5 do
		for ix = 3, G.nx - 2, 5 do
			local i = (iz - 1) * G.nx + ix
			if G.r[i] >= 2.6 and lab[i] == labSp then
				local x, z = centreDe(G, ix, iz)
				local w = G.cf * Vector3.new(x, G.sol, z)
				local lampe = Vector3.new(w.X, G.sol + 4.8, w.Z)
				local vis = {}
				for k, t in cibles do
					local v = t - lampe
					local voit = false
					if v.Magnitude <= 37 then
						local hit = workspace:Raycast(lampe, v, rp)
						voit = (not hit) or (hit.Position - lampe).Magnitude >= v.Magnitude - 0.8
					end
					vis[k] = voit and 1 or 0
				end
				cands[#cands + 1] = { x = x, z = z, w = w, vis = vis }
			end
		end
	end
	if #cands < 8 then return nil, ("seulement %d cases candidates"):format(#cands) end
	local manque = {}
	for k in cibles do
		local n = 0
		for _, c in cands do n += c.vis[k] end
		if n == 0 then manque[#manque + 1] = ("%02d"):format(k) end
	end
	local function score(sel)
		local n = #sel
		local mn, somme = 2, 0
		for k in cibles do
			local s = 0
			for _, c in sel do s += c.vis[k] end
			local m = s / n
			if m < mn then mn = m end
			somme += math.min(m, 0.6)
		end
		return 3 * mn + somme / nC
	end
	local ECART = 10      -- deux points de ronde sont a 10 studs au moins l'un de l'autre
	local function loin(sel, c, sauf)
		for pos, p in sel do
			if pos ~= sauf and (p.x - c.x) ^ 2 + (p.z - c.z) ^ 2 < ECART * ECART then return false end
		end
		return true
	end
	local meilleur, mScore, mMin, mMoy, mFr
	for K = 7, 8 do
		local sel, pris = {}, {}
		for _ = 1, K do
			local bc, bs
			for ci, c in cands do
				if not pris[ci] and loin(sel, c, 0) then
					sel[#sel + 1] = c
					local sc = score(sel)
					sel[#sel] = nil
					if not bs or sc > bs then bc, bs = ci, sc end
				end
			end
			if not bc then break end
			pris[bc] = true
			sel[#sel + 1] = cands[bc]
			sel[#sel].ci = bc
		end
		if #sel < 4 then continue end
		for _ = 1, 3 do
			local amelio = false
			for pos = 1, #sel do
				local garde = sel[pos]
				local base = score(sel)
				local bc, bs = nil, base
				for ci, c in cands do
					if not pris[ci] and loin(sel, c, pos) then
						sel[pos] = c
						local sc = score(sel)
						if sc > bs + 1e-9 then bc, bs = ci, sc end
					end
				end
				if bc then
					pris[garde.ci] = nil
					sel[pos] = cands[bc]
					sel[pos].ci = bc
					pris[bc] = true
					amelio = true
				else
					sel[pos] = garde
				end
			end
			if not amelio then break end
		end
		-- tour reel : on affine avec la vraie mesure (rayons le long du tour), 2 passes
		local function tour(selec)
			local reste = {}
			for _, c in selec do reste[#reste + 1] = c end
			local ordre = {}
			local cur, bd = nil, 1e9
			for _, c in reste do
				local d = (c.w - spawnW).Magnitude
				if d < bd then cur, bd = c, d end
			end
			while cur do
				ordre[#ordre + 1] = cur
				for i, c in reste do if c == cur then table.remove(reste, i); break end end
				local nx, nd = nil, 1e9
				for _, c in reste do
					local d = (c.w - cur.w).Magnitude
					if d < nd then nx, nd = c, d end
				end
				cur = nx
			end
			local pm = {}
			for _, c in ordre do pm[#pm + 1] = c.w end
			return pm
		end
		local function vrai(selec)
			local pm = tour(selec)
			local fr, mn, moy = evaluerRonde(G, pm, slots)
			local somme, n = 0, 0
			for _, f in fr do somme += math.min(f, 0.6); n += 1 end
			return 3 * mn + somme / math.max(n, 1), pm, fr, mn, moy
		end
		local sc, pm, fr, mn, moy = vrai(sel)
		for _ = 1, 2 do
			local amelio = false
			for pos = 1, #sel do
				local garde = sel[pos]
				local pas = math.max(1, #cands // 40)
				for ci = 1, #cands, pas do
					local c = cands[ci]
					if not pris[ci] and loin(sel, c, pos) then
						sel[pos] = c
						local sc2, pm2, fr2, mn2, moy2 = vrai(sel)
						if sc2 > sc + 1e-9 then
							pris[garde.ci] = nil
							c.ci = ci
							pris[ci] = true
							sc, pm, fr, mn, moy = sc2, pm2, fr2, mn2, moy2
							garde = c
							amelio = true
						else
							sel[pos] = garde
						end
					end
				end
				sel[pos] = garde
			end
			if not amelio then break end
		end
		if not mScore or sc > mScore then meilleur, mScore, mMin, mMoy, mFr = pm, sc, mn, moy, fr end
	end
	if not meilleur then return nil, "aucune ronde possible (cases trop proches ou trop peu)" end
	return meilleur, nil, mMin, mMoy, mFr, manque
end
-- remplace les points du dossier GuardPatrol par ces positions (copie du premier point existant pour garder ses reglages)
local function ecrireRonde(store, G, pointsMonde)
	local gp = store:FindFirstChild("GuardPatrol")
	local modele
	if gp then
		local noms = {}
		for _, c in gp:GetChildren() do if c:IsA("BasePart") then noms[#noms + 1] = c end end
		table.sort(noms, function(a, b) return a.Name < b.Name end)
		modele = noms[1]
	end
	local yRef = modele and modele.Position.Y or (G.sol + 0.5)
	local anciens = gp and gp:GetChildren() or {}
	if not gp then gp = Instance.new("Folder"); gp.Name = "GuardPatrol"; gp.Parent = store end
	local nouveaux = {}
	for k, w in pointsMonde do
		local p
		if modele then p = modele:Clone()
		else
			p = Instance.new("Part")
			p.Size = Vector3.new(1, 1, 1); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Transparency = 1
		end
		p.Name = ("GuardPatrol_%02d"):format(k)
		p.CFrame = CFrame.new(w.X, yRef, w.Z)
		nouveaux[#nouveaux + 1] = p
	end
	for _, a in anciens do a:Destroy() end
	for _, p in nouveaux do p.Parent = gp end
	return #nouveaux
end

-- ---------- haies du quartier qui entrent dans la salle ----------
-- Neighborhood_Ground/Hedge_* : si une haie est dans Bounds ou en deca de la face exterieure du mur du fond, c'est un reste d'avant
-- l'agrandissement : on la recule juste derriere ce mur. L'ancienne position reste dans l'attribut L671_PosAvant (retour par RESTAURER).
local function trouverHaies(store, G)
	local res = {}
	local nb = store.Parent and store.Parent:FindFirstChild("Neighborhood_Ground")
	if not nb then return res, "Neighborhood_Ground introuvable (pas de haie a controler)" end
	local mur
	for _, p in store:GetDescendants() do
		if p:IsA("BasePart") and (p.Name == "BackWall" or p.Name == "InnerWall_B") then
			local b = boiteS(G.inv, p)
			if not mur or b.z1 > mur then mur = b.z1 end
		end
	end
	if not mur then return res, "mur du fond (BackWall / InnerWall_B) introuvable : haies non controlees" end
	for _, h in nb:GetChildren() do
		if h:IsA("BasePart") and h.Name:match("^Hedge") then
			local b = boiteS(G.inv, h)
			if b.z1 < -G.sz / 2 - 40 or b.z0 > mur + 40 then continue end   -- la haie de l'autre magasin
			local dedans = b.x1 > -G.sx / 2 and b.x0 < G.sx / 2 and b.z1 > -G.sz / 2 and b.z0 < mur - 0.05
			res[#res + 1] = { part = h, b = b, mur = mur, dedans = dedans, dz = mur + 0.05 - b.z0 }
		end
	end
	return res, nil
end
-- decrit les haies et, si elles sont dans la salle, les recule (en DRY_RUN : pour le temps de l'essai, snap sert a les remettre)
local function reculerHaies(store, G, haies, snap)
	local n = 0
	for _, h in haies do
		local nom = h.part.Name
		if not h.dedans then
			note(("haie %s : hors de la salle (S z %s..%s, mur du fond jusqu'a %s), rien a faire."):format(nom, f1(h.b.z0), f1(h.b.z1), f1(h.mur)))
		else
			local d = G.cf:VectorToWorldSpace(Vector3.new(0, 0, h.dz))
			local nouveau = h.part.CFrame + d
			-- ce que la haie toucherait a sa nouvelle place (information)
			local op = OverlapParams.new()
			op.FilterType = Enum.RaycastFilterType.Exclude
			op.FilterDescendantsInstances = { h.part }
			local touche, vus = {}, {}
			for _, q in workspace:GetPartBoundsInBox(nouveau, h.part.Size - Vector3.new(0.4, 0.4, 0.2), op) do
				if q.CanCollide and not q:IsDescendantOf(store) then
					local nm = (q.Parent and q.Parent.Name or "?") .. "/" .. q.Name
					if not vus[nm] then vus[nm] = true; touche[#touche + 1] = nm end
				end
			end
			note(("haie %s : DANS la salle (S z %s..%s, le mur du fond va jusqu'a %s) -> reculee de %s studs, juste derriere le mur%s."):format(
				nom, f1(h.b.z0), f1(h.b.z1), f1(h.mur), f1(h.dz), DRY_RUN and " (essai, remise a sa place ensuite)" or " (ancienne position dans l'attribut L671_PosAvant)"))
			if #touche > 0 then note(("   [INFO] a sa nouvelle place la haie touche : %s"):format(table.concat(touche, ", ", 1, math.min(#touche, 6)))) end
			if DRY_RUN then
				snap[#snap + 1] = { part = h.part, cf = h.part.CFrame }
			else
				if h.part:GetAttribute("L671_PosAvant") == nil then
					h.part:SetAttribute("L671_PosAvant", h.part.Position)
					h.part:SetAttribute("L671_Magasin", store.Name)
				end
			end
			h.part.CFrame = nouveau
			n += 1
		end
	end
	return n
end
local function revenirHaies(snap)
	for _, e in snap do e.part.CFrame = e.cf end
end
-- RESTAURER : remet les haies que ce script avait reculees pour ce magasin
local function restaurerHaies(store)
	local nb = store.Parent and store.Parent:FindFirstChild("Neighborhood_Ground")
	if not nb then return end
	for _, h in nb:GetChildren() do
		local avant = h:GetAttribute("L671_PosAvant")
		if avant and h:GetAttribute("L671_Magasin") == store.Name then
			h.CFrame = CFrame.new(avant) * (h.CFrame - h.CFrame.Position)
			h:SetAttribute("L671_PosAvant", nil)
			h:SetAttribute("L671_Magasin", nil)
			note(("haie %s remise a sa place d'avant : %s"):format(h.Name, tostring(avant)))
		end
	end
end

-- ---------- ronde posee avant : part du tour ou la lampe voit chaque colis ----------
local function pct(x) return math.floor(x * 100 + 0.5) end
local function detailPct(fr)
	local d = {}
	for i = 1, 10 do if fr[i] then d[#d + 1] = ("%02d:%d%%"):format(i, pct(fr[i])) end end
	return table.concat(d, " ")
end
-- renvoie { n, fr, mn, moy } ou nil s'il n'y a pas de ronde posee (moins de 3 points)
local function rondeActuelle(store, G, slots)
	local gp = store:FindFirstChild("GuardPatrol")
	if not gp then note("ronde actuelle : aucun dossier GuardPatrol (le code pose la ronde devant chaque colis)."); return nil end
	local posees, pw = {}, {}
	for _, p in gp:GetChildren() do
		if p:IsA("BasePart") or p:IsA("Attachment") then posees[#posees + 1] = p end
	end
	table.sort(posees, function(a, b) return a.Name < b.Name end)
	local dedans = 0
	for _, p in posees do
		local w = posDe(p)
		pw[#pw + 1] = w
		local s = G.inv * w
		if rayonEn(G, s.X, s.Z) < SEUIL_GARDE then dedans += 1 end
	end
	note(("ronde actuelle : %d points, %d dans un meuble ou contre un meuble."):format(#posees, dedans))
	if #pw < 3 then return nil end
	local fr, mn, moy = evaluerRonde(G, pw, slots)
	note(("   part du tour ou la lampe voit chaque colis : %s ; plus bas %d%%, moyenne %d%%."):format(detailPct(fr), pct(mn), pct(moy)))
	return { n = #pw, fr = fr, mn = mn, moy = moy }
end
-- ma ronde doit voir chaque colis (plus de 0 %) et faire mieux, sur le plus bas comme sur la moyenne, que la ronde posee avant
-- et que la ronde calculee par le code (controles). Renvoie le nombre d'ECHEC.
local function jugerRonde(mn, moy, fr, avant, code)
	local nEchec = 0
	local function ok(cond, msg)
		if cond then note("   [OK] " .. msg) else note("   [ECHEC] " .. msg); nEchec += 1 end
	end
	local zeros = {}
	for i = 1, 10 do if fr[i] and fr[i] <= 0 then zeros[#zeros + 1] = ("%02d"):format(i) end end
	ok(#zeros == 0, #zeros == 0 and ("chaque colis est vu par la lampe (plus bas %d%%)."):format(pct(mn)) or ("colis jamais vus : " .. table.concat(zeros, ", ")))
	if avant then
		ok(mn > avant.mn + 1e-9 and moy > avant.moy + 1e-9, ("mieux que la ronde posee avant : plus bas %d%% -> %d%%, moyenne %d%% -> %d%%."):format(pct(avant.mn), pct(mn), pct(avant.moy), pct(moy)))
	else
		note("   [INFO] pas de ronde posee avant : rien a comparer.")
	end
	if code then
		ok(mn > code.mn + 1e-9 and moy > code.moy + 1e-9, ("mieux que la ronde calculee par le code : plus bas %d%% -> %d%%, moyenne %d%% -> %d%%."):format(pct(code.mn), pct(mn), pct(code.moy), pct(moy)))
	end
	return nEchec
end

-- case libre (rayon >= SEUIL_GARDE) la plus degagee dans les 10 premiers studs derriere la vitrine, proche de l'axe
local function devantVitrine(G)
	local best, fx, fz = -1e9, nil, nil
	for iz = 1, math.min(G.nz, math.floor(10 / CELL)) do
		for ix = 1, G.nx do
			local i = (iz - 1) * G.nx + ix
			if G.r[i] >= SEUIL_GARDE then
				local cx = centreDe(G, ix, iz)
				local sc = G.r[i] - math.abs(cx) * 0.01
				if sc > best then best, fx, fz = sc, ix, iz end
			end
		end
	end
	return fx, fz
end

-- ---------- controles d'un magasin ----------
-- opts : spawn (Vector3 monde), chemins (booleen), ronde (liste de Vector3 monde : ma ronde, sinon celle du code). Renvoie le nombre d'ECHEC
-- et la ronde du code { fr, mn, moy } mesuree sur cet etat.
local function controles(store, G, opts)
	local nEchec = 0
	local function ok(cond, msg)
		if cond then note("   [OK] " .. msg) else note("   [ECHEC] " .. msg); nEchec += 1 end
	end
	local lab25, n25 = etiqueter(G.r, G.nx, G.nz, SEUIL_GARDE)
	local libres = 0
	for i = 1, G.nx * G.nz do if G.r[i] >= SEUIL_GARDE then libres += 1 end end
	note(("%s : grille %dx%d a 0,5 ; %d composantes ou le vigile passe (rayon libre >= %.2f), %.0f studs2 de sol libre pour lui."):format(
		store.Name, G.nx, G.nz, n25, SEUIL_GARDE, libres * CELL * CELL))
	if libres == 0 then ok(false, "aucune case libre : le sol depasse sol + 0,6 ou tout est bloque, controles non fiables") end
	-- spawn
	local sS = G.inv * opts.spawn
	local rSp = rayonEn(G, sS.X, sS.Z)
	ok(rSp >= SEUIL_GARDE, ("GuardSpawn libre : rayon libre %.2f (>= %.2f, largeur %.1f)"):format(rSp, SEUIL_GARDE, rSp * 2))
	local isx, isz = celluleDe(G, sS.X, sS.Z)
	local labSp = lab25[(isz - 1) * G.nx + isx]
	-- case devant la vitrine : la plus degagee dans les 10 premiers studs, proche de l'axe
	local fx, fz = devantVitrine(G)
	if fx then
		local cx, cz = centreDe(G, fx, fz)
		local labF = lab25[(fz - 1) * G.nx + fx]
		ok(labF == labSp and labSp > 0, ("le GuardSpawn rejoint la vitrine (meme zone libre) : point devant la vitre a x %s, z %s, rayon libre %.2f"):format(f1(cx), f1(cz), G.r[(fz - 1) * G.nx + fx]))
		if opts.chemins then
			local st, L = cheminLongueur(opts.spawn, G.cf * Vector3.new(cx, G.sol + 1, cz))
			if st:sub(1, 6) == "ERREUR" then note("   [INFO] PathfindingService non calculable ici : " .. st .. " (la grille ci-dessus fait foi)")
			else ok(st == "Success", ("PathfindingService spawn -> devant la vitrine : %s%s"):format(st, L and (" (" .. f1(L) .. " studs)") or "")) end
		end
	else
		ok(false, "aucune case degagee (rayon >= seuil) dans les 10 premiers studs devant la vitrine")
	end
	-- slots
	local slots = lireSlots(store)
	local pointsRonde = {}
	local nRondeOk = 0
	for i = 1, 10 do
		local a = slots[i]
		if not a then ok(false, ("ShelfSlot_%02d absent"):format(i)); continue end
		local w = posDe(a)
		local sp = G.inv * w
		local haut = w.Y - G.sol
		local meilleur = math.huge
		local R = math.ceil(9 / CELL)
		local cix, ciz = celluleDe(G, sp.X, sp.Z)
		for iz = math.max(1, ciz - R), math.min(G.nz, ciz + R) do
			for ix = math.max(1, cix - R), math.min(G.nx, cix + R) do
				if G.r[(iz - 1) * G.nx + ix] >= R_JOUEUR then
					local cx, cz = centreDe(G, ix, iz)
					local dh2 = (cx - sp.X) ^ 2 + (cz - sp.Z) ^ 2
					local dv = w.Y - (G.sol + 3)
					local d3 = math.sqrt(dh2 + dv * dv)
					if d3 < meilleur then meilleur = d3 end
				end
			end
		end
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		rp.FilterDescendantsInstances = IGNORE_RAYS
		rp.RespectCanCollide = true
		local hit = workspace:Raycast(w + Vector3.new(0, 0.3, 0), Vector3.new(0, -2, 0), rp)
		local appuye = hit ~= nil
		local px, pz, trouve = pointRonde(G, sp)
		local pix, piz = celluleDe(G, px, pz)
		local labP = lab25[(piz - 1) * G.nx + pix]
		pointsRonde[#pointsRonde + 1] = { ang = math.atan2(px, pz), p = G.cf * Vector3.new(px, G.sol + 0.1, pz) }
		if trouve and labP == labSp and labSp > 0 then nRondeOk += 1 end
		ok(haut <= HAUT_COLIS_MAX and appuye and meilleur <= PORTEE_COLIS,
			("ShelfSlot_%02d : %.1f au-dessus du sol (<= %d), appuye sur une piece %s, place debout a %.1f (<= %.1f), point de ronde %s"):format(
				i, haut, HAUT_COLIS_MAX, appuye and "oui" or "NON (dans le vide)", meilleur, PORTEE_COLIS,
				(trouve and labP == labSp and labSp > 0) and "libre et relie au GuardSpawn" or "SANS PLACE LIBRE ou isole"))
		if opts.chemins and trouve then
			local st, L = cheminLongueur(opts.spawn, G.cf * Vector3.new(px, G.sol + 1, pz))
			if st:sub(1, 6) ~= "ERREUR" then ok(st == "Success", ("   PathfindingService spawn -> point de ronde du slot %02d : %s%s"):format(i, st, L and (" (" .. f1(L) .. " studs)") or "")) end
		end
	end
	note(("ronde calculee par le code : %d points sur 10 libres et relies au GuardSpawn."):format(nRondeOk))
	-- ronde calculee par le code : points tries autour du spawn, part du tour ou la lampe voit chaque colis
	local codeInfo, tourCode
	if #pointsRonde >= 3 then
		local a0 = math.atan2(sS.X, sS.Z)
		table.sort(pointsRonde, function(u, v) return (u.ang - a0) % (2 * math.pi) < (v.ang - a0) % (2 * math.pi) end)
		tourCode = {}
		for _, e in pointsRonde do tourCode[#tourCode + 1] = e.p end
		local fr, mn, moy = evaluerRonde(G, tourCode, slots)
		codeInfo = { fr = fr, mn = mn, moy = moy }
		note("part du tour de ronde (calculee par le code) ou la lampe voit chaque colis (droit entre points) : " .. detailPct(fr) .. (" ; plus bas %d%%, moyenne %d%%."):format(pct(mn), pct(moy)))
	end
	-- routes du vigile, puis passages etroits : seuls ceux a 3 studs ou moins d'une route bloquent
	local rondeRoutes = opts.ronde or tourCode or {}
	local devantW
	if fx then local dcx, dcz = centreDe(G, fx, fz); devantW = G.cf * Vector3.new(dcx, G.sol + 1, dcz) end
	local proche, nRoutes, sansChemin, nCasesRoute = routesGardien(G, opts.spawn, rondeRoutes, devantW, opts.chemins == true)
	note(("routes du vigile : %d chemins (spawn -> vitrine, spawn -> chaque point de ronde, chaque point -> le suivant), %d cases ; ronde %s, chemins %s."):format(
		nRoutes, nCasesRoute, opts.ronde and "a moi" or "du code", opts.chemins and "de la grille et du PathfindingService" or "de la grille"))
	if #sansChemin > 0 then note("   [INFO] routes sans chemin (point de ronde isole ou trop serre) : " .. table.concat(sansChemin, " ; ")) end
	local gl = goulots(G, lab25, proche)
	local sur, info = {}, {}
	for _, g in gl do if g.sur then sur[#sur + 1] = g end end
	for _, g in gl do
		if not g.sur then
			-- le meme passage vu de plus loin (a 4 studs ou moins d'un passage sur route) n'est pas compte deux fois
			local meme = false
			for _, h in sur do if (h.x - g.x) ^ 2 + (h.z - g.z) ^ 2 <= 16 then meme = true; break end end
			if not meme then info[#info + 1] = g end
		end
	end
	ok(#sur == 0, ("aucun passage etroit (3 a 4,5 de large) sur une route du vigile (%d sur route, %d pour info)"):format(#sur, #info))
	for k = 1, math.min(#sur, 8) do
		local g = sur[k]
		local w = G.cf * Vector3.new(g.x, G.sol, g.z)
		note(("      passage etroit SUR ROUTE : S(x %s, z %s) monde(%s ; %s ; %s), largeur %s ; pieces qui serrent : %s"):format(f1(g.x), f1(g.z), f1(w.X), f1(w.Y), f1(w.Z), f1(g.r * 2), nommer(G, g.x, g.z, 4)))
	end
	for k = 1, math.min(#info, 8) do
		local g = info[k]
		local w = G.cf * Vector3.new(g.x, G.sol, g.z)
		note(("   [Pour info] passage de %s de large, hors des routes du vigile (a plus de 3 studs) : S(x %s, z %s) monde(%s ; %s ; %s) ; pieces qui serrent : %s"):format(f1(g.r * 2), f1(g.x), f1(g.z), f1(w.X), f1(w.Y), f1(w.Z), nommer(G, g.x, g.z, 4)))
	end
	return nEchec, codeInfo
end
-- ================= FIN DES OUTILS COMMUNS =================

-- ================= ZONE 3 : salle meublee, colis sur des planches, GuardSpawn dans une allee =================
-- A LANCER APRES map016_z3_salle_mesure.luau (ecriture) : paroi retiree, salle a 112,5 x 157,5 x 23,4.
local ETIQUETTE = "Z3_magasins"
local ZONE = "Workspace.Map.Zone_3"
local NOMS = { "STORE_Z3_MagasinNord", "STORE_Z3_MagasinSud" }
local NB_RANGEES_MAX = 8          -- rangees de planches au plus (les deux premieres portent les 10 colis, les autres sont du decor)
local ALLEE_VISEE = 9             -- largeur visee des allees entre rangees (>= 5 exige) ; le script prend le plus de rangees qui tiennent
local DECALAGE_A = 1.5            -- la 1re rangee recule de 1,5 : la bande devant la vitre passe de 4,6 a 6,1 (le vigile y passe)
local PROF_COLIS = 3.0            -- le colis est pose a 3 du bord avant de sa planche (tout pres de l'allee)
local MARGE_FOND = 15             -- espace libre garde derriere la derniere rangee
local PASSAGE_MIN = 5.0           -- allee minimale entre deux meubles (L-630)
local RETIRER_MONTANTS = true     -- Int_Montant*_* tenaient la planche du haut a 14 : plus utiles quand les deux etages deviennent deux rangees basses
local CLONER_RANGEES = true       -- rangees de decor : copies des rangees 1 et 2 (planche + jouets)
local NEONS = true                -- une rampe de neon (copie de Int_Neon0) derriere chaque rangee : la salle est eclairee jusqu'au fond
local STRUCT = { Int_FlancG = true, Int_FlancD = true, Int_Fond = true, Int_Plafond = true, Vitrine_Fond_Haut = true }
note(("[L671 Zone 3] salle meublee, colis et GuardSpawn : %s"):format(DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRITURE"))
if RESTAURER then restaurer(ETIQUETTE); return fin() end

local zone = trouver(ZONE)
if not zone then note("ARRET : " .. ZONE .. " introuvable."); return fin() end

local function planifier(store)
	local P = { store = store, erreurs = {} }
	local function err(m) P.erreurs[#P.erreurs + 1] = m end
	local it = store:FindFirstChild("Interior")
	local floor = store:FindFirstChild("Floor")
	if not (it and floor and store:FindFirstChild("Bounds") and store:FindFirstChild("Window")) then err("il manque Interior, Floor, Bounds ou Window"); return P end
	if it:GetAttribute("L671_Salle") then err("deja appliquee le " .. tostring(it:GetAttribute("L671_Salle")) .. " (RESTAURER = true pour revenir en arriere)"); return P end
	if it:FindFirstChild("Int_Paroi") then err("Int_Paroi est encore la : lancer map016_z3_salle_mesure.luau (ecriture) avant ce script"); return P end
	local pl, fg, fd = it:FindFirstChild("Int_Plafond"), it:FindFirstChild("Int_FlancG"), it:FindFirstChild("Int_FlancD")
	local p0, p1 = it:FindFirstChild("Int_Planche0"), it:FindFirstChild("Int_Planche1")
	if not (pl and fg and fd and p0 and p1) then err("il manque Int_Plafond, Int_FlancG, Int_FlancD, Int_Planche0 ou Int_Planche1"); return P end
	local sousFace = pl.Position.Y - pl.Size.Y / 2
	if math.abs(sousFace - 23.85) > 0.6 then err(("plafond a %s (attendu 23,85) : lancer map016 d'abord"):format(f2(sousFace))); return P end
	local cf, sx, sz = repere(store)
	local inv = cf:Inverse()
	local bg, bd = boiteS(inv, fg), boiteS(inv, fd)
	if bg.x0 > bd.x0 then bg, bd = bd, bg end      -- Sud : le repere S est inverse en x
	local larg = bd.x0 - bg.x1       -- largeur entre les faces interieures des flancs (110,5 avant map016, 112,5 apres)
	if math.abs(larg - 112.5) > 1.0 then err(("salle large de %s entre les flancs (attendu 112,5) : lancer map016 d'abord"):format(f2(larg))); return P end
	P.xG, P.xD = bg.x1, bd.x0         -- faces interieures des flancs
	P.cf, P.inv, P.sx, P.sz = cf, inv, sx, sz
	local b0, b1 = boiteS(inv, p0), boiteS(inv, p1)
	local D = b0.z1 - b0.z0
	local halfX = (b0.x1 - b0.x0) / 2
	local wb = boiteS(inv, store.Window)
	P.D, P.halfX, P.topY = D, halfX, b0.y1
	P.dyB = (b0.y1 + b0.y0) / 2 - (b1.y1 + b1.y0) / 2          -- descente de l'etage du haut (negatif... positif ici : b0 est plus bas)
	if math.abs((b1.z0 - b0.z0)) > 0.3 then err("Int_Planche1 n'est pas sous le meme plan que Int_Planche0") end
	-- pieces de l'etagere de vitrine
	P.t0, P.t1, P.montants = {}, {}, {}
	for _, d in it:GetChildren() do
		if not d:IsA("BasePart") or STRUCT[d.Name] then continue end
		local b = boiteS(inv, d)
		local cz, cy = (b.z0 + b.z1) / 2, (b.y0 + b.y1) / 2
		local dansEmprise = cz >= b0.z0 - 0.6 and cz <= b0.z1 + 0.6 and b.x0 >= -halfX - 1.5 and b.x1 <= halfX + 1.5
		if not dansEmprise then continue end
		if d.Name:match("^Int_Neon") then continue
		elseif d.Name:match("^Int_Montant") then P.montants[#P.montants + 1] = d
		elseif cy < 10 then P.t0[#P.t0 + 1] = d
		elseif cy <= 23.6 then P.t1[#P.t1 + 1] = d end
	end
	-- rangees
	P.zA = b0.z0 + DECALAGE_A
	P.dzA = DECALAGE_A
	local zMax = sz / 2 - MARGE_FOND
	local span = zMax - P.zA - D
	local n = math.clamp(math.floor(span / (D + ALLEE_VISEE)) + 1, 2, NB_RANGEES_MAX)
	local pitch = span / (n - 1)
	P.n, P.pitch = n, pitch
	P.bandeVitre = P.zA - wb.z1
	P.bandeCote = math.min(-P.xG, P.xD) - halfX
	P.allee = pitch - D
	if P.bandeVitre < PASSAGE_MIN then err(("bande devant la vitre de %s (< %s)"):format(f2(P.bandeVitre), f1(PASSAGE_MIN))) end
	if P.bandeCote < PASSAGE_MIN then err(("bande le long des flancs de %s (< %s)"):format(f2(P.bandeCote), f1(PASSAGE_MIN))) end
	if P.allee < PASSAGE_MIN then err(("allee entre deux rangees de %s (< %s)"):format(f2(P.allee), f1(PASSAGE_MIN))) end
	-- slots, spawn
	P.slots = lireSlots(store)
	P.slotsS = {}
	for i = 1, 10 do
		if not P.slots[i] then err(("ShelfSlot_%02d absent"):format(i)) else P.slotsS[i] = inv * posDe(P.slots[i]) end
	end
	P.spawn = store:FindFirstChild("GuardSpawn", true)
	if not P.spawn then err("pas de GuardSpawn") end
	P.neon = it:FindFirstChild("Int_Neon0")
	return P
end

local function decrire(P)
	local s = P.store
	note(("%s : etagere de vitrine = %d pieces d'etage bas, %d pieces d'etage haut, %d montants ; planche %s x %s ; plateau a y %s."):format(
		s.Name, #P.t0, #P.t1, #P.montants, f1(P.halfX * 2), f1(P.D), f2(P.topY)))
	note(("   %d rangees, pas de %s : allees de %s entre rangees, bande de %s devant la vitre, bandes de %s le long des flancs."):format(
		P.n, f1(P.pitch), f1(P.allee), f1(P.bandeVitre), f1(P.bandeCote)))
	local fronts = {}
	for k = 0, P.n - 1 do fronts[#fronts + 1] = f1(P.zA + k * P.pitch) end
	note("   bords avant des rangees (z du repere S) : " .. table.concat(fronts, ", "))
	local nClones = 0
	if CLONER_RANGEES then nClones = (P.n - 2) * ((#P.t0 + #P.t1) // 2 + 1) end
	note(("   colis 01 a 05 sur la rangee 1 (z %s), 06 a 10 sur la rangee 2 (z %s), a %s du bord avant, y %s ; ~%d pieces de decor copiees, %d neons."):format(
		f1(P.zA + PROF_COLIS), f1(P.zA + P.pitch + PROF_COLIS), f1(PROF_COLIS), f2(P.topY), nClones, NEONS and P.neon and (P.n - 1) or 0))
	note(("   GuardSpawn : bande de cote, x %s, z %s (allee entre les rangees 1 et 2)."):format(f1((P.halfX + P.xD) / 2), f1(P.zA + P.D + P.allee / 2)))
end

local plans = {}
local arret = false
for _, nom in NOMS do
	local m = zone:FindFirstChild(nom)
	if not m then note("ARRET : " .. nom .. " introuvable."); return fin() end
	local P = planifier(m)
	plans[#plans + 1] = P
	if #P.erreurs > 0 then
		arret = true
		for _, e in P.erreurs do note(("ARRET %s : %s"):format(nom, e)) end
	else
		decrire(P)
	end
end
if arret then note("[L671 Zone 3] ARRET : rien n'a ete touche."); return fin() end

if DRY_RUN then
	note("[L671 Zone 3] DRY_RUN termine. Rien n'a ete ecrit. Les controles complets (grille, colis, chemins) se font apres l'ecriture.")
	return fin()
end

-- ---------- ecriture ----------
local function deplacer(P, part, dy, dz)
	part.CFrame = CFrame.new(P.cf:VectorToWorldSpace(Vector3.new(0, dy, dz))) * part.CFrame
end
local function appliquer(P)
	local it = P.store.Interior
	local nPieces = 0
	-- 1. copies des rangees de decor (avant de bouger les originaux)
	if CLONER_RANGEES then
		for k = 2, P.n - 1 do
			local source = (k % 2 == 0) and P.t0 or P.t1
			local dy = (k % 2 == 0) and 0 or P.dyB
			local dz = (P.zA + k * P.pitch) - (P.zA - P.dzA)
			for _, d in source do
				local c = d:Clone()
				c.Name = d.Name .. "_R" .. k
				c.Parent = it
				deplacer(P, c, dy, dz)
				nPieces += 1
			end
		end
	end
	-- 2. les deux etages d'origine deviennent les rangees 1 et 2
	for _, d in P.t0 do deplacer(P, d, 0, P.dzA) end
	for _, d in P.t1 do deplacer(P, d, P.dyB, (P.zA + P.pitch) - (P.zA - P.dzA)) end
	-- 3. montants
	local nMontants = 0
	if RETIRER_MONTANTS then
		for _, d in P.montants do d:Destroy(); nMontants += 1 end
	end
	-- 4. neons
	local nNeons = 0
	if NEONS and P.neon then
		local nb = boiteS(P.inv, P.neon)
		local base = (nb.z0 + nb.z1) / 2
		for k = 1, P.n - 1 do
			local c = P.neon:Clone()
			c.Name = "Int_Neon_R" .. k
			c.Parent = it
			deplacer(P, c, 0, (P.zA + k * P.pitch + P.D + 1.0) - base)
			nNeons += 1
		end
	end
	-- 5. colis : sur les planches (01 a 05 rangee 1, 06 a 10 rangee 2)
	for i = 1, 10 do
		local a = P.slots[i]
		local s = P.slotsS[i]
		local zRang = (i <= 5) and P.zA or (P.zA + P.pitch)
		local monde = P.cf * Vector3.new(s.X, P.topY, zRang + PROF_COLIS)
		local rot = a.WorldCFrame - a.WorldCFrame.Position
		a.WorldCFrame = CFrame.new(monde) * rot
	end
	-- 6. GuardSpawn dans la bande de cote, a hauteur de l'allee entre les rangees 1 et 2
	local oldY = P.spawn.WorldPosition.Y
	local mondeSp = P.cf * Vector3.new((P.halfX + P.xD) / 2, oldY, P.zA + P.D + P.allee / 2)
	P.spawn.WorldCFrame = CFrame.new(mondeSp) * (P.spawn.WorldCFrame - P.spawn.WorldCFrame.Position)
	it:SetAttribute("L671_Salle", DATE)
	note(("%s : %d pieces copiees, %d montants retires, %d neons, 10 colis reposes, GuardSpawn deplace."):format(P.store.Name, nPieces, nMontants, nNeons))
end

CS:SetWaypoint("L671 zone3 debut")
local modeles = {}
for _, P in plans do
	modeles[#modeles + 1] = P.store.Interior
	modeles[#modeles + 1] = P.store.Floor
end
sauvegarder(ETIQUETTE, modeles)
for _, P in plans do appliquer(P) end
CS:SetWaypoint("L671 zone3 fin")

-- ---------- controles ----------
local nEchec = 0
for _, P in plans do
	local G = grille(P.store)
	nEchec += controles(P.store, G, { spawn = P.spawn.WorldPosition, chemins = AVEC_CHEMINS })
	-- mesures exactes de la disposition
	local function ok(cond, msg) if cond then note("   [OK] " .. msg) else note("   [ECHEC] " .. msg); nEchec += 1 end end
	ok(P.bandeVitre >= PASSAGE_MIN, ("bande devant la vitre : %s (>= %s)"):format(f2(P.bandeVitre), f1(PASSAGE_MIN)))
	ok(P.bandeCote >= PASSAGE_MIN, ("bandes le long des flancs : %s (>= %s)"):format(f2(P.bandeCote), f1(PASSAGE_MIN)))
	ok(P.allee >= PASSAGE_MIN, ("allees entre rangees : %s (>= %s)"):format(f2(P.allee), f1(PASSAGE_MIN)))
end
note(("[L671 Zone 3] ECRITURE terminee, %d controle(s) en ECHEC. Mesures de la salle : refaire le controle de la repasse (112,5 x 157,5 x 23,4)."):format(nEchec))
return fin()
