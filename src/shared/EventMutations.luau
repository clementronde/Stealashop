--!strict
-- EventMutations (Cantin 21/12 : « donner des mutations Disco et Meteor aux objets pendant ces événements » ;
-- Features.EventMutations / EventMutationsDev, éteints tant que les visuels de Clément manquent). Pendant l'admin abuse à
-- thème DISCO ou METEOR SHOWER (attribut AdminAbuseTheme du Workspace, posé et retiré par AdminAbuseService), un objet
-- sorti d'un colis de rayon (magasin, camion, fourgon, coffre, pluie : StoreHeistService) peut recevoir la mutation de
-- l'événement (Config/Mutations.EventEffects : chance, revenu).
--   Règle : l'effet ordinaire est tiré d'abord, exactement comme avant ; puis, avec la chance de l'événement (fixe, la Luck
--   ne la change pas), la mutation de l'événement prend sa place, sauf s'il rapporte plus (jamais une perte).
--   L'événement se lit à l'attribut seul, sans l'heure : le tirage du serveur et la vue des chances disent la même chose.
-- Coupé, ou hors de ces événements : aucun tirage en plus, aucune ligne en plus.
--
--   EventMutations.Current() -> Entry?               la mutation de l'événement en cours, nil sinon
--   EventMutations.Roll(rng, mutation) -> Mutation?  la mutation de l'objet, événement compris
--   EventMutations.Lines(lines) -> lines             lignes { Id, Percent } de Shared/ChanceDetails (effets puis « None ») :
--                                                    les vraies chances avec l'événement, sa ligne juste avant « None »

local Workspace = game:GetService("Workspace")

local Shared = script.Parent
local Mutations = require(Shared.Config.Mutations)

local EventMutations = {}

function EventMutations.Current(): Mutations.Entry?
	local ok, entry = pcall(function(): any
		if ((require :: any)(Shared:FindFirstChild("LiveFeatures"))).On("EventMutations") ~= true then
			return nil
		end
		local theme = Workspace:GetAttribute((require(Shared.Config.AdminAbuse) :: any).ThemeAttribute)
		for _, candidate in Mutations.EventEffects do
			if candidate.Theme == theme then
				return candidate
			end
		end
		return nil
	end)
	return if ok then entry else nil
end

function EventMutations.Roll(rng: Random, mutation: Mutations.Mutation?): Mutations.Mutation?
	local event = EventMutations.Current()
	if event == nil or rng:NextNumber() * 100 >= event.Chance then
		return mutation
	end
	if mutation ~= nil and mutation.Effect ~= nil and not Mutations.EventReplaces(event, mutation.Effect) then
		return mutation
	end
	return { Size = if mutation then mutation.Size else nil, Effect = event.Id }
end

export type Line = { Id: string, Rarity: string?, Percent: number }
function EventMutations.Lines(lines: { Line }): { Line }
	local event = EventMutations.Current()
	if event == nil then
		return lines
	end
	local out: { Line } = {}
	local taken = 0
	for _, line in lines do
		local copy: Line = { Id = line.Id, Rarity = line.Rarity, Percent = line.Percent }
		if Mutations.EventReplaces(event, copy.Id) then
			local part = copy.Percent * event.Chance / 100
			taken += part
			copy.Percent -= part
		end
		table.insert(out, copy)
	end
	table.insert(out, math.max(#out, 1), { Id = event.Id, Percent = taken })
	return out
end

return EventMutations
