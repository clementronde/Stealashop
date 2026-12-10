--!strict
-- ItemRobuxButton (L-440, Clément 27/11 ; Features.CosmeticRobuxBuy, Config/Monetization.ItemRobux) : le bouton violet
-- RobuxBuyButton d'une carte de UI_WeaponShop ou de UI_AuraShop (Card.Content.ButtonRow.RobuxBuyButton, prix dans
-- RobuxBuyButton.Content.RobuxPrice), côté client. Partagé par WeaponShopController et AuraShopController.
--
-- Règles (Apply) :
--   - caché : interrupteur coupé dans ce jeu (ItemRobux.Live faux, comme avant le 27/11), objet sans produit (auras,
--     poings), ou objet possédé (comme BuyButton : EquipButton prend la rangée) ;
--   - montré, RobuxPrice écrit, dans cet ordre : achats Robux fermés (jeu TEST, séance V1 candidate du DEV publié :
--     Monetization.PurchasesBlocked) → ItemRobux.TestText, comme la boutique Robux ; produit pas créé (Id 0) ou don pas
--     codé (Ready faux) → SoonText ; sinon le prix de Roblox (MarketplaceService:GetProductInfoAsync, gardé en cache, au
--     format des autres prix Robux du jeu : le nombre seul) ; pas encore lu → le prix de secours (Price), ou BuyText à 0.
--   Seuls Visible du bouton et Text de RobuxPrice sont touchés, jamais un style.
-- Clic (Prompt) : PromptProductPurchase du produit, seulement si le bouton serait montré avec un prix (ni TEST, ni Soon,
-- ni possédé) ; un 2e clic sur le même produit dans ItemRobux.PromptCooldown s est ignoré. Le serveur décide tout
-- (MonetizationService : reçu idempotent, objet donné sans débit, objet déjà possédé jamais donné deux fois).
--
-- API (client) :
--   ItemRobuxButton.Of(card) -> (bouton: GuiObject?, prix: TextLabel?)   le RobuxBuyButton de la carte et son RobuxPrice
--   ItemRobuxButton.Apply(card, itemId, owned)                          visibilité et texte (règles plus haut)
--   ItemRobuxButton.Prompt(itemId, owned) -> boolean                   ouvre la fenêtre d'achat ; true si ouverte
--   ItemRobuxButton.OnPrice(callback)                                   appelé quand un prix arrive de Roblox

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Monetization = require(script.Parent.Config.Monetization)
local Find = require(script.Parent.Contract.Find)

-- Contrat de Clément (liaison L-440).
local BUTTON = "RobuxBuyButton"
local PRICE = "RobuxPrice"
-- V0 proposé (comme la boutique Robux) : nouvel essai de lecture d'un prix chez Roblox après cette attente (s).
local PRICE_RETRY = 30

local ItemRobuxButton = {}

local prices: { [number]: number } = {}
local fetching: { [number]: boolean } = {}
local listeners: { () -> () } = {}
local promptedAt: { [number]: number } = {}

local function blocked(): boolean
	local ok, isBlocked = pcall(function(): boolean
		local closed = Monetization.PurchasesBlocked()
		return closed == true
	end)
	return not ok or isBlocked == true -- illisible : fermé (jamais d'achat ouvert par erreur)
end

-- L'offre de `itemId` dans ce jeu, ou nil (interrupteur coupé, pas de produit pour cet objet).
local function offerOf(itemId: string): Monetization.ItemRobuxOffer?
	local itemRobux = Monetization.ItemRobux
	if not itemRobux.Live then
		return nil
	end
	return itemRobux.ByItem[itemId]
end

local function onSale(offer: Monetization.ItemRobuxOffer): boolean
	return offer.Ready and offer.Id ~= 0
end

-- Prix de Roblox du produit `id` (cache), demandé une fois en tâche de fond ; les écouteurs d'OnPrice sont prévenus.
local function robloxPrice(id: number): number?
	local known = prices[id]
	if known ~= nil or fetching[id] then
		return known
	end
	fetching[id] = true
	task.spawn(function()
		local ok, info = pcall(function(): any
			return MarketplaceService:GetProductInfoAsync(id, Enum.InfoType.Product)
		end)
		local price = if ok and type(info) == "table" then info.PriceInRobux else nil
		if type(price) == "number" then
			prices[id] = price
			for _, listener in table.clone(listeners) do
				task.spawn(listener)
			end
		else
			task.delay(PRICE_RETRY, function()
				fetching[id] = nil
			end)
		end
	end)
	return nil
end

function ItemRobuxButton.Of(card: Instance): (GuiObject?, TextLabel?)
	local button = Find.path(card, BUTTON)
	if button == nil or not button:IsA("GuiObject") then
		return nil, nil
	end
	local label = Find.path(button, PRICE)
	return button :: GuiObject, if label ~= nil and label:IsA("TextLabel") then label :: TextLabel else nil
end

function ItemRobuxButton.Apply(card: Instance, itemId: string, owned: boolean)
	local button, label = ItemRobuxButton.Of(card)
	if button == nil then
		return
	end
	local offer = offerOf(itemId)
	local show = offer ~= nil and not owned
	if button.Visible ~= show then
		button.Visible = show
	end
	if offer == nil or not show or label == nil then
		return
	end
	local itemRobux = Monetization.ItemRobux
	local text: string
	if blocked() then
		text = itemRobux.TestText
	elseif not onSale(offer) then
		text = itemRobux.SoonText
	else
		local price = robloxPrice(offer.Id) or (if offer.Price > 0 then offer.Price else nil)
		text = if price ~= nil then tostring(math.floor(price)) else itemRobux.BuyText
	end
	if label.Text ~= text then
		label.Text = text
	end
end

function ItemRobuxButton.Prompt(itemId: string, owned: boolean): boolean
	local offer = offerOf(itemId)
	if offer == nil or owned or blocked() or not onSale(offer) then
		return false
	end
	local now = os.clock()
	local last = promptedAt[offer.Id]
	if last ~= nil and now - last < Monetization.ItemRobux.PromptCooldown then
		return false
	end
	promptedAt[offer.Id] = now
	local ok, err = pcall(function()
		MarketplaceService:PromptProductPurchase(Players.LocalPlayer, offer.Id)
	end)
	if not ok and RunService:IsStudio() then
		warn(`[ItemRobuxButton] fenêtre d'achat de {offer.Key} ({offer.Id}) : {err}`)
	end
	return ok
end

function ItemRobuxButton.OnPrice(callback: () -> ())
	table.insert(listeners, callback)
end

return ItemRobuxButton
