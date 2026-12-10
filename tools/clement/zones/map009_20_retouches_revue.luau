--!nocheck
-- MAP-009, script 20 : quatre retouches mineures de la revue DA du 10/12 (zones 2 et 3, dans Workspace/Map/Zone_2 et Zone_3).
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio. Commencer par DRY_RUN = true (ne fait que lister), relire, puis mettre false.
-- Rien n'a tourne dans Studio quand ce fichier a ete ecrit : tout est cherche au lancement (noms, couleurs, tailles) et liste en DRY_RUN.
--
--   A. Affiches de la zone 3 (WISH LIST, TOYS, AIR MAIL, STAMPS) : les disques creme (Etoile_Plaque, Cubes_Plaque, Courrier_Plaque, Timbre_Plaque) sont retires ;
--      le symbole est recule d'une epaisseur de disque (il reste a 0,03 de la bande, rien ne flotte) et les deux exemplaires sont ecartes jusqu'a 1,45 fois leur largeur
--      (sans le disque, les pointes des deux etoiles se touchaient). Une piece du symbole presque de la couleur de la bande passe en creme (cadre de timbre : or terne).
--   B. Dalles blanches pures de la chaussee et des trottoirs de la zone 3 : pieces plates tres claires (canaux >= 0,97) recolorees en bleu-gris A3B4DF / ABBCE4
--      (en alternance). Les marquages (Marque_*, passage, egout, damier...) gardent leur ton mais un #FFFFFF franc devient F4F6FA. La neige (congeres, caps, bancs, berges,
--      traces, flocons, sapin, bonhomme) reste blanche. Les pieces qui touchent la jonction 2/3 (MAP-012c) ne sont pas touchees.
--   C. Butte de sable sous l'ancre de la zone 2 (Ancre_Butte*) : retiree ; l'ancre descend jusqu'a s'enfoncer de 0,30 dans le sable ; 8 grains plats de sable au pied
--      (Sable_Grain_*, materiau Sand, sans tenons). Si le sol sous l'ancre n'est pas trouve ou si la descente depasse 0,9, rien n'est touche.
--   D. Tour de maitre-nageur de la zone 2 : le toit (Tour_Toit) passe de 0,4 a 0,15 d'epaisseur, bas inchange (il reste pose sur les murs), la bande de devant
--      (Tour_ToitBande) de 0,5 a 0,2, calee sur le toit. Le mat et le fanion ne bougent pas.
-- Ne touche NI les navires, NI les magasins (STORE_*, NPCStore), NI la jonction des zones 2 et 3 (MAP-012c), NI les palmiers et le reste du decor.
-- Sauvegarde : ServerStorage/MapBackups/2026-12-10_map009_20 (copie de chaque piece modifiee ou retiree, attribut OrigPath, un dossier par etape A a D).
-- Aucun Script, aucun Highlight, aucun tenon ajoute. Relancable : une etape qui n'a plus rien a faire le dit (A : plus de disque ; B : plus de piece trop claire ;
-- C : plus de butte ; D : toit deja mince).

local DRY_RUN = true

local DEV_PLACE_ID = 131580149465482
local BACKUP_NAME = "2026-12-10_map009_20"
local ATTR = "MAP009_20_RETOUCHES"

local COL_DALLE_A, COL_DALLE_B = "A3B4DF", "ABBCE4"
local COL_MARQUE = "F4F6FA"
local COL_CREAM, COL_GOLD = "F1E9D2", "C39443"
local DUNE = { "D9B867", "E4C47A", "EDD08C" }
local BLANC_MIN = 0.97          -- canaux minimaux d'une dalle jugee « blanche »
local BLANC_PUR = 0.999
local ANCRE_ENFONCE = 0.30
local ANCRE_DESCENTE_MAX = 0.9
local ROOF_NEW_H, BAND_NEW_H = 0.15, 0.2

local CollectionService = game:GetService("CollectionService")
local ServerStorage = game:GetService("ServerStorage")
local ChangeHistoryService = game:GetService("ChangeHistoryService")

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end

if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP009 20] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end

