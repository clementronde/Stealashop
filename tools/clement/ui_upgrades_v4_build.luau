--!nonstrict
-- ui_upgrades_v4_build.luau (UPG-001 v4, 13/12 soir) : CONSTRUIT l'écran UI_Upgrades (liste en 3 onglets Defense / Attack / Money) dans
-- StarterGui. Il n'existe dans aucun jeu aujourd'hui (inventaire AUD-002) : le contrôleur UpgradesListController tombe sur son repli gris
-- UI_UpgradesFallback. Planche validée : docs/claude/ui/UPG-001_v4_planche.png ; Figma « Steal a Shop — UI », page Actuel, section 953:4668
-- (téléphone Defense 953:4669, Attack 953:4889, Money 953:5084 ; PC 953:5246, 953:5466, 953:5661). NON LANCÉ à l'écriture.
--
-- À LANCER (exécutant Studio) : Edit, DEV (131580149465482) ou LAB, jamais le TEST ni la PROD.
--   1. DRY_RUN = true (défaut) : l'écran est construit en mémoire, détruit ; la sortie liste les noms, les icônes manquantes, les mesures.
--   2. DRY_RUN = false : sauvegarde de l'éventuel UI_Upgrades existant (ServerStorage/MapBackups/<date>_UI_Upgrades_v4_avant), puis pose de
--      StarterGui.UI_Upgrades (Enabled = false : c'est le contrôleur qui l'allume). Rejouable (remplace la version précédente).
--   3. STYLED = false : version grise (noms et cadres, couleurs de repli, aucune image) ; STYLED = true : habillage. Mêmes noms.
--
-- BASE (tout est cloné de pièces validées, rien d'inventé) : UI_Rewards entier (Root, WindowShadow, Window : fond, contour, Studs, InnerLine ;
-- Header = ruban rose + Title ; CloseButton = la seule croix, 0,70 du ruban ; Tabs = les trois onglets de Rewards, avec Selected et TabAlert ;
-- List et sa ligne Template = ligne de Rewards : dégradé saturé, contour, ClaimButton vert validé, plaque Claimed). Les pages Daily / Gift,
-- LikePopup, LikeDim et UpdateCountdown sont retirés.
--
-- NOMS lus par le code (Contract/UI.luau, UpgradesListController) : Tabs.DefenseTab / AttackTab / MoneyTab (Selected, TabAlert) ;
-- Window.CloseButton ; Window.List (ScrollingFrame) ; List.Template (invisible) avec IconTile.Icon, SkillName, Pips.Pip_1…Pip_5 (Fill),
-- LevelLabel, ValueLabel, BuyButton (PriceLabel, Shade, CashIcon), MaxBadge (MaxLabel), LockedBadge (LockedLabel), BestTag (BestLabel),
-- BestOutline ; List.ComingSoon (ComingSoonLabel). NOUVEAU, non lu : Window.Header.BalanceBox (CashIcon, BalanceLabel), caché.
-- Lignes d'exemple Preview_<Id> (Lock, GlassThickness, GlassRegen, Adrenaline) : le code les cache. Texte : TextScaled + TextWrapped +
-- UITextSizeConstraint (min 11). Tailles en Scale + UIAspectRatioConstraint (ligne 664 × 58 ; écart de 6 px entre lignes = 0,009 de la ligne).

local DRY_RUN = true
local STYLED = true

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local SCREEN = "UI_Upgrades"
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

