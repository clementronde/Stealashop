--!nocheck
-- ui018_bandeau_achat.luau (UI-018 v3, 13/12 : retour de Clément, modèle Snipe for Animals).
-- À lancer en Edit par l'exécutant Studio, dans le LAB (ou le DEV), jamais le TEST. NON LANCÉ à l'écriture de ce fichier.
-- Maquette : Figma « Steal a Shop — UI », page Actuel, section « UI-018 v3 (13/12) » (la v1 et la v2 restent à côté, intactes).
-- Références (mise en page seulement, jamais une entrée de générateur) : StealAShop-Art/References/UI/Snipe_for_Animals_2026-12-13/.
--
-- Construit DEUX écrans neufs (rien d'autre n'est touché ; UI_HUD et UI_Rewards sont seulement LUS pour cloner leurs boutons) :
--
-- 1. StarterGui/UI_NextPurchase : le bandeau « tu peux acheter » et « zone ouverte ».
--   UI_NextPurchase (ScreenGui, ScreenInsets = TopbarSafeInsets, ResetOnSpawn = false)
--     Banner (Frame, invisible au départ ; le code pose les attributs Kind = Trail | Weapon | Upgrade | Zone et ItemId)
--       StyleTrail, StyleWeapon, StyleUpgrade, StyleZone (Frame, invisibles : ruban en relief à rayures diagonales ;
--                         le code montre celui du Kind et cache les autres) ; chacun a RibbonLip, RibbonFace > Stripe_1..
--       Title (TextLabel, Luckiest Guy) « NEW TRAIL UNLOCKED! », « NEW WEAPON UNLOCKED! », « NEW UPGRADE UNLOCKED! », « NEW ZONE UNLOCKED! »
--       IconTile (Frame) > Icon (ImageLabel)   l'image de l'article, ou l'icône de la zone (le code écrit Image)
--       Subtitle (TextLabel)    « YOU CAN NOW BUY » (zone : « YOU CAN NOW ENTER »), petit, gris
--       ItemName (TextLabel)    nom en grand, couleur vive (dégradé jaune), depuis Config (jamais écrit ici)
--       PriceIcon (ImageLabel)  les billets validés (UI_Icon_Reward_Cash) ; caché pour une zone
--       Price (TextLabel)       montant en vert, depuis Config ; caché pour une zone
--       BuyButton (TextButton)  « BUY » : ouvre la boutique sur l'article (clone du vert Shop validé)
--       GoButton (TextButton)   « GO » : pour Kind = Zone (BuyButton caché) ; le code téléporte le joueur sur la ligne SAFE ZONE
--       CloseButton (TextButton) la croix rouge des récompenses
--       TimerBar (Frame) > Fill (Frame, Size X de 1 à 0 en 6 s, par le code)
--
-- 2. StarterGui/UI_TreadmillGoal : la vitesse sur le tapis, en haut de l'écran (remplace le billboard BB_TreadmillGoal d'UI-013 :
--    un seul élément, pas deux ; modèle : « Portée : 30.6M / SUIVANT : CIRQUE / 30.6M / 40M » de Snipe for Animals).
--   UI_TreadmillGoal (ScreenGui, ScreenInsets = TopbarSafeInsets, ResetOnSpawn = false)
--     Panel (Frame, invisible au départ : le code le montre quand le joueur est sur son tapis)
--       SpeedRow (Frame) > SpeedIcon (ImageLabel), SpeedLabel (« Speed : »), SpeedValue (« 9.4K »)
--       NextLabel (TextLabel)   « NEXT : PIRATE PORT » (tout ouvert : « ALL ZONES OPEN »)
--       Bar (Frame, style barre de PV : coins droits) > Fill (Frame, Size X = vitesse / vitesse requise), BarLabel (« 9.4K / 15K »)
--       Hint (TextLabel, caché) tout ouvert : « NEW ZONE IN 2d 04h » ou « SOON »
--
-- Deux phases (comme ui013_cadeau_groupe) :
--   STYLED = false : version GRISE, bons noms, aucun style (boutons simples).
--   STYLED = true  : habillage, sans changer un nom. BuyButton et GoButton = clones de UI_HUD.LeftRail.RobuxShopButton (le vert Shop,
--                    sans soleil ni icône), CloseButton = clone de UI_Rewards.Root.Window.CloseButton. Jamais un bouton inventé.
-- Polices : titres en Luckiest Guy ; tout le reste en Montserrat Black (Enum.Font.GothamBlack), contour UIStroke ScaledSize 0,09,
-- jointure ROUND (sans pointes). Coins presque droits (0,055) ; la barre de vitesse et le Fill ont des coins DROITS (recette UI-022).
-- Tout en Scale : Banner a UIAspectRatioConstraint 320/138 et UISizeConstraint (320 × 138 au moins pour que BUY fasse 44 px ;
-- 461 × 199 au plus) ; Panel a UIAspectRatioConstraint 280/86 et UISizeConstraint (280 × 86 au moins ; 430 × 132 au plus).
--
-- Constantes :
--   DRY_RUN = true : rien n'est écrit ; le script dit ce qu'il ferait et imprime les mesures aux 6 tailles.
--   PREVIEW_KIND = nil | "Trail" | "Weapon" | "Upgrade" | "Zone" : pour une capture, montre le bandeau avec un exemple de la
--     maquette (Snow, Machete, Display Stands, Pirate Port : textes de maquette, le code écrit les vrais depuis Config).
--   PREVIEW_GOAL = true : montre le Panel de vitesse avec l'exemple de la maquette (9.4K / 15K).
-- Rejouable : un ancien écran est copié dans ServerStorage/MapBackups/<date>_UI_NextPurchase_avant (ou _UI_TreadmillGoal_avant)
-- puis remplacé. Aucun script laissé dans l'UI.

