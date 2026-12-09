--!nocheck
-- MAP-009, script 14 : poser au sol les objets enfonces (ou qui flottent) du decor de la plage et des figurants (09/12, retour de Clement :
-- « Je crois que des elements sont dans le sol »).
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, apres le script 13 ; puis map009_00_controles.luau, save_place.
-- PERIMETRE : Decor_Plage, Decor_Plage_V2, Decor_Plage_V3 (zone 2), Figurants des zones 2 et 3. Un « objet » = un Model, ou un dossier qui porte
--   des Parts directement (une grappe, un repere, un palmier, la ligne de bouees...). Les symboles d'enseigne (Z3_Symboles) sont fixes en facade : pas mesures au sol.
-- MESURE : bas de l'objet = point le plus bas de ses pieces visibles (boite orientee, Transparency < 0,99). Sol = rayon vers le bas depuis le dessus de l'emprise,
--   au droit de la piece la plus basse, le decor du perimetre exclu ; seul un « sol » compte (piece plate large : epaisseur <= 5 (le sable fait 4), cote >= 6, dessus < 1,5).
-- CORRIGE : objet enfonce de plus de 0,15 (sol - bas > 0,15) ou qui flotte de plus de 0,15 : translation verticale de tout l'objet (PivotTo, orientation inchangee)
--   pour que son bas repose sur la surface (ecart final < 0,02).
-- NE TOUCHE PAS : Sol_Mouille et Sol_Rides (plaques faites pour etre au ras du sol), les objets dans la bande d'eau (bouees de lagune : sol = Fond_Bassin, dessous de -1),
--   tout ce dont le decalage depasse 4 studs (suspect : liste, jamais deplace), le decor ancien des zones 1 a 3 (liste dans le compte rendu du Chef, pas corrige).
-- Sauvegarde : ServerStorage/MapBackups/2026-12-09_MAP009_poser_au_sol (copie de chaque objet deplace, avant). Second passage refuse (attribut MAP009_POSER_AU_SOL
--   sur le pilote de la zone 2). Aucun script, aucun Highlight, rien ecrit hors du decor du perimetre. DRY_RUN = true : mesure seulement, rien n'est ecrit.
local DEV_PLACE_ID = 131580149465482
local P2, P3 = "_PROTO_ZONE2_PIRATE_V6", "_PROTO_ZONE3_NOEL"
local ATTR = "MAP009_POSER_AU_SOL"
local BACKUP = "2026-12-09_MAP009_poser_au_sol"
local TOL = 0.15
local MAX_SHIFT = 4
local DRY_RUN = false

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP009 14] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local z2, z3 = workspace:FindFirstChild(P2), workspace:FindFirstChild(P3)
if not (z2 and z3 and z2:FindFirstChild("Sol_Z2") and z2:FindFirstChild("Figurants") and z3:FindFirstChild("Figurants")) then
	note("[MAP009 14] ARRET : pilotes des zones 2 et 3 incomplets. Rien n'a ete touche.")
	return fin()
end
if z2:GetAttribute(ATTR) then
	note("[MAP009 14] deja fait (attribut " .. ATTR .. ") : rien a faire.")
	return fin()
