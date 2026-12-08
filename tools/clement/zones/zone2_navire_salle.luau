-- Zone 2 pirate, portage v6 phase 1b (map, 07/12) : la vraie salle du magasin dans la coque des deux navires.
-- ECRIT PAR _src/gen_salle_luau.py (StealAShop-Art/References/Map/Zones/Zone2_pirate/portage_v6) : ne pas retoucher à la main, relancer le générateur.
--
-- A lancer en Edit dans le DEV (barre de commande ou MCP), SANS Play, APRES l'assembleur (assembler_navire_z2.luau) : l'assembleur refait
-- tout Workspace/_INBOX_CLEMENT/ENV_Z2_Navire_Maillages et efface donc le dossier Salle_Z2 ; ce script le remet.
-- Il construit dans Navire1 et dans Navire2 (le second tourné de 180°, il suit le pivot du modèle) un dossier « Salle_Z2 » :
--   Sol, Murs, Plafond, Lumieres, Etageres, Gondoles, Ilots, Comptoir  : l'intérieur de la salle de la zone 1 (PROTO_Z1_Kiosque, mesuré le 07/12) ;
--   Plots : 10 plots jaunes de 2,6 avec un Attachment ShelfSlot_01..10 chacun, et une caisse témoin grise posée dessus (Colis_Temoin_NN) ;
--   Collision_Coque : murs invisibles autour du galion (flanc de la rue percé de la vitre, proue, poupe, flanc de la mer).
-- Seule touche pirate : planches de bois au sol et aux murs, bois sombre. Aucun script, aucun Highlight, aucun tag, aucun attribut de jeu.
-- Repère : pivot du modèle Navire = centre de la vitre (y 18 au-dessus de la rue). Position locale = (-u, y - 18, d) :
--   u vers la droite vu de la rue (axe du Bounds de la zone 1), d profondeur depuis le centre du verre, y hauteur au-dessus de la rue.
-- Ne remplace que le dossier Salle_Z2 de chaque navire. N'écrit jamais dans ServerScriptService/Server, StarterPlayerScripts/Client,
-- ReplicatedStorage/Shared, ReplicatedFirst/First ni dans le reste de la place.
-- Pièces : 165 par navire, plus 35 murs de collision (contour de 34 segments).
-- PointLight des néons : éteints comme en zone 1 (LUMIERES_ALLUMEES = false) ; mettre true pour les voir sans passer par le code d'Ironix.
local LUMIERES_ALLUMEES = false
local Y_PIVOT = 18          -- hauteur du pivot (centre de la vitre) au-dessus de la rue
local DOSSIER = "Salle_Z2"
local Z_BAS, Z_HAUT = -12, 59          -- hauteur des murs de collision (au-dessus de la rue)
local VITRE_Z0, VITRE_Z1 = 1, 35        -- le bas et le haut de la vitre (77 x 34)

