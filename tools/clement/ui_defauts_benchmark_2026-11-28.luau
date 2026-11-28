-- Défauts de l'UI trouvés par le benchmark ChatGPT (28/11), corrigés en Edit (feu vert du Chef de projet).
-- À lancer dans la barre de commande de Studio, en Edit. Sauvegarde d'abord dans ServerStorage/MapBackups.
--   Défaut 5 : Index, la 3e rangée de la grille ne dépasse plus (List Y 0,896 → 0,885 ; aucune rangée coupée
--              aux 8 tailles mesurées : 844×332, 667×317, 1024×710, 1280×720, 1366×710, 1914×852, 1920×1022, 2560×1440).
--   Défaut 6 : CLAIM grisé désaturé en entier, rebord compris (Index et Daily). La couleur vient d'un seul fond
--              qui porte les dégradés que le code allume ; le rebord est une bande noire à 57 % posée dessus, donc
--              vert foncé quand c'est prêt et gris foncé quand c'est grisé.
--              Index : le code lit ClaimButton.UIGradient et ClaimButton.ReadyGradient en enfants directs
--              (IndexController, FindFirstChild) : ils étaient dans Face, le bouton ne passait jamais au vert.
--              Daily : le code trouve ClaimedGradient où qu'il soit et éteint ses voisins ; ils vont dans Fill.
-- Aucun nom lu par le code n'est retiré ; aucun script dans l'UI.

local SG = game:GetService("StarterGui")
local SS = game:GetService("ServerStorage")

local backups = SS:FindFirstChild("MapBackups")
if backups == nil then
	backups = Instance.new("Folder")
	backups.Name = "MapBackups"
	backups.Parent = SS
end
local NAME = "2026-11-28_UI_defauts_benchmark_avant"
if backups:FindFirstChild(NAME) == nil then
	local folder = Instance.new("Folder")
	folder.Name = NAME
	for _, n in { "UI_Index_v3", "UI_Rewards" } do
		local g = SG:FindFirstChild(n)
		if g then
			g:Clone().Parent = folder
		end
	end
	folder.Parent = backups
end

local report = {}

-- Défaut 5
local index = SG:FindFirstChild("UI_Index_v3")
local list = index and index:FindFirstChild("List", true)
if list and list:IsA("GuiObject") then
	list.Size = UDim2.new(list.Size.X.Scale, list.Size.X.Offset, 0.885, 0)
	table.insert(report, "List Y = 0.885")
end

local CORNER = UDim.new(0.055, 0)

local function lipShade(button: Instance, z: number)
	local old = button:FindFirstChild("LipShade")
	if old then
		old:Destroy()
	end
	local shade = Instance.new("Frame")
	shade.Name = "LipShade"
	shade.Size = UDim2.fromScale(1, 1)
	shade.BackgroundColor3 = Color3.new(0, 0, 0)
	shade.BackgroundTransparency = 0
	shade.BorderSizePixel = 0
	shade.ZIndex = z
	local c = Instance.new("UICorner")
	c.CornerRadius = CORNER
	c.Parent = shade
	local g = Instance.new("UIGradient")
	g.Name = "LipFade"
	g.Rotation = 90
	g.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.874, 1),
		NumberSequenceKeypoint.new(0.88, 0.43),
		NumberSequenceKeypoint.new(1, 0.43),
	})
	g.Parent = shade
	shade.Parent = button
	return shade
end

-- Défaut 6, Index (ScreenGui en ZIndex Sibling : le fond du bouton passe sous ses enfants)
local claim = index and index:FindFirstChild("ClaimButton", true)
if claim and claim:IsA("GuiObject") then
	local face = claim:FindFirstChild("Face")
	local lip = claim:FindFirstChild("Lip")
	if face and lip and face:IsA("GuiObject") and lip:IsA("GuiObject") then
		for _, gname in { "UIGradient", "ReadyGradient" } do
			local g = face:FindFirstChild(gname)
			if g and g:IsA("UIGradient") then
				g.Parent = claim
			end
		end
		if claim:FindFirstChildOfClass("UICorner") == nil then
			local c = Instance.new("UICorner")
			c.CornerRadius = CORNER
			c.Parent = claim
		end
		claim.BackgroundColor3 = Color3.new(1, 1, 1)
		claim.BackgroundTransparency = 0
		face.BackgroundTransparency = 1
		lip.BackgroundTransparency = 1
		lipShade(claim, lip.ZIndex)
		table.insert(report, "Index ClaimButton : dégradés sur le bouton, LipShade")
	end
end

-- Défaut 6, Daily (ScreenGui en ZIndex Global : un fond Fill sous le rebord et la face)
local rewards = SG:FindFirstChild("UI_Rewards")
local daily = rewards and rewards:FindFirstChild("DailyClaimButton", true)
if daily and daily:IsA("GuiObject") then
	local face = daily:FindFirstChild("Face")
	local lip = daily:FindFirstChild("Lip")
	if face and lip and face:IsA("GuiObject") and lip:IsA("GuiObject") then
		local z = lip.ZIndex -- 5
		local fill = daily:FindFirstChild("Fill")
		if fill == nil then
			fill = Instance.new("Frame")
			fill.Name = "Fill"
			fill.Size = UDim2.fromScale(1, 1)
			fill.BackgroundColor3 = Color3.new(1, 1, 1)
			fill.BackgroundTransparency = 0
			fill.BorderSizePixel = 0
			local c = Instance.new("UICorner")
			c.CornerRadius = CORNER
			c.Parent = fill
			fill.Parent = daily
		end
		fill.ZIndex = z
		for _, gname in { "UIGradient", "ClaimedGradient" } do
			local g = face:FindFirstChild(gname)
			if g and g:IsA("UIGradient") then
				g.Parent = fill
			end
		end
		face.BackgroundTransparency = 1
		lip.BackgroundTransparency = 1
		lip.ZIndex = z + 1
		face.ZIndex = z + 1
		for _, d in face:GetDescendants() do
			if d:IsA("GuiObject") then
				d.ZIndex = z + 1
			end
		end
		lipShade(daily, z + 1)
		table.insert(report, "Daily : Fill avec les dégradés, LipShade")
	end
end

return table.concat(report, "\n")
