-- Steal a Shop, chef 3D (10/12) : un vigile à thème par zone (Guard_Z1 à Guard_Z6), pour Clément.
-- Clément : « créer des vigiles pour chaque zone. Dans la ville de Noël, il y aura bien sûr le Père Noël qui sera le vigile.
-- Et préhistoire, ce sera un homme de Cro-Magnon avec une grosse massue. » Z6 = Grèce antique (choix de Clément, 10/12).
--   Z1 marché : boucher (toque, tablier taché, hachoir, jambon) · Z2 port pirate : capitaine pirate (tricorne, cache-œil, sabre)
--   Z3 Noël : Père Noël (lanterne) · Z4 préhistoire : Cro-Magnon (massue, torche) · Z5 Espace : astronaute (visière dorée)
--   (remix du 10/12 au niveau de détail des anciens Guard_Z : barbe en volume, peau de bête en biais, perroquet, hachoir…)
--   Z6 Grèce antique : hoplite spartiate (casque à crête, cape, bouclier rond, lance dans le dos, torche de bronze)
--
-- À lancer dans Studio en Edit (barre de commande ou MCP), place DEV ou LAB, jamais TEST ni PROD. Rejouable.
-- Part des modèles existants ReplicatedStorage/Assets/Guards/Guard_Z1 à Z6 (rig R15, Humanoid, Animator, dossier
-- Animations) : même rig, mêmes noms, mêmes animations. Seule l'apparence change :
--   - couleurs des pièces du corps ;
--   - les accessoires ACC_Z<n>_* d'avant sont retirés, les nouveaux posés (Accessory, pièces soudées, aucun script) ;
--   - main droite = lampe du vigile. Le code (Guard/Flashlight) visse une lampe dans la main droite et garde celle qu'il
--     trouve déjà dans le modèle (TOOL_Guard_Flashlight : Handle + Attachment HitPoint). Lanterne de Noël (Z3), torche
--     (Z4), lanterne de navire (Z2), torche de bronze (Z6) ; Z1 et Z5 gardent la lampe torche du jeu ;
--   - objet du thème dans la main gauche (massue Z4, sabre Z2) ou sur l'avant-bras gauche (bouclier Z6).
-- La taille du vigile en jeu reste celle du code (Guard/Scale) : rien n'est mis à l'échelle ici.
--
-- DRY_RUN = true : rien n'est changé dans Assets. Six copies d'aperçu côte à côte (Z1 à gauche, Z6 à droite) dans
--   Workspace/_PREVIEW_VIGILES_THEME (loin du décor, sur un plancher gris) pour la capture ; le contrôle des marges est
--   fait sur elles. Retirer le dossier après la capture.
-- DRY_RUN = false : sauvegarde des six modèles dans ServerStorage/MapBackups/Guards_avant_theme_<date> (gardée si elle
--   existe déjà), puis changement des modèles dans Assets/Guards. L'aperçu est retiré.
-- Contrôle (les deux modes) : chaque animation du dossier Animations est jouée image par image (30 i/s,
--   Animator:StepAnimations, en Edit, sans Play) ; distance des objets tenus (lampe, massue, sabre, bouclier) aux boîtes
--   de la tête, du buste, du bassin et des jambes. Marge voulue : 0,2 stud (règle anim-tool-body-clearance). Pour chaque
--   objet tenu, plusieurs tenues sont essayées (variants) : la première qui garde la marge est posée, sinon la meilleure,
--   signalée « ← À REVOIR ». Les animations ne sont jamais retouchées.
--
-- Lampe à thème (contrat TOOL_ : Handle = MeshPart + Attachment HitPoint) : le Handle est une copie du MeshPart de la
--   lampe du jeu (Assets/Guards/TOOL_Guard_Flashlight, sinon la lampe d'un Guard_Z ou d'une sauvegarde Guards_avant_*
--   qui n'est pas de ce script ; sinon, faute de lampe en MeshPart dans le jeu, le Handle MeshPart d'un outil de
--   Assets/Tools), rendu invisible (Transparency 1) et réduit à 0,2 stud ; la lanterne ou la torche sont des pièces de décor soudées sous lui ; HitPoint à la vitre
--   ou à la flamme. Sans MeshPart trouvé, le script s'arrête avant de changer quoi que ce soit.
--
-- Attention : tools/clement/guards_builder.luau reconstruit Guard_Z1 à Z6 depuis ses données. Le relancer efface ces
-- thèmes : relancer ce script après lui.

local DRY_RUN = true
local CHECK = true
-- ONLY_LAMPS = true : ne refait que la lampe à thème (Z2, Z3, Z4, Z6) des modèles déjà remixés ; accessoires, couleurs et
--   lampe du jeu (Z1, Z5) ne sont pas touchés. Sauvegarde à part : MapBackups/Guards_avant_lampes_<date>.
local ONLY_LAMPS = false
local DATE = "2026-12-10"
local PREVIEW_AT = Vector3.new(0, 900, 0)
local MARGIN = 0.2

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local out = {}
local function log(s)
	table.insert(out, s)
end

----------------------------------------------------------------------------------------------------------------------
-- Données (studs d'un R15 non agrandi ; le script multiplie par l'échelle du modèle). Repère : celui de la pièce du
-- corps (rel = "part") ou de l'attache (rel = "attach") ; avant = -Z, haut = +Y, droite du vigile = +X.
-- Formes : Block, Ball (sphère), Cyl (cylindre vertical : taille = hauteur, diamètre), Ell (ellipsoïde : SpecialMesh
-- Sphere dans une pièce), Neon = matière Neon.
----------------------------------------------------------------------------------------------------------------------
local function P(n, shape, sx, sy, sz, px, py, pz, color, extra)
	local p = { n = n, shape = shape, size = Vector3.new(sx, sy, sz), pos = Vector3.new(px, py, pz), color = color }
	if extra then
		for k, v in extra do
			p[k] = v
		end
	end
	return p
end
local function R(rx, ry, rz, more)
	local e = { rot = Vector3.new(rx, ry, rz) }
	if more then
		for k, v in more do
			e[k] = v
		end
	end
	return e
end

-- Pièces le long d'un axe (massue, torche) : t = distance depuis le poing le long de l'axe, size.X = longueur.
local function axial(n, shape, len, diam, t, color, extra)
	local p = P(n, shape, len, diam, diam, 0, 0, 0, color, extra)
	p.t = t
	return p
end

local WHITE = "F7F7F7"
local RED = "C4161C"

-- Variantes de tenue essayées par le contrôle (dans l'ordre : la première qui passe la marge est gardée, sinon la
-- meilleure). shift : décalage (studs non agrandis) de l'origine ou des pièces ; dir : nouvel axe ; k : taille.
local V = Vector3.new
local LANTERN_V = { {}, { shift = V(0.15, 0, -0.25) }, { shift = V(0.3, 0, -0.25) }, { shift = V(0.25, 0.1, -0.5) },
	{ shift = V(0.4, 0.1, -0.5) }, { shift = V(0.3, 0, -0.25), k = 0.8 }, { shift = V(0.45, 0.15, -0.5), k = 0.8 } }
local TORCH_V = { {}, { dir = V(0.3, 0.35, -0.89) }, { dir = V(0.45, 0.15, -0.88) }, { dir = V(0.6, 0.25, -0.76) },
	{ dir = V(0.25, -0.05, -0.97) }, { dir = V(0.55, -0.2, -0.81) }, { dir = V(0.45, 0.15, -0.88), k = 0.85 },
	{ dir = V(0.6, 0.25, -0.76), k = 0.8 }, { shift = V(0.12, 0.05, 0), dir = V(0.5, 0.3, -0.81) },
	{ shift = V(0.15, 0.1, -0.1), dir = V(0.6, 0.35, -0.72), k = 0.85 } }
local BLADE_V = { {}, { dir = V(-0.4, -0.4, -0.82) }, { dir = V(-0.35, -0.2, -0.91) }, { dir = V(-0.55, -0.3, -0.78) },
	{ dir = V(-0.3, -0.1, -0.95) }, { dir = V(-0.5, -0.2, -0.84), k = 0.85 },
	{ shift = V(-0.12, 0.05, 0), dir = V(-0.5, -0.25, -0.83) }, { shift = V(-0.15, 0.1, -0.1), dir = V(-0.6, -0.1, -0.79), k = 0.85 },
	{ shift = V(-0.18, 0.12, -0.1), dir = V(-0.45, 0.1, -0.89), k = 0.8 } }
local SHIELD_V = { {}, { shift = V(-0.12, 0.15, 0) }, { shift = V(-0.12, 0.3, 0), k = 0.88 },
	{ shift = V(-0.2, 0.35, 0), k = 0.8 }, { shift = V(-0.15, 0.45, 0.1), k = 0.75 }, { shift = V(-0.25, 0.5, 0.1), k = 0.7 },
	{ shift = V(-0.35, 0.5, 0), k = 0.7 }, { shift = V(-0.45, 0.4, 0), k = 0.8 }, { shift = V(-0.4, 0.6, 0.1), k = 0.65 },
	-- dernier recours : bouclier rangé dans le dos (entre la cape et la lance)
	{ alt = { part = "UpperTorso", attach = "BodyBackAttachment", type = "Back", parts = {
		P("Disc", "Cyl", 0.12, 2.0, 2.0, 0, -0.15, 0.72, "B07A2A", { rot = Vector3.new(0, 90, 0), flat = true, mat = "Metal" }),
		P("Inner", "Cyl", 0.14, 1.36, 1.36, 0, -0.15, 0.74, "A8201A", { rot = Vector3.new(0, 90, 0), flat = true }),
		P("LambdaA", "Block", 0.12, 0.78, 0.04, -0.14, -0.15, 0.82, "F2E6C8", { rot = Vector3.new(0, 0, -20) }),
		P("LambdaB", "Block", 0.12, 0.78, 0.04, 0.14, -0.15, 0.82, "F2E6C8", { rot = Vector3.new(0, 0, 20) }),
	} } } }

