--!strict
-- PanelV16 (L-1055, Clément 22/12, docs/claude/notes/2026-12-25_admin_v16.md ; client) : le panneau admin v16, UI_Admin_V16 sur
-- ordinateur et UI_Admin_V16_Phone sur téléphone, branché par AdminController quand Features.AdminV16 (partout) ou AdminV16Dev (jeu
-- DEV, TEST, LAB) est allumé, le panneau v5 allumé, et l'écran de l'appareil complet (Contract/UI.AdminV16Needed). Sinon : le panneau
-- d'aujourd'hui. L'écran est traité comme un écran F2R (Admin/PanelF2R) : rien n'y est construit. Mêmes commandes, mêmes droits :
-- AdminService et ses services décident et revalident tout.
--
--   - Page Events (AdminAbuseSection) : EventList = thèmes, boosts et événements ; un appui choisit ou retire. LaunchEventButton
--     envoie la commande d'aujourd'hui pour chacun (AdminAbuse ou AdminAbuseHere, StartEvent ou StartEventAll), StopEventButton
--     arrête ceux qui sont en cours. Durée commune (MinutesBox : boosts et thèmes ; vide : celle de Config) ; un événement garde sa
--     durée, comme aujourd'hui. Puissance commune (FactorList, FactorBox, PowerMenuButton) : boosts seulement.
--     Les thèmes partent avant les boosts : la puissance choisie remplace celle du thème pour le même boost. Deux StartEventAll
--     sont espacés du délai que le serveur impose (Admin.EventsAll.Cooldown).
--   - Confirmation (ConfirmDialog, ConfirmScrim) avant un lancement sur tous les serveurs et avant toute annonce ; un arrêt part
--     tout de suite.
--   - Player (StatsTab) : StatsSection, TeleportSection, TitlesSection et BaseSection ensemble ; téléphone : une à la fois
--     (PlayerSubTabs). TargetSection (ordinateur) : pages Give, Player et Reset.
--   - Téléphone : PlayerMenu, LiveMenu et KindRow sont des volets ouverts par leur bouton ; PowerMenuButton et ScopeMenuButton
--     passent à la valeur suivante.
--   - Onglet Mega de GIVE caché tant que TargetBoostSection n'est pas dans l'écran.
--
-- API (AdminController) :
--   PanelV16.Pick(playerGui) -> ScreenGui?              l'écran v16 à ouvrir sur cet appareil ; nil : le panneau d'aujourd'hui
--   PanelV16.Is(gui) -> boolean
--   PanelV16.Prepare(gui) -> State                      pages des onglets, volets fermés ; l'état va dans ctx.v16
--   PanelV16.Bind(ctx)                                  menus, sous-onglets, confirmation
--   PanelV16.BindEvents(ctx, fill, events)              page Events ; events : AdminLists « Events »
--   PanelV16.Scope(ctx, section, key) -> () -> boolean  vrai = THIS SERVER
--   PanelV16.Confirm(ctx, title, text, onYes)
--   PanelV16.ShowPage(ctx, page)
--   PanelV16.Reset(ctx)                                 volets et confirmation fermés
--   PanelV16.StopPending()                              ce qui restait à lancer est abandonné (STOP ALL)
--   PanelV16.StatusText(commandId, ok, message) -> string   réponses d'un même LAUNCH réunies
--   PanelV16.PlayerEntries(ctx) -> { Entry }            joueurs gardés par PlayerSearchBox
--   PanelV16.PaintPlayers(copies)
-- ctx : celui du panneau v5 (Admin/PanelV5), plus v16 (State).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local Contract = require(Shared:WaitForChild("Contract"):WaitForChild("UI")) :: any
local Admin = require(Shared:WaitForChild("Config"):WaitForChild("Admin")) :: any
local AdminAbuse = require(Shared:WaitForChild("Config"):WaitForChild("AdminAbuse")) :: any
local LiveEvents = require(Shared:WaitForChild("Config"):WaitForChild("LiveEvents")) :: any
local PanelV5 = require(script.Parent:WaitForChild("PanelV5")) :: any

