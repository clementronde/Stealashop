--!strict
-- PackShop (client ; L-1039 et L-977 point 7, Clément et Cantin 25/12 ; docs/claude/notes/2026-12-25_boutiques_cash_speed.md) : les deux
-- petites boutiques de Clément, UI_CashShop (« pas assez d'argent », CashShortController) et UI_SpeedShop (attrapé faute de Speed,
-- HelpInviteController), avec seulement les packs qui suffisent. Module d'aide (sous-dossier UI : le Loader ne le démarre pas).
--
-- Écran : Window.Packs1 à Packs3, une disposition toute prête par nombre de packs, chacune avec un cadre par pack, du nom de sa clé
-- (Config/Monetization). On montre la plus grande dont TOUS les packs suffisent : un pack trop petit n'est jamais montré.
-- Écrits : Header.TargetImage, Header.Need, Header.TargetName, <Clé>.Effect, <Clé>.BuyButton.Content.Price (et leurs ombres
-- F2R_Shadow_<Nom>), la place de Header (recentré sur ses textes : formule de la note) et du prix (RobuxShopController.PriceFit).
-- Achat au clic seulement, par RobuxShopController.BuyOffer (fenêtre d'achat de Roblox). Une seule des deux ouverte à la fois ; elle se
-- ferme dès que le joueur est occupé (Offer.Busy), ou qu'un pack montré ne suffit plus (revenu qui baisse pendant qu'elle est ouverte). Manette : fenêtre comme les autres (Motion.SetCloser).
--
-- API :
--   PackShop.Fits(kind, packs) -> boolean   l'écran est dans la place et a une disposition pour ces packs
--   PackShop.Has(kind) -> boolean           l'écran est dans la place, complet
--   PackShop.Open(kind, offer) -> boolean   vrai : affichée
--   PackShop.Screen(kind) -> ScreenGui?
--   PackShop.Close()                        ferme celle qui est ouverte, comme CloseButton (ButtonB à la manette)
--   PackShop.GetState() -> { Kind: string?, Keys: { string } }   celle qui est à l'écran (bancs)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local Format = require(Shared:WaitForChild("Format"))
local HudMask = require(script.Parent:WaitForChild("HudMask"))
local Motion = require(script.Parent:WaitForChild("Motion"))

export type Kind = "Cash" | "Speed"
export type Pack = { Key: string, Amount: number, Price: number? }
export type Offer = {
	Need: string, -- « You need $9M more »
	Target: string, -- « to buy Pickaxe »
	Image: string, -- rbxassetid, vide : pas d'image
	Missing: number, -- ce qui manque : chaque pack montré en donne au moins autant
	Packs: { Pack }, -- ceux qui suffisent (Shared/CashShort.Enough)
	Busy: () -> boolean, -- le joueur n'est plus libre : la boutique se ferme
}
type Layout = { frame: GuiObject, keys: { string } }

-- Packs : fonction de RobuxShopController qui rend les packs en vente (prix lu chez Roblox) ; Write : montant tel qu'affiché.
local KINDS = {
	Cash = { Screen = "UI_CashShop", Packs = "CashPacks", Write = Format.money },
	Speed = { Screen = "UI_SpeedShop", Packs = "SpeedPacks", Write = Format.short },
}
local LAYOUTS = 3
local TEXT = { Amount = "+%s", Buy = "Buy" } -- Buy : prix pas encore lu chez Roblox (L-617)
local WATCH = 0.25 -- s entre deux passes tant que la boutique est ouverte (prix qui arrive, montant qui change, joueur occupé)

local PackShop = {}

local localPlayer = Players.LocalPlayer
local current: { kind: Kind, gui: ScreenGui, layout: Layout }? = nil
local bound: { [ScreenGui]: boolean } = setmetatable({}, { __mode = "k" }) :: any

local function robuxShop(): any
	local module = script.Parent.Parent:FindFirstChild("RobuxShopController")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end

function PackShop.Screen(kind: Kind): ScreenGui?
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	local found = if playerGui then playerGui:FindFirstChild(KINDS[kind].Screen) else nil
	return if found and found:IsA("ScreenGui") then found :: ScreenGui else nil
