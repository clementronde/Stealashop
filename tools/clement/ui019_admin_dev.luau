--!nonstrict
-- ui019_admin_dev.luau (UI-019, « Mise en place dans le DEV (13/12) » : le panneau Admin v5/v6 validé n'avait jamais été posé).
-- À lancer en Edit par l'exécutant Studio, dans le DEV (ou le LAB), jamais le TEST ni la PROD. NON LANCÉ à l'écriture.
-- Maquette Figma « Steal a Shop — UI », page Actuel, section « UI-019 DEV (13/12) » (téléphone et PC) + sections v5 et v6.
--
-- Ce que le script fait, dans cet ordre (chaque phase est isolée par pcall et dite dans le rapport ; rejouable : tout est
-- cherché par nom avant d'être créé, jamais dupliqué ; aucun nom du contrat n'est changé, aucun script n'est posé) :
--   1. En-tête   : titre ADMIN PANEL en Luckiest Guy ; croix = clone de celle des récompenses (UI_Rewards) ; couronne, pastille
--                  ADMIN et ancienne pastille masquées ; ContextBar (EnvLabel, TargetAvatar, TargetNameLabel) dans l'en-tête,
--                  à gauche de la croix, sans recouvrir le titre.
--   2. Onglets   : colonne de gauche refaite en clones des boutons validés du HUD (Index bleu, Boutique vert ; RESET rose),
--                  44 px de haut, attribut Page, anneau or TabSelected ; ordre PLAYERS, STATS, GIVE, EVENTS, TELEPORT, ABUSE,
--                  THEMES, ANNOUNCE, POLLS, TITLES, RESET. BaseTab reste mais caché (ses lignes sont dans STATS).
--   3. Zones de texte (STATS, BASE, GIVE) : libellé au-dessus, exemple grisé (PlaceholderText), cadre visible, unité (« $ », « SPD »,
--                  « lvl »), bouton validé à droite ; BaseSection reçoit <Ligne>MinusButton, <Ligne>PlusButton, <Ligne>LevelLabel
--                  (Treadmill, ShopLevel, Rayons) ; BenchRow et StrengthRow (retirés du jeu) sont cachés.
--   4. ABUSE     : AdminAbuseSection refaite SANS chevauchement : une ligne par boost (RowIcon, EntryName, RowFactorBox « × »,
--                  RowMinutesBox « min »), en-têtes de colonnes, ScopeThisButton / ScopeAllButton, LaunchAllButton, StopAllButton.
--   5. THEMES    : ThemesSection (ThemesTitle, ScopeThis/All, ThemeList + Template).
--   6. ANNOUNCE  : AnnounceSection (AnnounceTitle, AnnounceBox, AnnounceCount, SecondsBox « s », ScopeThis/All, SendAllButton).
--   7. POLLS     : PollsSection (PollQuestionBox, AnswerBox1..4, PollDurationList, LaunchPollButton, PollResultList, EndPollButton).
--   8. TITLES    : TargetBoostSection (MegaLuck/MegaLock/MegaForce, ClearBoostsButton, TitleList, GiveTitleButton, RemoveTitleButton,
--                  WeeklyList).
--   9. RESET     : ResetList (Template : EntryName, ResetItemButton rose) dans DangerSection ; ResetConfirm (ConfirmText, ConfirmBox,
--                  ConfirmButton vert, CancelButton rose) ; ConfirmScrim et ConfirmDialog (DialogTitle, DialogText, DialogNoButton,
--                  DialogYesButton) de la v6.
--   9b. GIVE : AuraKindButton caché (plus d'aura, nom gardé), boutons restants sans trou ; tout autre texte « aura » signalé.
--  10. Passe générale : tous les titres de section (SectionTitle, *Title) en gros mot dégradé or à contour encre arrondi ; tous
--                  les TextBox restants avec cadre visible ; tout bouton restant d'une section (hors Template) remplacé par un
--                  clone du bouton validé de sa couleur (vert, bleu pour KindButton et Scope, rose pour reset / stop / remove).
--  11. Listes anciennes (13/12, retour de Clément) : ChoiceList et MutationList (GIVE), EventList (EVENTS), ZoneList (TELEPORT) passent
--                  de défilement horizontal (carte « Gold Cha… » coupée) à une grille verticale de 2 colonnes, cartes entières de 44 px ;
--                  mêmes noms, Template refait en carte verte (gardé tel quel s il contient autre chose que EntryName et Selected).
--  12. Root : UISizeConstraint.MinSize 560 × 300 (au lieu de 560 × 320 qui dépassait de 3 px l écran de 667 × 317).
-- Non traités (restent gris, construits par le code en secours) : ForceSection, RollSection. UI_AnnounceChat : script à part
-- (ui_announce_chat.luau).
--
-- Constantes : DRY_RUN = true (rien n'écrit, le script dit ce qu'il ferait).
-- Sauvegarde : ServerStorage/MapBackups/<date>_UI_admin_dev (UI_Admin entier).
-- Après le lancement : l'exécutant mesure aux 5 tailles (844 × 332, 667 × 317, 1024 × 710, 1366 × 710, 1920 × 1022) : TextBounds,
-- TextFits, chevauchements, boutons ≥ 44 px, puis captures sur une copie _PHONE_CLAUDE (détruite aussitôt).

local DRY_RUN = true

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")

assert(RunService:IsEdit(), "ui019_admin_dev : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`ui019_admin_dev : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

local admin = StarterGui:FindFirstChild("UI_Admin")
assert(admin, "ui019_admin_dev : UI_Admin absent de StarterGui.")
local root = admin:FindFirstChild("Root")
local body = admin:FindFirstChild("Body", true)
local tabs = admin:FindFirstChild("Tabs", true)
local header = admin:FindFirstChild("Header", true)
assert(root and body and tabs and header, "ui019_admin_dev : Root, Body, Tabs ou Header absent de UI_Admin.")

-- Boutons validés à cloner (StarterGui.UI_HUD.LeftRail) et croix des récompenses.
local hudGui = StarterGui:FindFirstChild("UI_HUD")
local rail = if hudGui then hudGui:FindFirstChild("LeftRail", true) else nil
local SRC = {
	blue = rail and rail:FindFirstChild("IndexButton"),
	green = rail and rail:FindFirstChild("RobuxShopButton"),
	rose = rail and rail:FindFirstChild("SkillTreeButton"),
}
local rewardsGui = StarterGui:FindFirstChild("UI_Rewards")
local rewardsClose = if rewardsGui then rewardsGui:FindFirstChild("CloseButton", true) else nil
assert(SRC.blue and SRC.green and SRC.rose, "ui019_admin_dev : boutons validés du HUD introuvables (UI_HUD.LeftRail : IndexButton, RobuxShopButton, SkillTreeButton).")

local PLAN = {
	"1 en-tête : titre Luckiest Guy, croix des récompenses, ContextBar dans l'en-tête",
	"2 onglets : clones des boutons validés, 44 px, Page, TabSelected",
	"3 zones de texte STATS / BASE / GIVE : libellé, exemple, cadre, unité, bouton validé ; Minus/Plus/LevelLabel",
	"4 ABUSE sans chevauchement : lignes RowFactorBox / RowMinutesBox, colonnes, Scope, Launch, Stop",
	"5 THEMES   6 ANNOUNCE   7 POLLS   8 TITLES   9 RESET + ResetConfirm + ConfirmDialog",
	"10 passe générale : titres en gros mot dégradé, champs encadrés, boutons validés",
	"11 ChoiceList, MutationList, EventList, ZoneList : grille verticale de 2 colonnes, cartes entières, plus de défilement horizontal",
	"12 Root : taille minimale 560 × 300 (560 × 320 dépassait de 3 px à 667 × 317)",
}
print(`[UI-019 admin DEV] {if DRY_RUN then "DRY_RUN, rien n'est écrit" else "écriture"} ; place {game.PlaceId}`)
for _, line in PLAN do
	print("  " .. line)
end
for _, name in { "ThemesSection", "AnnounceSection", "PollsSection", "TargetBoostSection", "ContextBar", "ResetConfirm", "ConfirmDialog" } do
	print(`  {name} : {if admin:FindFirstChild(name, true) then "existe" else "à créer"}`)
end
print(`  croix des récompenses : {if rewardsClose then "trouvée (UI_Rewards)" else "INTROUVABLE : la croix actuelle reste"}`)
if DRY_RUN then
	return
end

-- Sauvegarde ------------------------------------------------------------------------------------------------------------
local backups = ServerStorage:FindFirstChild("MapBackups") or Instance.new("Folder")
backups.Name = "MapBackups"
backups.Parent = ServerStorage
local folderName = `{os.date("!%Y-%m-%d")}_UI_admin_dev`
local previous = backups:FindFirstChild(folderName)
if previous then
	previous:Destroy()
end
local backup = Instance.new("Folder")
backup.Name = folderName
backup.Parent = backups
admin:Clone().Parent = backup

-- Style (tons du projet, comme les maquettes) ---------------------------------------------------------------------------
local FONT = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal)
local INK = Color3.fromRGB(27, 27, 36)
local GOLD = Color3.fromRGB(255, 217, 28)
local WHITE = Color3.new(1, 1, 1)
local FIELD_BG = Color3.fromRGB(12, 14, 21)
local FIELD_STROKE = Color3.fromRGB(112, 133, 189) -- cadre visible
local PLACEHOLDER = Color3.fromRGB(128, 143, 173) -- exemple grisé
local CAPTION = Color3.fromRGB(199, 214, 255)
local UNIT_FILL = Color3.fromRGB(38, 48, 79)
local CARD_TOP = Color3.fromRGB(31, 107, 62)
local CARD_BOT = Color3.fromRGB(18, 58, 34)
local ROW_H = 44 -- px : boutons et champs de 44 px au moins
local CAP_H = 18 -- px : libellé d'un champ (13 px)

local function new(class, name, parent, props)
	local made = Instance.new(class)
	made.Name = name
	for key, value in props or {} do
		made[key] = value
	end
	made.Parent = parent
	return made
end

-- trouve (enfant direct) ou crée
local function child(parent, class, name, props)
	local found = parent:FindFirstChild(name)
	if found and not found:IsA(class) then
		found:Destroy()
		found = nil
	end
	if not found then
		found = new(class, name, parent)
	end
	for key, value in props or {} do
		found[key] = value
	end
	return found
end

local function clearKind(parent, ...)
	for _, c in parent:GetChildren() do
		for _, class in { ... } do
			if c:IsA(class) then
				c:Destroy()
				break
			end
		end
	end
end

local function stroke(parent, thickness, color, scaled)
	clearKind(parent, "UIStroke")
	local s = new("UIStroke", "UIStroke", parent, {
		Color = color,
		Thickness = thickness,
		LineJoinMode = Enum.LineJoinMode.Round,
		ApplyStrokeMode = if parent:IsA("GuiButton") or parent:IsA("TextBox") or parent:IsA("Frame") then Enum.ApplyStrokeMode.Border else Enum.ApplyStrokeMode.Contextual,
	})
	if parent:IsA("TextLabel") then
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	end
	s.StrokeSizingMode = if scaled then Enum.StrokeSizingMode.ScaledSize else Enum.StrokeSizingMode.FixedSize
	return s
end

local function textConstraint(label, min, max)
	local c = child(label, "UITextSizeConstraint", "UITextSizeConstraint")
	c.MinTextSize = min
	c.MaxTextSize = max
end

local function gradient(parent, top, bottom)
	clearKind(parent, "UIGradient")
	new("UIGradient", "UIGradient", parent, { Color = ColorSequence.new(top, bottom), Rotation = 90 })
end

-- Texte -------------------------------------------------------------------------------------------------------------------
-- libellé de champ ou sous-titre : 13 px, Montserrat Black, majuscules (une taille par rôle)
local function caption(parent, name, str, pos, size, color)
	local l = child(parent, "TextLabel", name, {
		BackgroundTransparency = 1,
		FontFace = FONT,
		Text = str,
		TextColor3 = color or CAPTION,
		TextScaled = true,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = pos or UDim2.new(),
		Size = size or UDim2.new(1, 0, 0, CAP_H),
	})
	textConstraint(l, 12, 13)
	return l
end

-- gros mot : dégradé or, contour encre arrondi (ScaledSize ≈ 0,09), Montserrat Heavy
local function styleTitle(label, str)
	label.FontFace = FONT
	label.BackgroundTransparency = 1
	label.TextColor3 = WHITE
	label.TextScaled = true
	label.TextWrapped = true
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Size = UDim2.new(1, 0, 0, 30)
	if str then
		label.Text = str
	end
	textConstraint(label, 14, 22)
	stroke(label, 0.09, INK, true)
	gradient(label, Color3.fromRGB(255, 232, 110), Color3.fromRGB(255, 184, 0))
end

local function title(parent, name, str, order)
	local l = child(parent, "TextLabel", name, { LayoutOrder = order })
	styleTitle(l, str)
	return l
end

-- Boutons validés ---------------------------------------------------------------------------------------------------------
local function setLabel(btn, str)
	for _, d in btn:GetDescendants() do
		if d:IsA("TextLabel") and (d.Name == "Label" or d.Name == "LabelShadow") then
			d.Text = str
		end
	end
end

local function ring(parent, name)
	local r = child(parent, "Frame", name, {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.new(0, -3, 0, -3),
		Size = UDim2.new(1, 6, 1, 6),
		ZIndex = 30,
		Visible = false,
	})
	stroke(r, 3, GOLD, false)
	return r
end

-- Clone d'un bouton validé : on ne change que le texte (et l'icône cachée ici, un onglet n'en a pas) ; hauteur fixe.
local function hudButton(kind, name, str, parent, props)
	local b = SRC[kind]:Clone()
	b.Name = name
	for _, c in b:GetChildren() do
		if c:IsA("UIAspectRatioConstraint") then
			c:Destroy()
		end
	end
	for _, hidden in { "IndexAlert", "Icon", "BurstImg" } do
		local x = b:FindFirstChild(hidden)
		if x then
			x.Visible = false
		end
	end
	b.Text = ""
	b.Visible = true
	-- icône cachée : le libellé prend toute la largeur du bouton (il restait à droite, 10 px sur 44 px de haut) ; 11 à 18 px (13/12)
	for _, n in { "Label", "LabelShadow" } do
		local t = b:FindFirstChild(n)
		if t and t:IsA("TextLabel") then
			t.AnchorPoint = Vector2.new(0.5, 0.5)
			t.Size = UDim2.fromScale(0.86, 0.62)
			t.Position = UDim2.fromScale(0.5, if n == "Label" then 0.5 else 0.53)
			t.TextXAlignment = Enum.TextXAlignment.Center
			t.TextYAlignment = Enum.TextYAlignment.Center
			local c = t:FindFirstChildOfClass("UITextSizeConstraint") or Instance.new("UITextSizeConstraint")
			c.MinTextSize = 11
			c.MaxTextSize = 18
			c.Parent = t
		end
	end
	b:SetAttribute("UI019Clone", true)
	b:SetAttribute("UI019Kind", kind)
	for key, value in props or {} do
		b[key] = value
	end
	setLabel(b, str)
	b.Parent = parent
	return b
end

-- Le bouton `name` cherché dans `scope` (toute profondeur) : déjà un clone, on le remet en place ; sinon l'ancien est
-- remplacé, et un anneau `Selected` est ajouté s'il en avait un.
local function ensureButton(scope, name, str, kind, parent, props)
	local old = scope:FindFirstChild(name, true)
	if old and old:GetAttribute("UI019Clone") then
		old.Parent = parent
		for key, value in props or {} do
			old[key] = value
		end
		setLabel(old, str)
		return old
	end
	local hadSelected = old ~= nil and old:FindFirstChild("Selected") ~= nil
	if old then
		old:Destroy()
	end
	local b = hudButton(kind, name, str, parent, props)
	if hadSelected or name:match("^Scope") then
		ring(b, "Selected")
	end
	return b
end

-- Champs ------------------------------------------------------------------------------------------------------------------
-- cadre visible, exemple grisé, unité à droite (ou « × » à gauche si o.side = "left")
local function dressBox(box, o)
	o = o or {}
	clearKind(box, "UIStroke", "UICorner", "UIPadding", "UITextSizeConstraint")
	box.BackgroundColor3 = FIELD_BG
	box.BackgroundTransparency = 0
	box.BorderSizePixel = 0
	box.TextColor3 = WHITE
	box.PlaceholderColor3 = PLACEHOLDER
	box.FontFace = FONT
	box.ClearTextOnFocus = false
	box.TextXAlignment = Enum.TextXAlignment.Left
	if o.placeholder then
		box.PlaceholderText = o.placeholder
	end
	if o.multi then
		box.MultiLine = true
		box.TextWrapped = true
		box.TextScaled = false
		box.TextSize = 16
		box.TextYAlignment = Enum.TextYAlignment.Top
	else
		box.TextScaled = true
		box.TextWrapped = true
		box.TextYAlignment = Enum.TextYAlignment.Center
		textConstraint(box, 12, 18)
	end
	new("UICorner", "UICorner", box, { CornerRadius = UDim.new(0, 4) })
	stroke(box, 2, FIELD_STROKE, false)
	local chip = box:FindFirstChild("UnitLabel")
	if chip then
		chip:Destroy()
	end
	local left, right = 12, 12
	if o.unit then
		local w = if o.side == "left" then 34 else math.max(40, 14 * #o.unit + 14)
		if o.side == "left" then
			left = w + 10
		else
			right = w + 10
		end
		local c = new("TextLabel", "UnitLabel", box, {
			BackgroundColor3 = UNIT_FILL,
			BorderSizePixel = 0,
			FontFace = FONT,
			Text = o.unit,
			TextColor3 = GOLD,
			TextScaled = true,
			AnchorPoint = if o.side == "left" then Vector2.new(0, 0.5) else Vector2.new(1, 0.5),
			-- le UIPadding de la boîte décale aussi ses enfants : on le compense pour que la pastille reste au bord (13/12)
			Position = if o.side == "left" then UDim2.new(0, 5 - left, 0.5, 0) else UDim2.new(1, right - 5, 0.5, 0),
			Size = UDim2.new(0, w, 1, -10),
			ZIndex = 3,
		})
		textConstraint(c, 12, if o.unit == "×" then 22 else 16)
		new("UICorner", "UICorner", c, { CornerRadius = UDim.new(0, 3) })
	end
	local pad = new("UIPadding", "UIPadding", box)
	pad.PaddingLeft = UDim.new(0, left)
	pad.PaddingRight = UDim.new(0, right)
	pad.PaddingTop = UDim.new(0, 7)
	pad.PaddingBottom = UDim.new(0, 7)
	box:SetAttribute("UI019Dressed", true)
end

-- Une ligne = libellé au-dessus + champ (+ bouton validé à droite) ; hauteur 18 + 4 + 44.
local function fieldRow(parent, order, o)
	local r = child(parent, "Frame", o.row or (o.box .. "Row"), {
		BackgroundTransparency = 1,
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, CAP_H + 4 + ROW_H),
		AutomaticSize = Enum.AutomaticSize.None,
	})
	clearKind(r, "UIListLayout", "UIGridLayout")
	caption(r, o.box .. "Caption", o.caption)
	local wide = if o.btn then UDim2.new(0.58, 0, 0, ROW_H) else UDim2.new(o.width or 1, 0, 0, ROW_H)
	local box = child(r, "TextBox", o.box, { Position = UDim2.new(0, 0, 0, CAP_H + 4), Size = wide, Text = "" })
	dressBox(box, o)
	if o.btn then
		ensureButton(r, o.btn, o.btnText, o.kind or "green", r, {
			Position = UDim2.new(0.6, 0, 0, CAP_H + 4),
			Size = UDim2.new(0.4, 0, 0, ROW_H),
		})
	end
	return r
end

-- Sections ----------------------------------------------------------------------------------------------------------------
local abuse = body:FindFirstChild("AdminAbuseSection")
local function section(name, order)
	local s = child(body, "Frame", name, { LayoutOrder = order })
	s.BackgroundColor3 = if abuse then abuse.BackgroundColor3 else Color3.fromRGB(31, 31, 42)
	s.BackgroundTransparency = 0
	s.BorderSizePixel = 0
	s.Size = UDim2.new(1, -12, 0, 0)
	s.AutomaticSize = Enum.AutomaticSize.Y
	s.Visible = if abuse then abuse.Visible else true
	local list = child(s, "UIListLayout", "UIListLayout")
	list.Padding = UDim.new(0, 8)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	if not s:FindFirstChildOfClass("UIPadding") then
		local model = if abuse then abuse:FindFirstChildOfClass("UIPadding") else nil
		if model then
			model:Clone().Parent = s
		else
			local p = new("UIPadding", "UIPadding", s)
			p.PaddingLeft, p.PaddingRight, p.PaddingTop, p.PaddingBottom = UDim.new(0, 10), UDim.new(0, 10), UDim.new(0, 10), UDim.new(0, 10)
		end
	end
	return s
end

-- Une liste verticale ou en grille ; son Template (carte verte, EntryName, anneau Selected) est refait à chaque lancement.
local function listFrame(parent, name, order, grid)
	local f = child(parent, "Frame", name, {
		BackgroundTransparency = 1,
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	})
	clearKind(f, "UIListLayout", "UIGridLayout")
	if grid then
		new("UIGridLayout", "UIGridLayout", f, {
			CellSize = UDim2.new(grid, 0, 0, ROW_H),
			CellPadding = UDim2.new(0.02, 0, 0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		})
	else
		new("UIListLayout", "UIListLayout", f, { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
	end
	local old = f:FindFirstChild("Template")
	if old then
		old:Destroy()
	end
	return f
end

local function entryName(parent, size, pos)
	local l = new("TextLabel", "EntryName", parent, {
		BackgroundTransparency = 1,
		FontFace = FONT,
		TextColor3 = WHITE,
		TextScaled = true,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "NAME",
		Position = pos or UDim2.new(),
		Size = size or UDim2.fromScale(1, 1),
	})
	textConstraint(l, 12, 18)
	stroke(l, 0.09, INK, true)
	return l
end

-- Carte verte à dégradé, contour encre, anneau or Selected : le Template cliquable d'une liste.
local function cardTemplate(list, height, pad)
	local t = new("TextButton", "Template", list, {
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = WHITE,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, height or ROW_H + 8),
		Visible = false,
	})
	gradient(t, CARD_TOP, CARD_BOT)
	new("UICorner", "UICorner", t, { CornerRadius = UDim.new(0, 4) })
	stroke(t, 3, INK, false)
	ring(t, "Selected")
	t:SetAttribute("UI019", true)
	return t
end

local function inCard(card, frac)
	return entryName(card, UDim2.new(frac or 1, -20, 1, 0), UDim2.new(0, 10, 0, 0))
end

local function scopeRow(sec, order)
	local r = child(sec, "Frame", "ScopeRow", {
		BackgroundTransparency = 1,
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, ROW_H),
	})
	clearKind(r, "UIListLayout")
	local this = ensureButton(admin, "ScopeThisButton", "THIS SERVER", "blue", r, { Position = UDim2.new(0, 0, 0, 0), Size = UDim2.new(0.49, 0, 1, 0) })
	ensureButton(admin, "ScopeAllButton", "ALL SERVERS", "blue", r, { Position = UDim2.new(0.51, 0, 0, 0), Size = UDim2.new(0.49, 0, 1, 0) })
	-- THIS SERVER par défaut : le code allume l'anneau `Selected`
	local sel = this:FindFirstChild("Selected")
	if sel then
		sel.Visible = true
	end
	return r
end

local function hint(parent, name, str, order)
	local l = caption(parent, name, str, nil, UDim2.new(1, 0, 0, 32), WHITE)
	l.LayoutOrder = order
	return l
end

local function readText(btn, fallback)
	local label = btn:FindFirstChild("Label")
	if label and label:IsA("TextLabel") and label.Text ~= "" then
		return label.Text
	end
	return if btn:IsA("TextButton") and btn.Text ~= "" then btn.Text else fallback
end

-- Phases ------------------------------------------------------------------------------------------------------------------
local report = {}
local function phase(label, fn)
	local ok, err = pcall(fn)
	table.insert(report, `{if ok then "OK   " else "ECHEC"} {label}{if ok then "" else " : " .. tostring(err)}`)
end

-- 1. En-tête : titre, croix des récompenses, ContextBar (jamais par-dessus le titre) -----------------------------------------
phase("1 en-tête", function()
	for _, n in { "CrownIcon", "AdminBadge", "TargetChip" } do
		local x = header:FindFirstChild(n)
		if x then
			x.Visible = false
		end
	end
	local t = header:FindFirstChild("Title")
	if t then
		t.FontFace = Font.fromEnum(Enum.Font.LuckiestGuy) -- les titres de fenêtre : Luckiest Guy
		t.TextColor3 = WHITE
		t.TextScaled = true
		t.TextWrapped = true
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.AnchorPoint = Vector2.new(0, 0.5)
		t.Position = UDim2.new(0, 16, 0.5, 0)
		t.Size = UDim2.new(0.4, 0, 0, 44)
		textConstraint(t, 18, 40)
		stroke(t, 0.09, INK, true)
	end
	local old = header:FindFirstChild("CloseButton")
	if rewardsClose and old and not old:GetAttribute("UI019Clone") then
		local c = rewardsClose:Clone()
		c.Name = "CloseButton"
		c:SetAttribute("UI019Clone", true)
		for _, k in c:GetChildren() do
			if k:IsA("UIAspectRatioConstraint") then
				k:Destroy()
			elseif k:IsA("UISizeConstraint") then
				k.MinSize = Vector2.new(44, 44)
				k.MaxSize = Vector2.new(52, 52)
			end
		end
		c.AnchorPoint = Vector2.new(1, 0.5)
		c.Position = UDim2.new(1, -10, 0.5, 0)
		c.Size = UDim2.fromOffset(44, 44)
		c.ZIndex = 10
		c.Visible = true
		old:Destroy()
		c.Parent = header
	end
	local bar = child(header, "Frame", "ContextBar", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -66, 0.5, 0),
		Size = UDim2.new(0.5, -80, 0, 32),
		ZIndex = 5,
	})
	clearKind(bar, "UIListLayout")
	new("UIListLayout", "UIListLayout", bar, {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
	local env = child(bar, "Frame", "EnvChip", { BackgroundColor3 = Color3.fromRGB(185, 28, 28), BorderSizePixel = 0, Size = UDim2.fromOffset(54, 28), LayoutOrder = 1 })
	child(env, "UICorner", "UICorner").CornerRadius = UDim.new(0, 4)
	stroke(env, 2, INK, false)
	local envLabel = child(env, "TextLabel", "EnvLabel", {
		BackgroundTransparency = 1, FontFace = FONT, Text = "DEV", TextColor3 = WHITE, TextScaled = true, Size = UDim2.fromScale(1, 1),
	})
	textConstraint(envLabel, 12, 13)
	local who = child(bar, "Frame", "TargetContext", { BackgroundColor3 = FIELD_BG, BorderSizePixel = 0, Size = UDim2.fromOffset(128, 32), LayoutOrder = 2 })
	child(who, "UICorner", "UICorner").CornerRadius = UDim.new(0, 4)
	stroke(who, 2, FIELD_STROKE, false)
	local av = child(who, "ImageLabel", "TargetAvatar", {
		BackgroundColor3 = UNIT_FILL, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 4, 0.5, 0), Size = UDim2.fromOffset(24, 24),
	})
	child(av, "UICorner", "UICorner").CornerRadius = UDim.new(0.5, 0)
	local nameLabel = child(who, "TextLabel", "TargetNameLabel", {
		BackgroundTransparency = 1, FontFace = FONT, Text = "YOU", TextColor3 = WHITE, TextScaled = true,
		TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.new(0, 34, 0, 0), Size = UDim2.new(1, -38, 1, 0),
	})
	textConstraint(nameLabel, 12, 13)
end)

-- 2. Onglets : clones des boutons validés, 44 px, anneau or TabSelected -------------------------------------------------------
local TAB_DEFS = {
	{ "PlayersTab", "PLAYERS", "TargetSection", "blue" },
	{ "StatsTab", "STATS", "StatsSection", "green" },
	{ "GiveTab", "GIVE", "GiveSection", "blue" },
	{ "EventsTab", "EVENTS", "EventsSection", "green" },
	{ "TeleportTab", "TELEPORT", "TeleportSection", "blue" },
	{ "AdminAbuseTab", "ABUSE", "AdminAbuseSection", "green" },
	{ "ThemesTab", "THEMES", "ThemesSection", "blue" },
	{ "AnnounceTab", "ANNOUNCE", "AnnounceSection", "green" },
	{ "PollsTab", "POLLS", "PollsSection", "blue" },
	{ "TitlesTab", "TITLES", "TargetBoostSection", "green" },
	{ "ResetTab", "RESET", "DangerSection", "rose" },
}
phase("2 onglets", function()
	tabs.ClipsDescendants = true
	local layout = tabs:FindFirstChildOfClass("UIListLayout")
	if layout then
		layout.Padding = UDim.new(0, 6)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
	end
	local baseTab = tabs:FindFirstChild("BaseTab")
	if baseTab then
		baseTab.Visible = false
	end
	for i, def in TAB_DEFS do
		local old = tabs:FindFirstChild(def[1])
		local page = (old and old:GetAttribute("Page")) or def[3]
		local tab
		if old and old:GetAttribute("UI019Clone") then
			tab = old
			setLabel(tab, def[2])
		else
			if old then
				old:Destroy()
			end
			tab = hudButton(def[4], def[1], def[2], tabs, { Size = UDim2.new(1, -8, 0, ROW_H) })
		end
		tab.LayoutOrder = i
		tab.Size = UDim2.new(1, -8, 0, ROW_H)
		tab:SetAttribute("Page", page)
		ring(tab, "TabSelected")
	end
end)

-- 3. Zones de texte STATS / BASE / GIVE ---------------------------------------------------------------------------------------
local function dressExistingRow(sec, rowName, o)
	local row = sec and sec:FindFirstChild(rowName)
	if not row then
		return
	end
	clearKind(row, "UIListLayout", "UIGridLayout")
	local box = row:FindFirstChildWhichIsA("TextBox", true)
	local btn = row:FindFirstChildWhichIsA("GuiButton")
	local btnName = if btn then btn.Name else nil
	local btnText = if btn then readText(btn, o.btnText) else o.btnText
	local y = CAP_H + 4
	row.AutomaticSize = Enum.AutomaticSize.None
	row.Size = UDim2.new(1, 0, 0, y + ROW_H + (if o.level then ROW_H + 6 else 0))
	caption(row, rowName .. "Caption", o.caption)
	if o.level then
		local p = o.level
		ensureButton(row, p .. "MinusButton", "-", "blue", row, { Position = UDim2.new(0, 0, 0, y), Size = UDim2.fromOffset(ROW_H, ROW_H) })
		local lv = caption(row, p .. "LevelLabel", "LEVEL", UDim2.new(0, ROW_H + 6, 0, y), UDim2.new(1, -(ROW_H + 6) * 2, 0, ROW_H), WHITE)
		lv.TextXAlignment = Enum.TextXAlignment.Center
		textConstraint(lv, 12, 18)
		ensureButton(row, p .. "PlusButton", "+", "green", row, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, y), Size = UDim2.fromOffset(ROW_H, ROW_H) })
		y += ROW_H + 6
	end
	if box then
		box.Position = UDim2.new(0, 0, 0, y)
		box.Size = UDim2.new(0.58, 0, 0, ROW_H)
		dressBox(box, o)
	end
	if btnName then
		ensureButton(row, btnName, btnText, "green", row, { Position = UDim2.new(0.6, 0, 0, y), Size = UDim2.new(0.4, 0, 0, ROW_H) })
	end
end

phase("3 zones de texte STATS / BASE / GIVE", function()
	local stats, base = body:FindFirstChild("StatsSection"), body:FindFirstChild("BaseSection")
	dressExistingRow(stats, "CashRow", { caption = "CASH TO GIVE", placeholder = "e.g. 1.5M (K, M, B)", unit = "$", btnText = "GIVE" })
	dressExistingRow(stats, "SpeedRow", { caption = "SPEED TO GIVE", placeholder = "e.g. 2B", unit = "SPD", btnText = "GIVE" })
	dressExistingRow(base, "TreadmillRow", { caption = "TREADMILL LEVEL", placeholder = "e.g. 12", unit = "lvl", btnText = "SET", level = "Treadmill" })
	dressExistingRow(base, "ShopLevelRow", { caption = "SHOP LEVEL", placeholder = "e.g. 5", unit = "lvl", btnText = "SET", level = "ShopLevel" })
	dressExistingRow(base, "RayonsRow", { caption = "SHELVES", placeholder = "e.g. 10", btnText = "SET", level = "Rayons" })
	for _, hide in { { stats, "StrengthRow" }, { base, "BenchRow" } } do -- retirés du jeu (plus de Force, plus de banc)
		local r = hide[1] and hide[1]:FindFirstChild(hide[2])
		if r then
			r.Visible = false
		end
	end
end)

-- 4. ABUSE sans chevauchement --------------------------------------------------------------------------------------------------
local function boostTemplate(list)
	local t = cardTemplate(list, 56)
	local left = new("Frame", "RowLeft", t, { BackgroundTransparency = 1, Position = UDim2.new(0, 10, 0, 0), Size = UDim2.new(0.4, -10, 1, 0) })
	new("UIListLayout", "UIListLayout", left, {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
	-- RowIcon : caché tant que le code n'y met pas l'icône du boost (Config/AdminAbuse.Boosts[].Icon) ; le nom reprend la place
	new("ImageLabel", "RowIcon", left, { BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, Size = UDim2.fromOffset(36, 36), Visible = false, LayoutOrder = 1 })
	local name = entryName(left, UDim2.new(1, 0, 1, 0))
	name.LayoutOrder = 2
	new("UIFlexItem", "UIFlexItem", name, { FlexMode = Enum.UIFlexMode.Fill })
	-- les deux champs ont chacun leur colonne : plus rien ne se recouvre
	local factor = new("TextBox", "RowFactorBox", t, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0.44, 0, 0.5, 0), Size = UDim2.new(0.27, 0, 0, 40), Text = "" })
	dressBox(factor, { placeholder = "2", unit = "×", side = "left" })
	local minutes = new("TextBox", "RowMinutesBox", t, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0.73, 0, 0.5, 0), Size = UDim2.new(0.25, 0, 0, 40), Text = "" })
	dressBox(minutes, { placeholder = "10", unit = "min" })
	return t
