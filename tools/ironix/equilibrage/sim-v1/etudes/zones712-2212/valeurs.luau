--!nocheck
-- Valeurs essayées pour les zones 7 à 12 (étude du 22/12) : des PROPOSITIONS, rien n'est dans src/.
-- Index = zone visée. Tapis[z], Trail[z], Arme[z] : ce qu'on achète pour viser la zone z.
-- Puissance : avant le ×20 de l'aura Royal du kit (Config/AuraMerge : puissance de l'arme × aura du kit de sa zone).
local V = {}

-- Plan de Clément du 21/12 (sections 5.3 et 5.4), tel quel.
V.plan = {
	Speed = { [7] = 150e12, [8] = 1.2e15, [9] = 12e15, [10] = 130e15, [11] = 1.4e18, [12] = 15e18 },
	Tapis = { [7] = 4.9e15, [8] = 415e15, [9] = 5.2e18, [10] = 58e18, [11] = 650e18, [12] = 7.1e21 },
	Trail = { [7] = { 40, 6.5e15 }, [8] = { 64, 550e15 }, [9] = { 100, 6.9e18 }, [10] = { 160, 78e18 }, [11] = { 250, 860e18 }, [12] = { 400, 9.5e21 } },
	-- Chainsaw et Magma Hammer gardent leur puissance du jeu ; les suivantes × 4.
	Arme = { [7] = { "Chainsaw", 140e3, 11e15 }, [8] = { "MagmaHammer", 200e3, 970e15 }, [9] = { "Z9Weapon", 800e3, 12e18 }, [10] = { "Z10Weapon", 3.2e6, 140e18 }, [11] = { "Z11Weapon", 12.8e6, 1.5e21 }, [12] = { "Z12Weapon", 51.2e6, 17e21 } },
}

-- Calage du 22/12 (calage.py : 1er braquage médian à 23,2 / 27,2 / 31,5 / 36,2 / 41,5 / 47 h, tapis, trail et arme à
-- environ 10, 15 et 25 % des gains de l'étape), arrondi à la main.
V.cale = {
	Speed = { [7] = 120e12, [8] = 800e12, [9] = 6e15, [10] = 60e15, [11] = 900e15, [12] = 8e18 },
	Tapis = { [7] = 13e15, [8] = 2.5e18, [9] = 75e18, [10] = 850e18, [11] = 8.5e21, [12] = 90e21 },
	Trail = { [7] = { 40, 20e15 }, [8] = { 64, 3.5e18 }, [9] = { 100, 110e18 }, [10] = { 160, 1.3e21 }, [11] = { 250, 13e21 }, [12] = { 400, 140e21 } },
	Arme = { [7] = { "MagmaHammer", 200e3, 90e15 }, [8] = { "Z8Weapon", 800e3, 6e18 }, [9] = { "Z9Weapon", 3.2e6, 200e18 }, [10] = { "Z10Weapon", 12.8e6, 2e21 }, [11] = { "Z11Weapon", 51.2e6, 20e21 }, [12] = { "Z12Weapon", 204.8e6, 225e21 } },
}
return V
