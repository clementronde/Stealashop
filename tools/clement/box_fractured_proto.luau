-- Steal a Shop, chef 3D (29/11) : colis pré-fracturé, pilote sur BOX_Rare (demande de Clément : ouvrir les colis
-- « comme la casse des vitrines », avec de vrais morceaux du colis). À lancer en Edit. Relançable.
-- Construit Workspace/_PROTO_STUDS/Colis/ :
--   - PROTO_Rare_copie : la caisse d'origine (copie, pour comparer) ;
--   - PROTO_Rare_Fractured (futur BOX_Rare_Fractured) : 16 morceaux Shard_01 à Shard_16 (Parts simples, creusables par FragmentAsync), même taille,
--     même pivot (bas au centre, avant −Z),
--     mêmes couleurs et matière que ReplicatedStorage/Assets/Boxes/BOX_Rare, ancrés, sans collision ;
--     visibles : le modèle est à part (ReplicatedStorage/Assets/Boxes/Fractured une fois validé) et remplace le colis à l'ouverture ;
--   - PROTO_Rare_Fractured_Eclate : la même, morceaux écartés, pour lire les pièces une à une.
-- Rien n'est mis dans Assets tant que Clément n'a pas validé.
-- Noms d'essai PROTO_Rare_* : un nom en BOX_ dans Workspace est lu par le ContractChecker comme un colis normal
-- (5 enfants manquants). Le vrai nom BOX_Rare_Fractured se pose au rangement dans Assets/Boxes/Fractured, après validation
-- et une fois le modèle BoxFractured ajouté à Contract/Models.luau.

local src = game.ReplicatedStorage.Assets.Boxes.BOX_Rare
local root = workspace:FindFirstChild("_PROTO_STUDS")
local folder = root:FindFirstChild("Colis")
if folder then folder:Destroy() end
folder = Instance.new("Folder")
folder.Name = "Colis"

local function col(name: string, fallback: string): Color3
	local p = src:FindFirstChild(name, true)
	return if p and p:IsA("BasePart") then p.Color else Color3.fromHex(fallback)
end
local C = {
	Body = col("Body", "C98A4B"),
	Planks = col("Planks", "D69A5A"),
	Posts = col("Posts", "9C6332"),
	Tint = col("Tint", "2F9BFF"),
	Slab = Color3.fromHex("B07640"),
	Battens = Color3.fromHex("8A5428"),
}

local shards = {}
local function shard(kind: string, size: Vector3, pos: Vector3, color: Color3, material: Enum.Material)
	table.insert(shards, { kind = kind, size = size, pos = pos, color = color, material = material })
end
local W = Enum.Material.Wood

-- Décision du Chef de projet (29/11) : 16 morceaux en planches entières, modèle à part BOX_<Rareté>_Fractured.
-- 1. faces avant et arrière : 2 planches pleine largeur (elles couvrent les coins des montants) (4 morceaux)
local PH = 0.42
for _, side in { -1, 1 } do
	for row = 0, 1 do
		local y = 0.03 + PH / 2 + row * (PH + 0.01)
		shard("Paroi", Vector3.new(1.75, PH, 0.1), Vector3.new(0, y, side * 0.55), if row == 0 then C.Posts else C.Body, W)
	end
end
-- 2. côtés gauche et droit : 2 planches entre les faces (4 morceaux)
for _, side in { -1, 1 } do
	for row = 0, 1 do
		local y = 0.03 + PH / 2 + row * (PH + 0.01)
		shard("Cote", Vector3.new(0.1, PH, 1.0), Vector3.new(side * 0.825, y, 0), if row == 0 then C.Body else C.Planks, W)
	end
end
-- 3. fond : 2 planches (2 morceaux)
for _, half in { -1, 1 } do
	shard("Fond", Vector3.new(0.82, 0.06, 1.0), Vector3.new(half * 0.41, 0.03, 0), C.Body, W)