end

local function buttonOf(root: Instance, name: string): GuiButton?
	local found = root:FindFirstChild(name)
	return if found and found:IsA("GuiButton") then found :: GuiButton else nil
end

-- Les dispositions complètes de l'écran (une croix, un BuyButton par pack), de la plus grande à la plus petite.
local function layoutsOf(gui: ScreenGui): { Layout }
	local layouts: { Layout } = {}
	local window = gui:FindFirstChild("Window")
	for count = LAYOUTS, 1, -1 do
		local frame = if window then window:FindFirstChild("Packs" .. count) else nil
		if frame and frame:IsA("GuiObject") and buttonOf(frame, "CloseButton") ~= nil then
			local keys: { string } = {}
			for _, child in frame:GetChildren() do
				if child:IsA("GuiObject") and buttonOf(child, "BuyButton") ~= nil then
					table.insert(keys, child.Name)
				end
			end
			if #keys == count then
				table.insert(layouts, { frame = frame :: GuiObject, keys = keys })
			end
		end
	end
	return layouts
end

local function packOf(packs: { Pack }?, key: string): Pack?
	if packs ~= nil then
		for _, pack in packs do
			if pack.Key == key then
				return pack
			end
		end
	end
	return nil
end

local function layoutFor(gui: ScreenGui, packs: { Pack }): Layout?
	for _, layout in layoutsOf(gui) do
		local fits = true
		for _, key in layout.keys do
			fits = fits and packOf(packs, key) ~= nil
		end
		if fits then
			return layout
		end
	end
	return nil
end

function PackShop.Has(kind: Kind): boolean
	local gui = PackShop.Screen(kind)
	return gui ~= nil and #layoutsOf(gui) == LAYOUTS
end

function PackShop.Fits(kind: Kind, packs: { Pack }): boolean
	local gui = PackShop.Screen(kind)
	return gui ~= nil and PackShop.Has(kind) and layoutFor(gui, packs) ~= nil
end

local function setText(root: Instance, path: string, text: string)
	local label = Find.path(root, path)
	if label == nil or not label:IsA("TextLabel") then
		return
	end
	(label :: TextLabel).Text = text
	local shadow = if label.Parent then label.Parent:FindFirstChild("F2R_Shadow_" .. label.Name) else nil
	if shadow and shadow:IsA("TextLabel") then
		(shadow :: TextLabel).Text = text
	end
end

-- Header est ancré au milieu, ses textes à gauche dans des cadres plus larges qu'eux : replacé pour que l'ensemble soit au centre.
local function centerHeader(frame: GuiObject)
	local header = frame:FindFirstChild("Header")
	local need = if header then header:FindFirstChild("Need") else nil
	local target = if header then header:FindFirstChild("TargetName") else nil
	if header == nil or not header:IsA("GuiObject") or need == nil or not need:IsA("TextLabel") or target == nil or not target:IsA("TextLabel") then
		return
	end
	local width = math.max((need :: TextLabel).TextBounds.X, (target :: TextLabel).TextBounds.X)
	local room = frame.AbsoluteSize.X
	if width <= 0 or room <= 0 then
		return -- pas encore mis en page
	end
	local left = 0.5 + ((need :: TextLabel).AbsoluteSize.X - width) / 2 / room;
	(header :: GuiObject).Position = UDim2.fromScale(left, (header :: GuiObject).Position.Y.Scale)
end

local function closeNow()
	local open = current
	current = nil
	if open ~= nil and HudMask.IsShown(open.gui) then
		Motion.Close(open.gui)
	end
end