local THEMES = {
	Guard_Z3 = {
		label = "Père Noël",
		body = {
			Head = "F1C6A4", UpperTorso = RED, LowerTorso = RED,
			LeftUpperArm = RED, RightUpperArm = RED, LeftLowerArm = RED, RightLowerArm = RED,
			LeftHand = "F4F4F4", RightHand = "F4F4F4",
			LeftUpperLeg = RED, RightUpperLeg = RED, LeftLowerLeg = "1A1A1E", RightLowerLeg = "1A1A1E",
			LeftFoot = "141416", RightFoot = "141416",
		},
		accessories = {
			{ name = "ACC_Z3_Bonnet", part = "Head", attach = "HatAttachment", type = "Hat", parts = {
				P("Brim", "Cyl", 0.36, 1.42, 1.42, 0, 0.5, 0, WHITE, { mat = "Fabric" }),
				P("Cap", "Cyl", 0.5, 1.22, 1.22, 0, 0.9, 0.04, RED, { mat = "Fabric" }),
				P("Mid", "Cyl", 0.46, 0.92, 0.92, 0.14, 1.27, 0.1, RED, R(0, 0, -22, { mat = "Fabric" })),
				P("Tip", "Cyl", 0.44, 0.56, 0.56, 0.45, 1.52, 0.16, RED, R(0, 0, -55, { mat = "Fabric" })),
				P("Fold", "Cyl", 0.3, 0.36, 0.36, 0.72, 1.5, 0.2, RED, R(0, 0, -95, { mat = "Fabric" })),
				P("Pompom", "Ball", 0.52, 0.52, 0.52, 0.92, 1.42, 0.22, WHITE, { mat = "Fabric" }),
			} },
			{ name = "ACC_Z3_Barbe", part = "Head", attach = "FaceFrontAttachment", type = "Face", parts = {
				P("BeardTop", "Block", 1.24, 0.5, 0.36, 0, -0.36, -0.48, WHITE, { mat = "Fabric" }),
				P("CheekL", "Ell", 0.5, 0.75, 0.55, -0.48, -0.35, -0.38, WHITE, { mat = "Fabric" }),
				P("CheekR", "Ell", 0.5, 0.75, 0.55, 0.48, -0.35, -0.38, WHITE, { mat = "Fabric" }),
				P("BeardMid", "Ell", 1.36, 1.05, 0.75, 0, -0.8, -0.42, WHITE, { mat = "Fabric" }),
				P("BeardTip", "Ell", 0.95, 0.8, 0.6, 0, -1.25, -0.44, WHITE, { mat = "Fabric" }),
				P("LumpL", "Ball", 0.46, 0.46, 0.46, -0.38, -1.02, -0.66, WHITE, { mat = "Fabric" }),
				P("LumpR", "Ball", 0.46, 0.46, 0.46, 0.38, -1.02, -0.66, WHITE, { mat = "Fabric" }),
				P("LumpLow", "Ball", 0.42, 0.42, 0.42, 0, -1.5, -0.55, WHITE, { mat = "Fabric" }),
				P("Moustache", "Ell", 0.84, 0.28, 0.24, 0, -0.12, -0.66, WHITE, { mat = "Fabric" }),
				P("CurlL", "Ell", 0.36, 0.2, 0.18, -0.46, -0.03, -0.63, WHITE, R(0, 0, -25, { mat = "Fabric" })),
				P("CurlR", "Ell", 0.36, 0.2, 0.18, 0.46, -0.03, -0.63, WHITE, R(0, 0, 25, { mat = "Fabric" })),
				P("BrowL", "Ell", 0.34, 0.13, 0.1, -0.24, 0.31, -0.62, WHITE, { mat = "Fabric" }),
				P("BrowR", "Ell", 0.34, 0.13, 0.1, 0.24, 0.31, -0.62, WHITE, { mat = "Fabric" }),
				P("Nose", "Ball", 0.24, 0.24, 0.24, 0, 0.03, -0.67, "E8A08A"),
				P("GlassL", "Cyl", 0.04, 0.26, 0.26, -0.22, 0.14, -0.64, "D9B44A", R(0, 90, 0, { flat = true, mat = "Metal" })),
				P("GlassR", "Cyl", 0.04, 0.26, 0.26, 0.22, 0.14, -0.64, "D9B44A", R(0, 90, 0, { flat = true, mat = "Metal" })),
			} },
			{ name = "ACC_Z3_Manteau", part = "UpperTorso", attach = "BodyFrontAttachment", type = "Front", parts = {
				P("FurFront", "Block", 0.34, 1.6, 0.08, 0, 0, -0.52, WHITE),
				P("Collar", "Block", 1.3, 0.22, 1.08, 0, 0.74, 0, WHITE),
				P("Button", "Block", 0.14, 0.14, 0.05, 0, 0.3, -0.575, "1A1A1E"),
				P("Button", "Block", 0.14, 0.14, 0.05, 0, -0.1, -0.575, "1A1A1E"),
				P("Button", "Block", 0.14, 0.14, 0.05, 0, -0.5, -0.575, "1A1A1E"),
			} },
			{ name = "ACC_Z3_Ceinture", part = "LowerTorso", attach = "WaistCenterAttachment", type = "Waist", parts = {
				P("Belt", "Block", 2.04, 0.3, 1.08, 0, 0.1, 0, "141416"),
				P("Buckle", "Block", 0.5, 0.38, 0.06, 0, 0.1, -0.56, "E2B13C", { mat = "Metal" }),
				P("BuckleHole", "Block", 0.26, 0.18, 0.07, 0, 0.1, -0.565, "141416"),
				P("Hem", "Block", 2.12, 0.26, 1.16, 0, -0.22, 0, WHITE),
			} },
			{ name = "ACC_Z3_Sac", part = "UpperTorso", attach = "BodyBackAttachment", type = "Back", parts = {
				P("Sack", "Ell", 1.75, 1.95, 1.25, 0.35, 0.1, 1.12, "9B6B3D", { mat = "Fabric" }),
				P("Neck", "Cyl", 0.4, 0.55, 0.55, 0.6, 1.08, 1.12, "9B6B3D", { mat = "Fabric" }),
				P("Rope", "Cyl", 0.12, 0.6, 0.6, 0.6, 1.0, 1.12, "E2B13C"),
				P("Gift", "Block", 0.55, 0.55, 0.55, 0.65, 1.42, 1.05, "2E8B3E", R(0, 20, 15)),
				P("Ribbon", "Block", 0.57, 0.12, 0.57, 0.65, 1.42, 1.05, RED, R(0, 20, 15)),
				P("Gift2", "Block", 0.45, 0.45, 0.45, 0.25, 1.4, 1.2, "2F6FD6", R(0, -15, -10)),
				P("Ribbon2", "Block", 0.47, 0.1, 0.47, 0.25, 1.4, 1.2, "E2B13C", R(0, -15, -10)),
				P("Strap", "Block", 0.18, 2.1, 0.06, 0, 0, -0.53, "5C3A1E", R(0, 0, 35)),
			} },
			{ name = "ACC_Z3_PoignetGauche", part = "LeftLowerArm", attach = "LeftWristRigAttachment", type = "Front", rel = "attach", parts = {
				P("Cuff", "Block", 1.1, 0.26, 1.1, 0, 0.14, 0, WHITE),
			} },
			{ name = "ACC_Z3_PoignetDroit", part = "RightLowerArm", attach = "RightWristRigAttachment", type = "Front", rel = "attach", parts = {
				P("Cuff", "Block", 1.1, 0.26, 1.1, 0, 0.14, 0, WHITE),
			} },
			{ name = "ACC_Z3_BotteGauche", part = "LeftLowerLeg", attach = "LeftKneeRigAttachment", type = "Front", rel = "attach", parts = {
				P("Cuff", "Block", 1.08, 0.26, 1.08, 0, -0.14, 0, WHITE),
			} },
			{ name = "ACC_Z3_BotteDroite", part = "RightLowerLeg", attach = "RightKneeRigAttachment", type = "Front", rel = "attach", parts = {
				P("Cuff", "Block", 1.08, 0.26, 1.08, 0, -0.14, 0, WHITE),
			} },
		},
		-- Lanterne de Noël tenue par son anneau, devant la main droite (lampe du vigile, lue par Guard/Flashlight).
		lamp = { origin = Vector3.new(0.12, 0, -0.2), variants = LANTERN_V, parts = {
			P("Handle", "Cyl", 0.25, 0.18, 0.18, 0, -0.2, 0, "B8892B", { mat = "Metal" }),
			P("Roof", "Cyl", 0.16, 0.62, 0.62, 0, -0.38, 0, "B3122E"),
			P("RoofTop", "Ball", 0.2, 0.2, 0.2, 0, -0.28, 0, "E2B13C", { mat = "Metal" }),
			P("Glass", "Block", 0.44, 0.55, 0.44, 0, -0.74, 0, "FFC864", { neon = true, light = { range = 8, brightness = 1, color = "FFC864" } }),
			P("Post", "Block", 0.07, 0.6, 0.07, -0.24, -0.74, -0.24, "B3122E"),
			P("Post", "Block", 0.07, 0.6, 0.07, 0.24, -0.74, -0.24, "B3122E"),
			P("Post", "Block", 0.07, 0.6, 0.07, -0.24, -0.74, 0.24, "B3122E"),
			P("Post", "Block", 0.07, 0.6, 0.07, 0.24, -0.74, 0.24, "B3122E"),
			P("Base", "Cyl", 0.14, 0.62, 0.62, 0, -1.1, 0, "B3122E"),
		}, hitPoint = Vector3.new(0, -0.74, -0.23) },
	},

	Guard_Z4 = {
		label = "Cro-Magnon",
		body = {
			Head = "C48A5C", UpperTorso = "C48A5C", LowerTorso = "D9822B",
			LeftUpperArm = "C48A5C", RightUpperArm = "C48A5C", LeftLowerArm = "C48A5C", RightLowerArm = "C48A5C",
			LeftHand = "C48A5C", RightHand = "C48A5C",
			LeftUpperLeg = "D9822B", RightUpperLeg = "D9822B", LeftLowerLeg = "C48A5C", RightLowerLeg = "C48A5C",
			LeftFoot = "8B5E34", RightFoot = "8B5E34",
		},
		accessories = {
			{ name = "ACC_Z4_Cheveux", part = "Head", attach = "HatAttachment", type = "Hat", parts = {
				P("Mop", "Ell", 1.6, 1.0, 1.6, 0, 0.5, 0.06, "3B2414", { mat = "Fabric" }),
				P("Back", "Ell", 1.45, 1.4, 0.7, 0, -0.05, 0.45, "3B2414", { mat = "Fabric" }),
				P("TuftL", "Ell", 0.5, 0.8, 0.6, -0.68, 0.05, 0.05, "3B2414", { mat = "Fabric" }),
				P("TuftR", "Ell", 0.5, 0.8, 0.6, 0.68, 0.05, 0.05, "3B2414", { mat = "Fabric" }),
				P("Fringe", "Ell", 1.3, 0.34, 0.3, 0, 0.46, -0.56, "3B2414", { mat = "Fabric" }),
				P("Spike", "Block", 0.32, 0.5, 0.32, -0.5, 0.95, 0, "3B2414", R(0, 0, 30)),
				P("Spike", "Block", 0.32, 0.5, 0.32, 0.5, 0.95, 0, "3B2414", R(0, 0, -30)),
				P("Spike", "Block", 0.32, 0.5, 0.32, 0, 1.05, -0.25, "3B2414", R(25, 0, 0)),
				P("Spike", "Block", 0.32, 0.5, 0.32, 0.15, 1.0, 0.4, "3B2414", R(-25, 0, 10)),
				P("Spike", "Block", 0.3, 0.45, 0.3, -0.3, 1.0, 0.35, "3B2414", R(-20, 0, 25)),
				P("Bone", "Cyl", 0.9, 0.12, 0.12, 0.2, 0.95, 0, "F2EAD8", R(0, 0, 70)),
				P("BoneEnd", "Ball", 0.2, 0.2, 0.2, 0.36, 1.35, 0, "F2EAD8"),
			} },
			{ name = "ACC_Z4_Visage", part = "Head", attach = "FaceFrontAttachment", type = "Face", parts = {
				P("Brow", "Ell", 1.05, 0.2, 0.2, 0, 0.28, -0.62, "2A1A10", { mat = "Fabric" }),
				P("Beard", "Block", 1.16, 0.5, 0.34, 0, -0.4, -0.48, "3B2414", { mat = "Fabric" }),
				P("BeardLow", "Ell", 1.2, 0.95, 0.62, 0, -0.75, -0.42, "3B2414", { mat = "Fabric" }),
				P("BeardTip", "Ell", 0.7, 0.55, 0.45, 0, -1.12, -0.42, "3B2414", { mat = "Fabric" }),
				P("Nose", "Ell", 0.34, 0.28, 0.26, 0, 0.0, -0.67, "B57A4E"),
			} },
			{ name = "ACC_Z4_Peau", part = "UpperTorso", attach = "BodyFrontAttachment", type = "Front", parts = {
				P("Pelt", "Block", 1.05, 2.3, 1.12, 0.1, -0.05, 0, "D9822B", R(0, 0, 32, { mat = "Fabric" })),
				P("Spot", "Ell", 0.3, 0.22, 0.05, 0.15, 0.2, -0.575, "3B2414", R(0, 0, 32)),
				P("Spot", "Ell", 0.24, 0.2, 0.05, -0.25, -0.35, -0.575, "3B2414", R(0, 0, 20)),
				P("Spot", "Ell", 0.26, 0.2, 0.05, 0.5, 0.6, -0.575, "3B2414", R(0, 0, 45)),
				P("Spot", "Ell", 0.22, 0.18, 0.05, -0.5, -0.7, -0.575, "3B2414"),
				P("SpotB", "Ell", 0.3, 0.22, 0.05, 0.15, 0.1, 0.575, "3B2414", R(0, 0, 32)),
				P("SpotB", "Ell", 0.26, 0.2, 0.05, -0.35, -0.5, 0.575, "3B2414"),
				P("Cord", "Block", 1.0, 0.05, 0.05, -0.1, 0.72, -0.54, "3B2414"),
				P("Tooth", "Block", 0.12, 0.24, 0.08, -0.4, 0.6, -0.55, "F2EAD8", R(0, 0, 12)),
				P("Tooth", "Block", 0.14, 0.3, 0.08, -0.15, 0.56, -0.56, "F2EAD8", R(0, 0, 4)),
				P("Tooth", "Block", 0.12, 0.24, 0.08, 0.1, 0.6, -0.56, "F2EAD8", R(0, 0, -8)),
			} },
			{ name = "ACC_Z4_Pagne", part = "LowerTorso", attach = "WaistCenterAttachment", type = "Waist", parts = {
				P("Belt", "Block", 2.06, 0.2, 1.1, 0, 0.12, 0, "5C3A1E", { mat = "Fabric" }),
				P("Hem", "Block", 0.42, 0.55, 0.06, -0.8, -0.38, -0.56, "D9822B", R(0, 0, 10, { mat = "Fabric" })),
				P("Hem", "Block", 0.42, 0.45, 0.06, -0.4, -0.33, -0.56, "C26F22", R(0, 0, -10, { mat = "Fabric" })),
				P("Hem", "Block", 0.42, 0.58, 0.06, 0, -0.39, -0.56, "D9822B", R(0, 0, 6, { mat = "Fabric" })),
				P("Hem", "Block", 0.42, 0.45, 0.06, 0.4, -0.33, -0.56, "C26F22", R(0, 0, -6, { mat = "Fabric" })),
				P("Hem", "Block", 0.42, 0.55, 0.06, 0.8, -0.38, -0.56, "D9822B", R(0, 0, -10, { mat = "Fabric" })),
				P("Hem", "Block", 0.42, 0.55, 0.06, -0.8, -0.38, 0.56, "D9822B", R(0, 0, -10, { mat = "Fabric" })),
				P("Hem", "Block", 0.42, 0.45, 0.06, -0.4, -0.33, 0.56, "C26F22", R(0, 0, 10, { mat = "Fabric" })),
				P("Hem", "Block", 0.42, 0.58, 0.06, 0, -0.39, 0.56, "D9822B", R(0, 0, -6, { mat = "Fabric" })),
				P("Hem", "Block", 0.42, 0.45, 0.06, 0.4, -0.33, 0.56, "C26F22", R(0, 0, 6, { mat = "Fabric" })),
				P("Hem", "Block", 0.42, 0.55, 0.06, 0.8, -0.38, 0.56, "D9822B", R(0, 0, 10, { mat = "Fabric" })),
				P("Spot", "Ell", 0.24, 0.18, 0.05, -0.55, -0.3, -0.595, "3B2414"),
				P("Spot", "Ell", 0.24, 0.18, 0.05, 0.45, -0.25, -0.595, "3B2414"),
			} },
			-- Grosse massue noueuse en main gauche : de la main vers l'avant, le bas et l'extérieur (loin des jambes).
			{ name = "ACC_Z4_Massue", part = "LeftHand", attach = "LeftGripAttachment", type = "Front",
				axis = { origin = Vector3.new(0, -0.15, 0), dir = Vector3.new(-0.22, -0.5, -0.84) }, check = true, variants = BLADE_V, parts = {
				axial("Grip", "Cyl", 1.3, 0.28, 0.4, "8A5A2B", { mat = "Wood" }),
				axial("Wrap", "Cyl", 0.5, 0.32, 0.1, "5C3618", { mat = "Fabric" }),
				axial("Neck", "Ell", 0.8, 0.6, 1.1, "7A4A22", { mat = "Wood" }),
				axial("Head", "Ell", 1.7, 1.15, 1.8, "7A4A22", { mat = "Wood" }),
				P("Knot", "Ball", 0.34, 0.34, 0.34, 0, 0, 0, "5C3618", { t = 1.45, radial = Vector3.new(0.5, 0.1, 0), mat = "Wood" }),
				P("Knot", "Ball", 0.3, 0.3, 0.3, 0, 0, 0, "5C3618", { t = 1.75, radial = Vector3.new(-0.4, 0.38, 0), mat = "Wood" }),
				P("Knot", "Ball", 0.32, 0.32, 0.32, 0, 0, 0, "5C3618", { t = 2.05, radial = Vector3.new(0.15, -0.52, 0), mat = "Wood" }),
				P("Knot", "Ball", 0.28, 0.28, 0.28, 0, 0, 0, "5C3618", { t = 2.25, radial = Vector3.new(0.38, 0.32, 0), mat = "Wood" }),
				P("Knot", "Ball", 0.3, 0.3, 0.3, 0, 0, 0, "5C3618", { t = 1.6, radial = Vector3.new(-0.2, -0.5, 0), mat = "Wood" }),
			} },
		},
		-- Torche enflammée en main droite, vers le haut et l'avant (lampe du vigile, lue par Guard/Flashlight).
		lamp = { axis = { origin = Vector3.new(0, -0.15, 0), dir = Vector3.new(0.12, 0.62, -0.78) }, variants = TORCH_V, parts = {
			axial("Handle", "Cyl", 1.25, 0.2, 0.5, "6E4A2C", { mat = "Wood" }),
			axial("Rag", "Cyl", 0.32, 0.28, 1.0, "9B7B5A", { mat = "Fabric" }),
			axial("Flame", "Ell", 0.55, 0.5, 1.35, "FF7A1A", { neon = true, light = { range = 10, brightness = 1.5, color = "FF9A3A" } }),
			axial("FlameCore", "Ell", 0.32, 0.3, 1.42, "FFD34D", { neon = true }),
			axial("FlameTip", "Ell", 0.25, 0.22, 1.68, "FF9A2A", { neon = true }),
		}, hitT = 1.35 },
	},

	-- Z1 marché : boucher. Garde la lampe torche du jeu (pas de lampe posée ici).
	Guard_Z1 = {
		label = "Boucher du marché",
		body = {
			Head = "E8B894", UpperTorso = "8FB8E8", LowerTorso = "2B3A55",
			LeftUpperArm = "8FB8E8", RightUpperArm = "8FB8E8", LeftLowerArm = "E8B894", RightLowerArm = "E8B894",
			LeftHand = "E8B894", RightHand = "E8B894",
			LeftUpperLeg = "2B3A55", RightUpperLeg = "2B3A55", LeftLowerLeg = "2B3A55", RightLowerLeg = "2B3A55",
			LeftFoot = "1E1E22", RightFoot = "1E1E22",
		},
		accessories = {
			{ name = "ACC_Z1_Toque", part = "Head", attach = "HatAttachment", type = "Hat", parts = {
				P("Band", "Cyl", 0.34, 1.28, 1.28, 0, 0.55, 0, WHITE, { mat = "Fabric" }),
				P("Puff", "Ell", 1.55, 0.85, 1.55, 0, 1.0, 0, WHITE, { mat = "Fabric" }),
				P("PuffTop", "Ell", 1.3, 0.6, 1.3, 0, 1.32, 0, WHITE, { mat = "Fabric" }),
				P("Pleat", "Block", 0.06, 0.6, 1.4, -0.35, 1.0, 0, "E2E2E2"),
				P("Pleat", "Block", 0.06, 0.6, 1.4, 0.35, 1.0, 0, "E2E2E2"),
			} },
			{ name = "ACC_Z1_Visage", part = "Head", attach = "FaceFrontAttachment", type = "Face", parts = {
				P("Moustache", "Ell", 0.8, 0.24, 0.2, 0, -0.12, -0.65, "4A3220", { mat = "Fabric" }),
				P("CurlL", "Ell", 0.3, 0.18, 0.16, -0.48, -0.02, -0.62, "4A3220", R(0, 0, -35, { mat = "Fabric" })),
				P("CurlR", "Ell", 0.3, 0.18, 0.16, 0.48, -0.02, -0.62, "4A3220", R(0, 0, 35, { mat = "Fabric" })),
				P("BrowL", "Block", 0.3, 0.1, 0.06, -0.24, 0.3, -0.62, "4A3220"),
				P("BrowR", "Block", 0.3, 0.1, 0.06, 0.24, 0.3, -0.62, "4A3220"),
				P("Nose", "Ball", 0.22, 0.22, 0.22, 0, 0.03, -0.66, "E0A080"),
			} },
			{ name = "ACC_Z1_Tablier", part = "UpperTorso", attach = "BodyFrontAttachment", type = "Front", parts = {
				P("Bib", "Block", 1.35, 1.15, 0.06, 0, -0.22, -0.54, WHITE, { mat = "Fabric" }),
				P("StrapL", "Block", 0.14, 0.5, 0.06, -0.48, 0.55, -0.53, WHITE, { mat = "Fabric" }),
				P("StrapR", "Block", 0.14, 0.5, 0.06, 0.48, 0.55, -0.53, WHITE, { mat = "Fabric" }),
				P("Pocket", "Block", 0.5, 0.32, 0.07, 0, -0.1, -0.55, "E6E6E6", { mat = "Fabric" }),
				P("Pencil", "Block", 0.06, 0.35, 0.06, 0.15, 0.05, -0.58, "D9B44A"),
				P("Stain", "Ell", 0.28, 0.2, 0.075, 0.38, -0.45, -0.555, "8B1A1A"),
				P("Stain", "Ell", 0.16, 0.14, 0.075, -0.35, -0.6, -0.555, "8B1A1A"),
				P("Stain", "Ell", 0.12, 0.1, 0.075, 0.45, 0.2, -0.555, "8B1A1A"),
			} },
			{ name = "ACC_Z1_TablierBas", part = "LowerTorso", attach = "WaistCenterAttachment", type = "Waist", parts = {
				P("Tie", "Block", 2.04, 0.14, 1.08, 0, 0.1, 0, WHITE, { mat = "Fabric" }),
				P("Skirt", "Block", 1.55, 0.95, 0.06, 0, -0.42, -0.56, WHITE, { mat = "Fabric" }),
				P("Stain", "Ell", 0.3, 0.22, 0.075, -0.3, -0.5, -0.575, "8B1A1A"),
				P("Stain", "Ell", 0.14, 0.12, 0.075, 0.4, -0.7, -0.575, "8B1A1A"),
				P("Ham", "Ell", 0.55, 0.8, 0.5, 0.55, -0.28, 0.64, "B5523B"),
				P("HamFat", "Ell", 0.45, 0.25, 0.42, 0.55, 0.02, 0.64, "F2D2C0"),
				P("HamBone", "Cyl", 0.3, 0.12, 0.12, 0.55, 0.22, 0.64, "F2EAD8"),
				P("Hook", "Block", 0.06, 0.25, 0.06, 0.55, 0.12, 0.6, "8A8A90", { mat = "Metal" }),
			} },
			-- Hachoir en main gauche : de la main vers l'avant et le bas, lame vers l'extérieur.
			{ name = "ACC_Z1_Hachoir", part = "LeftHand", attach = "LeftGripAttachment", type = "Front",
				axis = { origin = Vector3.new(0, -0.15, 0), dir = Vector3.new(-0.22, -0.5, -0.84) }, check = true, variants = BLADE_V, parts = {
				axial("Grip", "Cyl", 0.6, 0.2, 0.1, "5C3618", { mat = "Wood" }),
				P("Rivet", "Ball", 0.08, 0.08, 0.08, 0, 0, 0, "C9CED6", { t = 0.1, radial = Vector3.new(0, 0, -0.1), mat = "Metal" }),
				P("Blade", "Block", 1.0, 0.75, 0.08, 0, 0, 0, "C9CED6", { t = 0.88, radial = Vector3.new(0, -0.28, 0), mat = "Metal" }),
				P("Edge", "Block", 1.0, 0.08, 0.09, 0, 0, 0, "EEF2F6", { t = 0.88, radial = Vector3.new(0, -0.62, 0), mat = "Metal" }),
			} },
		},
	},

	-- Z2 port pirate : capitaine pirate (remplace le garde royal). Lanterne de navire, sabre en main gauche.
	Guard_Z2 = {
		label = "Capitaine pirate",
		body = {
			Head = "E0AC80", UpperTorso = "7A1F2B", LowerTorso = "2B2118",
			LeftUpperArm = "7A1F2B", RightUpperArm = "7A1F2B", LeftLowerArm = "7A1F2B", RightLowerArm = "7A1F2B",
			LeftHand = "E0AC80", RightHand = "E0AC80",
			LeftUpperLeg = "2B2118", RightUpperLeg = "2B2118", LeftLowerLeg = "1A1410", RightLowerLeg = "8A5A2B",
			LeftFoot = "1A1410", RightFoot = "8A5A2B",
		},
		accessories = {
			{ name = "ACC_Z2_Tricorne", part = "Head", attach = "HatAttachment", type = "Hat", parts = {
				P("Brim", "Cyl", 0.12, 2.1, 2.1, 0, 0.5, 0, "1A1A1E", { mat = "Fabric" }),
				P("Crown", "Cyl", 0.5, 1.24, 1.24, 0, 0.78, 0, "1A1A1E", { mat = "Fabric" }),
				P("FlapR", "Block", 1.42, 0.5, 0.1, 0.72, 0.78, -0.42, "1A1A1E", R(0, -60, 0, { mat = "Fabric" })),
				P("FlapL", "Block", 1.42, 0.5, 0.1, -0.72, 0.78, -0.42, "1A1A1E", R(0, 60, 0, { mat = "Fabric" })),
				P("FlapB", "Block", 1.42, 0.5, 0.1, 0, 0.78, 0.83, "1A1A1E", R(0, 180, 0, { mat = "Fabric" })),
				P("TrimR", "Block", 1.44, 0.07, 0.12, 0.72, 1.04, -0.42, "D4A52A", R(0, -60, 0)),
				P("TrimL", "Block", 1.44, 0.07, 0.12, -0.72, 1.04, -0.42, "D4A52A", R(0, 60, 0)),
				P("TrimB", "Block", 1.44, 0.07, 0.12, 0, 1.04, 0.83, "D4A52A", R(0, 180, 0)),
				P("Skull", "Ell", 0.28, 0.28, 0.06, 0, 0.86, -0.63, "F2F2F2"),
				P("BoneA", "Block", 0.44, 0.07, 0.05, 0, 0.7, -0.63, "F2F2F2", R(0, 0, 30)),
				P("BoneB", "Block", 0.44, 0.07, 0.05, 0, 0.7, -0.63, "F2F2F2", R(0, 0, -30)),
				P("Feather", "Ell", 0.2, 0.9, 0.12, -0.55, 1.2, 0.35, "F2F2F2", R(-20, 0, 25, { mat = "Fabric" })),
			} },
			-- Perroquet sur l'épaule gauche.
			{ name = "ACC_Z2_Perroquet", part = "UpperTorso", attach = "LeftCollarAttachment", type = "Shoulder", parts = {
				P("Body", "Ell", 0.38, 0.6, 0.4, -0.78, 1.15, 0.08, "D62828"),
				P("Head", "Ball", 0.34, 0.34, 0.34, -0.78, 1.52, -0.02, "D62828"),
				P("Beak", "Ell", 0.12, 0.18, 0.2, -0.78, 1.46, -0.2, "F2C230"),
				P("EyeL", "Ball", 0.07, 0.07, 0.07, -0.93, 1.56, -0.08, "111111"),
				P("EyeR", "Ball", 0.07, 0.07, 0.07, -0.63, 1.56, -0.08, "111111"),
				P("WingL", "Ell", 0.12, 0.5, 0.34, -0.97, 1.12, 0.1, "2F6FD6"),
				P("WingR", "Ell", 0.12, 0.5, 0.34, -0.59, 1.12, 0.1, "2F6FD6"),
				P("Tail", "Block", 0.14, 0.5, 0.08, -0.78, 0.8, 0.32, "2E8B3E", R(30, 0, 0)),
				P("TailTip", "Block", 0.1, 0.3, 0.06, -0.78, 0.58, 0.45, "F2C230", R(35, 0, 0)),
			} },
			{ name = "ACC_Z2_Visage", part = "Head", attach = "FaceFrontAttachment", type = "Face", parts = {
				P("Patch", "Block", 0.3, 0.26, 0.06, 0.24, 0.15, -0.62, "111111"),
				P("PatchStrap", "Block", 1.26, 0.05, 0.05, 0, 0.25, -0.61, "111111", R(0, 0, -25)),
				P("Beard", "Block", 1.0, 0.45, 0.3, 0, -0.42, -0.5, "1A1410"),
				P("BeardLow", "Ell", 0.8, 0.55, 0.4, 0, -0.7, -0.45, "1A1410"),
				P("Moustache", "Ell", 0.7, 0.18, 0.16, 0, -0.12, -0.64, "1A1410"),
			} },
			{ name = "ACC_Z2_Manteau", part = "UpperTorso", attach = "BodyFrontAttachment", type = "Front", parts = {
				P("Shirt", "Block", 0.5, 0.7, 0.06, 0, 0.35, -0.53, "EDE6D6"),
				P("Jabot", "Ell", 0.36, 0.4, 0.16, 0, 0.42, -0.58, "EDE6D6"),
				P("TrimL", "Block", 0.1, 1.5, 0.06, -0.3, -0.05, -0.53, "D4A52A", R(0, 0, -8)),
				P("TrimR", "Block", 0.1, 1.5, 0.06, 0.3, -0.05, -0.53, "D4A52A", R(0, 0, 8)),
				P("Button", "Block", 0.12, 0.12, 0.05, -0.45, 0.1, -0.54, "D4A52A"),
				P("Button", "Block", 0.12, 0.12, 0.05, -0.45, -0.25, -0.54, "D4A52A"),
				P("Button", "Block", 0.12, 0.12, 0.05, 0.45, 0.1, -0.54, "D4A52A"),
				P("Button", "Block", 0.12, 0.12, 0.05, 0.45, -0.25, -0.54, "D4A52A"),
			} },
			{ name = "ACC_Z2_Ceinture", part = "LowerTorso", attach = "WaistCenterAttachment", type = "Waist", parts = {
				P("Belt", "Block", 2.04, 0.26, 1.08, 0, 0.1, 0, "1A1410"),
				P("Buckle", "Block", 0.4, 0.3, 0.06, 0, 0.1, -0.56, "D4A52A", { mat = "Metal" }),
				P("Sash", "Block", 2.06, 0.16, 1.1, 0, 0.3, 0, "B3122E", { mat = "Fabric" }),
				P("Tails", "Block", 1.9, 1.0, 0.08, 0, -0.6, 0.56, "7A1F2B"),
			} },
			-- Sabre en main gauche : de la main vers l'avant, le bas et l'extérieur (comme la massue).
			{ name = "ACC_Z2_Sabre", part = "LeftHand", attach = "LeftGripAttachment", type = "Front",
				axis = { origin = Vector3.new(0, -0.15, 0), dir = Vector3.new(-0.22, -0.5, -0.84) }, check = true, variants = BLADE_V, parts = {
				axial("Grip", "Cyl", 0.45, 0.16, 0.05, "3B2414"),
				P("Guard", "Block", 0.08, 0.5, 0.36, 0, 0, 0, "D4A52A", { t = 0.32, mat = "Metal" }),
				P("Blade", "Block", 2.0, 0.24, 0.06, 0, 0, 0, "C9CED6", { t = 1.35, mat = "Metal" }),
				P("Pommel", "Ball", 0.14, 0.14, 0.14, 0, 0, 0, "D4A52A", { t = -0.04, mat = "Metal" }),
			} },
		},
		-- Lanterne de navire en laiton, tenue par son anneau devant la main droite.
		lamp = { origin = Vector3.new(0.12, 0, -0.2), variants = LANTERN_V, parts = {
			P("Handle", "Cyl", 0.25, 0.18, 0.18, 0, -0.2, 0, "B8892B", { mat = "Metal" }),
			P("Roof", "Cyl", 0.18, 0.6, 0.6, 0, -0.38, 0, "B8892B", { mat = "Metal" }),
			P("Glass", "Cyl", 0.5, 0.46, 0.46, 0, -0.74, 0, "FFD27A", { neon = true, light = { range = 8, brightness = 1, color = "FFD27A" } }),
			P("Post", "Block", 0.06, 0.55, 0.06, -0.24, -0.74, 0, "2A2A2E"),
			P("Post", "Block", 0.06, 0.55, 0.06, 0.24, -0.74, 0, "2A2A2E"),
			P("Post", "Block", 0.06, 0.55, 0.06, 0, -0.74, -0.24, "2A2A2E"),
			P("Post", "Block", 0.06, 0.55, 0.06, 0, -0.74, 0.24, "2A2A2E"),
			P("Base", "Cyl", 0.14, 0.6, 0.6, 0, -1.07, 0, "B8892B", { mat = "Metal" }),
		}, hitPoint = Vector3.new(0, -0.74, -0.24) },
	},

	-- Z5 Espace : astronaute. Garde la lampe torche du jeu.
	Guard_Z5 = {
		label = "Astronaute",
		body = {
			Head = "F1C9A5", UpperTorso = "EDEDED", LowerTorso = "EDEDED",
			LeftUpperArm = "EDEDED", RightUpperArm = "EDEDED", LeftLowerArm = "EDEDED", RightLowerArm = "EDEDED",
			LeftHand = "D0D0D0", RightHand = "D0D0D0",
			LeftUpperLeg = "EDEDED", RightUpperLeg = "EDEDED", LeftLowerLeg = "EDEDED", RightLowerLeg = "EDEDED",
			LeftFoot = "9A9AA0", RightFoot = "9A9AA0",
		},
		accessories = {
			{ name = "ACC_Z5_Casque", part = "Head", attach = "HatAttachment", type = "Hat", parts = {
				P("Shell", "Ball", 1.75, 1.75, 1.75, 0, 0.06, 0, "F5F5F5"),
				P("VisorRim", "Ell", 1.32, 1.06, 0.5, 0, 0.08, -0.6, "BFBFBF", { mat = "Metal" }),
				P("Visor", "Ell", 1.2, 0.95, 0.5, 0, 0.08, -0.66, "D4A52A", { refl = 0.5, mat = "Glass" }),
				P("Shine", "Ell", 0.3, 0.16, 0.1, -0.3, 0.32, -0.88, "FFF4D6", { neon = true }),
				P("EarL", "Cyl", 0.2, 0.5, 0.5, -0.86, 0.06, 0, "BFBFBF", { flat = true, mat = "Metal" }),
				P("EarR", "Cyl", 0.2, 0.5, 0.5, 0.86, 0.06, 0, "BFBFBF", { flat = true, mat = "Metal" }),
				P("Lamp", "Cyl", 0.14, 0.22, 0.22, 0.7, 0.5, -0.4, "FFFFFF", { neon = true }),
				P("Antenna", "Cyl", 0.6, 0.05, 0.05, -0.55, 0.95, 0.2, "8A8A90", { mat = "Metal" }),
				P("AntennaTip", "Ball", 0.12, 0.12, 0.12, -0.55, 1.27, 0.2, "D93030", { neon = true }),
			} },
			{ name = "ACC_Z5_Combinaison", part = "UpperTorso", attach = "BodyFrontAttachment", type = "Front", parts = {
				P("Collar", "Cyl", 0.25, 1.5, 1.5, 0, 0.82, 0, "BFBFBF", { mat = "Metal" }),
				P("ChestBox", "Block", 0.9, 0.55, 0.25, 0, 0.05, -0.62, "D8D8D8"),
				P("BtnRed", "Block", 0.14, 0.14, 0.05, -0.25, 0.1, -0.755, "D93030", { neon = true }),
				P("BtnBlue", "Block", 0.14, 0.14, 0.05, 0, 0.1, -0.755, "2F6FD6", { neon = true }),
				P("BtnGreen", "Block", 0.14, 0.14, 0.05, 0.25, 0.1, -0.755, "35DC5A", { neon = true }),
				P("Band", "Block", 2.02, 0.12, 1.04, 0, -0.62, 0, "2F6FD6"),
				P("Patch", "Block", 0.3, 0.2, 0.05, 0.6, 0.45, -0.53, "2F6FD6"),
			} },
			{ name = "ACC_Z5_Sac", part = "UpperTorso", attach = "BodyBackAttachment", type = "Back", parts = {
				P("Pack", "Block", 1.7, 1.8, 0.75, 0, 0, 0.9, "E6E6E6"),
				P("Lid", "Block", 1.74, 0.22, 0.8, 0, 0.95, 0.9, "BFBFBF", { mat = "Metal" }),
				P("TankL", "Cyl", 1.5, 0.4, 0.4, -0.5, -0.05, 1.33, "BFBFBF", { mat = "Metal" }),
				P("TankR", "Cyl", 1.5, 0.4, 0.4, 0.5, -0.05, 1.33, "BFBFBF", { mat = "Metal" }),
				P("Panel", "Block", 0.55, 0.35, 0.05, 0, 0.45, 1.29, "2F6FD6"),
				P("Light", "Block", 0.12, 0.12, 0.05, 0.4, 0.45, 1.29, "35DC5A", { neon = true }),
			} },
			{ name = "ACC_Z5_GenouGauche", part = "LeftLowerLeg", attach = "LeftKneeRigAttachment", type = "Front", rel = "attach", parts = {
				P("Band", "Block", 1.1, 0.24, 1.1, 0, -0.14, 0, "2F6FD6"),
			} },
			{ name = "ACC_Z5_GenouDroit", part = "RightLowerLeg", attach = "RightKneeRigAttachment", type = "Front", rel = "attach", parts = {
				P("Band", "Block", 1.1, 0.24, 1.1, 0, -0.14, 0, "2F6FD6"),
			} },
			{ name = "ACC_Z5_DrapeauBras", part = "LeftUpperArm", attach = "LeftShoulderRigAttachment", type = "Front", rel = "attach", parts = {
				P("Flag", "Block", 0.06, 0.3, 0.45, -0.52, -0.4, 0, "2F6FD6"),
				P("Stripe", "Block", 0.065, 0.08, 0.45, -0.52, -0.34, 0, WHITE),
				P("Star", "Block", 0.07, 0.1, 0.1, -0.53, -0.46, -0.1, WHITE),
			} },
			{ name = "ACC_Z5_GantGauche", part = "LeftLowerArm", attach = "LeftWristRigAttachment", type = "Front", rel = "attach", parts = {
				P("Cuff", "Block", 1.1, 0.26, 1.1, 0, 0.14, 0, "2F6FD6"),
			} },
			{ name = "ACC_Z5_GantDroit", part = "RightLowerArm", attach = "RightWristRigAttachment", type = "Front", rel = "attach", parts = {
				P("Cuff", "Block", 1.1, 0.26, 1.1, 0, 0.14, 0, "2F6FD6"),
			} },
		},
	},

	-- Z6 Grèce antique : hoplite spartiate. Torche de bronze en main droite, bouclier sur l'avant-bras gauche, lance dans le dos.
	Guard_Z6 = {
		label = "Hoplite spartiate",
		body = {
			Head = "C99A6E", UpperTorso = "B07A2A", LowerTorso = "A8201A",
			LeftUpperArm = "C99A6E", RightUpperArm = "C99A6E", LeftLowerArm = "C99A6E", RightLowerArm = "C99A6E",
			LeftHand = "C99A6E", RightHand = "C99A6E",
			LeftUpperLeg = "C99A6E", RightUpperLeg = "C99A6E", LeftLowerLeg = "B07A2A", RightLowerLeg = "B07A2A",
			LeftFoot = "6E4A2C", RightFoot = "6E4A2C",
		},
		accessories = {
			{ name = "ACC_Z6_Casque", part = "Head", attach = "HatAttachment", type = "Hat", parts = {
				P("Helmet", "Ball", 1.45, 1.45, 1.45, 0, 0.08, 0, "B07A2A", { mat = "Metal" }),
				P("SlitH", "Block", 0.74, 0.14, 0.08, 0, 0.14, -0.71, "141414"),
				P("SlitV", "Block", 0.2, 0.62, 0.08, 0, -0.14, -0.71, "141414"),
				P("CheekL", "Block", 0.3, 0.6, 0.1, -0.38, -0.3, -0.62, "B07A2A", R(0, 15, 0, { mat = "Metal" })),
				P("CheekR", "Block", 0.3, 0.6, 0.1, 0.38, -0.3, -0.62, "B07A2A", R(0, -15, 0, { mat = "Metal" })),
				P("BrowBand", "Block", 1.3, 0.1, 0.12, 0, 0.34, -0.63, "E2B13C", { mat = "Metal" }),
				P("CrestBase", "Block", 0.3, 0.14, 1.5, 0, 0.8, 0, "B07A2A", { mat = "Metal" }),
				P("Crest", "Block", 0.24, 0.8, 2.0, 0, 1.18, 0.05, "C8102E", { mat = "Fabric" }),
				P("CrestTail", "Block", 0.22, 0.9, 0.3, 0, 0.75, 1.08, "C8102E", R(-15, 0, 0, { mat = "Fabric" })),
			} },
			{ name = "ACC_Z6_Cuirasse", part = "UpperTorso", attach = "BodyFrontAttachment", type = "Front", parts = {
				P("PecL", "Block", 0.7, 0.06, 0.06, -0.35, 0.25, -0.53, "8A5A1E"),
				P("PecR", "Block", 0.7, 0.06, 0.06, 0.35, 0.25, -0.53, "8A5A1E"),
				P("Abs", "Block", 0.06, 0.9, 0.06, 0, -0.2, -0.53, "8A5A1E"),
				P("AbsLine", "Block", 0.6, 0.05, 0.06, 0, -0.2, -0.53, "8A5A1E"),
				P("ClaspL", "Ball", 0.22, 0.22, 0.22, -0.75, 0.68, -0.48, "E2B13C", { mat = "Metal" }),
				P("ClaspR", "Ball", 0.22, 0.22, 0.22, 0.75, 0.68, -0.48, "E2B13C", { mat = "Metal" }),
			} },
			{ name = "ACC_Z6_Cape", part = "UpperTorso", attach = "BodyBackAttachment", type = "Back", parts = {
				P("Cape", "Block", 2.0, 2.7, 0.08, 0, -0.6, 0.6, "A8201A", { mat = "Fabric" }),
				P("ShoulderL", "Block", 0.65, 0.14, 1.12, -0.72, 0.84, 0.04, "A8201A", { mat = "Fabric" }),
				P("ShoulderR", "Block", 0.65, 0.14, 1.12, 0.72, 0.84, 0.04, "A8201A", { mat = "Fabric" }),
				P("Fold", "Block", 0.08, 2.5, 0.1, -0.45, -0.6, 0.66, "8A1814", { mat = "Fabric" }),
				P("Fold", "Block", 0.08, 2.5, 0.1, 0.45, -0.6, 0.66, "8A1814", { mat = "Fabric" }),
			} },
			{ name = "ACC_Z6_Lance", part = "UpperTorso", attach = "BodyBackAttachment", type = "Back",
				axis = { origin = Vector3.new(0.6, -1.6, 0.95), dir = Vector3.new(-0.35, 1, 0) }, parts = {
				axial("Shaft", "Cyl", 5.2, 0.14, 2.6, "8A5A2B", { mat = "Wood" }),
				axial("Tip", "Ell", 0.8, 0.26, 5.5, "B07A2A", { mat = "Metal" }),
				axial("Butt", "Cyl", 0.3, 0.18, 0.05, "B07A2A", { mat = "Metal" }),
			} },
			{ name = "ACC_Z6_Pteryges", part = "LowerTorso", attach = "WaistCenterAttachment", type = "Waist", parts = {
				P("Belt", "Block", 2.04, 0.16, 1.08, 0, 0.12, 0, "6E4A2C"),
				P("Strip", "Block", 0.36, 0.55, 0.06, -0.76, -0.38, -0.55, "6E4A2C"),
				P("Strip", "Block", 0.36, 0.55, 0.06, -0.38, -0.38, -0.55, "6E4A2C"),
				P("Strip", "Block", 0.36, 0.55, 0.06, 0, -0.38, -0.55, "6E4A2C"),
				P("Strip", "Block", 0.36, 0.55, 0.06, 0.38, -0.38, -0.55, "6E4A2C"),
				P("Strip", "Block", 0.36, 0.55, 0.06, 0.76, -0.38, -0.55, "6E4A2C"),
			} },
			-- Bouclier rond (hoplon) sur l'avant-bras gauche, face vers l'extérieur.
			{ name = "ACC_Z6_Bouclier", part = "LeftLowerArm", attach = "LeftElbowRigAttachment", type = "Front", check = true, variants = SHIELD_V, parts = {
				P("Disc", "Cyl", 0.14, 2.2, 2.2, -0.62, -0.1, 0, "B07A2A", { flat = true, mat = "Metal" }),
				P("Inner", "Cyl", 0.16, 1.5, 1.5, -0.63, -0.1, 0, "A8201A", { flat = true }),
				P("LambdaA", "Block", 0.04, 0.85, 0.12, -0.72, -0.1, -0.15, "F2E6C8", R(-20, 0, 0)),
				P("LambdaB", "Block", 0.04, 0.85, 0.12, -0.72, -0.1, 0.15, "F2E6C8", R(20, 0, 0)),
			} },
		},
		lamp = { axis = { origin = Vector3.new(0, -0.15, 0), dir = Vector3.new(0.12, 0.62, -0.78) }, variants = TORCH_V, parts = {
			axial("Handle", "Cyl", 1.25, 0.18, 0.5, "B07A2A", { mat = "Metal" }),
			axial("Cup", "Cyl", 0.3, 0.42, 1.05, "B07A2A", { mat = "Metal" }),
			axial("Flame", "Ell", 0.55, 0.5, 1.35, "FF7A1A", { neon = true, light = { range = 10, brightness = 1.5, color = "FF9A3A" } }),
			axial("FlameCore", "Ell", 0.32, 0.3, 1.42, "FFD34D", { neon = true }),
			axial("FlameTip", "Ell", 0.25, 0.22, 1.68, "FF9A2A", { neon = true }),
		}, hitT = 1.35 },
	},
}

