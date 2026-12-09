--!nonstrict
-- ui_index_v4.luau (UI-008, 2026-12-09 ; L-683 « Index plus gros, mutations plus grosses, nouvelles maps » + L-673 « zones 2 et 3 sans ville »)
-- Maquette Figma : fichier fXjkvf39sRhlsL94YicwDH, page « 50 Index v4 (09/12) ».
-- À LANCER PAR L'EXÉCUTANT STUDIO, dans le LAB seulement (Voler une boutique [LAB]), en Edit, après le oui de Clément.
-- Ce script n'a PAS été lancé : il a été écrit d'après la lecture du DEV (UI_Index_v3) et la maquette.
--
-- Ce qu'il fait (aucun nom lu par le code n'est changé, aucun script laissé dans l'UI) :
--   1. Sauvegarde UI_Index_v3 dans ServerStorage/MapBackups/<date>_UI_index_v4_avant (relancer : _2, _3…).
--   2. Root : 99 % × 94 % de l'écran, rapport fixe 840 : 340 (UIAspectRatioConstraint), plafond 1500 × 607, posé en bas au
--      centre. Tout le reste est en Scale de Root (maquette : Root = 840 × 340 px).
--      RÈGLE TÉLÉPHONE (retour du Chef, 09/12) : aucun texte sous 15,5 px dans la maquette, donc 12,2 px à l'échelle 0,786
--      (667 × 317) ; UITextSizeConstraint.MinTextSize = 12 partout. Boutons : 44 px au moins (UISizeConstraint).
--   3. Window, Header (bandeau bleu qui dépasse du cadre), Title en Luckiest Guy, UnlockedBar + Counter + BookIcon dans le
--      bandeau, CloseButton ≥ 44 px, ListPanel agrandi (plus de rapport 2,01), Detail et Rewards dans la colonne de droite
--      (Rewards en haut, Detail dessous : rien d'interactif sous le bouton de saut de Roblox).
--   4. Categories (NormalButton, LimitedButton, MutationsButton) : les boutons existants sont GARDÉS tels que Clément les a vus
--      (couleurs bleu / jaune / violet, images, Selected, CategoryAlert) ; ils sont seulement agrandis (145 × 58) et placés,
--      44 px de haut au moins, ordre NORMAL, LIMITED, MUTATIONS.
--   5. Sections de zone : ZoneArt devient une bande de 454 × 40 (nom + ZoneBar dedans), puis les cartes en grille
--      3 colonnes (2 rangées entières visibles : cartes de 147 × 103). Zone4Section à Zone6Section : même mise en page.
--   6. Template (carte) : icône, nom sur 2 lignes (15,5 px), MutationRow = ruban violet de 139 × 20 en bas de la carte
--      (texte 15,5 px : « RAINBOW » et « DIAMOND » y tiennent) ; une seule mutation visible par carte (la première, dans l'ordre de
--      Config/Mutations), les autres sont listées dans Detail.DetailMutations.
--   7. ZoneName laissé VIDE (L-673) : le code écrit Config/Zones.Theme (« MINI MART », « PIRATE PORT », « CHRISTMAS VILLAGE »).
--      ZoneTheme = « ZONE n », CACHÉ (texte trop petit pour la règle des 15,5 px dans une bande de 40 px ; le code écrit
--      Zones.City / Theme dedans pour les zones 4 à 6, caché il ne gêne pas).
--      ZoneBar.ZoneTitle (ancien « LONDON · TOYS ») est caché : il n'est pas au contrat.
--   8. Cache tous les Studs (pas de motif de tenons, 30/11), remet les contours sur la palette nuit.
--   9. Éléments nouveaux : Detail.DetailOdds (« 1 IN N », CACHÉ tant que le code ne l'écrit pas).
--
-- CLAIM : ClaimButton GARDE la recette actuelle de la v3 (fond = UIGradient gris / ReadyGradient vert sur le bouton, Lip, Face,
-- LipShade, ClaimLabel, ClaimAlert avec Pulse : IndexController bascule UIGradient et ReadyGradient). Le script ne fait que le
-- replacer et l'agrandir (ancré en bas du panneau Rewards, 44 px de haut au moins, largeur en Scale : rien ne déborde).
-- Maquette : gris sur téléphone, prêt (vert + pastille) sur PC. Aucun clone du Shop.
-- NE FAIT PAS : MutationTabs (7 onglets d'effets, montrés en
-- MUTATIONS) : position non traitée, à régler sur capture ; images ZoneArt (table ZONE_ART vide : aucune image publiée ici ;
-- fichiers prêts dans StealAShop-Art/Captures/2026-12-09_UI008_Index/ZoneArt_Z1_512.jpg à Z3).
-- Rejouable : toutes les valeurs sont posées en absolu, les objets créés sont cherchés avant d'être recréés.

local DRY_RUN = false -- true : ne change rien, liste seulement ce qui serait fait (la sauvegarde n'est pas faite)
local LAB_PLACE_ID = 97573431489081 -- « Voler une boutique [LAB] » ; refus partout ailleurs (DEV, TEST)
local WRITE_ZONE_NAMES = false -- false = ZoneName vide (le code l'écrit). true = écrit les noms pour une capture hors jeu
local ZONE_ART = {
	-- [zone] = { Image = "rbxassetid://…", RectY = n } : à remplir APRÈS publication par Clément (au nom du groupe).
	-- Fichiers : ZoneArt_Z1_512.jpg (zone 1, bande y 6), ZoneArt_Z2_512.jpg (zone 2, bande y 150), ZoneArt_Z3_512.jpg (zone 3, bande y 6).
	-- [1] = { Image = "rbxassetid://0", RectY = 6 },
	-- [2] = { Image = "rbxassetid://0", RectY = 150 },
	-- [3] = { Image = "rbxassetid://0", RectY = 6 },
}

local CHS = game:GetService("ChangeHistoryService")
local SG = game:GetService("StarterGui")
local SS = game:GetService("ServerStorage")

if game.PlaceId ~= LAB_PLACE_ID then
	error(`ui_index_v4 : refus, ce Studio n'est pas le LAB (PlaceId {game.PlaceId}). Jamais le DEV ni le TEST.`)
end
local gui = SG:FindFirstChild("UI_Index_v3")
assert(gui, "UI_Index_v3 introuvable dans StarterGui")
assert(gui:FindFirstChild("Root"), "UI_Index_v3.Root introuvable")

local log = {}
local function note(text)
	table.insert(log, text)
end

-- ===== sauvegarde =====
if not DRY_RUN then
	local maps = SS:FindFirstChild("MapBackups")
	if not maps then
		maps = Instance.new("Folder")
		maps.Name = "MapBackups"
		maps.Parent = SS
	end
	local base = os.date("!%Y-%m-%d") .. "_UI_index_v4_avant"
	local name, n = base, 1
	while maps:FindFirstChild(name) do
		n += 1
		name = base .. "_" .. n
	end
	local backup = Instance.new("Folder")
	backup.Name = name
	backup.Parent = maps
	local copy = gui:Clone()
	copy.Parent = backup
	note("Sauvegarde : ServerStorage/MapBackups/" .. name .. "/UI_Index_v3")
end

-- ===== outils =====
local function hex(h)
	return Color3.fromHex(h)
end

-- Cherche `path` comme le code (segments, chaque segment parmi les descendants du précédent).
local function find(root, path)
	local current = root
	for segment in string.gmatch(path, "[^%.]+") do
		if not current then
			return nil
		end
		current = current:FindFirstChild(segment, true)
	end
	return current
end

local function step(label, fn)
	if DRY_RUN then
		note("[à faire] " .. label)
		return
	end
	local ok, err = pcall(fn)
	note((ok and "OK   " or "ERR  ") .. label .. (ok and "" or (" : " .. tostring(err))))
end

local function constraint(inst, class)
	local c = inst:FindFirstChildOfClass(class)
	if not c then
		c = Instance.new(class)
		c.Parent = inst
	end
	return c
end

local function ratio(inst, value)
	local c = constraint(inst, "UIAspectRatioConstraint")
	c.AspectRatio = value
	c.AspectType = Enum.AspectType.FitWithinMaxSize
	c.DominantAxis = Enum.DominantAxis.Width
end

local function drop(inst, class)
	local c = inst and inst:FindFirstChildOfClass(class)
	if c then
		c:Destroy()
	end
end

-- Positions en fraction d'un parent de w × h pixels de maquette ; (x, y) mesurés depuis le coin du parent.
local function place(inst, parentW, parentH, x, y, w, h, anchorX, anchorY)
	if not inst then
		return
	end
	inst.AnchorPoint = Vector2.new(anchorX or 0, anchorY or 0)
	inst.Position = UDim2.fromScale((x + (anchorX or 0) * w) / parentW, (y + (anchorY or 0) * h) / parentH)
	inst.Size = UDim2.fromScale(w / parentW, h / parentH)
end

local HEAVY = Font.fromEnum(Enum.Font.GothamBlack) -- Montserrat Black : tout sauf les titres
local LUCKIEST = Font.fromEnum(Enum.Font.LuckiestGuy) -- titres
local WHITE = Color3.new(1, 1, 1)
local INK = hex("05060F")

local function text(label, font, minSize, maxSize, wrapped)
	if not label then
		return
	end
	label.FontFace = font
	label.TextScaled = true
	label.TextWrapped = wrapped ~= false
	local c = constraint(label, "UITextSizeConstraint")
	c.MinTextSize = math.max(minSize or 12, 12) -- 12 px à l'écran au moins
	c.MaxTextSize = maxSize or 60
end

local function stroke(inst, color, thickness)
	local s = inst:FindFirstChildOfClass("UIStroke")
	if s then
		s.Color = color
		if thickness then
			s.Thickness = thickness
		end
	end
	return s
end

local W, H = 840, 340 -- Root en pixels de maquette
local WIN_X, WIN_Y, WIN_W, WIN_H = 162, 14, 678, 326 -- Window dans Root
local LP_X, LP_Y, LP_W, LP_H = 176, 60, 470, 272 -- ListPanel dans Root
local root = gui.Root
local win = find(root, "Window")

-- ===== 2. Root =====
step("Root : 99 % × 94 %, rapport 840 : 340, plafond 1500 × 607, en bas au centre", function()
	root.AnchorPoint = Vector2.new(0.5, 1)
	root.Position = UDim2.fromScale(0.5, 0.99)
	root.Size = UDim2.fromScale(0.99, 0.94)
	ratio(root, W / H)
	local sc = constraint(root, "UISizeConstraint")
	sc.MinSize = Vector2.new(0, 0)
	sc.MaxSize = Vector2.new(1500, 607)
	place(find(root, "WindowShadow"), W, H, WIN_X + 4, WIN_Y + 6, WIN_W, WIN_H)
end)

-- ===== 3. Window, bandeau, compteur, croix =====
step("Window, Inner, Studs cachés", function()
	place(win, W, H, WIN_X, WIN_Y, WIN_W, WIN_H)
	win.BackgroundColor3 = hex("0A0D1E")
	win.BackgroundTransparency = 0
	stroke(win, hex("02030A"))
	place(win:FindFirstChild("Inner"), WIN_W, WIN_H, 6, 40, 666, 280)
	stroke(win:FindFirstChild("Inner"), hex("27336B"))
	local line = win:FindFirstChild("InnerLine")
	if line then
		line.Visible = false
	end
	for _, d in gui:GetDescendants() do
		if d.Name == "Studs" and d:IsA("GuiObject") then
			d.Visible = false
		end
	end
end)

step("Header : bandeau bleu en relief (8 px à gauche, 14 px au-dessus du cadre)", function()
	local header = find(win, "Header")
	place(header, WIN_W, WIN_H, -8, -14, 686, 58) -- 58 : la croix de 44 px reste dans le bandeau même à l'échelle 0,786
	header.ZIndex = 5
	header.BackgroundColor3 = hex("46A0E2")
	for _, name in { "HeaderFill", "Gloss" } do
		local f = header:FindFirstChild(name)
		if f then
			f.Size = UDim2.fromScale(1, 1)
			f.Position = UDim2.fromScale(0, 0)
		end
	end
	local fill = header:FindFirstChild("HeaderFill")
	local g = fill and fill:FindFirstChildOfClass("UIGradient")
	if g then
		g.Rotation = 90
		g.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, hex("86CFFA")),
			ColorSequenceKeypoint.new(0.55, hex("46A0E2")),
			ColorSequenceKeypoint.new(1, hex("2F7DC0")),
		})
	end
	local title = find(header, "Title")
	if title then
		place(title, 686, 58, 22, 4, 200, 50)
		title.Text = "INDEX"
		text(title, LUCKIEST, 11, 80, false)
		title.TextXAlignment = Enum.TextXAlignment.Left
		stroke(title, INK, 3.5)
	end
end)

step("UnlockedBar, Counter, BookIcon dans le bandeau", function()
	local bar = find(win, "UnlockedBar")
	place(bar, WIN_W, WIN_H, 184, -1, 372, 32)
	bar.ZIndex = 7
	bar.BackgroundColor3 = hex("0B1634")
	bar.BackgroundTransparency = 0
	local claimAll = find(bar, "ClaimAllButton")
	if claimAll then
		claimAll.Visible = false -- retiré par Clément (L-213)
	end
	local counter = find(bar, "Counter")
	place(counter, 372, 32, 44, 0, 322, 32)
	counter.ZIndex = 8
	text(counter, HEAVY, 12, 40, true)
	counter.TextXAlignment = Enum.TextXAlignment.Center
	local book = find(win, "BookIcon")
	place(book, WIN_W, WIN_H, 188, -2, 34, 34)
	book.ZIndex = 8
end)

step("CloseButton : 44 px au moins, haut droite du bandeau", function()
	local close = find(win, "CloseButton")
	close.AnchorPoint = Vector2.new(1, 0.5)
	close.Position = UDim2.fromScale((832 - WIN_X) / WIN_W, (29 - WIN_Y) / WIN_H)
	close.Size = UDim2.fromScale(44 / WIN_W, 44 / WIN_H)
	close.ZIndex = 9
	local sc = constraint(close, "UISizeConstraint")
	sc.MinSize = Vector2.new(44, 44)
	sc.MaxSize = Vector2.new(120, 120)
	-- la croix reste celle de l'écran actuel (celle des récompenses, d'après la règle « une seule croix »)
end)