local DRY_RUN = true
local STYLED = false
local PREVIEW_KIND = nil
local PREVIEW_GOAL = false

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

assert(RunService:IsEdit(), "ui018_bandeau_achat : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`ui018_bandeau_achat : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

local hex = Color3.fromHex
local SCREEN_BANNER, SCREEN_GOAL = "UI_NextPurchase", "UI_TreadmillGoal"

-- Maquette : le bandeau est dessiné à 320 × 138, le panneau de vitesse à 280 × 86 ; tout est posé en fractions de ces tailles ----
local W, H = 320, 138
local MIN_W, MAX_W = 320, 461 -- 461 = 0,24 de 1920 (Snipe 22,7 %, Throw a Seed 24,9 %)
local SCREEN_W_FRACTION = 0.38 -- 320 px sur un téléphone de 844 px
local GW, GH = 280, 86
local GMIN_W, GMAX_W = 280, 430
local GOAL_W_FRACTION = 0.34
local TOPBAR_INSET = 36 -- barre Roblox ; ScreenInsets le règle en vrai
local SIZES = { { 844, 332 }, { 667, 317 }, { 1024, 710 }, { 1366, 710 }, { 1920, 1022 }, { 844, 390 } }

local worst, worstBuy, worstGoal = math.huge, math.huge, math.huge
for _, size in SIZES do
	local sw, sh = size[1], size[2]
	local bw = math.clamp(SCREEN_W_FRACTION * sw, MIN_W, MAX_W)
	local k = bw / W
	local bh = H * k
	local small = 12 * k -- Subtitle (12 px à la maquette) est le plus petit texte du bandeau
	worst = math.min(worst, small)
	worstBuy = math.min(worstBuy, 44 * k)
	local gw = math.clamp(GOAL_W_FRACTION * sw, GMIN_W, GMAX_W)
	local gk = gw / GW
	worstGoal = math.min(worstGoal, 15 * gk) -- BarLabel (15 px à la maquette)
	print(
		`[UI-018 v3] {sw}×{sh} : bandeau {math.floor(bw)}×{math.floor(bh)} px ({string.format("%.0f", 100 * bh / sh)} % de la hauteur), BUY/GO {math.floor(118 * k)}×{math.floor(44 * k)} px, `
			.. `croix {math.floor(46 * k)} px, plus petit texte {string.format("%.1f", small)} px ; haut à {TOPBAR_INSET + 4} px, bas à {math.floor(TOPBAR_INSET + 4 + bh)} px ; `
			.. `panneau de vitesse {math.floor(gw)}×{math.floor(GH * gk)} px, plus petit texte {string.format("%.1f", 15 * gk)} px`
	)
end
assert(worst >= 11, `ui018_bandeau_achat : texte le plus petit {worst} px, il en faut 11 au moins.`)
assert(worstBuy >= 44, `ui018_bandeau_achat : BUY de {worstBuy} px, il en faut 44 au moins.`)
assert(worstGoal >= 11, `ui018_bandeau_achat : texte de la barre de vitesse {worstGoal} px, il en faut 11 au moins.`)

local hud = StarterGui:FindFirstChild("UI_HUD")
local leftRail = hud and hud:FindFirstChild("LeftRail")
local greenSrc = leftRail and leftRail:FindFirstChild("RobuxShopButton")
local rewards = StarterGui:FindFirstChild("UI_Rewards")
local rewardsWindow = rewards and rewards:FindFirstChild("Window", true)
local closeSrc = rewardsWindow and rewardsWindow:FindFirstChild("CloseButton")
if STYLED then
	assert(greenSrc, "ui018_bandeau_achat : UI_HUD.LeftRail.RobuxShopButton (le vert Shop à cloner) introuvable.")
	assert(closeSrc, "ui018_bandeau_achat : UI_Rewards...CloseButton (la croix à cloner) introuvable.")
end
local oldBanner, oldGoal = StarterGui:FindFirstChild(SCREEN_BANNER), StarterGui:FindFirstChild(SCREEN_GOAL)
print(
	`[UI-018 v3] {if DRY_RUN then "DRY_RUN, rien n'est écrit" else "écriture"} ; phase {if STYLED then "habillée" else "grise"} ; `
		.. `{SCREEN_BANNER} {if oldBanner then "existe (copie en sauvegarde puis recréé)" else "à créer"} ; `
		.. `{SCREEN_GOAL} {if oldGoal then "existe (copie en sauvegarde puis recréé)" else "à créer"} ; `
		.. `plus petit texte {string.format("%.1f", worst)} px (≥ 11), BUY/GO {math.floor(worstBuy)} px (≥ 44), croix 46 px au moins.`
)
if DRY_RUN then
	return
end

-- Sauvegarde ----------------------------------------------------------------------------------------------------------
local backups = ServerStorage:FindFirstChild("MapBackups") or Instance.new("Folder")
backups.Name = "MapBackups"
backups.Parent = ServerStorage
local function backupAndRemove(old, suffix)
	if not old then
		return
	end
	local backupName = `{os.date("!%Y-%m-%d")}_{suffix}_avant`
	local previous = backups:FindFirstChild(backupName)
	if previous then
		previous:Destroy()
	end
	local copy = old:Clone()
	copy.Name = backupName
	copy.Parent = backups
	old:Destroy()
end
backupAndRemove(oldBanner, "UI_NextPurchase")
backupAndRemove(oldGoal, "UI_TreadmillGoal")

-- Aides ---------------------------------------------------------------------------------------------------------------
local function make(className, name, parent, props)
	local inst = Instance.new(className)
	inst.Name = name
	for key, value in props or {} do
		inst[key] = value
	end
	inst.Parent = parent
	return inst
end

local function merge(a, b)
	for key, value in b do
		a[key] = value
	end
	return a
end

-- Position et taille en Scale, d'après la maquette (bw × bh px).
local function pxIn(bw, bh, x, y, w, h)
	return { Position = UDim2.fromScale(x / bw, y / bh), Size = UDim2.fromScale(w / bw, h / bh) }
end
local function px(x, y, w, h)
	return pxIn(W, H, x, y, w, h)
end
local function gpx(x, y, w, h)
	return pxIn(GW, GH, x, y, w, h)
end

local function frameIn(pos, name, parent, color, z, round)
	local f = make("Frame", name, parent, merge(pos, {
		BackgroundColor3 = if STYLED then color else Color3.fromRGB(160, 160, 160),
		BackgroundTransparency = if STYLED then 0 else 0.3,
		BorderSizePixel = 0,
		ZIndex = z,
	}))
	if STYLED and round and round > 0 then
		make("UICorner", "UICorner", f, { CornerRadius = UDim.new(round, 0) })
	end
	return f
end

local function stroke(parent, thickness, color, mode)
	make("UIStroke", "UIStroke", parent, {
		Color = color or Color3.new(0, 0, 0),
		Thickness = thickness,
		StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
		ApplyStrokeMode = mode or Enum.ApplyStrokeMode.Contextual,
		LineJoinMode = Enum.LineJoinMode.Round,
	})
end

local function gradient(parent, top, bottom)
	make("UIGradient", "UIGradient", parent, { Color = ColorSequence.new(hex(top), hex(bottom)), Rotation = 90 })
end

-- Texte : TextScaled posé AVANT TextWrapped (sinon TextScaled remet TextWrapped à true) ; 11 px au moins.
local function labelIn(pos, name, parent, str, z, align, top, bottom, opts)
	opts = opts or {}
	local t = make("TextLabel", name, parent, merge(pos, {
		BackgroundTransparency = 1,
		Text = str,
		TextColor3 = opts.color or Color3.new(1, 1, 1),
		TextXAlignment = align or Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = z,
	}))
	t.TextScaled = true
	t.TextWrapped = true
	make("UITextSizeConstraint", "UITextSizeConstraint", t, { MinTextSize = 11, MaxTextSize = 60 })
	if STYLED then
		if opts.title then
			t.FontFace = Font.fromEnum(Enum.Font.LuckiestGuy) -- les titres : Luckiest Guy
		else
			t.Font = Enum.Font.GothamBlack
		end
		if not opts.noStroke then
			stroke(t, 0.09)
		end
		if top then
			t.TextColor3 = Color3.new(1, 1, 1)
			gradient(t, top, bottom)
		end
	end
	return t
end
local function label(name, parent, str, x, y, w, h, z, align, top, bottom, opts)
	return labelIn(px(x, y, w, h), name, parent, str, z, align, top, bottom, opts)
end

local function icons(name)
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local folder = assets and assets:FindFirstChild("Icons")
	local decal = folder and folder:FindFirstChild(name, true)
	return if decal and decal:IsA("Decal") then decal.Texture else nil
end

-- Bouton validé : clone du vert Shop, sans soleil ni icône (pas de soleil sur un bouton d'achat, règle du 26/11) ---------------
local function greenButton(name, text, x, y, w, h, parent)
	if STYLED then
		local b = greenSrc:Clone()
		b.Name = name
		for _, d in b:GetDescendants() do
			if d.Name == "Sunburst" or d.Name == "Sunburst_spin" or d.Name == "Icon" then
				d.Visible = false
			elseif d.Name == "Group 1" and d:IsA("GuiObject") then
				d.Visible = false
			elseif (d.Name == "Label" or d.Name == "LabelShadow") and d:IsA("TextLabel") then
				d.Text = text
				d.Position = UDim2.new(0.5, 0, d.Position.Y.Scale, 0) -- recentré : plus d'icône à gauche
			end
		end
		b.AnchorPoint = Vector2.new(0, 0)
		b.Position = UDim2.fromScale(x / W, y / H)
		b.Size = UDim2.fromScale(w / W, h / H)
		b.Visible = true
		b.ZIndex = 7
		b.Parent = parent
		return b
	end
	return make("TextButton", name, parent, merge(px(x, y, w, h), {
		Text = text,
		BackgroundColor3 = Color3.fromRGB(160, 160, 160),
		ZIndex = 7,
	}))
end

-- 1. Bandeau -----------------------------------------------------------------------------------------------------------
-- Ruban par Kind : face en dégradé, rebord sombre à contour noir, rayures diagonales claires.
local STYLES = {
	Trail = { top = "#AADBFF", bottom = "#62B1E8", lip = "#366180" }, -- bleu Index
	Weapon = { top = "#FFC15A", bottom = "#FF8A1E", lip = "#B85A0A" }, -- orange de l'inventaire
	Upgrade = { top = "#FA8198", bottom = "#F7375C", lip = "#C11748" }, -- rose
	Zone = { top = "#FFF1A9", bottom = "#FFD91C", lip = "#D09F16" }, -- jaune or du Display
}
local TITLES = {
	Trail = "NEW TRAIL UNLOCKED!",
	Weapon = "NEW WEAPON UNLOCKED!",
	Upgrade = "NEW UPGRADE UNLOCKED!",
	Zone = "NEW ZONE UNLOCKED!",
}
-- Textes d'exemple de la maquette, pour une capture seulement (le code écrit les vrais depuis Config) :
local SAMPLE = {
	Trail = { name = "SNOW", price = "$180K", icon = "ICON_Trail_Neige", sub = "YOU CAN NOW BUY" },
	Weapon = { name = "MACHETE", price = "$2.7K", icon = "ICON_TOOL_Machete", sub = "YOU CAN NOW BUY" },
	Upgrade = { name = "DISPLAY STANDS", price = "$34K", icon = "UI_Icon_Upgrades", sub = "YOU CAN NOW BUY" },
	-- icône de zone : UI_Icon_Zone2 (à préparer, StealAShop-Art/Icons/Zones_2026-12-13/), sinon le bateau pirate de l'Index
	Zone = { name = "PIRATE PORT", price = "", icon = "UI_Icon_Zone2", fallbackIcon = "ICON_Z2_BateauPirate", sub = "YOU CAN NOW ENTER" },
}

local gui = make("ScreenGui", SCREEN_BANNER, StarterGui, {
	ResetOnSpawn = false,
	IgnoreGuiInset = false,
	ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 20,
})

local banner = make("Frame", "Banner", gui, {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 4),
	Size = UDim2.fromScale(SCREEN_W_FRACTION, 0),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Visible = PREVIEW_KIND ~= nil,
	ClipsDescendants = false,
})
make("UIAspectRatioConstraint", "UIAspectRatioConstraint", banner, {
	AspectRatio = W / H,
	AspectType = Enum.AspectType.FitWithinMaxSize,
	DominantAxis = Enum.DominantAxis.Width,
})
make("UISizeConstraint", "UISizeConstraint", banner, {
	MinSize = Vector2.new(MIN_W, H),
	MaxSize = Vector2.new(MAX_W, MAX_W * H / W),
})
banner:SetAttribute("Kind", PREVIEW_KIND or "")
banner:SetAttribute("ItemId", "")

-- Corps sombre (fond noir bleuté, contour noir), sous le ruban
local body = frameIn(px(0, 18, 320, 120), "Body", banner, hex("#0B1226"), 1, 0.055)
if STYLED then
	gradient(body, "#142040", "#070C1A")
	stroke(body, 0.03, Color3.new(0, 0, 0), Enum.ApplyStrokeMode.Border)
end

-- Un jeu de décors par Kind (le code montre celui du Kind, cache les autres)
for kind, s in STYLES do
	local style = make("Frame", `Style{kind}`, banner, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = PREVIEW_KIND == kind, ZIndex = 2 })
	local lip = frameIn(px(-6, 4, 332, 34), "RibbonLip", style, hex(s.lip), 2, 0.055)
	if STYLED then
		stroke(lip, 0.03, Color3.new(0, 0, 0), Enum.ApplyStrokeMode.Border)
	end
	local face = frameIn(px(-6, 0, 332, 34), "RibbonFace", style, hex(s.top), 3, 0.055)
	face.ClipsDescendants = true
	if STYLED then
		gradient(face, s.top, s.bottom)
		-- rayures diagonales : des Frames inclinés (Rotation), clippés par le ruban ; une tous les 36 px
		for i = 0, 9 do
			local stripe = make("Frame", `Stripe_{i + 1}`, face, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale((i * 36 + 4) / 332, 0.5),
				Size = UDim2.fromScale(16 / 332, 2.4),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 0.64,
				BorderSizePixel = 0,
				Rotation = 20, -- le haut penche vers la droite, comme la maquette
				ZIndex = 3,
			})
			stripe.Name = `Stripe_{i + 1}`
		end
		local gloss = frameIn(px(-4, 2, 328, 8), "RibbonGloss", style, Color3.new(1, 1, 1), 4, 0.1)
		gloss.BackgroundTransparency = 0.78
	end