----------------------------------------------------------------------------------------------------------------------
-- Construction
----------------------------------------------------------------------------------------------------------------------
local function rotOf(p)
	local r = p.rot or Vector3.zero
	return CFrame.Angles(math.rad(r.X), math.rad(r.Y), math.rad(r.Z))
end

local function newPart(p, s: number, isHandle: boolean): BasePart
	local part = Instance.new("Part")
	part.Name = if isHandle then "Handle" else p.n
	local size = p.size * s
	if p.shape == "Ball" then
		part.Shape = Enum.PartType.Ball
	elseif p.shape == "Cyl" then
		part.Shape = Enum.PartType.Cylinder
	end
	part.Size = size
	if p.shape == "Ell" then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = part
	end
	part.Color = Color3.fromHex(p.color)
	part.Material = if p.neon then Enum.Material.Neon else (Enum.Material :: any)[p.mat or "SmoothPlastic"]
	part.Reflectance = p.refl or 0
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Anchored = false
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Massless = true
	part.CastShadow = not p.neon
	if p.light then
		local light = Instance.new("PointLight")
		light.Range = p.light.range * s
		light.Brightness = p.light.brightness
		light.Color = Color3.fromHex(p.light.color)
		light.Shadows = false
		light.Parent = part
	end
	return part
