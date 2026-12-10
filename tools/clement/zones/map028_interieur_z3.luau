--!nocheck
-- MAP-028 zone 3 (Noel) : l'interieur des deux magasins (MagasinNord, MagasinSud) est refait au theme de Noel.
-- Retour de Clement (10/12) : « il y a seulement des vieux elements dans la boutique » (rangees de nounours, casse-noisettes et trains, planches, neons).
-- Reference : le navire de la zone 2 (valide) : un presentoir par ShelfSlot, colis a ~2,3 au-dessus du sol (SLOT_Y = 2,805 monde ; avant : 0,55), allees de 5 studs au moins (L-630).
-- Ce que le script fait (DRY_RUN = true par defaut : il mesure et prevoit, il n'ecrit rien) :
--   * RANGE dans ServerStorage/MapBackups/2026-12-10_map028_z3/<magasin> (deplace, jamais Destroy ; attribut OrigParent ; tags mis de cote) tout ce qui est dans Interior
--     sauf : Int_FlancG, Int_FlancD, Int_Fond, Int_Plafond, Vitrine_Fond_Haut (la salle), tout ce qui est entierement a plus de 9 studs du sol (guirlandes, neons hauts)
--     et tout ce qui porte une lumiere. Donc partent les rangees Ours/Casse/Train/RepIn_*, les planches Int_Planche* et les neons Int_Neon_R* du bas.
--   * CONSTRUIT dans Interior/Map028_Noel : 10 presentoirs en cadeaux empiles (3 etages, rubans, plateau creme a la hauteur du colis), un traineau (a gauche, au fond),
--     un sapin a facettes (au fond, au centre), un etabli d'elfe avec tabouret, jouets et panneau a outils (au fond, a droite), deux piles de cadeaux dans les coins du fond.
--     Parts lisses, sans tenons ; or terne #C39443 seulement ; aucune lumiere, aucun script, aucun Highlight. Rien devant la vitre (12 studs) ni devant la porte.
--   * DEPLACE les 10 ShelfSlot (position seule, rotation gardee ; ancienne place dans l'attribut OrigCFrame) sur le plateau de chaque presentoir ;
--   * ne touche ni GuardSpawn (a 51 ; -60, pres de la porte), ni Window, ni WindowFractured, ni Shutter, ni Door, ni Bounds, ni SignPart, ni ReqSignPoint, ni la coque, ni la facade.
-- RESTAURER = true : remet tout le mobilier, les ShelfSlot, supprime Map028_Noel. A lancer en Edit dans le DEV, sans Play, par l'executant (jeton, journal).
local DRY_RUN = true
local RESTAURER = false
local DATE = "2026-12-10"
local DEV_PLACE_ID = 131580149465482
local TAG = "z3"
local TITRE = "[MAP-028 zone 3]"
local NOM_MODELE = "Map028_Noel"
local STORES = { "Workspace.Map.Zone_3.STORE_Z3_MagasinNord", "Workspace.Map.Zone_3.STORE_Z3_MagasinSud" }

local out = {}
local function note(s) out[#out + 1] = s end
local function fin()
	local r = table.concat(out, "\n")
	print(r)
	return r
end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("%s ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(TITRE, game.PlaceId, DEV_PLACE_ID))
	return fin()
end
-- ================= OUTILS COMMUNS MAP-028 (meme texte dans map028_interieur_z1.luau et map028_interieur_z3.luau) =================
-- Repere S d'un magasin : x lateral, y = hauteur MONDE, z = profondeur (0 = centre de Bounds, facade en z negatif, fond en z positif), quel que soit le
-- sens du magasin (Kiosque tourne, Sud de la zone 3). Grille de 0,5 stud : case bloquee = piece qui collisionne entre sol + 0,6 et sol + 8,5 (la taille du vigile) ;
-- rayon libre d'une case = distance au bloc le plus proche. Un vigile (rayon 2,5) passe ou le rayon libre vaut au moins SEUIL_GARDE (2,25, la grille est a +-0,25).
local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
local CollectionService = game:GetService("CollectionService")

local CELL = 0.5
local SEUIL_GARDE = 2.25          -- allee de 5 studs (L-630) a +-0,25 pres
local PORTEE_SLOT = 6             -- un vigile qui passe a 6 studs d'un ShelfSlot le couvre (lampe et bras)
local SLOT_Y = 2.805              -- hauteur MONDE du ShelfSlot : celle du navire et de l'ancienne zone 1 (colis a 8 studs du sol au plus)
local HAUT_COLIS_MAX = 8
local LIBRE_DEVANT = 12           -- studs libres derriere la vitre
local NOM_SAUV = DATE .. "_map028_" .. TAG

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
local function boiteCF(inv, cf, s)
	local rel = inv * cf
	local r, u, l = rel.RightVector, rel.UpVector, rel.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	local p = rel.Position
	return { x0 = p.X - hx, x1 = p.X + hx, y0 = p.Y - hy, y1 = p.Y + hy, z0 = p.Z - hz, z1 = p.Z + hz }
end
local function boiteS(inv, part)
	local b = boiteCF(inv, part.CFrame, part.Size)
	b.part = part
	return b
end
local function boiteObjet(inv, o)
	if o:IsA("BasePart") then return boiteS(inv, o) end
	if o:IsA("Model") then
		local cf, s = o:GetBoundingBox()
		return boiteCF(inv, cf, s)
	end
	return nil
end
local function solDe(store)
	local fl = store:FindFirstChild("Floor")
	local y
	if fl and fl:IsA("BasePart") then y = fl.Position.Y + fl.Size.Y / 2
	else local b = store.Bounds; y = b.Position.Y - b.Size.Y / 2 end
	local it = store:FindFirstChild("Interior")
	local fs = it and it:FindFirstChild("FloorShop")
	if fs and fs:IsA("BasePart") then y = math.max(y, fs.Position.Y + fs.Size.Y / 2) end
	return y
end

-- ---------- grille ----------
-- ignorer : instances exclues (simule l'etat "apres rangement" en DRY_RUN) ; extras : boites S ajoutees (le mobilier prevu)
local function grille(store, ignorer, extras)
	local cf, sx, sz = repere(store)
	local inv = cf:Inverse()
	local sol = solDe(store)
	local yBas, yHaut = sol + 0.6, sol + 8.5
	local nx, nz = math.ceil(sx / CELL), math.ceil(sz / CELL)
	local x0, z0 = -sx / 2, -sz / 2
	local bloque = table.create(nx * nz, false)
	local boites = {}
	local function remplir(b)
		if b.y1 < yBas or b.y0 > yHaut then return end
		local ix0 = math.max(1, math.floor((b.x0 + 0.001 - x0) / CELL) + 1)
		local ix1 = math.min(nx, math.ceil((b.x1 - 0.001 - x0) / CELL))
		local iz0 = math.max(1, math.floor((b.z0 + 0.001 - z0) / CELL) + 1)
		local iz1 = math.min(nz, math.ceil((b.z1 - 0.001 - z0) / CELL))
		for iz = iz0, iz1 do
			for ix = ix0, ix1 do bloque[(iz - 1) * nx + ix] = true end
		end
	end
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = ignorer or {}
	op.RespectCanCollide = true
	local parts = workspace:GetPartBoundsInBox(cf * CFrame.new(0, (yBas + yHaut) / 2, 0), Vector3.new(sx + 1, yHaut - yBas, sz + 1), op)
	local hs = { yBas + 0.05, (yBas + yHaut) / 2, yHaut - 0.05 }
	for _, p in parts do
		if p.Name == "Bounds" or not p.CanCollide then continue end
		local bx = boiteS(inv, p)
		if bx.y1 < yBas or bx.y0 > yHaut then continue end
		boites[#boites + 1] = bx
		local rel = inv * p.CFrame
		local aligne = (math.abs(rel.RightVector.X) > 0.999 or math.abs(rel.RightVector.Z) > 0.999) and math.abs(rel.UpVector.Y) > 0.999
		if aligne then
			remplir(bx)
		else
			local ix0 = math.max(1, math.floor((bx.x0 - x0) / CELL) + 1)
			local ix1 = math.min(nx, math.ceil((bx.x1 - x0) / CELL))
			local iz0 = math.max(1, math.floor((bx.z0 - z0) / CELL) + 1)
			local iz1 = math.min(nz, math.ceil((bx.z1 - z0) / CELL))
			local half = p.Size / 2
			for iz = iz0, iz1 do
				local cz = z0 + (iz - 0.5) * CELL
				for ix = ix0, ix1 do
					local i = (iz - 1) * nx + ix
					if not bloque[i] then
						local cx = x0 + (ix - 0.5) * CELL
						for _, hy in hs do
							local q = p.CFrame:PointToObjectSpace(cf * Vector3.new(cx, hy, cz))
							if math.abs(q.X) <= half.X and math.abs(q.Y) <= half.Y and math.abs(q.Z) <= half.Z then
								bloque[i] = true
								break
							end
						end
					end
				end
			end
		end
	end
	for _, e in extras or {} do remplir(e) end
	-- distance (chanfrein 1 - 1,414) ; le bord de la salle compte comme un mur
	local INF, D2 = 1e9, 1.4142
	local d = table.create(nx * nz, 0)
	for iz = 1, nz do
		for ix = 1, nx do
			local i = (iz - 1) * nx + ix
			if bloque[i] then d[i] = 0
			elseif ix == 1 or ix == nx or iz == 1 or iz == nz then d[i] = 1
			else d[i] = INF end
		end
	end
	for iz = 1, nz do
		for ix = 1, nx do
			local i = (iz - 1) * nx + ix
			if d[i] > 0 then
				local v = d[i]
				if ix > 1 then v = math.min(v, d[i - 1] + 1) end
				if iz > 1 then
					v = math.min(v, d[i - nx] + 1)
					if ix > 1 then v = math.min(v, d[i - nx - 1] + D2) end
					if ix < nx then v = math.min(v, d[i - nx + 1] + D2) end
				end
				d[i] = v
			end
		end
	end
	for iz = nz, 1, -1 do
		for ix = nx, 1, -1 do
			local i = (iz - 1) * nx + ix
			if d[i] > 0 then
				local v = d[i]
				if ix < nx then v = math.min(v, d[i + 1] + 1) end
				if iz < nz then
					v = math.min(v, d[i + nx] + 1)
					if ix < nx then v = math.min(v, d[i + nx + 1] + D2) end
					if ix > 1 then v = math.min(v, d[i + nx - 1] + D2) end
				end
				d[i] = v
			end
		end
	end
	local r = table.create(nx * nz, -1)
	for i = 1, nx * nz do
		if not bloque[i] then r[i] = (d[i] - 0.5) * CELL end
	end
	return { cf = cf, inv = inv, sx = sx, sz = sz, sol = sol, nx = nx, nz = nz, x0 = x0, z0 = z0, bloque = bloque, r = r, boites = boites }
end
local function celluleDe(G, x, z)
	return math.clamp(math.floor((x - G.x0) / CELL) + 1, 1, G.nx), math.clamp(math.floor((z - G.z0) / CELL) + 1, 1, G.nz)
end
local function centreDe(G, ix, iz) return G.x0 + (ix - 0.5) * CELL, G.z0 + (iz - 0.5) * CELL end
-- case la plus proche de (x, z) dont le rayon libre est >= rmin (et atteignable si reach est donne), dans maxDist studs
local function plusProche(G, x, z, rmin, maxDist, reach)
	local ix0, iz0 = celluleDe(G, x, z)
	local R = math.ceil(maxDist / CELL)
	local best, bix, biz = math.huge, nil, nil
	for iz = math.max(1, iz0 - R), math.min(G.nz, iz0 + R) do
		for ix = math.max(1, ix0 - R), math.min(G.nx, ix0 + R) do
			local i = (iz - 1) * G.nx + ix
			if G.r[i] >= rmin and (not reach or reach[i]) then
				local cx, cz = centreDe(G, ix, iz)
				local dd = (cx - x) ^ 2 + (cz - z) ^ 2
				if dd < best then best, bix, biz = dd, ix, iz end
			end
		end
	end
	if bix then return bix, biz, math.sqrt(best) end
	return nil
end
local function atteignables(G, ix, iz)
	local reach = table.create(G.nx * G.nz, false)
	local file, tete = { (iz - 1) * G.nx + ix }, 1
	reach[file[1]] = true
	while tete <= #file do
		local i = file[tete]; tete += 1
		local cx = (i - 1) % G.nx + 1
		local voisins = { cx > 1 and i - 1 or 0, cx < G.nx and i + 1 or 0, i - G.nx, i + G.nx }
		for _, j in voisins do
			if j >= 1 and j <= G.nx * G.nz and not reach[j] and G.r[j] >= SEUIL_GARDE then
				reach[j] = true
				file[#file + 1] = j
			end
		end
	end
	return reach, #file
end

-- ---------- lecture des reperes du contrat ----------
local function lireSlots(store, inv)
	local t = {}
	for k = 1, 10 do
		local a = store:FindFirstChild(string.format("ShelfSlot_%02d", k), true)
		if a and a:IsA("Attachment") then
			local p = inv:PointToObjectSpace(a.WorldPosition)
			t[k] = { id = k, att = a, x = p.X, y = a.WorldPosition.Y, z = p.Z }
		end
	end
	return t
end
local function contratTexte(store)
	local nm = {}
	for _, n in { "Window", "WindowFractured", "Shutter", "Door", "Bounds", "SignPart" } do nm[#nm + 1] = n .. "=" .. (store:FindFirstChild(n) and 1 or 0) end
	local wf = store:FindFirstChild("WindowFractured")
	local eclats = 0
	if wf then for _, c in wf:GetChildren() do if c.Name:match("^Shard_%d%d$") then eclats += 1 end end end
	local slots, gs = 0, 0
	for _, d in store:GetDescendants() do
		if d:IsA("Attachment") then
			if d.Name:match("^ShelfSlot_%d%d$") then slots += 1 elseif d.Name == "GuardSpawn" then gs += 1 end
		end
	end
	local scripts, hl = 0, 0
	for _, d in store:GetDescendants() do
		if d:IsA("LuaSourceContainer") then scripts += 1 elseif d:IsA("Highlight") then hl += 1 end
	end
	return table.concat(nm, " ") .. (" Shard=%d ShelfSlot=%d GuardSpawn=%d"):format(eclats, slots, gs), scripts, hl, eclats, slots, gs
end
-- empreinte de la coque et de la facade : tout ce qui n'est pas du mobilier (Interior, Reserve, ShelfSlots, Map028_*)
local function empreinte(store)
	local n, h = 0, 0
	for _, d in store:GetDescendants() do
		if d:IsA("BasePart") then
			local sous = false
			local cur = d.Parent
			while cur and cur ~= store do
				if cur.Name == "Interior" or cur.Name == "Reserve" or cur.Name == "ShelfSlots" or cur.Name:sub(1, 6) == "Map028" then sous = true; break end
				cur = cur.Parent
			end
			if not sous then
				n += 1
				local p, s = d.Position, d.Size
				h += math.floor(p.X * 100 + 0.5) * 1 + math.floor(p.Y * 100 + 0.5) * 3 + math.floor(p.Z * 100 + 0.5) * 7 + math.floor((s.X + s.Y * 2 + s.Z * 3) * 100 + 0.5)
			end
		end
	end
	return n, h
end

-- ---------- rayons ----------
local function segBoite(o, t, b)
	local ov, tv = { o.X, o.Y, o.Z }, { t.X, t.Y, t.Z }
	local lo, hi = { b.x0, b.y0, b.z0 }, { b.x1, b.y1, b.z1 }
	local tmin, tmax = 0, 1
	for k = 1, 3 do
		local dd = tv[k] - ov[k]
		if math.abs(dd) < 1e-9 then
			if ov[k] < lo[k] or ov[k] > hi[k] then return false end
		else
			local t1, t2 = (lo[k] - ov[k]) / dd, (hi[k] - ov[k]) / dd
			if t1 > t2 then t1, t2 = t2, t1 end
			tmin, tmax = math.max(tmin, t1), math.min(tmax, t2)
			if tmin > tmax then return false end
		end
	end
	return true
end
-- 300 rayons de la rue vers la vitre (arretes avant = quelque chose devant) ; 40 rayons par ShelfSlot, de la vitre vers le colis
local function rayons(store, G, slots, ignorer, extras)
	local cf, inv = G.cf, G.inv
	local win = store:FindFirstChild("Window")
	if not (win and win:IsA("BasePart")) then return nil end
	local wb = boiteS(inv, win)
	local excl = {}
	for _, n in { "Window", "WindowFractured", "Shutter", "Door", "Bounds", "SignPart", "GuardPatrol" } do
		local o = store:FindFirstChild(n)
		if o then excl[#excl + 1] = o end
	end
	for _, o in ignorer or {} do excl[#excl + 1] = o end
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = excl
	rp.RespectCanCollide = false
	local res = { total = 0, arretes = 0, parSlot = {}, minVu = 1e9, sommeVu = 0, nSlots = 0 }
	-- (a) rue -> vitre : 20 colonnes x 15 rangees, depart a 12 studs devant la vitre
	for c = 0, 19 do
		for l = 0, 14 do
			local x = wb.x0 + 2 + (wb.x1 - wb.x0 - 4) * c / 19
			local y = wb.y0 + 1.5 + (wb.y1 - wb.y0 - 3) * l / 14
			local o = cf:PointToWorldSpace(Vector3.new(x, y, wb.z0 - 12))
			local e = cf:PointToWorldSpace(Vector3.new(x, y, wb.z0 - 0.05))
			res.total += 1
			if workspace:Raycast(o, e - o, rp) then res.arretes += 1 end
		end
	end
	-- (b) vitre -> colis
	local plane = (wb.z0 + wb.z1) / 2
	for _, s in slots do
		local cible = Vector3.new(s.x, s.y + 1.2, s.z)
		local vus = 0
		for c = 0, 7 do
			for l = 0, 4 do
				local x = wb.x0 + 6 + (wb.x1 - wb.x0 - 12) * c / 7
				local y = wb.y0 + 5 + (wb.y1 - wb.y0 - 10) * l / 4
				local croise = Vector3.new(x, y, plane)
				local dir = (croise - cible).Unit
				local origS = croise + dir * 10
				local o, t = cf:PointToWorldSpace(origS), cf:PointToWorldSpace(cible)
				local hit = workspace:Raycast(o, t - o, rp)
				local libre = (not hit) or ((hit.Position - t).Magnitude < 2.0)
				if libre and extras then
					for _, b in extras do
						if b.rayon and segBoite(origS, cible, b) then libre = false; break end
					end
				end
				if libre then vus += 1 end
			end
		end
		res.parSlot[s.id] = vus
		res.minVu = math.min(res.minVu, vus)
		res.sommeVu += vus
		res.nSlots += 1
	end
	return res
end

-- ---------- mesure complete ----------
local function zonesInterdites(store, G)
	local win = store:FindFirstChild("Window")
	local res = { devant = 0, porte = 0, noms = {} }
	local function compter(x0, x1, z0, z1, cle)
		for iz = 1, G.nz do
			local cz = G.z0 + (iz - 0.5) * CELL
			if cz >= z0 and cz <= z1 then
				for ix = 1, G.nx do
					local cx = G.x0 + (ix - 0.5) * CELL
					if cx >= x0 and cx <= x1 and G.bloque[(iz - 1) * G.nx + ix] then res[cle] += 1 end
				end
			end
		end
		if res[cle] > 0 then
			for _, b in G.boites do
				if b.x1 > x0 and b.x0 < x1 and b.z1 > z0 and b.z0 < z1 and #res.noms < 6 then
					res.noms[#res.noms + 1] = b.part and b.part:GetFullName():gsub("^Workspace%.Map%.", "") or "?"
				end
			end
		end
	end
	local zf = -G.sz / 2
	if win and win:IsA("BasePart") then
		local wb = boiteS(G.inv, win)
		compter(wb.x0, wb.x1, zf, zf + LIBRE_DEVANT, "devant")
	end
	local door = store:FindFirstChild("Door")
	local db = door and boiteObjet(G.inv, door)
	if db then compter(db.x0 - 2, db.x1 + 2, zf, zf + 14, "porte") end
	return res
end

local function mesurer(store, etiquette, ignorer, extras, slotsPlan)
	local G = grille(store, ignorer, extras)
	local total = G.nx * G.nz
	local libre, garde = 0, 0
	for i = 1, total do
		if not G.bloque[i] then libre += 1 end
		if G.r[i] >= SEUIL_GARDE then garde += 1 end
	end
	local M = { G = G, libre = libre / total, garde = garde / total, m2 = libre * CELL * CELL }
	note(("   [%s] salle %s x %s ; surface libre %s %% (%d studs2), allees de 5 studs au moins %s %% ; sol y %s"):format(etiquette, f1(G.sx), f1(G.sz), f1(M.libre * 100), math.floor(M.m2), f1(M.garde * 100), f2(G.sol)))
	local slots = slotsPlan or lireSlots(store, G.inv)
	M.slots = slots
	local gs = store:FindFirstChild("GuardSpawn", true)
	local ok, nbSlotsOk = true, 0
	if gs then
		local p = G.inv:PointToObjectSpace(gs.WorldPosition)
		local ix, iz, dist = plusProche(G, p.X, p.Z, SEUIL_GARDE, 8)
		if ix then
			local reach, n = atteignables(G, ix, iz)
			M.reach = reach
			note(("   [%s] GuardSpawn (%s ; %s) : case praticable a %s stud, %d cases atteignables (%s studs2)"):format(etiquette, f1(p.X), f1(p.Z), f1(dist), n, math.floor(n * CELL * CELL)))
			local lignes = {}
			for k = 1, 10 do
				local s = slots[k]
				if not s then ok = false; lignes[#lignes + 1] = ("%02d ABSENT"):format(k)
				else
					local jx, jz, dd = plusProche(G, s.x, s.z, SEUIL_GARDE, PORTEE_SLOT, reach)
					local haut = s.y - G.sol
					local bon = jx ~= nil and haut <= HAUT_COLIS_MAX
					if bon then nbSlotsOk += 1 else ok = false end
					lignes[#lignes + 1] = ("%02d (%s;%s) h%s %s"):format(k, f1(s.x), f1(s.z), f1(haut), jx and ("allee a " .. f1(dd)) or "PAS D'ALLEE DE 5")
				end
			end
			note(("   [%s] chemin de 5 studs du GuardSpawn a un ShelfSlot : %d / 10 ; %s"):format(etiquette, nbSlotsOk, table.concat(lignes, " | ")))
		else
			ok = false
			note(("   [%s] ! GuardSpawn (%s ; %s) sans case praticable a 8 studs"):format(etiquette, f1(p.X), f1(p.Z)))
		end
	else
		ok = false
		note(("   [%s] ! GuardSpawn absent"):format(etiquette))
	end
	M.cheminsOk = ok
	local gpf = store:FindFirstChild("GuardPatrol")
	M.rondeMal = 0
	if gpf then
		local mal, n = {}, 0
		for _, c in gpf:GetChildren() do
			if c:IsA("BasePart") then
				n += 1
				local p = G.inv:PointToObjectSpace(c.Position)
				local ix, iz = celluleDe(G, p.X, p.Z)
				if G.r[(iz - 1) * G.nx + ix] < SEUIL_GARDE then mal[#mal + 1] = c.Name end
			end
		end
		M.rondeMal = #mal
		note(("   [%s] points de ronde (GuardPatrol) : %d, dont %d dans un meuble ou une allee trop etroite%s"):format(etiquette, n, #mal, #mal > 0 and (" : " .. table.concat(mal, ", ")) or ""))
	end
	local zi = zonesInterdites(store, G)
	M.zi = zi
	note(("   [%s] devant la vitre (12 studs) : %d cases bloquees ; devant la porte : %d%s"):format(etiquette, zi.devant, zi.porte, #zi.noms > 0 and (" ; pieces : " .. table.concat(zi.noms, ", ")) or ""))
	local R = rayons(store, G, slots, ignorer, extras)
	M.rayons = R
	if R then
		local v = {}
		for k = 1, 10 do v[#v + 1] = tostring(R.parSlot[k] or "-") end
		note(("   [%s] rayons : %d de la rue vers la vitre, %d arretes ; %d de la vitre vers les colis, vus par slot (sur 40) : %s (mini %s)"):format(etiquette, R.total, R.arretes, R.nSlots * 40, table.concat(v, " "), R.nSlots > 0 and tostring(R.minVu) or "-"))
	end
	return M
end

-- ---------- sauvegarde, rangement, restauration ----------
local function etiquetterTags(inst)
	local tous = inst:GetDescendants()
	table.insert(tous, inst)
	local n = 0
	for _, d in tous do
		local t = CollectionService:GetTags(d)
		if #t > 0 then
			d:SetAttribute("TagsSauvegarde", table.concat(t, ","))
			for _, x in t do CollectionService:RemoveTag(d, x) end
			n += 1
		end
	end
	return n
end
local function rendreTags(inst)
	local tous = inst:GetDescendants()
	table.insert(tous, inst)
	for _, d in tous do
		local t = d:GetAttribute("TagsSauvegarde")
		if t then
			for tag in string.gmatch(t, "[^,]+") do CollectionService:AddTag(d, tag) end
			d:SetAttribute("TagsSauvegarde", nil)
		end
	end
end
local function restaurer()
	local mb = SS:FindFirstChild("MapBackups")
	local bk = mb and mb:FindFirstChild(NOM_SAUV)
	if not bk then note("RESTAURER : aucune sauvegarde MapBackups/" .. NOM_SAUV .. ". Rien n'a ete touche."); return end
	local rec = CS:TryBeginRecording("MAP028_restaurer_" .. TAG)
	local nBouge, nSlots, nMod = 0, 0, 0
	for _, chemin in STORES do
		local store = trouver(chemin)
		if store then
			local mod = store:FindFirstChild(NOM_MODELE, true)
			while mod do mod:Destroy(); nMod += 1; mod = store:FindFirstChild(NOM_MODELE, true) end
			-- ShelfSlot : d'abord les pieces, puis les attachements
			for _, d in store:GetDescendants() do
				if d:IsA("BasePart") and d:GetAttribute("OrigCFrame") then
					d.CFrame = d:GetAttribute("OrigCFrame"); d:SetAttribute("OrigCFrame", nil); nSlots += 1
				end
			end
			for _, d in store:GetDescendants() do
				if d:IsA("Attachment") and d:GetAttribute("OrigCFrame") then
					d.WorldCFrame = d:GetAttribute("OrigCFrame"); d:SetAttribute("OrigCFrame", nil); nSlots += 1
				end
			end
		end
	end
	for _, sf in bk:GetChildren() do
		for _, it in sf:GetChildren() do
			local pch = it:GetAttribute("OrigParent")
			local parent = pch and trouver(pch)
			if parent then
				it:SetAttribute("OrigParent", nil)
				rendreTags(it)
				it.Parent = parent
				nBouge += 1
			else
				note("   RESTAURER : parent introuvable pour " .. it.Name .. " (" .. tostring(pch) .. "), laisse en sauvegarde.")
			end
		end
	end
	bk.Name = NOM_SAUV .. "_restauree"
	if rec then CS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
	note(("RESTAURER : %d objets remis a leur place, %d repères de ShelfSlot remis, %d groupes de mobilier neuf supprimes. Sauvegarde renommee %s."):format(nBouge, nSlots, nMod, bk.Name))
end

-- ---------- construction ----------
local function spec(plan, nom, tx, ty, tz, cx, cy, cz, yaw, hex, mat, coll, forme)
	plan[#plan + 1] = {
		nom = nom, size = Vector3.new(tx, ty, tz), cf = CFrame.new(cx, cy, cz) * CFrame.Angles(0, math.rad(yaw or 0), 0),
		hex = hex, mat = mat or "SmoothPlastic", coll = coll or false, forme = forme,
	}
end
local function boitesPlan(plan, inv)
	local t = {}
	for _, s in plan do
		if s.coll then
			local b = boiteCF(CFrame.identity, s.cf, s.size)
			b.rayon = true
			t[#t + 1] = b
		end
	end
	return t
end
local function materialiser(store, plan, cf)
	local it = store:FindFirstChild("Interior") or store
	local m = Instance.new("Model")
	m.Name = NOM_MODELE
	for _, s in plan do
		local p = Instance.new("Part")
		p.Name = s.nom
		p.Anchored = true
		p.Size = s.size
		p.CFrame = cf * s.cf
		p.Color = Color3.fromHex(s.hex)
		p.Material = Enum.Material[s.mat]
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		if s.forme == "Ball" then p.Shape = Enum.PartType.Ball end
		p.CanCollide = s.coll
		p.CanQuery = s.coll
		p.CanTouch = false
		p.CastShadow = false
		p.Parent = m
	end
	m.Parent = it
	return m, #plan
end
-- deplace un ShelfSlot : position seulement, rotation gardee, ancienne place dans OrigCFrame
local function deplacerSlot(store, G, s, cible)
	local att = s.att
	local nouvelle = G.cf:PointToWorldSpace(Vector3.new(cible.x, SLOT_Y, cible.z))
	local holder = att.Parent
	if holder:IsA("BasePart") and holder.Name:match("^Place_") then
		local decal = att.WorldPosition - holder.Position
		holder:SetAttribute("OrigCFrame", holder.CFrame)
		att:SetAttribute("OrigCFrame", att.WorldCFrame)
		holder.CFrame = CFrame.new(nouvelle - decal) * (holder.CFrame - holder.CFrame.Position)
	else
		att:SetAttribute("OrigCFrame", att.WorldCFrame)
		att.WorldCFrame = CFrame.new(nouvelle) * (att.WorldCFrame - att.WorldCFrame.Position)
	end
end
-- ================= FIN DES OUTILS COMMUNS =================

-- ================= ZONE 3 : Noel =================
local GARDER = { Int_FlancG = true, Int_FlancD = true, Int_Fond = true, Int_Plafond = true, Vitrine_Fond_Haut = true }
local function aRanger(store, G)
	local liste = {}
	local it = store:FindFirstChild("Interior")
	if not it then return liste end
	for _, c in it:GetChildren() do
		if GARDER[c.Name] then continue end
		if not (c:IsA("BasePart") or c:IsA("Model") or c:IsA("Folder")) then continue end
		local b = boiteObjet(G.inv, c)
		if b and b.y0 >= G.sol + 9 then continue end              -- guirlande ou neon haut : reste
		local lumiere = false
		for _, d in c:GetDescendants() do if d:IsA("Light") then lumiere = true; break end end
		if c:IsA("Light") or lumiere then continue end               -- aucune lumiere retiree
		liste[#liste + 1] = c
	end
	return liste
end

local ROUGE, VERT, VERT2, CREME, OR_TERNE, BOIS, BOIS_CLAIR, TAN, GRIS = "B3242B", "2F6B3A", "285A32", "F2EBDD", "C39443", "8A5A3A", "C9A66B", "B58B5A", "6B6F76"
-- presentoirs : (x, z, rotation) ; les 3 etages tournent un peu pour faire des facettes
local PRESENTOIRS = {
	{ -36, -44, 8 }, { -8, -44, -6 }, { 22, -44, 10 },
	{ -46, -14, -8 }, { -20, -14, 6 }, { 6, -14, -10 }, { 32, -14, 8 },
	{ -34, 16, 10 }, { -4, 16, -8 }, { 26, 16, 6 },
}
local function presentoir(plan, k, x, z, yaw, fl)
	local nm = ("Cadeau%02d"):format(k)
	local top = SLOT_Y - 0.03
	local h1, h2 = 1.1, 0.7
	local h3 = top - fl - h1 - h2
	local ruban = k % 2 == 0 and CREME or OR_TERNE
	spec(plan, nm .. "_Base", 5.4, h1, 5.4, x, fl + h1 / 2, z, yaw, ROUGE, "SmoothPlastic", true)
	spec(plan, nm .. "_BaseRubanA", 5.5, h1 + 0.02, 0.7, x, fl + h1 / 2 + 0.005, z, yaw, ruban, "SmoothPlastic", false)
	spec(plan, nm .. "_BaseRubanB", 0.7, h1 + 0.02, 5.5, x, fl + h1 / 2 + 0.005, z, yaw, ruban, "SmoothPlastic", false)
	spec(plan, nm .. "_Etage", 4.4, h2, 4.4, x, fl + h1 + h2 / 2, z, yaw + 22, VERT, "SmoothPlastic", true)
	spec(plan, nm .. "_EtageRubanA", 4.5, h2 + 0.02, 0.6, x, fl + h1 + h2 / 2 + 0.005, z, yaw + 22, CREME, "SmoothPlastic", false)
	spec(plan, nm .. "_EtageRubanB", 0.6, h2 + 0.02, 4.5, x, fl + h1 + h2 / 2 + 0.005, z, yaw + 22, CREME, "SmoothPlastic", false)
	spec(plan, nm .. "_Plateau", 3.6, h3, 3.6, x, fl + h1 + h2 + h3 / 2, z, yaw + 45, CREME, "SmoothPlastic", true)
end
local function arbre(plan, x, z, fl)
	spec(plan, "Sapin_Tronc", 1.6, 2.4, 1.6, x, fl + 1.2, z, 0, BOIS, "SmoothPlastic", false)
	local tailles = { 11, 8.6, 6.2, 3.8 }
	local yb = fl + 2.0
	for i, t in tailles do
		spec(plan, "Sapin_Etage" .. i, t, 1.8, t, x, yb + 0.9, z, (i % 2 == 0) and 45 or 0, (i % 2 == 0) and VERT2 or VERT, "SmoothPlastic", i <= 3)
		yb += 1.6
	end
	spec(plan, "Sapin_Etoile", 1.5, 1.5, 1.5, x, yb + 0.55, z, 45, OR_TERNE, "SmoothPlastic", false)
	local boules = { { 4.6, 0, 3.0, ROUGE }, { -3.4, 3.4, 3.0, CREME }, { 0, -4.6, 3.0, OR_TERNE }, { 2.6, 2.4, 6.0, ROUGE }, { -2.6, -2.4, 6.0, CREME }, { 0.8, 3.0, 9.0, OR_TERNE }, { -1.8, -0.8, 11.6, ROUGE } }
	for i, b in boules do
		spec(plan, "Sapin_Boule" .. i, 0.9, 0.9, 0.9, x + b[1], fl + b[3], z + b[2], 0, b[4], "SmoothPlastic", false, "Ball")
	end
end
local function traineau(plan, x, z, fl)
	for _, s in { -1, 1 } do
		spec(plan, "Traineau_Patin" .. (s < 0 and "G" or "D"), 17, 0.55, 0.7, x, fl + 0.3, z + s * 2.5, 0, OR_TERNE, "SmoothPlastic", false)
		for _, e in { -1, 1 } do
			spec(plan, "Traineau_Pied" .. (s < 0 and "G" or "D") .. (e < 0 and "1" or "2"), 0.5, 0.7, 0.5, x + e * 4.5, fl + 0.9, z + s * 2.5, 0, OR_TERNE, "SmoothPlastic", false)
		end
		spec(plan, "Traineau_Bord" .. (s < 0 and "G" or "D"), 12.5, 1.8, 0.6, x, fl + 3.95, z + s * 2.3, 0, ROUGE, "SmoothPlastic", false)
	end
	spec(plan, "Traineau_Coque", 12.5, 2.0, 5.2, x, fl + 2.25, z, 0, ROUGE, "SmoothPlastic", true)
	spec(plan, "Traineau_Dossier", 0.7, 3.6, 5.2, x - 6.25, fl + 4.05, z, 0, ROUGE, "SmoothPlastic", false)
	spec(plan, "Traineau_Proue", 0.7, 2.8, 5.2, x + 6.25, fl + 3.65, z, 0, ROUGE, "SmoothPlastic", false)
	spec(plan, "Traineau_Bandeau", 12.5, 0.4, 5.4, x, fl + 3.4, z, 0, OR_TERNE, "SmoothPlastic", false)
	spec(plan, "Traineau_Banquette", 4.2, 0.8, 4.2, x - 2.6, fl + 3.6, z, 0, CREME, "SmoothPlastic", false)
	spec(plan, "Traineau_Sac", 3.8, 3.8, 3.8, x + 2.6, fl + 5.1, z, 0, TAN, "SmoothPlastic", false, "Ball")
	spec(plan, "Traineau_Cadeau1", 1.7, 1.7, 1.7, x + 4.3, fl + 4.05, z - 1.2, 15, VERT, "SmoothPlastic", false)
	spec(plan, "Traineau_Cadeau2", 1.3, 1.3, 1.3, x + 4.4, fl + 4.0, z + 1.4, -20, CREME, "SmoothPlastic", false)
end
local function etabli(plan, x, z, fl)
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			spec(plan, ("Etabli_Pied%d%d"):format(sx + 2, sz + 2), 0.8, 3.6, 0.8, x + sx * 5.4, fl + 1.8, z + sz * 1.8, 0, BOIS, "SmoothPlastic", true)
		end
	end
	spec(plan, "Etabli_Plateau", 12, 0.7, 4.6, x, fl + 3.95, z, 0, BOIS_CLAIR, "SmoothPlastic", true)
	spec(plan, "Etabli_Etagere", 11, 0.4, 3.8, x, fl + 1.4, z, 0, BOIS, "SmoothPlastic", false)
	spec(plan, "Etabli_Panneau", 12, 6.5, 0.5, x, fl + 6.25, 78.45, 0, BOIS_CLAIR, "SmoothPlastic", false)
	spec(plan, "Etabli_Etau", 0.9, 0.9, 1.1, x + 4.5, fl + 4.75, z + 0.4, 0, GRIS, "SmoothPlastic", false)
	spec(plan, "Etabli_JouetTrain1", 2.6, 1.0, 1.2, x - 3.4, fl + 4.8, z - 0.6, 0, ROUGE, "SmoothPlastic", false)
	spec(plan, "Etabli_JouetTrain2", 1.6, 1.6, 1.2, x - 1.4, fl + 5.1, z - 0.6, 0, VERT, "SmoothPlastic", false)
	spec(plan, "Etabli_JouetBloc", 1.2, 1.2, 1.2, x + 1.2, fl + 4.9, z - 0.4, 20, CREME, "SmoothPlastic", false)
	spec(plan, "Etabli_Tabouret", 2.2, 2.4, 2.2, x + 1, fl + 1.2, z - 4.2, 0, BOIS, "SmoothPlastic", true)
	spec(plan, "Etabli_Outil1", 0.4, 2.6, 0.4, x - 3, fl + 7.0, 78.1, 0, GRIS, "SmoothPlastic", false)
	spec(plan, "Etabli_Outil2", 2.2, 0.4, 0.4, x + 1.5, fl + 7.6, 78.1, 0, OR_TERNE, "SmoothPlastic", false)
	spec(plan, "Etabli_Outil3", 0.4, 1.8, 0.4, x + 4.4, fl + 7.4, 78.1, 0, ROUGE, "SmoothPlastic", false)
end
local function pile(plan, nom, x, z, fl)
	spec(plan, nom .. "_1", 3.6, 2.4, 3.6, x, fl + 1.2, z, 12, ROUGE, "SmoothPlastic", false)
	spec(plan, nom .. "_2", 2.8, 2.0, 2.8, x, fl + 3.4, z, 35, VERT, "SmoothPlastic", false)
	spec(plan, nom .. "_3", 2.0, 1.6, 2.0, x, fl + 5.2, z, -15, CREME, "SmoothPlastic", false)
end
local function planDe(store, G)
	local fl = G.sol
	local plan, cibles = {}, {}
	for k, p in PRESENTOIRS do
		presentoir(plan, k, p[1], p[2], p[3], fl)
		cibles[k] = { x = p[1], z = p[2] }
	end
	arbre(plan, 0, 66, fl)
	traineau(plan, -27, 54, fl)
	etabli(plan, 34, 72, fl)
	pile(plan, "Cadeaux_CoinG", -50, 72, fl)
	pile(plan, "Cadeaux_CoinD", 50, 72, fl)
	return plan, cibles
end

-- ================= PILOTE (meme texte dans les deux scripts) =================
-- Exige : STORES, NOM_MODELE, TITRE, aRanger(store, G) -> liste d'instances a ranger, planDe(store, G) -> plan, cibles[1..10] = {x, z}
local function refNavire()
	local nav = trouver("Workspace.Map.Zone_2.STORE_Z2_NavireNord")
	if not nav then note("   (navire de reference introuvable)"); return end
	local G = grille(nav)
	local total, libre, garde = G.nx * G.nz, 0, 0
	for i = 1, total do
		if not G.bloque[i] then libre += 1 end
		if G.r[i] >= SEUIL_GARDE then garde += 1 end
	end
	local sl = lireSlots(nav, G.inv)
	local hmin, hmax = 1e9, -1e9
	for _, s in sl do hmin = math.min(hmin, s.y - G.sol); hmax = math.max(hmax, s.y - G.sol) end
	note(("   REFERENCE navire Nord (valide par Clement) : surface libre %s %% (%d studs2), allees de 5 studs %s %% ; 10 ShelfSlot, hauteur %s a %s au-dessus du sol"):format(f1(100 * libre / total), math.floor(libre * CELL * CELL), f1(100 * garde / total), f1(hmin), f1(hmax)))
	return libre / total, garde / total
end

local function compterPieces(liste)
	local n = 0
	for _, it in liste do
		if it:IsA("BasePart") then n += 1 end
		for _, d in it:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
	end
	return n
end

local function traiter(chemin, bk, refLibre)
	local store = trouver(chemin)
	if not store then note("ABSENT : " .. chemin); return end
	local nom = store.Name
	note(("== %s =="):format(nom))
	if store:FindFirstChild(NOM_MODELE, true) then note("ARRET : " .. NOM_MODELE .. " existe deja dans " .. nom .. " (lancer RESTAURER d'abord)."); return end
	local c0, sc0, hl0 = contratTexte(store)
	local n0, h0 = empreinte(store)
	note("   contrat avant : " .. c0 .. (" ; Script=%d Highlight=%d"):format(sc0, hl0))
	local M0 = mesurer(store, "AVANT", nil, nil)
	local G = M0.G
	local liste = aRanger(store, G)
	local noms, vus = {}, {}
	for _, it in liste do
		if not vus[it.Name] then vus[it.Name] = true; noms[#noms + 1] = it.Name end
	end
	local plan, cibles = planDe(store, G)
	local extras = boitesPlan(plan)
	local slotsPlan = {}
	for k = 1, 10 do slotsPlan[k] = { id = k, x = cibles[k].x, y = SLOT_Y, z = cibles[k].z } end
	local nVieux = compterPieces(liste)
	note(("   a ranger : %d groupes, %d pieces (%s)"):format(#liste, nVieux, table.concat(noms, ", ")))
	note(("   a construire : %d pieces, dont %d qui collisionnent ; 10 ShelfSlot deplaces (position seule), hauteur %s au-dessus du sol"):format(#plan, #extras, f1(SLOT_Y - G.sol)))
	local M1
	if DRY_RUN then
		M1 = mesurer(store, "PLAN (simule : mobilier range, nouveaux meubles comptes)", liste, extras, slotsPlan)
	else
		-- sauvegarde et rangement
		local sf = Instance.new("Folder")
		sf.Name = nom
		sf.Parent = bk
		for _, it in liste do
			it:SetAttribute("OrigParent", it.Parent:GetFullName())
			etiquetterTags(it)
			it.Parent = sf
		end
		for k = 1, 10 do
			if M0.slots[k] then deplacerSlot(store, G, M0.slots[k], cibles[k]) end
		end
		local m, nPieces = materialiser(store, plan, G.cf)
		note(("   ECRIT : %d pieces rangees dans MapBackups/%s/%s, %d pieces creees dans %s, 10 ShelfSlot deplaces"):format(nVieux, NOM_SAUV, nom, nPieces, m:GetFullName()))
		M1 = mesurer(store, "APRES", nil, nil)
	end
	-- verdict
	local pb = {}
	if not M1.cheminsOk then pb[#pb + 1] = "chemin de 5 studs du GuardSpawn a chaque ShelfSlot" end
	if M1.rondeMal > 0 then pb[#pb + 1] = M1.rondeMal .. " points de ronde dans un meuble (GuardPatrol)" end
	if M1.zi.devant > 0 then pb[#pb + 1] = "pieces devant la vitre" end
	if M1.zi.porte > 0 then pb[#pb + 1] = "pieces devant la porte" end
	if M1.rayons and M1.rayons.arretes > 0 then pb[#pb + 1] = M1.rayons.arretes .. " rayons rue->vitre arretes" end
	if M1.rayons and M1.rayons.minVu < 1 then pb[#pb + 1] = "un ShelfSlot invisible depuis la vitre" end
	if refLibre and math.abs(M1.libre - refLibre) > 0.08 then pb[#pb + 1] = ("surface libre %s %% loin de la reference %s %%"):format(f1(M1.libre * 100), f1(refLibre * 100)) end
	if not DRY_RUN then
		local c1, sc1, hl1 = contratTexte(store)
		local n1, h1 = empreinte(store)
		if c1 ~= c0 then pb[#pb + 1] = "contrat different : " .. c1 end
		if sc1 > 0 or hl1 > 0 then pb[#pb + 1] = ("Script=%d Highlight=%d"):format(sc1, hl1) end
		if n1 ~= n0 or h1 ~= h0 then pb[#pb + 1] = ("coque ou facade modifiee (%d -> %d pieces)"):format(n0, n1) end
		note(("   contrat apres : %s ; coque et facade : %d pieces, %s"):format(c1, n1, (n1 == n0 and h1 == h0) and "0 piece differente" or "DIFFERENTES"))
	end
	local b = store:FindFirstChild("Bounds")
	if b and (math.abs(b.Size.X - 112.5) > 0.5 or math.abs(b.Size.Z - 157.5) > 0.5 or math.abs(b.Size.Y - 23.4) > 0.5) then pb[#pb + 1] = "Bounds pas a 112,5 x 23,4 x 157,5" end
	note(("   %s %s : %s"):format(nom, DRY_RUN and "PREVU" or "APRES", #pb == 0 and "[OK] aucun probleme" or ("[ECART] " .. table.concat(pb, " ; "))))
end

if RESTAURER then
	note(TITRE .. " RESTAURER")
	restaurer()
	return fin()
end
note(("%s %s"):format(TITRE, DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRITURE"))
local refLibre = refNavire()
local bk, rec
if not DRY_RUN then
	local mb = SS:FindFirstChild("MapBackups")
	if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
	if mb:FindFirstChild(NOM_SAUV) then
		note("ARRET : MapBackups/" .. NOM_SAUV .. " existe deja (script deja lance : RESTAURER d'abord). Rien n'a ete touche.")
		return fin()
	end
	bk = Instance.new("Folder")
	bk.Name = NOM_SAUV
	bk.Parent = mb
	rec = CS:TryBeginRecording("MAP028_" .. TAG)
end
for _, chemin in STORES do traiter(chemin, bk, refLibre) end
if rec then CS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
note(DRY_RUN and "Fin du DRY_RUN : relire AVANT, PLAN et PREVU ; s'arreter sur tout [ECART] ou '!'." or "Fin : relire APRES, lancer le ContractChecker, zfighting_map.luau, une capture, save_place.")
return fin()
