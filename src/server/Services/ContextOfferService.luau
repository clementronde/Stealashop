--!strict
-- ContextOfferService (L-817, L-905 ; Réserve, Cantin 14/12) : offres Robux proposées selon l'endroit, et ce qu'elles donnent.
-- Lock 30 min, une porte de boutique cassée d'un coup, une vitrine de magasin PNJ cassée d'un coup, Quick Grab (voler à un joueur
-- sans rester appuyé). Réglages et textes : Config/ContextOffers ; ventes : Config/Monetization.ContextOfferFor ; reçus :
-- MonetizationService.ContextOffers.
--
-- Ce qui est payé (profil : Monetization.PaidUses, donc gardé en changeant de serveur et par une remise à zéro) :
--   - DoorSmash, WindowSmash, QuickGrab : utilisations restantes ; les achats s'ajoutent.
--   - Un coup : l'utilisation ne sert que sur la cible visée (`aims`) : la porte (bot compris) ou la vitrine PNJ devant laquelle il
--     a cliqué l'offre. Cible perdue (autre serveur, propriétaire parti) ou autre cible voulue : l'offre revient devant une cible
--     permise, et le clic la vise sans rien acheter. Le premier coup accepté sur elle la casse (WindowService.TakeOneHit), et
--     l'utilisation part dans la même exécution. Un coup refusé (verrou, bouclier, débutant, tuto du propriétaire, interdiction,
--     zone safe, un seul braquage à la fois…) l'est avant, par les règles de WindowService : rien n'est retiré. Pas retirée non
--     plus sous MinTargetHP des PV, quand le coup cassait de toute façon, sous une limite (Limits), ni sur une cible d'événement.
--   - Quick Grab : l'objet est pris dès l'appui, chez un joueur ou le bot (présentoir et sol) ; retiré seulement quand l'objet est
--     pris. Toutes les autres règles du vol restent (PvPService).
--   - Lock 30 min : SkillTreeService.LockFor, comme Lock 10 min (s'ajoute à la fin du verrou en cours). LockSeconds = secondes
--     payées pas encore passées, relevées toutes les Interval s d'après la fin payée (`lockEnds`, gardée à part) ; le verrou
--     gratuit ou de Lock 10 min en cours passe d'abord. La parcelle affiche moins que le reste payé (méga lock d'un admin plus
--     court, ou retiré ; retour sur un autre serveur) : reverrouillée. Le temps ne passe pas hors du jeu.
--   - Jamais pendant le tuto du joueur (Monetization.TutorialNoPaidOffers) : ni proposé, ni utilisé.
-- Proposition : toutes les Interval s, l'attribut ContextOffer du Player = clé de l'offre qui a un sens là où il est (absent : aucune),
-- jamais une offre que Monetization.ContextOfferFor ne vend pas (sauf une casse déjà payée, à viser), ni là où elle serait refusée
-- ou inutile (Lock 30 min sous bouclier de base ou protection débutant). Le remote PromptContextOffer refait le même calcul avant
-- d'ouvrir la fenêtre d'achat. L'écran est à Clément (UI_ContextOffer) : ici, aucun visuel.
-- Features.ContextOffers éteint : rien de proposé ni d'utilisé ; ce qui est payé attend. Coupé en route : un verrou payé qui court
-- encore sur la parcelle est décompté, rallumer ne redonne pas de temps.
--
-- API :
--   ContextOfferService.IsOn() -> boolean
--   ContextOfferService.Uses(player, key) -> number            utilisations payées qui restent (0 : éteint, aucune ou pas de profil)
--   ContextOfferService.OfferFor(player) -> (string?, Model?)  clé de l'offre proposée à ce joueur, là où il est maintenant, et sa
--       cible (porte ou vitrine d'un coup)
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
local DisguiseService = require(script.Parent.DisguiseService)
local SkillTreeService = require(script.Parent.SkillTreeService)
local StoreHeistService = require(script.Parent.StoreHeistService)
local WindowService = require(script.Parent.WindowService)

local LOCK_KEY = "ShopLock30"
local LOCK_FIELD = "LockSeconds" -- dans Monetization.PaidUses
local ONE_HIT: { [string]: string } = { Plot = "DoorSmash", NPC = "WindowSmash" } -- genre de vitrine (WindowService) → offre
local QUICK_GRAB = "QuickGrab"
local LIMITS = ContextOffers.Limits

local ContextOfferService = {}
ContextOfferService.Priority = 140 -- après PvPService (120) et BaseShieldService (130)

-- Verrou payé posé sur la parcelle : heure serveur de sa fin, à part de l'attribut (qu'un méga lock change).
local lockEnds: { [Player]: number? } = {}
-- Cible visée par joueur et par offre ; Owner : son propriétaire à ce moment (nil : bot ou magasin).
type Aim = { Model: Model, Owner: Player? }
local aims: { [Player]: { [string]: Aim? } } = {}
-- A20 : heure serveur de la dernière porte d'un coup, par UserId du propriétaire (ou parcelle du bot).
local smashedAt: { [any]: number } = {}
local smashing: Model? = nil -- porte cassée d'un coup dans cette exécution (A22)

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
			local left = if Monetization.TutorialNoPaidOffers(player) then 0 else ContextOfferService.Uses(player, offer.Key)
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
		local ok, err = pcall(publish :: any, player) -- une erreur ici ferait perdre l'utilisation sans la casse
		if not ok then
			warn(`[ContextOfferService] {player.Name} : {err}`)
		end
	end
