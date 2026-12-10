-- Steal a Shop, chef 3D (10/12) : un vigile à thème par zone (Guard_Z1 à Guard_Z6), pour Clément.
-- Clément : « créer des vigiles pour chaque zone. Dans la ville de Noël, il y aura bien sûr le Père Noël qui sera le vigile.
-- Et préhistoire, ce sera un homme de Cro-Magnon avec une grosse massue. » Z6 = Grèce antique (choix de Clément, 10/12).
--   Z1 marché : boucher (tablier rayé, calot, jambon) · Z2 port pirate : capitaine pirate (tricorne, cache-œil, sabre)
--   Z3 Noël : Père Noël (lanterne) · Z4 préhistoire : Cro-Magnon (massue, torche) · Z5 Espace : astronaute (visière dorée)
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
--   de la tête, du buste, du bassin et des jambes. Marge voulue : 0,2 stud (règle anim-tool-body-clearance).
--
-- Attention : tools/clement/guards_builder.luau reconstruit Guard_Z1 à Z6 depuis ses données. Le relancer efface ces
-- thèmes : relancer ce script après lui.

local DRY_RUN = true
local CHECK = true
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
				P("Brim", "Cyl", 0.3, 1.36, 1.36, 0, 0.5, 0, WHITE),
				P("Cap", "Cyl", 0.45, 1.18, 1.18, 0, 0.85, 0.04, RED),
				P("Mid", "Cyl", 0.42, 0.86, 0.86, 0.12, 1.2, 0.08, RED, R(0, 0, -20)),
				P("Tip", "Cyl", 0.4, 0.52, 0.52, 0.38, 1.45, 0.1, RED, R(0, 0, -50)),
				P("Pompom", "Ball", 0.42, 0.42, 0.42, 0.62, 1.58, 0.12, WHITE),
			} },
			{ name = "ACC_Z3_Barbe", part = "Head", attach = "FaceFrontAttachment", type = "Face", parts = {
				P("BeardTop", "Block", 1.08, 0.5, 0.3, 0, -0.36, -0.5, WHITE),
				P("BeardMid", "Ell", 1.12, 0.9, 0.6, 0, -0.72, -0.42, WHITE),
				P("BeardTip", "Ell", 0.72, 0.6, 0.45, 0, -1.08, -0.42, WHITE),
				P("Moustache", "Ell", 0.66, 0.2, 0.18, 0, -0.12, -0.64, WHITE),
				P("CurlL", "Ell", 0.3, 0.16, 0.14, -0.38, -0.05, -0.62, WHITE, R(0, 0, -22)),
				P("CurlR", "Ell", 0.3, 0.16, 0.14, 0.38, -0.05, -0.62, WHITE, R(0, 0, 22)),
				P("BrowL", "Block", 0.3, 0.09, 0.06, -0.24, 0.3, -0.62, WHITE),
				P("BrowR", "Block", 0.3, 0.09, 0.06, 0.24, 0.3, -0.62, WHITE),
				P("Nose", "Ball", 0.22, 0.22, 0.22, 0, 0.03, -0.66, "E8A08A"),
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
				P("Sack", "Ell", 1.5, 1.7, 1.1, 0.25, 0.05, 1.05, "9B6B3D", { mat = "Fabric" }),
				P("Neck", "Cyl", 0.35, 0.5, 0.5, 0.45, 0.95, 1.05, "9B6B3D", { mat = "Fabric" }),
				P("Rope", "Cyl", 0.12, 0.56, 0.56, 0.45, 0.88, 1.05, "E2B13C"),
				P("Gift", "Block", 0.5, 0.5, 0.5, 0.6, 1.18, 1.0, "2E8B3E", R(0, 20, 15)),
				P("Ribbon", "Block", 0.52, 0.12, 0.52, 0.6, 1.18, 1.0, RED, R(0, 20, 15)),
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
		lamp = { origin = Vector3.new(0.12, 0, -0.2), parts = {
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
			Head = "C48A5C", UpperTorso = "8B5E34", LowerTorso = "8B5E34",
			LeftUpperArm = "C48A5C", RightUpperArm = "C48A5C", LeftLowerArm = "C48A5C", RightLowerArm = "C48A5C",
			LeftHand = "C48A5C", RightHand = "C48A5C",
			LeftUpperLeg = "7A5230", RightUpperLeg = "7A5230", LeftLowerLeg = "C48A5C", RightLowerLeg = "C48A5C",
			LeftFoot = "6E4A2C", RightFoot = "6E4A2C",
		},
		accessories = {
			{ name = "ACC_Z4_Cheveux", part = "Head", attach = "HatAttachment", type = "Hat", parts = {
				P("Mop", "Ell", 1.42, 0.85, 1.42, 0, 0.48, 0.06, "3B2414"),
				P("Back", "Block", 1.3, 1.0, 0.45, 0, 0.0, 0.48, "3B2414"),
				P("Fringe", "Block", 1.2, 0.2, 0.2, 0, 0.44, -0.58, "3B2414"),
				P("Spike", "Block", 0.3, 0.4, 0.3, -0.45, 0.85, 0, "3B2414", R(0, 0, 25)),
				P("Spike", "Block", 0.3, 0.4, 0.3, 0.45, 0.85, 0, "3B2414", R(0, 0, -25)),
				P("Spike", "Block", 0.3, 0.4, 0.3, 0, 0.92, -0.2, "3B2414", R(20, 0, 0)),
				P("Spike", "Block", 0.3, 0.4, 0.3, 0.1, 0.9, 0.35, "3B2414", R(-20, 0, 0)),
			} },
			{ name = "ACC_Z4_Visage", part = "Head", attach = "FaceFrontAttachment", type = "Face", parts = {
				P("Brow", "Block", 1.0, 0.16, 0.16, 0, 0.28, -0.62, "2A1A10"),
				P("Beard", "Block", 1.1, 0.5, 0.32, 0, -0.4, -0.48, "3B2414"),
				P("BeardLow", "Ell", 1.0, 0.7, 0.5, 0, -0.72, -0.42, "3B2414"),
				P("Nose", "Ell", 0.3, 0.24, 0.24, 0, 0.0, -0.66, "B57A4E"),
			} },
			{ name = "ACC_Z4_Peau", part = "UpperTorso", attach = "BodyFrontAttachment", type = "Front", parts = {
				P("Strap", "Block", 0.45, 1.9, 1.08, -0.25, 0.1, 0, "6B4423", R(0, 0, -30)),
				P("Spot", "Block", 0.3, 0.22, 0.05, 0.45, -0.2, -0.53, "5C3A1E"),
				P("Spot", "Block", 0.26, 0.2, 0.05, -0.55, -0.55, -0.53, "5C3A1E"),
				P("Spot", "Block", 0.3, 0.22, 0.05, 0.3, 0.2, 0.53, "5C3A1E"),
				P("Cord", "Block", 1.1, 0.05, 0.05, 0, 0.72, -0.54, "3B2414"),
				P("Tooth", "Block", 0.12, 0.22, 0.08, -0.36, 0.6, -0.55, "F2EAD8", R(0, 0, 12)),
				P("Tooth", "Block", 0.12, 0.24, 0.08, -0.18, 0.58, -0.56, "F2EAD8", R(0, 0, 6)),
				P("Tooth", "Block", 0.14, 0.28, 0.08, 0, 0.56, -0.57, "F2EAD8"),
				P("Tooth", "Block", 0.12, 0.24, 0.08, 0.18, 0.58, -0.56, "F2EAD8", R(0, 0, -6)),
				P("Tooth", "Block", 0.12, 0.22, 0.08, 0.36, 0.6, -0.55, "F2EAD8", R(0, 0, -12)),
			} },
			{ name = "ACC_Z4_Pagne", part = "LowerTorso", attach = "WaistCenterAttachment", type = "Waist", parts = {
				P("Belt", "Block", 2.04, 0.18, 1.08, 0, 0.12, 0, "5C3A1E"),
				P("Hem", "Block", 0.4, 0.5, 0.06, -0.8, -0.35, -0.55, "7A5230", R(0, 0, 8)),
				P("Hem", "Block", 0.4, 0.42, 0.06, -0.4, -0.31, -0.55, "6B4423", R(0, 0, -8)),
				P("Hem", "Block", 0.4, 0.52, 0.06, 0, -0.36, -0.55, "7A5230", R(0, 0, 6)),
				P("Hem", "Block", 0.4, 0.42, 0.06, 0.4, -0.31, -0.55, "6B4423", R(0, 0, -6)),
				P("Hem", "Block", 0.4, 0.5, 0.06, 0.8, -0.35, -0.55, "7A5230", R(0, 0, -8)),
				P("Hem", "Block", 0.4, 0.5, 0.06, -0.8, -0.35, 0.55, "7A5230", R(0, 0, -8)),
				P("Hem", "Block", 0.4, 0.42, 0.06, -0.4, -0.31, 0.55, "6B4423", R(0, 0, 8)),
				P("Hem", "Block", 0.4, 0.52, 0.06, 0, -0.36, 0.55, "7A5230", R(0, 0, -6)),
				P("Hem", "Block", 0.4, 0.42, 0.06, 0.4, -0.31, 0.55, "6B4423", R(0, 0, 6)),
				P("Hem", "Block", 0.4, 0.5, 0.06, 0.8, -0.35, 0.55, "7A5230", R(0, 0, 8)),
			} },
			-- Grosse massue en main gauche : de la main vers l'avant, le bas et l'extérieur (loin des jambes).
			{ name = "ACC_Z4_Massue", part = "LeftHand", attach = "LeftGripAttachment", type = "Front",
				axis = { origin = Vector3.new(0, -0.15, 0), dir = Vector3.new(-0.22, -0.5, -0.84) }, check = true, parts = {
				axial("Grip", "Cyl", 1.3, 0.26, 0.4, "8A5A2B", { mat = "Wood" }),
				axial("Wrap", "Cyl", 0.5, 0.3, 0.1, "5C3618", { mat = "Fabric" }),
				axial("Head", "Ell", 1.5, 0.95, 1.65, "7A4A22", { mat = "Wood" }),
				P("Knot", "Ell", 0.3, 0.25, 0.25, 0, 0, 0, "5C3618", { t = 1.45, radial = Vector3.new(0.42, 0.1, 0) }),
				P("Knot", "Ell", 0.3, 0.25, 0.25, 0, 0, 0, "5C3618", { t = 1.85, radial = Vector3.new(-0.3, 0.32, 0) }),
				P("Knot", "Ell", 0.28, 0.22, 0.22, 0, 0, 0, "5C3618", { t = 2.05, radial = Vector3.new(0.1, -0.4, 0) }),
			} },
		},
		-- Torche enflammée en main droite, vers le haut et l'avant (lampe du vigile, lue par Guard/Flashlight).
		lamp = { axis = { origin = Vector3.new(0, -0.15, 0), dir = Vector3.new(0.12, 0.62, -0.78) }, parts = {
			axial("Handle", "Cyl", 1.5, 0.2, 0.35, "6E4A2C", { mat = "Wood" }),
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
			Head = "E8B894", UpperTorso = "F2F2F2", LowerTorso = "2B3A55",
			LeftUpperArm = "F2F2F2", RightUpperArm = "F2F2F2", LeftLowerArm = "E8B894", RightLowerArm = "E8B894",
			LeftHand = "E8B894", RightHand = "E8B894",
			LeftUpperLeg = "2B3A55", RightUpperLeg = "2B3A55", LeftLowerLeg = "2B3A55", RightLowerLeg = "2B3A55",
			LeftFoot = "1E1E22", RightFoot = "1E1E22",
		},
		accessories = {
			{ name = "ACC_Z1_Calot", part = "Head", attach = "HatAttachment", type = "Hat", parts = {
				P("Band", "Cyl", 0.22, 1.24, 1.24, 0, 0.5, 0, WHITE),
				P("Top", "Block", 0.75, 0.36, 1.26, 0, 0.68, 0, WHITE),
			} },
			{ name = "ACC_Z1_Visage", part = "Head", attach = "FaceFrontAttachment", type = "Face", parts = {
				P("Moustache", "Ell", 0.72, 0.2, 0.18, 0, -0.12, -0.64, "4A3220"),
				P("BrowL", "Block", 0.3, 0.1, 0.06, -0.24, 0.3, -0.62, "4A3220"),
				P("BrowR", "Block", 0.3, 0.1, 0.06, 0.24, 0.3, -0.62, "4A3220"),
			} },
			{ name = "ACC_Z1_Tablier", part = "UpperTorso", attach = "BodyFrontAttachment", type = "Front", parts = {
				P("Bib", "Block", 1.3, 1.1, 0.06, 0, -0.22, -0.54, "2F5FA8"),
				P("Stripe", "Block", 0.12, 1.1, 0.07, -0.45, -0.22, -0.545, WHITE),
				P("Stripe", "Block", 0.12, 1.1, 0.07, -0.15, -0.22, -0.545, WHITE),
				P("Stripe", "Block", 0.12, 1.1, 0.07, 0.15, -0.22, -0.545, WHITE),
				P("Stripe", "Block", 0.12, 1.1, 0.07, 0.45, -0.22, -0.545, WHITE),
				P("StrapL", "Block", 0.12, 0.5, 0.06, -0.45, 0.55, -0.53, "2F5FA8"),
				P("StrapR", "Block", 0.12, 0.5, 0.06, 0.45, 0.55, -0.53, "2F5FA8"),
				P("Stain", "Block", 0.22, 0.16, 0.075, 0.3, -0.45, -0.55, "8B1A1A"),
			} },
			{ name = "ACC_Z1_TablierBas", part = "LowerTorso", attach = "WaistCenterAttachment", type = "Waist", parts = {
				P("Tie", "Block", 2.04, 0.12, 1.08, 0, 0.1, 0, WHITE),
				P("Skirt", "Block", 1.5, 0.9, 0.06, 0, -0.4, -0.56, "2F5FA8"),
				P("Stripe", "Block", 0.12, 0.9, 0.07, -0.45, -0.4, -0.565, WHITE),
				P("Stripe", "Block", 0.12, 0.9, 0.07, -0.15, -0.4, -0.565, WHITE),
				P("Stripe", "Block", 0.12, 0.9, 0.07, 0.15, -0.4, -0.565, WHITE),
				P("Stripe", "Block", 0.12, 0.9, 0.07, 0.45, -0.4, -0.565, WHITE),
				P("Ham", "Ell", 0.5, 0.7, 0.45, 0.55, -0.25, 0.62, "B5523B"),
				P("HamBone", "Cyl", 0.3, 0.12, 0.12, 0.55, 0.18, 0.62, "F2EAD8"),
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
				P("Brim", "Cyl", 0.12, 1.9, 1.9, 0, 0.5, 0, "1A1A1E"),
				P("Crown", "Cyl", 0.45, 1.2, 1.2, 0, 0.75, 0, "1A1A1E"),
				P("FlapR", "Block", 1.25, 0.42, 0.1, 0.65, 0.72, -0.375, "1A1A1E", R(0, -60, 0)),
				P("FlapL", "Block", 1.25, 0.42, 0.1, -0.65, 0.72, -0.375, "1A1A1E", R(0, 60, 0)),
				P("FlapB", "Block", 1.25, 0.42, 0.1, 0, 0.72, 0.75, "1A1A1E", R(0, 180, 0)),
				P("TrimR", "Block", 1.27, 0.06, 0.12, 0.65, 0.94, -0.375, "D4A52A", R(0, -60, 0)),
				P("TrimL", "Block", 1.27, 0.06, 0.12, -0.65, 0.94, -0.375, "D4A52A", R(0, 60, 0)),
				P("TrimB", "Block", 1.27, 0.06, 0.12, 0, 0.94, 0.75, "D4A52A", R(0, 180, 0)),
				P("Skull", "Block", 0.24, 0.24, 0.05, 0, 0.8, -0.61, "F2F2F2"),
				P("BoneA", "Block", 0.4, 0.06, 0.05, 0, 0.66, -0.61, "F2F2F2", R(0, 0, 30)),
				P("BoneB", "Block", 0.4, 0.06, 0.05, 0, 0.66, -0.61, "F2F2F2", R(0, 0, -30)),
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
				axis = { origin = Vector3.new(0, -0.15, 0), dir = Vector3.new(-0.22, -0.5, -0.84) }, check = true, parts = {
				axial("Grip", "Cyl", 0.45, 0.16, 0.05, "3B2414"),
				P("Guard", "Block", 0.08, 0.5, 0.36, 0, 0, 0, "D4A52A", { t = 0.32, mat = "Metal" }),
				P("Blade", "Block", 2.0, 0.24, 0.06, 0, 0, 0, "C9CED6", { t = 1.35, mat = "Metal" }),
				P("Pommel", "Ball", 0.2, 0.2, 0.2, 0, 0, 0, "D4A52A", { t = -0.2, mat = "Metal" }),
			} },
		},
		-- Lanterne de navire en laiton, tenue par son anneau devant la main droite.
		lamp = { origin = Vector3.new(0.12, 0, -0.2), parts = {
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
				P("Shell", "Ball", 1.62, 1.62, 1.62, 0, 0.06, 0, "F5F5F5"),
				P("Visor", "Ell", 1.1, 0.86, 0.5, 0, 0.08, -0.6, "C9A227", { refl = 0.35 }),
				P("VisorRim", "Ell", 1.2, 0.96, 0.44, 0, 0.08, -0.56, "BFBFBF"),
				P("Lamp", "Cyl", 0.12, 0.2, 0.2, 0.62, 0.45, -0.35, "FFFFFF", { neon = true }),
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
				P("Pack", "Block", 1.5, 1.6, 0.6, 0, 0, 0.82, "E6E6E6"),
				P("TankL", "Cyl", 1.3, 0.36, 0.36, -0.45, 0, 1.18, "BFBFBF", { mat = "Metal" }),
				P("TankR", "Cyl", 1.3, 0.36, 0.36, 0.45, 0, 1.18, "BFBFBF", { mat = "Metal" }),
				P("Panel", "Block", 0.5, 0.3, 0.05, 0, 0.55, 1.14, "2F6FD6"),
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
				P("Helmet", "Ball", 1.42, 1.42, 1.42, 0, 0.08, 0, "B07A2A", { mat = "Metal" }),
				P("SlitH", "Block", 0.72, 0.14, 0.08, 0, 0.14, -0.7, "141414"),
				P("SlitV", "Block", 0.18, 0.6, 0.08, 0, -0.14, -0.7, "141414"),
				P("CrestBase", "Block", 0.3, 0.12, 1.4, 0, 0.78, 0, "B07A2A", { mat = "Metal" }),
				P("Crest", "Block", 0.22, 0.55, 1.7, 0, 1.08, 0.05, "C8102E", { mat = "Fabric" }),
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
				P("Cape", "Block", 1.9, 2.6, 0.08, 0, -0.55, 0.58, "A8201A", { mat = "Fabric" }),
			} },
			{ name = "ACC_Z6_Lance", part = "UpperTorso", attach = "BodyBackAttachment", type = "Back",
				axis = { origin = Vector3.new(0.6, -1.6, 0.85), dir = Vector3.new(-0.35, 1, 0) }, parts = {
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
			{ name = "ACC_Z6_Bouclier", part = "LeftLowerArm", attach = "LeftElbowRigAttachment", type = "Front", check = true, parts = {
				P("Disc", "Cyl", 0.14, 2.2, 2.2, -0.62, -0.1, 0, "B07A2A", { flat = true, mat = "Metal" }),
				P("Inner", "Cyl", 0.16, 1.5, 1.5, -0.63, -0.1, 0, "A8201A", { flat = true }),
				P("LambdaA", "Block", 0.04, 0.85, 0.12, -0.72, -0.1, -0.15, "F2E6C8", R(-20, 0, 0)),
				P("LambdaB", "Block", 0.04, 0.85, 0.12, -0.72, -0.1, 0.15, "F2E6C8", R(20, 0, 0)),
			} },
		},
		lamp = { axis = { origin = Vector3.new(0, -0.15, 0), dir = Vector3.new(0.12, 0.62, -0.78) }, parts = {
			axial("Handle", "Cyl", 1.5, 0.18, 0.35, "B07A2A", { mat = "Metal" }),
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
	return nil
end

local function addLamp(model: Model, lamp, s: number): string?
	local hand = model:FindFirstChild("RightHand")
	if not (hand and hand:IsA("BasePart")) then
		return "lampe : RightHand absente"
	end
	local frame = if lamp.origin then hand.CFrame * CFrame.new(lamp.origin * s) else hand.CFrame
	local torch = Instance.new("Model")
	torch.Name = "TOOL_Guard_Flashlight"
	local handle: BasePart? = nil
	for i, p in lamp.parts do
		local part = newPart(p, s, i == 1)
		part.CFrame = placeOf(p, frame, s, lamp.axis)
		if i == 1 then
			handle = part
		else
			weldTo(part, handle :: BasePart, "LampPartWeld")
		end
		part.Parent = torch
	end
	local h = handle :: BasePart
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
	return nil
end

local function applyTheme(model: Model, theme): { string }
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
		local e = addAccessory(model, acc, s)
		if e then
			table.insert(errs, e)
		end
	end
	if theme.lamp then
		local e = addLamp(model, theme.lamp, s)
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
-- Contrôle des marges pendant les animations (copie dans Workspace, Edit, sans Play)
----------------------------------------------------------------------------------------------------------------------
local BODY = { "Head", "UpperTorso", "LowerTorso", "LeftUpperLeg", "LeftLowerLeg", "RightUpperLeg", "RightLowerLeg" }

local function boxDist(p: Vector3, b: BasePart): number
	local q = b.CFrame:PointToObjectSpace(p)
	local h = b.Size / 2
	local d = Vector3.new(math.max(math.abs(q.X) - h.X, 0), math.max(math.abs(q.Y) - h.Y, 0), math.max(math.abs(q.Z) - h.Z, 0))
	if d.Magnitude > 0 then
		return d.Magnitude
	end
	return -math.min(h.X - math.abs(q.X), h.Y - math.abs(q.Y), h.Z - math.abs(q.Z))
end

local function samplePoints(part: BasePart): { Vector3 }
	local pts = {}
	local h = part.Size * 0.85 / 2
	local round = part.Shape ~= Enum.PartType.Block or part:FindFirstChildOfClass("SpecialMesh") ~= nil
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

local function checkModel(copy: Model, theme): string
	local hum = copy:FindFirstChildOfClass("Humanoid")
	local animator = hum and hum:FindFirstChildOfClass("Animator")
	local folder = copy:FindFirstChild("Animations")
	if not (animator and folder) then
		return "contrôle impossible (Animator ou Animations absent)"
	end
	local held = {}
	for _, d in copy:GetDescendants() do
		if d:IsA("BasePart") then
			local a = d:FindFirstAncestorWhichIsA("Accessory")
			local inTool = d:FindFirstAncestor("TOOL_Guard_Flashlight") ~= nil
			local checked = false
			for _, acc in theme.accessories do
				if acc.check and a and a.Name == acc.name then
					checked = true
				end
			end
			if inTool or checked then
				table.insert(held, { part = d, pts = samplePoints(d) })
			end
		end
	end
	local res = {}
	for _, anim in folder:GetChildren() do
		if anim:IsA("Animation") and anim.AnimationId ~= "" then
			local ok, track = pcall(function()
				return animator:LoadAnimation(anim)
			end)
			if not ok then
				table.insert(res, `{anim.Name} : non chargée`)
				continue
			end
			local t0 = os.clock()
			while track.Length == 0 and os.clock() - t0 < 8 do
				task.wait(0.1)
			end
			track:Play(0, 1, 1)
			animator:StepAnimations(0)
			local best, at, who = math.huge, 0, "?"
			local n = math.max(1, math.floor(track.Length * 30))
			for f = 0, n do
				track.TimePosition = math.min(track.Length, f / 30)
				animator:StepAnimations(0.0001)
				for _, e in held do
					for _, sp in e.pts do
						local wp = e.part.CFrame:PointToWorldSpace(sp)
						for _, bn in BODY do
							local b = copy:FindFirstChild(bn)
							if b and b:IsA("BasePart") then
								local d = boxDist(wp, b)
								if d < best then
									best, at, who = d, f / 30, `{e.part.Name}/{bn}`
								end
							end
						end
					end
				end
			end
			track:Stop(0)
			animator:StepAnimations(0)
			table.insert(res, string.format("%s %.2f (%.2f s, %s)%s", anim.Name, best, at, who,
				if best < MARGIN then " ← À REVOIR" else ""))
		end
	end
	return table.concat(res, " | ")
end

----------------------------------------------------------------------------------------------------------------------
-- Lancement
----------------------------------------------------------------------------------------------------------------------
local assets = ReplicatedStorage:FindFirstChild("Assets")
local guards = assets and assets:FindFirstChild("Guards")
if not guards then
	return "ReplicatedStorage/Assets/Guards introuvable"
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
	local name = `Guards_avant_theme_{DATE}`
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
	local target = if DRY_RUN then src:Clone() else src
	local errs = applyTheme(target, theme)
	local nParts = 0
	for _, d in target:GetDescendants() do
		if d:IsA("BasePart") and (d:FindFirstAncestorWhichIsA("Accessory") or d:FindFirstAncestor("TOOL_Guard_Flashlight")) then
			nParts += 1
		end
	end
	log(`{gname} ({theme.label}) : {if DRY_RUN then "aperçu" else "modifié"}, échelle {string.format("%.2f", target:GetScale())}, `
		.. `Humanoid {if hum then "ok" else "ABSENT"}, {nAnims} animations gardées, {nParts} pièces d'accessoires`
		.. (if #errs > 0 then ", ERREURS : " .. table.concat(errs, " ; ") else ""))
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
		if CHECK then
			log(`  marges ({gname}) : {checkModel(copy, theme)}`)
		end
		x += 12
	end
end

if not DRY_RUN and preview then
	preview:Destroy()
end
return table.concat(out, "\n")
