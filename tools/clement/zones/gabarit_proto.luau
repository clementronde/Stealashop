--!nocheck
-- Essai d'emprise ×1,5 du magasin de la zone 1 (28/11, demande de Clément : zones plus longues, magasins plus grands,
-- plus de colis). Construit dans Workspace/_PROTO_GABARIT (z ≈ 1300, loin de la map), trois copies de STORE_Z1_Superette
-- sans tags, attribut Zone ni scripts :
--   Emprise15_A_Aleatoire : emprise ×1,5, plafond gardé (18,45), porte montée à 15 ; 18 gondoles en grille, colis au hasard
--   Emprise15_A_Allees    : idem, gondoles retirées ; 4 lignes de socles (ceux de PLOT_Shop) tous les 7 studs, un colis par socle
--   Emprise15_B_Haut27    : emprise ×1,5, plafond 27,6, porte 17,4 ; rayonnage comme A aléatoire
-- Structure (murs, sol, damier, plafond, façade, vitrine, porte, volet, enseigne, Bounds) : étirée ×1,5 autour du pivot.
-- Meubles : regroupés en blocs (pièces qui se touchent), chaque bloc déplacé sans changer de taille ; ceux contre un mur
-- restent collés au mur. Hauteur : bandes 0,45→11,6 (porte) étirées jusqu'à D, 11,6→18,6 étirées jusqu'à C, au-dessus +C−18,6.
-- Supprime puis refait _PROTO_GABARIT. Ne touche à rien de la map ni d'Assets (seulement des copies).
local CS = game:GetService("CollectionService")
local SRC = workspace.Map.Zone_1.STORE_Z1_Superette
local BOXES = game.ReplicatedStorage.Assets.Boxes
local STAND = game.ReplicatedStorage.Assets.Plots.PLOT_Shop:FindFirstChild("DisplayStand_01", true)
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
local function gondolaGrid(m, comps)
	local piv = m:GetPivot().Position
	local tpl
	for _, c in comps do if has(c, "^Shelf_A_L_Board2$") then tpl = c end end
	local x0, x1, z0, z1 = math.huge, -math.huge, math.huge, -math.huge
	for _, p in tpl.parts do local a = { aabb(p) } x0 = math.min(x0, a[1]) x1 = math.max(x1, a[2]) z0 = math.min(z0, a[5]) z1 = math.max(z1, a[6]) end
	local tc = Vector3.new((x0 + x1) / 2, 0, (z0 + z1) / 2)
	local parts = {} for _, p in tpl.parts do table.insert(parts, p:Clone()) end
	removeComps(comps, function(c) return has(c, "^Shelf_[A-F]_") end)
	local g = Instance.new("Model") g.Name = "Gondoles_Grille" g.Parent = m.Interior
	local n = 0
	for _, gx in { -40, -26, -12, 12, 26, 40 } do for _, gz in { -44, -6, 32 } do
		n += 1
		local d = Vector3.new(piv.X + gx, 0, piv.Z + gz) - tc
		for _, p in parts do local q = p:Clone() q.CFrame += d q.Name = q.Name:gsub("^Shelf_A_", "Shelf_G" .. n .. "_") q.Parent = g end
	end end
end
local function randomBoxes(m, chance)
	local f = Instance.new("Folder") f.Name = "_Boites_Proto" f.Parent = m
	local cap, placed = 0, 0
	for _, p in m.Interior:GetDescendants() do
		if p:IsA("BasePart") and p.Name:match("_Board2$") then
			local s, cf = p.Size, p.CFrame
			local alongX = s.X >= s.Z
			local L = alongX and s.X or s.Z
			local axis = alongX and cf.RightVector or cf.LookVector
			local cnt = math.max(1, math.floor((L - 1) / 4))
			for i = 1, cnt do
				cap += 1
				if rng:NextNumber() < chance then
					local off = -L / 2 + (L - (cnt - 1) * 4) / 2 + (i - 1) * 4
					box(f, Vector3.new(p.Position.X, p.Position.Y + s.Y / 2, p.Position.Z) + axis * off, math.atan2(axis.X, axis.Z))
					placed += 1
				end
			end
		end
	end
	return cap, placed