-- ===== 4. Categories : les 3 boutons existants gardés (couleurs, images, Selected, CategoryAlert) =====
step("Categories : agrandis et placés, 44 px de haut au moins, ordre NORMAL, LIMITED, MUTATIONS", function()
	local cats = find(root, "Categories")
	place(cats, W, H, 2, 38, 145, 190) -- colonne de 145 : 3 boutons de 58 + 2 espaces de 8 = 190
	cats.ZIndex = 10
	local list = cats:FindFirstChildOfClass("UIListLayout")
	if list then
		list.FillDirection = Enum.FillDirection.Vertical
		list.Padding = UDim.new(8 / 190, 0)
		list.SortOrder = Enum.SortOrder.LayoutOrder
	end
	for order, name in { "NormalButton", "LimitedButton", "MutationsButton" } do
		local button = cats:FindFirstChild(name)
		if button then
			button.LayoutOrder = order
			button.Size = UDim2.fromScale(1, 58 / 190) -- largeur de la colonne : rien ne dépasse
			local sc = constraint(button, "UISizeConstraint")
			sc.MinSize = Vector2.new(0, 44) -- 44 px de haut au moins
			sc.MaxSize = Vector2.new(9999, 9999)
			drop(button, "UIAspectRatioConstraint")
			local label = button:FindFirstChild("Label")
			if label and label:IsA("TextLabel") then
				local c = constraint(label, "UITextSizeConstraint")
				c.MinTextSize = 12 -- 22 px dans la maquette
				c.MaxTextSize = 60
			end
		end
	end
end)

