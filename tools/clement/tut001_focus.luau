--!nonstrict
-- tut001_focus.luau (TUT-001, demande de Clément du 13/12 : « comme les références, le reste de l'écran assombri, un rectangle clair
-- sur ce qu'il faut faire, un texte clair »). Maquette Figma « Steal a Shop — UI », page Actuel, section « TUT-001 (13/12) ».
-- À lancer en Edit par l'exécutant Studio, dans le LAB (ou le DEV), jamais le TEST. NON LANCÉ à l'écriture de ce fichier.
--
-- Ce que fait le script (version GRISE : les bons noms, presque aucun style ; l'habillage est derrière STYLE) :
--   1. UI_TutorialFocus (écran du tuto, déjà au contrat : Focus, Focus.Pointer, Focus.Veil) :
--        - complété s'il manque : ScreenGui (DisplayOrder 60, IgnoreGuiInset, ResetOnSpawn faux, éteint), Focus (le « trou », cadre
--          transparent, posé par le code), Focus.Veil (UIStroke de 4000 px = le voile), UICorner de Focus, Focus.Ring (le liseré,
--          cadre transparent + UIStroke ; PAS encore au contrat, à ajouter en facultatif) ;
--        - Focus.Pointer (la main) n'est NI créé NI changé : pas de flèche ajoutée sans l'avis de Clément.
--   2. UI_Tutorial (Bubble.Label = le « Prompt », NextButton = SKIP) : DisplayOrder 70, au-dessus du voile (60), sinon le voile
--      assombrit le texte et SKIP ; Bubble.Sub (TextLabel facultatif, la ligne « Mini Mart · 42 m » ou « Tap the floor »), créé
--      s'il manque, vide et caché.
--   3. STYLE = true (habillage, à lancer APRÈS le oui de Clément sur la maquette) :
--        - voile #05091A, Transparency 0,42 ; trou à coins de 8 px ; liseré blanc de 3 px (Transparency 0,1) à coins de 8 px,
--          Ring de la taille de Focus (la marge de 12 px est ajoutée par le code) ;
--        - Prompt : Bubble transparente, centrée à 13 % de la hauteur, 62 % de large, hauteur 13 % ; Label en GothamBlack blanc,
--          contour #05091A arrondi (UIStroke ScaledSize 0,09, LineJoinMode Round), TextScaled + TextWrapped, taille 18 à 56 ;
--          NextButton (SKIP, bouton validé, inchangé hors place et taille) à droite du Prompt, 44 px de haut au moins ;
--          Sub : GothamBlack blanc à contour arrondi, 12 à 22 px, sous le Prompt.
--      Aucun nom ne change. Le liseré qui pulse, le placement du trou et le texte sont faits par le code (Cantin, texte de liaison).
--
-- DRY_RUN = true : travaille sur des COPIES des écrans dans ServerStorage/_TMP_TUT001 (détruit à la fin) et dit ce qu'il changerait ;
-- rien n'est écrit dans StarterGui. Rejouable (ne recrée que ce qui manque, ne remet que ce qui diffère).
-- Sauvegarde (hors DRY_RUN) : ServerStorage/MapBackups/<date>_UI_TUT001_avant (copies d'UI_TutorialFocus et UI_Tutorial).
-- Aucun script laissé dans l'UI.

local DRY_RUN = true
local STYLE = false
local DATE = "2026-12-13"

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local FOCUS_SCREEN = "UI_TutorialFocus"
local TUTORIAL_SCREEN = "UI_Tutorial"
local FOCUS_ORDER = 60
local TUTORIAL_ORDER = 70
local MIN_TEXT = 12

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")

assert(RunService:IsEdit(), "tut001_focus : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`tut001_focus : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

local VEIL_COLOR = Color3.fromHex("#05091A")
local VEIL_TRANSPARENCY = 0.42
local RING_COLOR = Color3.fromRGB(255, 255, 255)
local RING_THICKNESS = 3
local RING_TRANSPARENCY = 0.1
local HOLE_CORNER = UDim.new(0, 8)

local changes = {}
local function note(message: string)
	table.insert(changes, message)
end

-- Écrit une propriété seulement si elle diffère (et la note).
local function set(inst: Instance, prop: string, value: any)
	if (inst :: any)[prop] ~= value then
		(inst :: any)[prop] = value
		note(`{inst.Name}.{prop}`)
	end
end

-- Crée l'enfant s'il manque (retourne l'enfant et s'il vient d'être créé).
local function ensure(parent: Instance, class: string, name: string): (Instance, boolean)
	local found = parent:FindFirstChild(name)
	if found ~= nil and found.ClassName == class then
		return found, false
	end
	local inst = Instance.new(class)
	inst.Name = name
	inst.Parent = parent
	note(`créé : {parent.Name}.{name} ({class})`)
	return inst, true
end

-- Racine de travail : StarterGui, ou des copies en DRY_RUN.
local root: Instance = StarterGui
local tmp: Folder? = nil
if DRY_RUN then
	local old = ServerStorage:FindFirstChild("_TMP_TUT001")
	if old then
		old:Destroy()
	end
	tmp = Instance.new("Folder")
	tmp.Name = "_TMP_TUT001"
	tmp.Parent = ServerStorage
	for _, name in { FOCUS_SCREEN, TUTORIAL_SCREEN } do
		local src = StarterGui:FindFirstChild(name)
		if src then
			src:Clone().Parent = tmp
		end
	end
	root = tmp :: Folder
else
	local backups = ServerStorage:FindFirstChild("MapBackups")
	if backups == nil then
		backups = Instance.new("Folder")
		backups.Name = "MapBackups"
		backups.Parent = ServerStorage
	end
	local backupName = `{DATE}_UI_TUT001_avant`
	if backups:FindFirstChild(backupName) == nil then
		local folder = Instance.new("Folder")
		folder.Name = backupName
		for _, name in { FOCUS_SCREEN, TUTORIAL_SCREEN } do
			local src = StarterGui:FindFirstChild(name)
			if src then
				src:Clone().Parent = folder
			end
		end
		folder.Parent = backups
	end
end

local ok, err = pcall(function()
	-- 1. UI_TutorialFocus -------------------------------------------------------------------------------------------
	local gui, guiNew = ensure(root, "ScreenGui", FOCUS_SCREEN)
	if guiNew then
		set(gui, "Enabled", false) -- le code l'allume
		set(gui, "ResetOnSpawn", false)
	end
	set(gui, "DisplayOrder", FOCUS_ORDER) -- sous UI_Tutorial (70), au-dessus du HUD
	set(gui, "IgnoreGuiInset", true)
	set(gui, "ZIndexBehavior", Enum.ZIndexBehavior.Sibling)

	local focus, focusNew = ensure(gui, "Frame", "Focus")
	if focusNew then
		set(focus, "AnchorPoint", Vector2.new(0.5, 0.5))
		set(focus, "Position", UDim2.fromScale(0.5, 0.5)) -- posé par le code sur la cible
		set(focus, "Size", UDim2.fromScale(0.12, 0.08))
	end
	set(focus, "BackgroundTransparency", 1)
	set(focus, "BorderSizePixel", 0)

	-- Le voile : UIStroke de 4000 px autour du trou (le contour ne capte pas les clics).
	local veil, veilNew = ensure(focus, "UIStroke", "Veil")
	set(veil, "ApplyStrokeMode", Enum.ApplyStrokeMode.Border)
	set(veil, "StrokeSizingMode", Enum.StrokeSizingMode.FixedSize)
	set(veil, "Thickness", 4000)
	set(veil, "LineJoinMode", Enum.LineJoinMode.Round)
	if veilNew then
		set(veil, "Color", Color3.new(0, 0, 0))
		set(veil, "Transparency", 0.5)
		set(veil, "Enabled", false) -- le code l'allume (Config/Tutorial.V2.Veil)
	end
	if STYLE then
		set(veil, "Color", VEIL_COLOR)
		set(veil, "Transparency", VEIL_TRANSPARENCY)
	end

	local corner, cornerNew = ensure(focus, "UICorner", "UICorner")
	if STYLE or cornerNew then
		set(corner, "CornerRadius", HOLE_CORNER) -- coins presque droits
	end

	-- Le liseré : un cadre transparent de la taille du trou, son UIStroke blanc. Le code le fait pulser.
	local ring, ringNew = ensure(focus, "Frame", "Ring")
	set(ring, "BackgroundTransparency", 1)
	set(ring, "BorderSizePixel", 0)
	set(ring, "AnchorPoint", Vector2.new(0.5, 0.5))
	set(ring, "Position", UDim2.fromScale(0.5, 0.5))
	if ringNew or STYLE then
		set(ring, "Size", UDim2.fromScale(1, 1)) -- la marge de 12 px est dans la taille de Focus (posée par le code)
	end
	set(ring, "ZIndex", 2)
	local ringStroke, ringStrokeNew = ensure(ring, "UIStroke", "UIStroke")
	set(ringStroke, "ApplyStrokeMode", Enum.ApplyStrokeMode.Border)
	set(ringStroke, "StrokeSizingMode", Enum.StrokeSizingMode.FixedSize)
	set(ringStroke, "LineJoinMode", Enum.LineJoinMode.Round)
	if ringStrokeNew or STYLE then
		set(ringStroke, "Color", RING_COLOR)
		set(ringStroke, "Thickness", RING_THICKNESS)
		set(ringStroke, "Transparency", RING_TRANSPARENCY)
	end
	local ringCorner, ringCornerNew = ensure(ring, "UICorner", "UICorner")
	if ringCornerNew or STYLE then
		set(ringCorner, "CornerRadius", HOLE_CORNER)
	end

	-- Focus.Pointer (la main) : ni créé ni changé.

	-- 2. UI_Tutorial ------------------------------------------------------------------------------------------------
	local tutorial = root:FindFirstChild(TUTORIAL_SCREEN)
	if tutorial == nil or not tutorial:IsA("ScreenGui") then
		note("UI_Tutorial absent : rien à faire de ce côté")
		return
	end
	set(tutorial, "DisplayOrder", TUTORIAL_ORDER) -- au-dessus du voile (60) : texte et SKIP jamais assombris

	local bubble = tutorial:FindFirstChild("Bubble")
	if bubble == nil or not bubble:IsA("GuiObject") then
		note("UI_Tutorial.Bubble absent : habillage du Prompt sauté")
		return
	end
	local label = bubble:FindFirstChild("Label")

	-- Bubble.Sub : la ligne facultative sous le Prompt (distance, geste). Écrite par le code, cachée tant qu'elle est vide.
	local sub, subNew = ensure(bubble, "TextLabel", "Sub")
	if subNew then
		set(sub, "BackgroundTransparency", 1)
		set(sub, "Text", "")
		set(sub, "Visible", false)
		set(sub, "AnchorPoint", Vector2.new(0.5, 0))
		set(sub, "Position", UDim2.new(0.5, 0, 1, 2))
		set(sub, "Size", UDim2.fromScale(1, 0.45))
		set(sub, "TextColor3", Color3.new(1, 1, 1))
		set(sub, "TextScaled", true)
	end
	set(sub, "TextWrapped", true) -- TextScaled exige TextWrapped par script (mémoire ui-responsive-mobile)

	if not STYLE then
		return
	end

	-- 3. Habillage (STYLE) -----------------------------------------------------------------------------------------
	local function textStyle(text: Instance, minSize: number, maxSize: number, strokeThickness: number)
		set(text, "FontFace", Font.fromEnum(Enum.Font.GothamBlack))
		set(text, "TextColor3", Color3.new(1, 1, 1))
		set(text, "TextScaled", true)
		set(text, "TextWrapped", true)
		set(text, "TextXAlignment", Enum.TextXAlignment.Center)
		set(text, "BackgroundTransparency", 1)
		local stroke = ensure(text, "UIStroke", "UIStroke")
		set(stroke, "Color", VEIL_COLOR)
		set(stroke, "StrokeSizingMode", Enum.StrokeSizingMode.ScaledSize)
		set(stroke, "Thickness", strokeThickness) -- fraction du texte : 0,09 (1,4 ferait un pavé noir)
		set(stroke, "LineJoinMode", Enum.LineJoinMode.Round) -- contour arrondi, pas de pointes
		set(stroke, "Transparency", 0)
		local constraint = ensure(text, "UITextSizeConstraint", "UITextSizeConstraint")
		set(constraint, "MinTextSize", math.max(minSize, MIN_TEXT))
		set(constraint, "MaxTextSize", maxSize)
	end

	-- Bubble : transparente, centrée à 13 % de la hauteur, 62 % de large (le Prompt est « gros »).
	for _, child in bubble:GetChildren() do
		if child:IsA("UIAspectRatioConstraint") then
			child:Destroy() -- le rapport fixe de l'ancienne bulle empêcherait la largeur de 62 %
			note("Bubble : UIAspectRatioConstraint retiré")
		end
	end
	set(bubble, "AnchorPoint", Vector2.new(0.5, 0.5))
	set(bubble, "Position", UDim2.fromScale(0.5, 0.13))
	set(bubble, "Size", UDim2.fromScale(0.62, 0.13))
	set(bubble, "BackgroundTransparency", 1)
	for _, name in { "Studs", "BubbleShadow", "Badge" } do
		local piece = bubble:FindFirstChild(name)
		if piece and piece:IsA("GuiObject") then
			set(piece, "Visible", false)
		end
	end
	local bubbleStroke = bubble:FindFirstChildOfClass("UIStroke")
	if bubbleStroke then
		set(bubbleStroke, "Enabled", false)
	end

	if label and label:IsA("TextLabel") then
		set(label, "AnchorPoint", Vector2.new(0.5, 0.5))
		set(label, "Position", UDim2.fromScale(0.5, 0.5))
		set(label, "Size", UDim2.fromScale(1, 1))
		textStyle(label, 18, 56, 0.09)
	else
		note("Bubble.Label absent ou pas un TextLabel : Prompt non habillé")
	end
	textStyle(sub, MIN_TEXT, 22, 0.12)

	-- SKIP : le bouton validé, seulement sa place et sa taille (à droite du Prompt, 44 px de haut au moins).
	local skip = tutorial:FindFirstChild("NextButton", true)
	if skip and skip:IsA("GuiObject") then
		set(skip, "AnchorPoint", Vector2.new(0, 0.5))
		set(skip, "Position", UDim2.new(1, 12, 0.5, 0))
		set(skip, "Size", UDim2.fromScale(0.2, 0.9))
		local limit = ensure(skip, "UISizeConstraint", "UISizeConstraint")
		set(limit, "MinSize", Vector2.new(88, 44))
		set(limit, "MaxSize", Vector2.new(150, 56))
	else
		note("NextButton (SKIP) absent : place non changée")
	end
end)

if tmp then
	tmp:Destroy()
end
if not ok then
	error(`tut001_focus : {err}`)
end

local lines = { `tut001_focus : {if DRY_RUN then "DRY_RUN (copies, rien écrit)" else "écrit"}, STYLE = {STYLE}, {#changes} changement(s)` }
for index, line in changes do
	if index > 60 then
		table.insert(lines, `… ({#changes - 60} de plus)`)
		break
	end
	table.insert(lines, "  " .. line)
end
return table.concat(lines, "\n")
