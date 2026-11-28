--!strict
-- Steal a Shop, chef 3D (28/11) : prototype du nouvel antivol « Tag » (badge de magasin), demande de Clément :
-- « On doit revoir le locked des items après les avoir ramenés, je n'aime pas les chaînes autour » (idée 1 retenue).
-- À lancer en Edit (barre de commande ou MCP). Relançable : refait Workspace/_PROTO_ANTIVOL à chaque fois.
--   1. sauvegarde de ReplicatedStorage/Assets/FX/FX_AntiTheft dans ServerStorage/MapBackups (une seule fois) ;
--   2. construit le modèle Tag (pièces Studio, sans script) dans _PROTO_ANTIVOL/Kit ;
--   3. le pose sur 3 objets à leur taille de jeu (petit 4, moyen 5, grand 7 studs), avec la règle de pose
--      proposée pour AntiTheftChains, et pose à côté les chaînes actuelles (module AntiTheftChains.Wrap) pour comparer.
-- Rien n'est mis dans le kit du jeu : Tag reste dans le prototype jusqu'à la validation de Clément.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local ORIGIN = CFrame.new(300, 600, 300) -- loin de la map
local DIAMETER = 2 -- diamètre du boîtier à l'échelle 1 (studs)

-- 1. sauvegarde
local backups = ServerStorage:FindFirstChild("MapBackups")
local kitFound = ReplicatedStorage.Assets.FX:FindFirstChild("FX_AntiTheft")
assert(kitFound and kitFound:IsA("Model"), "ReplicatedStorage/Assets/FX/FX_AntiTheft absent")
local kit = kitFound :: Model
if backups and not backups:FindFirstChild("2026-11-28_FX_AntiTheft_avant_Tag") then
	local f = Instance.new("Folder")
	f.Name = "2026-11-28_FX_AntiTheft_avant_Tag"
	kit:Clone().Parent = f
	f.Parent = backups
end

