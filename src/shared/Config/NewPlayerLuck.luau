--!strict
-- Chance cachée d'un nouveau joueur (L-1021, Clément et Cantin 23/12 ; Features.NewPlayerLuck ; NewPlayerLuckService).

local DeepFreeze = require(script.Parent.DeepFreeze)

local NewPlayerLuck = {
	Seconds = 600, -- temps de jeu cumulé depuis la toute première arrivée (Cantin 23/12 : 10 minutes ; à 5, une caisse à peine en profitait)
	-- ×N ajouté à la somme des chances (Config/LuckP3.CombineBoosts), comme un gamepass ×2 : seul ×2, avec une dose ×3 = ×5.
	Factor = 2,
	-- Essai dans Studio ou le jeu DEV : workspace:SetAttribute("NewPlayerLuckTest", "<joueur>"), côté serveur.
	TestAttribute = "NewPlayerLuckTest",
}

export type NewPlayerLuck = typeof(NewPlayerLuck)

return DeepFreeze(NewPlayerLuck)
