--!nolint
-- L-713 / L-745 : construit l'écran du crochetage UI_Lockpick (StarterGui) et le billboard BB_UnboxLuckGain
-- (ReplicatedStorage.Assets.UI) aux noms du contrat (src/shared/Contract/UI.luau), d'après la maquette UI-003 validée
-- par Clément le 10/12 (Figma 623:632, PC 1920 × 1022 ; téléphone 844 × 332) et les textes dans le style de
-- l'ouverture (fiche _Vault/UI/Textes_animes_ouverture.md). Aucun script n'est posé dans l'UI.
--
-- Rejouable : ce que ce script a construit porte l'attribut BuiltBy = "ui_lockpick_build" ; il le remplace à chaque
-- passage. Un UI_Lockpick ou un BB_UnboxLuckGain sans cet attribut n'est jamais touché (le script s'arrête).
-- Ordre : CIBLE = "LAB" d'abord (capture), puis CIBLE = "DEV". Toujours DRY_RUN = true en premier : rien n'est posé,
-- le script construit hors du jeu, vérifie les noms du contrat et décrit ce qu'il poserait.
-- ROLLBACK = true : retire seulement ce que ce script a posé.
-- APERCU = true (LAB seulement) : allume l'écran et écrit des textes d'exemple, pour la capture ; jamais en DEV.
--
-- Images : 6 Decals publiés au nom du groupe par tools/clement/publier_lockpick.ps1, qui écrit leurs ID ci-dessous.
-- Le bouton PressButton est une copie du bouton vert validé (Figma 263:2947, déjà en jeu : UI_Inventory EquipBestButton),
-- sans icône, texte « PRESS E ».

local CIBLE = "LAB" -- "LAB" ou "DEV" : le script refuse une autre place
local DRY_RUN = true
local ROLLBACK = false
local APERCU = false

local ID_TRACK = 74299492206575 -- UI_Lockpick_Track, écrit par publier_lockpick.ps1
local ID_TRACK_EDGE = 72004012922856 -- UI_Lockpick_TrackEdge, écrit par publier_lockpick.ps1
local ID_ZONE = 92901653023054 -- UI_Lockpick_Zone46, écrit par publier_lockpick.ps1
local ID_ZONE_FILL = 114373676136278 -- UI_Lockpick_Zone46_Fill, écrit par publier_lockpick.ps1
local ID_ZONE_GLOW = 79385756700311 -- UI_Lockpick_Zone46_Glow, écrit par publier_lockpick.ps1
local ID_NEEDLE = 125490917009432 -- UI_Lockpick_Needle, écrit par publier_lockpick.ps1

local PLACES = { LAB = 97573431489081, DEV = 131580149465482 }
local MARK = "ui_lockpick_build"

local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local InsertService = game:GetService("InsertService")

local log = {}
local function say(s) table.insert(log, s) end

assert(PLACES[CIBLE], "CIBLE doit valoir \"LAB\" ou \"DEV\"")
assert(game.PlaceId == PLACES[CIBLE], `Mauvaise place : {game.PlaceId}, attendu {CIBLE} ({PLACES[CIBLE]}). Rien n'est fait.`)
assert(not (APERCU and CIBLE ~= "LAB"), "APERCU seulement dans le LAB")

local assets = ReplicatedStorage:FindFirstChild("Assets")
local uiFolder = assets and assets:FindFirstChild("UI")
assert(uiFolder, "ReplicatedStorage.Assets.UI introuvable")

local oldScreen = StarterGui:FindFirstChild("UI_Lockpick")
local oldBoard = uiFolder:FindFirstChild("BB_UnboxLuckGain")
for _, old in { oldScreen, oldBoard } do
	if old and old:GetAttribute("BuiltBy") ~= MARK then
		error(`{old:GetFullName()} existe déjà et n'a pas été posé par ce script : rien n'est fait (à voir avec le Chef UI)`)
	end
end

if ROLLBACK then
	for _, old in { oldScreen, oldBoard } do
		if old then
			say(`retiré : {old:GetFullName()}`)
			if not DRY_RUN then old:Destroy() end
		end
	end
	if #log == 0 then say("rien à retirer") end
	return (if DRY_RUN then "[DRY_RUN] " else "") .. table.concat(log, "\n")
end

-- images ------------------------------------------------------------------------------------------------------------

