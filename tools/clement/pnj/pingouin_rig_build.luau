--!nonstrict
-- Steal a Shop, modeles-objets (08/12), tache OBJ-011 : le pingouin de Noel (passant de la zone 3), rig Motor6D a pieces rigides, sans os.
-- GENERE par StealAShop-Art/PNJ/Z3_Noel/Pingouin/_scripts/generer_pingouin.py (gabarit + pingouin_rig.json + cles du GLB) : ne pas editer a la main.
-- A lancer dans le LAB seulement (Voler une boutique [LAB], PlaceId 97573431489081), en Edit, SANS Play, par l'executant Studio,
-- APRES l'import 3D de StealAShop-Art/PNJ/Z3_Noel/Pingouin/v1/NPC_Penguin_Import.fbx (Importateur 3D, reglages par defaut ; le modele
-- arrive dans Workspace sous le nom NPC_Penguin_Import).
--
-- Ce que fait le script :
--   1. controle l'import : 13 MeshParts aux noms du JSON ; echelle (corrige tout facteur uniforme, x100, x28, x0,01..., par ScaleTo sur une copie) ; orientation
--      (cherche parmi les 24 rotations celle qui remet les pieces a leurs centres du JSON ; redresse un import couche) ; rotation de
--      chaque piece = identite ; boite de chaque piece = celle du JSON a 0,03 stud pres. Si un controle echoue : ARRET, rien n'est construit.
--   2. sauvegarde Workspace/_PROTO_PNJ_NOEL dans ServerStorage/MapBackups/<date>_PNJ_NOEL (suffixe _n si le nom existe), puis remplace
--      SEULEMENT Workspace/_PROTO_PNJ_NOEL/NPC_Penguin (les lutins, Echelle_R15 et Sol_Apercu ne sont pas touches). Si le dossier
--      n'existe pas, il est cree avec son Sol_Apercu. (Relancer lutin_r15_build.luau recree tout le dossier et efface le pingouin :
--      relancer alors ce script.)
--   3. monte NPC_Penguin : HumanoidRootPart (invisible, non ancre, seule piece qui collisionne), Humanoid (R15, HipHeight pose les pieds
--      au sol) + Animator, 6 Motor6D aux pivots du GLB (RootJoint -> Body ; Neck -> Head ; ShoulderLeft/Right -> FlipperLeft/Right ;
--      HipLeft/Right -> FootLeft/Right), WeldConstraint pour les 7 autres pieces (ecarpe soudee a Body), Massless, CanCollide coupe,
--      attachments WitnessHead (sur Head) et FlashPoint (sur FlipperRight), dossier Animations (Idle, Walk : AnimationId vide
--      tant que rien n'est publie). Aucun script, aucun tag, aucun Highlight.
--   4. recree les deux KeyframeSequence dans ServerStorage/RBX_ANIMSAVES/NPC_Penguin_Idle et NPC_Penguin_Walk, les joue par
--      KeyframeSequenceProvider:RegisterKeyframeSequence + Animator:StepAnimations, compare les Transform lus aux poses attendues,
--      verifie que les pieces soudees suivent, puis remet le rig au repos.
--   5. imprime ses mesures : taille, pieds au sol, face vers -Z, UpVector, HipHeight, ecarts.
-- Apres le lancement : l'executant enregistre la place (save_place), prend les captures (a cote du lutin et d'Echelle_R15), supprime
-- Workspace/NPC_Penguin_Import (ou le garde hors de la vue) et ajoute la ligne du journal de Studio.
local LAB_PLACE_ID = 97573431489081
local DEV_PLACE_ID = 131580149465482
local DATE = "2026-12-08"
local FOLDER_NAME = "_PROTO_PNJ_NOEL"
local IMPORT_NAME = "NPC_Penguin_Import"
local MODEL_NAME = "NPC_Penguin"
local ORIGIN = Vector3.new(-4000, 500, 1800)       -- meme sol d'apercu que lutin_r15_build.luau
local PLACE = ORIGIN + Vector3.new(12.5, 0, 0)     -- a droite d'Echelle_R15 (X = ORIGIN + 8) ; le sol est a Y = ORIGIN.Y
local TOL = 0.03                                    -- tolerance des controles d'import, en studs

local HRP_SIZE = Vector3.new(table.unpack({1.6,1.4,1.4}))
local HRP_CENTER = Vector3.new(table.unpack({0,0.9,0}))
local HIP_HEIGHT = 0.2
local WITNESS_HEAD_WORLD = Vector3.new(table.unpack({0,2.75,0}))   -- repere du modele (origine au sol entre les pieds)
local FLASH_POINT_WORLD = Vector3.new(table.unpack({0.7851,0.55139,-0.38569}))
local EXPECTED_BOX = Vector3.new(table.unpack({2.12148,2.4,1.80548}))

local SS = game:GetService("ServerStorage")
local CS = game:GetService("ChangeHistoryService")
local KSP = game:GetService("KeyframeSequenceProvider")
local CollectionService = game:GetService("CollectionService")

