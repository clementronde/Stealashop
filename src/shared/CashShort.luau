--!strict
-- CashShort (Cantin 24/12, Features.CashShortOffer / CashShortOfferDev) : la règle commune de tout achat en argent du jeu refusé
-- faute d'argent. Le message d'avant (« Not enough cash… ») et son son restent ; juste après, la boutique Robux s'ouvre sur les
-- packs d'argent (CashShortController), ou la petite boutique UI_CashShop de Clément si elle est dans la place, avec seulement les
-- packs qui suffisent (L-1039, Clément et Cantin 25/12) ; aucun ne suffit : le message seul.
--
-- Serveur : chaque service d'achat appelle Refuse à l'endroit du refus, après son message (ShopService : armes, trails,
-- améliorations du tapis et des présentoirs, bandeau « Unlock » ; SkillTreeService : compétences ; GearService : équipements).
-- Le serveur dit seulement ce qui manque ; le client n'envoie rien, et aucun achat Robux ne part sans un clic du joueur.
-- Interrupteur lu à chaque refus : coupé, rien n'est envoyé, comme avant.
--
-- Achat par un bouton : à chaque refus. Achat par une plaque au sol (`pad`, où le refus se répète en marchant) : une fois par
-- passage sur la plaque, et au plus une fois toutes les PadInterval s.
--
-- API
--   CashShort.On() -> boolean
--   CashShort.Missing(price, cash) -> number?        dollars entiers qui manquent (au moins 1) ; nil : prix illisible ou argent suffisant
--   CashShort.PadTurn(state, pad, now) -> boolean    la plaque a-t-elle droit à son offre ? note le refus dans `state`
--   CashShort.Blocked(context) -> string?            raison de ne rien ouvrir (le message seul), nil : permis
--   CashShort.PickPack(missing, packs) -> Pack?      le plus petit pack qui couvre ce qui manque
--   CashShort.Enough(missing, packs) -> { Pack }     les packs qui couvrent ce qui manque, du plus petit au plus gros (argent ou Speed)
--   CashShort.Plan(missing, packs, context, window) -> Plan   ce que le client fait de ce refus
--   CashShort.Refuse(player, price, itemName?, pad?, icon?) serveur : envoie le refus au joueur (après le message du service)

export type Pack = { Key: string, Amount: number, Price: number? } -- Price : nil tant que le prix n'est pas lu chez Roblox
export type PadState = { last: { [string]: number }, offered: number? }
-- Moments où rien ne s'ouvre : le message seul, comme avant.
export type Context = {
	Tutorial: boolean, -- le joueur fait son tuto
	Carrying: boolean, -- il porte un objet
	Chased: boolean, -- un vigile le poursuit
	InStore: boolean, -- il est dans un magasin
	Scene: boolean, -- ouverture d'un colis, cinématique, capture : la boutique est masquée
}
export type Plan = { Mode: "None" | "Shop" | "Window", Key: string?, Packs: { Pack }?, Why: string? }

local CashShort = {}

CashShort.Switch = "CashShortOffer"
CashShort.Remote = "CashShort"
CashShort.Tab = "Cash" -- section de la boutique Robux (RobuxShopController.OpenOnOffer)
CashShort.CashAttribute = "Cash" -- argent du joueur, posé par DataService
CashShort.PadInterval = 30 -- s entre deux offres venues d'une plaque
CashShort.PadGap = 3 -- V0 : s sans refus de la plaque = le joueur en est descendu (les contacts se répètent en marchant)

local function isAmount(value: any): boolean
	return type(value) == "number" and value == value and value > 0 and value < math.huge
end

function CashShort.On(): boolean
	local ok, on = pcall(function(): boolean
		return (require(script.Parent.LiveFeatures) :: any).On(CashShort.Switch)
	end)
	return ok and on == true
end

