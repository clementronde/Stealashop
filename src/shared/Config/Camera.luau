--!strict
-- Caméra (Cantin, 11/12 : « Pouvoir dézoomer plus que ce que l'on peut normalement dans le jeu »). Lu par
-- Controllers/CameraZoomController. Interrupteur Features.CameraZoomOut (PROD) / CameraZoomOutDev (DEV et TEST) ;
-- coupé : rien n'est posé, la valeur de StarterPlayer (128 studs chez Roblox) reste comme avant.
local DeepFreeze = require(script.Parent.DeepFreeze)

return DeepFreeze({
	-- V0 proposé (Cantin, 11/12), absent du doc : distance maximale de zoom arrière, en studs (Player.CameraMaxZoomDistance).
	MaxZoomDistance = 250,
	-- L-933 (Clément, 16/12 : on voit à travers les murs de certains magasins, collé au mur en tournant la caméra) :
	-- Controllers/CameraWallController, derrière Features.CameraWallFix / CameraWallFixDev. Rayon (studs) de la sphère qui
	-- ne doit toucher aucun mur entre le joueur et la caméra ; V0 : plus que le plan proche de la caméra (0,1), moins que
	-- la distance de zoom minimale de Roblox (0,5) pour ne pas changer le cadrage ailleurs.
	WallClearance = 0.45,
	-- V0 : la caméra n'est jamais ramenée plus près que ça de la tête du joueur (au-delà, vue à la première personne).
	WallMinDistance = 0.5,
	-- V0 : pièces écartées (personnage, quasi transparente) puis relancées au plus ce nombre de fois par image.
	WallMaxChecks = 4,
	-- Comme Poppercam : une pièce au moins aussi transparente ne cache pas.
	WallIgnoreTransparency = 0.25,
	-- Cantin 21/12 : dézoom selon l'objet porté ou tenu (Controllers/CarryZoomController, Features.CarryZoom). Tailles en
	-- studs : plus grande dimension du modèle tel qu'on le voit (taille du poids, Config/Weight). Toutes les valeurs : V0.
	Carry = {
		FromSize = 10, -- en dessous : rien (environ 100 kg et plus au-dessus)
		MaxPerStud = 1.5, -- studs de dézoom permis en plus par stud d'objet au-delà de FromSize
		MaxDistance = 600, -- borne du dézoom permis
		AutoPerStud = 1.2, -- recul tout seul : distance = taille × ceci
		AutoDistance = 150, -- borne du recul tout seul (« un peu »)
		RampTime = 1, -- s du recul et du retour, en douceur
	},
})