assert(RunService:IsEdit(), "ui_upgrades_v4_build : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`ui_upgrades_v4_build : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)
local rewards = StarterGui:FindFirstChild("UI_Rewards")
assert(rewards, "ui_upgrades_v4_build : UI_Rewards absent de StarterGui (c'est la base clonée).")

local assets = ReplicatedStorage:FindFirstChild("Assets")
local missing = {}
local FALLBACK_ICON = {
	UI_Icon_Reward_Cash = "rbxassetid://122984746669099",
	-- Icônes de Config/SkillTree (champ Icon, écrit par le code sur les vraies lignes ; ici seulement pour les lignes d'exemple)
	Curtain = "rbxassetid://135129985966759",
	GlassThickness = "rbxassetid://101463818389249",
	GlassRegen = "rbxassetid://126487278824716",
}
local function iconFor(name)
	local found = assets and assets:FindFirstChild(name, true)
	if found and found:IsA("Decal") and found.Texture ~= "" then
		return found.Texture
	end
	if FALLBACK_ICON[name] then
		return FALLBACK_ICON[name]
	end
	if not table.find(missing, name) then
		table.insert(missing, name)
	end
	return ""
end

local work = rewards:Clone()
work.Name = SCREEN
work.Enabled = false
for _, n in { "LikeDim", "LikePopup" } do
	local x = work:FindFirstChild(n)
	if x then
		x:Destroy()
	end
end
local window = work.Root.Window
local header = window.Header
local tabs = work.Root.Tabs
local playtime = window:FindFirstChild("PlaytimePage")
assert(playtime and playtime:FindFirstChild("List"), "ui_upgrades_v4_build : Rewards.Window.PlaytimePage.List introuvable.")

-- Fenêtre : on garde Header, CloseButton, InnerLine, Studs, UIStroke ; on retire les pages -----------------------------------------------
local list = playtime.List
list.Parent = window
for _, n in { "DailyPage", "PlaytimePage", "GiftPage" } do
	local p = window:FindFirstChild(n)
	if p then
		p:Destroy()
	end
end
local countdown = header:FindFirstChild("UpdateCountdown")
if countdown then
	countdown:Destroy()
end
header.Title.Text = "UPGRADES"
list.Name = "List"
list.Position = UDim2.fromScale(8 / 680, 50 / 316)
list.Size = UDim2.fromScale(664 / 680, 250 / 316)
list.ScrollingDirection = Enum.ScrollingDirection.Y
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.CanvasSize = UDim2.new()
list.ScrollBarThickness = 5
list.ZIndex = window.ZIndex + 2

-- Onglets : clones des onglets de Rewards, noms du contrat -----------------------------------------------------------------------------
local TAB_MAP = { { "DailyTab", "DefenseTab", "DEFENSE" }, { "PlaytimeTab", "AttackTab", "ATTACK" }, { "GiftTab", "MoneyTab", "MONEY" } }
for i, def in TAB_MAP do
	local tab = tabs:FindFirstChild(def[1])
	assert(tab, `ui_upgrades_v4_build : {def[1]} absent des onglets de Rewards.`)
	tab.Name = def[2]
	tab.LayoutOrder = i
	local label = tab:FindFirstChild("TabLabel")
	if label then
		label.Text = def[3]
	end
	local icon = tab:FindFirstChild("TabIcon")
	if icon then
		icon.Visible = false
	end
	local selected = tab:FindFirstChild("Selected")
	if selected then
		selected.Visible = (i == 1)
	end
	local alert = tab:FindFirstChild("TabAlert")
	if alert then
		alert.Visible = false
	end
end

-- Ligne Template : la ligne de Rewards (Playtime), noms et positions du contrat UPG-001 ----------------------------------------------------
local ROW_W, ROW_H = 664, 58
local source = list:FindFirstChild("Template")
assert(source, "ui_upgrades_v4_build : Template de la liste de Rewards introuvable.")
local GOLD = Color3.fromRGB(255, 217, 28)

local function put(g, x, y, w, h, pw, ph)
	g.Position = UDim2.fromScale(x / pw, y / ph)
	g.Size = UDim2.fromScale(w / pw, h / ph)
end
local function mk(class, name, parent, props)
	local o = Instance.new(class)
	o.Name = name
	for k, v in props or {} do
		o[k] = v
	end
	o.Parent = parent
	return o
end
local TEXTS = {}
local function text(parent, name, str, x, y, w, h, z, color, align)
	local t = mk("TextLabel", name, parent, {
		BackgroundTransparency = 1,
		Text = str,
		Font = Enum.Font.GothamBlack,
		TextColor3 = color or Color3.new(1, 1, 1),
		TextScaled = true,
		TextWrapped = true,
		TextXAlignment = align or Enum.TextXAlignment.Center,
		ZIndex = z,
	})
	put(t, x, y, w, h, ROW_W, ROW_H)
	mk("UITextSizeConstraint", "UITextSizeConstraint", t, { MinTextSize = 11, MaxTextSize = 100 })
	if STYLED then
		local s = mk("UIStroke", "UIStroke", t, { Color = Color3.new(0, 0, 0), Thickness = 0.09, LineJoinMode = Enum.LineJoinMode.Round })
		pcall(function()
			s.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		end)
	end
	TEXTS[#TEXTS + 1] = { name, h }
	return t
end
local function rename(row, old, new)
	local o = row:FindFirstChild(old)
	if o then
		o.Name = new
	end
	return o
end
local function setText(inst, str, x, y, w, h)
	if inst and inst:IsA("TextLabel") then
		inst.Text = str
		inst.TextScaled = true
		inst.TextWrapped = true
		inst.TextXAlignment = Enum.TextXAlignment.Center
		put(inst, x, y, w, h, ROW_W, ROW_H)
		local c = inst:FindFirstChildOfClass("UITextSizeConstraint") or mk("UITextSizeConstraint", "UITextSizeConstraint", inst)
		c.MinTextSize = 11
		c.MaxTextSize = 100
		TEXTS[#TEXTS + 1] = { inst.Name, h }
	end
end

local function makeRow(name)
	local row = source:Clone()
	row.Name = name
	row.Visible = true
	row.AnchorPoint = Vector2.zero
	row.Position = UDim2.new()
	row.Size = UDim2.fromScale(1, 0)
	for _, c in row:GetChildren() do
		if c.Name == "RaysClip" or c.Name == "Rim" then
			c:Destroy() -- une ligne = dégradé + contour seulement (v4 : trame allégée)
		end
	end
	local z = row.ZIndex
	local ratio = row:FindFirstChildOfClass("UIAspectRatioConstraint") or mk("UIAspectRatioConstraint", "UIAspectRatioConstraint", row)
	ratio.AspectRatio = ROW_W / ROW_H
	ratio.DominantAxis = Enum.DominantAxis.Width
	local studs = row:FindFirstChild("Studs")
	if studs then
		studs.Visible = false -- pas de motif de tenons
	end
	-- Tuile d'icône + Icon
	local tile = mk("Frame", "IconTile", row, { BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.5, BorderSizePixel = 0, ZIndex = z + 1 })
	put(tile, 8, 8, 42, 42, ROW_W, ROW_H)
	mk("UICorner", "UICorner", tile, { CornerRadius = UDim.new(0.12, 0) })
	local icon = row:FindFirstChild("Icon")
	if icon then
		icon.Parent = tile
		icon.AnchorPoint = Vector2.zero
		icon.Position = UDim2.fromScale(3 / 42, 3 / 42)
		icon.Size = UDim2.fromScale(36 / 42, 36 / 42)
		icon.ZIndex = z + 2
	end
	setText(rename(row, "RewardName", "SkillName"), "SKILL", 58, 10, 140, 17)
	setText(rename(row, "Timer", "LevelLabel"), "LV 1/4", 198, 32, 56, 17)
	setText(rename(row, "RewardDesc", "ValueLabel"), "60s → 90s", 300, 13, 150, 32)
	local level = row:FindFirstChild("LevelLabel")
	if level then
		level.BackgroundTransparency = 1
	end
	-- Pastilles de niveau : 5 cases 24 × 12, écart 3, chacune avec un Fill (visible si le niveau est acheté)
	local pips = mk("Frame", "Pips", row, { BackgroundTransparency = 1, ZIndex = z + 2 })
	put(pips, 58, 34.5, 132, 12, ROW_W, ROW_H)
	for i = 1, 5 do
		local pip = mk("Frame", `Pip_{i}`, pips, { BackgroundColor3 = Color3.fromRGB(10, 12, 28), BackgroundTransparency = 0.2, BorderSizePixel = 0, ZIndex = z + 2 })
		put(pip, (i - 1) * 27, 0, 24, 12, 132, 12)
		mk("UICorner", "UICorner", pip, { CornerRadius = UDim.new(0.2, 0) })
		mk("UIStroke", "UIStroke", pip, { Color = Color3.new(1, 1, 1), Thickness = 1, Transparency = 0.2 })
		local fill = mk("Frame", "Fill", pip, { BackgroundColor3 = Color3.fromRGB(120, 255, 90), BorderSizePixel = 0, ZIndex = z + 3, Visible = false })
		fill.Size = UDim2.fromScale(1, 1)
		mk("UICorner", "UICorner", fill, { CornerRadius = UDim.new(0.2, 0) })
	end
	-- BuyButton : le ClaimButton vert validé de Rewards, prix + argent du jeu ; Shade = « trop cher »
	local buy = rename(row, "ClaimButton", "BuyButton")
	if buy then
		put(buy, 514.2, 7, 141.8, 44, ROW_W, ROW_H)
		buy.ZIndex = z + 3
		local price = rename(buy, "ClaimLabel", "PriceLabel")
		if price then
			price.Text = "0"
			price.TextXAlignment = Enum.TextXAlignment.Left
			price.TextScaled = true
			price.TextWrapped = true
			price.AnchorPoint = Vector2.zero
			put(price, 56, 9, 76, 24, 141.8, 44)
			TEXTS[#TEXTS + 1] = { "PriceLabel", 24 * 44 / 44 }
		end
		local cash = mk("ImageLabel", "CashIcon", buy, { BackgroundTransparency = 1, Image = if STYLED then iconFor("UI_Icon_Reward_Cash") else "", ScaleType = Enum.ScaleType.Fit, ZIndex = buy.ZIndex + 6 })
		put(cash, 6, 2, 46, 40, 141.8, 44)
		local shade = buy:FindFirstChild("Shade")
		if shade then
			shade.Visible = false
		end
		local ready = buy:FindFirstChild("ReadyOutline")
		if ready then
			ready.Visible = false
		end
	end
	-- MaxBadge : la plaque grise « Claimed » de Rewards, « MAX »
	local maxBadge = rename(row, "Claimed", "MaxBadge")
	if maxBadge then
		put(maxBadge, 514.2, 7, 141.8, 44, ROW_W, ROW_H)
		maxBadge.Visible = false
		maxBadge.ZIndex = z + 3
		local content = maxBadge:FindFirstChild("Content")
		local lab = content and content:FindFirstChildOfClass("TextLabel")
		if lab then
			lab.Name = "MaxLabel"
			lab.Text = "MAX"
		end
		local check = maxBadge:FindFirstChild("BigCheck")
		if check then
			check.Visible = false
		end
	end
	-- LockedBadge : voile sombre sur la ligne, motif écrit par le code
	local locked = mk("Frame", "LockedBadge", row, { BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.35, BorderSizePixel = 0, ZIndex = z + 6, Visible = false })
	locked.Size = UDim2.fromScale(1, 1)
	mk("UICorner", "UICorner", locked, { CornerRadius = UDim.new(0.1, 0) })
	local lockedLabel = text(locked, "LockedLabel", "SOON", 60, 10, 544, 38, z + 7)
	lockedLabel.Parent = locked
	put(lockedLabel, 0.09 * ROW_W, 10, 0.82 * ROW_W, 38, ROW_W, ROW_H)
	-- BEST : étiquette dorée + contour doré (une seule ligne par onglet, choisie par le code)
	local best = mk("Frame", "BestTag", row, { BackgroundColor3 = GOLD, BorderSizePixel = 0, ZIndex = z + 8, Visible = false })
	put(best, 8, -8, 44, 16, ROW_W, ROW_H)
	mk("UICorner", "UICorner", best, { CornerRadius = UDim.new(0.25, 0) })
	local bestLabel = mk("TextLabel", "BestLabel", best, { BackgroundTransparency = 1, Text = "BEST", Font = Enum.Font.GothamBlack, TextColor3 = Color3.fromRGB(40, 20, 0), TextScaled = true, TextWrapped = true, ZIndex = z + 9 })
	bestLabel.Size = UDim2.fromScale(1, 1)
	mk("UITextSizeConstraint", "UITextSizeConstraint", bestLabel, { MinTextSize = 11, MaxTextSize = 100 })
	local outline = mk("Frame", "BestOutline", row, { BackgroundTransparency = 1, ZIndex = z + 7, Visible = false })
	outline.Size = UDim2.fromScale(1, 1)
	mk("UICorner", "UICorner", outline, { CornerRadius = UDim.new(0.1, 0) })
	mk("UIStroke", "UIStroke", outline, { Color = GOLD, Thickness = 2 })
	return row
end

-- Contenu de la liste ------------------------------------------------------------------------------------------------------------------
for _, c in list:GetChildren() do
	if c:IsA("GuiObject") then
		c:Destroy()
	end
end
local layout = list:FindFirstChildOfClass("UIListLayout") or mk("UIListLayout", "UIListLayout", list)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 6)
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center

local template = makeRow("Template")
template.Visible = false
template.LayoutOrder = 0
template.Parent = list
local PREVIEWS = {
	{ "Preview_Curtain", "LOCK TIME", "LV 1/4", "60s → 90s", "1.8M", 1, "Curtain", false, false },
	{ "Preview_GlassThickness", "DOOR HP", "LV 2/5", "38 → 42 HP", "7.7M", 2, "GlassThickness", true, false },
	{ "Preview_GlassRegen", "DOOR REPAIR", "LV 1/5", "3 → 4 %/s", "3.5K", 1, "GlassRegen", false, false },
	{ "Preview_Adrenaline", "ADRENALINE", "LV 1/5", "+25% → +30%", "2.6K", 1, "ICON_SKILL_Adrenaline", false, true },
}
for i, p in PREVIEWS do
	local row = makeRow(p[1])
	row.LayoutOrder = i
	row.SkillName.Text = p[2]
	row.LevelLabel.Text = p[3]
	row.ValueLabel.Text = p[4]
	row.BuyButton.PriceLabel.Text = p[5]
	for k = 1, p[6] do
		row.Pips[`Pip_{k}`].Fill.Visible = true
	end
	local pip5 = row.Pips.Pip_5
	if string.find(p[3], "/4") then
		pip5.Visible = false
	end
	row.BuyButton.Shade.Visible = p[8]
	row.BestTag.Visible = p[9]
	row.BestOutline.Visible = p[9]
	local icon = row.IconTile:FindFirstChild("Icon")
	if icon and STYLED then
		icon.Image = iconFor(p[7])
	end
	row.Parent = list
end
-- ComingSoon : cadre « MORE UPGRADES COMING SOON » sous les lignes des onglets courts (montré par le code)
local soon = mk("Frame", "ComingSoon", list, { BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.5, BorderSizePixel = 0, LayoutOrder = 999, Visible = false, ZIndex = list.ZIndex + 1 })
soon.Size = UDim2.fromScale(1, 0)
mk("UIAspectRatioConstraint", "UIAspectRatioConstraint", soon, { AspectRatio = ROW_W / ROW_H, DominantAxis = Enum.DominantAxis.Width })
mk("UICorner", "UICorner", soon, { CornerRadius = UDim.new(0.1, 0) })
mk("UIStroke", "UIStroke", soon, { Color = Color3.new(1, 1, 1), Thickness = 1.5, Transparency = 0.4 })
text(soon, "ComingSoonLabel", "MORE UPGRADES COMING SOON", 0.08 * ROW_W, 12, 0.84 * ROW_W, 34, soon.ZIndex + 1)

-- Solde dans l'en-tête (maquette v3) : cadre caché, nom nouveau, jamais écrit par le code aujourd'hui
local balance = mk("Frame", "BalanceBox", header, { BackgroundTransparency = 1, Visible = false, ZIndex = header.ZIndex + 3 })
put(balance, 527, 10, 99, 32, 700, 52)
local bIcon = mk("ImageLabel", "CashIcon", balance, { BackgroundTransparency = 1, Image = if STYLED then iconFor("UI_Icon_Reward_Cash") else "", ScaleType = Enum.ScaleType.Fit, ZIndex = balance.ZIndex })
put(bIcon, 9.5, 1, 34, 30, 99, 32)
local bLabel = mk("TextLabel", "BalanceLabel", balance, { BackgroundTransparency = 1, Text = "0", Font = Enum.Font.GothamBlack, TextColor3 = Color3.new(1, 1, 1), TextScaled = true, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = balance.ZIndex })
put(bLabel, 47, 6, 48, 20, 99, 32)
mk("UITextSizeConstraint", "UITextSizeConstraint", bLabel, { MinTextSize = 11, MaxTextSize = 100 })

-- Rapport -----------------------------------------------------------------------------------------------------------------------------
print(`[UPG-001 build] {if DRY_RUN then "DRY_RUN, rien n'est écrit" else "écriture"} ; STYLED = {STYLED} ; place {game.PlaceId}`)
print("[UPG-001 build] noms : Tabs.DefenseTab/AttackTab/MoneyTab(Selected, TabAlert) ; Window.CloseButton ; Window.List ; List.Template(IconTile.Icon, SkillName, Pips.Pip_1…5.Fill, LevelLabel, ValueLabel, BuyButton(PriceLabel, Shade, CashIcon), MaxBadge.MaxLabel, LockedBadge.LockedLabel, BestTag.BestLabel, BestOutline) ; List.ComingSoon.ComingSoonLabel ; Header.BalanceBox (nouveau, caché)")
print(`[UPG-001 build] icônes introuvables ({#missing}) : {table.concat(missing, ", ")}`)
local minBox, minName = math.huge, ""
for _, t in TEXTS do
	if t[2] < minBox then
		minBox, minName = t[2], t[1]
	end
end
-- Échelle de la ligne : la fenêtre de Rewards garde son rapport ; 664 unités de liste = 0,72 de la largeur de l'écran à 844 (Root 0,963 de large, Window 0,837, List 0,976)
for _, size in { { 844, 332 }, { 667, 317 }, { 1024, 710 }, { 1366, 710 }, { 1920, 1022 } } do
	local listPx = size[1] * 0.963 * 0.837 * 0.976
	local s = math.min(listPx, size[2] * 1.65 * 0.78) / ROW_W
	print(`[UPG-001 build] {size[1]}×{size[2]} : liste ≈ {math.floor(listPx)} px de large (au plus), ligne ≈ {math.floor(ROW_H * s)} px, bouton de prix ≈ {math.floor(44 * s)} px, plus petite zone de texte « {minName} » ≈ {string.format("%.1f", minBox * s)} px (à lire sur les captures de l'exécutant)`)
end
if DRY_RUN then
	work:Destroy()
	print("[UPG-001 build] DRY_RUN : rien n'a été posé.")
	return
end

local previous = StarterGui:FindFirstChild(SCREEN)
if previous then
	local root = ServerStorage:FindFirstChild("MapBackups") or mk("Folder", "MapBackups", ServerStorage)
	local folderName = `{os.date("!%Y-%m-%d")}_UI_Upgrades_v4_avant`
	local old = root:FindFirstChild(folderName)
	if old then
		old:Destroy()
	end
	local folder = mk("Folder", folderName, root)
	previous:Clone().Parent = folder
	previous:Destroy()
	print(`[UPG-001 build] sauvegarde : ServerStorage/MapBackups/{folderName}`)
end
work.Parent = StarterGui
print("[UPG-001 build] UI_Upgrades posé (Enabled = false). À faire : captures aux 5 tailles, ligne dans docs/claude/journal-studio.md.")
