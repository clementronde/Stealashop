--!strict
-- RobuxShop/TrainingTiers (client, L-617 ; Cantin 05/12 : « View all tiers ») : module d'aide de RobuxShopController
-- (sous-dossier : le Loader ne le démarre pas). Interrupteur Features.TrainingTierPicker / TrainingTierPickerDev
-- (Monetization.TrainingPicker), avec Features.TrainingTiers.
--
-- La vue de tous les paliers de l'entraînement (Monetization.TrainingTiers.Ladder, ×2 → ×64 Speed, L-644), ouverte par
-- le bouton « View all tiers » de la carte Training. Une ligne dit la règle : « You can buy any tier directly. Your highest
-- tier applies. » (le serveur garde le plus haut palier possédé, Monetization.TrainingMultiplier). Par palier :
--   - possédé : « Owned » (le plus haut : « Owned · active ») ;
--   - en dessous du plus haut, pas possédé : « Included » (il n'apporterait rien) ;
--   - au-dessus : BuyButton, prix lu chez Roblox (api.price) ; prix pas encore lu ou lecture ratée : « Buy », jamais un
--     montant incertain ; pas encore créé (Id 0) : « Soon » ; jeu TEST ou vitrine : le texte d'api.unavailable().
-- Seuls les paliers au-dessus du plus haut possédé sont proposés à l'achat (un clic sur un autre ne fait rien).
-- Écran UI_TrainingTiers de Clément s'il est livré avec ses éléments (Contract/UI), sinon une version grise du code aux
-- mêmes noms (attribut CodeFallback) ; le code ne touche que les textes, la visibilité, les clones de List.Template et
-- Enabled (Title : le texte de Clément, écrit seulement dans la version grise). Le serveur décide de tout : l'achat
-- ouvre la fenêtre de Roblox (api.buy) et l'effet arrive par les attributs Pass<Clé>.
--
-- API :
--   TrainingTiers.ScreenName    "UI_TrainingTiers"
--   TrainingTiers.Open(api)     api = { owned: (key) -> boolean, price: (id) -> number?, buy: (key) -> (),
--                                       unavailable: () -> string?,  -- texte à la place du prix (TEST, vitrine), sinon nil
--                                       displayOrder: number? }      -- version grise : au-dessus de cet ordre
--   TrainingTiers.Close()
--   TrainingTiers.IsOpen() -> boolean
--   TrainingTiers.Refresh()     appelé chaque seconde et à chaque changement d'un attribut Pass<Clé>

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Monetization = require(Shared:WaitForChild("Config"):WaitForChild("Monetization")) :: any
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find")) :: any

-- Features.ScreenFixes2212 : l'écran se lit et s'éteint par Controllers/UI/HudMask : éteint pendant un masque du HUD qui le cache,
-- il ne revient pas à la fin. Coupé ou sans HudMask (bancs à liste de modules fixe) : Enabled, comme avant.
local function maskApi(): any
	local ok, api = pcall(function(): any
		return (require :: any)(script.Parent.Parent:FindFirstChild("UI"):FindFirstChild("HudMask"))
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

export type Api = {
	owned: (key: string) -> boolean,
	price: (id: number) -> number?,
	buy: (key: string) -> (),
	unavailable: () -> string?,
	displayOrder: number?,
}

local SCREEN_NAME = "UI_TrainingTiers"
local FALLBACK_NAME = "UI_TrainingTiersFallback" -- écran de Clément présent mais incomplet
local CODE_FALLBACK_ATTRIBUTE = "CodeFallback"
local ROW_PREFIX = "Tier_"
local FALLBACK_DISPLAY_ORDER = 40 -- V0 : version grise sans ordre donné
-- Textes en anglais (L-036), V0 de Cantin (05/12). L-644 (Clément, 07/12 : « il n'y a plus de training, c'est seulement
-- speed ») : Title et Name en Speed (avant : « Training tiers », « ×%d Training »), comme les noms des paliers.
local TEXT = {
	Title = "Speed tiers",
	Rule = "You can buy any tier directly. Your highest tier applies.",
	Name = "×%d Speed",
	Owned = "Owned",
	Active = "Owned · active",
	Included = "Included",
	Buy = "Buy",
	Soon = "Soon",
	Close = "Close",
}
local MIN_BUTTON_SIZE = Vector2.new(0, 44) -- au moins 44 px de haut sur téléphone

local localPlayer = Players.LocalPlayer

type Row = { key: string, frame: GuiObject, buy: GuiObject?, status: Instance? }
type View = {
	screen: ScreenGui,
	list: GuiObject,
	template: GuiObject,
	close: GuiObject?,
	rows: { Row },
	connections: { RBXScriptConnection },
}

local TrainingTiers = {}
TrainingTiers.ScreenName = SCREEN_NAME

local view: View? = nil
local currentApi: Api? = nil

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
	root.Size = UDim2.fromScale(0.42, 0.62)
	root.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
	root.BackgroundTransparency = 0.05
	root.Parent = screen
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio = 1.05
	ratio.Parent = root

	local title = newText("TextLabel", "Title", root, TEXT.Title)
	title.Position = UDim2.fromScale(0.05, 0.03)
	title.Size = UDim2.fromScale(0.7, 0.09)
	title.TextXAlignment = Enum.TextXAlignment.Left
	local rule = newText("TextLabel", "Rule", root, TEXT.Rule)
	rule.Position = UDim2.fromScale(0.05, 0.13)
	rule.Size = UDim2.fromScale(0.9, 0.06)
	rule.TextXAlignment = Enum.TextXAlignment.Left
	rule.TextColor3 = Color3.fromRGB(210, 210, 210)
	local close = newText("TextButton", "CloseButton", root, TEXT.Close)
	close.Position = UDim2.fromScale(0.76, 0.03)
	close.Size = UDim2.fromScale(0.19, 0.09)
	local closeSize = Instance.new("UISizeConstraint")
	closeSize.MinSize = MIN_BUTTON_SIZE
	closeSize.Parent = close

	local list = Instance.new("ScrollingFrame")
	list.Name = "List"
	list.Position = UDim2.fromScale(0.05, 0.22)
	list.Size = UDim2.fromScale(0.9, 0.74)
	list.BackgroundTransparency = 1
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollBarThickness = 6
	list.Parent = root
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0.015, 0)
	layout.Parent = list

	local template = Instance.new("Frame")
	template.Name = "Template"
	template.Visible = false
	template.Size = UDim2.fromScale(1, 0.15)
	template.BackgroundColor3 = Color3.fromRGB(65, 65, 65)
	template.Parent = list
	local tierName = newText("TextLabel", "TierName", template, "")
	tierName.Position = UDim2.fromScale(0.03, 0.15)
	tierName.Size = UDim2.fromScale(0.42, 0.7)
	tierName.TextXAlignment = Enum.TextXAlignment.Left
	local status = newText("TextLabel", "Status", template, "")
	status.Position = UDim2.fromScale(0.5, 0.2)
	status.Size = UDim2.fromScale(0.46, 0.6)
	status.TextXAlignment = Enum.TextXAlignment.Right
	status.TextColor3 = Color3.fromRGB(200, 200, 200)
	local buy = newText("TextButton", "BuyButton", template, "")
	buy.Position = UDim2.fromScale(0.6, 0.12)
	buy.Size = UDim2.fromScale(0.36, 0.76)
	buy.BackgroundColor3 = Color3.fromRGB(70, 140, 70)
	local buySize = Instance.new("UISizeConstraint")
	buySize.MinSize = MIN_BUTTON_SIZE
	buySize.Parent = buy
	local price = newText("TextLabel", "Price", buy, "")
	price.Size = UDim2.fromScale(1, 1)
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
	if Find.path(template, "TierName") == nil or Find.path(template, "BuyButton") == nil then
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
			warn("[RobuxShop] UI_TrainingTiers incomplet (Root.List.Template.TierName, BuyButton) : version grise du code")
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
		return element.Activated:Connect(function()
			handler()
		end)
	end
	return element.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			handler()
		end
	end)
