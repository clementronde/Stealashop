--!strict
-- Luck P3 (Cantin, 18/12 ; études docs/claude/notes/luck-1812/SYNTHESE.md et ADDITIF.md ; Features.LuckP3 / LuckP3Dev) :
-- valeurs de la Luck déterministe des colis de rayon de magasin PNJ. Lu par Shared/LuckP3 (la règle, pure), qui sert le
-- tirage du serveur (StoreHeistService.startReveal, drawRarity) et l'affichage (Shared/ChanceDetails, Shared/ItemOdds).
--
-- VALIDATION FINALE de Cantin (18/12, nuit ; DECISION-CANTIN-ADDITIF.md) : Luck ADDITIVE, règle B de l'étude ADDITIF.md.
--   S = somme des ×N actifs (dose ×3, gamepass ×2, Server Luck ×2 / ×4 / ×8, Luck Rush ×3, boost d'admin, méga tirage
--       d'un admin), ×1 sans aucun bonus : ×2 + ×3 = ×5 ; + Server ×8 = ×13 ; + Luck Rush = ×16. Aucune multiplication
--       entre sources, aucun plafond, aucun rendement décroissant. Le cadeau du groupe et la tuile Box Luck n'y sont pas.
--   Luck utile de chaque caractéristique : x = (S − 1) + coefficient du crochetage (selon les réussites ; sans la
--       compétence : aucune réussite). x = 1 : joueur à toutes les réussites, sans bonus = l'équilibrage d'avant le
--       crochetage (à 2,5 à 6 % près sur le revenu moyen, écart accepté par Cantin). Plus aucun ×N tiré au hasard.
--   Compteur montré : S + 1 par réussite (Config/Lockpick.OnOpen.P3), ×20 au plus sans admin.
--   Mutations : joueur sans bonus : chance naturelle × coefficient ^ exposant de l'effet (MutationExponents). Avec un
--       bonus : total des objets mutés = total naturel × x, au plus 100 % (Server ×2 / ×4 / ×8 à 4/4 : 28,4 / 56,8 /
--       100 %), partagé entre les effets au prorata de chance naturelle × x ^ (MutationTilt × rang), rang de 0 (le plus
--       courant) à 1 (le plus rare) : à 100 %, la Luck en plus améliore encore la qualité.
--   Rayons sous Server Luck f : la rareté k crans au-dessus de la plus basse × f ^ (ShelfExponent × min(k, ShelfMaxSteps)).
--
-- Origine des valeurs : S = SYNTHESE.md section 7.1 ; A, B, C = études A-reference, B-mutations, C-rayons-meilleur-colis ;
-- ADD = ADDITIF.md sections 3 et 5.

local DeepFreeze = require(script.Parent.DeepFreeze)

-- Facteur de boost lisible (fini, au moins `minimum`), sinon ×1 : comme Shared/OpenLuck.
local function factor(value: any, minimum: number): number
	if type(value) == "number" and value == value and value >= minimum and value < math.huge then
		return value
	end
	return 1
end

-- Les ×N qui pèsent sur une ouverture (valeurs brutes ; illisible, absente ou ≤ ×1 : pas un bonus).
export type Boosts = {
	Dose: any, -- dose ×3 Luck de 30 min (OpenLuck.DoseFactorOf)
	Pass: any, -- gamepass ×2 Luck permanent (OpenLuck.PassFactorOf)
	Server: any, -- Server Luck qui pèse sur le joueur (OpenLuck.ServerLuckFor)
	Event: any, -- événement live Luck Rush seul (OpenLuck.P3Event)
	Admin: any, -- boost Luck d'un admin (admin abuse ; OpenLuck.P3Event)
	Mega: any?, -- méga tirage d'un admin sur ce joueur (une ouverture)
	NewPlayer: any?, -- L-1021 : premières minutes d'un nouveau joueur (OpenLuck.NewPlayer), colis de rayon de magasin seulement
}

-- Exposant de chaque mutation d'effet (B, formule P1 « exposants par effet ») pour un joueur SANS bonus : chance
-- naturelle × coefficient du crochetage ^ exposant.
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

	-- Rayons (ADD, section 5 ; validé par Cantin, générosité de la zone 2 comprise) : rareté des colis mis en rayon sous
	-- Server Luck f : la rareté k crans au-dessus de la plus basse de la zone × f ^ (ShelfExponent × min(k, ShelfMaxSteps)) ;
	-- la plus basse n'est jamais vidée. Server ×2 fait au moins aussi bien que la règle publiée dans les six zones.
	ShelfExponent = 1.1,
	ShelfMaxSteps = 2,

	MutationExponents = MUTATION_EXPONENTS,

	-- Mutations d'un joueur boosté (ADD, section 3) : penchant vers les effets rares, exposant du rang (0 à 1).
	MutationTilt = 0.5,

	-- Luck des bonus d'une ouverture : la SOMME des ×N actifs (> ×1), ×1 sans aucun. Aucun plafond.
	CombineBoosts = function(boosts: Boosts): number
		local total = 0
		local function add(value: any)
			local bonus = factor(value, 1)
			if bonus > 1 then
				total += bonus
			end
		end
		add(boosts.Dose)
		add(boosts.Pass)
		add(boosts.Server)
		add(boosts.Event)
		add(boosts.Admin)
		add(boosts.Mega)
		add(boosts.NewPlayer)
		return if total > 0 then total else 1
	end,
}

export type LuckP3Config = typeof(LuckP3)

return DeepFreeze(LuckP3)