local ids = { Track = ID_TRACK, TrackEdge = ID_TRACK_EDGE, Zone = ID_ZONE, ZoneFill = ID_ZONE_FILL, ZoneGlow = ID_ZONE_GLOW, Needle = ID_NEEDLE }
local images = {}
for key, decalId in ids do
	if decalId == 0 then
		assert(DRY_RUN, `ID_{key} vaut 0 : lancer d'abord publier_lockpick.ps1 (Clément), qui écrit les ID ici`)
		images[key] = ""
		say(`(image {key} pas encore publiée : vide dans ce DRY_RUN)`)
	else
		local ok, model = pcall(function() return InsertService:LoadAsset(decalId) end)
		assert(ok and model, `Decal {decalId} ({key}) illisible : {model}`)
		local decal = model:FindFirstChildWhichIsA("Decal", true)
		assert(decal, `Pas de Decal dans l'asset {decalId} ({key})`)
		images[key] = decal.Texture
		model:Destroy()
	end
end

-- outils ------------------------------------------------------------------------------------------------------------

local function hex(h) return Color3.fromHex(h) end
local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in props do o[k] = v end
	if parent then o.Parent = parent end
	return o
end
local CENTER = Vector2.new(0.5, 0.5)
local function grad2(parent, a, b, name)
	return new("UIGradient", { Name = name or "UIGradient", Rotation = 90, Color = ColorSequence.new(hex(a), hex(b)) }, parent)
end
local function grad3(parent, c, name)
	return new("UIGradient", { Name = name or "UIGradient", Rotation = 90, Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, hex(c[1])), ColorSequenceKeypoint.new(0.5, hex(c[2])), ColorSequenceKeypoint.new(1, hex(c[3])),
	}) }, parent)
end
-- disque plein (Frame + UICorner), centré dans son parent carré
local function disk(parent, name, size, color, z, dy, transparency)
	local f = new("Frame", {
		Name = name, AnchorPoint = CENTER, Position = UDim2.fromScale(0.5, 0.5 + (dy or 0)), Size = UDim2.fromScale(size, size),
		BackgroundColor3 = hex(color), BackgroundTransparency = transparency or 0, BorderSizePixel = 0, ZIndex = z,
	}, parent)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, f)
	return f
end
local function picture(parent, name, image, z, size, color)
	return new("ImageLabel", {
		Name = name, Image = image, ImageColor3 = hex(color or "FFFFFF"), BackgroundTransparency = 1, BorderSizePixel = 0,
		AnchorPoint = CENTER, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(size or 1, size or 1), ZIndex = z,
	}, parent)
end

-- Textes dans le style de l'ouverture (fiche § 1) : Montserrat Heavy italique, contour 0,12 × taille (0,10 de la
-- hauteur de la boîte en ScaledSize, comme le bouton validé : boîte = 1,19 × taille), dégradé vertical à 3 arrêts,
-- ombre pleine = TextLabel frère « <Nom>Shadow » couleur du contour, décalé vers le bas de 0,7 × taille × k.
local FONT_OUV = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy, Enum.FontStyle.Italic)
local FONT_HUD = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal)
local ROLES = {
	VERT = { c = { "CDFFB1", "B8FB9B", "9EF888" }, stroke = "140617", shadow = "140617", k = 0.16 },
	ROUGE = { c = { "F59E86", "F38270", "F2625E" }, stroke = "140617", shadow = "140617", k = 0.16 },
	OR = { c = { "FFF9CF", "FADF9F", "F4C579" }, stroke = "482500", shadow = "351900", k = 0.21 },
	BLANC = { c = { "FFFFFF", "FFF9EA", "FFF3D6" }, stroke = "160F14", shadow = "160F14", k = 0.12 },
}
local BOX = 1.19 -- hauteur de la boîte / taille du texte (bouton validé : 35,7 px pour 30)

local function label(parent, name, font, center, size, z, color, strokeColor, strokeK, sizeConstraint)
	local l = new("TextLabel", {
		Name = name, Text = "", FontFace = font, TextScaled = true, TextWrapped = true, TextColor3 = hex(color),
		BackgroundTransparency = 1, BorderSizePixel = 0, AnchorPoint = CENTER, Position = center, Size = size, ZIndex = z,
		SizeConstraint = sizeConstraint or Enum.SizeConstraint.RelativeXY,
	}, parent)
	new("UIStroke", {
		Color = hex(strokeColor), Thickness = strokeK, StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
		LineJoinMode = Enum.LineJoinMode.Round, ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
	}, l)
	return l
