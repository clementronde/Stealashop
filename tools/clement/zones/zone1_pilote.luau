--!nocheck
-- Zone 1 pilote (28/11, décisions de Clément relayées par le Chef de projet). Copie de la zone 1 dans Workspace/_PROTO_ZONE1,
-- décalée de +1600 en x, sans tags, attribut Zone ni scripts. Rien dans la vraie map ni dans Assets (seulement des copies).
--  · zone allongée de 88 à 132 (×1,5 en x depuis x 30) : chaussée, trottoirs et lignes étirés, le reste déplacé par blocs
--  · les 10 petites boutiques cachées et les parcs de fond ne sont pas copiés ; arche et tours de Londres au nouveau bout
--  · Supérette et Kiosque : emprise ×1,5, plafond 24, porte 15, façade gardée à z ±55,5 ; deux intérieurs différents ;
--    places de colis marquées (plaque jaune + Attachment ShelfSlot_NN), colis posés au hasard sur 45 % des places
--  · fiche du chef DA (da-fiche-z1-pilote.md) : château d'eau, résidences pastel, décor de rue, sol et intérieurs repeints
-- Supprime puis refait _PROTO_ZONE1. Rassemblé d après les étapes lancées une à une le 28/11.
local CS = game:GetService("CollectionService")
local BOXES = game.ReplicatedStorage.Assets.Boxes
local RAR = { "BOX_Common", "BOX_Common", "BOX_Common", "BOX_Uncommon", "BOX_Uncommon", "BOX_Rare", "BOX_Rare", "BOX_Epic", "BOX_Legendary", "BOX_Mythic", "BOX_Secret" }
local rng = Random.new(28)
local STRUCT = { Floor = 1, FloorTiles = 1, Facade = 1, Roof = 1, UpperFloors = 1, Bounds = 1, Window = 1, WindowFractured = 1, Door = 1, Shutter = 1, SignPart = 1, Awning = 1, Showcase = 1 }

local function strip(m)
	for _, d in m:GetDescendants() do
		for _, t in CS:GetTags(d) do CS:RemoveTag(d, t) end
		if d:GetAttribute("Zone") ~= nil then d:SetAttribute("Zone", nil) end
		if d:IsA("LuaSourceContainer") then d:Destroy() end
	end
	for _, t in CS:GetTags(m) do CS:RemoveTag(m, t) end
	for k in m:GetAttributes() do pcall(function() m:SetAttribute(k, nil) end) end
end
local function aabb(p)
	local cf, s = p.CFrame, p.Size
	local function h(ax) return math.abs(cf.RightVector[ax]) * s.X / 2 + math.abs(cf.UpVector[ax]) * s.Y / 2 + math.abs(cf.LookVector[ax]) * s.Z / 2 end
	local hx, hy, hz = h("X"), h("Y"), h("Z")
	return cf.X - hx, cf.X + hx, cf.Y - hy, cf.Y + hy, cf.Z - hz, cf.Z + hz
end
local function bt(p) local _, _, b, t = aabb(p) return b, t end
local function hscale(p, k)
	local cf, s = p.CFrame, p.Size
	local function f(v, len) return (math.abs(v.Y) > 0.999) and len or len * k end
	p.Size = Vector3.new(f(cf.RightVector, s.X), f(cf.UpVector, s.Y), f(cf.LookVector, s.Z))
end
local function yAxis(p)
	local cf = p.CFrame
	if math.abs(cf.UpVector.Y) > 0.999 then return "Y" end
	if math.abs(cf.RightVector.Y) > 0.999 then return "X" end
	if math.abs(cf.LookVector.Y) > 0.999 then return "Z" end
end
local function setY(p, b, t)
	local ax, cf = yAxis(p), p.CFrame
	if not ax then local b0 = bt(p) p.CFrame = cf + Vector3.new(0, b - b0, 0) return end
	local h, s = math.max(0.05, t - b), p.Size
	p.Size = ax == "Y" and Vector3.new(s.X, h, s.Z) or ax == "X" and Vector3.new(h, s.Y, s.Z) or Vector3.new(s.X, s.Y, h)
	p.CFrame = cf - cf.Position + Vector3.new(cf.X, (b + t) / 2, cf.Z)
end
local function isStruct(p, top)
	if STRUCT[top] then return true end
	if top == "Interior" or top == "Reserve" then
		if p.Name:match("^InnerWall") or p.Name:match("^Ceiling") or p.Name == "FloorShop" then return true end
		local b, t = bt(p)
		local hmax, hmin = math.max(p.Size.X, p.Size.Z), math.min(p.Size.X, p.Size.Z)
		if t > 12 and b < 2 and hmax > 8 then return true end
		if hmin > 8 and hmax > 20 and (t - b) < 0.3 and b < 1 then return true end
	end
	return false
end
local function widen(m, k)
	local piv = m:GetPivot().Position
	local bx0, bx1, _, _, bz0, bz1 = aabb(m.Bounds)
	local HX, HZ = (bx1 - bx0) / 2, (bz1 - bz0) / 2
	local struct, furn, atts = {}, {}, {}
	for _, c in m:GetChildren() do
		local list = c:IsA("BasePart") and { c } or {}
		for _, d in c:GetDescendants() do if d:IsA("BasePart") then table.insert(list, d) end end
		for _, p in list do
			if isStruct(p, c.Name) then
				table.insert(struct, p)
				for _, a in p:GetChildren() do if a:IsA("Attachment") then table.insert(atts, { a, a.WorldPosition }) end end
			else table.insert(furn, p) end
		end
	end
	for _, p in struct do
		local cf = p.CFrame
		local rel = cf.Position - piv
		hscale(p, k)
		p.CFrame = cf - cf.Position + piv + Vector3.new(rel.X * k, rel.Y, rel.Z * k)
	end
	for _, e in atts do local w = e[2] - piv e[1].WorldPosition = piv + Vector3.new(w.X * k, w.Y, w.Z * k) end
	local parent, box, grid, CELL = {}, {}, {}, 6
	local function find(i) while parent[i] ~= i do parent[i] = parent[parent[i]] i = parent[i] end return i end
	for i, p in furn do
		parent[i] = i
		local a = { aabb(p) } box[i] = a
		for gx = math.floor(a[1] / CELL), math.floor(a[2] / CELL) do for gz = math.floor(a[5] / CELL), math.floor(a[6] / CELL) do
			local key = gx * 100003 + gz
			local cell = grid[key] if not cell then cell = {} grid[key] = cell end
			for _, j in cell do
				local b = box[j]
				if a[1] <= b[2] + 0.1 and b[1] <= a[2] + 0.1 and a[3] <= b[4] + 0.1 and b[3] <= a[4] + 0.1 and a[5] <= b[6] + 0.1 and b[5] <= a[6] + 0.1 then
					local ri, rj = find(i), find(j) if ri ~= rj then parent[ri] = rj end
				end
			end
			table.insert(cell, i)
		end end
	end
	local comps = {}
	for i, p in furn do
		local r = find(i)
		comps[r] = comps[r] or { parts = {}, x0 = math.huge, x1 = -math.huge, z0 = math.huge, z1 = -math.huge }
		local c, a = comps[r], box[i]
		table.insert(c.parts, p)
		c.x0 = math.min(c.x0, a[1]) c.x1 = math.max(c.x1, a[2]) c.z0 = math.min(c.z0, a[5]) c.z1 = math.max(c.z1, a[6])
	end
	local function hm(rel, H) if math.abs(rel) > H - 6 then return rel + (rel > 0 and 1 or -1) * H * (k - 1) end return rel * k end
	local list = {}
	for _, c in comps do
		local cx, cz = (c.x0 + c.x1) / 2 - piv.X, (c.z0 + c.z1) / 2 - piv.Z
		local d = Vector3.new(hm(cx, HX) - cx, 0, hm(cz, HZ) - cz)
		for _, p in c.parts do p.CFrame = p.CFrame + d end
		table.insert(list, c)
	end
	return list