end

-- Repère monde d'une pièce de données.
local function placeOf(p, frame: CFrame, s: number, axis): CFrame
	if axis then
		local d = axis.dir.Unit
		local o = frame * (axis.origin * s)
		local look = frame:VectorToWorldSpace(d)
		local base = CFrame.lookAt(o, o + look)
		local c = base * CFrame.new(0, 0, -p.t * s)
		if p.radial then
			c = c * CFrame.new(p.radial.X * s, p.radial.Y * s, 0)
		end
		-- l'axe X d'un cylindre ou la longueur (size.X) d'une ellipsoïde suit l'axe
		return c * CFrame.Angles(0, math.rad(90), 0)
	end
	local base = frame * CFrame.new(p.pos * s) * rotOf(p)
	-- cylindre vertical, sauf « flat » (axe X gardé : disque vu de côté, comme le bouclier)
	if p.shape == "Cyl" and not p.flat then
		base = base * CFrame.Angles(0, 0, math.rad(90))
	end
	return base
end

local function findAttachment(part: BasePart, name: string): Attachment?
	local a = part:FindFirstChild(name)
	return if a and a:IsA("Attachment") then a else nil
end

local function weldTo(part: BasePart, to: BasePart, name: string)
	local w = Instance.new("Weld")
	w.Name = name
	w.Part0 = to
	w.Part1 = part
	w.C0 = to.CFrame:ToObjectSpace(part.CFrame)
	w.Parent = part
