--!strict
-- PanelV5 (L-856 et L-843 point 5, Clément ; accord de Cantin 14/12 ; maquette UI-019 v5 ; client) : le panneau admin v5, branché
-- par AdminController quand Features.AdminPanelV5 (partout) ou AdminPanelV5Dev (jeu DEV, TEST, LAB) est allumé. Le client n'envoie
-- que des Id et des nombres (remote AdminCommand) : AdminService et ses services décident et revalident tout.
--
--   - Portée (ScopeThisButton / ScopeAllButton d'une section) : THIS SERVER par défaut (V0, maquette v6 passe 2) ; le bouton
--     choisi a son attribut Selected = true et son enfant Selected (ou TabSelected) visible. Absents : un repli gris.
--     L-892 point 2 (Features.AdminScopeRows / …Dev) : absents d'une section qui a la ligne vide ScopeRow (ABUSE, THEMES de la
--     maquette) : copies des boutons de portée d'une autre section (ANNOUNCE) posées dans ScopeRow, sinon le repli gris dedans.
--   - ABUSE en lignes : chaque copie de AdminAbuseSection.BoostList.Template a RowFactorBox (×) et RowMinutesBox (durée) ; une
--     ligne remplie (× tapé) est allumée ; LaunchAllButton envoie une commande par ligne allumée (AdminAbuse pour ALL SERVERS,
--     AdminAbuseHere pour THIS SERVER), à Admin.PanelV5.LaunchGap s d'écart. Cases absentes du Template : ajoutées en gris.
--   - THEMES : section ThemesSection (ThemeList, portée) et son onglet ; absente : un repli gris et un onglet copié. Un appui
--     sur un thème le lance pour sa durée par défaut, avec la portée choisie.
--   - STATS : niveaux de base en − / + (BaseSection.<Ligne>Row : <Ligne>MinusButton, <Ligne>PlusButton, <Ligne>LevelLabel ;
--     absents : − et + gris ajoutés, le niveau écrit dans <Ligne>Box). Niveau lu sur la cible (attributs TreadmillLevel et
--     DisplaySlotsLevel posés par ShopService), commande SetTreadmill (0 à MaxLevel), SetShopLevel ou SetRayons (1 à 5).
--   - EVENTS : état de chaque carte (StateLabel : RUNNING 9:40, OFF, ONE SHOT ; ActionLabel : STOP, ON, GO ; absents : dans
--     EntryName) ; un appui sur l'événement live en cours l'arrête (StartEvent StopLive). Plusieurs à la fois : le camion et
--     le fourgon partent pendant un événement live ; deux événements live ensemble restent refusés par EventService.
--   - RESET : DangerSection.ResetList (une ligne par poste de Admin.PanelV5.ResetStats, ResetItemButton) et ResetConfirm
--     (ConfirmText, ConfirmBox, ConfirmButton, CancelButton) : la commande part seulement si RESET est tapé. Absents : repli gris.
--   - Lot D du 16/12 (Features.AdminFixes1612 / …Dev ; coupé : comme avant) : les lignes lancées par LAUNCH reviennent vides ;
--     camion, fourgon et Fortune Vault en jeu ont « RUNNING » et STOP sur leur carte (StartEvent StopTruck, StopVan, StopFortune
--     de Config/Admin.StopEvents, sur ce serveur).
--
-- API (AdminController) :
--   PanelV5.WorldRunning() -> { [Id]: boolean }             Lot D : Truck, Van, Fortune en jeu (tags et attributs du Workspace)
--   PanelV5.StopIdFor(id) -> string?                        Lot D : Id d'arrêt de cet événement en jeu (allumé), sinon nil
--   PanelV5.On() -> boolean
--   PanelV5.Scope(ctx, section, key) -> () -> boolean      vrai = THIS SERVER
--   PanelV5.BindAbuse(ctx, section, boosts)                 boosts : List d'AdminController (template, copies)
--   PanelV5.Launch(ctx, boosts, here)
--   PanelV5.BindThemes(ctx)
--   PanelV5.BindBase(ctx)
--   PanelV5.BindEvents(ctx, events, labels)                 labels : { [Id] = texte d'AdminLists }
--   PanelV5.EventClick(ctx, id, all?)                       L-901 point 3 : all = StartEventAll (tous les serveurs)
--   PanelV5.FlagOn(name) -> boolean                         Features.<name> ou <name>Dev dans le jeu DEV
--   PanelV5.EventsScope(ctx) -> (() -> boolean)?            L-901 point 3 : portée d'EventsSection (AdminEventsAllServers)
--   PanelV5.BindReset(ctx)
-- ctx : gui, send(commandId, value?, text?, text2?), setStatus, reportOnce, copyOr, setButtonText, buildTab, showPage, listOf,
-- fill(list, entries, isChosen, onClick), onActivated(path, handler), connect(connection), textBox, labelIn, chosen(), alive(),
-- isOpen(), prodRules().

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))

local function optionalConfig(name: string): any
	local ok, value = pcall(function(): any
		local module = Shared:WaitForChild("Config"):FindFirstChild(name)
		return if module then (require :: any)(module) else nil
	end)
	return if ok and type(value) == "table" then value else nil
end

