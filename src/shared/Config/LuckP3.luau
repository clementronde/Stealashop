--!strict
-- Luck P3 (Cantin, 18/12 ; étude docs/claude/notes/luck-1812/SYNTHESE.md, section 7.1 ; Features.LuckP3 / LuckP3Dev, éteints) :
-- valeurs de la Luck déterministe des colis de rayon de magasin PNJ. Lu par Shared/LuckP3 (la règle, pure), qui sert le
-- tirage du serveur (StoreHeistService.startReveal, drawRarity) et l'affichage (Shared/ChanceDetails, Shared/ItemOdds).
--
-- Luck relative x d'une ouverture, par caractéristique : x = coefficient du crochetage × boosts (CombineBoosts).
-- x = 1 : joueur à toutes les réussites, sans boost = l'équilibrage d'avant le crochetage (à 2,5 à 6 % près sur le revenu
-- moyen, écart accepté par Cantin). Plus aucun ×N tiré au hasard. Sans la compétence : aucune réussite (0/4).
--
-- Décision définitive de Cantin (18/12, plus tard) : les boosts compatibles se multiplient ENTIÈREMENT (×2 × ×3 × ×8 = ×48 ;
-- avec un événement ×3 : ×144), sans rendement décroissant ni plafond ; mutations « normales » de P3 (exposants par effet),
-- sans plafond de Luck. Les deux règles restent isolées dans CombineBoosts et ServerMutationRule, plus bas. Aucun plafond ne
-- neutralise un boost : seules les distributions elles-mêmes (non linéaires) gardent des probabilités valides.
--
-- Origine des valeurs : S = SYNTHESE.md section 7.1 ; A, B, C = études A-reference, B-mutations, C-rayons-meilleur-colis.

local DeepFreeze = require(script.Parent.DeepFreeze)

-- Facteur de boost lisible (fini, au moins `minimum`), sinon ×1 : comme Shared/OpenLuck.
local function factor(value: any, minimum: number): number
	if type(value) == "number" and value == value and value >= minimum and value < math.huge then
		return value
	end
	return 1
end

export type Boosts = {
	Personal: any, -- dose ×3 Luck × gamepass ×2 Luck (OpenLuck.PersonalFactorOf)
	Server: any, -- Server Luck qui pèse sur le joueur (OpenLuck.ServerLuckFor)
	Skill: any, -- OpenLuck.SkillFactorOf (×1 tant que le crochetage de l'ouverture est en vigueur)
	Event: any, -- bonus d'événement compté par startReveal (LUCK ×3, admin abuse)
	Gift: any, -- cadeau du groupe (OpenLuck.GiftFactorOf)
}

-- Exposant de chaque mutation d'effet (B, formule P1 « exposants par effet ») : chance naturelle × x ^ exposant.
local MUTATION_EXPONENTS: { [string]: number } = {
	Shiny = 0.20,
	Gold = 0.25,
	Neon = 0.30,
	Diamond = 0.35,
	Glitch = 0.40,
	Hacked = 0.45,
	Rainbow = 0.50,
}

local LuckP3 = {
	-- Luck fixes équivalentes à l'ancien ×N tiré (A, section 3) : la Luck passée aux tables de rareté et de poids vaut
	-- Reference × x.
	RarityReference = 1.66,
	WeightReference = 1.584,

	-- Coefficient du crochetage selon les réussites, de 0 à toutes (S : P3 « par caractéristique » ; 5 valeurs pour une
	-- série de 4 tests ; une série d'une autre longueur : interpolé, Shared/LuckP3.Coefficient).
	Coefficients = {
		Rarity = { 0.6, 0.7, 0.8, 0.9, 1 },
		Weight = { 0.8, 0.85, 0.9, 0.95, 1 },
		Mutation = { 0.36, 0.49, 0.64, 0.81, 1 },
	},

	-- D1 (C, section 2) : dans un colis de rayon de magasin, poids des raretés SOUS le colis × x ^ -DowngradeExponent.
	DowngradeExponent = 0.5,

	-- K3 (C, section 4) : rareté des colis mis en rayon sous Server Luck f : la rareté k crans au-dessus de la plus basse de
	-- la zone × f ^ (ShelfExponent × min(k, ShelfMaxSteps)) ; la plus basse n'est jamais vidée.
	ShelfExponent = 0.4,
	ShelfMaxSteps = 3,

	MutationExponents = MUTATION_EXPONENTS,

	-- Luck totale des boosts d'une ouverture, appliquée AVANT les coefficients du crochetage (Cantin, décision définitive) :
	-- multiplication intégrale, aucun plafond.
	CombineBoosts = function(boosts: Boosts): number
		return factor(boosts.Personal, 1) * factor(boosts.Server, 1) * factor(boosts.Skill, 1) * factor(boosts.Event, 1e-3) * factor(boosts.Gift, 1)
	end,

	-- Chance, en pour cent, de la mutation d'effet `effectId` de chance naturelle `natural` (pour cent,
	-- Config/Mutations.Effects) pour la Luck des mutations `x` (coefficient × boosts, Server Luck comprise) ; `server` = la
	-- Server Luck qui pèse sur l'ouvreur (×1 sans), non lue : mutations normales de P3, la même formule avec ou sans Server
	-- Luck (Cantin : sans la variante « MS »), sans plafond de Luck. Si le total des effets dépassait 100 % (Luck au-delà
	-- d'environ ×1 000), Shared/LuckP3.EffectChances le ramène à 100 % en gardant les proportions.
	ServerMutationRule = function(effectId: string, natural: number, x: number, _server: number): number
		local exponent = MUTATION_EXPONENTS[effectId]
		if exponent == nil then
			return natural
		end
		return natural * x ^ exponent
	end,
}

export type LuckP3Config = typeof(LuckP3)

return DeepFreeze(LuckP3)
