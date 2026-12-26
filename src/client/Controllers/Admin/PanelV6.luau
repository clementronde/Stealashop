--!strict
-- PanelV6 (L-892 point 7 / L-857, Clément 13/12 ; maquette UI-019 v6 ; client) : les onglets v6 du panneau admin, branchés par
-- AdminController (panneau v5 allumé). Un onglet n'apparaît que si le serveur l'a mis dans l'attribut Config/Admin.PanelV6.
-- TabsAttribute de l'admin (AdminPanelService : admin de UserIds, interrupteur de l'onglet). Le client n'envoie que des Id (remote
-- AdminPanel) ; le serveur répond par AdminPanelData (tab, json) et AdminController le passe à PanelV6.Receive.
--
--   - LOG (LogSection, onglet LogTab ; Features.AdminLogTab) : FilterAll, FilterMe, FilterBans, FilterEvents (filtre local, le
--     choisi a Selected) ; LogList.Template copié par ligne : Time, Who, Action, Server. Demandé à chaque appui sur l'onglet.
--   - MAIL (MailSection, onglet MailTab ; Features.AdminMailTab) : DayList.Template (DayButton) copié par jour proposé par le
--     serveur, le jour choisi a Selected ; CountLabel ; MailList.Template par message : SenderName (pseudo retrouvé par
--     Players:GetNameFromUserIdAsync), When, MessageText, Avatar (facultatif, tête du joueur). Un appui sur un jour le demande.
--   - SWITCHES (SwitchesSection, onglet SwitchesTab ; Features.AdminSwitchesTab) : portée ScopeThisButton / ScopeAllButton (THIS
--     SERVER par défaut, ctx.scope = Admin/PanelV5.Scope), SwitchSearchBox (filtre local), SwitchList.Template par interrupteur de
--     Config/LiveFeatures.Hot : EntryName, State (« ON · file », « OFF · admin · all servers, 23 h left », « locked »), ToggleButton
--     (caché si verrouillé). ALL SERVERS : confirmation par ConfirmDialog (DialogTitle, DialogText, DialogYesButton, DialogNoButton,
--     voile ConfirmScrim) de la maquette, sinon par un second appui dans les 5 s. Le serveur revalide tout (AdminSwitchesService).
--   - Préréglages de l'onglet ABUSE (Features.AdminAbusePresets, côté client seulement ; Config/AdminAbuse.BoostPresets) :
--     AdminAbuseSection.PresetRow.Template (PresetButton) copié par préréglage ; un appui remplit RowFactorBox et RowMinutesBox des
--     lignes (les autres vidées), puis LAUNCH EVENT lance comme à la main. SavePresetButton caché (rien n'est sauvegardé).
-- Sections absentes : un repli gris aux mêmes noms dans Root.Body, et un onglet copié du premier de Root.Tabs (ctx.buildTab).
--   - L-856 : POLLS (« Poll », Features.AdminPollsTab) et titres de la semaine (« Titles », Features.AdminTitlesTab) : module
--     Admin/PanelV6b (noms : son en-tête), avec les outils de ce module ; absent : rien.
--
-- API (AdminController) :
--   PanelV6.Allowed(id) -> boolean       l'onglet est dans l'attribut posé par le serveur
--   PanelV6.Bind(ctx)                    branche les onglets permis (une fois par écran) ; ctx de PanelV5, plus query(tab, a?, b?, c?)
--   PanelV6.Receive(tab, json)           réponse d'AdminPanelData

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local Admin = require(Shared:WaitForChild("Config"):WaitForChild("Admin")) :: any

local PanelV6 = {}

local ROW_HEIGHT = 44 -- px : hauteur minimale d'un bouton sur téléphone
local localPlayer = Players.LocalPlayer

function PanelV6.Allowed(id: string): boolean
	local value = localPlayer:GetAttribute(Admin.PanelV6.TabsAttribute)
	return type(value) == "string" and table.find(string.split(value, ","), id) ~= nil
end

local function mark(button: Instance, on: boolean)
	button:SetAttribute("Selected", on)
	for _, name in { "Selected", "TabSelected" } do
		local child = button:FindFirstChild(name, true)
		if child and child:IsA("GuiObject") then
			child.Visible = on
		end
	end
end

local function setText(root: Instance, name: string, value: string)
	local found = Find.path(root, name)
	if found and (found:IsA("TextLabel") or found:IsA("TextButton") or found:IsA("TextBox")) then
		(found :: any).Text = value
	end
end

------------------------------------------------------------------------------
-- Repli gris
------------------------------------------------------------------------------

local function grayLabel(name: string, text: string, width: number, order: number): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(width, 0, 1, 0)
	label.TextScaled = true
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Text = text
	label.LayoutOrder = order
	return label
end

-- Section `name` de Clément, sinon un repli gris dans Root.Body : titre, puis ce que `build(section, place)` ajoute.
local function section(ctx: any, name: string, title: string, order: number, build: (Instance, (GuiObject) -> ()) -> ()): Instance?
	local found = Find.path(ctx.gui, name)
	if found or ctx.f2r == true then -- L-910 : écran F2R, rien n'y est construit
		return found
	end
	local body = Find.path(ctx.gui, "Body")
	if body == nil then
		ctx.reportOnce(`v6:{name}`, `[Admin] UI_Admin.Body introuvable : {name} pas construite`)
		return nil
	end
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.new(1, 0, 0, 0)
	frame.AutomaticSize = Enum.AutomaticSize.Y
	frame.LayoutOrder = order
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = frame
	local count = 0
	local function place(object: GuiObject)
		count += 1
		object.LayoutOrder = count
		object.Parent = frame
	end
	local head = grayLabel((string.gsub(name, "Section$", "Title")), title, 1, 0)
	head.Size = UDim2.new(1, 0, 0, 28)
	place(head)
	build(frame, place)
	frame.Parent = body
	return frame
end

-- Rangée de boutons gris (copies de GiveButton) : `names` = { { nom, texte } }.
local function grayButtons(ctx: any, rowName: string, names: { { string } }): Frame
	local row = Instance.new("Frame")
	row.Name = rowName
	row.BackgroundTransparency = 1
	row.Size = UDim2.new(1, 0, 0, ROW_HEIGHT)
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.Padding = UDim.new(0.01, 0)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = row
	for index, info in names do
		local made = ctx.copyOr(ctx.gui, "GiveButton", "GuiButton", "TextButton", info[1])
		made.Size = UDim2.new(1 / #names - 0.01, 0, 1, 0)
		made.LayoutOrder = index
		ctx.setButtonText(made, info[2])
		made.Parent = row
	end
	return row
end

-- Liste grise : un cadre `listName` et son Template caché, une étiquette par champ (`fields` = { { nom, largeur, "TextButton"? } }).
local function grayList(listName: string, fields: { { any } }, rows: number?): Frame
	local frame = Instance.new("Frame")
	frame.Name = listName
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.new(1, 0, 0, 0)
	frame.AutomaticSize = Enum.AutomaticSize.Y
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 4)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = frame
	local template = Instance.new("Frame")
	template.Name = "Template"
	template.BackgroundTransparency = 1
	template.Size = UDim2.new(1, 0, 0, 28 * (rows or 1))
	template.Visible = false
	local line = Instance.new("UIListLayout")
	line.FillDirection = Enum.FillDirection.Horizontal
	line.SortOrder = Enum.SortOrder.LayoutOrder
	line.Parent = template
	for index, field in fields do
		local label: any = grayLabel(field[1], "", field[2], index)
		if field[3] == "TextButton" then -- champ bouton (jour de MAIL…)
			local button = Instance.new("TextButton")
			button.Name = field[1]
			button.Size = label.Size
			button.TextScaled = true
			button.LayoutOrder = index
			label = button
		end
		label.TextWrapped = true
		label.Parent = template
	end
	template.Parent = frame
	return frame
end

-- Copies d'un Template : une par entrée, `fill(copy, entry)` ; les anciennes copies sont retirées.
local function render(template: Instance?, entries: { any }, fill: (Instance, any) -> ())
	if template == nil or not template:IsA("GuiObject") then
		return
	end
	local holder = template.Parent
	if holder == nil then
		return
	end
	for _, child in holder:GetChildren() do
		if child ~= template and child:GetAttribute("V6Copy") == true then
			child:Destroy()
		end
	end
	(template :: GuiObject).Visible = false
	for index, entry in entries do
		local copy = (template :: GuiObject):Clone()
		copy.Name = `Entry_{index}`
		copy.LayoutOrder = index
		copy.Visible = true
		copy:SetAttribute("V6Copy", true)
		fill(copy, entry)
		copy.Parent = holder
	end
end

-- Onglet de la section `page` : un appui demande la liste au serveur.
local function onTab(ctx: any, page: string, handler: () -> ())
	local tabs = Find.path(ctx.gui, "Tabs")
	if tabs == nil then
		return
	end
	for _, child in tabs:GetChildren() do
		-- L-910 : sur l'écran F2R, un onglet Frame aussi (ctx.activated l'écoute par InputBegan).
		if (child:IsA("GuiButton") or (ctx.f2r == true and child:IsA("GuiObject"))) and child:GetAttribute("Page") == page then
			ctx.connect(ctx.activated(child):Connect(handler))
		end
	end