end

local function addAccessory(model: Model, acc, s: number): string?
	local body = model:FindFirstChild(acc.part)
	if not (body and body:IsA("BasePart")) then
		return `{acc.name} : pièce {acc.part} absente`
	end
	local attach = findAttachment(body, acc.attach)
	if attach == nil then
		return `{acc.name} : attache {acc.attach} absente de {acc.part}`
	end
	local frame = if acc.rel == "attach" then attach.WorldCFrame else body.CFrame
	local accessory = Instance.new("Accessory")
	accessory.Name = acc.name
	accessory.AccessoryType = (Enum.AccessoryType :: any)[acc.type]
	local handle: BasePart? = nil
	for i, p in acc.parts do
		local part = newPart(p, s, i == 1)
		part.CFrame = placeOf(p, frame, s, acc.axis)
		if i == 1 then
			handle = part
		else
			weldTo(part, handle :: BasePart, "AccessoryPartWeld")
		end
		part.Parent = accessory
	end
	local h = handle :: BasePart
	local ha = Instance.new("Attachment")
	ha.Name = acc.attach
	ha.CFrame = h.CFrame:ToObjectSpace(attach.WorldCFrame)
	ha.Parent = h
	local w = Instance.new("Weld")
	w.Name = "AccessoryWeld"
	w.Part0 = h
	w.Part1 = body
	w.C0 = ha.CFrame
	w.C1 = attach.CFrame
	w.Parent = h
	accessory.Parent = model
	return nil, accessory