end
-- 4. cerclage métal à la couleur de la rareté (4 morceaux)
for _, side in { -1, 1 } do
	shard("Cerclage", Vector3.new(1.81, 0.09, 0.03), Vector3.new(0, 0.45, side * 0.615), C.Tint, Enum.Material.Metal)
	shard("Cerclage", Vector3.new(0.03, 0.09, 1.2), Vector3.new(side * 0.89, 0.45, 0), C.Tint, Enum.Material.Metal)
end
-- 5. couvercle : 2 rabats (2 morceaux) ; le tasseau de chaque rabat est retiré (un morceau = une pièce simple)
for _, side in { -1, 1 } do
	shard("Rabat", Vector3.new(0.875, 0.1, 1.2), Vector3.new(side * 0.4375, 0.95, 0), C.Slab, W)
end

-- ordre (accord avec le chef VFX) : Shard_01 = un rabat du dessus (là où l'on frappe), puis du plus gros au plus petit,
-- pour que les 8 premiers suffisent à une version légère
table.sort(shards, function(a, b)
	local ra, rb = (a.kind == "Rabat") and 0 or 1, (b.kind == "Rabat") and 0 or 1
	if ra ~= rb then return ra < rb end
	local va, vb = a.size.X * a.size.Y * a.size.Z, b.size.X * b.size.Y * b.size.Z
	if math.abs(va - vb) > 1e-6 then return va > vb end
	return a.pos.X < b.pos.X
end)

local function build(name: string, spread: number): Model
	local m = Instance.new("Model")
	m.Name = name
	for i, s in shards do
		local p = Instance.new("Part")
		p.Name = string.format("Shard_%02d", i)
		p.Size = s.size
		p.Color = s.color
		p.Material = s.material
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p:SetAttribute("Kind", s.kind) -- Rabat, Paroi, Cote, Fond, Cerclage (pour le chef VFX)
		local dir = Vector3.new(s.pos.X, s.pos.Y - 0.5, s.pos.Z)
		p.CFrame = CFrame.new(s.pos + (if dir.Magnitude > 0 then dir.Unit * spread else Vector3.zero))
		p.Parent = m
	end
	m.WorldPivot = CFrame.new(0, 0, 0)
	return m
end

local copy = src:Clone()
copy.Name = "PROTO_Rare_copie"
for _, d in copy:GetDescendants() do
	if d:IsA("LuaSourceContainer") then d:Destroy() end
	if d:IsA("Highlight") then d.Enabled = false end -- L-557 : jamais de Highlight allumé dans un prototype du Workspace
end
local CS = game:GetService("CollectionService")
for _, d in { copy, table.unpack(copy:GetDescendants()) } do
	for _, t in CS:GetTags(d) do CS:RemoveTag(d, t) end
end
copy.Parent = folder
copy:PivotTo(CFrame.new(300, 600.5, 380))
local fractured = build("PROTO_Rare_Fractured", 0)
fractured.Parent = folder
fractured:PivotTo(CFrame.new(303, 600.5, 380))
local exploded = build("PROTO_Rare_Fractured_Eclate", 0.45)
exploded.Parent = folder
exploded:PivotTo(CFrame.new(306.5, 600.5, 380))
local floor = Instance.new("Part")
floor.Name = "Sol"
floor.Anchored = true
floor.Size = Vector3.new(14, 0.5, 8)
floor.CFrame = CFrame.new(303, 600.25, 380)
floor.Color = Color3.fromHex("6ABA58")
floor.Material = Enum.Material.Plastic
floor.MaterialVariant = "Studs"
floor.Parent = folder
folder.Parent = root

local _, a = copy:GetBoundingBox()
local _, b = fractured:GetBoundingBox()
print(("[box_fractured_proto] %d morceaux ; BOX_Rare %s ; BoxFractured %s"):format(#shards, tostring(a), tostring(b)))
