--!strict
-- MomentOfferController (client ; Cantin 24/12) : le joueur vient d'être bloqué, le serveur le dit (remote MomentOffer,
-- Shared/MomentOffer) ; on lui propose l'achat qui le débloque, une fois le message d'avant lu (Config/MomentOffers.Delay).
--   Weapon (Features.WeaponOfferOnFail)     vitrine pas cassée à temps ET force sous celle du panneau de la zone
--       (Shared/AdvicePanel, la couleur du panneau : un joueur assez fort qui a tapé lentement ne voit rien) : l'arme suivante, nom,
--       image et prix, dans le bandeau UI_NextPurchase de Clément (UnlockBannerController.Offer) ;
--   Displays (Features.DisplayOfferOnFull)  tous ses présentoirs sont pris : le suivant en argent du jeu (ou l'étage), dans le même
--       bandeau, s'il est dans sa boutique (le serveur ne le vend que là). Tout acheté : la boutique Robux de Clément s'ouvre sur la
--       carte +4 Displays, si elle est en vente pour lui.
--
-- Rien n'est acheté sans un clic sur un prix, et le serveur seul vend ou refuse. Moments interdits : ceux de CashShort (tuto, objet
-- porté, poursuite, magasin, ouverture ou cinématique), un chrono de braquage à l'écran, une autre fenêtre ou une autre carte
-- (UI/OfferGate : une offre à la fois, attend son tour AutoOffer.ContextWait s au plus ; UI/TopSpace). Bloqué dès le message : rien,
-- le message seul. Au plus Config/MomentOffers.PerItem fois par partie et par article ; une offre jamais vraiment vue (abandonnée, ou
-- coupée tout de suite) ne compte pas. Interrupteurs coupés : rien, comme avant.
--
-- API (client) :
--   MomentOfferController.GetState() -> { Offered: { [string]: number }, Waiting: boolean }   articles déjà proposés (bancs)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local MomentOffers = require(Config:WaitForChild("MomentOffers"))
local Monetization = require(Config:WaitForChild("Monetization"))
local Zones = require(Config:WaitForChild("Zones"))
local AdvicePanel = require(Shared:WaitForChild("AdvicePanel"))
local CashShort = require(Shared:WaitForChild("CashShort"))
local MomentOffer = require(Shared:WaitForChild("MomentOffer"))
local ShopFloor = require(Shared:WaitForChild("ShopFloor"))
local CashShortController = require(script.Parent:WaitForChild("CashShortController"))
local UnlockBannerController = require(script.Parent:WaitForChild("UnlockBannerController"))
local OfferGate = require(script.Parent:WaitForChild("UI"):WaitForChild("OfferGate"))

-- Clés de Shared/AutoOffer.Order.
local BANNER_KEY = "MomentOffer"
local SHOP_KEY = "ExtraStands"

