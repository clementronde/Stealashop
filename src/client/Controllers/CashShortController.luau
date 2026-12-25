--!strict
-- CashShortController (Cantin 24/12, Features.CashShortOffer / CashShortOfferDev ; client) : un achat en argent du jeu vient d'être
-- refusé faute d'argent (remote CashShort, envoyé par Shared/CashShort.Refuse juste après le message « Not enough cash… »).
-- La règle est dans Shared/CashShort.Plan ; ici, seulement l'état du joueur et l'ouverture :
--   - carte UI_CashOffer de Clément dans la place (facultative, Contract/UI) : la carte, à chaque refus. Aucun pack ne couvre ce qui
--     manque (Cantin 25/12) : pas de pack proposé, donc ni BuyButton ni PackAmount, l'image du plus gros pack ; MoreButton reste.
--     BuyButton achète ce pack (RobuxShopController.BuyOffer : la fenêtre d'achat de Roblox, rien sans ce clic), MoreButton ouvre
--     la boutique sur les packs d'argent, CloseButton ferme. L-1039 (validée par Clément le 24/12) : PackAmount = le montant du
--     pack proposé, PackImages = son image seule (enfant du nom de sa clé, « Cash60 »), prix en chiffres seuls ; Message est écrit
--     par Clément ; elle s'ouvre depuis son centre (OPEN_FROM à 1 en OPEN_INFO). Manette : Config/Gamepad.Popups ;
--   - sinon la boutique Robux s'ouvre sur la section de l'argent (RobuxShopController.OpenOnOffer, comme le « + » du HUD), arrêtée
--     sur le plus petit pack qui couvre ce qui manque s'il y en a un ;
--   - tuto, objet porté, poursuite, magasin, ouverture d'un colis ou cinématique (écran masqué par HudMask), achats fermés : rien,
--     le message seul.
-- Rien n'est envoyé au serveur. Aucun écran n'est construit ici.
--
-- API (client) :
--   CashShortController.Close()                ferme la carte ouverte, comme CloseButton (ButtonB à la manette)
--   CashShortController.GetState() -> { Last: CashShort.Plan?, Card: string? }   dernier refus traité, pack de la carte ouverte (bancs)
--   CashShortController.PlayerBusy() -> boolean   le joueur n'est pas libre : un moment de CashShort.Blocked, ou un chrono de vitrine ou
--                                          de braquage qui court (MomentOfferController, HelpInviteController)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CashShort = require(Shared:WaitForChild("CashShort"))
local Format = require(Shared:WaitForChild("Format"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local UI = script.Parent:WaitForChild("UI")
local HudMask = require(UI:WaitForChild("HudMask"))
local Motion = require(UI:WaitForChild("Motion"))

local SHOP_SCREEN = "UI_RobuxShop_v2"
local TEXT = { Missing = "You need %s more", Amount = "+%s", Buy = "Buy" } -- Buy : prix pas encore lu chez Roblox (L-617)
local PRICE_WATCH = 0.5 -- s entre deux lectures du prix tant qu'il n'est pas arrivé
local OPEN_FROM = 0.9 -- L-1039 : « depuis le centre, 0,9 à 1 en 0,15 s »
local OPEN_INFO = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out) -- V0 : la courbe

type Bound = { key: string }

local CashShortController = {}

local localPlayer = Players.LocalPlayer
local last: CashShort.Plan? = nil
local bound: { [ScreenGui]: Bound } = setmetatable({}, { __mode = "k" }) :: any

local function sibling(name: string): any
	local module = script.Parent:FindFirstChild(name)
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end

local function screen(name: string): ScreenGui?
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	local found = if playerGui then playerGui:FindFirstChild(name) else nil
	return if found and found:IsA("ScreenGui") then found :: ScreenGui else nil
end

local function button(gui: ScreenGui, path: string): GuiButton?
	local found = Find.path(gui, path)
	return if found and found:IsA("GuiButton") then found :: GuiButton else nil
end

-- La carte de Clément, seulement avec ses trois boutons.
local function cardScreen(): ScreenGui?
	local gui = screen(CashShort.Screen)
	if gui == nil or button(gui, "Card.BuyButton") == nil or button(gui, "Card.MoreButton") == nil or button(gui, "Card.CloseButton") == nil then
		return nil
	end
	return gui
end

-- Scène : la boutique Robux est masquée par HudMask (ouverture d'un colis, capture, cinématique…). Une autre fenêtre ouverte
-- ne la masque pas (PanelFocus garde les fenêtres).
local function context(): CashShort.Context
	local target = screen(SHOP_SCREEN)
	local step = localPlayer:GetAttribute("TutorialStep")
	local chase = sibling("ChaseController")
	local chased = false
	if chase ~= nil and type(chase.IsChased) == "function" then
		local ok, value = pcall(chase.IsChased)
		chased = ok and value == true
	end
	return {
		Tutorial = type(step) == "number" and step > 0,
		Carrying = localPlayer:GetAttribute("Carrying") ~= nil,
		Chased = chased,
		InStore = localPlayer:GetAttribute("StealthStore") ~= nil,
		Scene = localPlayer:GetAttribute("RevealProtected") == true or (target ~= nil and HudMask.IsMasked(target)),
	}
end

-- Texte, et son ombre F2R_Shadow_<Nom> (sœur, faite par le convertisseur de Clément).
local function setText(gui: ScreenGui, path: string, text: string)
	local label = Find.path(gui, path)
	if label and label:IsA("TextLabel") then
		(label :: TextLabel).Text = text
		local shadow = if label.Parent then label.Parent:FindFirstChild("F2R_Shadow_" .. label.Name) else nil
		if shadow and shadow:IsA("TextLabel") then
			(shadow :: TextLabel).Text = text
		end
	end
end

local function closeCard(gui: ScreenGui)
	if HudMask.IsShown(gui) then
		Motion.Close(gui)
	end
end

local function bindCard(gui: ScreenGui): Bound
	local entry = bound[gui]
	if entry then
		return entry
	end
	local fresh: Bound = { key = "" }
	bound[gui] = fresh
	Motion.SetOpening(gui, OPEN_FROM, OPEN_INFO)
	local buy = button(gui, "Card.BuyButton") :: GuiButton
	Motion.Activated(buy):Connect(function()
		local shop = sibling("RobuxShopController")
		closeCard(gui)
		if shop ~= nil and fresh.key ~= "" then
			shop.BuyOffer(fresh.key, buy)
		end
	end)
	Motion.Activated(button(gui, "Card.MoreButton") :: GuiButton):Connect(function()
		local shop = sibling("RobuxShopController")
		closeCard(gui)
		if shop ~= nil then
			shop.OpenOnOffer(CashShort.Tab, if fresh.key ~= "" then fresh.key else nil)
		end
	end)
	Motion.Activated(button(gui, "Card.CloseButton") :: GuiButton):Connect(function()
		closeCard(gui)
	end)
	return fresh
end

local function packOf(packs: { CashShort.Pack }?, key: string): CashShort.Pack?
	if packs ~= nil then
		for _, pack in packs do
			if pack.Key == key then
				return pack
			end
		end
	end
	return nil
end

-- Le pack qui donne le plus.
local function biggestOf(packs: { CashShort.Pack }): CashShort.Pack
	local best = packs[1]
	for _, pack in packs do
		if pack.Amount > best.Amount then
			best = pack
		end
	end
	return best
end

-- Prix en Robux du pack `key`, lu chez Roblox par la boutique ; nil : pas encore lu.
local function priceOf(shop: any, key: string): number?
	local pack = packOf(shop.CashPacks(), key)
	return if pack ~= nil then pack.Price else nil
end

-- L'image du pack `key`, seule montrée dans Card.PackImages.
local function showImage(gui: ScreenGui, key: string)
	local images = Find.path(gui, "Card.PackImages")
	if images == nil then
		return
	end
	for _, image in images:GetChildren() do
		if image:IsA("GuiObject") then
			image.Visible = image.Name == key
		end
	end
end

local function priceText(shop: any, key: string): string
	local price = priceOf(shop, key)
	return if price ~= nil then tostring(price) else TEXT.Buy
end

local function onShort(missing: number, itemName: string?)
	if not CashShort.On() then
		return
	end
	local shop = sibling("RobuxShopController")
	if shop == nil then
		return
	end
	local card = cardScreen()
	local packs: { CashShort.Pack }? = shop.CashPacks()
	local plan = CashShort.Plan(missing, packs, context(), card ~= nil)
	last = plan
	if plan.Mode == "Shop" then
		shop.OpenOnOffer(CashShort.Tab, plan.Key)
	elseif plan.Mode == "Card" and card ~= nil and packs ~= nil then
		local entry = bindCard(card)
		local key = plan.Key
		local pack = if key ~= nil then packOf(packs, key) else nil
		entry.key = key or ""
		setText(card, "Card.ItemName", itemName or "")
		setText(card, "Card.Missing", string.format(TEXT.Missing, Format.money(missing)));
		(button(card, "Card.BuyButton") :: GuiButton).Visible = pack ~= nil
		setText(card, "Card.PackAmount", if pack then string.format(TEXT.Amount, Format.money(pack.Amount)) else "")
		showImage(card, (pack or biggestOf(packs)).Key)
		if key ~= nil then
			setText(card, "Card.BuyButton.Price", priceText(shop, key))
		end
		Motion.Open(card)
		if key == nil then
			return
		end
		-- L-617 : prix lu chez Roblox ; « Buy » en attendant, écrit dès qu'il arrive (carte encore ouverte sur ce pack).
		task.spawn(function()
			while priceOf(shop, key) == nil do
				task.wait(PRICE_WATCH)
				if entry.key ~= key or card.Parent == nil or not HudMask.IsShown(card) then
					return
				end
			end
			setText(card, "Card.BuyButton.Price", priceText(shop, key))
		end)
	end
end

-- Les chronos viennent de HeistController, à jour dès le message du serveur ; le HUD, lui, ne se redessine qu'à l'image suivante.
function CashShortController.PlayerBusy(): boolean
	if CashShort.Blocked(context()) ~= nil then
		return true
	end
	local heist = sibling("HeistController")
	if heist ~= nil then
		if heist.InHeist() == true then
			return true -- vitrine cassée, chrono caché (HeistNoTimer)
		end
		local now = Workspace:GetServerTimeNow()
		for _, endsAt in heist.GetTimers() do
			if endsAt > now then
				return true
			end
		end
	end
	return false
end

function CashShortController.Close()
	local card = screen(CashShort.Screen)
	if card then
		closeCard(card)
	end
end

function CashShortController.GetState(): { Last: CashShort.Plan?, Card: string? }
	local card = screen(CashShort.Screen)
	local entry = if card then bound[card] else nil
	return { Last = last, Card = if card and entry and HudMask.IsShown(card) then entry.key else nil }
end

function CashShortController.Start()
	local Net = require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
	Net.Client[CashShort.Remote]:Connect(function(missing: number, itemName: string?)
		local ok, err = pcall(function()
			onShort(missing, itemName)
		end)
		if not ok then
			warn(`[CashShort] {err}`)
		end
	end)
end

return CashShortController