local Admin: any = optionalConfig("Admin")
local AdminAbuse: any = optionalConfig("AdminAbuse")
local LiveEvents: any = optionalConfig("LiveEvents")
local Upgrades: any = optionalConfig("Upgrades")
local Balance: any = optionalConfig("Balance")

local PanelV5 = {}

local ROW_HEIGHT = 44 -- px : hauteur minimale d'un bouton sur téléphone
local SLOTS_PER_RAYON = 4 -- comme AdminService et RayonService
local localPlayer = Players.LocalPlayer

function PanelV5.On(): boolean
	local ok, on = pcall(function(): boolean
		local flags = optionalConfig("Features")
		if flags == nil then
			return false
		end
		if flags.AdminPanelV5 == true then
			return true
		end
		if flags.AdminPanelV5Dev ~= true then
			return false
		end
		local ids = optionalConfig("ProductIds")
		return ids ~= nil and ids.IsDev == true
	end)
	return ok and on == true and Admin ~= nil and type(Admin.PanelV5) == "table"
end

-- L-892 point 2 : Features.AdminScopeRows (partout) ou AdminScopeRowsDev (jeu DEV, TEST, LAB), lu à chaque appel.
local function scopeRowsOn(): boolean
	local ok, on = pcall(function(): boolean
		local flags = optionalConfig("Features")
		if flags == nil then
			return false
		end
		if flags.AdminScopeRows == true then
			return true
		end
		local ids = optionalConfig("ProductIds")
		return flags.AdminScopeRowsDev == true and ids ~= nil and ids.IsDev == true
	end)
	return ok and on == true
end

local function trimmed(box: TextBox?): string
	return if box then (string.gsub(box.Text, "^%s*(.-)%s*$", "%1")) else ""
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

------------------------------------------------------------------------------
-- Portée : THIS SERVER ou ALL SERVERS
------------------------------------------------------------------------------

local scopes: { [string]: boolean } = {} -- clé de section → THIS SERVER (vrai) ; gardé entre deux ouvertures

function PanelV5.Scope(ctx: any, section: Instance, key: string): () -> boolean
	if scopes[key] == nil then
		scopes[key] = true -- V0 : THIS SERVER par défaut
	end
	local thisButton = Find.path(section, "ScopeThisButton")
	local allButton = Find.path(section, "ScopeAllButton")
	local emptyRow = if (thisButton == nil or allButton == nil) and scopeRowsOn() then Find.path(section, "ScopeRow") else nil
	if emptyRow ~= nil then
		-- L-892 point 2 (Clément 13/12) : la ligne vide ScopeRow de la maquette reçoit une copie des boutons de portée posés
		-- ailleurs (onglet ANNOUNCE) ; sans modèle, un repli gris dans cette même ligne.
		local function make(name: string, text: string, x: number): Instance
			for _, model in Find.all(ctx.gui, name) do
				if not model:IsDescendantOf(section) and model:IsA("GuiButton") then
					local copy = model:Clone()
					copy.Parent = emptyRow
					return copy
				end
			end
			local made = ctx.copyOr(ctx.gui, "GiveButton", "GuiButton", "TextButton", name)
			made.Position = UDim2.fromScale(x, 0)
			made.Size = UDim2.new(0.49, 0, 1, 0)
			ctx.setButtonText(made, text)
			made.Parent = emptyRow
			return made
		end
		thisButton = thisButton or make("ScopeThisButton", "THIS SERVER", 0)
		allButton = allButton or make("ScopeAllButton", "ALL SERVERS", 0.51)
	elseif (thisButton == nil or allButton == nil) and ctx.f2r ~= true then -- L-910 : écran F2R, rien n'y est construit
		local row = Instance.new("Frame")
		row.Name = "ScopeRow"
		row.BackgroundTransparency = 1
		row.Size = UDim2.new(1, 0, 0, ROW_HEIGHT)
		row.LayoutOrder = 990
		local function make(name: string, text: string, x: number): GuiObject
			local made = ctx.copyOr(ctx.gui, "GiveButton", "GuiButton", "TextButton", name)
			made.Position = UDim2.fromScale(x, 0)
			made.Size = UDim2.new(0.49, 0, 1, 0)
			ctx.setButtonText(made, text)
			made.Parent = row
			return made
		end
		thisButton = thisButton or make("ScopeThisButton", "THIS SERVER", 0)
		allButton = allButton or make("ScopeAllButton", "ALL SERVERS", 0.51)
		row.Parent = section
	end
	local function paint()
		if thisButton ~= nil and allButton ~= nil then
			mark(thisButton :: Instance, scopes[key] == true)
			mark(allButton :: Instance, scopes[key] ~= true)
		end
	end
	local function hook(button: Instance?, here: boolean)
		if button ~= nil and button:IsA("GuiButton") then
			ctx.connect(ctx.activated(button):Connect(function()
				scopes[key] = here
				paint()
				ctx.setStatus(if here then "Scope: THIS SERVER" else "Scope: ALL SERVERS")
			end))
		end
	end
	hook(thisButton, true)
	hook(allButton, false)
	paint()
	return function(): boolean
		return scopes[key] == true
	end
end

------------------------------------------------------------------------------
-- ABUSE en lignes
------------------------------------------------------------------------------