-- Attributs du Player posés par le serveur : ShopService (niveau des présentoirs), DisplayService (places de l'étage).
local STANDS_ID = "DisplaySlots" -- Config/Upgrades
local STANDS_LEVEL = "DisplaySlotsLevel"
local FLOOR_STANDS = "FloorStands"

type Offer = {
	Item: string, -- l'article, compté une fois par partie
	Key: string, -- sa place dans la file commune
	Ready: () -> boolean,
	Show: () -> boolean, -- vrai : affichée
}

local MomentOfferController = {}

local localPlayer = Players.LocalPlayer
local offered: { [string]: number } = {}
local waiting = false

local function sibling(name: string): any
	local module = script.Parent:FindFirstChild(name)
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end

local function blocked(): boolean
	local hud = sibling("HudController")
	return CashShort.Blocked(CashShortController.Context()) ~= nil or (hud ~= nil and hud.IsHeistTimerShown() == true)
end

local function bannerOffer(candidate: any): Offer
	return {
		Item = candidate.key,
		Key = BANNER_KEY,
		Ready = UnlockBannerController.CanOffer,
		Show = function(): boolean
			return UnlockBannerController.Offer(candidate, {
				Key = BANNER_KEY,
				Blocked = blocked,
				Missed = function()
					offered[candidate.key] = math.max((offered[candidate.key] or 0) - 1, 0)
				end,
			})
		end,
	}
end

local function weaponOffer(zone: number?): Offer?
	local def = if zone ~= nil then Zones[zone] else nil
	if def == nil then
		return nil
	end
	local strength = AdvicePanel.levels(localPlayer, def)
	local candidate = if strength ~= "Green" then UnlockBannerController.WeaponOffer() else nil
	return if candidate then bannerOffer(candidate) else nil
end

-- +4 Displays en vente pour ce joueur maintenant : pas possédé (réponse de Roblox reçue), utilisable dans sa boutique
-- (Monetization.ExtraStands.Gate, comme la carte), achats ouverts, et sa carte est dans l'écran.
local function extraStandsOnSale(shop: any): boolean
	local features = require(Config:WaitForChild("Features")) :: any
	local key = MomentOffers.Pass
	local pass = Monetization.PassByKey[key]
	local gate = Monetization.ExtraStands
	return features.RobuxShop == true
		and pass ~= nil
		and pass.Ready
		and pass.Id > 0
		and not Monetization.PurchasesBlocked()
		and localPlayer:GetAttribute("PassKnown" .. key) == true
		and localPlayer:GetAttribute("Pass" .. key) ~= true
		and (not gate.Gate or localPlayer:GetAttribute(gate.Attribute) == true)
		and shop.Models.tab({ key = key, pass = pass, tab = MomentOffers.ShopTab }) ~= nil
end

local function shopOffer(): Offer?
	local shop = sibling("RobuxShopController")
	if shop == nil or not extraStandsOnSale(shop) then
		return nil
	end
	return {
		Item = "Pass:" .. MomentOffers.Pass,
		Key = SHOP_KEY,
		Ready = function(): boolean
			return true
		end,
		Show = function(): boolean
			if shop.OpenOnOffer(MomentOffers.ShopTab, MomentOffers.Pass) ~= true then
				return false
			end
			local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
			local gui = if playerGui then playerGui:FindFirstChild(MomentOffers.ShopScreen) else nil
			if gui and gui:IsA("ScreenGui") then
				OfferGate.HideWhenClosed(SHOP_KEY, gui)
			else
				OfferGate.Hide(SHOP_KEY)
			end
			return true
		end,
	}
end

local function displayOffer(): Offer?
	local level = localPlayer:GetAttribute(STANDS_LEVEL)
	if type(level) ~= "number" then
		return nil -- profil pas encore publié
	end
	local floor = localPlayer:GetAttribute(FLOOR_STANDS)
	local stands = if type(floor) == "number" then floor else 0
	local cost = ShopFloor.StandCost(level, stands)
	if cost == nil then
		return shopOffer() -- tout est acheté en argent du jeu, étage compris
	elseif not UnlockBannerController.OnOwnPlot() then
		return nil
	end
	return bannerOffer({
		kind = "Upgrade",
		id = STANDS_ID,
		price = cost,
		key = `Upgrade:{STANDS_ID}:{level}`,
		title = MomentOffers.DisplayTitle,
		name = if ShopFloor.IsFloorStep(level, stands) then MomentOffers.FloorName else MomentOffers.DisplayName,
		icon = MomentOffers.DisplayIcon,
	})
end

-- Ce qu'il faut proposer maintenant pour ce moment ; nil : rien, le message seul.
local function due(moment: MomentOffer.Moment, zone: number?): Offer?
	local offer = if moment == "Weapon" then weaponOffer(zone) elseif moment == "Displays" then displayOffer() else nil
	return if offer ~= nil and (offered[offer.Item] or 0) < MomentOffers.PerItem then offer else nil
end

local function propose(moment: MomentOffer.Moment, zone: number?)
	task.wait(MomentOffers.Delay)
	local offer = due(moment, zone)
	if offer == nil then
		return
	end
	local ready = offer.Ready
	local function free(): boolean
		return not blocked() and ready()
	end
	if not OfferGate.WaitTurn(offer.Key, nil, free) then
		return -- pas son tour à temps : le prochain blocage la proposera
	end
	local now = due(moment, zone) -- relu : acheté, équipé ou parti pendant l'attente
	if now ~= nil and now.Key == offer.Key and now.Show() then
		offered[now.Item] = (offered[now.Item] or 0) + 1
	else
		OfferGate.Hide(offer.Key)
	end
end

local function onMoment(moment: MomentOffer.Moment, zone: number?)
	if waiting or not MomentOffer.On(moment) or blocked() then
		return
	end
	waiting = true
	local ok, err = pcall(propose :: any, moment, zone)
	waiting = false
	if not ok then
		warn(`[MomentOffer] {moment} : {err}`)
		for _, key in { BANNER_KEY, SHOP_KEY } do
			OfferGate.Want(key, false)
			OfferGate.Hide(key)
		end
	end
end

function MomentOfferController.GetState(): { Offered: { [string]: number }, Waiting: boolean }
	return { Offered = offered, Waiting = waiting }
end

function MomentOfferController.Start()
	local Net = require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
	Net.Client[MomentOffer.Remote]:Connect(onMoment)
end

return MomentOfferController