type Entry = { Id: string, Label: string }
type EventEntry = { Id: string, Label: string, Kind: string, Key: string, Icon: string? } -- Kind : « Theme », « Boost » ou « Event »
type Order = { command: string, value: number?, text: string, text2: string? }
export type State = {
	phone: boolean,
	page: string,
	sub: string, -- téléphone : section montrée par la page Player
	selected: { [string]: boolean }, -- EntryId de EventList
	pending: (() -> ())?, -- ce que lance YES
	drawers: { GuiObject },
}

local PanelV16 = {}

local PC_SCREEN, PHONE_SCREEN = "UI_Admin_V16", "UI_Admin_V16_Phone"
local EVENTS_SECTION = "AdminAbuseSection"
local PLAYER_PAGE = "StatsSection"
local PLAYER_SECTIONS = { "StatsSection", "TeleportSection", "TitlesSection", "BaseSection" }
local PAGES: { [string]: string } = {
	GiveTab = "GiveSection",
	AbuseTab = EVENTS_SECTION,
	StatsTab = PLAYER_PAGE,
	AnnounceTab = "AnnounceSection",
	PollsTab = "PollsSection",
	MailTab = "MailSection",
	LogTab = "LogSection",
	ResetTab = "DangerSection",
}
local TARGET_PAGES: { [string]: boolean } = { GiveSection = true, StatsSection = true, DangerSection = true }
local SUB_TABS: { [string]: string } = {
	SubMoneyButton = "StatsSection",
	SubTeleportButton = "TeleportSection",
	SubTitlesButton = "TitlesSection",
	SubBaseButton = "BaseSection",
}
local DRAWERS: { [string]: string } = { PlayerMenuButton = "PlayerMenu", LiveMenuButton = "LiveMenu", KindMenuButton = "GiveSection.KindRow" }
local RICH_LABELS = { "TargetLabel", "BoostStatus", "PollStatus", "ConfirmText" } -- textes que le code écrit avec des balises
local ALL_MARGIN = 0.5 -- s de plus que Admin.EventsAll.Cooldown entre deux StartEventAll

local localPlayer = Players.LocalPlayer

local function trimmed(box: Instance?): string
	return if box and box:IsA("TextBox") then (string.gsub(box.Text, "^%s*(.-)%s*$", "%1")) else ""
end

local function setText(root: Instance, name: string, text: string)
	local found = Find.path(root, name)
	if found and found:IsA("TextLabel") then
		found.Text = text
	end
end

local function show(object: Instance?, on: boolean)
	if object and object:IsA("GuiObject") then
		object.Visible = on
	end
end

local function mark(button: Instance?, on: boolean)
	if button then
		button:SetAttribute("Selected", on)
		show(button:FindFirstChild("Selected", true), on)
	end
end

local function hook(ctx: any, root: Instance, path: string, handler: () -> ())
	local button = Find.path(root, path)
	if button and button:IsA("GuiButton") then
		ctx.connect(ctx.activated(button):Connect(handler))
	end
end

-- Texte d'un bouton de volet : son étiquette Label, sinon toutes ses étiquettes, sinon le sien.
local function setMenuText(button: Instance?, text: string)
	if button == nil then
		return
	end
	local label = Find.path(button, "Label")
	if label and label:IsA("TextLabel") then
		label.Text = text
	else
		local written = false
		for _, child in button:GetDescendants() do
			if child:IsA("TextLabel") then
				child.Text = text
				written = true
			end
		end
		if not written and button:IsA("TextButton") then
			button.Text = text
		end
	end
end

------------------------------------------------------------------------------
-- Écran
------------------------------------------------------------------------------

local warned: { [string]: boolean } = {}

local function complete(gui: ScreenGui): boolean
	local missing: { string } = {}
	for _, element in Contract.AdminV16Needed[gui.Name] do
		local found = Find.path(gui, element.Path)
		if found == nil or not found:IsA(element.Class) then
			table.insert(missing, element.Path)
		end
	end
	if #missing > 0 and not warned[gui.Name] then
		warned[gui.Name] = true
		warn(`[Admin] {gui.Name} incomplet, panneau d'avant : {table.concat(missing, ", ")}`)
	end
	return #missing == 0
end

