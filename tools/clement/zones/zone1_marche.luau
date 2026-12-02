--!nocheck
-- zone1_marche.luau — zone 1 « le marché » (méthode de Clément du 01/12 : une zone à la fois, repasse complète).
-- Pilote : Workspace/_PROTO_ZONE1_LONG (200 studs de long, 240 entre façades après zone1_long_elargir240.luau).
-- Tout va dans <pilote>/Marche ; relançable. Les trottoirs font 54,8 studs (z 65,3..120) :
--   z 65,3..71   couloir libre le long de la bordure (on y court aussi) ;
--   z ≈ 75       arbres d'alignement en bacs (arbres Yasu de la map) et bancs tournés vers la rue ;
--   z ≈ 86       rangée d'étals tournés vers la rue (table en planches, store rayé en tissu, cagettes, ardoise) ;
--   z 92..120    allée des clients, terrasses devant les maisons, abri à caddies, détails.
-- Couloirs libres : de la bordure à chaque vitrine, porte et présentoir des deux magasins (lus sur les modèles,
-- marge de 4 studs) : rien n'y est posé, pour casser et entrer sans obstacle.
-- Guirlandes de fanions au-dessus de la chaussée (16,5 studs, la course reste libre). Matériaux : planches, tissu,
-- métal. Petit décor sans ombre. Sans script, tag ni Highlight.
local P = _G.Z1M or {}
local L = workspace[P.NAME or "_PROTO_ZONE1_LONG"]
local OX = L:GetAttribute("OX") or 2400
local LEN = L:GetAttribute("LEN") or 200
local FAC = L:GetAttribute("FACADE") or 120
local old = L:FindFirstChild("Marche") if old then old:Destroy() end
local ROOT = Instance.new("Folder") ROOT.Name = "Marche" ROOT.Parent = L
local function hex(h) return Color3.fromHex(h) end
local function part(parent, name, size, cf, color, opt)
	opt = opt or {}
	local p = Instance.new(opt.wedge and "WedgePart" or "Part")
	p.Name = name p.Size = size p.CFrame = typeof(cf) == "Vector3" and CFrame.new(cf) or cf p.Color = color
	p.Material = opt.mat or Enum.Material.Plastic
	if opt.shape then p.Shape = opt.shape end
	p.Anchored = true p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth
	p.CastShadow = opt.shadow == true
	p.CanCollide = opt.collide ~= false
	p.Parent = parent
	return p
end
local function W(x, y, z) return Vector3.new(OX + x, y, z) end
local function label(p, text, face, color, font)
	local g = Instance.new("SurfaceGui")
	g.Face = face g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud = 30 g.MaxDistance = 90 g.LightInfluence = 0.2
	g.Parent = p
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1) t.BackgroundTransparency = 1
	t.Text = text t.TextScaled = true t.TextWrapped = true t.Font = font or Enum.Font.Kalam t.TextColor3 = color t.Parent = g
end
local WOOD, WOOD_D = hex("b07a45"), hex("7a5230")
local Y0 = 0.48 -- dessus des dalles

-- couloirs libres, lus sur les magasins (x de la map), côté nord (+1) et sud (-1)
local FREE = { [1] = {}, [-1] = {} }
for _, s in { "PROTO_Z1_Superette", "PROTO_Z1_Kiosque" } do
	local M = L:FindFirstChild(s)
	if M then
		for _, nm in { "Window", "Door", "Showcase" } do
			local p = M:FindFirstChild(nm)
			if p then
				local cf, sz
				if p:IsA("BasePart") then cf, sz = p.CFrame, p.Size else cf, sz = p:GetBoundingBox() end
				local side = cf.Z > 0 and 1 or -1
				table.insert(FREE[side], { cf.X - sz.X / 2 - OX - 4, cf.X + sz.X / 2 - OX + 4 })
			end
		end
	end
end
local function isFree(side, x0, x1)
	for _, r in FREE[side] do if x1 > r[1] and x0 < r[2] then return false end end
	return true
