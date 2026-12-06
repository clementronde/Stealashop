--!strict
-- Prize/Weigh (Cantin, 06/12 : « il faut mettre en place le poids pour tous les colis du jeu, ils sont oubliés dans
-- certains colis » ; serveur seulement) : le tirage du poids d'un objet qui sort d'un colis, la même règle partout.
--
-- La règle est celle des colis de rayon d'un magasin PNJ (StoreHeistService.startReveal, vague 62) :
--   poids = Shared/ItemWeight.Roll(rng, chance de l'ouverture) (paliers et chance : Config/Weight ; ni la zone ni la
--   rareté ne changent le tirage) ; une erreur ou une valeur absurde donne Config/ShelfOpen.Reveal.TutorialWeight ;
--   la mutation de taille (Huge, Colossal… : une étiquette) suit le poids (ItemWeight.SizeMutationFor), la mutation
--   d'effet reste celle déjà tirée.
-- StoreHeistService passe par Weigh.Roll pour ses colis de rayon (même fonction, son propre Random : mêmes tirages).
--
-- Sources qui oubliaient le poids (Features.WeightAllBoxes / WeightAllBoxesDev, lu à chaque don : LiveFeatures.Hot) :
--   - rayons d'événement (camion, fourgon blindé, coffre de la Fortune Tower sans taille garantie) et pluie d'objets :
--     StoreHeistService (reveal, DrawForZone), avec la chance de l'ouverture, comme un rayon de magasin ;
--   - objets offerts (récompenses du jour, de la semaine et du temps de jeu, roue, quêtes, codes, classement de la
--     semaine, fourgon blindé dans l'inventaire) : UnboxService.GiveItem, GiveBoxRarityItem, GiveZoneBoxItem, chance ×1
--     (leur contenu est tiré à chances fixes ; V0, comme AdminService depuis a273) ;
--   - caisse exclusive (Robux) : MonetizationService.grantCrate, chance ×1 (V0).
-- Coupé : Weigh.Forgotten ne tire rien (aucun appel au Random) et rend la mutation telle quelle ; ces objets restent
-- sans poids, comme avant (10 kg affichés, puis écrits au chargement suivant par ItemWeight.Migrate).
--
-- Le poids fait le revenu (Mutations.IncomeMultiplier, ItemWeight.IncomeFactor) : allumé, le revenu et le prix de
-- revente de ces objets suivent leur poids, comme ceux d'un objet de rayon.
--
-- API (sans yield) :
--   Weigh.On() -> boolean                                  l'interrupteur, lu maintenant
--   Weigh.Roll(rng, luck) -> (number, string?)             poids (kg) ; 2e valeur : le problème quand le repli a servi
--   Weigh.Sized(kg, mutation?) -> Mutation?                `mutation` avec la taille de ce poids (effet gardé)
--   Weigh.Forgotten(rng, luck, tutorialOnly?, mutation?) -> (number?, Mutation?)
--       pour une source qui oubliait le poids : allumé et objet tirable, (poids, mutation avec sa taille) ; coupé, ou
--       objet du tuto (TutorialOnly : jamais de poids), (nil, mutation inchangée) sans rien tirer.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local ItemWeight = require(Shared.ItemWeight)
local Mutations = require(Shared.Config.Mutations)
local ShelfOpen = require(Shared.Config.ShelfOpen)

local FEATURE = "WeightAllBoxes"

local Weigh = {}

Weigh.Feature = FEATURE

-- Shared/LiveFeatures (valeur en vigueur, paire X / XDev) ; absent (faux arbre d'un banc) : le fichier Config/Features
-- et Config/ProductIds.IsDev, la même règle.
local liveOn: ((name: string) -> boolean)? = (function(): ((name: string) -> boolean)?
	local ok, module = pcall(function(): any
		return require(Shared.LiveFeatures) :: any
	end)
	return if ok and type(module) == "table" and type(module.On) == "function" then module.On else nil
end)()

local function fileOn(): boolean
	local ok, on = pcall(function(): boolean
		local features = require(Shared.Config.Features) :: any
		if features[FEATURE] == true then
			return true
		end
		if features[FEATURE .. "Dev"] ~= true then
			return false
		end
		return (require(Shared.Config.ProductIds) :: any).IsDev == true
	end)
	return ok and on == true
end

function Weigh.On(): boolean
	if liveOn ~= nil then
		local ok, on = pcall(liveOn, FEATURE)
		return ok and on == true
	end
	return fileOn()
end

local function fallback(): number
	return ShelfOpen.Reveal.TutorialWeight
end

function Weigh.Roll(rng: Random, luck: number): (number, string?)
	local ok, kg = pcall(ItemWeight.Roll, rng, luck)
	if not ok or type(kg) ~= "number" or kg ~= kg or kg < 0 or kg >= math.huge then
		return fallback(), `ItemWeight.Roll a échoué ou renvoyé {kg} : poids de repli {fallback()} kg`
	end
	return kg, nil
end

function Weigh.Sized(kg: number, mutation: Mutations.Mutation?): Mutations.Mutation?
	local ok, size = pcall(ItemWeight.SizeMutationFor, kg)
	return Mutations.Sanitize({
		Size = if ok and type(size) == "string" then size else nil,
		Effect = if mutation then mutation.Effect else nil,
	})
end

function Weigh.Forgotten(rng: Random, luck: number, tutorialOnly: boolean?, mutation: Mutations.Mutation?): (number?, Mutations.Mutation?)
	if tutorialOnly == true or not Weigh.On() then
		return nil, mutation
	end
	local kg = Weigh.Roll(rng, luck)
	return kg, Weigh.Sized(kg, mutation)
end

return table.freeze(Weigh)
