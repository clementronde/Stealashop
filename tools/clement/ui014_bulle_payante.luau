--!nonstrict
-- ui014_bulle_payante.luau (UI-014, demande de Cantin du 12/12 : bulle de vitesse PAYANTE, facultative pour le code).
-- À lancer en Edit par l'exécutant Studio, dans le LAB (ou le DEV), jamais le TEST. NON LANCÉ à l'écriture de ce fichier.
--
-- Crée le billboard modèle `BB_TrainBubblePaid` dans ReplicatedStorage/Assets/UI. Le code (BubbleController) en clone une copie
-- pour les bulles payantes (×10, ×20, ×50, ×100 ; Config/Bubbles.Paid) et écrit seulement :
--   MultiplierLabel.Text = « ×N », PriceLabel.Text = string.format(Config/Bubbles.Client.PriceText, robux), Shine.Visible.
-- Il cherche chaque nom en récursif (FindFirstChild(nom, true)) ; Button est le disque cliquable.
-- Le prix est un nombre de Robux : il vient de Config/Monetization.BubbleOffers (V0 : 19, 29, 49, 79), jamais écrit ici.
--
-- Rendu (maquette Figma « UI-014 », section de la page Actuel : « BB_TrainBubblePaid ») : on part de la bulle gratuite
-- BB_TrainBubble (disque bleu de la Vitesse, anneau sombre, icône Speed, « ×N » penché de -10°) qu'on CLONE, puis :
--   - disque un peu plus petit (0,60) et remonté (centre à 40 % de la hauteur) pour laisser la place au prix dessous ;
--   - gros liseré DORÉ (#FFD34D, 0,075 en ScaledSize) + fin trait brun (#8A4B00) autour : on voit tout de suite qu'elle est payante ;
--   - Shine = reflet doré translucide qui tourne (le code fait tourner le premier UIGradient du bouton) ;
--   - « ×N » dans le bas du disque, centré (marche pour ×10 comme pour ×100 : TextScaled sur 92 % de la largeur) ;
--   - étiquette de prix violette sous le disque, du look du bouton violet Robux validé (talon #683087, face #C87EEC -> #B34CE5,
--     contour #0D0D14), avec l'icône Robux validée (rbxassetid://139320447847280). Pas d'éclats, pas de quilt (trop petit).
-- Tout est en Scale (contours en ScaledSize) ; le BillboardGui garde 150 × 150 px comme la gratuite.
--
-- Constantes :
--   STYLED  = false : version GRISE, les bons noms, aucun style ; true : habillage, SANS changer un nom.
--   DRY_RUN = true : rien n'est écrit, le script dit ce qu'il ferait (et les tailles qu'on obtiendrait).
-- Le script remplace BB_TrainBubblePaid à chaque lancement (sauvegarde de l'ancien s'il existe). Rejouable.
-- Aucun script laissé dans l'UI.

local DRY_RUN = true
local STYLED = true

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local NAME = "BB_TrainBubblePaid"
local FREE_NAME = "BB_TrainBubble"
local BACKUP_TAG = "UI_bulle_payante_avant"
local ROBUX_ICON = "rbxassetid://139320447847280" -- icône Robux validée (bouton violet RobuxBuyButton)

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

assert(RunService:IsEdit(), "ui014_bulle_payante : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`ui014_bulle_payante : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

local assets = ReplicatedStorage:FindFirstChild("Assets")
local uiFolder = assets and assets:FindFirstChild("UI")
assert(uiFolder, "ui014_bulle_payante : ReplicatedStorage/Assets/UI introuvable.")
local free = uiFolder:FindFirstChild(FREE_NAME)
assert(
	free or not STYLED,
	"ui014_bulle_payante : BB_TrainBubble absente d'Assets/UI ; lancer d'abord tools/clement/bb_trainbubble_build.luau."
)
local existing = uiFolder:FindFirstChild(NAME)

-- Mesures prévues (billboard 150 px, comme la gratuite) ; le code ne change pas la taille d'un modèle.
local BILLBOARD = 150
local DISC = 0.60
local PILL_H = 0.24
local disc_px = BILLBOARD * DISC
local pill_px = BILLBOARD * PILL_H
print(
	`[UI-014] {if DRY_RUN then "DRY_RUN, rien n'est écrit" else "écriture"} ; phase {if STYLED then "habillée" else "grise"} ; `
		.. `{if existing then "BB_TrainBubblePaid existe (sauvegardée puis recréée)" else "BB_TrainBubblePaid à créer"} ; `
		.. `billboard {BILLBOARD} px : disque {disc_px} px (>= 44), étiquette de prix {pill_px} px de haut, texte du prix environ `
		.. `{math.floor(pill_px * 0.86)} px au plus (TextScaled) ; si le code réduisait un jour le billboard : minimum 84 px `
		.. `(disque 50 px, prix 12 px)`
)
if DRY_RUN then
	return
end

if existing then
	local backups = ServerStorage:FindFirstChild("MapBackups") or Instance.new("Folder")
	backups.Name = "MapBackups"
	backups.Parent = ServerStorage
	local copy = existing:Clone()
	copy.Name = `{os.date("!%Y-%m-%d")}_{BACKUP_TAG}`
	local old = backups:FindFirstChild(copy.Name)
	if old then
		old:Destroy()
	end
	copy.Parent = backups
	existing:Destroy()
end

-- Aides ---------------------------------------------------------------------------------------------------------------
local hex = Color3.fromHex

local function make(className, name, parent, props)
	local inst = Instance.new(className)
	inst.Name = name
	for key, value in props or {} do
		inst[key] = value
	end
	inst.Parent = parent
	return inst
end

local function corner(parent, radius)
	return make("UICorner", "UICorner", parent, { CornerRadius = radius })
end

local function stroke(parent, name, color, thickness, mode)
	return make("UIStroke", name, parent, {
		Color = color,
		Thickness = thickness,
		StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
		ApplyStrokeMode = mode or Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
	})
end

-- ====================================================== version GRISE =====================================================
local function buildGray(): BillboardGui
	local gui = make("BillboardGui", NAME, nil, {
		Size = UDim2.fromOffset(BILLBOARD, BILLBOARD),
		LightInfluence = 0,
		AlwaysOnTop = true,
		ResetOnSpawn = false,
		Active = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local button = make("TextButton", "Button", gui, {
		Text = "",
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.4),
		Size = UDim2.fromScale(DISC, DISC),
		BackgroundColor3 = Color3.fromRGB(160, 160, 160),
		BorderSizePixel = 0,
	})
	corner(button, UDim.new(0.5, 0))
	make("Frame", "Shine", button, {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(200, 200, 200),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 2,
	})
	make("TextLabel", "MultiplierLabel", button, {
		Text = "×10",
		TextScaled = true,
		TextWrapped = true,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.7),
		Size = UDim2.fromScale(0.92, 0.3),
		ZIndex = 5,
	})
	make("TextLabel", "PriceLabel", button, {
		Text = "19",
		TextScaled = true,
		TextWrapped = true,
		BackgroundColor3 = Color3.fromRGB(120, 120, 120),
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 1.30),
		Size = UDim2.fromScale(1.3, 0.4),
		ZIndex = 5,
	})
	return gui
end

-- ===================================================== version HABILLÉE ===================================================
local function buildStyled(): BillboardGui
	local gui = free:Clone()
	gui.Name = NAME
	local button = gui:FindFirstChild("Button")
	assert(button and button:IsA("TextButton"), "ui014_bulle_payante : Button introuvable dans BB_TrainBubble.")

	-- Disque : plus petit et remonté, on garde le dégradé bleu, l'icône et le PopScale de la gratuite.
	button.Position = UDim2.fromScale(0.5, 0.4)
	button.Size = UDim2.fromScale(DISC, DISC)

	-- Liseré doré épais (remplace l'anneau sombre de la gratuite).
	local ring = button:FindFirstChild("Ring")
	assert(ring and ring:IsA("UIStroke"), "ui014_bulle_payante : Ring introuvable dans BB_TrainBubble.Button.")
	ring.Color = hex("FFD34D")
	ring.Thickness = 0.075
	-- Fin trait brun tout autour du liseré (un Frame, car un TextButton ne porte qu'un UIStroke en mode Border).
	local rimOuter = make("Frame", "RimOuter", button, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1.15, 1.15),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 0,
	})
	corner(rimOuter, UDim.new(0.5, 0))
	stroke(rimOuter, "RimOuterStroke", hex("8A4B00"), 0.02)

	-- Shine : reflet doré translucide qui tourne (Shine reste le PREMIER enfant du bouton, ShineFill son premier UIGradient).
	local shine = button:FindFirstChild("Shine")
	assert(shine and shine:IsA("Frame"), "ui014_bulle_payante : Shine introuvable dans BB_TrainBubble.Button.")
	local shineFill = shine:FindFirstChild("ShineFill")
	assert(shineFill and shineFill:IsA("UIGradient"), "ui014_bulle_payante : ShineFill introuvable.")
	shineFill.Rotation = 45
	shineFill.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, hex("FFF4B0")),
		ColorSequenceKeypoint.new(0.45, hex("FFD23F")),
		ColorSequenceKeypoint.new(1, hex("F5A300")),
	})
	shineFill.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.45, 0.45),
		NumberSequenceKeypoint.new(0.6, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	local shineRing = shine:FindFirstChild("ShineRing")
	if shineRing then
		shineRing:Destroy() -- le reflet est un voile, pas un disque : le liseré doré suffit
	end

	-- Icône Speed : en haut du disque, pour laisser la place au « ×N ».
	local icon = button:FindFirstChild("Icon")
	if icon and icon:IsA("ImageLabel") then
		icon.Position = UDim2.fromScale(0.5, 0.36)
		icon.Size = UDim2.fromScale(0.5, 0.5)
	end

	-- « ×N » : bas du disque, centré, sur 92 % de la largeur (« ×100 » reste lisible).
	local label = button:FindFirstChild("MultiplierLabel")
	assert(label and label:IsA("TextLabel"), "ui014_bulle_payante : MultiplierLabel introuvable.")
	label.Text = "×10"
	label.TextWrapped = true
	label.Position = UDim2.fromScale(0.5, 0.7)
	label.Size = UDim2.fromScale(0.92, 0.3)

	-- Étiquette de prix : du look du bouton violet Robux validé, sous le disque (enfant du bouton : elle gonfle avec lui).
	local pill = make("Frame", "PricePill", button, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 1.30), -- = 88 % de la hauteur du billboard
		Size = UDim2.fromScale(1.3, 0.4), -- = 78 % de large, 24 % de haut du billboard
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 6,
	})
	local lip = make("Frame", "Lip", pill, {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = hex("683087"),
		BorderSizePixel = 0,
		ZIndex = 6,
	})
	corner(lip, UDim.new(0.2, 0))
	stroke(lip, "Outline", hex("0D0D14"), 0.09)
	local face = make("Frame", "Face", pill, {
		Size = UDim2.fromScale(1, 0.86),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 7,
	})
	corner(face, UDim.new(0.2, 0))
	make("UIGradient", "FaceFill", face, {
		Rotation = 90,
		Color = ColorSequence.new(hex("C87EEC"), hex("B34CE5")),
	})
	local robux = make("ImageLabel", "RobuxIcon", pill, {
		Image = ROBUX_ICON,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0.07, 0.43),
		Size = UDim2.fromScale(0.74, 0.74),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 8,
	})
	local price = make("TextLabel", "PriceLabel", pill, {
		Text = "19",
		FontFace = label.FontFace, -- même police que « ×N » (Montserrat, comme la gratuite)
		TextScaled = true,
		TextWrapped = true,
		TextColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(0.95, 0.43),
		Size = UDim2.fromScale(0.58, 0.8),
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 8,
	})
	stroke(price, "Outline", Color3.new(0, 0, 0), 0.12, Enum.ApplyStrokeMode.Contextual)
	return gui
end

local gui = if STYLED then buildStyled() else buildGray()
gui.Parent = uiFolder
print(`[UI-014] {NAME} créée dans ReplicatedStorage/Assets/UI ({if STYLED then "habillée" else "grise"}).`)