end

label("Title", banner, "", 0, 1, 276, 32, 6, Enum.TextXAlignment.Center, nil, nil, { title = true }).Text = if PREVIEW_KIND then TITLES[PREVIEW_KIND] else ""
local sample = PREVIEW_KIND and SAMPLE[PREVIEW_KIND]

-- Tuile d'icône (fond bleu nuit, bord clair, petits points) > Icon
local tile = frameIn(px(10, 46, 60, 60), "IconTile", banner, hex("#2B4C9B"), 3, 0.08)
if STYLED then
	gradient(tile, "#2B4C9B", "#142457")
	stroke(tile, 0.04, Color3.new(0, 0, 0), Enum.ApplyStrokeMode.Border)
	local edge = make("Frame", "TileEdge", tile, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 4 })
	make("UICorner", "UICorner", edge, { CornerRadius = UDim.new(0.08, 0) })
	stroke(edge, 0.037, hex("#A5D9FF"), Enum.ApplyStrokeMode.Border)
end
local icon = make("ImageLabel", "Icon", tile, {
	Size = UDim2.fromScale(0.86, 0.86),
	Position = UDim2.fromScale(0.07, 0.07),
	BackgroundTransparency = 1,
	ScaleType = Enum.ScaleType.Fit,
	Image = "",
	ZIndex = 7,
})
if sample then
	local image = icons(sample.icon) or (sample.fallbackIcon and icons(sample.fallbackIcon))
	if image then
		icon.Image = image
	else
		warn(`[UI-018 v3] Decal {sample.icon} introuvable dans Assets/Icons : Icon laissé vide.`)
	end