-- { dossier, nom, u, y, d, taille u, taille y, taille d, rotation (degrés), matériau, couleur, drapeaux : c = collision, o = ombre, n = néon }
local PIECES = {
	-- Sol
	{ "Sol", "Plancher_01", -54.375, 0.55, 79.875, 3.75, 0.1, 157.5, 0, "WoodPlanks", "#7A4B2A", "c" },
	{ "Sol", "Plancher_02", -50.625, 0.55, 79.875, 3.75, 0.1, 157.5, 0, "WoodPlanks", "#6C4226", "c" },
	{ "Sol", "Plancher_03", -46.875, 0.55, 79.875, 3.75, 0.1, 157.5, 0, "WoodPlanks", "#7A4B2A", "c" },
	{ "Sol", "Plancher_04", -43.125, 0.55, 79.875, 3.75, 0.1, 157.5, 0, "WoodPlanks", "#6C4226", "c" },
	{ "Sol", "Plancher_05", -39.375, 0.55, 79.875, 3.75, 0.1, 157.5, 0, "WoodPlanks", "#7A4B2A", "c" },
	{ "Sol", "Plancher_06", -35.625, 0.55, 79.875, 3.75, 0.1, 157.5, 0, "WoodPlanks", "#6C4226", "c" },
	{ "Sol", "Plancher_07", -31.875, 0.55, 79.875, 3.75, 0.1, 157.5, 0, "WoodPlanks", "#7A4B2A", "c" },
	{ "Sol", "Plancher_08", -28.125, 0.55, 79.875, 3.75, 0.1, 157.5, 0, "WoodPlanks", "#6C4226", "c" },
	{ "Sol", "Plancher_09", -24.375, 0.55, 79.875, 3.75, 0.1, 157.5, 0, "WoodPlanks", "#7A4B2A", "c" },
	{ "Sol", "Plancher_10", -20.625, 0.55, 79.875, 3.75, 0.1, 157.5, 0, "WoodPlanks", "#6C4226", "c" },
	{ "Sol", "Plancher_11", -16.875, 0.55, 79.875, 3.75, 0.1, 157.5, 0, "WoodPlanks", "#7A4B2A", "c" },
	{ "Sol", "Plancher_12", -13.125, 0.55, 79.875, 3.75, 0.1, 157.5, 0, "WoodPlanks", "#6C4226", "c" },
	{ "Sol", "Plancher_13", -9.375, 0.55, 79.875, 3.75, 0.1, 157.5, 0, "WoodPlanks", "#7A4B2A", "c" },
	{ "Sol", "Plancher_14", -5.625, 0.55, 79.875, 3.75, 0.1, 157.5, 0, "WoodPlanks", "#6C4226", "c" },
	{ "Sol", "Plancher_15", -1.875, 0.55, 79.875, 3.75, 0.1, 157.5, 0, "WoodPlanks", "#7A4B2A", "c" },
	{ "Sol", "Plancher_16", 1.875, 0.55, 79.875, 3.75, 0.1, 157.5, 0, "WoodPlanks", "#6C4226", "c" },
	{ "Sol", "Plancher_17", 5.625, 0.55, 79.875, 3.75, 0.1, 157.5, 0, "WoodPlanks", "#7A4B2A", "c" },
	{ "Sol", "Plancher_18", 9.375, 0.55, 79.875, 3.75, 0.1, 157.5, 0, "WoodPlanks", "#6C4226", "c" },
	{ "Sol", "Plancher_19", 13.125, 0.55, 79.875, 3.75, 0.1, 157.5, 0, "WoodPlanks", "#7A4B2A", "c" },
	{ "Sol", "Plancher_20", 16.875, 0.55, 79.875, 3.75, 0.1, 157.5, 0, "WoodPlanks", "#6C4226", "c" },
	{ "Sol", "Plancher_21", 20.625, 0.55, 79.875, 3.75, 0.1, 157.5, 0, "WoodPlanks", "#7A4B2A", "c" },
	{ "Sol", "Plancher_22", 24.375, 0.55, 79.875, 3.75, 0.1, 157.5, 0, "WoodPlanks", "#6C4226", "c" },
	{ "Sol", "Plancher_23", 28.125, 0.55, 79.875, 3.75, 0.1, 157.5, 0, "WoodPlanks", "#7A4B2A", "c" },
	{ "Sol", "Plancher_24", 31.875, 0.55, 79.875, 3.75, 0.1, 157.5, 0, "WoodPlanks", "#6C4226", "c" },
	{ "Sol", "Plancher_25", 35.625, 0.55, 79.875, 3.75, 0.1, 157.5, 0, "WoodPlanks", "#7A4B2A", "c" },
	{ "Sol", "Plancher_26", 39.375, 0.55, 79.875, 3.75, 0.1, 157.5, 0, "WoodPlanks", "#6C4226", "c" },
	{ "Sol", "Plancher_27", 43.125, 0.55, 79.875, 3.75, 0.1, 157.5, 0, "WoodPlanks", "#7A4B2A", "c" },
	{ "Sol", "Plancher_28", 46.875, 0.55, 79.875, 3.75, 0.1, 157.5, 0, "WoodPlanks", "#6C4226", "c" },
	{ "Sol", "Plancher_29", 50.625, 0.55, 79.875, 3.75, 0.1, 157.5, 0, "WoodPlanks", "#7A4B2A", "c" },
	{ "Sol", "Plancher_30", 54.375, 0.55, 79.875, 3.75, 0.1, 157.5, 0, "WoodPlanks", "#6C4226", "c" },
	-- Murs
	{ "Murs", "Mur_G_Plinthe", -56.08, 2.13, 79.875, 0.3, 3.06, 157.46, 0, "Wood", "#3E2518", "co" },
	{ "Murs", "Mur_G", -56.08, 13.755, 79.875, 0.3, 20.19, 157.46, 0, "WoodPlanks", "#8A6038", "co" },
	{ "Murs", "Mur_D_Plinthe", 56.08, 2.13, 79.875, 0.3, 3.06, 157.46, 0, "Wood", "#3E2518", "co" },
	{ "Murs", "Mur_D", 56.08, 13.755, 79.875, 0.3, 20.19, 157.46, 0, "WoodPlanks", "#8A6038", "co" },
	{ "Murs", "Mur_Fond_Plinthe", 0, 2.13, 158.455, 111.86, 3.06, 0.3, 0, "Wood", "#3E2518", "co" },
	{ "Murs", "Mur_Fond", 0, 13.755, 158.455, 111.86, 20.19, 0.3, 0, "WoodPlanks", "#8A6038", "co" },
	{ "Murs", "Mur_Devant_G", -47.215, 12.225, 1.295, 17.43, 23.25, 0.3, 0, "WoodPlanks", "#8A6038", "co" },
	{ "Murs", "Mur_Devant_D", 47.215, 12.225, 1.295, 17.43, 23.25, 0.3, 0, "WoodPlanks", "#8A6038", "co" },
	{ "Murs", "Mur_Devant_Appui", 0, 0.8, 1.295, 77, 0.4, 0.3, 0, "Wood", "#3E2518", "co" },
	{ "Murs", "Vitrine_Fond_Haut", 0, 29.445, 0.85, 76.97, 11.19, 0.4, 0, "SmoothPlastic", "#1B1E3A", "c" },
	-- Plafond
	{ "Plafond", "Plafond", 0, 23.955, 79.875, 111.86, 0.21, 157.46, 0, "WoodPlanks", "#4A2E1B", "co" },
	{ "Plafond", "Longeron_1", -43.9, 23.55, 79, 0.7, 0.6, 134, 0, "Wood", "#2B1B14", "c" },
	{ "Plafond", "Longeron_2", -14.6, 23.55, 79, 0.7, 0.6, 134, 0, "Wood", "#2B1B14", "c" },
	{ "Plafond", "Longeron_3", 14.6, 23.55, 79, 0.7, 0.6, 134, 0, "Wood", "#2B1B14", "c" },
	{ "Plafond", "Longeron_4", 43.9, 23.55, 79, 0.7, 0.6, 134, 0, "Wood", "#2B1B14", "c" },
	-- Lumieres
	{ "Lumieres", "Neon_1", -29.25, 23.5875, 74.8, 1.8, 0.375, 127.2, 0, "Neon", "#FFE2A8", "n" },
	{ "Lumieres", "Neon_2", 0, 23.5875, 74.8, 1.8, 0.375, 127.2, 0, "Neon", "#FFE2A8", "n" },
	{ "Lumieres", "Neon_3", 29.25, 23.5875, 74.8, 1.8, 0.375, 127.2, 0, "Neon", "#FFE2A8", "n" },
	{ "Lumieres", "Neon_Devant_1", -48, 23.5875, 10.125, 7.5, 0.425, 1.8, 0, "Neon", "#FFE2A8", "n" },
	{ "Lumieres", "Neon_Devant_2", -29.275, 23.5875, 10.125, 28.55, 0.425, 1.8, 0, "Neon", "#FFE2A8", "n" },
	{ "Lumieres", "Neon_Devant_3", 0, 23.5875, 10.125, 28.4, 0.425, 1.8, 0, "Neon", "#FFE2A8", "n" },
	{ "Lumieres", "Neon_Devant_4", 29.275, 23.5875, 10.125, 28.55, 0.425, 1.8, 0, "Neon", "#FFE2A8", "n" },
	{ "Lumieres", "Neon_Devant_5", 48, 23.5875, 10.125, 7.5, 0.425, 1.8, 0, "Neon", "#FFE2A8", "n" },
	{ "Lumieres", "Neon_Fond", 19.125, 23.5875, 148.5, 69.75, 0.375, 1.8, 0, "Neon", "#FFE2A8", "n" },
	-- Etageres
	{ "Etageres", "MurL1_Dos", 55.7875, 3.9375, 47.625, 0.285, 6.675, 30.05, 0, "Wood", "#5B3A25", "co" },
	{ "Etageres", "MurL1_Socle", 54.115, 0.85, 47.625, 3.06, 0.5, 29.45, 0, "Wood", "#3E2518", "co" },
	{ "Etageres", "MurL1_Planche2", 54.115, 2.6625, 47.625, 3.06, 0.225, 29.45, 0, "WoodPlanks", "#A87040", "c" },
	{ "Etageres", "MurL1_Planche3", 54.115, 5.03, 47.625, 3.06, 0.225, 29.45, 0, "WoodPlanks", "#A87040", "c" },
	{ "Etageres", "MurL1_Dessus", 54.115, 7.3875, 47.625, 3.06, 0.225, 29.45, 0, "Wood", "#5B3A25", "co" },
	{ "Etageres", "MurL1_BoutA", 54.115, 4.0625, 32.75, 3.06, 6.925, 0.3, 0, "Wood", "#5B3A25", "c" },
	{ "Etageres", "MurL1_BoutB", 54.115, 4.0625, 62.5, 3.06, 6.925, 0.3, 0, "Wood", "#5B3A25", "c" },
	{ "Etageres", "MurL1_Entete", 55.7875, 8.85, 47.625, 0.285, 1.8, 30.05, 0, "Wood", "#2B1B14", "c" },
	{ "Etageres", "MurL2_Dos", 55.7875, 3.9375, 15.47, 0.285, 6.675, 9.825, 0, "Wood", "#5B3A25", "co" },
	{ "Etageres", "MurL2_Socle", 54.115, 0.85, 15.47, 3.06, 0.5, 9.225, 0, "Wood", "#3E2518", "co" },
	{ "Etageres", "MurL2_Planche2", 54.115, 2.6625, 15.47, 3.06, 0.225, 9.225, 0, "WoodPlanks", "#A87040", "c" },
	{ "Etageres", "MurL2_Planche3", 54.115, 5.03, 15.47, 3.06, 0.225, 9.225, 0, "WoodPlanks", "#A87040", "c" },
	{ "Etageres", "MurL2_Dessus", 54.115, 7.3875, 15.47, 3.06, 0.225, 9.225, 0, "Wood", "#5B3A25", "co" },
	{ "Etageres", "MurL2_BoutA", 54.115, 4.0625, 10.7075, 3.06, 6.925, 0.3, 0, "Wood", "#5B3A25", "c" },
	{ "Etageres", "MurL2_BoutB", 54.115, 4.0625, 20.2325, 3.06, 6.925, 0.3, 0, "Wood", "#5B3A25", "c" },
	{ "Etageres", "MurL2_Entete", 55.7875, 8.85, 15.47, 0.285, 1.8, 9.825, 0, "Wood", "#2B1B14", "c" },
	{ "Etageres", "MurL3_Dos", 55.7875, 3.9375, 112.1, 0.285, 6.675, 52.95, 0, "Wood", "#5B3A25", "co" },
	{ "Etageres", "MurL3_Socle", 54.115, 0.85, 112.1, 3.06, 0.5, 52.35, 0, "Wood", "#3E2518", "co" },
	{ "Etageres", "MurL3_Planche2", 54.115, 2.6625, 112.1, 3.06, 0.225, 52.35, 0, "WoodPlanks", "#A87040", "c" },
	{ "Etageres", "MurL3_Planche3", 54.115, 5.03, 112.1, 3.06, 0.225, 52.35, 0, "WoodPlanks", "#A87040", "c" },
	{ "Etageres", "MurL3_Dessus", 54.115, 7.3875, 112.1, 3.06, 0.225, 52.35, 0, "Wood", "#5B3A25", "co" },
	{ "Etageres", "MurL3_BoutA", 54.115, 4.0625, 85.775, 3.06, 6.925, 0.3, 0, "Wood", "#5B3A25", "c" },
	{ "Etageres", "MurL3_BoutB", 54.115, 4.0625, 138.425, 3.06, 6.925, 0.3, 0, "Wood", "#5B3A25", "c" },
	{ "Etageres", "MurL3_Entete", 55.7875, 8.85, 112.1, 0.285, 1.8, 52.95, 0, "Wood", "#2B1B14", "c" },
	{ "Etageres", "MurR1_Dos", -55.7875, 3.9375, 47.63, 0.285, 6.675, 30.05, 0, "Wood", "#5B3A25", "co" },
	{ "Etageres", "MurR1_Socle", -54.115, 0.85, 47.63, 3.06, 0.5, 29.45, 0, "Wood", "#3E2518", "co" },
	{ "Etageres", "MurR1_Planche2", -54.115, 2.6625, 47.63, 3.06, 0.225, 29.45, 0, "WoodPlanks", "#A87040", "c" },
	{ "Etageres", "MurR1_Planche3", -54.115, 5.03, 47.63, 3.06, 0.225, 29.45, 0, "WoodPlanks", "#A87040", "c" },
	{ "Etageres", "MurR1_Dessus", -54.115, 7.3875, 47.63, 3.06, 0.225, 29.45, 0, "Wood", "#5B3A25", "co" },
	{ "Etageres", "MurR1_BoutA", -54.115, 4.0625, 32.755, 3.06, 6.925, 0.3, 0, "Wood", "#5B3A25", "c" },
	{ "Etageres", "MurR1_BoutB", -54.115, 4.0625, 62.505, 3.06, 6.925, 0.3, 0, "Wood", "#5B3A25", "c" },
	{ "Etageres", "MurR1_Entete", -55.7875, 8.85, 47.63, 0.285, 1.8, 30.05, 0, "Wood", "#2B1B14", "c" },
	{ "Etageres", "MurR2_Dos", -55.7875, 3.9375, 13.1, 0.285, 6.675, 12.975, 0, "Wood", "#5B3A25", "co" },
	{ "Etageres", "MurR2_Socle", -54.115, 0.85, 13.1, 3.06, 0.5, 12.375, 0, "Wood", "#3E2518", "co" },
	{ "Etageres", "MurR2_Planche2", -54.115, 2.6625, 13.1, 3.06, 0.225, 12.375, 0, "WoodPlanks", "#A87040", "c" },
	{ "Etageres", "MurR2_Planche3", -54.115, 5.03, 13.1, 3.06, 0.225, 12.375, 0, "WoodPlanks", "#A87040", "c" },
	{ "Etageres", "MurR2_Dessus", -54.115, 7.3875, 13.1, 3.06, 0.225, 12.375, 0, "Wood", "#5B3A25", "co" },
	{ "Etageres", "MurR2_BoutA", -54.115, 4.0625, 6.7625, 3.06, 6.925, 0.3, 0, "Wood", "#5B3A25", "c" },
	{ "Etageres", "MurR2_BoutB", -54.115, 4.0625, 19.4375, 3.06, 6.925, 0.3, 0, "Wood", "#5B3A25", "c" },
	{ "Etageres", "MurR2_Entete", -55.7875, 8.85, 13.1, 0.285, 1.8, 12.975, 0, "Wood", "#2B1B14", "c" },
	{ "Etageres", "MurR3_Dos", -55.7875, 3.9375, 106.5, 0.285, 6.675, 45.475, 0, "Wood", "#5B3A25", "co" },
	{ "Etageres", "MurR3_Socle", -54.115, 0.85, 106.5, 3.06, 0.5, 44.875, 0, "Wood", "#3E2518", "co" },
	{ "Etageres", "MurR3_Planche2", -54.115, 2.6625, 106.5, 3.06, 0.225, 44.875, 0, "WoodPlanks", "#A87040", "c" },
	{ "Etageres", "MurR3_Planche3", -54.115, 5.03, 106.5, 3.06, 0.225, 44.875, 0, "WoodPlanks", "#A87040", "c" },
	{ "Etageres", "MurR3_Dessus", -54.115, 7.3875, 106.5, 3.06, 0.225, 44.875, 0, "Wood", "#5B3A25", "co" },
	{ "Etageres", "MurR3_BoutA", -54.115, 4.0625, 83.9125, 3.06, 6.925, 0.3, 0, "Wood", "#5B3A25", "c" },
	{ "Etageres", "MurR3_BoutB", -54.115, 4.0625, 129.0875, 3.06, 6.925, 0.3, 0, "Wood", "#5B3A25", "c" },
	{ "Etageres", "MurR3_Entete", -55.7875, 8.85, 106.5, 0.285, 1.8, 45.475, 0, "Wood", "#2B1B14", "c" },
	-- Gondoles
	{ "Gondoles", "Gondole1_Dos", -30.855, 3.9375, 115.6, 0.45, 6.675, 29.45, 0, "Wood", "#7A4B2A", "co" },
	{ "Gondoles", "Gondole1_Dessus", -30.855, 7.3875, 115.6, 6, 0.225, 29.45, 0, "Wood", "#5B3A25", "co" },
	{ "Gondoles", "Gondole1_BoutA", -30.855, 4.0625, 100.725, 6, 6.925, 0.3, 0, "Wood", "#5B3A25", "c" },
	{ "Gondoles", "Gondole1_BoutB", -30.855, 4.0625, 130.475, 6, 6.925, 0.3, 0, "Wood", "#5B3A25", "c" },
	{ "Gondoles", "Gondole1_SocleG", -32.61, 0.85, 115.6, 3.06, 0.5, 29.45, 0, "Wood", "#3E2518", "c" },
	{ "Gondoles", "Gondole1_Planche2G", -32.61, 2.6625, 115.6, 3.06, 0.225, 29.45, 0, "WoodPlanks", "#A87040", "c" },
	{ "Gondoles", "Gondole1_Planche3G", -32.61, 5.03, 115.6, 3.06, 0.225, 29.45, 0, "WoodPlanks", "#A87040", "c" },
	{ "Gondoles", "Gondole1_SocleD", -29.1, 0.85, 115.6, 3.06, 0.5, 29.45, 0, "Wood", "#3E2518", "c" },
	{ "Gondoles", "Gondole1_Planche2D", -29.1, 2.6625, 115.6, 3.06, 0.225, 29.45, 0, "WoodPlanks", "#A87040", "c" },
	{ "Gondoles", "Gondole1_Planche3D", -29.1, 5.03, 115.6, 3.06, 0.225, 29.45, 0, "WoodPlanks", "#A87040", "c" },
	{ "Gondoles", "Gondole2_Dos", 5.145, 3.9375, 118.6, 0.45, 6.675, 29.45, 0, "Wood", "#7A4B2A", "co" },
	{ "Gondoles", "Gondole2_Dessus", 5.145, 7.3875, 118.6, 6, 0.225, 29.45, 0, "Wood", "#5B3A25", "co" },
	{ "Gondoles", "Gondole2_BoutA", 5.145, 4.0625, 103.725, 6, 6.925, 0.3, 0, "Wood", "#5B3A25", "c" },
	{ "Gondoles", "Gondole2_BoutB", 5.145, 4.0625, 133.475, 6, 6.925, 0.3, 0, "Wood", "#5B3A25", "c" },
	{ "Gondoles", "Gondole2_SocleG", 3.39, 0.85, 118.6, 3.06, 0.5, 29.45, 0, "Wood", "#3E2518", "c" },
	{ "Gondoles", "Gondole2_Planche2G", 3.39, 2.6625, 118.6, 3.06, 0.225, 29.45, 0, "WoodPlanks", "#A87040", "c" },
	{ "Gondoles", "Gondole2_Planche3G", 3.39, 5.03, 118.6, 3.06, 0.225, 29.45, 0, "WoodPlanks", "#A87040", "c" },
	{ "Gondoles", "Gondole2_SocleD", 6.9, 0.85, 118.6, 3.06, 0.5, 29.45, 0, "Wood", "#3E2518", "c" },
	{ "Gondoles", "Gondole2_Planche2D", 6.9, 2.6625, 118.6, 3.06, 0.225, 29.45, 0, "WoodPlanks", "#A87040", "c" },
	{ "Gondoles", "Gondole2_Planche3D", 6.9, 5.03, 118.6, 3.06, 0.225, 29.45, 0, "WoodPlanks", "#A87040", "c" },
	{ "Gondoles", "Gondole3_Dos", -46.855, 3.9375, 118.6, 0.45, 6.675, 29.45, 0, "Wood", "#7A4B2A", "co" },
	{ "Gondoles", "Gondole3_Dessus", -46.855, 7.3875, 118.6, 6, 0.225, 29.45, 0, "Wood", "#5B3A25", "co" },
	{ "Gondoles", "Gondole3_BoutA", -46.855, 4.0625, 103.725, 6, 6.925, 0.3, 0, "Wood", "#5B3A25", "c" },
	{ "Gondoles", "Gondole3_BoutB", -46.855, 4.0625, 133.475, 6, 6.925, 0.3, 0, "Wood", "#5B3A25", "c" },
	{ "Gondoles", "Gondole3_SocleG", -48.61, 0.85, 118.6, 3.06, 0.5, 29.45, 0, "Wood", "#3E2518", "c" },
	{ "Gondoles", "Gondole3_Planche2G", -48.61, 2.6625, 118.6, 3.06, 0.225, 29.45, 0, "WoodPlanks", "#A87040", "c" },
	{ "Gondoles", "Gondole3_Planche3G", -48.61, 5.03, 118.6, 3.06, 0.225, 29.45, 0, "WoodPlanks", "#A87040", "c" },
	{ "Gondoles", "Gondole3_SocleD", -45.1, 0.85, 118.6, 3.06, 0.5, 29.45, 0, "Wood", "#3E2518", "c" },
	{ "Gondoles", "Gondole3_Planche2D", -45.1, 2.6625, 118.6, 3.06, 0.225, 29.45, 0, "WoodPlanks", "#A87040", "c" },
	{ "Gondoles", "Gondole3_Planche3D", -45.1, 5.03, 118.6, 3.06, 0.225, 29.45, 0, "WoodPlanks", "#A87040", "c" },
	-- Ilots
	{ "Ilots", "Ilot02_Socle", -12.05, 1.875, 37.575, 5.4, 2.55, 5.4, 0, "Wood", "#5B3A25", "co" },
	{ "Ilots", "Ilot02_Plateau", -12.05, 3.375, 37.575, 6.6, 0.45, 6.6, 0, "WoodPlanks", "#A87040", "co" },
	{ "Ilots", "Ilot04_Socle", -30, 1.875, 37.575, 5.4, 2.55, 5.4, 0, "Wood", "#5B3A25", "co" },
	{ "Ilots", "Ilot04_Plateau", -30, 3.375, 37.575, 6.6, 0.45, 6.6, 0, "WoodPlanks", "#A87040", "co" },
	{ "Ilots", "Ilot07_Socle", 22.55, 1.875, 54.7, 5.4, 2.55, 5.4, 0, "Wood", "#5B3A25", "co" },
	{ "Ilots", "Ilot07_Plateau", 22.55, 3.375, 54.7, 6.6, 0.45, 6.6, 0, "WoodPlanks", "#A87040", "co" },
	{ "Ilots", "Ilot08_Socle", -43.55, 1.875, 26.7, 5.4, 2.55, 5.4, 0, "Wood", "#5B3A25", "co" },
	{ "Ilots", "Ilot08_Plateau", -43.55, 3.375, 26.7, 6.6, 0.45, 6.6, 0, "WoodPlanks", "#A87040", "co" },
	{ "Ilots", "Ilot10_Socle", 8.95, 1.875, 68.7, 5.4, 2.55, 5.4, 0, "Wood", "#5B3A25", "co" },
	{ "Ilots", "Ilot10_Plateau", 8.95, 3.375, 68.7, 6.6, 0.45, 6.6, 0, "WoodPlanks", "#A87040", "co" },
	-- Comptoir
	{ "Comptoir", "Comptoir", 39.375, 2.25, 3.1, 19.5, 3.3, 3, 0, "Wood", "#5B3A25", "co" },
	{ "Comptoir", "Comptoir_Dessus", 39.375, 4.0125, 3.35, 20.1, 0.225, 3.1, 0, "WoodPlanks", "#A87040", "co" },
	{ "Comptoir", "Caisse_Enregistreuse", 33.07, 4.5, 3.35, 1.8, 0.75, 1.5, 0, "SmoothPlastic", "#2B2D33", "" },
	-- Plots
	{ "Plots", "Plot_01", -29.1, 2.805, 115.6, 2.6, 0.06, 2.6, 90, "SmoothPlastic", "#FFD23F", "" },
	{ "Plots", "Colis_Temoin_01", -29.1, 3.835, 115.6, 2, 2, 2, 90, "SmoothPlastic", "#9AA0A8", "" },
	{ "Plots", "Plot_02", -12.05, 3.63, 37.575, 2.6, 0.06, 2.6, -79.3, "SmoothPlastic", "#FFD23F", "" },
	{ "Plots", "Colis_Temoin_02", -12.05, 4.86, 37.575, 2.4, 2.4, 2.4, -79.3, "SmoothPlastic", "#9AA0A8", "" },
	{ "Plots", "Plot_03", 6.9, 2.805, 118.6, 2.6, 0.06, 2.6, 90, "SmoothPlastic", "#FFD23F", "" },
	{ "Plots", "Colis_Temoin_03", 6.9, 3.835, 118.6, 2, 2, 2, 90, "SmoothPlastic", "#9AA0A8", "" },
	{ "Plots", "Plot_04", -30, 3.63, 37.575, 2.6, 0.06, 2.6, 145.9, "SmoothPlastic", "#FFD23F", "" },
	{ "Plots", "Colis_Temoin_04", -30, 4.86, 37.575, 2.4, 2.4, 2.4, 145.9, "SmoothPlastic", "#9AA0A8", "" },
	{ "Plots", "Plot_05", -54.115, 2.805, 106.5, 2.6, 0.06, 2.6, 0, "SmoothPlastic", "#FFD23F", "" },
	{ "Plots", "Colis_Temoin_05", -54.115, 3.835, 106.5, 2, 2, 2, 0, "SmoothPlastic", "#9AA0A8", "" },
	{ "Plots", "Plot_06", -45.1, 2.805, 118.6, 2.6, 0.06, 2.6, 90, "SmoothPlastic", "#FFD23F", "" },
	{ "Plots", "Colis_Temoin_06", -45.1, 3.835, 118.6, 2, 2, 2, 90, "SmoothPlastic", "#9AA0A8", "" },
	{ "Plots", "Plot_07", 22.55, 3.63, 54.7, 2.6, 0.06, 2.6, 31.1, "SmoothPlastic", "#FFD23F", "" },
	{ "Plots", "Colis_Temoin_07", 22.55, 4.86, 54.7, 2.4, 2.4, 2.4, 31.1, "SmoothPlastic", "#9AA0A8", "" },
	{ "Plots", "Plot_08", -43.55, 3.63, 26.7, 2.6, 0.06, 2.6, -49.7, "SmoothPlastic", "#FFD23F", "" },
	{ "Plots", "Colis_Temoin_08", -43.55, 4.86, 26.7, 2.4, 2.4, 2.4, -49.7, "SmoothPlastic", "#9AA0A8", "" },
	{ "Plots", "Plot_09", -54.115, 2.805, 96.5, 2.6, 0.06, 2.6, 0, "SmoothPlastic", "#FFD23F", "" },
	{ "Plots", "Colis_Temoin_09", -54.115, 3.835, 96.5, 2, 2, 2, 0, "SmoothPlastic", "#9AA0A8", "" },
	{ "Plots", "Plot_10", 8.95, 3.63, 68.7, 2.6, 0.06, 2.6, 111.1, "SmoothPlastic", "#FFD23F", "" },
	{ "Plots", "Colis_Temoin_10", 8.95, 4.86, 68.7, 2.4, 2.4, 2.4, 111.1, "SmoothPlastic", "#9AA0A8", "" },
}