end

phase("4 ABUSE sans chevauchement", function()
	local sec = abuse
	assert(sec, "AdminAbuseSection absente")
	for _, n in { "FactorTitle", "FactorBox", "MinutesBox", "FactorList", "ThemeTitle" } do
		local x = sec:FindFirstChild(n, true)
		if x then
			x.Visible = false
		end
	end
	title(sec, "BoostTitle", "ADMIN ABUSE", 1)
	hint(sec, "AbuseHint", "Type a multiplier on each line you want, then launch once.", 2)
	local cols = child(sec, "Frame", "AbuseColumns", { BackgroundTransparency = 1, LayoutOrder = 3, Size = UDim2.new(1, 0, 0, CAP_H) })
	caption(cols, "BoostColumn", "BOOST", UDim2.new(0, 10, 0, 0), UDim2.new(0.4, -10, 1, 0))
	local mult = caption(cols, "MultiplierColumn", "MULTIPLIER", UDim2.new(0.44, 0, 0, 0), UDim2.new(0.27, 0, 1, 0))
	mult.TextXAlignment = Enum.TextXAlignment.Center
	local mins = caption(cols, "MinutesColumn", "MINUTES", UDim2.new(0.73, 0, 0, 0), UDim2.new(0.25, 0, 1, 0))
	mins.TextXAlignment = Enum.TextXAlignment.Center
	local list = listFrame(sec, "BoostList", 4)
	boostTemplate(list)
	scopeRow(sec, 5)
	ensureButton(admin, "LaunchAllButton", "LAUNCH EVENT", "green", sec, { LayoutOrder = 6, Size = UDim2.new(1, 0, 0, ROW_H) })
	local status = child(sec, "TextLabel", "AbuseStatus", { LayoutOrder = 7, Size = UDim2.new(1, 0, 0, 32) })
	status.BackgroundTransparency = 1
	status.FontFace = FONT
	status.TextColor3 = Color3.fromRGB(150, 255, 90)
	status.TextScaled = true
	status.TextWrapped = true
	status.TextXAlignment = Enum.TextXAlignment.Left
	textConstraint(status, 12, 13)
	local running = sec:FindFirstChild("RunningList", true)
	if running then
		running.LayoutOrder = 8
	end
	ensureButton(admin, "StopAllButton", "STOP ALL", "rose", sec, { LayoutOrder = 9, Size = UDim2.new(1, 0, 0, ROW_H) })
end)

