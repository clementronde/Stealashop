--!nocheck
-- ui025_chances.luau (UI-025, 13/12 ; réponse à L-583 et L-658). À lancer en Edit par l'exécutant Studio, dans le LAB (ou le DEV),
-- jamais le TEST. NON LANCÉ à l'écriture de ce fichier (aucun accès à Studio).
-- Maquette : Figma « Steal a Shop — UI », page Actuel, section « UI-025 (13/12) ».
--
-- Construit :
-- 1. StarterGui/UI_ChanceDetails : l'écran « Real chances (%) ». Noms du contrat (L-658, Contract/UI.luau) :
--   UI_ChanceDetails (ScreenGui, Enabled = false, ScreenInsets = TopbarSafeInsets, DisplayOrder 30)
--     Root (Frame, rapport 792/346)
--       décor : Body, RibbonLip, RibbonFace, RibbonGloss (ruban bleu Index qui dépasse du cadre)
--       Title (TextLabel, Luckiest Guy)     « REAL CHANCES (%) · <offre> » (écrit par le code)
--       Close (TextButton)                  la croix rouge des récompenses (clone), jamais une autre
--       BoxTabs (ScrollingFrame, onglets à gauche) > Template (TextButton = clone du bouton bleu Index) > BoxName (TextLabel),
--                                           SelectedRing (Frame invisible : le code le montre sur l'onglet Selected)
--       ZoneBar (Frame) > PrevButton, NextButton (boutons bleus Index « ‹ » « › »), ZoneName (TextLabel)
--       Note (TextLabel)                    file de la Server Luck (« takes over next ») ; vide pour ×3 Luck
--       Shelf (ScrollingFrame)              seulement Server Luck : Heading, NowTitle, AfterTitle, WhenActiveTitle (cachés ou non,
--                                           écrits par le code) + Template (Frame) > BoxName, Now, After, WhenActive
--       Rarities (ScrollingFrame)           Heading (nom de la caisse), NowTitle, AfterTitle, WhenActiveTitle + Template (Frame) >
--                                           RarityName, Now, After, WhenActive
--       Items (ScrollingFrame)              Heading, NowTitle, AfterTitle, WhenActiveTitle + Template (Frame) > ItemName, Now, After,
--                                           WhenActive
--     WhenActive est caché par défaut (3e colonne : « When your ×2 is active ») ; le code le montre quand il faut.
--     Root.Columns n'est PAS construit : les titres de colonnes sont dans chaque bloc (NowTitle, AfterTitle, WhenActiveTitle).
--     Rarities porte l'attribut PositionNoShelf (UDim2) : la position à prendre quand Shelf est caché (×3 Luck, caisse exclusive).
--
-- 2. ChancesButton (« ODDS ») sur les cartes au hasard de UI_RobuxShop_v2 :
--   - BoostsSection.Grid.Template.ChancesButton (caché ; le code le montre sur les cartes Server Luck ×2/×4/×8 et ×3 Luck) et la
--     même chose sur les cartes d'aperçu de BoostsSection dont un texte dit « LUCK » (visible) ;
--   - Crate.ChancesButton (la carte de la caisse exclusive), s'il existe un Crate dans la boutique.
--   ChancesButton = copie telle quelle du bouton bleu Index du HUD (UI_HUD.LeftRail.IndexButton) : on change le texte (« ODDS »)
--   et on retire l'icône et la pastille. Position en haut à droite de la carte, au-dessus du prix ; UISizeConstraint de 44 px de haut.
--   La carte (prix, titre, effet) ne bouge pas.
--
-- Deux phases (comme ui018_bandeau_achat) : STYLED = false : version GRISE (bons noms, aucun style) ; STYLED = true : habillage sans
-- changer un nom. Polices : titres Luckiest Guy ; tout le reste Montserrat Black (Enum.Font.GothamBlack) ; UIStroke ScaledSize 0,09,
-- jointure ROUND. TextScaled posé AVANT TextWrapped. Aucun script dans l'UI. Aucune valeur écrite ici : les lignes d'exemple
-- viennent de la maquette (L-583) ; le code écrit les vrais pourcentages (Shared/ChanceDetails).
--
-- Constantes : DRY_RUN = true : rien n'est écrit, le script imprime les mesures aux 6 tailles.
--   PREVIEW = nil | "x3Luck" | "ServerLuck" : montre l'écran avec les lignes d'exemple de la maquette (pour une capture).
-- Rejouable : l'ancien UI_ChanceDetails est copié dans ServerStorage/MapBackups/<date>_UI_ChanceDetails_avant ; les ChancesButton
-- sont recréés (copie de la grille avant dans <date>_UI_ChancesButton_avant).

local DRY_RUN = true
local STYLED = false
local PREVIEW = nil

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")

assert(RunService:IsEdit(), "ui025_chances : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`ui025_chances : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

local hex = Color3.fromHex
local SCREEN = "UI_ChanceDetails"
local RW, RH = 792, 346 -- Root dessiné à 792 × 346 ; tout est posé en fractions de ces tailles
local ROOT_W_FRACTION = 0.94
local ROOT_MAX_W = 1030
local TOPBAR = 36
local MIN_BUTTON = 44
local SIZES = { { 844, 332 }, { 667, 317 }, { 1024, 710 }, { 1366, 710 }, { 1920, 1022 }, { 844, 390 } }

-- Mesures : Root est borné par la largeur (0,94) et par la hauteur (écran moins la barre Roblox, 4 % de marge) ------------
local worstK = math.huge
for _, size in SIZES do
	local sw, sh = size[1], size[2]
	local rootW = math.min(ROOT_W_FRACTION * sw, ROOT_MAX_W, (sh - TOPBAR) * 0.96 * RW / RH)
	local k = rootW / RW
	worstK = math.min(worstK, k)
	print(
		`[UI-025] {sw}×{sh} : Root {math.floor(rootW)}×{math.floor(rootW * RH / RW)} px (k {string.format("%.2f", k)}), `
			.. `haut à {TOPBAR + 2} px, bas à {math.floor(TOPBAR + 2 + rootW * RH / RW)} px ; `
			.. `Close/onglets/flèches/ODDS : 44 px au moins (UISizeConstraint), plus petit texte : 11 px (UITextSizeConstraint), `
			.. `titre {math.floor(24 * k)} px`
	)
end
assert(worstK >= 0.7, `ui025_chances : échelle trop petite ({worstK}), les blocs ne tiennent plus.`)

local hud = StarterGui:FindFirstChild("UI_HUD")
local indexSrc = hud and hud:FindFirstChild("LeftRail") and hud.LeftRail:FindFirstChild("IndexButton")
local rewards = StarterGui:FindFirstChild("UI_Rewards")
local rewardsWindow = rewards and rewards:FindFirstChild("Window", true)
local closeSrc = rewardsWindow and rewardsWindow:FindFirstChild("CloseButton")
local shop = StarterGui:FindFirstChild("UI_RobuxShop_v2")
if STYLED then
	assert(indexSrc, "ui025_chances : UI_HUD.LeftRail.IndexButton (le bleu Index à cloner) introuvable.")
	assert(closeSrc, "ui025_chances : UI_Rewards...CloseButton (la croix à cloner) introuvable.")
end
local old = StarterGui:FindFirstChild(SCREEN)
print(
	`[UI-025] {if DRY_RUN then "DRY_RUN, rien n'est écrit" else "écriture"} ; phase {if STYLED then "habillée" else "grise"} ; `
		.. `{SCREEN} {if old then "existe (copie en sauvegarde puis recréé)" else "à créer"} ; `
		.. `UI_RobuxShop_v2 {if shop then "trouvée (ChancesButton posé sur BoostsSection et Crate)" else "ABSENTE (ChancesButton non posé)"}.`
)
if DRY_RUN then
	return
end

-- Sauvegarde ----------------------------------------------------------------------------------------------------------
local backups = ServerStorage:FindFirstChild("MapBackups") or Instance.new("Folder")
backups.Name = "MapBackups"
backups.Parent = ServerStorage
local function backup(inst, suffix)
	if not inst then
		return
	end
	local name = `{os.date("!%Y-%m-%d")}_{suffix}_avant`
	local previous = backups:FindFirstChild(name)
	if previous then
		previous:Destroy()
	end
	local copy = inst:Clone()
	copy.Name = name
	copy.Parent = backups
end
backup(old, "UI_ChanceDetails")
if old then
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

local function pos(bw, bh, x, y, w, h)
	return { Position = UDim2.fromScale(x / bw, y / bh), Size = UDim2.fromScale(w / bw, h / bh) }
end
local function rpx(x, y, w, h)
	return pos(RW, RH, x, y, w, h)
end

local function stroke(parent, thickness, color)
	make("UIStroke", "UIStroke", parent, {
		Color = color or Color3.new(0, 0, 0),
		Thickness = thickness,
		StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
		LineJoinMode = Enum.LineJoinMode.Round,
	})
end

local function box(name, parent, p, color, z, round)
	local f = make("Frame", name, parent, {
		Position = p.Position,
		Size = p.Size,
		BackgroundColor3 = if STYLED then color else Color3.fromRGB(160, 160, 160),
		BackgroundTransparency = if STYLED then 0 else 0.3,
		BorderSizePixel = 0,
		ZIndex = z,
	})
	if STYLED and round then
		make("UICorner", "UICorner", f, { CornerRadius = UDim.new(round, 0) })
	end
	return f
end

-- Texte : TextScaled AVANT TextWrapped ; 11 px au moins ; Montserrat Black (titre : Luckiest Guy).
local function label(name, parent, str, p, z, align, opts)
	opts = opts or {}
	local t = make("TextLabel", name, parent, {
		Position = p.Position,
		Size = p.Size,
		BackgroundTransparency = 1,
		Text = str,
		TextColor3 = opts.color or Color3.new(1, 1, 1),
		TextXAlignment = align or Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = z,
	})
	t.TextScaled = true
	t.TextWrapped = true
	make("UITextSizeConstraint", "UITextSizeConstraint", t, { MinTextSize = 11, MaxTextSize = opts.max or 18 })
	if STYLED then
		if opts.title then
			t.FontFace = Font.fromEnum(Enum.Font.LuckiestGuy)
		else
			t.Font = Enum.Font.GothamBlack
		end
		if not opts.noStroke then
			stroke(t, 0.09)
		end
	end
	return t
end

-- Bouton bleu Index cloné tel quel : texte, sans icône ni pastille ; 44 px de haut au moins ------------------------------
local function indexButton(name, text, parent, p)
	if not STYLED then
		return make("TextButton", name, parent, {
			Position = p.Position,
			Size = p.Size,
			Text = text,
			BackgroundColor3 = Color3.fromRGB(160, 160, 160),
			ZIndex = 5,
		})
	end
	local b = indexSrc:Clone()
	b.Name = name
	local ratio = b:FindFirstChildOfClass("UIAspectRatioConstraint")
	if ratio then
		ratio:Destroy()
	end
	for _, d in b:GetDescendants() do
		if d.Name == "IndexAlert" or d.Name == "Sunburst" or d.Name == "Sunburst_spin" or d.Name == "Icon" then
			d.Visible = false
		elseif d.Name == "Group 1" and d:IsA("GuiObject") then
			d.Visible = false
		elseif (d.Name == "Label" or d.Name == "LabelShadow") and d:IsA("TextLabel") then
			d.Text = text
			d.Position = UDim2.new(0.5, 0, d.Position.Y.Scale, 0)
		end
	end
	b.AnchorPoint = Vector2.new(0, 0)
	b.Position = p.Position
	b.Size = p.Size
	b.Visible = true
	b.ZIndex = 5
	make("UISizeConstraint", "UISizeConstraint", b, { MinSize = Vector2.new(MIN_BUTTON, MIN_BUTTON) })
	b.Parent = parent
	return b
end

-- Lignes : ScrollingFrame vertical, rangées entières (hauteur en pixels), Template invisible cloné par le code -------------
local function list(name, parent, p, rowH, cols)
	local s = make("ScrollingFrame", name, parent, {
		Position = p.Position,
		Size = p.Size,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = hex("#55C410"),
		VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
		ClipsDescendants = true,
		Visible = PREVIEW ~= nil,
	})
	make("UIListLayout", "UIListLayout", s, {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 2),
	})
	-- Heading (contrat : Root.<bloc>.Heading) : 1re ligne, nom de la caisse ; les titres de colonnes sont ses enfants statiques
	local head = label("Heading", s, "", { Position = UDim2.new(), Size = UDim2.new(1, 0, 0, 18) }, 3, Enum.TextXAlignment.Left,
		{ color = hex("#AEB6CC"), noStroke = true, max = 14 })
	head.LayoutOrder = 0
	label("NowTitle", head, "NOW", { Position = UDim2.fromScale(0.44, 0), Size = UDim2.fromScale(0.24, 1) }, 3, Enum.TextXAlignment.Right,
		{ color = hex("#AEB6CC"), noStroke = true, max = 14 })
	label("AfterTitle", head, "AFTER", { Position = UDim2.fromScale(0.70, 0), Size = UDim2.fromScale(0.30, 1) }, 3, Enum.TextXAlignment.Right,
		{ color = hex("#AEB6CC"), noStroke = true, max = 14 })
	local wa = label("WhenActiveTitle", head, "WHEN ACTIVE", { Position = UDim2.fromScale(0.70, 0), Size = UDim2.fromScale(0.30, 1) }, 3,
		Enum.TextXAlignment.Right, { color = hex("#AEB6CC"), noStroke = true, max = 14 })
	wa.Visible = false
	-- Template : une ligne
	local t = make("Frame", "Template", s, {
		Size = UDim2.new(1, 0, 0, rowH),
		BackgroundColor3 = if STYLED then hex("#131B38") else Color3.fromRGB(160, 160, 160),
		BackgroundTransparency = if STYLED then 0 else 0.3,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		Visible = false,
	})
	return s, t
end

local function nameCell(t, childName, rowH, colorHex)
	local l = label(childName, t, "", { Position = UDim2.fromScale(0.015, 0.1), Size = UDim2.fromScale(0.40, 0.8) }, 3, Enum.TextXAlignment.Left,
		{ max = 16 })
	if colorHex and STYLED then
		l.BackgroundTransparency = 0
		l.BackgroundColor3 = hex(colorHex) -- le code recolore selon la rareté (Config/Rarities)
		l.TextXAlignment = Enum.TextXAlignment.Center
	end
	return l
end
local function numberCells(t)
	local now = label("Now", t, "", { Position = UDim2.fromScale(0.44, 0), Size = UDim2.fromScale(0.24, 1) }, 3, Enum.TextXAlignment.Right, { max = 16 })
	local after = label("After", t, "", { Position = UDim2.fromScale(0.70, 0), Size = UDim2.fromScale(0.28, 1) }, 3, Enum.TextXAlignment.Right,
		{ max = 17, color = hex("#C8FF5A") })
	local wa = label("WhenActive", t, "", { Position = UDim2.fromScale(0.70, 0), Size = UDim2.fromScale(0.28, 1) }, 3, Enum.TextXAlignment.Right,
		{ max = 17, color = hex("#C8FF5A") })
	wa.Visible = false
	return now, after, wa
end

-- 1. UI_ChanceDetails ---------------------------------------------------------------------------------------------------
local gui = make("ScreenGui", SCREEN, StarterGui, {
	ResetOnSpawn = false,
	Enabled = PREVIEW ~= nil,
	ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 30,
})
local root = make("Frame", "Root", gui, {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(ROOT_W_FRACTION, 0),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
})
make("UIAspectRatioConstraint", "UIAspectRatioConstraint", root, {
	AspectRatio = RW / RH,
	AspectType = Enum.AspectType.FitWithinMaxSize,
	DominantAxis = Enum.DominantAxis.Width,
})
make("UISizeConstraint", "UISizeConstraint", root, { MaxSize = Vector2.new(ROOT_MAX_W, ROOT_MAX_W * RH / RW) })

-- Décor : corps sombre sous un ruban bleu Index qui dépasse (relief)
local body = box("Body", root, rpx(6, 22, 780, 324), hex("#0B1226"), 1, 0.01)
local lip = box("RibbonLip", root, rpx(0, 4, 792, 38), hex("#366180"), 2, 0.02)
local face = box("RibbonFace", root, rpx(0, 0, 792, 38), hex("#AADBFF"), 3, 0.02)
local gloss = box("RibbonGloss", root, rpx(2, 2, 788, 9), Color3.new(1, 1, 1), 4, 0.3)
if STYLED then
	body.BackgroundColor3 = Color3.new(1, 1, 1)
	make("UIGradient", "UIGradient", body, { Color = ColorSequence.new(hex("#0F1730"), hex("#060A16")), Rotation = 90 })
	make("UIGradient", "UIGradient", face, { Color = ColorSequence.new(hex("#AADBFF"), hex("#62B1E8")), Rotation = 90 })
	gloss.BackgroundTransparency = 0.72
	for _, f in { body, lip } do
		make("UIStroke", "UIStroke", f, { Color = Color3.new(0, 0, 0), Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Miter })
	end
end
label("Title", root, "", rpx(0, 2, 730, 34), 6, Enum.TextXAlignment.Center, { title = true, max = 32 })

-- La croix rouge des récompenses (une seule croix), 44 px au moins
local close
if STYLED then
	close = closeSrc:Clone()
	close.Name = "Close"
	close.AnchorPoint = Vector2.new(0, 0)
	local p = rpx(738, -6, 46, 46)
	close.Position, close.Size = p.Position, p.Size
	close.Visible = true
	close.ZIndex = 8
	make("UISizeConstraint", "UISizeConstraint", close, { MinSize = Vector2.new(MIN_BUTTON, MIN_BUTTON) })
	close.Parent = root
else
	close = make("TextButton", "Close", root, { Position = rpx(738, -6, 46, 46).Position, Size = rpx(738, -6, 46, 46).Size, Text = "X", ZIndex = 8 })
end

-- Onglets des caisses, à gauche
local tabs = make("ScrollingFrame", "BoxTabs", root, {
	Position = rpx(16, 62, 122, 270).Position,
	Size = rpx(16, 62, 122, 270).Size,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	ScrollBarThickness = 0,
	ClipsDescendants = false,
	ZIndex = 3,
	Visible = PREVIEW ~= nil,
})
make("UIListLayout", "UIListLayout", tabs, { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) })
local tabTemplate = indexButton("Template", "", tabs, { Position = UDim2.new(), Size = UDim2.new(1, 0, 0, 46) })
tabTemplate.Visible = false
-- le texte du bouton Index est remplacé par BoxName (le code n'écrit que lui) : plus de LabelShadow
for _, n in { "Label", "LabelShadow" } do
	local l = tabTemplate:FindFirstChild(n)
	if l then
		if n == "Label" then
			l.Name = "BoxName"
			l.Text = ""
			l.TextScaled = true
			l.TextWrapped = true
		else
			l:Destroy()
		end
	end
end
if not STYLED then
	label("BoxName", tabTemplate, "", { Position = UDim2.fromScale(0, 0), Size = UDim2.fromScale(1, 1) }, 6, Enum.TextXAlignment.Center, { max = 16 })
end
local ring = make("Frame", "SelectedRing", tabTemplate, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 9 })
make("UIStroke", "UIStroke", ring, { Color = hex("#FFD91C"), Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Round })

