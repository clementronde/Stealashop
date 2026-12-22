--!strict
-- ContextOfferService (L-817, L-905 ; Réserve, Cantin 14/12) : offres Robux proposées selon l'endroit, et ce qu'elles donnent.
-- Lock 30 min, une porte de boutique cassée d'un coup, une vitrine de magasin PNJ cassée d'un coup, Quick Grab (voler à un joueur
-- sans rester appuyé). Réglages et textes : Config/ContextOffers ; ventes : Config/Monetization.ContextOfferFor ; reçus :
-- MonetizationService.ContextOffers.
--
-- Ce qui est payé (profil : Monetization.PaidUses, donc gardé en changeant de serveur et par une remise à zéro) :
--   - DoorSmash, WindowSmash, QuickGrab : utilisations restantes ; les achats s'ajoutent.
--   - Un coup : le premier coup accepté sur une porte de boutique (bot compris) ou sur une vitrine PNJ la casse
--     (WindowService.TakeOneHit), et l'utilisation part dans la même exécution. Un coup refusé (verrou, bouclier, débutant, tuto
--     du propriétaire, interdiction, zone safe, un seul braquage à la fois…) l'est avant, par les règles de WindowService : rien
--     n'est retiré. Pas retirée non plus quand le coup cassait de toute façon, ni sur une cible d'événement.
--   - Quick Grab : l'objet est pris dès l'appui, chez un joueur ou le bot (présentoir et sol) ; retiré seulement quand l'objet est
--     pris. Toutes les autres règles du vol restent (PvPService).
--   - Lock 30 min : SkillTreeService.LockFor, comme Lock 10 min (s'ajoute à la fin du verrou en cours). LockSeconds = secondes
--     payées pas encore passées, relevées toutes les Interval s ; le verrou gratuit ou de Lock 10 min en cours passe d'abord. Au
--     retour, sur un autre serveur, le reste est reverrouillé. Le temps ne passe pas hors du jeu (sa boutique n'y est pas).
--   - Jamais pendant le tuto du joueur (Monetization.TutorialNoPaidOffers) : ni proposé, ni utilisé.
-- Proposition : toutes les Interval s, l'attribut ContextOffer du Player = clé de l'offre qui a un sens là où il est (absent : aucune),
-- jamais une offre que Monetization.ContextOfferFor ne vend pas, ni une utilisation qu'il a déjà. Le remote PromptContextOffer refait
-- le même calcul avant d'ouvrir la fenêtre d'achat. L'écran est à Clément (UI_ContextOffer) : ici, aucun visuel.
-- Features.ContextOffers éteint : rien de proposé, de retiré ni d'écrit ; ce qui est payé attend.
--
-- API :
--   ContextOfferService.IsOn() -> boolean
--   ContextOfferService.Uses(player, key) -> number            utilisations payées qui restent (0 : éteint, aucune ou pas de profil)
--   ContextOfferService.OfferFor(player) -> string?            clé de l'offre proposée à ce joueur, là où il est maintenant
--   ContextOfferService.GrantFor(player, offer) -> (boolean, string?)   reçu d'achat, sans yield ni sauvegarde ; false : rien n'est
--       changé ; true : écrit au profil (jamais d'erreur après, sinon l'achat serait donné deux fois)

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local BaseShield = require(Shared.Config.BaseShield)
local ContextOffers = require(Shared.Config.ContextOffers)
local Monetization = require(Shared.Config.Monetization)
local PvP = require(Shared.Config.PvP)
local SkillTree = require(Shared.Config.SkillTree)
local LiveFeatures = require(Shared.LiveFeatures)
local Net = require(Shared.Net.Net)
local SafeZone = require(Shared.SafeZone)

local CarryService = require(script.Parent.CarryService)
local DataService = require(script.Parent.DataService)
local PlotService = require(script.Parent.PlotService)
local PvPService = require(script.Parent.PvPService)
local SkillTreeService = require(script.Parent.SkillTreeService)
local WindowService = require(script.Parent.WindowService)

local LOCK_KEY = "ShopLock30"
local LOCK_FIELD = "LockSeconds" -- dans Monetization.PaidUses
local ONE_HIT: { [string]: string } = { Plot = "DoorSmash", NPC = "WindowSmash" } -- genre de vitrine (WindowService) → offre
local QUICK_GRAB = "QuickGrab"

local ContextOfferService = {}
ContextOfferService.Priority = 140 -- après PvPService (120) et BaseShieldService (130)

-- Joueurs dont le verrou payé court sur la parcelle : LockSeconds suit alors le verrou.
local lockArmed: { [Player]: boolean? } = setmetatable({}, { __mode = "k" }) :: any

function ContextOfferService.IsOn(): boolean
	return LiveFeatures.On("ContextOffers")
end

local function finite(value: any): number
	return if type(value) == "number" and value == value and math.abs(value) < math.huge then value else 0
end

-- Monetization.PaidUses du profil ; `create` : créé s'il manque. nil : profil pas chargé, sans Monetization, ou rien de payé.
local function paidOf(player: Player, create: boolean?): any
	local data: any = DataService.Get(player)
	local monetization = if data then data.Monetization else nil
	if type(monetization) ~= "table" then
		return nil
	end
	if type(monetization.PaidUses) ~= "table" then
		if not create then
			return nil
		end
		monetization.PaidUses = {}
	end
	return monetization.PaidUses
end

function ContextOfferService.Uses(player: Player, key: string): number
	local paid = if ContextOfferService.IsOn() then paidOf(player) else nil
	return if paid then math.max(0, math.floor(finite(paid[key]))) else 0
end

local function publish(player: Player)
	for _, offer in ContextOffers.Offers do
		if offer.Uses ~= nil then
			local left = ContextOfferService.Uses(player, offer.Key)
			player:SetAttribute(string.format(ContextOffers.UsesAttribute, offer.Key), if left > 0 then left else nil)
		end
	end
end

-- Ce joueur peut-il se servir maintenant d'une utilisation payée ?
local function ready(player: Player, key: string): boolean
	return ContextOfferService.Uses(player, key) > 0 and not Monetization.TutorialNoPaidOffers(player)
end

local function spend(player: Player, key: string)
	local paid = paidOf(player)
	if paid then
		local left = ContextOfferService.Uses(player, key) - 1
		paid[key] = if left > 0 then left else nil
		publish(player)
	end
end

-- Lock 30 min --------------------------------------------------------------------------------------

local function lockLeft(plot: Instance): number
	return math.max(0, finite(plot:GetAttribute(SkillTree.Lock.UntilAttribute)) - Workspace:GetServerTimeNow())
end

-- Ajoute `seconds` au verrou de sa boutique. Une erreur ne remonte pas : LockSeconds est déjà écrit, un prochain relevé réessaie.
local function arm(player: Player, plot: Model, seconds: number)
	local before = lockLeft(plot)
	local ok, err = pcall(SkillTreeService.LockFor :: any, player, seconds)
	if not ok then
		warn(`[ContextOfferService] verrou payé de {player.Name} : {err}`)
	end
	lockArmed[player] = if lockLeft(plot) > before + seconds - 1 then true else nil
end

-- Met d'accord le verrou de la parcelle et ce qui reste payé (LockSeconds).
local function syncLock(player: Player)
	local paid = paidOf(player)
	local owed = if paid then finite(paid[LOCK_FIELD]) else 0
	local plot = PlotService.GetPlot(player)
	if paid == nil or owed <= 0 or plot == nil or not SkillTree.LockOn() then
		lockArmed[player] = nil
		return
	end
	local left = lockLeft(plot)
	if lockArmed[player] then
		paid[LOCK_FIELD] = if left > 0 then math.min(owed, left) else nil
	elseif owed > left then
		arm(player, plot, owed - left)
	else
		lockArmed[player] = true
	end
end

-- Reçu -----------------------------------------------------------------------------------------------

function ContextOfferService.GrantFor(player: Player, offer: Monetization.ContextOffer): (boolean, string?)
	if not ContextOfferService.IsOn() then
		return false, "context offers disabled"
	end
	local paid = paidOf(player, true)
	if paid == nil then
		return false, "profile not loaded"
	end
	if offer.Product.LockMinutes ~= nil then
		local seconds = finite(offer.Product.LockMinutes) * 60
		local plot = PlotService.GetPlot(player)
		if seconds <= 0 or plot == nil then
			return false, "bad duration or no shop"
		end
		syncLock(player) -- un reste payé pas encore reposé passe d'abord
		paid[LOCK_FIELD] = finite(paid[LOCK_FIELD]) + seconds
		arm(player, plot, seconds)
		return true, `{seconds} s de verrou`
	end
	local uses = finite(offer.Uses)
	if uses < 1 then
		return false, "bad uses"
	end
	paid[offer.Key] = math.max(0, math.floor(finite(paid[offer.Key]))) + uses
	local ok, err = pcall(function()
		publish(player);
		(Net.Server.Notify :: any):Fire(player, (ContextOffers.Messages :: any)[offer.Key], "Success")
	end)
	if not ok then
		warn(`[ContextOfferService] {player.Name} : {offer.Key} écrit, mais {err}`)
	end
	return true, `{uses} utilisation(s) de {offer.Key}`
end

-- Proposition --------------------------------------------------------------------------------------

function ContextOfferService.OfferFor(player: Player): string?
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if
		humanoid == nil
		or humanoid.Health <= 0
		or DataService.Get(player) == nil
		or Monetization.TutorialNoPaidOffers(player)
		or CarryService.IsCarrying(player)
	then
		return nil
	end
	-- En vente ici, et pas déjà en réserve chez lui.
	local function sold(key: string): boolean
		return Monetization.ContextOfferFor(key) ~= nil and ContextOfferService.Uses(player, key) == 0
	end
	local own = PlotService.GetPlot(player)
	if sold(LOCK_KEY) and own ~= nil and SkillTree.LockOn() and PvPService.IsInside(player, own) then
		return LOCK_KEY
	end
	if sold(QUICK_GRAB) then
		for _, plot in PlotService.GetPlots() do
			if plot ~= own and PvPService.IsInside(player, plot) and PvPService.Refusal(player, plot, true) == nil then
				return QUICK_GRAB
			end
		end
	end
	if not (sold(ONE_HIT.Plot) or sold(ONE_HIT.NPC)) then
		return nil
	end
	local kind, model = WindowService.NearestIntact(player, PvP.ScoutDistance)
	local key = if kind then ONE_HIT[kind] else nil
	if key == nil or model == nil or not sold(key) then
		return nil
	elseif kind == "Plot" then
		local closed = lockLeft(model) > 0
			or BaseShield.Left(model, Workspace:GetServerTimeNow()) > 0
			or PvPService.Refusal(player, model, false) ~= nil
		return if closed then nil else key
	end
	return if SafeZone.ContainsPlayer(player) then nil else key
end

-- Remote PromptContextOffer. Rien de donné ici : le reçu le fait.
local function onPrompt(player: Player, key: string)
	local offer = if ContextOfferService.IsOn() and ContextOfferService.OfferFor(player) == key then Monetization.ContextOfferFor(key) else nil
	if offer == nil then
		return
	end
	local ok, err = pcall(function()
		MarketplaceService:PromptProductPurchase(player, offer.Id)
	end)
	if not ok then
		warn(`[ContextOfferService] fenêtre d'achat de {key} pour {player.Name} : {err}`)
	end
end

local function step(player: Player, on: boolean)
	if on then
		syncLock(player)
	else
		lockArmed[player] = nil
	end
	publish(player)
	player:SetAttribute(ContextOffers.Attribute, if on then ContextOfferService.OfferFor(player) else nil)
end

function ContextOfferService.Init()
	WindowService.TakeOneHit = function(player: Player, kind: string): boolean
		local key = ONE_HIT[kind]
		if key == nil or not ready(player, key) then
			return false
		end
		spend(player, key)
		return true
	end
	PvPService.QuickGrab = function(player: Player, taken: boolean): boolean
		if taken then
			spend(player, QUICK_GRAB)
			return true
		end
		return ready(player, QUICK_GRAB)
	end
	-- pcall : remote absent d'un ancien Net/Definitions (bancs).
	local ok, err = pcall(function()
		(Net.Server :: any).PromptContextOffer:Connect(onPrompt)
	end)
	if not ok then
		warn(`[ContextOfferService] PromptContextOffer pas branché : {err}`)
	end
end

function ContextOfferService.Start()
	local wasOn = false
	while true do
		task.wait(ContextOffers.Interval)
		local on = ContextOfferService.IsOn()
		if on or wasOn then
			for _, player in Players:GetPlayers() do
				local ok, err = pcall(step :: any, player, on)
				if not ok then
					warn(`[ContextOfferService] relevé de {player.Name} : {err}`)
				end
			end
		end
		wasOn = on
	end
end

return ContextOfferService