end

-- Un coup : cible et limites -----------------------------------------------------------------------

local function aimedAt(player: Player, key: string, model: Model): boolean
	local aim = if aims[player] then aims[player][key] else nil
	return aim ~= nil and aim.Model == model and aim.Owner == PlotService.GetOwner(model)
end

local function shopKey(plot: Model): any
	local owner = PlotService.GetOwner(plot)
	return if owner then owner.UserId else plot
end

-- Une limite de Config/ContextOffers interdit-elle `key` sur `model` ?
local function limited(player: Player, key: string, model: Model): boolean
	if key == ONE_HIT.Plot then
		local last = smashedAt[shopKey(model)]
		return last ~= nil and Workspace:GetServerTimeNow() - last < LIMITS.DoorShopCooldown
	elseif LIMITS.WindowZonesAbove == 0 then
		return false
	end
	local data: any = DataService.Get(player)
	return finite(model:GetAttribute("Zone")) > finite(if data then data.BestHeistZone else nil) + LIMITS.WindowZonesAbove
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
	local left = lockLeft(plot)
	lockEnds[player] = if left > before + seconds - 1 then Workspace:GetServerTimeNow() + left else nil
end

-- Décompte ce qui reste payé (LockSeconds) ; `on` : reverrouille la parcelle si elle affiche moins.
local function syncLock(player: Player, on: boolean)
	local paid = paidOf(player)
	local owed = if paid then finite(paid[LOCK_FIELD]) else 0
	local plot = PlotService.GetPlot(player)
	if paid == nil or owed <= 0 or plot == nil or not SkillTree.LockOn() then
		lockEnds[player] = nil
		return
	end
	local endAt = lockEnds[player]
	if endAt then
		owed = math.min(owed, endAt - Workspace:GetServerTimeNow())
		paid[LOCK_FIELD] = if owed > 0 then owed else nil
	end
	if owed <= 0 then
		lockEnds[player] = nil
	elseif on then
		local left = lockLeft(plot)
		if owed - left > 1 then
			arm(player, plot, owed - left)
		elseif endAt == nil then
			lockEnds[player] = Workspace:GetServerTimeNow() + left
		end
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
		syncLock(player, true) -- un reste payé pas encore reposé passe d'abord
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

-- Un coup de `player` sur `model` serait-il refusé, ou sa casse payée sans effet ?
local function refusedOn(player: Player, key: string, model: Model): boolean
	if DisguiseService.IsDisguised(player) or WindowService.WouldRefuse(player, model) or limited(player, key, model) then
		return true
	elseif key == ONE_HIT.Plot then
		return lockLeft(model) > 0
			or BaseShield.Left(model, Workspace:GetServerTimeNow()) > 0
			or PvPService.Refusal(player, model, false) ~= nil
	end
	return SafeZone.ContainsPlayer(player) or StoreHeistService.BusyElsewhere(player, model)
end

