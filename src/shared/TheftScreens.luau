--!strict
-- TheftScreens (L-1002, L-994 ; Cantin 23/12) : ce que le serveur envoie en plus aux écrans de vol de Clément, et la règle que le
-- client partage avec lui.
--   - Achats fermés (produit pas créé, Monetization REVENGE_READY à false, achats coupés) : dans le jeu DEV seulement, la victime
--     reçoit quand même RevengeOffer, avec le vrai prix prévu, pour voir UI_Revenge. L'identifiant commence par CLOSED : aucune
--     fiche dans le profil, RevengeService ne le connaît pas, un RevengeBuy avec lui ne fait rien. Mêmes objets refusés que
--     la vraie offre (objets vendus en Robux). En PROD, une offre qui ne se vend pas n'est jamais montrée.
--   - WANTED : l'objet que porte l'intrus et son revenu (mutation et poids compris).
--
-- API :
--   TheftScreens.IsClosed(theftId) -> boolean                          offre montrée sans achat possible
--   TheftScreens.SendClosedOffer(thief, victim, entry, income)         serveur (RevengeService.onSteal) ; sans yield
--   TheftScreens.Carried(theft?, owner, data?) -> (string?, number?)   serveur (WantedService) : objet volé à `owner`, $/s

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Formulas = require(Config:WaitForChild("Formulas"))
local Items = require(Config:WaitForChild("Items"))
local Monetization = require(Config:WaitForChild("Monetization"))
local Mutations = require(Config:WaitForChild("Mutations"))
local ProductIds = require(Config:WaitForChild("ProductIds"))
local Net = require(Shared:WaitForChild("Net"):WaitForChild("Net"))

local CLOSED = "Closed_"

local TheftScreens = {}

local closedCount = 0

function TheftScreens.IsClosed(theftId: string): boolean
	return string.sub(theftId, 1, #CLOSED) == CLOSED
end

function TheftScreens.SendClosedOffer(thief: Player, victim: Player, entry: any, income: number)
	local def = Items.ById[entry.Id]
	if def == nil or ProductIds.IsDev ~= true or not Monetization.RevengeOn() then
		return
	end
	if (def :: any).Exclusive == true or table.find(Monetization.Crate.Items, entry.Id) ~= nil then
		return
	end
	for _, offer in Monetization.Revenge.Offers do
		if table.find(offer.Rarities, def.Rarity) ~= nil then
			closedCount += 1
			local effect = if entry.Mutation then entry.Mutation.Effect else nil;
			(Net.Server :: any).RevengeOffer:Fire(
				victim,
				`{CLOSED}{closedCount}`,
				thief.UserId,
				thief.DisplayName,
				entry.Id,
				income,
				offer.Price,
				entry.Weight,
				effect
			)
			return
		end
	end
end

function TheftScreens.Carried(theft: any, owner: Player, data: any): (string?, number?)
	if theft == nil or theft.Victim ~= owner then
		return nil, nil
	end
	local entry = if data then data.Items[theft.ItemUid] else nil
	local ok, income = pcall(function(): number
		local factor = if entry then Mutations.IncomeMultiplier(entry.Mutation, entry.Weight) else 1
		return Formulas.RoundIncome(Formulas.ItemIncome(theft.ItemId) * factor)
	end)
	return theft.ItemId, if ok then income else nil
end

return TheftScreens