-- ------------------------------------------------------------------ donnees (generees)
local PIECES = {
	{ name = "Body", group = "Body", master = true, hex = "333040", center = {0,0.745,0.05154}, size = {1.58,1.35,1.45692}, tris = 78 },
	{ name = "Body_White", group = "Body", master = false, hex = "F0E7E5", center = {0,0.775,-0.6075}, size = {1.2,1.29,0.345}, tris = 26 },
	{ name = "Scarf_Red", group = "Body", master = false, hex = "D4352F", center = {0,1.01321,-0.04605}, size = {1.7,1.12643,1.80306}, tris = 172 },
	{ name = "Scarf_Cream", group = "Body", master = false, hex = "FEE5BB", center = {-0.38404,0.865,-0.85985}, size = {0.52343,0.35,0.15121}, tris = 32 },
	{ name = "Head", group = "Head", master = true, hex = "333040", center = {0,1.76,0}, size = {1.44,1.28,1.44}, tris = 101 },
	{ name = "Head_White", group = "Head", master = false, hex = "F0E7E5", center = {0,1.575,-0.5825}, size = {1.2,0.91,0.275}, tris = 77 },
	{ name = "Head_Eyes", group = "Head", master = false, hex = "1E1C26", center = {0,1.775,-0.7425}, size = {0.66,0.25,0.045}, tris = 50 },
	{ name = "Head_EyeShine", group = "Head", master = false, hex = "FFFFFF", center = {0,1.835,-0.775}, size = {0.58,0.09,0.02}, tris = 20 },
	{ name = "Head_Beak", group = "Head", master = false, hex = "FE8F1C", center = {0,1.635,-0.835}, size = {0.34,0.23,0.23}, tris = 38 },
	{ name = "FlipperLeft", group = "FlipperLeft", master = true, hex = "333040", center = {-0.7851,0.92139,0}, size = {0.55127,0.91415,0.53138}, tris = 70 },
	{ name = "FlipperRight", group = "FlipperRight", master = true, hex = "333040", center = {0.7851,0.92139,0}, size = {0.55127,0.91415,0.53138}, tris = 70 },
	{ name = "FootLeft", group = "FootLeft", master = true, hex = "FE8F1C", center = {-0.36,0.11,-0.3}, size = {0.6,0.22,0.92}, tris = 60 },
	{ name = "FootRight", group = "FootRight", master = true, hex = "FE8F1C", center = {0.36,0.11,-0.3}, size = {0.6,0.22,0.92}, tris = 60 },
}
local GROUP_ORDER = { "Body", "Head", "FlipperLeft", "FlipperRight", "FootLeft", "FootRight" }
local GROUPS = {
	Body = { parent = "HumanoidRootPart", joint = "RootJoint", pivot = {0,0.07,0} },
	Head = { parent = "Body", joint = "Neck", pivot = {0,1.33,0} },
	FlipperLeft = { parent = "Body", joint = "ShoulderLeft", pivot = {-0.68,1.2,0} },
	FlipperRight = { parent = "Body", joint = "ShoulderRight", pivot = {0.68,1.2,0} },
	FootLeft = { parent = "HumanoidRootPart", joint = "HipLeft", pivot = {-0.36,0.22,0.16} },
	FootRight = { parent = "HumanoidRootPart", joint = "HipRight", pivot = {0.36,0.22,0.16} },
}
-- Transform du Motor6D de chaque groupe a chaque cle : decalage du noeud par rapport a son repos (translation, quaternion x y z w).
local ANIMS = {
	Idle = {
		priority = "Idle", length = 2.4,
		times = {0,0.03333,0.06667,0.1,0.13333,0.16667,0.2,0.23333,0.26667,0.3,0.33333,0.36667,0.4,0.43333,0.46667,0.5,0.53333,0.56667,0.6,0.63333,0.66667,0.7,0.73333,0.76667,0.8,0.83333,0.86667,0.9,0.93333,0.96667,1,1.03333,1.06667,1.1,1.13333,1.16667,1.2,1.23333,1.26667,1.3,1.33333,1.36667,1.4,1.43333,1.46667,1.5,1.53333,1.56667,1.6,1.63333,1.66667,1.7,1.73333,1.76667,1.8,1.83333,1.86667,1.9,1.93333,1.96667,2,2.03333,2.06667,2.1,2.13333,2.16667,2.2,2.23333,2.26667,2.3,2.33333,2.36667,2.4},
		Body = { pos = {0,0,0,0,0.0003,0,0,0.00121,0,0,0.00268,0,0,0.00468,0,0,0.00714,0,0,0.01,0,0,0.01316,0,0,0.01653,0,0,0.02,0,0,0.02347,0,0,0.02684,0,0,0.03,0,0,0.03286,0,0,0.03532,0,0,0.03732,0,0,0.03879,0,0,0.0397,0,0,0.04,0,0,0.0397,0,0,0.03879,0,0,0.03732,0,0,0.03532,0,0,0.03286,0,0,0.03,0,0,0.02684,0,0,0.02347,0,0,0.02,0,0,0.01653,0,0,0.01316,0,0,0.01,0,0,0.00714,0,0,0.00468,0,0,0.00268,0,0,0.00121,0,0,0.0003,0,0,0,0,0,0.0003,0,0,0.00121,0,0,0.00268,0,0,0.00468,0,0,0.00714,0,0,0.01,0,0,0.01316,0,0,0.01653,0,0,0.02,0,0,0.02347,0,0,0.02684,0,0,0.03,0,0,0.03286,0,0,0.03532,0,0,0.03732,0,0,0.03879,0,0,0.0397,0,0,0.04,0,0,0.0397,0,0,0.03879,0,0,0.03732,0,0,0.03532,0,0,0.03286,0,0,0.03,0,0,0.02684,0,0,0.02347,0,0,0.02,0,0,0.01653,0,0,0.01316,0,0,0.01,0,0,0.00714,0,0,0.00468,0,0,0.00268,0,0,0.00121,0,0,0.0003,0,0,0,0},
			quat = {0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1} },
		Head = { pos = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
			quat = {0,0,0,1,0,0.01521,0,0.99988,0,0.0303,0,0.99954,0,0.04516,0,0.99898,0,0.05966,0,0.99822,0,0.07369,0,0.99728,0,0.08716,0,0.99619,0,0.09994,0,0.99499,0,0.11195,0,0.99371,0,0.1231,0,0.99239,0,0.1333,0,0.99108,0,0.14248,0,0.9898,0,0.15058,0,0.9886,0,0.15752,0,0.98752,0,0.16327,0,0.98658,0,0.16779,0,0.98582,0,0.17104,0,0.98526,0,0.17299,0,0.98492,0,0.17365,0,0.98481,0,0.17299,0,0.98492,0,0.17104,0,0.98526,0,0.16779,0,0.98582,0,0.16327,0,0.98658,0,0.15752,0,0.98752,0,0.15058,0,0.9886,0,0.14248,0,0.9898,0,0.1333,0,0.99108,0,0.1231,0,0.99239,0,0.11195,0,0.99371,0,0.09994,0,0.99499,0,0.08716,0,0.99619,0,0.07369,0,0.99728,0,0.05966,0,0.99822,0,0.04516,0,0.99898,0,0.0303,0,0.99954,0,0.01521,0,0.99988,0,0,0,1,0,-0.01521,0,0.99988,0,-0.0303,0,0.99954,0,-0.04516,0,0.99898,0,-0.05966,0,0.99822,0,-0.07369,0,0.99728,0,-0.08716,0,0.99619,0,-0.09994,0,0.99499,0,-0.11195,0,0.99371,0,-0.1231,0,0.99239,0,-0.1333,0,0.99108,0,-0.14248,0,0.9898,0,-0.15058,0,0.9886,0,-0.15752,0,0.98752,0,-0.16327,0,0.98658,0,-0.16779,0,0.98582,0,-0.17104,0,0.98526,0,-0.17299,0,0.98492,0,-0.17365,0,0.98481,0,-0.17299,0,0.98492,0,-0.17104,0,0.98526,0,-0.16779,0,0.98582,0,-0.16327,0,0.98658,0,-0.15752,0,0.98752,0,-0.15058,0,0.9886,0,-0.14248,0,0.9898,0,-0.1333,0,0.99108,0,-0.1231,0,0.99239,0,-0.11195,0,0.99371,0,-0.09994,0,0.99499,0,-0.08716,0,0.99619,0,-0.07369,0,0.99728,0,-0.05966,0,0.99822,0,-0.04516,0,0.99898,0,-0.0303,0,0.99954,0,-0.01521,0,0.99988,0,0,0,1} },
		FlipperLeft = { pos = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
			quat = {0,0,0,1,0,0,-0.01212,0.99993,0,0,-0.02388,0.99971,0,0,-0.0349,0.99939,0,0,-0.04486,0.99899,0,0,-0.05345,0.99857,0,0,-0.06042,0.99817,0,0,-0.06556,0.99785,0,0,-0.0687,0.99764,0,0,-0.06976,0.99756,0,0,-0.0687,0.99764,0,0,-0.06556,0.99785,0,0,-0.06042,0.99817,0,0,-0.05345,0.99857,0,0,-0.04486,0.99899,0,0,-0.0349,0.99939,0,0,-0.02388,0.99971,0,0,-0.01212,0.99993,0,0,0,1,0,0,0.01212,0.99993,0,0,0.02388,0.99971,0,0,0.0349,0.99939,0,0,0.04486,0.99899,0,0,0.05345,0.99857,0,0,0.06042,0.99817,0,0,0.06556,0.99785,0,0,0.0687,0.99764,0,0,0.06976,0.99756,0,0,0.0687,0.99764,0,0,0.06556,0.99785,0,0,0.06042,0.99817,0,0,0.05345,0.99857,0,0,0.04486,0.99899,0,0,0.0349,0.99939,0,0,0.02388,0.99971,0,0,0.01212,0.99993,0,0,0,1,0,0,-0.01212,0.99993,0,0,-0.02388,0.99971,0,0,-0.0349,0.99939,0,0,-0.04486,0.99899,0,0,-0.05345,0.99857,0,0,-0.06042,0.99817,0,0,-0.06556,0.99785,0,0,-0.0687,0.99764,0,0,-0.06976,0.99756,0,0,-0.0687,0.99764,0,0,-0.06556,0.99785,0,0,-0.06042,0.99817,0,0,-0.05345,0.99857,0,0,-0.04486,0.99899,0,0,-0.0349,0.99939,0,0,-0.02388,0.99971,0,0,-0.01212,0.99993,0,0,0,1,0,0,0.01212,0.99993,0,0,0.02388,0.99971,0,0,0.0349,0.99939,0,0,0.04486,0.99899,0,0,0.05345,0.99857,0,0,0.06042,0.99817,0,0,0.06556,0.99785,0,0,0.0687,0.99764,0,0,0.06976,0.99756,0,0,0.0687,0.99764,0,0,0.06556,0.99785,0,0,0.06042,0.99817,0,0,0.05345,0.99857,0,0,0.04486,0.99899,0,0,0.0349,0.99939,0,0,0.02388,0.99971,0,0,0.01212,0.99993,0,0,0,1} },
		FlipperRight = { pos = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
			quat = {0,0,0,1,0,0,0.01212,0.99993,0,0,0.02388,0.99971,0,0,0.0349,0.99939,0,0,0.04486,0.99899,0,0,0.05345,0.99857,0,0,0.06042,0.99817,0,0,0.06556,0.99785,0,0,0.0687,0.99764,0,0,0.06976,0.99756,0,0,0.0687,0.99764,0,0,0.06556,0.99785,0,0,0.06042,0.99817,0,0,0.05345,0.99857,0,0,0.04486,0.99899,0,0,0.0349,0.99939,0,0,0.02388,0.99971,0,0,0.01212,0.99993,0,0,0,1,0,0,-0.01212,0.99993,0,0,-0.02388,0.99971,0,0,-0.0349,0.99939,0,0,-0.04486,0.99899,0,0,-0.05345,0.99857,0,0,-0.06042,0.99817,0,0,-0.06556,0.99785,0,0,-0.0687,0.99764,0,0,-0.06976,0.99756,0,0,-0.0687,0.99764,0,0,-0.06556,0.99785,0,0,-0.06042,0.99817,0,0,-0.05345,0.99857,0,0,-0.04486,0.99899,0,0,-0.0349,0.99939,0,0,-0.02388,0.99971,0,0,-0.01212,0.99993,0,0,0,1,0,0,0.01212,0.99993,0,0,0.02388,0.99971,0,0,0.0349,0.99939,0,0,0.04486,0.99899,0,0,0.05345,0.99857,0,0,0.06042,0.99817,0,0,0.06556,0.99785,0,0,0.0687,0.99764,0,0,0.06976,0.99756,0,0,0.0687,0.99764,0,0,0.06556,0.99785,0,0,0.06042,0.99817,0,0,0.05345,0.99857,0,0,0.04486,0.99899,0,0,0.0349,0.99939,0,0,0.02388,0.99971,0,0,0.01212,0.99993,0,0,0,1,0,0,-0.01212,0.99993,0,0,-0.02388,0.99971,0,0,-0.0349,0.99939,0,0,-0.04486,0.99899,0,0,-0.05345,0.99857,0,0,-0.06042,0.99817,0,0,-0.06556,0.99785,0,0,-0.0687,0.99764,0,0,-0.06976,0.99756,0,0,-0.0687,0.99764,0,0,-0.06556,0.99785,0,0,-0.06042,0.99817,0,0,-0.05345,0.99857,0,0,-0.04486,0.99899,0,0,-0.0349,0.99939,0,0,-0.02388,0.99971,0,0,-0.01212,0.99993,0,0,0,1} },
		FootLeft = { pos = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
			quat = {0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1} },
		FootRight = { pos = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
			quat = {0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1} },
	},
	Walk = {
		priority = "Movement", length = 0.8,
		times = {0,0.03333,0.06667,0.1,0.13333,0.16667,0.2,0.23333,0.26667,0.3,0.33333,0.36667,0.4,0.43333,0.46667,0.5,0.53333,0.56667,0.6,0.63333,0.66667,0.7,0.73333,0.76667,0.8},
		Body = { pos = {0,0,0,0,0.00402,0,0,0.015,0,0,0.03,0,0,0.045,0,0,0.05598,0,0,0.06,0,0,0.05598,0,0,0.045,0,0,0.03,0,0,0.015,0,0,0.00402,0,0,0,0,0,0.00402,0,0,0.015,0,0,0.03,0,0,0.045,0,0,0.05598,0,0,0.06,0,0,0.05598,0,0,0.045,0,0,0.03,0,0,0.015,0,0,0.00402,0,0,0,0},
			quat = {0,0,0,1,0,0,-0.02258,0.99974,0,0,-0.04362,0.99905,0,0,-0.06167,0.9981,0,0,-0.0755,0.99715,0,0,-0.08419,0.99645,0,0,-0.08716,0.99619,0,0,-0.08419,0.99645,0,0,-0.0755,0.99715,0,0,-0.06167,0.9981,0,0,-0.04362,0.99905,0,0,-0.02258,0.99974,0,0,0,1,0,0,0.02258,0.99974,0,0,0.04362,0.99905,0,0,0.06167,0.9981,0,0,0.0755,0.99715,0,0,0.08419,0.99645,0,0,0.08716,0.99619,0,0,0.08419,0.99645,0,0,0.0755,0.99715,0,0,0.06167,0.9981,0,0,0.04362,0.99905,0,0,0.02258,0.99974,0,0,0,1} },
		Head = { pos = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
			quat = {0,0,0,1,0,0,0.01129,0.99994,0,0,0.02181,0.99976,0,0,0.03085,0.99952,0,0,0.03778,0.99929,0,0,0.04213,0.99911,0,0,0.04362,0.99905,0,0,0.04213,0.99911,0,0,0.03778,0.99929,0,0,0.03085,0.99952,0,0,0.02181,0.99976,0,0,0.01129,0.99994,0,0,0,1,0,0,-0.01129,0.99994,0,0,-0.02181,0.99976,0,0,-0.03085,0.99952,0,0,-0.03778,0.99929,0,0,-0.04213,0.99911,0,0,-0.04362,0.99905,0,0,-0.04213,0.99911,0,0,-0.03778,0.99929,0,0,-0.03085,0.99952,0,0,-0.02181,0.99976,0,0,-0.01129,0.99994,0,0,0,1} },
		FlipperLeft = { pos = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
			quat = {0,0,0,1,0,0,-0.00877,0.99996,0,0,-0.03272,0.99946,0,0,-0.0654,0.99786,0,0,-0.09802,0.99518,0,0,-0.12183,0.99255,0,0,-0.13053,0.99144,0,0,-0.12183,0.99255,0,0,-0.09802,0.99518,0,0,-0.0654,0.99786,0,0,-0.03272,0.99946,0,0,-0.00877,0.99996,0,0,0,1,0,0,-0.00877,0.99996,0,0,-0.03272,0.99946,0,0,-0.0654,0.99786,0,0,-0.09802,0.99518,0,0,-0.12183,0.99255,0,0,-0.13053,0.99144,0,0,-0.12183,0.99255,0,0,-0.09802,0.99518,0,0,-0.0654,0.99786,0,0,-0.03272,0.99946,0,0,-0.00877,0.99996,0,0,0,1} },
		FlipperRight = { pos = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
			quat = {0,0,0,1,0,0,0.00877,0.99996,0,0,0.03272,0.99946,0,0,0.0654,0.99786,0,0,0.09802,0.99518,0,0,0.12183,0.99255,0,0,0.13053,0.99144,0,0,0.12183,0.99255,0,0,0.09802,0.99518,0,0,0.0654,0.99786,0,0,0.03272,0.99946,0,0,0.00877,0.99996,0,0,0,1,0,0,0.00877,0.99996,0,0,0.03272,0.99946,0,0,0.0654,0.99786,0,0,0.09802,0.99518,0,0,0.12183,0.99255,0,0,0.13053,0.99144,0,0,0.12183,0.99255,0,0,0.09802,0.99518,0,0,0.0654,0.99786,0,0,0.03272,0.99946,0,0,0.00877,0.99996,0,0,0,1} },
		FootLeft = { pos = {0,0,0,0,0.00804,-0.01005,0,0.03,-0.0375,0,0.06,-0.075,0,0.09,-0.1125,0,0.11196,-0.13995,0,0.12,-0.15,0,0.11196,-0.13995,0,0.09,-0.1125,0,0.06,-0.075,0,0.03,-0.0375,0,0.00804,-0.01005,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
			quat = {0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1} },
		FootRight = { pos = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0.00804,-0.01005,0,0.03,-0.0375,0,0.06,-0.075,0,0.09,-0.1125,0,0.11196,-0.13995,0,0.12,-0.15,0,0.11196,-0.13995,0,0.09,-0.1125,0,0.06,-0.075,0,0.03,-0.0375,0,0.00804,-0.01005,0,0,0},
			quat = {0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1} },
	},
}