-- ===== ListPanel et liste =====
step("ListPanel agrandi (plus de rapport 2,01), List, Template", function()
	local panel = find(win, "ListPanel")
	place(panel, WIN_W, WIN_H, LP_X - WIN_X, LP_Y - WIN_Y, LP_W, LP_H)
	drop(panel, "UIAspectRatioConstraint")
	panel.BackgroundColor3 = hex("0D1126")
	panel.BackgroundTransparency = 0.08
	stroke(panel, hex("2B3772"))
	local list = find(panel, "List")
	list.Position = UDim2.fromScale(0, 0)
	list.Size = UDim2.fromScale(1, 1)
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.new()
	list.ScrollBarThickness = 5
	list.ScrollBarImageColor3 = hex("5B6BC0")
	local pad = constraint(list, "UIPadding")
	pad.PaddingLeft = UDim.new(8 / LP_W, 0)
	pad.PaddingRight = UDim.new(8 / LP_W, 0)
	pad.PaddingTop = UDim.new(8 / LP_H, 0)
	pad.PaddingBottom = UDim.new(8 / LP_H, 0)
	local layout = list:FindFirstChildOfClass("UIListLayout")
	if layout then
		layout.FillDirection = Enum.FillDirection.Vertical
		layout.Padding = UDim.new(6 / LP_H, 0)
	end
end)

