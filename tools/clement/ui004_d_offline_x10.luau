--!nocheck
-- ui004_d_offline_x10.luau (UI-004, partie D, L-650) : à lancer en Edit, dans le LAB puis dans le DEV (après accord de Clément).
--
-- Habille le DoubleButton de StarterGui/UI_Offline en bouton payant ×10 (Robux), à côté de CLAIM qui reste gratuit.
-- HABILLAGE SEULEMENT : tous les noms restent (DoubleButton, Content, RobuxIcon, PriceLabel, TwoXTag, Lip, Face, Quilt,
-- Rim, Shade, UISizeConstraint). ClaimButton, Amount, EarnedLabel, CashIcon, Flyer, la fenêtre : pas touchés.
--   - couleurs = le violet Robux validé (28/11, RobuxBuyButton, fiche Boutons_valides) : rebord #683087, face #C87EEC
--     (haut) vers #B34CE5 (bas), contour #0D0D14 (0,055), contour intérieur blanc 0,0625 (recette du 29/11), quilt 87198718489515.
--     Pas de soleil (règle du 26/11 : pas de sunburst sur un bouton d'achat Robux) ;
--   - icône Robux entourée de 8 copies sombres, prix en Montserrat Black blanc contour sombre (PriceLabel : « 99 » en exemple,
--     le code écrit le vrai prix de Cantin) ;
--   - TwoXTag : l'étiquette dorée « ×10 » (Luckiest Guy, dégradé or, contour brun #4A2E06), inclinée, qui dépasse en haut à droite ;
--     le code écrit « ×10 » ;
--   - trois étincelles (image des cartes de la boutique) et l'attribut Gleam = Loop sur l'étiquette (reflet qui passe) ;
--   - Size en Scale (0,4 × 0,26 de la fenêtre, un peu plus haut que CLAIM pour donner envie) ; UISizeConstraint : 44 px de haut au moins.
-- Aucun script. Rien supprimé hors de ce que ce script a lui-même posé (Sparkle_*, IconOutline) lors d'un lancement précédent.
-- Sauvegarde : ServerStorage/MapBackups/2026-12-08_UI004_D_OfflineX10 (copie de UI_Offline avant changement).

-- 08/12 : validé par Clément sur les captures du LAB (« Oui, mets-le en DEV ») : accepté aussi dans le DEV.
local LAB_PLACE_ID = 97573431489081
local DEV_PLACE_ID = 131580149465482
if game.PlaceId ~= LAB_PLACE_ID and game.PlaceId ~= DEV_PLACE_ID then
	error(("ui004_d_offline_x10 : refus, ni le LAB ni le DEV (PlaceId %d)"):format(game.PlaceId))
end

local SG = game:GetService("StarterGui")
local SS = game:GetService("ServerStorage")
local CHS = game:GetService("ChangeHistoryService")

local INK = Color3.fromHex("#0D0D14")
local WHITE = Color3.new(1, 1, 1)
local QUILT = "rbxassetid://87198718489515"
local ROBUX_ICON = "rbxassetid://139320447847280"

local function dig(root, ...)
	local cur = root
	for _, name in { ... } do
		cur = cur and cur:FindFirstChild(name)
	end
	return cur
end

local screen = SG:FindFirstChild("UI_Offline") or error("UI_Offline absent de StarterGui")
local button = dig(screen, "Root", "Window", "DoubleButton") or error("UI_Offline...DoubleButton introuvable")
local lip, face, content, tag = button:FindFirstChild("Lip"), button:FindFirstChild("Face"), button:FindFirstChild("Content"), button:FindFirstChild("TwoXTag")
if not (lip and face and content and tag) then
	error("DoubleButton : Lip, Face, Content ou TwoXTag manque (structure inattendue)")
end

-- Étincelle des cartes de la boutique (image validée), si la boutique est là.
local shopSparkle = dig(SG, "UI_RobuxShop_v2", "Root", "Window", "List", "Content", "GamepassesSection", "Grid", "Template", "Sparkles", "Sparkle1")
local sparkImage = if shopSparkle and shopSparkle:IsA("ImageLabel") then shopSparkle.Image else ""

-- Sauvegarde.
local mapBackups = SS:FindFirstChild("MapBackups")
if not mapBackups then
	mapBackups = Instance.new("Folder")
	mapBackups.Name = "MapBackups"
	mapBackups.Parent = SS
end
local backupName = "2026-12-08_UI004_D_OfflineX10"
local suffix = 1
while mapBackups:FindFirstChild(backupName) do
	suffix += 1
	backupName = "2026-12-08_UI004_D_OfflineX10_" .. suffix
end
local backup = Instance.new("Folder")
backup.Name = backupName
backup:SetAttribute("Note", "UI_Offline avant ui004_d_offline_x10.luau")
backup.Parent = mapBackups
screen:Clone().Parent = backup

local recording = CHS:TryBeginRecording("UI004 D Offline x10")

local function gradientColor(gradient, ...)
	local keys = {}
	for _, k in { ... } do
		table.insert(keys, ColorSequenceKeypoint.new(k[1], Color3.fromHex(k[2])))
	end
	gradient.Color = ColorSequence.new(keys)
end

local function mixWhite(hex, part)
	local c = Color3.fromHex(hex)
	return c:Lerp(WHITE, part)
end

local function setStroke(stroke, props)
	for k, v in props do
		local ok = pcall(function()
			stroke[k] = v
		end)
		if not ok then
			warn("[ui004_d_offline_x10] propriété UIStroke ignorée : " .. k)
		end
	end
end

-- Taille et place : un peu plus haut que CLAIM (0,4 × 0,16), 44 px au moins.
button.AnchorPoint = Vector2.new(0.5, 0.5)
button.Position = UDim2.fromScale(0.73, 0.81)
button.Size = UDim2.fromScale(0.4, 0.26)
local limit = button:FindFirstChildOfClass("UISizeConstraint")
if not limit then
	limit = Instance.new("UISizeConstraint")
	limit.Parent = button
end
limit.MinSize = Vector2.new(limit.MinSize.X, 44)

-- Rebord et contour noir.
lip.BackgroundColor3 = Color3.fromHex("#683087")
local lipStroke = lip:FindFirstChildOfClass("UIStroke")
if lipStroke then
	setStroke(lipStroke, {
		Color = INK,
		Thickness = 0.055,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
		BorderStrokePosition = Enum.BorderStrokePosition.Outer,
	})
end

-- Face : dégradé violet validé, quilt, contour intérieur blanc.
face.BackgroundColor3 = WHITE
local faceGradient = face:FindFirstChildOfClass("UIGradient")
if faceGradient then
	faceGradient.Rotation = 90
	gradientColor(faceGradient, { 0, "#C87EEC" }, { 1, "#B34CE5" })
end
local quilt = face:FindFirstChild("Quilt")
if quilt and quilt:IsA("ImageLabel") then
	quilt.Image = QUILT
	quilt.ScaleType = Enum.ScaleType.Tile
	quilt.ImageTransparency = 0.91
	quilt.ImageColor3 = WHITE
end
local rim = face:FindFirstChild("Rim")
local rimStroke = rim and rim:FindFirstChildOfClass("UIStroke")
if rimStroke then
	setStroke(rimStroke, {
		Color = WHITE,
		Thickness = 0.0625,
		Transparency = 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
		BorderStrokePosition = Enum.BorderStrokePosition.Inner,
	})
	local fade = rimStroke:FindFirstChildOfClass("UIGradient")
	if fade then
		fade.Rotation = 90
		fade.Color = ColorSequence.new(Color3.fromHex("#C87EEC"), mixWhite("#C87EEC", 0.7))
		fade.Transparency = NumberSequence.new(0)
	end
end

-- Contenu : icône Robux puis prix, centrés (recette de RobuxBuyButton).
content.AnchorPoint = Vector2.new(0.5, 0.5)
content.Position = UDim2.fromScale(0.5, 0.44)
content.Size = UDim2.fromScale(0.9, 0.7)
local layout = content:FindFirstChildOfClass("UIListLayout")
if layout then
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Padding = UDim.new(0.03, 0)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
end
local robux = content:FindFirstChild("RobuxIcon")
if robux and robux:IsA("ImageLabel") then
	robux.Image = ROBUX_ICON
	robux.ScaleType = Enum.ScaleType.Fit
	robux.Size = UDim2.fromScale(0.3, 1)
	robux.LayoutOrder = 1
	local outline = robux:FindFirstChild("IconOutline")
	if outline then
		outline:Destroy() -- le nôtre, d'un lancement précédent
	end
	outline = Instance.new("Frame")
	outline.Name = "IconOutline"
	outline.BackgroundTransparency = 1
	outline.Size = UDim2.fromScale(1, 1)
	outline.ZIndex = robux.ZIndex - 1
	local step = 0.075
	local index = 0
	for _, offset in { { 1, 0 }, { 1, 1 }, { 0, 1 }, { -1, 1 }, { -1, 0 }, { -1, -1 }, { 0, -1 }, { 1, -1 } } do
		index += 1
		local copy = Instance.new("ImageLabel")
		copy.Name = "Edge" .. index
		copy.BackgroundTransparency = 1
		copy.Image = ROBUX_ICON
		copy.ImageColor3 = INK
		copy.ScaleType = Enum.ScaleType.Fit
		copy.Size = UDim2.fromScale(1, 1)
		copy.Position = UDim2.fromScale(offset[1] * step, offset[2] * step)
		copy.ZIndex = robux.ZIndex - 1
		copy.Parent = outline
	end
	outline.Parent = robux
end
local price = content:FindFirstChild("PriceLabel")
if price and price:IsA("TextLabel") then
	price.Text = "99" -- exemple de la maquette : le code écrit le vrai prix (Cantin)
	price.Font = Enum.Font.GothamBlack
	price.TextColor3 = WHITE
	price.TextScaled = true
	price.TextWrapped = true
	price.TextXAlignment = Enum.TextXAlignment.Left
	price.Size = UDim2.fromScale(0.55, 0.9)
	price.LayoutOrder = 2
	local stroke = price:FindFirstChildOfClass("UIStroke")
	if stroke then
		setStroke(stroke, {
			Color = INK,
			Thickness = 0.16,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
		})
	end
	if not price:FindFirstChildOfClass("UITextSizeConstraint") then
		local textLimit = Instance.new("UITextSizeConstraint")
		textLimit.MinTextSize = 11
		textLimit.Parent = price
	end
end

-- Étiquette dorée « ×10 » qui dépasse en haut à droite.
tag.Text = "×10"
tag.Font = Enum.Font.LuckiestGuy
tag.TextColor3 = WHITE
tag.TextScaled = true
tag.TextWrapped = true
tag.AnchorPoint = Vector2.new(0.5, 0.5)
tag.Position = UDim2.fromScale(0.86, 0)
tag.Size = UDim2.fromScale(0.5, 0.9)
tag.Rotation = 14
tag.ZIndex = 12
local tagStroke = tag:FindFirstChildOfClass("UIStroke")
if tagStroke then
	setStroke(tagStroke, {
		Color = Color3.fromHex("#4A2E06"),
		Thickness = 0.09,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
		StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
		LineJoinMode = Enum.LineJoinMode.Round,
	})
end
local gold = tag:FindFirstChild("Gold")
if gold then
	gold:Destroy()
end
gold = Instance.new("UIGradient")
gold.Name = "Gold"
gold.Rotation = 90
gold.Color = ColorSequence.new(Color3.fromHex("#FFF3A0"), Color3.fromHex("#FFB81C"))
gold.Parent = tag
tag:SetAttribute("Gleam", "Loop") -- reflet qui passe (même attribut que ItemName des cartes de la boutique)

-- Trois petites étincelles autour du bouton.
for _, child in button:GetChildren() do
	if string.sub(child.Name, 1, 8) == "Sparkle_" then
		child:Destroy()
	end
end
if sparkImage ~= "" then
	local specs = { { -0.05, 0.02, 0.05, 0.2 }, { 0.96, 0.93, 0.035, 0.14 }, { 0.15, 1.02, 0.03, 0.1 } }
	for index, spec in specs do
		local sparkle = Instance.new("ImageLabel")
		sparkle.Name = "Sparkle_" .. index
		sparkle.AnchorPoint = Vector2.new(0.5, 0.5)
		sparkle.Position = UDim2.fromScale(spec[1], spec[2])
		sparkle.Size = UDim2.fromScale(spec[3], spec[4])
		sparkle.BackgroundTransparency = 1
		sparkle.Image = sparkImage
		sparkle.ImageTransparency = 0.15
		sparkle.ZIndex = 13
		local ratio = Instance.new("UIAspectRatioConstraint")
		ratio.AspectRatio = 1
		ratio.Parent = sparkle
		sparkle.Parent = button
	end
end

if recording then
	CHS:FinishRecording(recording, Enum.FinishRecordingOperation.Commit)
end
print("[ui004_d_offline_x10] DoubleButton habillé en ×10 violet. Sauvegarde : ServerStorage/MapBackups/" .. backupName)
if sparkImage == "" then
	warn("[ui004_d_offline_x10] boutique v2 absente : pas d'étincelles (image des cartes introuvable)")
end
