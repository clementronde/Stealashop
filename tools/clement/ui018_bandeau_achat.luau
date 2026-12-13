--!nocheck
-- ui018_bandeau_achat.luau (UI-018, demande de Clément du 12/12 : « un bandeau qui dit qu'on peut acheter le prochain trail,
-- la prochaine arme ou la prochaine zone, avec un bouton BUY qui ouvre la boutique sur le bon objet »).
-- À lancer en Edit par l'exécutant Studio, dans le LAB (ou le DEV), jamais le TEST. NON LANCÉ à l'écriture de ce fichier.
-- Maquette : Figma « Steal a Shop — UI », page Actuel, section « UI-018 (13/12) » (v1) et section « UI-018 v2 (passe 2, 13/12) »
-- (v2 : croix 46 px, BUY 155 × 48 px, nom au-dessus du prix et de BUY, carte toujours 300 × 112). Ce script applique la V2.
-- Pendant l'entrée (0,25 s), le CODE ignore le toucher sur BuyButton et CloseButton (règle V2, rien à dessiner). Benchmark : _Vault/UI/Benchmarks/UI-018_bandeau_prochain_achat.md.
--
-- Construit StarterGui/UI_NextPurchase (nouvel écran, rien d'autre n'est touché ; UI_HUD et UI_Rewards sont seulement LUS pour
-- cloner leurs boutons). Noms du contrat proposé (à confirmer par Ironix dans la liaison) :
--   UI_NextPurchase (ScreenGui, ScreenInsets = TopbarSafeInsets, ResetOnSpawn = false)
--     Banner (Frame, invisible au départ ; le code pose les attributs Kind = Trail | Weapon | Zone et ItemId)
--       StyleTrail, StyleWeapon, StyleZone (Frame, invisibles : ruban en relief, tuile d'icône ; le code montre celui du Kind)
--       Title (TextLabel)       « NEW TRAIL! » / « NEW WEAPON! » / « NEXT ZONE! »
--       Icon (ImageLabel)       l'image de l'article (le code écrit Image)
--       ItemName (TextLabel)    nom de l'article, depuis Config (DisplayName)
--       Price (TextLabel)       prix, depuis Config (jamais écrit ici)
--       BuyButton (TextButton)  « BUY » : ouvre la boutique sur l'article ; Label et LabelShadow portent le texte
--       CloseButton (TextButton) la croix des récompenses (V2 : 46 px au moins)
--       TimerBar (Frame) > Fill (Frame, Size X de 1 à 0 en 6 s, par le code)
--   Pas de Caption ni de Benefit ni de Detail : Clément ne veut aucun texte en plus (nom, prix, BUY).
--
-- Deux phases (comme ui013_cadeau_groupe) :
--   STYLED = false : version GRISE, bons noms, aucun style (boutons simples).
--   STYLED = true  : habillage, sans changer un nom. BuyButton = clone de UI_HUD.LeftRail.RobuxShopButton (le vert Shop, sans
--                    soleil ni icône), CloseButton = clone de UI_Rewards.Root.Window.CloseButton. Jamais un bouton inventé.
-- Polices : Montserrat Heavy (Enum.Font.GothamBlack) partout, contour noir UIStroke ScaledSize 0,09, jointure ROUND (sans
-- pointes). Coins presque droits (0,055). Pas de fond blanc. Tout en Scale ; Banner a UIAspectRatioConstraint 300/112 et
-- UISizeConstraint (300 × 112 au moins pour que BUY fasse 48 px ; 461 × 172 au plus).
--
-- Constantes :
--   DRY_RUN = true : rien n'est écrit ; le script dit ce qu'il ferait et imprime les mesures aux 6 tailles.
--   PREVIEW_KIND = nil | "Trail" | "Weapon" | "Zone" : pour une capture, montre le bandeau avec un exemple de la maquette
--     (Snow, Machete, Pirate Port : ce sont des textes de maquette, le code écrit les vrais depuis Config).
-- Rejouable : un ancien UI_NextPurchase est copié dans ServerStorage/MapBackups/<date>_UI_NextPurchase_avant puis remplacé.
-- Aucun script laissé dans l'UI.

local DRY_RUN = true
local STYLED = false
local PREVIEW_KIND = nil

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
local SCREEN = "UI_NextPurchase"

-- Maquette : le bandeau est dessiné à 300 × 112 ; tout est posé en fractions de cette taille ----------------------------
local W, H = 300, 112
local MIN_W, MAX_W = 300, 461 -- 461 = 0,24 de 1920 (Snipe 22,7 %, Throw a Seed 24,9 %)
local SCREEN_W_FRACTION = 0.355 -- 300 px sur un téléphone de 844 px
local TOPBAR_INSET = 36 -- barre Roblox ; la maquette garde 58 px + 4 comme le HUD, ScreenInsets le règle en vrai
local SIZES = { { 844, 332 }, { 667, 317 }, { 1024, 710 }, { 1366, 710 }, { 1920, 1022 }, { 844, 390 } }

local worst = math.huge
local worstBuy = math.huge
for _, size in SIZES do
	local sw, sh = size[1], size[2]
	local bw = math.clamp(SCREEN_W_FRACTION * sw, MIN_W, MAX_W)
	local k = bw / W
	local bh = H * k
	local small = math.min(15 * k, 17 * k, 16 * k, 14.7 * k) -- Title, ItemName, Price, BUY
	worst = math.min(worst, small)
	local buyH = 48 * k
	worstBuy = math.min(worstBuy, buyH)
	print(
		`[UI-018] {sw}×{sh} : bandeau {math.floor(bw)}×{math.floor(bh)} px ({string.format("%.0f", 100 * bh / sh)} % de la hauteur), BUY {math.floor(155 * k)}×{math.floor(buyH)} px, `
			.. `croix {math.floor(math.max(46 * k, 46))} px, plus petit texte {string.format("%.1f", small)} px ; haut du bandeau à {TOPBAR_INSET + 4} px, bas à {math.floor(TOPBAR_INSET + 4 + bh)} px`
	)
end
assert(worst >= 11, `ui018_bandeau_achat : texte le plus petit {worst} px, il en faut 11 au moins.`)
assert(worstBuy >= 48, `ui018_bandeau_achat : BUY de {worstBuy} px, il en faut 48 au moins.`)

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
local old = StarterGui:FindFirstChild(SCREEN)
print(
	`[UI-018] {if DRY_RUN then "DRY_RUN, rien n'est écrit" else "écriture"} ; phase {if STYLED then "habillée" else "grise"} ; {SCREEN} {if old then "existe (copie en sauvegarde puis recréé)" else "à créer"} ; plus petit texte {string.format("%.1f", worst)} px (≥ 11), BUY {math.floor(worstBuy)} px (≥ 48), croix 46 px au moins.`
)
if DRY_RUN then
	return
end

-- Sauvegarde ----------------------------------------------------------------------------------------------------------
local backups = ServerStorage:FindFirstChild("MapBackups") or Instance.new("Folder")
backups.Name = "MapBackups"
backups.Parent = ServerStorage
if old then
	local backupName = `{os.date("!%Y-%m-%d")}_UI_NextPurchase_avant`
	local previous = backups:FindFirstChild(backupName)
	if previous then
		previous:Destroy()
	end
	local copy = old:Clone()
	copy.Name = backupName
	copy.Parent = backups
	old:Destroy()
end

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

-- Position et taille en Scale, d'après la maquette 300 × 112 (px).
local function px(x, y, w, h)
	return { Position = UDim2.fromScale(x / W, y / H), Size = UDim2.fromScale(w / W, h / H) }
end

local function merge(a, b)
	for key, value in b do
		a[key] = value
	end
	return a
end

local function frame(name, parent, x, y, w, h, color, z, round)
	local f = make("Frame", name, parent, merge(px(x, y, w, h), {
		BackgroundColor3 = if STYLED then color else Color3.fromRGB(160, 160, 160),
		BackgroundTransparency = if STYLED then 0 else 0.3,
		BorderSizePixel = 0,
		ZIndex = z,
	}))
	if STYLED and round then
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

local function label(name, parent, str, x, y, w, h, z, align, top, bottom)
	local t = make("TextLabel", name, parent, merge(px(x, y, w, h), {
		BackgroundTransparency = 1,
		Text = str,
		TextColor3 = Color3.new(1, 1, 1),
		TextScaled = true,
		TextWrapped = true,
		TextXAlignment = align or Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = z,
	}))
	make("UITextSizeConstraint", "UITextSizeConstraint", t, { MinTextSize = 11, MaxTextSize = 60 })
	if STYLED then
		t.Font = Enum.Font.GothamBlack
		stroke(t, 0.09)
		if top then
			gradient(t, top, bottom)
		end
	end
	return t
end

-- Ruban en relief (Lip : rebord sombre à contour noir ; Face : dégradé ; Gloss : reflet) et tuile d'icône, par Kind.
local STYLES = {
	Trail = { top = "#AADBFF", bottom = "#62B1E8", lip = "#366180", tileTop = "#2B4C9B", tileBottom = "#142457", edge = "#A5D9FF" },
	Weapon = { top = "#FFC15A", bottom = "#FF8A1E", lip = "#B85A0A", tileTop = "#8A4414", tileBottom = "#3E1C08", edge = "#FFC15A" },
	Zone = { top = "#FA8198", bottom = "#F7375C", lip = "#C11748", tileTop = "#9A2350", tileBottom = "#431030", edge = "#F9839A" },
}
local TITLES = { Trail = "NEW TRAIL!", Weapon = "NEW WEAPON!", Zone = "NEXT ZONE!" }
-- Textes d'exemple de la maquette, pour une capture seulement (le code écrit les vrais depuis Config) :
local SAMPLE = {
	Trail = { name = "SNOW", price = "$180K", icon = "ICON_Trail_Neige" },
	Weapon = { name = "MACHETE", price = "$2.7K", icon = "ICON_TOOL_Machete" },
	Zone = { name = "PIRATE PORT", price = "$34K", icon = "UI_Icon_Speed" },
}

-- Écran ---------------------------------------------------------------------------------------------------------------
local gui = make("ScreenGui", SCREEN, StarterGui, {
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

-- Corps sombre (fond noir bleuté, contour noir, ombre dure)
local body = frame("Body", banner, 0, 14, 300, 98, hex("#0B1226"), 1, 0.055)
if STYLED then
	gradient(body, "#142040", "#070C1A")
	stroke(body, 0.03, Color3.new(0, 0, 0), Enum.ApplyStrokeMode.Border)
end

-- Un jeu de décors par Kind (le code montre celui du Kind, cache les deux autres)
for kind, s in STYLES do
	local style = make("Frame", `Style{kind}`, banner, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = PREVIEW_KIND == kind, ZIndex = 2 })
	local lip = frame("RibbonLip", style, -6, 4, 312, 27, hex(s.lip), 2, 0.055)
	if STYLED then
		stroke(lip, 0.03, Color3.new(0, 0, 0), Enum.ApplyStrokeMode.Border)
	end
	local face = frame("RibbonFace", style, -6, 0, 312, 26, hex(s.top), 3, 0.055)
	if STYLED then
		gradient(face, s.top, s.bottom)
	end
	local gloss = frame("RibbonGloss", style, -4, 2, 308, 9, Color3.new(1, 1, 1), 4, 0.1)
	gloss.BackgroundTransparency = if STYLED then 0.72 else 0.3
	local tile = frame("IconTile", style, 10, 39, 54, 54, hex(s.tileTop), 3, 0.08)
	if STYLED then
		gradient(tile, s.tileTop, s.tileBottom)
		stroke(tile, 0.04, Color3.new(0, 0, 0), Enum.ApplyStrokeMode.Border)
		local edge = make("Frame", "TileEdge", tile, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 4 })
		make("UICorner", "UICorner", edge, { CornerRadius = UDim.new(0.08, 0) })
		stroke(edge, 0.037, hex(s.edge), Enum.ApplyStrokeMode.Border) -- 2 px sur 54 px
	end
end

local title = label("Title", banner, if PREVIEW_KIND then TITLES[PREVIEW_KIND] else "", -6, 1, 268, 24, 6, Enum.TextXAlignment.Center)
local sample = PREVIEW_KIND and SAMPLE[PREVIEW_KIND]

local icon = make("ImageLabel", "Icon", banner, merge(px(13, 42, 48, 48), {
	BackgroundTransparency = 1,
	ScaleType = Enum.ScaleType.Fit,
	Image = "",
	ZIndex = 7,
}))
if sample then
	local icons = ReplicatedStorage:FindFirstChild("Assets") and ReplicatedStorage.Assets:FindFirstChild("Icons")
	local decal = icons and icons:FindFirstChild(sample.icon)
	if decal and decal:IsA("Decal") then
		icon.Image = decal.Texture
	else
		warn(`[UI-018] Decal {sample.icon} introuvable dans Assets/Icons : Icon laissé vide.`)
	end
end

label("ItemName", banner, sample and sample.name or "", 70, 30, 186, 21, 7, Enum.TextXAlignment.Left, "#FFF27A", "#FFC21A")
label("Price", banner, sample and sample.price or "", 70, 62, 62, 20, 7, Enum.TextXAlignment.Left, "#C8FF5A", "#48FF14")

-- BuyButton : en grise, un TextButton simple ; habillé, le vert Shop validé (sans soleil ni icône) ---------------------------
local buy
if STYLED then
	buy = greenSrc:Clone()
	buy.Name = "BuyButton"
	for _, d in buy:GetDescendants() do
		if d.Name == "Sunburst" or d.Name == "Sunburst_spin" or d.Name == "Icon" then
			d.Visible = false
		elseif d.Name == "Group 1" and d:IsA("GuiObject") then
			d.Visible = false -- le masque du soleil : pas de soleil sur un bouton d'achat (règle du 26/11)
		elseif (d.Name == "Label" or d.Name == "LabelShadow") and d:IsA("TextLabel") then
			d.Text = "BUY"
			d.Position = UDim2.new(0.5, 0, d.Position.Y.Scale, 0) -- recentré : plus d'icône à gauche
		end
	end
	buy.AnchorPoint = Vector2.new(0, 0)
	buy.Position = UDim2.fromScale(134 / W, 54 / H)
	buy.Size = UDim2.fromScale(155 / W, 48 / H)
	buy.Visible = true
	buy.Parent = banner
else
	buy = make("TextButton", "BuyButton", banner, merge(px(134, 54, 155, 48), {
		Text = "BUY",
		BackgroundColor3 = Color3.fromRGB(160, 160, 160),
		ZIndex = 7,
	}))
end

-- CloseButton : en grise, un TextButton « X » ; habillé, la croix des récompenses ----------------------------------------
local close
if STYLED then
	close = closeSrc:Clone()
	close.Name = "CloseButton"
	close.AnchorPoint = Vector2.new(0, 0)
	close.Position = UDim2.fromScale(260 / W, -14 / H)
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
	close = make("TextButton", "CloseButton", banner, merge(px(260, -14, 46, 46), {
		Text = "X",
		BackgroundColor3 = Color3.fromRGB(160, 160, 160),
		ZIndex = 8,
	}))
end

-- Barre de temps : le code vide Fill (Size X de 1 à 0) en 6 s
local bar = frame("TimerBar", banner, 12, 104, 276, 6, hex("#0A0F1E"), 6, 0.3)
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
	make("UICorner", "UICorner", fill, { CornerRadius = UDim.new(0.3, 0) })
	stroke(bar, 0.33, Color3.new(0, 0, 0), Enum.ApplyStrokeMode.Border) -- 2 px sur 6 px de haut
end

print(`[UI-018] {SCREEN} créé (phase {if STYLED then "habillée" else "grise"}, aperçu {tostring(PREVIEW_KIND)}). Sauvegarde : MapBackups/{os.date("!%Y-%m-%d")}_UI_NextPurchase_avant (si l'écran existait).`)