end
-- texte + ombre ; center et size en UDim2 ; renvoie le texte et son ombre
local function openingText(parent, name, role, center, size, z, sizeConstraint)
	local r = ROLES[role]
	local dy = 0.7 * r.k / BOX * size.Y.Scale -- décalage de l'ombre, en part du parent
	local shadow = label(parent, name .. "Shadow", FONT_OUV, center + UDim2.fromScale(0, dy), size, z - 1, r.shadow, r.shadow, 0.10, sizeConstraint)
	local main = label(parent, name, FONT_OUV, center, size, z, "FFFFFF", r.stroke, 0.10, sizeConstraint)
	grad3(main, r.c)
	return main, shadow
end

-- UI_Lockpick -------------------------------------------------------------------------------------------------------
-- Maquette PC 1920 × 1022 : Dial 347,5 px carré, centre (1363, 542) = (0,71 ; 0,53) de l'écran, taille 0,34 de la
-- hauteur ; même proportion au téléphone (Dial 112,9 sur 332).

local screen = new("ScreenGui", {
	Name = "UI_Lockpick", Enabled = APERCU, ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 30, -- comme la version grise du code
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
screen:SetAttribute("BuiltBy", MARK)

local DIAL = 0.34
local dial = new("Frame", {
	Name = "Dial", AnchorPoint = CENTER, Position = UDim2.fromScale(0.71, 0.53), Size = UDim2.fromScale(DIAL, DIAL),
	SizeConstraint = Enum.SizeConstraint.RelativeYY, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 1,
}, screen)
new("UIAspectRatioConstraint", { AspectRatio = 1 }, dial)

-- Base : dégradé 101A52 → 050A24, contour noir 12,2 px dehors (1,07), ombre portée noire 55 % adoucie
disk(dial, "BaseShadow", 1.10, "000000", 1, 0.02, 0.6)
disk(dial, "BaseRim", 1.07, "000000", 2)
grad2(disk(dial, "Base", 1, "FFFFFF", 3), "101A52", "050A24")

-- Dots : 24 points 8FB0FF de 7,6 px sur un rayon de 0,29 du cercle, tous les 15° à partir de 3 h ; 90 % aux 4 points
-- cardinaux, 40 % aux autres
local dots = new("Frame", { Name = "Dots", AnchorPoint = CENTER, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1, ZIndex = 4 }, dial)
for i = 0, 23 do
	local a = math.rad(i * 15)
	local d = new("Frame", {
		Name = string.format("Dot%02d", i + 1), AnchorPoint = CENTER,
		Position = UDim2.fromScale(0.5 + 0.29 * math.cos(a), 0.5 + 0.29 * math.sin(a)), Size = UDim2.fromScale(0.022, 0.022),
		BackgroundColor3 = hex("8FB0FF"), BackgroundTransparency = if i % 6 == 0 then 0.1 else 0.6, BorderSizePixel = 0, ZIndex = 1,
	}, dots)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, d)
end

-- Track : anneau 0,70..1 en dégradé 2B3FA6 → 121C5E, liserés 7FA0FF
grad2(picture(dial, "Track", images.Track, 5), "2B3FA6", "121C5E")
picture(dial, "TrackEdge", images.TrackEdge, 6, 1, "7FA0FF")

-- Zone (contrat) : arc de 46° vers le haut, tourné par le code. Halo vert 50 %, liseré blanc, remplissage 9AFF09 → 48FF14
local zone = new("Frame", { Name = "Zone", AnchorPoint = CENTER, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 7 }, dial)
local glow = picture(zone, "Glow", images.ZoneGlow, 1, 1.25, "48FF14")
glow.ImageTransparency = 0.5
picture(zone, "Border", images.Zone, 2)
grad2(picture(zone, "Fill", images.ZoneFill, 3), "9AFF09", "48FF14")

-- Hub : disque 0,46, liseré 7FA0FF de 7 px dedans, dégradé 1A2670 → 070C30
local hub = disk(dial, "Hub", 0.46, "7FA0FF", 8)
grad2(disk(hub, "Face", 0.913, "FFFFFF", 1), "1A2670", "070C30")

-- Needle (contrat) : aiguille vers le haut (0,46 → 0,97 du rayon, donc de 0,015 à 0,27 de l'image), tournée par le code ;
-- dégradé de la lame FFD91C (pointe) → FFF8D7 (45 %) → FFFFFF, contour noir dans l'image
local needle = picture(dial, "Needle", images.Needle, 9)
new("UIGradient", { Rotation = 90, Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, hex("FFD91C")), ColorSequenceKeypoint.new(0.015, hex("FFD91C")),
	ColorSequenceKeypoint.new(0.13, hex("FFF8D7")), ColorSequenceKeypoint.new(0.27, hex("FFFFFF")), ColorSequenceKeypoint.new(1, hex("FFFFFF")),
}) }, needle)