-- Ajoute RowFactorBox et RowMinutesBox en gris au Template s'il ne les a pas (avant que la liste soit remplie).
function PanelV5.PrepareRows(ctx: any, template: Instance)
	if ctx.f2r == true then
		return -- L-910 : écran F2R, rien n'y est construit
	end
	for _, info in { { name = "RowFactorBox", hint = "x?", x = 0.5 }, { name = "RowMinutesBox", hint = "min", x = 0.75 } } do
		if template:FindFirstChild(info.name, true) == nil then
			local box = ctx.copyOr(ctx.gui, "CashBox", "TextBox", "TextBox", info.name)
			box.Text = ""
			box.PlaceholderText = info.hint
			box.ClearTextOnFocus = false
			box.AnchorPoint = Vector2.new(0, 0.5)
			box.Position = UDim2.fromScale(info.x, 0.5)
			box.Size = UDim2.fromScale(0.23, 0.9)
			box.ZIndex = 5
			box.Parent = template
		end
	end
end

-- Les anciens réglages communs (FactorList, FactorBox, MinutesBox) ne servent plus : cachés.
function PanelV5.BindAbuse(ctx: any, section: Instance)
	for _, name in { "FactorTitle", "FactorBox", "MinutesBox", "ThemeTitle" } do
		local found = Find.path(section, name)
		if found and found:IsA("GuiObject") then
			found.Visible = false
		end
	end
	for _, path in { "FactorList.Template", "ThemeList.Template" } do
		if ctx.f2r == true and path == "ThemeList.Template" then
			continue -- L-910 : les thèmes de la maquette F2R sont dans la section ABUSE (BindThemes)
		end
		local found = Find.path(section, path)
		local holder = if found then found.Parent else nil
		if holder and holder:IsA("GuiObject") then
			holder.Visible = false
		end
	end
end

-- Une commande par ligne remplie ; rien ne part si une ligne remplie est fausse.
function PanelV5.Launch(ctx: any, boosts: any, here: boolean)
	if boosts == nil or AdminAbuse == nil then
		return
	end
	local orders: { { id: string, factor: number, minutes: string } } = {}
	for _, copy in boosts.copies do
		local id = copy:GetAttribute("EntryId")
		local factorBox = Find.path(copy, "RowFactorBox")
		local minutesBox = Find.path(copy, "RowMinutesBox")
		local factorText = if factorBox and factorBox:IsA("TextBox") then trimmed(factorBox) else ""
		if type(id) == "string" and factorText ~= "" then
			local factor = AdminAbuse.ParseFactor(factorText)
			if factor == nil or not AdminAbuse.FactorOk(factor) then
				ctx.setStatus(`{id}: ` .. string.format(AdminAbuse.Messages.BadFactor, AdminAbuse.FactorText(AdminAbuse.MinFactor), AdminAbuse.FactorText(AdminAbuse.MaxFactor)))
				return
			end
			local minutesText = if minutesBox and minutesBox:IsA("TextBox") then trimmed(minutesBox) else ""
			if minutesText == "" then
				minutesText = tostring(AdminAbuse.DefaultMinutes)
			end
			local minutes = AdminAbuse.ParseMinutes(minutesText)
			if minutes == nil or minutes < AdminAbuse.MinMinutes or minutes > AdminAbuse.MaxMinutes then
				ctx.setStatus(`{id}: ` .. string.format(AdminAbuse.Messages.BadMinutes, AdminAbuse.MinutesText(AdminAbuse.MinMinutes), AdminAbuse.MinutesText(AdminAbuse.MaxMinutes)))
				return
			end
			table.insert(orders, { id = id, factor = factor, minutes = minutesText })
		end
	end
	if #orders == 0 then
		ctx.setStatus("Fill a line first (type a multiplier).")
		return
	end
	local command = if here then "AdminAbuseHere" else "AdminAbuse"
	if PanelV5.FlagOn("AdminFixes1612") then
		-- Lot D (L-929 point 1, Clément) : les lignes lancées reviennent vides (éteintes), sinon le LAUNCH suivant les relance.
		local launched: { [string]: boolean } = {}
		for _, order in orders do
			launched[order.id] = true
		end
		for _, copy in boosts.copies do
			local id = copy:GetAttribute("EntryId")
			if type(id) == "string" and launched[id] then
				for _, name in { "RowFactorBox", "RowMinutesBox" } do
					local box = Find.path(copy, name)
					if box and box:IsA("TextBox") then
						box.Text = ""
					end
				end
			end
		end
	end
	task.spawn(function()
		for index, order in orders do
			if index > 1 then
				task.wait(Admin.PanelV5.LaunchGap)
			end
			ctx.send(command, order.factor, order.id, order.minutes)
		end
	end)
end

------------------------------------------------------------------------------
-- THEMES (onglet à part)
------------------------------------------------------------------------------

local THEMES_SECTION = "ThemesSection"

