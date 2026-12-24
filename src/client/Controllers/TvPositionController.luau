--!strict
-- TvPositionController (client ; L-980, Clément et Cantin 23/12 ; Features.GamepadSupport) : sur console seulement
-- (Controllers/UI/HudDevice), un élément d'écran qui porte l'attribut TvPosition (UDim2, posé par Clément) prend cette place, pour
-- rester dans les marges d'une télé. Ailleurs ou coupé : rien n'est branché ni écrit.
--   - TvPosition est la place voulue à 1920 × 1080. Sur un écran plus grand, le décalage en px entre Position et TvPosition suit la
--     largeur et la hauteur de l'écran.
--   - Fait dès que l'élément arrive dans le PlayerGui (écran recréé, copie), avant qu'un contrôleur, UI/Motion ou UI/Appear ne
--     retienne sa place de repos : leurs animations partent de la nouvelle place et y reviennent. L'attribut est retiré de la copie
--     du joueur une fois appliqué : jamais deux fois, même sur une copie de cette copie (EventPillsController).
--   - Les éléments de BY_CODE sont déjà rentrés dans les marges par HudDevice et HudMenuController : leur TvPosition est ignorée.
-- Attribut absent ou d'un autre type : la place de Clément reste, sauf L-980 (24/12, Features.PadFixes2412) : les cartes de TOP, posées à
-- quelques px du haut de leur écran, descendent sous la marge télé (la barre de Roblox, comptée, peut déjà suffire). La carte de colis
-- (BoxCard) prend la place de Banner (AnnounceController).
--
-- API (client ; banc) : TvPositionController.Place(object) -> boolean   vrai : déplacé

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LiveFeatures = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("LiveFeatures"))
local HudDevice = require(script.Parent:WaitForChild("UI"):WaitForChild("HudDevice"))

local ATTRIBUTE = "TvPosition"
local BASE = Vector2.new(1920, 1080)
local BY_CODE: { [string]: { [string]: boolean } } = {
	UI_HUD = { TopLeftRow = true, BottomLeft = true, NightCountdown = true, DropButton = true },
	UI_Hotbar = { Bar = true },
}
local TOP: { [string]: { [string]: boolean } } = { UI_Announce = { Banner = true, BigAnnounce = true } }

local TvPositionController = { Priority = 1 }

-- Carte de TOP : son haut (AnchorPoint en haut) sous la marge télé, dans l'écran entier.
local function lower(object: Instance): boolean
	local gui = object.Parent
	if gui == nil or not gui:IsA("ScreenGui") or not object:IsA("GuiObject") then
		return false
	end
	local names = TOP[gui.Name]
	if names == nil or not names[object.Name] or not LiveFeatures.On("PadFixes2412") then
		return false
	end
	local own = GuiService:GetInsetArea(gui.ScreenInsets)
	local top = own.Min.Y + object.Position.Y.Scale * own.Height + object.Position.Y.Offset
	local down = GuiService:GetInsetArea(Enum.ScreenInsets.None).Min.Y + HudDevice.TvMargin().Y - top
	if down <= 0 then
		return false
	end
	object.Position += UDim2.fromOffset(0, down)
	return true
end

function TvPositionController.Place(object: Instance): boolean
	local tv = object:GetAttribute(ATTRIBUTE)
	if typeof(tv) ~= "UDim2" or not object:IsA("GuiObject") then
		return lower(object)
	end
	local gui = object:FindFirstAncestorWhichIsA("ScreenGui")
	local owned = if gui then BY_CODE[gui.Name] else nil
	if owned and owned[object.Name] then
		return false
	end
	local full = GuiService:GetInsetArea(Enum.ScreenInsets.None)
	local kx = if full.Width > 0 then full.Width / BASE.X else 1
	local ky = if full.Height > 0 then full.Height / BASE.Y else 1
	local x, y = object.Position.X.Offset, object.Position.Y.Offset
	object.Position = UDim2.new(tv.X.Scale, x + (tv.X.Offset - x) * kx, tv.Y.Scale, y + (tv.Y.Offset - y) * ky)
	object:SetAttribute(ATTRIBUTE, nil)
	return true
end

function TvPositionController.Init()
	if HudDevice.TvMargin().Y <= 0 then
		return
	end
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui") -- déjà là : ne rend pas la main
	playerGui.DescendantAdded:Connect(function(object: Instance)
		TvPositionController.Place(object)
	end)
	for _, object in playerGui:GetDescendants() do
		TvPositionController.Place(object)
	end
end

return TvPositionController