end

------------------------------------------------------------------------------
-- LOG
------------------------------------------------------------------------------

local LOG_SECTION = "LogSection"
local LOG_FILTERS = { { "FilterAll", "ALL" }, { "FilterMe", "ME" }, { "FilterBans", "BANS" }, { "FilterEvents", "EVENTS" } }
local BAN_WORDS = { "Ban", "Kick", "Reset", "Board" }
local EVENT_COMMANDS = { StartEvent = true, StartEventAll = true, AdminAbuse = true, AdminAbuseHere = true, Announce = true, Feature = true, Switch = true }

local logState = { entries = {} :: { any }, filter = "FilterAll", ctx = nil :: any }

-- Lignes gardées par un filtre (FilterAll, FilterMe, FilterBans, FilterEvents).
function PanelV6.FilterLog(entries: { any }, filter: string, me: number): { any }
	local out: { any } = {}
	for _, entry in entries do
		local cmd = if type(entry.cmd) == "string" then entry.cmd else ""
		local keep = true
		if filter == "FilterMe" then
			keep = entry.uid == me
		elseif filter == "FilterBans" then
			keep = false
			for _, word in BAN_WORDS do
				if string.find(cmd, word, 1, true) then
					keep = true
				end
			end
		elseif filter == "FilterEvents" then
			keep = EVENT_COMMANDS[cmd] == true
		end
		if keep then
			table.insert(out, entry)
		end
	end
	return out
