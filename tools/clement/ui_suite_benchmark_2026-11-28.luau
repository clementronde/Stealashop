-- Suite du benchmark ChatGPT (28/11), 5 points demandés par le Chef de projet, tous sous des règles déjà validées.
-- À lancer dans la barre de commande de Studio, en Edit. Sauvegarde d'abord dans ServerStorage/MapBackups.
--   1. Boutiques d'auras et d'armes : plus de carte coupée au bord droit. Une case = 1/3 de la largeur de la liste
--      (UIGridLayout.CellSize, sans UIAspectRatioConstraint) : 3 cartes entières à l'ouverture, à toutes les tailles.
--   2. Boutique d'auras : les 6 cartes d'exemple (Preview_*, retirées par le code en jeu) montraient les anciennes
--      auras retirées (Spark, Flame…) avec la texture FX teintée, presque invisible. Elles montrent les auras en vente
--      (Config/Cosmetics, NewAuras) avec leur icône ICON_Aura_* de Assets/Icons, comme le code en jeu.
--   3. Daily (UI_Rewards) sur téléphone : plus de rapport fixe (mémoire « Fenêtres d'UI sur téléphone ») :
--      Root.Size 0,9 × 0,94, UISizeConstraint max 1360 × 740.
--   4. Jour 7 : fond arc-en-ciel fixe (Day7.UIGradient) et contour arc-en-ciel qui tourne (RainbowRing, FigmaStroke :
--      FramewispFx le fait déjà tourner, sans code nouveau). Le reflet (Gleam = Loop) et les rayons qui tournent
--      (Sunburst, FigmaSpin) étaient déjà là.
--   5. Rebirth : « Not owned yet » (ItemRequirement.Status) dans le gris neutre de l'écran (#C9CED6, celui de
--      CASH NEEDED) au lieu du rouge ; le code remet cette couleur tant que l'objet manque.
-- Aucun nom lu par le code n'est retiré ; aucun script dans l'UI.

local SG = game:GetService("StarterGui")
local SS = game:GetService("ServerStorage")
local Assets = game:GetService("ReplicatedStorage"):FindFirstChild("Assets")

local backups = SS:FindFirstChild("MapBackups")
if backups == nil then
	backups = Instance.new("Folder")
	backups.Name = "MapBackups"
	backups.Parent = SS
end
local NAME = "2026-11-28_UI_suite_benchmark_avant"
if backups:FindFirstChild(NAME) == nil then
	local folder = Instance.new("Folder")
	folder.Name = NAME
	for _, n in { "UI_AuraShop", "UI_WeaponShop", "UI_Rewards", "UI_Rebirth" } do
		local g = SG:FindFirstChild(n)
		if g then
			g:Clone().Parent = folder
		end
	end
	folder.Parent = backups
end

local report = {}

-- 1. Trois cartes entières
for _, n in { "UI_AuraShop", "UI_WeaponShop" } do
	local gui = SG:FindFirstChild(n)
	local list = gui and gui:FindFirstChild("List", true)
	local grid = list and list:FindFirstChildOfClass("UIGridLayout")
	if grid then
		local ar = grid:FindFirstChildOfClass("UIAspectRatioConstraint")
		if ar then
			ar:Destroy()
		end
		grid.CellSize = UDim2.new(1 / 3, 0, 0.9325, 0)
		table.insert(report, n .. " : CellSize 1/3 × 0,9325")
	end
end

-- 2. Cartes d'exemple de la boutique d'auras
local AURAS = {
	{ "Shine", "ICON_Aura_Shine", "×2 Power", "$100" },
	{ "Fire", "ICON_Aura_Feu", "×3 Power", "$4.7K" },
	{ "Storm", "ICON_Aura_Eclair", "×4 Power", "$22K" },
	{ "Poison", "ICON_Aura_Poison", "×5 Power", "$130K" },
	{ "Tornado", "ICON_Aura_Tornado", "×8 Power", "$1.9M" },
	{ "Angel", "ICON_Aura_Angel", "×12 Power", "$15M" },
}
local function iconTexture(name: string): string?
	local icons = Assets and Assets:FindFirstChild("Icons")
	local d = icons and icons:FindFirstChild(name)
	if d and d:IsA("Decal") and d.Texture ~= "" then
		return d.Texture
	end
	return nil
