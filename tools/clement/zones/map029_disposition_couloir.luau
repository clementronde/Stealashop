--!nocheck
-- MAP-029 : disposition en COULOIR des presentoirs dans les 12 magasins PNJ (Clement, 10/12) :
--   « Les plots doivent etre dans toute la piece, comme un passage : un couloir au milieu, puis 2 rangees de 2 a gauche et 2 rangees de 2 a droite. »
-- Disposition (repere de la salle : x lateral, d = profondeur depuis la vitre, salle 112,5 x 157,5) :
--   * allee centrale de 20 studs au moins, de la porte au fond ; chaque cote : rangee interieure x = +-14 (3 presentoirs, d = 22, 71, 120) et rangee exterieure x = +-36
--     (2 presentoirs, d = 46,5 et 95,5), en quinconce ; allees de 5 studs au moins entre rangees et le long des murs.
--   * ZONE 1 (Superette, Kiosque) : le mobilier du gabarit est RANGE dans ServerStorage/MapBackups (OrigParent, jamais Destroy) et 10 travees d'etagere en bois sont posees (Interior/Map029_Etageres) :
--     4 rangees dans le sens de la profondeur (2 a gauche, 2 a droite), le colis sur la planche cote allee. DoorFrame_* n'est jamais touche. Remplace map028_interieur_z1.luau (abandonne, jamais ecrit).
--   * Autres magasins : chaque presentoir (trouve par noms Pres%02d_ / Presentoir_*<n>, ou par la piece sous le ShelfSlot puis son ancetre le plus haut sous le dossier d'interieur) est TRANSLATE
--     (plus 90 degres vers l'allee si TOURNER_VERS_ALLEE) ; les pieces posees dessus le suivent. Un meuble qui porte plusieurs ShelfSlot bouge en bloc.
--   * Un presentoir qui gene un GuardPatrol ou un autre presentoir est decale en profondeur (jusqu'a 14 studs) plutot que le point ; un colis cache depuis la rue est surleve (8 studs au plus, socle cree dessous).
-- Jamais touches : Window, WindowFractured, Shutter, Door, DoorFrame_*, Bounds, SignPart, GuardSpawn, GuardPatrol, coque, murs, sol, plafond, contrat.
-- DRY_RUN = true par defaut : mesure et rapport, rien n'est ecrit. Un magasin avec un [ECART] n'est JAMAIS ecrit. RESTAURER = true remet tout.
-- A lancer en Edit dans le DEV, sans Play, par l'executant (jeton, journal). APRES map028_z3_noel_riche.luau (zone 3) et zone4_17 (zone 4).
local DRY_RUN = true
local RESTAURER = false
local TOURNER_VERS_ALLEE = false       -- true : tourne chaque presentoir de 90 degres (son avant, suppose vers la rue, regarde l'allee)
local DATE = "2026-12-10"
local DEV_PLACE_ID = 131580149465482
local TITRE = "[MAP-029]"
local NOM_SAUV = DATE .. "_map029_disposition_couloir"
local ORDRE = { "Superette", "Kiosque", "NavireNord", "NavireSud", "MagasinNord", "MagasinSud", "MammothMart", "RexCo", "UfoMart", "Lab51", "Olympus", "Sparte" }

-- cibles (position du ShelfSlot dans le repere de la salle ; d = profondeur depuis la vitre)
local INNER_X, OUTER_X = 14, 36
local INNER_D = { 22, 71, 120 }
local OUTER_D = { 46.5, 95.5 }
local ALLEE_MIN, ALLEE_CENTRE = 5, 10
local DECAL_MAX = 14                   -- decalage maximal en profondeur pour liberer un GuardPatrol ou un voisin
local TOL = 0.5
local HAUT_COLIS_MAX = 8
local SLOT_Y_DEFAUT = 2.805
local MARGE_GARDE = 2.5
-- ZONE 1 : travee d'etagere
local TRAVEE_L = 12
local BOIS, CREME, SOCLE, BANDEAU = "5A3D2B", "E9DFC8", "3B2C22", "B8553A"
local A_RANGER = { Products = true, Produits_Ilots = true, Gondoles = true, Gondoles_Copie = true, Gondoles_Fond = true, Ilots = true, Ballons = true, Pallet = true,
	Stock_0 = true, Stock_1 = true, Stock_2 = true, Stock_3 = true, Counter = true, CounterTop = true, CounterBelt = true, Register = true, RegisterScreen = true }

local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
local CollectionService = game:GetService("CollectionService")
local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f1(x) return string.format("%.1f", x) end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("%s ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(TITRE, game.PlaceId, DEV_PLACE_ID))
	return fin()
end

-- ============ geometrie ============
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
local function chevauche(a, b, m)
	return math.min(a.x1, b.x1) - math.max(a.x0, b.x0) > m and math.min(a.y1, b.y1) - math.max(a.y0, b.y0) > m and math.min(a.z1, b.z1) - math.max(a.z0, b.z0) > m
end
local function unionB(list)
	local u
	for _, b in list do
		if not u then u = { x0 = b.x0, x1 = b.x1, y0 = b.y0, y1 = b.y1, z0 = b.z0, z1 = b.z1 }
		else
			u.x0 = math.min(u.x0, b.x0); u.x1 = math.max(u.x1, b.x1); u.y0 = math.min(u.y0, b.y0)
			u.y1 = math.max(u.y1, b.y1); u.z0 = math.min(u.z0, b.z0); u.z1 = math.max(u.z1, b.z1)
		end
	end
	return u
end
local function ecartXZ(a, b) -- jeu entre deux boites dans le plan (negatif = elles se recouvrent)
	local gx = math.max(a.x0 - b.x1, b.x0 - a.x1)
	local gz = math.max(a.z0 - b.z1, b.z0 - a.z1)
	return math.max(gx, gz)
end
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
local function trouverMagasins()
	local map = workspace:FindFirstChild("Map")
	local res = {}
	if not map then return res end
	for _, s in CollectionService:GetTagged("NPCStore") do
		if s:IsDescendantOf(map) and s:IsA("Model") then
			for _, n in ORDRE do
				if s.Name:find(n, 1, true) and not res[n] then res[n] = s end
			end
		end
	end
	return res
end
local function solDe(store)
	local fl = store:FindFirstChild("Floor")
	local y
	if fl and fl:IsA("BasePart") then y = fl.Position.Y + fl.Size.Y / 2 else local b = store.Bounds; y = b.Position.Y - b.Size.Y / 2 end
	local it = store:FindFirstChild("Interior")
	local fs = it and it:FindFirstChild("FloorShop")
	if fs and fs:IsA("BasePart") then y = math.max(y, fs.Position.Y + fs.Size.Y / 2) end
	return y
end
local function conteneursDe(store)
	local c = {}
	for _, ch in store:GetChildren() do
		local n = ch.Name
		if (ch:IsA("Folder") or ch:IsA("Model")) and (n == "Interior" or n == "Reserve" or n == "Salle_Z2" or n:sub(1, 8) == "Interieu" or n == "Interior_Z5" or n == "Interior_Z6") then
			c[ch] = true
		end
	end
	return c
end
local STRUCT_PAT = { "^Int_", "^Floor", "^Ceiling", "^InnerWall", "^Plafond", "^Mur", "^Sol", "^Dalle", "^Plancher", "^Flanc", "^Vitrine_Fond", "^Collision", "^Tile$", "^Poutre", "^Membrure", "^EntranceMat", "^Bounds$", "^DoorFrame" }

-- ============ lecture d'un magasin ============
local function lire(store)
	local G = {}
	G.cf, G.sx, G.sz = repere(store)
	G.inv = G.cf:Inverse()
	G.sol = solDe(store)
	local win = store:FindFirstChild("Window")
	G.wb = (win and win:IsA("BasePart")) and boiteCF(G.inv, win.CFrame, win.Size) or { x0 = -38.5, x1 = 38.5, y0 = G.sol + 3, y1 = G.sol + 37, z0 = -G.sz / 2 - 1, z1 = -G.sz / 2 }
	G.zWin = (G.wb.z0 + G.wb.z1) / 2
	local door = store:FindFirstChild("Door")
	if door then
		local cf, sz
		if door:IsA("Model") then cf, sz = door:GetBoundingBox() else cf, sz = door.CFrame, door.Size end
		G.db = boiteCF(G.inv, cf, sz)
	end
	G.conts = conteneursDe(store)
	-- slots
	G.slots = {}
	for k = 1, 10 do
		local a = store:FindFirstChild(string.format("ShelfSlot_%02d", k), true)
		if a and a:IsA("Attachment") then
			local p = G.cf:PointToObjectSpace(a.WorldPosition)
			G.slots[k] = { k = k, att = a, x = p.X, y = a.WorldPosition.Y, z = p.Z }
		end
	end
	-- pieces de decor
	G.ents, G.parEnt = {}, {}
	for c in G.conts do
		for _, d in c:GetDescendants() do
			if d:IsA("BasePart") then
				local b = boiteCF(G.inv, d.CFrame, d.Size)
				local nm = d.Name
				local struct = false
				for _, pat in STRUCT_PAT do if nm:find(pat) then struct = true; break end end
				local dx, dy, dz = b.x1 - b.x0, b.y1 - b.y0, b.z1 - b.z0
				if math.max(dx, dy, dz) >= 60 then struct = true end
				if b.y1 < G.sol + 0.15 or b.y0 > G.sol + 12 then struct = true end
				if math.min(dx, dz) <= 1.0 and math.max(dx, dy, dz) > 6 and (b.x1 >= G.sx / 2 - 1.3 or b.x0 <= -G.sx / 2 + 1.3 or b.z1 >= G.sz / 2 - 1.3 or b.z0 <= -G.sz / 2 + 1.3) then struct = true end
				local e = { p = d, b = b, struct = struct }
				G.ents[#G.ents + 1] = e
				G.parEnt[d] = e
			end
		end
	end
	-- GuardPatrol
	G.gardes = {}
	local gp = store:FindFirstChild("GuardPatrol")
	if gp then
		for _, g in gp:GetChildren() do
			if g:IsA("BasePart") then local p = G.cf:PointToObjectSpace(g.Position); G.gardes[#G.gardes + 1] = { n = g.Name, x = p.X, z = p.Z } end
		end
	end
	local gs = store:FindFirstChild("GuardSpawn", true)
	if gs and gs:IsA("Attachment") then local p = G.cf:PointToObjectSpace(gs.WorldPosition); G.gardes[#G.gardes + 1] = { n = "GuardSpawn", x = p.X, z = p.Z } end
	return G
end

local function contrat(store)
	local n = {}
	for _, nm in { "Window", "WindowFractured", "Shutter", "Door", "Bounds", "SignPart" } do n[#n + 1] = nm .. "=" .. (store:FindFirstChild(nm) and 1 or 0) end
	local slots, gs, sc, hl = 0, 0, 0, 0
	for _, d in store:GetDescendants() do
		if d:IsA("Attachment") then
			if d.Name:match("^ShelfSlot_%d%d$") then slots += 1 elseif d.Name == "GuardSpawn" then gs += 1 end
		elseif d:IsA("LuaSourceContainer") then sc += 1 elseif d:IsA("Highlight") then hl += 1 end
	end
	return table.concat(n, " ") .. (" ShelfSlot=%d GuardSpawn=%d"):format(slots, gs), sc, hl
end
-- empreinte de la coque : tout ce qui n'est pas dans un dossier d'interieur, ni un ShelfSlot, ni Map029
local function empreinte(store, conts)
	local n, h = 0, 0
	for _, d in store:GetDescendants() do
		if d:IsA("BasePart") then
			local sous = false
			local cur = d.Parent
			while cur and cur ~= store do
				if conts[cur] or cur.Name == "ShelfSlots" or cur.Name:sub(1, 6) == "Map029" then sous = true; break end
				cur = cur.Parent
			end
			if not sous and not d:FindFirstChildWhichIsA("Attachment") then
				n += 1
				local p, s = d.Position, d.Size
				h += math.floor(p.X * 100 + 0.5) + math.floor(p.Y * 100 + 0.5) * 3 + math.floor(p.Z * 100 + 0.5) * 7 + math.floor((s.X + s.Y * 2 + s.Z * 3) * 100 + 0.5)
			end
		end
	end
	return n, h
end

-- ============ cibles ============
local function cibles(G)
	local t = {}
	for _, s in { -1, 1 } do
		for _, d in INNER_D do t[#t + 1] = { x = s * INNER_X, z = G.zWin + d, side = s, row = s * 1 } end
		for _, d in OUTER_D do t[#t + 1] = { x = s * OUTER_X, z = G.zWin + d, side = s, row = s * 2 } end
	end
	return t
end

-- ============ unites (presentoir = ce qui bouge avec un ShelfSlot) ============
local dimCache = {}
local function petitMeuble(m)
	local v = dimCache[m]
	if v == nil then
		local s = m:GetExtentsSize()
		v = math.max(s.X, s.Z) <= 45 and s.Y <= 14
		dimCache[m] = v
	end
	return v
end
local function racineDe(p, store, conts)
	local cur = p
	while true do
		local par = cur.Parent
		if not par or par == store or conts[par] then break end
		if par:IsA("Model") and petitMeuble(par) then cur = par else break end
	end
	return cur
end
local function piecesDe(r)
	local t = {}
	if r:IsA("BasePart") then t[1] = r end
	for _, d in r:GetDescendants() do if d:IsA("BasePart") then t[#t + 1] = d end end
	return t
end
local function holderDe(store, a)
	local pere = a.Parent
	if pere and pere:IsA("BasePart") and pere ~= store:FindFirstChild("Floor") and pere.Parent ~= store and pere.Name ~= "Bounds" then return pere end
	return nil
end
local function estSous(x, r) return x == r or x:IsDescendantOf(r) end

local function construireUnites(store, G, z1, rangerSet)
	local units, claim = {}, {}
	local function nouvelle(k)
		local u = { ks = { k }, roots = {}, rootList = {} }
		units[#units + 1] = u
		return u
	end
	local function ajouter(u, r)
		if not u.roots[r] then
			u.roots[r] = true
			u.rootList[#u.rootList + 1] = r
			claim[r] = u
		end
	end
	-- 1) par noms
	local parNom = {}
	for _, e in G.ents do
		local nm = e.p.Name
		local k = nm:match("^Pres(%d%d)_") or nm:match("^Presentoir_%a*(%d+)")
		if k then
			k = tonumber(k)
			if k and G.slots[k] then
				parNom[k] = parNom[k] or {}
				parNom[k][#parNom[k] + 1] = e.p
			end
		end
	end
	for k = 1, 10 do
		local s = G.slots[k]
		if not s then continue end
		local u = nouvelle(k)
		local h = holderDe(store, s.att)
		if h then ajouter(u, h) end
		if z1 then
			-- zone 1 : seul le support du colis bouge, la travee est construite
			local ct = h and h.Parent and h.Parent:FindFirstChild("Colis_Temoin_" .. string.format("%02d", k))
			if ct then ajouter(u, ct) end
		elseif parNom[k] and #parNom[k] >= 3 then
			for _, p in parNom[k] do ajouter(u, p) end
		else
			-- 2) geometrique : piece juste sous le slot
			local best
			for _, e in G.ents do
				if not e.struct and not (h and e.p == h) and not rangerSet[e.p] then
					local b = e.b
					if s.x > b.x0 - 0.3 and s.x < b.x1 + 0.3 and s.z > b.z0 - 0.3 and s.z < b.z1 + 0.3 and b.y1 <= s.y + 0.4 and b.y1 >= s.y - 4 then
						if not best or b.y1 > best.b.y1 + 0.01 then best = e end
					end
				end
			end
			local ct = h and h.Parent and h.Parent:FindFirstChild("Colis_Temoin_" .. string.format("%02d", k))
			if ct then ajouter(u, ct) end
			if best then
				local r = racineDe(best.p, store, G.conts)
				if r:IsA("Model") then
					ajouter(u, r)
				else
					local F = { x0 = best.b.x0 - 0.3, x1 = best.b.x1 + 0.3, z0 = best.b.z0 - 0.3, z1 = best.b.z1 + 0.3 }
					for pass = 1, 2 do
						local mem = {}
						for _, e in G.ents do
							local b = e.b
							local cx, cz = (b.x0 + b.x1) / 2, (b.z0 + b.z1) / 2
							if not e.struct and not claim[e.p] and not rangerSet[e.p] and cx > F.x0 and cx < F.x1 and cz > F.z0 and cz < F.z1 and b.y1 <= s.y + 6
								and (e == best or b.y0 >= G.sol - 0.1) and math.max(b.x1 - b.x0, b.z1 - b.z0) <= 15 and not (h and e.p == h) then
								mem[#mem + 1] = e
							end
						end
						for _, e in mem do ajouter(u, e.p) end
						local ub = unionB((function() local l = {}; for _, e in mem do l[#l + 1] = e.b end; return l end)())
						if ub then F = { x0 = ub.x0 - 0.2, x1 = ub.x1 + 0.2, z0 = ub.z0 - 0.2, z1 = ub.z1 + 0.2 } end
					end
				end
			else
				u.sansSupport = true
			end
		end
	end
	-- fusion : un meme meuble qui porte plusieurs slots
	local parRoot = {}
	local fus = {}
	for _, u in units do
		local cible = u
		for _, r in u.rootList do
			for _, r2 in u.rootList do
				-- recherche d'un partage de piece avec une unite deja fusionnee : par ancetre ou descendant
			end
			if parRoot[r] and parRoot[r] ~= u then cible = parRoot[r] end
		end
		if cible ~= u then
			for _, k in u.ks do cible.ks[#cible.ks + 1] = k end
			for _, r in u.rootList do if not cible.roots[r] then cible.roots[r] = true; cible.rootList[#cible.rootList + 1] = r end end
			u.mort = true
		end
		for _, r in u.rootList do parRoot[r] = cible end
	end
	-- un meme modele qui contient les racines d'un autre : meme unite (cas Model vs piece)
	for _, u in units do
		if not u.mort then
			for _, v in units do
				if v ~= u and not v.mort and not u.mort then
					local lie = false
					for _, r in u.rootList do
						for _, r2 in v.rootList do
							if r ~= r2 and (r2:IsDescendantOf(r) or r:IsDescendantOf(r2)) then lie = true end
						end
					end
					if lie then
						for _, k in v.ks do u.ks[#u.ks + 1] = k end
						for _, r in v.rootList do if not u.roots[r] then u.roots[r] = true; u.rootList[#u.rootList + 1] = r end end
						v.mort = true
					end
				end
			end
		end
	end
	local res = {}
	for _, u in units do if not u.mort then res[#res + 1] = u end end
	-- cavaliers : pieces posees sur le meuble (hors zone 1, ou rien d'autre ne reste)
	if not z1 then
		for _, u in res do
			local bl = {}
			for _, r in u.rootList do for _, p in piecesDe(r) do local e = G.parEnt[p]; if e then bl[#bl + 1] = e.b end end end
			local ub = unionB(bl)
			if ub then
				for _, e in G.ents do
					if not e.struct and not rangerSet[e.p] then
						local r = racineDe(e.p, store, G.conts)
						if not claim[r] and not claim[e.p] then
							local b = e.b
							local cx, cz = (b.x0 + b.x1) / 2, (b.z0 + b.z1) / 2
							if cx > ub.x0 + 0.3 and cx < ub.x1 - 0.3 and cz > ub.z0 + 0.3 and cz < ub.z1 - 0.3 and b.y0 >= ub.y0 - 0.2 and b.y0 >= G.sol + 0.3 and b.y1 <= ub.y1 + 4
								and math.max(b.x1 - b.x0, b.z1 - b.z0) <= 8 then
								u.roots[r] = true; u.rootList[#u.rootList + 1] = r; claim[r] = u
							end
						end
					end
				end
			end
		end
	end
	return res
end

-- ============ affectation des cibles ============
local function ancre(u, G)
	local sx, sz, n = 0, 0, 0
	for _, k in u.ks do sx += G.slots[k].x; sz += G.slots[k].z; n += 1 end
	return sx / n, sz / n
end
local function affecter(units, T, G)
	local libre = {}
	for i = 1, #T do libre[i] = true end
	local fait = {}
	-- 1) multi-slots : une rangee, des cibles consecutives en profondeur
	for _, u in units do
		if #u.ks > 1 then
			local ax, az = ancre(u, G)
			local best, bi
			local rows = {}
			for i, t in T do rows[t.row] = rows[t.row] or {}; table.insert(rows[t.row], i) end
			for row, idx in rows do
				table.sort(idx, function(a, b) return T[a].z < T[b].z end)
				for st = 1, #idx - #u.ks + 1 do
					local ok, cx, cz = true, 0, 0
					for j = 0, #u.ks - 1 do
						if not libre[idx[st + j]] then ok = false end
						cx += T[idx[st + j]].x; cz += T[idx[st + j]].z
					end
					if ok then
						cx /= #u.ks; cz /= #u.ks
						local d = (cx - ax) ^ 2 + (cz - az) ^ 2
						if not best or d < best then best = d; bi = { idx = idx, st = st } end
					end
				end
			end
			if bi then
				local ks = table.clone(u.ks)
				table.sort(ks, function(a, b) return G.slots[a].z < G.slots[b].z end)
				u.cibles = {}
				for j = 1, #ks do
					local ti = bi.idx[bi.st + j - 1]
					libre[ti] = false
					u.cibles[ks[j]] = T[ti]
				end
				u.multi = true
			end
			fait[u] = true
		end
	end
	-- 2) simples : celles deja en place gardent leur cible
	local simples = {}
	for _, u in units do if not fait[u] then simples[#simples + 1] = u end end
	local assigne = {}
	for _, u in simples do
		local ax, az = ancre(u, G)
		for i, t in T do
			if libre[i] and math.abs(t.x - ax) <= TOL and math.abs(t.z - az) <= TOL then libre[i] = false; assigne[u] = i; break end
		end
	end
	local reste = {}
	for _, u in simples do if not assigne[u] then reste[#reste + 1] = u end end
	local function cout(u, i) local ax, az = ancre(u, G); return (T[i].x - ax) ^ 2 + (T[i].z - az) ^ 2 end
	for _, u in reste do
		local bi, bc
		for i = 1, #T do
			if libre[i] then local c = cout(u, i); if not bc or c < bc then bc = c; bi = i end end
		end
		if bi then libre[bi] = false; assigne[u] = bi end
	end
	-- 2-opt
	local ch = true
	local garde = 0
	while ch and garde < 50 do
		ch = false; garde += 1
		for a = 1, #reste do
			for b = a + 1, #reste do
				local ua, ub = reste[a], reste[b]
				if assigne[ua] and assigne[ub] then
					local cur = cout(ua, assigne[ua]) + cout(ub, assigne[ub])
					local sw = cout(ua, assigne[ub]) + cout(ub, assigne[ua])
					if sw < cur - 1e-6 then assigne[ua], assigne[ub] = assigne[ub], assigne[ua]; ch = true end
				end
			end
		end
	end
	for _, u in simples do
		if assigne[u] then u.cibles = { [u.ks[1]] = T[assigne[u]] } end
	end
end

-- ============ Zone 1 : travee d'etagere ============
local function specsTravee(G, k, tx, tz, slotY, side)
	local sp = {}
	local function add(nm, sx, sy, sz, cx, cy, cz, col, mat, collide)
		sp[#sp + 1] = { nm = nm, size = Vector3.new(sx, sy, sz), c = Vector3.new(cx, cy, cz), col = col, mat = mat, collide = collide }
	end
	local L, fl = TRAVEE_L, G.sol
	local xb = tx + side * 1.7
	add("Socle", 6.6, 0.55, L, xb, fl + 0.275, tz, SOCLE, "SmoothPlastic", true)
	add("Ame", 0.4, 6.0, L - 0.7, xb, fl + 3.55, tz, CREME, "SmoothPlastic", true)
	for fi, fx in { -1, 1 } do
		local xc = xb + fx * 1.7
		local f = fi == 1 and "Al" or "Dos"
		add("Bas" .. f, 3.0, 0.22, L - 0.7, xc, fl + 1.39, tz, BOIS, "Wood", false)
		add("Pose" .. f, 3.0, 0.25, L - 0.7, xc, slotY - 0.03 - 0.125, tz, BOIS, "Wood", false)
		add("Haut" .. f, 3.0, 0.25, L - 0.7, xc, fl + 5.9, tz, BOIS, "Wood", false)
	end
	add("Bandeau", 0.6, 0.9, L, xb, fl + 7.0, tz, BANDEAU, "SmoothPlastic", false)
	for i, dz in { -(L / 2 - 0.175), L / 2 - 0.175 } do
		add("Montant" .. i, 6.4, 5.225, 0.35, xb, fl + 0.55 + 2.6125, tz + dz, CREME, "SmoothPlastic", true)
	end
	return sp
end

-- ============ calcul du plan d'un magasin ============
local function transfoDe(G, u, k, t, dy)
	-- transformation monde : rotation eventuelle autour de l'ancre, puis translation vers la cible
	local s = G.slots[k]
	local ax, az = ancre(u, G)
	local ay = s.y
	local cur = G.cf:PointToWorldSpace(Vector3.new(ax, ay, az))
	local tgt = G.cf:PointToWorldSpace(Vector3.new(u.tx, ay + dy, u.tz))
	local rot = CFrame.new()
	if TOURNER_VERS_ALLEE then rot = CFrame.Angles(0, math.rad(90) * t.side, 0) end
	return CFrame.new(tgt) * rot * CFrame.new(-cur)
end

local function planifier(store, G, nom, z1, rangerSet, units)
	local pb = {}
	local T = cibles(G)
	local n = 0
	for _ in G.slots do n += 1 end
	if n < 10 then pb[#pb + 1] = ("%d ShelfSlot sur 10"):format(n); return nil, pb end
	affecter(units, T, G)
	for _, u in units do
		if not u.cibles then pb[#pb + 1] = "unite sans cible (meuble multi-slot sans rangee libre)"; return nil, pb end
	end
	-- deja conforme ?
	local tous = true
	for _, u in units do
		for k, t in u.cibles do
			local s = G.slots[k]
			if math.abs(s.x - t.x) > TOL or math.abs(s.z - t.z) > TOL then tous = false end
		end
	end
	if tous and not z1 then return nil, pb, true end
	-- ancre cible de chaque unite : celle du slot principal
	for _, u in units do
		local k1 = u.ks[1]
		if u.multi then
			local cx, cz, m = 0, 0, 0
			for k, t in u.cibles do cx += t.x; cz += t.z; m += 1 end
			u.tx, u.tz = cx / m, cz / m
			u.side = u.cibles[k1].side
		else
			u.tx, u.tz = u.cibles[k1].x, u.cibles[k1].z
			u.side = u.cibles[k1].side
		end
		u.dy = 0
	end
	-- boites des pieces apres deplacement
	local function boitesApres(u)
		local l = {}
		if z1 then
			local k = u.ks[1]
			local sp = specsTravee(G, k, u.tx, u.tz, G.slots[k].y + u.dy, u.side)
			for _, s in sp do
				local c = s.c
				l[#l + 1] = { x0 = c.X - s.size.X / 2, x1 = c.X + s.size.X / 2, y0 = c.Y - s.size.Y / 2, y1 = c.Y + s.size.Y / 2, z0 = c.Z - s.size.Z / 2, z1 = c.Z + s.size.Z / 2, nm = s.nm }
			end
		else
			local T1 = transfoDe(G, u, u.ks[1], u.cibles[u.ks[1]], u.dy)
			for _, r in u.rootList do
				for _, p in piecesDe(r) do
					local b = boiteCF(G.inv, T1 * p.CFrame, p.Size)
					b.p = p
					l[#l + 1] = b
				end
			end
		end
		return l
	end
	-- obstacles restants : pieces de decor non structurelles, ni rangees, ni dans une unite
	local reste = {}
	local propre = {}
	for _, u in units do for _, r in u.rootList do for _, p in piecesDe(r) do propre[p] = true end end end
	for _, e in G.ents do
		if not e.struct and not rangerSet[e.p] and not propre[e.p] then reste[#reste + 1] = e end
	end
	local function problemesUnite(u, bl, bb, autres)
		local pbs = {}
		for _, g in G.gardes do
			if g.x > bb.x0 - MARGE_GARDE and g.x < bb.x1 + MARGE_GARDE and g.z > bb.z0 - MARGE_GARDE and g.z < bb.z1 + MARGE_GARDE then pbs[#pbs + 1] = "garde:" .. g.n end
		end
		for _, o in autres do
			if ecartXZ(bb, o) < ALLEE_MIN then pbs[#pbs + 1] = "voisin<5"; break end
		end
		if bb.x0 < -G.sx / 2 + ALLEE_MIN or bb.x1 > G.sx / 2 - ALLEE_MIN then pbs[#pbs + 1] = "mur<5" end
		if (bb.x0 < ALLEE_CENTRE / 2 and bb.x1 > -ALLEE_CENTRE / 2) then pbs[#pbs + 1] = "allee centrale" end
		-- decor restant
		local nO = 0
		for _, e in reste do
			if chevauche(bb, e.b, 0.15) then
				for _, b in bl do
					if chevauche(b, e.b, 0.15) then nO += 1; if nO <= 2 then pbs[#pbs + 1] = "decor:" .. e.p:GetFullName():gsub("^Workspace%.Map%.", ""):sub(-60) end; break end
				end
			end
		end
		-- zone de la vitre : 12 studs derriere le verre
		if bb.x1 > G.wb.x0 and bb.x0 < G.wb.x1 and bb.z0 < G.zWin + 12 then pbs[#pbs + 1] = "devant vitre" end
		if G.db and bb.x1 > G.db.x0 - 2 and bb.x0 < G.db.x1 + 2 and bb.z0 < G.zWin + 14 then pbs[#pbs + 1] = "devant porte" end
		return pbs
	end
	local places = {}
	for _, u in units do
		local zOrig = u.tz
		local choisi
		for _, off in { 0, 2, -2, 4, -4, 6, -6, 8, -8, 10, -10, 12, -12, 14, -14 } do
			u.tz = zOrig + off
			if u.tz - G.zWin >= 16 and u.tz - G.zWin <= 132 then
				local bl = boitesApres(u)
				local bb = unionB(bl)
				local autres = {}
				for _, v in places do autres[#autres + 1] = v.bb end
				local pbs = problemesUnite(u, bl, bb, autres)
				if #pbs == 0 then choisi = { bl = bl, bb = bb, off = off }; break end
				if off == 0 then u.pb0 = pbs end
			end
		end
		if choisi then
			u.bl, u.bb, u.off = choisi.bl, choisi.bb, choisi.off
			u.tz = zOrig + choisi.off
			for k, t in u.cibles do
				if u.multi then u.cibles[k] = { x = t.x, z = t.z + choisi.off, side = t.side, row = t.row } else u.cibles[k] = { x = t.x, z = u.tz, side = t.side, row = t.row } end
			end
		else
			u.tz = zOrig
			u.bl = boitesApres(u)
			u.bb = unionB(u.bl)
			pb[#pb + 1] = ("presentoir du slot %d : %s"):format(u.ks[1], table.concat(u.pb0 or { "decalage impossible" }, ", "))
		end
		places[#places + 1] = u
	end
	-- visibilite depuis la rue, avec surelevation
	local function visibilite(u)
		local k = u.ks[1]
		local tx, tz = u.tx, u.tz
		local ty = G.slots[k].y + u.dy + 1.2
		local bloc = {}
		for _, v in places do if v ~= u then bloc[#bloc + 1] = v.bb end end
		for _, e in reste do
			local b = e.b
			if (b.x1 - b.x0) * (b.y1 - b.y0) * (b.z1 - b.z0) > 30 and b.y1 > G.sol + 1.5 and b.z0 < tz then bloc[#bloc + 1] = b end
		end
		local vus, tot = 0, 0
		local zr = G.zWin - 20
		for c = 0, 19 do
			for l = 0, 14 do
				local ox = -45 + 90 * c / 19
				local oy = G.sol + 1.5 + 12.5 * l / 14
				local o, t = Vector3.new(ox, oy, zr), Vector3.new(tx, ty, tz)
				local fr = (G.zWin - o.Z) / (t.Z - o.Z)
				local cx, cy = o.X + (t.X - o.X) * fr, o.Y + (t.Y - o.Y) * fr
				if cx > G.wb.x0 + 0.5 and cx < G.wb.x1 - 0.5 and cy > G.wb.y0 + 0.5 and cy < G.wb.y1 - 0.5 then
					tot += 1
					local libre = true
					for _, b in bloc do if segBoite(o, t, b) then libre = false; break end end
					if libre then vus += 1 end
				end
			end
		end
		return vus, tot
	end
	local rap = {}
	for tour = 1, 7 do
		local cache = false
		for _, u in units do
			local vus = visibilite(u)
			u.vus = vus
			if vus == 0 then
				local k = u.ks[1]
				local h = G.slots[k].y + u.dy + 1 - G.sol
				if h <= HAUT_COLIS_MAX then
					u.dy += 1; cache = true
					for _, b in u.bl do b.y0 += 1; b.y1 += 1 end
					u.bb.y0 += 1; u.bb.y1 += 1
				end
			end
		end
		if not cache then break end
	end
	for _, u in units do
		local vus, tot = visibilite(u)
		rap[#rap + 1] = ("%d:%d/%d"):format(u.ks[1], vus, tot)
		if vus == 0 then pb[#pb + 1] = ("slot %d invisible depuis la rue"):format(u.ks[1]) end
		if G.slots[u.ks[1]].y + u.dy - G.sol > HAUT_COLIS_MAX + 0.01 then pb[#pb + 1] = ("slot %d a plus de 8 studs"):format(u.ks[1]) end
	end
	-- rayons rue -> vitre : 300 rayons sur 12 studs derriere le verre
	local arretes, total = 0, 0
	local stop = {}
	for _, u in units do stop[#stop + 1] = u.bb end
	for _, e in reste do stop[#stop + 1] = e.b end
	for c = 0, 19 do
		for l = 0, 14 do
			local x = G.wb.x0 + 2 + (G.wb.x1 - G.wb.x0 - 4) * c / 19
			local y = G.wb.y0 + 1.5 + (G.wb.y1 - G.wb.y0 - 3) * l / 14
			local o, t = Vector3.new(x, y, G.zWin - 12), Vector3.new(x, y, G.zWin + 12)
			total += 1
			for _, b in stop do if b.y0 < G.sol + 12 and segBoite(o, t, b) then arretes += 1; break end end
		end
	end
	if arretes > 0 then pb[#pb + 1] = ("%d rayons rue->vitre arretes sur %d (decor restant devant la vitre)"):format(arretes, total) end
	note(("   rayons rue->vitre : %d, arretes %d ; rue->colis (rayons vus/total par slot) %s"):format(total, arretes, table.concat(rap, " ")))
	return { units = units, T = T }, pb
end

-- ============ ecriture ============
local function mettreOrig(inst)
	if inst:GetAttribute("Map029_Orig") ~= nil then return end
	if inst:IsA("Model") then inst:SetAttribute("Map029_Orig", inst:GetPivot()); if inst:GetAttribute("OrigPivot") == nil then inst:SetAttribute("OrigPivot", inst:GetPivot()) end
	elseif inst:IsA("BasePart") then inst:SetAttribute("Map029_Orig", inst.CFrame); if inst:GetAttribute("OrigCFrame") == nil then inst:SetAttribute("OrigCFrame", inst.CFrame) end
	elseif inst:IsA("Attachment") then inst:SetAttribute("Map029_Orig", inst.CFrame) end
end
local function ecrire(store, G, plan, z1, bk, nom, rangerListe)
	local nPieces, nDeplace = 0, 0
	-- zone 1 : ranger le mobilier
	if z1 then
		local dossier = Instance.new("Folder"); dossier.Name = nom; dossier.Parent = bk
		for _, r in rangerListe do
			r:SetAttribute("Map029_OrigParent", r.Parent:GetFullName())
			r:SetAttribute("Map029_OrigName", r.Name)
			local tags = {}
			for _, d in r:GetDescendants() do
				local tg = CollectionService:GetTags(d)
				if #tg > 0 then d:SetAttribute("Map029_Tags", table.concat(tg, ",")); for _, x in tg do CollectionService:RemoveTag(d, x) end end
			end
			r.Parent = dossier
			nDeplace += 1
		end
		local it = store:FindFirstChild("Interior")
		local m = Instance.new("Folder"); m.Name = "Map029_Etageres"; m:SetAttribute("Map029", true); m.Parent = it or store
		for _, u in plan.units do
			local k = u.ks[1]
			local sp = specsTravee(G, k, u.tx, u.tz, G.slots[k].y + u.dy, u.side)
			for _, s in sp do
				local p = Instance.new("Part")
				p.Name = ("Map029_%02d_%s"):format(k, s.nm)
				p.Anchored = true
				p.Size = s.size
				p.CFrame = G.cf * CFrame.new(s.c)
				p.Color = Color3.fromHex(s.col)
				p.Material = Enum.Material[s.mat]
				p.CanCollide = s.collide
				p.CastShadow = false
				p.CanTouch = false
				p.TopSurface = Enum.SurfaceType.Smooth
				p.BottomSurface = Enum.SurfaceType.Smooth
				p.Parent = m
				nPieces += 1
			end
		end
	end
	-- deplacement des unites
	local socles
	for _, u in plan.units do
		local k1 = u.ks[1]
		local t1 = u.cibles[k1]
		local Tw = transfoDe(G, u, k1, t1, u.dy)
		local fait = {}
		for _, r in u.rootList do
			local interne = false
			for _, r2 in u.rootList do if r2 ~= r and r:IsDescendantOf(r2) then interne = true end end
			if not interne then
				-- ne jamais bouger un DoorFrame
				local ok = true
				for _, p in piecesDe(r) do if p.Name:find("^DoorFrame") then ok = false end end
				if ok then
					local dejaOk = false
					mettreOrig(r)
					if r:IsA("Model") then r:PivotTo(Tw * r:GetPivot()) else r.CFrame = Tw * r.CFrame end
					fait[r] = true
					nDeplace += 1
				end
			end
		end
		for _, k in u.ks do
			local s = G.slots[k]
			local t = u.cibles[k]
			local cible = G.cf:PointToWorldSpace(Vector3.new(t.x, s.y + u.dy, t.z))
			if (s.att.WorldPosition - cible).Magnitude > 0.05 then
				mettreOrig(s.att)
				s.att.WorldCFrame = CFrame.new(cible) * (s.att.WorldCFrame - s.att.WorldCFrame.Position)
			end
		end
		if u.dy > 0.05 and not z1 and u.bb then
			socles = socles or (function() local f = Instance.new("Folder"); f.Name = "Map029_Socles"; f:SetAttribute("Map029", true); f.Parent = store; return f end)()
			local bb = u.bb
			local hS = bb.y0 - G.sol
			local p = Instance.new("Part")
			p.Name = ("Map029_Socle_%02d"):format(k1)
			p.Anchored = true
			p.Size = Vector3.new(bb.x1 - bb.x0 - 0.8, hS, bb.z1 - bb.z0 - 0.8)
			p.CFrame = G.cf * CFrame.new((bb.x0 + bb.x1) / 2, G.sol + hS / 2, (bb.z0 + bb.z1) / 2)
			p.Color = Color3.fromRGB(70, 60, 50)
			p.Material = Enum.Material.SmoothPlastic
			p.CanCollide = true
			p.CastShadow = false
			p.Parent = socles
			nPieces += 1
		end
	end
	return nPieces, nDeplace
end

local function restaurer()
	local n = 0
	local cands = {}
	for _, d in workspace:GetDescendants() do
		if d:GetAttribute("Map029_Orig") ~= nil then cands[#cands + 1] = d end
	end
	local map = workspace:FindFirstChild("Map")
	for _, d in cands do
		local cf = d:GetAttribute("Map029_Orig")
		if d:IsA("Model") then d:PivotTo(cf) elseif d:IsA("BasePart") then d.CFrame = cf elseif d:IsA("Attachment") then d.CFrame = cf end
		d:SetAttribute("Map029_Orig", nil)
		n += 1
	end
	-- mobilier de la zone 1 range
	local mb = SS:FindFirstChild("MapBackups")
	local nm = 0
	if mb then
		for _, bk in mb:GetChildren() do
			if bk.Name:find("_map029_disposition_couloir", 1, true) then
				for _, dossier in bk:GetChildren() do
					for _, r in dossier:GetChildren() do
						local chemin = r:GetAttribute("Map029_OrigParent")
						local par = game
						if chemin then
							for seg in string.gmatch(chemin, "[^%.]+") do par = par and par:FindFirstChild(seg) end
							if par == game then par = nil end
						end
						if par then
							for _, d in r:GetDescendants() do
								local tg = d:GetAttribute("Map029_Tags")
								if tg then for _, x in string.split(tg, ",") do CollectionService:AddTag(d, x) end; d:SetAttribute("Map029_Tags", nil) end
							end
							r:SetAttribute("Map029_OrigParent", nil)
							r.Parent = par
							nm += 1
						end
					end
				end
			end
		end
	end
	local nd = 0
	if map then
		for _, d in map:GetDescendants() do
			if (d.Name == "Map029_Etageres" or d.Name == "Map029_Socles") and d:GetAttribute("Map029") then d:Destroy(); nd += 1 end
		end
	end
	note(("%s RESTAURER : %d elements remis, %d meubles de zone 1 remis, %d dossiers Map029 retires (les sauvegardes restent)."):format(TITRE, n, nm, nd))
end

-- ============ programme ============
if RESTAURER then
	local rec = CS:TryBeginRecording("MAP029_restaurer")
	restaurer()
	if rec then CS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
	return fin()
end
note(("%s %s ; TOURNER_VERS_ALLEE = %s"):format(TITRE, DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRITURE", tostring(TOURNER_VERS_ALLEE)))
local magasins = trouverMagasins()
local bk, rec
if not DRY_RUN then
	local mb = SS:FindFirstChild("MapBackups")
	if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
	if mb:FindFirstChild(NOM_SAUV) then
		note("ARRET : MapBackups/" .. NOM_SAUV .. " existe deja (RESTAURER d'abord). Rien n'a ete touche.")
		return fin()
	end
	bk = Instance.new("Folder"); bk.Name = NOM_SAUV; bk.Parent = mb
	rec = CS:TryBeginRecording("MAP029")
end
local bilan = {}
for _, nom in ORDRE do
	local store = magasins[nom]
	if not store then
		note(("-- %s : absent (pas encore pose), saute."):format(nom))
		bilan[#bilan + 1] = nom .. " absent"
		continue
	end
	local z1 = store.Name:find("Z1_", 1, true) ~= nil
	note(("-- %s (%s)"):format(nom, store:GetFullName()))
	-- idempotence : un magasin deja passe par map029 (dossiers Map029_* a lui, ou pieces deplacees marquees Map029_Orig) n'est jamais relu ni reecrit
	local deja = false
	for _, d in store:GetDescendants() do
		if d:GetAttribute("Map029") or d:GetAttribute("Map029_Orig") ~= nil or d.Name:sub(1, 7) == "Map029_" then deja = true; break end
	end
	if deja then
		note("   [DEJA] map029 est deja passe sur ce magasin : rien n'est relu ni ecrit (RESTAURER d'abord pour rejouer).")
		bilan[#bilan + 1] = nom .. " deja pose"
		continue
	end
	local G = lire(store)
	local b = store.Bounds
	local pb = {}
	if math.abs(b.Size.X - 112.5) > 0.5 or math.abs(b.Size.Z - 157.5) > 0.5 then pb[#pb + 1] = ("Bounds %s x %s (112,5 x 157,5 attendu)"):format(f1(b.Size.X), f1(b.Size.Z)) end
	if G.db then note(("   porte : x = %s (decalage de %s studs par rapport au centre de la salle)"):format(f1((G.db.x0 + G.db.x1) / 2), f1(math.abs((G.db.x0 + G.db.x1) / 2)))) end
	-- zone 1 : mobilier a ranger
	local rangerListe, rangerSet = {}, {}
	if z1 then
		local it = store:FindFirstChild("Interior")
		local function cand(r)
			local interdit = false
			for _, p in piecesDe(r) do if p.Name:find("^DoorFrame") then interdit = true end end
			if not interdit then rangerListe[#rangerListe + 1] = r; for _, p in piecesDe(r) do rangerSet[p] = true end end
		end
		if it then
			for _, c in it:GetChildren() do
				if A_RANGER[c.Name] then cand(c) end
			end
			local zonePorte
			if G.db then zonePorte = { x0 = G.db.x0 - 3, x1 = G.db.x1 + 3, z0 = -G.sz / 2 - 2, z1 = -G.sz / 2 + 16 } end
			local function prochePorte(r)
				if not zonePorte then return false end
				for _, p in piecesDe(r) do
					local e = G.parEnt[p]
					if e and e.b.x1 > zonePorte.x0 and e.b.x0 < zonePorte.x1 and e.b.z1 > zonePorte.z0 and e.b.z0 < zonePorte.z1 then return true end
				end
				return false
			end
			for _, c in it:GetChildren() do
				if c.Name == "RayonsMuraux" then
					for _, r in c:GetChildren() do if r.Name:find("^RayonMural") and prochePorte(r) then cand(r) end end
				elseif c.Name:find("^Shelf_Wall") and c:IsA("BasePart") and prochePorte(c) then
					cand(c)
				end
			end
		end
		local rs = store:FindFirstChild("Reserve")
		if rs then cand(rs) end
		local nPieces = 0
		for _ in rangerSet do nPieces += 1 end
		note(("   zone 1 : %d meubles (%d pieces) a ranger dans MapBackups ; 10 travees d'etagere a poser ; DoorFrame_* jamais touche."):format(#rangerListe, nPieces))
	end
	local units = construireUnites(store, G, z1, rangerSet)
	local plan, pb2, conforme = nil, {}, false
	if #pb == 0 then
		plan, pb2, conforme = planifier(store, G, nom, z1, rangerSet, units)
		for _, x in pb2 do pb[#pb + 1] = x end
	end
	if conforme then
		note("   deja conforme : les 10 ShelfSlot sont a leur cible (+-0,5), rien a faire.")
		bilan[#bilan + 1] = nom .. " deja conforme"
	elseif #pb > 0 or not plan then
		note("   [ECART] " .. table.concat(pb, " ; "))
		note("   -> ce magasin n'est pas ecrit.")
		bilan[#bilan + 1] = nom .. " ECART"
	else
		for _, u in plan.units do
			local l = {}
			for _, k in u.ks do
				local t = u.cibles[k]
				l[#l + 1] = ("slot %d (%s ; %s) -> (%s ; %s)"):format(k, f1(G.slots[k].x), f1(G.slots[k].z - G.zWin), f1(t.x), f1(t.z - G.zWin))
			end
			note(("   %s%s%s"):format(table.concat(l, ", "), u.dy > 0 and (" ; sureleve de " .. f1(u.dy)) or "", u.off and u.off ~= 0 and (" ; decale de " .. u.off) or ""))
		end
		if DRY_RUN then
			note("   PREVU [OK] aucun probleme.")
			bilan[#bilan + 1] = nom .. " OK (a ecrire)"
		else
			local c0, sc0, hl0 = contrat(store)
			local n0, h0 = empreinte(store, G.conts)
			local nP, nD = ecrire(store, G, plan, z1, bk, nom, rangerListe)
			local G2 = lire(store)
			local c1, sc1, hl1 = contrat(store)
			local n1, h1 = empreinte(store, G.conts)
			local ap = {}
			for _, u in plan.units do
				for k, t in u.cibles do
					local s2 = G2.slots[k]
					if not s2 or math.abs(s2.x - t.x) > 0.1 or math.abs(s2.z - t.z) > 0.1 then ap[#ap + 1] = "slot " .. k .. " pas a la cible" end
				end
			end
			if c1 ~= c0 then ap[#ap + 1] = "contrat different : " .. c1 end
			if sc1 > 0 or hl1 > 0 then ap[#ap + 1] = ("Script=%d Highlight=%d"):format(sc1, hl1) end
			if n1 ~= n0 or h1 ~= h0 then ap[#ap + 1] = ("coque modifiee (%d -> %d pieces)"):format(n0, n1) end
			note(("   ECRIT : %d elements deplaces ou ranges, %d pieces creees. contrat : %s ; coque %d pieces, %s"):format(nD, nP, c1, n1, (n1 == n0 and h1 == h0) and "0 differente" or "DIFFERENTE"))
			note(("   APRES %s"):format(#ap == 0 and "[OK]" or ("[ECART] " .. table.concat(ap, " ; "))))
			bilan[#bilan + 1] = nom .. (#ap == 0 and " ecrit OK" or " ecrit ECART")
		end
	end
end
if rec then CS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
note("BILAN : " .. table.concat(bilan, " | "))
return fin()
