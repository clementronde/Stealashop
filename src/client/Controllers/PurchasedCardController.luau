--!strict
-- PurchasedCardController (22/12, L-999, Features.PurchasedCard ; client) : la carte de Clément (UI_Obtained) après l'achat
-- Robux d'un pack d'argent. Le serveur a déjà donné l'argent quand PurchaseShown arrive (MonetizationService.CashPackShown) : ici
-- rien n'est demandé ni compté, le montant affiché est le sien. Interrupteur lu par le serveur : coupé, rien n'arrive.
-- Note de Clément : docs/claude/notes/2026-12-22_bandeau_objet_vole.md ; réglages : Config/UiMotion.PurchasedCard.
--
-- Une carte à la fois, dans l'ordre des achats. Elle attend la fin d'un vol, d'une poursuite, d'une ouverture de colis, d'une
-- capture ou de l'arrivée d'un objet ; si l'un commence carte ouverte, elle se range et revient après. Écran refait (mort,
-- réapparition) : remontrée sur la copie neuve. Tant qu'elle est ouverte, le reste de l'UI est masqué (HudMask, clé MASK_KEY).
-- Écran absent de la place ou incomplet : le message d'avant (NotifyController).
-- Fermée par OkButton, un toucher sur Dim hors de Card, ou ButtonB à la manette (Config/Gamepad.Popups).
--
-- API (client) :
--   PurchasedCardController.Close()                    ferme la carte ouverte (la suivante vient après)
--   PurchasedCardController.GetState() -> { Shown: string?, Waiting: number }   clé du pack montré, cartes en attente (bancs)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local SPEC = require(Config:WaitForChild("UiMotion")).PurchasedCard
local Monetization = require(Config:WaitForChild("Monetization"))
local Format = require(Shared:WaitForChild("Format"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local UI = script.Parent:WaitForChild("UI")
local HudMask = require(UI:WaitForChild("HudMask"))
local Motion = require(UI:WaitForChild("Motion"))

local MASK_KEY = "PurchasedCard"
local SHOP_CARD = "Offer_" -- carte d'une offre dans la boutique (RobuxShopController, CARD_PREFIX)

type Purchase = { key: string, amount: number, message: string }
type Bound = { gain: TextLabel, icon: GuiObject?, gap: number? }

local PurchasedCardController = {}

local localPlayer = Players.LocalPlayer
local queue: { Purchase } = {}
local shown: Purchase? = nil
local shownGui: ScreenGui? = nil
local running = false
local bound: { [ScreenGui]: Bound } = setmetatable({}, { __mode = "k" }) :: any

local function sibling(name: string): any
	local module = script.Parent:FindFirstChild(name)
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end

-- Vol, poursuite, ouverture d'un colis, capture, ou écran d'arrivée : la carte attend.
local function occupied(): boolean
	if localPlayer:GetAttribute("Carrying") ~= nil or localPlayer:GetAttribute("StealthStore") ~= nil or localPlayer:GetAttribute("RevealProtected") == true then
		return true
	end
	for _, key in SPEC.BusyMasks do
		if HudMask.IsActive(key) then
			return true
		end
	end
	local chase = sibling("ChaseController")
	if chase and chase.IsChased() then
		return true
	end
	local feel = sibling("UiFeelController")
	return feel ~= nil and feel.GetEscapeState().Active == true
end

local function findScreen(root: Instance?): ScreenGui?
	local found = if root then root:FindFirstChild(SPEC.Screen) else nil
	return if found and found:IsA("ScreenGui") then found :: ScreenGui else nil
end

-- Éléments sans lesquels la carte ne dit pas le montant ou ne se ferme pas.
local function complete(gui: ScreenGui): boolean
	local gain, ok = Find.path(gui, "Card.Gain"), Find.path(gui, "Card.OkButton")
	return gain ~= nil and gain:IsA("TextLabel") and ok ~= nil and ok:IsA("GuiButton")
end

-- Image du pack dans la boutique : le Decal du même nom (comme RobuxShopController), sinon l'icône de sa carte.
local function packImage(key: string, asset: string): string?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	if assets then
		for _, found in Find.all(assets, asset) do
			if found:IsA("Decal") and (found :: Decal).Texture ~= "" then
				return (found :: Decal).Texture
			end
		end
	end
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	local card = if playerGui then playerGui:FindFirstChild(SHOP_CARD .. key, true) else nil
	local icon = if card then card:FindFirstChild("Icon", true) else nil
	if icon and icon:IsA("ImageLabel") and icon.Image ~= "" then
		return icon.Image
	end
	return nil
end

-- Bord gauche du texte de Gain à l'écran (px) ; nil s'il n'est pas encore mesuré.
local function textLeft(gain: TextLabel): number?
	local width, room = gain.TextBounds.X, gain.AbsoluteSize.X
	if width <= 0 or room <= 0 then
		return nil
	end
	local left = gain.AbsolutePosition.X
	if gain.TextXAlignment == Enum.TextXAlignment.Center then
		return left + (room - width) / 2
	elseif gain.TextXAlignment == Enum.TextXAlignment.Right then
		return left + room - width
	end
	return left
end

-- GainIcon à gauche du texte, à l'écart de la maquette. Écrite en Scale : juste aussi pendant l'ouverture (UIScale de Motion).
local function placeIcon(entry: Bound)
	local icon = entry.icon
	local left = textLeft(entry.gain)
	local parent = if icon then icon.Parent else nil
	if icon == nil or left == nil or parent == nil or not parent:IsA("GuiObject") then
		return
	end
	local width, room = icon.AbsoluteSize.X, (parent :: GuiObject).AbsoluteSize.X
	if width <= 0 or room <= 0 then
		return
	end
	local right = left - width * (entry.gap or SPEC.GainGap)
	local move = (right - (icon.AbsolutePosition.X + width)) / room
	icon.Position = icon.Position + UDim2.new(move, 0, 0, 0)
end

local function insideCard(gui: ScreenGui, x: number, y: number): boolean
	local card = Find.path(gui, "Card")
	if card == nil or not card:IsA("GuiObject") then
		return false
	end
	local corner, extent = (card :: GuiObject).AbsolutePosition, (card :: GuiObject).AbsoluteSize
	return x >= corner.X and x <= corner.X + extent.X and y >= corner.Y and y <= corner.Y + extent.Y
end

-- Branche une copie de l'écran, une seule fois, avant d'écrire dedans (l'écart de GainIcon est celui de la maquette).
local function bind(gui: ScreenGui): Bound
	local known = bound[gui]
	if known then
		return known
	end
	local gain = Find.path(gui, "Card.Gain") :: TextLabel
	local iconFound = Find.path(gui, "Card.GainIcon")
	local icon: GuiObject? = if iconFound and iconFound:IsA("GuiObject") then iconFound :: GuiObject else nil
	local entry: Bound = { gain = gain, icon = icon, gap = nil }
	local left = textLeft(gain)
	if icon and left and icon.AbsoluteSize.X > 0 then
		local gap = (left - icon.AbsolutePosition.X - icon.AbsoluteSize.X) / icon.AbsoluteSize.X
		entry.gap = if gap >= 0 and gap <= 1 then gap else nil
	end
	bound[gui] = entry
	Motion.Activated(Find.path(gui, "Card.OkButton") :: GuiButton):Connect(PurchasedCardController.Close)
	local dim = Find.path(gui, "Dim")
	if dim and dim:IsA("GuiObject") then
		dim.Selectable = false -- manette : la sélection va à OkButton
		dim.InputBegan:Connect(function(input: InputObject)
			local kind = input.UserInputType
			if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then
				return
			end
			-- un cadre qui n'est pas Active laisse passer le toucher : dans la carte, rien
			if not insideCard(gui, input.Position.X, input.Position.Y) then
				PurchasedCardController.Close()
			end
		end)
	end
	return entry
end

local function setText(gui: ScreenGui, path: string, text: string)
	local label = Find.path(gui, path)
	if label and label:IsA("TextLabel") then
		label.Text = text
	end
end

local function show(gui: ScreenGui, purchase: Purchase)
	shown, shownGui = purchase, gui
	local entry = bind(gui)
	local product = Monetization.ProductByKey[purchase.key]
	setText(gui, "Card.Tag", SPEC.Tag)
	setText(gui, "Card.ItemName", if product then string.upper(product.DisplayName) else "") -- L-1042 : en capitales
	entry.gain.Text = string.format(SPEC.Gain, Format.money(purchase.amount))
	local icon = Find.path(gui, "Card.Icon")
	local image = if product then packImage(purchase.key, product.Icon) else nil
	if icon and icon:IsA("ImageLabel") and image then
		icon.Image = image
	end
	HudMask.Push(MASK_KEY, { KeepScreens = { SPEC.Screen }, Also = table.clone(SPEC.Also) })
	Motion.Open(gui)
	task.spawn(function()
		repeat
			task.wait() -- le texte est mesuré à l'image suivante
			if shown ~= purchase or shownGui ~= gui then
				return
			end
			placeIcon(entry)
		until Motion.GetState(gui) ~= "Opening"
	end)
end

-- Cache la carte ouverte et rend le reste de l'UI. Renvoie l'achat qu'elle montrait.
local function hide(): Purchase?
	local purchase, gui = shown, shownGui
	shown, shownGui = nil, nil
	if gui and gui.Parent ~= nil then
		Motion.Close(gui)
	end
	HudMask.Pop(MASK_KEY)
	return purchase
end

-- Un tour : range la carte si le moment ne va plus, sinon montre la suivante.
local function step()
	local current = shownGui
	if current then
		if current.Parent ~= nil and not HudMask.IsShown(current) then
			hide() -- éteinte par un autre code : fermée, le masque ne reste jamais seul
			return
		end
		if current.Parent == nil or occupied() then
			local purchase = hide()
			if purchase then
				table.insert(queue, 1, purchase) -- elle revient en tête, rien n'est perdu
			end
		end
		return
	end
	local purchase = queue[1]
	if purchase == nil then
		return
	end
	local gui = findScreen(localPlayer:FindFirstChildOfClass("PlayerGui"))
	if gui == nil and findScreen(StarterGui) ~= nil then
		return -- écran en cours de copie (arrivée, réapparition)
	end
	if gui == nil or not complete(gui) then
		table.remove(queue, 1)
		local notify = sibling("NotifyController")
		if notify then
			notify.Show(purchase.message, "Info")
		end
		return
	end
	if not occupied() and Motion.GetState(gui) ~= "Closing" then
		table.remove(queue, 1)
		show(gui, purchase)
	end
end

local function run()
	if running then
		return
	end
	running = true
	while shown ~= nil or #queue > 0 do
		local ok, err = pcall(function(): any
			step()
			return nil
		end)
		if not ok then
			-- Jamais d'interface bloquée : la carte fautive laisse la place, l'UI est rendue, le message la remplace.
			warn(`[PurchasedCard] carte en erreur : {err}`)
			local purchase = hide() or table.remove(queue, 1)
			local notify = sibling("NotifyController")
			if purchase and notify then
				notify.Show(purchase.message, "Info")
			end
		end
		if shown ~= nil or #queue > 0 then
			task.wait(SPEC.Tick)
		end
	end
	running = false
end

function PurchasedCardController.Close()
	hide()
end

function PurchasedCardController.GetState(): { Shown: string?, Waiting: number }
	return { Shown = if shown then shown.key else nil, Waiting = #queue }
end

function PurchasedCardController.Start()
	local ok, err = pcall(function()
		local Net = require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
		Net.Client.PurchaseShown:Connect(function(key: string, amount: number, message: string)
			table.insert(queue, { key = key, amount = amount, message = message })
			task.spawn(run)
		end)
	end)
	if not ok then
		warn(`[PurchasedCard] remote PurchaseShown absent : {err}`)
	end
end

return PurchasedCardController