local function buildThemes(ctx: any): Instance?
	local gui: ScreenGui = ctx.gui
	local body = Find.path(gui, "Body")
	if body == nil then
		ctx.reportOnce("themes", `[Admin] UI_Admin.Body introuvable : {THEMES_SECTION} pas construite`)
		return nil
	end
	local section = Instance.new("Frame")
	section.Name = THEMES_SECTION
	section.BackgroundTransparency = 1
	section.Size = UDim2.new(1, 0, 0, 0)
	section.AutomaticSize = Enum.AutomaticSize.Y
	section.LayoutOrder = 1003
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = section
	local title = Instance.new("TextLabel")
	title.Name = "ThemesTitle"
	title.BackgroundTransparency = 1
	title.Size = UDim2.new(1, 0, 0, 28)
	title.TextScaled = true
	title.Text = "THEMES · boosts + sky + falling icons"
	title.LayoutOrder = 1
	title.Parent = section
	local frame = Instance.new("Frame")
	frame.Name = "ThemeList"
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.new(1, 0, 0, 0)
	frame.AutomaticSize = Enum.AutomaticSize.Y
	frame.LayoutOrder = 2
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(0.48, 0, 0, ROW_HEIGHT)
	grid.CellPadding = UDim2.new(0.02, 0, 0, 6)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = frame
	local template = ctx.copyOr(gui, "EventList.Template", "GuiButton", "TextButton", "Template")
	if template:IsA("TextButton") and template:FindFirstChild("EntryName", true) == nil then
		local label = Instance.new("TextLabel")
		label.Name = "EntryName"
		label.BackgroundTransparency = 1
		label.Size = UDim2.fromScale(1, 1)
		label.TextScaled = true
		label.Parent = template
		template.Text = ""
	end
	template.Visible = false
	template.Parent = frame
	frame.Parent = section
	section.Parent = body
	return section
end

-- Copies d'un Template bouton (fill d'AdminController) ou cadre (ThemeList ou ResetList de Clément : le bouton `buttonName` de
-- chaque copie, sinon son premier bouton) ; onClick(id).
local function fillRows(ctx: any, template: Instance, entries: { { Id: string, Label: string } }, buttonName: string, onClick: (string) -> ()): { GuiObject }
	local copies: { GuiObject } = {}
	if not template:IsA("GuiObject") then
		return copies
	end
	(template :: GuiObject).Visible = false
	for index, entry in entries do
		local copy = (template :: GuiObject):Clone()
		copy.Name = `Entry_{index}`
		copy.LayoutOrder = index
		copy.Visible = true
		copy:SetAttribute("EntryId", entry.Id)
		local label = Find.path(copy, "EntryName")
		if label and (label:IsA("TextLabel") or label:IsA("TextButton")) then
			(label :: any).Text = entry.Label
		end
		copy.Parent = template.Parent
		local button: Instance? = Find.path(copy, buttonName)
		if button == nil and copy:IsA("GuiButton") then
			button = copy
		end
		if button == nil then
			button = copy:FindFirstChildWhichIsA("GuiButton", true)
		end
		if button and button:IsA("GuiButton") then
			ctx.connect(ctx.activated(button):Connect(function()
				onClick(entry.Id)
			end))
		end
		table.insert(copies, copy)
	end
	return copies
end