-- Barre de zone
local zbar = make("Frame", "ZoneBar", root, {
	Position = rpx(152, 62, 300, 44).Position,
	Size = rpx(152, 62, 300, 44).Size,
	BackgroundTransparency = 1,
	Visible = PREVIEW ~= nil,
})
indexButton("PrevButton", "‹", zbar, { Position = UDim2.fromScale(0, 0), Size = UDim2.fromScale(44 / 300, 1) })
indexButton("NextButton", "›", zbar, { Position = UDim2.fromScale(256 / 300, 0), Size = UDim2.fromScale(44 / 300, 1) })
label("ZoneName", zbar, "", { Position = UDim2.fromScale(50 / 300, 0), Size = UDim2.fromScale(200 / 300, 1) }, 3, Enum.TextXAlignment.Center, { max = 22 })

label("Note", root, "", rpx(468, 62, 304, 44), 3, Enum.TextXAlignment.Left, { color = hex("#AEB6CC"), noStroke = true, max = 15 })

-- Blocs (colonne de gauche : Rayons au-dessus, Raretés dessous ; colonne de droite : Objets)
local shelf, shelfT = list("Shelf", root, rpx(152, 116, 300, 109), 24)
nameCell(shelfT, "BoxName", 24, "#B0B7C3")
numberCells(shelfT)
local rarities, rarT = list("Rarities", root, rpx(152, 229, 300, 109), 24)
nameCell(rarT, "RarityName", 24, "#B0B7C3")
numberCells(rarT)
local items, itemT = list("Items", root, rpx(468, 116, 304, 222), 30)
nameCell(itemT, "ItemName", 30, nil)
numberCells(itemT)
rarities:SetAttribute("PositionNoShelf", rpx(152, 116, 300, 222).Position) -- sans Rayons, Raretés prend la place de Shelf
rarities:SetAttribute("SizeNoShelf", rpx(152, 116, 300, 222).Size)