local CARD_W, CARD_H = 147, 103
step("Template (carte 147 × 103) : icône, nom 2 lignes, MutationRow en ruban de 139 × 20", function()
	local template = find(win, "ListPanel.List.Template")
	place(find(template, "Icon"), CARD_W, CARD_H, 51.5, 2, 44, 44)
	local name = find(template, "ItemName")
	place(name, CARD_W, CARD_H, 4, 46, 139, 32)
	text(name, HEAVY, 12, 40, true)
	name.TextXAlignment = Enum.TextXAlignment.Center
	local row = find(template, "MutationRow")
	if row then
		row.AnchorPoint = Vector2.new(0.5, 1)
		row.Position = UDim2.fromScale(0.5, 100 / CARD_H)
		row.Size = UDim2.fromScale(139 / CARD_W, 20 / CARD_H)
		row.ClipsDescendants = true -- une seule ruban visible, les autres sont dans la fiche
		row.ZIndex = 9
		local layout = row:FindFirstChildOfClass("UIListLayout")
		if layout then
			layout.FillDirection = Enum.FillDirection.Vertical
			layout.Wraps = false
			layout.Padding = UDim.new(0, 0)
			layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
			layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
			layout.SortOrder = Enum.SortOrder.LayoutOrder
		end
		local chip = find(row, "Template")
		if chip then
			drop(chip, "UIAspectRatioConstraint")
			chip.Size = UDim2.fromScale(1, 1) -- ruban de 139 × 20 (95 px suffisent pour RAINBOW à 15,5 px)
			chip.BackgroundColor3 = hex("B35AF0")
			local g = constraint(chip, "UIGradient")
			g.Rotation = 90
			g.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, hex("E58BFF")), ColorSequenceKeypoint.new(1, hex("9A3BE8")) })
			local s = constraint(chip, "UIStroke")
			s.Color = INK
			s.Thickness = 1.5
			s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			local c = chip:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
			c.CornerRadius = UDim.new(0.055, 0)
			c.Parent = chip
			local label = find(chip, "MutationLabel")
			if label then
				label.Size = UDim2.fromScale(1, 1)
				label.Position = UDim2.fromScale(0, 0)
				text(label, HEAVY, 12, 40, false)
				label.TextColor3 = WHITE
				label.TextXAlignment = Enum.TextXAlignment.Center
			end
		end
	end