-- ---------------------------------------------------------------- racines
local map = workspace:FindFirstChild("Map")
local z2 = map and map:FindFirstChild("Zone_2")
local z3 = map and map:FindFirstChild("Zone_3")
if not z2 and workspace:FindFirstChild("_PROTO_ZONE2_PIRATE_V6") then z2 = workspace._PROTO_ZONE2_PIRATE_V6; note("[MAP009 20] Map/Zone_2 absente : repli sur _PROTO_ZONE2_PIRATE_V6.") end
if not z3 and workspace:FindFirstChild("_PROTO_ZONE3_NOEL") then z3 = workspace._PROTO_ZONE3_NOEL; note("[MAP009 20] Map/Zone_3 absente : repli sur _PROTO_ZONE3_NOEL.") end
if not (z2 and z3) then
	note("[MAP009 20] ARRET : Zone_2 ou Zone_3 introuvable (ni dans Workspace/Map ni en pilote). Rien n'a ete touche.")
	return fin()
end
note(("[MAP009 20] %s. Zone_2 = %s, Zone_3 = %s."):format(DRY_RUN and "DRY_RUN : rien n'est ecrit" or "ECRITURE", z2:GetFullName(), z3:GetFullName()))

local function isProtected(inst)
	local cur = inst
	while cur and cur ~= workspace do
		local n = cur.Name
		if n:sub(1, 6) == "STORE_" or n:find("Navire") or CollectionService:HasTag(cur, "NPCStore") then return true end
		cur = cur.Parent
	end
	return false
end

-- ---------------------------------------------------------------- sauvegarde et historique
local backup
local function save(inst, step)
	if DRY_RUN then return end
	if not backup then
		local mb = ServerStorage:FindFirstChild("MapBackups")
		if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = ServerStorage end
		local nm, k = BACKUP_NAME, 1
		while mb:FindFirstChild(nm) do k += 1; nm = BACKUP_NAME .. "_" .. k end
		backup = Instance.new("Folder"); backup.Name = nm; backup.Parent = mb
	end
	local sub = backup:FindFirstChild(step)
	if not sub then sub = Instance.new("Folder"); sub.Name = step; sub.Parent = backup end
	local c = inst:Clone()
	if c then c:SetAttribute("OrigPath", inst:GetFullName()); c.Parent = sub end
end
if not DRY_RUN then ChangeHistoryService:SetWaypoint("map009_20 debut") end

-- ---------------------------------------------------------------- aides
local function hex(h) return Color3.fromHex(h) end
local function cdist(a, b) return math.sqrt((a.R - b.R) ^ 2 + (a.G - b.G) ^ 2 + (a.B - b.B) ^ 2) end
local function extAlong(p, dir)
	local c, s = p.CFrame, p.Size
	return (math.abs(dir:Dot(c.RightVector)) * s.X + math.abs(dir:Dot(c.UpVector)) * s.Y + math.abs(dir:Dot(c.LookVector)) * s.Z) / 2
end
local function lowestCorner(p)
	local s = p.Size / 2
	local best
	for _, sx in { -1, 1 } do for _, sy in { -1, 1 } do for _, sz in { -1, 1 } do
		local w = p.CFrame:PointToWorldSpace(Vector3.new(sx * s.X, sy * s.Y, sz * s.Z))
		if not best or w.Y < best.Y then best = w end
	end end end
	return best
end
local function lowestOf(parts)
	local best
	for _, p in parts do
		local w = lowestCorner(p)
		if not best or w.Y < best.Y then best = w end
	end
	return best
end