-- 5. THEMES --------------------------------------------------------------------------------------------------------------------
phase("5 THEMES", function()
	local sec = section("ThemesSection", 60)
	title(sec, "ThemesTitle", "THEMES", 1)
	hint(sec, "ThemesHint", "Pick a theme, then choose this server or all servers.", 2)
	scopeRow(sec, 3)
	local moved = abuse and abuse:FindFirstChild("ThemeList", true)
	if moved then
		moved.Parent = sec
	end
	local list = listFrame(sec, "ThemeList", 4)
	local card = cardTemplate(list, 56)
	inCard(card, 1)
end)

-- 6. ANNOUNCE ------------------------------------------------------------------------------------------------------------------
phase("6 ANNOUNCE", function()
	local sec = section("AnnounceSection", 70)
	title(sec, "AnnounceTitle", "ANNOUNCE", 1)
	hint(sec, "AnnounceHint", "Shows in the chat of every player, at the top of the screen.", 2)
	local msg = child(sec, "Frame", "MessageRow", { BackgroundTransparency = 1, LayoutOrder = 3, Size = UDim2.new(1, 0, 0, CAP_H + 4 + 88) })
	caption(msg, "MessageCaption", "MESSAGE", UDim2.new(), UDim2.new(1, -80, 0, CAP_H))
	local count = child(msg, "TextLabel", "AnnounceCount", {
		BackgroundTransparency = 1, FontFace = FONT, Text = "0 / 150", TextColor3 = GOLD, TextScaled = true,
		TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0, 76, 0, CAP_H),
	})
	textConstraint(count, 12, 13)
	local box = child(msg, "TextBox", "AnnounceBox", { Position = UDim2.new(0, 0, 0, CAP_H + 4), Size = UDim2.new(1, 0, 0, 88), Text = "" })
	dressBox(box, { placeholder = "e.g. Double luck for 10 minutes, join now!", multi = true })
	fieldRow(sec, 4, { box = "SecondsBox", caption = "SECONDS ON SCREEN", placeholder = "8", unit = "s", width = 0.5 })
	scopeRow(sec, 5)
	ensureButton(admin, "SendAllButton", "SEND", "green", sec, { LayoutOrder = 6, Size = UDim2.new(1, 0, 0, ROW_H) })