end)

-- ===== 5 et 7. Sections de zone =====
local SEC_W = LP_W - 16 -- 454
local ZA_H = 40
local ZONE_PAL = {
	[1] = { hex("E0304D"), hex("C77789"), hex("E0304D") },
	[2] = { hex("1B2A66"), hex("6C5A3A"), hex("1B2A66") },
	[3] = { hex("0C7A66"), hex("C23A3A"), hex("0C7A66") },
}
local ZONE_NAMES = { [1] = "MINI MART", [2] = "PIRATE PORT", [3] = "CHRISTMAS VILLAGE" } -- copie de Config/Zones.Theme, pour la capture seulement

for zone = 1, 6 do
	step("Zone" .. zone .. "Section : bande ZoneArt 454 × 42 + cartes 4 colonnes", function()
		local section = find(win, "ListPanel.List.Zone" .. zone .. "Section")
		if not section then
			error("section absente")
		end
		local sectionLayout = section:FindFirstChildOfClass("UIListLayout")
		if sectionLayout then
			sectionLayout.FillDirection = Enum.FillDirection.Vertical
			sectionLayout.Padding = UDim.new(0, 0)
			sectionLayout.SortOrder = Enum.SortOrder.LayoutOrder
			sectionLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
		end
		-- bande
		local art = section:FindFirstChild("ZoneArt")
		art.LayoutOrder = 1
		art.Size = UDim2.fromScale(1, 0)
		art.Position = UDim2.fromScale(0, 0)
		ratio(art, SEC_W / ZA_H)
		art.ScaleType = Enum.ScaleType.Crop
		art.BackgroundTransparency = 0
		local pal = ZONE_PAL[zone]
		if pal then
			art.BackgroundColor3 = pal[1]
		end
		local conf = ZONE_ART[zone]
		if conf and conf.Image then
			art.Image = conf.Image
			art.ImageRectOffset = Vector2.new(0, conf.RectY or 0)
			art.ImageRectSize = Vector2.new(512, 51)
		end
		stroke(art, INK)
		local icon = art:FindFirstChild("ZoneIcon")
		if icon then
			icon.Visible = false
		end
		local shade = art:FindFirstChild("NameShade")
		shade.Position = UDim2.fromScale(0, 0)
		shade.Size = UDim2.fromScale(1, 1)
		shade.BackgroundColor3 = hex("070A18")
		shade.BackgroundTransparency = 0
		local sg = constraint(shade, "UIGradient")
		sg.Rotation = 0
		sg.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.70),
			NumberSequenceKeypoint.new(0.45, 0.28),
			NumberSequenceKeypoint.new(1, 0.08),
		})
		local zoneName = find(shade, "ZoneName")
		local zoneTheme = find(shade, "ZoneTheme")
		place(zoneName, SEC_W, ZA_H, 8, 5, 200, 30)
		text(zoneName, LUCKIEST, 12, 60, false)
		zoneName.TextXAlignment = Enum.TextXAlignment.Left
		zoneName.ZIndex = 6
		zoneName.Text = if WRITE_ZONE_NAMES and ZONE_NAMES[zone] then ZONE_NAMES[zone] else "" -- vide : le code écrit Zones.Theme (L-673)
		stroke(zoneName, INK, 3)
		place(zoneTheme, SEC_W, ZA_H, 8, 0.5, 150, 13)
		text(zoneTheme, HEAVY, 12, 40, false)
		zoneTheme.Visible = false -- caché : trop petit pour la règle des 15,5 px
		zoneTheme.TextXAlignment = Enum.TextXAlignment.Left
		zoneTheme.TextColor3 = hex("FFD84A")
		zoneTheme.ZIndex = 6
		zoneTheme.Text = "ZONE " .. zone
		local alert = art:FindFirstChild("ZoneAlert")
		if alert then
			alert.AnchorPoint = Vector2.new(0.5, 0.5)
			alert.Position = UDim2.fromScale(0.995, 0.1)
			alert.ZIndex = 12
		end
		-- ZoneBar dans la bande, RewardIcon au bout
		local content = section:FindFirstChild("Content")
		content.LayoutOrder = 2
		local bar = find(section, "ZoneBar")
		if bar then
			drop(bar, "UIAspectRatioConstraint")
			bar.Parent = art
			place(bar, SEC_W, ZA_H, 210, 10, 198, 20)
			bar.ZIndex = 7
			bar.ClipsDescendants = false
			bar.BackgroundColor3 = hex("0A0E28")
			bar.BackgroundTransparency = 0.05
			stroke(bar, INK)
			local count = find(bar, "ZoneCount")
			if count then
				count.Position = UDim2.fromScale(0, 0)
				count.Size = UDim2.fromScale(1, 1)
				count.ZIndex = 9
				text(count, HEAVY, 12, 40, false)
				count.TextXAlignment = Enum.TextXAlignment.Center
			end
			local fill = find(bar, "Fill")
			if fill then
				fill.Position = UDim2.fromScale(0, 0)
				fill.Size = UDim2.fromScale(fill.Size.X.Scale, 1) -- la largeur est reposée par le code
				fill.ZIndex = 8
			end
			local title = find(bar, "ZoneTitle")
			if title then
				title.Visible = false -- ancien « LONDON · TOYS » (L-673) : plus utile, le nom est dans la bande
			end
			local reward = find(bar, "RewardIcon")
			if reward then
				reward.AnchorPoint = Vector2.new(0, 0.5)
				reward.Position = UDim2.fromScale(1 + 6 / 198, 0.5)
				reward.Size = UDim2.fromScale(32 / 198, 1.6)
				reward.ZIndex = 9
				drop(reward, "UIAspectRatioConstraint")
			end
		end
		-- cartes : 4 colonnes, 2 rangées entières visibles
		for _, gapName in { "TopGap" } do
			local gap = find(content, gapName)
			if gap then
				gap.Visible = false
			end
		end
		local gap = find(content, "Gap")
		if gap then
			gap.Size = UDim2.new(1, 0, 0, 6)
		end
		local cards = find(content, "Cards")
		cards.LayoutOrder = 3
		local grid = cards:FindFirstChildOfClass("UIGridLayout")
		if grid then
			grid.FillDirection = Enum.FillDirection.Horizontal
			grid.FillDirectionMaxCells = 3
			grid.CellPadding = UDim2.new(6 / SEC_W, 0, 0, 6)
			grid.CellSize = UDim2.new(CARD_W / SEC_W, 0, 0, 10000)
			grid.SortOrder = Enum.SortOrder.LayoutOrder
			grid.HorizontalAlignment = Enum.HorizontalAlignment.Left
			local r = grid:FindFirstChildOfClass("UIAspectRatioConstraint")
			if r then
				r.AspectRatio = CARD_W / CARD_H
			end
		end
		local topPad = constraint(cards, "UIPadding")
		topPad.PaddingTop = UDim.new(0, 6)
	end)
