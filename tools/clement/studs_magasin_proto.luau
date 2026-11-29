-- Steal a Shop, chef 3D (29/11) : magasin d'essai à tenons (demande de Clément : « fais-moi un shop avec les différentes
-- textures »). À lancer en Edit, une fois par version : changer VERSION en tête (Studs, T01, T02, T04, T06, FineRelief).
-- Copie la façade et 32 studs d'intérieur de ServerStorage/Assets/Stores/STORE_Z1_Superette dans
-- Workspace/_PROTO_STUDS/Magasin/PROTO_Superette_<VERSION>, sans tag ni script, loin de la map (y 600).
-- Taille des tenons par rôle : sol 1 stud, murs 0,5, objets (auvent, rayons, décor) 0,25.
-- Textures d'aperçu dans le dossier content local de Studio : rbxasset://textures/StealAShopStuds/ (rien n'est publié).
-- Toutes les versions T0x en objets Texture sur les 6 faces : T01 et T02 en calques transparents (T0x_calque_16x16.png,
-- tuile de 16 × 16 tenons ; en MaterialVariant, la texture locale ne chargeait pas et la pièce sortait sombre et plate),
-- T04 et T06 en tuiles de 4 × 4 tenons. Bordure de couleur : soubassement, cadre d'enseigne et bord du trottoir.
-- Un bloc Temoin 3 × 3 × 3 à côté de chaque version, pour vérifier que le motif se lit.
local VERSION = "Studs"
local ORDER = { Studs = 0, T01 = 1, T02 = 2, T04 = 3, T06 = 4, FineRelief = 5 }
local BORDER = Color3.fromHex("F2D27A") -- bordure sable dorée, comme les liserés des maps de Clément

local CS = game:GetService("CollectionService")
local src = game.ServerStorage.Assets.Stores.STORE_Z1_Superette
local folder = workspace._PROTO_STUDS:FindFirstChild("Magasin")
local name = "PROTO_Superette_" .. VERSION
local old = folder:FindFirstChild(name)
if old then old:Destroy() end

local m = src:Clone()
m.Name = name
local piv = m:GetPivot()
local zmin = math.huge
for _, p in m:GetDescendants() do
	if p:IsA("BasePart") then zmin = math.min(zmin, piv:PointToObjectSpace(p.Position).Z) end
end
-- façade et un bout d'intérieur : coupe à 32 studs de l'avant (−Z). Une pièce entièrement au-delà est retirée ; une
-- pièce droite qui traverse la coupe (sol, murs latéraux) est raccourcie jusqu'à la coupe au lieu d'être retirée.
local CUT = zmin + 32
for _, p in m:GetDescendants() do
	if p:IsA("BasePart") then
		local rel = piv:ToObjectSpace(p.CFrame)
		local zAxis = rel:VectorToWorldSpace(Vector3.zAxis)
		local half = math.abs(rel:VectorToWorldSpace(Vector3.xAxis).Z) * p.Size.X / 2 + math.abs(rel:VectorToWorldSpace(Vector3.yAxis).Z) * p.Size.Y / 2 + math.abs(zAxis.Z) * p.Size.Z / 2
		local z0, z1 = rel.Position.Z - half, rel.Position.Z + half
		if z0 > CUT then
			p:Destroy()
		elseif z1 > CUT then
			if p:IsA("Part") and math.abs(zAxis.Z) > 0.999 then
				local keep = CUT - z0
				p.Size = Vector3.new(p.Size.X, p.Size.Y, keep)
				p.CFrame = piv * (rel + Vector3.new(0, 0, (z0 + keep / 2) - rel.Position.Z))
			elseif rel.Position.Z > CUT then
				p:Destroy()
			end
		end
	end
end
for _, d in m:GetDescendants() do
	if d:IsA("LuaSourceContainer") or d:IsA("ProximityPrompt") then d:Destroy() end
	if d:IsA("Highlight") then d.Enabled = false end -- L-557 : jamais de Highlight allumé dans un prototype du Workspace
end
for _, d in { m, table.unpack(m:GetDescendants()) } do
	for _, t in CS:GetTags(d) do CS:RemoveTag(d, t) end
end
for _, n in { "Bounds", "WindowFractured" } do
	local c = m:FindFirstChild(n)
	if c then c:Destroy() end
end

local ROLE = { Floor = "Sol", FloorTiles = "Sol", Facade = "Mur", UpperFloors = "Mur", Roof = "Mur", Reserve = "Mur" }
local function roleOf(p: BasePart): string
	local top = p
	while top.Parent ~= m do top = top.Parent end
	return ROLE[top.Name] or "Fin"
