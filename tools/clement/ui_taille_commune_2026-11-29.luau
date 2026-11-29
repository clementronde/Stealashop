-- Taille commune des fenêtres (décision de Clément, 28-29/11 : « 85 % téléphone », environ 62 % sur un PC 1920).
-- À lancer dans la barre de commande de Studio, en Edit. Sauvegarde d'abord dans ServerStorage/MapBackups.
-- Chaque fenêtre (Root) : sans rapport fixe, Size 0,85 × 0,94 de l'écran, au plus 1200 × 680, centrée.
-- Le contenu de chaque écran est repris ensuite, écran par écran (rien de coupé, une taille par rôle, ≥ 11 px, ≥ 44 px).
-- L'arbre (UI_SkillTree, plein écran) et les petites fenêtres (Settings, FittingRoom) ne changent pas.

local SG = game:GetService("StarterGui")
local SS = game:GetService("ServerStorage")
local SCREENS = { "UI_RobuxShop_v2", "UI_Index_v3", "UI_Rebirth", "UI_Rewards", "UI_Inventory", "UI_Wheel",
	"UI_WeaponShop", "UI_AuraShop", "UI_DiamondShop", "UI_Offline" }

local backups = SS:FindFirstChild("MapBackups")
local NAME = "2026-11-29_UI_taille_commune_avant"
if backups:FindFirstChild(NAME) == nil then
	local folder = Instance.new("Folder")
	folder.Name = NAME
	for _, n in SCREENS do
		local g = SG:FindFirstChild(n)
		if g then
			g:Clone().Parent = folder
		end
	end
	folder.Parent = backups
end

local done = {}
for _, n in SCREENS do
	local g = SG:FindFirstChild(n)
	local root = g and g:FindFirstChild("Root")
	if root and root:IsA("GuiObject") then
		local ar = root:FindFirstChildOfClass("UIAspectRatioConstraint")
		if ar then
			ar:Destroy()
		end
		root.AnchorPoint = Vector2.new(0.5, 0.5)
		root.Position = UDim2.fromScale(0.5, 0.5)
		root.Size = UDim2.fromScale(0.85, 0.94)
		local sc = root:FindFirstChildOfClass("UISizeConstraint") or Instance.new("UISizeConstraint")
		sc.MinSize = Vector2.new(0, 0)
		sc.MaxSize = Vector2.new(1200, 680)
		sc.Parent = root
		table.insert(done, n)
	end
end
return table.concat(done, ", ")
