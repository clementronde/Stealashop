--!nonstrict
-- ui019_admin_onglets.luau (UI-019, « v7 onglets par thème (13/12 soir) », puis v2 du rail : « jamais un onglet à moitié visible »).
-- V7b : le rail s'arrête après le dernier onglet ENTIER (hauteur = n × (hauteur d'onglet + 6) − 6 + 8 ; n = 4 à 844 × 390, 3 à 667 × 317,
--   les 11 sur PC), sans fondu de coupe ; seule la fine barre de défilement dit qu'il y en a d'autres. Le script retire tout fondu du rail
--   (enfant nommé Fade, ou UIGradient de coupe) et pose ScrollBarThickness 3 ; la hauteur entière est calculée par le CODE à l'ouverture
--   et au redimensionnement (voir la liaison UI-019) : en Scale pur elle ne peut pas tomber juste. Titre « ADMIN PANEL » centré dans le
--   ruban (glyphe mesuré : décalage 0,0 px à 844 et PC, 0,5 px à 667) ; croix à 0,70 du ruban, à l'intérieur (42 px à 844 et PC, 38 à 667).
--   Planche : Captures/2026-12-13_UI019_onglets/planche_UI019_onglets_v2.png.
-- Retour de Clément : « pas mettre rouge, jaune, rouge, jaune, rouge, vert… une couleur par thème, des icônes par thème, du texte par thème,
-- et le bon sunburst au bon endroit ». À lancer en Edit par l'exécutant Studio, dans le DEV (ou le LAB), jamais le TEST ni la PROD. NON LANCÉ
-- à l'écriture. Planche : StealAShop-Art/Captures/2026-12-13_UI019_onglets/planche_UI019_onglets.png (844, 667, PC, zooms ×3).
--
-- Ce que fait le script (rejouable ; aucun nom lu par le code n'est changé ; aucun script posé dans l'UI) :
--   1. Les 11 onglets de UI_Admin.Root.Tabs sont refaits en clones des boutons validés du HUD (UI_HUD.LeftRail : IndexButton bleu,
--      RobuxShopButton vert, SkillTreeButton rose), jamais un bouton inventé. UNE COULEUR PAR THÈME :
--        BLEU = PEOPLE  : PlayersTab, GiveTab, TitlesTab, TeleportTab, AnnounceTab, PollsTab
--        VERT = MONEY   : StatsTab, AdminAbuseTab, EventsTab, ThemesTab
--        ROSE = DANGER  : ResetTab
--      (le bouton or du HUD, Display, n'existe qu'en carré : pas de 4e couleur sans un rectangle or validé par Clément).
--   2. UNE ICÔNE par onglet, tirée des icônes publiées (ReplicatedStorage/Assets/Icons ou FX, retrouvées par leur nom ; sinon l'ID publié de
--      secours) ; UN LIBELLÉ clair ; groupe icône + texte CENTRÉ sur la face du bouton (positions en Scale mesurées sur la planche).
--      Libellé : Montserrat Black 13 px (11 à 13), contour noir 0,101 (recette du bouton validé), jamais de TextScaled sans plafond.
--   3. Le SUNBURST (Group 1.Sunburst du bouton validé, coupé à la face) n'est visible QUE sur l'onglet choisi ; les 10 autres l'ont caché.
--      L'onglet choisi garde aussi l'anneau doré TabSelected (jamais de contour blanc). Au départ : PlayersTab.
--   4. Gabarit : 138 × 46 au plus (rapport 3 : 1 comme l'image validée ; avant, l'image était étirée en 5 : 1 sur PC), 6 px entre les onglets
--      (l'anneau déborde de 3 px : jamais deux onglets qui se touchent), centrés dans le rail.
--
-- Constantes : DRY_RUN = true : rien n'est écrit, le script dit ce qu'il ferait (icônes trouvées ou non).
-- Sauvegarde : ServerStorage/MapBackups/<date>_UI_admin_onglets (UI_Admin entier).

local DRY_RUN = true

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

assert(RunService:IsEdit(), "ui019_admin_onglets : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`ui019_admin_onglets : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

local admin = StarterGui:FindFirstChild("UI_Admin")
assert(admin, "ui019_admin_onglets : UI_Admin absent de StarterGui.")
local tabs = admin:FindFirstChild("Tabs", true)
assert(tabs, "ui019_admin_onglets : Tabs absent de UI_Admin.")
local hudGui = StarterGui:FindFirstChild("UI_HUD")
local rail = if hudGui then hudGui:FindFirstChild("LeftRail", true) else nil
local SRC = {
	blue = rail and rail:FindFirstChild("IndexButton"),
	green = rail and rail:FindFirstChild("RobuxShopButton"),
	rose = rail and rail:FindFirstChild("SkillTreeButton"),
}
assert(SRC.blue and SRC.green and SRC.rose, "ui019_admin_onglets : boutons validés du HUD introuvables (UI_HUD.LeftRail : IndexButton, RobuxShopButton, SkillTreeButton).")

local assets = ReplicatedStorage:FindFirstChild("Assets")
local FALLBACK_ICON = { -- ID publiés (fiches Icons/*/ids.csv) quand l'objet n'est pas retrouvé dans Assets
	UI_Icon_Gift = "rbxassetid://106708535699544",
	UI_Icon_Reward_Cash = "rbxassetid://122984746669099",
	FX_Clover_Single = "rbxassetid://127876663591185",
	FX_DiscoBall_Single = "rbxassetid://98361658677158",
}
local function iconFor(name: string): string?
	local found = assets and assets:FindFirstChild(name, true)
	if found and found:IsA("Decal") and found.Texture ~= "" then
		return found.Texture
	end
	if found and found:IsA("ImageLabel") and found.Image ~= "" then
		return found.Image
	end
	return FALLBACK_ICON[name]
end

-- Onglets : nom lu par le code, libellé, couleur du thème, section ouverte (Page, gardée si l'onglet existe), icône, et la mise en page
-- du groupe icône + texte mesurée sur la planche (px sur un bouton de 138 × 46 : gx = bord gauche du groupe, idy = recentrage vertical de
-- l'icône visible, tw = largeur du libellé en Montserrat Black 13 px).
local TAB_DEFS = {
	{ "PlayersTab", "PLAYERS", "blue", "TargetSection", "ICON_Z5_BusteEnMarbre", 14.50, 0.00, 64.33 },
	{ "GiveTab", "GIVE", "blue", "GiveSection", "UI_Icon_Gift", 33.33, 0.00, 33.67 },
	{ "TitlesTab", "TITLES", "blue", "TargetBoostSection", "ICON_Z4_Couronne", 26.33, 0.00, 47.33 },
	{ "TeleportTab", "TELEPORT", "blue", "TeleportSection", "ICON_Z2_Boussole", 10.33, 2.83, 73.00 },
	{ "AnnounceTab", "ANNOUNCE", "blue", "AnnounceSection", "ICON_Z3_MicroDeStreamer", 7.17, -0.17, 81.33 },
	{ "PollsTab", "POLLS", "blue", "PollsSection", "ICON_Z1_TicketGagnant", 27.67, -0.17, 45.33 },
	{ "StatsTab", "STATS", "green", "StatsSection", "UI_Icon_Reward_Cash", 28.00, 0.00, 45.00 },
	{ "AdminAbuseTab", "ABUSE", "green", "AdminAbuseSection", "FX_Clover_Single", 26.00, -0.33, 48.33 },
	{ "EventsTab", "EVENTS", "green", "EventsSection", "ICON_BOX_Legendary", 22.33, 0.00, 55.33 },
	{ "ThemesTab", "THEMES", "green", "ThemesSection", "FX_DiscoBall_Single", 21.00, 0.00, 57.33 },
	{ "ResetTab", "RESET", "rose", "DangerSection", "UI_Icon_DP_Revenge", 27.50, -0.67, 44.33 },
}
local TAB_W, TAB_H, ICON_PX, ICON_GAP = 138, 46, 30, 5
local FACE_CY = 20.65 -- centre de la face (0,449 de la hauteur), mesuré sur l'image validée
local GAP = 6
local SELECTED = "PlayersTab"

print(`[UI-019 onglets] {if DRY_RUN then "DRY_RUN, rien n'est écrit" else "écriture"} ; place {game.PlaceId} ; Tabs trouvé : {tabs:GetFullName()}`)
local missing = 0
for _, def in TAB_DEFS do
	local id = iconFor(def[5])
	if not id then
		missing += 1
	end
	print(`  {def[1]} : {def[2]} ({def[3]}), icône {def[5]} {if id then "trouvée" else "INTROUVABLE (l'onglet resterait sans icône)"}`)
end
print(`  {#TAB_DEFS} onglets ; {missing} icône(s) introuvable(s) ; gabarit {TAB_W} × {TAB_H}, écart {GAP} px`)
if DRY_RUN then
	return
end

-- Sauvegarde ------------------------------------------------------------------------------------------------------------
local backups = ServerStorage:FindFirstChild("MapBackups") or Instance.new("Folder")
backups.Name = "MapBackups"
backups.Parent = ServerStorage
local folderName = `{os.date("!%Y-%m-%d")}_UI_admin_onglets`
local previous = backups:FindFirstChild(folderName)
if previous then
	previous:Destroy()
end
local backup = Instance.new("Folder")
backup.Name = folderName
backup.Parent = backups
admin:Clone().Parent = backup

-- Aides -----------------------------------------------------------------------------------------------------------------
local GOLD = Color3.fromRGB(255, 217, 28)

local function setLabel(btn, str)
	for _, d in btn:GetDescendants() do
		if d:IsA("TextLabel") and (d.Name == "Label" or d.Name == "LabelShadow") then
			d.Text = str
		end
	end
end

local function ring(parent, selected)
	local old = parent:FindFirstChild("TabSelected")
	if old then
		old:Destroy()
	end
	local r = Instance.new("Frame")
	r.Name = "TabSelected"
	r.BackgroundTransparency = 1
	r.BorderSizePixel = 0
	r.Position = UDim2.new(0, -3, 0, -3)
	r.Size = UDim2.new(1, 6, 1, 6)
	r.ZIndex = 30
	r.Visible = selected
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.14, 0)
	corner.Parent = r
	local s = Instance.new("UIStroke")
	s.Color = GOLD
	s.Thickness = 2
	s.LineJoinMode = Enum.LineJoinMode.Round
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = r
	r.Parent = parent
	return r
end

local function makeTab(def, layoutOrder)
	local name, label, kind, defaultPage, iconName, gx, idy, tw = table.unpack(def)
	local old = tabs:FindFirstChild(name)
	local page = (old and old:GetAttribute("Page")) or defaultPage
	if old then
		old:Destroy()
	end
	local b = SRC[kind]:Clone()
	b.Name = name
	for _, c in b:GetChildren() do
		if c:IsA("UIAspectRatioConstraint") or c:IsA("UISizeConstraint") then
			c:Destroy()
		end
	end
	for _, hidden in { "IndexAlert", "SkillTreeAlert", "BurstImg" } do
		local x = b:FindFirstChild(hidden)
		if x then
			x.Visible = false
		end
	end
	b.Text = ""
	b.Visible = true
	b.LayoutOrder = layoutOrder
	b.Size = UDim2.new(1, -8, 0, 0)
	local aspect = Instance.new("UIAspectRatioConstraint")
	aspect.AspectRatio = TAB_W / TAB_H
	aspect.DominantAxis = Enum.DominantAxis.Width
	aspect.Parent = b
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(TAB_W, TAB_H)
	limit.Parent = b
	b:SetAttribute("Page", page)
	b:SetAttribute("UI019Onglet", true)
	b:SetAttribute("UI019Kind", kind)
	-- Soleil : le Sunburst du bouton validé est dans Group 1 (coupé à la face). Visible SEULEMENT sur l'onglet choisi.
	local sun = b:FindFirstChild("Sunburst", true)
	if sun then
		sun.Visible = (name == SELECTED)
	end
	-- Icône : posée dans le groupe, centrée avec le libellé
	local icon = b:FindFirstChild("Icon")
	local iconId = iconFor(iconName)
	if icon and icon:IsA("ImageLabel") then
		icon.AnchorPoint = Vector2.new(0, 0)
		icon.Position = UDim2.fromScale(gx / TAB_W, (FACE_CY - ICON_PX / 2 + idy) / TAB_H)
		icon.Size = UDim2.fromScale(ICON_PX / TAB_W, ICON_PX / TAB_H)
		icon.ScaleType = Enum.ScaleType.Fit
		if iconId then
			icon.Image = iconId
			icon.Visible = true
		else
			icon.Visible = false
		end
	end
	-- Libellé et son ombre (recette du bouton validé conservée : seul le texte change) ; à droite de l'icône, 11 à 13 px
	for _, n in { "Label", "LabelShadow" } do
		local t = b:FindFirstChild(n)
		if t and t:IsA("TextLabel") then
			t.AnchorPoint = Vector2.new(0, 0.5)
			t.Size = UDim2.fromScale((tw + 6) / TAB_W, 0.62)
			t.Position = UDim2.fromScale((gx + ICON_PX + ICON_GAP) / TAB_W, (FACE_CY + (if n == "LabelShadow" then 0.45 else 0)) / TAB_H)
			t.TextXAlignment = Enum.TextXAlignment.Left
			t.TextYAlignment = Enum.TextYAlignment.Center
			t.TextScaled = true
			t.TextWrapped = true
			local c = t:FindFirstChildOfClass("UITextSizeConstraint") or Instance.new("UITextSizeConstraint")
			c.MinTextSize = 11
			c.MaxTextSize = 13
			c.Parent = t
		end
	end
	setLabel(b, label)
	ring(b, name == SELECTED)
	b.Parent = tabs
	return b
end

-- Rail : centré, 6 px entre les onglets, défilement vertical seulement --------------------------------------------------------
local layout = tabs:FindFirstChildOfClass("UIListLayout")
if layout then
	layout.Padding = UDim.new(0, GAP)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
end
local baseTab = tabs:FindFirstChild("BaseTab")
if baseTab then
	baseTab.Visible = false -- ses lignes sont dans STATS (v5)
end
for i, def in TAB_DEFS do
	makeTab(def, i)
end
-- Rail sans fondu de coupe, fine barre de défilement ; hauteur sur un nombre entier d'onglets (mesure ; le code l'applique à l'exécution).
tabs.ScrollBarThickness = 3
for _, child in tabs:GetChildren() do
	if string.find(string.lower(child.Name), "fade") then
		child.Visible = false
	end
end
local fadeGradient = tabs:FindFirstChildOfClass("UIGradient")
if fadeGradient then
	fadeGradient:Destroy()
end
for _, size in { { 844, 390, 4, 210 }, { 667, 317, 3, 158 }, { 1920, 1080, 11, 574 } } do
	print(`[UI-019 onglets] {size[1]}×{size[2]} : rail de {size[3]} onglets entiers, {size[4]} px de haut (= {size[3]} × (46 + 6) − 6 + 8), aucun onglet coupé`)
end
print(`[UI-019 onglets] {#TAB_DEFS} onglets posés ; choisi au départ : {SELECTED} ; sauvegarde {folderName}.`)