local function bind(gui: ScreenGui)
	if bound[gui] then
		return
	end
	bound[gui] = true
	Motion.SetCloser(gui, closeNow)
	for _, layout in layoutsOf(gui) do
		local frame = layout.frame
		Motion.Activated(buttonOf(frame, "CloseButton") :: GuiButton):Connect(closeNow)
		for _, key in layout.keys do
			local buy = buttonOf(frame:FindFirstChild(key) :: Instance, "BuyButton") :: GuiButton
			Motion.Activated(buy):Connect(function()
				local open = current
				if open == nil or open.layout.frame ~= frame then
					return -- déjà fermée : un second clic n'achète rien
				end
				closeNow()
				local shop = robuxShop()
				if shop ~= nil then
					shop.BuyOffer(key, buy)
				end
			end)
		end
		for _, name in { "Header.Need", "Header.TargetName" } do
			local label = Find.path(frame, name)
			if label and label:IsA("TextLabel") then
				label:GetPropertyChangedSignal("TextBounds"):Connect(function()
					centerHeader(frame)
				end)
			end
		end
	end
end

-- Montant de chaque pack montré (celui que le serveur donnerait maintenant) et son prix, écrit dès qu'il est lu chez Roblox, icône et
-- chiffre centrés ensemble (L-981). false : un pack montré n'est plus en vente ou ne suffit plus, rien n'est écrit.
local function writePacks(kind: Kind, layout: Layout, cards: { [string]: any }, missing: number): boolean
	local shop = robuxShop()
	local packs: { Pack }? = if shop ~= nil then shop[KINDS[kind].Packs]() else nil
	for _, key in layout.keys do
		local pack = packOf(packs, key)
		if pack == nil or pack.Amount < missing then
			return false
		end
	end
	for _, key in layout.keys do
		local pack = packOf(packs, key) :: Pack
		local item = layout.frame:FindFirstChild(key) :: Instance
		setText(item, "Effect", string.format(TEXT.Amount, KINDS[kind].Write(pack.Amount)))
		setText(item, "BuyButton.Content.Price", if pack.Price ~= nil then tostring(math.floor(pack.Price)) else TEXT.Buy)
		cards[key] = cards[key] or { offer = { key = key }, buy = buttonOf(item, "BuyButton"), model = "common" }
		shop.PriceFit.refresh(cards[key])
	end
	return true
end

local priceCards: { [GuiObject]: { [string]: any } } = setmetatable({}, { __mode = "k" }) :: any -- PriceFit garde les places de Clément

function PackShop.Open(kind: Kind, offer: Offer): boolean
	local gui = PackShop.Screen(kind)
	local layout = if gui and PackShop.Has(kind) then layoutFor(gui, offer.Packs) else nil
	if gui == nil or layout == nil or offer.Busy() then
		return false
	end
	local frame = layout.frame
	local cards = priceCards[frame] or {}
	priceCards[frame] = cards
	if not writePacks(kind, layout, cards, offer.Missing) then
		return false
	end
	local open = current
	if open ~= nil and open.gui ~= gui then
		closeNow() -- une seule des deux à la fois
	end
	bind(gui)
	local image = Find.path(frame, "Header.TargetImage")
	if image and image:IsA("ImageLabel") then
		(image :: ImageLabel).Image = offer.Image
	end
	setText(frame, "Header.Need", offer.Need)
	setText(frame, "Header.TargetName", offer.Target)
	local shown = HudMask.IsShown(gui)
	for _, other in layoutsOf(gui) do
		if other.frame ~= frame or not shown then
			other.frame.Visible = false
		end
	end
	local mine = { kind = kind, gui = gui, layout = layout }
	current = mine
	Motion.Open(gui)
	Motion.Show(frame)
	task.defer(centerHeader, frame)
	task.spawn(function()
		while true do
			task.wait(WATCH)
			if current ~= mine then
				return
			elseif gui.Parent == nil or not HudMask.IsShown(gui) then
				current = nil -- éteinte par un autre
				return
			elseif offer.Busy() or not writePacks(kind, layout, cards, offer.Missing) then
				closeNow()
				return
			end
		end
	end)
	return true
end

function PackShop.Close()
	closeNow()
end

function PackShop.GetState(): { Kind: string?, Keys: { string } }
	local open = current
	if open == nil or not HudMask.IsShown(open.gui) then
		return { Kind = nil, Keys = {} }
	end
	return { Kind = open.kind, Keys = table.clone(open.layout.keys) }
end

return PackShop