end)

-- 7. POLLS ---------------------------------------------------------------------------------------------------------------------
phase("7 POLLS", function()
	local sec = section("PollsSection", 80)
	title(sec, "PollsTitle", "POLLS", 1)
	hint(sec, "PollsHint", "Fill the question and two to four answers, then launch.", 2)
	fieldRow(sec, 3, { box = "PollQuestionBox", caption = "QUESTION", placeholder = "e.g. Which zone next?" })
	for i = 1, 4 do
		fieldRow(sec, 3 + i, {
			box = `AnswerBox{i}`,
			caption = if i <= 2 then `ANSWER {i}` else `ANSWER {i} (OPTIONAL)`,
			placeholder = "e.g. Zone 7",
		})
	end
	caption(sec, "PollDurationCaption", "DURATION", nil, nil).LayoutOrder = 8
	local list = listFrame(sec, "PollDurationList", 9, 0.23)
	local card = cardTemplate(list, ROW_H)
	local n = entryName(card, UDim2.fromScale(1, 1))
	n.TextXAlignment = Enum.TextXAlignment.Center
	ensureButton(admin, "LaunchPollButton", "LAUNCH POLL", "green", sec, { LayoutOrder = 10, Size = UDim2.new(1, 0, 0, ROW_H) })
	local results = listFrame(sec, "PollResultList", 11)
	local row = new("Frame", "Template", results, { BackgroundColor3 = FIELD_BG, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, ROW_H), Visible = false })
	stroke(row, 2, FIELD_STROKE, false)
	local bar = new("Frame", "BarFill", row, { BackgroundColor3 = Color3.fromRGB(31, 107, 62), BorderSizePixel = 0, Size = UDim2.fromScale(0, 1) })
	entryName(row, UDim2.new(0.6, 0, 1, 0), UDim2.new(0, 10, 0, 0)).ZIndex = 3
	local pct = caption(row, "PercentLabel", "0 %", UDim2.new(0.8, 0, 0, 0), UDim2.new(0.2, -10, 1, 0), WHITE)
	pct.TextXAlignment = Enum.TextXAlignment.Right
	pct.ZIndex = 3
	ensureButton(admin, "EndPollButton", "END NOW", "rose", sec, { LayoutOrder = 12, Size = UDim2.new(1, 0, 0, ROW_H) })
	local status = child(sec, "TextLabel", "PollStatus", { LayoutOrder = 13, Size = UDim2.new(1, 0, 0, 32) })
	status.BackgroundTransparency = 1
	status.FontFace = FONT
	status.TextColor3 = Color3.fromRGB(150, 255, 90)
	status.TextScaled = true
	status.TextWrapped = true
	status.TextXAlignment = Enum.TextXAlignment.Left
	textConstraint(status, 12, 13)