-- Téléphone : HudDevice (module du projet), comme les autres écrans ; tablette, console et ordinateur : l'écran d'ordinateur.
local function onPhone(): boolean
	local ok, kind = pcall(function(): any
		local folder = (script.Parent :: Instance).Parent :: Instance
		return ((require :: any)(folder:WaitForChild("UI"):WaitForChild("HudDevice"))).Kind()
	end)
	return ok and kind == "Phone"
end

function PanelV16.Is(gui: Instance): boolean
	return gui.Name == PC_SCREEN or gui.Name == PHONE_SCREEN
end

function PanelV16.Pick(playerGui: Instance): ScreenGui?
	if not PanelV5.FlagOn("AdminV16") or not PanelV5.On() then
		return nil
	end
	local gui = playerGui:FindFirstChild(if onPhone() then PHONE_SCREEN else PC_SCREEN)
	return if gui and gui:IsA("ScreenGui") and complete(gui) then gui else nil
end

function PanelV16.Prepare(gui: ScreenGui): State
	local tabs = Find.path(gui, "Tabs") :: Instance
	for name, page in PAGES do
		local tab = Find.path(tabs, name)
		if tab then
			tab:SetAttribute("Page", page)
		end
	end
	for _, name in RICH_LABELS do
		local label = Find.path(gui, name)
		if label and label:IsA("TextLabel") then
			label.RichText = true
		end
	end
	-- Fenêtre comme UI_Admin : du groupe des menus (Motion, manette), et le reste de l'UI caché (PanelFocus la connaît par son nom).
	if gui:GetAttribute("ScreenGroup") == nil then
		gui:SetAttribute("ScreenGroup", "Menu")
	end
	if gui:GetAttribute("Focus") == nil then
		gui:SetAttribute("Focus", true)
	end
	return { phone = gui.Name == PHONE_SCREEN, page = "", sub = PLAYER_PAGE, selected = {}, pending = nil, drawers = {} }
end

------------------------------------------------------------------------------
-- Volets, sous-onglets, confirmation
------------------------------------------------------------------------------

local function closeConfirm(ctx: any)
	ctx.v16.pending = nil
	show(Find.path(ctx.gui, "ConfirmDialog"), false)
	show(Find.path(ctx.gui, "ConfirmScrim"), false)
end

function PanelV16.CloseDrawers(ctx: any)
	for _, drawer in ctx.v16.drawers do
		drawer.Visible = false
	end
end

function PanelV16.Reset(ctx: any)
	PanelV16.CloseDrawers(ctx)
	closeConfirm(ctx)
end

function PanelV16.Confirm(ctx: any, title: string, text: string, onYes: () -> ())
	local dialog = Find.path(ctx.gui, "ConfirmDialog") :: Instance
	setText(dialog, "DialogTitle", title)
	local label = Find.path(dialog, "DialogText")
	if label and label:IsA("TextLabel") then
		label.RichText = false -- texte tapé : aucune balise interprétée
		label.Text = text
	end
	ctx.v16.pending = onYes
	show(Find.path(ctx.gui, "ConfirmScrim"), true)
	show(dialog, true)
end

function PanelV16.ShowPage(ctx: any, page: string)
	local state: State = ctx.v16
	local body = Find.path(ctx.gui, "Body") :: Instance
	state.page = page
	for _, name in PAGES do
		show(Find.path(body, name), name == page)
	end
	for _, name in PLAYER_SECTIONS do
		show(Find.path(body, name), page == PLAYER_PAGE and (not state.phone or name == state.sub))
	end
	show(Find.path(ctx.gui, "PlayerSubTabs"), state.phone and page == PLAYER_PAGE)
	for name, section in SUB_TABS do
		mark(Find.path(ctx.gui, `PlayerSubTabs.{name}`), section == state.sub)
	end
	if not state.phone then
		show(Find.path(ctx.gui, "TargetSection"), TARGET_PAGES[page] == true)
	end
	PanelV16.Reset(ctx)
end