end

local subtitle = label("Subtitle", banner, sample and sample.sub or "", 80, 43, 228, 15, 7, Enum.TextXAlignment.Left, nil, nil, { noStroke = true })
if STYLED then
	subtitle.TextColor3 = hex("#AEB6CC")
end
label("ItemName", banner, sample and sample.name or "", 80, 56, 228, 28, 7, Enum.TextXAlignment.Left, "#FFF27A", "#FFC21A")
local priceIcon = make("ImageLabel", "PriceIcon", banner, merge(px(80, 88, 24, 24), {
	BackgroundTransparency = 1,
	ScaleType = Enum.ScaleType.Fit,
	Image = icons("UI_Icon_Reward_Cash") or "rbxassetid://122984746669099", -- les billets validés (liasse plate, motif « $ »)
	Visible = not (PREVIEW_KIND == "Zone"),
	ZIndex = 7,
}))
label("Price", banner, sample and sample.price or "", 108, 86, 82, 28, 7, Enum.TextXAlignment.Left, "#C8FF5A", "#48FF14").Visible = not (PREVIEW_KIND == "Zone")

-- BuyButton et GoButton au même endroit, un seul visible (GoButton pour Kind = Zone)
local buy = greenButton("BuyButton", "BUY", 192, 86, 118, 44, banner)
local go = greenButton("GoButton", "GO", 192, 86, 118, 44, banner)
buy.Visible = PREVIEW_KIND ~= "Zone"
go.Visible = PREVIEW_KIND == "Zone"

