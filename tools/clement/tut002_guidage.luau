--!nonstrict
-- tut002_guidage.luau (TUT-002, liaison L-878 : « le tuto est refait, visuels du nouveau guidage »).
-- v5.1 (13/12 nuit, VALIDÉE : TUT-002.md section v5 ; planche docs/claude/tuto/TUT-002_v5_1_planche.jpg) : V51 = true. Voile sombre 0,22 écrit dans
--   UI_TutorialFocus.Focus.Veil (le rectangle Focus.Ring ne change pas) ; flèche rouge PNG UI_Tuto_ArrowRed (Decal 108657823130433, image
--   101161860039872) sur EdgeArrow (carré, +90 degrés) et sur PointerArrow (nouveau : flèche qui pointe la cible, pointe vers le bas) ; GroundArrow
--   (nouveau : le chevron jaune FX_Tutorial_Arrow_B, 71395170386812, aplati à 60 %, cloné par le code une fois par marque : la ligne au sol) ; plus de
--   bouton SKIP (retiré s'il existe, jamais construit) ; NON construits en v5.1 : BB_TutorialTarget (coins dorés), BB_TutorialGoal, BB_YourShop,
--   FX_Tutorial_Chevrons, Steps, HandClick (ils restent tels quels dans le jeu : le code les coupe ; V51 = false les reconstruit comme en v4).
-- v2 (13/12, après le refus « trop IA » de Clément) : main au choix (gant de voleur ou blocs d'avatar), quatre coins dorés
-- de même lumière, anneau de maintien SUR la caisse, cadenas qui s'ouvre, ventouse en vrai rendu (icône du jeu si elle
-- existe), enseigne sur une plaque, chevrons larges et plats, ombre de la consigne.
-- Maquette Figma « Steal a Shop — UI », page Actuel, sections « TUT-002 (13/12) » (893:4549) et « TUT-002 v2 (13/12) » (919:4549).
-- À lancer en Edit par l'exécutant Studio, dans le LAB (ou le DEV), jamais le TEST. NON LANCÉ à l'écriture de ce fichier.
--
-- Ce que le script pose (les NOMS de L-878, aucun nom inventé hors des enfants utiles) :
--   StarterGui/UI_TutorialObjective (ScreenGui, éteint, DisplayOrder 70) :
--       Root (plein écran, transparent) > ObjectiveLabel, CheckIcon, EdgeArrow, ProgressBar > Fill
--   StarterGui/UI_TutorialGesture (ScreenGui, éteint, DisplayOrder 72, laisse passer les clics) :
--       Root (plein écran) > Hand, HandClick (facultatif), Cursor, HoldRing, Steps
--   ReplicatedStorage/Assets/UI :
--       BB_TutorialTarget : CornerTL, CornerTR, CornerBL, CornerBR (les quatre coins dorés)
--       BB_TutorialLock   : LockIcon, TimerLabel
--       BB_TutorialGoal   : ToolIcon, AmountLabel, ProgressBar > Fill, NextLabel (+ Card, le fond de la carte)
--       BB_YourShop       : Title (+ Plate, la plaque qui sert de support)
--   ReplicatedStorage/Assets/FX :
--       FX_Tutorial_Chevrons : Model, Root (PrimaryPart invisible) + Chevron_1 (le plus loin, vers la cible) à Chevron_3
--
-- Version GRISE (STYLE = false) : les bons noms, les tailles en Scale + UIAspectRatioConstraint, TextScaled + TextWrapped,
-- les images remplacées par un fond gris ; AUCUNE couleur de l'habillage.
-- Habillage (STYLE = true, à lancer APRÈS le oui de Clément sur la maquette) : police GothamBlack (Luckiest Guy pour YOUR SHOP),
-- blanc + contour #05091A (UIStroke ScaledSize 0,09, jointure arrondie), or #FFD91C, barres à coins droits (fond bleu nuit,
-- remplissage vert lime plus clair en haut), carte du billboard en dégradé bleu nuit, chevrons en voxels or à contour #040435.
-- Les images viennent de IMAGES (ID des Decals publiés au nom du groupe, 0 = pas publié : l'élément reste gris).
-- v4 (13/12, critique ChatGPT v3 appliquée) : main SANS pouce (bord gauche droit), coins plus simples (bouts carrés, contour continu),
-- cadenas à ombrage simple (40 x 44 px, secondes 22 px), anneau 68 px (piste 9, remplissage 6), carte du billboard 170 x 62 px,
-- enseigne plus étroite (≈ 85 % de la porte), PLUS DE SEMELLES : l'image de Steps devient trois chevrons (même langage que
-- FX_Tutorial_Chevrons ; le nom Steps ne change pas), chevrons 2,6 x 1,2 stud espacés de 1,8. Textes : voir SITUATIONS plus bas.
-- v3 : UNE seule main partout (la main classique du curseur de lien, UI_Tuto_HandCursor) : Hand (tactile) et Cursor (PC) portent la même image ; HandClick (facultatif) porte la version clic. HAND = "HandGlove" remet le gant, gardé en réserve.
-- Aucun Highlight, aucune forme Neon, aucun Script laissé.
--
-- DRY_RUN = true : travaille sur des COPIES dans ServerStorage/_TMP_TUT002 (détruit à la fin) et dit ce qu'il ferait ;
-- rien n'est écrit dans StarterGui ni dans ReplicatedStorage. Rejouable (ne recrée que ce qui manque, ne remet que ce qui
-- diffère ; seul FX_Tutorial_Chevrons est reconstruit à chaque passage).
-- Sauvegarde (hors DRY_RUN) : ServerStorage/MapBackups/<date>_UI_TUT002_avant (copies de ce qui existe déjà sous ces noms).