end)

-- 8. TITLES (TargetBoostSection) -----------------------------------------------------------------------------------------------
phase("8 TITLES", function()
	local sec = section("TargetBoostSection", 90)
	title(sec, "TargetBoostTitle", "TARGET BOOSTS", 1)
	hint(sec, "TargetBoostHint", "Applies to the player chosen in PLAYERS.", 2)
	local status = hint(sec, "BoostStatus", "", 3)
	status.TextColor3 = GOLD
	fieldRow(sec, 4, { box = "MegaLuckBox", caption = "MEGA LUCK · NEXT BOX", placeholder = "e.g. 1000", unit = "×", btn = "MegaLuckButton", btnText = "MEGA LUCK" })
	fieldRow(sec, 5, { box = "MegaLockBox", caption = "MEGA LOCK · DURATION", placeholder = "e.g. 10 or 45s", unit = "min", btn = "MegaLockButton", btnText = "MEGA LOCK" })
	fieldRow(sec, 6, { box = "MegaForceBox", caption = "MEGA FORCE · DURATION", placeholder = "e.g. 5 or 30s", unit = "min", btn = "MegaForceButton", btnText = "MEGA FORCE" })
	ensureButton(admin, "ClearBoostsButton", "CLEAR BOOSTS", "rose", sec, { LayoutOrder = 7, Size = UDim2.new(1, 0, 0, ROW_H) })
	title(sec, "TitleTitle", "TITLE (THIS SESSION)", 8)
	local list = listFrame(sec, "TitleList", 9, 0.31)
	local card = cardTemplate(list, ROW_H)
	local n = entryName(card, UDim2.fromScale(1, 1))
	n.TextXAlignment = Enum.TextXAlignment.Center
	ensureButton(admin, "GiveTitleButton", "GIVE TITLE", "green", sec, { LayoutOrder = 10, Size = UDim2.new(1, 0, 0, ROW_H) })
	ensureButton(admin, "RemoveTitleButton", "REMOVE TITLE", "rose", sec, { LayoutOrder = 11, Size = UDim2.new(1, 0, 0, ROW_H) })
	title(sec, "WeeklyTitle", "WEEKLY TITLES", 12)
	local weekly = listFrame(sec, "WeeklyList", 13)
	local row = cardTemplate(weekly, 56)
	entryName(row, UDim2.new(0.3, -10, 1, 0), UDim2.new(0, 10, 0, 0))
	local holder = caption(row, "HolderLabel", "", UDim2.new(0.3, 0, 0, 0), UDim2.new(0.26, 0, 1, 0), WHITE)
	holder.ZIndex = 3
	local value = caption(row, "ValueLabel", "", UDim2.new(0.56, 0, 0, 0), UDim2.new(0.18, 0, 1, 0), GOLD)
	value.ZIndex = 3
	hudButton("green", "AwardButton", "AWARD", row, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.new(0.24, 0, 0, ROW_H), ZIndex = 5 })
