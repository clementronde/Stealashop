--!nocheck
-- Zone 2 pirate a la suite de la zone 1, phase 2a, script 02 : le SOL de la zone 2 (map-zones, 07/12).
-- ECRIT PAR portage_v6/_src/gen_z2_suite.py (StealAShop-Art/References/Map/Zones/Zone2_pirate) : ne pas retoucher a la main, relancer le generateur.
--
-- A lancer en Edit dans le DEV (barre de commande ou MCP), SANS Play, APRES tools/clement/zones/zone2_suite_01_placement.luau (qui cree le
-- pilote Workspace/_PROTO_ZONE2_PIRATE_V6, deplace les navires et met l'ancien decor en sauvegarde).
-- Remplace seulement Workspace/_PROTO_ZONE2_PIRATE_V6/Sol_Z2 (detruit puis recree : rien d'autre n'est touche, donc pas de sauvegarde).
-- Aucun script dans ce qu'il pose, aucun Highlight, aucun tag, aucun attribut de jeu. Lighting, Terrain et les 4 dossiers d'Ironix intacts.
--
-- Ce qu'il pose (repere du DEV : x le long du couloir, nord = +z = navire 1, sud = -z = navire 2) :
--   Sable        plateau de sable (x 2680 a 3030, z +-74,4), bordures, rives ouest et est, berge du fond : Material.Sand, collision.
--   Transition   Route_Transition (la route de la zone 1 qui continue 50 studs, x 2630 a 2680) + 8 taches de sable qui debordent dessus
--                (les 3 Langue_Sable deja validees sont deplacees par le script 01 dans Transition_Z1).
--   Eau          par bassin : Fond_Bassin (collision, porte le joueur a -3,7) + Eau_Volume + Eau_Reflet (sans collision, sans CanQuery).
--   Quai         planches de 77 de large devant chaque vitre (22 planches en 2 morceaux, 2 teintes, joints decales), 2 rives, 12 pilotis.
--   Rivage       langues de sable qui avancent dans l'eau, bande de sable mouille (largeurs qui changent), tirets d'ecume.
-- 12 studs libres devant chaque vitre : seul le tablier du quai (dessus 0,6, rives 0,8) s'y trouve.
-- Apres le lancement : _G.Z2_SUITE_CHECK() (rien devant la vitre, z-fighting, nombre) et _G.Z2_SUITE_RAYS() (rayons de la rue vers chaque vitre).
local L, LONG = 2640, 370
local XC = 2825
local ZV = 118.6
local VITRE_DEMI = 38.5
local PILOTE = "_PROTO_ZONE2_PIRATE_V6"
-- Si le sable en Material.Sand brouille les tenons ou jure avec la zone 1, mettre SABLE_VARIANTE = "Studs" (Plastic + variante a tenons) : une ligne a changer.
local SABLE_MATIERE = "Sand"
local SABLE_VARIANTE = ""

local pilote = workspace:FindFirstChild(PILOTE)
assert(pilote and pilote:GetAttribute("Z2Suite"), "[Z2 suite 02] pilote absent : lancer d'abord zone2_suite_01_placement.luau")
local old = pilote:FindFirstChild("Sol_Z2")
if old then old:Destroy() end
local racine = Instance.new("Folder")
racine.Name = "Sol_Z2"
racine:SetAttribute("Note", "Sol de la zone 2 (sable, route de transition, eau, quais, rivage) : zone2_suite_02_sol.luau, pilote jamais lu par le jeu")

-- { dossier, nom, cx, cy, cz, sx, sy, sz, rotation Y (degres), matiere, couleur, drapeaux, transparence, reflet, variante }
-- drapeaux : c collision ; n ni collision ni CanQuery (eau, ecume) ; y cylindre debout (taille = hauteur, diametre, diametre) ; s ombre
local PIECES = {
	{ "Sable", "Sable_Plateau", 2855, -2, 0, 350, 4, 148.8, 0, "Sand", "#E7C77E", "c", 0, 0, "" },
	{ "Sable", "Sable_Bordure_N", 2655, -2, 69.45, 50, 4, 9.9, 0, "Sand", "#E7C77E", "c", 0, 0, "" },
	{ "Sable", "Rive_Ouest_N", 2638, -2, 185.2, 16, 4, 221.6, 0, "Sand", "#E7C77E", "c", 0, 0, "" },
	{ "Sable", "Rive_Est_N", 3017, -2, 185.2, 26, 4, 221.6, 0, "Sand", "#E7C77E", "c", 0, 0, "" },
	{ "Sable", "Rive_Fond_N", 2830, -2, 304, 400, 4, 16, 0, "Sand", "#E7C77E", "c", 0, 0, "" },
	{ "Sable", "Sable_Bordure_S", 2655, -2, -69.45, 50, 4, 9.9, 0, "Sand", "#E7C77E", "c", 0, 0, "" },
	{ "Sable", "Rive_Ouest_S", 2638, -2, -185.2, 16, 4, 221.6, 0, "Sand", "#E7C77E", "c", 0, 0, "" },
	{ "Sable", "Rive_Est_S", 3017, -2, -185.2, 26, 4, 221.6, 0, "Sand", "#E7C77E", "c", 0, 0, "" },
	{ "Sable", "Rive_Fond_S", 2830, -2, -304, 400, 4, 16, 0, "Sand", "#E7C77E", "c", 0, 0, "" },
	{ "Transition", "Route_Transition", 2655, -1, 0, 50, 2, 129, 0, "Plastic", "#6B6D72", "c", 0, 0, "Studs" },
	{ "Transition", "Tache_N1", 2679, 0.03, 24, 12, 0.06, 30, 8, "Sand", "#E7C77E", "", 0, 0, "" },
	{ "Transition", "Tache_N2", 2690, 0.045, 40, 16, 0.09, 36, -6, "Sand", "#E7C77E", "", 0, 0, "" },
	{ "Transition", "Tache_N3", 2688, 0.06, 8, 10, 0.12, 22, 5, "Sand", "#E7C77E", "", 0, 0, "" },
	{ "Transition", "Tache_S1", 2652, 0.12, -42, 14, 0.24, 34, 9, "Sand", "#E7C77E", "", 0, 0, "" },
	{ "Transition", "Tache_S2", 2666, 0.135, -51, 10, 0.27, 22, 0, "Sand", "#E7C77E", "", 0, 0, "" },
	{ "Transition", "Tache_S3", 2679, 0.15, -38, 16, 0.3, 40, -9, "Sand", "#E7C77E", "", 0, 0, "" },
	{ "Transition", "Tache_S4", 2691, 0.165, -17, 12, 0.33, 28, 4, "Sand", "#E7C77E", "", 0, 0, "" },
	{ "Transition", "Tache_S5", 2687, 0.18, -58, 11, 0.36, 20, -5, "Sand", "#E7C77E", "", 0, 0, "" },
	{ "Eau", "Fond_Bassin_N", 2825, -4.7, 185.2, 359, 2, 222.6, 0, "Sand", "#B99C63", "c", 0, 0, "" },
	{ "Eau", "Fond_Bassin_S", 2825, -4.7, -185.2, 359, 2, 222.6, 180, "Sand", "#B99C63", "c", 0, 0, "" },
	{ "Eau", "Eau_Volume_N", 2825, -1.9, 185.2, 358.1, 3.4, 221.7, 0, "SmoothPlastic", "#309FAE", "n", 0.4, 0, "" },
	{ "Eau", "Eau_Volume_S", 2825, -1.9, -185.2, 358.1, 3.4, 221.7, 180, "SmoothPlastic", "#309FAE", "n", 0.4, 0, "" },
	{ "Eau", "Eau_Reflet_N", 2825, -0.165, 185.2, 358.1, 0.05, 221.7, 0, "SmoothPlastic", "#BFEFF2", "n", 0.78, 0.15, "" },
	{ "Eau", "Eau_Reflet_S", 2825, -0.165, -185.2, 358.1, 0.05, 221.7, 180, "SmoothPlastic", "#BFEFF2", "n", 0.78, 0.15, "" },
	{ "Quai", "Planche_01_1_N", 2788.25, 0.4, 80.37, 3.46, 0.4, 15.94, 0, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_01_1_S", 2861.75, 0.4, -80.37, 3.46, 0.4, 15.94, 180, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_01_2_N", 2788.25, 0.4, 103.19, 3.46, 0.4, 29.62, 0, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_01_2_S", 2861.75, 0.4, -103.19, 3.46, 0.4, 29.62, 180, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_02_1_N", 2791.75, 0.4, 86.526, 3.46, 0.4, 28.252, 0, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_02_1_S", 2858.25, 0.4, -86.526, 3.46, 0.4, 28.252, 180, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_02_2_N", 2791.75, 0.4, 109.346, 3.46, 0.4, 17.308, 0, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_02_2_S", 2858.25, 0.4, -109.346, 3.46, 0.4, 17.308, 180, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_03_1_N", 2795.25, 0.4, 84.93, 3.46, 0.4, 25.06, 0, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_03_1_S", 2854.75, 0.4, -84.93, 3.46, 0.4, 25.06, 180, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_03_2_N", 2795.25, 0.4, 107.75, 3.46, 0.4, 20.5, 0, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_03_2_S", 2854.75, 0.4, -107.75, 3.46, 0.4, 20.5, 180, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_04_1_N", 2798.75, 0.4, 81.51, 3.46, 0.4, 18.22, 0, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_04_1_S", 2851.25, 0.4, -81.51, 3.46, 0.4, 18.22, 180, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_04_2_N", 2798.75, 0.4, 104.33, 3.46, 0.4, 27.34, 0, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_04_2_S", 2851.25, 0.4, -104.33, 3.46, 0.4, 27.34, 180, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_05_1_N", 2802.25, 0.4, 82.65, 3.46, 0.4, 20.5, 0, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_05_1_S", 2847.75, 0.4, -82.65, 3.46, 0.4, 20.5, 180, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_05_2_N", 2802.25, 0.4, 105.47, 3.46, 0.4, 25.06, 0, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_05_2_S", 2847.75, 0.4, -105.47, 3.46, 0.4, 25.06, 180, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_06_1_N", 2805.75, 0.4, 80.37, 3.46, 0.4, 15.94, 0, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_06_1_S", 2844.25, 0.4, -80.37, 3.46, 0.4, 15.94, 180, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_06_2_N", 2805.75, 0.4, 103.19, 3.46, 0.4, 29.62, 0, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_06_2_S", 2844.25, 0.4, -103.19, 3.46, 0.4, 29.62, 180, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_07_1_N", 2809.25, 0.4, 86.526, 3.46, 0.4, 28.252, 0, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_07_1_S", 2840.75, 0.4, -86.526, 3.46, 0.4, 28.252, 180, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_07_2_N", 2809.25, 0.4, 109.346, 3.46, 0.4, 17.308, 0, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_07_2_S", 2840.75, 0.4, -109.346, 3.46, 0.4, 17.308, 180, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_08_1_N", 2812.75, 0.4, 84.93, 3.46, 0.4, 25.06, 0, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_08_1_S", 2837.25, 0.4, -84.93, 3.46, 0.4, 25.06, 180, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_08_2_N", 2812.75, 0.4, 107.75, 3.46, 0.4, 20.5, 0, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_08_2_S", 2837.25, 0.4, -107.75, 3.46, 0.4, 20.5, 180, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_09_1_N", 2816.25, 0.4, 81.51, 3.46, 0.4, 18.22, 0, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_09_1_S", 2833.75, 0.4, -81.51, 3.46, 0.4, 18.22, 180, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_09_2_N", 2816.25, 0.4, 104.33, 3.46, 0.4, 27.34, 0, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_09_2_S", 2833.75, 0.4, -104.33, 3.46, 0.4, 27.34, 180, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_10_1_N", 2819.75, 0.4, 82.65, 3.46, 0.4, 20.5, 0, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_10_1_S", 2830.25, 0.4, -82.65, 3.46, 0.4, 20.5, 180, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_10_2_N", 2819.75, 0.4, 105.47, 3.46, 0.4, 25.06, 0, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_10_2_S", 2830.25, 0.4, -105.47, 3.46, 0.4, 25.06, 180, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_11_1_N", 2823.25, 0.4, 80.37, 3.46, 0.4, 15.94, 0, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_11_1_S", 2826.75, 0.4, -80.37, 3.46, 0.4, 15.94, 180, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_11_2_N", 2823.25, 0.4, 103.19, 3.46, 0.4, 29.62, 0, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_11_2_S", 2826.75, 0.4, -103.19, 3.46, 0.4, 29.62, 180, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_12_1_N", 2826.75, 0.4, 86.526, 3.46, 0.4, 28.252, 0, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_12_1_S", 2823.25, 0.4, -86.526, 3.46, 0.4, 28.252, 180, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_12_2_N", 2826.75, 0.4, 109.346, 3.46, 0.4, 17.308, 0, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_12_2_S", 2823.25, 0.4, -109.346, 3.46, 0.4, 17.308, 180, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_13_1_N", 2830.25, 0.4, 84.93, 3.46, 0.4, 25.06, 0, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_13_1_S", 2819.75, 0.4, -84.93, 3.46, 0.4, 25.06, 180, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_13_2_N", 2830.25, 0.4, 107.75, 3.46, 0.4, 20.5, 0, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_13_2_S", 2819.75, 0.4, -107.75, 3.46, 0.4, 20.5, 180, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_14_1_N", 2833.75, 0.4, 81.51, 3.46, 0.4, 18.22, 0, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_14_1_S", 2816.25, 0.4, -81.51, 3.46, 0.4, 18.22, 180, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_14_2_N", 2833.75, 0.4, 104.33, 3.46, 0.4, 27.34, 0, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_14_2_S", 2816.25, 0.4, -104.33, 3.46, 0.4, 27.34, 180, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_15_1_N", 2837.25, 0.4, 82.65, 3.46, 0.4, 20.5, 0, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_15_1_S", 2812.75, 0.4, -82.65, 3.46, 0.4, 20.5, 180, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_15_2_N", 2837.25, 0.4, 105.47, 3.46, 0.4, 25.06, 0, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_15_2_S", 2812.75, 0.4, -105.47, 3.46, 0.4, 25.06, 180, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_16_1_N", 2840.75, 0.4, 80.37, 3.46, 0.4, 15.94, 0, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_16_1_S", 2809.25, 0.4, -80.37, 3.46, 0.4, 15.94, 180, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_16_2_N", 2840.75, 0.4, 103.19, 3.46, 0.4, 29.62, 0, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_16_2_S", 2809.25, 0.4, -103.19, 3.46, 0.4, 29.62, 180, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_17_1_N", 2844.25, 0.4, 86.526, 3.46, 0.4, 28.252, 0, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_17_1_S", 2805.75, 0.4, -86.526, 3.46, 0.4, 28.252, 180, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_17_2_N", 2844.25, 0.4, 109.346, 3.46, 0.4, 17.308, 0, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_17_2_S", 2805.75, 0.4, -109.346, 3.46, 0.4, 17.308, 180, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_18_1_N", 2847.75, 0.4, 84.93, 3.46, 0.4, 25.06, 0, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_18_1_S", 2802.25, 0.4, -84.93, 3.46, 0.4, 25.06, 180, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_18_2_N", 2847.75, 0.4, 107.75, 3.46, 0.4, 20.5, 0, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_18_2_S", 2802.25, 0.4, -107.75, 3.46, 0.4, 20.5, 180, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_19_1_N", 2851.25, 0.4, 81.51, 3.46, 0.4, 18.22, 0, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_19_1_S", 2798.75, 0.4, -81.51, 3.46, 0.4, 18.22, 180, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_19_2_N", 2851.25, 0.4, 104.33, 3.46, 0.4, 27.34, 0, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_19_2_S", 2798.75, 0.4, -104.33, 3.46, 0.4, 27.34, 180, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_20_1_N", 2854.75, 0.4, 82.65, 3.46, 0.4, 20.5, 0, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_20_1_S", 2795.25, 0.4, -82.65, 3.46, 0.4, 20.5, 180, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_20_2_N", 2854.75, 0.4, 105.47, 3.46, 0.4, 25.06, 0, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_20_2_S", 2795.25, 0.4, -105.47, 3.46, 0.4, 25.06, 180, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_21_1_N", 2858.25, 0.4, 80.37, 3.46, 0.4, 15.94, 0, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_21_1_S", 2791.75, 0.4, -80.37, 3.46, 0.4, 15.94, 180, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_21_2_N", 2858.25, 0.4, 103.19, 3.46, 0.4, 29.62, 0, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_21_2_S", 2791.75, 0.4, -103.19, 3.46, 0.4, 29.62, 180, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_22_1_N", 2861.75, 0.4, 86.526, 3.46, 0.4, 28.252, 0, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_22_1_S", 2788.25, 0.4, -86.526, 3.46, 0.4, 28.252, 180, "WoodPlanks", "#9C6A3A", "c", 0, 0, "" },
	{ "Quai", "Planche_22_2_N", 2861.75, 0.4, 109.346, 3.46, 0.4, 17.308, 0, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Planche_22_2_S", 2788.25, 0.4, -109.346, 3.46, 0.4, 17.308, 180, "WoodPlanks", "#B07A45", "c", 0, 0, "" },
	{ "Quai", "Rive_Quai_G_N", 2786.5, 0.475, 95.2, 1, 0.65, 45.8, 0, "WoodPlanks", "#7A5230", "c", 0, 0, "" },
	{ "Quai", "Rive_Quai_G_S", 2863.5, 0.475, -95.2, 1, 0.65, 45.8, 180, "WoodPlanks", "#7A5230", "c", 0, 0, "" },
	{ "Quai", "Rive_Quai_D_N", 2863.5, 0.475, 95.2, 1, 0.65, 45.8, 0, "WoodPlanks", "#7A5230", "c", 0, 0, "" },
	{ "Quai", "Rive_Quai_D_S", 2786.5, 0.475, -95.2, 1, 0.65, 45.8, 180, "WoodPlanks", "#7A5230", "c", 0, 0, "" },
	{ "Quai", "Pilotis_11_N", 2790, -1.75, 80, 3.9, 1.6, 1.6, 0, "Wood", "#5A3A22", "y", 0, 0, "" },
	{ "Quai", "Pilotis_11_S", 2860, -1.75, -80, 3.9, 1.6, 1.6, 180, "Wood", "#5A3A22", "y", 0, 0, "" },
	{ "Quai", "Pilotis_12_N", 2790, -1.75, 96, 3.9, 1.6, 1.6, 0, "Wood", "#5A3A22", "y", 0, 0, "" },
	{ "Quai", "Pilotis_12_S", 2860, -1.75, -96, 3.9, 1.6, 1.6, 180, "Wood", "#5A3A22", "y", 0, 0, "" },
	{ "Quai", "Pilotis_13_N", 2790, -1.75, 110, 3.9, 1.6, 1.6, 0, "Wood", "#5A3A22", "y", 0, 0, "" },
	{ "Quai", "Pilotis_13_S", 2860, -1.75, -110, 3.9, 1.6, 1.6, 180, "Wood", "#5A3A22", "y", 0, 0, "" },
	{ "Quai", "Pilotis_21_N", 2813, -1.75, 80, 3.9, 1.6, 1.6, 0, "Wood", "#5A3A22", "y", 0, 0, "" },
	{ "Quai", "Pilotis_21_S", 2837, -1.75, -80, 3.9, 1.6, 1.6, 180, "Wood", "#5A3A22", "y", 0, 0, "" },
	{ "Quai", "Pilotis_22_N", 2813, -1.75, 96, 3.9, 1.6, 1.6, 0, "Wood", "#5A3A22", "y", 0, 0, "" },
	{ "Quai", "Pilotis_22_S", 2837, -1.75, -96, 3.9, 1.6, 1.6, 180, "Wood", "#5A3A22", "y", 0, 0, "" },
	{ "Quai", "Pilotis_23_N", 2813, -1.75, 110, 3.9, 1.6, 1.6, 0, "Wood", "#5A3A22", "y", 0, 0, "" },
	{ "Quai", "Pilotis_23_S", 2837, -1.75, -110, 3.9, 1.6, 1.6, 180, "Wood", "#5A3A22", "y", 0, 0, "" },
	{ "Quai", "Pilotis_31_N", 2837, -1.75, 80, 3.9, 1.6, 1.6, 0, "Wood", "#5A3A22", "y", 0, 0, "" },
	{ "Quai", "Pilotis_31_S", 2813, -1.75, -80, 3.9, 1.6, 1.6, 180, "Wood", "#5A3A22", "y", 0, 0, "" },
	{ "Quai", "Pilotis_32_N", 2837, -1.75, 96, 3.9, 1.6, 1.6, 0, "Wood", "#5A3A22", "y", 0, 0, "" },
	{ "Quai", "Pilotis_32_S", 2813, -1.75, -96, 3.9, 1.6, 1.6, 180, "Wood", "#5A3A22", "y", 0, 0, "" },
	{ "Quai", "Pilotis_33_N", 2837, -1.75, 110, 3.9, 1.6, 1.6, 0, "Wood", "#5A3A22", "y", 0, 0, "" },
	{ "Quai", "Pilotis_33_S", 2813, -1.75, -110, 3.9, 1.6, 1.6, 180, "Wood", "#5A3A22", "y", 0, 0, "" },
	{ "Quai", "Pilotis_41_N", 2860, -1.75, 80, 3.9, 1.6, 1.6, 0, "Wood", "#5A3A22", "y", 0, 0, "" },
	{ "Quai", "Pilotis_41_S", 2790, -1.75, -80, 3.9, 1.6, 1.6, 180, "Wood", "#5A3A22", "y", 0, 0, "" },
	{ "Quai", "Pilotis_42_N", 2860, -1.75, 96, 3.9, 1.6, 1.6, 0, "Wood", "#5A3A22", "y", 0, 0, "" },
	{ "Quai", "Pilotis_42_S", 2790, -1.75, -96, 3.9, 1.6, 1.6, 180, "Wood", "#5A3A22", "y", 0, 0, "" },
	{ "Quai", "Pilotis_43_N", 2860, -1.75, 110, 3.9, 1.6, 1.6, 0, "Wood", "#5A3A22", "y", 0, 0, "" },
	{ "Quai", "Pilotis_43_S", 2790, -1.75, -110, 3.9, 1.6, 1.6, 180, "Wood", "#5A3A22", "y", 0, 0, "" },
	{ "Rivage", "Langue_01_N", 2648.5, -1.8, 130, 7, 3.7, 20, 0, "Sand", "#E7C77E", "c", 0, 0, "" },
	{ "Rivage", "Langue_01_S", 3001.5, -1.8, -130, 7, 3.7, 20, 180, "Sand", "#E7C77E", "c", 0, 0, "" },
	{ "Rivage", "Langue_02_N", 2648, -1.8, 163, 6, 3.7, 22, 0, "Sand", "#E7C77E", "c", 0, 0, "" },
	{ "Rivage", "Langue_02_S", 3002, -1.8, -163, 6, 3.7, 22, 180, "Sand", "#E7C77E", "c", 0, 0, "" },
	{ "Rivage", "Langue_03_N", 2648.5, -1.8, 247, 7, 3.7, 22, 0, "Sand", "#E7C77E", "c", 0, 0, "" },
	{ "Rivage", "Langue_03_S", 3001.5, -1.8, -247, 7, 3.7, 22, 180, "Sand", "#E7C77E", "c", 0, 0, "" },
	{ "Rivage", "Langue_04_N", 2648, -1.8, 272, 6, 3.7, 20, 0, "Sand", "#E7C77E", "c", 0, 0, "" },
	{ "Rivage", "Langue_04_S", 3002, -1.8, -272, 6, 3.7, 20, 180, "Sand", "#E7C77E", "c", 0, 0, "" },
	{ "Rivage", "Langue_05_N", 3002, -1.8, 142, 6, 3.7, 24, 0, "Sand", "#E7C77E", "c", 0, 0, "" },
	{ "Rivage", "Langue_05_S", 2648, -1.8, -142, 6, 3.7, 24, 180, "Sand", "#E7C77E", "c", 0, 0, "" },
	{ "Rivage", "Langue_06_N", 3001.5, -1.8, 258, 7, 3.7, 26, 0, "Sand", "#E7C77E", "c", 0, 0, "" },
	{ "Rivage", "Langue_06_S", 2648.5, -1.8, -258, 7, 3.7, 26, 180, "Sand", "#E7C77E", "c", 0, 0, "" },
	{ "Rivage", "Langue_07_N", 2690, -1.8, 294, 24, 3.7, 6, 0, "Sand", "#E7C77E", "c", 0, 0, "" },
	{ "Rivage", "Langue_07_S", 2960, -1.8, -294, 24, 3.7, 6, 180, "Sand", "#E7C77E", "c", 0, 0, "" },
	{ "Rivage", "Langue_08_N", 2955, -1.8, 294, 24, 3.7, 6, 0, "Sand", "#E7C77E", "c", 0, 0, "" },
	{ "Rivage", "Langue_08_S", 2695, -1.8, -294, 24, 3.7, 6, 180, "Sand", "#E7C77E", "c", 0, 0, "" },
	{ "Rivage", "Langue_09_N", 2740, -1.8, 294.5, 14, 3.7, 5, 0, "Sand", "#E7C77E", "c", 0, 0, "" },
	{ "Rivage", "Langue_09_S", 2910, -1.8, -294.5, 14, 3.7, 5, 180, "Sand", "#E7C77E", "c", 0, 0, "" },
	{ "Rivage", "Mouille_Av_01_N", 2675.5, 0.015, 70.4, 59, 0.03, 8, 0, "Sand", "#BB965F", "", 0, 0, "" },
	{ "Rivage", "Mouille_Av_01_S", 2974.5, 0.015, -70.4, 59, 0.03, 8, 180, "Sand", "#BB965F", "", 0, 0, "" },
	{ "Rivage", "Mouille_Av_02_N", 2728.5, 0.015, 71.4, 47, 0.03, 6, 0, "Sand", "#BB965F", "", 0, 0, "" },
	{ "Rivage", "Mouille_Av_02_S", 2921.5, 0.015, -71.4, 47, 0.03, 6, 180, "Sand", "#BB965F", "", 0, 0, "" },
	{ "Rivage", "Mouille_Av_03_N", 2768.25, 0.015, 69.9, 32.5, 0.03, 9, 0, "Sand", "#BB965F", "", 0, 0, "" },
	{ "Rivage", "Mouille_Av_03_S", 2881.75, 0.015, -69.9, 32.5, 0.03, 9, 180, "Sand", "#BB965F", "", 0, 0, "" },
	{ "Rivage", "Mouille_Av_04_N", 2882.75, 0.015, 70.9, 34.5, 0.03, 7, 0, "Sand", "#BB965F", "", 0, 0, "" },
	{ "Rivage", "Mouille_Av_04_S", 2767.25, 0.015, -70.9, 34.5, 0.03, 7, 180, "Sand", "#BB965F", "", 0, 0, "" },
	{ "Rivage", "Mouille_Av_05_N", 2925, 0.015, 71.9, 50, 0.03, 5, 0, "Sand", "#BB965F", "", 0, 0, "" },
	{ "Rivage", "Mouille_Av_05_S", 2725, 0.015, -71.9, 50, 0.03, 5, 180, "Sand", "#BB965F", "", 0, 0, "" },
	{ "Rivage", "Mouille_Av_06_N", 2977, 0.015, 70.4, 54, 0.03, 8, 0, "Sand", "#BB965F", "", 0, 0, "" },
	{ "Rivage", "Mouille_Av_06_S", 2673, 0.015, -70.4, 54, 0.03, 8, 180, "Sand", "#BB965F", "", 0, 0, "" },
	{ "Rivage", "Mouille_O_07_N", 2643.5, 0.015, 102.2, 5, 0.03, 55.6, 0, "Sand", "#BB965F", "", 0, 0, "" },
	{ "Rivage", "Mouille_O_07_S", 3006.5, 0.015, -102.2, 5, 0.03, 55.6, 180, "Sand", "#BB965F", "", 0, 0, "" },
	{ "Rivage", "Mouille_O_08_N", 2642.5, 0.015, 165, 7, 0.03, 70, 0, "Sand", "#BB965F", "", 0, 0, "" },
	{ "Rivage", "Mouille_O_08_S", 3007.5, 0.015, -165, 7, 0.03, 70, 180, "Sand", "#BB965F", "", 0, 0, "" },
	{ "Rivage", "Mouille_O_09_N", 2643.75, 0.015, 248, 4.5, 0.03, 96, 0, "Sand", "#BB965F", "", 0, 0, "" },
	{ "Rivage", "Mouille_O_09_S", 3006.25, 0.015, -248, 4.5, 0.03, 96, 180, "Sand", "#BB965F", "", 0, 0, "" },
	{ "Rivage", "Mouille_E_10_N", 3007, 0.015, 97.2, 6, 0.03, 45.6, 0, "Sand", "#BB965F", "", 0, 0, "" },
	{ "Rivage", "Mouille_E_10_S", 2643, 0.015, -97.2, 6, 0.03, 45.6, 180, "Sand", "#BB965F", "", 0, 0, "" },
	{ "Rivage", "Mouille_E_11_N", 3006.25, 0.015, 167.5, 4.5, 0.03, 95, 0, "Sand", "#BB965F", "", 0, 0, "" },
	{ "Rivage", "Mouille_E_11_S", 2643.75, 0.015, -167.5, 4.5, 0.03, 95, 180, "Sand", "#BB965F", "", 0, 0, "" },
	{ "Rivage", "Mouille_E_12_N", 3007.5, 0.015, 255.5, 7, 0.03, 81, 0, "Sand", "#BB965F", "", 0, 0, "" },
	{ "Rivage", "Mouille_E_12_S", 2642.5, 0.015, -255.5, 7, 0.03, 81, 180, "Sand", "#BB965F", "", 0, 0, "" },
	{ "Rivage", "Mouille_F_13_N", 2683, 0.015, 299, 74, 0.03, 6, 0, "Sand", "#BB965F", "", 0, 0, "" },
	{ "Rivage", "Mouille_F_13_S", 2967, 0.015, -299, 74, 0.03, 6, 180, "Sand", "#BB965F", "", 0, 0, "" },
	{ "Rivage", "Mouille_F_14_N", 2760, 0.015, 300, 80, 0.03, 8, 0, "Sand", "#BB965F", "", 0, 0, "" },
	{ "Rivage", "Mouille_F_14_S", 2890, 0.015, -300, 80, 0.03, 8, 180, "Sand", "#BB965F", "", 0, 0, "" },
	{ "Rivage", "Mouille_F_15_N", 2850, 0.015, 298.75, 100, 0.03, 5.5, 0, "Sand", "#BB965F", "", 0, 0, "" },
	{ "Rivage", "Mouille_F_15_S", 2800, 0.015, -298.75, 100, 0.03, 5.5, 180, "Sand", "#BB965F", "", 0, 0, "" },
	{ "Rivage", "Mouille_F_16_N", 2952, 0.015, 299.5, 104, 0.03, 7, 0, "Sand", "#BB965F", "", 0, 0, "" },
	{ "Rivage", "Mouille_F_16_S", 2698, 0.015, -299.5, 104, 0.03, 7, 180, "Sand", "#BB965F", "", 0, 0, "" },
	{ "Rivage", "Ecume_01_N", 2666, -0.09, 75.1, 34, 0.06, 1.4, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_01_S", 2984, -0.09, -75.1, 34, 0.06, 1.4, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_02_N", 2709, -0.09, 75.1, 34, 0.06, 1.4, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_02_S", 2941, -0.09, -75.1, 34, 0.06, 1.4, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_03_N", 2752, -0.09, 75.1, 34, 0.06, 1.4, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_03_S", 2898, -0.09, -75.1, 34, 0.06, 1.4, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_04_N", 2781.75, -0.09, 75.1, 7.5, 0.06, 1.4, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_04_S", 2868.25, -0.09, -75.1, 7.5, 0.06, 1.4, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_05_N", 2881.25, -0.09, 75.1, 33.5, 0.06, 1.4, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_05_S", 2768.75, -0.09, -75.1, 33.5, 0.06, 1.4, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_06_N", 2924, -0.09, 75.1, 34, 0.06, 1.4, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_06_S", 2726, -0.09, -75.1, 34, 0.06, 1.4, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_07_N", 2967, -0.09, 75.1, 34, 0.06, 1.4, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_07_S", 2683, -0.09, -75.1, 34, 0.06, 1.4, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_08_N", 2646.7, -0.09, 96.4, 1.4, 0.06, 34, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_08_S", 3003.3, -0.09, -96.4, 1.4, 0.06, 34, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_09_N", 2646.7, -0.09, 146, 1.4, 0.06, 9, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_09_S", 3003.3, -0.09, -146, 1.4, 0.06, 9, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_10_N", 2646.7, -0.09, 187.45, 1.4, 0.06, 23.9, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_10_S", 3003.3, -0.09, -187.45, 1.4, 0.06, 23.9, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_11_N", 2646.7, -0.09, 221.45, 1.4, 0.06, 26.1, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_11_S", 3003.3, -0.09, -221.45, 1.4, 0.06, 26.1, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_12_N", 3003.3, -0.09, 96.4, 1.4, 0.06, 34, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_12_S", 2646.7, -0.09, -96.4, 1.4, 0.06, 34, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_13_N", 3003.3, -0.09, 125.45, 1.4, 0.06, 6.1, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_13_S", 2646.7, -0.09, -125.45, 1.4, 0.06, 6.1, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_14_N", 3003.3, -0.09, 182.4, 1.4, 0.06, 34, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_14_S", 2646.7, -0.09, -182.4, 1.4, 0.06, 34, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_15_N", 3003.3, -0.09, 225.4, 1.4, 0.06, 34, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_15_S", 2646.7, -0.09, -225.4, 1.4, 0.06, 34, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_16_N", 3003.3, -0.09, 278.95, 1.4, 0.06, 12.9, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_16_S", 2646.7, -0.09, -278.95, 1.4, 0.06, 12.9, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_17_N", 2662, -0.09, 295.3, 26, 0.06, 1.4, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_17_S", 2988, -0.09, -295.3, 26, 0.06, 1.4, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_18_N", 2715.5, -0.09, 295.3, 21, 0.06, 1.4, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_18_S", 2934.5, -0.09, -295.3, 21, 0.06, 1.4, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_19_N", 2759.5, -0.09, 295.3, 19, 0.06, 1.4, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_19_S", 2890.5, -0.09, -295.3, 19, 0.06, 1.4, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_20_N", 2795, -0.09, 295.3, 34, 0.06, 1.4, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_20_S", 2855, -0.09, -295.3, 34, 0.06, 1.4, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_21_N", 2838, -0.09, 295.3, 34, 0.06, 1.4, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_21_S", 2812, -0.09, -295.3, 34, 0.06, 1.4, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_22_N", 2881, -0.09, 295.3, 34, 0.06, 1.4, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_22_S", 2769, -0.09, -295.3, 34, 0.06, 1.4, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_23_N", 2923.5, -0.09, 295.3, 33, 0.06, 1.4, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_23_S", 2726.5, -0.09, -295.3, 33, 0.06, 1.4, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_24_N", 2977, -0.09, 295.3, 14, 0.06, 1.4, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_24_S", 2673, -0.09, -295.3, 14, 0.06, 1.4, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_25_N", 2652.7, -0.09, 130, 1.4, 0.06, 22.8, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_25_S", 2997.3, -0.09, -130, 1.4, 0.06, 22.8, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_26_N", 2651.7, -0.09, 163, 1.4, 0.06, 24.8, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_26_S", 2998.3, -0.09, -163, 1.4, 0.06, 24.8, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_27_N", 2652.7, -0.09, 247, 1.4, 0.06, 24.8, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_27_S", 2997.3, -0.09, -247, 1.4, 0.06, 24.8, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_28_N", 2651.7, -0.09, 272, 1.4, 0.06, 22.8, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_28_S", 2998.3, -0.09, -272, 1.4, 0.06, 22.8, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_29_N", 2998.3, -0.09, 142, 1.4, 0.06, 26.8, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_29_S", 2651.7, -0.09, -142, 1.4, 0.06, 26.8, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_30_N", 2997.3, -0.09, 258, 1.4, 0.06, 28.8, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_30_S", 2652.7, -0.09, -258, 1.4, 0.06, 28.8, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_31_N", 2690, -0.09, 290.3, 26.8, 0.06, 1.4, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_31_S", 2960, -0.09, -290.3, 26.8, 0.06, 1.4, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_32_N", 2955, -0.09, 290.3, 26.8, 0.06, 1.4, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_32_S", 2695, -0.09, -290.3, 26.8, 0.06, 1.4, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_33_N", 2740, -0.09, 291.3, 16.8, 0.06, 1.4, 0, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
	{ "Rivage", "Ecume_33_S", 2910, -0.09, -291.3, 16.8, 0.06, 1.4, 180, "SmoothPlastic", "#D0E7D9", "n", 0, 0, "" },
}

local dossiers = {}
local function dossier(nom)
	local f = dossiers[nom]
	if not f then
		f = Instance.new("Folder")
		f.Name = nom
		f.Parent = racine
		dossiers[nom] = f
	end
	return f
end

local nb, ncoll = 0, 0
for _, d in PIECES do
	local grp, nom, cx, cy, cz, sx, sy, sz, rot, mat, col, fl, tr, refl, mv = table.unpack(d)
	local p = Instance.new("Part")
	p.Name = nom
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = Vector3.new(sx, sy, sz)
	if fl:find("y") then
		p.Shape = Enum.PartType.Cylinder
		p.CFrame = CFrame.new(cx, cy, cz) * CFrame.Angles(0, math.rad(rot), math.pi / 2)
	else
		p.CFrame = CFrame.new(cx, cy, cz) * CFrame.Angles(0, math.rad(rot), 0)
	end
	local m = mat
	if m == "Sand" then m = SABLE_MATIERE end
	p.Material = Enum.Material[m]
	p.Color = Color3.fromHex(col)
	p.Transparency = tr
	p.Reflectance = refl
	if mv ~= "" then p.MaterialVariant = mv
	elseif mat == "Sand" and SABLE_VARIANTE ~= "" then p.MaterialVariant = SABLE_VARIANTE end
	p.CanCollide = fl:find("c") ~= nil
	p.CanTouch = false
	p.CanQuery = fl:find("n") == nil
	p.CastShadow = fl:find("s") ~= nil
	if p.CanCollide then ncoll += 1 end
	p.Parent = dossier(grp)
	nb += 1
end
racine.Parent = pilote

-- ---------------------------------------------------------------- controles (reutilisables depuis la barre de commande)
local function boite(p)
	local cf, s = p.CFrame, p.Size
	local hx = math.abs(cf.RightVector.X) * s.X / 2 + math.abs(cf.UpVector.X) * s.Y / 2 + math.abs(cf.LookVector.X) * s.Z / 2
	local hy = math.abs(cf.RightVector.Y) * s.X / 2 + math.abs(cf.UpVector.Y) * s.Y / 2 + math.abs(cf.LookVector.Y) * s.Z / 2
	local hz = math.abs(cf.RightVector.Z) * s.X / 2 + math.abs(cf.UpVector.Z) * s.Y / 2 + math.abs(cf.LookVector.Z) * s.Z / 2
	local c = cf.Position
	return c.X - hx, c.X + hx, c.Y - hy, c.Y + hy, c.Z - hz, c.Z + hz
end

_G.Z2_SUITE_CHECK = function()
	local out = {}
	local function note(s) table.insert(out, s) end
	local parts = {}
	for _, d in racine:GetDescendants() do if d:IsA("BasePart") then table.insert(parts, d) end end
	local bad = {}
	for _, p in parts do
		local x0, x1, y0, y1, z0, z1 = boite(p)
		for _, sg in { 1, -1 } do
			local a, b = 106.6, 118.6
			if sg < 0 then a, b = -118.6, -106.6 end
			if x0 < XC + VITRE_DEMI and x1 > XC - VITRE_DEMI and z0 < b and z1 > a and y1 > 0.9 and y0 < 45 then table.insert(bad, p.Name) end
		end
	end
	note(("pieces : %d, avec collision : %d, dans les 12 studs devant les vitres (au-dessus de 0,9) : %d %s"):format(#parts, ncoll, #bad, table.concat(bad, ",", 1, math.min(#bad, 6))))
	-- z-fighting : dessus coplanaires qui se recouvrent (pieces droites seulement : les taches tournees ont des dessus tous differents)
	local zf = 0
	for i = 1, #parts do
		local a = parts[i]
		local ax0, ax1, ay0, ay1, az0, az1 = boite(a)
		for j = i + 1, #parts do
			local b = parts[j]
			local bx0, bx1, by0, by1, bz0, bz1 = boite(b)
			if ax1 > bx0 + 0.001 and bx1 > ax0 + 0.001 and az1 > bz0 + 0.001 and bz1 > az0 + 0.001 and math.abs(ay1 - by1) < 0.015
				and a.Shape ~= Enum.PartType.Cylinder and b.Shape ~= Enum.PartType.Cylinder then
				zf += 1
				if zf <= 5 then note("   dessus coplanaires : " .. a.Name .. " / " .. b.Name) end
			end
		end
	end
	note(("z-fighting (dessus a moins de 0,015, boites qui se recouvrent) : %d"):format(zf))
	note(("eau : Eau_Volume / Eau_Reflet sans collision ni CanQuery : %s"):format(tostring((function()
		for _, p in parts do
			if p.Name:find("^Eau_") and (p.CanCollide or p.CanQuery) then return false end
		end
		return true
	end)())))
	return table.concat(out, "\n")
end

-- rayons de la rue vers chaque vitre : 2 x 9 x 5 x 8 x 3 = 2 160 rayons (yeux a 5,4), contre TOUT le Workspace sauf les navires et leurs salles
-- (la coque porte le trou de la vitre) : un rayon est arrete s'il touche autre chose avant le plan de la vitre.
_G.Z2_SUITE_RAYS = function()
	local nav = pilote:FindFirstChild("Navires")
	local ex = {}
	if nav then table.insert(ex, nav) end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ex
	local lances, arretes, qui = 0, 0, {}
	for _, sg in { 1, -1 } do
		for _, dx in { -60, -45, -30, -15, 0, 15, 30, 45, 60 } do
			for _, oz in { 60, 30, 0, -30, -60 } do
				if not ((sg > 0 and oz > 60) or (sg < 0 and oz < -60)) then
					for k = 0, 7 do
						local tx = XC + (-1 + 2 * (k + 0.5) / 8) * VITRE_DEMI
						for _, ty in { 6, 18, 30 } do
							local o = Vector3.new(XC + dx, 5.4, oz)
							local t = Vector3.new(tx, ty, sg * ZV)
							local r = workspace:Raycast(o, (t - o) * 0.995, params)
							lances += 1
							if r then
								arretes += 1
								local n = r.Instance:GetFullName()
								qui[n] = (qui[n] or 0) + 1
							end
						end
					end
				end
			end
		end
	end
	local s = ("rayons rue -> vitres : %d lances, %d arrete(s)"):format(lances, arretes)
	for n, c in qui do s = s .. ("\n   %s : %d"):format(n, c) end
	return s
end

local rapport = {}
table.insert(rapport, ("[Z2 suite 02] %d pieces posees dans %s/Sol_Z2 (%d avec collision)"):format(nb, PILOTE, ncoll))
table.insert(rapport, _G.Z2_SUITE_CHECK())
table.insert(rapport, _G.Z2_SUITE_RAYS())
local res = table.concat(rapport, "\n")
print(res)
return res
