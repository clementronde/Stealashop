--!nonstrict
-- ui_admin_v6_confirm.luau (UI-019 v6, critique ChatGPT passe 2 du 13/12 : fenêtre de confirmation avant tout ce qui est global
-- ou destructif). À lancer en Edit par l'exécutant Studio, dans le LAB (ou le DEV), jamais le TEST. NON LANCÉ à l'écriture.
-- Maquette Figma « Steal a Shop — UI », page Actuel, section « UI-019 v6 » : frames « CONFIRM lancement sur tous les serveurs »
-- (téléphone et PC) et « CONFIRM bannissement » (téléphone).
--
-- VERSION GRISE (bons noms, aucun style) d'UN SEUL élément NOUVEAU, réutilisé pour ALL SERVERS, BAN, RESET et RESTART ALL :
--   UI_Admin.Root.ConfirmScrim  (Frame plein écran, voile)
--   UI_Admin.Root.ConfirmDialog (Frame, Visible = false) :
--     DialogTitle (TextLabel : « LAUNCH ON ALL SERVERS? », « BAN <NOM> FOR 7 DAYS? »…)
--     DialogText  (TextLabel : le récapitulatif, ex. « LUCK x2 for 60 min and CASH x2 for 60 min », « Reason: … »)
--     DialogNoButton  (CANCEL ; sera le ROSE validé à l'habillage : même recette que la confirmation du reset v5, Btn_rose_CANCEL)
--     DialogYesButton (CONFIRM ; sera le VERT validé à l'habillage : Btn_green_CONFIRM, le titre dit l'action ; 216 × 44 chacun)
-- Les noms commencent par Dialog pour ne pas entrer en collision avec ResetConfirm.ConfirmButton / CancelButton (cherchés à toute
-- profondeur par AdminController). THIS SERVER reste le choix par défaut (ScopeThisButton allumé) : c'est AdminController qui le fait.
-- Ne touche à aucun nom existant. Rejouable : chaque élément est recréé s'il manque, jamais dupliqué.
-- Constantes : DRY_RUN = true (rien n'écrit). Sauvegarde : ServerStorage/MapBackups/<date>_UI_admin_v6.

local DRY_RUN = true

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")

assert(RunService:IsEdit(), "ui_admin_v6_confirm : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`ui_admin_v6_confirm : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

local admin = StarterGui:FindFirstChild("UI_Admin")
assert(admin, "ui_admin_v6_confirm : UI_Admin absent.")
local root = admin:FindFirstChild("Root")
assert(root, "ui_admin_v6_confirm : UI_Admin.Root absent.")

print(`[UI-019 admin v6] {if DRY_RUN then "DRY_RUN, rien n'est écrit" else "écriture"} ; ConfirmScrim {if root:FindFirstChild("ConfirmScrim") then "existe" else "à créer"}, ConfirmDialog {if root:FindFirstChild("ConfirmDialog") then "existe" else "à créer"}`)
if DRY_RUN then
	return
end

local backups = ServerStorage:FindFirstChild("MapBackups") or Instance.new("Folder")
backups.Name = "MapBackups"
backups.Parent = ServerStorage
local folderName = `{os.date("!%Y-%m-%d")}_UI_admin_v6`
local previous = backups:FindFirstChild(folderName)
if previous then
	previous:Destroy()
end
local backup = Instance.new("Folder")
backup.Name = folderName
backup.Parent = backups
admin:Clone().Parent = backup

local FONT = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal)
local ROW = 48 -- px : boutons de 44 px au moins (48 sur téléphone)

local function child(parent, class, name)
	local c = parent:FindFirstChild(name)
	if c and not c:IsA(class) then
		c:Destroy()
		c = nil
	end
	if not c then
		c = Instance.new(class)
		c.Name = name
		c.Parent = parent
	end
	return c
end

local function label(parent, name, str, y, h)
	local l = child(parent, "TextLabel", name)
	l.BackgroundTransparency = 1
	l.FontFace = FONT
	l.Text = str
	l.TextColor3 = Color3.new(1, 1, 1)
	l.TextScaled = true
	l.TextWrapped = true
	l.Position = UDim2.fromScale(0.04, y)
	l.Size = UDim2.fromScale(0.92, h)
	local c = child(l, "UITextSizeConstraint", "UITextSizeConstraint")
	c.MinTextSize = 13
	c.MaxTextSize = 22
	return l
end

local function button(parent, name, str, x)
	local b = child(parent, "TextButton", name)
	b.BackgroundColor3 = Color3.fromHex("5A5A66")
	b.FontFace = FONT
	b.Text = str
	b.TextColor3 = Color3.new(1, 1, 1)
	b.TextScaled = true
	b.TextWrapped = true
	b.AutoButtonColor = true
	b.AnchorPoint = Vector2.new(0, 1)
	b.Position = UDim2.fromScale(x, 0.9)
	b.Size = UDim2.new(0.46, 0, 0, ROW)
	local c = child(b, "UITextSizeConstraint", "UITextSizeConstraint")
	c.MinTextSize = 13
	c.MaxTextSize = 20
	local r = child(b, "UICorner", "UICorner")
	r.CornerRadius = UDim.new(0.06, 0)
	return b
end

local scrim = child(root, "Frame", "ConfirmScrim")
scrim.BackgroundColor3 = Color3.fromHex("05060A")
scrim.BackgroundTransparency = 0.28
scrim.BorderSizePixel = 0
scrim.Position = UDim2.fromScale(0, 0)
scrim.Size = UDim2.fromScale(1, 1)
scrim.Active = true -- avale les touchers : rien ne se déclenche derrière la fenêtre
scrim.Visible = false
scrim.ZIndex = 50

local dialog = child(root, "Frame", "ConfirmDialog")
dialog.BackgroundColor3 = Color3.fromHex("22222A")
dialog.BorderSizePixel = 0
dialog.AnchorPoint = Vector2.new(0.5, 0.5)
dialog.Position = UDim2.fromScale(0.5, 0.5)
dialog.Size = UDim2.fromScale(0.62, 0.5)
dialog.Visible = false
dialog.ZIndex = 51
local ratio = child(dialog, "UIAspectRatioConstraint", "UIAspectRatioConstraint")
ratio.AspectRatio = 3.9 -- 471 × 121 en maquette téléphone
label(dialog, "DialogTitle", "LAUNCH ON ALL SERVERS?", 0.08, 0.22)
label(dialog, "DialogText", "LUCK x2 for 60 min and CASH x2 for 60 min", 0.32, 0.2)
button(dialog, "DialogNoButton", "CANCEL", 0.03)
button(dialog, "DialogYesButton", "LAUNCH", 0.51)

print("[UI-019 admin v6] ConfirmScrim et ConfirmDialog posés (gris, cachés). Habillage : CANCEL rose validé, CONFIRM vert validé (comme la confirmation du reset v5).")