end)

-- 9. RESET + fenêtres de confirmation ------------------------------------------------------------------------------------------
local function dialog(name, aspect, fill)
	local d = child(root, "Frame", name, {
		BackgroundColor3 = Color3.fromRGB(18, 20, 28),
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(fill, 0.5),
		Visible = false,
		ZIndex = 51,
	})
	local r = child(d, "UIAspectRatioConstraint", "UIAspectRatioConstraint")
	r.AspectRatio = aspect
	stroke(d, 4, INK, false)
	return d
end

local function plain(parent, name, str, pos, size)
	local l = caption(parent, name, str, pos, size, WHITE)
	l.TextXAlignment = Enum.TextXAlignment.Center
	textConstraint(l, 12, 16)
	l.ZIndex = 52
	return l
end

phase("9 RESET et confirmations", function()
	local danger = body:FindFirstChild("DangerSection")
	if danger then
		local list = listFrame(danger, "ResetList", 20)
		local card = cardTemplate(list, 56)
		inCard(card, 0.6)
		hudButton("rose", "ResetItemButton", "RESET", card, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.new(0.34, 0, 0, ROW_H), ZIndex = 5 })
	end
	-- ResetConfirm : confirmation par saisie de RESET
	local rc = dialog("ResetConfirm", 2.4, 0.62)
	plain(rc, "ConfirmText", "TYPE RESET TO CONFIRM", UDim2.new(0.04, 0, 0.06, 0), UDim2.new(0.92, 0, 0.2, 0))
	local cbox = child(rc, "TextBox", "ConfirmBox", { Position = UDim2.new(0.04, 0, 0.32, 0), Size = UDim2.new(0.92, 0, 0, ROW_H), Text = "", ZIndex = 52 })
	dressBox(cbox, { placeholder = "RESET" })
	ensureButton(rc, "CancelButton", "CANCEL", "rose", rc, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0.04, 0, 0.93, 0), Size = UDim2.new(0.46, 0, 0, ROW_H), ZIndex = 52 })
	ensureButton(rc, "ConfirmButton", "CONFIRM", "green", rc, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0.5, 0, 0.93, 0), Size = UDim2.new(0.46, 0, 0, ROW_H), ZIndex = 52 })
	-- v6 : un seul dialogue pour ALL SERVERS, BAN, RESET, RESTART ALL (les noms commencent par Dialog)
	local scrim = child(root, "Frame", "ConfirmScrim", {
		BackgroundColor3 = Color3.fromRGB(5, 6, 10), BackgroundTransparency = 0.28, BorderSizePixel = 0,
		Position = UDim2.fromScale(0, 0), Size = UDim2.fromScale(1, 1), Active = true, Visible = false, ZIndex = 50,
	})
	scrim.Active = true
	local cd = dialog("ConfirmDialog", 3.9, 0.62)
	local dt = child(cd, "TextLabel", "DialogTitle", { Position = UDim2.new(0.04, 0, 0.08, 0), ZIndex = 52 })
	styleTitle(dt, "LAUNCH ON ALL SERVERS?")
	dt.TextXAlignment = Enum.TextXAlignment.Center
	dt.Size = UDim2.new(0.92, 0, 0.24, 0)
	plain(cd, "DialogText", "LUCK x2 for 60 min and CASH x2 for 60 min", UDim2.new(0.04, 0, 0.34, 0), UDim2.new(0.92, 0, 0.2, 0))
	ensureButton(cd, "DialogNoButton", "CANCEL", "rose", cd, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0.03, 0, 0.92, 0), Size = UDim2.new(0.46, 0, 0, ROW_H), ZIndex = 52 })
	ensureButton(cd, "DialogYesButton", "LAUNCH", "green", cd, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0.51, 0, 0.92, 0), Size = UDim2.new(0.46, 0, 0, ROW_H), ZIndex = 52 })
