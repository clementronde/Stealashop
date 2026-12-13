--!nonstrict
-- ui_announce_chat.luau (UI-019, « Mise en place dans le DEV (13/12) » : annonces « All Server » en lignes de chat).
-- À lancer en Edit par l'exécutant Studio, dans le DEV ou le LAB, jamais le TEST. NON LANCÉ à l'écriture de ce fichier.
-- Maquette Figma « Steal a Shop — UI », page Actuel, section « UI-019 DEV (13/12) » : frames « UI_AnnounceChat · 1, 2, 5 lignes »
-- (téléphone 844 × 390 et PC 1920 × 1080).
--
-- Écran UI_AnnounceChat avec les noms de Cantin (Config/AdminAnnounce.ChatScreen ; AdminAnnouncementController) :
--   Root                   Frame sans fond, en haut au milieu, sous la barre Roblox ; UIListLayout vertical, lignes centrées
--     Line  (invisible)    Frame que le code COPIE (Line_<n>), hauteur automatique : les lignes s'empilent
--       AvatarRing         Frame rond 44 × 44 (fond, liseré blanc) ; ne rogne rien
--         Avatar           ImageLabel 32 × 32 centré, ScaleType Fit (la tête de l'auteur est posée par le code)
--       TextCol            Frame de mise en page (le code retrouve les noms à toute profondeur)
--         AuthorLabel      TextLabel or, contour encre arrondi
--         MessageLabel     TextLabel blanc, contour encre arrondi, texte qui passe à la ligne (largeur max 420 px)
-- Le code garde 5 lignes au plus (ChatMaxLines), 7 s chacune (ChatSeconds), puis les efface en 0,4 s (ChatFade) en jouant
-- seulement TextTransparency, TextStrokeTransparency (TextLabel) et ImageTransparency (ImageLabel).
-- Ici le contour est un UIStroke (Roblox ne dessine pas un TextStroke arrondi) : à l'effacement, il faut aussi jouer
-- UIStroke.Transparency, sinon le contour reste noir sur le décor ; idem BackgroundTransparency de AvatarRing (demande à Cantin, liaison de UI-019).
--
-- 13/12 (retour de Clément) : les annonces longues tiennent à 667 × 317 : message plafonné à 2 lignes (« … » ensuite), police 12 (nom) et 14
-- (message), avatar 40 px, 4 px sous la barre ; pire cas calculé plus bas (bas de la pile à 307 px sur 317).
-- Rejouable : l écran est refait de zéro (le Template est simple). Constantes : DRY_RUN = true (rien n'écrit).
-- Sauvegarde : ServerStorage/MapBackups/<date>_UI_announce_chat.

local DRY_RUN = true

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")

assert(RunService:IsEdit(), "ui_announce_chat : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`ui_announce_chat : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

-- Mesures (px) : voir le calcul du pire cas juste dessous.
local RING_PX = 40 -- cercle (44 avant) ; l image fait 28 px dedans (rien de rogné) : gagne 4 px par ligne
local MAX_TEXT_PX = 460 -- largeur max d un message : au-delà, il passe à la ligne (Root fait 0,8 de l écran : 485 px utiles à 667 px)
local AUTHOR_PX, MESSAGE_PX = 12, 14 -- tailles par rôle (13 et 15 avant) ; 12 px de police = 15 px de ligne, 14 = 17
local AUTHOR_LINE, MESSAGE_LINE = 15, 17
local MESSAGE_MAX_LINES = 2 -- au-delà : « … » (voir le calcul plus bas)
local LINE_GAP, COL_GAP = 3, 2

-- Pire cas à 667 × 317 (13/12 : 5 lignes de 3 lignes de texte faisaient 354 px, bas à 364 px, hors écran) : barre Roblox 36 px + 4 px,
-- puis 5 lignes dont le texte occupe NOM (15 px) + 2 px + MESSAGE plafonné à 2 lignes (34 px) = 51 px (l avatar de 40 px est plus bas),
-- plus 4 espaces de 3 px : 5 × 51 + 12 = 267 px ; bas de la pile à 36 + 4 + 267 = 307 px sur 317 : tout tient, rien de coupé.
-- Un message de plus de 2 lignes (≈ 104 signes à 460 px de large) finit par « … » : proposé à Cantin de limiter la case ANNOUNCE à 100 signes.
local STACK_TOP, STACK_MAX_LINES = 36 + 4, 5
local worstLine = math.max(RING_PX, AUTHOR_LINE + COL_GAP + MESSAGE_MAX_LINES * MESSAGE_LINE)
local worstBottom = STACK_TOP + STACK_MAX_LINES * worstLine + (STACK_MAX_LINES - 1) * LINE_GAP
print(`[UI-019 chat] pire cas : {STACK_MAX_LINES} lignes de {worstLine} px, bas de la pile à {worstBottom} px (écrans de 317 px et plus : {if worstBottom <= 317 then "tient" else "DÉPASSE"})`)
assert(worstBottom <= 317, "ui_announce_chat : 5 lignes ne tiennent pas à 667 × 317.")
local old = StarterGui:FindFirstChild("UI_AnnounceChat")
print(`[UI-019 chat] {if DRY_RUN then "DRY_RUN, rien n'est écrit" else "écriture"} ; UI_AnnounceChat {if old then "existe (sauvegardé puis refait)" else "à créer"}`)
if DRY_RUN then
	return
end

-- Sauvegarde ------------------------------------------------------------------------------------------------------------
local backups = ServerStorage:FindFirstChild("MapBackups") or Instance.new("Folder")
backups.Name = "MapBackups"
backups.Parent = ServerStorage
local folderName = `{os.date("!%Y-%m-%d")}_UI_announce_chat`
local previous = backups:FindFirstChild(folderName)
if previous then
	previous:Destroy()
end
local backup = Instance.new("Folder")
backup.Name = folderName
backup.Parent = backups
if old then
	old:Clone().Parent = backup
end

-- Style (tons du projet) ------------------------------------------------------------------------------------------------
local FONT = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal)
local INK = Color3.fromRGB(27, 27, 36)
local GOLD = Color3.fromRGB(255, 217, 28)
local WHITE = Color3.new(1, 1, 1)

local function new(class, name, parent, props)
	local made = Instance.new(class)
	made.Name = name
	for key, value in props or {} do
		made[key] = value
	end
	made.Parent = parent
	return made
end

local function inkStroke(label, thickness)
	-- contour encre arrondi ; ScaledSize ≈ 0,09 (règle du projet : 1,4 ferait un pavé noir)
	local s = new("UIStroke", "UIStroke", label, {
		Color = INK,
		Thickness = thickness,
		LineJoinMode = Enum.LineJoinMode.Round,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
	})
	s.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
	return s
end

local function text(parent, name, color, size, maxLines)
	local l = new("TextLabel", name, parent, {
		BackgroundTransparency = 1,
		FontFace = FONT,
		Text = if name == "AuthorLabel" then "Name" else "Message",
		TextColor3 = color,
		TextSize = size, -- tailles par rôle : 12 le nom, 14 le message
		TextXAlignment = Enum.TextXAlignment.Left,
		TextScaled = false, -- d'abord : TextScaled remet TextWrapped à true
		TextWrapped = true,
		RichText = false,
		AutomaticSize = Enum.AutomaticSize.XY,
		Size = UDim2.fromOffset(0, 0),
	})
	inkStroke(l, 0.09)
	-- AutomaticSize XY + largeur max : le texte passe à la ligne au-delà de MAX_TEXT_PX
	-- Annonce très longue : au plus maxLines lignes puis « … » (le texte complet reste celui que l admin a tapé, 150 signes au plus) ;
	-- c est ce plafond qui fait tenir 5 lignes à 667 × 317 (calcul plus bas).
	l.TextTruncate = Enum.TextTruncate.AtEnd
	local lineH = if name == "AuthorLabel" then AUTHOR_LINE else MESSAGE_LINE
	new("UISizeConstraint", "UISizeConstraint", l, { MaxSize = Vector2.new(if name == "AuthorLabel" then 200 else MAX_TEXT_PX, (maxLines or 1) * lineH) })
	return l
end

-- L'écran ---------------------------------------------------------------------------------------------------------------
if old then
	old:Destroy()
end
local gui = new("ScreenGui", "UI_AnnounceChat", nil, {
	Enabled = false, -- le code l'allume à la première annonce
	ResetOnSpawn = false,
	DisplayOrder = 1001, -- AdminAnnouncementController.TopOrder le relève au-dessus des autres écrans
	IgnoreGuiInset = false, -- sous la barre Roblox
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets

local root = new("Frame", "Root", gui, {
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 4), -- haut du milieu, 4 px sous la barre (10 avant) ; jamais sur le joystick
	Size = UDim2.new(0.8, 0, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
})
new("UISizeConstraint", "UISizeConstraint", root, { MaxSize = Vector2.new(640, math.huge) })
new("UIListLayout", "UIListLayout", root, {
	FillDirection = Enum.FillDirection.Vertical,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, LINE_GAP),
})

local line = new("Frame", "Line", root, {
	BackgroundTransparency = 1,
	Visible = false,
	Size = UDim2.new(1, 0, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
})
new("UIListLayout", "UIListLayout", line, {
	FillDirection = Enum.FillDirection.Horizontal,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 8),
})

-- Avatar entier : un cercle (AvatarRing, fond + liseré blanc) un peu plus grand que la tête, qui montre l'image en
-- entier (ScaleType Fit) avec une marge de 6 px tout autour ; rien n'est rogné.
local ringFrame = new("Frame", "AvatarRing", line, {
	BackgroundColor3 = Color3.fromRGB(40, 44, 64),
	BorderSizePixel = 0,
	Size = UDim2.fromOffset(RING_PX, RING_PX),
	LayoutOrder = 1,
})
new("UICorner", "UICorner", ringFrame, { CornerRadius = UDim.new(0.5, 0) })
local ring = new("UIStroke", "UIStroke", ringFrame, { Color = WHITE, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
ring.StrokeSizingMode = Enum.StrokeSizingMode.FixedSize
new("ImageLabel", "Avatar", ringFrame, {
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(RING_PX - 12, RING_PX - 12),
	ScaleType = Enum.ScaleType.Fit,
})

local col = new("Frame", "TextCol", line, {
	BackgroundTransparency = 1,
	Size = UDim2.fromOffset(0, 0),
	AutomaticSize = Enum.AutomaticSize.XY,
	LayoutOrder = 2,
})
new("UIListLayout", "UIListLayout", col, {
	FillDirection = Enum.FillDirection.Vertical,
	HorizontalAlignment = Enum.HorizontalAlignment.Left,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, COL_GAP), -- un espace entre le nom et le message
})
new("UIPadding", "UIPadding", col, { PaddingTop = UDim.new(0, 0), PaddingBottom = UDim.new(0, 0), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2) })
text(col, "AuthorLabel", GOLD, AUTHOR_PX, 1).LayoutOrder = 1
text(col, "MessageLabel", WHITE, MESSAGE_PX, MESSAGE_MAX_LINES).LayoutOrder = 2

gui.Parent = StarterGui

print("[UI-019 chat] UI_AnnounceChat posé : Root > Line (invisible) > AvatarRing > Avatar, TextCol > AuthorLabel, MessageLabel. Sauvegarde :", folderName)
print("[UI-019 chat] à vérifier en Play (Clément) : 1, 2 puis 5 annonces ; les lignes s'empilent, la plus ancienne part à la 6e.")