-- ================================================================ A. affiches de la zone 3
local PLAQUES = { Etoile_Plaque = true, Cubes_Plaque = true, Courrier_Plaque = true, Timbre_Plaque = true }
local function stepA()
	local byFolder, nProt, nPlaq = {}, 0, 0
	local hosts = {}
	for _, d in z3:GetDescendants() do
		if d:IsA("BasePart") then
			if PLAQUES[d.Name] and d.Parent and d.Parent:IsA("Folder") then
				if isProtected(d) then nProt += 1 else
					byFolder[d.Parent] = byFolder[d.Parent] or {}
					table.insert(byFolder[d.Parent], d); nPlaq += 1
				end
			elseif d.Name:match("^Aff_") then
				hosts[d.Name] = hosts[d.Name] or {}
				table.insert(hosts[d.Name], d)
			end
		end
	end
	if nPlaq == 0 then
		note(("A. affiches : aucun disque creme a retirer (deja fait ou introuvable ; %d dans un magasin, non touches)."):format(nProt))
		return
	end
	note(("A. affiches : %d disque(s) creme dans %d dossier(s) de symbole (%d dans un magasin, non touches)."):format(nPlaq, (function() local n = 0 for _ in byFolder do n += 1 end return n end)(), nProt))
	for folder, pls in byFolder do
		local hostName = folder.Name:match("^(.*)_[^_]+$")
		local cands = hostName and hosts[hostName]
		local host, bd = nil, math.huge
		if cands then
			for _, h in cands do
				local dd = (h.Position - pls[1].Position).Magnitude
				if dd < bd then host, bd = h, dd end
			end
		end
		if not host then
			note(("   %s : bande introuvable (%s), laisse tel quel."):format(folder:GetFullName(), tostring(hostName)))
			continue
		end
		local axes = { host.CFrame.RightVector, host.CFrame.UpVector, host.CFrame.LookVector }
		local sizes = { host.Size.X, host.Size.Y, host.Size.Z }
		local ni = 1
		for i = 2, 3 do if sizes[i] < sizes[ni] then ni = i end end
		local ui, bestS = nil, -1
		for i = 1, 3 do
			if i ~= ni and math.abs(axes[i].Y) < 0.3 and sizes[i] > bestS then ui, bestS = i, sizes[i] end
		end
		if not ui then
			note(("   %s : bande non verticale, laisse tel quel."):format(folder:GetFullName()))
			continue
		end
		local u = axes[ui]
		local nOut = axes[ni]
		if (pls[1].Position - host.Position):Dot(nOut) < 0 then nOut = -nOut end
		local thick = math.min(pls[1].Size.X, pls[1].Size.Y, pls[1].Size.Z)
		local hostW = sizes[ui]
		-- copies : chaque piece va au disque le plus proche (le long de la bande)
		local copies = {}
		for _, pq in pls do copies[#copies + 1] = { plaque = pq, c = (pq.Position - host.Position):Dot(u), parts = {}, lo = math.huge, hi = -math.huge } end
		table.sort(copies, function(a, b) return a.c < b.c end)
		for _, p in folder:GetChildren() do
			if p:IsA("BasePart") and not PLAQUES[p.Name] then
				local t = (p.Position - host.Position):Dot(u)
				local best, bdd = copies[1], math.huge
				for _, cp in copies do if math.abs(t - cp.c) < bdd then best, bdd = cp, math.abs(t - cp.c) end end
				table.insert(best.parts, p)
				local e = extAlong(p, u)
				best.lo = math.min(best.lo, t - e); best.hi = math.max(best.hi, t + e)
			end
		end
		local wmax = 0
		for _, cp in copies do if #cp.parts > 0 then wmax = math.max(wmax, cp.hi - cp.lo) end end
		local shifts = {}
		if #copies == 2 and wmax > 0 then
			local tc = 0.725 * wmax
			tc = math.min(tc, hostW / 2 - wmax / 2 - 0.4)
			for i, cp in copies do
				local newc = (i == 1 and -tc or tc)
				local d = newc - cp.c
				-- on n'ecarte que vers l'exterieur
				if (i == 1 and d < 0) or (i == 2 and d > 0) then shifts[i] = d else shifts[i] = 0 end
			end
		else
			shifts[1], shifts[2], shifts[3] = 0, 0, 0
		end
		note(("   %s sur %s (%.1f de large) : disque %.2f d'epaisseur, %d copie(s), largeur d'une copie %.2f, ecart des centres %s ; recul de %.2f."):format(
			folder.Name, host.Name, hostW, thick, #copies, wmax, #copies == 2 and ("%.2f -> %.2f"):format(copies[2].c - copies[1].c, (copies[2].c + (shifts[2] or 0)) - (copies[1].c + (shifts[1] or 0))) or "inchange", thick))
		-- couleur de la bande : pieces du symbole presque de sa couleur
		local close = {}
		for _, cp in copies do
			for _, p in cp.parts do
				if cdist(p.Color, host.Color) < 0.22 then
					local newCol = (p.Name == "Timbre_Cadre") and hex(COL_GOLD) or hex(COL_CREAM)
					if cdist(newCol, host.Color) >= 0.3 then close[#close + 1] = { p, newCol } end
				end
			end
		end
		if #close > 0 then
			local names = {}
			for _, c in close do names[#names + 1] = c[1].Name end
			note(("      pieces presque de la couleur de la bande (#%s) : %s -> creme ou or terne."):format(host.Color:ToHex(), table.concat(names, ", ")))
		end
		if not DRY_RUN then
			for _, cp in copies do
				for _, p in cp.parts do
					save(p, "A_affiches")
					p.CFrame = p.CFrame + u * (shifts[table.find(copies, cp)] or 0) - nOut * thick
				end
			end
			for _, c in close do c[1].Color = c[2] end
			for _, pq in pls do save(pq, "A_affiches"); pq:Destroy() end
		end
	end
end

-- ================================================================ B. dalles blanches de la zone 3
local SNOW = { "congere", "cap", "banc", "berge", "trace", "flocon", "bonhomme", "sapin", "boule", "pas_" }
local MARK = { "marque", "passage", "zebra", "tiret", "egout", "damier", "ligne" }
local function hasAny(name, list)
	local l = name:lower()
	for _, k in list do if l:find(k, 1, true) then return true end end
	return false
end
local function stepB()
	local z3MinX = math.huge
	for _, d in z3:GetDescendants() do
		if d:IsA("BasePart") and not isProtected(d) then z3MinX = math.min(z3MinX, d.Position.X - d.Size.X / 2) end
	end
	local toFix, toMark, skippedJ, watch, snowLeft = {}, {}, 0, {}, 0
	local byName = {}
	for _, d in z3:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 0.95 and not isProtected(d)
			and d.Size.Y <= 1.2 and d.CFrame.UpVector.Y > 0.9 and math.min(d.Size.X, d.Size.Z) >= 0.8
			and d.Position.Y + d.Size.Y / 2 <= 2.0 and math.abs(d.Position.Z) <= 122 then
			local c = d.Color
			local mn = math.min(c.R, c.G, c.B)
			if mn >= 0.93 then
				if hasAny(d.Name, SNOW) then
					snowLeft += 1
				elseif d.Position.X - d.Size.X / 2 < z3MinX + 2 then
					skippedJ += 1
				elseif hasAny(d.Name, MARK) then
					if mn >= BLANC_PUR then table.insert(toMark, d) end
				elseif mn >= BLANC_MIN then
					table.insert(toFix, d)
					local key = d.Name:gsub("%d+", "#")
					byName[key] = (byName[key] or 0) + 1
				else
					watch[#watch + 1] = d.Name
				end
			end
		end
	end
	local list = {}
	for k, v in byName do list[#list + 1] = ("%s x%d"):format(k, v) end
	table.sort(list)
	note(("B. dalles : %d piece(s) plate(s) blanche(s) a recolorer en %s/%s%s ; %d marquage(s) #FFFFFF franc -> %s ; laissees : %d piece(s) de neige, %d a la jonction 2/3 (x < %.1f), %d entre 0,93 et 0,97 (a surveiller)."):format(
		#toFix, COL_DALLE_A, COL_DALLE_B, #list > 0 and (" (" .. table.concat(list, ", ", 1, math.min(12, #list)) .. ")") or "", #toMark, COL_MARQUE, snowLeft, skippedJ, z3MinX + 2, #watch))
	if #toFix == 0 and #toMark == 0 then
		note("   rien a recolorer. Si Clement voit encore des dalles blanches, lire le nom et la couleur de la piece en Studio et l'ajouter ici.")
	end
	for i, d in toFix do
		if i <= 8 then note(("   ex. %s  #%s  x %.0f z %.0f  taille %.1f x %.2f x %.1f"):format(d:GetFullName(), d.Color:ToHex(), d.Position.X, d.Position.Z, d.Size.X, d.Size.Y, d.Size.Z)) end
	end
	if not DRY_RUN then
		for _, d in toFix do
			save(d, "B_dalles")
			local par = (math.floor(d.Position.X / 10) + math.floor(d.Position.Z / 10)) % 2
			d.Color = hex(par == 0 and COL_DALLE_A or COL_DALLE_B)
		end
		for _, d in toMark do save(d, "B_dalles"); d.Color = hex(COL_MARQUE) end
	end
end

-- ================================================================ C. butte de sable sous l'ancre (zone 2)
local function stepC()
	local butte = {}
	for _, d in z2:GetDescendants() do
		if d:IsA("BasePart") and d.Name:sub(1, 11) == "Ancre_Butte" and not isProtected(d) then butte[#butte + 1] = d end
	end
	if #butte == 0 then note("C. ancre : plus de butte (deja fait ou introuvable)."); return end
	local groups = {}
	for _, b in butte do
		groups[b.Parent] = groups[b.Parent] or {}
		table.insert(groups[b.Parent], b)
	end
	for parent, bs in groups do
		local cen = Vector3.zero
		for _, b in bs do cen += b.Position end
		cen /= #bs
		local anc = {}
		for _, p in parent:GetChildren() do
			if p:IsA("BasePart") and p.Name:sub(1, 6) == "Ancre_" and p.Name:sub(1, 11) ~= "Ancre_Butte" then
				local dx, dz = p.Position.X - cen.X, p.Position.Z - cen.Z
				if math.sqrt(dx * dx + dz * dz) < 7 then anc[#anc + 1] = p end
			end
		end
		if #anc == 0 then
			note(("C. ancre : %d piece(s) de butte dans %s mais aucune piece Ancre_* a moins de 7 : rien touche."):format(#bs, parent:GetFullName()))
			continue
		end
		-- sol sous l'ancre
		local excl = {}
		for _, b in bs do excl[#excl + 1] = b end
		for _, p in anc do excl[#excl + 1] = p end
		for _, ch in z2:GetChildren() do if ch.Name:match("^Decor_Plage") then excl[#excl + 1] = ch end end
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		rp.FilterDescendantsInstances = excl
		local lowC = lowestCorner(anc[1])
		local lowAll = lowestOf(anc)
		local hit = workspace:Raycast(Vector3.new(lowAll.X, lowAll.Y + 30, lowAll.Z), Vector3.new(0, -80, 0), rp)
		local groundY
		if hit and hit.Position.Y > -1 and hit.Position.Y < 1.5 then groundY = hit.Position.Y end
		if not groundY then
			note(("C. ancre (%s) : sol introuvable sous l'ancre (rayon : %s), rien touche."):format(parent:GetFullName(), hit and ("y " .. hit.Position.Y) or "aucun"))
			continue
		end
		local target = groundY - ANCRE_ENFONCE
		local delta = (lowAll.Y <= target + 0.02) and 0 or (target - lowAll.Y)
		note(("C. ancre (%s) : %d piece(s) d'ancre, %d de butte (retiree) ; sol y %.2f, point le plus bas y %.2f -> descente %.2f (enfoncee de %.2f)."):format(parent:GetFullName(), #anc, #bs, groundY, lowAll.Y, -delta, ANCRE_ENFONCE))
		if -delta > ANCRE_DESCENTE_MAX then
			note("   ARRET de cette etape : descente trop grande, rien touche (a regarder en Studio).")
			continue
		end
		-- grains de sable autour du point le plus bas
		local rng = Random.new(2012)
		local op = OverlapParams.new()
		op.FilterType = Enum.RaycastFilterType.Exclude
		op.FilterDescendantsInstances = excl
		local grains = {}
		for i = 1, 8 do
			local a = (i - 1) / 8 * math.pi * 2 + rng:NextNumber(-0.25, 0.25)
			local r = 0.7 + rng:NextNumber() * 1.1
			local sx, sy, sz = 0.5 + rng:NextNumber() * 0.6, 0.12 + rng:NextNumber() * 0.08, 0.4 + rng:NextNumber() * 0.5
			local pos = Vector3.new(lowAll.X + math.cos(a) * r, groundY + sy / 2, lowAll.Z + math.sin(a) * r)
			local cf = CFrame.new(pos) * CFrame.Angles(0, rng:NextNumber() * math.pi, 0)
			local probe = CFrame.new(pos.X, groundY + 0.25, pos.Z) * (cf - cf.Position)
			local blocked = #workspace:GetPartBoundsInBox(probe, Vector3.new(sx, 0.2, sz), op) > 0
			if not blocked then grains[#grains + 1] = { cf = cf, size = Vector3.new(sx, sy, sz), col = DUNE[(i - 1) % 3 + 1] } end
		end
		note(("   %d grain(s) de sable prevus sur 8 (les autres sont bloques par un objet)."):format(#grains))
		if #grains < 3 then note("   ARRET de cette etape : moins de 3 grains possibles, rien touche."); continue end
		if not DRY_RUN then
			for _, b in bs do save(b, "C_ancre"); b:Destroy() end
			if delta ~= 0 then
				for _, p in anc do save(p, "C_ancre"); p.CFrame = p.CFrame + Vector3.new(0, delta, 0) end
			end
			for i, g in grains do
				local s = Instance.new("Part")
				s.Name = ("Sable_Grain_%02d"):format(i)
				s.Anchored = true; s.CanCollide = false; s.CanTouch = false; s.CanQuery = false; s.CastShadow = false
				s.TopSurface = Enum.SurfaceType.Smooth; s.BottomSurface = Enum.SurfaceType.Smooth
				s.Material = Enum.Material.Sand
				s.Color = hex(g.col)
				s.Size = g.size
				s.CFrame = g.cf
				s.Parent = parent
			end
		end
	end
end

-- ================================================================ D. toit de la tour de maitre-nageur (zone 2)
local function stepD()
	local n, found = 0, 0
	for _, roof in z2:GetDescendants() do
		if roof:IsA("BasePart") and roof.Name == "Tour_Toit" and not isProtected(roof) then
			found += 1
			local band = roof.Parent and roof.Parent:FindFirstChild("Tour_ToitBande")
			if roof.CFrame.UpVector.Y < 0.9 then
				note(("D. tour : %s n'est pas a plat, laisse tel quel."):format(roof:GetFullName()))
			elseif roof.Size.Y <= ROOF_NEW_H + 0.01 then
				note(("D. tour : %s est deja mince (%.2f)."):format(roof:GetFullName(), roof.Size.Y))
			else
				local oldH, oldCF = roof.Size.Y, roof.CFrame
				note(("D. tour : %s epaisseur %.2f -> %.2f (bas inchange)%s."):format(roof:GetFullName(), oldH, ROOF_NEW_H, band and (" ; bande " .. ("%.2f -> %.2f"):format(band.Size.Y, BAND_NEW_H)) or " ; bande introuvable"))
				if not DRY_RUN then
					save(roof, "D_tour")
					if band then
						save(band, "D_tour")
						local rel = oldCF:ToObjectSpace(band.CFrame)
						local newRel = CFrame.new(rel.X, -oldH / 2 - 0.02 + BAND_NEW_H / 2, rel.Z) * (rel - rel.Position)
						band.Size = Vector3.new(band.Size.X, BAND_NEW_H, band.Size.Z)
						band.CFrame = oldCF * newRel
					end
					roof.Size = Vector3.new(roof.Size.X, ROOF_NEW_H, roof.Size.Z)
					roof.CFrame = oldCF * CFrame.new(0, -(oldH - ROOF_NEW_H) / 2, 0)
				end
				n += 1
			end
		end
	end
	if found == 0 then note("D. tour : aucune piece Tour_Toit trouvee dans la zone 2 (renommee ?).") end
end

-- ================================================================ lancement
for _, st in { { "A", stepA }, { "B", stepB }, { "C", stepC }, { "D", stepD } } do
	local ok, err = pcall(st[2])
	if not ok then note(("[MAP009 20] ERREUR a l'etape %s : %s (les etapes deja faites restent ; relancer apres correction)."):format(st[1], tostring(err))) end
end

-- ---------------------------------------------------------------- controles
local nScript, nHl = 0, 0
for _, root in { z2, z3 } do
	for _, d in root:GetDescendants() do
		if d:IsA("LuaSourceContainer") then nScript += 1 end
		if d:IsA("Highlight") then nHl += 1 end
	end
end
local nPur = 0
for _, d in z3:GetDescendants() do
	if d:IsA("BasePart") and d.Transparency < 0.95 and not isProtected(d) and d.Size.Y <= 1.2 and d.CFrame.UpVector.Y > 0.9
		and math.abs(d.Position.Z) <= 122 and d.Position.Y + d.Size.Y / 2 <= 2.0 and not hasAny(d.Name, SNOW) then
		local c = d.Color
		if math.min(c.R, c.G, c.B) >= BLANC_PUR then nPur += 1 end
	end
end
note(("controles : Script %d, Highlight %d (0 attendu) ; pieces plates a #FFFFFF franc sur chaussee et trottoirs de la zone 3 (hors neige) : %d (0 attendu apres ecriture)."):format(nScript, nHl, nPur))
if DRY_RUN then
	note("DRY_RUN : relire les lignes A a D, puis passer DRY_RUN a false et relancer. Apres : map009_00_controles.luau (rayons, z-fighting), captures, save_place, ligne du journal de Studio.")
else
	z2:SetAttribute(ATTR, BACKUP_NAME); z3:SetAttribute(ATTR, BACKUP_NAME)
	ChangeHistoryService:SetWaypoint("map009_20 fin")
	note(("sauvegarde : ServerStorage/MapBackups/%s."):format(backup and backup.Name or "(rien a sauvegarder)"))
end
return fin()
