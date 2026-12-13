--!nonstrict
-- idx001_index_v2.luau (IDX-001, demande de Clément du 13/12 : « refaire l'Index : réclamer (CLAIM) chaque objet découvert pour gagner
-- de l'argent et de la vitesse »). À lancer en Edit par l'exécutant Studio, dans le LAB (ou le DEV), jamais le TEST ni la PROD.
-- NON LANCÉ à l'écriture de ce fichier. Maquette : Figma « Steal a Shop — UI », page Actuel, section « IDX-001 : Index v2 (13/12) »
-- (téléphone A, B, C, PC D ; noeuds dans docs/claude/taches/IDX-001.md).
--
-- Ce que fait le script : construit UI_Index_v4 (écran facultatif lu en premier par IndexController, avant UI_Index_v3) avec
-- TOUS les noms du contrat UI_Index_v4 (src/shared/Contract/UI.luau) plus les noms proposés par IDX-001 (tous facultatifs) :
--   Tabs.Zone1Tab..Zone6Tab, SecretsTab : onglets À GAUCHE (clones du bouton validé Index du HUD). Sélection SANS fond blanc : l'onglet
--     choisi garde ses couleurs et reçoit un anneau doré (Selected) ; les autres sont assombris (Shade). TabAlert = pastille « ! ».
--   ZoneArt (ZoneTheme, ZoneName), ZoneBar (Fill, ZoneCount) : barre façon PV (UI-022) : coins droits, fond bleu nuit, bord fin, vert lime.
--   Cards + Cards.Template (4 × 2 = Index.View.PageSize 8) : Clip (+ Rays), Icon, ItemName, Rarity (couleur de la rareté, posée par le
--     code), ItemClaimButton (CLAIM + RewardCash + RewardSpeed ; clone du bouton vert validé du Shop, sans soleil), ClaimedPill, LockedPill.
--     Objet pas découvert : Icon en silhouette NOIRE (ImageColor3 = noir, posé par le code), ItemName et Rarity « ??? », LockedPill.
--   Footer : Pager (PrevButton, NextButton, PageLabel), ClaimButton (= récompense de zone, RewardCaption), ClaimAllButton
--     (« CLAIM ALL (N) », nouveau, facultatif, avec ClaimAllAlert).
--   UnlockedBar.Counter et CloseButton (clone de la croix validée des Récompenses) dans l'en-tête bleu.
-- v3 (13/12, critique ChatGPT retenue) :
--   1. Onglets : l'icône dit le thème de la zone = le colis de la zone (BOX_Z1, Z3, Z4, Z5, Z6 ; zone 2 = le Treasure Chest, ICON_Z2_
--      CoffreAuTresor, faute d'image de colis pirate). Decals cherchés dans Assets/Icons (ICON_BOX_Z<n>) : absents aujourd'hui, les images
--      sont à extraire des planches « à valider » et à publier par Clément ; sans eux, repli sur l'ancienne icône de UI_Index_v3.
--   2. Zone 2 = les 12 vrais objets du port pirate (Config/Items : 4 Common, 4 Uncommon, 4 Rare ; icônes ICON_Z2_<ItemId>).
--   3. Prix de zone lisible : Footer.ClaimButton = PrizeIcon (vraie icône du gain : clé à molette zone 1, liasse zone 2) + « ZONE PRIZE » +
--      RewardCaption « <GAIN> AT <n>/<n> » (écrit par le code, jamais de « · ») ; PrizeLock (cadenas) et PrizeShade (voile) visibles
--      tant que la zone n'est pas complète ; à 100 % : voile et cadenas cachés, texte « ZONE PRIZE », bouton prenable.
--   4. ClaimAllButton « CLAIM ALL (N) » : N = objets PRENABLES de la zone affichée, toutes pages comprises (jamais seulement la page).
--   5. Plus aucun « · » : ZoneName = les magasins de la zone joints par « AND » (Config/Zones.Stores).
--   6. Tous les boutons font 47 en maquette (844 × 390) : ≥ 44 px réels même sur 667 × 317 (Root 652 × 338, fenêtre 590 × 302).
-- UI_Index_v3 et son contrat ne sont PAS touchés (repli d'IndexController).
--
-- DRY_RUN = true : rien n'est écrit, le script dit ce qu'il ferait. Rejouable (détruit puis recrée UI_Index_v4 seulement).
-- Sauvegarde : ServerStorage/MapBackups/<date>_UI_idx001 (copie de UI_Index_v3 et de l'ancien UI_Index_v4 s'il existe).
-- PREVIEW = false : Cards ne garde que le Template (le code le clone). Mettre true UNIQUEMENT sur la copie _PHONE_CLAUDE pour les
-- captures : cartes d'exemple (noms et récompenses de la maquette = proposition V0 de la fiche IDX-001, pas des valeurs du jeu).
-- Aucun script laissé dans l'UI. Aucune valeur de jeu écrite : prix et récompenses viennent de Config, posés par IndexController.

local DRY_RUN = true
local PREVIEW = false
local MEASURE = true -- après construction (DRY_RUN = false) : mesures aux 5 tailles (écrites dans la sortie)

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local SCREEN = "UI_Index_v4"
local MIN_TEXT = 11

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

assert(RunService:IsEdit(), "idx001_index_v2 : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`idx001_index_v2 : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

local log = {}
local function say(msg)
	table.insert(log, msg)
	print("[idx001] " .. msg)
end

-- Couleurs (maquette Figma ; couleurs de rareté = Config/Rarities, déjà validées)
local C = {
	windowTop = Color3.fromHex("#262938"),
	windowBot = Color3.fromHex("#16181f"),
	windowEdge = Color3.fromHex("#0b0c12"),
	line = Color3.fromHex("#3a4060"),
	headerTop = Color3.fromHex("#5cc8ff"),
	headerBot = Color3.fromHex("#1e86e0"),
	ink = Color3.fromHex("#0d0f16"),
	gold = Color3.fromHex("#FFD91C"),
	navy = Color3.fromHex("#0b1224"),
	limeLight = Color3.fromHex("#A6FF3D"),
	limeDark = Color3.fromHex("#62D800"),
	cardTop = Color3.fromHex("#242b40"),
	cardBot = Color3.fromHex("#141824"),
	claimedBg = Color3.fromHex("#0f2418"),
	claimedEdge = Color3.fromHex("#2c6a33"),
	claimedText = Color3.fromHex("#8dff4a"),
	lockedBg = Color3.fromHex("#0e1220"),
	lockedEdge = Color3.fromHex("#2a3148"),
	lockedText = Color3.fromHex("#7f89a3"),
	alertTop = Color3.fromHex("#ff6a6a"),
	alertBot = Color3.fromHex("#e01b1b"),
}
local RARITY_COLOR = { -- Config/Rarities (lu, pas inventé) : le code recolore Rarity et le liseré de la carte
	Common = Color3.fromHex("#B0B7C3"),
	Uncommon = Color3.fromHex("#2FE08F"),
	Rare = Color3.fromHex("#2F9BFF"),
}

-- Sources des boutons validés (aucun bouton inventé) et des images (rien de nouveau n'est publié)
local hud = StarterGui:FindFirstChild("UI_HUD")
local srcIndexBtn = hud and hud:FindFirstChild("LeftRail") and hud.LeftRail:FindFirstChild("IndexButton")
local srcGreenBtn = hud and hud:FindFirstChild("LeftRail") and hud.LeftRail:FindFirstChild("RobuxShopButton")
local rewards = StarterGui:FindFirstChild("UI_Rewards")
local srcClose = rewards and rewards:FindFirstChild("CloseButton", true)
local v3 = StarterGui:FindFirstChild("UI_Index_v3")
assert(srcIndexBtn and srcGreenBtn, "idx001_index_v2 : UI_HUD.LeftRail.IndexButton ou RobuxShopButton introuvable (boutons validés).")
assert(srcClose, "idx001_index_v2 : la croix validée de UI_Rewards (CloseButton) est introuvable.")

local function imageOf(root, ...)
	if not root then
		return ""
	end
	for _, n in { ... } do
		local o = root:FindFirstChild(n, true)
		if o and (o:IsA("ImageLabel") or o:IsA("ImageButton")) and o.Image ~= "" then
			return o.Image
		end
	end
	return ""
end
local IMG = {
	book = imageOf(v3, "BookIcon"),
	rays = imageOf(v3, "Rays"),
	cash = imageOf(v3, "RewardCashIcon", "CashIcon"),
	speed = imageOf(v3, "RewardSpeedIcon", "SpeedIcon"),
}
for k, v in IMG do
	if v == "" then
		say(`ATTENTION : image « {k} » introuvable dans UI_Index_v3 / le HUD : à poser à la main (rien d'inventé).`)
	end
end
local function zoneIcon(i)
	local sec = v3 and v3:FindFirstChild(`Zone{i}Section`, true)
	return imageOf(sec, "ZoneIcon", "ZoneArt")
end

-- v3 : l'icône d'onglet dit le thème de la zone (colis de la zone ; zone 2 = Treasure Chest). Decals ICON_BOX_Z<n> / ICON_Z2_CoffreAuTresor
-- dans Assets/Icons ; repli sur l'ancienne icône de UI_Index_v3 (avec un avertissement) tant que Clément n'a pas publié les colis.
local TAB_DECAL = { "ICON_BOX_Z1", "ICON_Z2_CoffreAuTresor", "ICON_BOX_Z3", "ICON_BOX_Z4", "ICON_BOX_Z5", "ICON_BOX_Z6" }
local function tabIcon(i)
	local icons = ReplicatedStorage:FindFirstChild("Assets") and ReplicatedStorage.Assets:FindFirstChild("Icons")
	local d = icons and icons:FindFirstChild(TAB_DECAL[i])
	if d and d:IsA("Decal") then
		return d.Texture
	end
	say(`ATTENTION : Decal {TAB_DECAL[i]} absent d'Assets/Icons : onglet {i} garde l'ancienne icône (colis à publier par Clément).`)
	return zoneIcon(i)
end
local function decalImage(name)
	local icons = ReplicatedStorage:FindFirstChild("Assets") and ReplicatedStorage.Assets:FindFirstChild("Icons")
	local d = icons and icons:FindFirstChild(name)
	if d and d:IsA("Decal") then
		return d.Texture
	end
	say(`ATTENTION : Decal {name} introuvable : image laissée vide (rien d'inventé).`)
	return ""
end

if DRY_RUN then
	say("DRY_RUN : construirait " .. SCREEN .. " dans StarterGui, avec sauvegarde de UI_Index_v3 / UI_Index_v4 dans ServerStorage/MapBackups.")
	say("Noms : CloseButton, UnlockedBar.Counter, ZoneArt(ZoneName, ZoneTheme), ZoneBar(Fill, ZoneCount), Tabs.Zone1Tab..Zone6Tab + SecretsTab,")
	say("Cards.Template(Clip, Icon, ItemName, Rarity, ItemClaimButton, ClaimedPill, LockedPill), Footer.Pager(PrevButton, NextButton, PageLabel),")
	say("Footer.ClaimButton(RewardCaption, PrizeIcon, PrizeLock, PrizeShade, ClaimAlert), Footer.ClaimAllButton(ClaimAllAlert).")
	return log
end

-- Sauvegarde ------------------------------------------------------------------------------------------------------------------
local backups = ServerStorage:FindFirstChild("MapBackups") or Instance.new("Folder")
backups.Name = "MapBackups"
backups.Parent = ServerStorage
local bk = Instance.new("Folder")
bk.Name = os.date("%Y-%m-%d") .. "_UI_idx001"
for _, n in { "UI_Index_v3", "UI_Index_v4" } do
	local o = StarterGui:FindFirstChild(n)
	if o then
		o:Clone().Parent = bk
	end
end
bk.Parent = backups
local old = StarterGui:FindFirstChild(SCREEN)
if old then
	old:Destroy()
end

-- Aides (dessin en « px de maquette » convertis en Scale : rien n'est en pixels) ---------------------------------------------------
local function place(o, pw, ph, x, y, w, h)
	o.AnchorPoint = Vector2.zero
	o.Position = UDim2.fromScale(x / pw, y / ph)
	o.Size = UDim2.fromScale(w / pw, h / ph)
end
local function corner(o, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = r
	c.Parent = o
end
local function stroke(o, color, thick, mode)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thick
	s.ApplyStrokeMode = mode or Enum.ApplyStrokeMode.Border
	s.LineJoinMode = Enum.LineJoinMode.Round
	s.Parent = o
	return s
end
local function grad(o, top, bot, rot)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(top, bot)
	g.Rotation = rot or 90
	g.Parent = o
	return g
end
local function frame(parent, name, pw, ph, x, y, w, h, color, transparency)
	local f = Instance.new("Frame")
	f.Name = name
	f.BorderSizePixel = 0
	f.BackgroundColor3 = color or Color3.new()
	f.BackgroundTransparency = transparency or (color and 0 or 1)
	place(f, pw, ph, x, y, w, h)
	f.Parent = parent
	return f
end
-- Texte : GothamBlack (= Montserrat Black), une taille par rôle, TextScaled + TextWrapped, contour ARRONDI en ScaledSize ≈ 0,09
local function label(parent, name, text, pw, ph, x, y, w, h, o)
	o = o or {}
	local t = Instance.new("TextLabel")
	t.Name = name
	t.BackgroundTransparency = 1
	t.Text = text
	t.Font = o.font or Enum.Font.GothamBlack
	t.TextColor3 = o.color or Color3.new(1, 1, 1)
	t.TextScaled = true
	t.TextWrapped = true
	t.TextXAlignment = o.align or Enum.TextXAlignment.Center
	t.TextYAlignment = o.yalign or Enum.TextYAlignment.Center
	place(t, pw, ph, x, y, w, h)
	local lim = Instance.new("UITextSizeConstraint")
	lim.MinTextSize = MIN_TEXT
	lim.MaxTextSize = o.max or 60
	lim.Parent = t
	if o.stroke ~= false then
		local s = stroke(t, o.strokeColor or C.ink, o.strokeThickness or 0.09, Enum.ApplyStrokeMode.Contextual)
		s.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
	end
	t.Parent = parent
	return t
end
local function imageLabel(parent, name, image, pw, ph, x, y, w, h)
	local i = Instance.new("ImageLabel")
	i.Name = name
	i.BackgroundTransparency = 1
	i.Image = image
	i.ScaleType = Enum.ScaleType.Fit
	place(i, pw, ph, x, y, w, h)
	i.Parent = parent
	return i
end
local function setButtonText(btn, text)
	for _, n in { "Label", "LabelShadow" } do
		local l = btn:FindFirstChild(n, true)
		if l and l:IsA("TextLabel") then
			l.Text = text
		end
	end
end
local function cloneButton(src, parent, name, pw, ph, x, y, w, h, text)
	local b = src:Clone()
	b.Name = name
	b.Visible = true
	place(b, pw, ph, x, y, w, h)
	local sun = b:FindFirstChild("Sunburst", true)
	if sun then
		sun.Visible = false -- règle : pas de soleil sur un clone vert qui achète / réclame
	end
	local ic = b:FindFirstChild("Icon", true)
	if ic then
		ic.Visible = false
	end
	for _, d in b:GetDescendants() do
		if d:IsA("LuaSourceContainer") then
			d:Destroy() -- jamais de script dans l'UI
		end
	end
	if text then
		setButtonText(b, text)
	end
	b.Parent = parent
	return b
end
local function alertDot(parent, name, pw, ph, x, y)
	local d = frame(parent, name, pw, ph, x, y, 18, 18, Color3.new(1, 1, 1))
	d.Visible = false -- le code l'allume quand il y a quelque chose à réclamer
	d.ZIndex = 20
	corner(d, UDim.new(0.5, 0))
	grad(d, C.alertTop, C.alertBot)
	stroke(d, C.ink, 1.6)
	label(d, "AlertLabel", "!", 18, 18, 0, 0, 18, 18, { max = 14 })
	return d
end

-- Écran -----------------------------------------------------------------------------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = SCREEN
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.Enabled = false
gui.DisplayOrder = v3 and v3.DisplayOrder or 10
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- Root 652 × 328 (maquette) : rapport fixe, toujours entier, jamais coupé
local RW, RH = 652, 338
local root = frame(gui, "Root", 1, 1, 0, 0, 1, 1)
root.AnchorPoint = Vector2.new(0.5, 0.5)
root.Position = UDim2.fromScale(0.5, 0.5)
root.Size = UDim2.fromScale(0.97, 1.0) -- v3 : 1,0 (avant 0,98) : à 667 × 317 le rapport 652/338 donne alors 0,938 et un bouton de 47 fait 44,1 px réels (0,98 : 43,2 px)
local ratio = Instance.new("UIAspectRatioConstraint")
ratio.AspectRatio = RW / RH
ratio.AspectType = Enum.AspectType.FitWithinMaxSize
ratio.Parent = root

local WX, WY, WW, WH = 62, 36, 590, 302
local win = frame(root, "Window", RW, RH, WX, WY, WW, WH, Color3.new(1, 1, 1))
grad(win, C.windowTop, C.windowBot)
stroke(win, C.windowEdge, 3)
local inner = frame(win, "InnerLine", WW, WH, 5, 5, 580, 292)
stroke(inner, C.line, 1.2)

-- En-tête bleu en relief qui dépasse du cadre
local hdr = frame(win, "Header", WW, WH, -4, -34, 598, 40, Color3.new(1, 1, 1))
grad(hdr, C.headerTop, C.headerBot)
stroke(hdr, Color3.fromHex("#1b1b24"), 1.6)
corner(hdr, UDim.new(0.07, 0))
label(hdr, "Title", "INDEX", 598, 40, 12, 2, 112, 36, {
	font = Enum.Font.LuckiestGuy, align = Enum.TextXAlignment.Left, strokeThickness = 0.12, max = 40,
})
imageLabel(hdr, "BookIcon", IMG.book, 598, 40, 132, 5, 30, 30)
local ub = frame(win, "UnlockedBar", WW, WH, 162, -27, 196, 26, C.ink, 0.28)
stroke(ub, Color3.fromHex("#1b1b24"), 1.5)
label(ub, "Counter", "0 / 0 DISCOVERED", 196, 26, 0, 0, 196, 26, { max = 18 })

-- Croix de fermeture : clone de la croix validée des Récompenses (une seule croix, pas trop grosse)
local close = srcClose:Clone()
close.Name = "CloseButton"
close.Visible = true
close.AnchorPoint = Vector2.zero
close.Position = UDim2.fromScale(551 / WW, -37.5 / WH)
close.Size = UDim2.fromScale(47 / WW, 47 / WH) -- v3 : 47 en maquette (≥ 44 px réels)
for _, d in close:GetDescendants() do
	if d:IsA("LuaSourceContainer") then
		d:Destroy()
	end
end
close.Parent = win

-- ZoneArt et ZoneBar (barre de PV de la fiche UI-022)
local za = frame(win, "ZoneArt", WW, WH, 8, 12, 300, 30, Color3.fromHex("#0d1426"), 0.05)
stroke(za, Color3.fromHex("#05070d"), 1.5)
corner(za, UDim.new(0.04, 0))
label(za, "ZoneTheme", "MINI MART", 300, 30, 8, 2, 284, 13, { align = Enum.TextXAlignment.Left, color = C.gold, max = 16 })
label(za, "ZoneName", "MINI MART AND KIOSK", 300, 30, 8, 16, 284, 12, { align = Enum.TextXAlignment.Left, max = 14 })
local zb = frame(win, "ZoneBar", WW, WH, 314, 17, 268, 20, C.navy, 0.08)
zb.ClipsDescendants = true
stroke(zb, Color3.fromHex("#05070d"), 1.5)
corner(zb, UDim.new(0.03, 0)) -- coins presque droits (≤ 2 px)
local fill = frame(zb, "Fill", 1, 1, 0, 0, 0.4, 1, Color3.new(1, 1, 1)) -- le code règle Size.X.Scale = trouvés / total
local g = Instance.new("UIGradient")
g.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, C.limeLight), ColorSequenceKeypoint.new(0.5, C.limeLight),
	ColorSequenceKeypoint.new(0.501, C.limeDark), ColorSequenceKeypoint.new(1, C.limeDark),
})
g.Rotation = 90
g.Parent = fill
label(zb, "ZoneCount", "0/0", 268, 20, 0, 0, 268, 20, { max = 16 })

-- Cartes : grille 4 × 2 (Index.View.PageSize = 8), un Template invisible cloné par le code
local CW_, CH_ = 574, 198
local cards = frame(win, "Cards", WW, WH, 8, 46, CW_, CH_)
local gl = Instance.new("UIGridLayout")
gl.CellSize = UDim2.fromScale(139 / CW_, 97 / CH_)
gl.CellPadding = UDim2.fromScale(6 / CW_, 4 / CH_)
gl.SortOrder = Enum.SortOrder.LayoutOrder
gl.FillDirection = Enum.FillDirection.Horizontal
gl.Parent = cards

local TW, TH = 139, 97
local tpl = frame(cards, "Template", 1, 1, 0, 0, 1, 1, Color3.new(1, 1, 1))
tpl.Visible = false
tpl.Size = UDim2.fromScale(139 / CW_, 97 / CH_)
grad(tpl, C.cardTop, C.cardBot)
stroke(tpl, RARITY_COLOR.Common, 1.5) -- recoloré par le code (couleur de la rareté, gris foncé si pas découvert)
corner(tpl, UDim.new(0.04, 0))
local clip = frame(tpl, "Clip", TW, TH, 4, 4, 40, 40, RARITY_COLOR.Common)
clip.ClipsDescendants = true
grad(clip, Color3.new(1, 1, 1), Color3.fromHex("#5b6068"))
stroke(clip, C.ink, 1.5)
corner(clip, UDim.new(0.08, 0))
local rays = imageLabel(clip, "Rays", IMG.rays, 40, 40, -8, -8, 56, 56)
rays.ImageTransparency = 0.45
-- Icon est enfant direct du Template (contrat : Cards.Template.Icon), posé au-dessus de Clip ; silhouette = ImageColor3 noir (code)
local icon = imageLabel(tpl, "Icon", "", TW, TH, 8, 8, 32, 32)
icon.ZIndex = 3
label(tpl, "ItemName", "ITEM NAME", TW, TH, 48, 3, 87, 27, { -- v3 : deux lignes possibles (« Brass Compass »), Rarity reste à y = 30
	align = Enum.TextXAlignment.Left, yalign = Enum.TextYAlignment.Top, max = 15,
})
label(tpl, "Rarity", "COMMON", TW, TH, 48, 30, 87, 13, { align = Enum.TextXAlignment.Left, color = RARITY_COLOR.Common, max = 14 })

-- Réclamer : clone du bouton vert validé (Shop), sans soleil ; texte CLAIM en haut, récompense en dessous
local claim = cloneButton(srcGreenBtn, tpl, "ItemClaimButton", TW, TH, 5, 48, 129, 47, "CLAIM")
claim.Visible = false
claim.ZIndex = 4
local claimLabel = claim:FindFirstChild("Label", true)
if claimLabel then
	claimLabel.Name = "ItemClaimLabel"
	local sh = claim:FindFirstChild("LabelShadow", true)
	if sh then
		sh.Name = "ItemClaimShadow"
	end
	claimLabel.Position = UDim2.fromScale(0, 0.04)
	claimLabel.Size = UDim2.fromScale(1, 0.4) -- v4 : laisse la place à la ligne de récompense (y 22 à 39)
end
local CBW, CBH = 129, 47
-- v4 : la VITESSE permanente se lit mieux : icônes de 15 px (la vraie icône de vitesse, déjà dans IMG.speed) et chiffres à 13 px
-- (11 avant), sans texte en plus. Maquette : ligne centrée ; ici alignée à gauche (le code peut la centrer).
imageLabel(claim, "CashIcon", IMG.cash, CBW, CBH, 5, 23, 15, 15)
label(claim, "RewardCash", "$0", CBW, CBH, 21, 22, 40, 17, { align = Enum.TextXAlignment.Left, max = 13, strokeThickness = 0.12 }).ZIndex = 5
imageLabel(claim, "SpeedIcon", IMG.speed, CBW, CBH, 63, 23, 15, 15)
label(claim, "RewardSpeed", "+0", CBW, CBH, 80, 22, 47, 17, { align = Enum.TextXAlignment.Left, max = 13, strokeThickness = 0.12 }).ZIndex = 5

local pill = frame(tpl, "ClaimedPill", TW, TH, 5, 54, 129, 37, C.claimedBg)
pill.Visible = false
stroke(pill, C.claimedEdge, 1.5)
corner(pill, UDim.new(0.08, 0))
label(pill, "ClaimedLabel", "✓ CLAIMED", 129, 37, 6, 0, 117, 37, { color = C.claimedText, max = 15 })
local lock = frame(tpl, "LockedPill", TW, TH, 5, 54, 129, 37, C.lockedBg)
lock.Visible = false
stroke(lock, C.lockedEdge, 1.5)
corner(lock, UDim.new(0.08, 0))
label(lock, "LockedLabel", "NOT FOUND YET", 129, 37, 4, 0, 121, 37, { color = C.lockedText, max = 15 })

-- Pied : pager, récompense de zone, CLAIM ALL (v3 : tout à 47)
local ft = frame(win, "Footer", WW, WH, 8, 248, 574, 47)
local pager = frame(ft, "Pager", 574, 47, 0, 0, 138, 47)
cloneButton(srcIndexBtn, pager, "PrevButton", 138, 47, 0, 0, 47, 47, "").Name = "PrevButton"
cloneButton(srcIndexBtn, pager, "NextButton", 138, 47, 91, 0, 47, 47, "").Name = "NextButton"
for _, n in { "PrevButton", "NextButton" } do
	local b = pager[n]
	local ic = b:FindFirstChild("Icon", true)
	if ic then
		ic.Visible = true
		-- les chevrons < et > sont posés par Clément (image) : ici le texte « < » « > » en attendant
	end
	setButtonText(b, n == "PrevButton" and "<" or ">")
end
label(pager, "PageLabel", "1/2", 138, 47, 49, 0, 40, 47, { max = 20 })
-- Prix de zone : vraie icône du gain (PrizeIcon), cadenas (PrizeLock) et voile (PrizeShade) tant que la zone n'est pas finie ;
-- RewardCaption « <GAIN> AT <n>/<n> » écrit par le code (Config/Index.ZONE_REWARDS : zone 1 clé à molette, zone 2 liasse $4.7K).
local zc = cloneButton(srcGreenBtn, ft, "ClaimButton", 574, 47, 150, 0, 250, 47, "ZONE PRIZE")
local zlab = zc:FindFirstChild("Label", true)
if zlab then
	zlab.AnchorPoint = Vector2.new(0, 0)
	zlab.Position = UDim2.fromScale(61 / 250, 0.04)
	zlab.Size = UDim2.fromScale(0.5, 0.45)
end
local prizeIcon = imageLabel(zc, "PrizeIcon", "", 250, 47, 51, 6.5, 34, 34) -- image du gain, posée par le code (ICON_TOOL_Wrench...)
prizeIcon.ZIndex = 5
local prizeLock = imageLabel(zc, "PrizeLock", decalImage("UI_Icon_Lock"), 250, 47, 71, 26, 18, 18)
prizeLock.ZIndex = 7
local prizeShade = frame(zc, "PrizeShade", 250, 47, 0, 0, 250, 47, Color3.new(), 0.45)
prizeShade.ZIndex = 6
corner(prizeShade, UDim.new(0.08, 0))
local rc = label(zc, "RewardCaption", "WRENCH AT 12/12", 250, 47, 61, 25, 150, 14, { align = Enum.TextXAlignment.Left, max = 14 })
rc.ZIndex = 8
alertDot(zc, "ClaimAlert", 250, 47, 232, -7)
local ca = cloneButton(srcGreenBtn, ft, "ClaimAllButton", 574, 47, 412, 0, 162, 47, "CLAIM ALL (0)")
ca.Visible = false -- le code l'allume quand au moins un objet est à réclamer ; N = objets prenables de la zone, toutes pages
alertDot(ca, "ClaimAllAlert", 162, 47, 151, -7).Visible = false -- v4 : plus de point rouge collé au bouton (le compte suffit)

-- Onglets à gauche : clones du bouton validé Index ; sélection = anneau doré, jamais un fond blanc
local tabs = frame(root, "Tabs", RW, RH, 0, 0, 62, 338)
tabs.ZIndex = 10
local ICONS = { 1, 2, 3, 4, 5, 6 }
local tabNames = { "Zone1Tab", "Zone2Tab", "Zone3Tab", "Zone4Tab", "Zone5Tab", "Zone6Tab", "SecretsTab" }
for i, nm in tabNames do
	local b = cloneButton(srcIndexBtn, tabs, nm, 62, 338, i == 1 and 6 or 0, (i - 1) * 48.5, 56, 47, i < 7 and tostring(i) or "")
	local ic = b:FindFirstChild("Icon", true)
	if ic then
		ic.Visible = false
	end
	local zi = imageLabel(b, "ZoneIcon", i < 7 and tabIcon(i) or imageOf(v3, "SecretsIcon"), 56, 47, i == 7 and 12 or 3, 5.5, 32, 32) -- v3 : colis de la zone
	local tl = b:FindFirstChild("Label", true)
	if tl and i < 7 then
		tl.AnchorPoint = Vector2.new(0, 0)
		tl.Position = UDim2.fromScale(38 / 56, tl.Position.Y.Scale)
		tl.Size = UDim2.fromScale(16 / 56, tl.Size.Y.Scale)
	end
	zi.ZIndex = 3
	local shade = frame(b, "Shade", 1, 1, 0, 0, 1, 1, Color3.new(), 0.55)
	shade.Visible = i ~= 1
	shade.ZIndex = 5
	corner(shade, UDim.new(0.11, 0))
	local sel = frame(b, "Selected", 1, 1, 0, 0, 1, 1)
	sel.Visible = i == 1
	sel.ZIndex = 6
	corner(sel, UDim.new(0.11, 0))
	stroke(sel, C.gold, 2.4)
	alertDot(b, "TabAlert", 56, 47, 45, -7)
end

gui.Parent = StarterGui

-- Cartes d'exemple (copie de capture seulement) -----------------------------------------------------------------------------------
if PREVIEW then
	-- v3 : exemple = zone 2 (port pirate), 6 trouvés sur 12 : 3 Common pris, Compass et Spyglass à prendre, 3 silhouettes (CLAIM ALL (2))
	-- { nom, rareté, état, cash, vitesse, Decal } ; récompenses = proposition V0 de la fiche IDX-001, pas des valeurs du jeu
	local sample = {
		{ "Pirate Tricorn", "Common", "claimed", nil, nil, "ICON_Z2_ChapeauDePirate" },
		{ "Brass Compass", "Common", "claim", "$1.1K", "+6.7K", "ICON_Z2_Boussole" },
		{ "Treasure Map", "Common", "claimed", nil, nil, "ICON_Z2_CarteAuTresor" },
		{ "Rum Barrel", "Common", "claimed", nil, nil, "ICON_Z2_TonneauDeRhum" },
		{ "Brass Spyglass", "Uncommon", "claim", "$25K", "+13.3K", "ICON_Z2_LongueVue" },
		{ "???", "Uncommon", "locked", nil, nil, "ICON_Z2_SabreDeCorsaire" },
		{ "???", "Uncommon", "locked", nil, nil, "ICON_Z2_BateauEnBouteille" },
		{ "???", "Uncommon", "locked", nil, nil, "ICON_Z2_PerroquetPirate" },
	}
	local icons = ReplicatedStorage:FindFirstChild("Assets") and ReplicatedStorage.Assets:FindFirstChild("Icons")
	for i, s in sample do
		local c = tpl:Clone()
		c.Name = "Preview_" .. i
		c.Visible = true
		c.LayoutOrder = i
		local locked = s[3] == "locked"
		c.ItemName.Text = s[1]
		c.Rarity.Text = locked and "???" or string.upper(s[2])
		c.Rarity.TextColor3 = if locked then C.lockedText else RARITY_COLOR[s[2]]
		c.Icon.Image = decalImage(s[6])
		c.Icon.ImageColor3 = locked and Color3.new() or Color3.new(1, 1, 1)
		c.ItemClaimButton.Visible = s[3] == "claim"
		c.ClaimedPill.Visible = s[3] == "claimed"
		c.LockedPill.Visible = locked
		if s[3] == "claim" then
			c.ItemClaimButton.RewardCash.Text = s[4]
			c.ItemClaimButton.RewardSpeed.Text = s[5]
		end
		local u = c:FindFirstChildOfClass("UIStroke")
		if u then
			u.Color = locked and C.lockedEdge or RARITY_COLOR[s[2]]
		end
		c.Parent = cards
	end
	za.ZoneTheme.Text, za.ZoneName.Text, zb.ZoneCount.Text, ca.Label.Text = "PIRATE PORT", "PIRATE SHIP AND TREASURE SHIP", "6/12", "CLAIM ALL (2)"
	fill.Size = UDim2.fromScale(0.5, 1)
	ca.Visible = true
	zc.RewardCaption.Text = "$4.7K AT 12/12" -- gain de la zone 2 = Config/Index.ZONE_REWARDS (Flame remplacée par son prix) : à confirmer par Cantin
	say("PREVIEW : 8 cartes d'exemple ajoutées (à retirer : relancer avec PREVIEW = false).")
end

-- Mesures aux 5 tailles : copie du Root dans un cadre de la taille voulue, lecture de AbsoluteSize / TextFits -------------------------
local SIZES = { { 844, 332 }, { 667, 317 }, { 1024, 710 }, { 1366, 710 }, { 1920, 1022 } }
if MEASURE then
	local probe = Instance.new("ScreenGui")
	probe.Name = "_MEASURE_IDX001"
	probe.Parent = StarterGui
	for _, sz in SIZES do
		local holder = Instance.new("Frame")
		holder.Size = UDim2.fromOffset(sz[1], sz[2])
		holder.BackgroundTransparency = 1
		holder.Parent = probe
		local r = root:Clone()
		r.Parent = holder
		for _, d in r:GetDescendants() do
			if d.Name == "Template" or d.Name == "ClaimAllButton" then
				d.Visible = true
			end
		end
		task.wait(0.3)
		local worst, small = math.huge, {}
		for _, d in r:GetDescendants() do
			if d:IsA("GuiButton") and d.AbsoluteSize.Y < 44 and d.Name ~= "CloseButton" then
				table.insert(small, `{d.Name}={math.floor(d.AbsoluteSize.Y)}px`)
			end
			if d:IsA("TextLabel") and d.Text ~= "" then
				worst = math.min(worst, d.TextBounds.Y)
				if d.TextBounds.X > d.AbsoluteSize.X + 1 and not d.TextWrapped then
					say(`  {sz[1]}x{sz[2]} : {d.Name} déborde ({d.TextBounds.X} > {d.AbsoluteSize.X})`)
				end
			end
		end
		say(`{sz[1]}x{sz[2]} : Root {math.floor(r.AbsoluteSize.X)}x{math.floor(r.AbsoluteSize.Y)} ; boutons < 44 px : {#small > 0 and table.concat(small, ", ") or "aucun"} ; plus petit texte {worst}px`)
		holder:Destroy()
	end
	probe:Destroy()
end

say(`{SCREEN} construit dans StarterGui (Enabled = false, le code l'allume). Sauvegarde : MapBackups/{bk.Name}.`)
return log
