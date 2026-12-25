--!strict
-- CashShortController (Cantin 24/12, Features.CashShortOffer / CashShortOfferDev ; client) : un achat en argent du jeu vient d'être
-- refusé faute d'argent (remote CashShort, envoyé par Shared/CashShort.Refuse juste après le message « Not enough cash… »).
-- La règle est dans Shared/CashShort.Plan ; ici, seulement l'état du joueur et l'ouverture :
--   - UI_CashShop de Clément dans la place (L-1039, validée le 25/12 ; Controllers/UI/PackShop) : « You need $9M more to buy Pickaxe »
--     et seulement les packs qui suffisent ; aucun ne suffit : rien ne s'ouvre, le message seul ;
--   - sinon la boutique Robux s'ouvre sur la section de l'argent (RobuxShopController.OpenOnOffer, comme le « + » du HUD), arrêtée
--     sur le plus petit pack qui couvre ce qui manque s'il y en a un ;
--   - tuto, objet porté, poursuite, magasin, ouverture d'un colis ou cinématique (écran masqué par HudMask), achats fermés : rien,
--     le message seul.
-- Rien n'est envoyé au serveur. Aucun écran n'est construit ici.
--
-- API (client) :
--   CashShortController.GetState() -> { Last: CashShort.Plan? }   dernier refus traité (bancs)
--   CashShortController.PlayerBusy() -> boolean   le joueur n'est pas libre : un moment de CashShort.Blocked, ou un chrono de vitrine ou
--                                          de braquage qui court (MomentOfferController, HelpInviteController)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CashShort = require(Shared:WaitForChild("CashShort"))
local Format = require(Shared:WaitForChild("Format"))
local Icons = require(Shared:WaitForChild("Contract"):WaitForChild("Icons"))
local UI = script.Parent:WaitForChild("UI")
local HudMask = require(UI:WaitForChild("HudMask"))
local PackShop = require(UI:WaitForChild("PackShop"))

local SHOP_SCREEN = "UI_RobuxShop_v2"
local TEXT = { Need = "You need %s more", Target = "to buy %s" } -- L-1039
local DISPLAYS_ICON = "UI_Icon_Displays" -- Decal d'Assets/Icons (sans préfixe ICON_)

local CashShortController = {}

local localPlayer = Players.LocalPlayer
local last: CashShort.Plan? = nil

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

-- Image de l'achat refusé (Shared/CashShort.Refuse, `icon`) ; vide si elle n'est pas livrée : jamais celle d'un autre.
local function imageOf(icon: string?): string
	if icon == nil then
		return ""
	elseif string.find(icon, "^rbxasset") ~= nil then
		return icon
	elseif icon == "Treadmill" then
		local banner = sibling("UnlockBannerController")
		return (if banner ~= nil then banner.TreadmillIcon() else nil) or ""
	elseif icon == "DisplaySlots" then
		local assets = ReplicatedStorage:FindFirstChild("Assets")
		local decal = if assets then assets:FindFirstChild(DISPLAYS_ICON, true) else nil
		return if decal and decal:IsA("Decal") then (decal :: Decal).Texture else ""
	end
	return Icons.get(icon) or ""
end

local function onShort(missing: number, itemName: string?, icon: string?)
	if not CashShort.On() then
		return
	end
	local shop = sibling("RobuxShopController")
	if shop == nil then
		return
	end
	local plan = CashShort.Plan(missing, shop.CashPacks(), context(), PackShop.Has("Cash"))
	last = plan
	if plan.Mode == "Shop" then
		shop.OpenOnOffer(CashShort.Tab, plan.Key)
	elseif plan.Mode == "Window" then
		PackShop.Open("Cash", {
			Need = string.format(TEXT.Need, Format.money(missing)),
			Target = if itemName then string.format(TEXT.Target, itemName) else "",
			Image = imageOf(icon),
			Missing = missing,
			Packs = plan.Packs or {},
			Busy = function(): boolean
				return CashShort.Blocked(context()) ~= nil
			end,
		})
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

function CashShortController.GetState(): { Last: CashShort.Plan? }
	return { Last = last }
end

function CashShortController.Start()
	local Net = require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
	Net.Client[CashShort.Remote]:Connect(function(missing: number, itemName: string?, icon: string?)
		local ok, err = pcall(function()
			onShort(missing, itemName, icon)
		end)
		if not ok then
			warn(`[CashShort] {err}`)
		end
	end)
end

return CashShortController