end
local roots = {}
for _, n in ipairs({ "Decor_Plage", "Decor_Plage_V2", "Decor_Plage_V3" }) do
	local f = z2:FindFirstChild(n)
	if f then roots[#roots + 1] = f end
end
roots[#roots + 1] = z2.Figurants
roots[#roots + 1] = z3.Figurants

local exclude = {}
for _, r in ipairs(roots) do exclude[#exclude + 1] = r end
if z3:FindFirstChild("Z3_Symboles") then exclude[#exclude + 1] = z3.Z3_Symboles end
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.FilterDescendantsInstances = exclude

-- ---------------------------------------------------------------- aides
local function vext(p)
	local s, cf = p.Size, p.CFrame
	local hy = (math.abs(cf.RightVector.Y) * s.X + math.abs(cf.UpVector.Y) * s.Y + math.abs(cf.LookVector.Y) * s.Z) / 2
	return p.Position.Y - hy, p.Position.Y + hy
end
local function isGround(i)
	return i.Size.Y <= 5 and math.max(i.Size.X, i.Size.Z) >= 6
end
local function leaves(root, acc)
	for _, c in root:GetChildren() do
		if c.Name == "Sol_Mouille" or c.Name == "Sol_Rides" then continue end
		if c:IsA("Model") then
			acc[#acc + 1] = c
		elseif c:IsA("Folder") then
			local has = false
			for _, d in c:GetChildren() do if d:IsA("BasePart") then has = true break end end
			if has then acc[#acc + 1] = c end
			leaves(c, acc)
		end
	end
end
local function measure(obj)
	local minB, maxT, low
	minB, maxT = math.huge, -math.huge
	local n = 0
	for _, d in obj:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 0.99 then
			n += 1
			local b, t = vext(d)
			if b < minB then minB, low = b, d end
			if t > maxT then maxT = t end
		end
	end
	if n == 0 then return nil end
	return { bottom = minB, top = maxT, low = low, n = n }
end
local function groundAt(x, z, top, bottom)
	local y = top + 1
	for _ = 1, 10 do
		local r = workspace:Raycast(Vector3.new(x, y, z), Vector3.new(0, -(y + 30), 0), rp)
		if not r then return nil end
		if isGround(r.Instance) and r.Position.Y < 1.5 and r.Position.Y <= bottom + 3 then return r end
		y = r.Position.Y - 0.01
	end
	return nil
end
local function relPath(o)
	return (o:GetFullName():gsub("^Workspace%.", ""):gsub("^_PROTO_", ""))
end

-- ---------------------------------------------------------------- liste et mesure
local list = {}
for _, r in ipairs(roots) do
	if r.Name == "Figurants" then
		for _, m in r:GetChildren() do if m:IsA("Model") then list[#list + 1] = m end end
	else
		leaves(r, list)
	end
end
local function measureAll()
	local rows = {}
	for _, o in ipairs(list) do
		local m = measure(o)
		if m then
			local g = groundAt(m.low.Position.X, m.low.Position.Z, m.top, m.bottom)
			local row = { o = o, m = m, g = g }
			if not g then
				row.cat = "SANS_SOL"
			else
				row.surf = g.Position.Y
				row.d = row.surf - m.bottom
				if g.Instance.Name:match("^Fond_Bassin") or row.surf < -1 then row.cat = "EAU"
				elseif math.abs(row.d) > MAX_SHIFT then row.cat = "SUSPECT"
				elseif row.d > TOL then row.cat = "ENFONCE"
				elseif row.d < -TOL then row.cat = "FLOTTE"
				else row.cat = "OK" end
			end
			rows[#rows + 1] = row
		end
	end
	return rows
end
local function maxDepth(rows)
	local mx = 0
	for _, r in ipairs(rows) do
		if r.d and r.cat ~= "EAU" and r.d > mx then mx = r.d end
	end
	return mx
end
local function count(rows)
	local c = {}
	for _, r in ipairs(rows) do c[r.cat] = (c[r.cat] or 0) + 1 end
	return c
end

local before = measureAll()
local cb = count(before)
local depthBefore = maxDepth(before)
note(("[MAP009 14] %d objets mesures : %d OK, %d enfonces, %d flottent, %d dans l'eau (non touches), %d suspects, %d sans sol."):format(
	#before, cb.OK or 0, cb.ENFONCE or 0, cb.FLOTTE or 0, cb.EAU or 0, cb.SUSPECT or 0, cb.SANS_SOL or 0))
note(("[MAP009 14] enfoncement le plus grand avant : %.3f stud."):format(depthBefore))
for _, r in ipairs(before) do
	if r.cat == "EAU" then
		note(("  eau (non touche) : %s, bas %.2f, fond %.2f"):format(relPath(r.o), r.m.bottom, r.surf))
	elseif r.cat == "SUSPECT" or r.cat == "SANS_SOL" then
		note(("  %s : %s (decalage %s)"):format(r.cat, relPath(r.o), r.d and string.format("%.2f", r.d) or "?"))
	end
end

local todo = {}
for _, r in ipairs(before) do
	if r.cat == "ENFONCE" or r.cat == "FLOTTE" then todo[#todo + 1] = r end
end
table.sort(todo, function(a, b) return math.abs(a.d) > math.abs(b.d) end)
for i, r in ipairs(todo) do
	if i <= 15 then
		note(("  %s : %s, d = %.2f, taille %s"):format(r.cat, relPath(r.o), r.d, r.o:IsA("Model") and string.format("%.1f x %.1f x %.1f", r.o:GetExtentsSize().X, r.o:GetExtentsSize().Y, r.o:GetExtentsSize().Z) or (r.m.n .. " pieces")))
	end
end

if DRY_RUN then
	note("[MAP009 14] DRY_RUN : rien n'a ete ecrit.")
	return fin()
end

-- ---------------------------------------------------------------- correction
local fixed = 0
if #todo > 0 then
	local CS = game:GetService("ChangeHistoryService")
	CS:SetWaypoint("map009_14 debut")
	local SS = game:GetService("ServerStorage")
	local mb = SS:FindFirstChild("MapBackups")
	if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
	local bk = mb:FindFirstChild(BACKUP)
	if not bk then bk = Instance.new("Folder"); bk.Name = BACKUP; bk.Parent = mb end
	local okAll = true
	for _, r in ipairs(todo) do
		local c = r.o:Clone()
		c.Name = (relPath(r.o):gsub("%.", "__"))
		c:SetAttribute("MAP009_original_path", r.o:GetFullName())
		c.Parent = bk
	end
	for _, r in ipairs(todo) do
		local o, d = r.o, r.d
		if o:IsA("Model") then
			o:PivotTo(o:GetPivot() + Vector3.new(0, d, 0))
		else
			for _, p in o:GetDescendants() do
				if p:IsA("BasePart") then p:PivotTo(p:GetPivot() + Vector3.new(0, d, 0)) end
			end
		end
		fixed += 1
	end
	note(("[MAP009 14] sauvegarde : MapBackups/%s (%d objets copies)."):format(BACKUP, #todo))
	CS:SetWaypoint("map009_14 fin")
end
z2:SetAttribute(ATTR, true)

local after = measureAll()
local ca = count(after)
note(("[MAP009 14] %d objets corriges (%d enfonces + %d flottaient)."):format(fixed, cb.ENFONCE or 0, cb.FLOTTE or 0))
note(("[MAP009 14] enfoncement le plus grand : avant %.3f, apres %.3f stud ; apres : %d OK, %d enfonces, %d flottent."):format(
	depthBefore, maxDepth(after), ca.OK or 0, ca.ENFONCE or 0, ca.FLOTTE or 0))
-- controles : rien d'ajoute, aucun script, aucun Highlight dans les dossiers touches
local bad = 0
for _, r in ipairs(roots) do
	for _, d in r:GetDescendants() do
		if d:IsA("LuaSourceContainer") or d:IsA("Highlight") then bad += 1 end
	end
end
note(("[MAP009 14] controle : %d script ou Highlight dans le perimetre (attendu 0)."):format(bad))
note("[MAP009 14] a faire ensuite : map009_00_controles.luau, save_place, ligne du journal.")
return fin()