function PanelV5.BindThemes(ctx: any)
	if AdminAbuse == nil or type(AdminAbuse.Themes) ~= "table" or #AdminAbuse.Themes == 0 then
		return
	end
	local gui: ScreenGui = ctx.gui
	local section = Find.path(gui, THEMES_SECTION)
	local key = THEMES_SECTION
	if section == nil and ctx.f2r == true then
		-- L-910 : maquette F2R, les thèmes sont dans la section ABUSE, avec sa portée ; rien n'est construit.
		section = Find.path(gui, "AdminAbuseSection")
		key = "AdminAbuseSection"
		if section == nil or Find.path(section, "ThemeList.Template") == nil then
			return
		end
	end
	if section == nil then
		local ok, built = pcall(buildThemes, ctx)
		section = if ok then built else nil
		if not ok then
			ctx.reportOnce("themes-build", `[Admin] repli de {THEMES_SECTION} raté : {built}`)
		end
	end
	if section == nil then
		return
	end
	local root = section :: Instance
	pcall(ctx.buildTab, gui, THEMES_SECTION, "ThemesTab", "THEMES")
	local here = PanelV5.Scope(ctx, root, key)
	local template = Find.path(root, "ThemeList.Template")
	if template == nil then
		ctx.reportOnce("themes-list", `[Admin] {THEMES_SECTION}.ThemeList.Template introuvable : thèmes pas branchés`)
	else
		local entries: { { Id: string, Label: string } } = {}
		local f2rTexts: { [string]: { name: string, parts: string } } = {} -- L-910 : EntryName et ThemeLabel de la maquette F2R
		for _, def in AdminAbuse.Themes do
			local parts: { string } = {}
			for _, entry in def.Boosts do
				local boost = AdminAbuse.ById[entry.Boost]
				if boost then
					table.insert(parts, string.format(boost.Short, AdminAbuse.FactorText(entry.Factor)))
				end
			end
			table.insert(entries, { Id = def.Id, Label = `{def.DisplayName} ({table.concat(parts, " + ")}) · {AdminAbuse.MinutesText(def.DefaultMinutes)}` })
			f2rTexts[def.Id] = { name = def.DisplayName, parts = table.concat(parts, " + ") }
		end
		local rows: { GuiObject } = {}
		rows = fillRows(ctx, template, entries, "LaunchButton", function(id: string)
			-- L-910 : maquette F2R, durée tapée dans la ligne du thème (RowMinutesBox ; vide : celle du thème).
			local typed = ""
			if ctx.f2r == true then
				for _, row in rows do
					local box = Find.path(row, "RowMinutesBox")
					if row:GetAttribute("EntryId") == id and box and box:IsA("TextBox") then
						typed = trimmed(box)
					end
				end
			end
			if typed ~= "" then
				local minutes = AdminAbuse.ParseMinutes(typed)
				if minutes == nil or minutes < AdminAbuse.MinMinutes or minutes > AdminAbuse.MaxMinutes then
					ctx.setStatus(string.format(AdminAbuse.Messages.BadMinutes, AdminAbuse.MinutesText(AdminAbuse.MinMinutes), AdminAbuse.MinutesText(AdminAbuse.MaxMinutes)))
					return
				end
				ctx.send(if here() then "AdminAbuseHere" else "AdminAbuse", nil, AdminAbuse.ThemePrefix .. id, typed)
				return
			end
			ctx.send(if here() then "AdminAbuseHere" else "AdminAbuse", nil, AdminAbuse.ThemePrefix .. id)
		end)
		if ctx.f2r == true then
			-- L-910 : nom du thème dans EntryName, ses boosts dans ThemeLabel (maquette F2R).
			for _, row in rows do
				local id = row:GetAttribute("EntryId")
				local texts = if type(id) == "string" then f2rTexts[id] else nil
				local name = Find.path(row, "EntryName")
				local label = Find.path(row, "ThemeLabel")
				if texts and name and name:IsA("TextLabel") then
					name.Text = texts.name
				end
				if texts and label and label:IsA("TextLabel") then
					label.Text = texts.parts
				end
			end
		end
	end
	local function show()
		ctx.showPage(gui, THEMES_SECTION, localPlayer:GetAttribute(AdminAbuse.ThemesOnAttribute) == true)
	end
	show()
	ctx.connect(localPlayer:GetAttributeChangedSignal(AdminAbuse.ThemesOnAttribute):Connect(show))
end

------------------------------------------------------------------------------
-- STATS : niveaux de base en − / +
------------------------------------------------------------------------------

local function maxRayons(): number
	local start = if Balance and Balance.Display then Balance.Display.StartSlots else 4
	local max = if Upgrades and Upgrades.ById.DisplaySlots then Upgrades.ById.DisplaySlots.MaxLevel else 16
	return math.ceil((start + max) / SLOTS_PER_RAYON)
end

-- Niveau actuel d'une ligne pour `who` (attributs de ShopService) et ses bornes ; nil si illisible.
function PanelV5.Level(row: string, who: Player): (number?, number, number)
	if row == "Treadmill" then
		local max = if Upgrades and Upgrades.ById.Treadmill then Upgrades.ById.Treadmill.MaxLevel else 19
		local level = who:GetAttribute("TreadmillLevel")
		return (if type(level) == "number" then level else nil), 0, max
	end
	local bought = who:GetAttribute("DisplaySlotsLevel")
	local top = maxRayons()
	if type(bought) ~= "number" then
		return nil, 1, top
	end
	local start = if Balance and Balance.Display then Balance.Display.StartSlots else 4
	local slots = start + bought
	local level = if row == "ShopLevel" then math.ceil(slots / SLOTS_PER_RAYON) else math.floor(slots / SLOTS_PER_RAYON)
	return math.clamp(level, 1, top), 1, top
end

function PanelV5.BindBase(ctx: any)
	local gui: ScreenGui = ctx.gui
	local base = Find.path(gui, "BaseSection")
	if base == nil then
		return
	end
	local rows: { { row: string, show: (number?) -> () } } = {}
	for _, row in { "Treadmill", "ShopLevel", "Rayons" } do
		local line = Find.path(base, `{row}Row`)
		if line == nil then
			ctx.reportOnce(`base:{row}`, `[Admin] BaseSection.{row}Row introuvable : − / + pas branchés`)
			continue
		end
		local holder = line :: Instance
		local function button(name: string, text: string): Instance?
			local found = Find.path(holder, name)
			if found or ctx.f2r == true then -- L-910 : écran F2R, rien n'y est construit
				return found
			end
			local made = ctx.copyOr(gui, `Set{row}Button`, "GuiButton", "TextButton", name)
			made.Size = UDim2.new(0, ROW_HEIGHT, 0, ROW_HEIGHT)
			ctx.setButtonText(made, text)
			made.Parent = holder
			return made
		end
		local minus = button(`{row}MinusButton`, "-")
		local plus = button(`{row}PlusButton`, "+")
		local label = Find.path(holder, `{row}LevelLabel`)
		local box = Find.path(holder, `{row}Box`)
		local function show(level: number?)
			local text = if level ~= nil then tostring(level) else "?"
			if label and label:IsA("TextLabel") then
				-- L-1055 : écran v16, le texte de Clément avec le vrai niveau
				local sample: string? = if ctx.v16 ~= nil then ctx.v16.levels[label.Name] else nil
				label.Text = if sample ~= nil then (string.gsub(sample, "%d+", text, 1)) else `LV {text}`
			elseif box and box:IsA("TextBox") and not box:IsFocused() then
				box.Text = text
			end
		end
		local function step(delta: number)
			local level, min, max = PanelV5.Level(row, ctx.chosen())
			if level == nil then
				ctx.setStatus("Level not known yet.")
				return
			end
			local wanted = level + delta
			if wanted < min or wanted > max then
				ctx.setStatus(`Level must be {min} to {max}.`)
				return
			end
			ctx.send(`Set{row}`, wanted)
		end
		local function hook(found: Instance?, delta: number)
			if found and found:IsA("GuiButton") then
				ctx.connect(ctx.activated(found):Connect(function()
					step(delta)
				end))
			end
		end
		hook(minus, -1)
		hook(plus, 1)
		table.insert(rows, { row = row, show = show })
	end
	task.spawn(function()
		while ctx.alive() do
			if ctx.isOpen() then
				local who = ctx.chosen()
				for _, entry in rows do
					entry.show((PanelV5.Level(entry.row, who)))
				end
			end
			task.wait(0.5)
		end
	end)
