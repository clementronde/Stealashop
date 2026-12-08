--!strict
-- Relecture du 08/12 (échecs silencieux avant la sortie) : Features.SilentFailFix (partout) ou SilentFailFixDev (jeu
-- DEV, TEST, LAB : Config/ProductIds.IsDev). Lu à chaque appel (LiveFeatures.Hot). Coupé : le code d'avant, exactement.
-- Lecteurs (serveur) :
--   - CodeService.Redeem : don du code en erreur → « Unavailable », code pas noté (avant : noté et « Redeemed ») ;
--   - MonetizationService (verifyPurchase) : gamepass « pas possédé » juste après l'achat → nouveaux essais espacés
--     (Monetization.PassCheck), comme pour une erreur ;
--   - WheelService : don du secteur en erreur → tour pas pris (ni FreeDay ni Extra), joueur prévenu.

local Config = script.Parent.Config
local Features = require(Config.Features) :: any

local isDev = false
pcall(function()
	isDev = (require(Config.ProductIds) :: any).IsDev == true
end)

local SilentFailFix = {}

function SilentFailFix.On(): boolean
	return Features.SilentFailFix == true or (Features.SilentFailFixDev == true and isDev)
end

-- Empreinte de ce qu'un don de code ou de roue peut changer dans le profil (argent, nombre d'objets, stock de potions,
-- boost d'argent). Prise avant et après un don en erreur : différente, le don est passé en partie et l'erreur garde le
-- comportement d'avant (code noté, tour pris), pour ne jamais donner deux fois. Sans yield, ne lève jamais.
function SilentFailFix.Mark(data: any): string
	if type(data) ~= "table" then
		return ""
	end
	local items = 0
	if type(data.Items) == "table" then
		for _ in data.Items do
			items += 1
		end
	end
	local potions = 0
	if type(data.PotionStock) == "table" then
		for _, count in data.PotionStock do
			potions += if type(count) == "number" then count else 0
		end
	end
	local boosts = if type(data.Boosts) == "table" then data.Boosts.Cash else nil
	return `{tostring(data.Cash)}|{items}|{potions}|{tostring(boosts)}`
end

return SilentFailFix