-- { centre x, centre z (repère local), longueur, angle, épaisseur, genre : 0 = mur plein, 1 = au droit de la vitre (dessous et dessus seulement), 2 = flanc plein }
local CONTOUR = {
	{ 136.61, 68.2, 40.819, 2.3117, 3, 0 },
	{ 110.167, 40.975, 35.32, 2.3762, 3, 0 },
	{ 91.27, 23.574, 16.286, 2.4434, 3, 0 },
	{ 78.87, 13.811, 15.487, 2.5074, 3, 0 },
	{ 67.507, 5.906, 12.386, 2.5668, 3, 0 },
	{ 59.433, 1.376, 6.75, 2.7494, 3, 0 },
	{ 47.694, -0.088, 18.387, -3.1416, 2.425, 2 },
	{ 0, -0.088, 77, -3.1416, 2.425, 1 },
	{ -48.764, -0.088, 20.529, -3.1416, 2.425, 2 },
	{ -63.875, 0.5, 9.895, -3.0803, 3, 0 },
	{ -75.135, 1.958, 13.206, -2.9624, 3, 0 },
	{ -89.595, 5.119, 16.605, -2.8978, 3, 0 },
	{ -104.296, 9.348, 14.25, -2.8189, 3, 0 },
	{ -116.918, 14.117, 13, -2.738, 3, 0 },
	{ -129.034, 19.842, 14.039, -2.6651, 3, 0 },
	{ -141.161, 26.63, 13.975, -2.5973, 3, 0 },
	{ -153.297, 34.529, 15.188, -2.5346, 3, 0 },
	{ -152.664, 87.847, 101.575, -1.4477, 3, 0 },
	{ -141.161, 140.77, 13.975, -0.5443, 3, 0 },
	{ -129.034, 147.558, 14.039, -0.4765, 3, 0 },
	{ -116.918, 153.283, 13, -0.4036, 3, 0 },
	{ -104.296, 158.052, 14.25, -0.3226, 3, 0 },
	{ -89.595, 162.281, 16.605, -0.2438, 3, 0 },
	{ -75.135, 165.442, 13.206, -0.1792, 3, 0 },
	{ -63.875, 166.9, 9.895, -0.0612, 3, 0 },
	{ -48.764, 167.2, 20.529, 0, 3, 0 },
	{ 0, 167.2, 77, 0, 3, 0 },
	{ 47.694, 167.2, 18.387, 0, 3, 0 },
	{ 59.433, 166.024, 6.75, 0.3922, 3, 0 },
	{ 67.507, 161.494, 12.386, 0.5748, 3, 0 },
	{ 78.87, 153.589, 15.487, 0.6342, 3, 0 },
	{ 91.27, 143.826, 16.286, 0.6982, 3, 0 },
	{ 110.167, 126.425, 35.32, 0.7653, 3, 0 },
	{ 136.565, 97.799, 43.007, 0.8755, 3, 0 },
}

