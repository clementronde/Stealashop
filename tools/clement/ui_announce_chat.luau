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
-- Rejouable : l'écran est refait de zéro (le Template est simple). Constantes : DRY_RUN = true (rien n'écrit).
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
local RING_PX = 44 -- cercle ; l'image fait 32 px dedans (rien de rogné)
local MAX_TEXT_PX = 380 -- largeur max d'un message : au-delà, il passe à la ligne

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

local function text(parent, name, color, size)
	local l = new("TextLabel", name, parent, {
		BackgroundTransparency = 1,
		FontFace = FONT,
		Text = if name == "AuthorLabel" then "Name" else "Message",
		TextColor3 = color,
		TextSize = size, -- tailles par rôle : 13 le nom, 15 le message ; le jeu les met à l'échelle avec l'écran
		TextXAlignment = Enum.TextXAlignment.Left,
		TextScaled = false, -- d'abord : TextScaled remet TextWrapped à true
		TextWrapped = true,
		RichText = false,
		AutomaticSize = Enum.AutomaticSize.XY,
		Size = UDim2.fromOffset(0, 0),
	})
	inkStroke(l, 0.09)
	-- AutomaticSize XY + largeur max : le texte passe à la ligne au-delà de MAX_TEXT_PX
	new("UISizeConstraint", "UISizeConstraint", l, { MaxSize = Vector2.new(MAX_TEXT_PX, math.huge) })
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
	Position = UDim2.new(0.5, 0, 0, 10), -- haut du milieu, 10 px sous la barre ; jamais sur le joystick
	Size = UDim2.new(0.8, 0, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
})
new("UISizeConstraint", "UISizeConstraint", root, { MaxSize = Vector2.new(640, math.huge) })
new("UIListLayout", "UIListLayout", root, {
	FillDirection = Enum.FillDirection.Vertical,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 6),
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
	Padding = UDim.new(0, 4), -- un espace entre le nom et le message
})
new("UIPadding", "UIPadding", col, { PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2) })
text(col, "AuthorLabel", GOLD, 13).LayoutOrder = 1
text(col, "MessageLabel", WHITE, 15).LayoutOrder = 2

gui.Parent = StarterGui

print("[UI-019 chat] UI_AnnounceChat posé : Root > Line (invisible) > AvatarRing > Avatar, TextCol > AuthorLabel, MessageLabel. Sauvegarde :", folderName)
print("[UI-019 chat] à vérifier en Play (Clément) : 1, 2 puis 5 annonces ; les lignes s'empilent, la plus ancienne part à la 6e.")