end

local function logText(entry: any): string
	if entry.na == true then
		return `{entry.cmd} ✗ not an admin` -- relecture du 14/12 : rien d'autre d'un non-admin
	end
	local target = if type(entry.target) == "string" then ` → {entry.target}` else ""
	local args = if type(entry.args) == "string" and entry.args ~= "" then ` {entry.args}` else ""
	local result = if entry.ok == true then "" else ` ✗ {entry.msg}`
	return `{entry.cmd}{target}{args}{result}`
end

local function paintLog()
	local ctx = logState.ctx
	if ctx == nil then
		return
	end
	local root = Find.path(ctx.gui, LOG_SECTION)
	if root == nil then
		return
	end
	for _, info in LOG_FILTERS do
		local button = Find.path(root, info[1])
		if button then
			mark(button, info[1] == logState.filter)
		end
	end
	local list = PanelV6.FilterLog(logState.entries, logState.filter, localPlayer.UserId)
	render(Find.path(root, "LogList.Template"), list, function(copy: Instance, entry: any)
		local stamp: number = if type(entry.t) == "number" then entry.t else 0
		setText(copy, "Time", tostring(os.date("%d/%m %H:%M", stamp)))
		setText(copy, "Who", tostring(entry.by))
		setText(copy, "Action", logText(entry))
		setText(copy, "Server", `{entry.job} {entry.env}`)
	end)
end