end

-- ===== Detail et Rewards =====
step("Detail (172 × 158) : fiche, texte 15,5 px, DetailOdds caché", function()
	local detail = find(win, "Detail")
	place(detail, WIN_W, WIN_H, 654 - WIN_X, 174 - WIN_Y, 172, 158)
	local DW, DH = 172, 158
	place(find(detail, "IconFrame"), DW, DH, 4, 3, 56, 48)
	-- texte à gauche du bouton de saut de Roblox (bas à droite) : rarité, revenu, cote en haut à droite de l'icône,
	-- nom sur 2 lignes sous l'icône, mutations dans la colonne de gauche (jusqu'à 4 lignes)
	local function line(name, x, y, w, h, wrapped)
		local l = find(detail, name)
		if l then
			place(l, DW, DH, x, y, w, h)
			text(l, HEAVY, 12, 40, wrapped)
			l.TextXAlignment = Enum.TextXAlignment.Center
		end
		return l
	end
	line("DetailRarity", 64, 3, 104, 17, false)
	line("DetailIncome", 64, 20, 104, 17, false)
	line("DetailName", 4, 54, 164, 32, true)
	local mut = line("DetailMutations", 2, 90, 90, 66, true) -- 4 lignes ; au-delà de 4 effets le texte rétrécit
	if mut then
		mut.ZIndex = detail.ZIndex + 4
	end
	local odds = find(detail, "DetailOdds")
	if not odds then
		local model = find(detail, "DetailRarity")
		if model then
			odds = model:Clone()
			odds.Name = "DetailOdds"
			odds.Parent = detail
			odds.Text = "1 IN N"
		end
	end
	if odds then
		place(odds, DW, DH, 64, 37, 104, 17)
		text(odds, HEAVY, 12, 40, false)
		odds.Visible = false -- NOUVEAU : caché tant que le code ne l'écrit pas (« 1 IN N », ItemOdds.OneIn)
	end
	for _, d in { "RewardSpeed", "RewardCash" } do
		local x = find(win, d)
		if x then
			x.Visible = false
		end
	end