end)

-- 9b. Plus d'aura (Clément, 13/12) : AuraKindButton caché (nom gardé, jamais recréé), les autres boutons de KindRow se
-- partagent la largeur sans trou ; tout autre texte « aura » du panneau est signalé dans le rapport.
phase("9b aura retirée de GIVE", function()
	local kindRow = body:FindFirstChild("KindRow", true)
	assert(kindRow, "KindRow absente")
	local aura = kindRow:FindFirstChild("AuraKindButton")
	if aura then
		aura.Visible = false
	end
	local shown = {}
	for _, c in kindRow:GetChildren() do
		if c:IsA("GuiButton") and c.Name ~= "AuraKindButton" and c.Visible then
			table.insert(shown, c)
		end
	end
	local layout = kindRow:FindFirstChildOfClass("UIListLayout")
	local gap = if layout then layout.Padding.Offset else 0
	table.sort(shown, function(a, b)
		return a.LayoutOrder < b.LayoutOrder
	end)
	local n = #shown
	for _, b in shown do
		b.Size = UDim2.new(1 / n, -gap * (n - 1) / n, b.Size.Y.Scale, b.Size.Y.Offset)
	end
	for _, d in admin:GetDescendants() do
		local t = if d:IsA("TextLabel") or d:IsA("TextButton") then d.Text elseif d:IsA("TextBox") then d.PlaceholderText else nil
		if t and t:lower():find("aura") and d.Name ~= "AuraKindButton" and not (d:FindFirstAncestor("AuraKindButton")) then
			table.insert(report, `     texte « aura » restant : {d:GetFullName()} = {t}`)
		end
	end
end)