local function bindLog(ctx: any)
	local root = section(ctx, LOG_SECTION, "LOG · admin actions", 1010, function(frame: Instance, place: (GuiObject) -> ())
		place(grayButtons(ctx, "FilterRow", LOG_FILTERS))
		place(grayList("LogList", { { "Time", 0.18 }, { "Who", 0.2 }, { "Action", 0.47 }, { "Server", 0.15 } }, 2))
	end)
	if root == nil then
		return
	end
	logState.ctx = ctx
	logState.entries = {}
	pcall(ctx.buildTab, ctx.gui, LOG_SECTION, "LogTab", "LOG")
	for _, info in LOG_FILTERS do
		local button = Find.path(root :: Instance, info[1])
		if button and button:IsA("GuiButton") then
			ctx.connect(ctx.activated(button):Connect(function()
				logState.filter = info[1]
				paintLog()
			end))
		end
	end
	onTab(ctx, LOG_SECTION, function()
		ctx.query("Log")
	end)
	paintLog()
end

------------------------------------------------------------------------------
-- MAIL
------------------------------------------------------------------------------

local MAIL_SECTION = "MailSection"
local mailState = { day = nil :: string?, ctx = nil :: any }
local names: { [number]: string } = {}
local heads: { [number]: string } = {}

-- Pseudo d'un UserId (Players:GetNameFromUserIdAsync, une fois par joueur) ; `done(name)` quand il arrive.
local function nameOf(userId: number, done: (string) -> ())
	local known = names[userId]
	if known ~= nil then
		done(known)
		return
	end
	task.spawn(function()
		local ok, name = pcall(function(): any
			return Players:GetNameFromUserIdAsync(userId)
		end)
		if ok and type(name) == "string" then
			names[userId] = name
			done(name)
		end
	end)
end

local function headOf(userId: number, done: (string) -> ())
	local known = heads[userId]
	if known ~= nil then
		done(known)
		return
	end
	task.spawn(function()
		local ok, image = pcall(function(): any
			return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
		end)
		if ok and type(image) == "string" then
			heads[userId] = image
			done(image)
		end
	end)
end

-- « 2026-12-14 » → « 14/12 ».
function PanelV6.DayLabel(day: string): string
	local _, month, date = string.match(day, "^(%d+)%-(%d+)%-(%d+)$")
	return if month and date then `{date}/{month}` else day
end

local function paintMail(data: any)
	local ctx = mailState.ctx
	if ctx == nil then
		return
	end
	local root = Find.path(ctx.gui, MAIL_SECTION)
	if root == nil then
		return
	end
	mailState.day = if type(data.Day) == "string" then data.Day else mailState.day
	local days: { string } = if type(data.Days) == "table" then data.Days else {}
	render(Find.path(root, "DayList.Template"), days, function(copy: Instance, day: string)
		local button = Find.path(copy, "DayButton") or copy
		setText(copy, "DayButton", PanelV6.DayLabel(day))
		if copy:IsA("TextButton") and Find.path(copy, "DayButton") == nil then
			(copy :: any).Text = PanelV6.DayLabel(day)
		end
		if ctx.v16 ~= nil and Find.path(button, "Label") ~= nil then
			setText(copy, "DayButton", "") -- L-1055 : écran v16, le jour est dans DayButton.Label
			setText(button, "Label", PanelV6.DayLabel(day))
		end
		mark(copy, day == mailState.day)
		if button:IsA("GuiButton") then
			ctx.connect(ctx.activated(button):Connect(function()
				ctx.query("Mail", day)
			end))
		end
	end)
	local entries: { any } = if type(data.Entries) == "table" then data.Entries else {}
	local count = if type(data.Count) == "number" then data.Count else #entries
	setText(root, "CountLabel", `{count} message{if count == 1 then "" else "s"} · {PanelV6.DayLabel(mailState.day or "")}`)
	render(Find.path(root, "MailList.Template"), entries, function(copy: Instance, entry: any)
		local userId = if type(entry.uid) == "number" then entry.uid else 0
		local stamp: number = if type(entry.t) == "number" then entry.t else 0
		local kind = if type(entry.kind) == "string" then `[{string.upper(entry.kind)}] ` else ""
		setText(copy, "SenderName", tostring(userId))
		setText(copy, "When", `{tostring(os.date("%H:%M", stamp))} · zone {tostring(entry.zone)}`)
		local message = Find.path(copy, "MessageText")
		if message and (message:IsA("TextLabel") or message:IsA("TextButton")) then
			(message :: any).RichText = false -- texte d'un joueur : aucune balise interprétée chez l'admin
		end
		setText(copy, "MessageText", kind .. tostring(entry.text))
		if userId <= 0 then
			-- Audit du 15/12 (Features.RtbfKeysFix) : message sans auteur (anonyme) : expéditeur neutre, aucun appel à Roblox.
			setText(copy, "SenderName", "Anonymous")
			return
		end
		nameOf(userId, function(name: string)
			setText(copy, "SenderName", name)
		end)
		local avatar = Find.path(copy, "Avatar")
		if avatar and avatar:IsA("ImageLabel") then
			headOf(userId, function(image: string)
				(avatar :: ImageLabel).Image = image
			end)
		end
	end)