function PanelV16.Bind(ctx: any)
	local gui: ScreenGui = ctx.gui
	local state: State = ctx.v16
	hook(ctx, gui, "ConfirmDialog.DialogYesButton", function()
		local onYes = state.pending
		closeConfirm(ctx)
		if onYes then
			onYes()
		end
	end)
	hook(ctx, gui, "ConfirmDialog.DialogNoButton", function()
		closeConfirm(ctx)
	end)
	if Find.path(gui, "GiveSection.TargetBoostSection") == nil then
		show(Find.path(gui, "KindRow.MegaKindButton"), false) -- rien derrière cet onglet
	end
	if state.phone then
		for button, path in DRAWERS do
			local drawer = Find.path(gui, path)
			if drawer and drawer:IsA("GuiObject") then
				table.insert(state.drawers, drawer)
				hook(ctx, gui, button, function()
					local open = not drawer.Visible
					PanelV16.CloseDrawers(ctx)
					drawer.Visible = open
				end)
			end
		end
		local kindRow = Find.path(gui, "GiveSection.KindRow") :: Instance
		for _, child in kindRow:GetDescendants() do
			if child:IsA("GuiButton") then
				hook(ctx, child.Parent :: Instance, child.Name, function()
					PanelV16.CloseDrawers(ctx)
				end)
			end
		end
		for name, section in SUB_TABS do
			hook(ctx, gui, `PlayerSubTabs.{name}`, function()
				state.sub = section
				PanelV16.ShowPage(ctx, PLAYER_PAGE)
			end)
		end
	end
	PanelV16.Reset(ctx)
end

-- Téléphone : la sorte choisie s'écrit sur KindMenuButton (le volet des sortes est fermé), avec le texte de son propre bouton.
function PanelV16.PaintKind(ctx: any, button: Instance?)
	if not ctx.v16.phone or button == nil then
		return
	end
	local label = Find.path(button, "Label") or button:FindFirstChildWhichIsA("TextLabel", true) or button
	local text: string = if label:IsA("TextLabel") or label:IsA("TextButton") then (label :: any).Text else ""
	if text ~= "" then
		setMenuText(Find.path(ctx.gui, "KindMenuButton"), text)
	end
end

------------------------------------------------------------------------------
-- Portée
------------------------------------------------------------------------------

local scopes: { [string]: boolean } = {} -- clé de section → THIS SERVER ; gardé entre deux ouvertures, comme le panneau v5

function PanelV16.Scope(ctx: any, section: Instance, key: string): () -> boolean
	if scopes[key] == nil then
		scopes[key] = true
	end
	local function choose(here: boolean)
		scopes[key] = here
		mark(Find.path(section, "ScopeThisButton"), here)
		mark(Find.path(section, "ScopeAllButton"), not here)
		setMenuText(Find.path(section, "ScopeMenuButton"), if here then "SCOPE: THIS SERVER" else "SCOPE: ALL SERVERS")
	end
	hook(ctx, section, "ScopeThisButton", function()
		choose(true)
	end)
	hook(ctx, section, "ScopeAllButton", function()
		choose(false)
	end)
	hook(ctx, section, "ScopeMenuButton", function()
		choose(not scopes[key])
	end)
	choose(scopes[key] == true)
	return function(): boolean
		return scopes[key] == true
	end
end

------------------------------------------------------------------------------
-- Envoi d'une sélection
------------------------------------------------------------------------------

local run = 0 -- change à chaque envoi et à chaque STOP : l'envoi d'avant s'arrête
local waiting = false -- un LAUNCH a encore des commandes à envoyer
local lastAllAt = -math.huge -- os.clock du dernier StartEventAll
local batch: { ids: { [string]: boolean }, total: number, done: number, failed: { string }, untilAt: number }? = nil

function PanelV16.StopPending()
	run += 1
	waiting = false
	batch = nil
end

function PanelV16.StatusText(commandId: string, ok: boolean, message: string): string
	local current = batch
	if current == nil or not current.ids[commandId] or os.clock() > current.untilAt then
		return message
	end
	current.done += 1
	if not ok then
		table.insert(current.failed, message)
	end
	if current.done >= current.total then
		batch = nil
	end
	local good = current.done - #current.failed
	return `{good} of {current.total} done · {if #current.failed > 0 then table.concat(current.failed, " · ") else message}`
end