-- CloseButton : en grise, un TextButton « X » ; habillé, la croix des récompenses ----------------------------------------
local close
if STYLED then
	close = closeSrc:Clone()
	close.Name = "CloseButton"
	close.AnchorPoint = Vector2.new(0, 0)
	close.Position = UDim2.fromScale(282 / W, -12 / H)
	close.Size = UDim2.fromScale(46 / W, 46 / H)
	local limit = close:FindFirstChildOfClass("UISizeConstraint") or Instance.new("UISizeConstraint")
	limit.MinSize = Vector2.new(46, 46)
	limit.Parent = close
	for _, d in close:GetDescendants() do
		if d:IsA("GuiObject") then
			d.ZIndex = d.ZIndex + (8 - closeSrc.ZIndex)
		end
	end
	close.ZIndex = 8
	close.Visible = true
	close.Parent = banner
else
	close = make("TextButton", "CloseButton", banner, merge(px(282, -12, 46, 46), {
		Text = "X",
		BackgroundColor3 = Color3.fromRGB(160, 160, 160),
		ZIndex = 8,
	}))
end

-- Barre de temps : le code vide Fill (Size X de 1 à 0) en 6 s ; fine, coins droits, orange (demande de Clément)
local bar = frameIn(px(10, 132, 300, 5), "TimerBar", banner, hex("#0A0F1E"), 6, 0)
bar.ClipsDescendants = true
local fill = make("Frame", "Fill", bar, {
	Size = UDim2.fromScale(if PREVIEW_KIND then 0.62 else 1, 1),
	BackgroundColor3 = if STYLED then hex("#FFB020") else Color3.fromRGB(200, 200, 200),
	BackgroundTransparency = if STYLED then 0 else 0.3,
	BorderSizePixel = 0,
	ZIndex = 7,
})
if STYLED then
	gradient(fill, "#FFC21A", "#FF8A1E")
	make("UIStroke", "UIStroke", bar, { Color = Color3.new(0, 0, 0), Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Miter })