end

local function bindMail(ctx: any)
	local root = section(ctx, MAIL_SECTION, "MAIL · mailbox messages", 1011, function(_frame: Instance, place: (GuiObject) -> ())
		local days = grayList("DayList", { { "DayButton", 1, "TextButton" } })
		place(days)
		local count = grayLabel("CountLabel", "", 1, 0)
		count.Size = UDim2.new(1, 0, 0, 28)
		place(count)
		place(grayList("MailList", { { "SenderName", 0.2 }, { "When", 0.2 }, { "MessageText", 0.6 } }, 3))
	end)
	if root == nil then
		return
	end
	mailState.ctx = ctx
	pcall(ctx.buildTab, ctx.gui, MAIL_SECTION, "MailTab", "MAIL")
	onTab(ctx, MAIL_SECTION, function()
		ctx.query("Mail", mailState.day)
	end)
end

------------------------------------------------------------------------------
-- SWITCHES
------------------------------------------------------------------------------

local SWITCHES_SECTION = "SwitchesSection"
local CONFIRM_WINDOW = 5 -- s : second appui qui confirme ALL SERVERS sans ConfirmDialog
local switchState = { entries = {} :: { any }, ctx = nil :: any, armed = nil :: { name: string, at: number }? }
local switchHere: (() -> boolean)? = nil -- portée choisie (ctx.scope) : vrai = THIS SERVER

local function stateText(entry: any): string
	if entry.Locked == true then
		return `{if entry.Value then "ON" else "OFF"} · locked`
	end
	local scope = ""
	if entry.Scope == "Here" or entry.Scope == "All" then
		local left = if type(entry.EndsAt) == "number" then math.max(0, entry.EndsAt - os.time()) else 0
		scope = ` · {if entry.Scope == "All" then "all servers" else "this server"}, {math.ceil(left / 3600)} h left`
	end
	return `{if entry.Value then "ON" else "OFF"} · {string.lower(tostring(entry.Source))}{scope}`
end

-- ConfirmDialog de la maquette (DialogTitle, DialogText, DialogYesButton, DialogNoButton ; voile ConfirmScrim), sinon nil.
local function confirmDialog(ctx: any): Instance?
	local dialog = Find.path(ctx.gui, "ConfirmDialog")
	if dialog and dialog:IsA("GuiObject") and Find.path(dialog, "DialogYesButton") and Find.path(dialog, "DialogNoButton") then
		return dialog
	end
	return nil
end

local function send(ctx: any, name: string, action: string, here: boolean)
	ctx.query("Switches", name, action, if here then "here" else "all")
end