function CashShort.Missing(price: number, cash: number?): number?
	if not isAmount(price) then
		return nil
	end
	local have = if type(cash) == "number" and cash == cash and cash > 0 then cash else 0
	if have >= price then
		return nil
	end
	return math.max(1, math.ceil(price - have))
end

function CashShort.PadTurn(state: PadState, pad: string, now: number): boolean
	local previous = state.last[pad]
	state.last[pad] = now
	if previous ~= nil and now - previous <= CashShort.PadGap then
		return false -- même passage sur la plaque
	end
	if state.offered ~= nil and now - state.offered < CashShort.PadInterval then
		return false
	end
	state.offered = now
	return true
end

function CashShort.Blocked(context: Context): string?
	if context.Tutorial then
		return "Tutorial"
	elseif context.Carrying then
		return "Carrying"
	elseif context.Chased then
		return "Chased"
	elseif context.InStore then
		return "InStore"
	elseif context.Scene then
		return "Scene"
	end
	return nil
end

function CashShort.PickPack(missing: number, packs: { Pack }): Pack?
	local best: Pack? = nil
	for _, pack in packs do
		if pack.Amount >= missing and (best == nil or pack.Amount < best.Amount) then
			best = pack
		end
	end
	return best
end

-- `packs` : les packs d'argent en vente pour ce joueur ; nil ou vide : achats fermés (jeu TEST, état du serveur pas reçu, vitrine).
function CashShort.Enough(missing: number, packs: { Pack }): { Pack }
	local enough: { Pack } = {}
	for _, pack in packs do
		if pack.Amount >= missing then
			table.insert(enough, pack)
		end
	end
	table.sort(enough, function(a: Pack, b: Pack): boolean
		return a.Amount < b.Amount
	end)
	return enough
end

-- `window` : UI_CashShop est dans la place ; elle montre les packs qui suffisent (Packs), et rien ne s'ouvre s'il n'y en a aucun.
function CashShort.Plan(missing: number, packs: { Pack }?, context: Context, window: boolean): Plan
	local why = CashShort.Blocked(context)
	if why ~= nil then
		return { Mode = "None", Why = why }
	end
	if not isAmount(missing) or packs == nil or #packs == 0 then
		return { Mode = "None", Why = "Closed" }
	end
	if window then
		local enough = CashShort.Enough(missing, packs)
		if #enough == 0 then
			return { Mode = "None", Why = "NoPack" }
		end
		return { Mode = "Window", Packs = enough }
	end
	local pack = CashShort.PickPack(missing, packs)
	return { Mode = "Shop", Key = if pack then pack.Key else nil }
end

local padStates: { [any]: PadState } = setmetatable({}, { __mode = "k" }) :: any

-- `icon` : l'image de l'achat refusé (ICON_<icon> de Clément, Contract/Icons ; Id d'une amélioration ; ou rbxassetid) ; nil : pas d'image.
function CashShort.Refuse(player: Player, price: number, itemName: string?, pad: string?, icon: string?)
	pcall(function() (require(script.Parent.Friction) :: any).Blocked(player, "Cash") end) -- L-1048 : compté, même offre coupée
	if not CashShort.On() then
		return
	end
	local missing = CashShort.Missing(price, player:GetAttribute(CashShort.CashAttribute) :: any)
	if missing == nil then
		return
	end
	if pad ~= nil then
		local state: PadState? = padStates[player]
		if state == nil then
			local fresh: PadState = { last = {}, offered = nil }
			padStates[player] = fresh
			state = fresh
		end
		if not CashShort.PadTurn(state :: PadState, pad, os.clock()) then
			return
		end
	end
	local ok, err = pcall(function()
		local Net = require(script.Parent.Net.Net) :: any
		Net.Server[CashShort.Remote]:Fire(player, missing, itemName, icon)
	end)
	if not ok then
		warn(`[CashShort] {CashShort.Remote} pas envoyé à {player.Name} : {err}`)
	end
end

return CashShort
