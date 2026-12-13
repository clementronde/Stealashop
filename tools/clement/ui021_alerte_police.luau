--!nonstrict
-- ui021_alerte_police.luau (UI-021 v4, retours de Clément du 13/12 soir sur la v3 ; la v3 est décrite plus bas).
-- V4 : (a) bandeau plus grand (500 × 92 à 844, 0,592 de la largeur, plafond 640 × 118) et placé en haut, sous la barre Roblox (0,113 de la
--   hauteur) ; (b) TOUT centré : « YOUR SHOP IS BEING ROBBED! », « HIT THEM! » et le pseudo du voleur sont centrés dans la colonne du milieu ;
--   (c) texte plus grand (16 de base au lieu de 13, HIT THEM! 40) et icône de l'objet plus grande (0,587 de la hauteur) avec son $/s dessous,
--   centré dans la pastille ; (d) la flèche est gardée (cercle sombre, 0,587 de la hauteur) ; (e) aucun temps sur l'alerte ; (f) PoliceStackY
--   0,285 : le bandeau passe sous le bloc POLICE (haut 0,113, 124 × 58 à 844). Le bloc POLICE (HeistTimer.Box) est décrit dans la liaison :
--   ce script n'y touche pas (le texte « POLICE » + « 9s » en deux lignes est écrit par le code). Planche :
--   StealAShop-Art/Captures/2026-12-13_UI021_v4/planche_UI021_v4.png.
-- (v3 :) UI-021 v3, retours de Clément du 13/12 après-midi sur la v2. À lancer en Edit par l'exécutant Studio,
-- dans le LAB (ou le DEV), jamais le TEST. NON LANCÉ à l'écriture de ce fichier. Maquette : Figma « Steal a Shop — UI », page Actuel,
-- section « UI-021 v3 (13/12) » ; planche : StealAShop-Art/Captures/2026-12-13_UI021_v3/planche_UI021_v3.png.
-- Les sections v1 et v2 de la maquette restent à côté (v2 : chrono « 9s » à gauche du bandeau, refusée).
--
-- V3 : on repart de ce qui est DÉJÀ dans le jeu (UI_TheftAlert, UI_HUD.HeistTimer) et on ne change que ce qui sert :
--   1. UI_TheftAlert : AUCUN chrono à côté du bandeau (plus de PoliceBlock). On garde « YOUR SHOP IS BEING ROBBED! », « HIT THEM! »,
--      le pseudo du voleur et la FLÈCHE. L'objet volé : son icône (ItemIcon, ICON_<ItemId> écrite par le code) avec, EN DESSOUS,
--      l'argent qu'il rapporte par seconde (ItemRate, « $68.8K/s », vert du jeu). Le nom de l'objet (ItemName) reste au contrat mais
--      n'est plus affiché (Visible = false, le code peut continuer à l'écrire).
--   2. Bug corrigé au passage : ThiefName, ItemName et Arrow étaient dans Banner.Unused (cadre caché, L-175) : le code les écrivait,
--      personne ne les voyait. Ils sortent d'Unused et passent dans Banner.
--   3. UI_HUD.HeistTimer : on garde les mots du jeu « POLICE IN 9s » dans la boîte existante (Box) ; la boîte ENTIÈRE tique
--      (Motion.Pop sur Box, déjà fait par HudController) ; les tenons de Box sont cachés (pas de motif de tenons). Orange (Box.UIGradient)
--      puis rouge (Box.PoliceGradient) sur les dernières secondes : c'est le CODE qui allume PoliceGradient (voir la liaison) ; le script
--      ne touche ni aux dégradés, ni au texte, ni à la taille de HeistTimer. Pas de flash à 0.
--   4. Banner@PoliceStackY = 0,385 : quand HeistTimer est visible pendant une alerte, le code pose le bandeau à cette hauteur (échelle)
--      pour qu'il passe sous la boîte (maquette « alerte et police ensemble »).
--   5. Nettoyage : si UI_HUD.PoliceBlock ou UI_HUD.PoliceFlash existent (v2, jamais lancée normalement), ils sont détruits.
--
-- Polices : Montserrat Heavy (Enum.Font.GothamBlack), contour noir UIStroke ScaledSize 0,09, jointure ROUND (pas de pointes).
-- Coins presque droits : UICorner 0,055. Pas de fond blanc. Tout en Scale + UIAspectRatioConstraint. Aucun bouton.
--
-- Constantes :
--   DRY_RUN = true : rien n'est écrit ; le script dit ce qu'il ferait et imprime les mesures aux 5 tailles.
-- Rejouable : les éléments de l'alerte sont retrouvés par leur nom, ItemChip, Hint et ItemIcon / ItemRate sont recréés. Sauvegarde
-- avant d'écrire : ServerStorage/MapBackups/<date>_UI_alerte_police_v3_avant (copies de UI_TheftAlert et de UI_HUD).
-- Aucun script laissé dans l'UI.