end)

step("Rewards (172 × 108) en haut de la colonne de droite, ClaimButton ancré en bas", function()
	local rewards = find(win, "Rewards")
	place(rewards, WIN_W, WIN_H, 654 - WIN_X, 60 - WIN_Y, 172, 108)
	local RW, RH = 172, 108
	local title = find(rewards, "RewardsTitle")
	place(title, RW, RH, 8, 1, 100, 20)
	text(title, HEAVY, 12, 30, false)
	title.TextXAlignment = Enum.TextXAlignment.Left
	local item = find(rewards, "ItemReward")
	place(item, RW, RH, 8, 19, 156, 25)
	local ricon = find(item, "RewardIcon")
	if ricon then
		ricon.AnchorPoint = Vector2.new(0, 0.5)
		ricon.Position = UDim2.fromScale(0.01, 0.5)
		ricon.Size = UDim2.fromScale(22 / 156, 0.92)
	end
	local caption = find(item, "RewardCaption")
	if caption then
		place(caption, 156, 25, 30, 0, 120, 25)
		text(caption, HEAVY, 12, 40, false)
		caption.TextXAlignment = Enum.TextXAlignment.Left
	end
	-- CLAIM : recette actuelle gardée (UIGradient gris, ReadyGradient vert, ClaimLabel, ClaimAlert + Pulse) ; on le replace seulement.
	local claim = find(rewards, "ClaimButton")
	claim.AnchorPoint = Vector2.new(0.5, 1) -- ancré en bas : à 44 px de haut il grandit vers le haut, jamais hors du panneau
	claim.Position = UDim2.fromScale(0.5, 105 / RH)
	claim.Size = UDim2.fromScale(150 / RW, 46 / RH) -- largeur en Scale (pas de rapport fixe)
	local sc = constraint(claim, "UISizeConstraint")
	sc.MinSize = Vector2.new(0, 44)
	sc.MaxSize = Vector2.new(9999, 9999)
	local claimLabel = find(claim, "ClaimLabel")
	if claimLabel then
		text(claimLabel, HEAVY, 12, 40, false)
		claimLabel.Text = if claimLabel.Text == "" then "CLAIM!" else claimLabel.Text
	end
	local unused = find(rewards, "Unused")
	if unused then
		unused.Visible = false
	end
end)

if not DRY_RUN then
	gui:SetAttribute("IndexV4", true)
	CHS:SetWaypoint("ui_index_v4")
end

-- ===== mesures (calculées, sans rendre l'écran) : ce que donnent les textes et boutons aux 5 tailles =====
local SIZES = { { 844, 332 }, { 667, 317 }, { 1024, 710 }, { 1366, 710 }, { 1920, 1022 } }
note("--- Échelle de Root (maquette 840 × 340) et tailles réelles en pixels (plus petit texte de la maquette : 15,5) ---")
for _, s in SIZES do
	local k = math.min(0.99 * s[1] / W, 0.94 * s[2] / H, 1500 / W)
	note(
		string.format(
			"%d × %d : échelle %.3f, Root %d × %d, plus petit texte %.1f px, onglet %.0f px, CLAIM %.0f px, croix %.0f px, ruban de mutation %.0f × %.0f",
			s[1], s[2], k, math.floor(W * k), math.floor(H * k), 15.5 * k, math.max(54 * k, 44), math.max(45 * k, 44), math.max(44 * k, 44), 139 * k, 20 * k
		)
	)
end
print(table.concat(log, "\n"))
return log