-- Appui sur ToggleButton : THIS SERVER part tout de suite ; ALL SERVERS demande une confirmation (ConfirmDialog, sinon un second
-- appui dans les CONFIRM_WINDOW s).
function PanelV6.Toggle(ctx: any, entry: any)
	if entry.Locked == true then
		ctx.setStatus(`{entry.Name} is locked (Creator Hub only).`)
		return
	end
	local action = if entry.Value then "off" else "on"
	local getter = switchHere
	local here = getter == nil or getter() == true
	if here then
		send(ctx, entry.Name, action, true)
		return
	end
	local dialog = confirmDialog(ctx)
	if dialog ~= nil then
		local box = dialog :: GuiObject
		setText(box, "DialogTitle", "ALL SERVERS")
		setText(box, "DialogText", `Turn {entry.Name} {string.upper(action)} on ALL servers for 24 h?`)
		local scrim = Find.path(ctx.gui, "ConfirmScrim")
		local function close()
			box.Visible = false
			if scrim and scrim:IsA("GuiObject") then
				scrim.Visible = false
			end
		end
		local yes = Find.path(box, "DialogYesButton") :: Instance
		local no = Find.path(box, "DialogNoButton") :: Instance
		local connections: { any } = {}
		local function done()
			for _, connection in connections do
				connection:Disconnect()
			end
			close()
		end
		local onYes = ctx.activated(yes):Connect(function()
			done()
			send(ctx, entry.Name, action, false)
		end)
		local onNo = ctx.activated(no):Connect(done)
		table.insert(connections, onYes)
		table.insert(connections, onNo)
		box.Visible = true
		if scrim and scrim:IsA("GuiObject") then
			scrim.Visible = true
		end
		return
	end
	local armed = switchState.armed
	local now = os.clock()
	if armed ~= nil and armed.name == entry.Name and now - armed.at <= CONFIRM_WINDOW then
		switchState.armed = nil
		send(ctx, entry.Name, action, false)
		return
	end
	switchState.armed = { name = entry.Name, at = now }
	ctx.setStatus(`Tap again to turn {entry.Name} {string.upper(action)} on ALL servers (24 h).`)
end

local function paintSwitches()
	local ctx = switchState.ctx
	if ctx == nil then
		return
	end
	local root = Find.path(ctx.gui, SWITCHES_SECTION)
	if root == nil then
		return
	end
	local search = Find.path(root, "SwitchSearchBox")
	local query = string.lower(if search and search:IsA("TextBox") then search.Text else "")
	local shown: { any } = {}
	for _, entry in switchState.entries do
		if type(entry.Name) == "string" and (query == "" or string.find(string.lower(entry.Name), query, 1, true) ~= nil) then
			table.insert(shown, entry)
		end
	end
	render(Find.path(root, "SwitchList.Template"), shown, function(copy: Instance, entry: any)
		setText(copy, "EntryName", entry.Name)
		setText(copy, "State", stateText(entry))
		local toggle = Find.path(copy, "ToggleButton")
		if toggle and toggle:IsA("GuiButton") then
			ctx.setButtonText(toggle, if entry.Value then "TURN OFF" else "TURN ON")
			toggle.Visible = entry.Locked ~= true
			ctx.connect(ctx.activated(toggle):Connect(function()
				PanelV6.Toggle(ctx, entry)
			end))
		end
	end)
end

local function bindSwitches(ctx: any)
	local root = section(ctx, SWITCHES_SECTION, "SWITCHES · live (24 h)", 1012, function(_frame: Instance, place: (GuiObject) -> ())
		local search = ctx.copyOr(ctx.gui, "SearchBox", "TextBox", "TextBox", "SwitchSearchBox")
		search.Text = ""
		search.PlaceholderText = "Search a switch"
		search.Size = UDim2.new(1, 0, 0, ROW_HEIGHT)
		place(search)
		place(grayList("SwitchList", { { "EntryName", 0.45 }, { "State", 0.3 }, { "ToggleButton", 0.25, "TextButton" } }, 2))
	end)
	if root == nil then
		return
	end
	switchState.ctx = ctx
	switchHere = nil
	if type(ctx.scope) == "function" then
		local getter: any = (ctx.scope :: any)(root, SWITCHES_SECTION)
		switchHere = getter
	end
	pcall(ctx.buildTab, ctx.gui, SWITCHES_SECTION, "SwitchesTab", "SWITCHES")
	local search = Find.path(root :: Instance, "SwitchSearchBox")
	if search and search:IsA("TextBox") then
		ctx.connect(search:GetPropertyChangedSignal("Text"):Connect(paintSwitches))
	end
	onTab(ctx, SWITCHES_SECTION, function()
		ctx.query("Switches")
	end)
end

------------------------------------------------------------------------------
-- ABUSE : préréglages (Features.AdminAbusePresets / …Dev ; Config/AdminAbuse.BoostPresets)
------------------------------------------------------------------------------

local function optionalConfig(name: string): any
	local ok, value = pcall(function(): any
		local module = Shared:WaitForChild("Config"):FindFirstChild(name)
		return if module then (require :: any)(module) else nil
	end)
	return if ok and type(value) == "table" then value else nil