local out = {}
local function note(s) table.insert(out, s) end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function V(t) return Vector3.new(t[1], t[2], t[3]) end

if game.PlaceId == DEV_PLACE_ID then
	note("[OBJ-011] ARRET : c'est le DEV, ce script se lance dans le LAB seulement. Rien n'a ete touche.")
	return fin()
end
if game.PlaceId ~= LAB_PLACE_ID then
	note(("[OBJ-011] ARRET : PlaceId %d, attendu le LAB (%d). Rien n'a ete touche."):format(game.PlaceId, LAB_PLACE_ID))
	return fin()
end

-- ------------------------------------------------------------------ 1. controle de l'import (sur une copie ; l'import n'est jamais modifie)
local imp = workspace:FindFirstChild(IMPORT_NAME)
if not imp then
	note(("[OBJ-011] ARRET : %s introuvable dans Workspace. Importer d'abord NPC_Penguin_Import.fbx (Importateur 3D). Rien n'a ete touche."):format(IMPORT_NAME))
	return fin()
end
local work = imp:Clone()
work.Name = "NPC_Penguin_Work"
work.Parent = workspace
local function abort(msg)
	work:Destroy()
	note("[OBJ-011] ARRET : " .. msg .. " Rien n'a ete construit.")
	return fin()
end

