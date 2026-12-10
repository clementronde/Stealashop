--[[
FX_Tutorial_Marker v2 (idee 9 de la video « pousser un oeuf », validee par Clement le 26/11, paquet H, A9 point 2) :
une vraie fleche 3D rouge, en voxel a tenons, pointe en bas, au-dessus de la cible du tuto.
Remplace le « V » 2D (BillboardGui Pointer) de la v1, garde le Root (PrimaryPart, pivot pose sur la cible par le code)
et les Sparkles. Lisible de tous les cotes (fleche carree, symetrique) et a travers les murs (Highlight : contour
seul, #040435 comme les icones). Aucun script ; tout est ancre, sans collision, sans requete, sans ombre.
Le code (TutorialController) fait rebondir le modele (Tutorial.MarkerBob, MarkerPeriod) : rien a changer chez Ironix.
A coller dans la barre de commande, en Edit. Rejouable : la v1 est gardee dans
ServerStorage/MapBackups/2026-11-26_FlecheTuto au premier passage.
]]

local U = 0.5 -- cote d'un voxel, en studs
local TIP = 3.0 -- hauteur de la pointe au-dessus de la cible (la v1 montrait son V a 3,2 studs)
local RED = Color3.fromRGB(235, 45, 45)
local RED_DARK = Color3.fromRGB(190, 25, 30)
local OUTLINE = Color3.fromHex("040435")

local SS = game:GetService("ServerStorage")
local fx = game:GetService("ReplicatedStorage"):WaitForChild("Assets"):WaitForChild("FX")
local marker = fx:FindFirstChild("FX_Tutorial_Marker")
assert(marker and marker:IsA("Model"), "Assets/FX/FX_Tutorial_Marker introuvable")
local root = marker:FindFirstChild("Root")
assert(root and root:IsA("BasePart"), "FX_Tutorial_Marker/Root introuvable")

-- sauvegarde de la v1 (une seule fois)
local backups = SS:FindFirstChild("MapBackups") or Instance.new("Folder")
backups.Name = "MapBackups"
backups.Parent = SS
local bk = backups:FindFirstChild("2026-11-26_FlecheTuto") or Instance.new("Folder")
bk.Name = "2026-11-26_FlecheTuto"
bk.Parent = backups
if not bk:FindFirstChild("FX_Tutorial_Marker") then
	marker:Clone().Parent = bk
end

-- on retire la v1 (le V 2D) et une eventuelle fleche d'un passage precedent
local pointer = root:FindFirstChild("Pointer")
if pointer then
	pointer:Destroy()
end
for _, c in marker:GetChildren() do
	if c.Name == "Arrow" or c:IsA("Highlight") then
		c:Destroy()
	end
end

local base = root.CFrame * CFrame.new(0, -root.Size.Y / 2, 0) -- bas du Root = point pose sur la cible
local arrow = Instance.new("Model")
arrow.Name = "Arrow"

local count = 0
local function block(name: string, size: Vector3, y: number, color: Color3, x: number?, z: number?, cyl: boolean?)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if cyl then
		p.Shape = Enum.PartType.Cylinder
		p.CFrame = base * CFrame.new(x or 0, y, z or 0) * CFrame.Angles(0, 0, math.rad(90))
	else
		p.CFrame = base * CFrame.new(x or 0, y, z or 0)
	end
	p.Parent = arrow
	count += 1
	return p
end

-- pointe : pyramide a marches, du bas (1 voxel) vers le haut (7 voxels), chaque marche haute de 2 voxels
-- (avec des marches d'1 voxel, la tete etait trop plate et la fleche se lisait comme une toupie, capture du 26/11)
local LH = 2 * U
local widths = { 1, 3, 5, 7 }
local y = TIP
for i, w in widths do
	local s = w * U
	block("Head_" .. i, Vector3.new(s, LH, s), y + LH / 2, if i % 2 == 1 then RED else RED_DARK)
	y += LH
end
local headTop = y
-- tige : 3 x 3 voxels, 5 de haut
local shaftW, shaftH = 3 * U, 5 * U
block("Shaft", Vector3.new(shaftW, shaftH, shaftW), headTop + shaftH / 2, RED)
local shaftTop = headTop + shaftH

-- tenons (style du jeu) : 9 sur la tige, 12 sur le dessus de la tete autour de la tige
local STUD = Vector3.new(0.12, 0.3, 0.3) -- cylindre couche : X = hauteur
for _, x in { -0.5, 0, 0.5 } do
	for _, z in { -0.5, 0, 0.5 } do
		block("Stud", STUD, shaftTop + 0.06, RED, x, z, true)
	end
end
local half = widths[#widths] * U / 2
for _, x in { -1.25, -0.25, 0.25, 1.25 } do
	for _, z in { -1.25, -0.25, 0.25, 1.25 } do
		local underShaft = math.abs(x) < shaftW / 2 and math.abs(z) < shaftW / 2
		if not underShaft and math.abs(x) < half and math.abs(z) < half then
			block("Stud", STUD, headTop + 0.06, RED_DARK, x, z, true)
		end
	end
end
arrow.Parent = marker

-- contour lisible de loin et a travers les murs (contour seul, pas de remplissage)
local hl = Instance.new("Highlight")
hl.Name = "Outline"
hl.Adornee = arrow
hl.FillTransparency = 1
hl.OutlineColor = OUTLINE
hl.OutlineTransparency = 0
hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
hl.Parent = marker

marker.PrimaryPart = root
local _, size = arrow:GetBoundingBox()
local msg = string.format("FX_Tutorial_Marker v2 : %d pieces, fleche %.1f x %.1f x %.1f studs, pointe a %.1f stud au-dessus de la cible, haut a %.1f",
	count, size.X, size.Y, size.Z, TIP, shaftTop + 0.12)
print("[fleche tuto] " .. msg)
return msg