-- Exemple de la maquette (capture seulement). Chiffres de L-583 ; les autres sont des gabarits « xx.xx% ».
if PREVIEW then
	root.Title.Text = if PREVIEW == "x3Luck" then "REAL CHANCES (%) · ×3 LUCK" else "REAL CHANCES (%) · ×2 SERVER LUCK"
	zbar.ZoneName.Text = "ZONE 3"
	root.Note.Text = if PREVIEW == "x3Luck" then "×3 Luck boosts the boxes you open." else "Rare boxes arrive sooner on the shelves. Boxes already on display keep their rarity."
	local RC = { Common = "#B0B7C3", Uncommon = "#2FE08F", Rare = "#2F9BFF" }
	local function fill(parent, template, rows, nameChild)
		for i, r in rows do
			local row = template:Clone()
			row.Name = `Row_{i}`
			row.Visible = true
			row.LayoutOrder = i
			row[nameChild].Text = r[1]
			if r[4] and STYLED then
				row[nameChild].BackgroundColor3 = hex(RC[r[4]])
			end
			row.Now.Text, row.After.Text = r[2], r[3]
			row.Parent = parent
		end
	end
	local tabNames = { "COMMON", "UNCOMMON", "RARE" }
	for i, n in tabNames do
		local b = tabTemplate:Clone()
		b.Name = `Box_{n}`
		b.Visible = true
		b.LayoutOrder = i
		b.BoxName.Text = n
		b.SelectedRing.Visible = i == 2
		b.Parent = tabs
	end
	if PREVIEW == "x3Luck" then
		rarities.Position, rarities.Size = rarities:GetAttribute("PositionNoShelf"), rarities:GetAttribute("SizeNoShelf")
		rarities.Heading.Text = "UNCOMMON BOX"
		fill(rarities, rarT, { { "RARE", "0.94%", "3.19%", "Rare" }, { "UNCOMMON", "72.96%", "71.30%", "Uncommon" }, { "COMMON", "26.10%", "25.51%", "Common" } }, "RarityName")
	else
		shelf.Visible = true
		shelf.Heading.Text = "SHELVES · NEXT BOX"
		fill(shelf, shelfT, { { "RARE", "2%", "2.99%", "Rare" }, { "UNCOMMON", "65%", "97.01%", "Uncommon" }, { "COMMON", "33%", "0%", "Common" } }, "BoxName")
		rarities.Heading.Text = "UNCOMMON BOX"
		fill(rarities, rarT, { { "RARE", "xx.xx%", "xx.xx%", "Rare" }, { "UNCOMMON", "xx.xx%", "xx.xx%", "Uncommon" }, { "COMMON", "xx.xx%", "xx.xx%", "Common" } }, "RarityName")
	end
	items.Heading.Text = "ITEMS · ALL VERSIONS"
	items.Visible = true
	rarities.Visible = true
	tabs.Visible = true
	zbar.Visible = true
	local names = { "Decorated Tree", "Golden Reindeer", "Crystal Snowflake", "Santa's Sleigh", "Snow Globe", "Nutcracker" }
	local rowsI = {}
	for i, n in names do
		rowsI[i] = { n, "xx.xx%", "xx.xx%" }
	end
	fill(items, itemT, rowsI, "ItemName")