-- StepLabel (contrat, « 1/4 ») : style du HUD de la maquette (blanc, contour noir 6,1 px, ombre noire 4,7 px), 47 px
-- sur 1022, centré sur le cercle. Ombre : StepLabelShadow (le code y recopie Text).
do
	local h = DIAL * 47 * BOX / 347.5 -- hauteur de la boîte, en part de la hauteur de l'écran
	local size = UDim2.fromScale(0.12, h)
	local yz = UDim2.fromScale(0.71, 0.53)
	label(screen, "StepLabelShadow", FONT_HUD, yz + UDim2.fromScale(0, h * 0.1 / BOX), size, 2, "000000", "000000", 0.107, Enum.SizeConstraint.RelativeYY)
	label(screen, "StepLabel", FONT_HUD, yz, size, 3, "FFFFFF", "000000", 0.107, Enum.SizeConstraint.RelativeYY)
end

-- ResultLabel (contrat) : au-dessus du cercle, style de l'ouverture, 46 px sur 1022. Deux dégradés : GradientGood (vert,
-- allumé) et GradientBad (rouge, éteint) ; le code allume l'un ou l'autre au lieu de changer TextColor3.
do
	local h = 46 * BOX / 1022
	local main = openingText(screen, "ResultLabel", "VERT", UDim2.new(0.71, 0, 0.36, -10 - 0), UDim2.fromScale(0.62, h), 5, Enum.SizeConstraint.RelativeYY)
	-- ancrage en bas : le bas du texte reste à 10 px au-dessus du cercle (haut du cercle = 0,53 - 0,17 = 0,36)
	for _, l in { main, screen:FindFirstChild("ResultLabelShadow") } do
		l.AnchorPoint = Vector2.new(0.5, 1)
	end
	main.UIGradient.Name = "GradientGood"
	local bad = grad3(main, ROLES.ROUGE.c, "GradientBad")
	bad.Enabled = false
end

-- PressButton (contrat) : le bouton vert validé, sous le cercle (haut du bouton 8 px sous le cercle, comme au PC et au
-- téléphone), 90 px de haut sur 1022 ; sa taille mini et maxi validée (ValidatedSize) est gardée.
do
	local src = StarterGui:FindFirstChild("UI_Inventory")
	src = src and src:FindFirstChild("Root")
	src = src and src:FindFirstChild("Window")
	src = src and src:FindFirstChild("Header")
	src = src and src:FindFirstChild("EquipBestButton")
	assert(src, "Bouton validé introuvable : StarterGui.UI_Inventory.Root.Window.Header.EquipBestButton")
	local b = src:Clone()
	b.Name = "PressButton"
	b.AnchorPoint = Vector2.new(0.5, 0)
	b.Position = UDim2.new(0.71, 0, 0.53 + DIAL / 2, 8)
	b.Size = UDim2.fromScale(0.284, 0.088)
	b.SizeConstraint = Enum.SizeConstraint.RelativeYY
	b.ZIndex = 6
	for _, n in { "Icon", "BurstImg" } do -- pas d'icône dans la maquette ; sans BurstImg, les éclats du clic sont des ronds
		local c = b:FindFirstChild(n)
		if c then c:Destroy() end
	end
	for _, n in { "Label", "LabelShadow" } do
		local l = b:FindFirstChild(n)
		assert(l and l:IsA("TextLabel"), `PressButton.{n} manquant dans le bouton validé`)
		l.Text = "PRESS E"
		l.Position = UDim2.fromScale(0.5, l.Position.Y.Scale)
		l.Size = UDim2.fromScale(0.6, l.Size.Y.Scale)
	end
	-- ValidatedSize (142 × 44 au moins, 290 × 90 au plus) vient du bouton validé : gardé tel quel
	b.Parent = screen
end

-- BB_UnboxLuckGain ---------------------------------------------------------------------------------------------------
-- Au-dessus du compteur « ×N LUCK » (BB_UnboxOdds : 6 × 2,6 studs à 2,3 studs). Disposition de la maquette L-713 :
-- Amount vert (50), Streak blanc (34, caché), SuperLuck caché : Label or (70), Total blanc (36). Le gain du SUPER LUCK!
-- s'affiche dans Amount (maquette validée) : SuperLuck.Gain existe mais reste caché.