end
local function raise(m, C, D)
	local F0, DOOR0, CEIL0 = 0.45, 11.6, 18.6
	local function f(y)
		if y <= DOOR0 then return F0 + (y - F0) * (D - F0) / (DOOR0 - F0)
		elseif y <= CEIL0 then return D + (y - DOOR0) * (C - D) / (CEIL0 - DOOR0) end
		return y + (C - CEIL0)
	end
	local dDoor, dCeil = D - DOOR0, C - CEIL0
	local function each(inst, fn) local l = inst:IsA("BasePart") and { inst } or {} for _, d in inst:GetDescendants() do if d:IsA("BasePart") then table.insert(l, d) end end for _, p in l do fn(p) end end
	for _, c in m:GetChildren() do
		local nm = c.Name
		if nm == "Roof" or nm == "UpperFloors" or nm == "BladeSign" or nm == "SignPart" then each(c, function(p) p.CFrame += Vector3.new(0, dCeil, 0) end)
		elseif nm == "Shutter" or nm == "Awning" then each(c, function(p) p.CFrame += Vector3.new(0, dDoor, 0) end)
		elseif nm == "Door" or nm == "Window" or nm == "WindowFractured" or nm == "Facade" or nm == "Showcase" then each(c, function(p) local b, t = bt(p) setY(p, f(b), f(t)) end)
		elseif nm == "Interior" or nm == "Reserve" then each(c, function(p) local b, t = bt(p) if b >= 12 then p.CFrame += Vector3.new(0, dCeil, 0) elseif t > 12.5 then setY(p, b, t + dCeil) end end)
		elseif nm == "Bounds" then local b, t = bt(c) setY(c, b, t + dCeil) end
	end