end

local function ladder(): { { Key: string, Multiplier: number } }
	local tiers = Monetization.TrainingTiers
	return if tiers and tiers.Ladder then tiers.Ladder else {}
end

-- Rang (1 = ×2) du plus haut palier possédé, 0 sans palier.
local function highestOwned(api: Api): number
	local highest = 0
	for index, step in ladder() do
		if api.owned(step.Key) then
			highest = index
		end
	end
	return highest
end

local function dropView(current: View)
	for _, connection in current.connections do
		connection:Disconnect()
	end
	table.clear(current.connections)
	for _, row in current.rows do
		row.frame:Destroy()
	end
	table.clear(current.rows)
end

local function buildRows(current: View)
	for _, row in current.rows do
		row.frame:Destroy() -- ses connexions partent avec lui
	end
	table.clear(current.rows)
	for index, step in ladder() do
		local frame = current.template:Clone()
		frame.Name = ROW_PREFIX .. step.Key
		frame.LayoutOrder = index
		frame.Visible = true
		local buy = Find.path(frame, "BuyButton")
		local row: Row = {
			key = step.Key,
			frame = frame,
			buy = if buy and buy:IsA("GuiObject") then buy else nil,
			status = Find.path(frame, "Status"),
		}
		setText(Find.path(frame, "TierName"), string.format(TEXT.Name, step.Multiplier))
		connectClick(row.buy, function()
			local api = currentApi
			if api and index > highestOwned(api) then
				api.buy(step.Key)
			end
		end)
		frame.Parent = current.template.Parent
		table.insert(current.rows, row)
	end
