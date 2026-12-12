--!nocheck
-- MAP-033 : TRANSLATION DE LA SUITE (option B, 12/12). A lancer APRES map033_z1, z2 (quand le nouveau navire est pose), z3, z4, z5, z6, dans le DEV, Edit sans Play.
-- Ce que fait le script : chaque zone k >= 2 glisse d'un bloc pour rester collee a la fin de la zone d'avant, avec les longueurs REELLEMENT obtenues
-- (attribut Map033_Z<n> pose par chaque script de zone ; une zone sans attribut garde sa longueur d'origine).
--   * Map/Zone_k (toutes les pieces, modeles par PivotTo) : decalage D_k = (nouveau ZoneGate_k) - (ZoneGate_k d'origine) ; fins de map et temoins comprises
--     (Collision_Fin, NextZoneWall, TruckSpawn_Repere, FortuneVaultSpawn_Repere, WitnessPaths, Trajets, Rondes_Nuit, NightPatrol_*) ;
--   * Greybox/Corridor/Zone_k : ZoneGate_k a son nouveau x (attributs et tag conserves) ; NightPatrol_Zk_A au quart et _B aux trois quarts de la zone neuve ;
--   * Map/LimitesInvisibles : les 20 murs, bouts remappes (lineaire dans chaque zone) ; Map/Bounds_Invisible NON touche : relancer tools/clement/map/bounds_invisible.luau
--     (il mesure les bords au lancement) ; murs_invisibles.luau a ses pas EN DUR (210, 251, 591, 1448, 2468) : ne pas le relancer sans les recalculer ;
--   * Map/Entry/NightWall, NightWallSlot, Map/Hub : ne bougent pas (x < ZoneGate_1) ; le script le verifie.
-- Rejouable : le decalage deja applique est noté sur chaque zone (Map033_Shift) et sur chaque ZoneGate (Map033_OrigX) ; on peut relancer apres la zone 2.
-- DRY_RUN = true par defaut. Garde DEV. Sauvegardes : ServerStorage/MapBackups/2026-12-12_MAP033_suite_avant_<Zone_k> (tags retires du clone).
local DRY_RUN = true
local DEV_PLACE_ID = 131580149465482
local DATE = "2026-12-12"
local ZONE_K_MAX = 6
local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f2(x) return string.format("%.2f", x) end
if game.PlaceId ~= DEV_PLACE_ID then note("[MAP033 suite] ARRET : ce n'est pas le DEV, rien touche."); return fin() end
if game:GetService("RunService"):IsRunning() then note("[MAP033 suite] ARRET : Play en cours."); return fin() end
local CS = game:GetService("ChangeHistoryService")
local SSv = game:GetService("ServerStorage")
local Tags = game:GetService("CollectionService")
local mapF = workspace:FindFirstChild("Map")
local corr = workspace:FindFirstChild("Greybox") and workspace.Greybox:FindFirstChild("Corridor")
if not mapF or not corr then note("ARRET : Map ou Greybox/Corridor absent."); return fin() end
note(("[MAP033 suite] translation des zones suivantes : %s"):format(DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRITURE"))

local function boundsOf(p)
	local c, s = p.CFrame, p.Size
	local r, u, l = c.RightVector, c.UpVector, c.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	return c.Position.X - hx, c.Position.X + hx
end
local function gateModel(k)
	local z = corr:FindFirstChild("Zone_" .. k)
	return z and z:FindFirstChild("ZoneGate_" .. k)
end
-- 1. portes d'origine (premier passage : x actuel ; ensuite : attribut Map033_OrigX)
local orig, gm = {}, {}
for k = 1, ZONE_K_MAX do
	local g = gateModel(k)
	if not g then note(("ARRET : ZoneGate_%d absent."):format(k)); return fin() end
	gm[k] = g
	orig[k] = g:GetAttribute("Map033_OrigX") or g:GetPivot().Position.X
end
-- fin d'origine de la zone 6
local z6 = mapF:FindFirstChild("Zone_6")
local endOrig = z6 and z6:GetAttribute("Map033_B1old")
if not endOrig then
	local cf = z6 and z6:FindFirstChild("Collision_Fin", true)
	if cf then local _, x1 = boundsOf(cf); endOrig = x1 end
end
if not endOrig then note("ARRET : fin de la zone 6 (Collision_Fin) introuvable."); return fin() end
orig[ZONE_K_MAX + 1] = endOrig
local Lold, Lnew, newG = {}, {}, {}
for k = 1, ZONE_K_MAX do
	Lold[k] = orig[k + 1] - orig[k]
	local zf = mapF:FindFirstChild("Zone_" .. k)
	local a = zf and tonumber(zf:GetAttribute("Map033_Z" .. k))
	Lnew[k] = a or Lold[k]
	note(("   zone %d : longueur d'origine %s, nouvelle %s %s"):format(k, f2(Lold[k]), f2(Lnew[k]), a and "(script de zone passe)" or "(PAS ENCORE RACCOURCIE : garde sa longueur)"))
end
newG[1] = orig[1]
for k = 1, ZONE_K_MAX do newG[k + 1] = newG[k] + Lnew[k] end
local D = {}
for k = 1, ZONE_K_MAX + 1 do D[k] = newG[k] - orig[k] end
local line = {}
for k = 1, ZONE_K_MAX + 1 do line[#line + 1] = ("%s%s -> %s"):format(k <= ZONE_K_MAX and ("ZoneGate_" .. k .. " ") or "fin ", f2(orig[k]), f2(newG[k])) end
note("1. portes : " .. table.concat(line, " ; "))
local total = 0
for k = 1, ZONE_K_MAX do total += Lnew[k] end
note(("   couloir : %s studs de zones (avant %s)."):format(f2(total), f2(orig[ZONE_K_MAX + 1] - orig[1])))
-- NightWall : doit rester en arriere de la zone 1
local nw = mapF:FindFirstChild("Entry") and mapF.Entry:FindFirstChild("NightWall")
if nw then
	local px = nw:GetPivot().Position.X
	note(("   NightWall x %s (ZoneGate_1 x %s) : %s"):format(f2(px), f2(orig[1]), px < orig[1] and "reste en place (cote hub)" or "A REGARDER A LA MAIN : il est dans la zone 1"))
end

-- 2. decalage des zones
local function shiftTree(inst, dx)
	local v = Vector3.new(dx, 0, 0)
	if inst:IsA("BasePart") then inst.CFrame = inst.CFrame + v
	elseif inst:IsA("Model") then inst:PivotTo(inst:GetPivot() + v)
	else for _, c in inst:GetChildren() do shiftTree(c, dx) end end
end
local plan = {}
for k = 2, ZONE_K_MAX do
	local zf = mapF:FindFirstChild("Zone_" .. k)
	if zf then
		local applied = zf:GetAttribute("Map033_Shift") or 0
		local dx = D[k] - applied
		plan[k] = { zf = zf, dx = dx }
		note(("2. Map/Zone_%d : decalage voulu %+.2f, deja applique %+.2f -> a appliquer %+.2f (%d pieces)"):format(k, D[k], applied, dx, #zf:GetDescendants()))
	end
end
-- 3. murs
local lim = mapF:FindFirstChild("LimitesInvisibles")
local function newX(x)
	for k = 1, ZONE_K_MAX do
		if x < orig[k + 1] or k == ZONE_K_MAX then
			if x < orig[1] then return x end
			if x > orig[ZONE_K_MAX + 1] then return x + D[ZONE_K_MAX + 1] end
			return newG[k] + (x - orig[k]) * Lnew[k] / Lold[k]
		end
	end
	return x
end
if lim then
	note(("3. Map/LimitesInvisibles : %d murs, bouts remappes (lineaire dans chaque zone)."):format(#lim:GetChildren()))
else
	note("3. Map/LimitesInvisibles absent : rien a faire.")
end
if DRY_RUN then
	for k = 2, ZONE_K_MAX do
		if gm[k] then note(("   ZoneGate_%d : x %s -> %s"):format(k, f2(gm[k]:GetPivot().Position.X), f2(newG[k]))) end
	end
	note("[MAP033 suite] DRY_RUN termine : rien n'a ete ecrit.")
	return fin()
end

CS:SetWaypoint("MAP033 suite avant")
local MB = SSv:FindFirstChild("MapBackups") or Instance.new("Folder")
MB.Name = "MapBackups"; MB.Parent = SSv
for k, pl in plan do
	if math.abs(pl.dx) > 0.0005 then
		local bk = pl.zf:Clone()
		bk.Name = ("%s_MAP033_suite_avant_Zone_%d"):format(DATE, k)
		local function untag(d) local t = Tags:GetTags(d); if #t > 0 then d:SetAttribute("Map033_Tags", table.concat(t, ",")); for _, tg in t do Tags:RemoveTag(d, tg) end end end
		untag(bk)
		for _, d in bk:GetDescendants() do untag(d) end
		bk.Parent = MB
		shiftTree(pl.zf, pl.dx)
		pl.zf:SetAttribute("Map033_Shift", D[k])
		note(("   Map/Zone_%d decalee de %+.2f (sauvegarde MapBackups/%s)."):format(k, pl.dx, bk.Name))
	end
end
for k = 2, ZONE_K_MAX do
	local g = gm[k]
	if g:GetAttribute("Map033_OrigX") == nil then g:SetAttribute("Map033_OrigX", orig[k]) end
	local dx = newG[k] - g:GetPivot().Position.X
	if math.abs(dx) > 0.0005 then g:PivotTo(g:GetPivot() + Vector3.new(dx, 0, 0)) end
end
for k = 2, ZONE_K_MAX do
	local z = corr:FindFirstChild("Zone_" .. k)
	if z then
		for _, ab in { "A", "B" } do
			local p = z:FindFirstChild(("NightPatrol_Z%d_%s"):format(k, ab))
			if p and p:IsA("BasePart") then
				local nx = newG[k] + (newG[k + 1] - newG[k]) * (ab == "A" and 0.25 or 0.75)
				if p:GetAttribute("Map033_OrigX") == nil then p:SetAttribute("Map033_OrigX", p.Position.X) end
				p.CFrame = p.CFrame + Vector3.new(nx - p.Position.X, 0, 0)
				note(("   NightPatrol_Z%d_%s -> x %s"):format(k, ab, f2(nx)))
			end
		end
	end
end
if lim then
	for _, w in lim:GetChildren() do
		if w:IsA("BasePart") then
			local ocf, osz = w:GetAttribute("Map033_OrigCF"), w:GetAttribute("Map033_OrigSize")
			if not ocf then w:SetAttribute("Map033_OrigCF", w.CFrame); w:SetAttribute("Map033_OrigSize", w.Size); ocf, osz = w.CFrame, w.Size end
			local x0, x1 = ocf.Position.X - osz.X / 2, ocf.Position.X + osz.X / 2   -- murs aligns sur x
			local n0, n1 = newX(x0), newX(x1)
			if osz.X < 12 then
				local d = newX(ocf.Position.X) - ocf.Position.X
				w.Size = osz; w.CFrame = ocf + Vector3.new(d, 0, 0)
			else
				w.Size = Vector3.new(n1 - n0, osz.Y, osz.Z)
				w.CFrame = ocf + Vector3.new((n0 + n1) / 2 - ocf.Position.X, 0, 0)
			end
		end
	end
end
CS:SetWaypoint("MAP033 suite apres")

-- 4. controles apres : vitrines au milieu, trous de sol aux jonctions
local okAll = true
for _, m in Tags:GetTagged("NPCStore") do
	local k = m:GetAttribute("Zone")
	local w = m:FindFirstChild("Window")
	if k and k <= ZONE_K_MAX and w and w:IsA("BasePart") then
		local mid = (newG[k] + newG[k + 1]) / 2
		local good = math.abs(w.Position.X - mid) <= 0.5 or not mapF:FindFirstChild("Zone_" .. k):GetAttribute("Map033_Z" .. k)
		if not good then okAll = false end
		note(("[C] %s (zone %d) : vitre x %s, milieu de zone %s, ecart %+.2f %s"):format(m.Name, k, f2(w.Position.X), f2(mid), mid - w.Position.X, good and "ok" or "HORS TOLERANCE"))
	end
end
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
local misses = 0
for k = 2, ZONE_K_MAX do
	for _, dxo in { -6, -2, 2, 6 } do
		for _, z in { -90, -30, 0, 30, 90 } do
			local r = workspace:Raycast(Vector3.new(newG[k] + dxo, 40, z), Vector3.new(0, -80, 0), rp)
			if not r then misses += 1; note(("[C] pas de sol sous x %s z %d (jonction de la zone %d)"):format(f2(newG[k] + dxo), z, k)); okAll = false end
		end
	end
end
note(("[C] jonctions de zones : %d echantillons sans sol."):format(misses))
note(("[MAP033 suite] ECRITURE faite : %s. Puis : relancer tools/clement/map/bounds_invisible.luau (DRY_RUN puis ecriture), save_place, journal de Studio."):format(okAll and "controles OK" or "CONTROLES A REVOIR"))
return fin()
