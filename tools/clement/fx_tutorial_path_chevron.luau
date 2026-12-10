--[[
FX_Tutorial_PathChevron : la fleche du tuto AU SOL (decision de Clement du 26/11 : « tu mets un texte en haut blanc
contour noir et flèche au sol »), comme les chevrons au sol de Nice Steal Game (fiche NiceStealGame, partie guidage).
Un chevron plat en voxels, blanc avec un contour sombre d'un voxel (#040435, la couleur des contours de l'UI), a plat sur
le sol : lisible sur l'herbe, le damier, les dalles bleues et le bitume du couloir (le contour le detache des sols
clairs, le blanc des sols sombres). Le code le repete le long du chemin vers la cible.
Construit dans ServerStorage/Previews tant que Clement n'a pas valide la capture ; ensuite il va dans
ReplicatedStorage/Assets/FX (meme dossier que FX_Tutorial_Marker).
Structure : Model, Root (PrimaryPart invisible, pivot en bas au centre, au ras du sol), pointe vers -Z
(CFrame.lookAt(point, point suivant) l'oriente vers la cible). Pieces plates : 0,2 stud de haut en tout. Aucun script ;
tout est ancre, sans collision, sans requete, sans ombre. Rejouable.
]]

local PX = 0.6 -- cote d'un voxel, en studs
local WHITE = Color3.fromRGB(255, 255, 255)
local NAVY = Color3.fromHex("040435")
-- dessin du chevron, ligne du haut = pointe (vers -Z, la cible) ; X = blanc
local ART = {
	"...X...",
	"..XXX..",
	".XX.XX.",
	"XX...XX",
	"X.....X",
}

local SS = game:GetService("ServerStorage")
local previews = SS:FindFirstChild("Previews") or Instance.new("Folder")
previews.Name = "Previews"
previews.Parent = SS
local old = previews:FindFirstChild("FX_Tutorial_PathChevron")
if old then
	old:Destroy()
end

local rows, cols = #ART, #ART[1]
local white: { [string]: boolean } = {}
for r = 1, rows do
	for c = 1, cols do
		if ART[r]:sub(c, c) == "X" then
			white[r .. ":" .. c] = true
		end
	end
end
-- contour : les voxels autour du blanc (voisins en 8 directions), sur une grille agrandie d'un voxel de chaque cote
local dark: { [string]: boolean } = {}
for r = 0, rows + 1 do
	for c = 0, cols + 1 do
		if not white[r .. ":" .. c] then
			for dr = -1, 1 do
				for dc = -1, 1 do
					if white[(r + dr) .. ":" .. (c + dc)] then
						dark[r .. ":" .. c] = true
					end
				end
			end
		end
	end
end

local model = Instance.new("Model")
model.Name = "FX_Tutorial_PathChevron"
local function inert(p: BasePart)
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
end
local root = Instance.new("Part")
root.Name = "Root"
root.Size = Vector3.new(1, 0.2, 1)
root.CFrame = CFrame.new(0, 0.1, 0)
root.Transparency = 1
inert(root)
root.PivotOffset = CFrame.new(0, -0.1, 0)
root.Parent = model
model.PrimaryPart = root

-- une piece par suite de voxels voisins sur une ligne (moins de pieces)
local count = 0
local function runs(set: { [string]: boolean }, name: string, color: Color3, y0: number, h: number)
	for r = 0, rows + 1 do
		local c = 0
		while c <= cols + 1 do
			if set[r .. ":" .. c] then
				local start = c
				while set[r .. ":" .. (c + 1)] do
					c += 1
				end
				local n = c - start + 1
				local x = ((start + c) / 2 - (cols + 1) / 2) * PX
				local z = (r - (rows + 1) / 2) * PX -- ligne 1 (la pointe) vers -Z
				local p = Instance.new("Part")
				p.Name = name
				p.Size = Vector3.new(n * PX, h, PX)
				p.Color = color
				inert(p)
				p.CFrame = CFrame.new(x, y0 + h / 2, z)
				p.Parent = model
				count += 1
			end
			c += 1
		end
	end
end
runs(dark, "Edge", NAVY, 0.02, 0.12) -- le contour, un peu plus bas
runs(white, "Face", WHITE, 0.02, 0.18) -- le blanc, par-dessus

model.Parent = previews
local _, size = model:GetBoundingBox()
local msg = string.format("FX_Tutorial_PathChevron : %d pieces, %.1f x %.2f x %.1f studs (pointe vers -Z)", count, size.X, size.Y, size.Z)
print("[chevron au sol] " .. msg)
return msg