end

function TrainingTiers.Refresh()
	local current, api = view, currentApi
	if current == nil or api == nil or not isShown(current.screen) then
		return
	end
	local highest = highestOwned(api)
	local unavailable = api.unavailable()
	for index, row in current.rows do
		local pass = Monetization.PassByKey[row.key]
		local owned = api.owned(row.key)
		local status: string? = nil
		if owned then
			status = if index == highest then TEXT.Active else TEXT.Owned
		elseif index < highest then
			status = TEXT.Included
		end
		local statusLabel = row.status
		if statusLabel and statusLabel:IsA("GuiObject") and statusLabel.Visible ~= (status ~= nil) then
			statusLabel.Visible = status ~= nil
		end
		setText(row.status, status or "")
		local buy = row.buy
		if buy then
			if buy.Visible ~= (status == nil) then
				buy.Visible = status == nil
			end
			local priceText: string
			if unavailable then
				priceText = unavailable
			elseif pass == nil or pass.Id == 0 then
				priceText = TEXT.Soon
			else
				local price = api.price(pass.Id)
				priceText = if price then tostring(math.floor(price)) else TEXT.Buy
			end
			setText(Find.path(buy, "Price") or buy, priceText)
		end
	end
end

function TrainingTiers.Open(api: Api)
	currentApi = api
	local existing = view
	if existing and existing.screen.Parent == nil then
		dropView(existing) -- écran refait au réapparition (ResetOnSpawn) : on rebranche le nouveau
		view = nil
	end
	if view == nil then
		local resolved = resolveView(if api.displayOrder then api.displayOrder + 1 else FALLBACK_DISPLAY_ORDER)
		if resolved == nil then
			return
		end
		view = resolved
		local connection = connectClick(resolved.close, TrainingTiers.Close)
		if connection then
			table.insert(resolved.connections, connection)
		end
		setText(Find.path(resolved.screen, "Root.Rule"), TEXT.Rule)
	end
	local current = view :: View
	if current.screen:GetAttribute(CODE_FALLBACK_ATTRIBUTE) == true and api.displayOrder then
		current.screen.DisplayOrder = api.displayOrder + 1 -- version grise du code : au-dessus de la boutique
	end
	buildRows(current)
	current.screen.Enabled = true
	TrainingTiers.Refresh()
end

function TrainingTiers.Close()
	local current = view
	if current and isShown(current.screen) then
		turnOff(current.screen)
	end
end

function TrainingTiers.IsOpen(): boolean
	local current = view
	return current ~= nil and isShown(current.screen) and current.screen.Parent ~= nil
end

return TrainingTiers
