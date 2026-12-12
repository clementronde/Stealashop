--!nonstrict
-- ui014_admin_abuse.luau (UI-014, demande de Cantin L-773 point 1 : « admin abuse » à PLUSIEURS boosts à la fois).
-- À lancer en Edit par l'exécutant Studio, dans le LAB (ou le DEV), jamais le TEST. NON LANCÉ à l'écriture de ce fichier.
-- Maquette Figma « Steal a Shop — UI », page Actuel, section « UI-014 » : bannière (1, 3 et 5 boosts), fenêtre Admin (téléphone, PC).
--
-- Construit deux choses (rien de tout cela n'existait dans le DEV au 12/12) :
--   1. StarterGui/UI_AdminAbuseBanner (ScreenGui, Enabled = false : le code l'allume) : bannière du boost en cours.
--        Title (TextLabel) « ADMIN ABUSE » ; Boost (TextLabel) « ×3 LUCK » ou, à plusieurs, « 3 BOOSTS » ;
--        Effect, Timer (TextLabel) : un seul boost ; vides quand il y en a plusieurs ;
--        List (Frame) > Template (Frame invisible) > RowBoost (« ×3 LUCK »), RowTimer (« 29:59 ») : un rang cloné par boost.
--      Placée au MILIEU GAUCHE de l'écran (Position 0.185, 0.20), jamais en haut (barre Roblox), ni en bas à gauche (joystick),
--      ni à droite (bouton Displayed et UI_EventBanner). Largeur 25 % de l'écran, entre 210 px (« ×0.5 WEAK GLASS » tient sur une
--      ligne) et 330 px ; hauteur automatique ; rangs de 26 px, texte de 11 à 16 px.
--   2. StarterGui/UI_Admin : Root.Body.AdminAbuseSection et son onglet Root.Tabs.AdminAbuseTab (Page = « AdminAbuseSection »,
--      rose). Mêmes noms que le repli d'AdminController, dans cet ordre :
--        BoostTitle, BoostList (Template : EntryName, Selected), FactorTitle, FactorList (Template idem), FactorBox, MinutesBox,
--        LaunchAllButton, AbuseStatus, RunningList (Template : EntryName, StopButton), StopAllButton.
--      Rangs de 44 px (téléphone). Les boutons sont les boutons existants du panneau Admin (GiveCashButton, ResetProfileButton,
--      EventList.Template, CashBox) clonés, avec la recette Lip/Face déjà utilisée dans ui_admin_v3_habille.luau ; aucun nouveau bouton.
--
-- Constantes :
--   STYLED  = false : version GRISE, les bons noms, aucun style ; true : habillage, SANS changer un nom.
--   DRY_RUN = true : rien n'est écrit, le script dit ce qu'il ferait.
-- Sauvegarde : ServerStorage/MapBackups/<date>_UI_admin_abuse_avant (UI_Admin et, s'il existe, UI_AdminAbuseBanner).
-- Rejouable : détruit puis recrée UI_AdminAbuseBanner, AdminAbuseSection et AdminAbuseTab. Aucun script laissé dans l'UI.

local DRY_RUN = true
local STYLED = true
local BUILD_BANNER = false -- 12/12 : Clément n'aime pas la bannière : false = ne la crée, ne la sauvegarde et ne la détruit pas.

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local BACKUP_TAG = "UI_admin_abuse_avant"
local BANNER = "UI_AdminAbuseBanner"
local SECTION = "AdminAbuseSection"
local TAB = "AdminAbuseTab"
local ROW = 44 -- px : hauteur des lignes de la fenêtre Admin (boutons de 44 px au moins)

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")

assert(RunService:IsEdit(), "ui014_admin_abuse : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`ui014_admin_abuse : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

local admin = StarterGui:FindFirstChild("UI_Admin")
local body = admin and admin:FindFirstChild("Body", true)
local tabs = admin and admin:FindFirstChild("Tabs", true)
local oldBanner = StarterGui:FindFirstChild(BANNER)
local oldSection = body and body:FindFirstChild(SECTION)
local oldTab = tabs and tabs:FindFirstChild(TAB)

print(
	`[UI-014 admin abuse] {if DRY_RUN then "DRY_RUN, rien n'est écrit" else "écriture"} ; phase {if STYLED then "habillée" else "grise"} ; `
		.. `bannière {if not BUILD_BANNER then "NON TOUCHÉE (BUILD_BANNER = false)" elseif oldBanner then "existe (sauvegardée puis recréée)" else "à créer"} ; `
		.. `UI_Admin {if admin then "trouvé" else "ABSENT (la bannière seule sera faite)"} ; `
		.. `section {if oldSection then "existe (recréée)" else "à créer"} ; onglet {if oldTab then "existe (recréé)" else "à créer"} ; `
		.. `lignes de {ROW} px ; rangs de la bannière 26 px ; texte 11 à 16 px`
)
if DRY_RUN then
	return
end

-- Sauvegarde ------------------------------------------------------------------------------------------------------------
local backups = ServerStorage:FindFirstChild("MapBackups") or Instance.new("Folder")
backups.Name = "MapBackups"
backups.Parent = ServerStorage
local folderName = `{os.date("!%Y-%m-%d")}_{BACKUP_TAG}`
local previous = backups:FindFirstChild(folderName)
if previous then
	previous:Destroy()
end
local backup = Instance.new("Folder")
backup.Name = folderName
backup.Parent = backups
if admin then
	admin:Clone().Parent = backup
end
if BUILD_BANNER and oldBanner then
	oldBanner:Clone().Parent = backup
end
if BUILD_BANNER and oldBanner then
	oldBanner:Destroy()
end
if oldSection then
	oldSection:Destroy()
end
if oldTab then
	oldTab:Destroy()
end

-- Aides ---------------------------------------------------------------------------------------------------------------
local hex = Color3.fromHex
local INK = hex("0D0D14")
local WHITE = Color3.new(1, 1, 1)
local GOLD = hex("FFD23A")
local FONT = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal)
local QUILT = "rbxassetid://87198718489515"
local PINK = { hi = "FF8FC8", base = "FF4FA3", lip = "B82A6E", line = "5C0F33" }
local GREEN = { hi = "B6FF4E", base = "9AFF09", lip = "5B920E", line = "113909" }

local function make(className, name, parent, props)
	local inst = Instance.new(className)
	inst.Name = name
	for key, value in props or {} do
		inst[key] = value
	end
	inst.Parent = parent
	return inst
end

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

local function corner(o, r)
	child(o, "UICorner", "UICorner").CornerRadius = UDim.new(r, 0)
end

local function stroke(o, name, th, color, mode)
	local s = child(o, "UIStroke", name)
	s.Thickness = th
	s.Color = color
	s.ApplyStrokeMode = mode
	s.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
	s.LineJoinMode = Enum.LineJoinMode.Round
	return s
end

-- Texte : police du jeu, TextScaled + TextWrapped, de 11 à 16 px, contour encre.
local function styleText(l, color, xAlign, minSize, maxSize)
	l.BackgroundTransparency = 1
	l.FontFace = FONT
	l.TextColor3 = color or WHITE
	l.TextScaled = true
	l.TextWrapped = true
	l.TextXAlignment = xAlign or Enum.TextXAlignment.Left
	local c = child(l, "UITextSizeConstraint", "UITextSizeConstraint")
	c.MinTextSize = minSize or 11
	c.MaxTextSize = maxSize or 16
	stroke(l, "UIStroke", 0.1, INK, Enum.ApplyStrokeMode.Contextual)
end

-- Recette de bouton déjà utilisée par UI_Admin (ui_admin_v3_habille.luau) : Lip, Face (86 %), Quilt, Rim, FaceLine, Label.
local function recipe(b, pal, labelName, value)
	local z = math.max(b.ZIndex, 2)
	b.BackgroundTransparency = 1
	b.AutoButtonColor = false
	if b:IsA("TextButton") then
		b.Text = ""
	end
	local lip = child(b, "Frame", "Lip")
	lip.BackgroundColor3 = hex(pal.lip)
	lip.BackgroundTransparency = 0
	lip.Size = UDim2.fromScale(1, 1)
	lip.Position = UDim2.fromScale(0, 0)
	lip.ZIndex = z
	corner(lip, 0.2)
	stroke(lip, "UIStroke", 0.07, INK, Enum.ApplyStrokeMode.Border)
	local face = child(b, "Frame", "Face")
	face.BackgroundColor3 = WHITE
	face.BackgroundTransparency = 0
	face.Size = UDim2.fromScale(1, 0.86)
	face.Position = UDim2.fromScale(0, 0)
	face.ZIndex = z + 1
	corner(face, 0.2)
	local g = child(face, "UIGradient", "UIGradient")
	g.Color = ColorSequence.new(hex(pal.hi), hex(pal.base))
	g.Rotation = 90
	local quilt = child(face, "ImageLabel", "Quilt")
	quilt.BackgroundTransparency = 1
	quilt.Size = UDim2.fromScale(1, 1)
	quilt.Image = QUILT
	quilt.ImageTransparency = 0.91
	quilt.ScaleType = Enum.ScaleType.Tile
	quilt.TileSize = UDim2.fromOffset(48, 48)
	quilt.ZIndex = z + 1
	local rim = child(face, "Frame", "Rim")
	rim.BackgroundTransparency = 1
	rim.Size = UDim2.fromScale(1, 1)
	rim.ZIndex = z + 2
	corner(rim, 0.2)
	local rs = stroke(rim, "UIStroke", 0.04, WHITE, Enum.ApplyStrokeMode.Border)
	local fade = child(rs, "UIGradient", "RimFade")
	fade.Rotation = 90
	fade.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
	local line = child(face, "Frame", "FaceLine")
	line.BackgroundTransparency = 1
	line.Size = UDim2.fromScale(1, 1)
	line.ZIndex = z + 1
	corner(line, 0.2)
	stroke(line, "UIStroke", 0.07, hex(pal.line), Enum.ApplyStrokeMode.Border)
	local l = b:FindFirstChild(labelName, true)
	if not l then
		l = Instance.new("TextLabel")
		l.Name = labelName
		l.Parent = b
	end
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Position = UDim2.fromScale(0.5, 0.43)
	l.Size = UDim2.fromScale(0.88, 0.58)
	l.ZIndex = z + 5
	styleText(l, WHITE, Enum.TextXAlignment.Center, 11, 20)
	stroke(l, "UIStroke", 0.14, INK, Enum.ApplyStrokeMode.Contextual)
	if value then
		l.Text = value
	end
	b:SetAttribute("Press", b:GetAttribute("Press") or "Squash")
	b:SetAttribute("Hover", b:GetAttribute("Hover") or "Pop")
	local shade = b:FindFirstChild("Shade")
	if shade and shade:IsA("GuiObject") then
		shade.Visible = false
	end
	local sel = b:FindFirstChild("Selected") or b:FindFirstChild("TabSelected")
	if sel and sel:IsA("GuiObject") then
		sel.BackgroundTransparency = 1
		sel.Size = UDim2.fromScale(1, 1)
		sel.Position = UDim2.fromScale(0, 0)
		sel.ZIndex = z + 6
		corner(sel, 0.2)
		stroke(sel, "UIStroke", 0.09, WHITE, Enum.ApplyStrokeMode.Border)
	end
end

-- 1. BANNIÈRE ----------------------------------------------------------------------------------------------------------
local function buildBanner()
	local gui = make("ScreenGui", BANNER, nil, {
		Enabled = false,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local eventBanner = StarterGui:FindFirstChild("UI_EventBanner")
	if eventBanner and eventBanner:IsA("ScreenGui") then
		gui.DisplayOrder = eventBanner.DisplayOrder
		gui.IgnoreGuiInset = eventBanner.IgnoreGuiInset
	end
	local card = make("Frame", "Card", gui, {
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.fromScale(0.185, 0.20), -- milieu gauche : ni la barre Roblox, ni le joystick, ni le côté droit
		Size = UDim2.new(0.25, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = STYLED and WHITE or Color3.fromRGB(160, 160, 160),
		BorderSizePixel = 0,
	})
	make("UISizeConstraint", "UISizeConstraint", card, { MinSize = Vector2.new(210, 0), MaxSize = Vector2.new(330, math.huge) })
	make("UIPadding", "UIPadding", card, {
		PaddingTop = UDim.new(0, 8),
		PaddingBottom = UDim.new(0, 8),
		PaddingLeft = UDim.new(0, 8),
		PaddingRight = UDim.new(0, 8),
	})
	make("UIListLayout", "UIListLayout", card, {
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
	if STYLED then
		make("UICorner", "UICorner", card, { CornerRadius = UDim.new(0, 14) })
		make("UIGradient", "UIGradient", card, { Rotation = 90, Color = ColorSequence.new(hex("9B4DFF"), hex("5418C8")) })
		stroke(card, "UIStroke", 0.022, Color3.new(0, 0, 0), Enum.ApplyStrokeMode.Border)
	end

	local header = make("Frame", "Header", card, { Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, LayoutOrder = 1 })
	local title = make("TextLabel", "Title", header, {
		Text = "ADMIN ABUSE",
		Size = UDim2.fromScale(0.58, 1),
		BackgroundTransparency = 1,
		TextScaled = true,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local boost = make("TextLabel", "Boost", header, {
		Text = "3 BOOSTS",
		Position = UDim2.fromScale(0.58, 0),
		Size = UDim2.fromScale(0.42, 1),
		BackgroundTransparency = 1,
		TextScaled = true,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	-- Effect et Timer : un seul boost (hauteur automatique : vides, ils ne prennent pas de place ; texte de 13 et 16 px).
	local effect = make("TextLabel", "Effect", card, {
		Text = "",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		TextSize = 13,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Center,
		LayoutOrder = 2,
	})
	local timer = make("TextLabel", "Timer", card, {
		Text = "",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		TextSize = 16,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Center,
		LayoutOrder = 3,
	})
	-- Plusieurs boosts : List > Template (invisible) ; le code clone un rang par boost dans List.
	local list = make("Frame", "List", card, {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 4,
	})
	make("UIListLayout", "UIListLayout", list, { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder })
	local template = make("Frame", "Template", list, {
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundColor3 = if STYLED then hex("1B1F27") else Color3.fromRGB(200, 200, 200),
		BackgroundTransparency = if STYLED then 0.15 else 0,
		BorderSizePixel = 0,
		Visible = false,
	})
	local rowBoost = make("TextLabel", "RowBoost", template, {
		Text = "×3 LUCK",
		Position = UDim2.fromOffset(8, 0),
		Size = UDim2.new(0.62, -8, 1, 0),
		BackgroundTransparency = 1,
		TextScaled = true,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local rowTimer = make("TextLabel", "RowTimer", template, {
		Text = "29:59",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -8, 0, 0),
		Size = UDim2.new(0.38, -8, 1, 0),
		BackgroundTransparency = 1,
		TextScaled = true,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	if STYLED then
		corner(template, 0.2)
		styleText(title, GOLD, Enum.TextXAlignment.Left, 11, 16)
		styleText(boost, WHITE, Enum.TextXAlignment.Right, 11, 18)
		styleText(rowBoost, WHITE, Enum.TextXAlignment.Left, 11, 16)
		styleText(rowTimer, GOLD, Enum.TextXAlignment.Right, 11, 16)
		for _, l in { effect, timer } do
			l.FontFace = FONT
			l.TextColor3 = WHITE
			stroke(l, "UIStroke", 0.1, INK, Enum.ApplyStrokeMode.Contextual)
		end
		timer.TextColor3 = GOLD
	end
	gui.Parent = StarterGui
	return gui
end

-- 2. FENÊTRE ADMIN ------------------------------------------------------------------------------------------------------
local function readConfigTexts()
	-- Textes d'aide des champs : lus dans Config/AdminAbuse (jamais de valeur écrite ici) ; repli = valeurs du 12/12.
	local factor = "Multiplier: any number ×0.1 to ×100 (2.5, 0.5…)"
	local minutes = "Duration: 1 s to 24 h (15, 90m, 2h, 1h30, 45s ; 15 min if empty)"
	local shared = ReplicatedStorage:FindFirstChild("Shared")
	local config = shared and shared:FindFirstChild("Config")
	local module = config and config:FindFirstChild("AdminAbuse")
	if module and module:IsA("ModuleScript") then
		local ok, cfg = pcall(require, module)
		if ok and type(cfg) == "table" then
			local ok2, f, m = pcall(function()
				return `Multiplier: any number {cfg.FactorText(cfg.MinFactor)} to {cfg.FactorText(cfg.MaxFactor)} (2.5, 0.5…)`,
					`Duration: {cfg.MinutesText(cfg.MinMinutes)} to {cfg.MinutesText(cfg.MaxMinutes)} (15, 90m, 2h, 1h30, 45s ; {cfg.DefaultMinutes} min if empty)`
			end)
			if ok2 then
				factor, minutes = f, m
			end
		end
	end
	return factor, minutes
end

local function buildAdmin()
	local factorHint, minutesHint = readConfigTexts()
	local function original(name, class)
		local found = admin:FindFirstChild(name, true)
		return if found and found:IsA(class) then found else nil
	end
	local function copyOf(name, class, newName)
		local src = original(name, class)
		if src == nil then
			return nil
		end
		local copy = src:Clone()
		copy.Name = newName
		return copy
	end

	-- Section : cadre droit comme les autres sections du panneau (#1F1F2A), liste verticale, hauteur automatique.
	local section = make("Frame", SECTION, nil, {
		Size = UDim2.new(1, -12, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = if STYLED then hex("1F1F2A") else Color3.fromRGB(180, 180, 180),
		BorderSizePixel = 0,
		LayoutOrder = 1000,
	})
	make("UIPadding", "UIPadding", section, {
		PaddingTop = UDim.new(0, 8),
		PaddingBottom = UDim.new(0, 10),
		PaddingLeft = UDim.new(0, 8),
		PaddingRight = UDim.new(0, 8),
	})
	make("UIListLayout", "UIListLayout", section, { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
	local order = 0
	local function place(o)
		order += 1
		o.LayoutOrder = order
		o.Parent = section
	end

	local function titleLabel(name, text)
		local l = copyOf("SectionTitle", "TextLabel", name)
		if l == nil then
			l = make("TextLabel", name, nil, { BackgroundTransparency = 1 })
			if STYLED then
				styleText(l, hex("FFD23F"), Enum.TextXAlignment.Left, 11, 18)
			end
		end
		l.Text = text
		l.Size = UDim2.new(1, 0, 0, 26)
		l.TextScaled = true
		l.TextWrapped = true
		place(l)
	end

	local function gridList(name)
		local frame = make("Frame", name, nil, {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
		})
		make("UIGridLayout", "UIGridLayout", frame, {
			CellSize = UDim2.new(0.31, 0, 0, ROW),
			CellPadding = UDim2.new(0.02, 0, 0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		})
		local template = nil -- copie d'EventList.Template : EntryName, Selected, Lip, Face
		local source = original("EventList", "ScrollingFrame")
		if source then
			local t = source:FindFirstChild("Template")
			if t and t:IsA("GuiButton") then
				template = t:Clone()
			end
		end
		if template == nil or template:FindFirstChild("EntryName", true) == nil then
			template = make("TextButton", "Template", nil, { Text = "", AutoButtonColor = false })
			make("TextLabel", "EntryName", template, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, TextScaled = true, TextWrapped = true })
			make("Frame", "Selected", template, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false })
		end
		template.Name = "Template"
		template.Size = UDim2.new(0.31, 0, 0, ROW)
		template.Visible = false
		template.Parent = frame
		place(frame)
	end

	local function box(name, hint)
		local made = copyOf("CashBox", "TextBox", name)
		if made == nil then
			made = make("TextBox", name, nil, { BackgroundColor3 = Color3.fromRGB(230, 230, 230) })
		end
		made.Text = ""
		made.PlaceholderText = hint
		made.ClearTextOnFocus = false
		made.Size = UDim2.new(1, 0, 0, ROW)
		place(made)
	end

	local function button(name, sourceName, text, pal)
		local made = copyOf(sourceName, "GuiButton", name)
		if made == nil then
			made = make("TextButton", name, nil, { Text = text, BackgroundColor3 = Color3.fromRGB(200, 200, 200) })
		elseif STYLED then
			recipe(made, pal, "Label", text)
		else
			local label = made:FindFirstChild("Label", true)
			if label and label:IsA("TextLabel") then
				label.Text = text
			end
		end
		made.Size = UDim2.new(1, 0, 0, ROW)
		place(made)
		return made
	end

	titleLabel("BoostTitle", "ADMIN ABUSE · ALL SERVERS · Boost")
	gridList("BoostList")
	titleLabel("FactorTitle", "Multiplier (shortcuts, or type any)")
	gridList("FactorList")
	box("FactorBox", factorHint)
	box("MinutesBox", minutesHint)
	button("LaunchAllButton", "GiveCashButton", "LAUNCH ON ALL SERVERS", GREEN)

	local status = make("TextLabel", "AbuseStatus", nil, {
		Text = "",
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundTransparency = 1,
		TextScaled = true,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	if STYLED then
		styleText(status, WHITE, Enum.TextXAlignment.Left, 11, 16)
	end
	place(status)

	-- RunningList : un rang par boost en cours, un STOP chacun.
	local running = make("Frame", "RunningList", nil, {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	})
	make("UIListLayout", "UIListLayout", running, { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
	local row = make("Frame", "Template", running, {
		Size = UDim2.new(1, 0, 0, ROW),
		BackgroundTransparency = 1,
		Visible = false,
	})
	local entry = make("TextLabel", "EntryName", row, {
		Text = "×3 LUCK · 29:59 left",
		Size = UDim2.new(0.68, 0, 1, 0),
		BackgroundColor3 = if STYLED then hex("14141C") else Color3.fromRGB(230, 230, 230),
		BackgroundTransparency = 0,
		TextScaled = true,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	if STYLED then
		styleText(entry, WHITE, Enum.TextXAlignment.Left, 11, 18)
		entry.BackgroundTransparency = 0
		corner(entry, 0.06)
		local pad = child(entry, "UIPadding", "UIPadding")
		pad.PaddingLeft = UDim.new(0, 10)
		pad.PaddingRight = UDim.new(0, 6)
		local border = child(entry, "UIStroke", "Border")
		border.Thickness = 2
		border.Color = hex("3A3A48")
		border.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	end
	local stop = copyOf("ResetProfileButton", "GuiButton", "StopButton")
	if stop == nil then
		stop = make("TextButton", "StopButton", nil, { Text = "STOP", BackgroundColor3 = Color3.fromRGB(220, 120, 160) })
	elseif STYLED then
		recipe(stop, PINK, "Label", "STOP")
	else
		local label = stop:FindFirstChild("Label", true)
		if label and label:IsA("TextLabel") then
			label.Text = "STOP"
		end
	end
	stop.AnchorPoint = Vector2.new(1, 0)
	stop.Position = UDim2.new(1, 0, 0, 0)
	stop.Size = UDim2.new(0.3, 0, 1, 0)
	stop.Parent = row
	place(running)

	button("StopAllButton", "ResetProfileButton", "STOP ALL", PINK)
	section.Parent = body

	-- Onglet : copie du premier onglet (EventsTab de préférence), attribut Page, rose, en dernier.
	local model = tabs:FindFirstChild("EventsTab") or tabs:FindFirstChildWhichIsA("GuiButton")
	if model then
		local last = 0
		for _, c in tabs:GetChildren() do
			if c:IsA("GuiObject") then
				last = math.max(last, c.LayoutOrder)
			end
		end
		local tab = model:Clone()
		tab.Name = TAB
		tab.LayoutOrder = last + 1
		tab:SetAttribute("Page", SECTION)
		if STYLED then
			recipe(tab, PINK, "TabLabel", "ADMIN ABUSE")
		else
			local label = tab:FindFirstChild("TabLabel", true)
			if label and label:IsA("TextLabel") then
				label.Text = "ADMIN ABUSE"
			end
		end
		local shadow = tab:FindFirstChild("LabelShadow", true)
		if shadow and shadow:IsA("TextLabel") then
			shadow.Text = "ADMIN ABUSE"
		end
		tab.Parent = tabs
	else
		warn("[UI-014 admin abuse] aucun onglet modèle dans UI_Admin.Root.Tabs : onglet non créé (le code a son repli).")
	end
end

if BUILD_BANNER then
	buildBanner()
end
local doneAdmin = false
if admin and body and tabs then
	buildAdmin()
	doneAdmin = true
else
	warn("[UI-014 admin abuse] UI_Admin, Body ou Tabs introuvable : fenêtre Admin non faite.")
end
print(
	`[UI-014 admin abuse] {BANNER} {if BUILD_BANNER then "créé (" .. (if STYLED then "habillé" else "gris") .. ")" else "non touché"} ; AdminAbuseSection + onglet : {if doneAdmin then "créés" else "non faits"} ; sauvegarde : ServerStorage/MapBackups/{folderName}.`
)