end

-- MeshPart de la lampe du jeu, copié pour le Handle des lampes à thème (cherché une fois, avant toute modification).
local function findLampMesh(guardsFolder: Instance?): MeshPart?
	local places: { Instance } = {}
	for _, service in { ReplicatedStorage, ServerStorage } :: { Instance } do
		local assets = service:FindFirstChild("Assets")
		local folder = if assets then assets:FindFirstChild("Guards") else nil
		local lampAsset = if folder then folder:FindFirstChild("TOOL_Guard_Flashlight") else nil
		if lampAsset then
			table.insert(places, lampAsset)
		end
	end
	if guardsFolder then
		for _, g in guardsFolder:GetChildren() do
			local t = g:FindFirstChild("TOOL_Guard_Flashlight")
			if t and t:GetAttribute("ThemeVigile") ~= true then
				table.insert(places, t)
			end
		end
	end
	-- sauvegardes d'avant le thème (ServerStorage/MapBackups/Guards_avant_*)
	local backups = ServerStorage:FindFirstChild("MapBackups")
	if backups then
		for _, b in backups:GetChildren() do
			if b.Name:sub(1, 13) == "Guards_avant_" then
				for _, d in b:GetDescendants() do
					if d.Name == "TOOL_Guard_Flashlight" and d:GetAttribute("ThemeVigile") ~= true then
						table.insert(places, d)
					end
				end
			end
		end
	end
	for _, place in places do
		local handle = if place:IsA("MeshPart") and place.Name == "Handle" then place else place:FindFirstChild("Handle", true)
		if handle and handle:IsA("MeshPart") then
			return handle
		end
	end
	-- Repli (10/12) : le jeu n'a jamais eu de lampe en MeshPart (le code fabrique la sienne en Part au lancement). Le
	-- Handle étant invisible et réduit à 0,2 stud, sa forme ne compte pas : on copie le MeshPart Handle d'un outil du jeu
	-- (Assets/Tools, hors TOOL_Unbox_), seulement pour tenir le contrat TOOL_. Une vraie lampe publiée le remplacera.
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local tools = if assets then assets:FindFirstChild("Tools") else nil
	if tools then
		local names = {}
		for _, t in tools:GetChildren() do
			if t.Name:sub(1, 5) == "TOOL_" and t.Name:sub(1, 11) ~= "TOOL_Unbox_" then
				table.insert(names, t.Name)
			end
		end
		table.sort(names) -- choix stable d'une relance à l'autre
		for _, n in names do
			local t = tools:FindFirstChild(n)
			local handle = if t then t:FindFirstChild("Handle") else nil
			if handle and handle:IsA("MeshPart") then
				return handle
			end
		end
	end
	return nil