function ContextOfferService.OfferFor(player: Player): (string?, Model?)
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if
		humanoid == nil
		or humanoid.Health <= 0
		or DataService.Get(player) == nil
		or Monetization.TutorialNoPaidOffers(player)
		or CarryService.IsCarrying(player)
	then
		return nil, nil
	end
	local own = PlotService.GetPlot(player)
	if
		own ~= nil
		and Monetization.ContextOfferFor(LOCK_KEY) ~= nil
		and SkillTree.LockOn()
		and PvPService.IsInside(player, own)
		and BaseShield.Left(own, Workspace:GetServerTimeNow()) <= 0
		and not PvPService.IsBeginnerProtected(player)
		and (LIMITS.OneLock == 0 or lockLeft(own) <= 0)
	then
		return LOCK_KEY, nil
	end
	if Monetization.ContextOfferFor(QUICK_GRAB) ~= nil and ContextOfferService.Uses(player, QUICK_GRAB) == 0 then
		for _, plot in PlotService.GetPlots() do
			if
				plot ~= own
				and ContextOffers.QuickGrabHere(plot)
				and PvPService.IsInside(player, plot)
				and PvPService.Refusal(player, plot, true) == nil
			then
				return QUICK_GRAB, nil
			end
		end
	end
	local kind, model, share = WindowService.NearestIntact(player, PvP.ScoutDistance)
	local key = if kind then ONE_HIT[kind] else nil
	if key == nil or model == nil or share < ContextOffers.MinTargetHP then
		return nil, nil
	end
	-- Déjà payée : à viser, sauf si cette cible l'est déjà. Sinon : en vente ici.
	local useful = if ContextOfferService.Uses(player, key) > 0 then not aimedAt(player, key, model) else Monetization.ContextOfferFor(key) ~= nil
	if not useful or refusedOn(player, key, model) then
		return nil, nil
	end
	return key, model
end

-- Remote PromptContextOffer : vise la cible de l'offre, puis ouvre la fenêtre d'achat si elle n'est pas déjà payée. Rien de donné
-- ici : le reçu le fait.
local function onPrompt(player: Player, key: string)
	if not ContextOfferService.IsOn() then
		return
	end
	local offered, model = ContextOfferService.OfferFor(player)
	if offered ~= key then
		return
	end
	if model ~= nil then
		aims[player] = aims[player] or {}
		aims[player][key] = { Model = model, Owner = PlotService.GetOwner(model) }
	end
	if ContextOfferService.Uses(player, key) > 0 then
		player:SetAttribute(ContextOffers.Attribute, nil)
		return
	end
	local offer = Monetization.ContextOfferFor(key)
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
	syncLock(player, on)
	publish(player)
	local key: string? = nil
	if on then
		key = ContextOfferService.OfferFor(player)
	end
	player:SetAttribute(ContextOffers.Attribute, key)
end

function ContextOfferService.Init()
	WindowService.TakeOneHit = function(player: Player, kind: string, model: Model, share: number): boolean
		local key = ONE_HIT[kind]
		if
			key == nil
			or not ready(player, key)
			or not aimedAt(player, key, model)
			or share < ContextOffers.MinTargetHP
			or limited(player, key, model)
		then
			return false
		end
		if kind == "Plot" then
			local now = Workspace:GetServerTimeNow()
			for shop, at in smashedAt do
				if now - at >= LIMITS.DoorShopCooldown then
					smashedAt[shop] = nil
				end
			end
			smashedAt[shopKey(model)] = now
			smashing = model
		end
		aims[player][key] = nil
		spend(player, key)
		return true
	end
	WindowService.OnBroken(function(info: WindowService.BreakInfo)
		if info.Kind == "Plot" then
			info.Model:SetAttribute(ContextOffers.SmashedAttribute, if smashing == info.Model then true else nil)
			smashing = nil
		end
	end)
	PlotService.OnPlotReleased(function(_player: Player, plot: Model)
		plot:SetAttribute(ContextOffers.SmashedAttribute, nil)
	end)
	PvPService.QuickGrab = function(player: Player, taken: boolean, plot: Model): boolean
		if taken then
			spend(player, QUICK_GRAB)
			return true
		end
		return ready(player, QUICK_GRAB) and ContextOffers.QuickGrabHere(plot)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		aims[player] = nil
		lockEnds[player] = nil
	end)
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
		if on or wasOn or next(lockEnds) ~= nil then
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