-- 2. le modèle Tag. Repère : pivot au centre de la face arrière (le point de contact avec l'objet), face avant vers −Z,
-- comme Padlock. Cylindres Roblox : l'axe est X ; on le couche sur Z.
local old = workspace:FindFirstChild("_PROTO_ANTIVOL")
if old then
	old:Destroy()
end
local proto = Instance.new("Folder")
proto.Name = "_PROTO_ANTIVOL"

local function part(name: string, shape: Enum.PartType, size: Vector3, cf: CFrame, color: string, material: Enum.Material, parent: Instance, variant: string?): BasePart
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = shape
	p.Size = size
	p.CFrame = cf
	p.Color = Color3.fromHex(color)
	p.Material = material
	if variant then
		p.MaterialVariant = variant
	end
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function buildTag(): Model
	local tag = Instance.new("Model")
	tag.Name = "Tag"
	local Z = CFrame.Angles(0, math.pi / 2, 0) -- axe du cylindre sur Z
	-- (épaisseur, diamètre) ; z = centre de la pièce, vers −Z = vers l'avant
	part("Rim", Enum.PartType.Cylinder, Vector3.new(0.24, 2.0, 2.0), CFrame.new(0, 0, -0.12) * Z, "B9B4AA", Enum.Material.SmoothPlastic, tag)
	local body = part("Body", Enum.PartType.Cylinder, Vector3.new(0.38, 1.84, 1.84), CFrame.new(0, 0, -0.29) * Z, "E6E1D6", Enum.Material.Plastic, tag, "Studs")
	part("Ridge", Enum.PartType.Cylinder, Vector3.new(0.06, 1.5, 1.5), CFrame.new(0, 0, -0.49) * Z, "CFC9BD", Enum.Material.SmoothPlastic, tag)
	part("Dome", Enum.PartType.Cylinder, Vector3.new(0.18, 1.16, 1.16), CFrame.new(0, 0, -0.55) * Z, "F0ECE4", Enum.Material.SmoothPlastic, tag)
	part("LightRing", Enum.PartType.Cylinder, Vector3.new(0.06, 0.42, 0.42), CFrame.new(0.52, 0.5, -0.5) * Z, "3A3A44", Enum.Material.SmoothPlastic, tag)
	local light = part("Light", Enum.PartType.Ball, Vector3.new(0.28, 0.28, 0.28), CFrame.new(0.52, 0.5, -0.55), "FF2B2B", Enum.Material.Neon, tag)
	local glow = Instance.new("PointLight")
	glow.Name = "Glow"
	glow.Color = Color3.fromHex("FF2B2B")
	glow.Range = 3
	glow.Brightness = 1.5
	glow.Shadows = false
	glow.Parent = light
	part("Pin", Enum.PartType.Cylinder, Vector3.new(0.7, 0.16, 0.16), CFrame.new(0, 0, 0.33) * Z, "A7AFBA", Enum.Material.Metal, tag)
	local fx = Instance.new("Attachment")
	fx.Name = "FxPoint" -- éclat et « bip » au déverrouillage (chef VFX, chef son)
	fx.Parent = body
	fx.WorldCFrame = CFrame.new(0, 0, -0.64) -- devant le dôme, face −Z (Body est couché : on pose en monde)
	tag.PrimaryPart = body
	-- avec une PrimaryPart, le pivot du Model est celui de Body (cylindre couché) : on le ramène au centre de la
	-- face arrière, sans rotation (avant vers −Z)
	body.PivotOffset = body.CFrame:Inverse() * CFrame.new(0, 0, 0)
	-- règle de pose (lue par le code de Cantin ; valeurs V0 du chef 3D)
	tag:SetAttribute("Diameter", DIAMETER) -- diamètre du boîtier à l'échelle 1
	tag:SetAttribute("FitShare", 0.42) -- diamètre voulu = FitShare × min(largeur, hauteur) de la face avant
	tag:SetAttribute("MinDiameter", 1.6) -- lisible à 20 studs
	tag:SetAttribute("MaxDiameter", 3.2)
	tag:SetAttribute("OffsetX", 0.3) -- décalage vers la droite, en fraction de la demi-largeur
	tag:SetAttribute("OffsetY", 0.25) -- décalage vers le haut, en fraction de la demi-hauteur
	tag:SetAttribute("Tilt", 14) -- de travers : rotation autour de Z, en degrés (signe tiré de l'ItemUid)
	tag:SetAttribute("BlinkPeriod", 1) -- clignotement pendant l'antivol (s)
	tag:SetAttribute("BlinkFastPeriod", 0.33) -- les 3 dernières secondes
	return tag
end

proto.Parent = workspace -- tôt : les rayons de pose ne touchent que le Workspace
local kitFolder = Instance.new("Model")
kitFolder.Name = "Kit"
kitFolder.Parent = proto
local tagTemplate = buildTag()
tagTemplate.Parent = kitFolder
tagTemplate:PivotTo(ORIGIN * CFrame.new(-12, 3, 0))

-- 3. pose sur un objet : boîte des pièces visibles dans le repère du pivot (comme AntiTheftChains)
local function visibleBox(item: Model): (CFrame, Vector3)
	local frame = item:GetPivot()
	local mn, mx = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
	for _, inst in item:GetDescendants() do
		if inst:IsA("BasePart") and inst.Transparency < 1 then
			local h = inst.Size / 2
			for _, sx in { -1, 1 } do
				for _, sy in { -1, 1 } do
					for _, sz in { -1, 1 } do
						local p = frame:PointToObjectSpace(inst.CFrame:PointToWorldSpace(Vector3.new(sx * h.X, sy * h.Y, sz * h.Z)))
						mn = mn:Min(p)
						mx = mx:Max(p)
					end
				end
			end
		end
	end
	return frame * CFrame.new((mn + mx) / 2), mx - mn
end

local function placeTag(item: Model, template: Model, tiltSign: number): Model
	local cf, size = visibleBox(item)
	local fit = template:GetAttribute("FitShare") :: number
	local d = math.clamp(fit * math.min(size.X, size.Y), template:GetAttribute("MinDiameter") :: number, template:GetAttribute("MaxDiameter") :: number)
	local s = d / (template:GetAttribute("Diameter") :: number)
	local hx, hy, hz = size.X / 2, size.Y / 2, size.Z / 2
	-- point visé sur la face avant, un peu à droite et en haut, sans dépasser du bord
	-- marge jusqu'au bord ; face plus étroite que le badge : badge centré sur cet axe
	local roomX, roomY = math.max(0, hx - d / 2), math.max(0, hy - d / 2)
	local x = math.clamp((template:GetAttribute("OffsetX") :: number) * hx, -roomX, roomX)
	local y = math.clamp((template:GetAttribute("OffsetY") :: number) * hy, -roomY, roomY)
	-- profondeur : rayon depuis l'avant vers +Z sur les pièces de l'objet ; à défaut, la face avant de la boîte
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { item }
	local z = -hz
	for _, try in { Vector3.new(x, y, 0), Vector3.new(0, y, 0), Vector3.new(0, 0, 0) } do
		local from = cf:PointToWorldSpace(Vector3.new(try.X, try.Y, -hz - 1))
		local hit = workspace:Raycast(from, cf:VectorToWorldSpace(Vector3.new(0, 0, size.Z + 2)), params)
		if hit then
			x, y = try.X, try.Y
			z = cf:PointToObjectSpace(hit.Position).Z
			break
		end
	end
	local tag = template:Clone()
	tag:ScaleTo(s)
	tag:PivotTo(cf * CFrame.new(x, y, z) * CFrame.Angles(0, 0, math.rad(tiltSign * (template:GetAttribute("Tilt") :: number))))
	tag.Parent = item
	return tag
end

local chainsModule = game.StarterPlayer.StarterPlayerScripts.Client.Controllers.Unbox:FindFirstChild("AntiTheftChains")
local AntiTheftChains = chainsModule and (require(chainsModule) :: any) or nil

local cases = {
	{ "ITM_Z3_TelephonePliant", 4, "Petit", 1 },
	{ "ITM_Z2_MachineABonbons", 5, "Moyen", -1 },
	{ "ITM_Z6_BilletQuiCourt", 7, "Grand", 1 },
}
local x = 0
for _, c in cases do
	local srcFound = ReplicatedStorage.Assets.Items:FindFirstChild(c[1], true)
	assert(srcFound and srcFound:IsA("Model"), c[1] .. " absent des Assets/Items")
	local src = srcFound :: Model
	for _, variant in { "Tag", "Chaines" } do
		local item = src:Clone()
		item.Name = c[3] .. "_" .. variant .. "_" .. c[1]
		for _, d in item:GetDescendants() do
			if d.Name:match("^ITM_") then
				d.Name = "Mesh_" .. d.Name:sub(5) -- sinon le ContractChecker prend la copie pour un vrai objet
			end
		end
		local _, s0 = item:GetBoundingBox()
		item:ScaleTo(item:GetScale() * c[2] / math.max(s0.X, s0.Y, s0.Z)) -- ScaleTo est absolu : partir de l'échelle actuelle
		local _, s1 = item:GetBoundingBox()
		for _, d in item:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored = true
				d.CanQuery = true -- pour le rayon de pose du prototype seulement
			end
		end
		-- au sol, face avant vers −Z
		local cf1, size1 = item:GetBoundingBox()
		item:PivotTo(item:GetPivot() + (ORIGIN.Position + Vector3.new(x + (variant == "Chaines" and s1.X + 3 or 0), 0, 0) - Vector3.new(cf1.Position.X, cf1.Position.Y - size1.Y / 2, cf1.Position.Z)))
		item.Parent = proto
		if variant == "Tag" then
			placeTag(item, tagTemplate, c[4])
		elseif AntiTheftChains then
			AntiTheftChains.Wrap(item, kit)
		end
	end
	x += 2 * c[2] + 10
end

-- sol de présentation
local floor = part("Floor", Enum.PartType.Block, Vector3.new(90, 1, 30), ORIGIN * CFrame.new(28, -0.5, 4), "6ABA58", Enum.Material.Plastic, proto, "Studs")
floor.CanQuery = false
print("[antivol_tag_proto] fait :", #proto:GetDescendants(), "instances dans Workspace._PROTO_ANTIVOL")
