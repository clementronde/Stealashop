--!nonstrict
-- ui021_alerte_police.luau (UI-021, demandes de Clément du 13/12 : « l'UI quand on se fait braquer » et « le bloc tic de la
-- police, pas le texte »). À lancer en Edit par l'exécutant Studio, dans le LAB (ou le DEV), jamais le TEST.
-- NON LANCÉ à l'écriture de ce fichier. Maquette : Figma « Steal a Shop — UI », page Actuel, section « UI-021 (13/12) » (v1)
-- et section « UI-021 v2 (passe 2, 13/12) » (v2, critique ChatGPT du 13/12 triée). Ce script applique la V2.
-- V2 : (1) l'action d'abord : « HIT THEM! » est la plus grosse ligne du bandeau (Hint, texte en dégradé jaune, sans barre
-- sombre), le nom du voleur passe en ligne secondaire blanche ; (2) alerte et bloc de la police côte à côte (le code les
-- place en pixels, un seul groupe centré) : plus d'attribut PoliceStackY ; (3) le bloc affiche « 9s » (plus de Caption
-- « POLICE ») et, à 0, un impact net (voir la liaison) avec un flash blanc plein écran : UI_HUD.PoliceFlash.
--
-- Fait deux choses, sans changer un seul nom du contrat :
--   1. StarterGui/UI_TheftAlert : le bandeau existant (Banner) est refait au plus près de la maquette.
--      - ThiefName, ItemName et Arrow SORTENT du cadre caché Banner.Unused (L-175) et passent dans Banner : sans cela le
--        code les écrit mais on ne les voit pas.
--      - Ajoute Banner.ItemChip (pastille sombre derrière ItemName) et Banner.Hint + Hint.HintLabel (« HIT THEM! », la ligne
--        la plus grosse, facultative pour le code). Aucun bouton : la batte s'équipe seule (PvP.AutoEquipBatOnAlert).
--      - Banner.Studs caché (pas de tenons). Veil et ses 4 bords restent tels quels (dégradé d'UI discret, pas de halo).
--      - Plus d'attribut PoliceStackY (V1) : quand le bloc de la police est visible, le code pose le bloc à GAUCHE du bandeau,
--        en pixels, un seul groupe centré (largeur du groupe = bloc + écart de 0,15 × bloc + bandeau) ; sans bloc, le bandeau
--        reste centré. Facultatif : sans PoliceBlock, rien ne bouge.
--   2. StarterGui/UI_HUD/PoliceBlock (NOUVEAU, facultatif, invisible au départ) : le bloc carré de la police, chiffre dedans.
--      Le code l'allume à la place du texte « POLICE IN 9s » de HeistTimer (qui reste pour « HEIST: 7s »), écrit Number.Text
--      = secondes, anime le bloc à chaque seconde (voir la tâche, « Résultat ») et peint Face.BackgroundColor3.
--      Noms : PoliceBlock, PoliceBlock.Lip, PoliceBlock.Face, PoliceBlock.Number (« 9s » : secondes + « s » ; V2 : plus de
--      Caption). Et UI_HUD.PoliceFlash (V2, facultatif) : voile blanc plein écran, transparence 1 au repos, le code le fait
--      passer à 0,68 puis à 1 en 0,12 s à l'impact (0 s). Rien d'autre.
--      Le HUD ne bouge pas par ailleurs : PoliceBlock est le seul ajout, demandé par Clément.
--
-- Polices : Montserrat Heavy (Enum.Font.GothamBlack), contour noir UIStroke ScaledSize 0,09, jointure ROUND (pas de pointes).
-- Coins presque droits : UICorner 0,055. Pas de fond blanc. Tout en Scale + UIAspectRatioConstraint.
--
-- Constantes :
--   DRY_RUN = true : rien n'est écrit ; le script dit ce qu'il ferait et imprime les mesures aux 5 tailles.
-- Rejouable : PoliceBlock est recréé, les éléments de l'alerte sont retrouvés par leur nom. Sauvegarde avant d'écrire :
--   ServerStorage/MapBackups/<date>_UI_alerte_police_avant (copies de UI_TheftAlert et de UI_HUD).
-- Aucun script laissé dans l'UI.

local DRY_RUN = true

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local BACKUP_TAG = "UI_alerte_police_avant"

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")

assert(RunService:IsEdit(), "ui021_alerte_police : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`ui021_alerte_police : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

local alertGui = StarterGui:FindFirstChild("UI_TheftAlert")
local hud = StarterGui:FindFirstChild("UI_HUD")
assert(alertGui and hud, "ui021_alerte_police : UI_TheftAlert ou UI_HUD introuvable dans StarterGui.")
local banner = alertGui:FindFirstChild("Banner")
assert(banner, "ui021_alerte_police : UI_TheftAlert.Banner introuvable.")

local hex = Color3.fromHex

-- Mesures --------------------------------------------------------------------------------------------------------------
-- Bandeau V2 : largeur 0,521 de l'écran (440 sur 844), rapport 440/80, plafonné à 640 × 116 ; bloc : 0,205 de la hauteur,
-- plafonné à 116 ; écart entre bloc et bandeau : 0,15 × bloc.
local BANNER_W, BANNER_RATIO, BANNER_MAX_W, BANNER_MAX_H = 0.521, 440 / 80, 640, 116
local GAP = 0.15
local BLOCK_H, BLOCK_MAX = 0.205, 116
local SIZES = { { 844, 332 }, { 667, 317 }, { 1024, 710 }, { 1366, 710 }, { 1920, 1022 }, { 844, 390 } }
local worst = math.huge
for _, size in SIZES do
	local w, h = size[1], size[2]
	local bw = math.min(BANNER_W * w, BANNER_MAX_W, BANNER_MAX_H * BANNER_RATIO)
	local bh = bw / BANNER_RATIO
	local k = bh / 80 -- texte de la maquette V2 (base 80 px de haut) : Title 13 (plancher 11 par UITextSizeConstraint), ThiefName 17, ItemName 16, HintLabel 32
	local blockPx = math.min(BLOCK_H * h, BLOCK_MAX)
	local kb = blockPx / 80 -- texte du bloc (base 80 px) : Number 40
	local small = math.min(math.max(13 * k, 11), 17 * k, 16 * k, 40 * kb)
	worst = math.min(worst, small)
	local groupW = blockPx + GAP * blockPx + bw
	assert(groupW <= 0.9 * w, `ui021_alerte_police : groupe bloc + bandeau trop large à {w}×{h} ({math.floor(groupW)} px).`)
	print(
		`[UI-021] {w}×{h} : bandeau {math.floor(bw)}×{math.floor(bh)} px (Title {string.format("%.1f", math.max(13 * k, 11))} px, ThiefName {string.format("%.1f", 17 * k)}, `
			.. `ItemName {string.format("%.1f", 16 * k)}, HintLabel {string.format("%.1f", 32 * k)}), bloc {math.floor(blockPx)} px (Number {string.format("%.1f", 40 * kb)}) `
			.. `; groupe côte à côte {math.floor(groupW)} px sur {w} ; haut du bandeau et du bloc à {math.floor(0.159 * h)} px (sous la barre Roblox)`
	)
end
assert(worst >= 11, `ui021_alerte_police : texte le plus petit {worst} px, il en faut 11 au moins.`)
print(`[UI-021] {if DRY_RUN then "DRY_RUN, rien n'est écrit" else "écriture"} ; plus petit texte {string.format("%.1f", worst)} px (≥ 11).`)
if DRY_RUN then
	return
end

-- Sauvegarde -----------------------------------------------------------------------------------------------------------
local backups = ServerStorage:FindFirstChild("MapBackups") or Instance.new("Folder")
backups.Name = "MapBackups"
backups.Parent = ServerStorage
local backupName = `{os.date("!%Y-%m-%d")}_{BACKUP_TAG}`
local oldBackup = backups:FindFirstChild(backupName)
if oldBackup then
	oldBackup:Destroy()
end
local backup = Instance.new("Folder")
backup.Name = backupName
alertGui:Clone().Parent = backup
hud:Clone().Parent = backup
backup.Parent = backups

-- Aides ----------------------------------------------------------------------------------------------------------------
local function stroke(parent: Instance, thickness: number, color: Color3?, mode: Enum.ApplyStrokeMode?)
	local s = parent:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
	s.Color = color or Color3.new(0, 0, 0)
	s.Thickness = thickness
	s.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
	s.ApplyStrokeMode = mode or Enum.ApplyStrokeMode.Contextual
	s.LineJoinMode = Enum.LineJoinMode.Round
	s.Parent = parent
	return s
end

local function corner(parent: Instance)
	local c = parent:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
	c.CornerRadius = UDim.new(0.055, 0)
	c.Parent = parent
end

local function gradient(parent: Instance, name: string, top: Color3, bottom: Color3)
	local g = parent:FindFirstChild(name) or Instance.new("UIGradient")
	g.Name = name
	g.Rotation = 90
	g.Color = ColorSequence.new(top, bottom)
	g.Parent = parent
	return g
end

local function text(label: TextLabel, str: string?, xAlign: Enum.TextXAlignment)
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextWrapped = true
	label.TextXAlignment = xAlign
	label.TextYAlignment = Enum.TextYAlignment.Center
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.new(1, 1, 1)
	if str then
		label.Text = str
	end
	local limit = label:FindFirstChildOfClass("UITextSizeConstraint") or Instance.new("UITextSizeConstraint")
	limit.MinTextSize = 11
	limit.MaxTextSize = 200
	limit.Parent = label
	stroke(label, 0.09)
end

local function place(item: GuiObject, ax: number, ay: number, px: number, py: number, sx: number, sy: number)
	item.AnchorPoint = Vector2.new(ax, ay)
	item.Position = UDim2.fromScale(px, py)
	item.Size = UDim2.fromScale(sx, sy)
end

-- 1. UI_TheftAlert ------------------------------------------------------------------------------------------------------
banner.AnchorPoint = Vector2.new(0.5, 0)
banner.Position = UDim2.fromScale(0.5, 0.159) -- ≈ 62 px sur 390 : sous la barre Roblox, rien tout en haut
banner.Size = UDim2.fromScale(BANNER_W, BLOCK_H)
banner.ClipsDescendants = false
banner:SetAttribute("PoliceStackY", nil) -- V1 : supprimé, bloc et bandeau sont côte à côte
local ratio = banner:FindFirstChildOfClass("UIAspectRatioConstraint")
if ratio then
	ratio.AspectRatio = BANNER_RATIO
	ratio.AspectType = Enum.AspectType.FitWithinMaxSize
	ratio.DominantAxis = Enum.DominantAxis.Width
end
local sizeLimit = banner:FindFirstChildOfClass("UISizeConstraint")
if sizeLimit then
	sizeLimit.MinSize = Vector2.new(0, 0)
	sizeLimit.MaxSize = Vector2.new(BANNER_MAX_W, BANNER_MAX_H)
end
corner(banner)
gradient(banner, "UIGradient", hex("FB303E"), hex("D00709"))
stroke(banner, 0.055, Color3.new(0, 0, 0), Enum.ApplyStrokeMode.Border).BorderStrokePosition = Enum.BorderStrokePosition.Outer
local studs = banner:FindFirstChild("Studs")
if studs then
	studs.Visible = false -- pas de motif de tenons
end

-- ThiefName, ItemName, Arrow : hors du cadre caché Unused, directement dans Banner.
for _, name in { "ThiefName", "ItemName", "Arrow" } do
	local item = banner:FindFirstChild(name, true)
	assert(item, `ui021_alerte_police : {name} introuvable dans Banner.`)
	item.Parent = banner
end
local unused = banner:FindFirstChild("Unused")
if unused then
	unused.Visible = false
end

local title = banner:FindFirstChild("Title")
text(title, nil, Enum.TextXAlignment.Left)
place(title, 0, 0, 0.145, 0.025, 0.83, 0.2) -- ligne secondaire du haut, 13 px de base (11 au plus bas)
title.ZIndex = 13

local thief = banner:FindFirstChild("ThiefName")
text(thief, nil, Enum.TextXAlignment.Left)
thief.TextColor3 = Color3.new(1, 1, 1) -- V2 : le nom du voleur est secondaire, blanc (le jaune est pour HIT THEM!)
local oldNameGradient = thief:FindFirstChild("NameGradient")
if oldNameGradient then
	oldNameGradient:Destroy()
end
place(thief, 0, 0, 0.145, 0.65, 0.47, 0.275)
thief.Visible = true
thief.ZIndex = 13

local oldChip = banner:FindFirstChild("ItemChip")
if oldChip then
	oldChip:Destroy()
end
local chip = Instance.new("Frame")
chip.Name = "ItemChip"
chip.BackgroundColor3 = hex("0D0D14")
chip.BackgroundTransparency = 0.38
chip.BorderSizePixel = 0
place(chip, 0, 0, 0.636, 0.3, 0.332, 0.4)
chip.ZIndex = 12
corner(chip)
chip.Parent = banner
local item = banner:FindFirstChild("ItemName")
text(item, nil, Enum.TextXAlignment.Center)
place(item, 0.5, 0.5, 0.802, 0.5, 0.31, 0.4)
item.TextTruncate = Enum.TextTruncate.AtEnd
item.Visible = true
item.ZIndex = 14

local arrow = banner:FindFirstChild("Arrow")
local arrowRatio = arrow:FindFirstChildOfClass("UIAspectRatioConstraint")
if arrowRatio then
	arrowRatio.AspectRatio = 1
end
place(arrow, 0, 0.5, 0.02, 0.5, 0.1045, 0.575) -- le code ne change que sa Rotation et sa visibilité
arrow.Visible = true
arrow.ZIndex = 13

local oldHint = banner:FindFirstChild("Hint")
if oldHint then
	oldHint:Destroy()
end
local hint = Instance.new("Frame") -- V2 : cadre invisible (plus de barre sombre sous le bandeau), la ligne la plus grosse
hint.Name = "Hint"
hint.BackgroundTransparency = 1
hint.BorderSizePixel = 0
place(hint, 0, 0, 0.145, 0.19, 0.48, 0.45)
hint.ZIndex = 13
local hintLabel = Instance.new("TextLabel")
hintLabel.Name = "HintLabel"
text(hintLabel, "HIT THEM!", Enum.TextXAlignment.Left)
place(hintLabel, 0, 0, 0, 0, 1, 1)
hintLabel.ZIndex = 14
gradient(hintLabel, "HintGradient", hex("FFF27A"), hex("FFC21A")) -- même dégradé jaune que l'ancien nom du voleur
hintLabel.Parent = hint
hint.Parent = banner

-- 2. UI_HUD.PoliceBlock -------------------------------------------------------------------------------------------------
local oldBlock = hud:FindFirstChild("PoliceBlock")
if oldBlock then
	oldBlock:Destroy()
end
local block = Instance.new("Frame")
block.Name = "PoliceBlock"
block.BackgroundTransparency = 1
block.BorderSizePixel = 0
block.Visible = false
block.ZIndex = 9
block.AnchorPoint = Vector2.new(0.5, 0)
block.Position = UDim2.fromScale(0.5, 0.159) -- 62 px sur 390 : sous la barre Roblox
block.Size = UDim2.fromScale(0.0948, BLOCK_H)
local blockRatio = Instance.new("UIAspectRatioConstraint")
blockRatio.AspectRatio = 1
blockRatio.AspectType = Enum.AspectType.FitWithinMaxSize
blockRatio.DominantAxis = Enum.DominantAxis.Height
blockRatio.Parent = block
local blockLimit = Instance.new("UISizeConstraint")
blockLimit.MaxSize = Vector2.new(BLOCK_MAX, BLOCK_MAX)
blockLimit.Parent = block

local lip = Instance.new("Frame")
lip.Name = "Lip"
lip.BackgroundColor3 = hex("804D17") -- talon = couleur de la face × 0,5 (le code le repeint avec la face)
lip.BorderSizePixel = 0
place(lip, 0, 0, 0, 0, 1, 1)
lip.ZIndex = 9
corner(lip)
stroke(lip, 0.05, Color3.new(0, 0, 0), Enum.ApplyStrokeMode.Border).BorderStrokePosition = Enum.BorderStrokePosition.Outer
lip.Parent = block

local face = Instance.new("Frame")
face.Name = "Face"
face.BackgroundColor3 = hex("FF9A2E") -- orange de départ ; le code le fait virer au rouge E8413C
face.BorderSizePixel = 0
place(face, 0, 0, 0, 0, 1, 0.88)
face.ZIndex = 10
corner(face)
local faceShade = Instance.new("UIGradient") -- clair en haut, un peu plus sombre en bas (multiplie la couleur de la face)
faceShade.Name = "Shade"
faceShade.Rotation = 90
faceShade.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(215, 215, 215))
faceShade.Parent = face
local rim = Instance.new("UIStroke")
rim.Color = Color3.new(1, 1, 1)
rim.Transparency = 0.45
rim.Thickness = 0.031
rim.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
rim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
rim.BorderStrokePosition = Enum.BorderStrokePosition.Inner
rim.LineJoinMode = Enum.LineJoinMode.Round
rim.Parent = face
face.Parent = block

local number = Instance.new("TextLabel")
number.Name = "Number"
text(number, "9s", Enum.TextXAlignment.Center) -- V2 : « 9s », plus de mot POLICE (le code écrit secondes + « s »)
place(number, 0, 0, 0, 0.125, 1, 0.625)
number.ZIndex = 12
number.Parent = block

block.Parent = hud

-- PoliceFlash (V2) : voile blanc plein écran pour l'impact à 0 s ; invisible au repos, ne prend aucune touche.
local oldFlash = hud:FindFirstChild("PoliceFlash")
if oldFlash then
	oldFlash:Destroy()
end
local flash = Instance.new("Frame")
flash.Name = "PoliceFlash"
flash.BackgroundColor3 = Color3.new(1, 1, 1)
flash.BackgroundTransparency = 1
flash.BorderSizePixel = 0
flash.Active = false
flash.Interactable = false
flash.Size = UDim2.fromScale(1, 1)
flash.ZIndex = 30
flash.Visible = false
flash.Parent = hud

print("[UI-021] écrit : UI_TheftAlert refait (ThiefName, ItemName, Arrow dans Banner ; ItemChip, Hint ajoutés), UI_HUD.PoliceBlock et UI_HUD.PoliceFlash créés (V2). Sauvegarde : MapBackups/" .. backupName)