end
local function has(c, pat) for _, p in c.parts do if p.Name:match(pat) then return true end end return false end
local function removeComps(comps, pred) for _, c in comps do if pred(c) then for _, p in c.parts do p:Destroy() end end end end
local function box(parent, pos, yaw)
	local b = BOXES:FindFirstChild(RAR[rng:NextInteger(1, #RAR)]):Clone()
	strip(b)
	for _, d in b:GetDescendants() do if d:IsA("BasePart") then d.Anchored = true end end
	local c, s = b:GetBoundingBox()
	b:PivotTo(CFrame.new(pos) * CFrame.Angles(0, yaw or 0, 0) * c:ToObjectSpace(b:GetPivot()) + Vector3.new(0, s.Y / 2, 0))
	b.Parent = parent
end

-- ===== Zone 1 pilote =====
local DX, K, X0 = 1600, 1.5, 30 -- copie décalée de +1600 en x ; zone étirée ×1,5 en x à partir de x 30
local function X(x) return X0 + (x - X0) * K + DX end
local function partsOf(inst) local l = inst:IsA("BasePart") and { inst } or {} for _, d in inst:GetDescendants() do if d:IsA("BasePart") then table.insert(l, d) end end return l end
local function copy(src, parent, name)
	local c = src:Clone() strip(c) if name then c.Name = name end
	for _, d in c:GetDescendants() do if d:IsA("Sound") then d.Playing = false end end
	c.Parent = parent return c
end
-- étire en x : les pièces longues en x s'allongent, les autres se déplacent par blocs (pièces qui se touchent)
local function stretchList(parts, isLong)
	local short = {}
	for _, p in parts do
		if isLong(p) then
			local cf, s = p.CFrame, p.Size
			local function f(v, len) return (math.abs(v.X) > 0.999) and len * K or len end
			p.Size = Vector3.new(f(cf.RightVector, s.X), f(cf.UpVector, s.Y), f(cf.LookVector, s.Z))
			p.CFrame = cf - cf.Position + Vector3.new(X(cf.X), cf.Y, cf.Z)
		else table.insert(short, p) end
	end
	local parent, bx, grid, CELL = {}, {}, {}, 6
	local function find(i) while parent[i] ~= i do parent[i] = parent[parent[i]] i = parent[i] end return i end
	for i, p in short do
		parent[i] = i
		local a = { aabb(p) } bx[i] = a
		for gx = math.floor(a[1] / CELL), math.floor(a[2] / CELL) do for gz = math.floor(a[5] / CELL), math.floor(a[6] / CELL) do
			local key = gx * 100003 + gz
			local cell = grid[key] if not cell then cell = {} grid[key] = cell end
			for _, j in cell do local b = bx[j]
				if a[1] <= b[2] + 0.05 and b[1] <= a[2] + 0.05 and a[3] <= b[4] + 0.05 and b[3] <= a[4] + 0.05 and a[5] <= b[6] + 0.05 and b[5] <= a[6] + 0.05 then
					local ri, rj = find(i), find(j) if ri ~= rj then parent[ri] = rj end end end
			table.insert(cell, i)
		end end
	end
	local comps = {}
	for i, p in short do local r = find(i) comps[r] = comps[r] or { parts = {}, x0 = math.huge, x1 = -math.huge } local c = comps[r] table.insert(c.parts, p) c.x0 = math.min(c.x0, bx[i][1]) c.x1 = math.max(c.x1, bx[i][2]) end
	for _, c in comps do local cx = (c.x0 + c.x1) / 2 local d = Vector3.new(X(cx) - cx, 0, 0) for _, p in c.parts do p.CFrame += d end end
end
-- places de colis : plaque jaune 2,6 × 2,6, Attachment ShelfSlot_NN, produits dégagés autour, colis au hasard (45 %)
local prng = Random.new(1128)
local KEEP = { Board = 1, Top = 1, Spine = 1, EndA = 1, EndB = 1, Header = 1, Back = 1, Kick = 1, Price = 1, Base = 1 }
local function place(m, pos, yaw)
	local f = m:FindFirstChild("_Places_Colis") or Instance.new("Folder") f.Name = "_Places_Colis" f.Parent = m
	local bf = m:FindFirstChild("_Colis_Proto") or Instance.new("Folder") bf.Name = "_Colis_Proto" bf.Parent = m
	local op = OverlapParams.new() op.FilterType = Enum.RaycastFilterType.Include op.FilterDescendantsInstances = { m.Interior }
	for _, q in workspace:GetPartBoundsInBox(CFrame.new(pos + Vector3.new(0, 1.38, 0)), Vector3.new(2.8, 2.6, 2.8), op) do
		local key = q.Name:match("_(%a+)%d*$") or q.Name
		if math.max(q.Size.X, q.Size.Y, q.Size.Z) <= 3.5 and not KEEP[key] and not q.Name:match("Board") then q:Destroy() end
	end
	local p = Instance.new("Part") p.Anchored = true p.CanCollide = false p.CanQuery = false p.CastShadow = false
	p.Size = Vector3.new(2.6, 0.06, 2.6) p.Material = Enum.Material.SmoothPlastic p.Color = Color3.fromHex("ffd23f")
	p.CFrame = CFrame.new(pos + Vector3.new(0, 0.03, 0)) * CFrame.Angles(0, yaw or 0, 0)
	local n = #f:GetChildren() + 1
	p.Name = string.format("Place_%03d", n)
	local a = Instance.new("Attachment") a.Name = string.format("ShelfSlot_%02d", n) a.Position = Vector3.new(0, 0.03, 0) a.Parent = p
	p.Parent = f
	if prng:NextNumber() < 0.45 then box(bf, pos + Vector3.new(0, 0.06, 0), yaw) end
end
local function onBoard(m, p, offs)
	local s, cf = p.Size, p.CFrame
	local alongX = s.X >= s.Z
	local axis = alongX and cf.RightVector or cf.LookVector
	local L = alongX and s.X or s.Z
	for _, o in offs do if math.abs(o) < L / 2 - 1.5 then
		place(m, Vector3.new(p.Position.X, p.Position.Y + s.Y / 2, p.Position.Z) + axis * o, math.atan2(axis.X, axis.Z))
	end end
end
local function ext(parts) local x0, x1, z0, z1 = math.huge, -math.huge, math.huge, -math.huge for _, p in parts do local a = { aabb(p) } x0 = math.min(x0, a[1]) x1 = math.max(x1, a[2]) z0 = math.min(z0, a[5]) z1 = math.max(z1, a[6]) end return x0, x1, z0, z1 end
local function hasP(c, pat) for _, p in c.parts do if p.Parent and p.Name:match(pat) then return true end end return false end

local old = workspace:FindFirstChild("_PROTO_ZONE1") if old then old:Destroy() end
local root = Instance.new("Folder") root.Name = "_PROTO_ZONE1" root.Parent = workspace
local Z = workspace.Map.Zone_1
-- 1. sol greybox, rue, témoins, repère du camion, sol du quartier (les 10 boutiques et les parcs de fond ne sont pas copiés)
local sol = Instance.new("Folder") sol.Name = "Sol_Greybox" sol.Parent = root
local g = copy(workspace.Greybox.Corridor.Zone_1.Ground, sol, "Ground")
stretchList(partsOf(g), function(p) return p.Size.X > 20 or p.Name == "Street" or p.Name:match("^Side_") end)
local st = copy(Z.Street_Zone1, root, "Street_Zone1")
stretchList(partsOf(st), function(p)
	if p.Name:match("^Zebra") or p.Name:match("Cell") or p.Name:match("Aureole") then return false end
	if p:IsDescendantOf(st.Ground) and p.Size.X >= 6 then return true end
	if p:IsDescendantOf(st.Ambience) and p.Size.X > 40 then return true end
	return false
end)
local w = copy(Z.Witnesses, root, "Witnesses")
for _, m in w:GetChildren() do local c = m:GetPivot() m:PivotTo(c + Vector3.new(X(c.X) - c.X, 0, 0)) end
local t = copy(Z.TruckSpawn, root, "TruckSpawn_Repere") t.CFrame += Vector3.new(X(t.Position.X) - t.Position.X, 0, 0)
local ng = copy(Z.Neighborhood_Zone1.Ground, root, "Neighborhood_Ground")
stretchList(partsOf(ng), function(p) return p.Size.X > 20 end)
-- 2. arche et tours de Londres au nouveau bout de la zone (+44)
local fin = Instance.new("Folder") fin.Name = "Entree_Londres" fin.Parent = root
for _, src in { workspace.Map.Zone_2.Street_Londres.ClockTowers, workspace.Map.Zone_2.Street_Londres.Biome.ArcheEntree } do
	local c = copy(src, fin) c:PivotTo(c:GetPivot() + Vector3.new(X(118) - 118, 0, 0))
end
-- 3. les deux magasins : emprise ×1,5, plafond 24, porte 15, façade gardée à z ±55,5
local stores = {}
for _, v in { { "STORE_Z1_Superette", 1 }, { "STORE_Z1_Kiosque", -1 } } do
	local m = Z[v[1]]:Clone() strip(m) m.Name = v[1] .. "_Proto" m.Parent = root
	local rot = m:GetPivot() - m:GetPivot().Position
	local comps = widen(m, 1.5)
	raise(m, 24, 15)
	m:PivotTo(CFrame.new(96 + DX, 0, v[2] * (55.5 + 78.75)) * rot)
	stores[v[1]] = { m = m, comps = comps }
	task.wait()
end
-- 4a. Supérette : 21 gondoles en grille (7 colonnes, 3 rangées, allées de 8) et 6 rayons muraux ; 4 places par gondole, 3 par rayon mural
do
	local m, comps = stores.STORE_Z1_Superette.m, stores.STORE_Z1_Superette.comps
	local piv = m:GetPivot().Position
	local tpl, wtpl
	for _, c in comps do if hasP(c, "^Shelf_A_L_Board2$") then tpl = c end if hasP(c, "^Shelf_WallL_") then wtpl = c end end
	local x0, x1, z0, z1 = ext(tpl.parts) local tc = Vector3.new((x0 + x1) / 2, 0, (z0 + z1) / 2)
	local wx0, wx1, wz0, wz1 = ext(wtpl.parts) local wc = Vector3.new((wx0 + wx1) / 2, 0, (wz0 + wz1) / 2)
	local tparts, wparts = {}, {}
	for _, p in tpl.parts do table.insert(tparts, p:Clone()) end
	for _, p in wtpl.parts do table.insert(wparts, p:Clone()) end
	for _, c in comps do if hasP(c, "^Shelf_[A-F]_") or hasP(c, "^Shelf_Wall") or hasP(c, "^Promo") then for _, p in c.parts do if p.Parent then p:Destroy() end end end end
	local gm = Instance.new("Model") gm.Name = "Gondoles" gm.Parent = m.Interior
	local n = 0
	for _, gx in { -42, -28, -14, 0, 14, 28, 42 } do for _, gz in { -40, -3, 34 } do
		n += 1
		local mdl = Instance.new("Model") mdl.Name = "Gondole_" .. n mdl.Parent = gm
		local d = Vector3.new(piv.X + gx, 0, piv.Z + gz) - tc
		for _, p in tparts do local q = p:Clone() q.CFrame += d q.Parent = mdl end
	end end
	local wm = Instance.new("Model") wm.Name = "RayonsMuraux" wm.Parent = m.Interior
	local bx0, bx1, _, _, bz0, bz1 = aabb(m.Bounds)
	local wlen, nw = wz1 - wz0, 0
	for _, side in { -1, 1 } do for zc = bz0 + 14 + wlen / 2, bz1 - 26 - wlen / 2, wlen + 3 do
		nw += 1
		local mdl = Instance.new("Model") mdl.Name = "RayonMural_" .. nw mdl.Parent = wm
		local target = Vector3.new(side < 0 and wc.X or (bx1 - (wc.X - bx0)), 0, zc)
		for _, p in wparts do
			local q = p:Clone()
			if side < 0 then q.CFrame += (target - wc) else q.CFrame = CFrame.new(target) * CFrame.Angles(0, math.pi, 0) * CFrame.new(wc):ToObjectSpace(q.CFrame) end
			q.Parent = mdl
		end
	end end
	for _, p in gm:GetDescendants() do if p:IsA("BasePart") and p.Name:match("_[LR]_Board2$") then onBoard(m, p, { -8, 8 }) end end
	for _, p in wm:GetDescendants() do if p:IsA("BasePart") and p.Name:match("_Board2$") then onBoard(m, p, { -10, 0, 10 }) end end
end
-- 4b. Kiosque : 23 îlots bas en quinconce (4 places chacun), 6 gondoles tournées au fond, ses rayons muraux (3 places chacun)
do
	local m, comps = stores.STORE_Z1_Kiosque.m, stores.STORE_Z1_Kiosque.comps
	local piv = m:GetPivot().Position
	local tpl for _, c in comps do if hasP(c, "^Shelf_A_L_Board2$") then tpl = c end end
	local x0, x1, z0, z1 = ext(tpl.parts) local tc = Vector3.new((x0 + x1) / 2, 0, (z0 + z1) / 2)
	local tparts = {} for _, p in tpl.parts do table.insert(tparts, p:Clone()) end
	for _, c in comps do if hasP(c, "^Shelf_[A-F]_") or hasP(c, "^Promo") or hasP(c, "^Pallet") then for _, p in c.parts do if p.Parent then p:Destroy() end end end end
	local function W(xr, d) return Vector3.new(piv.X + xr, 0, -55.5 - d) end
	local il = Instance.new("Model") il.Name = "Ilots" il.Parent = m.Interior
	local PAL = { "2ea6f2", "ff8c28", "9b5cf6", "35c93b", "00bedc" }
	local tops, n = {}, 0
	for r, d in { 24, 38, 52, 66, 80 } do
		for _, xr in ((r % 2 == 1) and { -42, -21, 0, 21, 42 } or { -31.5, -10.5, 10.5, 31.5 }) do
			n += 1
			local c = W(xr, d)
			local mdl = Instance.new("Model") mdl.Name = string.format("Ilot_%02d", n) mdl.Parent = il
			local function part(name, size, y, hex)
				local p = Instance.new("Part") p.Name = name p.Anchored = true p.Size = size p.Material = Enum.Material.SmoothPlastic
				p.Color = Color3.fromHex(hex) p.CFrame = CFrame.new(c + Vector3.new(0, y, 0)) p.Parent = mdl return p
			end
			part("Ilot_Kick", Vector3.new(5.8, 0.4, 5.8), 0.65, "2b2b3a")
			part("Ilot_Base", Vector3.new(5.4, 2.7, 5.4), 1.8, PAL[(n - 1) % #PAL + 1])
			table.insert(tops, part("Ilot_Top", Vector3.new(6.6, 0.45, 6.6), 3.375, "fff4dd"))
		end
	end
	local gg = Instance.new("Model") gg.Name = "Gondoles_Fond" gg.Parent = m.Interior
	local ngd = 0
	for _, d in { 100, 116 } do for _, xr in { -36, 0, 36 } do
		ngd += 1
		local mdl = Instance.new("Model") mdl.Name = "GondoleFond_" .. ngd mdl.Parent = gg
		local target = W(xr, d)
		for _, p in tparts do local q = p:Clone() q.CFrame = CFrame.new(target) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.new(tc):ToObjectSpace(q.CFrame) q.Parent = mdl end
	end end
	for _, top in tops do for _, o in { { -1.55, -1.55 }, { 1.55, -1.55 }, { -1.55, 1.55 }, { 1.55, 1.55 } } do
		place(m, top.Position + Vector3.new(o[1], top.Size.Y / 2, o[2]), prng:NextNumber() * math.pi * 2) end end
	for _, p in gg:GetDescendants() do if p:IsA("BasePart") and p.Name:match("_[LR]_Board2$") then onBoard(m, p, { -8, 8 }) end end
	for _, p in m.Interior:GetDescendants() do if p:IsA("BasePart") and p.Name:match("^Shelf_Wall.*_Board2$") then onBoard(m, p, { -10, 0, 10 }) end end
end
-- 5. fiche du chef DA (da-fiche-z1-pilote.md)
local function mk(parent, name, size, cf, hex, mat, cls)
	local p = Instance.new(cls or "Part") p.Name = name p.Anchored = true p.Size = size p.CFrame = cf p.Color = Color3.fromHex(hex)
	p.Material = mat or Enum.Material.SmoothPlastic p.Parent = parent return p
end
-- 5a. on retire les deux LeafDrift (la fiche les remplace par les bulles du chef VFX)
for _, n in { "LeafDrift", "LeafDrift_Entrance" } do local p = st.Ambience:FindFirstChild(n) if p then p:Destroy() end end
-- 5b. mur continu de résidences pastel (6 à 8 étages, environ 80 avec le toit), collées derrière les magasins (z ±216)
local W = Instance.new("Folder") W.Name = "MurDeVille" W.Parent = root
do
	local SIDING = { "bee8d2", "ffe296", "ff78aa", "59c9f2" }
	local rr = Random.new(77)
	local function residence(x0, w, side, idx)
		local M = Instance.new("Model") M.Name = string.format("Residence_%s_%02d", side > 0 and "N" or "S", idx) M.Parent = W
		local floors, FH, D = rr:NextInteger(6, 8), 9.6, 22
		local H = floors * FH + 4
		local zf, cx = side * 216, x0 + w / 2
		local cz = zf + side * D / 2
		local fz = zf - side * 0.3
		mk(M, "Corps", Vector3.new(w, H, D), CFrame.new(cx, H / 2 - 0.5, cz), SIDING[(idx + (side > 0 and 0 or 2)) % 4 + 1])
		mk(M, "Socle", Vector3.new(w + 0.4, 4, D + 0.4), CFrame.new(cx, 1.5, cz), "f7f3e8")
		for f = 1, floors do
			local y = 4 + (f - 1) * FH
			mk(M, "Bandeau", Vector3.new(w + 0.3, 0.6, 0.8), CFrame.new(cx, y, fz), "f7f3e8")
			local nwin = math.max(2, math.floor(w / 7))
			for i = 1, nwin do
				local wx = x0 + w * (i - 0.5) / nwin
				mk(M, "Fenetre", Vector3.new(3, 4.6, 0.4), CFrame.new(wx, y + 4.6, fz), "2c3e66")
				mk(M, "Appui", Vector3.new(3.6, 0.4, 0.9), CFrame.new(wx, y + 2.1, fz - side * 0.2), "f7f3e8")
			end
			if f >= 2 and f <= floors - 1 and (f + idx) % 2 == 0 then
				mk(M, "Balcon", Vector3.new(w * 0.55, 0.6, 2.6), CFrame.new(cx, y + 0.3, zf - side * 1.3), "f7f3e8")
				mk(M, "Balcon_Garde", Vector3.new(w * 0.55, 1.6, 0.3), CFrame.new(cx, y + 1.4, zf - side * 2.5), "f7f3e8")
				for k = -2, 2 do mk(M, "Fleur", Vector3.new(0.9, 0.9, 0.9), CFrame.new(cx + k * w * 0.1, y + 2.55, zf - side * 2.3), k % 2 == 0 and "ff78aa" or "ffd23f") end
			end
		end
		local RH, top = 8, H - 0.5
		mk(M, "Toit_Avant", Vector3.new(w + 1, RH, D / 2 + 0.5), CFrame.new(cx, top + RH / 2, zf + side * (D / 4 - 0.25)) * CFrame.Angles(0, side > 0 and 0 or math.pi, 0), "e0623c", nil, "WedgePart")
		mk(M, "Toit_Arriere", Vector3.new(w + 1, RH, D / 2 + 0.5), CFrame.new(cx, top + RH / 2, zf + side * (3 * D / 4 + 0.25)) * CFrame.Angles(0, side > 0 and math.pi or 0, 0), "e0623c", nil, "WedgePart")
		mk(M, "Cheminee", Vector3.new(2, 6, 2), CFrame.new(x0 + w * 0.25, top + 5, cz + side * 3), "b5523b")
		mk(M, "Antenne_Mat", Vector3.new(0.3, 7, 0.3), CFrame.new(x0 + w * 0.7, top + RH + 3, cz), "9aa0ad")
		mk(M, "Antenne_Barre", Vector3.new(3, 0.25, 0.25), CFrame.new(x0 + w * 0.7, top + RH + 5.5, cz), "9aa0ad")
	end
	for _, side in { 1, -1 } do
		local x, i = 1604, 0
		while x < 1798 do
			i += 1
			local w = math.min(rr:NextInteger(20, 26), 1800 - x)
			if w < 12 then break end
			residence(x, w, side, i)
			x += w
		end
		mk(W, "Sol_Mur_" .. (side > 0 and "N" or "S"), Vector3.new(200, 1, 40), CFrame.new(1702, -0.55, side * 236), "d9d2c3")
	end
	for _, d in W:GetDescendants() do if d:IsA("BasePart") then d.CanQuery = false end end
end
-- 5c. château d'eau (environ 120 + toit), derrière la rangée nord, au milieu de la zone (x 30 + 66), visible depuis le hub (rayons : 6 sur 6)
do
	local M = Instance.new("Model") M.Name = "ChateauDEau"
	local C = Vector3.new(1696, 0, 251)
	local LEG_H, R = 92, 9
	local legs = {}
	for i, o in { { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } } do
		legs[i] = C + Vector3.new(o[1] * R, 0, o[2] * R)
		mk(M, "Pied_" .. i, Vector3.new(1.6, LEG_H, 1.6), CFrame.new(legs[i] + Vector3.new(0, LEG_H / 2, 0)), "f7f3e8")
	end
	for lv = 1, 4 do
		local y0, y1 = (lv - 1) * 23, lv * 23
		for i = 1, 4 do
			local a, b = legs[i], legs[i % 4 + 1]
			mk(M, "Anneau", Vector3.new((b - a).Magnitude, 0.6, 0.6), CFrame.lookAt((a + b) / 2 + Vector3.new(0, y1, 0), b + Vector3.new(0, y1, 0)) * CFrame.Angles(0, math.pi / 2, 0), "f7f3e8")
			for _, dd in { { a, b }, { b, a } } do
				local p0, p1 = dd[1] + Vector3.new(0, y0, 0), dd[2] + Vector3.new(0, y1, 0)
				mk(M, "Croisillon", Vector3.new(0.45, 0.45, (p1 - p0).Magnitude), CFrame.lookAt((p0 + p1) / 2, p1), "f7f3e8")
			end
		end
	end
	local cyl = Enum.PartType.Cylinder
	local function disc(name, h, d, y, hex) local p = mk(M, name, Vector3.new(h, d, d), CFrame.new(C + Vector3.new(0, y, 0)) * CFrame.Angles(0, 0, math.pi / 2), hex) p.Shape = cyl return p end
	disc("Plateau", 1.2, 30, LEG_H + 0.6, "f7f3e8")
	disc("Cuve", 22, 26, LEG_H + 12.2, "59c9f2")
	disc("Cuve_Bandeau", 1.2, 26.6, LEG_H + 22.6, "f7f3e8")
	local ytop = LEG_H + 23.2
	for i = 0, 6 do disc("Toit_" .. i, 1.6, 28 - i * 4, ytop + 0.8 + i * 1.6, "e0623c") end
	mk(M, "Toit_Pointe", Vector3.new(0.6, 4, 0.6), CFrame.new(C + Vector3.new(0, ytop + 13.2, 0)), "f7f3e8")
	for i = 0, 15 do
		local a = i / 16 * math.pi * 2
		local b = mk(M, "Ampoule", Vector3.new(0.9, 0.9, 0.9), CFrame.new(C + Vector3.new(math.cos(a) * 13.6, LEG_H - 0.3, math.sin(a) * 13.6)), "ffd9a0", Enum.Material.Neon)
		b.Shape = Enum.PartType.Ball
		if i % 4 == 0 then local l = Instance.new("PointLight") l.Color = Color3.fromHex("ffcf8a") l.Range = 14 l.Brightness = 1.4 l.Parent = b end
	end
	local face, cy, S = C.Z - 13.15, LEG_H + 13.7, 1.3
	for gx = -3, 3 do for gy = -3, 3 do if gx * gx + gy * gy <= 10 then
		local swirl = ((gx + gy) % 2 == 0) and (math.abs(gx) + math.abs(gy) <= 4)
		mk(M, "Sucette", Vector3.new(S, S, 0.6), CFrame.new(C.X + gx * S, cy + 3 + gy * S, face - 0.3 + (gx * S) ^ 2 / 52), swirl and "ffffff" or "ff78aa")
	end end end
	for i = 1, 5 do mk(M, "Sucette_Baton", Vector3.new(S * 0.7, S, 0.6), CFrame.new(C.X, cy + 3 - 4 * S - (i - 1) * S, face - 0.3), "ffffff") end
	M.Parent = root
end
-- 5d. rue : voie centrale libre |z| < 18 ; 4 voitures (taxi Z6 repeint, sans enseigne), 6 îlots fleuris de 1,2, abribus au nord,
--     6 lampadaires ; rien devant la vitrine ni la porte de la Superette (x 1675 à 1735 côté nord) ; place du camion de glaces gardée (S, x ≈ 1748)
do
	local Dr = Instance.new("Folder") Dr.Name = "Decor_Rue" Dr.Parent = root
	local taxi = game.ServerStorage.Assets.Env.Vehicles:FindFirstChild("ENV_Vehicles_Taxi_Z6")
	if taxi then for i, v in { { 1652, 40.5, "bee8d2" }, { 1750, 40.5, "ffe296" }, { 1655, -40.5, "ff78aa" }, { 1715, -40.5, "59c9f2" } } do
		local c = taxi:Clone() strip(c)
		for _, n in { "TaxiSign", "Checker" } do local q = c:FindFirstChild(n, true) if q then q:Destroy() end end
		for _, q in c:GetDescendants() do if q:IsA("BasePart") then q.Anchored = true if q.Name == "Body" or q.Name == "Roof" then q.Color = Color3.fromHex(v[3]) end end end
		local cf, s = c:GetBoundingBox()
		c:PivotTo(CFrame.new(v[1], s.Y / 2, v[2]) * CFrame.Angles(0, math.pi / 2 * (v[2] > 0 and 1 or -1), 0) * cf:ToObjectSpace(c:GetPivot()))
		c.Name = "Voiture_" .. i c.Parent = Dr
	end end
	for i, v in { { 1640, 33 }, { 1667, 26 }, { 1743, 30 }, { 1640, -27 }, { 1686, -33 }, { 1730, -26 } } do
		local M = Instance.new("Model") M.Name = "IlotFleuri_" .. i M.Parent = Dr
		local c = Vector3.new(v[1], 0, v[2])
		mk(M, "Jardiniere", Vector3.new(7.2, 1.2, 3.6), CFrame.new(c + Vector3.new(0, 0.6, 0)), "c46a4a", Enum.Material.Brick)
		mk(M, "Terre", Vector3.new(6.6, 0.1, 3.0), CFrame.new(c + Vector3.new(0, 1.22, 0)), "6b4a33")
		local r = Random.new(i)
		for k = 1, 9 do
			local x, z = -2.8 + (k - 1) * 0.7, r:NextNumber(-1, 1)
			mk(M, "Feuille", Vector3.new(0.8, 0.6, 0.8), CFrame.new(c + Vector3.new(x, 1.55, z * 0.9)), k % 2 == 0 and "4fae35" or "5fbf3f")
			if k % 2 == 1 then mk(M, "Fleur", Vector3.new(0.7, 0.7, 0.7), CFrame.new(c + Vector3.new(x, 2.1, z * 0.9)), (k % 4 == 1) and "ff78aa" or "ffe296") end
		end
	end
	local A = Instance.new("Model") A.Name = "Abribus" A.Parent = Dr
	local c = Vector3.new(1662, 0.5, 52)
	mk(A, "Toit", Vector3.new(9, 0.4, 3.4), CFrame.new(c + Vector3.new(0, 7.2, 0)), "59c9f2")
	mk(A, "Fond", Vector3.new(8.4, 6.2, 0.2), CFrame.new(c + Vector3.new(0, 3.6, 1.4)), "cfe9f5", Enum.Material.Glass).Transparency = 0.45
	for _, x in { -4.1, 4.1 } do mk(A, "Poteau", Vector3.new(0.4, 7, 0.4), CFrame.new(c + Vector3.new(x, 3.5, 1.4)), "f7f3e8") end
	mk(A, "Cote", Vector3.new(0.2, 6.2, 2.6), CFrame.new(c + Vector3.new(-4.1, 3.6, 0.1)), "cfe9f5", Enum.Material.Glass).Transparency = 0.45
	mk(A, "Banc_Assise", Vector3.new(6, 0.35, 1.2), CFrame.new(c + Vector3.new(0, 1.6, 0.7)), "e0623c")
	for _, x in { -2.6, 2.6 } do mk(A, "Banc_Pied", Vector3.new(0.3, 1.5, 0.9), CFrame.new(c + Vector3.new(x, 0.75, 0.7)), "6b6d72") end
	local P = st.Props
	local S1 = P:FindFirstChild("Lamp_S1")
	if S1 then
		local pole = S1:FindFirstChild("Pole", true)
		local dxp = pole and (pole.Position.X - S1:GetPivot().X) or 0
		local function moveTo(m, x) local p = m:GetPivot() m:PivotTo(p + Vector3.new(x - dxp - p.X, 0, 0)) end
		moveTo(S1, 1650)
		for i, x in { 1675, 1700, 1725 } do local cc = S1:Clone() cc.Name = "Lamp_S" .. (i + 1) cc.Parent = P moveTo(cc, x) end
	end
end
-- 5e. sol repeint (aucune pièce ajoutée) : bitume #6b6d72, trottoirs #d9d2c3, bordures #b9b2a3, lignes #ffd23f, pelouses #5fbf3f
for _, d in sol:GetDescendants() do if d:IsA("BasePart") then
	if d.Name == "Street" then d.Color = Color3.fromHex("6b6d72") elseif d.Name:match("^Side_") then d.Color = Color3.fromHex("d9d2c3") elseif d.Name:match("^SideWall") then d.Color = Color3.fromHex("f7f3e8") end end end
for _, d in st.Ground:GetDescendants() do if d:IsA("BasePart") then
	if d.Name:match("^Pavement") then d.Color = Color3.fromHex("d9d2c3") elseif d.Name:match("^EdgeLine") then d.Color = Color3.fromHex("ffd23f") elseif d.Name:match("^Kerb") then d.Color = Color3.fromHex("b9b2a3") end end end
for _, d in ng:GetDescendants() do if d:IsA("BasePart") and d.Name:match("^Lawn") then d.Color = Color3.fromHex("5fbf3f") end end
-- 5f. Superette : damier blanc et menthe, murs blancs, frise bleu ciel, tubes Neon blancs, frigo qui luit, grappe de ballons sur la caisse
do
	local m = stores.STORE_Z1_Superette.m
	local I = m.Interior
	for _, t in m.FloorTiles:GetDescendants() do if t:IsA("BasePart") then t.Color = Color3.fromHex("f4f4ef") t.Material = Enum.Material.SmoothPlastic end end
	local fs = I:FindFirstChild("FloorShop") if fs then fs.Color = Color3.fromHex("bee8d2") fs.Material = Enum.Material.SmoothPlastic end
	for _, d in I:GetDescendants() do if d:IsA("BasePart") then
		if d.Name:match("^InnerWall") then d.Color = Color3.fromHex("f7f7f2") d.Material = Enum.Material.SmoothPlastic
		elseif d.Name == "Ceiling" then d.Color = Color3.fromHex("ffffff")
		elseif d.Name:match("^CeilingLight") then d.Color = Color3.fromHex("ffffff") d.Material = Enum.Material.Neon
		elseif d:IsDescendantOf(I.RayonsMuraux) and d.Name:match("Header") then d.Color = Color3.fromHex("59c9f2")
		elseif d.Name == "FridgeGlass" then d.Color = Color3.fromHex("d8f6ff") d.Transparency = 0.35
		elseif d.Name == "Fridge_Back" then d.Color = Color3.fromHex("e8fbff") d.Material = Enum.Material.Neon end
	end end
	local counter = I:FindFirstChild("Counter", true)
	if counter then
		local bm = Instance.new("Model") bm.Name = "Ballons" bm.Parent = I
		local spot = counter.Position + Vector3.new(0, counter.Size.Y / 2 + 0.3, 0)
		mk(bm, "Ballons_Lest", Vector3.new(0.8, 0.6, 0.8), CFrame.new(spot), "f7f3e8")
		for k, c in { "ff78aa", "59c9f2", "ffe296", "bee8d2", "ff78aa" } do
			local off = Vector3.new(math.cos(k * 1.3) * 1.4, 7 + (k % 3) * 0.9, math.sin(k * 1.3) * 1.4)
			local b = mk(bm, "Ballon", Vector3.new(2, 2, 2), CFrame.new(spot + off), c) b.Shape = Enum.PartType.Ball b.CanCollide = false
			mk(bm, "Ficelle", Vector3.new(0.08, 0.08, off.Magnitude - 1), CFrame.lookAt(spot + off / 2, spot + off), "ffffff").CanCollide = false
		end
	end
end
-- 5g. Kiosque : parquet, murs bleu nuit, néons éteints, spots dorés au-dessus des îlots, comptoir en îlot au centre,
--     mur de coques de téléphone, deux écrans allumés au fond
do
	local m = stores.STORE_Z1_Kiosque.m
	local I = m.Interior
	local n = 0
	for _, t in m.FloorTiles:GetDescendants() do if t:IsA("BasePart") then n += 1 t.Material = Enum.Material.WoodPlanks t.Color = Color3.fromHex(n % 2 == 0 and "b98a5a" or "a87a4c") end end
	local fs = I:FindFirstChild("FloorShop") if fs then fs.Material = Enum.Material.WoodPlanks fs.Color = Color3.fromHex("8e6440") end
	for _, d in I:GetDescendants() do if d:IsA("BasePart") then
		if d.Name:match("^InnerWall") then d.Color = Color3.fromHex("1d2747") d.Material = Enum.Material.SmoothPlastic
		elseif d.Name == "Ceiling" then d.Color = Color3.fromHex("26304f")
		elseif d.Name:match("^CeilingLight") then d.Color = Color3.fromHex("2c3658") d.Material = Enum.Material.SmoothPlastic
		elseif d:IsDescendantOf(I.Gondoles_Fond) or d.Name:match("^Shelf_Wall") then
			if d.Name:match("Header") then d.Color = Color3.fromHex("1d2747")
			elseif d.Name:match("Board") or d.Name:match("Top") or d.Name:match("Spine") or d.Name:match("End") or d.Name:match("Back") or d.Name:match("Kick") then d.Color = Color3.fromHex("5a3d2b") d.Material = Enum.Material.Wood end
		end
	end end
	for _, l in I:GetDescendants() do if l:IsA("Light") and l.Parent.Name:match("^CeilingLight") then l.Enabled = false end end
	local piv = m:GetPivot().Position
	local center, best = nil, math.huge
	for _, il in I.Ilots:GetChildren() do local top = il:FindFirstChild("Ilot_Top") if top then
		il.Ilot_Base.Color = Color3.fromHex("5a3d2b") il.Ilot_Base.Material = Enum.Material.Wood top.Color = Color3.fromHex("f2e3c2")
		local dd = (top.Position - Vector3.new(piv.X, top.Position.Y, -55.5 - 52)).Magnitude if dd < best then best = dd center = il end end end
	if center then
		center.Ilot_Base.Size = Vector3.new(14, 2.7, 6.4) center.Ilot_Top.Size = Vector3.new(15, 0.45, 7.4) center.Ilot_Kick.Size = Vector3.new(14.4, 0.4, 6.8)
		center.Ilot_Top.Color = Color3.fromHex("e0b050") center.Ilot_Top.Material = Enum.Material.Metal center.Name = "Comptoir_Ilot"
	end
	local sp = Instance.new("Model") sp.Name = "Spots" sp.Parent = I
	local yC = I.Ceiling.Position.Y - I.Ceiling.Size.Y / 2
	local k = 0
	for _, il in I.Ilots:GetChildren() do local top = il:FindFirstChild("Ilot_Top") if top then
		k += 1
		local s = mk(sp, "Spot", Vector3.new(0.5, 2.2, 2.2), CFrame.new(top.Position.X, yC - 0.25, top.Position.Z) * CFrame.Angles(0, 0, math.pi / 2), "ffd58a", Enum.Material.Neon)
		s.Shape = Enum.PartType.Cylinder
		if k % 2 == 1 then local L = Instance.new("SpotLight") L.Face = Enum.NormalId.Right L.Angle = 60 L.Range = 26 L.Brightness = 2.2 L.Color = Color3.fromHex("ffcf8a") L.Parent = s end
	end end
	local bx0, bx1, _, _, bz0 = aabb(m.Bounds)
	local wm = Instance.new("Model") wm.Name = "MurDeCoques" wm.Parent = I
	local wx = bx1 - 0.4
	mk(wm, "Panneau", Vector3.new(0.3, 9, 22), CFrame.new(wx, 7.45, -85.5), "5a3d2b", Enum.Material.Wood)
	local CASES = { "ff78aa", "59c9f2", "ffe296", "bee8d2", "9b5cf6", "ff8c28", "35c93b", "ffffff" }
	local r = Random.new(5)
	for row = 0, 5 do for col = 0, 12 do mk(wm, "Coque", Vector3.new(0.25, 1.2, 0.7), CFrame.new(wx - 0.25, 4.05 + row * 1.35, -95.5 + col * 1.65), CASES[r:NextInteger(1, #CASES)]) end end
	local scr = Instance.new("Model") scr.Name = "Ecrans" scr.Parent = I
	for j, x in { piv.X - 18, piv.X + 18 } do
		mk(scr, "Ecran_Cadre", Vector3.new(10, 6, 0.4), CFrame.new(x, 11.45, bz0 + 0.5), "111522")
		mk(scr, "Ecran", Vector3.new(9.2, 5.2, 0.1), CFrame.new(x, 11.45, bz0 + 0.75), j == 1 and "3fa9f5" or "ff78aa", Enum.Material.Neon)
	end
end
-- 6. noms pour que le ContractChecker ignore la copie ; 10 ShelfSlot au hasard par magasin, les autres places réservées
local rs = Random.new(2811)
for _, v in { { "STORE_Z1_Superette", "PROTO_Z1_Superette" }, { "STORE_Z1_Kiosque", "PROTO_Z1_Kiosque" } } do
	local m = stores[v[1]].m
	m.Name = v[2]
	local places = m._Places_Colis
	for _, a in m:GetDescendants() do if a:IsA("Attachment") and a.Name:match("^ShelfSlot") and not a:IsDescendantOf(places) then a:Destroy() end end
	local list = places:GetChildren()
	table.sort(list, function(a, b) return a.Name < b.Name end)
	local idx = {} for i = 1, #list do idx[i] = i end
	for i = #idx, 2, -1 do local j = rs:NextInteger(1, i) idx[i], idx[j] = idx[j], idx[i] end
	local keep = {} for kk = 1, math.min(10, #idx) do keep[idx[kk]] = kk end
	for i, p in list do
		local a = p:FindFirstChildOfClass("Attachment")
		if keep[i] then a.Name = string.format("ShelfSlot_%02d", keep[i]) p.Color = Color3.fromHex("ffd23f")
		else a.Name = string.format("PlaceReservee_%03d", i) p.Color = Color3.fromHex("f3e6b5") end
	end
end
-- 7. mannequins R15 : debout et en plein saut devant la porte de la Superette (pieds à 0,45 + 7,2), un dans chaque magasin
do
	local F = Instance.new("Folder") F.Name = "Mannequins" F.Parent = root
	local rig = game:GetService("Players"):CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
	for _, d in rig:GetDescendants() do if d:IsA("LuaSourceContainer") then d:Destroy() end if d:IsA("BasePart") then d.Anchored = true end end
	local function placeM(name, pos, yaw)
		local r = rig:Clone() r.Name = name
		r:PivotTo(CFrame.new(r:GetPivot().Position) * CFrame.Angles(0, yaw or 0, 0))
		local c, s = r:GetBoundingBox()
		r:PivotTo(r:GetPivot() + (pos - Vector3.new(c.X, c.Y - s.Y / 2, c.Z)))
		r.Parent = F
	end
	local dc, ds = stores.STORE_Z1_Superette.m.Door:GetBoundingBox()
	local zf = dc.Z - ds.Z / 2 - 1.2
	placeM("Mannequin_Saut_Porte", Vector3.new(dc.X, 0.45 + 7.2, zf), math.pi)
	placeM("Mannequin_Debout_Porte", Vector3.new(dc.X + 6, 0.5, zf - 1), math.pi)
	placeM("Mannequin_Superette", Vector3.new(1703, 0.45, 72), math.pi)
	placeM("Mannequin_Kiosque", Vector3.new(1690, 0.45, -70), 0)
end
return "zone 1 pilote construite"
