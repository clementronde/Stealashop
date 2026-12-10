--!nocheck
-- MAP-028 (suite) : INTERIEURS RICHES des 2 magasins de la zone 3 (Noel), Nord et Sud, dans le DEV (map-zones, 10/12).
-- Retour de l'executant apres map028_interieur_z3 : « les salles sont encore nues » (120 pieces par magasin, murs lisses, 10 petits cadeaux).
-- Modele suivi a la lettre : zone4_17_interieurs_riches.luau (meme structure, memes controles, meme sauvegarde, meme densite) ; reference validee par Clement : le navire de la zone 2.
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio (jeton, journal), APRES map028_interieur_z3.luau.
-- DRY_RUN = true par defaut : tout est mesure et prevu, rien n'est ecrit. RESTAURER = true : remet Map028_Noel et les ShelfSlot d'avant, retire l'interieur riche.
--
-- CE QUE FAIT LE SCRIPT :
--   1. SAUVEGARDE : ServerStorage/MapBackups/2026-12-10_map028_z3_noel_riche/<magasin> : le dossier Interior/Map028_Noel (120 pieces) y est RANGE (OrigParent), jamais detruit.
--   2. PRESENTOIRS (Parts seulement, un par ShelfSlot, 0 MeshPart) : 9 types au theme de Noel (piles de cadeaux, traineau, etabli de lutin, tonneau de sucres d'orge, coffre a jouets,
--      sacs, maison en pain d'epices, bocal de bonbons, congere). 1er rang : dessus a 2,2 au-dessus du sol. 2e rang : etage a 4,0 sur un socle a deux marches, avec un decor haut derriere
--      la caisse. Les ShelfSlot ne changent que de POSITION (rotation gardee ; OrigCFrame existant garde ; position d'avant dans l'attribut Z3Riche_Avant). Le colis reste au ShelfSlot.
--   3. MURS : plaques de 0,2 a 0,41 en bandes de strates rouge, vert sapin et creme sur les 2 flancs et le fond ; poutres de plafond.
--   4. DECOR contre les murs et dans les coins (centre et allees de 5 studs libres) : grand sapin a facettes, cheminee en briques lisses (eteinte, sans lumiere), chaussettes, guirlandes,
--      couronnes, etabli de jouets avec panneau d'outils, traineau, sacs de cadeaux, bonhomme de neige, etageres de jouets, tonneaux de sucres d'orge. Nord et Sud sont differents
--      (autres emplacements, autres types de presentoirs, cheminee au fond au Nord et sur le flanc ouest au Sud...).
--   5. Sans lettres, sans Script, sans Highlight, sans lumiere. Or terne #C39443 seulement.
--   6. CONTROLES : salle 112,5 x 157,5 ; surface libre et allees de 5 studs ; chemin de 5 studs du GuardSpawn a chaque ShelfSlot ; points GuardPatrol hors meubles ; 12 studs libres devant la vitre
--      et devant la porte ; 300 rayons rue -> vitre (0 arrete) et 400 rayons vitre -> colis par ShelfSlot ; contrat et coque inchanges ; 0 Script / 0 Highlight / 0 lumiere ;
--      triangles (budget 15 000 dedans) ; chevauchements objet par objet (pieces du plan entre elles et contre la salle) ; pieces hors de la salle.
-- Jamais touches : Window, WindowFractured, Shutter, Door, Bounds, SignPart, InfoPoint, ReqSignPoint, GuardSpawn, GuardPatrol, Floor, coque, facade, Int_FlancG/D, Int_Fond, Int_Plafond, Vitrine_Fond_Haut, Int_Neon*.
local DRY_RUN = true
local RESTAURER = false
local DATE = "2026-12-10"
local DEV_PLACE_ID = 131580149465482
local TAG = "z3_noel_riche"
local TITRE = "[MAP-028 zone 3 Noel riche]"
local NOM_MODELE = "Map028_NoelRiche"
local OLD_MODELE = "Map028_Noel"
local STORES = { "Workspace.Map.Zone_3.STORE_Z3_MagasinNord", "Workspace.Map.Zone_3.STORE_Z3_MagasinSud" }
local STYLE_DE = { STORE_Z3_MagasinNord = "N", STORE_Z3_MagasinSud = "S" }
local BUDGET_TRI = 15000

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
			local p = (inv * a.WorldPosition)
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

local function mesurer(store, etiquette, ignorer, extras, slotsPlan, extrasRay)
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
		local p = (G.inv * gs.WorldPosition)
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
				local p = (G.inv * c.Position)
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
	local R = rayons(store, G, slots, ignorer, extrasRay or extras)
	M.rayons = R
	if R then
		local v = {}
		for k = 1, 10 do v[#v + 1] = tostring(R.parSlot[k] or "-") end
		note(("   [%s] rayons : %d de la rue vers la vitre, %d arretes ; %d de la vitre vers les colis, vus par slot (sur 40) : %s (mini %s)"):format(etiquette, R.total, R.arretes, R.nSlots * 40, table.concat(v, " "), R.nSlots > 0 and tostring(R.minVu) or "-"))
	end
	return M
end
-- ===================================================================================================================================================================
-- GEOMETRIE PURE (aucune API Roblox : se lance aussi avec luau.exe pour mesurer)
-- Repere S du magasin : x lateral (la porte est du cote +x), y = hauteur monde, z = profondeur (facade -78,75, fond +78,75). Sol 0,45, plafond 23,85, flancs a +-56,25.
-- Chaque piece : { n, g, shape, c = {x, y, z}, s = {sx, sy, sz}, r = matrice 3x3 a plat, col = "#RRGGBB", mat, coll }
-- <<GEO
local GEO = (function()
local M = {}
local F0, DEMI, ZB, ZF, YC = 0.45, 56.25, 78.75, -78.75, 23.85
local WX, WB = DEMI + 0.05, ZB + 0.05      -- dos des plaques de mur : enfonce de 0,05 dans la coque
local function rad(d) return d * math.pi / 180 end
local function mmul(a, b)
	local r = table.create(9, 0)
	for i = 0, 2 do
		for j = 0, 2 do
			local s = 0
			for k = 0, 2 do s += a[i * 3 + k + 1] * b[k * 3 + j + 1] end
			r[i * 3 + j + 1] = s
		end
	end
	return r
end
local function mrx(d) local c, s = math.cos(rad(d)), math.sin(rad(d)); return { 1, 0, 0, 0, c, -s, 0, s, c } end
local function mry(d) local c, s = math.cos(rad(d)), math.sin(rad(d)); return { c, 0, s, 0, 1, 0, -s, 0, c } end
local function mrz(d) local c, s = math.cos(rad(d)), math.sin(rad(d)); return { c, -s, 0, s, c, 0, 0, 0, 1 } end
local function eul(x, y, z) return mmul(mrx(x or 0), mmul(mry(y or 0), mrz(z or 0))) end
local function vsub(a, b) return { a[1] - b[1], a[2] - b[2], a[3] - b[3] } end
local function vlen(a) return math.sqrt(a[1] * a[1] + a[2] * a[2] + a[3] * a[3]) end
local function vnorm(a) local l = vlen(a); return { a[1] / l, a[2] / l, a[3] / l } end
local function vcross(a, b) return { a[2] * b[3] - a[3] * b[2], a[3] * b[1] - a[1] * b[3], a[1] * b[2] - a[2] * b[1] } end

local function newBuilder(emit, stem)
	local n = 0
	local b = {}
	local function add(shape, cx, cy, cz, sx, sy, sz, r, col, mat, coll)
		n += 1
		emit({ n = ("%s_%02d"):format(stem, n), g = stem, shape = shape, c = { cx, cy, cz }, s = { sx, sy, sz }, r = r, col = col, mat = mat, coll = coll or false })
	end
	function b.blk(sx, sy, sz, cx, cy, cz, col, mat, yaw, rxd, rzd, coll)
		add("Block", cx, cy, cz, sx, sy, sz, eul(rxd, yaw, rzd), col, mat, coll)
	end
	-- prisme a 6 pans : trois plaques de dia x 0,577 dia tournees de 60 degres ; axis = "y" (debout), "x" ou "z" (couche)
	function b.fac(axis, len, dia, cx, cy, cz, col, mat, coll, yaw)
		yaw = yaw or 0
		local w = dia * 0.5774
		for i = 0, 2 do
			local a = yaw + 60 * i
			local cc = (i == 0) and coll or false
			if axis == "y" then add("Block", cx, cy, cz, dia, len, w, eul(0, a, 0), col, mat, cc)
			elseif axis == "x" then add("Block", cx, cy, cz, len, dia, w, eul(a, 0, 0), col, mat, cc)
			else add("Block", cx, cy, cz, dia, w, len, eul(0, 0, a), col, mat, cc) end
		end
	end
	function b.beam(p1, p2, t, col, mat, ext, coll)
		local dir = vsub(p2, p1)
		local len = vlen(dir) + (ext or 0.3)
		local z = vnorm(dir)
		local ref = (math.abs(z[2]) > 0.98) and { 1, 0, 0 } or { 0, 1, 0 }
		local x = vnorm(vcross(ref, z))
		local y = vcross(z, x)
		local r = { x[1], y[1], z[1], x[2], y[2], z[2], x[3], y[3], z[3] }
		add("Block", (p1[1] + p2[1]) / 2, (p1[2] + p2[2]) / 2, (p1[3] + p2[3]) / 2, t, t, len, r, col, mat, coll)
	end
	-- plaque collee a un mur : wall = -1 (ouest), 1 (est), 0 (fond) ; e = distance du dos au plan du mur ; a = position le long du mur ; sa = largeur ; st = epaisseur
	function b.wall(wall, e, a, y, sa, sy, st, col, mat)
		if wall == 0 then add("Block", a, y, WB - e - st / 2, sa, sy, st, eul(0, 0, 0), col, mat, false)
		else add("Block", wall * (WX - e - st / 2), y, a, st, sy, sa, eul(0, 0, 0), col, mat, false) end
	end
	function b.count() return n end
	return b
end

-- repere d'un objet pose contre un mur : u le long du mur, y hauteur, v profondeur depuis la face du mur (v >= 0,5 : les plaques de mur font 0,4 au plus)
local function fr(b, wall, a0)
	local o = {}
	function o.pt(u, y, v)
		if wall == 0 then return { u + a0, y, ZB - v } end
		return { wall * (DEMI - v), y, a0 + u }
	end
	-- t = inclinaison dans le plan du mur (degres, de +u vers +y), yw = lacet autour de la verticale
	function o.blk(sa, sy, sd, u, y, v, col, mat, coll, t, yw)
		local p = o.pt(u, y, v)
		t = t or 0
		if wall == 0 then b.blk(sa, sy, sd, p[1], p[2], p[3], col, mat, yw or 0, 0, t, coll)
		else b.blk(sd, sy, sa, p[1], p[2], p[3], col, mat, yw or 0, -t, 0, coll) end
	end
	function o.fac(len, dia, u, y, v, col, mat, coll, yaw) local p = o.pt(u, y, v); b.fac("y", len, dia, p[1], p[2], p[3], col, mat, coll, yaw) end
	function o.beam(u1, y1, v1, u2, y2, v2, t, col, mat, ext, coll) b.beam(o.pt(u1, y1, v1), o.pt(u2, y2, v2), t, col, mat, ext, coll) end
	return o
end

local C = {
	rouge = "#B3242B", rougeF = "#8E1B22", brique = "#9A4A3A", briqueC = "#B5604A", briqueF = "#7E3B2E",
	vert = "#2F6B3A", vertF = "#285A32", vertC = "#3F8650", creme = "#F2EBDD", cremeF = "#D9CDB4", ["or"] = "#C39443",
	bois = "#8A5A3A", boisC = "#C9A66B", boisF = "#5E3B26", tan = "#B58B5A", pain = "#A8703C", gris = "#6B6F76", grisC = "#9AA0A8",
	neige = "#F4F6FA", noir = "#2B2B30", carotte = "#D9762B", suie = "#3A3030",
}
local SP = "SmoothPlastic"

-- ---- presentoirs : (b, T, Fb, v, hi) ; T = dessus (= ShelfSlot), Fb = dessus du support de depart, v = 1 ou 2, hi = decor haut derriere la caisse (2e rang)
-- origine locale = le ShelfSlot ; la caisse occupe a peu pres +-1,8 ; le decor haut est a z >= +2,2
local K = {}
local function top(b, T, w, dp, col, mat, yaw, th, dz, coll)
	th = th or 0.5
	b.blk(w, th, dp, 0, T - th / 2, dz or 0, col, mat, yaw or 0, 0, 0, coll)
end
local function ext(b, T, w, dz, col)   -- prolongement du dessus vers l'arriere pour porter le decor haut
	b.blk(w, 0.5, 2.6, 0, T - 0.25, dz, col, SP, 0)
end

function K.cadeaux(b, T, Fb, v, hi)
	local h = T - Fb
	local s = (v == 2) and -1 or 1
	local h1, h2 = 0.46 * h, 0.30 * h
	local c1, c2 = (v == 2) and C.vert or C.rouge, (v == 2) and C.rouge or C.vert
	b.blk(7.2, h1, 5.4, 0, Fb + h1 / 2, 0, c1, SP, 4 * s, 0, 0, true)
	b.blk(7.3, h1 + 0.02, 0.8, 0, Fb + h1 / 2, 0, C.creme, SP, 4 * s)
	b.blk(0.8, h1 + 0.02, 5.5, 0, Fb + h1 / 2, 0, C.creme, SP, 4 * s)
	b.blk(6.2, h2, 4.5, 0.2 * s, Fb + h1 + h2 / 2, 0, c2, SP, -13 * s)
	b.blk(6.3, h2 + 0.02, 0.7, 0.2 * s, Fb + h1 + h2 / 2, 0, C.creme, SP, -13 * s)
	b.blk(0.7, h2 + 0.02, 4.6, 0.2 * s, Fb + h1 + h2 / 2, 0, C.creme, SP, -13 * s)
	top(b, T, 6.8, 4.8, C.creme, SP, 8 * s, h - h1 - h2)
	b.blk(1.3, 0.5, 0.6, 2.9 * s, T + 0.25, -1.9, C["or"], SP, 20)
	b.blk(0.6, 0.5, 1.3, 2.9 * s, T + 0.25, -1.9, C["or"], SP, 20)
	b.blk(1.9, 1.7, 1.9, 4.7 * s, Fb + 0.85, -2.0, C["or"], SP, 20)
	b.blk(1.5, 1.2, 1.5, -4.5 * s, Fb + 0.6, 2.2, C.rougeF, SP, -25)
	if hi then
		ext(b, T, 7.0, 3.4, C.creme)
		b.blk(2.8, 2.0, 2.4, -2.2 * s, T + 1.0, 3.4, C.vert, SP, 12 * s)
		b.blk(0.5, 2.02, 2.5, -2.2 * s, T + 1.0, 3.4, C.creme, SP, 12 * s)
		b.blk(2.2, 1.8, 2.0, -2.0 * s, T + 2.9, 3.4, C.rouge, SP, -18 * s)
		b.blk(1.6, 1.5, 1.6, -1.9 * s, T + 4.55, 3.4, C.creme, SP, 30)
		b.blk(2.6, 2.4, 2.2, 2.4 * s, T + 1.2, 3.4, C.rouge, SP, -9 * s)
		b.blk(2.0, 1.8, 1.8, 2.3 * s, T + 3.3, 3.4, C.vert, SP, 20 * s)
		b.blk(1.3, 1.3, 0.3, 2.3 * s, T + 4.9, 3.4, C["or"], SP, 0, 0, 45)
	end
end

function K.traineau(b, T, Fb, v, hi)
	local s = (v == 2) and -1 or 1
	for _, z in { -2.1, 2.1 } do
		b.blk(7.6, 0.4, 0.5, 0, Fb + 0.25, z, C["or"], SP, 0, 0, 0, z < 0)
		b.blk(1.4, 0.4, 0.5, 4.1, Fb + 0.55, z, C["or"], SP, 0, 0, 20)
		for _, u in { -2.8, 2.8 } do b.blk(0.45, T - Fb - 0.5, 0.45, u, Fb + 0.25 + (T - Fb - 0.5) / 2 + 0.2, z, C["or"], SP) end
	end
	b.blk(7.4, 0.5, 4.8, 0, T - 0.25, 0, C.rouge, SP, 0, 0, 0, true)
	b.blk(7.5, 0.3, 4.9, 0, T - 0.65, 0, C["or"], SP)
	b.blk(7.0, 0.45, 0.4, 0, T + 0.22, -2.3, (v == 2) and C.vert or C.rouge, SP)
	b.blk(7.0, 1.0, 0.4, 0, T + 0.5, 2.3, (v == 2) and C.vert or C.rouge, SP)
	b.blk(7.1, 0.25, 0.45, 0, T + 1.1, 2.3, C["or"], SP)
	b.blk(0.5, 1.6, 4.8, 3.9, T + 0.9, 0, C.rouge, SP, 0, 0, -18)
	b.blk(0.5, 1.7, 4.8, -3.6, T + 0.95, 0, C.rouge, SP)
	b.blk(1.8, 0.5, 4.2, -2.6 * s, T + 0.25, 0, C.creme, SP, 0)
	b.fac("y", 1.4, 2.0, -2.9, T + 0.7, -0.9, C.tan, "Fabric")
	b.blk(1.1, 1.1, 1.1, 2.6 * s, T + 0.55, 1.2, C.vert, SP, 20)
	if hi then
		ext(b, T, 7.2, 3.4, C.rougeF)
		b.fac("y", 4.4, 4.2, -2.4 * s, T + 2.2, 3.4, C.tan, "Fabric")
		b.blk(3.4, 0.5, 0.5, -2.4 * s, T + 4.5, 3.4, C.rouge, SP, 0)
		b.blk(2.4, 2.2, 2.0, 2.6 * s, T + 1.1, 3.4, C.vert, SP, 15)
		b.blk(1.8, 1.6, 1.6, 2.4 * s, T + 3.0, 3.4, C.creme, SP, -20)
		b.beam({ 0.2, T + 0.2, 3.4 }, { 0.6, T + 5.2, 3.4 }, 0.5, C.boisF, "Wood", 0.1)
		b.blk(1.6, 1.0, 0.3, 1.4, T + 4.8, 3.4, C.rouge, SP, 0)
	end
end

function K.etabli(b, T, Fb, v, hi)
	local h = T - Fb
	local s = (v == 2) and -1 or 1
	for _, u in { -3.2, 3.2 } do
		for _, z in { -1.9, 1.9 } do b.blk(0.9, h - 0.5, 0.9, u, Fb + (h - 0.5) / 2, z, C.bois, "Wood", 0, 0, 0, true) end
	end
	b.blk(6.8, 0.4, 4.2, 0, Fb + 0.9, 0, C.boisF, "WoodPlanks")
	top(b, T, 7.4, 5.0, C.boisC, "WoodPlanks", 2 * s, 0.5, 0, true)
	b.blk(2.6, 0.9, 0.3, -2.0, Fb + 1.6, -2.6, C.boisF, "Wood")
	b.blk(2.6, 0.9, 0.3, 1.8, Fb + 1.6, -2.6, C.boisF, "Wood")
	b.blk(0.9, 0.7, 1.1, -3.1 * s, T + 0.35, -1.7, C.gris, SP)
	b.blk(0.35, 1.3, 0.35, 2.9 * s, T + 0.65, -1.6, C.boisF, "Wood", 0, 0, 25)
	b.blk(1.0, 0.5, 0.5, 2.7 * s, T + 1.3, -1.6, C.gris, SP, 0, 0, 25)
	b.blk(1.0, 1.0, 1.0, 3.6 * s, T + 0.5, 1.2, C.rouge, SP, 18)
	b.blk(0.8, 0.8, 0.8, 3.5 * s, T + 1.3, 1.1, C.vert, SP, -12)
	b.fac("y", 0.9, 1.2, -3.0 * s, Fb + 0.6, 2.8, C.rouge, SP)
	b.fac("y", 0.9, 1.2, 2.4 * s, Fb + 0.45, -2.9, C["or"], SP)
	if hi then
		ext(b, T, 7.0, 3.4, C.boisC)
		b.blk(7.4, 5.4, 0.35, 0, T + 2.95, 3.9, C.boisC, "WoodPlanks")
		b.blk(7.4, 0.35, 0.8, 0, T + 5.8, 3.9, C.boisF, "Wood")
		for i, tl in { { -2.8, 3.8, 0.5, 2.6, C.grisC }, { -1.2, 3.4, 0.4, 2.2, C.boisF }, { 0.5, 3.9, 0.5, 2.8, C.grisC }, { 2.0, 3.5, 0.6, 2.0, C.rouge }, { 3.0, 3.9, 0.4, 2.4, C.vertF } } do
			b.blk(tl[3], tl[4], 0.3, tl[1] * s, T + tl[2], 3.6, tl[5], SP, 0, 0, (i % 2 == 0) and 6 or -6)
		end
		for i = 0, 2 do b.blk(0.9, 0.9, 0.9, (-2.2 + i * 2.2) * s, T + 6.4, 3.9, (i == 1) and C.rouge or ((i == 0) and C.vert or C.creme), SP, 15 * i) end
	end
end

function K.tonneau(b, T, Fb, v, hi)
	local h = T - Fb
	local n = 4
	local lh = (h - 0.4) / n
	local ds = { 4.8, 5.4, 5.4, 4.8 }
	for i = 1, n do b.fac("y", lh, ds[i], 0, Fb + lh * (i - 0.5), 0, (i % 2 == ((v == 2) and 0 or 1)) and C.rouge or C.creme, SP, true, 10 * i) end
	b.fac("y", 0.4, 5.6, 0, T - 0.2, 0, C.creme, SP, false, 0)
	b.fac("y", 0.2, 5.0, 0, T - 0.4, 0, C.rougeF, SP, false, 15)
	for i, u in { -2.3, 0, 2.3 } do
		local z = 2.1 + 0.2 * (i % 2)
		b.blk(0.45, 0.55, 0.45, u, T + 0.28, z, C.rouge, SP)
		b.blk(0.45, 0.55, 0.45, u, T + 0.83, z, C.creme, SP)
		b.blk(0.45, 0.55, 0.45, u, T + 1.38, z, C.rouge, SP)
		b.blk(0.9, 0.45, 0.45, u + 0.2, T + 1.85, z, C.rouge, SP)
	end
	b.blk(1.6, 0.9, 1.6, 3.5, Fb + 0.45, -2.5, C.creme, SP, 20)
	b.blk(1.2, 1.0, 1.2, -3.6, Fb + 0.5, 2.6, C.rouge, SP, -15)
	if hi then
		ext(b, T, 6.0, 3.0, C.creme)
		for i, u in { -2.4, 0.4, 3.0 } do
			local hh = 4.2 + 0.6 * (i % 2)
			local nb = 6
			for k = 0, nb - 1 do b.blk(0.55, hh / nb, 0.55, u, T + (k + 0.5) * hh / nb, 3.2, (k % 2 == 0) and C.rouge or C.creme, SP) end
			b.blk(1.1, 0.5, 0.55, u + 0.3, T + hh + 0.2, 3.2, C.rouge, SP)
			b.blk(0.55, 0.9, 0.55, u + 0.85, T + hh - 0.15, 3.2, C.creme, SP)
		end
	end
end

function K.coffre(b, T, Fb, v, hi)
	local h = T - Fb
	local s = (v == 2) and -1 or 1
	b.blk(7.0, h - 0.9, 4.8, 0, Fb + (h - 0.9) / 2, 0, C.bois, "WoodPlanks", 2 * s, 0, 0, true)
	for _, u in { -2.6, 0, 2.6 } do b.blk(0.55, h - 0.9, 4.95, u, Fb + (h - 0.9) / 2, 0, C["or"], SP, 2 * s) end
	b.blk(7.4, 0.9, 5.2, 0, T - 0.45, 0, C.boisF, "WoodPlanks", 2 * s)
	b.blk(1.0, 0.8, 0.35, 0, T - 1.1, -2.5, C["or"], SP)
	b.blk(1.6, 1.4, 1.6, 4.9 * s, Fb + 0.7, -1.4, C.rouge, SP, 25)
	b.blk(1.2, 1.2, 1.2, 4.4 * s, Fb + 0.6, 1.4, C.vert, SP, -15)
	b.blk(1.0, 1.0, 1.0, -4.5 * s, Fb + 0.5, -2.0, C.creme, SP, 10)
	b.fac("y", 1.3, 1.1, -4.2 * s, Fb + 0.65, 2.4, C.vertC, SP)
	b.blk(1.1, 0.7, 0.7, -4.3 * s, Fb + 0.35, 0.1, C.rougeF, SP, 40)
	if hi then
		ext(b, T, 6.8, 3.2, C.boisF)
		b.blk(7.0, 4.4, 0.4, 0, T + 2.4, 3.9, C.boisF, "WoodPlanks", 0, -9)
		for i = 0, 3 do b.blk(0.5, 4.2, 0.45, (-2.6 + i * 1.75) * s, T + 2.4, 3.65, (i % 2 == 0) and C["or"] or C.boisC, SP, 0, -9) end
		b.blk(1.6, 1.6, 1.6, -2.6 * s, T + 0.8, 2.7, C.rouge, SP, 12)
		b.blk(1.3, 1.3, 1.3, 2.4 * s, T + 0.65, 2.6, C.vert, SP, -18)
		b.blk(1.1, 1.1, 1.1, 2.4 * s, T + 1.8, 2.6, C.creme, SP, 30)
	end
end

function K.sacs(b, T, Fb, v, hi)
	local h = T - Fb
	local s = (v == 2) and -1 or 1
	local lh = (h - 0.5) / 2
	for i, p in { { -2.5, -1.2 }, { 2.4, -1.4 }, { -2.3, 1.6 }, { 2.5, 1.5 } } do
		b.fac("y", lh, 3.4, p[1], Fb + lh / 2, p[2], (i % 2 == 0) and C.tan or C.pain, "Fabric", i <= 2, 10 * i)
		b.fac("y", lh, 3.2, p[1] + 0.1 * s, Fb + lh * 1.5, p[2] + 0.1, (i % 2 == 0) and C.pain or C.tan, "Fabric", false, 20 + 7 * i)
		b.blk(3.3, 0.3, 3.3, p[1], Fb + lh + 0.05, p[2], C.rouge, SP, 15)
	end
	top(b, T, 7.2, 5.0, C.boisC, "WoodPlanks", 3 * s, 0.5)
	b.blk(1.5, 1.2, 1.3, 4.9 * s, Fb + 0.6, 0.2, C.creme, SP, 18)
	b.blk(1.8, 0.35, 1.0, -3.0, T + 0.18, 1.7, C.rouge, SP, 25)
	if hi then
		ext(b, T, 7.0, 3.5, C.boisC)
		b.fac("y", 4.6, 5.0, -1.2 * s, T + 2.3, 3.6, C.tan, "Fabric")
		b.blk(4.2, 0.5, 4.2, -1.2 * s, T + 4.8, 3.6, C.rouge, SP, 20)
		b.fac("y", 1.1, 2.4, -1.2 * s, T + 5.3, 3.6, C.tan, "Fabric")
		b.blk(1.5, 1.4, 1.4, 1.6 * s, T + 5.4, 3.5, C.vert, SP, 25)
		b.blk(1.1, 1.1, 1.1, 2.4 * s, T + 5.2, 3.3, C["or"], SP, -20)
		b.blk(2.0, 2.2, 2.0, 3.2 * s, T + 1.1, 3.5, C.creme, SP, 12)
	end
end

function K.maison(b, T, Fb, v, hi)
	local h = T - Fb
	local s = (v == 2) and -1 or 1
	b.blk(7.0, h - 0.5, 4.8, 0, Fb + (h - 0.5) / 2, 0, C.pain, SP, 2 * s, 0, 0, true)
	for _, u in { -2.2, 0, 2.2 } do b.blk(1.1, 1.1, 0.15, u, Fb + (h - 0.5) * 0.55, -2.45, C.creme, SP) end
	b.blk(7.1, 0.3, 4.9, 0, Fb + h - 0.65, 0, C.creme, SP, 2 * s)
	top(b, T, 7.4, 5.2, C.creme, SP, 2 * s, 0.35)
	for _, p in { { -3.6, -2.5 }, { 3.6, -2.5 }, { -3.6, 2.5 }, { 3.6, 2.5 } } do b.blk(0.8, 0.8, 0.8, p[1], T + 0.2, p[2], (p[1] * p[2] > 0) and C.rouge or C.vert, SP, 45) end
	b.fac("y", 0.3, 1.4, 3.6 * s, Fb + 0.15, -3.0, C.rouge, SP)
	b.fac("y", 0.3, 1.4, -3.5 * s, Fb + 0.15, 3.0, C.vertC, SP)
	if hi then
		ext(b, T, 7.2, 3.4, C.creme)
		b.blk(5.6, 0.5, 3.0, 0, T + 0.25, 3.7, C.pain, SP)
		b.blk(5.8, 0.45, 2.4, 0, T + 2.95, 2.9, C.briqueF, SP, 0, -38)
		b.blk(5.8, 0.45, 2.4, 0, T + 2.95, 4.5, C.briqueF, SP, 0, 38)
		b.blk(4.8, 2.2, 0.4, 0, T + 1.35, 2.4, C.pain, SP)
		b.blk(4.8, 2.2, 0.4, 0, T + 1.35, 5.0, C.pain, SP)
		b.blk(1.0, 2.0, 1.0, 1.9, T + 4.5, 4.0, C.brique, SP)
		for i = 0, 3 do b.blk(0.7, 0.7, 0.3, -2.0 + i * 1.3, T + 3.0, 2.0, (i % 2 == 0) and C.rouge or C.creme, SP, 45) end
	end
end

function K.bocal(b, T, Fb, v, hi)
	local h = T - Fb
	local s = (v == 2) and -1 or 1
	local cols = { C.rouge, C.vertC, C.creme, C["or"], C.rouge, C.vert }
	b.fac("y", h - 0.5, 5.0, 0, Fb + (h - 0.5) / 2, 0, C.cremeF, SP, true, 15)
	for i = 0, 11 do
		local a = i * 0.9 + 0.3
		b.blk(0.9, 0.9, 0.9, 1.9 * math.cos(a), Fb + 0.5 + (i % 3) * (h - 1.4) / 3, 1.9 * math.sin(a) - 0.2, cols[(i % 6) + 1], SP, 20 * i)
	end
	top(b, T, 6.2, 4.8, C.rougeF, SP, 6 * s, 0.5)
	b.fac("y", 0.4, 5.4, 0, T - 0.65, 0, C.creme, SP, false, 30)
	for i = 0, 5 do b.fac("y", 0.3, 1.2, -3.6 + i * 1.45, Fb + 0.15, -2.9 + 0.2 * (i % 2), cols[i + 1], SP) end
	if hi then
		ext(b, T, 6.4, 3.2, C.rougeF)
		b.fac("y", 3.0, 3.4, -2.2 * s, T + 1.5, 3.4, C.cremeF, SP)
		b.fac("y", 0.45, 3.6, -2.2 * s, T + 3.2, 3.4, C.rouge, SP)
		b.fac("y", 2.4, 2.8, 2.5 * s, T + 1.2, 3.4, C.cremeF, SP)
		b.fac("y", 0.4, 3.0, 2.5 * s, T + 2.6, 3.4, C.vert, SP)
		for i = 0, 4 do b.blk(0.8, 0.8, 0.8, (-2.6 + i * 0.4) * s, T + 3.7 + i * 0.1, 3.4, cols[i + 1], SP, 20 * i) end
	end
end

function K.neige(b, T, Fb, v, hi)
	local h = T - Fb
	local s = (v == 2) and -1 or 1
	b.blk(7.2, h * 0.5, 5.2, 0, Fb + h * 0.25, 0, C.neige, SP, 5 * s, 0, 0, true)
	b.blk(6.4, h * 0.3, 4.6, 0.2 * s, Fb + h * 0.65, 0, C.cremeF, SP, -10 * s)
	top(b, T, 6.8, 4.9, C.neige, SP, 8 * s, h * 0.2)
	for i = 0, 5 do
		local u = -3.0 + i * 1.2
		local sy = 0.6 + 0.35 * (i % 3)
		b.blk(0.4, sy, 0.4, u, T - h * 0.2 - 0.05 - sy / 2, -2.5, C.grisC, SP, 0, 0, 0)
	end
	b.blk(1.8, 1.4, 1.8, 4.8 * s, Fb + 0.7, -1.0, C.neige, SP, 30)
	b.blk(1.4, 1.1, 1.4, -4.6 * s, Fb + 0.55, 1.2, C.neige, SP, -20)
	b.blk(1.3, 1.1, 0.5, -3.0 * s, T + 0.55, 2.0, C.vertF, SP, 0, 0, 0)
	b.blk(1.3, 0.9, 0.5, -2.2 * s, T + 0.45, 2.2, C.vert, SP, 0, 0, 0)
	if hi then
		ext(b, T, 6.4, 3.2, C.neige)
		b.fac("y", 2.6, 4.2, -1.5 * s, T + 1.3, 3.4, C.neige, SP)
		b.fac("y", 2.2, 3.0, -1.5 * s, T + 3.7, 3.4, C.neige, SP)
		b.blk(0.4, 0.4, 0.4, -2.0 * s, T + 4.0, 2.4, C.noir, SP)
		b.blk(0.4, 0.4, 0.4, -1.0 * s, T + 4.0, 2.4, C.noir, SP)
		b.beam({ -1.5 * s, T + 3.6, 2.2 }, { -1.5 * s, T + 3.5, 1.2 }, 0.4, C.carotte, SP, 0.1)
		b.fac("y", 0.3, 3.6, -1.5 * s, T + 4.9, 3.4, C.noir, SP)
		b.fac("y", 1.2, 2.2, -1.5 * s, T + 5.5, 3.4, C.noir, SP)
		b.blk(2.6, 0.4, 2.6, 2.6 * s, T + 0.2, 3.4, C.neige, SP, 15)
		b.blk(1.6, 1.2, 1.6, 2.6 * s, T + 0.9, 3.4, C.neige, SP, 40)
	end
end

local function pres(emit, kind, k, T, Fb, v, hi, x0, z0, socle)
	local b = newBuilder(function(sp) sp.c[1] += x0; sp.c[3] += z0; emit(sp) end, ("Pres%02d_%s"):format(k, kind))
	if socle then
		b.blk(8.8, 0.6, 6.6, 0, F0 + 0.3, 0, C.rougeF, SP, 0, 0, 0, true)
		b.blk(8.1, 0.6, 6.0, 0, F0 + 0.9, 0, C.vertF, SP, 0)
		b.blk(8.2, 0.12, 6.1, 0, F0 + 1.14, 0, C["or"], SP, 0)
	end
	K[kind](b, T, Fb, v, hi)
end

-- ---- decor de salle ------------------------------------------------------------------------------------------------------------------------------------------
local function sapin(b, x, z, sc)
	b.fac("y", 3.2, 2.6 * sc, x, F0 + 1.6, z, C.boisF, "Wood", true)
	b.fac("y", 0.5, 6.0 * sc, x, F0 + 0.25, z, C.rougeF, SP, false)
	local dias = { 15, 12.6, 10.4, 8.2, 6.0, 3.8 }
	local cols = { C.vertF, C.vert, C.vertC, C.vert, C.vertC, C.vertF }
	local y = F0 + 2.4
	for i, d in dias do
		b.fac("y", 3.0, d * sc, x, y + 1.5, z, cols[i], "Fabric", i <= 2, 30 * (i % 2))
		y += 2.5
	end
	local bead = { C.rouge, C["or"], C.creme }
	for k = 0, 11 do
		local a = k * 1.3
		local r = (7.0 * (1 - k / 13) + 0.6) * sc
		b.blk(0.55, 0.55, 0.55, x + r * math.cos(a), F0 + 3.4 + k * 1.3, z + r * math.sin(a), bead[(k % 3) + 1], SP, 20 * k)
	end
	for k = 0, 9 do
		local a = k * 2.4
		local lvl = k % 6
		local r = (dias[lvl + 1] / 2 - 0.3) * sc
		b.blk(0.8, 0.8, 0.8, x + r * math.cos(a), F0 + 3.3 + lvl * 2.5, z + r * math.sin(a), (k % 2 == 0) and C.rouge or C["or"], SP, 15 * k)
	end
	b.blk(2.2, 2.2, 0.4, x, F0 + 17.7, z, C["or"], SP, 0)
	b.blk(2.2, 2.2, 0.4, x, F0 + 17.7, z, C["or"], SP, 0, 0, 45)
	b.blk(0.4, 2.2, 2.2, x, F0 + 17.7, z, C["or"], SP, 0, 0, 45)
end

local function cheminee(b, wall, a0)
	local o = fr(b, wall, a0)
	local y0 = F0 + 0.5
	o.blk(22, 0.5, 8.6, 0, F0 + 0.25, 4.8, C.grisC, "Slate", true)
	local hh, nc = 1.55, 6
	local bc = { C.brique, C.briqueC, C.briqueF }
	for _, s in { -1, 1 } do
		for i = 0, nc - 1 do
			o.blk(5.2 - 0.2 * (i % 2), hh, 6.2, s * 7.5 + 0.1 * (i % 2) * s, y0 + hh * (i + 0.5), 3.7, bc[((i + ((s > 0) and 1 or 0)) % 3) + 1], SP, true)
		end
	end
	o.blk(9.8, hh * nc, 0.5, 0, y0 + hh * nc / 2, 0.75, C.suie, SP)
	o.blk(6.4, 0.9, 0.9, 0, y0 + 0.5, 2.2, C.boisF, "Wood", false, 0)
	o.blk(5.8, 0.8, 0.9, 0.3, y0 + 1.4, 2.0, C.bois, "Wood", false, 0)
	o.blk(8.4, 0.2, 3.4, 0, y0 + 0.1, 2.6, C.suie, SP)
	local yl = y0 + hh * nc
	o.blk(17, 1.1, 6.4, 0, yl + 0.55, 3.8, C.briqueF, SP)
	local ym = yl + 1.1 + 0.3
	o.blk(22, 0.6, 7.8, 0, ym, 4.5, C.boisF, "Wood")
	local n2 = 7
	local ytop = YC - 0.15
	local hc = (ytop - (ym + 0.3)) / n2
	for i = 0, n2 - 1 do
		o.blk(13 - 0.4 * (i % 2), hc, 5.2, 0.15 * (i % 2), ym + 0.3 + hc * (i + 0.5), 3.2, bc[(i % 3) + 1], SP, i == 0)
	end
	o.blk(13.8, 0.5, 5.6, 0, ym + 0.3 + hc * 3.5, 3.2, C.boisF, "Wood")
	for i, u in { -8, -4, 0, 4, 8 } do
		local col = (i % 2 == 0) and C.rouge or C.vert
		o.blk(1.2, 2.8, 0.5, u, ym - 0.3 - 1.4, 8.6, col, "Fabric")
		o.blk(1.6, 0.8, 0.6, u, ym - 0.3 - 0.2, 8.6, C.creme, "Fabric")
		o.blk(1.9, 1.0, 0.5, u + 0.5, ym - 0.3 - 2.9, 8.6, col, "Fabric")
	end
	for i = 0, 9 do o.blk(1.9, 0.8, 1.3, -9.5 + i * 2.1, ym + 0.7, 5.4 + 0.2 * (i % 2), C.vert, "Fabric", false, 0, 8 * (i % 3 - 1)) end
	for i = 0, 3 do o.blk(0.7, 0.7, 0.7, -9.0 + i * 5.4, ym + 1.5, 5.6, C.rouge, SP, false, 0, 20 * i) end
	for _, u in { -9.6, 9.6 } do
		o.blk(0.8, 2.4, 0.8, u, ym + 1.5, 6.3, C.creme, SP)
		o.blk(0.3, 0.4, 0.3, u, ym + 2.9, 6.3, C["or"], SP)
	end
end

local function couronne(b, wall, a0, y0)
	local o = fr(b, wall, a0)
	for k = 0, 9 do
		local phi = k * 36
		local pu, py = 2.5 * math.cos(rad(phi)), 2.5 * math.sin(rad(phi))
		o.blk(1.9, 0.95, 0.9, pu, y0 + py, 0.95, (k % 2 == 0) and C.vert or C.vertC, "Fabric", false, phi + 90)
	end
	o.blk(1.8, 0.7, 0.5, -0.6, y0 - 2.5, 1.5, C.rouge, SP, false, 25)
	o.blk(1.8, 0.7, 0.5, 0.6, y0 - 2.5, 1.5, C.rouge, SP, false, -25)
	o.blk(0.7, 0.7, 0.5, 0, y0 - 2.5, 1.6, C.rougeF, SP)
	for _, p in { { 1.6, 1.4 }, { -1.9, 0.6 }, { 0.4, 2.1 } } do o.blk(0.45, 0.45, 0.45, p[1], y0 + p[2], 1.5, C.rouge, SP) end
end

local function guirlande(b, wall, a0, ua, ub, y, sag)
	local o = fr(b, wall, a0)
	local n = 6
	local pts = {}
	for i = 0, n do
		local t = i / n
		pts[#pts + 1] = { ua + (ub - ua) * t, y - sag * 4 * t * (1 - t) }
	end
	local bead = { C.rouge, C["or"], C.creme }
	for i = 1, n do
		o.beam(pts[i][1], pts[i][2], 0.8, pts[i + 1][1], pts[i + 1][2], 0.8, 0.75, (i % 2 == 0) and C.vert or C.vertC, "Fabric", 0.15)
		o.blk(0.7, 0.7, 0.7, pts[i][1], pts[i][2] - 0.3, 1.2, bead[(i % 3) + 1], SP, false, 0, 15 * i)
	end
end

local function chaussettes(b, wall, a0, n)
	local o = fr(b, wall, a0)
	local L = n * 2.6 + 1
	o.blk(L, 0.6, 0.7, 0, 12.0, 0.9, C.boisF, "Wood")
	for i = 1, n do
		local u = -L / 2 + 1.3 + (i - 1) * 2.6
		local col = (i % 2 == 0) and C.rouge or C.vert
		o.blk(0.5, 0.5, 0.5, u, 11.4, 1.4, C["or"], SP)
		o.blk(1.1, 2.4, 0.5, u, 10.0, 1.3, col, "Fabric")
		o.blk(1.5, 0.7, 0.6, u, 11.1, 1.3, C.creme, "Fabric")
		o.blk(1.6, 0.9, 0.5, u + 0.45, 8.6, 1.3, col, "Fabric")
	end
end

local function etagere(b, wall, a0, ys)
	local o = fr(b, wall, a0)
	local cols = { C.rouge, C.vert, C.creme, C["or"], C.vertC, C.rougeF }
	for si, y in ys do
		o.blk(15, 0.45, 2.4, 0, y, 1.7, C.boisC, "WoodPlanks")
		for _, u in { -7, 7 } do o.blk(0.5, 1.2, 1.8, u, y - 0.8, 1.5, C.boisF, "Wood") end
		for i = 0, 6 do
			local u = -6.2 + i * 2.05
			local ty = (i + si) % 3
			if ty == 0 then o.blk(1.3, 1.3, 1.3, u, y + 0.88, 1.8, cols[((i + si) % 6) + 1], SP, false, 0, 10 * i)
			elseif ty == 1 then o.fac(1.5, 1.2, u, y + 1.0, 1.8, cols[((i + si) % 6) + 1], SP)
			else o.blk(0.9, 1.7, 0.9, u, y + 1.1, 1.8, cols[((i + si + 2) % 6) + 1], SP) end
		end
	end
end

local function sacsMur(b, wall, a0, v0)
	local o = fr(b, wall, a0)
	for i, p in { { -4.2, 2.5, 1.0 }, { 0, 3.1, 1.1 }, { 4.2, 2.4, 0.9 }, { -2.0, 5.2, 0.8 }, { 2.3, 5.6, 1.0 } } do
		local hgt = 3.4 * p[3]
		local lv = (i > 3) and 3.3 or 0
		o.fac(hgt, 3.4, p[1], F0 + hgt / 2 + ((i > 3) and 3.0 or 0), p[2] + 0.2, (i % 2 == 0) and C.tan or C.pain, "Fabric", i <= 3, 12 * i)
		o.blk(3.0, 0.4, 3.0, p[1], F0 + hgt + 0.1 + ((i > 3) and 3.0 or 0), p[2] + 0.2, C.rouge, SP, false, 0, 15)
	end
	o.blk(1.8, 1.8, 1.8, 7.0, F0 + 0.9, 4.0, C.vert, SP, false, 0, 15)
	o.blk(1.4, 1.4, 1.4, 7.3, F0 + 2.5, 3.9, C.creme, SP, false, 0, -20)
end

local function tonneauMur(b, wall, a0, u0)
	local o = fr(b, wall, a0)
	local rings = { 4.8, 5.4, 4.8 }
	for i, d in rings do o.fac(1.4, d, u0, F0 + 0.7 + (i - 1) * 1.4, 3.5, (i % 2 == 1) and C.rouge or C.creme, SP, i == 1, 10 * i) end
	o.fac(0.3, 4.8, u0, F0 + 4.5, 3.5, C.cremeF, SP, false, 20)
	for i, du in { -1.6, 0, 1.6 } do
		local hh = 3.4 + 0.5 * (i % 2)
		for k = 0, 4 do o.blk(0.5, hh / 5, 0.5, u0 + du, F0 + 4.6 + (k + 0.5) * hh / 5, 3.5 + 0.3 * du / 1.6, (k % 2 == 0) and C.rouge or C.creme, SP) end
		o.blk(1.0, 0.5, 0.5, u0 + du + 0.3, F0 + 4.7 + hh + 0.2, 3.5, C.rouge, SP)
	end
end

local function traineauMur(b, wall, a0)
	local o = fr(b, wall, a0)
	for _, v in { 1.6, 5.0 } do
		o.blk(15, 0.6, 0.8, 0, F0 + 0.3, v, C["or"], SP, v < 3)
		o.blk(3.2, 0.6, 0.8, 8.3, F0 + 1.45, v, C["or"], SP, false, 38)
		for _, u in { -4.5, 4.5 } do o.blk(0.6, 1.2, 0.6, u, F0 + 1.0, v, C["or"], SP) end
	end
	o.blk(13.6, 0.6, 5.8, 0, F0 + 1.7, 3.3, C.rouge, SP, true)
	for _, v in { 0.9, 5.7 } do
		o.blk(13.2, 1.9, 0.5, 0, F0 + 3.0, v, C.rouge, SP)
		o.blk(13.3, 0.35, 0.6, 0, F0 + 2.4, v, C["or"], SP)
		o.blk(13.3, 0.3, 0.6, 0, F0 + 3.9, v, C["or"], SP)
	end
	o.blk(0.7, 4.4, 5.8, -6.9, F0 + 3.9, 3.3, C.rouge, SP)
	o.blk(0.4, 4.4, 5.8, -7.4, F0 + 3.9, 3.3, C["or"], SP)
	o.blk(0.7, 3.4, 5.8, 6.9, F0 + 3.5, 3.3, C.rouge, SP, false, -22)
	o.blk(4.4, 0.9, 5.0, -3.8, F0 + 2.4, 3.3, C.creme, SP)
	o.fac(4.2, 4.6, -2.4, F0 + 4.7, 3.3, C.tan, "Fabric")
	o.blk(3.8, 0.45, 3.8, -2.4, F0 + 6.9, 3.3, C.rouge, SP, false, 0, 20)
	for i, p in { { 3.2, 1.9, C.vert }, { 5.2, 1.5, C.creme }, { 2.6, 2.6, C["or"] }, { 4.6, 2.4, C.rougeF }, { 3.4, 4.7, C.vertC } } do
		local sz = 1.6 + 0.2 * (i % 2)
		o.blk(sz, sz, sz, p[1], F0 + 2.0 + sz / 2 + ((i > 3) and 1.5 or 0), p[2] + 0.5, p[3], SP, false, 0, 15 * i)
	end
	o.beam(7.0, F0 + 1.3, 2.0, 15.5, F0 + 0.5, 2.0, 0.5, C.boisF, "Wood", 0.1)
	o.beam(7.0, F0 + 1.3, 4.6, 15.5, F0 + 0.5, 4.6, 0.5, C.boisF, "Wood", 0.1)
	o.blk(0.6, 0.6, 3.2, 15.5, F0 + 0.4, 3.3, C.boisF, "Wood")
end

local function etabliMural(b, wall, a0)
	local o = fr(b, wall, a0)
	local yT = F0 + 4.4
	o.blk(16, 0.7, 4.8, 0, yT - 0.35, 3.3, C.boisC, "WoodPlanks")
	for _, u in { -7.2, 7.2 } do
		for _, v in { 1.2, 5.4 } do o.blk(1.0, yT - 0.7 - F0, 1.0, u, F0 + (yT - 0.7 - F0) / 2, v, C.bois, "Wood", true) end
	end
	o.blk(14.6, 0.4, 4.0, 0, F0 + 1.3, 3.3, C.boisF, "WoodPlanks")
	for _, u in { -4.6, 0, 4.6 } do
		o.blk(3.6, 1.7, 0.35, u, yT - 1.55, 5.8, C.boisF, "Wood")
		o.blk(0.9, 0.35, 0.4, u, yT - 1.5, 6.05, C["or"], SP)
	end
	o.blk(16, 7.0, 0.4, 0, yT + 4.2, 0.7, C.boisC, "WoodPlanks")
	for _, u in { -7.2, 0, 7.2 } do o.blk(0.4, 7.0, 0.45, u, yT + 4.2, 0.95, C.boisF, "Wood") end
	local outils = { { -6.4, 5.5, 3.2, 0.7, C.grisC }, { -3.9, 4.0, 0.4, 3.0, C.boisF }, { -3.9, 5.7, 1.5, 0.7, C.gris }, { -1.4, 5.4, 0.5, 2.6, C.rouge }, { -1.4, 3.7, 0.3, 1.4, C.grisC },
		{ 0.9, 5.0, 0.3, 3.0, C.vertF }, { 2.4, 4.0, 0.9, 2.2, C.boisC }, { 3.8, 5.4, 2.2, 0.5, C.grisC }, { 3.8, 4.4, 2.0, 0.5, C.gris }, { 6.0, 4.6, 0.5, 3.4, C.rougeF }, { 6.0, 6.5, 1.3, 0.6, C.gris } }
	for i, t in outils do o.blk(t[3], t[4], 0.35, t[1], yT + t[2], 1.15, t[5], SP, false, (i % 3 - 1) * 6) end
	o.blk(14, 0.4, 1.8, 0, yT + 7.4, 1.5, C.boisF, "Wood")
	local cols = { C.rouge, C.vert, C.creme, C["or"], C.vertC }
	for i = 0, 6 do o.blk(1.2, 1.2 + 0.3 * (i % 2), 1.2, -5.8 + i * 1.95, yT + 8.3, 1.6, cols[(i % 5) + 1], SP, false, 0, 12 * i) end
	o.blk(1.1, 1.1, 1.3, -6.0, yT + 0.55, 2.2, C.gris, SP)
	for i, p in { { -3.0, 2.4, C.rouge }, { -1.6, 3.8, C.vert }, { 0.6, 2.6, C.creme }, { 2.4, 3.8, C["or"] }, { 4.6, 2.4, C.vertC } } do o.blk(1.1, 1.1, 1.1, p[1], yT + 0.55, p[2], p[3], SP, false, 0, 15 * i) end
	o.fac(1.0, 1.3, 6.6, yT + 0.5, 4.8, C.rouge, SP)
	o.fac(1.0, 1.3, 5.5, yT + 0.5, 5.2, C.vert, SP)
	o.blk(2.4, 2.6, 2.4, 1.0, F0 + 1.3, 8.2, C.bois, "Wood", true)
	o.blk(2.6, 0.4, 2.6, 1.0, F0 + 2.8, 8.2, C.rougeF, SP)
end

local function bonhomme(b, x, z)
	b.fac("y", 3.6, 6.8, x, F0 + 1.8, z, C.neige, SP, true)
	b.fac("y", 3.2, 5.0, x, F0 + 5.2, z, C.neige, SP)
	b.fac("y", 2.8, 3.6, x, F0 + 8.2, z, C.neige, SP)
	for i = 0, 2 do b.blk(0.55, 0.55, 0.3, x, F0 + 4.6 + i * 1.0, z - 2.5, C.noir, SP, 0) end
	b.blk(0.45, 0.45, 0.3, x - 0.7, F0 + 8.8, z - 1.7, C.noir, SP)
	b.blk(0.45, 0.45, 0.3, x + 0.7, F0 + 8.8, z - 1.7, C.noir, SP)
	b.beam({ x, F0 + 8.3, z - 1.6 }, { x, F0 + 8.2, z - 3.1 }, 0.5, C.carotte, SP, 0.1)
	b.fac("y", 0.3, 4.6, x, F0 + 9.8, z, C.noir, SP)
	b.fac("y", 1.9, 2.8, x, F0 + 10.9, z, C.noir, SP)
	b.fac("y", 0.4, 2.9, x, F0 + 10.0, z, C.rouge, SP)
	b.blk(4.2, 0.7, 4.2, x, F0 + 7.0, z, C.rouge, "Fabric", 0)
	b.blk(1.0, 2.4, 0.7, x + 1.3, F0 + 5.8, z - 2.0, C.rouge, "Fabric")
	b.beam({ x + 2.5, F0 + 5.5, z }, { x + 5.4, F0 + 7.4, z + 0.6 }, 0.35, C.boisF, "Wood", 0.1)
	b.beam({ x - 2.5, F0 + 5.5, z }, { x - 5.2, F0 + 7.0, z - 0.4 }, 0.35, C.boisF, "Wood", 0.1)
	b.blk(0.3, 0.9, 0.3, x + 5.4, F0 + 8.0, z + 0.6, C.boisF, "Wood", 0, 0, 20)
	b.blk(1.6, 0.4, 1.6, x + 2.2, F0 + 0.2, z - 2.8, C.neige, SP, 20)
end

-- poutres de plafond en travers (collees sous le plafond), alternees bois fonce et rouge
local function poutres(b)
	for i, z in { -58, -38, -18, -4, 22, 50, 62 } do -- -4 et 50 : hors des neons Int_Neon2 (z +2,5) et Int_Neon3 (z +42,5), largeur 3, et de la cheminee du Sud (flanc ouest, z 23 a 45)
		b.blk(2 * (DEMI - 0.45), 1.1, 1.3, 0, YC - 0.6, z, (i % 2 == 0) and C.boisF or C.bois, "Wood", 0)
		b.blk(2 * (DEMI - 0.45), 0.25, 1.6, 0, YC - 1.25, z, (i % 2 == 0) and C.rouge or C.vertF, SP, 0)
	end
end

-- murs : bandes de strates (rouge, vert sapin, creme) sur les flancs et le fond ; epaisseur 0,2 a 0,41
local function murs(emit)
	local k = 0
	local function bande(wall, a0, a1, i)
		k += 1
		local b = newBuilder(emit, ("Mur%02d_Strate"):format(k))
		local lim = { F0, 5.4 + ((i * 7) % 5) * 0.35, 11.2 + ((i * 3) % 4) * 0.5, 17.4 + ((i * 5) % 4) * 0.4, YC - 0.2 }
		local cyc = { C.rouge, C.creme, C.vert, C.cremeF }
		for j = 1, 4 do
			local th = 0.2 + ((i * 3 + j) % 4) * 0.07
			local col = cyc[((i + j * 2 + ((wall == 0) and 1 or ((wall == 1) and 2 or 0))) % 4) + 1]
			b.wall(wall, 0, (a0 + a1) / 2, (lim[j] + lim[j + 1]) / 2, a1 - a0, lim[j + 1] - lim[j], th, col, (j % 2 == 0) and "WoodPlanks" or SP)
		end
	end
	local n = 8
	local z0, z1 = ZF + 0.3, ZB - 0.3
	local step = (z1 - z0) / n
	for _, wall in { -1, 1 } do for i = 0, n - 1 do bande(wall, z0 + i * step, z0 + (i + 1) * step, i + ((wall == 1) and 5 or 0)) end end
	local m = 6
	local su = 2 * (DEMI - 0.5) / m
	for i = 0, m - 1 do bande(0, -(DEMI - 0.5) + i * su, -(DEMI - 0.5) + (i + 1) * su, i + 2) end
end

-- ---- plans --------------------------------------------------------------------------------------------------------------------------------------------------
local ROW1_T, ROW2_T = F0 + 2.2, F0 + 4.0
local PLAN = {
	N = {
		slots = { { -36, -42 }, { -18, -42 }, { 0, -42 }, { 18, -42 }, { 36, -42 }, { -45, -12 }, { -27, -12 }, { -9, -12 }, { 9, -12 }, { 27, -12 } },
		kinds = { "cadeaux", "tonneau", "etabli", "coffre", "traineau", "maison", "sacs", "cadeaux", "bocal", "neige" },
		vars = { 1, 1, 1, 1, 1, 1, 1, 2, 1, 1 },
	},
	S = {
		slots = { { -36, -40 }, { -18, -40 }, { 0, -40 }, { 18, -40 }, { 36, -40 }, { -27, -10 }, { -9, -10 }, { 9, -10 }, { 27, -10 }, { 45, -10 } },
		kinds = { "coffre", "sacs", "cadeaux", "neige", "bocal", "etabli", "traineau", "tonneau", "maison", "coffre" },
		vars = { 1, 1, 2, 1, 1, 1, 1, 1, 2, 2 },
	},
}

local function ambiance(emit, style)
	local k = 0
	local function nb(nom) k += 1; return newBuilder(emit, ("Ambi%02d_%s"):format(k, nom)) end
	murs(emit)
	poutres(nb("Poutres"))
	if style == "N" then
		sapin(nb("Sapin"), -36, 62, 1.0)
		cheminee(nb("Cheminee"), 0, 6)
		etabliMural(nb("EtabliJouets"), 0, 45)
		bonhomme(nb("Bonhomme"), -50, 71)
		sacsMur(nb("SacsCadeaux"), 0, 27, 1)
		etagere(nb("EtagereJouets"), 0, -16, { 8, 13 })
		couronne(nb("Couronne"), 0, -22, 20)
		couronne(nb("Couronne"), 0, 45, 19)
		traineauMur(nb("Traineau"), -1, 30)
		etagere(nb("EtagereJouets"), -1, -8, { 8, 13 })
		chaussettes(nb("Chaussettes"), -1, 45, 6)
		sacsMur(nb("SacsCadeaux"), -1, 58, 1)
		tonneauMur(nb("TonneauSucres"), -1, -52, -4.5)
		tonneauMur(nb("TonneauSucres"), -1, -52, 4.5)
		guirlande(nb("Guirlande"), -1, 0, -52, -10, 19, 1.8)
		guirlande(nb("Guirlande"), -1, 0, 8, 56, 20, 2.0)
		etagere(nb("EtagereJouets"), 1, 40, { 8, 13 })
		chaussettes(nb("Chaussettes"), 1, -4, 5)
		guirlande(nb("Guirlande"), 1, 0, -46, -6, 19, 1.8)
		guirlande(nb("Guirlande"), 1, 0, 12, 70, 20, 2.2)
		couronne(nb("Couronne"), 1, 24, 13)
	else
		sapin(nb("Sapin"), 34, 62, 1.0)
		cheminee(nb("Cheminee"), -1, 34)
		etabliMural(nb("EtabliJouets"), 0, -38)
		bonhomme(nb("Bonhomme"), 49, 71)
		sacsMur(nb("SacsCadeaux"), 0, -16, 1)
		etagere(nb("EtagereJouets"), 0, 8, { 8, 13 })
		couronne(nb("Couronne"), 0, -12, 19)
		couronne(nb("Couronne"), 0, 24, 18)
		traineauMur(nb("Traineau"), 1, 28)
		etagere(nb("EtagereJouets"), 1, 62, { 8, 13 })
		chaussettes(nb("Chaussettes"), 1, 6, 6)
		tonneauMur(nb("TonneauSucres"), -1, -48, -4.5)
		tonneauMur(nb("TonneauSucres"), -1, -48, 4.5)
		guirlande(nb("Guirlande"), -1, 0, -52, 12, 21, 2.2)
		guirlande(nb("Guirlande"), -1, 0, 56, 74, 20, 1.2)
		etagere(nb("EtagereJouets"), -1, -8, { 8, 13 })
		sacsMur(nb("SacsCadeaux"), -1, 62, 1)
		guirlande(nb("Guirlande"), 1, 0, 40, 74, 19, 1.5)
		guirlande(nb("Guirlande"), 1, 0, -40, 4, 20, 1.8)
		couronne(nb("Couronne"), 1, 46, 13)
	end
end

-- construit un magasin : retourne la liste des pieces et les 10 emplacements { x, y, z } (repere S, porte du cote +x)
function M.build(style)
	local list = {}
	local function emit(sp) list[#list + 1] = sp end
	local P = PLAN[style]
	local slots = {}
	for i = 1, 10 do
		local sx, sz = P.slots[i][1], P.slots[i][2]
		local row2 = i > 5
		local T = row2 and ROW2_T or ROW1_T
		pres(emit, P.kinds[i], i, T, row2 and (F0 + 1.2) or F0, P.vars[i], row2, sx, sz, row2)
		slots[i] = { x = sx, y = T, z = sz }
	end
	local nPres = #list
	ambiance(emit, style)
	return list, slots, nPres
end

-- boite englobante (repere S) d'une piece
function M.aabb(sp)
	local r, s = sp.r, sp.s
	local hx = (math.abs(r[1]) * s[1] + math.abs(r[2]) * s[2] + math.abs(r[3]) * s[3]) / 2
	local hy = (math.abs(r[4]) * s[1] + math.abs(r[5]) * s[2] + math.abs(r[6]) * s[3]) / 2
	local hz = (math.abs(r[7]) * s[1] + math.abs(r[8]) * s[2] + math.abs(r[9]) * s[3]) / 2
	return { x0 = sp.c[1] - hx, x1 = sp.c[1] + hx, y0 = sp.c[2] - hy, y1 = sp.c[2] + hy, z0 = sp.c[3] - hz, z1 = sp.c[3] + hz }
end

-- miroir en x (magasin dont la porte est du cote -x) : M R M avec M = diag(-1, 1, 1)
function M.miroir(list, slots)
	for _, sp in list do
		sp.c[1] = -sp.c[1]
		local r = sp.r
		r[2], r[3], r[4], r[7] = -r[2], -r[3], -r[4], -r[7]
	end
	for _, s in slots do s.x = -s.x end
end

-- chevauchements entre pieces de groupes differents (blocs alignes sur les axes seulement, recouvrement > 0,35 sur les trois axes)
function M.chevauchements(list)
	local function family(n) return (n:gsub("_%d+$", "")) end
	local function axisOk(sp)
		local r = sp.r
		for i = 1, 9 do local a = math.abs(r[i]); if a > 0.001 and a < 0.999 then return false end end
		return true
	end
	local boxes = {}
	for i, sp in list do if axisOk(sp) and sp.shape == "Block" and not sp.g:match("^Mur") then boxes[#boxes + 1] = { sp = sp, b = M.aabb(sp) } end end
	local n, ex = 0, {}
	for i = 1, #boxes do
		local A = boxes[i]
		for j = i + 1, #boxes do
			local B = boxes[j]
			if A.sp.g ~= B.sp.g then
				local ox = math.min(A.b.x1, B.b.x1) - math.max(A.b.x0, B.b.x0)
				if ox > 0.35 then
					local oy = math.min(A.b.y1, B.b.y1) - math.max(A.b.y0, B.b.y0)
					if oy > 0.35 then
						local oz = math.min(A.b.z1, B.b.z1) - math.max(A.b.z0, B.b.z0)
						if oz > 0.35 then
							n += 1
							if #ex < 8 then ex[#ex + 1] = A.sp.n .. " <> " .. B.sp.n end
						end
					end
				end
			end
		end
	end
	return n, ex
end
M.F0, M.DEMI, M.ZB, M.ZF, M.YC = F0, DEMI, ZB, ZF, YC
return M
end)()
-- GEO>>

-- ================= COUCHE ROBLOX : plan -> Parts, sauvegarde, controles =================

local function etiquetterTags(inst)
	local tous = inst:GetDescendants()
	table.insert(tous, inst)
	for _, d in tous do
		local t = CollectionService:GetTags(d)
		if #t > 0 then
			d:SetAttribute("TagsSauvegarde", table.concat(t, ","))
			for _, x in t do CollectionService:RemoveTag(d, x) end
		end
	end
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
local function compterPieces(liste)
	local n = 0
	for _, it in liste do
		if it:IsA("BasePart") then n += 1 end
		for _, d in it:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
	end
	return n
end
local function boitesPlan(plan, seulementColl)
	local t = {}
	for _, sp in plan do
		if (not seulementColl) or sp.coll then
			local b = GEO.aabb(sp)
			b.rayon = true
			t[#t + 1] = b
		end
	end
	return t
end
local function materialiser(store, plan, cf, dy)
	local it = store:FindFirstChild("Interior") or store
	local m = Instance.new("Model")
	m.Name = NOM_MODELE
	for _, sp in plan do
		local p = Instance.new("Part")
		p.Name = sp.n
		p.Anchored = true
		p.Size = Vector3.new(sp.s[1], sp.s[2], sp.s[3])
		local r = sp.r
		p.CFrame = cf * CFrame.new(sp.c[1], sp.c[2] + dy, sp.c[3], r[1], r[2], r[3], r[4], r[5], r[6], r[7], r[8], r[9])
		p.Color = Color3.fromHex(sp.col)
		p.Material = Enum.Material[sp.mat]
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		if sp.shape == "Ball" then p.Shape = Enum.PartType.Ball end
		p.CanCollide = sp.coll
		p.CanQuery = true
		p.CanTouch = false
		p.CastShadow = false
		p.Massless = true
		p.Parent = m
	end
	m.Parent = it
	return m, #plan
end
-- ShelfSlot : position seule, rotation gardee ; OrigCFrame existant garde (ecrit seulement s'il manque) ; position d'avant dans Z3Riche_Avant
local function deplacerSlot(att, G, s)
	local nouvelle = G.cf:PointToWorldSpace(Vector3.new(s.x, s.y, s.z))
	local holder = att.Parent
	if holder:IsA("BasePart") and holder.Name:match("^Place_") then
		local decal = att.WorldPosition - holder.Position
		if holder:GetAttribute("OrigCFrame") == nil then holder:SetAttribute("OrigCFrame", holder.CFrame) end
		if att:GetAttribute("OrigCFrame") == nil then att:SetAttribute("OrigCFrame", att.WorldCFrame) end
		holder:SetAttribute("Z3Riche_Avant", holder.CFrame)
		att:SetAttribute("Z3Riche_Avant", att.WorldCFrame)
		holder.CFrame = CFrame.new(nouvelle - decal) * (holder.CFrame - holder.CFrame.Position)
	else
		if att:GetAttribute("OrigCFrame") == nil then att:SetAttribute("OrigCFrame", att.WorldCFrame) end
		att:SetAttribute("Z3Riche_Avant", att.WorldCFrame)
		att.WorldCFrame = CFrame.new(nouvelle) * (att.WorldCFrame - att.WorldCFrame.Position)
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
			for _, d in store:GetDescendants() do
				if d:IsA("BasePart") and d:GetAttribute("Z3Riche_Avant") then d.CFrame = d:GetAttribute("Z3Riche_Avant"); d:SetAttribute("Z3Riche_Avant", nil); nSlots += 1 end
			end
			for _, d in store:GetDescendants() do
				if d:IsA("Attachment") and d:GetAttribute("Z3Riche_Avant") then d.WorldCFrame = d:GetAttribute("Z3Riche_Avant"); d:SetAttribute("Z3Riche_Avant", nil); nSlots += 1 end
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
	note(("RESTAURER : %d objets remis a leur place, %d reperes de ShelfSlot remis, %d interieurs riches supprimes. Sauvegarde renommee %s."):format(nBouge, nSlots, nMod, bk.Name))
end

local function trianglesParts(parts)
	local t = 0
	for _, d in parts do
		if d:IsA("Part") then
			if d.Shape == Enum.PartType.Ball then t += 250 elseif d.Shape == Enum.PartType.Cylinder then t += 100 else t += 12 end
		elseif d:IsA("BasePart") then t += 12 end
	end
	return t
end
-- pieces du plan comparees une a une aux pieces alignees de la salle (hors mobilier range ou nouveau) : recouvrement > 0,35 sur les 3 axes
local function chevauchementsSalle(store, G, plan, exclus)
	local function axisOk(rel)
		local function ax(v) return math.abs(v) > 0.999 or math.abs(v) < 0.001 end
		return ax(rel.RightVector.X) and ax(rel.RightVector.Y) and ax(rel.RightVector.Z) and ax(rel.UpVector.X) and ax(rel.UpVector.Y) and ax(rel.UpVector.Z)
	end
	local autres = {}
	for _, p in store:GetDescendants() do
		if p:IsA("BasePart") and p.Name ~= "Bounds" and p.Transparency < 0.95 and p.Name:sub(1, 5) ~= "Shard" and p.Name ~= "Rideau_Cache" then
			local ok = true
			for _, e in exclus do if p == e or p:IsDescendantOf(e) then ok = false; break end end
			if ok and axisOk(G.inv * p.CFrame) then autres[#autres + 1] = boiteS(G.inv, p) end
		end
	end
	local n, ex = 0, {}
	for _, sp in plan do
		local r = sp.r
		local ok = true
		for i = 1, 9 do local a = math.abs(r[i]); if a > 0.001 and a < 0.999 then ok = false; break end end
		if ok and sp.shape == "Block" then
			local a = GEO.aabb(sp)
			for _, b in autres do
				local ox = math.min(a.x1, b.x1) - math.max(a.x0, b.x0)
				local oy = math.min(a.y1, b.y1) - math.max(a.y0, b.y0)
				local oz = math.min(a.z1, b.z1) - math.max(a.z0, b.z0)
				if ox > 0.35 and oy > 0.35 and oz > 0.35 then
					n += 1
					if #ex < 6 then ex[#ex + 1] = sp.n .. " <> " .. (b.part and b.part:GetFullName():gsub("^Workspace%.Map%.", "") or "?") end
				end
			end
		end
	end
	return n, ex
end
-- la salle elle-meme : faces interieures lues sur Int_FlancG/D, Int_Fond, Int_Plafond (attendu : +-56,25 ; 78,75 ; 23,85 ; sol 0,45)
local function salleMesuree(store, G)
	local it = store:FindFirstChild("Interior")
	local pb = {}
	local function lire(nom, f, attendu, etiq)
		local p = it and it:FindFirstChild(nom)
		if not (p and p:IsA("BasePart")) then return end
		local v = f(boiteS(G.inv, p))
		if math.abs(v - attendu) > 0.2 then pb[#pb + 1] = ("%s %s au lieu de %s"):format(etiq, f2(v), f2(attendu)) end
	end
	lire("Int_FlancG", function(b) return ((b.x0 + b.x1) / 2 < 0) and -b.x1 or b.x0 end, 56.25, "face de flanc")
	lire("Int_FlancD", function(b) return ((b.x0 + b.x1) / 2 < 0) and -b.x1 or b.x0 end, 56.25, "face de flanc")
	lire("Int_Fond", function(b) return b.z0 end, 78.75, "face du fond")
	lire("Int_Plafond", function(b) return b.y0 end, 23.85, "dessous du plafond")
	if math.abs(G.sol - 0.45) > 0.1 then pb[#pb + 1] = ("sol a %s au lieu de 0,45 (le plan est decale)"):format(f2(G.sol)) end
	return pb
end

-- rayons de la rue vers chaque ShelfSlot (comme zone4_17) : depart a 14, 30 et 60 studs devant la facade, 2 hauteurs, 7 decalages ; seuls comptent ceux qui passent par le verre ; tout ce qui arrete un rayon compte
local function rayonsRue(store, G, slots, ignorer, extras)
	local win = store:FindFirstChild("Window")
	if not (win and win:IsA("BasePart")) then return 0, 0, {} end
	local wb = boiteS(G.inv, win)
	local zf = (wb.z0 + wb.z1) / 2
	local excl = {}
	for _, n in { "Window", "WindowFractured", "Shutter", "Door", "Bounds", "SignPart", "GuardPatrol", "Rideau_Cache" } do
		local o = store:FindFirstChild(n)
		if o then excl[#excl + 1] = o end
	end
	for _, o in ignorer or {} do excl[#excl + 1] = o end
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = excl
	rp.RespectCanCollide = false
	local total, stop, noms = 0, 0, {}
	for _, s in slots do
		local tg = Vector3.new(s.x, s.y + 0.6, s.z)
		for _, r in { 14, 30, 60 } do
			for _, ey in { 5.4, 12 } do
				for off = -45, 45, 15 do
					local o = Vector3.new(s.x + off, ey, zf - r)
					local t = (zf - o.Z) / (tg.Z - o.Z)
					local px, py = o.X + (tg.X - o.X) * t, o.Y + (tg.Y - o.Y) * t
					if t > 0 and t < 1 and px >= wb.x0 + 2 and px <= wb.x1 - 2 and py >= wb.y0 + 1 and py <= wb.y1 - 1 then
						total += 1
						local a, e = G.cf:PointToWorldSpace(o), G.cf:PointToWorldSpace(tg)
						local hit = workspace:Raycast(a, (e - a) * 0.995, rp)
						local bloque = hit ~= nil
						local nom = hit and hit.Instance:GetFullName():gsub("^Workspace%.Map%.", "") or ""
						if not bloque and extras then
							local oS, eS = o, o + (tg - o) * 0.995
							for _, b in extras do
								if b.rayon and segBoite(oS, eS, b) then bloque = true; nom = "plan (boite)"; break end
							end
						end
						if bloque then
							stop += 1
							if #noms < 5 then noms[#noms + 1] = ("slot %02d <- %s"):format(s.id, nom) end
						end
					end
				end
			end
		end
	end
	return total, stop, noms
end

local function traiter(chemin, bk, refLibre)
	local store = trouver(chemin)
	if not store then note("ABSENT : " .. chemin); return end
	local nom = store.Name
	local style = STYLE_DE[nom]
	note(("== %s (style %s) =="):format(nom, tostring(style)))
	local it = store:FindFirstChild("Interior")
	if not it then note("ARRET : pas d'Interior dans " .. nom); return end
	if it:FindFirstChild(NOM_MODELE) then note("ARRET : " .. NOM_MODELE .. " existe deja dans " .. nom .. " (lancer RESTAURER d'abord)."); return end
	local old = it:FindFirstChild(OLD_MODELE)
	if not old then note("   (pas de " .. OLD_MODELE .. " : map028_interieur_z3 n'a pas ete lance ? rien a ranger)") end
	local c0, sc0, hl0 = contratTexte(store)
	local n0, h0 = empreinte(store)
	note("   contrat avant : " .. c0 .. (" ; Script=%d Highlight=%d"):format(sc0, hl0))
	local M0 = mesurer(store, "AVANT", nil, nil)
	local G = M0.G
	local door = store:FindFirstChild("Door")
	local db = door and boiteObjet(G.inv, door)
	local sgn = (db and (db.x0 + db.x1) / 2 < 0) and -1 or 1
	note(("   porte a x = %s (repere du magasin) : plan %s"):format(db and f1((db.x0 + db.x1) / 2) or "?", sgn < 0 and "mis en miroir (porte du cote -x)" or "tel quel (porte du cote +x)"))
	local plan, slotsP, nPres = GEO.build(style)
	if sgn < 0 then GEO.miroir(plan, slotsP) end
	local dy = G.sol - GEO.F0
	for _, sp in plan do sp.c[2] += dy end
	for _, s in slotsP do s.y += dy end
	local collB, tousB = boitesPlan(plan, true), boitesPlan(plan, false)
	local slotsPlan = {}
	for k = 1, 10 do slotsPlan[k] = { id = k, x = slotsP[k].x, y = slotsP[k].y, z = slotsP[k].z } end
	local nColl, tri = 0, 0
	for _, sp in plan do
		if sp.coll then nColl += 1 end
		tri += (sp.shape == "Ball") and 250 or 12
	end
	local rien = {}
	if old then rien[#rien + 1] = old end
	local nVieux = old and compterPieces({ old }) or 0
	note(("   a ranger : %s (%d pieces) ; a construire : %d pieces (%d presentoirs + %d decor et murs), dont %d qui collisionnent ; 10 ShelfSlot deplaces (rang 1 a %s, rang 2 a %s au-dessus du sol)"):format(old and OLD_MODELE or "rien", nVieux, #plan, nPres, #plan - nPres, nColl, f2(slotsP[1].y - G.sol), f2(slotsP[6].y - G.sol)))
	local chev, chevEx = GEO.chevauchements(plan)
	local chevS, chevSEx = chevauchementsSalle(store, G, plan, { old, it:FindFirstChild(NOM_MODELE) })
	-- budget de triangles : pieces restantes de l'Interior (hors ancien mobilier range) + plan
	local reste = {}
	for _, d in it:GetDescendants() do
		if d:IsA("BasePart") and not (old and d:IsDescendantOf(old)) then reste[#reste + 1] = d end
	end
	local triTotal = trianglesParts(reste) + tri
	local M1
	if DRY_RUN then
		M1 = mesurer(store, "PLAN (simule : ancien mobilier range, nouveaux meubles comptes)", rien, collB, slotsPlan, tousB)
	else
		local sf = Instance.new("Folder")
		sf.Name = nom
		sf.Parent = bk
		if old then
			old:SetAttribute("OrigParent", old.Parent:GetFullName())
			etiquetterTags(old)
			old.Parent = sf
		end
		for k = 1, 10 do
			if M0.slots[k] then deplacerSlot(M0.slots[k].att, G, slotsPlan[k]) end
		end
		local m, nPieces = materialiser(store, plan, G.cf, 0)
		note(("   ECRIT : %d pieces rangees dans MapBackups/%s/%s, %d pieces creees dans %s, 10 ShelfSlot deplaces"):format(nVieux, NOM_SAUV, nom, nPieces, m:GetFullName()))
		M1 = mesurer(store, "APRES", nil, nil)
		local nl = 0
		for _, d in m:GetDescendants() do if d:IsA("Light") or d:IsA("ParticleEmitter") then nl += 1 end end
		note(("   lumieres et emetteurs dans le nouveau dossier : %d"):format(nl))
		if nl > 0 then M1.cheminsOk = false end
	end
	local rrT, rrS, rrN
	if DRY_RUN then rrT, rrS, rrN = rayonsRue(store, G, slotsPlan, rien, tousB)
	else rrT, rrS, rrN = rayonsRue(store, G, lireSlots(store, G.inv), nil, nil) end
	note(("   rayons de la rue vers les ShelfSlot : %d (>= 300 attendus), %d arretes%s"):format(rrT, rrS, #rrN > 0 and (" : " .. table.concat(rrN, " ; ")) or ""))
	local pb = {}
	if rrT < 300 then pb[#pb + 1] = "moins de 300 rayons rue->slot" end
	if rrS > 0 then pb[#pb + 1] = rrS .. " rayons rue->slot arretes" end
	if not M1.cheminsOk then pb[#pb + 1] = "chemin de 5 studs du GuardSpawn a chaque ShelfSlot (ou lumiere ajoutee)" end
	if M1.rondeMal > 0 then pb[#pb + 1] = M1.rondeMal .. " points de ronde dans un meuble (GuardPatrol)" end
	if M1.zi.devant > 0 then pb[#pb + 1] = "pieces devant la vitre" end
	if M1.zi.porte > 0 then pb[#pb + 1] = "pieces devant la porte" end
	if M1.rayons and M1.rayons.arretes > 0 then pb[#pb + 1] = M1.rayons.arretes .. " rayons rue->vitre arretes" end
	if M1.rayons and M1.rayons.minVu < 1 then pb[#pb + 1] = "un ShelfSlot invisible depuis la vitre" end
	if M1.garde < 0.5 then pb[#pb + 1] = "allees de 5 studs sous 50 %" end
	if refLibre and math.abs(M1.libre - refLibre) > 0.08 then note(("   (surface libre %s %% : la reference navire est a %s %%, ecart note, pas bloquant : le decor de Noel est contre les murs)"):format(f1(M1.libre * 100), f1(refLibre * 100))) end
	if triTotal > BUDGET_TRI then pb[#pb + 1] = ("triangles %d au-dessus de %d"):format(triTotal, BUDGET_TRI) end
	if chev > 0 then pb[#pb + 1] = chev .. " chevauchements entre pieces du plan : " .. table.concat(chevEx, " ; ") end
	if chevS > 0 then pb[#pb + 1] = chevS .. " chevauchements avec la salle : " .. table.concat(chevSEx, " ; ") end
	for _, t in salleMesuree(store, G) do pb[#pb + 1] = "salle : " .. t end
	-- pieces hors de la salle (tolerance 0,1 ; plaques de mur enfoncees de 0,05)
	local hors = 0
	for _, sp in plan do
		local a = GEO.aabb(sp)
		if a.x0 < -56.35 or a.x1 > 56.35 or a.z0 < -78.8 or a.z1 > 78.85 or a.y0 < G.sol - 0.02 or a.y1 > 23.9 + dy then hors += 1 end
	end
	if hors > 0 then pb[#pb + 1] = hors .. " pieces hors de la salle" end
	-- hauteur des colis
	local haut1, haut2 = slotsP[1].y - G.sol, slotsP[6].y - G.sol
	if haut1 > HAUT_COLIS_MAX or haut2 > HAUT_COLIS_MAX then pb[#pb + 1] = "colis a plus de 8 studs" end
	note(("   pieces %d (%d presentoirs) ; triangles : plan %d, interieur total %d (budget %d) ; chevauchements plan %d, avec la salle %d ; pieces hors salle %d"):format(#plan, nPres, tri, triTotal, BUDGET_TRI, chev, chevS, hors))
	if not DRY_RUN then
		local c1, sc1, hl1 = contratTexte(store)
		local n1, h1 = empreinte(store)
		if c1 ~= c0 then pb[#pb + 1] = "contrat different : " .. c1 end
		if sc1 > 0 or hl1 > 0 then pb[#pb + 1] = ("Script=%d Highlight=%d"):format(sc1, hl1) end
		if n1 ~= n0 or h1 ~= h0 then pb[#pb + 1] = ("coque ou facade modifiee (%d -> %d pieces)"):format(n0, n1) end
		note(("   contrat apres : %s ; coque et facade : %d pieces, %s"):format(c1, n1, (n1 == n0 and h1 == h0) and "0 piece differente" or "DIFFERENTES"))
		local sl = lireSlots(store, G.inv)
		local bad = 0
		for k = 1, 10 do
			local s = sl[k]
			local att = s and s.att
			if not (s and math.abs(s.y - slotsP[k].y) < 0.02 and math.abs(s.x - slotsP[k].x) < 0.05 and math.abs(s.z - slotsP[k].z) < 0.05) then bad += 1 end
			if att and att:GetAttribute("OrigCFrame") == nil then bad += 1 end
		end
		note(("   ShelfSlot relus apres ecriture : %d ecarts (position, OrigCFrame)"):format(bad))
		if bad > 0 then pb[#pb + 1] = bad .. " ShelfSlot mal places ou sans OrigCFrame" end
	end
	local b = store:FindFirstChild("Bounds")
	if b and (math.abs(b.Size.X - 112.5) > 0.5 or math.abs(b.Size.Z - 157.5) > 0.5 or math.abs(b.Size.Y - 23.4) > 0.5) then pb[#pb + 1] = "Bounds pas a 112,5 x 23,4 x 157,5" end
	note(("   %s %s : %s"):format(nom, DRY_RUN and "PREVU" or "APRES", #pb == 0 and "[OK] aucun probleme" or ("[ECART] " .. table.concat(pb, " ; "))))
end

local function refNavire()
	local z2 = trouver("Workspace.Map.Zone_2")
	local nav
	if z2 then
		for _, d in z2:GetDescendants() do
			if d:IsA("Model") and d.Name:match("^STORE_Z2_") and d.Name:find("Nord") then nav = d; break end
		end
	end
	if not nav then note("   (navire de reference introuvable)"); return end
	local ok, G = pcall(grille, nav)
	if not ok then note("   (navire de reference : mesure impossible)"); return end
	local total, libre, garde = G.nx * G.nz, 0, 0
	for i = 1, total do
		if not G.bloque[i] then libre += 1 end
		if G.r[i] >= SEUIL_GARDE then garde += 1 end
	end
	note(("   REFERENCE navire (valide par Clement) : surface libre %s %% (%d studs2), allees de 5 studs %s %%"):format(f1(100 * libre / total), math.floor(libre * CELL * CELL), f1(100 * garde / total)))
	return libre / total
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
	bk:SetAttribute("Etape", TAG)
	bk:SetAttribute("Horodatage", os.time())
	bk.Parent = mb
	rec = CS:TryBeginRecording("MAP028_" .. TAG)
end
for _, chemin in STORES do traiter(chemin, bk, refLibre) end
if rec then CS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
note(DRY_RUN and "Fin du DRY_RUN : relire AVANT, PLAN et PREVU ; s'arreter sur tout [ECART] ou '!'." or "Fin : relire APRES, lancer le ContractChecker, zfighting_map.luau (detect), une capture par magasin, save_place.")
return fin()
