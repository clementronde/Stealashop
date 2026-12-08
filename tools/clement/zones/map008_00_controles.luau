--!nocheck
-- MAP-008, script 00 : mesures et controles des trois pilotes (map-zones, 08/12). A lancer en Edit dans le DEV, SANS Play, par l'executant Studio.
-- A lancer DEUX fois : AVANT les scripts 01 a 03 (il prend alors la photo des magasins et des navires), puis APRES (il la compare).
-- Lecture seule sur les pilotes. Seule ecriture : des attributs "MAP008_snap_*" sur ServerStorage/MapBackups (la photo avant). Aucun Script, aucun Highlight.
-- Mesures et controles :
--   1. longueur des trois zones (cibles 160 / 370 / 410, a 1 pres) et jonctions des sols (trou ou recouvrement <= 0,1) ;
--   2. magasins et navires inchanges (meme nombre de descendants, memes dimensions) ;
--   3. contrat des quatre magasins (Window, WindowFractured, Shutter, Door, Bounds, SignPart, ShelfSlot_01..10, GuardSpawn) ;
--   4. rien devant les vitres : 12 studs libres et au moins 300 rayons de la rue vers chaque vitre, 0 arrete ;
--   5. z-fighting des dessus plats (meme hauteur, couleurs differentes, surfaces qui se recouvrent) ;
--   6. budget de pieces, scripts, Highlight.
local DEV_PLACE_ID = 131580149465482
local Z1, Z2, Z3 = "_PROTO_ZONE1_LONG", "_PROTO_ZONE2_PIRATE_V6", "_PROTO_ZONE3_NOEL"
local FORCE_SNAPSHOT = false     -- true : refait la photo "avant" meme si elle existe
local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP008 00] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d)."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local p1, p2, p3 = workspace:FindFirstChild(Z1), workspace:FindFirstChild(Z2), workspace:FindFirstChild(Z3)
if not (p1 and p2 and p3) then
	note("[MAP008 00] ARRET : un des trois pilotes manque (" .. tostring(p1 ~= nil) .. ", " .. tostring(p2 ~= nil) .. ", " .. tostring(p3 ~= nil) .. ").")
	return fin()
end
local SS = game:GetService("ServerStorage")
local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end

local function aabb(p)
	local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = p.CFrame:GetComponents()
	local s = p.Size
	local hx = (math.abs(r00) * s.X + math.abs(r01) * s.Y + math.abs(r02) * s.Z) / 2
	local hy = (math.abs(r10) * s.X + math.abs(r11) * s.Y + math.abs(r12) * s.Z) / 2
	local hz = (math.abs(r20) * s.X + math.abs(r21) * s.Y + math.abs(r22) * s.Z) / 2
	return x - hx, x + hx, y - hy, y + hy, z - hz, z + hz