end

-- L-901 point 2 : Features.AdminPresetsOff (partout) ou AdminPresetsOffDev (jeu DEV, TEST, LAB) : préréglages retirés.
function PanelV6.PresetsRemoved(): boolean
	local flags = optionalConfig("Features")
	if flags == nil then
		return false
	end
	if flags.AdminPresetsOff == true then
		return true
	end
	local ids = optionalConfig("ProductIds")
	return flags.AdminPresetsOffDev == true and ids ~= nil and ids.IsDev == true
end

function PanelV6.PresetsOn(): boolean
	local flags = optionalConfig("Features")
	if flags == nil or PanelV6.PresetsRemoved() then
		return false
	end
	if flags.AdminAbusePresets == true then
		return true
	end
	local ids = optionalConfig("ProductIds")
	return flags.AdminAbusePresetsDev == true and ids ~= nil and ids.IsDev == true
end

-- Remplit les lignes de l'admin abuse (copies de BoostList.Template d'attribut EntryId : RowFactorBox, RowMinutesBox) avec le
-- préréglage `id` ; les autres lignes sont vidées. Faux si le préréglage est inconnu.
function PanelV6.ApplyPreset(boosts: any, id: string): boolean
	local AdminAbuse = optionalConfig("AdminAbuse")
	local preset: any = nil
	for _, entry in (if AdminAbuse then AdminAbuse.BoostPresets else nil) or {} do
		if entry.Id == id then
			preset = entry
		end
	end
	if preset == nil or boosts == nil then
		return false
	end
	for _, copy in boosts.copies do
		local wanted: any = nil
		for _, entry in preset.Boosts do
			if entry.Boost == copy:GetAttribute("EntryId") then
				wanted = entry
			end
		end
		local factorBox = Find.path(copy, "RowFactorBox")
		local minutesBox = Find.path(copy, "RowMinutesBox")
		if factorBox and factorBox:IsA("TextBox") then
			factorBox.Text = if wanted then tostring(wanted.Factor) else ""
		end
		if minutesBox and minutesBox:IsA("TextBox") then
			minutesBox.Text = if wanted then tostring(wanted.Minutes) else ""
		end
	end
	return true
end

-- PresetRow de Clément (Template : PresetButton), sinon un repli gris en haut de la section ; un bouton par préréglage. SAVE
-- (SavePresetButton) est caché : rien n'est encore sauvegardé.
function PanelV6.BindPresets(ctx: any, abuseSection: Instance, boosts: any)
	local AdminAbuse = optionalConfig("AdminAbuse")
	if PanelV6.PresetsRemoved() then
		-- L-901 point 2 : la ligne des préréglages et SAVE de l'écran de Clément cachés (aucun bouton branché).
		for _, name in { "PresetRow", "SavePresetButton" } do
			local found = Find.path(abuseSection, name)
			if found and found:IsA("GuiObject") then
				found.Visible = false
			end
		end
		return
	end
	if not PanelV6.PresetsOn() or AdminAbuse == nil or type(AdminAbuse.BoostPresets) ~= "table" then
		return
	end
	local row = Find.path(abuseSection, "PresetRow")
	if row == nil and ctx.f2r == true then
		return -- L-910 : écran F2R, rien n'y est construit
	end
	if row == nil then
		local frame = Instance.new("Frame")
		frame.Name = "PresetRow"
		frame.BackgroundTransparency = 1
		frame.Size = UDim2.new(1, 0, 0, ROW_HEIGHT)
		frame.LayoutOrder = 0
		local layout = Instance.new("UIListLayout")
		layout.FillDirection = Enum.FillDirection.Horizontal
		layout.Padding = UDim.new(0.01, 0)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = frame
		local template = Instance.new("Frame")
		template.Name = "Template"
		template.BackgroundTransparency = 1
		template.Size = UDim2.new(0.32, 0, 1, 0)
		template.Visible = false
		local button = ctx.copyOr(ctx.gui, "GiveButton", "GuiButton", "TextButton", "PresetButton")
		button.Size = UDim2.fromScale(1, 1)
		button.Parent = template
		template.Parent = frame
		frame.Parent = abuseSection
		row = frame
	end
	render(Find.path(row :: Instance, "Template"), AdminAbuse.BoostPresets, function(copy: Instance, preset: any)
		local button = Find.path(copy, "PresetButton") or copy
		ctx.setButtonText(button, preset.Label)
		if button:IsA("GuiButton") then
			ctx.connect(ctx.activated(button):Connect(function()
				if PanelV6.ApplyPreset(boosts, preset.Id) then
					ctx.setStatus(`{preset.Label}: lines filled. Check them, then LAUNCH EVENT.`)
				end
			end))
		end
	end)
	local save = Find.path(abuseSection, "SavePresetButton")
	if save and save:IsA("GuiObject") then
		save.Visible = false
	end