end

-- 2. Vitesse sur le tapis (un seul élément : remplace BB_TreadmillGoal) -------------------------------------------------
local goalGui = make("ScreenGui", SCREEN_GOAL, StarterGui, {
	ResetOnSpawn = false,
	IgnoreGuiInset = false,
	ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 19, -- sous le bandeau : un bandeau affiché cache le Panel (règle de la liaison)
})
local panel = make("Frame", "Panel", goalGui, {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 4),
	Size = UDim2.fromScale(GOAL_W_FRACTION, 0),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Visible = PREVIEW_GOAL,
})
make("UIAspectRatioConstraint", "UIAspectRatioConstraint", panel, { AspectRatio = GW / GH, AspectType = Enum.AspectType.FitWithinMaxSize, DominantAxis = Enum.DominantAxis.Width })
make("UISizeConstraint", "UISizeConstraint", panel, { MinSize = Vector2.new(GMIN_W, GH), MaxSize = Vector2.new(GMAX_W, GMAX_W * GH / GW) })

local row = make("Frame", "SpeedRow", panel, merge(gpx(20, 0, 240, 36), { BackgroundTransparency = 1, ZIndex = 5 }))
make("ImageLabel", "SpeedIcon", row, merge(pxIn(240, 36, 0, 1, 34, 34), {
	BackgroundTransparency = 1,
	ScaleType = Enum.ScaleType.Fit,
	Image = icons("UI_Icon_Speed") or "",
	ZIndex = 6,
}))
labelIn(pxIn(240, 36, 40, 0, 96, 36), "SpeedLabel", row, "Speed :", 6, Enum.TextXAlignment.Right)
labelIn(pxIn(240, 36, 142, 0, 98, 36), "SpeedValue", row, PREVIEW_GOAL and "9.4K" or "", 6, Enum.TextXAlignment.Left, "#E6FF6A", "#52E41A")
labelIn(gpx(0, 38, 280, 20), "NextLabel", panel, PREVIEW_GOAL and "NEXT : PIRATE PORT" or "", 6, Enum.TextXAlignment.Center)
labelIn(gpx(0, 60, 280, 22), "Hint", panel, "", 6, Enum.TextXAlignment.Center).Visible = false

