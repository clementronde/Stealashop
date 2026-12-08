-- Zone 2 pirate, portage v6 phase 1c (map, 07/12) : la salle du magasin en cale de galion pirate, dans la coque des deux navires.
-- ECRIT PAR _src/gen_salle_luau.py (StealAShop-Art/References/Map/Zones/Zone2_pirate/portage_v6) : ne pas retoucher à la main, relancer le générateur.
--
-- A lancer en Edit dans le DEV (barre de commande ou MCP), SANS Play, APRES l'assembleur (assembler_navire_z2.luau). Il REMPLACE le dossier
-- « Salle_Z2 » de Navire1 et de Navire2 (celui de la phase 1b, zone2_navire_salle.luau, qui reste intact) et ne touche rien d'autre.
-- Aucune sauvegarde nécessaire : seul le dossier Salle_Z2 est refait, et il se refait en relançant ce script.
-- Dossiers créés dans Salle_Z2 :
--   Sol (dalle sombre + planches à joints), Murs, Plafond, Membrures (barrots et membrures courbes), Lanternes (bronze, éteintes),
--   Etageres (râteliers), Gondoles (piles de caisses et de tonneaux), Ilots (plateaux sur caisses et tonneaux), Comptoir (bureau du capitaine),
--   Decor (coffres et or terne, canons, sabords, ancre, drapeau, carte, filet, cordages, tonneaux),
--   Plots : 10 plots jaunes de 2,6 avec un Attachment ShelfSlot_01..10 chacun et une caisse témoin grise (Colis_Temoin_NN) : mêmes noms, mêmes places,
--   Collision_Coque : murs invisibles autour du galion (flanc de la rue percé de la vitre, proue, poupe, flanc de la mer), comme en 1b.
-- Que des Parts (blocs et cylindres) : aucune MeshPart, rien à publier. Aucun script, aucun Highlight, aucun tag, aucun attribut de jeu.
-- Repère : pivot du modèle Navire = centre de la vitre (y 18 au-dessus de la rue). Les positions et rotations ci-dessous sont déjà en repère local
-- Roblox (x = -u vers la droite vu de la rue inversé, y = hauteur - 18, z = profondeur depuis le verre), la matrice de rotation en 9 nombres.
-- Pièces : 391 par navire, plus 35 murs de collision (contour de 34 segments).
-- PointLight (5 par navire, dans les verres de lanterne) : éteintes comme en zone 1 et en 1b (LUMIERES_ALLUMEES = false) ; l'allumage
-- (et le nombre de lumières à garder allumées) se propose à Cantin. Le verre des lanternes est en Neon #FFE2A8, donc il brille même éteint.
local LUMIERES_ALLUMEES = false
local DOSSIER = "Salle_Z2"
local Z_BAS, Z_HAUT = -12, 59          -- hauteur des murs de collision (au-dessus de la rue)
local VITRE_Z0, VITRE_Z1 = 1, 35        -- le bas et le haut de la vitre (77 x 34)
local Y_PIVOT = 18                                  -- hauteur du pivot (centre de la vitre) au-dessus de la rue (pour les murs de collision)

