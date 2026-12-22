--!strict
-- GiftController (client ; Cantin 18/12, Features.RobuxGift / RobuxGiftDev) : choix du joueur à qui offrir une offre de la
-- boutique Robux. Ouvert par le bouton GiftButton d'une carte (RobuxShopController) ; le serveur décide de tout
-- (GiftService : remote GiftPrompt, puis la fenêtre d'achat du produit cadeau, puis le reçu).
--
-- Écran UI_GiftPicker (Contract/UI) : celui de Clément s'il est livré avec ses éléments, sinon une version grise du code aux
-- mêmes noms (attribut CodeFallback) : Root, Root.Title, Root.CloseButton, Root.List, Root.List.Template (Avatar,
-- PlayerName, Owned). Le code montre et cache l'écran (Enabled), écrit Title (« Gift ×2 Cash to… »), clone List.Template en
-- une ligne par autre joueur du serveur (Player_<UserId>) et y écrit PlayerName (nom affiché), Avatar (portrait Roblox) et
-- Owned (« Already owned », montré seulement pour un joueur qui a déjà ce gamepass ou un palier plus haut : sa ligne ne se
-- clique pas). Jamais soi-même. Un clic sur une ligne envoie GiftPrompt(clé de l'offre, UserId) et ferme l'écran ; le
-- serveur revérifie tout et répond par un message (Notify) s'il refuse.
-- La possession montrée vient des attributs Pass<Clé> des autres joueurs (posés par MonetizationService) : un indice
-- d'affichage, jamais une décision.
--
-- API :
--   GiftController.ScreenName               "UI_GiftPicker"
--   GiftController.Offer(key) -> GiftOffer?  l'offre peut être offerte maintenant (Monetization.GiftOfferFor), sinon nil
--   GiftController.Open(key, displayOrder?)  ouvre le choix pour cette offre (rien si elle n'est pas offrable)
--   GiftController.Close()
--   GiftController.IsOpen() -> boolean

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Monetization = require(Shared:WaitForChild("Config"):WaitForChild("Monetization")) :: any
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find")) :: any
local Motion = require(script.Parent:WaitForChild("UI"):WaitForChild("Motion"))

local SCREEN_NAME = "UI_GiftPicker"
local FALLBACK_NAME = "UI_GiftPickerFallback" -- écran de Clément présent mais incomplet
local CODE_FALLBACK_ATTRIBUTE = "CodeFallback"
local ROW_PREFIX = "Player_"
local PASS_ATTRIBUTE_PREFIX = "Pass" -- attribut du Player posé par MonetizationService
local FALLBACK_DISPLAY_ORDER = 40 -- V0 : version grise sans ordre donné
local MIN_BUTTON_SIZE = Vector2.new(0, 44) -- au moins 44 px de haut sur téléphone

local localPlayer = Players.LocalPlayer

type Row = { player: Player, frame: GuiObject, owned: boolean }
type View = {
	screen: ScreenGui,
	list: GuiObject,
	template: GuiObject,
	close: GuiObject?,
	rows: { Row },
	connections: { RBXScriptConnection },
}

local GiftController = {}
GiftController.ScreenName = SCREEN_NAME

local view: View? = nil
local currentKey: string? = nil
local watchers: { RBXScriptConnection } = {}

-- Features.ScreenFixes2212 : l'écran se lit et s'éteint par Controllers/UI/HudMask : éteint pendant un masque du HUD qui le cache,
-- il ne revient pas à la fin. Coupé ou sans HudMask (bancs à liste de modules fixe) : Enabled, comme avant.
local function maskApi(): any
	local ok, api = pcall(function(): any
		return (require :: any)(script.Parent:FindFirstChild("UI"):FindFirstChild("HudMask"))
	end)
	return if ok and type(api) == "table" and (api :: any).FixesOn ~= nil and (api :: any).FixesOn() then api else nil
end

local function isShown(screen: ScreenGui): boolean
	local api = maskApi()
	return if api then api.IsShown(screen) else screen.Enabled
end

local function turnOff(screen: ScreenGui)
	local api = maskApi()
	if api then
		api.SetShown(screen, false)
	else
		screen.Enabled = false
	end
end

-- Version grise -----------------------------------------------------------------------------------------------------

local function newText(class: "TextLabel" | "TextButton", name: string, parent: Instance, text: string): any
	local label = Instance.new(class) :: any
	label.Name = name
	label.BackgroundTransparency = if class == "TextButton" then 0 else 1
	label.BackgroundColor3 = Color3.fromRGB(90, 90, 90)
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.Text = text
	label.Parent = parent
	return label
end

local function buildFallback(name: string, displayOrder: number): ScreenGui
	local texts = Monetization.Gifts.Picker
	local screen = Instance.new("ScreenGui")
	screen.Name = name
	screen.ResetOnSpawn = false
	screen.DisplayOrder = displayOrder
	screen.Enabled = false
	screen:SetAttribute(CODE_FALLBACK_ATTRIBUTE, true)

	local root = Instance.new("Frame")
	root.Name = "Root"
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = UDim2.fromScale(0.5, 0.55)
	root.Size = UDim2.fromScale(0.5, 0.7)
	root.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
	root.BackgroundTransparency = 0.05
	root.Parent = screen
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio = 1
	ratio.Parent = root

	local title = newText("TextLabel", "Title", root, "")
	title.Position = UDim2.fromScale(0.05, 0.03)
	title.Size = UDim2.fromScale(0.66, 0.1)
	title.TextXAlignment = Enum.TextXAlignment.Left
	local close = newText("TextButton", "CloseButton", root, texts.Close)
	close.Position = UDim2.fromScale(0.74, 0.03)
	close.Size = UDim2.fromScale(0.21, 0.1)
	local closeSize = Instance.new("UISizeConstraint")
	closeSize.MinSize = MIN_BUTTON_SIZE
	closeSize.Parent = close

	local list = Instance.new("ScrollingFrame")
	list.Name = "List"
	list.Position = UDim2.fromScale(0.05, 0.17)
	list.Size = UDim2.fromScale(0.9, 0.79)
	list.BackgroundTransparency = 1
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollBarThickness = 6
	list.Parent = root
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0.02, 0)
	layout.Parent = list

	-- Une ligne = un bouton entier (au moins 44 px de haut, sans UIAspectRatioConstraint qui annulerait ce minimum).
	local template = Instance.new("TextButton")
	template.Name = "Template"
	template.Visible = false
	template.Text = ""
	template.AutoButtonColor = true
	template.Size = UDim2.fromScale(1, 0.18)
	template.BackgroundColor3 = Color3.fromRGB(65, 65, 65)
	template.Parent = list
	local rowSize = Instance.new("UISizeConstraint")
	rowSize.MinSize = MIN_BUTTON_SIZE
	rowSize.Parent = template
	local avatar = Instance.new("ImageLabel")
	avatar.Name = "Avatar"
	avatar.Position = UDim2.fromScale(0.02, 0.1)
	avatar.Size = UDim2.fromScale(0.16, 0.8)
	avatar.BackgroundColor3 = Color3.fromRGB(90, 90, 90)
	avatar.ScaleType = Enum.ScaleType.Fit
	avatar.Parent = template
	local avatarRatio = Instance.new("UIAspectRatioConstraint")
	avatarRatio.AspectRatio = 1
	avatarRatio.Parent = avatar
	local playerName = newText("TextLabel", "PlayerName", template, "")
	playerName.Position = UDim2.fromScale(0.2, 0.2)
	playerName.Size = UDim2.fromScale(0.45, 0.6)
	playerName.TextXAlignment = Enum.TextXAlignment.Left
	local owned = newText("TextLabel", "Owned", template, texts.Owned)
	owned.Position = UDim2.fromScale(0.66, 0.25)
	owned.Size = UDim2.fromScale(0.32, 0.5)
	owned.TextXAlignment = Enum.TextXAlignment.Right
	owned.TextColor3 = Color3.fromRGB(200, 200, 200)
	owned.Visible = false
	return screen
end

-- Écran ------------------------------------------------------------------------------------------------------------

local incompleteWarned = false

local function viewOf(screen: Instance): View?
	if not screen:IsA("ScreenGui") then
		return nil
	end
	local list = Find.path(screen, "Root.List")
	local template = if list then Find.path(list, "Template") else nil
	if list == nil or not list:IsA("GuiObject") or template == nil or not template:IsA("GuiObject") then
		return nil
	end
	if Find.path(template, "PlayerName") == nil then
		return nil
	end
	local close = Find.path(screen, "Root.CloseButton")
	return {
		screen = screen,
		list = list,
		template = template,
		close = if close and close:IsA("GuiObject") then close else nil,
		rows = {},
		connections = {},
	}
end

local function resolveView(displayOrder: number): View?
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui == nil then
		return nil
	end
	local found = playerGui:FindFirstChild(SCREEN_NAME)
	local resolved = if found then viewOf(found) else nil
	if resolved == nil then
		if found and not incompleteWarned then
			incompleteWarned = true
			warn("[Gift] UI_GiftPicker incomplet (Root.List.Template.PlayerName) : version grise du code")
		end
		local name = if found then FALLBACK_NAME else SCREEN_NAME
		local fallback = playerGui:FindFirstChild(name)
		if fallback == nil then
			fallback = buildFallback(name, displayOrder)
			fallback.Parent = playerGui
		end
		resolved = viewOf(fallback :: Instance)
	end
	return resolved
end

-- Texte d'un élément : sur lui s'il en porte un, sinon dans son premier TextLabel.
local function setText(root: Instance?, text: string)
	if root == nil then
		return
	end
	local holder: Instance? = if root:IsA("TextLabel") or root:IsA("TextButton") then root else root:FindFirstChildWhichIsA("TextLabel", true)
	if holder and (holder :: any).Text ~= text then
		(holder :: any).Text = text
	end
end

local function connectClick(element: GuiObject?, handler: () -> ()): RBXScriptConnection?
	if element == nil then
		return nil
	end
	if element:IsA("GuiButton") then
		return Motion.Activated(element :: GuiButton):Connect(function() -- L-270 : le relâché au bord du bouton écrasé compte
			handler()
		end)
	end
	return element.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			handler()
		end
	end)
end

-- Ce joueur a-t-il déjà l'offre (gamepass possédé ou couvert par un palier plus haut) ? Indice d'affichage seulement.
local function covered(player: Player, offer: any): boolean
	if offer.Kind ~= "Pass" then
		return false
	end
	return Monetization.GiftCovered(offer.Key, function(key: string): boolean
		return player:GetAttribute(PASS_ATTRIBUTE_PREFIX .. key) == true
	end)
end

local function send(key: string, userId: number)
	local ok, err = pcall(function()
		local Net = require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
		Net.Client.GiftPrompt:Fire(key, userId)
	end)
	if not ok then
		warn(`[Gift] GiftPrompt ({key}) : {err}`)
	end
end

local function loadAvatar(image: Instance?, userId: number)
	if image == nil or not (image:IsA("ImageLabel") or image:IsA("ImageButton")) or userId <= 0 then
		return
	end
	task.spawn(function()
		local ok, content = pcall(function(): string
			local image = Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
			return image
		end)
		if ok and type(content) == "string" and image.Parent ~= nil then
			(image :: any).Image = content
		end
	end)
end

local function buildRows(current: View, offer: any, leaving: Player?)
	for _, row in current.rows do
		row.frame:Destroy() -- ses connexions partent avec lui
	end
	table.clear(current.rows)
	local texts = Monetization.Gifts.Picker
	local others: { Player } = {}
	for _, player in Players:GetPlayers() do
		if player ~= localPlayer and player ~= leaving then
			table.insert(others, player)
		end
	end
	table.sort(others, function(a: Player, b: Player): boolean
		local nameA, nameB = string.lower(a.DisplayName), string.lower(b.DisplayName)
		if nameA ~= nameB then
			return nameA < nameB
		end
		return a.UserId < b.UserId
	end)
	setText(Find.path(current.screen, "Root.Title"), if #others == 0 then texts.Empty else string.format(texts.Title, offer.DisplayName))
	for index, player in others do
		local frame = current.template:Clone()
		frame.Name = ROW_PREFIX .. tostring(player.UserId)
		frame.LayoutOrder = index
		frame.Visible = true
		local has = covered(player, offer)
		setText(Find.path(frame, "PlayerName"), player.DisplayName)
		local ownedLabel = Find.path(frame, "Owned")
		if ownedLabel and ownedLabel:IsA("GuiObject") then
			ownedLabel.Visible = has
			if has then
				setText(ownedLabel, texts.Owned)
			end
		end
		loadAvatar(Find.path(frame, "Avatar"), player.UserId)
		local row: Row = { player = player, frame = frame, owned = has }
		connectClick(frame, function()
			local key = currentKey
			if key == nil or row.owned or player.Parent ~= Players then
				return
			end
			GiftController.Close()
			send(key, player.UserId)
		end)
		frame.Parent = current.template.Parent
		table.insert(current.rows, row)
	end
end

local function unwatch()
	for _, connection in watchers do
		connection:Disconnect()
	end
	table.clear(watchers)
end

local function refresh(leaving: Player?)
	local current, key = view, currentKey
	if current == nil or key == nil or not isShown(current.screen) then
		return
	end
	local offer = GiftController.Offer(key)
	if offer == nil then
		GiftController.Close()
		return
	end
	buildRows(current, offer, leaving)
end

function GiftController.Offer(key: string): any
	local find: ((key: string) -> any)? = Monetization.GiftOfferFor
	if find == nil then
		return nil
	end
	return find(key)
end

function GiftController.Open(key: string, displayOrder: number?)
	local offer = GiftController.Offer(key)
	if offer == nil then
		return
	end
	local existing = view
	if existing and existing.screen.Parent == nil then
		view = nil -- écran refait à la réapparition (ResetOnSpawn) : on rebranche le nouveau
	end
	if view == nil then
		local resolved = resolveView(if displayOrder then displayOrder + 2 else FALLBACK_DISPLAY_ORDER)
		if resolved == nil then
			return
		end
		view = resolved
		local connection = connectClick(resolved.close, GiftController.Close)
		if connection then
			table.insert(resolved.connections, connection)
		end
	end
	local current = view :: View
	if current.screen:GetAttribute(CODE_FALLBACK_ATTRIBUTE) == true and displayOrder then
		current.screen.DisplayOrder = displayOrder + 2 -- version grise du code : au-dessus de la boutique et de ses vues
	end
	currentKey = key
	current.screen.Enabled = true
	buildRows(current, offer)
	unwatch()
	-- La liste suit les arrivées et les départs tant que l'écran est ouvert.
	table.insert(watchers, Players.PlayerAdded:Connect(function()
		task.defer(refresh, nil)
	end))
	table.insert(watchers, Players.PlayerRemoving:Connect(function(player: Player)
		task.defer(refresh, player)
	end))
end

function GiftController.Close()
	unwatch()
	currentKey = nil
	local current = view
	if current and isShown(current.screen) then
		turnOff(current.screen)
	end
end

function GiftController.IsOpen(): boolean
	local current = view
	return current ~= nil and isShown(current.screen) and current.screen.Parent ~= nil
end

return GiftController