-- 10. Passe générale : titres, champs restants, boutons restants -----------------------------------------------------------------
phase("10 passe générale", function()
	local SKIP_TITLE = { Title = true, DialogTitle = true }
	local boxInfo = { SearchBox = "Search by name" }
	local toReplace = {}
	for _, d in body:GetDescendants() do
		if d:IsA("TextLabel") and (d.Name == "SectionTitle" or d.Name:match("Title$")) and not SKIP_TITLE[d.Name] and not d:FindFirstAncestor("Template") then
			if not d:GetAttribute("UI019Titled") and d.Name ~= "TargetBoostTitle" then
				styleTitle(d, nil)
			end
		elseif d:IsA("TextBox") and not d:GetAttribute("UI019Dressed") then
			dressBox(d, { placeholder = boxInfo[d.Name] })
		elseif d:IsA("GuiButton") and not d:GetAttribute("UI019Clone") and d.Name ~= "Template" and d.Name ~= "AuraKindButton" and not d.Name:match("^Entry_") and not d:FindFirstAncestor("Template") then
			table.insert(toReplace, d)
		end
	end
	local n = 0
	for _, old in toReplace do
		local kind = if old.Name:match("KindButton$") or old.Name:match("^Scope") then "blue" elseif old.Name:match("Reset") or old.Name:match("Stop") or old.Name:match("Remove") or old.Name:match("Clear") or old.Name:match("Ban") or old.Name:match("Cancel") or old.Name:match("End") then "rose" else "green"
		local size = old.Size
		if size.Y.Offset > 0 and size.Y.Offset < ROW_H then
			size = UDim2.new(size.X.Scale, size.X.Offset, size.Y.Scale, ROW_H)
		end
		local hadSelected = old:FindFirstChild("Selected") ~= nil
		local made = hudButton(kind, old.Name, readText(old, ""), old.Parent, {
			AnchorPoint = old.AnchorPoint, Position = old.Position, Size = size, LayoutOrder = old.LayoutOrder,
		})
		if hadSelected then
			ring(made, "Selected")
		end
		old:Destroy()
		n += 1
	end
	table.insert(report, `     passe générale : {n} bouton(s) remplacé(s) par un clone validé`)
end)

-- 11. Listes anciennes en grille verticale (13/12, retour de Clément : « Gold Cha… » coupé) ------------------------------------------
-- ChoiceList et MutationList (GIVE), EventList (EVENTS), ZoneList (TELEPORT) défilaient à l'horizontale avec une carte coupée.
-- Chacune devient un Frame qui grandit (AutomaticSize Y), en grille de 2 colonnes : cartes entières, 44 px de haut, jamais de défilement
-- horizontal ; c'est le corps de la page qui défile à la verticale. Mêmes noms (liste, Template, EntryName, Selected) ; le Template est
-- refait en carte verte comme les autres listes (les entrées Entry_* sont recréées par le code à l'exécution).
-- Un Template qui contient autre chose que EntryName et Selected est GARDÉ tel quel (dit dans le rapport) : rien n'est perdu.
local OLD_LISTS = { "ChoiceList", "MutationList", "EventList", "ZoneList" }
local GRID_CELL = 0.485 -- 2 colonnes : 2 × 0,485 + 0,03 de marge = 1
local TEMPLATE_PARTS = { EntryName = true, Selected = true, UICorner = true, UIStroke = true, UIGradient = true, UIPadding = true, UITextSizeConstraint = true }
phase("11 listes anciennes en grille verticale", function()
	for _, listName in OLD_LISTS do
		local old = admin:FindFirstChild(listName, true)
		if not old then
			table.insert(report, `     {listName} : introuvable, rien à faire`)
		else
			local parent = old.Parent
			local oldTemplate = old:FindFirstChild("Template")
			local extra = {}
			if oldTemplate then
				for _, c in oldTemplate:GetChildren() do
					if not TEMPLATE_PARTS[c.Name] and not c:IsA("UIBase") then
						table.insert(extra, c.Name)
					end
				end
			end
			local wasScroll = old:IsA("ScrollingFrame")
			local order = old.LayoutOrder
			if #extra > 0 then
				-- Template particulier : on ne le refait pas ; la liste devient seulement verticale.
				if wasScroll then
					old.ScrollingDirection = Enum.ScrollingDirection.Y
					old.AutomaticCanvasSize = Enum.AutomaticSize.Y
					old.CanvasSize = UDim2.new()
					old.ScrollBarThickness = 4
				end
				clearKind(old, "UIListLayout", "UIGridLayout")
				new("UIGridLayout", "UIGridLayout", old, {
					CellSize = UDim2.new(GRID_CELL, 0, 0, ROW_H),
					CellPadding = UDim2.new(0.03, 0, 0, 6),
					SortOrder = Enum.SortOrder.LayoutOrder,
				})
				table.insert(report, `     {listName} : Template gardé (contient {table.concat(extra, ", ")}), grille verticale posée sur la liste existante`)
			else
				local list = listFrame(parent, listName, order, GRID_CELL) -- détruit l'ancien ScrollingFrame et son Template
				list.UIGridLayout.CellPadding = UDim2.new(0.03, 0, 0, 6)
				list.Visible = old.Visible
				local card = cardTemplate(list, ROW_H)
				inCard(card, 1)
				table.insert(report, `     {listName} : {if wasScroll then "ScrollingFrame horizontal" else "liste"} remplacée par une grille verticale de 2 colonnes (cartes de {ROW_H} px)`)
			end
			if not parent:FindFirstChildOfClass("UIListLayout") and not parent:FindFirstChildOfClass("UIGridLayout") then
				table.insert(report, `     {listName} : son parent {parent:GetFullName()} n'a pas de UIListLayout, vérifier qu'il ne recouvre pas la ligne suivante`)
			end
		end
	end
end)

-- 12. Root : taille minimale compatible avec 667 × 317 (13/12 : 560 × 320 dépassait de 3 px) -----------------------------------------
-- Hauteur minimale 300 (au lieu de 320) ; largeur minimale 560 gardée (≤ 667). Le contenu défile déjà (corps et onglets).
local ROOT_MIN = Vector2.new(560, 300)
phase("12 Root, taille minimale", function()
	local c = root:FindFirstChildOfClass("UISizeConstraint")
	if c then
		table.insert(report, `     Root.UISizeConstraint : MinSize {c.MinSize.X} × {c.MinSize.Y} -> {ROOT_MIN.X} × {ROOT_MIN.Y}`)
		c.MinSize = ROOT_MIN
	else
		new("UISizeConstraint", "UISizeConstraint", root, { MinSize = ROOT_MIN })
		table.insert(report, `     Root n'avait pas de UISizeConstraint : MinSize {ROOT_MIN.X} × {ROOT_MIN.Y} posé`)
	end
	for _, size in { { 844, 332 }, { 667, 317 }, { 1024, 710 }, { 1366, 710 }, { 1920, 1022 } } do
		table.insert(report, `     {size[1]} × {size[2]} : Root minimum {ROOT_MIN.X} × {ROOT_MIN.Y} {if ROOT_MIN.X <= size[1] and ROOT_MIN.Y <= size[2] then "tient" else "DÉPASSE"} l'écran`)
	end
end)

for _, line in report do
	print("[UI-019 admin DEV] " .. line)
end
print("[UI-019 admin DEV] terminé. Sauvegarde :", folderName, "; à faire ensuite : mesures aux 5 tailles puis captures (_PHONE_CLAUDE).")