end

-- 2. ChancesButton sur les cartes de UI_RobuxShop_v2 ------------------------------------------------------------------------
local function dig(rootInst, ...)
	local cur = rootInst
	for _, n in { ... } do
		cur = cur and cur:FindFirstChild(n)
	end
	return cur
end

local function addOdds(card, visible)
	local oldBtn = card:FindFirstChild("ChancesButton")
	if oldBtn then
		oldBtn:Destroy()
	end
	local top = card.ZIndex
	for _, d in card:GetDescendants() do
		if d:IsA("GuiObject") and d.ZIndex > top then
			top = d.ZIndex
		end
	end
	-- Maquette : carte 714 × 134, ODDS 96 × 44 en (603, 8), au-dessus du prix
	local b = indexButton("ChancesButton", "ODDS", card, pos(714, 134, 603, 8, 96, 44))
	if STYLED then
		b.ZIndex = top + 1
		for _, d in b:GetDescendants() do
			if d:IsA("GuiObject") then
				d.ZIndex += top
			end
		end
	end
	b.Visible = visible
	return b
end

if shop then
	backup(dig(shop, "Root", "Window", "List", "Content", "BoostsSection", "Grid"), "UI_ChancesButton")
	local made = {}
	local grid = dig(shop, "Root", "Window", "List", "Content", "BoostsSection", "Grid")
	if grid then
		local template = grid:FindFirstChild("Template")
		if template then
			addOdds(template, false)
			table.insert(made, "BoostsSection.Grid.Template (caché)")
		end
		for _, card in grid:GetChildren() do
			if card:IsA("Frame") and card ~= template then
				local isLuck = false
				for _, d in card:GetDescendants() do
					if d:IsA("TextLabel") and string.find(string.upper(d.Text), "LUCK", 1, true) then
						isLuck = true
						break
					end
				end
				if isLuck then
					addOdds(card, true)
					table.insert(made, `{card.Name} (visible)`)
				end
			end
		end
	else
		warn("[UI-025] BoostsSection.Grid introuvable : ChancesButton non posé sur les boosts.")
	end
	local crate = shop:FindFirstChild("Crate", true)
	if crate and crate:IsA("GuiObject") then
		addOdds(crate, true)
		table.insert(made, "Crate (visible)")
	end
	print("[UI-025] ChancesButton posé sur : " .. table.concat(made, " ; "))
end
print(`[UI-025] {SCREEN} construit ({if STYLED then "habillé" else "gris"}). Sauvegardes : ServerStorage/MapBackups/*_UI_ChanceDetails_avant, *_UI_ChancesButton_avant.`)