end

------------------------------------------------------------------------------
-- EVENTS : état de chaque carte
------------------------------------------------------------------------------

local function runningLive(): (string?, number)
	if LiveEvents == nil then
		return nil, 0
	end
	local id = Workspace:GetAttribute(LiveEvents.IdAttribute)
	local endsAt = Workspace:GetAttribute(LiveEvents.EndsAtAttribute)
	if type(id) ~= "string" then
		return nil, 0
	end
	return id, if type(endsAt) == "number" then math.max(0, endsAt - Workspace:GetServerTimeNow()) else 0
end

-- Lot D du 16/12 (L-935 point 13, Features.AdminFixes1612) : événements du monde en jeu sur ce serveur, lus côté client (tags et
-- attributs posés par leurs services) : camion (tag EventTruck), fourgon en route (attribut ArmoredVanState = « Road »), vitrine de
-- la Fortune Tower (tag FortuneVault). Clé = Id de l'événement (Config/Admin.Events) ; seuls ceux de Admin.StopEvents.
local VAN_ROAD = "Road"
function PanelV5.WorldRunning(): { [string]: boolean }
	local running: { [string]: boolean } = {}
	pcall(function()
		local tags = game:GetService("CollectionService")
		local function inPlay(tag: string): boolean
			for _, found in tags:GetTagged(tag) do
				if found:IsDescendantOf(Workspace) then
					return true
				end
			end
			return false
		end
		local van = optionalConfig("ArmoredVan")
		local vanAttribute = if van and type(van.StateAttribute) == "string" then van.StateAttribute else "ArmoredVanState"
		running.Truck = inPlay("EventTruck")
		running.Van = Workspace:GetAttribute(vanAttribute) == VAN_ROAD
		running.Fortune = inPlay("FortuneVault")
	end)
	return running
end

-- Lot D : Id de StartEvent qui arrête l'événement du monde `id` s'il est en jeu (allumé seulement), sinon nil.
function PanelV5.StopIdFor(id: string): string?
	if not PanelV5.FlagOn("AdminFixes1612") or Admin == nil or type(Admin.StopEvents) ~= "table" then
		return nil
	end
	local stopId = Admin.StopEvents[id]
	if stopId == nil or PanelV5.WorldRunning()[id] ~= true then
		return nil
	end
	return stopId
end

-- L-901 point 3 : all = ALL SERVERS (commande StartEventAll, Features.AdminEventsAllServers) ; sinon ce serveur, comme avant.
function PanelV5.EventClick(ctx: any, id: string, all: boolean?)
	local stopId = PanelV5.StopIdFor(id)
	if stopId ~= nil then
		ctx.send("StartEvent", nil, stopId) -- Lot D : STOP sur ce serveur (V0), même avec ALL SERVERS choisi
		return
	end
	local running = runningLive()
	if all == true then
		ctx.send("StartEventAll", nil, if running ~= nil and running == id then Admin.StopLiveEvent else id)
		return
	end
	if running ~= nil and running == id then
		ctx.send("StartEvent", nil, Admin.StopLiveEvent)
		return
	end
	ctx.send("StartEvent", nil, id)
end

-- Un interrupteur X (partout) ou XDev (jeu DEV, TEST, LAB), lu à chaque appel ; sans les modules : coupé.
function PanelV5.FlagOn(name: string): boolean
	local ok, on = pcall(function(): boolean
		local flags = optionalConfig("Features")
		if flags == nil then
			return false
		end
		if flags[name] == true then
			return true
		end
		local ids = optionalConfig("ProductIds")
		return flags[name .. "Dev"] == true and ids ~= nil and ids.IsDev == true
	end)
	return ok and on == true
end