local out = {}
local function note(s) table.insert(out, s) end

local inbox = workspace:FindFirstChild("_INBOX_CLEMENT")
local racine = inbox and inbox:FindFirstChild("ENV_Z2_Navire_Maillages")
if not racine then
	return "ENV_Z2_Navire_Maillages est absent : lancer d'abord l'assembleur (assembler_navire_z2.luau), puis ce script."
end

local function mat(nom)
	return Enum.Material[nom] or Enum.Material.Plastic
end

local function fabrique(nav, i)
	local ancien = nav:FindFirstChild(DOSSIER)
	if ancien then ancien:Destroy() end
	if not nav:FindFirstChild("ENV_Z2_Navire_CoqueInterieur_V2") then
		note(nav.Name .. " : ATTENTION, la coque V2 (cavité de 112,5 x 157,5) n'est pas là : la salle déborde de l'ancienne cavité. Publier les _V2 puis relancer l'assembleur.")
	end
	local pv = nav:GetPivot()
	local racineDossier = Instance.new("Folder")
	racineDossier.Name = DOSSIER
	local dossiers = {}
	local function dossier(nom)
		if not dossiers[nom] then
			local f = Instance.new("Folder")
			f.Name = nom
			f.Parent = racineDossier
			dossiers[nom] = f
		end
		return dossiers[nom]
	end
	local nb = 0
	for _, d in PIECES do
		local grp, nom, u, y, dd, sx, sy, sz, yaw, m, hex, fl = table.unpack(d)
		local p = Instance.new("Part")
		p.Name = nom
		p.Anchored = true
		p.Size = Vector3.new(sx, sy, sz)
		p.CFrame = pv * CFrame.new(-u, y - Y_PIVOT, dd) * CFrame.Angles(0, math.rad(-yaw), 0)
		p.Material = mat(m)
		p.Color = Color3.fromHex(hex)
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.CanCollide = fl:find("c") ~= nil
		p.CastShadow = fl:find("o") ~= nil
		p.CanTouch = false
		if grp == "Plots" or grp == "Lumieres" then p.CanQuery = false end
		if fl:find("n") then
			if nom == "Neon_1" or nom == "Neon_2" or nom == "Neon_3" or nom == "Neon_Fond" or nom == "Neon_Devant_3" then
				local l = Instance.new("PointLight")
				l.Color = Color3.new(1, 0.9647, 0.902)
				l.Range = 40
				l.Brightness = 0.6
				l.Shadows = false
				l.Enabled = LUMIERES_ALLUMEES
				l.Parent = p
			end
		end
		if grp == "Plots" and nom:sub(1, 5) == "Plot_" then
			local a = Instance.new("Attachment")
			a.Name = "ShelfSlot_" .. nom:sub(6, 7)
			a.Parent = p
		end
		p.Parent = dossier(grp)
		nb += 1
	end
	-- murs invisibles de collision : le galion de la proue à la poupe, la vitre laissée libre
	local coll = Instance.new("Folder")
	coll.Name = "Collision_Coque"
	coll.Parent = racineDossier
	local nc = 0
	local function mur(cx, cz, len, ang, th, y0, y1)
		local p = Instance.new("Part")
		nc += 1
		p.Name = ("Mur_%02d"):format(nc)
		p.Anchored = true
		p.Size = Vector3.new(len, y1 - y0, th)
		p.CFrame = pv * CFrame.new(cx, (y0 + y1) / 2 - Y_PIVOT, cz) * CFrame.Angles(0, ang, 0)
		p.Transparency = 1
		p.CanCollide = true
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Parent = coll
	end
	for _, s in CONTOUR do
		local cx, cz, len, ang, th, kind = table.unpack(s)
		if kind == 1 then
			mur(cx, cz, len, ang, th, Z_BAS, VITRE_Z0)
			mur(cx, cz, len, ang, th, VITRE_Z1, Z_HAUT)
		else
			mur(cx, cz, len, ang, th, Z_BAS, Z_HAUT)
		end
	end
	racineDossier.Parent = nav
	note(("%s : %d pièces de salle, %d murs de collision invisibles, pivot en %s"):format(nav.Name, nb, nc, tostring(pv.Position)))
	return nb + nc
end

local total = 0
for i = 1, 2 do
	local nav = racine:FindFirstChild("Navire" .. i)
	if nav then total += fabrique(nav, i) else note("Navire" .. i .. " absent") end
end
note(("%d pièces au total (deux navires), aucun script, aucun Highlight, aucun tag"):format(total))
return table.concat(out, "\n")