end
local auraList = SG:FindFirstChild("UI_AuraShop") and SG.UI_AuraShop:FindFirstChild("List", true)
if auraList then
	for i, a in AURAS do
		local p = auraList:FindFirstChild("Preview_" .. i)
		local tex = iconTexture(a[2])
		if p and tex then
			local icon = p:FindFirstChild("Icon", true)
			if icon and icon:IsA("ImageLabel") then
				icon.Image = tex
				icon.ImageColor3 = Color3.new(1, 1, 1)
			end
			for field, value in { ItemName = a[1], Bonus = a[3], Price = a[4] } do
				local t = p:FindFirstChild(field, true)
				if t and t:IsA("TextLabel") then
					t.Text = value
				end
			end
		end
	end
	table.insert(report, "UI_AuraShop : 6 Preview_* avec les auras en vente")
end

-- 3. Daily : fenêtre sans rapport fixe
local rewards = SG:FindFirstChild("UI_Rewards")
local root = rewards and rewards:FindFirstChild("Root")
if root and root:IsA("GuiObject") then
	local ar = root:FindFirstChildOfClass("UIAspectRatioConstraint")
	if ar then
		ar:Destroy()
	end
	root.Size = UDim2.fromScale(0.9, 0.94)
	local sc = root:FindFirstChildOfClass("UISizeConstraint")
	if sc == nil then
		sc = Instance.new("UISizeConstraint")
		sc.Parent = root
	end
	sc.MinSize = Vector2.new(0, 0)
	sc.MaxSize = Vector2.new(1360, 740)
	table.insert(report, "UI_Rewards.Root : 0,9 × 0,94, max 1360 × 740")
end

-- 4. Jour 7 arc-en-ciel
local RAINBOW = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromHex("#FF6B6B")),
	ColorSequenceKeypoint.new(0.17, Color3.fromHex("#FFA53A")),
	ColorSequenceKeypoint.new(0.33, Color3.fromHex("#FFE45C")),
	ColorSequenceKeypoint.new(0.5, Color3.fromHex("#7CFF6B")),
	ColorSequenceKeypoint.new(0.67, Color3.fromHex("#5CD6FF")),
	ColorSequenceKeypoint.new(0.83, Color3.fromHex("#8A7CFF")),
	ColorSequenceKeypoint.new(1, Color3.fromHex("#E46BFF")),
})
local day7 = rewards and rewards:FindFirstChild("Day7", true)
if day7 and day7:IsA("GuiObject") then
	local g = day7:FindFirstChildOfClass("UIGradient")
	if g then
		g.Color = RAINBOW
		g.Rotation = 35
	end
	local ring = day7:FindFirstChild("RainbowRing")
	if ring == nil then
		ring = Instance.new("Frame")
		ring.Name = "RainbowRing"
		ring.Size = UDim2.fromScale(1, 1)
		ring.BackgroundTransparency = 1
		ring.ZIndex = 9
		local c = Instance.new("UICorner")
		local own = day7:FindFirstChildOfClass("UICorner")
		c.CornerRadius = if own then own.CornerRadius else UDim.new(0.055, 0)
		c.Parent = ring
		local s = Instance.new("UIStroke")
		s.Color = Color3.new(1, 1, 1)
		s.Thickness = 0.03
		s.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		s.Parent = ring
		local sg = Instance.new("UIGradient")
		sg.Color = RAINBOW
		sg.Parent = s
		ring:SetAttribute("FigmaStroke", 1)
		ring:SetAttribute("StrokeRotate", 90)
		ring.Parent = day7
	end
	table.insert(report, "Day7 : fond arc-en-ciel, RainbowRing (FigmaStroke 90°/s)")
end

-- 5. Rebirth
local rebirth = SG:FindFirstChild("UI_Rebirth")
local item = rebirth and rebirth:FindFirstChild("ItemRequirement", true)
local status = item and item:FindFirstChild("Status")
if status and status:IsA("TextLabel") then
	status.TextColor3 = Color3.fromHex("#C9CED6")
	table.insert(report, "Rebirth Status : #C9CED6")
end

return table.concat(report, "\n")