-- Barre : recette UI-022 (coins droits, piste bleu nuit #10152E, bord #05070F fin, lime en dégradé + reflet, texte centré)
local gbar = make("Frame", "Bar", panel, merge(gpx(0, 60, 280, 22), {
	BackgroundColor3 = if STYLED then hex("#10152E") else Color3.fromRGB(160, 160, 160),
	BackgroundTransparency = if STYLED then 0.06 else 0.3,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 5,
}))
local gfill = make("Frame", "Fill", gbar, {
	Size = UDim2.fromScale(if PREVIEW_GOAL then 9.4 / 15 else 0, 1),
	BackgroundColor3 = if STYLED then Color3.new(1, 1, 1) else Color3.fromRGB(200, 200, 200),
	BackgroundTransparency = if STYLED then 0 else 0.3,
	BorderSizePixel = 0,
	ZIndex = 6,
})
if STYLED then
	make("UIStroke", "UIStroke", gbar, { Color = hex("#05070F"), Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Miter })
	make("UIGradient", "UIGradient", gfill, {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, hex("#C6FF4F")),
			ColorSequenceKeypoint.new(0.5, hex("#7DE81A")),
			ColorSequenceKeypoint.new(1, hex("#55C410")),
		}),
		Rotation = 90,
	})
	local gloss = make("Frame", "FillGloss", gfill, {
		Size = UDim2.fromScale(1, 0.42),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.78,
		BorderSizePixel = 0,
		ZIndex = 7,
	})
	gloss.Name = "FillGloss"
end
local barLabel = labelIn(UDim2.fromScale(0, 0), "BarLabel", gbar, PREVIEW_GOAL and "9.4K / 15K" or "", 8, Enum.TextXAlignment.Center)
barLabel.AnchorPoint = Vector2.new(0.5, 0.5)
barLabel.Position = UDim2.fromScale(0.5, 0.5)
barLabel.Size = UDim2.fromScale(0.94, 0.78)

print(`[UI-018 v3] {SCREEN_BANNER} et {SCREEN_GOAL} créés (phase {if STYLED then "habillée" else "grise"}, aperçu bandeau {tostring(PREVIEW_KIND)}, aperçu vitesse {tostring(PREVIEW_GOAL)}). Sauvegarde : MapBackups/{os.date("!%Y-%m-%d")}_UI_NextPurchase_avant et _UI_TreadmillGoal_avant (si l'écran existait).`)
