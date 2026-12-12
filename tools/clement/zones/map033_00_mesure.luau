--!nocheck
-- MAP-033 : MESURE EN LECTURE SEULE (12/12). Aucune ecriture, aucun Play. A lancer en Edit dans le DEV avant les scripts map033_z*.
-- Sortie : bornes reelles de chaque zone (ZoneGate), magasins (vitrines, bloc, milieu), enfants de chaque dossier de zone (etendue x, nombre de pieces),
-- reperes (ZoneGate, NightWall, NextZoneWall, Collision_Fin, TruckSpawn, FortuneVaultSpawn, NightPatrol, WitnessPaths, Trajets), pieces qui chevauchent une
-- porte de zone, murs invisibles, bande de Terrain eventuelle.
local DEV_PLACE_ID = 131580149465482
local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f1(x) return string.format("%.1f", x) end
if game.PlaceId ~= DEV_PLACE_ID then note("[MESURE] ARRET : ce n'est pas le DEV."); return fin() end
local Tags = game:GetService("CollectionService")
local mapF = workspace:FindFirstChild("Map")
if not mapF then note("ARRET : Map absent."); return fin() end
local function bx(p)
	local c, s = p.CFrame, p.Size
	local r, u, l = c.RightVector, c.UpVector, c.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	return c.Position.X - hx, c.Position.X + hx, c.Position.Z - hz, c.Position.Z + hz
end
local function span(inst)
	local a, b, n = math.huge, -math.huge, 0
	local function one(p) local x0, x1 = bx(p); a = math.min(a, x0); b = math.max(b, x1); n += 1 end
	if inst:IsA("BasePart") then one(inst) end
	for _, d in inst:GetDescendants() do if d:IsA("BasePart") then one(d) end end
	return a, b, n
end
local gate = {}
for k = 1, 6 do
	local g
	for _, t in Tags:GetTagged("ZoneGate") do if t:GetAttribute("Zone") == k then g = t end end
	if g then gate[k] = g:IsA("Model") and g:GetPivot().Position.X or g.Position.X end
