--!strict
-- UiMatch (client, L-900 : audit du DEV en Play du 13/12, docs/claude/taches/AUD-002.md) : les règles qui empêchent le code
-- d'écrire à tort par-dessus les écrans validés de Clément. Module d'aide (sous-dossier UI : le Loader ne le démarre pas),
-- lu par RobuxShopController, OfflineController, FramewispFx et UI/PanelFocus (RewardsController et UpgradesListController
-- lisent le même interrupteur eux-mêmes).
-- Derrière Features.UiMatchMockups (partout) ou UiMatchMockupsDev (jeu DEV, TEST, LAB) ; coupé, chaque lecteur fait
-- exactement comme avant. Ce module ne touche aucune instance : il répond seulement.
--
-- API (client ; bancs) :
--   UiMatch.On() -> boolean
--   UiMatch.ExtraGrids                       grilles de cartes en plus de Grid (boutique v8 : GridLarge, GridWide)
--   UiMatch.GridIcons(grid) -> { [string]: true }   IconAsset des Icon des cartes d'exemple Preview_* d'une grille
--   UiMatch.GridIndex(icon, gridIcons) -> number    grille d'une offre : la première dont une carte d'exemple porte son
--                                                    icône, sinon 0 (Grid)
--   UiMatch.Panels                           écrans qui sont des fenêtres en plus de Config/UiMotion (PanelFocus)
--   UiMatch.IsPanel(name) -> boolean         UiMatch.On() et `name` dans Panels
--   UiMatch.OtherPanelOpen(gui, isPanel) -> boolean   une autre fenêtre allumée (même parent) que `gui`
--   UiMatch.GleamOff(root) -> boolean        bouton grisé : un DisabledShade ou DisabledVeil visible dans `root`
--   UiMatch.NoGleamPart(node) -> boolean     pièce sans reflet : ombre du texte (LabelShadow, et F2R_Shadow_* des écrans
--                                            convertis de Figma, L-900 du 15/12)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures")) :: any

local UiMatch = {}

UiMatch.ExtraGrids = table.freeze({ "GridLarge", "GridWide" })
UiMatch.Panels = table.freeze({ "UI_Upgrades", "UI_UpgradesFallback" })
UiMatch.DisabledShades = table.freeze({ "DisabledShade", "DisabledVeil" })
UiMatch.NoGleamParts = table.freeze({ "LabelShadow" })
UiMatch.NoGleamPrefix = "F2R_Shadow_"
UiMatch.PreviewPrefix = "Preview_"
UiMatch.IconAssetAttribute = "IconAsset" -- même attribut que RobuxShopController.readIcons

function UiMatch.On(): boolean
	return LiveFeatures.On("UiMatchMockups") == true
end

function UiMatch.GridIcons(grid: Instance): { [string]: boolean }
	local icons: { [string]: boolean } = {}
	for _, card in grid:GetChildren() do
		if string.sub(card.Name, 1, #UiMatch.PreviewPrefix) == UiMatch.PreviewPrefix then
			for _, descendant in card:GetDescendants() do
				local asset = descendant:GetAttribute(UiMatch.IconAssetAttribute)
				if descendant.Name == "Icon" and type(asset) == "string" and asset ~= "" then
					icons[asset] = true
				end
			end
		end
	end
	return icons
end

function UiMatch.GridIndex(icon: string?, gridIcons: { { [string]: boolean } }): number
	if icon == nil then
		return 0
	end
	for index, icons in gridIcons do
		if icons[icon] then
			return index
		end
	end
	return 0
end

function UiMatch.IsPanel(name: string): boolean
	return table.find(UiMatch.Panels, name) ~= nil and UiMatch.On()
end

function UiMatch.OtherPanelOpen(gui: Instance, isPanel: (Instance) -> boolean): boolean
	local parent = gui.Parent
	if parent == nil then
		return false
	end
	for _, other in parent:GetChildren() do
		if other ~= gui and other:IsA("ScreenGui") and (other :: ScreenGui).Enabled and isPanel(other) then
			return true
		end
	end
	return false
end

function UiMatch.GleamOff(root: Instance): boolean
	for _, name in UiMatch.DisabledShades do
		local shade = root:FindFirstChild(name, true)
		if shade and shade:IsA("GuiObject") and (shade :: GuiObject).Visible then
			return true
		end
	end
	return false
end

function UiMatch.NoGleamPart(node: Instance): boolean
	return table.find(UiMatch.NoGleamParts, node.Name) ~= nil
		or string.sub(node.Name, 1, #UiMatch.NoGleamPrefix) == UiMatch.NoGleamPrefix
end

return UiMatch