end
local function partsOf(inst)
	local t = {}
	if inst:IsA("BasePart") then t[1] = inst end
	for _, d in inst:GetDescendants() do if d:IsA("BasePart") then t[#t + 1] = d end end
	return t
end
local function extent(inst)
	local xa, xb, ya, yb, za, zb = math.huge, -math.huge, math.huge, -math.huge, math.huge, -math.huge
	local n = 0
	for _, p in partsOf(inst) do
		local a, b, c, d, e, f = aabb(p)
		if a < xa then xa = a end
		if b > xb then xb = b end
		if c < ya then ya = c end
		if d > yb then yb = d end
		if e < za then za = e end
		if f > zb then zb = f end
		n += 1
	end
	if n == 0 then return nil end
	return { xa = xa, xb = xb, ya = ya, yb = yb, za = za, zb = zb, n = n }
end
local function span(root, names)
	local xa, xb = math.huge, -math.huge
	for _, n in names do
		local f = root:FindFirstChild(n)
		if f then
			local e = extent(f)
			if e then xa = math.min(xa, e.xa); xb = math.max(xb, e.xb) end
		end
	end
	return xa, xb
end
local function verdict(ok) return ok and "OK" or "A REVOIR" end

-- ---------------------------------------------------------------- 1. longueurs et jonctions
local a1, b1 = span(p1, { "Street_Zone1", "Sol_Greybox", "Decor_Allonge", "Neighborhood_Ground" })
local n2 = p2.Navires
local a2, b2 = span(p2, { "Navires" })
local s2a, s2b = span(p2, { "Sol_Z2" })
local a3, b3 = span(p3, { "Sol", "Z3_Rue", "Z3_Facades", "Z3_Toits", "Z3_Decor" })
local s3a, s3b = span(p3, { "Sol" })
local s1a, s1b = span(p1, { "Sol_Greybox" })
note("[MAP008 00] LONGUEURS (etendue des pieces selon la methode du Chef)")
note(("   zone 1 : x %.1f a %.1f = %.1f (cible 160) %s"):format(a1, b1, b1 - a1, verdict(math.abs(b1 - a1 - 160) <= 1)))
note(("   zone 2 : navires x %.1f a %.1f = %.1f (cible 370) %s ; sol x %.1f a %.1f"):format(a2, b2, b2 - a2, verdict(math.abs(b2 - a2 - 370) <= 1), s2a, s2b))
note(("   zone 3 : x %.1f a %.1f = %.1f (cible 410) %s ; sol de neige x %.1f a %.1f"):format(a3, b3, b3 - a3, verdict(math.abs(b3 - a3 - 410) <= 1.5), s3a, s3b))
note(("   jonction zone 1 / zone 2 : sol zone 1 finit a %.2f, sol zone 2 commence a %.2f, ecart %.2f %s"):format(s1b, s2a, s2a - s1b, verdict(math.abs(s2a - s1b) <= 0.1)))
note(("   jonction zone 2 / zone 3 : sol zone 2 finit a %.2f, sol zone 3 commence a %.2f, ecart %.2f %s"):format(s2b, s3a, s3a - s2b, verdict(math.abs(s3a - s2b) <= 0.1)))

-- ---------------------------------------------------------------- 2. photo des magasins et des navires
local WATCH = {}
local function watch(label, inst) if inst then WATCH[#WATCH + 1] = { label = label, inst = inst } end end
watch("Z1_Superette", p1:FindFirstChild("PROTO_Z1_Superette"))
watch("Z1_Kiosque", p1:FindFirstChild("PROTO_Z1_Kiosque"))
watch("Z3_Atelier", p3:FindFirstChild("GAB_Magasin_Nord"))
watch("Z3_Poste", p3:FindFirstChild("GAB_Magasin_Sud"))
for _, d in n2:GetDescendants() do
	if d:IsA("Model") and (d.Name == "Navire1" or d.Name == "Navire2") then watch("Z2_" .. d.Name, d) end
end
local function sig(inst)
	local e = extent(inst)
	return ("%d|%.2f|%.2f|%.2f"):format(#inst:GetDescendants(), e.xb - e.xa, e.yb - e.ya, e.zb - e.za)
end
local haveSnap = false
for k in mb:GetAttributes() do if k:sub(1, 12) == "MAP008_snap_" then haveSnap = true break end end
if haveSnap and not FORCE_SNAPSHOT then
	note("[MAP008 00] MAGASINS ET NAVIRES (compares a la photo d'avant)")
	for _, w in WATCH do
		local was = mb:GetAttribute("MAP008_snap_" .. w.label)
		local now = sig(w.inst)
		note(("   %s : %s %s"):format(w.label, now, was == nil and "(pas de photo)" or (was == now and "= avant, OK" or ("DIFFERENT, avant " .. was))))
	end
else
	for _, w in WATCH do mb:SetAttribute("MAP008_snap_" .. w.label, sig(w.inst)) end
	note("[MAP008 00] PHOTO AVANT prise (" .. #WATCH .. " modeles) dans les attributs de ServerStorage/MapBackups. Relancer ce script apres les scripts 01 a 03.")
end

-- ---------------------------------------------------------------- 3. contrat des magasins
local STORES = {
	{ label = "Z1 Superette", m = p1:FindFirstChild("PROTO_Z1_Superette") },
	{ label = "Z1 Kiosque", m = p1:FindFirstChild("PROTO_Z1_Kiosque") },
	{ label = "Z3 Atelier", m = p3:FindFirstChild("GAB_Magasin_Nord") },
	{ label = "Z3 Poste", m = p3:FindFirstChild("GAB_Magasin_Sud") },
}
note("[MAP008 00] CONTRAT DES MAGASINS")
for _, s in STORES do
	if s.m then
		local miss = {}
		for _, n in { "Window", "WindowFractured", "Shutter", "Door", "Bounds", "SignPart" } do
			if not s.m:FindFirstChild(n) then miss[#miss + 1] = n end
		end
		local slots, guard = 0, false
		for _, d in s.m:GetDescendants() do
			if d:IsA("Attachment") then
				if d.Name:match("^ShelfSlot_%d%d$") then slots += 1 end
				if d.Name == "GuardSpawn" then guard = true end
			elseif d.Name:match("^ShelfSlot_%d%d$") then slots += 1 elseif d.Name == "GuardSpawn" then guard = true end
		end
		local shards = 0
		local wf = s.m:FindFirstChild("WindowFractured")
		if wf then for _, c in wf:GetChildren() do if c.Name:match("^Shard_%d%d$") then shards += 1 end end end
		note(("   %s : manque [%s] ; ShelfSlot %d/10 ; GuardSpawn %s ; eclats %d %s"):format(s.label, table.concat(miss, ", "), slots, tostring(guard), shards, verdict(#miss == 0 and slots >= 10 and guard)))
	else
		note("   " .. s.label .. " : modele introuvable.")
	end
end

-- ---------------------------------------------------------------- 4. rien devant les vitres (12 studs) et rayons de la rue vers chaque vitre
local function boxFree(pilote, st, win)
	local sgn = win.Position.Z >= 0 and 1 or -1
	local we = extent(win)
	local front = sgn > 0 and we.za or we.zb          -- face cote rue
	local zlo, zhi
	if sgn > 0 then zlo, zhi = front - 12, front else zlo, zhi = front, front + 12 end
	local bad = {}
	for _, p in partsOf(pilote) do
		if not p:IsDescendantOf(st) and p.Transparency < 0.95 then
			local xa, xb, ya, yb, za, zb = aabb(p)
			if xb > we.xa and xa < we.xb and zb > zlo + 0.05 and za < zhi - 0.05 and yb > 0.6 and ya < we.yb then bad[#bad + 1] = p:GetFullName() end
		end
	end
	return bad
end
local function rays(win)
	local sgn = win.Position.Z >= 0 and 1 or -1
	local we = extent(win)
	local wx, wy = (we.xa + we.xb) / 2, (we.ya + we.yb) / 2
	local front = sgn > 0 and we.za or we.zb
	local tz = front - sgn * 0.3
	local total, blocked, firstHits = 0, 0, {}
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	for ox = -60, 60, 10 do
		for _, oz in { -60, -20, 20, 60 } do
			for _, du in { -30, 0, 30 } do
				for _, dv in { -10, 0, 10 } do
					local origin = Vector3.new(wx + ox, 5.4, sgn * (-oz))
					local target = Vector3.new(wx + du, wy + dv, tz)
					local dir = target - origin
					local ign = {}
					local res
					for _ = 1, 6 do
						params.FilterDescendantsInstances = ign
						res = workspace:Raycast(origin, dir, params)
						if res and res.Instance.Transparency >= 0.95 then ign[#ign + 1] = res.Instance else break end
					end
					total += 1
					if res then
						blocked += 1
						if #firstHits < 3 then firstHits[#firstHits + 1] = res.Instance:GetFullName() end
					end
				end
			end
		end
	end
	return total, blocked, firstHits
end
note("[MAP008 00] RIEN DEVANT LES VITRES (12 studs libres, rayons de la rue)")
for _, s in STORES do
	if s.m then
		local win = s.m:FindFirstChild("Window", true)
		if win and win:IsA("BasePart") then
			local pil = s.m.Parent
			local bad = boxFree(pil, s.m, win)
			local total, blocked, hits = rays(win)
			note(("   %s : %d pieces dans les 12 studs %s ; rayons %d, arretes %d %s %s"):format(s.label, #bad, #bad > 0 and ("(" .. table.concat(bad, ", ", 1, math.min(3, #bad)) .. ")") or "", total, blocked,
				blocked > 0 and ("(" .. table.concat(hits, ", ") .. ")") or "", verdict(#bad == 0 and blocked == 0 and total >= 300)))
		else
			note("   " .. s.label .. " : pas de Window.")
		end
	end
end

-- ---------------------------------------------------------------- 5. z-fighting des dessus plats
local function zfight(pilote, label)
	local buckets = {}
	for _, p in partsOf(pilote) do
		if p:IsA("Part") and p.Shape == Enum.PartType.Block and p.Size.Y <= 2.5 and p.Transparency < 0.95 then
			local cf = p.CFrame
			if math.abs(cf.UpVector.Y) > 0.999 and (math.abs(cf.RightVector.X) > 0.999 or math.abs(cf.RightVector.Z) > 0.999) then
				local xa, xb, ya, yb, za, zb = aabb(p)
				if yb <= 4 then
					local k = math.floor(yb * 1000 + 0.5)
					buckets[k] = buckets[k] or {}
					table.insert(buckets[k], { p = p, xa = xa, xb = xb, za = za, zb = zb, hex = p.Color:ToHex() })
				end
			end
		end
	end
	local pairsN, ex = 0, {}
	for _, list in buckets do
		for i = 1, #list do
			for j = i + 1, #list do
				local a, b = list[i], list[j]
				if a.hex ~= b.hex and math.min(a.xb, b.xb) - math.max(a.xa, b.xa) > 0.05 and math.min(a.zb, b.zb) - math.max(a.za, b.za) > 0.05 then
					pairsN += 1
					if #ex < 3 then ex[#ex + 1] = a.p.Name .. " / " .. b.p.Name end
				end
			end
		end
	end
	note(("   %s : %d paires de dessus plats a la meme hauteur qui se recouvrent %s %s"):format(label, pairsN, #ex > 0 and ("(" .. table.concat(ex, " ; ") .. ")") or "", verdict(pairsN == 0)))
end
note("[MAP008 00] Z-FIGHTING (dessus plats)")
zfight(p1, "zone 1")
zfight(p3, "zone 3")

-- ---------------------------------------------------------------- 6. budget
note("[MAP008 00] BUDGET ET INTERDITS")
for _, pr in { { Z1, p1 }, { Z2, p2 }, { Z3, p3 } } do
	local nParts, nScript, nHl = 0, 0, 0
	for _, d in pr[2]:GetDescendants() do
		if d:IsA("BasePart") then nParts += 1 end
		if d:IsA("LuaSourceContainer") then nScript += 1 end
		if d:IsA("Highlight") then nHl += 1 end
	end
	note(("   %s : %d pieces, %d scripts, %d Highlight %s"):format(pr[1], nParts, nScript, nHl, verdict(nScript == 0 and nHl == 0)))
end
return fin()