end
local function standLines(m, comps)
	local piv = m:GetPivot().Position
	removeComps(comps, function(c) return has(c, "^Shelf_[A-F]_") or has(c, "^Shelf_Wall") end)
	local f = Instance.new("Folder") f.Name = "_Boites_Proto" f.Parent = m
	local lines = Instance.new("Model") lines.Name = "Allees_Socles" lines.Parent = m.Interior
	local n = 0
	for _, gx in { -52, -26, 26, 52 } do for gz = -62, 52, 7 do
		local s = STAND:Clone()
		for _, t in CS:GetTags(s) do CS:RemoveTag(s, t) end
		for _, c in s:GetChildren() do if not (c:IsA("Texture") or c:IsA("Decal") or c:IsA("SurfaceAppearance")) then c:Destroy() end end
		s.Anchored = true
		s.CFrame = CFrame.new(piv.X + gx, 0.45 + s.Size.Y / 2, piv.Z + gz)
		n += 1 s.Name = "Socle_" .. n s.Parent = lines
		box(f, Vector3.new(s.Position.X, s.Position.Y + s.Size.Y / 2, s.Position.Z), gx < 0 and math.pi / 2 or -math.pi / 2)
	end end
	return n
end

local old = workspace:FindFirstChild("_PROTO_GABARIT") if old then old:Destroy() end
local root = Instance.new("Folder") root.Name = "_PROTO_GABARIT" root.Parent = workspace
local g = Instance.new("Part") g.Name = "Sol_Proto" g.Anchored = true g.Size = Vector3.new(460, 1, 300) g.Position = Vector3.new(210, -0.5, 1270)
g.Color = Color3.fromRGB(70, 70, 110) g.Material = Enum.Material.SmoothPlastic g.Parent = root
local report = {}
local function make(name, C, D, x, kind)
	local m = SRC:Clone() strip(m) m.Name = name m.Parent = root
	local comps = widen(m, 1.5)
	local info
	if kind == "allees" then info = standLines(m, comps) .. " colis sur socles" raise(m, C, D)
	else gondolaGrid(m, comps) raise(m, C, D) local cap, placed = randomBoxes(m, 0.3) info = cap .. " places, " .. placed .. " colis" end
	m:PivotTo(CFrame.new(x, 0, 1300))
	table.insert(report, name .. " : " .. info)
	task.wait()
end
make("Emprise15_A_Aleatoire", 18.6, 15, 74, "aleatoire")
make("Emprise15_A_Allees", 18.6, 15, 209, "allees")
make("Emprise15_B_Haut27", 27.6, 17.4, 344, "aleatoire")
-- Mannequins R15 : devant la porte, en plein saut (pieds à 0,45 + JumpHeight 7,2), à l'entrée à l'intérieur
local rig = game:GetService("Players"):CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
for _, d in rig:GetDescendants() do if d:IsA("LuaSourceContainer") then d:Destroy() end if d:IsA("BasePart") then d.Anchored = true end end
local function place(name, pos)
	local r = rig:Clone() r.Name = name
	local c, s = r:GetBoundingBox()
	r:PivotTo(r:GetPivot() + (pos - Vector3.new(c.X, c.Y - s.Y / 2, c.Z)))
	r.Parent = root
end
for _, v in { { "Emprise15_A_Aleatoire", 74 }, { "Emprise15_A_Allees", 209 }, { "Emprise15_B_Haut27", 344 } } do
	local dc, ds = root[v[1]].Door:GetBoundingBox()
	local zf = dc.Z - ds.Z / 2 - 1.2
	place(v[1] .. "_Mannequin_Debout", Vector3.new(dc.X + 7, 0.05, zf))
	place(v[1] .. "_Mannequin_Saut", Vector3.new(dc.X, 0.45 + 7.2, zf))
	place(v[1] .. "_Mannequin_Interieur", Vector3.new(v[2] - 6, 0.45, 1242))
end
return table.concat(report, "\n")
