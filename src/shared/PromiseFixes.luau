--!strict
-- 11/12 (audit de la surveillance de la PROD, docs/claude/notes/2026-12-11_surveillance-prod.md, « oui, lance les
-- corrections » de Cantin) : Features.PromiseFixes (partout) ou PromiseFixesDev (jeu DEV, TEST, LAB :
-- Config/ProductIds.IsDev). Lu à chaque appel (Shared/LiveFeatures). Coupé : le code d'avant, exactement.
-- Promesses faites au joueur tenues, ou tracées, en séparant le résultat attendu du défaut technique :
--   - MonetizationService.processSale : reçu tout neuf que cannotGrant refuse (arme ou trail déjà possédé, profil
--     incomplet…) : toujours NotProcessedYet (rien donné, rien noté : jamais deux fois, jamais un paiement accepté sans
--     rien), mais le joueur est prévenu et l'événement PurchaseHeld part avec Stage CannotGrant ;
--   - MonetizationService (processSale, retryPending) : événement RobuxDelivered (Product, Price) à chaque don Robux
--     réussi, à comparer aux ventes de Roblox ;
--   - RewardService.claim : don en erreur sans rien de changé dans le profil (empreinte Mark) : réclamation PAS notée
--     (le joueur réessaie), joueur prévenu, RewardClaimed Gift - Error ; don passé en partie avant l'erreur : noté comme
--     avant (jamais deux fois), RewardClaimed Gift - ErrorPartial ;
--   - UnboxService.stowItem : contrôle d'inventaire en erreur (défaut) séparé de l'inventaire plein (attendu) : l'objet
--     reste sur la tête, nouvel essai au tour suivant, un avertissement par portage ;
--   - TelemetryService.onCarryEnded : événement HeistEnded (Reason, Zone, Rarity) à chaque fin de portage d'un objet de
--     magasin PNJ (Secured, InventoryFull, Caught, Anomaly, Invalid, Died, Bat, NightClosed…) ;
--   - les avertissements de ces chemins sans nom de joueur (une ligne par défaut dans l'Error Report).

local Config = script.Parent.Config
local Features = require(Config.Features) :: any

local isDev = false
pcall(function()
	isDev = (require(Config.ProductIds) :: any).IsDev == true
end)

local PromiseFixes = {}

-- Messages au joueur (Notify), en anglais. V0 proposés (11/12), absents du doc.
PromiseFixes.Messages = {
	-- Reçu Robux pas livrable maintenant, gardé par Roblox (NotProcessedYet). %s = nom de l'offre.
	PurchaseOwned = "You already own %s, so this purchase wasn't delivered. Don't buy it again.",
	PurchaseOnHold = "%s can't be delivered right now: your purchase is on hold. Don't buy it again.",
	-- Récompense dont le don a planté : rien de noté, à réclamer de nouveau.
	RewardRetry = "Something went wrong: your gift wasn't claimed. Try again.",
	-- Récompense dont le don a planté après un début de don : notée (jamais deux fois).
	RewardPartial = "Something went wrong with your gift. If something is missing, ask for help in our Roblox group.",
}

function PromiseFixes.On(): boolean
	return Features.PromiseFixes == true or (Features.PromiseFixesDev == true and isDev)
end

-- Préfixe « <nom> : » des avertissements quand c'est coupé (texte d'avant), rien quand c'est allumé.
function PromiseFixes.Who(player: Player): string
	return if PromiseFixes.On() then "" else `{player.Name} : `
end

local function count(list: any): number
	local n = 0
	if type(list) == "table" then
		for _ in list do
			n += 1
		end
	end
	return n
end

-- Empreinte de ce qu'une récompense peut donner (argent, objets, potions, boost d'argent, armes, trails et auras).
-- Prise avant et après un don en erreur : différente, le don est passé en partie. Sans yield, ne lève jamais.
function PromiseFixes.Mark(data: any): string
	if type(data) ~= "table" then
		return ""
	end
	local potions = 0
	if type(data.PotionStock) == "table" then
		for _, n in data.PotionStock do
			potions += if type(n) == "number" then n else 0
		end
	end
	local boost = if type(data.Boosts) == "table" then data.Boosts.Cash else nil
	local tools = if type(data.Tools) == "table" then data.Tools.Owned else nil
	local cosmetics: any = if type(data.Cosmetics) == "table" then data.Cosmetics else {}
	return `{tostring(data.Cash)}|{count(data.Items)}|{potions}|{tostring(boost)}|{count(tools)}|{count(cosmetics.Trails)}|{count(cosmetics.Auras)}`
end

-- Vrai la première fois que `key` (une table : un portage) est vu ; oublié avec elle.
local seen: { [any]: boolean } = setmetatable({}, { __mode = "k" }) :: any
function PromiseFixes.Once(key: any): boolean
	if seen[key] then
		return false
	end
	seen[key] = true
	return true
end

-- Prix en Robux d'une vente de MonetizationService (Sale : lot de la caisse, palier d'Ouvrir maintenant, sinon le
-- produit), d'après Config/Monetization ; 0 s'il est illisible.
function PromiseFixes.Price(sale: any): number
	local source: any = if type(sale) ~= "table" then nil elseif sale.pack ~= nil then sale.pack elseif sale.tier ~= nil then sale.tier else sale.product
	local price = if type(source) == "table" then source.Price else nil
	return if type(price) == "number" and price == price then price else 0
end

-- Envoie un événement custom sans jamais lever (la promesse n'en dépend pas).
function PromiseFixes.Event(telemetry: any, player: Player, key: string, fields: { string }, value: number?)
	local ok, err = pcall(telemetry.LogEvent, player, key, fields, value)
	if not ok then
		warn(`[PromiseFixes] télémétrie {key} : {err}`)
	end
end

return PromiseFixes
