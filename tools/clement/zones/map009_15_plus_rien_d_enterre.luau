--!nocheck
-- MAP-009, script 15 : plus rien qui se lise comme « enterre » dans la rue de la zone 2 (09/12, retour de Clement : « des elements dans le sol »).
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, apres le script 14 ; puis map009_00_controles.luau, save_place.
-- Cause trouvee a la relecture des captures v4 : pas des objets sous le sol (script 14 : 0), mais des objets TROP BAS qui se lisent comme a moitie enterres.
-- CE QU'IL FAIT (Decor_Plage, Decor_Plage_V2, Decor_Plage_V3 du pilote _PROTO_ZONE2_PIRATE_V6 seulement) :
--   * PALMIERS COURTS (moins de 7 studs de haut) : un palmier = les pieces Palmier_* d'un dossier, de Palmier_Tronc1 au Tronc1 suivant.
--       - si le dossier a un autre grand element (cabine, tour, parasol, rochers, volley...) : le palmier court est retire ;
--       - sinon (palmiers = seul grand element de la grappe) : mise a l'echelle uniforme (positions et tailles) autour du pied du tronc, jusqu'a 12, 11 puis 10 de haut
--         (10 s'il est seul), pieds au sol. Verifie : voie de course |z| < 20 libre, trajets z = +-30 et +-69 (+-3) libres, couloir des vitres (x 2805 +- 62) libre,
--         rien au-dela de |z| 90,5, pas d'autre grand volume traverse. Si ca ne passe pas : on baisse la cible jusqu'a 8, puis le palmier est retire.
--   * BARQUES : une grappe a barque (Barque_*, moins de 2 studs de haut, posee sur son monticule) est retiree ; si elle ne contient que des petits objets en plus
--     (cordage, caisses, ancre...) toute la grappe part, sinon seules les pieces Barque_* partent. Epave basse retournee (Reperes/*Epave*, planches rouges et blanches
--     inclinees, 4,1 de haut) : retiree aussi (c'est la « barque rayee » de la capture 06). Les mats echoues (*Mat*) et les grands volumes verticaux restent.
--   * CHATEAUX DE SABLE (Chateau_* ou dossier *chateau*) : tous retires.
-- GARDE (jamais touche) : palmiers de 7 et plus (V3), cabines, tour, parasols, volley, rochers, mats, Ligne_Bouees_*, bouees de lagune, Sol_Mouille, Sol_Rides, navires, figurants.
-- Sauvegarde : ServerStorage/MapBackups/2026-12-09_MAP009_plus_rien_d_enterre (copie de chaque objet retire, et des grappes dont on agrandit un palmier, avant,
-- rangees dans le meme chemin que l'original). Second passage refuse (attribut MAP009_PLUS_RIEN_ENTERRE sur le pilote). Aucun script, aucun Highlight.
-- DRY_RUN = true : mesure et affiche seulement, n'ecrit rien.
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE2_PIRATE_V6"
local ATTR = "MAP009_PLUS_RIEN_ENTERRE"
local BACKUP = "2026-12-09_MAP009_plus_rien_d_enterre"
local DRY_RUN = false

local PALM_SHORT = 7
local TARGETS = { 12, 11, 10 }
local MIN_TARGET = 8
local BARQUE_MAX_H = 2.0
local LANE_Z = 20
local PATHS = { 30, 69 }
local PATH_HALF = 3
local GLASS_X, GLASS_HALF = 2805, 62
local MAX_ABS_Z = 90.5
local SMALL = { Palmier = true, Herbe = true, Dune = true, Serviette = true, Coquillage = true, Etoile = true, Seau = true, Seaux = true, Pelle = true,
	Ballon = true, Cordage = true, Caisse = true, Ancre = true, Barque = true, Chateau = true, Crabe = true, Bouee = true, Transat = true }

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end

if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP009 15] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local pilote = workspace:FindFirstChild(PILOTE)
if not (pilote and pilote:FindFirstChild("Sol_Z2")) then
	note("[MAP009 15] ARRET : pilote de la zone 2 incomplet. Rien n'a ete touche.")
	return fin()
end
if pilote:GetAttribute(ATTR) then
	note("[MAP009 15] deja fait (attribut " .. ATTR .. ") : rien a faire.")
	return fin()
end
local roots = {}
for _, n in ipairs({ "Decor_Plage", "Decor_Plage_V2", "Decor_Plage_V3" }) do
	local f = pilote:FindFirstChild(n)
	if f then roots[#roots + 1] = f end
end
if #roots == 0 then
	note("[MAP009 15] ARRET : aucun dossier Decor_Plage*. Rien n'a ete touche.")
	return fin()
end

local function countParts(r)
	local n = 0
	for _, d in r:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
	return n
end
local before = countParts(pilote)
local beforeRoots = {}
for _, r in ipairs(roots) do beforeRoots[r.Name] = countParts(r) end

-- ---------------------------------------------------------------- aides
local function halfExt(cf, s)
	return Vector3.new(
		(math.abs(cf.RightVector.X) * s.X + math.abs(cf.UpVector.X) * s.Y + math.abs(cf.LookVector.X) * s.Z) / 2,
		(math.abs(cf.RightVector.Y) * s.X + math.abs(cf.UpVector.Y) * s.Y + math.abs(cf.LookVector.Y) * s.Z) / 2,
		(math.abs(cf.RightVector.Z) * s.X + math.abs(cf.UpVector.Z) * s.Y + math.abs(cf.LookVector.Z) * s.Z) / 2)
end
local function aabbOf(cf, s)
	local h = halfExt(cf, s)
	return cf.Position - h, cf.Position + h
end
local function family(name)
	return name:match("^(%a+)")
end
local function leafFolders(root, acc)
	local has = false
	for _, c in root:GetChildren() do if c:IsA("BasePart") then has = true break end end
	if has then acc[#acc + 1] = root end
	for _, c in root:GetChildren() do
		if c:IsA("Folder") or c:IsA("Model") then leafFolders(c, acc) end
	end
end
local folders = {}
for _, r in ipairs(roots) do leafFolders(r, folders) end

local mb = game:GetService("ServerStorage"):FindFirstChild("MapBackups")
local bk
local function backupCopy(inst)
	if DRY_RUN then return end
	if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = game:GetService("ServerStorage") end
	if not bk then bk = Instance.new("Folder"); bk.Name = BACKUP; bk.Parent = mb end
	-- chemin relatif au pilote
	local chain = {}
	local cur = inst
	while cur and cur ~= pilote do table.insert(chain, 1, cur); cur = cur.Parent end
	local parent = bk
	for i = 1, #chain - 1 do
		local f = parent:FindFirstChild(chain[i].Name)
		if not f then f = Instance.new("Folder"); f.Name = chain[i].Name; f.Parent = parent end
		parent = f
	end
	local c = inst:Clone()
	c.Parent = parent
end

-- ---------------------------------------------------------------- 1. ce qui ne bouge pas : pieces hautes (autres grands volumes)
local palmParts = {} -- [part] = true, pour exclure les palmiers du test de croisement
local function isTall(p) return p:IsA("BasePart") and p.Transparency < 0.99 and (p.Position.Y + halfExt(p.CFrame, p.Size).Y) > 1.5 end

-- ---------------------------------------------------------------- 2. palmiers
local palmReport = {}
local removedObjs, scaledObjs = {}, {}
local function groupPalms(folder)
	local palms, cur = {}, nil
	for _, c in folder:GetChildren() do
		if c:IsA("BasePart") and c.Name:match("^Palmier_") then
			if c.Name == "Palmier_Tronc1" or not cur then cur = {}; palms[#palms + 1] = cur end
			cur[#cur + 1] = c
		end
	end
	return palms
end
local function palmBox(parts)
	local mn, mx = Vector3.new(1e9, 1e9, 1e9), Vector3.new(-1e9, -1e9, -1e9)
	for _, p in ipairs(parts) do
		local a, b = aabbOf(p.CFrame, p.Size)
		mn = Vector3.new(math.min(mn.X, a.X), math.min(mn.Y, a.Y), math.min(mn.Z, a.Z))
		mx = Vector3.new(math.max(mx.X, b.X), math.max(mx.Y, b.Y), math.max(mx.Z, b.Z))
	end
	return mn, mx
end
-- boite d'un palmier apres mise a l'echelle f autour de pv (X, Z), y a 0
local function scaledBox(parts, f, pv)
	local mn, mx = Vector3.new(1e9, 1e9, 1e9), Vector3.new(-1e9, -1e9, -1e9)
	local boxes = {}
	for _, p in ipairs(parts) do
		local rel = p.Position - Vector3.new(pv.X, 0, pv.Z)
		local np = Vector3.new(pv.X, 0, pv.Z) + rel * f
		local cf = CFrame.new(np) * (p.CFrame - p.Position)
		local a, b = aabbOf(cf, p.Size * f)
		boxes[#boxes + 1] = { a, b }
		mn = Vector3.new(math.min(mn.X, a.X), math.min(mn.Y, a.Y), math.min(mn.Z, a.Z))
		mx = Vector3.new(math.max(mx.X, b.X), math.max(mx.Y, b.Y), math.max(mx.Z, b.Z))
	end
	return mn, mx, boxes
end
local function overlap(a1, b1, a2, b2)
	return a1.X < b2.X - 0.05 and b1.X > a2.X + 0.05 and a1.Y < b2.Y - 0.05 and b1.Y > a2.Y + 0.05 and a1.Z < b2.Z - 0.05 and b1.Z > a2.Z + 0.05
end
local rpDown = RaycastParams.new()
rpDown.FilterType = Enum.RaycastFilterType.Exclude
rpDown.FilterDescendantsInstances = roots

-- verifie une cible ; retourne ok, raison
local function checkPalm(folder, parts, f, pv)
	local mn, mx, boxes = scaledBox(parts, f, pv)
	if mn.Y < -0.05 then return false, ("bas a %.2f"):format(mn.Y) end
	if mn.Z < LANE_Z and mx.Z > -LANE_Z then return false, "voie de course" end
	for _, pz in ipairs(PATHS) do
		for _, s in ipairs({ 1, -1 }) do
			local lo, hi = s * pz - PATH_HALF, s * pz + PATH_HALF
			if lo > hi then lo, hi = hi, lo end
			-- seule la partie qui touche le sol ou depasse 0,3 compte : le trajet se joue au sol, le feuillage est a plus de 3 studs ;
			-- on exige donc que le pied (tronc) et la boite entiere restent hors de la bande
			if mn.Z < hi and mx.Z > lo then return false, ("trajet z %d"):format(s * pz) end
		end
	end
	if mx.X > GLASS_X - GLASS_HALF and mn.X < GLASS_X + GLASS_HALF then return false, "couloir des vitres" end
	if math.max(math.abs(mn.Z), math.abs(mx.Z)) > MAX_ABS_Z then return false, "au-dela de |z| 90,5" end
	local hit = workspace:Raycast(Vector3.new(pv.X, 40, pv.Z), Vector3.new(0, -80, 0), rpDown)
	if not hit or math.abs(hit.Position.Y) > 0.15 then
		return false, ("sol sous le pied a %s"):format(hit and ("%.2f"):format(hit.Position.Y) or "rien")
	end
	-- croisement avec les autres grands volumes (hors palmiers de la meme grappe)
	local mine = {}
	for _, p in ipairs(parts) do mine[p] = true end
	for _, other in ipairs(folders) do
		for _, o in ipairs(other:GetChildren()) do
			if o:IsA("BasePart") and not mine[o] and not (other == folder and o.Name:match("^Palmier_")) and isTall(o) then
				local a2, b2 = aabbOf(o.CFrame, o.Size)
				if a2.X < mx.X and b2.X > mn.X and a2.Z < mx.Z and b2.Z > mn.Z then
					for _, bx in ipairs(boxes) do
						if overlap(bx[1], bx[2], a2, b2) then
							return false, ("croise %s/%s"):format(other.Name, o.Name)
						end
					end
				end
			end
		end
	end
	return true, ""
end

local plan = {} -- { folder, parts, pv, f, T, kind = "scale"|"remove", why }
for _, folder in ipairs(folders) do
	local palms = groupPalms(folder)
	if #palms > 0 then
		-- grand element autre que palmier ?
		local bigOther = nil
		for _, c in folder:GetChildren() do
			if c:IsA("BasePart") then
				local fam = family(c.Name)
				if fam and not SMALL[fam] then bigOther = fam break end
			end
		end
		local shorts = {}
		for _, parts in ipairs(palms) do
			local mn, mx = palmBox(parts)
			local h = mx.Y - math.max(mn.Y, 0)
			if h < PALM_SHORT then shorts[#shorts + 1] = { parts = parts, h = h, top = mx.Y, mn = mn, mx = mx } end
		end
		table.sort(shorts, function(a, b) return a.h > b.h end)
		for i, s in ipairs(shorts) do
			local base = s.parts[1] -- Palmier_Tronc1
			local pv = base.Position
			local entry = { folder = folder, parts = s.parts, pv = pv, h = s.h }
			if bigOther then
				entry.kind, entry.why = "remove", "autre grand element dans la grappe (" .. bigOther .. ")"
			else
				local want = (#shorts == 1) and TARGETS[3] or (TARGETS[i] or TARGETS[3])
				local T, done = want, false
				while T >= MIN_TARGET do
					local f = T / s.h
					local ok, why = checkPalm(folder, s.parts, f, pv)
					if ok then entry.kind, entry.f, entry.T = "scale", f, T; done = true break end
					entry.why = why
					T -= 0.5
				end
				if not done then entry.kind = "remove" entry.why = "ne passe pas a " .. MIN_TARGET .. " : " .. tostring(entry.why) end
			end
			plan[#plan + 1] = entry
		end
	end
end

-- ---------------------------------------------------------------- 3. barques, epave, chateaux
local removeFolders = {} -- dossiers entiers a retirer { inst, why }
local removeParts = {} -- { folder, {parts}, why }
local function barqueGroup(folder)
	local parts = {}
	for _, c in folder:GetChildren() do
		if c:IsA("BasePart") and c.Name:match("^Barque_") then parts[#parts + 1] = c end
	end
	return parts
end
local seenRemoved = {}
local function addFolder(inst, why) if not seenRemoved[inst] then seenRemoved[inst] = true; removeFolders[#removeFolders + 1] = { inst = inst, why = why } end end
for _, folder in ipairs(folders) do
	local bq = barqueGroup(folder)
	if #bq > 0 then
		local mn, mx = palmBox(bq)
		local h = mx.Y - math.max(mn.Y, 0)
		if h < BARQUE_MAX_H then
			local onlySmall = true
			for _, c in folder:GetChildren() do
				if c:IsA("BasePart") then
					local fam = family(c.Name)
					if fam and not SMALL[fam] then onlySmall = false break end
				end
			end
			if onlySmall and not folder.Name:find("Palmiers") then
				addFolder(folder, ("grappe a barque (%.1f de haut) sans grand element, avec ses petits objets"):format(h))
			else
				removeParts[#removeParts + 1] = { folder = folder, parts = bq, why = ("barque %.1f de haut"):format(h) }
			end
		else
			note(("   barque gardee dans %s : %.1f de haut"):format(folder.Name, h))
		end
	end
	if folder.Name:lower():find("chateau") then
		addFolder(folder, "chateau de sable (dossier)")
	else
		local ch = {}
		for _, c in folder:GetChildren() do
			if c:IsA("BasePart") and c.Name:match("^Chateau_") then ch[#ch + 1] = c end
		end
		if #ch > 0 then
			local onlyCh = true
			for _, c in folder:GetChildren() do
				if c:IsA("BasePart") and not c.Name:match("^Chateau_") then onlyCh = false break end
			end
			if onlyCh then addFolder(folder, "grappe qui n'est qu'un chateau de sable")
			else removeParts[#removeParts + 1] = { folder = folder, parts = ch, why = "chateau de sable" } end
		end
	end
	if folder.Name:lower():find("epave") then
		local mn, mx = palmBox((function() local t = {} for _, c in folder:GetChildren() do if c:IsA("BasePart") then t[#t + 1] = c end end return t end)())
		addFolder(folder, ("epave basse retournee, %.1f de haut, planches rouges et blanches inclinees (barque rayee de la capture 06)"):format(mx.Y - math.max(mn.Y, 0)))
	end
end

-- ---------------------------------------------------------------- compte rendu du plan
note("[MAP009 15] plan (" .. (DRY_RUN and "DRY_RUN" or "ecriture") .. ")")
note(("   zone 2 AVANT : %d pieces (Decor_Plage %d, V2 %d, V3 %d)"):format(before, beforeRoots["Decor_Plage"] or 0, beforeRoots["Decor_Plage_V2"] or 0, beforeRoots["Decor_Plage_V3"] or 0))
for _, e in ipairs(plan) do
	local p = e.folder:GetFullName():gsub("^.-" .. PILOTE .. "%.", "")
	if e.kind == "scale" then
		note(("   palmier %s (x %.0f, z %.0f) : %.1f -> %.1f de haut (facteur %.2f)"):format(p, e.pv.X, e.pv.Z, e.h, e.T, e.f))
	else
		note(("   palmier %s (x %.0f, z %.0f, %.1f de haut) : RETIRE (%s)"):format(p, e.pv.X, e.pv.Z, e.h, e.why))
	end
end
for _, r in ipairs(removeFolders) do
	note(("   RETIRE dossier %s : %s"):format((r.inst:GetFullName():gsub("^.-" .. PILOTE .. "%.", "")), r.why))
end
for _, r in ipairs(removeParts) do
	note(("   RETIRE %d piece(s) de %s : %s"):format(#r.parts, r.folder.Name, r.why))
end
if DRY_RUN then return fin() end

-- ---------------------------------------------------------------- ecriture
-- sauvegardes d'abord (copies avant toute modification)
local savedFolders = {}
local function saveOnce(inst) if not savedFolders[inst] then savedFolders[inst] = true; backupCopy(inst) end end
for _, r in ipairs(removeFolders) do saveOnce(r.inst) end
for _, r in ipairs(removeParts) do saveOnce(r.folder) end
for _, e in ipairs(plan) do saveOnce(e.folder) end
if not (bk and #bk:GetDescendants() > 0) then
	note("[MAP009 15] ARRET : sauvegarde vide, rien n'a ete modifie.")
	return fin()
end

local nScaled, nRemovedPalms, nRemovedPieces = 0, 0, 0
for _, e in ipairs(plan) do
	if e.kind == "scale" then
		local pv = e.pv
		local f = e.f
		for _, p in ipairs(e.parts) do
			local rel = p.Position - Vector3.new(pv.X, 0, pv.Z)
			local np = Vector3.new(pv.X, 0, pv.Z) + rel * f
			p.Size = p.Size * f
			p.CFrame = CFrame.new(np) * (p.CFrame - p.Position)
		end
		nScaled += 1
	else
		for _, p in ipairs(e.parts) do if p.Parent then p:Destroy(); nRemovedPieces += 1 end end
		nRemovedPalms += 1
	end
end
for _, r in ipairs(removeParts) do
	for _, p in ipairs(r.parts) do if p.Parent then p:Destroy(); nRemovedPieces += 1 end end
end
for _, r in ipairs(removeFolders) do
	if r.inst.Parent then
		nRemovedPieces += countParts(r.inst)
		r.inst:Destroy()
	end
end
-- dossiers vides
local function cleanEmpty(inst)
	for _, c in inst:GetChildren() do
		if c:IsA("Folder") then
			cleanEmpty(c)
			if #c:GetChildren() == 0 then c:Destroy() end
		end
	end
end
for _, r in ipairs(roots) do cleanEmpty(r) end

-- ---------------------------------------------------------------- controles
local after = countParts(pilote)
local nScript, nHl, below = 0, 0, 0
for _, r in ipairs(roots) do
	for _, d in r:GetDescendants() do
		if d:IsA("LuaSourceContainer") then nScript += 1 end
		if d:IsA("Highlight") then nHl += 1 end
	end
end
for _, e in ipairs(plan) do
	if e.kind == "scale" then
		local mn, mx = palmBox(e.parts)
		if mn.Y < -0.05 or mn.Y > 0.15 then below += 1 end
		note(("   controle palmier x %.0f z %.0f : haut %.1f, bas %.2f, boite x %.0f a %.0f, z %.0f a %.0f"):format(e.pv.X, e.pv.Z, mx.Y - mn.Y, mn.Y, mn.X, mx.X, mn.Z, mx.Z))
	end
end
pilote:SetAttribute(ATTR, true)
local afterRoots = {}
for _, r in ipairs(roots) do afterRoots[r.Name] = countParts(r) end
note(("[MAP009 15] palmiers agrandis : %d ; palmiers retires : %d ; pieces retirees (palmiers, barques, epave, chateaux) : %d"):format(nScaled, nRemovedPalms, nRemovedPieces))
note(("   zone 2 APRES : %d pieces (Decor_Plage %d, V2 %d, V3 %d) ; avant %d"):format(after, afterRoots["Decor_Plage"] or 0, afterRoots["Decor_Plage_V2"] or 0, afterRoots["Decor_Plage_V3"] or 0, before))
note(("   controles : %d script, %d Highlight, %d palmier(s) agrandi(s) dont le bas n'est pas au sol"):format(nScript, nHl, below))
note(("   sauvegarde : ServerStorage/MapBackups/%s (%d objets)"):format(BACKUP, #bk:GetDescendants()))
return fin()