-- L-901 point 3 (Features.AdminEventsAllServers) : portée THIS SERVER / ALL SERVERS dans EventsSection ; nil coupé ou sans section
-- (les événements partent sur ce serveur, comme avant). Renvoie () -> boolean, vrai = THIS SERVER.
function PanelV5.EventsScope(ctx: any): (() -> boolean)?
	if not PanelV5.FlagOn("AdminEventsAllServers") then
		return nil
	end
	local section = Find.path(ctx.gui, "EventsSection")
	if section == nil and ctx.f2r == true then
		-- L-910 : maquette F2R, les événements sont dans la section ABUSE : sa portée vaut pour eux.
		local abuse = Find.path(ctx.gui, "AdminAbuseSection")
		return if abuse then PanelV5.Scope(ctx, abuse, "AdminAbuseSection") else nil
	end
	if section == nil then
		return nil
	end
	return PanelV5.Scope(ctx, section, "EventsSection")
end

function PanelV5.BindEvents(ctx: any, events: any, labels: { [string]: string })
	if events == nil or LiveEvents == nil then
		return
	end
	local function paint()
		local running, left = runningLive()
		-- Lot D (L-935 point 13) : camion, fourgon et Fortune Vault en jeu ont leur STOP sur leur carte.
		local fixes = Admin ~= nil and type(Admin.StopEvents) == "table" and PanelV5.FlagOn("AdminFixes1612")
		local world: { [string]: boolean } = if fixes then PanelV5.WorldRunning() else {}
		for _, copy in events.copies do
			local id = copy:GetAttribute("EntryId")
			if type(id) ~= "string" then
				continue
			end
			if id == Admin.StopLiveEvent then
				copy.Visible = false -- un STOP par carte (v5)
				continue
			end
			local state, action
			if LiveEvents.ById[id] ~= nil then
				if running == id then
					state, action = `RUNNING {LiveEvents.FormatTimer(left)}`, "STOP"
				else
					state, action = "OFF", "ON"
				end
			elseif world[id] == true and Admin.StopEvents[id] ~= nil then
				state, action = "RUNNING", "STOP"
			else
				state, action = "ONE SHOT", "GO"
			end
			local stateLabel = Find.path(copy, "StateLabel")
			local actionLabel = Find.path(copy, "ActionLabel")
			local name = Find.path(copy, "EntryName")
			if stateLabel and stateLabel:IsA("TextLabel") and actionLabel and actionLabel:IsA("TextLabel") then
				stateLabel.Text = state
				actionLabel.Text = action
			elseif name and (name:IsA("TextLabel") or name:IsA("TextButton")) then
				(name :: any).Text = `{labels[id] or id} · {state} · {action}`
			end
			copy:SetAttribute("Running", running == id or world[id] == true)
		end
	end
	paint()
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
-- RESET par poste, confirmation en tapant RESET
------------------------------------------------------------------------------

local function buildResetList(ctx: any, danger: Instance): Instance
	local frame = Instance.new("Frame")
	frame.Name = "ResetList"
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.new(1, 0, 0, 0)
	frame.AutomaticSize = Enum.AutomaticSize.Y
	frame.LayoutOrder = 0
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = frame
	local template = Instance.new("Frame")
	template.Name = "Template"
	template.BackgroundTransparency = 1
	template.Size = UDim2.new(1, 0, 0, ROW_HEIGHT)
	template.Visible = false
	local label = Instance.new("TextLabel")
	label.Name = "EntryName"
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(0.66, 0, 1, 0)
	label.TextScaled = true
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = template
	local button = ctx.copyOr(ctx.gui, "ResetProfileButton", "GuiButton", "TextButton", "ResetItemButton")
	button.AnchorPoint = Vector2.new(1, 0)
	button.Position = UDim2.fromScale(1, 0)
	button.Size = UDim2.new(0.32, 0, 1, 0)
	ctx.setButtonText(button, "RESET")
	button.Parent = template
	template.Parent = frame
	frame.Parent = danger
	return frame
end

local function buildConfirm(ctx: any): Instance
	local gui: ScreenGui = ctx.gui
	local parent = Find.path(gui, "Root") or gui
	local frame = Instance.new("Frame")
	frame.Name = "ResetConfirm"
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromScale(0.6, 0.6)
	frame.BackgroundColor3 = Color3.fromRGB(34, 34, 42)
	frame.ZIndex = 50
	frame.Visible = false
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio = 2
	ratio.Parent = frame
	local function place(object: GuiObject, y: number, height: number, x: number?, width: number?)
		object.Position = UDim2.fromScale(x or 0.05, y)
		object.Size = UDim2.fromScale(width or 0.9, height)
		object.ZIndex = 51
		object.Parent = frame
	end
	local text = Instance.new("TextLabel")
	text.Name = "ConfirmText"
	text.BackgroundTransparency = 1
	text.TextScaled = true
	text.TextColor3 = Color3.new(1, 1, 1)
	place(text, 0.05, 0.3)
	local box = ctx.copyOr(gui, "CashBox", "TextBox", "TextBox", "ConfirmBox")
	box.Text = ""
	box.PlaceholderText = Admin.ResetConfirm
	box.ClearTextOnFocus = false
	place(box, 0.4, 0.22)
	local cancel = ctx.copyOr(gui, "GiveButton", "GuiButton", "TextButton", "CancelButton")
	ctx.setButtonText(cancel, "CANCEL")
	place(cancel, 0.7, 0.24, 0.05, 0.43)
	local confirm = ctx.copyOr(gui, "ResetProfileButton", "GuiButton", "TextButton", "ConfirmButton")
	ctx.setButtonText(confirm, "CONFIRM")
	place(confirm, 0.7, 0.24, 0.52, 0.43)
	frame.Parent = parent
	return frame