local DRY_RUN = true

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local BACKUP_TAG = "UI_alerte_police_v4_avant"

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
-- Bandeau : largeur 0,521 de l'écran (440 sur 844), rapport 440/80, plafonné à 640 × 116 (comme la v2). Textes de la maquette (base 80 px
-- de haut) : Title 13 (plancher 11), HintLabel 32, ThiefName 17, ItemRate 17. Le bandeau reste à 0,159 de la hauteur (62 px sur 390).
local BANNER_W, BANNER_RATIO, BANNER_MAX_W, BANNER_MAX_H = 0.592, 500 / 92, 640, 118
local BANNER_TOP = 0.113 -- 44 px sur 390 : sous la barre Roblox
local POLICE_STACK_Y = 0.285 -- 111 px sur 390 : sous le bloc POLICE (haut 44 px, 58 px de haut, 8 px d'écart) -- 150 px sur 390 : sous la boîte de la police (haut 62 px, bas 126 px)
local SIZES = { { 844, 332 }, { 667, 317 }, { 1024, 710 }, { 1366, 710 }, { 1920, 1022 }, { 844, 390 } }
local worst = math.huge
for _, size in SIZES do
	local w, h = size[1], size[2]
	local bw = math.min(BANNER_W * w, BANNER_MAX_W, BANNER_MAX_H * BANNER_RATIO)
	local bh = bw / BANNER_RATIO
	local k = bh / 92
	local small = math.max(16 * k, 11)
	worst = math.min(worst, small)
	local topPx = BANNER_TOP * h
	local stackPx = POLICE_STACK_Y * h
	assert(stackPx + bh <= 0.9 * h, `ui021_alerte_police : bandeau sous la boîte trop bas à {w}×{h}.`)
	print(
		`[UI-021 v4] {w}×{h} : bandeau {math.floor(bw)}×{math.floor(bh)} px (Title {string.format("%.1f", math.max(16 * k, 11))} px, ThiefName {string.format("%.1f", 16 * k)}, `
			.. `ItemRate {string.format("%.1f", 16 * k)}, HintLabel {string.format("%.1f", 40 * k)}, icône {math.floor(0.587 * bh)} px) ; haut à {math.floor(topPx)} px ; `
			.. `avec la police : haut à {math.floor(stackPx)} px, bas à {math.floor(stackPx + bh)} px`
	)
end
assert(worst >= 11, `ui021_alerte_police : texte le plus petit {worst} px, il en faut 11 au moins.`)
print(`[UI-021 v4] {if DRY_RUN then "DRY_RUN, rien n'est écrit" else "écriture"} ; plus petit texte {string.format("%.1f", worst)} px (≥ 11).`)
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
banner.Position = UDim2.fromScale(0.5, BANNER_TOP) -- 44 px sur 390 : sous la barre Roblox, rien tout en haut
banner.Size = UDim2.fromScale(BANNER_W, BANNER_W * 844 / BANNER_RATIO / 390) -- 0,236 à 844 × 390 ; le rapport fixe la hauteur ailleurs
banner.ClipsDescendants = false
banner:SetAttribute("PoliceStackY", POLICE_STACK_Y) -- V4 (0,285) ; V3 : sous la boîte POLICE IN quand elle est visible (lu par le code)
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
	local found = banner:FindFirstChild(name, true)
	assert(found, `ui021_alerte_police : {name} introuvable dans Banner.`)
	found.Parent = banner
end
local unused = banner:FindFirstChild("Unused")
if unused then
	unused.Visible = false
end

local title = banner:FindFirstChild("Title")
text(title, nil, Enum.TextXAlignment.Center)
title.TextXAlignment = Enum.TextXAlignment.Center
place(title, 0.5, 0.5, 0.474, 0.2, 0.6, 0.2) -- ligne du haut, centrée dans la colonne du milieu, 16 px de base (11 au plus bas)
title.ZIndex = 13

local thief = banner:FindFirstChild("ThiefName")
text(thief, nil, Enum.TextXAlignment.Center)
thief.TextColor3 = Color3.new(1, 1, 1) -- le nom du voleur est secondaire, blanc (le jaune est pour HIT THEM!)
local oldNameGradient = thief:FindFirstChild("NameGradient")
if oldNameGradient then
	oldNameGradient:Destroy()
end
place(thief, 0.5, 0.5, 0.474, 0.81, 0.6, 0.2) -- centré sous HIT THEM!
thief.Visible = true
thief.ZIndex = 13

-- Objet volé : pastille sombre (ItemChip), icône (ItemIcon) et argent par seconde en dessous (ItemRate). Coordonnées = maquette / (440 × 80).
for _, name in { "ItemChip", "ItemIcon", "ItemRate" } do
	local old = banner:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end
local chip = Instance.new("Frame")
chip.Name = "ItemChip"
chip.BackgroundColor3 = hex("0D0D14")
chip.BackgroundTransparency = 0.55
chip.BorderSizePixel = 0
place(chip, 0, 0, 0.792, 0.076, 0.184, 0.848)
chip.ZIndex = 12
corner(chip)
chip.Parent = banner

local icon = Instance.new("ImageLabel") -- le code écrit Image = ICON_<ItemId> (Assets/Icons), comme les autres écrans d'objet
icon.Name = "ItemIcon"
icon.BackgroundTransparency = 1
icon.BorderSizePixel = 0
icon.ScaleType = Enum.ScaleType.Fit
place(icon, 0.5, 0.5, 0.8, 0.38, 0.12, 0.587) -- icône plus grande, centrée dans la pastille
icon.ZIndex = 14
local iconRatio = Instance.new("UIAspectRatioConstraint")
iconRatio.AspectRatio = 1
iconRatio.AspectType = Enum.AspectType.FitWithinMaxSize
iconRatio.DominantAxis = Enum.DominantAxis.Height
iconRatio.Parent = icon
icon.Parent = banner

local rate = Instance.new("TextLabel") -- « $68.8K/s » : le code écrit le texte (même format que le reste du jeu)
rate.Name = "ItemRate"
text(rate, "$68.8K/s", Enum.TextXAlignment.Center)
rate.TextColor3 = hex("9AFF09") -- vert du jeu (bouton Shop, argent par seconde)
place(rate, 0.5, 0.5, 0.8, 0.82, 0.18, 0.2) -- $/s centré sous l'icône
rate.ZIndex = 14
rate.Parent = banner

local item = banner:FindFirstChild("ItemName")
text(item, nil, Enum.TextXAlignment.Center)
place(item, 0.5, 0.5, 0.8, 0.5, 0.18, 0.2)
item.Visible = false -- reste au contrat (le code l'écrit), mais l'icône et le $/s le remplacent à l'écran
item.ZIndex = 14

local arrow = banner:FindFirstChild("Arrow")
local arrowRatio = arrow:FindFirstChildOfClass("UIAspectRatioConstraint")
if arrowRatio then
	arrowRatio.AspectRatio = 1
end
place(arrow, 0, 0.5, 0.034, 0.5, 0.108, 0.587) -- la flèche aimée : le code ne change que sa Rotation et sa visibilité
arrow.Visible = true
arrow.ZIndex = 13

local oldHint = banner:FindFirstChild("Hint")
if oldHint then
	oldHint:Destroy()
end
local hint = Instance.new("Frame") -- cadre invisible, « HIT THEM! » est la ligne la plus grosse (facultatif pour le code)
hint.Name = "Hint"
hint.BackgroundTransparency = 1
hint.BorderSizePixel = 0
place(hint, 0.5, 0.5, 0.474, 0.53, 0.6, 0.45) -- la ligne la plus grosse, au centre
hint.ZIndex = 13
local hintLabel = Instance.new("TextLabel")
hintLabel.Name = "HintLabel"
text(hintLabel, "HIT THEM!", Enum.TextXAlignment.Center)
place(hintLabel, 0, 0, 0, 0, 1, 1)
hintLabel.ZIndex = 14
gradient(hintLabel, "HintGradient", hex("FFF27A"), hex("FFC21A"))
hintLabel.Parent = hint
hint.Parent = banner

-- 2. UI_HUD : on ne change presque rien ----------------------------------------------------------------------------------
local heist = hud:FindFirstChild("HeistTimer")
local heistBox = heist and heist:FindFirstChild("Box")
local boxStuds = heistBox and heistBox:FindFirstChild("Studs")
if boxStuds then
	boxStuds.Visible = false -- pas de motif de tenons dans la boîte (V3)
end
for _, name in { "PoliceBlock", "PoliceFlash" } do
	local old = hud:FindFirstChild(name)
	if old then
		old:Destroy() -- V2 refusée : plus de bloc « 9s » ni de flash à 0
	end
end

print("[UI-021 v4] écrit : UI_TheftAlert (ThiefName, ItemName, Arrow dans Banner ; ItemChip, ItemIcon, ItemRate, Hint ; PoliceStackY 0,285), HeistTimer.Box.Studs caché, PoliceBlock et PoliceFlash retirés s'ils existaient. Sauvegarde : MapBackups/" .. backupName)