local DRY_RUN = true
local STYLE = false
local V51 = true -- v5.1 validée (13/12 nuit) : ni coins dorés, ni Goal, ni YourShop, ni chevrons empilés, ni Steps, ni HandClick, ni SKIP
local VEIL_TRANSPARENCY = 0.22 -- UI_TutorialFocus.Focus.Veil : #05091A à 78 % (avant 0,42)
local DATE = "2026-12-13"

-- Les situations du tuto et leurs consignes (anglais, majuscules, 6 mots au plus) : PROPOSITIONS, le code choisit.
-- Ce tableau n'est qu'une liste (le script ne pose aucun texte de situation ; ObjectiveLabel reçoit « OBJECTIVE » en repli gris).
local SITUATIONS = {
	A = "KEEP HITTING THE GLASS", -- vitre : 4 coins dorés + main au clic
	B = "HOLD TO OPEN THE BOX", -- caisse : coins + anneau de maintien SUR la caisse, la main disparaît à l'appui
	C = "WAIT FOR IT TO UNLOCK", -- antivol, phase PASSIVE, objet posé SUR LE SOL : ni main ni coins ; secondes seules si le badge d'antivol du jeu se voit déjà, sinon BB_TutorialLock (cadenas + secondes)
	D1 = "STEP ON THE GREEN PAD", -- plaque d'encaissement : coins sur son périmètre + chevrons posés jusqu'au bord de la plaque
	D2 = "COLLECT MORE CASH", -- après l'encaissement : BB_TutorialGoal 170 x 62 px, 24 à 28 px au-dessus de la plaque
	E = "GO TO YOUR SHOP", -- boutique : BB_YourShop + 3 chevrons de joueur vers la porte
}