local board = new("BillboardGui", {
	Name = "BB_UnboxLuckGain", Size = UDim2.fromScale(8, 2.6), StudsOffsetWorldSpace = Vector3.new(0, 5, 0),
	AlwaysOnTop = true, LightInfluence = 0, MaxDistance = 300, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, ClipsDescendants = false,
})
board:SetAttribute("BuiltBy", MARK)

local amount = openingText(board, "Amount", "VERT", UDim2.fromScale(0.5, 0.838), UDim2.fromScale(0.7, 0.278), 3)
local streak, streakShadow = openingText(board, "Streak", "BLANC", UDim2.fromScale(0.5, 0.569), UDim2.fromScale(0.5, 0.19), 3)
streak.Visible = false
streakShadow.Visible = false
local super = new("Frame", { Name = "SuperLuck", AnchorPoint = CENTER, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ZIndex = 4 }, board)
openingText(super, "Label", "OR", UDim2.fromScale(0.5, 0.468), UDim2.fromScale(0.98, 0.39), 3)
openingText(super, "Total", "BLANC", UDim2.fromScale(0.5, 0.116), UDim2.fromScale(0.6, 0.2), 3)
local gain, gainShadow = openingText(super, "Gain", "OR", UDim2.fromScale(0.5, 0.838), UDim2.fromScale(0.7, 0.278), 3)
gain.Visible = false
gainShadow.Visible = false

-- aperçu (LAB) -------------------------------------------------------------------------------------------------------
local SAMPLE = {
	[screen] = { StepLabel = "1/4", ResultLabel = "+1.5 LUCK" },
	[board] = { Amount = "+1.5 LUCK", Streak = "x2 STREAK" },
	[super] = { Label = "SUPER LUCK!", Total = "×3.40 LUCK", Gain = "+2.0" },
}
if APERCU then
	for parent, texts in SAMPLE do
		for name, text in texts do
			for _, n in { name, name .. "Shadow" } do
				local l = parent:FindFirstChild(n)
				if l then l.Text = text end
			end
		end
	end
	super.Visible = true
end

-- vérification des noms du contrat (src/shared/Contract/UI.luau) ------------------------------------------------------
local function path(root, p)
	local o = root
	for part in string.gmatch(p, "[^%.]+") do
		o = o and o:FindFirstChild(part)
	end
	return o
end
local CONTRACT = {
	{ screen, "Dial", "GuiObject" }, { screen, "Dial.Needle", "GuiObject" }, { screen, "Dial.Zone", "GuiObject" },
	{ screen, "PressButton", "GuiButton" }, { screen, "StepLabel", "TextLabel" }, { screen, "ResultLabel", "TextLabel" },
	{ board, "Amount", "TextLabel" }, { board, "Streak", "TextLabel" }, { board, "SuperLuck", "Frame" },
	{ board, "SuperLuck.Label", "TextLabel" }, { board, "SuperLuck.Gain", "TextLabel" }, { board, "SuperLuck.Total", "TextLabel" },
}
for _, c in CONTRACT do
	local o = path(c[1], c[2])
	assert(o and o:IsA(c[3]), `{c[1].Name}.{c[2]} manquant ou pas un {c[3]}`)
end
for _, root in { screen, board } do
	for _, d in root:GetDescendants() do
		assert(not d:IsA("LuaSourceContainer"), `script trouvé dans {d:GetFullName()}`)
	end
end
say(`contrat : {#CONTRACT} éléments présents, aucun script`)
say(`UI_Lockpick : {#screen:GetDescendants()} objets ; BB_UnboxLuckGain : {#board:GetDescendants()} objets`)

if DRY_RUN then
	screen:Destroy()
	board:Destroy()
	say(`[DRY_RUN] {CIBLE} : rien n'est posé. Remplacerait : UI_Lockpick {if oldScreen then "oui" else "non"}, BB_UnboxLuckGain {if oldBoard then "oui" else "non"}`)
	return table.concat(log, "\n")
end

if oldScreen then oldScreen:Destroy() end
if oldBoard then oldBoard:Destroy() end
screen.Parent = StarterGui
board.Parent = uiFolder
say(`{CIBLE} : posé StarterGui.UI_Lockpick et ReplicatedStorage.Assets.UI.BB_UnboxLuckGain{if APERCU then " (APERCU : écran allumé, textes d'exemple)" else ""}`)
return table.concat(log, "\n")