end

function PanelV5.BindReset(ctx: any)
	local gui: ScreenGui = ctx.gui
	local danger = Find.path(gui, "DangerSection")
	if danger == nil then
		ctx.reportOnce("reset-v5", "[Admin] DangerSection introuvable : RESET par poste pas branché")
		return
	end
	local template = Find.path(danger, "ResetList.Template")
	if template == nil then
		local ok, built = pcall(buildResetList, ctx, danger)
		template = if ok then Find.path(built, "Template") else nil
	end
	local confirm = Find.path(gui, "ResetConfirm")
	if confirm == nil then
		local ok, built = pcall(buildConfirm, ctx)
		confirm = if ok then built else nil
	end
	if template == nil or confirm == nil or not confirm:IsA("GuiObject") then
		ctx.reportOnce("reset-v5-build", "[Admin] ResetList ou ResetConfirm pas construits : RESET par poste pas branché")
		return
	end
	local dialog = confirm :: GuiObject
	dialog.Visible = false
	local text = Find.path(dialog, "ConfirmText")
	local box = Find.path(dialog, "ConfirmBox")
	local pending: string? = nil
	local pendingWho: Player? = nil -- relecture du 14/12 : la cible retenue à l'ouverture de la fenêtre
	-- L-918 (maquette F2R v10) : RESET WHOLE PROFILE (ResetProfileButton de DangerSection) ouvre la même confirmation ; sa ligne
	-- n'est plus dans ResetList (ctx.resetProfileTaken : AdminController ne branche plus le double clic d'avant).
	local profileButton = if ctx.f2r == true then Find.path(danger, "ResetProfileButton") else nil
	local labels: { [string]: string } = {}
	local entries: { { Id: string, Label: string } } = {}
	for _, entry in Admin.PanelV5.ResetStats do
		labels[entry.Id] = entry.Label
		if not (profileButton ~= nil and entry.Id == "Profile") then
			table.insert(entries, { Id = entry.Id, Label = entry.Label })
		end
	end
	local function ask(id: string)
		pending = id
		local who = ctx.chosen()
		pendingWho = who
		if text and text:IsA("TextLabel") then
			local escape: ((string) -> string)? = ctx.richEscape
			if ctx.f2r == true and escape ~= nil then
				-- L-918 (v10, RichText) : RESET en rose
				text.Text = `Reset {escape(labels[id])} of {escape(who.Name)}?\nType <font color="#FF6B86">{Admin.ResetConfirm}</font> to confirm.`
			else
				text.Text = `Type {Admin.ResetConfirm} to reset {labels[id]} of @{who.Name}`
			end
			if id == "Profile" and PanelV5.FlagOn("ProdProfileReset") then
				text.Text ..= "\n" .. string.format(Admin.ProdSafety.ResetMessages.RestoreHint, Admin.RestoreConfirm) -- N9
			end
		end
		if box and box:IsA("TextBox") then
			box.Text = ""
		end
		dialog.Visible = true
	end
	fillRows(ctx, template :: Instance, entries, "ResetItemButton", ask)
	if profileButton and profileButton:IsA("GuiButton") then
		ctx.resetProfileTaken = true
		ctx.connect(ctx.activated(profileButton):Connect(function()
			ask("Profile")
		end))
	end
	local function close()
		pending = nil
		pendingWho = nil
		dialog.Visible = false
	end
	local function hook(name: string, handler: () -> ())
		local found = Find.path(dialog, name)
		if found and found:IsA("GuiButton") then
			ctx.connect(ctx.activated(found):Connect(handler))
		end
	end
	hook("CancelButton", close)
	hook("ConfirmButton", function()
		local id = pending
		if id == nil then
			close()
			return
		end
		local typed = if box and box:IsA("TextBox") then trimmed(box) else ""
		-- N9 (Cantin 21/12, Features.ProdProfileReset) : tout le profil : le mot tapé (RESET, ou RESTORE pour la dernière copie) et
		-- le nom de la cible de cette fenêtre partent au serveur, qui les vérifie.
		if id == "Profile" and pendingWho ~= nil and PanelV5.FlagOn("ProdProfileReset") and ctx.chosen() == pendingWho then
			if typed == Admin.ResetConfirm or typed == Admin.RestoreConfirm then
				local name = (pendingWho :: Player).Name
				close()
				ctx.send("ResetProfile", nil, typed, name)
				return
			end
		end
		if typed ~= Admin.ResetConfirm then
			ctx.setStatus(Admin.PanelV5.Messages.ConfirmFirst)
			return
		end
		if ctx.chosen() ~= pendingWho then
			close() -- la cible a changé depuis l'ouverture : rien n'est envoyé
			ctx.setStatus("Target changed: reset cancelled.")
			return
		end
		close()
		if id == "Profile" then
			ctx.send("ResetProfile", nil, Admin.ResetConfirm)
		else
			ctx.send("ResetStat", nil, id, Admin.ResetConfirm)
		end
	end)
end

return PanelV5