local function sendAll(ctx: any, orders: { Order })
	PanelV16.StopPending()
	local mine = run
	local cooldown = Admin.EventsAll.Cooldown + ALL_MARGIN
	local ids: { [string]: boolean } = {}
	for _, order in orders do
		ids[order.command] = true
	end
	batch = if #orders > 1 then { ids = ids, total = #orders, done = 0, failed = {}, untilAt = math.huge } else nil
	waiting = true
	task.spawn(function()
		for index, order in orders do
			while order.command == "StartEventAll" and os.clock() - lastAllAt < cooldown do
				local left = lastAllAt + cooldown - os.clock()
				ctx.setStatus(`Next all-servers event in {math.ceil(left)} s ({#orders - index + 1} left).`)
				task.wait(left)
				if run ~= mine then
					return
				end
			end
			if order.command == "StartEventAll" then
				lastAllAt = os.clock()
			end
			ctx.send(order.command, order.value, order.text, order.text2)
			if index < #orders then
				task.wait(Admin.PanelV5.LaunchGap)
				if run ~= mine then
					return
				end
			end
		end
		waiting = false
		if batch then
			batch.untilAt = os.clock() + 5
		end
	end)
end

------------------------------------------------------------------------------
-- Page Events
------------------------------------------------------------------------------

local function eventEntries(events: { Entry }): { EventEntry }
	local entries: { EventEntry } = {}
	for _, theme in AdminAbuse.Themes do
		table.insert(entries, { Id = theme.Id, Label = theme.DisplayName, Kind = "Theme", Key = `Theme:{theme.Id}` })
	end
	for _, boost in AdminAbuse.Boosts do
		table.insert(entries, { Id = boost.Id, Label = boost.Name, Kind = "Boost", Key = `Boost:{boost.Id}`, Icon = boost.Icon })
	end
	for _, event in events do
		if event.Id ~= Admin.StopLiveEvent then
			local pill = LiveEvents.Pills[event.Id]
			table.insert(entries, { Id = event.Id, Label = event.Label, Kind = "Event", Key = `Event:{event.Id}`, Icon = if pill then pill.Icon else nil })
		end
	end
	return entries
end

-- Ce qui est en cours sur ce serveur : clé d'EventList → secondes qui restent (0 : sans chrono).
local function runningNow(): { [string]: number }
	local now = Workspace:GetServerTimeNow()
	local running: { [string]: number } = {}
	for _, active in AdminAbuse.ReadActive(Workspace, now) do
		running[`Boost:{active.Boost.Id}`] = active.Remaining
	end
	local theme = AdminAbuse.ReadTheme(Workspace, now)
	if theme then
		running[`Theme:{theme.Theme.Id}`] = theme.Remaining
	end
	local live, endsAt = Workspace:GetAttribute(LiveEvents.IdAttribute), Workspace:GetAttribute(LiveEvents.EndsAtAttribute)
	if type(live) == "string" then
		running[`Event:{live}`] = if type(endsAt) == "number" then math.max(0, endsAt - now) else 0
	end
	for id in Admin.StopEvents do
		if PanelV5.StopIdFor(id) ~= nil then
			running[`Event:{id}`] = 0
		end
	end
	return running
end