end
local LAMP_MESH: MeshPart? = nil

local function addLamp(model: Model, lamp, s: number): string?
	local hand = model:FindFirstChild("RightHand")
	if not (hand and hand:IsA("BasePart")) then
		return "lampe : RightHand absente"
	end
	if not LAMP_MESH then
		return "lampe : aucun Handle MeshPart de la lampe du jeu (contrat TOOL_)"
	end
	local frame = if lamp.origin then hand.CFrame * CFrame.new(lamp.origin * s) else hand.CFrame
	local torch = Instance.new("Model")
	torch.Name = "TOOL_Guard_Flashlight"
	-- Handle du contrat : le MeshPart de la lampe du jeu, invisible, à la place de la première pièce (la prise)
	local h = (LAMP_MESH :: MeshPart):Clone()
	h:ClearAllChildren()
	h.Name = "Handle"
	h.Transparency = 1
	h.Size = Vector3.new(0.2, 0.2, 0.2) * s
	h.Anchored = false
	h.CanCollide = false
	h.CanTouch = false
	h.CanQuery = false
	h.Massless = true
	h.CastShadow = false
	h.CFrame = placeOf(lamp.parts[1], frame, s, lamp.axis)
	h.Parent = torch
	for _, p in lamp.parts do
		local part = newPart(p, s, false)
		if part.Name == "Handle" then
			part.Name = "Manche"
		end
		part.CFrame = placeOf(p, frame, s, lamp.axis)
		weldTo(part, h, "LampPartWeld")
		part.Parent = torch
	end
	torch.PrimaryPart = h
	local hit = Instance.new("Attachment")
	hit.Name = "HitPoint"
	if lamp.hitPoint then
		hit.WorldCFrame = frame * CFrame.new(lamp.hitPoint * s)
	else
		local d = frame:VectorToWorldSpace(lamp.axis.dir.Unit)
		local o = frame * (lamp.axis.origin * s)
		hit.WorldCFrame = CFrame.lookAt(o + d * lamp.hitT * s, o + d * (lamp.hitT + 1) * s)
	end
	hit.Parent = h
	local grip = Instance.new("Weld")
	grip.Name = "FlashlightGrip"
	grip.Part0 = hand
	grip.Part1 = h
	grip.C0 = hand.CFrame:ToObjectSpace(h.CFrame)
	grip.Parent = h
	torch:SetAttribute("ThemeVigile", true)
	torch.Parent = model
	return nil, torch
end