-- { dossier, nom, x, y, z, taille X, taille Y, taille Z, rotation (0 ou 9 nombres), matériau, couleur,
--   drapeaux : c = collision, o = ombre, n = néon, l = PointLight éteinte, y = cylindre (axe local X) }
local PIECES = {
	-- Sol
	{ "Sol", "Dalle_Joints", 0, -17.46, 79.875, 112.5, 0.08, 157.5, 0, "Wood", "#2B1B14", "c" },
	{ "Sol", "Plancher_01", 54.375, -17.41, 79.875, 3.45, 0.02, 157.2, 0, "WoodPlanks", "#805039", "" },
	{ "Sol", "Plancher_02A", 50.625, -17.41, 40.0625, 3.45, 0.02, 77.575, 0, "WoodPlanks", "#72472F", "" },
	{ "Sol", "Plancher_02B", 50.625, -17.41, 118.8125, 3.45, 0.02, 79.325, 0, "WoodPlanks", "#72472F", "" },
	{ "Sol", "Plancher_03", 46.875, -17.41, 79.875, 3.45, 0.02, 157.2, 0, "WoodPlanks", "#8C5A40", "" },
	{ "Sol", "Plancher_04A", 43.125, -17.41, 39.0625, 3.45, 0.02, 75.575, 0, "WoodPlanks", "#72472F", "" },
	{ "Sol", "Plancher_04B", 43.125, -17.41, 117.8125, 3.45, 0.02, 81.325, 0, "WoodPlanks", "#72472F", "" },
	{ "Sol", "Plancher_05", 39.375, -17.41, 79.875, 3.45, 0.02, 157.2, 0, "WoodPlanks", "#805039", "" },
	{ "Sol", "Plancher_06A", 35.625, -17.41, 38.0625, 3.45, 0.02, 73.575, 0, "WoodPlanks", "#72472F", "" },
	{ "Sol", "Plancher_06B", 35.625, -17.41, 116.8125, 3.45, 0.02, 83.325, 0, "WoodPlanks", "#72472F", "" },
	{ "Sol", "Plancher_07", 31.875, -17.41, 79.875, 3.45, 0.02, 157.2, 0, "WoodPlanks", "#8C5A40", "" },
	{ "Sol", "Plancher_08A", 28.125, -17.41, 37.0625, 3.45, 0.02, 71.575, 0, "WoodPlanks", "#72472F", "" },
	{ "Sol", "Plancher_08B", 28.125, -17.41, 115.8125, 3.45, 0.02, 85.325, 0, "WoodPlanks", "#72472F", "" },
	{ "Sol", "Plancher_09", 24.375, -17.41, 79.875, 3.45, 0.02, 157.2, 0, "WoodPlanks", "#805039", "" },
	{ "Sol", "Plancher_10A", 20.625, -17.41, 36.0625, 3.45, 0.02, 69.575, 0, "WoodPlanks", "#72472F", "" },
	{ "Sol", "Plancher_10B", 20.625, -17.41, 114.8125, 3.45, 0.02, 87.325, 0, "WoodPlanks", "#72472F", "" },
	{ "Sol", "Plancher_11", 16.875, -17.41, 79.875, 3.45, 0.02, 157.2, 0, "WoodPlanks", "#8C5A40", "" },
	{ "Sol", "Plancher_12A", 13.125, -17.41, 35.0625, 3.45, 0.02, 67.575, 0, "WoodPlanks", "#72472F", "" },
	{ "Sol", "Plancher_12B", 13.125, -17.41, 113.8125, 3.45, 0.02, 89.325, 0, "WoodPlanks", "#72472F", "" },
	{ "Sol", "Plancher_13", 9.375, -17.41, 79.875, 3.45, 0.02, 157.2, 0, "WoodPlanks", "#805039", "" },
	{ "Sol", "Plancher_14A", 5.625, -17.41, 34.0625, 3.45, 0.02, 65.575, 0, "WoodPlanks", "#72472F", "" },
	{ "Sol", "Plancher_14B", 5.625, -17.41, 112.8125, 3.45, 0.02, 91.325, 0, "WoodPlanks", "#72472F", "" },
	{ "Sol", "Plancher_15", 1.875, -17.41, 79.875, 3.45, 0.02, 157.2, 0, "WoodPlanks", "#8C5A40", "" },
	{ "Sol", "Plancher_16A", -1.875, -17.41, 33.0625, 3.45, 0.02, 63.575, 0, "WoodPlanks", "#72472F", "" },
	{ "Sol", "Plancher_16B", -1.875, -17.41, 111.8125, 3.45, 0.02, 93.325, 0, "WoodPlanks", "#72472F", "" },
	{ "Sol", "Plancher_17", -5.625, -17.41, 79.875, 3.45, 0.02, 157.2, 0, "WoodPlanks", "#805039", "" },
	{ "Sol", "Plancher_18A", -9.375, -17.41, 32.0625, 3.45, 0.02, 61.575, 0, "WoodPlanks", "#72472F", "" },
	{ "Sol", "Plancher_18B", -9.375, -17.41, 110.8125, 3.45, 0.02, 95.325, 0, "WoodPlanks", "#72472F", "" },
	{ "Sol", "Plancher_19", -13.125, -17.41, 79.875, 3.45, 0.02, 157.2, 0, "WoodPlanks", "#8C5A40", "" },
	{ "Sol", "Plancher_20A", -16.875, -17.41, 31.0625, 3.45, 0.02, 59.575, 0, "WoodPlanks", "#72472F", "" },
	{ "Sol", "Plancher_20B", -16.875, -17.41, 109.8125, 3.45, 0.02, 97.325, 0, "WoodPlanks", "#72472F", "" },
	{ "Sol", "Plancher_21", -20.625, -17.41, 79.875, 3.45, 0.02, 157.2, 0, "WoodPlanks", "#805039", "" },
	{ "Sol", "Plancher_22A", -24.375, -17.41, 30.0625, 3.45, 0.02, 57.575, 0, "WoodPlanks", "#72472F", "" },
	{ "Sol", "Plancher_22B", -24.375, -17.41, 108.8125, 3.45, 0.02, 99.325, 0, "WoodPlanks", "#72472F", "" },
	{ "Sol", "Plancher_23", -28.125, -17.41, 79.875, 3.45, 0.02, 157.2, 0, "WoodPlanks", "#8C5A40", "" },
	{ "Sol", "Plancher_24A", -31.875, -17.41, 29.0625, 3.45, 0.02, 55.575, 0, "WoodPlanks", "#72472F", "" },
	{ "Sol", "Plancher_24B", -31.875, -17.41, 107.8125, 3.45, 0.02, 101.325, 0, "WoodPlanks", "#72472F", "" },
	{ "Sol", "Plancher_25", -35.625, -17.41, 79.875, 3.45, 0.02, 157.2, 0, "WoodPlanks", "#805039", "" },
	{ "Sol", "Plancher_26A", -39.375, -17.41, 28.0625, 3.45, 0.02, 53.575, 0, "WoodPlanks", "#72472F", "" },
	{ "Sol", "Plancher_26B", -39.375, -17.41, 106.8125, 3.45, 0.02, 103.325, 0, "WoodPlanks", "#72472F", "" },
	{ "Sol", "Plancher_27", -43.125, -17.41, 79.875, 3.45, 0.02, 157.2, 0, "WoodPlanks", "#8C5A40", "" },
	{ "Sol", "Plancher_28A", -46.875, -17.41, 27.0625, 3.45, 0.02, 51.575, 0, "WoodPlanks", "#72472F", "" },
	{ "Sol", "Plancher_28B", -46.875, -17.41, 105.8125, 3.45, 0.02, 105.325, 0, "WoodPlanks", "#72472F", "" },
	{ "Sol", "Plancher_29", -50.625, -17.41, 79.875, 3.45, 0.02, 157.2, 0, "WoodPlanks", "#805039", "" },
	{ "Sol", "Plancher_30A", -54.375, -17.41, 26.0625, 3.45, 0.02, 49.575, 0, "WoodPlanks", "#72472F", "" },
	{ "Sol", "Plancher_30B", -54.375, -17.41, 104.8125, 3.45, 0.02, 107.325, 0, "WoodPlanks", "#72472F", "" },
	-- Murs
	{ "Murs", "Mur_G_Plinthe", 56.08, -15.87, 79.875, 0.3, 3.06, 157.46, 0, "Wood", "#3E2518", "co" },
	{ "Murs", "Mur_G", 56.08, -4.245, 79.875, 0.3, 20.19, 157.46, 0, "WoodPlanks", "#5B3A25", "co" },
	{ "Murs", "Mur_D_Plinthe", -56.08, -15.87, 79.875, 0.3, 3.06, 157.46, 0, "Wood", "#3E2518", "co" },
	{ "Murs", "Mur_D", -56.08, -4.245, 79.875, 0.3, 20.19, 157.46, 0, "WoodPlanks", "#5B3A25", "co" },
	{ "Murs", "Mur_Fond_Plinthe", 0, -15.87, 158.455, 111.86, 3.06, 0.3, 0, "Wood", "#3E2518", "co" },
	{ "Murs", "Mur_Fond", 0, -4.245, 158.455, 111.86, 20.19, 0.3, 0, "WoodPlanks", "#5B3A25", "co" },
	{ "Murs", "Mur_Devant_G", 47.215, -5.775, 1.295, 17.43, 23.25, 0.3, 0, "WoodPlanks", "#5B3A25", "co" },
	{ "Murs", "Mur_Devant_D", -47.215, -5.775, 1.295, 17.43, 23.25, 0.3, 0, "WoodPlanks", "#5B3A25", "co" },
	{ "Murs", "Mur_Devant_Appui", 0, -17.2, 1.295, 77, 0.4, 0.3, 0, "Wood", "#3E2518", "co" },
	{ "Murs", "Vitrine_Fond_Haut", 0, 11.445, 0.85, 76.97, 11.19, 0.4, 0, "Wood", "#2E1D14", "" },
	{ "Murs", "Preceinte_Fond_1", 0, 2.3, 158.205, 111.86, 0.9, 0.2, 0, "Wood", "#2B1B14", "o" },
	{ "Murs", "Preceinte_Fond_2", 0, 4.2, 158.205, 111.86, 0.9, 0.2, 0, "Wood", "#2B1B14", "o" },
	-- Plafond
	{ "Plafond", "Plafond", 0, 5.955, 79.875, 111.86, 0.21, 157.46, 0, "WoodPlanks", "#3E2518", "o" },
	-- Membrures
	{ "Membrures", "Barrot_1", 0, 4.975, 12, 111.86, 1.75, 1.76, 0, "Wood", "#7B4D35", "o" },
	{ "Membrures", "Membrure_1_G_Montant", 55.38, -6.6, 12, 1.1, 7.8, 1.4, 0, "Wood", "#3E2518", "o" },
	{ "Membrures", "Membrure_1_G_Genou1", 53.955, -1.15, 12, 4.9376, 1.1, 1.52, { 0.5521, 0.83378, 0, -0.83378, 0.5521, 0, 0, 0, 1 }, "Wood", "#3E2518", "" },
	{ "Membrures", "Membrure_1_G_Genou2", 50.38, 2.025, 12, 5.8956, 1.1, 1.64, { 0.87108, 0.49114, 0, -0.49114, 0.87108, 0, 0, 0, 1 }, "Wood", "#3E2518", "" },
	{ "Membrures", "Membrure_1_D_Montant", -55.38, -6.6, 12, 1.1, 7.8, 1.4, 0, "Wood", "#3E2518", "o" },
	{ "Membrures", "Membrure_1_D_Genou1", -53.955, -1.15, 12, 4.9376, 1.1, 1.52, { -0.5521, 0.83378, 0, -0.83378, -0.5521, 0, 0, 0, 1 }, "Wood", "#3E2518", "" },
	{ "Membrures", "Membrure_1_D_Genou2", -50.38, 2.025, 12, 5.8956, 1.1, 1.64, { -0.87108, 0.49114, 0, -0.49114, -0.87108, 0, 0, 0, 1 }, "Wood", "#3E2518", "" },
	{ "Membrures", "Barrot_2", 0, 4.975, 29, 111.86, 1.75, 1.76, 0, "Wood", "#7B4D35", "o" },
	{ "Membrures", "Barrot_3", 0, 4.975, 46, 111.86, 1.75, 1.76, 0, "Wood", "#7B4D35", "o" },
	{ "Membrures", "Membrure_3_G_Montant", 55.38, -6.6, 46, 1.1, 7.8, 1.4, 0, "Wood", "#3E2518", "o" },
	{ "Membrures", "Membrure_3_G_Genou1", 53.955, -1.15, 46, 4.9376, 1.1, 1.52, { 0.5521, 0.83378, 0, -0.83378, 0.5521, 0, 0, 0, 1 }, "Wood", "#3E2518", "" },
	{ "Membrures", "Membrure_3_G_Genou2", 50.38, 2.025, 46, 5.8956, 1.1, 1.64, { 0.87108, 0.49114, 0, -0.49114, 0.87108, 0, 0, 0, 1 }, "Wood", "#3E2518", "" },
	{ "Membrures", "Membrure_3_D_Montant", -55.38, -6.6, 46, 1.1, 7.8, 1.4, 0, "Wood", "#3E2518", "o" },
	{ "Membrures", "Membrure_3_D_Genou1", -53.955, -1.15, 46, 4.9376, 1.1, 1.52, { -0.5521, 0.83378, 0, -0.83378, -0.5521, 0, 0, 0, 1 }, "Wood", "#3E2518", "" },
	{ "Membrures", "Membrure_3_D_Genou2", -50.38, 2.025, 46, 5.8956, 1.1, 1.64, { -0.87108, 0.49114, 0, -0.49114, -0.87108, 0, 0, 0, 1 }, "Wood", "#3E2518", "" },
	{ "Membrures", "Barrot_4", 0, 4.975, 63, 111.86, 1.75, 1.76, 0, "Wood", "#7B4D35", "o" },
	{ "Membrures", "Barrot_5", 0, 4.975, 80, 111.86, 1.75, 1.76, 0, "Wood", "#7B4D35", "o" },
	{ "Membrures", "Membrure_5_G_Montant", 55.38, -10.05, 80, 1.1, 14.7, 1.4, 0, "Wood", "#3E2518", "o" },
	{ "Membrures", "Membrure_5_G_Genou1", 53.955, -1.15, 80, 4.9376, 1.1, 1.52, { 0.5521, 0.83378, 0, -0.83378, 0.5521, 0, 0, 0, 1 }, "Wood", "#3E2518", "" },
	{ "Membrures", "Membrure_5_G_Genou2", 50.38, 2.025, 80, 5.8956, 1.1, 1.64, { 0.87108, 0.49114, 0, -0.49114, 0.87108, 0, 0, 0, 1 }, "Wood", "#3E2518", "" },
	{ "Membrures", "Membrure_5_D_Montant", -55.38, -10.05, 80, 1.1, 14.7, 1.4, 0, "Wood", "#3E2518", "o" },
	{ "Membrures", "Membrure_5_D_Genou1", -53.955, -1.15, 80, 4.9376, 1.1, 1.52, { -0.5521, 0.83378, 0, -0.83378, -0.5521, 0, 0, 0, 1 }, "Wood", "#3E2518", "" },
	{ "Membrures", "Membrure_5_D_Genou2", -50.38, 2.025, 80, 5.8956, 1.1, 1.64, { -0.87108, 0.49114, 0, -0.49114, -0.87108, 0, 0, 0, 1 }, "Wood", "#3E2518", "" },
	{ "Membrures", "Barrot_6", 0, 4.975, 97, 111.86, 1.75, 1.76, 0, "Wood", "#7B4D35", "o" },
	{ "Membrures", "Barrot_7", 0, 4.975, 114, 111.86, 1.75, 1.76, 0, "Wood", "#7B4D35", "o" },
	{ "Membrures", "Membrure_7_G_Montant", 55.38, -6.6, 114, 1.1, 7.8, 1.4, 0, "Wood", "#3E2518", "o" },
	{ "Membrures", "Membrure_7_G_Genou1", 53.955, -1.15, 114, 4.9376, 1.1, 1.52, { 0.5521, 0.83378, 0, -0.83378, 0.5521, 0, 0, 0, 1 }, "Wood", "#3E2518", "" },
	{ "Membrures", "Membrure_7_G_Genou2", 50.38, 2.025, 114, 5.8956, 1.1, 1.64, { 0.87108, 0.49114, 0, -0.49114, 0.87108, 0, 0, 0, 1 }, "Wood", "#3E2518", "" },
	{ "Membrures", "Membrure_7_D_Montant", -55.38, -6.6, 114, 1.1, 7.8, 1.4, 0, "Wood", "#3E2518", "o" },
	{ "Membrures", "Membrure_7_D_Genou1", -53.955, -1.15, 114, 4.9376, 1.1, 1.52, { -0.5521, 0.83378, 0, -0.83378, -0.5521, 0, 0, 0, 1 }, "Wood", "#3E2518", "" },
	{ "Membrures", "Membrure_7_D_Genou2", -50.38, 2.025, 114, 5.8956, 1.1, 1.64, { -0.87108, 0.49114, 0, -0.49114, -0.87108, 0, 0, 0, 1 }, "Wood", "#3E2518", "" },
	{ "Membrures", "Barrot_8", 0, 4.975, 131, 111.86, 1.75, 1.76, 0, "Wood", "#7B4D35", "o" },
	{ "Membrures", "Barrot_9", 0, 4.975, 148, 111.86, 1.75, 1.76, 0, "Wood", "#7B4D35", "o" },
	{ "Membrures", "Membrure_9_G_Montant", 55.38, -10.05, 148, 1.1, 14.7, 1.4, 0, "Wood", "#3E2518", "o" },
	{ "Membrures", "Membrure_9_G_Genou1", 53.955, -1.15, 148, 4.9376, 1.1, 1.52, { 0.5521, 0.83378, 0, -0.83378, 0.5521, 0, 0, 0, 1 }, "Wood", "#3E2518", "" },
	{ "Membrures", "Membrure_9_G_Genou2", 50.38, 2.025, 148, 5.8956, 1.1, 1.64, { 0.87108, 0.49114, 0, -0.49114, 0.87108, 0, 0, 0, 1 }, "Wood", "#3E2518", "" },
	{ "Membrures", "Membrure_9_D_Montant", -55.38, -10.05, 148, 1.1, 14.7, 1.4, 0, "Wood", "#3E2518", "o" },
	{ "Membrures", "Membrure_9_D_Genou1", -53.955, -1.15, 148, 4.9376, 1.1, 1.52, { -0.5521, 0.83378, 0, -0.83378, -0.5521, 0, 0, 0, 1 }, "Wood", "#3E2518", "" },
	{ "Membrures", "Membrure_9_D_Genou2", -50.38, 2.025, 148, 5.8956, 1.1, 1.64, { -0.87108, 0.49114, 0, -0.49114, -0.87108, 0, 0, 0, 1 }, "Wood", "#3E2518", "" },
	-- Lanternes
	{ "Lanternes", "Lanterne_11_Base", 28, -1.325, 29, 2.5, 0.35, 2.5, 0, "Metal", "#A87638", "" },
	{ "Lanternes", "Lanterne_11_Verre", 28, 0.25, 29, 2, 2.8, 2, 0, "Neon", "#FFE2A8", "n" },
	{ "Lanternes", "Lanterne_11_Toit", 28, 1.85, 29, 2.5, 0.4, 2.5, 0, "Metal", "#A87638", "" },
	{ "Lanternes", "Lanterne_11_Chaine", 28, 3.075, 29, 2.05, 0.2, 0.2, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#2B2D33", "y" },
	{ "Lanternes", "Lanterne_12_Base", 0, -1.325, 29, 2.5, 0.35, 2.5, 0, "Metal", "#A87638", "" },
	{ "Lanternes", "Lanterne_12_Verre", 0, 0.25, 29, 2, 2.8, 2, 0, "Neon", "#FFE2A8", "nl" },
	{ "Lanternes", "Lanterne_12_Toit", 0, 1.85, 29, 2.5, 0.4, 2.5, 0, "Metal", "#A87638", "" },
	{ "Lanternes", "Lanterne_12_Chaine", 0, 3.075, 29, 2.05, 0.2, 0.2, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#2B2D33", "y" },
	{ "Lanternes", "Lanterne_13_Base", -28, -1.325, 29, 2.5, 0.35, 2.5, 0, "Metal", "#A87638", "" },
	{ "Lanternes", "Lanterne_13_Verre", -28, 0.25, 29, 2, 2.8, 2, 0, "Neon", "#FFE2A8", "n" },
	{ "Lanternes", "Lanterne_13_Toit", -28, 1.85, 29, 2.5, 0.4, 2.5, 0, "Metal", "#A87638", "" },
	{ "Lanternes", "Lanterne_13_Chaine", -28, 3.075, 29, 2.05, 0.2, 0.2, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#2B2D33", "y" },
	{ "Lanternes", "Lanterne_21_Base", 28, -1.325, 80, 2.5, 0.35, 2.5, 0, "Metal", "#A87638", "" },
	{ "Lanternes", "Lanterne_21_Verre", 28, 0.25, 80, 2, 2.8, 2, 0, "Neon", "#FFE2A8", "nl" },
	{ "Lanternes", "Lanterne_21_Toit", 28, 1.85, 80, 2.5, 0.4, 2.5, 0, "Metal", "#A87638", "" },
	{ "Lanternes", "Lanterne_21_Chaine", 28, 3.075, 80, 2.05, 0.2, 0.2, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#2B2D33", "y" },
	{ "Lanternes", "Lanterne_22_Base", 0, -1.325, 80, 2.5, 0.35, 2.5, 0, "Metal", "#A87638", "" },
	{ "Lanternes", "Lanterne_22_Verre", 0, 0.25, 80, 2, 2.8, 2, 0, "Neon", "#FFE2A8", "nl" },
	{ "Lanternes", "Lanterne_22_Toit", 0, 1.85, 80, 2.5, 0.4, 2.5, 0, "Metal", "#A87638", "" },
	{ "Lanternes", "Lanterne_22_Chaine", 0, 3.075, 80, 2.05, 0.2, 0.2, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#2B2D33", "y" },
	{ "Lanternes", "Lanterne_23_Base", -28, -1.325, 80, 2.5, 0.35, 2.5, 0, "Metal", "#A87638", "" },
	{ "Lanternes", "Lanterne_23_Verre", -28, 0.25, 80, 2, 2.8, 2, 0, "Neon", "#FFE2A8", "nl" },
	{ "Lanternes", "Lanterne_23_Toit", -28, 1.85, 80, 2.5, 0.4, 2.5, 0, "Metal", "#A87638", "" },
	{ "Lanternes", "Lanterne_23_Chaine", -28, 3.075, 80, 2.05, 0.2, 0.2, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#2B2D33", "y" },
	{ "Lanternes", "Lanterne_31_Base", 28, -1.325, 131, 2.5, 0.35, 2.5, 0, "Metal", "#A87638", "" },
	{ "Lanternes", "Lanterne_31_Verre", 28, 0.25, 131, 2, 2.8, 2, 0, "Neon", "#FFE2A8", "n" },
	{ "Lanternes", "Lanterne_31_Toit", 28, 1.85, 131, 2.5, 0.4, 2.5, 0, "Metal", "#A87638", "" },
	{ "Lanternes", "Lanterne_31_Chaine", 28, 3.075, 131, 2.05, 0.2, 0.2, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#2B2D33", "y" },
	{ "Lanternes", "Lanterne_32_Base", 0, -1.325, 131, 2.5, 0.35, 2.5, 0, "Metal", "#A87638", "" },
	{ "Lanternes", "Lanterne_32_Verre", 0, 0.25, 131, 2, 2.8, 2, 0, "Neon", "#FFE2A8", "nl" },
	{ "Lanternes", "Lanterne_32_Toit", 0, 1.85, 131, 2.5, 0.4, 2.5, 0, "Metal", "#A87638", "" },
	{ "Lanternes", "Lanterne_32_Chaine", 0, 3.075, 131, 2.05, 0.2, 0.2, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#2B2D33", "y" },
	{ "Lanternes", "Lanterne_33_Base", -28, -1.325, 131, 2.5, 0.35, 2.5, 0, "Metal", "#A87638", "" },
	{ "Lanternes", "Lanterne_33_Verre", -28, 0.25, 131, 2, 2.8, 2, 0, "Neon", "#FFE2A8", "n" },
	{ "Lanternes", "Lanterne_33_Toit", -28, 1.85, 131, 2.5, 0.4, 2.5, 0, "Metal", "#A87638", "" },
	{ "Lanternes", "Lanterne_33_Chaine", -28, 3.075, 131, 2.05, 0.2, 0.2, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#2B2D33", "y" },
	-- Etageres
	{ "Etageres", "MurL1_Socle", -54.28, -17.15, 47.625, 3.3, 0.5, 29.45, 0, "Wood", "#3E2518", "" },
	{ "Etageres", "MurL1_Planche", -54.28, -15.3375, 47.625, 3.3, 0.225, 29.45, 0, "WoodPlanks", "#9C6A48", "c" },
	{ "Etageres", "MurL1_Linteau", -54.28, -10.6125, 47.625, 3.3, 0.225, 29.45, 0, "Wood", "#805039", "o" },
	{ "Etageres", "MurL1_Poteau1", -52.33, -13.95, 33.05, 0.6, 6.9, 0.7, 0, "Wood", "#3E2518", "" },
	{ "Etageres", "MurL1_Poteau2", -52.33, -13.95, 47.625, 0.6, 6.9, 0.7, 0, "Wood", "#3E2518", "" },
	{ "Etageres", "MurL1_Poteau3", -52.33, -13.95, 62.2, 0.6, 6.9, 0.7, 0, "Wood", "#3E2518", "" },
	{ "Etageres", "MurL1_Corde", -51.88, -11.8, 47.625, 29.45, 0.3, 0.3, { 0, 0, -1, 0, 1, 0, 1, 0, 0 }, "Fabric", "#B39A68", "y" },
	{ "Etageres", "MurL2_Socle", -54.28, -17.15, 15.47, 3.3, 0.5, 9.225, 0, "Wood", "#3E2518", "" },
	{ "Etageres", "MurL2_Planche", -54.28, -15.3375, 15.47, 3.3, 0.225, 9.225, 0, "WoodPlanks", "#9C6A48", "c" },
	{ "Etageres", "MurL2_Linteau", -54.28, -10.6125, 15.47, 3.3, 0.225, 9.225, 0, "Wood", "#805039", "o" },
	{ "Etageres", "MurL2_Poteau1", -52.33, -13.95, 11.0075, 0.6, 6.9, 0.7, 0, "Wood", "#3E2518", "" },
	{ "Etageres", "MurL2_Poteau2", -52.33, -13.95, 19.9325, 0.6, 6.9, 0.7, 0, "Wood", "#3E2518", "" },
	{ "Etageres", "MurL2_Corde", -51.88, -11.8, 15.47, 9.225, 0.3, 0.3, { 0, 0, -1, 0, 1, 0, 1, 0, 0 }, "Fabric", "#B39A68", "y" },
	{ "Etageres", "MurL3_Socle", -54.28, -17.15, 112.1, 3.3, 0.5, 52.35, 0, "Wood", "#3E2518", "" },
	{ "Etageres", "MurL3_Planche", -54.28, -15.3375, 112.1, 3.3, 0.225, 52.35, 0, "WoodPlanks", "#9C6A48", "c" },
	{ "Etageres", "MurL3_Linteau", -54.28, -10.6125, 112.1, 3.3, 0.225, 52.35, 0, "Wood", "#805039", "o" },
	{ "Etageres", "MurL3_Poteau1", -52.33, -13.95, 86.075, 0.6, 6.9, 0.7, 0, "Wood", "#3E2518", "" },
	{ "Etageres", "MurL3_Poteau2", -52.33, -13.95, 99.0875, 0.6, 6.9, 0.7, 0, "Wood", "#3E2518", "" },
	{ "Etageres", "MurL3_Poteau3", -52.33, -13.95, 112.1, 0.6, 6.9, 0.7, 0, "Wood", "#3E2518", "" },
	{ "Etageres", "MurL3_Poteau4", -52.33, -13.95, 125.1125, 0.6, 6.9, 0.7, 0, "Wood", "#3E2518", "" },
	{ "Etageres", "MurL3_Poteau5", -52.33, -13.95, 138.125, 0.6, 6.9, 0.7, 0, "Wood", "#3E2518", "" },
	{ "Etageres", "MurL3_Corde", -51.88, -11.8, 112.1, 52.35, 0.3, 0.3, { 0, 0, -1, 0, 1, 0, 1, 0, 0 }, "Fabric", "#B39A68", "y" },
	{ "Etageres", "MurR1_Socle", 54.28, -17.15, 47.63, 3.3, 0.5, 29.45, 0, "Wood", "#3E2518", "" },
	{ "Etageres", "MurR1_Planche", 54.28, -15.3375, 47.63, 3.3, 0.225, 29.45, 0, "WoodPlanks", "#9C6A48", "c" },
	{ "Etageres", "MurR1_Linteau", 54.28, -10.6125, 47.63, 3.3, 0.225, 29.45, 0, "Wood", "#805039", "o" },
	{ "Etageres", "MurR1_Poteau1", 52.33, -13.95, 33.055, 0.6, 6.9, 0.7, 0, "Wood", "#3E2518", "" },
	{ "Etageres", "MurR1_Poteau2", 52.33, -13.95, 47.63, 0.6, 6.9, 0.7, 0, "Wood", "#3E2518", "" },
	{ "Etageres", "MurR1_Poteau3", 52.33, -13.95, 62.205, 0.6, 6.9, 0.7, 0, "Wood", "#3E2518", "" },
	{ "Etageres", "MurR1_Corde", 51.88, -11.8, 47.63, 29.45, 0.3, 0.3, { 0, 0, -1, 0, 1, 0, 1, 0, 0 }, "Fabric", "#B39A68", "y" },
	{ "Etageres", "MurR2_Socle", 54.28, -17.15, 13.1, 3.3, 0.5, 12.375, 0, "Wood", "#3E2518", "" },
	{ "Etageres", "MurR2_Planche", 54.28, -15.3375, 13.1, 3.3, 0.225, 12.375, 0, "WoodPlanks", "#9C6A48", "c" },
	{ "Etageres", "MurR2_Linteau", 54.28, -10.6125, 13.1, 3.3, 0.225, 12.375, 0, "Wood", "#805039", "o" },
	{ "Etageres", "MurR2_Poteau1", 52.33, -13.95, 7.0625, 0.6, 6.9, 0.7, 0, "Wood", "#3E2518", "" },
	{ "Etageres", "MurR2_Poteau2", 52.33, -13.95, 19.1375, 0.6, 6.9, 0.7, 0, "Wood", "#3E2518", "" },
	{ "Etageres", "MurR2_Corde", 51.88, -11.8, 13.1, 12.375, 0.3, 0.3, { 0, 0, -1, 0, 1, 0, 1, 0, 0 }, "Fabric", "#B39A68", "y" },
	{ "Etageres", "MurR3_Socle", 54.28, -17.15, 106.5, 3.3, 0.5, 44.875, 0, "Wood", "#3E2518", "" },
	{ "Etageres", "MurR3_Planche", 54.28, -15.3375, 106.5, 3.3, 0.225, 44.875, 0, "WoodPlanks", "#9C6A48", "c" },
	{ "Etageres", "MurR3_Linteau", 54.28, -10.6125, 106.5, 3.3, 0.225, 44.875, 0, "Wood", "#805039", "o" },
	{ "Etageres", "MurR3_Poteau1", 52.33, -13.95, 84.2125, 0.6, 6.9, 0.7, 0, "Wood", "#3E2518", "" },
	{ "Etageres", "MurR3_Poteau2", 52.33, -13.95, 99.0708, 0.6, 6.9, 0.7, 0, "Wood", "#3E2518", "" },
	{ "Etageres", "MurR3_Poteau3", 52.33, -13.95, 113.9292, 0.6, 6.9, 0.7, 0, "Wood", "#3E2518", "" },
	{ "Etageres", "MurR3_Poteau4", 52.33, -13.95, 128.7875, 0.6, 6.9, 0.7, 0, "Wood", "#3E2518", "" },
	{ "Etageres", "MurR3_Corde", 51.88, -11.8, 106.5, 44.875, 0.3, 0.3, { 0, 0, -1, 0, 1, 0, 1, 0, 0 }, "Fabric", "#B39A68", "y" },
	-- Gondoles
	{ "Gondoles", "Pile1_Caisse1", 30.855, -16.425, 103.76, 6.3, 1.95, 5.77, 0, "WoodPlanks", "#6A402B", "c" },
	{ "Gondoles", "Pile1_Caisse2", 30.855, -16.425, 109.68, 6.3, 1.95, 5.77, 0, "WoodPlanks", "#5B3A25", "c" },
	{ "Gondoles", "Pile1_Caisse3", 30.855, -16.425, 115.6, 6.3, 1.95, 5.77, 0, "WoodPlanks", "#6A402B", "c" },
	{ "Gondoles", "Pile1_Caisse4", 30.855, -16.425, 121.52, 6.3, 1.95, 5.77, 0, "WoodPlanks", "#5B3A25", "c" },
	{ "Gondoles", "Pile1_Caisse5", 30.855, -16.425, 127.44, 6.3, 1.95, 5.77, 0, "WoodPlanks", "#6A402B", "c" },
	{ "Gondoles", "Pile1_Plateau", 30.855, -15.3375, 115.6, 6.57, 0.225, 29.45, 0, "WoodPlanks", "#9C6A48", "co" },
	{ "Gondoles", "Pile1_Tonneau1_Corps", 32.605, -13.675, 106.1, 3.1, 2.7, 2.7, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Wood", "#805039", "y" },
	{ "Gondoles", "Pile1_Tonneau1_Cercle1", 32.605, -14.543, 106.1, 0.3, 2.82, 2.82, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Gondoles", "Pile1_Tonneau1_Cercle2", 32.605, -12.807, 106.1, 0.3, 2.82, 2.82, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Gondoles", "Pile1_Tonneau2_Corps", 32.605, -13.675, 125.1, 3.1, 2.7, 2.7, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Wood", "#805039", "y" },
	{ "Gondoles", "Pile1_Tonneau2_Cercle1", 32.605, -14.543, 125.1, 0.3, 2.82, 2.82, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Gondoles", "Pile1_Tonneau2_Cercle2", 32.605, -12.807, 125.1, 0.3, 2.82, 2.82, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Gondoles", "Pile2_Caisse1", -5.145, -16.425, 106.76, 6.3, 1.95, 5.77, 0, "WoodPlanks", "#6A402B", "c" },
	{ "Gondoles", "Pile2_Caisse2", -5.145, -16.425, 112.68, 6.3, 1.95, 5.77, 0, "WoodPlanks", "#5B3A25", "c" },
	{ "Gondoles", "Pile2_Caisse3", -5.145, -16.425, 118.6, 6.3, 1.95, 5.77, 0, "WoodPlanks", "#6A402B", "c" },
	{ "Gondoles", "Pile2_Caisse4", -5.145, -16.425, 124.52, 6.3, 1.95, 5.77, 0, "WoodPlanks", "#5B3A25", "c" },
	{ "Gondoles", "Pile2_Caisse5", -5.145, -16.425, 130.44, 6.3, 1.95, 5.77, 0, "WoodPlanks", "#6A402B", "c" },
	{ "Gondoles", "Pile2_Plateau", -5.145, -15.3375, 118.6, 6.57, 0.225, 29.45, 0, "WoodPlanks", "#9C6A48", "co" },
	{ "Gondoles", "Pile2_Tonneau1_Corps", -3.395, -13.675, 109.1, 3.1, 2.7, 2.7, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Wood", "#805039", "y" },
	{ "Gondoles", "Pile2_Tonneau1_Cercle1", -3.395, -14.543, 109.1, 0.3, 2.82, 2.82, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Gondoles", "Pile2_Tonneau1_Cercle2", -3.395, -12.807, 109.1, 0.3, 2.82, 2.82, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Gondoles", "Pile2_Tonneau2_Corps", -3.395, -13.675, 128.1, 3.1, 2.7, 2.7, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Wood", "#805039", "y" },
	{ "Gondoles", "Pile2_Tonneau2_Cercle1", -3.395, -14.543, 128.1, 0.3, 2.82, 2.82, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Gondoles", "Pile2_Tonneau2_Cercle2", -3.395, -12.807, 128.1, 0.3, 2.82, 2.82, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Gondoles", "Pile3_Caisse1", 46.855, -16.425, 106.76, 6.3, 1.95, 5.77, 0, "WoodPlanks", "#6A402B", "c" },
	{ "Gondoles", "Pile3_Caisse2", 46.855, -16.425, 112.68, 6.3, 1.95, 5.77, 0, "WoodPlanks", "#5B3A25", "c" },
	{ "Gondoles", "Pile3_Caisse3", 46.855, -16.425, 118.6, 6.3, 1.95, 5.77, 0, "WoodPlanks", "#6A402B", "c" },
	{ "Gondoles", "Pile3_Caisse4", 46.855, -16.425, 124.52, 6.3, 1.95, 5.77, 0, "WoodPlanks", "#5B3A25", "c" },
	{ "Gondoles", "Pile3_Caisse5", 46.855, -16.425, 130.44, 6.3, 1.95, 5.77, 0, "WoodPlanks", "#6A402B", "c" },
	{ "Gondoles", "Pile3_Plateau", 46.855, -15.3375, 118.6, 6.57, 0.225, 29.45, 0, "WoodPlanks", "#9C6A48", "co" },
	{ "Gondoles", "Pile3_Tonneau1_Corps", 48.605, -13.675, 109.1, 3.1, 2.7, 2.7, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Wood", "#805039", "y" },
	{ "Gondoles", "Pile3_Tonneau1_Cercle1", 48.605, -14.543, 109.1, 0.3, 2.82, 2.82, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Gondoles", "Pile3_Tonneau1_Cercle2", 48.605, -12.807, 109.1, 0.3, 2.82, 2.82, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Gondoles", "Pile3_Tonneau2_Corps", 48.605, -13.675, 128.1, 3.1, 2.7, 2.7, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Wood", "#805039", "y" },
	{ "Gondoles", "Pile3_Tonneau2_Cercle1", 48.605, -14.543, 128.1, 0.3, 2.82, 2.82, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Gondoles", "Pile3_Tonneau2_Cercle2", 48.605, -12.807, 128.1, 0.3, 2.82, 2.82, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	-- Ilots
	{ "Ilots", "Ilot02_Plateau", 12.05, -14.625, 37.575, 6.6, 0.45, 6.6, 0, "WoodPlanks", "#9C6A48", "co" },
	{ "Ilots", "Ilot02_Tonneau_Corps", 13.6, -16.125, 36.025, 2.55, 2.8, 2.8, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Wood", "#805039", "y" },
	{ "Ilots", "Ilot02_Tonneau_Cercle1", 13.6, -16.839, 36.025, 0.3, 2.92, 2.92, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Ilots", "Ilot02_Tonneau_Cercle2", 13.6, -15.411, 36.025, 0.3, 2.92, 2.92, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Ilots", "Ilot02_Caisse2", 10.5, -16.125, 36.025, 2.8, 2.55, 2.8, 0, "WoodPlanks", "#5B3A25", "c" },
	{ "Ilots", "Ilot02_Caisse3", 13.6, -16.125, 39.125, 2.8, 2.55, 2.8, 0, "WoodPlanks", "#805039", "c" },
	{ "Ilots", "Ilot02_Caisse4", 10.5, -16.125, 39.125, 2.8, 2.55, 2.8, 0, "WoodPlanks", "#6A402B", "c" },
	{ "Ilots", "Ilot04_Plateau", 30, -14.625, 37.575, 6.6, 0.45, 6.6, 0, "WoodPlanks", "#9C6A48", "co" },
	{ "Ilots", "Ilot04_Caisse1", 31.55, -16.125, 36.025, 2.8, 2.55, 2.8, 0, "WoodPlanks", "#6A402B", "c" },
	{ "Ilots", "Ilot04_Tonneau_Corps", 28.45, -16.125, 36.025, 2.55, 2.8, 2.8, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Wood", "#805039", "y" },
	{ "Ilots", "Ilot04_Tonneau_Cercle1", 28.45, -16.839, 36.025, 0.3, 2.92, 2.92, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Ilots", "Ilot04_Tonneau_Cercle2", 28.45, -15.411, 36.025, 0.3, 2.92, 2.92, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Ilots", "Ilot04_Caisse3", 31.55, -16.125, 39.125, 2.8, 2.55, 2.8, 0, "WoodPlanks", "#805039", "c" },
	{ "Ilots", "Ilot04_Caisse4", 28.45, -16.125, 39.125, 2.8, 2.55, 2.8, 0, "WoodPlanks", "#6A402B", "c" },
	{ "Ilots", "Ilot07_Plateau", -22.55, -14.625, 54.7, 6.6, 0.45, 6.6, 0, "WoodPlanks", "#9C6A48", "co" },
	{ "Ilots", "Ilot07_Caisse1", -21, -16.125, 53.15, 2.8, 2.55, 2.8, 0, "WoodPlanks", "#6A402B", "c" },
	{ "Ilots", "Ilot07_Caisse2", -24.1, -16.125, 53.15, 2.8, 2.55, 2.8, 0, "WoodPlanks", "#5B3A25", "c" },
	{ "Ilots", "Ilot07_Tonneau_Corps", -21, -16.125, 56.25, 2.55, 2.8, 2.8, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Wood", "#805039", "y" },
	{ "Ilots", "Ilot07_Tonneau_Cercle1", -21, -16.839, 56.25, 0.3, 2.92, 2.92, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Ilots", "Ilot07_Tonneau_Cercle2", -21, -15.411, 56.25, 0.3, 2.92, 2.92, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Ilots", "Ilot07_Caisse4", -24.1, -16.125, 56.25, 2.8, 2.55, 2.8, 0, "WoodPlanks", "#6A402B", "c" },
	{ "Ilots", "Ilot08_Plateau", 43.55, -14.625, 26.7, 6.6, 0.45, 6.6, 0, "WoodPlanks", "#9C6A48", "co" },
	{ "Ilots", "Ilot08_Caisse1", 45.1, -16.125, 25.15, 2.8, 2.55, 2.8, 0, "WoodPlanks", "#6A402B", "c" },
	{ "Ilots", "Ilot08_Caisse2", 42, -16.125, 25.15, 2.8, 2.55, 2.8, 0, "WoodPlanks", "#5B3A25", "c" },
	{ "Ilots", "Ilot08_Caisse3", 45.1, -16.125, 28.25, 2.8, 2.55, 2.8, 0, "WoodPlanks", "#805039", "c" },
	{ "Ilots", "Ilot08_Tonneau_Corps", 42, -16.125, 28.25, 2.55, 2.8, 2.8, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Wood", "#805039", "y" },
	{ "Ilots", "Ilot08_Tonneau_Cercle1", 42, -16.839, 28.25, 0.3, 2.92, 2.92, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Ilots", "Ilot08_Tonneau_Cercle2", 42, -15.411, 28.25, 0.3, 2.92, 2.92, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Ilots", "Ilot10_Plateau", -8.95, -14.625, 68.7, 6.6, 0.45, 6.6, 0, "WoodPlanks", "#9C6A48", "co" },
	{ "Ilots", "Ilot10_Tonneau_Corps", -7.4, -16.125, 67.15, 2.55, 2.8, 2.8, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Wood", "#805039", "y" },
	{ "Ilots", "Ilot10_Tonneau_Cercle1", -7.4, -16.839, 67.15, 0.3, 2.92, 2.92, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Ilots", "Ilot10_Tonneau_Cercle2", -7.4, -15.411, 67.15, 0.3, 2.92, 2.92, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Ilots", "Ilot10_Caisse2", -10.5, -16.125, 67.15, 2.8, 2.55, 2.8, 0, "WoodPlanks", "#5B3A25", "c" },
	{ "Ilots", "Ilot10_Caisse3", -7.4, -16.125, 70.25, 2.8, 2.55, 2.8, 0, "WoodPlanks", "#805039", "c" },
	{ "Ilots", "Ilot10_Caisse4", -10.5, -16.125, 70.25, 2.8, 2.55, 2.8, 0, "WoodPlanks", "#6A402B", "c" },
	-- Comptoir
	{ "Comptoir", "Bureau_Plateau", -33.5, -13.875, 20.6, 14, 0.45, 6.2, 0, "WoodPlanks", "#9C6A48", "co" },
	{ "Comptoir", "Bureau_Caisson1", -28.9, -15.75, 20.6, 3.6, 3.3, 5.4, 0, "Wood", "#6A402B", "c" },
	{ "Comptoir", "Bureau_Poignee1", -28.9, -15.1, 23.45, 1.5, 0.3, 0.3, 0, "Metal", "#A87638", "" },
	{ "Comptoir", "Bureau_Caisson2", -38.1, -15.75, 20.6, 3.6, 3.3, 5.4, 0, "Wood", "#6A402B", "c" },
	{ "Comptoir", "Bureau_Poignee2", -38.1, -15.1, 23.45, 1.5, 0.3, 0.3, 0, "Metal", "#A87638", "" },
	{ "Comptoir", "Fauteuil_Assise", -33.5, -15.4, 15.9, 2.8, 0.4, 2.8, 0, "Wood", "#5B3A25", "" },
	{ "Comptoir", "Fauteuil_Pied", -33.5, -16.5, 15.9, 0.9, 1.8, 0.9, 0, "Wood", "#3E2518", "" },
	{ "Comptoir", "Fauteuil_Dossier", -33.5, -13.4, 14.3, 2.8, 3.6, 0.4, 0, "Wood", "#5B3A25", "" },
	{ "Comptoir", "Bureau_Carte", -31.3, -13.625, 20.4, 6.4, 0.05, 4.2, { 0.9703, 0, 0.24192, 0, 1, 0, -0.24192, 0, 0.9703 }, "SmoothPlastic", "#E3D2A0", "" },
	{ "Comptoir", "Bureau_Compas", -36.5, -13.475, 19.7, 0.35, 1.7, 1.7, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Comptoir", "Bureau_Compas_Aiguille", -36.5, -13.273, 19.7, 1.35, 0.05, 0.16, { 0.76604, 0, 0.64279, 0, 1, 0, -0.64279, 0, 0.76604 }, "SmoothPlastic", "#2B2D33", "" },
	{ "Comptoir", "Bureau_Livre", -38.7, -13.375, 21.8, 1.9, 0.55, 2.5, { 0.98481, 0, -0.17365, 0, 1, 0, 0.17365, 0, 0.98481 }, "Wood", "#3E2518", "" },
	-- Decor
	{ "Decor", "Coffre1_Corps", -51.2, -16.2, 26.5, 4.6, 2.4, 2.9, { 0, 0, -1, 0, 1, 0, 1, 0, 0 }, "WoodPlanks", "#5B3A25", "c" },
	{ "Decor", "Coffre1_Sangle1", -51.2, -16.17, 28, 0.5, 2.46, 2.98, { 0, 0, -1, 0, 1, 0, 1, 0, 0 }, "Metal", "#A87638", "" },
	{ "Decor", "Coffre1_Sangle2", -51.2, -16.17, 25, 0.5, 2.46, 2.98, { 0, 0, -1, 0, 1, 0, 1, 0, 0 }, "Metal", "#A87638", "" },
	{ "Decor", "Coffre1_Couvercle", -53.27, -13.66, 26.5, 4.6, 0.5, 2.9, { 0, -0.96593, 0.25882, 0, -0.25882, -0.96593, 1, 0, 0 }, "WoodPlanks", "#6A402B", "" },
	{ "Decor", "Coffre1_Serrure", -49.7, -15.45, 26.5, 1, 1.1, 0.14, { 0, 0, -1, 0, 1, 0, 1, 0, 0 }, "Metal", "#A87638", "" },
	{ "Decor", "Coffre1_Or1", -51.2, -14.7, 26.5, 4, 0.6, 2.3, { 0, 0, -1, 0, 1, 0, 1, 0, 0 }, "Metal", "#C39443", "" },
	{ "Decor", "Coffre1_Or2", -51.1, -14.14, 26.3, 2.9, 0.52, 1.7, { 0.24192, 0, -0.9703, 0, 1, 0, 0.9703, 0, 0.24192 }, "Metal", "#C39443", "" },
	{ "Decor", "Coffre1_Or3", -51.25, -13.64, 26.6, 1.7, 0.48, 1, { -0.37461, 0, -0.92718, 0, 1, 0, 0.92718, 0, -0.37461 }, "Metal", "#C39443", "" },
	{ "Decor", "Coffre1_Piece1", -48.8, -17.33, 27.7, 0.14, 0.95, 0.95, { 0, 0, -1, 1, 0, 0, 0, -1, 0 }, "Metal", "#C39443", "y" },
	{ "Decor", "Coffre1_Piece2", -48.1, -17.3, 26.1, 0.14, 0.95, 0.95, { 0, 0, -1, 1, 0, 0, 0, -1, 0 }, "Metal", "#C39443", "y" },
	{ "Decor", "Coffre1_Piece3", -49, -17.27, 24.9, 0.14, 0.95, 0.95, { 0, 0, -1, 1, 0, 0, 0, -1, 0 }, "Metal", "#C39443", "y" },
	{ "Decor", "Coffre2_Corps", 50, -16.2, 149, 4.6, 2.4, 2.9, { 0, 0, 1, 0, 1, 0, -1, 0, 0 }, "WoodPlanks", "#5B3A25", "c" },
	{ "Decor", "Coffre2_Sangle1", 50, -16.17, 147.5, 0.5, 2.46, 2.98, { 0, 0, 1, 0, 1, 0, -1, 0, 0 }, "Metal", "#A87638", "" },
	{ "Decor", "Coffre2_Sangle2", 50, -16.17, 150.5, 0.5, 2.46, 2.98, { 0, 0, 1, 0, 1, 0, -1, 0, 0 }, "Metal", "#A87638", "" },
	{ "Decor", "Coffre2_Couvercle", 52.07, -13.66, 149, 4.6, 0.5, 2.9, { 0, 0.96593, -0.25882, 0, -0.25882, -0.96593, -1, 0, 0 }, "WoodPlanks", "#6A402B", "" },
	{ "Decor", "Coffre2_Serrure", 48.5, -15.45, 149, 1, 1.1, 0.14, { 0, 0, 1, 0, 1, 0, -1, 0, 0 }, "Metal", "#A87638", "" },
	{ "Decor", "Coffre2_Or1", 50, -14.7, 149, 4, 0.6, 2.3, { 0, 0, 1, 0, 1, 0, -1, 0, 0 }, "Metal", "#C39443", "" },
	{ "Decor", "Coffre2_Or2", 49.9, -14.14, 149.2, 2.9, 0.52, 1.7, { -0.24192, 0, 0.9703, 0, 1, 0, -0.9703, 0, -0.24192 }, "Metal", "#C39443", "" },
	{ "Decor", "Coffre2_Or3", 50.05, -13.64, 148.9, 1.7, 0.48, 1, { 0.37461, 0, 0.92718, 0, 1, 0, -0.92718, 0, 0.37461 }, "Metal", "#C39443", "" },
	{ "Decor", "Coffre2_Piece1", 47.6, -17.33, 147.8, 0.14, 0.95, 0.95, { 0, 0, 1, 1, 0, 0, 0, 1, 0 }, "Metal", "#C39443", "y" },
	{ "Decor", "Coffre2_Piece2", 46.9, -17.3, 149.4, 0.14, 0.95, 0.95, { 0, 0, 1, 1, 0, 0, 0, 1, 0 }, "Metal", "#C39443", "y" },
	{ "Decor", "Coffre2_Piece3", 47.8, -17.27, 150.6, 0.14, 0.95, 0.95, { 0, 0, 1, 1, 0, 0, 0, 1, 0 }, "Metal", "#C39443", "y" },
	{ "Decor", "Sabord1_Cadre", 44, -13.6, 158.105, 6.8, 7, 0.4, 0, "Wood", "#2B1B14", "" },
	{ "Decor", "Sabord1_Volet", 44, -13.6, 157.805, 5.4, 5.6, 0.2, 0, "WoodPlanks", "#805039", "" },
	{ "Decor", "Sabord1_Anneau", 44, -13.6, 157.605, 0.2, 1.1, 1.1, { 0, 0, -1, 0, 1, 0, 1, 0, 0 }, "Metal", "#A87638", "y" },
	{ "Decor", "Sabord2_Cadre", 28, -13.6, 158.105, 6.8, 7, 0.4, 0, "Wood", "#2B1B14", "" },
	{ "Decor", "Sabord2_Volet", 28, -13.6, 157.805, 5.4, 5.6, 0.2, 0, "WoodPlanks", "#805039", "" },
	{ "Decor", "Sabord2_Anneau", 28, -13.6, 157.605, 0.2, 1.1, 1.1, { 0, 0, -1, 0, 1, 0, 1, 0, 0 }, "Metal", "#A87638", "y" },
	{ "Decor", "Sabord3_Cadre", 12, -13.6, 158.105, 6.8, 7, 0.4, 0, "Wood", "#2B1B14", "" },
	{ "Decor", "Sabord3_Volet", 12, -13.6, 157.805, 5.4, 5.6, 0.2, 0, "WoodPlanks", "#805039", "" },
	{ "Decor", "Sabord4_Cadre", -12, -13.6, 158.105, 6.8, 7, 0.4, 0, "Wood", "#2B1B14", "" },
	{ "Decor", "Sabord4_Volet", -12, -13.6, 157.805, 5.4, 5.6, 0.2, 0, "WoodPlanks", "#805039", "" },
	{ "Decor", "Sabord5_Cadre", -28, -13.6, 158.105, 6.8, 7, 0.4, 0, "Wood", "#2B1B14", "" },
	{ "Decor", "Sabord5_Volet", -28, -13.6, 157.805, 5.4, 5.6, 0.2, 0, "WoodPlanks", "#805039", "" },
	{ "Decor", "Sabord5_Anneau", -28, -13.6, 157.605, 0.2, 1.1, 1.1, { 0, 0, -1, 0, 1, 0, 1, 0, 0 }, "Metal", "#A87638", "y" },
	{ "Decor", "Sabord6_Cadre", -44, -13.6, 158.105, 6.8, 7, 0.4, 0, "Wood", "#2B1B14", "" },
	{ "Decor", "Sabord6_Volet", -44, -13.6, 157.805, 5.4, 5.6, 0.2, 0, "WoodPlanks", "#805039", "" },
	{ "Decor", "Sabord6_Anneau", -44, -13.6, 157.605, 0.2, 1.1, 1.1, { 0, 0, -1, 0, 1, 0, 1, 0, 0 }, "Metal", "#A87638", "y" },
	{ "Decor", "Canon1_Affut", 12, -16.1, 152.8, 3.2, 2.6, 7, 0, "Wood", "#6A402B", "" },
	{ "Decor", "Canon1_Roue1", 14.1, -15.8, 152.8, 0.6, 3.2, 3.2, 0, "Wood", "#3E2518", "y" },
	{ "Decor", "Canon1_Roue2", 9.9, -15.8, 152.8, 0.6, 3.2, 3.2, 0, "Wood", "#3E2518", "y" },
	{ "Decor", "Canon1_Tube", 12, -13.6, 152.8, 9.2, 2.4, 2.4, { 0, 0, -1, 0, 1, 0, 1, 0, 0 }, "Metal", "#2B2D33", "y" },
	{ "Decor", "Canon1_Culasse", 12, -13.6, 147.9, 0.6, 1.7, 1.7, { 0, 0, -1, 0, 1, 0, 1, 0, 0 }, "Metal", "#A87638", "y" },
	{ "Decor", "Canon2_Affut", -12, -16.1, 152.8, 3.2, 2.6, 7, 0, "Wood", "#6A402B", "" },
	{ "Decor", "Canon2_Roue1", -9.9, -15.8, 152.8, 0.6, 3.2, 3.2, 0, "Wood", "#3E2518", "y" },
	{ "Decor", "Canon2_Roue2", -14.1, -15.8, 152.8, 0.6, 3.2, 3.2, 0, "Wood", "#3E2518", "y" },
	{ "Decor", "Canon2_Tube", -12, -13.6, 152.8, 9.2, 2.4, 2.4, { 0, 0, -1, 0, 1, 0, 1, 0, 0 }, "Metal", "#2B2D33", "y" },
	{ "Decor", "Canon2_Culasse", -12, -13.6, 147.9, 0.6, 1.7, 1.7, { 0, 0, -1, 0, 1, 0, 1, 0, 0 }, "Metal", "#A87638", "y" },
	{ "Decor", "Ancre_Verge", 0, -6.8, 158.055, 1.1, 14, 0.5, 0, "Metal", "#A87638", "" },
	{ "Decor", "Ancre_Jas", 0, -1.2, 157.935, 8.5, 1, 0.62, 0, "Metal", "#A87638", "" },
	{ "Decor", "Ancre_Bras1", 3.1, -11.1, 157.815, 7.4, 1.1, 0.74, { 0.78801, -0.61566, 0, 0.61566, 0.78801, 0, 0, 0, 1 }, "Metal", "#A87638", "" },
	{ "Decor", "Ancre_Patte1", 5.95, -8.9, 157.695, 2.1, 2.1, 0.86, { 0.78801, -0.61566, 0, 0.61566, 0.78801, 0, 0, 0, 1 }, "Metal", "#A87638", "" },
	{ "Decor", "Ancre_Bras2", -3.1, -11.1, 157.815, 7.4, 1.1, 0.74, { 0.78801, 0.61566, 0, -0.61566, 0.78801, 0, 0, 0, 1 }, "Metal", "#A87638", "" },
	{ "Decor", "Ancre_Patte2", -5.95, -8.9, 157.695, 2.1, 2.1, 0.86, { 0.78801, 0.61566, 0, -0.61566, 0.78801, 0, 0, 0, 1 }, "Metal", "#A87638", "" },
	{ "Decor", "Drapeau_Hampe", -47.5, 0.05, 1.725, 15.5, 0.5, 0.5, 0, "Metal", "#A87638", "y" },
	{ "Decor", "Drapeau_Toile", -47.5, -5.1, 1.555, 14, 9, 0.12, 0, "Fabric", "#2B2D33", "" },
	{ "Decor", "Drapeau_Crane", -47.5, -3.7, 1.675, 3.7, 3.3, 0.12, 0, "SmoothPlastic", "#E3D2A0", "" },
	{ "Decor", "Drapeau_Machoire", -47.5, -5.9, 1.705, 2.3, 1.3, 0.12, 0, "SmoothPlastic", "#E3D2A0", "" },
	{ "Decor", "Drapeau_Orbite1", -46.65, -3.5, 1.765, 0.9, 1, 0.06, 0, "SmoothPlastic", "#2B2D33", "" },
	{ "Decor", "Drapeau_Orbite2", -48.35, -3.5, 1.765, 0.9, 1, 0.06, 0, "SmoothPlastic", "#2B2D33", "" },
	{ "Decor", "Drapeau_Os1", -47.5, -8.8, 1.645, 7.6, 0.9, 0.05, { 0.86603, 0.5, 0, -0.5, 0.86603, 0, 0, 0, 1 }, "SmoothPlastic", "#E3D2A0", "" },
	{ "Decor", "Drapeau_Os2", -47.5, -8.8, 1.695, 7.6, 0.9, 0.05, { 0.86603, -0.5, 0, 0.5, 0.86603, 0, 0, 0, 1 }, "SmoothPlastic", "#E3D2A0", "" },
	{ "Decor", "CarteMurale_Cadre", 47.2, -4, 1.52, 11, 7.6, 0.15, 0, "Wood", "#2B1B14", "" },
	{ "Decor", "CarteMurale_Parchemin", 47.2, -4, 1.62, 10, 6.6, 0.05, 0, "SmoothPlastic", "#E3D2A0", "" },
	{ "Decor", "CarteMurale_Route1", 49.2, -3.2, 1.66, 4.2, 0.22, 0.03, { 0.97815, 0.20791, 0, -0.20791, 0.97815, 0, 0, 0, 1 }, "SmoothPlastic", "#2B2D33", "" },
	{ "Decor", "CarteMurale_Route2", 45.9, -4.3, 1.66, 3.8, 0.22, 0.03, { 0.88295, -0.46947, 0, 0.46947, 0.88295, 0, 0, 0, 1 }, "SmoothPlastic", "#2B2D33", "" },
	{ "Decor", "CarteMurale_Croix1", 44, -5.5, 1.69, 1.5, 0.3, 0.03, { 0.70711, -0.70711, 0, 0.70711, 0.70711, 0, 0, 0, 1 }, "SmoothPlastic", "#2B2D33", "" },
	{ "Decor", "CarteMurale_Croix2", 44, -5.5, 1.72, 1.5, 0.3, 0.03, { 0.70711, 0.70711, 0, -0.70711, 0.70711, 0, 0, 0, 1 }, "SmoothPlastic", "#2B2D33", "" },
	{ "Decor", "Banniere_Toile", 0, 11.4, 0.625, 28, 9, 0.05, 0, "Fabric", "#2B2D33", "" },
	{ "Decor", "Banniere_Crane", 0, 13, 0.575, 5.4, 4.4, 0.05, 0, "SmoothPlastic", "#E3D2A0", "" },
	{ "Decor", "Banniere_Machoire", 0, 10.2, 0.5875, 3.4, 1.6, 0.025, 0, "SmoothPlastic", "#E3D2A0", "" },
	{ "Decor", "Banniere_Orbite1", 1.3, 13.2, 0.54, 1.5, 1.7, 0.02, 0, "SmoothPlastic", "#2B2D33", "" },
	{ "Decor", "Banniere_Orbite2", -1.3, 13.2, 0.54, 1.5, 1.7, 0.02, 0, "SmoothPlastic", "#2B2D33", "" },
	{ "Decor", "Banniere_Os1", 0, 8.4, 0.5875, 10.5, 0.9, 0.025, { 0.92718, 0.37461, 0, -0.37461, 0.92718, 0, 0, 0, 1 }, "SmoothPlastic", "#E3D2A0", "" },
	{ "Decor", "Banniere_Os2", 0, 8.4, 0.5625, 10.5, 0.9, 0.025, { 0.92718, -0.37461, 0, 0.37461, 0.92718, 0, 0, 0, 1 }, "SmoothPlastic", "#E3D2A0", "" },
	{ "Decor", "Filet_V1", -55.73, -6.9, 64.6, 9.8, 0.4, 0.4, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Fabric", "#B39A68", "y" },
	{ "Decor", "Filet_V2", -55.73, -6.9, 67.85, 9.8, 0.4, 0.4, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Fabric", "#B39A68", "y" },
	{ "Decor", "Filet_V3", -55.73, -6.9, 71.1, 9.8, 0.4, 0.4, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Fabric", "#B39A68", "y" },
	{ "Decor", "Filet_V4", -55.73, -6.9, 74.35, 9.8, 0.4, 0.4, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Fabric", "#B39A68", "y" },
	{ "Decor", "Filet_V5", -55.73, -6.9, 77.6, 9.8, 0.4, 0.4, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Fabric", "#B39A68", "y" },
	{ "Decor", "Filet_H1", -55.33, -11.3, 71.1, 13.8, 0.4, 0.4, { 0, 0, -1, 0, 1, 0, 1, 0, 0 }, "Fabric", "#B39A68", "y" },
	{ "Decor", "Filet_H2", -55.33, -8.7, 71.1, 13.8, 0.4, 0.4, { 0, 0, -1, 0, 1, 0, 1, 0, 0 }, "Fabric", "#B39A68", "y" },
	{ "Decor", "Filet_H3", -55.33, -6.1, 71.1, 13.8, 0.4, 0.4, { 0, 0, -1, 0, 1, 0, 1, 0, 0 }, "Fabric", "#B39A68", "y" },
	{ "Decor", "Filet_H4", -55.33, -3.5, 71.1, 13.8, 0.4, 0.4, { 0, 0, -1, 0, 1, 0, 1, 0, 0 }, "Fabric", "#B39A68", "y" },
	{ "Decor", "Cordage1_Spires", -51, -17.05, 70.5, 0.7, 3.6, 3.6, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Fabric", "#B39A68", "y" },
	{ "Decor", "Cordage1_Coeur", -51, -17, 70.5, 0.8, 1.3, 1.3, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Wood", "#3E2518", "y" },
	{ "Decor", "Cordage2_Spires", 49, -17.05, 71, 0.7, 3.6, 3.6, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Fabric", "#B39A68", "y" },
	{ "Decor", "Cordage2_Coeur", 49, -17, 71, 0.8, 1.3, 1.3, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Wood", "#3E2518", "y" },
	{ "Decor", "Cordage3_Spires", -35, -17.05, 98, 0.7, 3.6, 3.6, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Fabric", "#B39A68", "y" },
	{ "Decor", "Cordage3_Coeur", -35, -17, 98, 0.8, 1.3, 1.3, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Wood", "#3E2518", "y" },
	{ "Decor", "Amas1_Tonneau1_Corps", -47.4545, -15.8, 7.5859, 3.2, 2.9, 2.9, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Wood", "#805039", "y" },
	{ "Decor", "Amas1_Tonneau1_Cercle1", -47.4545, -16.696, 7.5859, 0.3, 3.02, 3.02, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Decor", "Amas1_Tonneau1_Cercle2", -47.4545, -14.904, 7.5859, 0.3, 3.02, 3.02, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Decor", "Amas1_Tonneau2_Corps", -50.3712, -15.8, 8.678, 3.2, 2.9, 2.9, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Wood", "#805039", "y" },
	{ "Decor", "Amas1_Tonneau2_Cercle1", -50.3712, -16.696, 8.678, 0.3, 3.02, 3.02, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Decor", "Amas1_Tonneau2_Cercle2", -50.3712, -14.904, 8.678, 0.3, 3.02, 3.02, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Decor", "Amas1_Caisse", -50.0283, -16.1, 4.5485, 2.8, 2.6, 2.8, { 0.90631, 0, 0.42262, 0, 1, 0, -0.42262, 0, 0.90631 }, "WoodPlanks", "#6A402B", "" },
	{ "Decor", "Amas2_Tonneau1_Corps", 50.5035, -15.8, 9.0472, 3.2, 2.9, 2.9, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Wood", "#805039", "y" },
	{ "Decor", "Amas2_Tonneau1_Cercle1", 50.5035, -16.696, 9.0472, 0.3, 3.02, 3.02, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Decor", "Amas2_Tonneau1_Cercle2", 50.5035, -14.904, 9.0472, 0.3, 3.02, 3.02, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Decor", "Amas2_Tonneau2_Corps", 47.4879, -15.8, 8.2689, 3.2, 2.9, 2.9, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Wood", "#805039", "y" },
	{ "Decor", "Amas2_Tonneau2_Cercle1", 47.4879, -16.696, 8.2689, 0.3, 3.02, 3.02, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Decor", "Amas2_Tonneau2_Cercle2", 47.4879, -14.904, 8.2689, 0.3, 3.02, 3.02, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Decor", "Amas2_Caisse", 50.1373, -16.1, 5.0829, 2.8, 2.6, 2.8, { 0.98481, 0, -0.17365, 0, 1, 0, 0.17365, 0, 0.98481 }, "WoodPlanks", "#6A402B", "" },
	{ "Decor", "Amas3_Tonneau1_Corps", -45.6894, -15.8, 143.0823, 3.2, 2.9, 2.9, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Wood", "#805039", "y" },
	{ "Decor", "Amas3_Tonneau1_Cercle1", -45.6894, -16.696, 143.0823, 0.3, 3.02, 3.02, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Decor", "Amas3_Tonneau1_Cercle2", -45.6894, -14.904, 143.0823, 0.3, 3.02, 3.02, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Decor", "Amas3_Tonneau2_Corps", -48.0567, -15.8, 145.1061, 3.2, 2.9, 2.9, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Wood", "#805039", "y" },
	{ "Decor", "Amas3_Tonneau2_Cercle1", -48.0567, -16.696, 145.1061, 0.3, 3.02, 3.02, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Decor", "Amas3_Tonneau2_Cercle2", -48.0567, -14.904, 145.1061, 0.3, 3.02, 3.02, { 0, -1, 0, 1, 0, 0, 0, 0, 1 }, "Metal", "#A87638", "y" },
	{ "Decor", "Amas3_Caisse", -49.1468, -16.1, 141.1084, 2.8, 2.6, 2.8, { 0.70711, 0, 0.70711, 0, 1, 0, -0.70711, 0, 0.70711 }, "WoodPlanks", "#6A402B", "" },
	-- Plots
	{ "Plots", "Plot_01", 29.1, -15.195, 115.6, 2.6, 0.06, 2.6, { 0, 0, -1, 0, 1, 0, 1, 0, 0 }, "SmoothPlastic", "#FFD23F", "" },
	{ "Plots", "Colis_Temoin_01", 29.1, -14.165, 115.6, 2, 2, 2, { 0, 0, -1, 0, 1, 0, 1, 0, 0 }, "SmoothPlastic", "#9AA0A8", "" },
	{ "Plots", "Plot_02", 12.05, -14.37, 37.575, 2.6, 0.06, 2.6, { 0.18567, 0, 0.98261, 0, 1, 0, -0.98261, 0, 0.18567 }, "SmoothPlastic", "#FFD23F", "" },
	{ "Plots", "Colis_Temoin_02", 12.05, -13.14, 37.575, 2.4, 2.4, 2.4, { 0.18567, 0, 0.98261, 0, 1, 0, -0.98261, 0, 0.18567 }, "SmoothPlastic", "#9AA0A8", "" },
	{ "Plots", "Plot_03", -6.9, -15.195, 118.6, 2.6, 0.06, 2.6, { 0, 0, -1, 0, 1, 0, 1, 0, 0 }, "SmoothPlastic", "#FFD23F", "" },
	{ "Plots", "Colis_Temoin_03", -6.9, -14.165, 118.6, 2, 2, 2, { 0, 0, -1, 0, 1, 0, 1, 0, 0 }, "SmoothPlastic", "#9AA0A8", "" },
	{ "Plots", "Plot_04", 30, -14.37, 37.575, 2.6, 0.06, 2.6, { -0.82806, 0, -0.56064, 0, 1, 0, 0.56064, 0, -0.82806 }, "SmoothPlastic", "#FFD23F", "" },
	{ "Plots", "Colis_Temoin_04", 30, -13.14, 37.575, 2.4, 2.4, 2.4, { -0.82806, 0, -0.56064, 0, 1, 0, 0.56064, 0, -0.82806 }, "SmoothPlastic", "#9AA0A8", "" },
	{ "Plots", "Plot_05", 54.115, -15.195, 106.5, 2.6, 0.06, 2.6, 0, "SmoothPlastic", "#FFD23F", "" },
	{ "Plots", "Colis_Temoin_05", 54.115, -14.165, 106.5, 2, 2, 2, 0, "SmoothPlastic", "#9AA0A8", "" },
	{ "Plots", "Plot_06", 45.1, -15.195, 118.6, 2.6, 0.06, 2.6, { 0, 0, -1, 0, 1, 0, 1, 0, 0 }, "SmoothPlastic", "#FFD23F", "" },
	{ "Plots", "Colis_Temoin_06", 45.1, -14.165, 118.6, 2, 2, 2, { 0, 0, -1, 0, 1, 0, 1, 0, 0 }, "SmoothPlastic", "#9AA0A8", "" },
	{ "Plots", "Plot_07", -22.55, -14.37, 54.7, 2.6, 0.06, 2.6, { 0.85627, 0, -0.51653, 0, 1, 0, 0.51653, 0, 0.85627 }, "SmoothPlastic", "#FFD23F", "" },
	{ "Plots", "Colis_Temoin_07", -22.55, -13.14, 54.7, 2.4, 2.4, 2.4, { 0.85627, 0, -0.51653, 0, 1, 0, 0.51653, 0, 0.85627 }, "SmoothPlastic", "#9AA0A8", "" },
	{ "Plots", "Plot_08", 43.55, -14.37, 26.7, 2.6, 0.06, 2.6, { 0.64679, 0, 0.76267, 0, 1, 0, -0.76267, 0, 0.64679 }, "SmoothPlastic", "#FFD23F", "" },
	{ "Plots", "Colis_Temoin_08", 43.55, -13.14, 26.7, 2.4, 2.4, 2.4, { 0.64679, 0, 0.76267, 0, 1, 0, -0.76267, 0, 0.64679 }, "SmoothPlastic", "#9AA0A8", "" },
	{ "Plots", "Plot_09", 54.115, -15.195, 96.5, 2.6, 0.06, 2.6, 0, "SmoothPlastic", "#FFD23F", "" },
	{ "Plots", "Colis_Temoin_09", 54.115, -14.165, 96.5, 2, 2, 2, 0, "SmoothPlastic", "#9AA0A8", "" },
	{ "Plots", "Plot_10", -8.95, -14.37, 68.7, 2.6, 0.06, 2.6, { -0.36, 0, -0.93295, 0, 1, 0, 0.93295, 0, -0.36 }, "SmoothPlastic", "#FFD23F", "" },
	{ "Plots", "Colis_Temoin_10", -8.95, -13.14, 68.7, 2.4, 2.4, 2.4, { -0.36, 0, -0.93295, 0, 1, 0, 0.93295, 0, -0.36 }, "SmoothPlastic", "#9AA0A8", "" },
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

-- Depuis la phase 2a, les navires sont dans _PROTO_ZONE2_PIRATE_V6/Navires ; l'ancienne place (_INBOX_CLEMENT) reste lue en secours.
local proto = workspace:FindFirstChild("_PROTO_ZONE2_PIRATE_V6")
local navires = proto and proto:FindFirstChild("Navires")
local racine = navires and navires:FindFirstChild("ENV_Z2_Navire_Maillages")
if not racine then
	local inbox = workspace:FindFirstChild("_INBOX_CLEMENT")
	racine = inbox and inbox:FindFirstChild("ENV_Z2_Navire_Maillages")
end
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
	local nb, nl, ncyl = 0, 0, 0
	for _, d in PIECES do
		local grp, nom, x, y, z, sx, sy, sz, rot, m, hex, fl = table.unpack(d)
		local p = Instance.new("Part")
		p.Name = nom
		p.Anchored = true
		if fl:find("y") then
			p.Shape = Enum.PartType.Cylinder
			ncyl += 1
		end
		p.Size = Vector3.new(sx, sy, sz)
		if rot == 0 then
			p.CFrame = pv * CFrame.new(x, y, z)
		else
			p.CFrame = pv * CFrame.new(x, y, z, table.unpack(rot))
		end
		p.Material = mat(m)
		p.Color = Color3.fromHex(hex)
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.CanCollide = fl:find("c") ~= nil
		p.CastShadow = fl:find("o") ~= nil
		p.CanTouch = false
		if grp == "Plots" or grp == "Lanternes" then p.CanQuery = false end
		if fl:find("l") then
			local l = Instance.new("PointLight")
			l.Color = Color3.new(1, 0.9647, 0.902)
			l.Range = 40
			l.Brightness = 0.6
			l.Shadows = false
			l.Enabled = LUMIERES_ALLUMEES
			l.Parent = p
			nl += 1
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
	note(("%s : %d pièces de salle (dont %d cylindres, %d PointLight éteintes), %d murs de collision invisibles, pivot en %s"):format(nav.Name, nb, ncyl, nl, nc, tostring(pv.Position)))
	return nb + nc
end

local total = 0
for i = 1, 2 do
	local nav = racine:FindFirstChild("Navire" .. i)
	if nav then total += fabrique(nav, i) else note("Navire" .. i .. " absent") end
end
note(("%d pièces au total (deux navires), aucun script, aucun Highlight, aucun tag"):format(total))
return table.concat(out, "\n")