function PanelV16.BindEvents(ctx: any, fill: any, events: { Entry })
	local state: State = ctx.v16
	local section = Find.path(ctx.gui, EVENTS_SECTION) :: Instance
	local here = PanelV16.Scope(ctx, section, EVENTS_SECTION)
	local entries = eventEntries(events)
	local list = ctx.listOf(section, "EventList.Template")

	local function allowed(entry: EventEntry): boolean
		if entry.Kind == "Event" then
			return ctx.allowsEvent(entry.Id)
		end
		return entry.Kind == "Boost" or localPlayer:GetAttribute(AdminAbuse.ThemesOnAttribute) == true
	end
	local function chosen(): { EventEntry }
		local picked: { EventEntry } = {}
		for _, entry in entries do
			if state.selected[entry.Key] and allowed(entry) then
				table.insert(picked, entry)
			end
		end
		return picked
	end

	local function paint()
		local running = runningNow()
		for index, copy in list.copies do
			local entry = entries[index]
			local on = state.selected[entry.Key] == true
			local left = running[entry.Key]
			local once = entry.Kind == "Event" and LiveEvents.ById[entry.Id] == nil
			copy.Visible = allowed(entry)
			mark(copy, on)
			copy:SetAttribute("Running", left ~= nil)
			setText(copy, "StateLabel", if left == nil then (if once then "ONE SHOT" else "OFF")
				elseif left > 0 then `RUNNING {LiveEvents.FormatTimer(left)}` else "RUNNING")
			setText(copy, "ActionLabel", if on then "SELECTED" else "SELECT")
		end
	end

	local shown: { Entry } = {}
	for _, entry in entries do
		table.insert(shown, { Id = entry.Key, Label = entry.Label })
	end
	fill(list, shown, function(): boolean
		return false
	end, function(key: string)
		state.selected[key] = not state.selected[key]
		paint()
	end)
	for index, copy in list.copies do
		local icon = Find.path(copy, "RowIcon")
		if icon and icon:IsA("ImageLabel") then
			-- L'image du modèle est celle d'un seul événement : sans icône connue (Config), rien plutôt qu'une fausse.
			icon.Image = entries[index].Icon or ""
		end
	end
	paint()

	-- Puissance : FactorBox tapée, sinon la valeur choisie.
	local factor: number = AdminAbuse.Presets[1]
	local factorBox = ctx.textBox(section, "FactorBox")
	local presets: { Entry } = {}
	for _, preset in AdminAbuse.Presets do
		table.insert(presets, { Id = tostring(preset), Label = AdminAbuse.FactorText(preset) })
	end
	local factors = if state.phone then nil else ctx.listOf(section, "FactorList.Template")
	local function paintFactor()
		local typed = trimmed(factorBox)
		if factors then
			for _, copy in factors.copies do
				mark(copy, typed == "" and tonumber(copy:GetAttribute("EntryId")) == factor)
			end
		end
		setMenuText(Find.path(section, "PowerMenuButton"), `POWER: {AdminAbuse.FactorText(if typed ~= "" then AdminAbuse.ParseFactor(typed) or factor else factor)}`)
	end
	local function setFactor(value: number)
		factor = value
		if factorBox then
			factorBox.Text = ""
		end
		paintFactor()
	end
	fill(factors, presets, function(): boolean
		return false
	end, function(id: string)
		setFactor(tonumber(id) :: number)
	end)
	hook(ctx, section, "PowerMenuButton", function()
		local at = table.find(AdminAbuse.Presets, factor) or 0
		setFactor(AdminAbuse.Presets[at % #AdminAbuse.Presets + 1])
	end)
	if factorBox then
		ctx.connect(factorBox:GetPropertyChangedSignal("Text"):Connect(paintFactor))
	end
	paintFactor()

	hook(ctx, section, "SelectAllButton", function()
		for _, entry in entries do
			state.selected[entry.Key] = allowed(entry)
		end
		paint()
	end)
	hook(ctx, section, "ClearButton", function()
		table.clear(state.selected)
		paint()
	end)

	local function eventCommand(): string
		return if not here() and PanelV5.FlagOn("AdminEventsAllServers") then "StartEventAll" else "StartEvent"
	end
	hook(ctx, section, "LaunchEventButton", function()
		local picked = chosen()
		if #picked == 0 then
			ctx.setStatus("Pick one or more events first.")
			return
		end
		if waiting then
			ctx.setStatus("Still launching the last selection. STOP cancels it.")
			return
		end
		local typedFactor, minutesText = trimmed(factorBox), trimmed(ctx.textBox(section, "MinutesBox"))
		local power = if typedFactor ~= "" then AdminAbuse.ParseFactor(typedFactor) else factor
		local minutes = AdminAbuse.ParseMinutes(if minutesText ~= "" then minutesText else AdminAbuse.DefaultMinutes)
		local abuse = if here() then "AdminAbuseHere" else "AdminAbuse"
		local orders: { Order } = {}
		local names: { string } = {}
		for _, entry in picked do
			table.insert(names, entry.Label)
			if entry.Kind == "Event" then
				table.insert(orders, { command = eventCommand(), text = entry.Id })
				continue
			end
			if entry.Kind == "Boost" and not AdminAbuse.FactorOk(power) then
				ctx.setStatus(string.format(AdminAbuse.Messages.BadFactor, AdminAbuse.FactorText(AdminAbuse.MinFactor), AdminAbuse.FactorText(AdminAbuse.MaxFactor)))
				return
			end
			if minutes == nil or minutes < AdminAbuse.MinMinutes or minutes > AdminAbuse.MaxMinutes then
				ctx.setStatus(string.format(AdminAbuse.Messages.BadMinutes, AdminAbuse.MinutesText(AdminAbuse.MinMinutes), AdminAbuse.MinutesText(AdminAbuse.MaxMinutes)))
				return
			end
			if entry.Kind == "Boost" then
				table.insert(orders, { command = abuse, value = power, text = entry.Id, text2 = if minutesText ~= "" then minutesText else tostring(AdminAbuse.DefaultMinutes) })
			else
				table.insert(orders, { command = abuse, text = AdminAbuse.ThemePrefix .. entry.Id, text2 = if minutesText ~= "" then minutesText else nil })
			end
		end
		if here() then
			sendAll(ctx, orders)
			return
		end
		PanelV16.Confirm(ctx, "ALL SERVERS", `Launch on ALL servers: {table.concat(names, ", ")}?`, function()
			sendAll(ctx, orders)
		end)
	end)
	hook(ctx, section, "StopEventButton", function()
		local running = runningNow()
		local orders: { Order } = {}
		local stopped: { [string]: boolean } = {}
		local function stopBoost(id: string)
			if running[`Boost:{id}`] ~= nil and not stopped[id] then
				stopped[id] = true
				table.insert(orders, { command = "AdminAbuse", text = AdminAbuse.StopOneId, text2 = id })
			end
		end
		for _, entry in chosen() do
			if running[entry.Key] == nil then
				continue
			elseif entry.Kind == "Boost" then
				stopBoost(entry.Id)
			elseif entry.Kind == "Theme" then
				table.insert(orders, { command = "AdminAbuse", text = AdminAbuse.StopOneId, text2 = AdminAbuse.ThemeStopId })
				if PanelV5.FlagOn("AdminFixes1612") then
					for _, boost in AdminAbuse.ThemeById[entry.Id].Boosts do -- comme STOP de « Live now » : ses boosts aussi
						stopBoost(boost.Boost)
					end
				end
			elseif LiveEvents.ById[entry.Id] ~= nil then
				table.insert(orders, { command = eventCommand(), text = Admin.StopLiveEvent })
			else
				table.insert(orders, { command = "StartEvent", text = Admin.StopEvents[entry.Id] })
			end
		end
		if #orders == 0 then
			ctx.setStatus(if waiting then "Launch cancelled." else "Nothing selected is running.")
			PanelV16.StopPending()
			return
		end
		sendAll(ctx, orders)
	end)

	task.spawn(function()
		while ctx.alive() do
			if ctx.isOpen() then
				paint()
			end
			task.wait(1)
		end
	end)
end

------------------------------------------------------------------------------
-- Joueurs
------------------------------------------------------------------------------

function PanelV16.PlayerEntries(ctx: any): { Entry }
	local query = string.lower(trimmed(Find.path(ctx.gui, "PlayerSearchBox")))
	local entries: { Entry } = {}
	local function add(player: Player, label: string)
		if query == "" or string.find(string.lower(`{player.DisplayName}\n{player.Name}`), query, 1, true) ~= nil then
			table.insert(entries, { Id = tostring(player.UserId), Label = label })
		end
	end
	add(localPlayer, `{localPlayer.DisplayName} (you)`)
	for _, player in Players:GetPlayers() do
		if player ~= localPlayer then
			add(player, player.DisplayName)
		end
	end
	return entries
end

local heads: { [number]: string } = {}

function PanelV16.PaintPlayers(copies: { GuiButton })
	for _, copy in copies do
		local userId = tonumber(copy:GetAttribute("EntryId")) or 0
		for _, player in Players:GetPlayers() do
			if player.UserId == userId then
				setText(copy, "UserLabel", `@{player.Name}`)
			end
		end
		local avatar = Find.path(copy, "Avatar")
		if avatar and avatar:IsA("ImageLabel") then
			local image = avatar
			image.Image = heads[userId] or ""
			if heads[userId] == nil then
				task.spawn(function()
					local ok, head = pcall(function(): any
						return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
					end)
					if ok and type(head) == "string" then
						heads[userId] = head
						image.Image = head
					end
				end)
			end
		end
	end
end

return PanelV16