end
local TENON = { Sol = 1, Mur = 0.5, Fin = 0.25 }
local VARIANT_STUDS = { Sol = "Studs", Mur = "StudsSmall", Fin = "StudsFine" }
local TILE = { T01 = { "T01_calque_16x16.png", 16 }, T02 = { "T02_calque_16x16.png", 16 }, T04 = { "T04_4x4.png", 4 }, T06 = { "T06_4x4.png", 4 } }

local function addTextures(p: BasePart, file: string, size: number)
	for _, face in Enum.NormalId:GetEnumItems() do
		local t = Instance.new("Texture")
		t.Name = "Tenons_" .. face.Name
		t.Face = face
		t.Texture = "rbxasset://textures/StealAShopStuds/" .. file
		t.StudsPerTileU = size
		t.StudsPerTileV = size
		t.Parent = p
	end
end

local count = 0
for _, p in m:GetDescendants() do
	if p:IsA("BasePart") then
		p.Anchored = true
		local skip = p.Transparency > 0 or p.Material == Enum.Material.Glass or p.Material == Enum.Material.Neon
			or p.Material == Enum.Material.ForceField or (p:IsA("MeshPart") and p.Parent.Name == "Interior")
		if not skip then
			local role = roleOf(p)
			local border = p.Name:match("^Plinth") or p.Name:match("^SignBorder")
			if border then p.Color = BORDER end
			if VERSION == "Studs" then
				p.Material = Enum.Material.Plastic; p.MaterialVariant = VARIANT_STUDS[role]
			elseif TILE[VERSION] then
				p.Material = Enum.Material.SmoothPlastic; p.MaterialVariant = ""
				if p:IsA("Part") or p:IsA("MeshPart") then addTextures(p, TILE[VERSION][1], TENON[role] * TILE[VERSION][2]) end
			elseif VERSION == "FineRelief" then
				p.Material = Enum.Material.Plastic; p.MaterialVariant = "StudsFineRelief"
			end
			count += 1
		end
	end
end

-- trottoir devant la façade, avec une bordure de couleur au bord de la chaussée
local cf, size = m:GetBoundingBox()
local front = piv * CFrame.new(0, 0, zmin)
local function slab(nm: string, w: number, d: number, h: number, z: number, color: Color3, role: string)
	local s = Instance.new("Part")
	s.Name = nm
	s.Anchored = true
	s.Size = Vector3.new(w, h, d)
	s.CFrame = front * CFrame.new(0, h / 2 - 0.4, z)
	s.Color = color
	s.Parent = m
	if VERSION == "Studs" then s.Material = Enum.Material.Plastic; s.MaterialVariant = VARIANT_STUDS[role]
	elseif TILE[VERSION] then s.Material = Enum.Material.SmoothPlastic; addTextures(s, TILE[VERSION][1], TENON[role] * TILE[VERSION][2])
	else s.Material = Enum.Material.Plastic; s.MaterialVariant = "StudsFineRelief" end
	return s
end
-- le trottoir part du mur de façade (et non de l'auvent, qui dépasse) : sinon un vide se voit entre les deux
local wallZ = math.huge
local facade = m:FindFirstChild("Facade")
for _, p in (if facade then facade:GetDescendants() else {}) do
	if p:IsA("BasePart") and p.Transparency == 0 then
		local rel = piv:ToObjectSpace(p.CFrame)
		local half = math.abs(rel:VectorToWorldSpace(Vector3.xAxis).Z) * p.Size.X / 2 + math.abs(rel:VectorToWorldSpace(Vector3.yAxis).Z) * p.Size.Y / 2 + math.abs(rel:VectorToWorldSpace(Vector3.zAxis).Z) * p.Size.Z / 2
		wallZ = math.min(wallZ, rel.Position.Z - half)
	end
end
if wallZ == math.huge then wallZ = zmin end
local back = wallZ - zmin -- 0 ou plus : le mur est en retrait de l'avant du modèle
slab("Trottoir", size.X, 12 + back, 0.5, (back - 12) / 2, Color3.fromHex("C9CDD6"), "Sol")
slab("Bordure", size.X, 1.2, 0.7, -12.6, BORDER, "Sol")

-- bloc témoin 3 × 3 × 3, rôle Mur, pour vérifier le motif sur une pièce simple
local temoin = slab("Temoin", 3, 3, 3, -9, Color3.fromHex("E6D3B3"), "Mur")
temoin.CFrame = front * CFrame.new(-20, 1.5, -9)

m.Parent = folder
m:PivotTo(CFrame.new(300 + ORDER[VERSION] * 95, 600, 700) * CFrame.Angles(0, math.pi, 0)) -- façade vers +Z, vers le point de vue
print(("[studs_magasin_proto] %s : %d pièces habillées"):format(name, count))