end
local cf = mapF:FindFirstChild("Zone_6") and mapF.Zone_6:FindFirstChild("Collision_Fin", true)
gate[7] = cf and select(2, bx(cf)) or nil
note("1. ZoneGate : " .. (function() local t = {} for k = 1, 7 do t[#t + 1] = ("%s %s"):format(k <= 6 and ("Z" .. k) or "fin", gate[k] and f1(gate[k]) or "?") end return table.concat(t, " ; ") end)())
for k = 1, 6 do
	if gate[k] and gate[k + 1] then
		local L = gate[k + 1] - gate[k]
		local zf = mapF:FindFirstChild("Zone_" .. k)
		note(("== Zone %d : x %s a %s, longueur %s, milieu %s"):format(k, f1(gate[k]), f1(gate[k + 1]), f1(L), f1((gate[k] + gate[k + 1]) / 2)))
		if zf then
			local a, b, n = span(zf)
			note(("   dossier Map/Zone_%d : %d pieces, x %s a %s (%s avant la porte, %s apres la fin)"):format(k, n, f1(a), f1(b), f1(gate[k] - a), f1(b - gate[k + 1])))
			for _, c in zf:GetChildren() do
				if c:IsA("BasePart") or c:IsA("Model") or c:IsA("Folder") then
					local x0, x1, cnt = span(c)
					if cnt > 0 then note(("      %-34s %-6s %5d pieces x %8s a %8s"):format(c.Name, c.ClassName, cnt, f1(x0), f1(x1))) end
				end
			end
			-- magasins
			for _, m in Tags:GetTagged("NPCStore") do
				if m:IsDescendantOf(zf) then
					local w = m:FindFirstChild("Window")
					local x0, x1 = span(m)
					if w and w:IsA("BasePart") then
						note(("   magasin %s : vitre x %s (%s x %s), z %s, salle x %s a %s ; ecart au milieu %+.2f"):format(m.Name, f1(w.Position.X), f1(w.Size.X), f1(w.Size.Y), f1(w.Position.Z), f1(x0), f1(x1), (gate[k] + gate[k + 1]) / 2 - w.Position.X))
					end
				end
			end
			-- pieces qui chevauchent une porte (a cheval entre deux zones)
			local cross = {}
			for _, d in zf:GetDescendants() do
				if d:IsA("BasePart") then
					local x0, x1 = bx(d)
					for j = 1, 7 do
						if gate[j] and x0 < gate[j] - 0.5 and x1 > gate[j] + 0.5 and (x1 - x0) < 400 then cross[#cross + 1] = ("%s (x %s a %s, porte %d)"):format(d:GetFullName():gsub("^Workspace%.Map%.", ""), f1(x0), f1(x1), j) end
					end
				end
			end
			note(("   pieces a cheval sur une porte de zone : %d%s"):format(#cross, #cross > 0 and (" ex. " .. cross[1]) or ""))
		end
	end
end
-- reperes
local function listTag(tag, label)
	local t = {}
	for _, i in Tags:GetTagged(tag) do
		if i:IsDescendantOf(workspace) then t[#t + 1] = ("%s x %s"):format(i.Name, f1(i:IsA("Model") and i:GetPivot().Position.X or i.Position.X)) end
	end
	table.sort(t)
	note(("2. %s (%d) : %s"):format(label, #t, table.concat(t, " ; ")))
end
listTag("TruckSpawn", "TruckSpawn")
listTag("FortuneVaultSpawn", "FortuneVaultSpawn")
listTag("NightWall", "NightWall (tag)")
do
	local t = {}
	for _, i in Tags:GetTagged("NightPatrol") do if i:IsA("BasePart") then t[#t + 1] = ("%s %s"):format(i.Name, f1(i.Position.X)) end end
	table.sort(t)
	note(("   NightPatrol (%d) : %s"):format(#t, table.concat(t, " ; ")))
end
for _, nm in { "NextZoneWall", "Collision_Fin" } do
	local p = mapF:FindFirstChild(nm, true)
	if p and p:IsA("BasePart") then local x0, x1 = bx(p); note(("   %s : x %s a %s"):format(nm, f1(x0), f1(x1))) end
end
local nw = mapF:FindFirstChild("Entry") and mapF.Entry:FindFirstChild("NightWall")
if nw then note(("   Map/Entry/NightWall : pivot x %s (avant ZoneGate_1 %s)"):format(f1(nw:GetPivot().Position.X), f1(gate[1] or 0))) end
for k = 1, 6 do
	local zf = mapF:FindFirstChild("Zone_" .. k)
	if zf then
		for _, nm in { "WitnessPaths", "Trajets", "Witnesses", "Figurants", "Rondes_Nuit" } do
			local f = zf:FindFirstChild(nm)
			if f then local x0, x1, n = span(f); note(("   Zone_%d/%s : %d pieces, x %s a %s"):format(k, nm, n, f1(x0), f1(x1))) end
		end
	end
end
-- murs
for _, nm in { "LimitesInvisibles", "Bounds_Invisible" } do
	local f = mapF:FindFirstChild(nm)
	if f then local x0, x1, n = span(f); note(("3. Map/%s : %d murs, x %s a %s"):format(nm, n, f1(x0), f1(x1))) end
end
-- Terrain : coupe grossiere a 4 studs sur une bande z -16..16, y -8..8, par tranches de 400 studs
do
	local T = workspace.Terrain
	local solid = 0
	local ok, err = pcall(function()
		for x = (gate[1] or 0), (gate[7] or 2500), 400 do
			local reg = Region3.new(Vector3.new(x, -8, -16), Vector3.new(math.min(x + 400, (gate[7] or 2500)), 8, 16)):ExpandToGrid(4)
			local mats = T:ReadVoxels(reg, 4)
			for i = 1, mats.Size.X do for j = 1, mats.Size.Y do for k = 1, mats.Size.Z do
				if mats[i][j][k] ~= Enum.Material.Air then solid += 1 end
			end end end
		end
	end)
	note(("4. Terrain : %s"):format(ok and (solid == 0 and "vide dans la bande du couloir (z -16..16) : rien a decaler" or (solid .. " voxels non vides dans la bande : A REGARDER (le Terrain ne se decale pas par ces scripts)")) or ("lecture impossible : " .. tostring(err))))
end
note("[MESURE] fin : rien n'a ete ecrit.")
return fin()