end

------------------------------------------------------------------------------
-- Branchement
------------------------------------------------------------------------------

-- L-856 : Admin/PanelV6b (POLLS, titres de la semaine), protégé (absent d'un faux arbre de banc : rien).
local PanelV6b: any = (function(): any
	local ok, result = pcall(function(): any
		local module = script.Parent:FindFirstChild("PanelV6b")
		return if module ~= nil then (require :: any)(module) else nil
	end)
	return if ok and type(result) == "table" then result else nil
end)()

local TOOLS = {
	section = section,
	grayLabel = grayLabel,
	grayButtons = grayButtons,
	grayList = grayList,
	render = render,
	onTab = onTab,
	setText = setText,
	mark = mark,
	nameOf = nameOf,
	headOf = headOf,
}

local POLL_SECTION = "PollsSection"
local titlesPage: string? = nil -- section grise des titres de la semaine (nil : WeeklyList est dans une section de Clément)

local TABS: { { id: string, page: string?, bind: (any) -> () } } = {
	{ id = "Log", page = LOG_SECTION, bind = bindLog },
	{ id = "Mail", page = MAIL_SECTION, bind = bindMail },
	{ id = "Switches", page = SWITCHES_SECTION, bind = bindSwitches },
}
if PanelV6b ~= nil then
	table.insert(TABS, { id = "Poll", page = POLL_SECTION, bind = function(ctx: any)
		PanelV6b.BindPoll(ctx, TOOLS)
	end })
	table.insert(TABS, { id = "Titles", page = nil, bind = function(ctx: any)
		titlesPage = PanelV6b.BindTitles(ctx, TOOLS)
	end })
end

local bound: { [Instance]: { [string]: boolean } } = setmetatable({}, { __mode = "k" }) :: any

function PanelV6.Bind(ctx: any)
	local done = bound[ctx.gui]
	if done == nil then
		done = {}
		bound[ctx.gui] = done
	end
	for _, tab in TABS do
		local allowed = PanelV6.Allowed(tab.id)
		if allowed and not (done :: any)[tab.id] then
			(done :: any)[tab.id] = true
			local ok, err = pcall(tab.bind :: any, ctx) -- :: any : ancien solveur (pcall à une valeur)
			if not ok then
				ctx.reportOnce(`v6-bind:{tab.id}`, `[Admin] onglet {tab.id} pas branché : {err}`)
			end
		end
		if (done :: any)[tab.id] then
			local page = if tab.id == "Titles" then titlesPage else tab.page
			if page ~= nil then
				ctx.showPage(ctx.gui, page, allowed)
			elseif tab.id == "Titles" and PanelV6b ~= nil then
				PanelV6b.ShowTitles(allowed) -- L-856 : WeeklyList dans une section de Clément : la liste seule
			end
		end
	end
end

function PanelV6.Receive(tab: string, json: string)
	local ok, data = pcall(function(): any
		return HttpService:JSONDecode(json)
	end)
	if not ok or type(data) ~= "table" then
		return
	end
	if tab == "Log" and type(data.Entries) == "table" then
		logState.entries = data.Entries
		paintLog()
	elseif tab == "Mail" then
		paintMail(data)
	elseif tab == "Switches" and type(data.Entries) == "table" then
		switchState.entries = data.Entries
		paintSwitches()
	elseif (tab == "Poll" or tab == "Titles") and PanelV6b ~= nil then
		PanelV6b.Receive(tab, data) -- L-856
	end
end

return PanelV6
