--!nonstrict
-- ui_admin_v5_gris.luau (UI-019, panneau Admin v2 et annonces façon chat, demande de Clément 12/12 nuit).
-- À lancer en Edit par l'exécutant Studio, dans le LAB (ou le DEV), jamais le TEST. NON LANCÉ à l'écriture de ce fichier.
-- Maquette Figma « Steal a Shop — UI », page Actuel, section « UI-019 : Panneau Admin v2 » (téléphone et PC).
--
-- VERSION GRISE (bons noms, aucun style) des éléments NOUVEAUX de la maquette. Ne touche à aucun nom du contrat
-- existant (Contract/UI.luau : UI_Admin, AdminAbuseSection, AnnounceSection, TargetBoostSection, UI_Announcement…).
-- L'habillage (rail d'onglets en boutons validés, fenêtre à entête rouge, cartes) est la phase suivante : le script
-- ui_admin_v3_habille.luau et ui014_admin_abuse.luau donnent la recette ; on ne change aucun nom entre les deux.
--
-- Ce que le script ajoute (rejouable : chaque élément est recréé s'il manque, jamais dupliqué) :
--   Onglets (Root.Tabs, attribut Page = nom de la section) : PlayersTab, ThemesTab, AnnounceTab, PollsTab, TitlesTab.
--   Sections (Root.Body) :
--     ThemesSection  : ScopeThisButton, ScopeAllButton, ThemeList (+ Template) ; si ThemeList existe déjà dans
--                      AdminAbuseSection, elle est DÉPLACÉE ici (le code la trouve par nom à toute profondeur).
--     AnnounceSection (contrat) : AnnounceBox, AnnounceCount, SecondsBox, SendAllButton, + ScopeThisButton/ScopeAllButton.
--     PollsSection   (nouveau) : PollQuestionBox, AnswerBox1..AnswerBox4, PollDurationList (+ Template : EntryName,
--                      Selected), LaunchPollButton, PollResultList (+ Template : EntryName, BarFill, PercentLabel),
--                      EndPollButton, PollStatus.
--     TargetBoostSection (contrat) : TitleList, GiveTitleButton, RemoveTitleButton, + WeeklyList (+ Template : EntryName,
--                      HolderLabel, ValueLabel, AwardButton).
--     ResetList dans DangerSection (+ Template : EntryName, ResetItemButton) et ResetConfirm (ConfirmText, ConfirmBox,
--                      ConfirmButton, CancelButton) : un reset par ligne, confirmation par saisie de RESET.
--   Lignes de l'admin abuse : le Template de AdminAbuseSection.BoostList reçoit RowFactorBox et RowMinutesBox
--                      (jamais FactorBox/MinutesBox : le code cherche ces noms à toute profondeur).
--   UI_AnnounceChat (ScreenGui, Enabled = false) : Root > Line (Template invisible : Avatar, AuthorLabel, MessageLabel).
-- Constantes : DRY_RUN = true (rien n'écrit, le script dit ce qu'il ferait).
-- Sauvegarde : ServerStorage/MapBackups/<date>_UI_admin_v5 (UI_Admin, UI_AnnounceChat s'il existe).

local DRY_RUN = true

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")

assert(RunService:IsEdit(), "ui_admin_v5_gris : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`ui_admin_v5_gris : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

local admin = StarterGui:FindFirstChild("UI_Admin")
assert(admin, "ui_admin_v5_gris : UI_Admin absent (lancer d'abord ui_admin_v2_gris.luau).")
local body = admin:FindFirstChild("Body", true)
local tabs = admin:FindFirstChild("Tabs", true)
assert(body and tabs, "ui_admin_v5_gris : Body ou Tabs absent de UI_Admin.")

local TAB_DEFS = {
	{ "PlayersTab", "PLAYERS", "TargetSection" },
	{ "ThemesTab", "THEMES", "ThemesSection" },
	{ "AnnounceTab", "ANNOUNCE", "AnnounceSection" },
	{ "PollsTab", "POLLS", "PollsSection" },
	{ "TitlesTab", "TITLES", "TargetBoostSection" },
}

print(`[UI-019 admin v5] {if DRY_RUN then "DRY_RUN, rien n'est écrit" else "écriture"} ; UI_Admin trouvé ; onglets à poser :`)
for _, def in TAB_DEFS do
	print(`  {def[1]} ({def[2]}) -> Page = {def[3]} ; {if tabs:FindFirstChild(def[1], true) then "existe" else "à créer"}`)
end
if DRY_RUN then
	return
end

-- Sauvegarde ------------------------------------------------------------------------------------------------------------
local backups = ServerStorage:FindFirstChild("MapBackups") or Instance.new("Folder")
backups.Name = "MapBackups"
backups.Parent = ServerStorage
local folderName = `{os.date("!%Y-%m-%d")}_UI_admin_v5`
local previous = backups:FindFirstChild(folderName)
if previous then
	previous:Destroy()
end
local backup = Instance.new("Folder")
backup.Name = folderName
backup.Parent = backups
admin:Clone().Parent = backup
local oldChat = StarterGui:FindFirstChild("UI_AnnounceChat")
if oldChat then
	oldChat:Clone().Parent = backup
end

-- Aides (grises) ---------------------------------------------------------------------------------------------------------
local FONT = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal)
local GREY_PANEL = Color3.fromHex("22222A")
local GREY_BTN = Color3.fromHex("5A5A66")
local GREY_FIELD = Color3.fromHex("14141A")
local ROW = 44 -- px : boutons de 44 px au moins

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

local function text(parent, name, str, size)
	local l = child(parent, "TextLabel", name)
	l.BackgroundTransparency = 1
	l.FontFace = FONT
	l.Text = str
	l.TextColor3 = Color3.new(1, 1, 1)
	l.TextScaled = true
	l.TextWrapped = true
	l.Size = size or UDim2.new(1, 0, 0, 24)
	local c = child(l, "UITextSizeConstraint", "UITextSizeConstraint")
	c.MinTextSize = 11
	c.MaxTextSize = 18
	return l
end

local function button(parent, name, str, size)
	local b = child(parent, "TextButton", name)
	b.BackgroundColor3 = GREY_BTN
	b.FontFace = FONT
	b.Text = str
	b.TextColor3 = Color3.new(1, 1, 1)
	b.TextScaled = true
	b.TextWrapped = true
	b.AutoButtonColor = true
	b.Size = size or UDim2.new(1, 0, 0, ROW)
	local c = child(b, "UITextSizeConstraint", "UITextSizeConstraint")
	c.MinTextSize = 11
	c.MaxTextSize = 20
	local r = child(b, "UICorner", "UICorner")
	r.CornerRadius = UDim.new(0.06, 0)
	return b
end

local function field(parent, name, placeholder, size)
	local t = child(parent, "TextBox", name)
	t.BackgroundColor3 = GREY_FIELD
	t.FontFace = FONT
	t.Text = ""
	t.PlaceholderText = placeholder
	t.TextColor3 = Color3.new(1, 1, 1)
	t.TextScaled = true
	t.TextWrapped = true
	t.ClearTextOnFocus = false
	t.Size = size or UDim2.new(1, 0, 0, ROW)
	local c = child(t, "UITextSizeConstraint", "UITextSizeConstraint")
	c.MinTextSize = 11
	c.MaxTextSize = 18
	return t
end

local function list(parent, name)
	local f = child(parent, "Frame", name)
	f.BackgroundTransparency = 1
	f.Size = UDim2.new(1, 0, 0, 0)
	f.AutomaticSize = Enum.AutomaticSize.Y
	local l = child(f, "UIListLayout", "UIListLayout")
	l.Padding = UDim.new(0, 6)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	return f
end

-- Un Template invisible que le code clone (une ligne = un cadre horizontal).
local function template(parent, height)
	local t = child(parent, "Frame", "Template")
	t.BackgroundColor3 = GREY_PANEL
	t.Size = UDim2.new(1, 0, 0, height or ROW)
	t.Visible = false
	return t
end

local function section(name, order)
	local s = child(body, "Frame", name)
	s.BackgroundTransparency = 1
	s.Size = UDim2.new(1, 0, 0, 0)
	s.AutomaticSize = Enum.AutomaticSize.Y
	s.LayoutOrder = order
	local l = child(s, "UIListLayout", "UIListLayout")
	l.Padding = UDim.new(0, 8)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	return s
end

-- 1. Sections ------------------------------------------------------------------------------------------------------------
-- ThemesSection : la liste des thèmes sort de AdminAbuseSection.
local themes = section("ThemesSection", 60)
button(themes, "ScopeThisButton", "THIS SERVER", UDim2.new(0.5, -3, 0, ROW))
button(themes, "ScopeAllButton", "ALL SERVERS", UDim2.new(0.5, -3, 0, ROW))
local abuse = body:FindFirstChild("AdminAbuseSection")
local themeList = abuse and abuse:FindFirstChild("ThemeList", true)
if themeList then
	themeList.Parent = themes
else
	themeList = list(themes, "ThemeList")
	local tpl = template(themeList, 64)
	text(tpl, "EntryName", "THEME", UDim2.new(0.6, 0, 1, 0))
	button(tpl, "LaunchButton", "GO", UDim2.new(0.3, 0, 1, 0)).Position = UDim2.fromScale(0.68, 0)
end

-- Lignes de l'admin abuse : un multiplicateur et une durée par boost.
local boostList = abuse and abuse:FindFirstChild("BoostList", true)
local boostTpl = boostList and boostList:FindFirstChild("Template")
if boostTpl then
	local f = field(boostTpl, "RowFactorBox", "x?", UDim2.new(0.2, 0, 0, 36))
	f.AnchorPoint = Vector2.new(1, 0.5)
	f.Position = UDim2.fromScale(0.66, 0.5)
	local m = field(boostTpl, "RowMinutesBox", "min", UDim2.new(0.2, 0, 0, 36))
	m.AnchorPoint = Vector2.new(1, 0.5)
	m.Position = UDim2.fromScale(0.9, 0.5)
else
	warn("[UI-019 admin v5] AdminAbuseSection.BoostList.Template absent : lancer ui014_admin_abuse.luau d'abord (RowFactorBox/RowMinutesBox non posés).")
end

-- AnnounceSection (contrat) + portée.
local ann = section("AnnounceSection", 70)
field(ann, "AnnounceBox", "Write the announcement (150 characters max)", UDim2.new(1, 0, 0, 88))
text(ann, "AnnounceCount", "0 / 150")
field(ann, "SecondsBox", "7", UDim2.new(0.3, 0, 0, ROW))
button(ann, "ScopeThisButton", "THIS SERVER", UDim2.new(0.5, -3, 0, ROW))
button(ann, "ScopeAllButton", "ALL SERVERS", UDim2.new(0.5, -3, 0, ROW))
button(ann, "SendAllButton", "SEND", UDim2.new(1, 0, 0, ROW))

-- PollsSection.
local polls = section("PollsSection", 80)
field(polls, "PollQuestionBox", "Question", UDim2.new(1, 0, 0, ROW))
for i = 1, 4 do
	field(polls, `AnswerBox{i}`, if i <= 2 then `Answer {i}` else `Answer {i} (optional)`, UDim2.new(1, 0, 0, ROW))
end
local durations = list(polls, "PollDurationList")
local durTpl = template(durations, ROW)
text(durTpl, "EntryName", "1 MIN", UDim2.fromScale(1, 1))
child(durTpl, "Frame", "Selected").Visible = false
button(polls, "LaunchPollButton", "LAUNCH POLL")
local results = list(polls, "PollResultList")
local resTpl = template(results, ROW)
text(resTpl, "EntryName", "A", UDim2.new(0.4, 0, 1, 0))
local bar = child(resTpl, "Frame", "BarFill")
bar.BackgroundColor3 = GREY_BTN
bar.Size = UDim2.fromScale(0, 1)
text(resTpl, "PercentLabel", "0 %", UDim2.new(0.2, 0, 1, 0)).Position = UDim2.fromScale(0.8, 0)
button(polls, "EndPollButton", "END NOW")
text(polls, "PollStatus", "")

-- TargetBoostSection (contrat) : titres de la cible + titres de la semaine.
local titles = section("TargetBoostSection", 90)
list(titles, "TitleList")
button(titles, "GiveTitleButton", "GIVE TITLE", UDim2.new(0.5, -3, 0, ROW))
button(titles, "RemoveTitleButton", "REMOVE TITLE", UDim2.new(0.5, -3, 0, ROW))
local weekly = list(titles, "WeeklyList")
local wTpl = template(weekly, 64)
text(wTpl, "EntryName", "FASTEST", UDim2.new(0.3, 0, 1, 0))
text(wTpl, "HolderLabel", "", UDim2.new(0.3, 0, 1, 0)).Position = UDim2.fromScale(0.3, 0)
text(wTpl, "ValueLabel", "", UDim2.new(0.2, 0, 1, 0)).Position = UDim2.fromScale(0.6, 0)
button(wTpl, "AwardButton", "AWARD", UDim2.new(0.2, 0, 1, 0)).Position = UDim2.fromScale(0.8, 0)

-- Resets par ligne + confirmation (DangerSection existe : on y ajoute, ResetProfileButton reste).
local danger = body:FindFirstChild("DangerSection", true) or section("DangerSection", 100)
local resets = list(danger, "ResetList")
local rTpl = template(resets, ROW)
text(rTpl, "EntryName", "CASH", UDim2.new(0.6, 0, 1, 0))
button(rTpl, "ResetItemButton", "RESET", UDim2.new(0.3, 0, 1, 0)).Position = UDim2.fromScale(0.68, 0)
local confirm = child(admin:FindFirstChild("Root") or admin, "Frame", "ResetConfirm")
confirm.BackgroundColor3 = GREY_PANEL
confirm.Size = UDim2.fromScale(0.6, 0.6)
confirm.AnchorPoint = Vector2.new(0.5, 0.5)
confirm.Position = UDim2.fromScale(0.5, 0.5)
confirm.Visible = false
confirm.ZIndex = 50
text(confirm, "ConfirmText", "TYPE RESET TO CONFIRM", UDim2.new(1, 0, 0.25, 0))
field(confirm, "ConfirmBox", "RESET", UDim2.new(1, 0, 0.2, 0)).Position = UDim2.fromScale(0, 0.3)
button(confirm, "ConfirmButton", "CONFIRM", UDim2.new(0.5, -3, 0.2, 0)).Position = UDim2.fromScale(0.5, 0.6)
button(confirm, "CancelButton", "CANCEL", UDim2.new(0.5, -3, 0.2, 0)).Position = UDim2.fromScale(0, 0.6)

-- 2. Onglets -------------------------------------------------------------------------------------------------------------
local model = tabs:FindFirstChild("StatsTab") or tabs:FindFirstChildWhichIsA("GuiButton")
for i, def in TAB_DEFS do
	local t = tabs:FindFirstChild(def[1])
	if not t then
		if model then
			t = model:Clone()
		else
			t = Instance.new("TextButton")
			t.Size = UDim2.new(1, 0, 0, ROW)
		end
		t.Name = def[1]
		t.Parent = tabs
	end
	t:SetAttribute("Page", def[3])
	t.LayoutOrder = 100 + i
	local label = t:FindFirstChild("TabLabel", true)
	if label and label:IsA("TextLabel") then
		label.Text = def[2]
	elseif t:IsA("TextButton") then
		t.Text = def[2]
	end
end

-- 3. UI_AnnounceChat -----------------------------------------------------------------------------------------------------
if oldChat then
	oldChat:Destroy()
end
local chat = Instance.new("ScreenGui")
chat.Name = "UI_AnnounceChat"
chat.Enabled = false
chat.ResetOnSpawn = false
chat.DisplayOrder = 1001
chat.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local root = Instance.new("Frame")
root.Name = "Root"
root.BackgroundTransparency = 1
root.AnchorPoint = Vector2.new(0.5, 0)
root.Position = UDim2.fromScale(0.5, 0.2) -- haut du milieu, jamais sous la barre Roblox ni sur le joystick
root.Size = UDim2.fromScale(0.5, 0.3)
root.Parent = chat
local rootList = Instance.new("UIListLayout")
rootList.Padding = UDim.new(0, 4)
rootList.SortOrder = Enum.SortOrder.LayoutOrder
rootList.Parent = root
local line = Instance.new("Frame")
line.Name = "Line"
line.BackgroundTransparency = 1
line.Size = UDim2.new(1, 0, 0, 34)
line.Visible = false
line.Parent = root
local av = Instance.new("ImageLabel")
av.Name = "Avatar"
av.BackgroundTransparency = 1
av.Size = UDim2.fromOffset(32, 32)
av.Parent = line
local ac = Instance.new("UICorner")
ac.CornerRadius = UDim.new(0.5, 0)
ac.Parent = av
local who = text(line, "AuthorLabel", "Name", UDim2.new(0.8, 0, 0, 14))
who.Position = UDim2.fromOffset(38, 0)
who.TextXAlignment = Enum.TextXAlignment.Left
local msg = text(line, "MessageLabel", "Message", UDim2.new(0.9, 0, 0, 20))
msg.Position = UDim2.fromOffset(38, 14)
msg.TextXAlignment = Enum.TextXAlignment.Left
chat.Parent = StarterGui

print("[UI-019 admin v5] version grise posée : sections, onglets, UI_AnnounceChat. Sauvegarde :", folderName)
