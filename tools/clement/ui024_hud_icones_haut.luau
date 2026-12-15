--!nonstrict
-- ui024_hud_icones_haut.luau (UI-024, retour de Clément du 14/12 : « les trois icônes en haut à gauche, cadeau, invitation,
-- réglages, beaucoup plus petites »). Même méthode que ui024_hud_descale.luau.
-- À lancer en Edit par l'exécutant Studio, dans le LAB (ou le DEV), jamais le TEST. NON LANCÉ à l'écriture de ce fichier.
--
-- Ce que le script change (seulement des tailles, jamais un nom, une couleur, une image ni une position) :
--   UI_HUD.TopLeftRow.RewardsButton   Size 44 × 44 px -> ICON_PX × ICON_PX   (cadeau)
--   UI_HUD.TopLeftRow.InviteButton    Size 44 × 44 px -> ICON_PX × ICON_PX   (invitation)
--   UI_HUD.TopLeftRow.SettingsButton  Size 44 × 44 px -> ICON_PX × ICON_PX   (réglages)
--   UI_HUD.TopLeftRow.RebirthButton   seulement si INCLUDE_REBIRTH = true (caché par défaut, 44 px aussi)
-- Ce qu'il ne touche PAS : TopLeftRow (Size 200 × 44, Position, attribut FollowTopbarInset), son UIListLayout (Padding 8,
-- alignement vertical au centre), les enfants des boutons (Icon, Studs, Shine, Lip, Rim, pastille d'alerte : tous en Scale
-- dans le bouton, ils suivent), le reste du HUD.
--
-- Pourquoi la hauteur de TopLeftRow reste à 44 : HudMenuController.placeRow centre la rangée dans la barre de Roblox à partir de
-- sa hauteur (top = milieu de la barre - hauteur / 2) ; le UIListLayout (VerticalAlignment = Center) centre les boutons dans la
-- rangée. Réduire seulement les boutons garde donc les icônes au milieu de la barre, sans toucher au code.
-- Pourquoi un Size et pas un UIScale : SettingsController pose déjà un UIScale « HudSizeScale » dans TopLeftRow (réglage HUD
-- SIZE du joueur) ; les boutons gardent leur attribut Hover/Press (Motion).
-- Pas de bouton à 44 px ici : ces trois icônes sont dans la barre de Roblox, hors de la zone de pouce ; la réduction est demandée
-- expressément par Clément (le HUD ne bouge pas sinon).
--
-- Rejouable : Size d'origine (44, 44 px, lu du DEV le 14/12) ou réduite -> remis à la valeur voulue ; autre valeur (Clément a
-- retouché) -> laissée telle quelle avec un avertissement. REVERT = true remet 44 × 44.
-- DRY_RUN = true : rien n'est écrit, le script dit ce qu'il ferait. Aucun script laissé dans l'UI.

local DRY_RUN = true
local REVERT = false
local INCLUDE_REBIRTH = false -- RebirthButton (caché tant que la renaissance n'est pas ouverte) : à passer à true pour garder une rangée homogène

local ICON_PX = 30 -- 44 × 0,68 ; la barre de Roblox fait 44 px, l'icône se lit encore (icône à 77 % du bouton = 23 px)
local ORIG_PX = 44

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local HUD = "UI_HUD"
local BACKUP_NAME = "2026-12-14_UI_hud_icones_haut"

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")

assert(RunService:IsEdit(), "ui024_hud_icones_haut : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`ui024_hud_icones_haut : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

local hud = StarterGui:FindFirstChild(HUD)
assert(hud and hud:IsA("ScreenGui"), "ui024_hud_icones_haut : UI_HUD introuvable dans StarterGui.")
local row = hud:FindFirstChild("TopLeftRow")
assert(row and row:IsA("GuiObject"), "ui024_hud_icones_haut : UI_HUD.TopLeftRow introuvable.")

local ORIG = UDim2.fromOffset(ORIG_PX, ORIG_PX)
local REDUCED = UDim2.fromOffset(ICON_PX, ICON_PX)

local function sameSize(a: UDim2, b: UDim2): boolean
	return a.X.Scale == b.X.Scale and a.Y.Scale == b.Y.Scale and a.X.Offset == b.X.Offset and a.Y.Offset == b.Y.Offset
end

local plan = {}
local writes = {}

local names = { "RewardsButton", "InviteButton", "SettingsButton" }
if INCLUDE_REBIRTH then
	table.insert(names, "RebirthButton")
end

local want = if REVERT then ORIG else REDUCED
print(`[UI-024] {if DRY_RUN then "DRY_RUN, rien n'est écrit" else "écriture"} ; {if REVERT then "REVERT (44 px)" else `icônes du haut à {ICON_PX} px`}`)

for _, name in names do
	local button = row:FindFirstChild(name)
	if button == nil or not button:IsA("GuiObject") then
		warn(`[UI-024] TopLeftRow.{name} introuvable : rien changé.`)
	else
		local current = button.Size
		if sameSize(current, want) then
			table.insert(plan, `{name} : déjà à la bonne taille.`)
		elseif sameSize(current, ORIG) or sameSize(current, REDUCED) then
			table.insert(plan, `{name} : Size {current.X.Offset} × {current.Y.Offset} px -> {want.X.Offset} × {want.Y.Offset} px`)
			table.insert(writes, function()
				button.Size = want
			end)
		else
			warn(`[UI-024] {name} : Size {current.X.Scale}/{current.X.Offset}, {current.Y.Scale}/{current.Y.Offset} ne ressemble ni à l'origine ni au réduit (retouché ?) : laissé tel quel.`)
		end
	end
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
print("[UI-024] terminé. Capturer sur une copie _PHONE_CLAUDE (844 × 390 et 667 × 317) : les trois icônes au milieu de la barre de Roblox, pastille rouge lisible.")