local function collect()
	local src = {}
	for _, pc in PIECES do
		local found = {}
		for _, d in work:GetDescendants() do
			if d:IsA("MeshPart") and d.Name == pc.name then table.insert(found, d) end
		end
		if #found ~= 1 then return nil, ("%d MeshPart nommee %s (attendu 1)"):format(#found, pc.name) end
		src[pc.name] = found[1]
	end
	return src
end
local src, err = collect()
if not src then return abort(err .. ".") end
for _, d in work:GetDescendants() do
	if d.Name == "Root" and d:IsA("BasePart") then return abort("une piece s'appelle Root.") end
end

-- echelle : somme des trois dimensions de chaque piece, importee contre JSON (insensible a l'orientation)
local function sizeRatio()
	local a, b = 0, 0
	for _, pc in PIECES do
		local s = src[pc.name].Size
		a += s.X + s.Y + s.Z
		b += pc.size[1] + pc.size[2] + pc.size[3]
	end
	return a / b
end
local ratio = sizeRatio()
note(("import : rapport de taille %.4f (1 attendu)"):format(ratio))
local scaled = "aucune"
if math.abs(ratio - 1) > 0.02 then
	local k
	if ratio > 0.001 and ratio < 1000 then k = 1 / ratio end -- x100 ou x0,01 (Importateur 3D), x28 ou x0,28 (Open Cloud) : facteur uniforme
	if not k or not work:IsA("Model") then return abort(("rapport de taille %.4f inattendu."):format(ratio)) end
	work:ScaleTo(work:GetScale() * k)
	task.wait(0.1)
	src, err = collect()
	if not src then return abort(err .. " apres ScaleTo.") end
	scaled = ("ScaleTo(%s) sur la copie ; nouveau rapport %.4f"):format(tostring(k), sizeRatio())
	if math.abs(sizeRatio() - 1) > 0.02 then return abort("l'echelle reste fausse apres ScaleTo.") end
end
note("   correction d'echelle : " .. scaled)

-- orientation et origine : parmi les 24 rotations, celle qui ramene les centres importes sur les centres du JSON
local function rotations()
	local axes = { Vector3.xAxis, -Vector3.xAxis, Vector3.yAxis, -Vector3.yAxis, Vector3.zAxis, -Vector3.zAxis }
	local list = {}
	for _, vx in axes do
		for _, vy in axes do
			if math.abs(vx:Dot(vy)) < 0.5 then
				table.insert(list, CFrame.fromMatrix(Vector3.zero, vx, vy, vx:Cross(vy)))
			end
		end
	end
	return list
end
local best
for _, Rm in rotations() do
	local ds, sum = {}, Vector3.zero
	for _, pc in PIECES do
		local d = V(pc.center) - (Rm * src[pc.name].Position)
		ds[pc.name] = d
		sum += d
	end
	local mean = sum / #PIECES
	local e = 0
	for _, d in ds do e = math.max(e, (d - mean).Magnitude) end
	if not best or e < best.err then best = { err = e, Rm = Rm, t = mean } end
end
local function isIdentity(cf: CFrame, tol: number): boolean
	return cf.RightVector:Dot(Vector3.xAxis) > 1 - tol and cf.UpVector:Dot(Vector3.yAxis) > 1 - tol and cf.LookVector:Dot(-Vector3.zAxis) > 1 - tol
end
note(("   orientation : meilleure rotation d'ecart %.4f stud ; %s ; origine du modele importe a %s"):format(
	best.err, isIdentity(best.Rm, 1e-4) and "identite (pas de redressement)" or ("REDRESSEMENT, UpVector -> " .. tostring(best.Rm.UpVector) .. ", RightVector -> " .. tostring(best.Rm.RightVector)),
	tostring(best.t)))
if best.err > TOL then return abort(("les centres des pieces ne correspondent a aucune rotation (ecart %.3f stud > %.2f)."):format(best.err, TOL)) end
for _, pc in PIECES do
	local p = src[pc.name]
	p.CFrame = CFrame.new(best.t) * best.Rm * p.CFrame
end
local maxPos, maxSize = 0, 0
for _, pc in PIECES do
	local p = src[pc.name]
	if not isIdentity(p.CFrame, 1e-4) then
		return abort(("%s : rotation non identite apres redressement (UpVector %s, RightVector %s)."):format(pc.name, tostring(p.CFrame.UpVector), tostring(p.CFrame.RightVector)))
	end
	maxPos = math.max(maxPos, (p.Position - V(pc.center)).Magnitude)
	maxSize = math.max(maxSize, (p.Size - V(pc.size)).Magnitude)
end
note(("   apres redressement : ecart max de centre %.4f stud, de taille %.4f stud (tolerance %.2f)"):format(maxPos, maxSize, TOL))
if maxPos > TOL or maxSize > TOL then return abort("les pieces ne retombent pas sur les boites du JSON.") end

-- ------------------------------------------------------------------ 2. sauvegarde, dossier, remplacement du seul NPC_Penguin
CS:SetWaypoint("OBJ-011 pingouin debut")
local mb = SS:FindFirstChild("MapBackups")
if not mb then
	mb = Instance.new("Folder")
	mb.Name = "MapBackups"
	mb.Parent = SS
end
local folder = workspace:FindFirstChild(FOLDER_NAME)
if folder then
	local bname = ("%s_PNJ_NOEL"):format(DATE)
	local nm, k = bname, 1
	while mb:FindFirstChild(nm) do k += 1; nm = bname .. "_" .. k end
	local bk = folder:Clone()
	bk.Name = nm
	bk.Parent = mb
	note(("sauvegarde de l'ancien dossier : ServerStorage/MapBackups/%s (%d descendants)."):format(nm, #bk:GetDescendants()))
	local old = folder:FindFirstChild(MODEL_NAME)
	if old then old:Destroy(); note("   ancien NPC_Penguin remplace.") end
else
	folder = Instance.new("Folder")
	folder.Name = FOLDER_NAME
	folder.Parent = workspace
	note("dossier " .. FOLDER_NAME .. " cree (il n'existait pas).")
end
if not folder:FindFirstChild("Sol_Apercu") then
	local fl = Instance.new("Part")
	fl.Name = "Sol_Apercu"
	fl.Anchored = true
	fl.Size = Vector3.new(40, 1, 24)
	fl.CFrame = CFrame.new(ORIGIN.X + 3, ORIGIN.Y - 0.5, ORIGIN.Z)
	fl.Color = Color3.fromHex("C9CDD3")
	fl.Material = Enum.Material.SmoothPlastic
	fl.CanCollide, fl.CanTouch, fl.CanQuery = false, false, false
	fl.Parent = folder
	note("   Sol_Apercu cree.")
end

-- ------------------------------------------------------------------ 3. montage
local model = Instance.new("Model")
model.Name = MODEL_NAME
local parts = {}
for _, pc in PIECES do
	local p = src[pc.name]:Clone()
	for _, d in p:GetChildren() do
		if d:IsA("SurfaceAppearance") or d:IsA("Decal") or d:IsA("Texture") or d:IsA("LuaSourceContainer") or d:IsA("Highlight")
			or d:IsA("Attachment") or d:IsA("Weld") or d:IsA("WeldConstraint") or d:IsA("Motor6D") then
			d:Destroy()
		end
	end
	p.Name = pc.name
	p.CFrame = CFrame.new(PLACE + V(pc.center))   -- rotation identite verifiee ci-dessus ; position exacte du JSON
	p.Anchored = false
	p.Massless = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = true
	p.Color = Color3.fromHex(pc.hex)
	p.Material = Enum.Material.SmoothPlastic
	p.TextureID = ""
	p.CollisionFidelity = Enum.CollisionFidelity.Box
	p.Parent = model
	parts[pc.name] = p
end
local hrp = Instance.new("Part")
hrp.Name = "HumanoidRootPart"
hrp.Size = HRP_SIZE
hrp.CFrame = CFrame.new(PLACE + HRP_CENTER)
hrp.Transparency = 1
hrp.Anchored = false
hrp.CanCollide = true
hrp.Massless = false
hrp.TopSurface, hrp.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
hrp.Parent = model
parts.HumanoidRootPart = hrp
model.PrimaryPart = hrp

local hum = Instance.new("Humanoid")
hum.RigType = Enum.HumanoidRigType.R15
hum.AutomaticScalingEnabled = false
hum.RequiresNeck = false
hum.BreakJointsOnDeath = false
hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
hum.HipHeight = HIP_HEIGHT
hum.Parent = model
local animator = Instance.new("Animator")
animator.Parent = hum

model.Parent = folder   -- dans le monde avant les soudures (elles retiennent la position relative a ce moment)

local motors = {}
for _, g in GROUP_ORDER do
	local info = GROUPS[g]
	local part0, part1 = parts[info.parent], parts[g]
	local pivot = CFrame.new(PLACE + V(info.pivot))
	local m = Instance.new("Motor6D")
	m.Name = info.joint
	m.Part0, m.Part1 = part0, part1
	m.C0 = part0.CFrame:ToObjectSpace(pivot)
	m.C1 = part1.CFrame:ToObjectSpace(pivot)
	m.Parent = part1
	motors[g] = m
end
local welds = 0
for _, pc in PIECES do
	if not pc.master then
		local w = Instance.new("WeldConstraint")
		w.Name = "Soudure_" .. pc.group
		w.Part0 = parts[pc.group]
		w.Part1 = parts[pc.name]
		w.Parent = parts[pc.name]
		welds += 1
	end
end

local wh = Instance.new("Attachment")
wh.Name = "WitnessHead"
wh.CFrame = CFrame.new(parts.Head.CFrame:PointToObjectSpace(PLACE + WITNESS_HEAD_WORLD))
wh.Parent = parts.Head
local fp = Instance.new("Attachment")
fp.Name = "FlashPoint"
fp.CFrame = CFrame.new(parts.FlipperRight.CFrame:PointToObjectSpace(PLACE + FLASH_POINT_WORLD))
fp.Parent = parts.FlipperRight

local af = Instance.new("Folder")
af.Name = "Animations"
for _, an in { "Idle", "Walk" } do
	local a = Instance.new("Animation")
	a.Name = an
	a.AnimationId = ""   -- a remplir avec l'ID publie (publier_animations_pingouin.ps1), puis registre de la liaison
	a.Parent = af
end
af.Parent = model

-- HipHeight relu sur la geometrie : bas de la racine moins le point le plus bas des pieds
local function corners(p: BasePart): { Vector3 }
	local h, c = p.Size / 2, {}
	for _, sx in { -1, 1 } do for _, sy in { -1, 1 } do for _, sz in { -1, 1 } do
		table.insert(c, p.CFrame:PointToWorldSpace(Vector3.new(h.X * sx, h.Y * sy, h.Z * sz)))
	end end end
	return c
end
local function extents(list)
	local lo, hi = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, p in list do
		for _, c in corners(p) do
			lo = Vector3.new(math.min(lo.X, c.X), math.min(lo.Y, c.Y), math.min(lo.Z, c.Z))
			hi = Vector3.new(math.max(hi.X, c.X), math.max(hi.Y, c.Y), math.max(hi.Z, c.Z))
		end
	end
	return lo, hi
end
local feetLo = extents({ parts.FootLeft, parts.FootRight })
local hipReal = (hrp.Position.Y - hrp.Size.Y / 2) - feetLo.Y
if math.abs(hipReal - hum.HipHeight) > 0.005 then hum.HipHeight = hipReal end

-- ------------------------------------------------------------------ 4. KeyframeSequence + test par StepAnimations
local function cfAt(data, g, i)
	local d = data[g]
	local a, b = (i - 1) * 3, (i - 1) * 4
	return CFrame.new(d.pos[a + 1], d.pos[a + 2], d.pos[a + 3], d.quat[b + 1], d.quat[b + 2], d.quat[b + 3], d.quat[b + 4])
end
local function buildKS(name, data)
	local ks = Instance.new("KeyframeSequence")
	ks.Name = name
	ks.Loop = true
	ks.Priority = Enum.AnimationPriority[data.priority]
	ks.AuthoredHipHeight = HIP_HEIGHT
	local function mk(nm, cf, parent)
		local p = Instance.new("Pose")
		p.Name = nm
		p.CFrame = cf
		p.Weight = 1
		p.EasingStyle = Enum.PoseEasingStyle.Linear
		p.EasingDirection = Enum.PoseEasingDirection.In
		p.Parent = parent
		return p
	end
	for i, t in data.times do
		local kf = Instance.new("Keyframe")
		kf.Name = "Keyframe"
		kf.Time = t
		local root = mk("HumanoidRootPart", CFrame.new(), kf)
		local made = { HumanoidRootPart = root }
		for _, g in GROUP_ORDER do
			made[g] = mk(g, cfAt(data, g, i), made[GROUPS[g].parent])
		end
		kf.Parent = ks
	end
	return ks
end

local saves = SS:FindFirstChild("RBX_ANIMSAVES")
if not saves then
	saves = Instance.new("Folder")
	saves.Name = "_PROTO_PNJ_NOEL_ANIMS"
	saves.Parent = SS
	note("ServerStorage/RBX_ANIMSAVES introuvable : KeyframeSequence rangees dans ServerStorage/_PROTO_PNJ_NOEL_ANIMS.")
end
local restCF = {}
for n, p in parts do restCF[n] = p.CFrame end
local testLines = {}
local function angleBetween(a: CFrame, b: CFrame): number
	local _, ang = (a:Inverse() * b):ToAxisAngle()
	return math.deg(math.abs(ang))
end
local function resetRig()
	for _, g in GROUP_ORDER do motors[g].Transform = CFrame.new() end
	model:PivotTo(CFrame.new(PLACE + HRP_CENTER))
end
for _, an in { "Idle", "Walk" } do
	local data = ANIMS[an]
	local old = saves:FindFirstChild("NPC_Penguin_" .. an)
	if old then old:Destroy() end
	local ks = buildKS(an, data)
	ks.Name = "NPC_Penguin_" .. an
	ks.Parent = saves
	local ok, e = pcall(function()
		local id = KSP:RegisterKeyframeSequence(ks)
		local a = Instance.new("Animation")
		a.AnimationId = id
		local track = animator:LoadAnimation(a)
		track.Looped = true
		track:Play(0, 1, 1)
		track:AdjustSpeed(0) -- vitesse 0 au Play : StepAnimations n'appliquerait aucune pose (constate dans le LAB le 08/12)
		local n = #data.times
		local worstT, worstR, worstWeld = 0, 0, 0
		for _, i in { 2, math.floor(n / 4) + 1, math.floor(n / 2) + 1, math.floor(3 * n / 4) + 1, n - 1 } do
			track.TimePosition = data.times[i]
			animator:StepAnimations(1 / 60)
			for _, g in GROUP_ORDER do
				local exp, got = cfAt(data, g, i), motors[g].Transform
				worstT = math.max(worstT, (exp.Position - got.Position).Magnitude)
				worstR = math.max(worstR, angleBetween(exp, got))
			end
			-- les pieces soudees suivent leur maitresse : decalage relatif inchange
			for _, pc in PIECES do
				if not pc.master then
					local m, p = parts[pc.group], parts[pc.name]
					local rel = m.CFrame:ToObjectSpace(p.CFrame)
					local rel0 = restCF[pc.group]:ToObjectSpace(restCF[pc.name])
					worstWeld = math.max(worstWeld, (rel.Position - rel0.Position).Magnitude, angleBetween(rel, rel0) * 0.01)
				end
			end
		end
		track:Stop(0)
		animator:StepAnimations(1 / 60)
		track:Destroy()
		a:Destroy()
		table.insert(testLines, ("   %s : Transform lus = poses attendues a %.5f stud et %.4f deg pres (5 images) ; soudures : ecart relatif max %.5f stud"):format(an, worstT, worstR, worstWeld))
		if worstT > 0.01 or worstR > 0.5 then table.insert(testLines, "   ECART : les Transform lus different des poses attendues, voir l'animation " .. an) end
		if worstWeld > 0.01 then table.insert(testLines, "   ECART : une piece soudee ne suit pas sa maitresse.") end
	end)
	if not ok then table.insert(testLines, ("   %s : test impossible par StepAnimations (%s) ; la KeyframeSequence est quand meme rangee."):format(an, tostring(e))) end
	resetRig()
end
local restErr = 0
for n, p in parts do restErr = math.max(restErr, (p.Position - restCF[n].Position).Magnitude) end

-- ------------------------------------------------------------------ 5. mesures
local visible = {}
for _, pc in PIECES do table.insert(visible, parts[pc.name]) end
local lo, hi = extents(visible)
local size = hi - lo
local nScripts, nTags, nHighlights, nUnjoined = 0, 0, 0, 0
for _, d in model:GetDescendants() do
	if d:IsA("LuaSourceContainer") then nScripts += 1 end
	if d:IsA("Highlight") then nHighlights += 1 end
	if #CollectionService:GetTags(d) > 0 then nTags += 1 end
end
for _, pc in PIECES do
	local joined = false
	for _, d in parts[pc.name]:GetChildren() do
		if (d:IsA("Motor6D") and d.Part1 == parts[pc.name]) or (d:IsA("WeldConstraint") and d.Part1 == parts[pc.name]) then joined = true end
	end
	if not joined then nUnjoined += 1 end
end
local tris = 0
for _, pc in PIECES do tris += pc.tris end
local beak, body = parts.Head_Beak, parts.Body
local allUp = true
for _, p in parts do if not isIdentity(p.CFrame, 1e-3) then allUp = false end end
note(("[OBJ-011] NPC_Penguin pose dans Workspace/%s (sol a y %.1f, a X %.1f)."):format(FOLDER_NAME, ORIGIN.Y, PLACE.X))
note(("taille : %.3f x %.3f x %.3f studs (attendu %.3f x %.3f x %.3f) ; %d MeshParts, %d triangles (somme du JSON)"):format(
	size.X, size.Y, size.Z, EXPECTED_BOX.X, EXPECTED_BOX.Y, EXPECTED_BOX.Z, #PIECES, tris))
note(("pieds : point le plus bas %.4f pour un sol a %.4f (ecart %.4f) ; HipHeight %.3f (bas de la racine %.3f au-dessus du sol)"):format(
	lo.Y, ORIGIN.Y, lo.Y - ORIGIN.Y, hum.HipHeight, (hrp.Position.Y - hrp.Size.Y / 2) - ORIGIN.Y))
note(("face : LookVector de la racine %s (attendu 0, 0, -1) ; bec a Z %.3f contre corps a Z %.3f -> %s ; UpVector de la racine %s ; toutes les pieces droites : %s"):format(
	tostring(hrp.CFrame.LookVector), beak.Position.Z, body.Position.Z, beak.Position.Z < body.Position.Z and "face vers -Z" or "FACE VERS +Z : ECART", tostring(hrp.CFrame.UpVector), tostring(allUp)))
note(("rig : 6 Motor6D, %d WeldConstraint, pieces sans liaison %d ; racine non ancree = %s, seule piece qui collisionne = %s ; %d script, %d Highlight, %d tag"):format(
	welds, nUnjoined, tostring(not hrp.Anchored), tostring(parts.Body.CanCollide == false and hrp.CanCollide), nScripts, nHighlights, nTags))
note("animations : KeyframeSequence NPC_Penguin_Idle et NPC_Penguin_Walk dans " .. saves:GetFullName() .. " ; Animation Idle et Walk dans NPC_Penguin/Animations (ID vide)")
for _, l in testLines do note(l) end
note(("retour au repos : ecart max des pieces %.5f stud"):format(restErr))
if math.abs(size.X - EXPECTED_BOX.X) > 0.05 or math.abs(size.Y - EXPECTED_BOX.Y) > 0.05 or math.abs(size.Z - EXPECTED_BOX.Z) > 0.05 then note("ECART : la taille sort de 0,05 stud autour de l'attendu.") end
if math.abs(lo.Y - ORIGIN.Y) > 0.01 then note("ECART : les pieds ne sont pas au sol.") end
if nScripts + nHighlights + nTags + nUnjoined > 0 then note("ECART : script, Highlight, tag ou piece sans liaison dans le modele.") end
if restErr > 0.01 then note("ECART : le rig ne revient pas exactement au repos apres les tests.") end
work:Destroy()
CS:SetWaypoint("OBJ-011 pingouin fin")
note("[OBJ-011] fait. save_place, captures (face, profil, dos, trois-quarts ; a cote du lutin et d'Echelle_R15), controle d'Idle et de Walk par Animator:StepAnimations, puis la ligne du journal de Studio. NPC_Penguin_Import reste dans Workspace : a supprimer apres controle.")
return fin()