-- ID d'IMAGE (Texture des Decals publiés le 13/12, lue par LoadAsset ; un ID de Decal donne une image vide). Decals : Icons/Tuto_2026-12-13/icones_tuto_ids.csv.
local HAND = "HandCursor" -- main classique du curseur de lien (v3) ; "HandGlove" = gant de voleur, gardé en réserve (dossier _reserve)
local TIPS = { -- bout du doigt dans l'image carrée : le code pose Hand.Position sur le point visé, AnchorPoint = ce point
	HandCursor = Vector2.new(0.438, 0.285),
	HandCursorClick = Vector2.new(0.433, 0.333),
	HandGlove = Vector2.new(0.272, 0.229),
}
local IMAGES = {
	HandCursor = 72557145395913, -- UI_Tuto_HandCursor.png (repos : tactile ET PC)
	HandCursorClick = 140200807698707, -- UI_Tuto_HandCursorClick.png (clic : légèrement enfoncée, petits traits d'impact)
	HandGlove = 0, -- réserve
	Steps = 78175466565072, -- UI_Icon_Tuto_Steps.png : v4 = trois chevrons (plus de semelles), repli écran de FX_Tutorial_Chevrons
	EdgeArrow = 126678153641140, -- v5.1 : n'est plus utilisée (remplacée par ArrowRed)
	ArrowRed = 101161860039872, -- v5.1 : UI_Tuto_ArrowRed.png (image ; le Decal est 108657823130433), flèche rouge #FF2834 à contour #040435, pointe vers le haut
	GroundArrowImage = 71395170386812, -- FX_Tutorial_Arrow_B (chevron jaune à contour, déjà publié)
	Check = 0, -- PNG en _reserve : la coche n'est montrée dans aucune vue v4 ; CheckIcon reste gris tant qu'elle n'est pas décidée
	LockClosed = 125374493717943,
	LockOpen = 130618930545293,
	RingTrack = 89807352994047,
	RingFill = 130199265052240,
	CornerTL = 123423423404689, -- les quatre coins sont quatre images (même lumière : le reflet reste en haut à gauche), pas une image tournée
	CornerTR = 122772557667554,
	CornerBL = 100999916423681,
	CornerBR = 130216463985652,
	PlungerRender = 111759186131217, -- repli seulement : le script prend d'abord Assets/Icons/ICON_TOOL_Plunger si elle existe
}

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local OBJECTIVE_SCREEN = "UI_TutorialObjective"
local GESTURE_SCREEN = "UI_TutorialGesture"
local BILLBOARDS = { "BB_TutorialTarget", "BB_TutorialLock", "BB_TutorialGoal", "BB_YourShop" }
local CHEVRONS = "FX_Tutorial_Chevrons"

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

assert(RunService:IsEdit(), "tut002_guidage : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`tut002_guidage : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

local INK = Color3.fromHex("#05091A")
local NAVY = Color3.fromHex("#040435")
local GOLD = Color3.fromHex("#FFD91C")
local WHITE = Color3.fromRGB(255, 255, 255)
local LIME = Color3.fromHex("#8DFF2A")
local GREY = Color3.fromRGB(128, 128, 128)

local changes = {}
local function note(message)
	table.insert(changes, message)
end

-- Écrit une propriété seulement si elle diffère (et la note).
local function set(inst, prop, value)
	if inst[prop] ~= value then
		inst[prop] = value
		note(`{inst.Name}.{prop}`)
	end
end

-- Crée l'enfant s'il manque (retourne l'enfant et s'il vient d'être créé).
local function ensure(parent, class, name)
	local found = parent:FindFirstChild(name)
	if found ~= nil and found.ClassName == class then
		return found, false
	end
	if found ~= nil then
		found:Destroy()
		note(`remplacé (mauvaise classe) : {parent.Name}.{name}`)
	end
	local inst = Instance.new(class)
	inst.Name = name
	inst.Parent = parent
	note(`créé : {parent.Name}.{name} ({class})`)
	return inst, true
end

local function imageOf(key)
	local id = IMAGES[key]
	if id ~= nil and id ~= 0 then
		return "rbxassetid://" .. tostring(id)
	end
	return ""
end

-- Image : habillage + ID publié, sinon un fond gris (le nom est là, le dessin viendra).
local function paintImage(label, key)
	local image = if STYLE then imageOf(key) else ""
	set(label, "Image", image)
	set(label, "ScaleType", Enum.ScaleType.Fit)
	if image ~= "" then
		set(label, "BackgroundTransparency", 1)
	else
		set(label, "BackgroundColor3", GREY)
		set(label, "BackgroundTransparency", 0.45)
	end
	set(label, "BorderSizePixel", 0)
end

local function aspect(inst, ratio)
	local c = ensure(inst, "UIAspectRatioConstraint", "Aspect")
	set(c, "AspectRatio", ratio)
	set(c, "DominantAxis", Enum.DominantAxis.Height)
end

local function textBase(label, text)
	set(label, "BackgroundTransparency", 1)
	set(label, "TextScaled", true)
	set(label, "TextWrapped", true)
	set(label, "Text", text)
	set(label, "BorderSizePixel", 0)
end

-- Habillage d'un texte : GothamBlack, contour arrondi en ScaledSize 0,09 (jamais 1,4 : ce serait un pavé noir).
local function textStyle(label, color, minSize, maxSize, font)
	local limit = ensure(label, "UITextSizeConstraint", "SizeLimit")
	set(limit, "MinTextSize", minSize)
	set(limit, "MaxTextSize", maxSize)
	if not STYLE then
		return
	end
	set(label, "Font", font or Enum.Font.GothamBlack)
	set(label, "TextColor3", color)
	local stroke = ensure(label, "UIStroke", "Contour")
	set(stroke, "StrokeSizingMode", Enum.StrokeSizingMode.ScaledSize)
	set(stroke, "Thickness", 0.09)
	set(stroke, "Color", INK)
	set(stroke, "LineJoinMode", Enum.LineJoinMode.Round)
end

-- Barre de progression, coins DROITS (règle du 13/12) : piste #090C20, bord #040435, remplissage en dégradé #B0FF45 -> #62DD00.
local function buildBar(parent, anchor, position, size, minSize, maxSize)
	local bar = ensure(parent, "Frame", "ProgressBar")
	set(bar, "AnchorPoint", anchor)
	set(bar, "Position", position)
	set(bar, "Size", size)
	set(bar, "BorderSizePixel", 0)
	if minSize ~= nil then
		local limit = ensure(bar, "UISizeConstraint", "SizeLimit")
		set(limit, "MinSize", minSize)
		set(limit, "MaxSize", maxSize)
	end
	local fill = ensure(bar, "Frame", "Fill")
	set(fill, "Size", UDim2.fromScale(0, 1)) -- la largeur est posée par le code (0 à 1)
	set(fill, "BorderSizePixel", 0)
	local gloss = ensure(fill, "Frame", "Gloss")
	set(gloss, "Size", UDim2.fromScale(1, 0.4))
	set(gloss, "BorderSizePixel", 0)
	if STYLE then
		set(bar, "BackgroundColor3", Color3.fromHex("#090C20"))
		set(bar, "BackgroundTransparency", 0)
		local stroke = ensure(bar, "UIStroke", "Bord")
		set(stroke, "StrokeSizingMode", Enum.StrokeSizingMode.ScaledSize)
		set(stroke, "Thickness", 0.09)
		set(stroke, "Color", NAVY)
		set(fill, "BackgroundColor3", WHITE)
		local gradient = ensure(fill, "UIGradient", "Degrade")
		set(gradient, "Color", ColorSequence.new(Color3.fromHex("#B0FF45"), Color3.fromHex("#62DD00")))
		set(gradient, "Rotation", 90)
		set(gloss, "BackgroundTransparency", 1) -- plus de reflet séparé (le dégradé suffit)
	else
		set(bar, "BackgroundColor3", Color3.fromRGB(40, 40, 40))
		set(fill, "BackgroundColor3", GREY)
		set(gloss, "BackgroundTransparency", 1)
	end
	return bar
end

local function screenGui(parent, name, order)
	local gui, created = ensure(parent, "ScreenGui", name)
	if created then
		set(gui, "Enabled", false) -- le code l'allume
		set(gui, "ResetOnSpawn", false)
	end
	set(gui, "DisplayOrder", order)
	set(gui, "IgnoreGuiInset", true)
	set(gui, "ZIndexBehavior", Enum.ZIndexBehavior.Sibling)
	return gui
end

local function fullRoot(gui)
	local root = ensure(gui, "Frame", "Root")
	set(root, "Size", UDim2.fromScale(1, 1))
	set(root, "BackgroundTransparency", 1)
	set(root, "BorderSizePixel", 0)
	set(root, "Active", false) -- ne mange aucun clic
	return root
end

local function billboard(parent, name, size, offset)
	local bb = ensure(parent, "BillboardGui", name)
	set(bb, "Size", size) -- en studs (échelle d'un BillboardGui) ; le code l'ajuste à la cible
	set(bb, "StudsOffsetWorldSpace", offset)
	set(bb, "AlwaysOnTop", true) -- visible à travers la vitre et dans l'ombre du magasin
	set(bb, "LightInfluence", 0)
	set(bb, "MaxDistance", 120)
	set(bb, "Active", false)
	set(bb, "ResetOnSpawn", false)
	return bb
end

-- Racines de travail : l'endroit réel, ou des copies en DRY_RUN.
local guiRoot, uiRoot, fxRoot = StarterGui, nil, nil
local tmp = nil
local assets = ReplicatedStorage:FindFirstChild("Assets")
assert(assets ~= nil, "ReplicatedStorage/Assets introuvable.")
local realUi = assets:FindFirstChild("UI")
local realFx = assets:FindFirstChild("FX")
assert(realUi ~= nil and realFx ~= nil, "Assets/UI ou Assets/FX introuvable : rien n'est créé à leur place.")

if DRY_RUN then
	local old = ServerStorage:FindFirstChild("_TMP_TUT002")
	if old then
		old:Destroy()
	end
	tmp = Instance.new("Folder")
	tmp.Name = "_TMP_TUT002"
	tmp.Parent = ServerStorage
	guiRoot = Instance.new("Folder")
	guiRoot.Name = "StarterGui"
	guiRoot.Parent = tmp
	uiRoot = Instance.new("Folder")
	uiRoot.Name = "UI"
	uiRoot.Parent = tmp
	fxRoot = Instance.new("Folder")
	fxRoot.Name = "FX"
	fxRoot.Parent = tmp
	for _, name in { OBJECTIVE_SCREEN, GESTURE_SCREEN } do
		local src = StarterGui:FindFirstChild(name)
		if src then
			src:Clone().Parent = guiRoot
		end
	end
	for _, name in BILLBOARDS do
		local src = realUi:FindFirstChild(name)
		if src then
			src:Clone().Parent = uiRoot
		end
	end
	local srcFx = realFx:FindFirstChild(CHEVRONS)
	if srcFx then
		srcFx:Clone().Parent = fxRoot
	end
else
	uiRoot = realUi
	fxRoot = realFx
	local backups = ServerStorage:FindFirstChild("MapBackups")
	if backups == nil then
		backups = Instance.new("Folder")
		backups.Name = "MapBackups"
		backups.Parent = ServerStorage
	end
	local backupName = `{DATE}_UI_TUT002_avant`
	if backups:FindFirstChild(backupName) == nil then
		local folder = Instance.new("Folder")
		folder.Name = backupName
		for _, name in { OBJECTIVE_SCREEN, GESTURE_SCREEN } do
			local src = StarterGui:FindFirstChild(name)
			if src then
				src:Clone().Parent = folder
			end
		end
		for _, name in BILLBOARDS do
			local src = realUi:FindFirstChild(name)
			if src then
				src:Clone().Parent = folder
			end
		end
		local srcFx = realFx:FindFirstChild(CHEVRONS)
		if srcFx then
			srcFx:Clone().Parent = folder
		end
		folder.Parent = backups
	end
end

local built = {} -- ce qui a été posé, pour la vérification finale

local ok, err = pcall(function()
	-- 1. UI_TutorialObjective ---------------------------------------------------------------------------------------
	local objective = screenGui(guiRoot, OBJECTIVE_SCREEN, 70)
	table.insert(built, objective)
	local oRoot = fullRoot(objective)

	local label = ensure(oRoot, "TextLabel", "ObjectiveLabel")
	set(label, "AnchorPoint", Vector2.new(0.5, 0.5))
	set(label, "Position", UDim2.fromScale(0.5, 0.13)) -- même place que le texte validé de TUT-001
	set(label, "Size", UDim2.fromScale(0.62, 0.11))
	textBase(label, "OBJECTIVE")
	set(label, "TextXAlignment", Enum.TextXAlignment.Center)
	textStyle(label, WHITE, 18, 56)
	set(label, "ZIndex", 2)
	-- Ombre dure : une copie du texte, #020218 à 30 % de transparence, 3 px plus bas. Facultatif : le code recopie le texte.
	local shadow = ensure(oRoot, "TextLabel", "ObjectiveShadow")
	set(shadow, "AnchorPoint", label.AnchorPoint)
	set(shadow, "Position", UDim2.fromScale(0.5, 0.13 + 0.008))
	set(shadow, "Size", label.Size)
	set(shadow, "ZIndex", 1)
	textBase(shadow, "OBJECTIVE")
	set(shadow, "TextXAlignment", Enum.TextXAlignment.Center)
	set(shadow, "Visible", false)
	local shadowLimit = ensure(shadow, "UITextSizeConstraint", "SizeLimit")
	set(shadowLimit, "MinTextSize", 18)
	set(shadowLimit, "MaxTextSize", 56)
	if STYLE then
		set(shadow, "Font", Enum.Font.GothamBlack)
		set(shadow, "TextColor3", Color3.fromHex("#020218"))
		set(shadow, "TextTransparency", 0.3)
	end

	local check = ensure(oRoot, "ImageLabel", "CheckIcon")
	set(check, "AnchorPoint", Vector2.new(0.5, 0.5))
	set(check, "Position", UDim2.fromScale(0.5, 0.13))
	set(check, "Size", UDim2.fromScale(0.08, 0.16)) -- 53 px de haut sur 844 × 332
	set(check, "Visible", false)
	aspect(check, 1)
	paintImage(check, "Check")

	local edge = ensure(oRoot, "ImageLabel", "EdgeArrow")
	set(edge, "AnchorPoint", Vector2.new(0.5, 0.5))
	set(edge, "Position", UDim2.fromScale(0.96, 0.5)) -- le code le place au bord et le tourne
	set(edge, "Size", UDim2.fromScale(0.07, 0.145)) -- 48 px de haut sur 844 × 332
	set(edge, "Visible", false)
	aspect(edge, if V51 then 1 else 0.88) -- v5.1 : la flèche rouge (PNG carré, pointe vers le haut) : le code ajoute 90 degrés à la rotation
	paintImage(edge, if V51 then "ArrowRed" else "EdgeArrow")

	local bar = buildBar(
		oRoot,
		Vector2.new(0.5, 0),
		UDim2.fromScale(0.5, 0.2),
		UDim2.fromScale(0.36, 0.045),
		Vector2.new(160, 14),
		Vector2.new(520, 24)
	)
	set(bar, "Visible", false) -- tapis et antivol seulement

	-- 2. UI_TutorialGesture -----------------------------------------------------------------------------------------
	local gesture = screenGui(guiRoot, GESTURE_SCREEN, 72)
	table.insert(built, gesture)
	local gRoot = fullRoot(gesture)
	local function gestureItem(name, key, size, ratio)
		local item = ensure(gRoot, "ImageLabel", name)
		set(item, "AnchorPoint", Vector2.new(0.5, 0.5))
		set(item, "Position", UDim2.fromScale(0.5, 0.5)) -- posé par le code, sur la cible ou l'invite native
		set(item, "Size", size)
		set(item, "Visible", false)
		set(item, "Active", false)
		aspect(item, ratio)
		paintImage(item, key)
		return item
	end
	-- Main : l'image est carrée ; AnchorPoint = le bout du doigt, donc Hand.Position = le point visé (≈ 57 px visibles, 88 px d'image).
	local hand = gestureItem("Hand", HAND, UDim2.fromScale(0.226, 0.226), 1) -- 88 px d'image sur 390 px de haut (la main visible fait environ 57 px, sans pouce) ; sur PC 132 px (le code règle)
	set(hand, "AnchorPoint", TIPS[HAND])
	-- Version clic (facultative) : même place, même taille ; le code bascule Hand <-> HandClick au contact, avec son anneau.
	if not V51 then
	local handClick = gestureItem("HandClick", "HandCursorClick", UDim2.fromScale(0.226, 0.226), 1)
	set(handClick, "AnchorPoint", TIPS.HandCursorClick)
	end
	-- PC : la MEME main (plus de flèche) ; le nom Cursor reste, le code lit Cursor au lieu de Hand quand la souris est le dernier appareil.
	local cursor = gestureItem("Cursor", HAND, UDim2.fromScale(0.226, 0.226), 1)
	set(cursor, "AnchorPoint", TIPS[HAND]) -- le bout du doigt est le point visé
	-- Anneau de maintien : 68 px (104 sur PC), piste 9 px, remplissage 6 px ; SUR la caisse, à son point d'interaction (jamais dessous).
	-- La main disparaît dès que l'appui commence (80 ms) ; pas d'anneau à moitié plein avant l'appui ; retour à zéro en 120 ms si on relâche.
	local ring = gestureItem("HoldRing", "RingTrack", UDim2.fromScale(0.174, 0.174), 1)
	local ringFill = ensure(ring, "ImageLabel", "Fill") -- l'anneau doré ; la progression passe par son UIGradient (code), départ à midi, sens horaire
	set(ringFill, "Size", UDim2.fromScale(1, 1))
	set(ringFill, "BackgroundTransparency", 1)
	set(ringFill, "BorderSizePixel", 0)
	set(ringFill, "Image", if STYLE then imageOf("RingFill") else "")
	if not V51 then
	gestureItem("Steps", "Steps", UDim2.fromScale(0.14, 0.14), 1) -- v4 : trois chevrons empilés, pointe vers le haut (repli écran ; en jeu, poser FX_Tutorial_Chevrons au sol jusqu'au bord de la plaque)
	end

	if not V51 then
	-- 3. BB_TutorialTarget : les quatre coins dorés (pièces d'or épaisses) ---------------------------------------------------------------
	local target = billboard(uiRoot, "BB_TutorialTarget", UDim2.fromScale(6, 4), Vector3.zero)
	table.insert(built, target)
	-- Quatre images, pas une image tournée : le reflet reste en haut à gauche sur les quatre coins.
	local corners = {
		{ "CornerTL", Vector2.new(0, 0) },
		{ "CornerTR", Vector2.new(1, 0) },
		{ "CornerBR", Vector2.new(1, 1) },
		{ "CornerBL", Vector2.new(0, 1) },
	}
	for _, c in corners do
		local corner = ensure(target, "ImageLabel", c[1])
		set(corner, "AnchorPoint", c[2])
		set(corner, "Position", UDim2.fromScale(c[2].X, c[2].Y))
		set(corner, "Size", UDim2.fromScale(0.3, 0.3)) -- carré grâce à l'aspect 1, collé à son coin ; le code règle l'écart (5 à 8 px) et la taille : 28 à 32 px (44 à 50 PC), 24 px au moins sur la plaque
		set(corner, "Rotation", 0)
		aspect(corner, 1)
		paintImage(corner, c[1])
	end

	end
	-- 4. BB_TutorialLock : cadenas 40 x 44 px (64 x 70 PC) + secondes 22 px (34 PC), écart 3 px (5) ; secondes-objet 12 px (20) ; consigne-cadenas 16 px (26) ------
	local lock = billboard(uiRoot, "BB_TutorialLock", UDim2.fromScale(2.4, 3.2), Vector3.new(0, 2.6, 0))
	table.insert(built, lock)
	local lockIcon = ensure(lock, "ImageLabel", "LockIcon")
	set(lockIcon, "Size", UDim2.fromScale(1, 0.66))
	set(lockIcon, "Position", UDim2.fromScale(0, 0))
	paintImage(lockIcon, "LockClosed") -- le code passe à LockOpen quand l'objet se libère : l'anse monte de 6 px et tourne de 20 degrés (0,26 s)
	local timer = ensure(lock, "TextLabel", "TimerLabel")
	set(timer, "Size", UDim2.fromScale(1, 0.3))
	set(timer, "Position", UDim2.fromScale(0, 0.69)) -- les secondes sont juste sous le cadenas
	textBase(timer, "5s")
	set(timer, "TextXAlignment", Enum.TextXAlignment.Center)
	textStyle(timer, GOLD, 11, 48)

	if not V51 then
	-- 5. BB_TutorialGoal : la carte vers la ventouse (comme une carte de la Trail Shop) ------------------------------------
	local goal = billboard(uiRoot, "BB_TutorialGoal", UDim2.fromScale(9, 3.28), Vector3.new(0, 3.4, 0)) -- carte 170 x 62 px (280 x 102 PC), 24 à 28 px au-dessus de la plaque (40 à 44 PC)
	table.insert(built, goal)
	local card = ensure(goal, "Frame", "Card")
	set(card, "Size", UDim2.fromScale(1, 1))
	set(card, "BorderSizePixel", 0)
	set(card, "ZIndex", 1)
	if STYLE then
		set(card, "BackgroundColor3", WHITE)
		local gradient = ensure(card, "UIGradient", "Degrade")
		set(
			gradient,
			"Color",
			ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#30364E")),
				ColorSequenceKeypoint.new(0.55, Color3.fromHex("#202337")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#15182B")),
			})
		)
		set(gradient, "Rotation", 90)
		local corner = ensure(card, "UICorner", "Coins")
		set(corner, "CornerRadius", UDim.new(0.06, 0))
		local stroke = ensure(card, "UIStroke", "Bord")
		set(stroke, "StrokeSizingMode", Enum.StrokeSizingMode.ScaledSize)
		set(stroke, "Thickness", 0.04)
		set(stroke, "Color", NAVY)
	else
		set(card, "BackgroundColor3", Color3.fromRGB(40, 40, 40))
	end
	-- Ventouse : l'icône de l'outil dans le jeu (Assets/Icons/ICON_TOOL_<Id>, Id = Plunger) ; sinon le rendu PlungerRender.
	local toolIcon = ensure(goal, "ImageLabel", "ToolIcon")
	set(toolIcon, "AnchorPoint", Vector2.new(0, 0.5))
	set(toolIcon, "Position", UDim2.fromScale(0.04, 0.5))
	set(toolIcon, "Size", UDim2.fromScale(0.2, 0.84))
	set(toolIcon, "ZIndex", 3)
	local gameIcon = nil
	local icons = assets:FindFirstChild("Icons")
	if STYLE and icons ~= nil then
		for _, iconName in { "ICON_TOOL_Plunger", "ICON_TOOL_Ventouse" } do
			local decal = icons:FindFirstChild(iconName)
			if decal ~= nil and decal:IsA("Decal") and decal.Texture ~= "" then
				gameIcon = decal.Texture
				break
			end
		end
	end
	if gameIcon ~= nil then
		aspect(toolIcon, 1)
		set(toolIcon, "Image", gameIcon)
		set(toolIcon, "ScaleType", Enum.ScaleType.Fit)
		set(toolIcon, "BackgroundTransparency", 1)
		set(toolIcon, "BorderSizePixel", 0)
		note("ToolIcon : icône du jeu ICON_TOOL_Plunger")
	else
		aspect(toolIcon, 0.5625) -- 288 x 512
		paintImage(toolIcon, "PlungerRender")
	end
	local nextLabel = ensure(goal, "TextLabel", "NextLabel")
	set(nextLabel, "Position", UDim2.fromScale(0.32, 0.1))
	set(nextLabel, "Size", UDim2.fromScale(0.66, 0.22))
	set(nextLabel, "ZIndex", 3)
	textBase(nextLabel, "NEXT • PLUNGER")
	set(nextLabel, "TextXAlignment", Enum.TextXAlignment.Left)
	textStyle(nextLabel, GOLD, 11, 36)
	local amount = ensure(goal, "TextLabel", "AmountLabel")
	set(amount, "Position", UDim2.fromScale(0.32, 0.34))
	set(amount, "Size", UDim2.fromScale(0.66, 0.36))
	set(amount, "ZIndex", 3)
	set(amount, "RichText", true)
	textBase(amount, "$X / $Y") -- le code écrit « <font color=\"#A3FF38\">$65</font> / $110 » (prix lu dans Config/Tools)
	set(amount, "TextXAlignment", Enum.TextXAlignment.Left)
	textStyle(amount, WHITE, 11, 48)
	local goalBar = buildBar(goal, Vector2.new(0, 0), UDim2.fromScale(0.32, 0.74), UDim2.fromScale(0.635, 0.16), nil, nil)
	set(goalBar, "ZIndex", 3)

	-- 6. BB_YourShop : l'enseigne locale, sur une plaque (le support) --------------------------------------------------
	local yourShop = billboard(uiRoot, "BB_YourShop", UDim2.fromScale(9.4, 1.5), Vector3.new(0, 3, 0)) -- v4 : plus étroite, ≈ 85 % de la largeur de la porte (225 px sur une porte de ≈ 265 px) ; le code règle la largeur
	table.insert(built, yourShop)
	local plate = ensure(yourShop, "Frame", "Plate")
	set(plate, "Size", UDim2.fromScale(1, 1))
	set(plate, "BorderSizePixel", 0)
	set(plate, "ZIndex", 1)
	if STYLE then
		set(plate, "BackgroundColor3", WHITE)
		local gradient = ensure(plate, "UIGradient", "Degrade")
		set(
			gradient,
			"Color",
			ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#404966")),
				ColorSequenceKeypoint.new(0.1, Color3.fromHex("#2C3350")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#202337")),
			})
		)
		set(gradient, "Rotation", 90)
		local corner = ensure(plate, "UICorner", "Coins")
		set(corner, "CornerRadius", UDim.new(0.06, 0))
		local stroke = ensure(plate, "UIStroke", "Bord")
		set(stroke, "StrokeSizingMode", Enum.StrokeSizingMode.ScaledSize)
		set(stroke, "Thickness", 0.04)
		set(stroke, "Color", NAVY)
	else
		set(plate, "BackgroundColor3", Color3.fromRGB(40, 40, 40))
	end
	local title = ensure(yourShop, "TextLabel", "Title")
	set(title, "Size", UDim2.fromScale(0.9, 0.7))
	set(title, "Position", UDim2.fromScale(0.05, 0.15))
	set(title, "ZIndex", 2)
	set(title, "RichText", true)
	textBase(title, if STYLE then `YOUR <font color="#FFDC1C">SHOP</font>` else "YOUR SHOP")
	set(title, "TextXAlignment", Enum.TextXAlignment.Center)
	textStyle(title, WHITE, 11, 60, Enum.Font.LuckiestGuy)
	if STYLE then
		local titleStroke = title:FindFirstChild("Contour")
		if titleStroke ~= nil then
			set(titleStroke, "Thickness", 0.05) -- pas de contour épais autour du groupe de mots
			set(titleStroke, "Color", NAVY)
		end
	end

	-- 7. FX_Tutorial_Chevrons : trois chevrons larges et plats, pointe vers -Z (reconstruit à chaque passage) ----------
	-- v4 : ce sont LES chevrons de la boutique (E) ET ceux du bord de la plaque (D1, via model:ScaleTo(0,7) ≈ 1,8 stud de large pour une plaque de 4,6).
	-- Dimensions v4 (maquette) : 2,6 x 1,2 stud, bande de 0,45, épaisseur 0,06, à 0,03 du sol, centres espacés de 1,8.
	-- La forme est calculée (pas de dessin ASCII) : voxel de 0,12 stud, bordure #040435 d'un voxel (0,12), bord avant clair.
	local PX = 0.12
	local WIDTH, DEPTH, BAND = 2.6, 1.2, 0.45 -- BAND : épaisseur verticale de la bande (0,5 perpendiculaire environ)
	local SPACING = 1.8
	local FACE_H, EDGE_H, LIFT = 0.06, 0.04, 0.03
	local cols, rows = math.ceil(WIDTH / PX), math.ceil(DEPTH / PX)
	local slope = (DEPTH - BAND) / (WIDTH / 2)
	local old = fxRoot:FindFirstChild(CHEVRONS)
	if old then
		old:Destroy()
		note(`reconstruit : {CHEVRONS}`)
	else
		note(`créé : {CHEVRONS} (Model)`)
	end
	local model = Instance.new("Model")
	model.Name = CHEVRONS
	local function inert(p)
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Material = Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
	end
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.new(1, 0.2, 1)
	root.CFrame = CFrame.new(0, 0.1, 0)
	root.Transparency = 1
	inert(root)
	root.PivotOffset = CFrame.new(0, -0.1, 0)
	root.Parent = model
	model.PrimaryPart = root

	local white = {} -- les voxels du chevron (r vers le fond, c vers la droite)
	for r = 0, rows - 1 do
		for c = 0, cols - 1 do
			local x = math.abs((c + 0.5) * PX - cols * PX / 2)
			local z = (r + 0.5) * PX
			local top = x * slope
			if z >= top and z <= top + BAND and x <= WIDTH / 2 then
				white[r .. ":" .. c] = true
			end
		end
	end
	local front, face, dark = {}, {}, {}
	for key in white do
		local r, c = string.match(key, "(%-?%d+):(%-?%d+)")
		r, c = tonumber(r), tonumber(c)
		if white[(r - 1) .. ":" .. c] then
			face[key] = true
		else
			front[key] = true -- bord avant (vers la cible) plus clair
		end
	end
	for r = -1, rows do
		for c = -1, cols do
			if not white[r .. ":" .. c] then
				for dr = -1, 1 do
					for dc = -1, 1 do
						if white[(r + dr) .. ":" .. (c + dc)] then
							dark[r .. ":" .. c] = true
						end
					end
				end
			end
		end
	end
	local faceColor = if STYLE then GOLD else GREY
	local frontColor = if STYLE then Color3.fromHex("#FFF28A") else GREY
	local edgeColor = if STYLE then NAVY else Color3.fromRGB(60, 60, 60)
	local pieces = 0
	local function runs(parent, set2, name, color, h, zShift)
		for r = -1, rows do
			local c = -1
			while c <= cols do
				if set2[r .. ":" .. c] then
					local start = c
					while set2[r .. ":" .. (c + 1)] do
						c += 1
					end
					local n = c - start + 1
					local x = ((start + c) / 2 + 0.5) * PX - cols * PX / 2
					local z = (r + 0.5) * PX - rows * PX / 2 + zShift
					local p = Instance.new("Part")
					p.Name = name
					p.Size = Vector3.new(n * PX, h, PX)
					p.Color = color
					inert(p)
					p.CFrame = CFrame.new(x, LIFT + h / 2, z)
					p.Parent = parent
					pieces += 1
				end
				c += 1
			end
		end
	end
	for i = 1, 3 do
		local chevron = Instance.new("Model")
		chevron.Name = "Chevron_" .. i
		local zShift = (i - 2) * SPACING -- Chevron_1 devant (vers -Z, vers la cible), Chevron_3 derrière
		runs(chevron, dark, "Edge", edgeColor, EDGE_H, zShift)
		runs(chevron, face, "Face", faceColor, FACE_H, zShift)
		runs(chevron, front, "Front", frontColor, FACE_H, zShift)
		chevron.Parent = model
	end
	model.Parent = fxRoot
	table.insert(built, model)
	note(`{CHEVRONS} : {pieces} pièces`)
	end

	-- 8. v5.1 : voile 0,22, SKIP retiré, flèche rouge, ligne de flèches jaunes -----------------------------------------------------------
	-- Voile et rectangle : UI_TutorialFocus existe déjà (DEV) ; seul Focus.Veil change (jamais Focus.Ring : blanc, 3 px).
	local focus = StarterGui:FindFirstChild("UI_TutorialFocus")
	local veil = focus and focus:FindFirstChild("Veil", true)
	local stroke = veil and (if veil:IsA("UIStroke") then veil else veil:FindFirstChildOfClass("UIStroke"))
	if stroke then
		if DRY_RUN then
			note(`UI_TutorialFocus.Veil : Transparency {stroke.Transparency} -> {VEIL_TRANSPARENCY} (DRY_RUN, non écrit)`)
		else
			set(stroke, "Transparency", VEIL_TRANSPARENCY)
			if stroke.Color ~= INK then
				set(stroke, "Color", INK)
			end
		end
	else
		note("UI_TutorialFocus.Veil introuvable : voile non réglé (à faire par la pose de Cantin)")
	end
	-- Plus de bouton SKIP : tout élément nommé Skip… des deux écrans est retiré (aucun n'est construit ici).
	for _, screen in { objective, gesture } do
		for _, d in screen:GetDescendants() do
			if string.sub(string.lower(d.Name), 1, 4) == "skip" then
				note(`SKIP retiré : {d:GetFullName()}`)
				d:Destroy()
			end
		end
	end
	-- Flèche rouge qui pointe la cible (au-dessus du bord haut du rectangle, pointe vers le bas : rotation 180, posée par le code) ;
	-- même image sur EdgeArrow (bord de l'écran, cible hors champ). Hauteur 44 px sur 390 = 0,113.
	local pointer = ensure(oRoot, "ImageLabel", "PointerArrow")
	set(pointer, "AnchorPoint", Vector2.new(0.5, 1))
	set(pointer, "Position", UDim2.fromScale(0.5, 0.5))
	set(pointer, "Size", UDim2.fromScale(0.113, 0.113))
	set(pointer, "Rotation", 180)
	set(pointer, "Visible", false)
	set(pointer, "Active", false)
	aspect(pointer, 1)
	paintImage(pointer, "ArrowRed")
	-- Ligne de flèches jaunes au sol (modèle copié par le code, un par marque, de 1 à 5, tous les 46 px) : FX_Tutorial_Arrow_B, aplatie
	-- à 60 % (largeur / hauteur = 1 / 0,6), 40 px de large près du joueur (0,047 de 844) ; le code règle taille et rotation.
	local ground = ensure(gRoot, "ImageLabel", "GroundArrow")
	set(ground, "AnchorPoint", Vector2.new(0.5, 0.5))
	set(ground, "Position", UDim2.fromScale(0.5, 0.5))
	set(ground, "Size", UDim2.fromScale(0.047, 0.047 * 844 / 390 * 0.6))
	set(ground, "Visible", false)
	set(ground, "Active", false)
	set(ground, "ZIndex", 3)
	paintImage(ground, "GroundArrowImage")
	local arrowAspect = ensure(ground, "UIAspectRatioConstraint", "Aspect")
	set(arrowAspect, "AspectRatio", 1 / 0.6)
	set(arrowAspect, "DominantAxis", Enum.DominantAxis.Width)
end)

-- Vérification : aucun script, aucun Highlight, aucune forme Neon ------------------------------------------------------
local problems = {}
for _, inst in built do
	for _, d in inst:GetDescendants() do
		if d:IsA("LuaSourceContainer") then
			table.insert(problems, `script trouvé : {d:GetFullName()}`)
		elseif d:IsA("Highlight") then
			table.insert(problems, `Highlight trouvé : {d:GetFullName()}`)
		elseif d:IsA("BasePart") and d.Material == Enum.Material.Neon then
			table.insert(problems, `Neon trouvé : {d:GetFullName()}`)
		end
	end
end

if tmp then
	tmp:Destroy()
end
if not ok then
	error("tut002_guidage : " .. tostring(err))
end
assert(#problems == 0, "tut002_guidage : " .. table.concat(problems, " ; "))

local report = `tut002_guidage ({DRY_RUN and "DRY_RUN, rien n'est écrit" or "ÉCRIT"}, STYLE={tostring(STYLE)}) : {#changes} changements`
print(report)
for _, key in { "A", "B", "C", "D1", "D2", "E" } do
	print(`  {key} : {SITUATIONS[key]}`)
end
for _, line in changes do
	print("  " .. line)
end
return report
