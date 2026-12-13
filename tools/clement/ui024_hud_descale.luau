--!nonstrict
-- ui024_hud_descale.luau (UI-024, demande de Clément du 13/12 : « les rectangles Shop, Index, Upgrades sont beaucoup trop gros »,
-- à réduire avec Display et les stats en bas à gauche, sur ordinateur comme sur téléphone ; ce qui s'achète en Robux ne bouge pas).
-- À lancer en Edit par l'exécutant Studio, dans le LAB (ou le DEV), jamais le TEST. NON LANCÉ à l'écriture de ce fichier.
--
-- Ce que le script change (seulement des tailles, jamais un nom, une couleur, une image ni une position) :
--   UI_HUD.LeftRail                          Size  × K_PC      (PC : Shop, Index, Upgrades)
--   UI_HUD.LeftRailTouch                     Size  × K_PHONE   (téléphone : les mêmes trois boutons)
--   UI_HUD.RightRail.DisplayedButton         Size.Y × K_PC     (PC : bouton Display ; le X reste 1)
--   UI_HUD.RightRailTouch.DisplayedButton    Size.Y × K_PHONE  (téléphone : Display)
--   UI_HUD.BottomLeft.StatsPanel             Size × K_STATS ; son UISizeConstraint : MinSize × K_STATS, MaxSize = STATS_MAX
-- Ce qu'il ne touche PAS : RightRail(Touch).SpeedBoostButton, SleepButton, OfferAnchor et FeaturedOffer (achats Robux),
-- BottomLeft.BottomRow (bulles FriendBoost, VipBoost, CashBoost, TrainingBoost), CashPlusButton, TopLeftRow, NightCountdown.
--
-- Pourquoi Size et pas un UIScale : SettingsController (réglage HUD SIZE) pose lui-même un UIScale « HudSizeScale » dans
-- LeftRail, RightRail, BottomLeft, LeftRailTouch, RightRailTouch et TopLeftRow ; un bloc qui a déjà un UIScale est laissé tel
-- quel, donc un UIScale posé ici couperait le réglage du joueur. Motion ne met pas non plus à l'échelle un bouton qui a déjà un
-- UIScale (survol, appui). Le code ne lit aucune de ces tailles (il lit AbsolutePosition à la volée) : rien à brancher.
--
-- Chaque cadre garde son UIAspectRatioConstraint (FitWithinMaxSize) : changer le Size en Scale réduit tout dans la même
-- proportion, les alignements (AnchorPoint) restent ceux de Clément.
--
-- Rejouable : le script compare la taille actuelle à la taille d'origine (lue du DEV le 13/12) ou à la taille réduite ; une autre
-- valeur (Clément a retouché) est laissée telle quelle avec un avertissement. REVERT = true remet les tailles d'origine.
-- DRY_RUN = true : rien n'est écrit, le script dit ce qu'il ferait. Aucun script laissé dans l'UI.

local DRY_RUN = true
local REVERT = false

-- Coefficients proposés (UI-024). PC : boutons 0,70. Téléphone : 0,84, le plus bas qui garde 44 px de haut à 667 × 317
-- (bouton de 52,8 px de haut × 0,84 = 44,4 px). Stats : 0,80, le plus bas qui garde la ligne Strength à 15 px.
local K_PC = 0.70
local K_PHONE = 0.84
local K_STATS = 0.80
local STATS_MAX = Vector2.new(430, 170) -- plafond en px (écran de 1920 : 430 × 170 au lieu de 614 × 243)

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local HUD = "UI_HUD"
local BACKUP_NAME = "2026-12-13_ui024_hud"

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")

assert(RunService:IsEdit(), "ui024_hud_descale : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`ui024_hud_descale : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

local hud = StarterGui:FindFirstChild(HUD)
assert(hud and hud:IsA("ScreenGui"), "ui024_hud_descale : UI_HUD introuvable dans StarterGui.")

-- Tailles d'origine (relevées dans le DEV, 13/12). Les nombres exacts servent à reconnaître « pas encore touché ».
local ORIG_LEFTRAIL = UDim2.new(0.149000004, 0, 0.307999998, 0)
local ORIG_LEFTRAIL_TOUCH = UDim2.new(0.0791999996, 0, 0.591273189, 0)
local ORIG_DISPLAYED_Y = 0.441536039 -- RightRail.DisplayedButton, Size = (1, 0), (ORIG, 0)
local ORIG_DISPLAYED_TOUCH_Y = 0.269754767 -- RightRailTouch.DisplayedButton
local ORIG_STATS = UDim2.new(1, 0, 0.660000026, 0)
local ORIG_STATS_MIN = Vector2.new(200, 92)
local ORIG_STATS_MAX = Vector2.new(math.huge, math.huge)

local function near(a: number, b: number): boolean
	return math.abs(a - b) < 0.0005
end
local function sameUDim2(a: UDim2, b: UDim2): boolean
	return near(a.X.Scale, b.X.Scale) and near(a.Y.Scale, b.Y.Scale) and a.X.Offset == b.X.Offset and a.Y.Offset == b.Y.Offset
end
local function sameV2(a: Vector2, b: Vector2): boolean
	local function eq(x: number, y: number): boolean
		return x == y or math.abs(x - y) < 0.01
	end
	return eq(a.X, b.X) and eq(a.Y, b.Y)
end
local function scaled(size: UDim2, k: number): UDim2
	return UDim2.new(size.X.Scale * k, 0, size.Y.Scale * k, 0)
end

local plan = {} -- lignes dites à l'écran
local writes = {} -- écritures, faites après la sauvegarde
local function note(label: string, write: (() -> ())?)
	table.insert(plan, label)
	if write then
		table.insert(writes, write)
	end
end

local function findPath(root: Instance, path: { string }): Instance?
	local node: Instance? = root
	for _, name in path do
		node = if node then node:FindFirstChild(name) else nil
	end
	return node
end

-- Un Size UDim2 : d'origine, déjà réduit, ou retouché (on n'y touche pas).
local function setSize(inst: Instance?, label: string, orig: UDim2, reduced: UDim2)
	if inst == nil or not inst:IsA("GuiObject") then
		warn(`[UI-024] {label} introuvable : rien changé.`)
		return
	end
	local want = if REVERT then orig else reduced
	local current = inst.Size
	if sameUDim2(current, want) then
		note(`{label} : déjà à la bonne taille.`)
	elseif sameUDim2(current, orig) or sameUDim2(current, reduced) then
		note(`{label} : Size {current.X.Scale}, {current.Y.Scale} -> {want.X.Scale}, {want.Y.Scale}`, function()
			inst.Size = want
		end)
	else
		warn(`[UI-024] {label} : Size {current.X.Scale}, {current.Y.Scale} ne ressemble ni à l'origine ni au réduit (retouché ?) : laissé tel quel.`)
	end
end

local leftRail = hud:FindFirstChild("LeftRail")
local leftRailTouch = hud:FindFirstChild("LeftRailTouch")
local rightRail = hud:FindFirstChild("RightRail")
local rightRailTouch = hud:FindFirstChild("RightRailTouch")
local statsPanel = findPath(hud, { "BottomLeft", "StatsPanel" })

local mode = if DRY_RUN then "DRY_RUN, rien n'est écrit" else "écriture"
local what = if REVERT then "REVERT (tailles d'origine)" else ("réduction PC " .. K_PC .. ", téléphone " .. K_PHONE .. ", stats " .. K_STATS)
print(`[UI-024] {mode} ; {what}`)

setSize(leftRail, "LeftRail (PC : Shop, Index, Upgrades)", ORIG_LEFTRAIL, scaled(ORIG_LEFTRAIL, K_PC))
setSize(leftRailTouch, "LeftRailTouch (téléphone)", ORIG_LEFTRAIL_TOUCH, scaled(ORIG_LEFTRAIL_TOUCH, K_PHONE))
setSize(
	if rightRail then rightRail:FindFirstChild("DisplayedButton") else nil,
	"RightRail.DisplayedButton (PC)",
	UDim2.new(1, 0, ORIG_DISPLAYED_Y, 0),
	UDim2.new(1, 0, ORIG_DISPLAYED_Y * K_PC, 0)
)
setSize(
	if rightRailTouch then rightRailTouch:FindFirstChild("DisplayedButton") else nil,
	"RightRailTouch.DisplayedButton (téléphone)",
	UDim2.new(1, 0, ORIG_DISPLAYED_TOUCH_Y, 0),
	UDim2.new(1, 0, ORIG_DISPLAYED_TOUCH_Y * K_PHONE, 0)
)
setSize(statsPanel, "BottomLeft.StatsPanel", ORIG_STATS, scaled(ORIG_STATS, K_STATS))

local statsLimit = if statsPanel then statsPanel:FindFirstChildOfClass("UISizeConstraint") else nil
if statsLimit then
	local wantMin = if REVERT then ORIG_STATS_MIN else ORIG_STATS_MIN * K_STATS
	local wantMax = if REVERT then ORIG_STATS_MAX else STATS_MAX
	local okMin = sameV2(statsLimit.MinSize, ORIG_STATS_MIN) or sameV2(statsLimit.MinSize, ORIG_STATS_MIN * K_STATS)
	local okMax = statsLimit.MaxSize.X == math.huge or sameV2(statsLimit.MaxSize, STATS_MAX)
	if okMin and okMax then
		note(`StatsPanel.UISizeConstraint : MinSize {wantMin.X}, {wantMin.Y} ; MaxSize {wantMax.X}, {wantMax.Y}`, function()
			statsLimit.MinSize = wantMin
			statsLimit.MaxSize = wantMax
		end)
	else
		warn("[UI-024] StatsPanel.UISizeConstraint retouché : laissé tel quel.")
	end
else
	warn("[UI-024] StatsPanel.UISizeConstraint introuvable : le plancher de 200 × 92 px resterait, la réduction serait coupée sur téléphone.")
end

for _, line in plan do
	print(`[UI-024] {line}`)
end

if DRY_RUN then
	return
end

-- Sauvegarde de UI_HUD avant les écritures (une seule fois : si elle existe, on garde la plus ancienne).
local backups = ServerStorage:FindFirstChild("MapBackups") or Instance.new("Folder")
backups.Name = "MapBackups"
backups.Parent = ServerStorage
if not backups:FindFirstChild(BACKUP_NAME) then
	local copy = hud:Clone()
	copy.Name = BACKUP_NAME
	copy.Parent = backups
end
for _, write in writes do
	write()
end
print("[UI-024] terminé. Mesurer aux 5 tailles (TextBounds, boutons >= 44 px) puis capturer sur une copie _PHONE_CLAUDE.")