local function applyTheme(model: Model, theme, choice): { string }
	local errs = {}
	local s = model:GetScale()
	-- accessoires d'avant (ACC_Z<n>_*) et lampe posée par ce script
	local prefix = model.Name:gsub("^Guard_", "ACC_") .. "_"
	for _, c in model:GetChildren() do
		local ourLamp = c.Name == "TOOL_Guard_Flashlight" and (theme.lamp ~= nil or c:GetAttribute("ThemeVigile") == true)
		if (c:IsA("Accessory") and c.Name:sub(1, #prefix) == prefix) or ourLamp then
			c:Destroy()
		elseif c:IsA("BodyColors") then
			c:Destroy()
		end
	end
	for partName, hex in theme.body do
		local part = model:FindFirstChild(partName)
		if part and part:IsA("BasePart") then
			part.Color = Color3.fromHex(hex)
		else
			table.insert(errs, `pièce {partName} absente`)
		end
	end
	for _, acc in theme.accessories do
		local e = addAccessory(model, choice[acc.name] or acc, s)
		if e then
			table.insert(errs, e)
		end
	end
	if theme.lamp then
		local e = addLamp(model, choice.lamp or theme.lamp, s)
		if e then
			table.insert(errs, e)
		end
	end
	for _, d in model:GetDescendants() do
		if d:IsA("LuaSourceContainer") then
			table.insert(errs, `script trouvé : {d:GetFullName()}`)
		end
	end
	return errs
end

----------------------------------------------------------------------------------------------------------------------
-- Contrôle des marges pendant les animations (Edit, sans Play) et choix de la tenue des objets tenus
-- 1. Les animations du vigile sont jouées une fois, image par image (30 i/s), sur une copie dans Workspace ; le repère
--    de chaque pièce du corps est noté à chaque image.
-- 2. Pour chaque objet tenu (lampe, objets marqués check), chaque variante est posée au repos sur une copie, puis suivie
--    image par image avec la pièce qui la porte : distance aux boîtes de la tête, du buste, du bassin et des jambes.
-- 3. La première variante qui garde MARGIN partout est retenue ; sinon la meilleure, signalée « ← À REVOIR ».
----------------------------------------------------------------------------------------------------------------------
local BODY = { "Head", "UpperTorso", "LowerTorso", "LeftUpperLeg", "LeftLowerLeg", "RightUpperLeg", "RightLowerLeg" }

local function boxDist(p: Vector3, cf: CFrame, size: Vector3): number
	local q = cf:PointToObjectSpace(p)
	local h = size / 2
	local d = Vector3.new(math.max(math.abs(q.X) - h.X, 0), math.max(math.abs(q.Y) - h.Y, 0), math.max(math.abs(q.Z) - h.Z, 0))
	if d.Magnitude > 0 then
		return d.Magnitude
	end
	return -math.min(h.X - math.abs(q.X), h.Y - math.abs(q.Y), h.Z - math.abs(q.Z))
end

local function samplePoints(part: BasePart): { Vector3 }
	local pts = {}
	local h = part.Size * 0.85 / 2
	-- Shape n'existe que sur Part (les mains R15 sont des MeshPart : boîte)
	local round = (part:IsA("Part") and part.Shape ~= Enum.PartType.Block) or part:FindFirstChildOfClass("SpecialMesh") ~= nil
	for i = -1, 1 do
		for j = -1, 1 do
			for k = -1, 1 do
				local v = Vector3.new(h.X * i, h.Y * j, h.Z * k)
				-- forme ronde : les coins de la boîte sont hors de la pièce
				if round and math.abs(i) + math.abs(j) + math.abs(k) == 3 then
					v *= 0.6
				end
				table.insert(pts, v)
			end
		end
	end
	return pts
end

-- Copie de la donnée d'un objet tenu, avec une variante appliquée.
local function withVariant(spec, v)
	if v.alt then
		local out = table.clone(v.alt)
		out.name = spec.name
		out.check = spec.check
		return out
	end
	local k = v.k or 1
	local shift = v.shift or Vector3.zero
	local out = table.clone(spec)
	if spec.axis then
		out.axis = { origin = spec.axis.origin + shift, dir = v.dir or spec.axis.dir }
	elseif spec.origin then
		out.origin = spec.origin + shift
	end
	local c0 = spec.parts[1].pos
	local parts = {}
	for i, p in spec.parts do
		local q = table.clone(p)
		q.size = p.size * k
		if spec.axis then
			q.t = p.t * k
			if p.radial then
				q.radial = p.radial * k
			end
		elseif spec.origin then
			q.pos = p.pos * k
		else
			q.pos = c0 + (p.pos - c0) * k + shift
		end
		parts[i] = q
	end
	out.parts = parts
	if spec.hitPoint then
		out.hitPoint = spec.hitPoint * k
	end
	if spec.hitT then
		out.hitT = spec.hitT * k
	end
	return out
end

-- Joue toutes les animations du vigile et note le repère des pièces du corps à chaque image.
local function recordFrames(src: Model): ({ any }, { string })
	local frames, notes = {}, {}
	local rig = src:Clone()
	local root = rig:FindFirstChild("HumanoidRootPart")
	local hum = rig:FindFirstChildOfClass("Humanoid")
	local animator = hum and hum:FindFirstChildOfClass("Animator")
	local folder = rig:FindFirstChild("Animations")
	if not (root and root:IsA("BasePart") and animator and folder) then
		rig:Destroy()
		table.insert(notes, "contrôle impossible (HumanoidRootPart, Animator ou Animations absent)")
		return frames, notes
	end
	rig.Name = "_RIG_MARGES_VIGILES"
	rig:PivotTo(CFrame.new(PREVIEW_AT + Vector3.new(0, 40, 0)))
	root.Anchored = true
	rig.Parent = workspace
	for _, anim in folder:GetChildren() do
		if anim:IsA("Animation") and anim.AnimationId ~= "" then
			local ok, track = pcall(function()
				return animator:LoadAnimation(anim)
			end)
			if not ok then
				table.insert(notes, `{anim.Name} non chargée`)
				continue
			end
			local t0 = os.clock()
			while track.Length == 0 and os.clock() - t0 < 8 do
				task.wait(0.1)
			end
			track:Play(0, 1, 1)
			animator:StepAnimations(0)
			local n = math.max(1, math.floor(track.Length * 30))
			for f = 0, n do
				track.TimePosition = math.min(track.Length, f / 30)
				animator:StepAnimations(0.0001)
				local cf = {}
				for _, part in rig:GetChildren() do
					if part:IsA("BasePart") then
						cf[part.Name] = part.CFrame
					end
				end
				table.insert(frames, { anim = anim.Name, t = f / 30, cf = cf })
			end
			track:Stop(0)
			animator:StepAnimations(0)
		end
	end
	rig:Destroy()
	return frames, notes
end

-- Marge la plus petite d'un objet tenu (une variante) sur toutes les images.
-- Les points d'un objet qui sont dans la main qui le tient (le poing les cache) ne comptent pas : à PickUp, le poing
-- lui-même descend contre la cuisse (animation, non retouchée) ; l'écart du poing seul est donné à part.
local function evalItem(src: Model, spec, isLamp: boolean, frames): (number, string, number?)
	local rest = src:Clone()
	for _, c in rest:GetChildren() do
		if c.Name == "TOOL_Guard_Flashlight" then
			c:Destroy()
		end
	end
	local s = rest:GetScale()
	local err, item
	if isLamp then
		err, item = addLamp(rest, spec, s)
	else
		err, item = addAccessory(rest, spec, s)
	end
	if err or not item then
		rest:Destroy()
		return -math.huge, err or "objet non construit"
	end
	local mountName = if isLamp then "RightHand" else spec.part
	local mount = rest:FindFirstChild(mountName)
	if not (mount and mount:IsA("BasePart")) then
		rest:Destroy()
		return -math.huge, `pièce {mountName} absente`
	end
	local entries = {}
	for _, d in item:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 then
			table.insert(entries, { rel = mount.CFrame:ToObjectSpace(d.CFrame), pts = samplePoints(d), name = d.Name })
		end
	end
	local isHand = mountName == "RightHand" or mountName == "LeftHand"
	local mountSize = mount.Size
	local handPts = if isHand then samplePoints(mount) else {}
	local sizes = {}
	for _, bn in BODY do
		local b = rest:FindFirstChild(bn)
		if b and b:IsA("BasePart") then
			sizes[bn] = b.Size
		end
	end
	rest:Destroy()
	local best, info = math.huge, "?"
	local handMin: number? = if isHand then math.huge else nil
	for _, fr in frames do
		local m = fr.cf[mountName]
		if m then
			if isHand then
				for _, hp in handPts do
					local wp = m:PointToWorldSpace(hp)
					for _, bn in BODY do
						local bcf, bs = fr.cf[bn], sizes[bn]
						if bcf and bs then
							handMin = math.min(handMin :: number, boxDist(wp, bcf, bs))
						end
					end
				end
			end
			for _, e in entries do
				local cf = m * e.rel
				for _, sp in e.pts do
					local wp = cf:PointToWorldSpace(sp)
					if isHand and boxDist(wp, m, mountSize) < 0.05 then
						continue
					end
					for _, bn in BODY do
						local bcf, bs = fr.cf[bn], sizes[bn]
						if bcf and bs then
							local d = boxDist(wp, bcf, bs)
							if d < best then
								best, info = d, string.format("%s %.2f s, %s/%s", fr.anim, fr.t, e.name, bn)
							end
						end
					end
				end
			end
		end
	end
	return best, info, handMin
end

-- Choisit la variante d'un objet tenu ; renvoie la donnée retenue et la ligne de rapport.
local function chooseItem(src: Model, label: string, spec, isLamp: boolean, frames): (any, string)
	local variants = spec.variants or { {} }
	local bestSpec, bestM, bestInfo, bestI = spec, -math.huge, "?", 0
	local hand: number? = nil
	for i, v in variants do
		local vs = withVariant(spec, v)
		local m, info, h = evalItem(src, vs, isLamp, frames)
		hand = h
		if m > bestM then
			bestSpec, bestM, bestInfo, bestI = vs, m, info, i
		end
		if m >= MARGIN then
			bestSpec, bestM, bestInfo, bestI = vs, m, info, i
			break
		end
	end
	return bestSpec, string.format("  %s : variante %d/%d, marge %.2f (pire : %s)%s", label, bestI, #variants, bestM,
		bestInfo, if bestM < MARGIN then " ← À REVOIR" else "")
		.. (if hand then string.format(" ; poing seul : %.2f%s", hand, if hand < MARGIN then " (animation)" else "") else "")
end

----------------------------------------------------------------------------------------------------------------------
-- Lancement
----------------------------------------------------------------------------------------------------------------------
local assets = ReplicatedStorage:FindFirstChild("Assets")
local guards = assets and assets:FindFirstChild("Guards")
if not guards then
	return "ReplicatedStorage/Assets/Guards introuvable"
end
do
	local found = findLampMesh(guards)
	if not found then
		return "Arrêt, rien n'est changé : aucun Handle MeshPart de lampe du jeu (Assets/Guards/TOOL_Guard_Flashlight ou "
			.. "lampe d'un Guard_Z), indispensable au contrat TOOL_ des lampes à thème"
	end
	LAMP_MESH = found:Clone() -- copie gardée hors du jeu : survit au retrait d'une ancienne lampe
	log(`Handle des lampes à thème : MeshPart copié de {found:GetFullName()}`)
end

local old = workspace:FindFirstChild("_PREVIEW_VIGILES_THEME")
if old then
	old:Destroy()
end
local preview: Folder? = nil
if DRY_RUN or CHECK then
	local f = Instance.new("Folder")
	f.Name = "_PREVIEW_VIGILES_THEME"
	local floor = Instance.new("Part")
	floor.Name = "Floor"
	floor.Anchored = true
	floor.Size = Vector3.new(76, 1, 24)
	floor.CFrame = CFrame.new(PREVIEW_AT - Vector3.new(0, 0.5, 0))
	floor.Color = Color3.fromRGB(120, 120, 128)
	floor.Material = Enum.Material.SmoothPlastic
	floor.Parent = f
	f.Parent = workspace
	preview = f
end

if not DRY_RUN then
	local backups = ServerStorage:FindFirstChild("MapBackups")
	if not backups then
		backups = Instance.new("Folder")
		backups.Name = "MapBackups"
		backups.Parent = ServerStorage
	end
	local name = if ONLY_LAMPS then `Guards_avant_lampes_{DATE}` else `Guards_avant_theme_{DATE}`
	if backups:FindFirstChild(name) then
		log(`sauvegarde gardée : ServerStorage/MapBackups/{name} (déjà là)`)
	else
		local b = Instance.new("Folder")
		b.Name = name
		for gname in THEMES do
			local g = guards:FindFirstChild(gname)
			if g then
				g:Clone().Parent = b
			end
		end
		b.Parent = backups
		log(`sauvegarde : ServerStorage/MapBackups/{name}`)
	end
end

local x = -30
for _, gname in { "Guard_Z1", "Guard_Z2", "Guard_Z3", "Guard_Z4", "Guard_Z5", "Guard_Z6" } do
	local theme = THEMES[gname]
	local src = guards:FindFirstChild(gname)
	if not (src and src:IsA("Model")) then
		log(`{gname} : modèle absent de Assets/Guards`)
		continue
	end
	local hum = src:FindFirstChildOfClass("Humanoid")
	local anims = src:FindFirstChild("Animations")
	local nAnims = if anims then #anims:GetChildren() else 0
	-- tenue des objets tenus : choisie sur les animations du modèle d'origine (avant tout changement)
	local choice, checkLines = {}, {}
	if ONLY_LAMPS and not theme.lamp then
		log(`{gname} ({theme.label}) : lampe du jeu, rien à refaire`)
		continue
	end
	if CHECK then
		local frames, notes = recordFrames(src)
		for _, n in notes do
			table.insert(checkLines, `  {n}`)
		end
		if #frames > 0 then
			for _, acc in theme.accessories do
				if acc.check and not ONLY_LAMPS then
					local spec, line = chooseItem(src, acc.name, acc, false, frames)
					choice[acc.name] = spec
					table.insert(checkLines, line)
				end
			end
			if theme.lamp then
				local spec, line = chooseItem(src, "lampe TOOL_Guard_Flashlight", theme.lamp, true, frames)
				choice.lamp = spec
				table.insert(checkLines, line)
			end
			table.insert(checkLines, `  ({#frames} images contrôlées)`)
		end
	end
	local target = if DRY_RUN then src:Clone() else src
	local errs: { string }
	if ONLY_LAMPS then
		errs = {}
		for _, c in target:GetChildren() do
			if c.Name == "TOOL_Guard_Flashlight" then
				c:Destroy()
			end
		end
		local e = addLamp(target, choice.lamp or theme.lamp, target:GetScale())
		if e then
			table.insert(errs, e)
		end
	else
		errs = applyTheme(target, theme, choice)
	end
	local lampNow = target:FindFirstChild("TOOL_Guard_Flashlight")
	local lampHandle = if lampNow then lampNow:FindFirstChild("Handle") else nil
	if lampNow and not (lampHandle and lampHandle:IsA("MeshPart")) then
		table.insert(errs, "TOOL_Guard_Flashlight.Handle n'est pas un MeshPart (contrat)")
	end
	local nParts = 0
	for _, d in target:GetDescendants() do
		if d:IsA("BasePart") and (d:FindFirstAncestorWhichIsA("Accessory") or d:FindFirstAncestor("TOOL_Guard_Flashlight")) then
			nParts += 1
		end
	end
	log(`{gname} ({theme.label}) : {if DRY_RUN then "aperçu" else "modifié"}, échelle {string.format("%.2f", target:GetScale())}, `
		.. `Humanoid {if hum then "ok" else "ABSENT"}, {nAnims} animations gardées, {nParts} pièces d'accessoires`
		.. (if #errs > 0 then ", ERREURS : " .. table.concat(errs, " ; ") else ""))
	for _, line in checkLines do
		log(line)
	end
	if preview then
		local copy = if DRY_RUN then target else src:Clone()
		local root = copy:FindFirstChild("HumanoidRootPart")
		local h = copy:FindFirstChildOfClass("Humanoid")
		if not (root and root:IsA("BasePart") and h) then
			log(`  {gname} : HumanoidRootPart ou Humanoid absent, pas d'aperçu`)
			continue
		end
		copy:PivotTo(CFrame.new(PREVIEW_AT + Vector3.new(x, h.HipHeight + root.Size.Y / 2, 0)))
		root.Anchored = true
		copy.Parent = preview
		x += 12
	end
end

if not DRY_RUN and preview then
	preview:Destroy()
end
return table.concat(out, "\n")
