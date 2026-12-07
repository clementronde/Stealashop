--!nocheck
-- map004_allees_5studs.luau — MAP-004 (L-630) : passages des magasins PNJ d'au moins 5 studs pour le grand vigile.
-- Ecrit par l'agent map (sans Studio en ecriture) ; a lancer par l'executant Studio en Edit, sans Play, DEV.
--
-- DEUX MODES (variable MODE ci-dessous) :
--   "mesure"    (par defaut) : ne change RIEN. Ecrit le releve avant (par magasin : meuble A, meuble B, largeur) et le
--               plan des deplacements. A lancer d'abord, a coller dans la tache MAP-004.
--   "appliquer" : sauvegarde chaque magasin touche (ServerStorage/MapBackups/<date>_Allees_<Magasin>, clone sans tags,
--               les tags sont notes dans l'attribut _Tags), puis deplace, puis remesure (releve apres).
--
-- CE QUI BOUGE (jamais un mur, jamais la vitrine, jamais le contrat) :
--   1. Reserve de chaque magasin (12) : Shelf_Reserve, Shelf_Reserve_Top (porte ShelfSlot_10) et Shelf_Reserve_Trim
--      s'ecartent de InnerWall_L/R (le mur du magasin le plus proche) jusqu'a TARGET studs. S'il y a un carton ou un
--      mur de reserve en travers, le rayon s'ecarte jusqu'a CLEAR studs de lui puis se raccourcit du cote du mur
--      (largeur minimale 7 studs). Les ShelfSlot_ sont des enfants des pieces : ils suivent.
--   2. Banque seulement (BANQUE_AUTO) : chaque bloc de mobilier porteur d'un ShelfSlot (Pupitre x2, Chariot,
--      Chariot_Coffre, Table_Lingots, Table_Coffre, Guichet x2, Sellette) et ses pieces voisines (pieds, dessus,
--      lampes, grilles, lingots) est decale d'un seul tenant si une allee de 0,3 a 5 studs le separe d'un mur ou d'un
--      autre meuble ; il s'ecarte de l'obstacle jusqu'a TARGET, a condition de ne pas creer une nouvelle allee etroite
--      de l'autre cote. Casiers, Coffre_*, Colonnes, Potelets, Cordons, murs : fixes.
--   Les magasins de la zone 2 (Map/Zone_2) sont laisses de cote tant que INCLURE_ZONE2 = false (MAP-002 les remplace
--   par la zone pirate ; ses salles Salle_Z2 doivent appliquer la meme regle des 5 studs).
--
-- Aucun script, aucun tag, aucun Highlight cree. Ne touche ni src, ni Lighting, ni les 4 dossiers d'Ironix.

local MODE = "mesure"          -- "mesure" ou "appliquer"
local TARGET = 5.05            -- largeur visee (le seuil est 5,0 : 0,05 de marge pour les arrondis)
local MIN_OK = 4.99            -- en dessous : trop etroit (0,01 de tolerance : des allees deja a 5,00 ne bougent pas)
local FLUSH = 0.3              -- en dessous : meubles colles (pas une allee)
local CLEAR = 0.3              -- jeu garde devant un obstacle quand le rayon de reserve avance
local MIN_SHELF_W = 7          -- largeur minimale d'un rayon de reserve apres raccourcissement
local INCLURE_ZONE2 = false
local BANQUE_AUTO = false      -- decision du Chef (07/12) : la Banque est validee, ses meubles ne bougent pas sans que Clement ait vu le plan ; true = mesure/plan Banque
local DATE = os.date("%Y-%m-%d")