end

-- 1. étals, tournés vers la rue
local GOODS = {
	{ "APPLES $1", hex("e8443a"), "ball" }, { "ORANGES $2", hex("ff9f1c"), "ball" }, { "BANANAS", hex("ffd23f"), "long" },
	{ "FRESH VEG", hex("3fae49"), "ball" }, { "BREAD", hex("d9a05b"), "long" }, { "FLOWERS", hex("ff6fa8"), "ball" },
	{ "CHEESE", hex("ffd86b"), "block" }, { "BERRIES", hex("8e3bd6"), "ball" }, { "LEMONS", hex("fff06a"), "ball" },
	{ "HONEY", hex("e8a53a"), "block" },
}
local STRIPES = { hex("e8443a"), hex("2f6fa3"), hex("3fae49"), hex("ff9f1c"), hex("8e5cd6") }
local nStall = 0
local function stall(side, x, zAbs)
	nStall += 1
	local g = GOODS[(nStall - 1) % #GOODS + 1]
	local stc = STRIPES[(nStall - 1) % #STRIPES + 1]
	local m = Instance.new("Model") m.Name = "Etal_" .. nStall
	local zc = side * zAbs
	part(m, "Table", Vector3.new(8, 0.5, 3.6), W(x, Y0 + 3, zc), WOOD, { mat = Enum.Material.WoodPlanks, shadow = true })
	part(m, "Table_Face", Vector3.new(8, 2.4, 0.3), W(x, Y0 + 1.6, zc - side * 1.65), WOOD_D, { mat = Enum.Material.WoodPlanks })
	for _, dx in { -3.7, 3.7 } do for _, dz in { -1.5, 1.5 } do part(m, "Pied", Vector3.new(0.4, 3, 0.4), W(x + dx, Y0 + 1.5, zc + dz), WOOD_D) end end
	for _, dx in { -3.9, 3.9 } do part(m, "Montant", Vector3.new(0.3, 7.2, 0.3), W(x + dx, Y0 + 3.6, zc + side * 1.7), WOOD_D) end
	for i = 1, 6 do
		local sx = x - 4.2 + (i - 0.5) * 1.4
		part(m, "Store", Vector3.new(1.4, 0.12, 4.6), CFrame.new(W(sx, Y0 + 7.2, zc)) * CFrame.Angles(math.rad(-18) * side, 0, 0), i % 2 == 0 and hex("f7f7f2") or stc, { mat = Enum.Material.Fabric, collide = false })
	end
	for k = -1, 1 do
		local cx = x + k * 2.6
		part(m, "Cagette", Vector3.new(2.3, 0.7, 2.4), W(cx, Y0 + 3.6, zc + side * 0.2), hex("c98a4b"), { mat = Enum.Material.WoodPlanks })
		local col = (k == 0 and nStall % 3 == 0) and hex("f2b45a") or g[2]
		if g[3] == "ball" then
			for a = -1, 1, 2 do for b = -1, 1, 2 do
				part(m, "Fruit", Vector3.new(0.8, 0.8, 0.8), W(cx + a * 0.5, Y0 + 4.3, zc + side * 0.2 + b * 0.5), col, { shape = Enum.PartType.Ball, mat = Enum.Material.SmoothPlastic, collide = false })
			end end
		elseif g[3] == "long" then
			for a = -1, 1 do part(m, "Marchandise", Vector3.new(1.8, 0.5, 0.6), CFrame.new(W(cx, Y0 + 4.2, zc + side * 0.2 + a * 0.65)) * CFrame.Angles(0, math.rad(a * 8), 0), col, { mat = Enum.Material.SmoothPlastic, collide = false }) end
		else
			for a = -1, 1, 2 do part(m, "Marchandise", Vector3.new(0.9, 0.7, 1.6), W(cx + a * 0.5, Y0 + 4.3, zc + side * 0.2), col, { mat = Enum.Material.SmoothPlastic, collide = false }) end
		end
	end
	local sign = part(m, "Ardoise", Vector3.new(4.2, 1.4, 0.15), W(x, Y0 + 5.6, zc - side * 2.0), hex("23272b"), { mat = Enum.Material.SmoothPlastic, collide = false })
	label(sign, g[1], side > 0 and Enum.NormalId.Front or Enum.NormalId.Back, hex("fffaf0"))
	m.Parent = ROOT
end
for _, side in { 1, -1 } do
	for x = 40, LEN + 22, 11 do
		if isFree(side, x - 5, x + 5) then stall(side, x, 86) end
	end
end
-- 1 bis. seconde rangée (z ≈ 102), décalée de 5,5 : copies des étals de la 1re, teinte de la marchandise décalée,
-- d'autres produits sur les ardoises ; elle s'arrête avant les terrasses des maisons de sortie (x < SB - 3)
do
	local NEW = { "PEACHES", "CARROTS", "PLUMS", "MELONS", "PEARS", "OLIVES", "CHERRIES", "GRAPES", "TOMATOES", "EGGS", "JAM", "HERBS" }
	local SB0 = 155 + (LEN - 132) / 2
	local list, k, i = {}, 0, 0
	for _, m in ROOT:GetChildren() do if m.Name:match("^Etal_%d+$") then table.insert(list, m) end end
	for _, m in list do
		k += 1
		local cf = m:GetBoundingBox()
		local side = cf.Z > 0 and 1 or -1
		local x = cf.X - OX + 5.5
		if isFree(side, x - 5, x + 5) and x < SB0 - 3 and x > 36 then
			local c = m:Clone() c.Name = "Etal_R2_" .. k
			c:PivotTo(c:GetPivot() + Vector3.new(5.5, 0, side * 16))
			for _, d in c:GetDescendants() do
				if d:IsA("BasePart") and (d.Name == "Fruit" or d.Name == "Marchandise") then local h, sa, v = d.Color:ToHSV() d.Color = Color3.fromHSV((h + 0.17) % 1, sa, v) end
			end
			i += 1
			local t = c:FindFirstChild("Ardoise") and c.Ardoise:FindFirstChildWhichIsA("SurfaceGui")
			t = t and t:FindFirstChildWhichIsA("TextLabel")
			if t then t.Text = NEW[(i - 1) % #NEW + 1] end
			c.Parent = ROOT
			nStall += 1
		end
	end
end
task.wait()

-- 2. arbres d'alignement en bacs et bancs, entre le couloir libre et les étals (z ≈ 75)
local tree = workspace.Map.Zone_1.Neighborhood_Zone1.Parks:FindFirstChild("BigTree_1")
local bench = workspace.Map.Hub.Garden.Decor.Terraces:FindFirstChild("ENV_Prop_Bench")
local nTree, nBench = 0, 0
local function clean(m) for _, d in m:GetDescendants() do if d:IsA("LuaSourceContainer") then d:Destroy() else for _, t in d:GetTags() do d:RemoveTag(t) end end end return m end
for _, side in { 1, -1 } do
	local k = 0
	for x = 44, LEN + 20, 22 do
		k += 1
		if isFree(side, x - 4, x + 4) then
			if tree then
				local zc = side * 75.5
				part(ROOT, "Bac_Arbre", Vector3.new(4.4, 1.2, 4.4), W(x, Y0 + 0.6, zc), hex("8a8f99"))
				part(ROOT, "Bac_Terre", Vector3.new(3.8, 0.2, 3.8), W(x, Y0 + 1.25, zc), hex("6b4a2e"), { collide = false })
				local c = clean(tree:Clone()) c.Name = "Arbre_Alignement"
				local _, s0 = c:GetBoundingBox() c:ScaleTo(c:GetScale() * 15 / s0.Y)
				local cf, s = c:GetBoundingBox()
				local off = cf:ToObjectSpace(c:GetPivot())
				c:PivotTo(CFrame.new(W(x, Y0 + 1.35 + s.Y / 2, zc)) * CFrame.Angles(0, math.rad(k * 53), 0) * off)
				c.Parent = ROOT
				nTree += 1
			end
		end
		local bx = x + 11
		if bench and k % 2 == 0 and isFree(side, bx - 3, bx + 3) and bx < LEN + 25 then
			local b = clean(bench:Clone()) b.Name = "Banc"
			for _, d in b:GetDescendants() do if d:IsA("BasePart") then d.CastShadow = false end end
			local bcf, bs = b:GetBoundingBox()
			local off = bcf:ToObjectSpace(b:GetPivot())
			b:PivotTo(CFrame.new(W(bx, Y0 + bs.Y / 2, side * 75.5)) * CFrame.Angles(0, side > 0 and 0 or math.pi, 0) * off)
			b.Parent = ROOT
			nBench += 1
		end
	end
end
task.wait()

-- 3. guirlandes de fanions au-dessus de la chaussée
do
	local m = Instance.new("Model") m.Name = "Fanions"
	local COLS = { hex("e8443a"), hex("ffd23f"), hex("2f6fa3"), hex("3fae49"), hex("ff6fa8"), hex("f7f7f2") }
	for _, x in { 55, 95, 165, 205 } do
		local z0, z1, h = -76, 76, 16.5
		part(m, "Corde", Vector3.new(0.12, 0.12, z1 - z0), W(x, h, 0), hex("3a3a3a"), { mat = Enum.Material.SmoothPlastic, collide = false })
		local k = 0
		for z = z0 + 3, z1 - 3, 4 do
			k += 1
			part(m, "Fanion", Vector3.new(0.08, 1.6, 1.6), CFrame.new(W(x, h - 0.8, z)) * CFrame.Angles(math.rad(180), 0, 0), COLS[(k - 1) % #COLS + 1], { wedge = true, mat = Enum.Material.Fabric, collide = false })
		end
		-- deux mâts au bord des trottoirs pour tenir la corde
		for _, s in { -1, 1 } do part(m, "Mat_Fanions", Vector3.new(0.5, 17.4, 0.5), W(x, 8.7, s * 76.4), hex("f7f7f2"), { mat = Enum.Material.SmoothPlastic }) end
	end
	m.Parent = ROOT
end

-- 4. caddies : abri devant le Mini Mart, à côté de la porte, et deux caddies laissés
local function caddie(name, cf)
	local m = Instance.new("Model") m.Name = name
	local MET, RED = hex("c9d1d9"), hex("e8443a")
	local function p(n, size, off, col, opt) return part(m, n, size, cf * off, col or MET, opt or { mat = Enum.Material.Metal, collide = false }) end
	p("Panier_Fond", Vector3.new(2.2, 0.15, 3.2), CFrame.new(0, 2.2, 0))
	p("Panier_G", Vector3.new(0.12, 1.6, 3.2), CFrame.new(-1.05, 3.0, 0))
	p("Panier_D", Vector3.new(0.12, 1.6, 3.2), CFrame.new(1.05, 3.0, 0))
	p("Panier_Av", Vector3.new(2.2, 1.6, 0.12), CFrame.new(0, 3.0, -1.55))
	p("Panier_Ar", Vector3.new(2.2, 1.8, 0.12), CFrame.new(0, 3.1, 1.55))
	p("Chassis", Vector3.new(1.6, 0.15, 2.8), CFrame.new(0, 0.7, 0))
	for _, z in { -1.2, 1.2 } do p("Montant", Vector3.new(0.12, 1.5, 0.12), CFrame.new(0, 1.45, z)) end
	p("Poignee", Vector3.new(2.3, 0.3, 0.3), CFrame.new(0, 4.2, 1.75), RED, { mat = Enum.Material.SmoothPlastic, collide = false })
	for _, a in { { -0.7, -1.2 }, { 0.7, -1.2 }, { -0.7, 1.2 }, { 0.7, 1.2 } } do
		p("Roue", Vector3.new(0.25, 0.6, 0.6), CFrame.new(a[1], 0.3, a[2]), hex("2b2f33"), { shape = Enum.PartType.Cylinder, mat = Enum.Material.SmoothPlastic, collide = false })
	end
	m.Parent = ROOT
end
do
	local door
	for _, r in FREE[1] do if not door or r[1] > door[1] then door = r end end -- la porte du Mini Mart est le couloir le plus à l'est
	local x0, z = (door and door[2] or 170) + 5, FAC - 7
	local m = Instance.new("Model") m.Name = "Abri_Caddies"
	part(m, "Abri_Toit", Vector3.new(8, 0.3, 4.4), W(x0, Y0 + 6, z), hex("2f6fa3"), { mat = Enum.Material.SmoothPlastic })
	for _, dx in { -3.8, 3.8 } do for _, dz in { -2, 2 } do part(m, "Abri_Poteau", Vector3.new(0.25, 6, 0.25), W(x0 + dx, Y0 + 3, z + dz), hex("c9d1d9"), { mat = Enum.Material.Metal }) end end
	m.Parent = ROOT
	for i = 0, 2 do caddie("Caddie_Abri_" .. (i + 1), CFrame.new(W(x0 - 2 + i * 1.6, Y0, z)) * CFrame.Angles(0, math.rad(90), 0)) end
	caddie("Caddie_Laisse_1", CFrame.new(W(LEN * 0.55, Y0, -96)) * CFrame.Angles(0, math.rad(25), 0))
	caddie("Caddie_Laisse_2", CFrame.new(W(LEN * 0.3, Y0, 97)) * CFrame.Angles(0, math.rad(-140), 0))
end
task.wait()

-- 5. terrasse devant le café (sud, maisons de sortie) et terrasse devant la boulangerie (nord)
local function terrasse(name, x0, side, col)
	local m = Instance.new("Model") m.Name = name
	for _, x in { x0, x0 + 9 } do
		local zc = side * (FAC - 8)
		part(m, "Table_Pied", Vector3.new(0.4, 2.6, 0.4), W(x, Y0 + 1.3, zc), hex("2b2f33"))
		part(m, "Table", Vector3.new(0.2, 2.6, 2.6), CFrame.new(W(x, Y0 + 2.7, zc)) * CFrame.Angles(0, 0, math.rad(90)), hex("f7f7f2"), { shape = Enum.PartType.Cylinder, mat = Enum.Material.SmoothPlastic })
		for _, d in { -1.9, 1.9 } do
			part(m, "Chaise", Vector3.new(1.4, 0.3, 1.4), W(x + d, Y0 + 1.6, zc), col, { mat = Enum.Material.SmoothPlastic })
			part(m, "Chaise_Dos", Vector3.new(0.25, 1.6, 1.4), W(x + d * 1.38, Y0 + 2.5, zc), col, { mat = Enum.Material.SmoothPlastic })
			part(m, "Chaise_Pied", Vector3.new(0.3, 1.5, 0.3), W(x + d, Y0 + 0.75, zc), hex("2b2f33"))
		end
		part(m, "Parasol_Mat", Vector3.new(0.3, 7.5, 0.3), W(x, Y0 + 3.75, zc), hex("f7f7f2"), { mat = Enum.Material.SmoothPlastic })
		for k, r in ipairs({ 6, 4.4, 2.6 }) do
			part(m, "Parasol", Vector3.new(0.35, r, r), CFrame.new(W(x, Y0 + 7.2 + k * 0.35, zc)) * CFrame.Angles(0, 0, math.rad(90)), (k % 2 == 1) and col or hex("f7f7f2"), { shape = Enum.PartType.Cylinder, mat = Enum.Material.Fabric, collide = false })
		end
	end
	m.Parent = ROOT
end
local SB = 155 + (LEN - 132) / 2
terrasse("Terrasse_Cafe", SB + 4, -1, hex("cdb8ee"))
terrasse("Terrasse_Boulangerie", SB + 4, 1, hex("ffb3c1"))

-- 6. micro-détails : poubelles le long du couloir, pigeons du square, ardoises sur pied
do
	local m = Instance.new("Model") m.Name = "Details"
	for _, side in { 1, -1 } do
		for x = 60, LEN, 50 do
			if isFree(side, x - 2, x + 2) then
				part(m, "Poubelle", Vector3.new(1.6, 2.6, 1.6), W(x, Y0 + 1.3, side * 72), hex("3f9a76"), { mat = Enum.Material.SmoothPlastic })
				part(m, "Poubelle_Couvercle", Vector3.new(1.9, 0.3, 1.9), W(x, Y0 + 2.75, side * 72), hex("2b6b52"), { mat = Enum.Material.SmoothPlastic })
			end
		end
	end
	local sq = L:FindFirstChild("Decor_Allonge") and L.Decor_Allonge:FindFirstChild("Square_N")
	if sq and sq:FindFirstChild("Dalles") then
		local d = sq.Dalles
		for i, o in ipairs({ { -6, 3 }, { -5, 4.5 }, { 7, -2 }, { 8, -3.2 }, { 1, 9 } }) do
			local body = part(m, "Pigeon", Vector3.new(0.8, 0.6, 0.5), CFrame.new(d.Position + Vector3.new(o[1], d.Size.Y / 2 + 0.3, o[2] - 6)) * CFrame.Angles(0, math.rad(i * 70), 0), hex("8a8f99"), { mat = Enum.Material.SmoothPlastic, collide = false })
			part(m, "Pigeon_Tete", Vector3.new(0.35, 0.35, 0.35), body.CFrame * CFrame.new(0.45, 0.3, 0), hex("5b6b7a"), { mat = Enum.Material.SmoothPlastic, collide = false })
		end
	end
	for _, a in { { 34, 70, "MARKET TODAY" }, { 34, -70, "MARKET" }, { LEN + 24, -70, "2 FOR $3" } } do
		local s = a[2] > 0 and 1 or -1
		local b = part(m, "Ardoise_Pied", Vector3.new(2.4, 3.2, 0.2), CFrame.new(W(a[1], Y0 + 1.6, a[2])) * CFrame.Angles(math.rad(-10) * s, 0, 0), hex("23272b"), { mat = Enum.Material.SmoothPlastic })
		part(m, "Ardoise_Cadre", Vector3.new(2.7, 0.3, 0.3), CFrame.new(W(a[1], Y0 + 3.2, a[2])) * CFrame.Angles(math.rad(-10) * s, 0, 0), WOOD, { mat = Enum.Material.WoodPlanks })
		label(b, a[3], s > 0 and Enum.NormalId.Front or Enum.NormalId.Back, hex("fffaf0"))
	end
	m.Parent = ROOT
end

-- 7. textes à changer (repasse du 01/12)
local changed = {}
for _, d in L:GetDescendants() do
	if d:IsA("TextLabel") then
		if d.Text == "FIRST HEIST STREET" then d.Text = "MARKET STREET" table.insert(changed, "FIRST HEIST STREET → MARKET STREET")
		elseif d.Text == "TO LONDON" then d.Text = "TO THE HARBOR" table.insert(changed, "TO LONDON → TO THE HARBOR") end
	end
end
local n = 0 for _, d in ROOT:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
local road = 0
for _, d in ROOT:GetDescendants() do if d:IsA("BasePart") and math.abs(d.Position.Z) - d.Size.Z / 2 < 64.4 and d.Position.Y < 12 then road += 1 end end
return string.format("Marché : %d étals, %d arbres, %d bancs, %d pièces ; sur la chaussée sous 12 studs : %d ; textes : %s", nStall, nTree, nBench, n, road, table.concat(changed, ", "))
