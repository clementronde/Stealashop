--!strict
-- CashShortController (Cantin 24/12, Features.CashShortOffer / CashShortOfferDev ; client) : un achat en argent du jeu vient d'être
-- refusé faute d'argent (remote CashShort, envoyé par Shared/CashShort.Refuse juste après le message « Not enough cash… »).
-- La règle est dans Shared/CashShort.Plan ; ici, seulement l'état du joueur et l'ouverture :
--   - carte UI_CashOffer de Clément dans la place (facultative, Contract/UI) et un pack couvre ce qui manque : la carte.
--     BuyButton achète ce pack (RobuxShopController.BuyOffer : la fenêtre d'achat de Roblox, rien sans ce clic), MoreButton ouvre
--     la boutique sur les packs d'argent, CloseButton ferme ;
--   - sinon la boutique Robux s'ouvre sur la section de l'argent (RobuxShopController.OpenOnOffer, comme le « + » du HUD), arrêtée
--     sur le plus petit pack qui couvre ce qui manque s'il y en a un ;
--   - tuto, objet porté, poursuite, magasin, ouverture d'un colis ou cinématique (écran masqué par HudMask), achats fermés : rien,
--     le message seul.
-- Rien n'est envoyé au serveur. Aucun écran n'est construit ici.
--
-- API (client) :
--   CashShortController.GetState() -> { Last: CashShort.Plan?, Card: string? }   dernier refus traité, pack de la carte ouverte (bancs)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CashShort = require(Shared:WaitForChild("CashShort"))
local Format = require(Shared:WaitForChild("Format"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local UI = script.Parent:WaitForChild("UI")
local HudMask = require(UI:WaitForChild("HudMask"))
local Motion = require(UI:WaitForChild("Motion"))

local SHOP_SCREEN = "UI_RobuxShop_v2"
local TEXT = { Message = "Not enough cash!", Missing = "You need %s more" }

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

local function setText(gui: ScreenGui, path: string, text: string)
	local label = Find.path(gui, path)
	if label and label:IsA("TextLabel") then
		(label :: TextLabel).Text = text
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
	elseif plan.Mode == "Card" and card ~= nil and plan.Key ~= nil then
		local pack: CashShort.Pack? = nil
		for _, candidate in packs :: { CashShort.Pack } do
			if candidate.Key == plan.Key then
				pack = candidate
			end
		end
		bindCard(card).key = plan.Key
		setText(card, "Card.Message", TEXT.Message)
		setText(card, "Card.ItemName", itemName or "")
		setText(card, "Card.Missing", string.format(TEXT.Missing, Format.money(missing)))
		if pack then
			setText(card, "Card.BuyButton.Price", tostring(pack.Price))
		end
		Motion.Open(card)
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