local CS = game:GetService("CollectionService")
local SS = game:GetService("ServerStorage")
local out = {}
local function log(s) out[#out + 1] = s end
local function f2(n) return string.format("%.2f", n) end

---------------------------------------------------------------- outils de boite
local function aabb(p)
	local cf, s = p.CFrame, p.Size
	local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	local c = cf.Position
	return Vector3.new(c.X - hx, c.Y - hy, c.Z - hz), Vector3.new(c.X + hx, c.Y + hy, c.Z + hz)
end
local function union(list)
	local mn, mx
	for _, p in list do
		local a, b = aabb(p)
		mn = mn and Vector3.new(math.min(mn.X, a.X), math.min(mn.Y, a.Y), math.min(mn.Z, a.Z)) or a
		mx = mx and Vector3.new(math.max(mx.X, b.X), math.max(mx.Y, b.Y), math.max(mx.Z, b.Z)) or b
	end
	return mn, mx
end
local function overlap(a0, a1, b0, b1) return math.min(a1, b1) - math.max(a0, b0) end

-- pieces pleines d'un magasin qui peuvent barrer une allee (Interior et Reserve, avec collision, au-dessus du sol)
local function obstacles(store, exclude)
	local list = {}
	for _, root in { store:FindFirstChild("Interior"), store:FindFirstChild("Reserve") } do
		if root then
			for _, d in root:GetDescendants() do
				if d:IsA("BasePart") and d.CanCollide and not (exclude and exclude[d])
					and not d.Name:match("^Potelet") and not d.Name:match("^Cordon") and not d.Name:match("^Lustre")
					and not d.Name:match("^Lampe") then
					local a, b = aabb(d)
					if b.Y > 0.9 and a.Y < 6 and (b.Y - a.Y) > 0.3 then list[#list + 1] = d end
				end
			end
		end
	end
	return list
end

-- distance libre entre une boite et l'obstacle le plus proche dans la direction d (+1 / -1) de l'axe ("X" ou "Z")
local function gapDir(mn, mx, obs, axis, d)
	local other = axis == "X" and "Z" or "X"
	local best, who = math.huge, nil
	for _, o in obs do
		local a, b = aabb(o)
		if overlap(mn.Y, mx.Y, a.Y, b.Y) > 0.3 and overlap(mn[other], mx[other], a[other], b[other]) > 0.3 then
			local g = d > 0 and (a[axis] - mx[axis]) or (mn[axis] - b[axis])
			if g >= -0.001 and g < best then best, who = g, o end
		end
	end
	return best, who
end

---------------------------------------------------------------- sauvegarde
local backed = {}
local function backup(store)
	if backed[store] or MODE ~= "appliquer" then return end
	local MB = SS:FindFirstChild("MapBackups")
	if not MB then MB = Instance.new("Folder") MB.Name = "MapBackups" MB.Parent = SS end
	local c = store:Clone()
	c.Name = DATE .. "_Allees_" .. store.Name
	local function strip(d)
		local tags = CS:GetTags(d)
		if #tags > 0 then
			d:SetAttribute("_Tags", table.concat(tags, ","))
			for _, t in tags do CS:RemoveTag(d, t) end
		end
	end
	strip(c)
	for _, d in c:GetDescendants() do strip(d) end
	c.Parent = MB
	backed[store] = true
	log("  sauvegarde : ServerStorage/MapBackups/" .. c.Name)
end

---------------------------------------------------------------- 1. reserve
local function reserveInfo(store)
	local R, I = store:FindFirstChild("Reserve"), store:FindFirstChild("Interior")
	if not (R and I) then return nil, "Reserve ou Interior absent" end
	local shelf = {}
	for _, n in { "Shelf_Reserve", "Shelf_Reserve_Top", "Shelf_Reserve_Trim" } do
		local p = R:FindFirstChild(n)
		if p and p:IsA("BasePart") then shelf[#shelf + 1] = p end
	end
	if #shelf == 0 then return nil, "Shelf_Reserve absent" end
	local s0, s1 = union(shelf)
	local cx = (s0.X + s1.X) / 2
	local wall, bd
	for _, n in { "InnerWall_L", "InnerWall_R" } do
		local w = I:FindFirstChild(n)
		if w then
			local d = math.abs(w.Position.X - cx)
			if not bd or d < bd then wall, bd = w, d end
		end
	end
	if not wall then return nil, "InnerWall absent" end
	local w0, w1 = aabb(wall)
	local sgn = cx > wall.Position.X and 1 or -1            -- sens qui eloigne le rayon du mur
	local face = sgn == 1 and w1.X or w0.X
	local gap = sgn == 1 and (s0.X - face) or (face - s1.X)
	return { shelf = shelf, wall = wall, sgn = sgn, gap = gap, s0 = s0, s1 = s1, R = R }
end

local function reserveFix(store, info)
	local s0, s1, sgn = info.s0, info.s1, info.sgn
	local excl = {}
	for _, p in info.shelf do excl[p] = true end
	local free = math.huge
	for _, o in obstacles(store, excl) do
		local a, b = aabb(o)
		if overlap(s0.Y, s1.Y, a.Y, b.Y) > 0.05 and overlap(s0.Z, s1.Z, a.Z, b.Z) > 0.05 then
			local d = sgn == 1 and (a.X - s1.X) or (s0.X - b.X)
			if d >= -0.01 then free = math.min(free, d - CLEAR) end
		end
	end
	free = math.max(0, free)
	local deficit = TARGET - info.gap
	local shift = math.min(deficit, free)
	local rem = deficit - shift
	local body = info.R:FindFirstChild("Shelf_Reserve")
	if rem > 0.001 and body and body.Size.X - rem < MIN_SHELF_W then
		return false, "pas assez de place (reste " .. f2(rem) .. " a gagner, rayon deja a " .. f2(body.Size.X) .. ")"
	end
	if MODE ~= "appliquer" then
		return true, "plan : decaler de " .. f2(shift) .. (rem > 0.001 and (", raccourcir de " .. f2(rem)) or "")
	end
	backup(store)
	for _, p in info.shelf do
		if rem > 0.001 and math.abs(p.CFrame.RightVector.X) < 0.99 then return false, "rayon non aligne sur X" end
		local sz = p.Size
		if rem > 0.001 then p.Size = Vector3.new(sz.X - rem, sz.Y, sz.Z) end
		p.CFrame = p.CFrame + Vector3.new(sgn * (shift + rem / 2), 0, 0)
	end
	return true, "decale de " .. f2(shift) .. (rem > 0.001 and (", raccourci de " .. f2(rem)) or "")
end

---------------------------------------------------------------- 2. Banque : blocs de mobilier
local CORE = {
	Pupitre = { "Pupitre", "Lampe" }, Chariot = { "Chariot_Pied", "Chariot_Arceau" }, Chariot_Coffre = { "Chariot_Coffre" },
	Table_Lingots = { "Table_Lingots", "Lingot" }, Table_Coffre = { "Table_Coffre" },
	Guichet = { "Guichet", "Lampe" }, Sellette = { "Sellette" },
}
local INFL = 1.5

local function banqueBlocks(store)
	local M = store:FindFirstChild("Interior") and store.Interior:FindFirstChild("Mobilier")
	if not M then return {} end
	local cores, isCore = {}, {}
	for _, c in M:GetChildren() do
		if c:IsA("BasePart") and CORE[c.Name] and c:FindFirstChildWhichIsA("Attachment") then
			cores[#cores + 1] = c
			isCore[c] = true
		end
	end
	local blocks, claimed = {}, {}
	for _, core in cores do
		local a, b = aabb(core)
		local parts = { core }
		for _, c in M:GetChildren() do
			if c:IsA("BasePart") and not isCore[c] and not claimed[c] then
				for _, pre in CORE[core.Name] do
					if string.sub(c.Name, 1, #pre) == pre then
						local p = c.Position
						if p.X > a.X - INFL and p.X < b.X + INFL and p.Z > a.Z - INFL and p.Z < b.Z + INFL then
							parts[#parts + 1] = c
							claimed[c] = true
							break
						end
					end
				end
			end
		end
		blocks[#blocks + 1] = { core = core, parts = parts }
	end
	return blocks
end

local function banqueScan(store)
	local blocks = banqueBlocks(store)
	local excl = {}
	for _, bl in blocks do for _, p in bl.parts do excl[p] = true end end
	local fixed = obstacles(store, excl)
	local moves = {}
	for _, bl in blocks do
		local own = {}
		for _, p in bl.parts do own[p] = true end
		-- obstacles = pieces fixes + les pieces des autres blocs
		local obs = {}
		for _, o in fixed do obs[#obs + 1] = o end
		for _, other in blocks do
			if other ~= bl then for _, p in other.parts do if p.CanCollide then obs[#obs + 1] = p end end end
		end
		local mn, mx = union(bl.parts)
		local label = bl.core.Name .. "@" .. string.format("(%.1f,%.1f)", bl.core.Position.X, bl.core.Position.Z)
		local total = Vector3.zero
		for pass = 1, 3 do
			local moved = false
			for _, axis in { "X", "Z" } do
				local gp, wp = gapDir(mn, mx, obs, axis, 1)
				local gm, wm = gapDir(mn, mx, obs, axis, -1)
				for _, side in { { 1, gp, wp, gm }, { -1, gm, wm, gp } } do
					local d, g, who, room = side[1], side[2], side[3], side[4]
					if g < MIN_OK and g >= FLUSH then
						local need = TARGET - g
						if room == math.huge or room - need >= MIN_OK then
							local v = Vector3.new(axis == "X" and -d * need or 0, 0, axis == "Z" and -d * need or 0)
							mn, mx = mn + v, mx + v
							total += v
							moved = true
							log(string.format("  %s : allee %s %.2f entre %s et %s -> decale de (%.2f, %.2f)",
								label, axis, g, bl.core.Name, who and who.Name or "?", v.X, v.Z))
							break
						else
							log(string.format("  %s : allee %s %.2f entre %s et %s : PAS DE PLACE de l'autre cote (%.2f)",
								label, axis, g, bl.core.Name, who and who.Name or "?", room))
						end
					end
				end
				if moved then break end
			end
			if not moved then break end
		end
		if total.Magnitude > 0 then moves[#moves + 1] = { bl = bl, v = total, label = label } end
	end
	return moves
end

local function banqueApply(store, moves)
	backup(store)
	for _, m in moves do
		for _, p in m.bl.parts do p.CFrame = p.CFrame + m.v end
		log(string.format("  %s deplace de (%.2f, %.2f), %d pieces", m.label, m.v.X, m.v.Z, #m.bl.parts))
	end
end

-- diagnostic : toutes les allees de 0,3 a 5 studs entre deux familles de pieces (nom avant le premier « _ »)
local function banqueDiag(store)
	local obs = obstacles(store, nil)
	local fam = function(p) return (p.Name:match("^[^_]+")) or p.Name end
	local seen, rows = {}, {}
	for i = 1, #obs do
		local a0, a1 = aabb(obs[i])
		for j = i + 1, #obs do
			if fam(obs[i]) ~= fam(obs[j]) then
				local b0, b1 = aabb(obs[j])
				if overlap(a0.Y, a1.Y, b0.Y, b1.Y) > 0.3 then
					for _, axis in { "X", "Z" } do
						local other = axis == "X" and "Z" or "X"
						if overlap(a0[other], a1[other], b0[other], b1[other]) > 0.3 then
							local g = math.max(b0[axis] - a1[axis], a0[axis] - b1[axis])
							if g >= FLUSH and g < MIN_OK then
								local k = fam(obs[i]) .. "/" .. fam(obs[j]) .. "/" .. axis
								if not seen[k] or g < seen[k][1] then seen[k] = { g, obs[i].Name, obs[j].Name, axis } end
							end
						end
					end
				end
			end
		end
	end
	for _, r in seen do rows[#rows + 1] = r end
	table.sort(rows, function(a, b) return a[1] < b[1] end)
	for i, r in rows do
		if i > 40 then break end
		log(string.format("  diag %s : %s / %s = %.2f", r[4], r[2], r[3], r[1]))
	end
end

---------------------------------------------------------------- boucle principale
local map = workspace:FindFirstChild("Map")
assert(map, "Workspace/Map absent")
local stores = {}
for _, z in map:GetChildren() do
	if z:IsA("Folder") and z.Name:match("^Zone_%d$") then
		for _, s in z:GetChildren() do
			if s:IsA("Model") and s.Name:match("^STORE_") then
				if z.Name ~= "Zone_2" or INCLURE_ZONE2 then stores[#stores + 1] = s
				else log("laisse de cote (MAP-002) : " .. s:GetFullName()) end
			end
		end
	end
end
table.sort(stores, function(a, b) return a:GetFullName() < b:GetFullName() end)

log("MAP-004 mode=" .. MODE .. " date=" .. DATE .. " magasins=" .. #stores)
log("magasin | meuble A | meuble B | avant | apres")
local touched = {}
for _, s in stores do
	local info, err = reserveInfo(s)
	if not info then
		log(s.Name .. " | ERREUR " .. tostring(err))
	else
		local before = info.gap
		local verdict = "ok (deja >= 5)"
		if before < MIN_OK then
			local ok, msg = reserveFix(s, info)
			verdict = msg
			if ok and MODE == "appliquer" then touched[s] = true end
			if not ok then verdict = "ECHEC : " .. msg end
		end
		local after = "-"
		if MODE == "appliquer" then
			local again = reserveInfo(s)
			after = again and f2(again.gap) or "?"
		end
		log(string.format("%s | Shelf_Reserve | %s | %s | %s   (%s)", s.Name, info.wall.Name, f2(before), after, verdict))
	end
end

if BANQUE_AUTO then
	local banque = map:FindFirstChild("Zone_6") and map.Zone_6:FindFirstChild("STORE_Z6_Banque")
	if banque then
		log("Banque, mobilier :")
		local moves = banqueScan(banque)
		if MODE == "appliquer" and #moves > 0 then
			banqueApply(banque, moves)
			touched[banque] = true
		end
		banqueDiag(banque)
	end
end

local n = 0
for _ in touched do n += 1 end
log("magasins touches : " .. n)
local text = table.concat(out, "\n")
print(text)
return text
