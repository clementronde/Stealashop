--!strict
-- PanelV7 (L-901 point 1, Clément 13/12, 23 h : « fusionner ABUSE, EVENTS et THEMES en un seul onglet » ; client) : l'onglet unique
-- des boosts et des événements, branché par AdminController quand Features.AdminEventsTab (partout) ou AdminEventsTabDev (jeu DEV,
-- TEST, LAB) est allumé, le panneau v5 allumé, ET que l'écran de Clément a la section BoostEventsSection (noms facultatifs de
-- Contract/UI). Sans cette section : rien, les onglets ABUSE, EVENTS et THEMES d'aujourd'hui restent. Aucun repli gris : c'est
-- Clément qui fait l'écran. Le client n'envoie que les commandes d'aujourd'hui (AdminAbuse, AdminAbuseHere, StartEvent,
-- StartEventAll) : AdminService et ses services décident et revalident tout.
--
-- Section BoostEventsSection (onglet de Root.Tabs d'attribut Page = « BoostEventsSection ») :
--   - portée : ScopeThisButton / ScopeAllButton, ou la ligne vide ScopeRow (Admin/PanelV5.Scope ; THIS SERVER par défaut) ; elle
--     vaut pour toutes les lignes de l'onglet ;
--   - BoostRows.Template (cadre caché, une copie par ligne, attribut EntryId) : EntryName, RowFactorBox (×, vide = ×2),
--     RowMinutesBox (durée, vide = durée par défaut), StateLabel (« ×2 · 2:40 LEFT » ou « OFF »), LaunchButton, StopButton.
--     Une ligne par boost de Config/AdminAbuse.Boosts (Luck, Cash, Speed, Weak glass, Trucks) : LAUNCH = AdminAbuse (ALL) ou
--     AdminAbuseHere (THIS) ; son décor part avec lui (BoostThemes, L-871 : Luck → CLOVERFALL, Cash → MONEY RAIN, Speed →
--     SPEED STORM, à ×2 ou plus). Puis une ligne par thème qu'aucun boost ne porte (DISCO, METEOR SHOWER ; Features.AdminBoostDecors) :
--     RowFactorBox cachée, LAUNCH = le thème (« Theme:<Id> », ses boosts et son décor). STOP : ce boost, ou le thème s'il est en cours ;
--   - EventRows.Template (cadre caché) : EntryName, StateLabel (« RUNNING 9:40 », « OFF », « ONE SHOT »), LaunchButton, StopButton
--     (événements live seulement). Une ligne par événement de Shared/AdminLists « Events » (sans StopLive ; en PROD, seulement ceux
--     que le serveur permet) : LAUNCH = StartEvent (THIS) ou StartEventAll (ALL, Features.AdminEventsAllServers ; coupé : ce serveur) ;
--     STOP = StopLive, même portée ;
--   - StopAllBoostsButton : STOP ALL de l'admin abuse (tous les boosts et le thème, tous les serveurs) ; BoostStatus : boosts en cours.
-- Branché : les onglets et sections AdminAbuseSection, EventsSection et ThemesSection sont cachés (Bind renvoie leurs pages).
--
-- API (AdminController) :
--   PanelV7.On() -> boolean
--   PanelV7.Rows() -> { { Id, Kind, Label } }      lignes de BoostRows, pures (bancs) ; Kind = « Boost » ou « Theme »
--   PanelV7.Bind(ctx) -> { string }?                pages remplacées (nil : pas branché)
-- ctx : celui du panneau v5 (Admin/PanelV5), plus allowsEvent(id) -> boolean (règles de la PROD).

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

local function optionalShared(name: string): any
	local ok, value = pcall(function(): any
		local module = Shared:FindFirstChild(name)
		return if module then (require :: any)(module) else nil
	end)
	return if ok and type(value) == "table" then value else nil
end

local Admin: any = optionalConfig("Admin")
local AdminAbuse: any = optionalConfig("AdminAbuse")
local LiveEvents: any = optionalConfig("LiveEvents")

local PanelV7 = {}

local SECTION = "BoostEventsSection"
local REPLACED = { "AdminAbuseSection", "EventsSection", "ThemesSection" }
local localPlayer = Players.LocalPlayer

local function panelV5(): any
	local ok, value = pcall(function(): any
		local module = script.Parent:FindFirstChild("PanelV5")
		return if module then (require :: any)(module) else nil
	end)
	return if ok and type(value) == "table" then value else nil
end

function PanelV7.On(): boolean
	local v5 = panelV5()
	return v5 ~= nil and v5.FlagOn("AdminEventsTab") and AdminAbuse ~= nil and Admin ~= nil and LiveEvents ~= nil
end

local function trimmed(box: Instance?): string
	return if box and box:IsA("TextBox") then (string.gsub(box.Text, "^%s*(.-)%s*$", "%1")) else ""
end

local function setText(object: Instance?, text: string)
	if object and (object:IsA("TextLabel") or object:IsA("TextButton")) then
		(object :: any).Text = text
	end
end

-- Lignes de BoostRows : les boosts, puis les thèmes qu'aucun boost ne porte (BoostThemes).
function PanelV7.Rows(): { { Id: string, Kind: string, Label: string } }
	local rows: { { Id: string, Kind: string, Label: string } } = {}
	if AdminAbuse == nil then
		return rows
	end
	local carried: { [string]: boolean } = {}
	for _, rule in AdminAbuse.BoostThemes or {} do
		carried[rule.Theme] = true
	end
	for _, boost in AdminAbuse.Boosts do
		local rule = (AdminAbuse.BoostThemes or {})[boost.Id]
		local theme = if rule then AdminAbuse.ThemeById[rule.Theme] else nil
		table.insert(rows, { Id = boost.Id, Kind = "Boost", Label = if theme then `{boost.Name} · {theme.DisplayName}` else boost.Name })
	end
	for _, theme in AdminAbuse.Themes do
		if not carried[theme.Id] then
			local parts: { string } = {}
			for _, entry in theme.Boosts do
				local boost = AdminAbuse.ById[entry.Boost]
				if boost then
					table.insert(parts, string.format(boost.Short, AdminAbuse.FactorText(entry.Factor)))
				end
			end
			local more = if #parts > 0 then ` ({table.concat(parts, " + ")})` else ""
			table.insert(rows, { Id = theme.Id, Kind = "Theme", Label = theme.DisplayName .. more })
		end
	end
	return rows
end

-- Copies de `template` (cadre caché), une par entrée (attribut EntryId), dans son parent.
local function copies(template: Instance, entries: { any }): { GuiObject }
	local made: { GuiObject } = {}
	if not template:IsA("GuiObject") then
		return made
	end
	(template :: GuiObject).Visible = false
	for index, entry in entries do
		local copy = (template :: GuiObject):Clone()
		copy.Name = `Entry_{index}`
		copy.LayoutOrder = index
		copy.Visible = true
		copy:SetAttribute("EntryId", entry.Id)
		setText(Find.path(copy, "EntryName"), entry.Label)
		copy.Parent = template.Parent
		table.insert(made, copy)
	end
	return made
end

local function hook(ctx: any, row: Instance, name: string, handler: () -> ())
	local button = Find.path(row, name)
	if button and button:IsA("GuiButton") then
		ctx.connect(ctx.activated(button):Connect(handler))
	end
end

local function minutesOk(text: string): boolean
	local minutes = AdminAbuse.ParseMinutes(text)
	return minutes ~= nil and minutes >= AdminAbuse.MinMinutes and minutes <= AdminAbuse.MaxMinutes
end

local function badMinutes(ctx: any)
	ctx.setStatus(string.format(AdminAbuse.Messages.BadMinutes, AdminAbuse.MinutesText(AdminAbuse.MinMinutes), AdminAbuse.MinutesText(AdminAbuse.MaxMinutes)))
end

local function launchBoost(ctx: any, row: Instance, id: string, here: boolean)
	local factorText = trimmed(Find.path(row, "RowFactorBox"))
	local factor = if factorText == "" then AdminAbuse.Presets[1] else AdminAbuse.ParseFactor(factorText)
	if factor == nil or not AdminAbuse.FactorOk(factor) then
		ctx.setStatus(string.format(AdminAbuse.Messages.BadFactor, AdminAbuse.FactorText(AdminAbuse.MinFactor), AdminAbuse.FactorText(AdminAbuse.MaxFactor)))
		return
	end
	local minutesText = trimmed(Find.path(row, "RowMinutesBox"))
	if minutesText == "" then
		minutesText = tostring(AdminAbuse.DefaultMinutes)
	end
	if not minutesOk(minutesText) then
		badMinutes(ctx)
		return
	end
	ctx.send(if here then "AdminAbuseHere" else "AdminAbuse", factor, id, minutesText)
end

local function launchTheme(ctx: any, row: Instance, id: string, here: boolean)
	local minutesText = trimmed(Find.path(row, "RowMinutesBox"))
	if minutesText ~= "" and not minutesOk(minutesText) then
		badMinutes(ctx)
		return
	end
	ctx.send(if here then "AdminAbuseHere" else "AdminAbuse", nil, AdminAbuse.ThemePrefix .. id, if minutesText ~= "" then minutesText else nil)
end

local function runningLive(): (string?, number)
	local id = Workspace:GetAttribute(LiveEvents.IdAttribute)
	local endsAt = Workspace:GetAttribute(LiveEvents.EndsAtAttribute)
	if type(id) ~= "string" then
		return nil, 0
	end
	return id, if type(endsAt) == "number" then math.max(0, endsAt - Workspace:GetServerTimeNow()) else 0
end

function PanelV7.Bind(ctx: any): { string }?
	if not PanelV7.On() then
		return nil
	end
	local gui: ScreenGui = ctx.gui
	local section = Find.path(gui, SECTION)
	if section == nil then
		return nil -- pas d'écran de Clément : les onglets d'aujourd'hui
	end
	local root = section :: Instance
	local v5 = panelV5()
	local here = v5.Scope(ctx, root, SECTION)
	local allEvents = v5.FlagOn("AdminEventsAllServers")

	-- Boosts et décors.
	local boostTemplate = Find.path(root, "BoostRows.Template")
	local boostRows: { GuiObject } = {}
	local kinds: { [string]: string } = {}
	if boostTemplate == nil then
		ctx.reportOnce("v7-boosts", `[Admin] {SECTION}.BoostRows.Template introuvable : lignes des boosts pas branchées`)
	else
		local rows = PanelV7.Rows()
		for _, row in rows do
			kinds[row.Id] = row.Kind
		end
		boostRows = copies(boostTemplate, rows)
		for _, copy in boostRows do
			local id = copy:GetAttribute("EntryId") :: string
			local kind = kinds[id]
			if kind == "Theme" then
				local factorBox = Find.path(copy, "RowFactorBox")
				if factorBox and factorBox:IsA("GuiObject") then
					factorBox.Visible = false -- le thème a ses propres facteurs
				end
			end
			hook(ctx, copy, "LaunchButton", function()
				if kind == "Theme" then
					launchTheme(ctx, copy, id, here())
				else
					launchBoost(ctx, copy, id, here())
				end
			end)
			hook(ctx, copy, "StopButton", function()
				if kind == "Theme" then
					local running = AdminAbuse.ReadTheme(Workspace, Workspace:GetServerTimeNow())
					if running == nil or running.Theme.Id ~= id then
						ctx.setStatus("Not running.")
						return
					end
					ctx.send("AdminAbuse", nil, AdminAbuse.StopOneId, AdminAbuse.ThemeStopId)
				else
					ctx.send("AdminAbuse", nil, AdminAbuse.StopOneId, id)
				end
			end)
		end
	end

	-- Événements de la carte et live.
	local eventTemplate = Find.path(root, "EventRows.Template")
	local eventRows: { GuiObject } = {}
	local lists = optionalShared("AdminLists")
	if eventTemplate == nil or lists == nil then
		ctx.reportOnce("v7-events", `[Admin] {SECTION}.EventRows.Template introuvable : événements pas branchés`)
	else
		local entries: { any } = {}
		for _, entry in lists.Entries("Events") do
			if entry.Id ~= Admin.StopLiveEvent and ctx.allowsEvent(entry.Id) then
				table.insert(entries, entry)
			end
		end
		eventRows = copies(eventTemplate, entries)
		for _, copy in eventRows do
			local id = copy:GetAttribute("EntryId") :: string
			local function command(): string
				return if allEvents and not here() then "StartEventAll" else "StartEvent"
			end
			hook(ctx, copy, "LaunchButton", function()
				ctx.send(command(), nil, id)
			end)
			hook(ctx, copy, "StopButton", function()
				ctx.send(command(), nil, Admin.StopLiveEvent)
			end)
			local stop = Find.path(copy, "StopButton")
			if stop and stop:IsA("GuiObject") then
				stop.Visible = LiveEvents.ById[id] ~= nil -- un événement d'un coup ne s'arrête pas
			end
		end
	end

	hook(ctx, root, "StopAllBoostsButton", function()
		ctx.send("AdminAbuse", nil, AdminAbuse.StopId)
	end)

	-- États, chaque seconde pendant que l'écran est ouvert.
	local function paint()
		local now = Workspace:GetServerTimeNow()
		local okActive, active = pcall(AdminAbuse.ReadActive, Workspace, now)
		local byId: { [string]: any } = {}
		local list = if okActive and type(active) == "table" then active else {}
		for _, entry in list do
			byId[entry.Boost.Id] = entry
		end
		local theme = AdminAbuse.ReadTheme(Workspace, now)
		for _, copy in boostRows do
			local id = copy:GetAttribute("EntryId") :: string
			local text = "OFF"
			if kinds[id] == "Theme" then
				if theme and theme.Theme.Id == id then
					text = `RUNNING {LiveEvents.FormatTimer(theme.Remaining)}`
				end
			elseif byId[id] then
				text = `{AdminAbuse.FactorText(byId[id].Factor)} · {LiveEvents.FormatTimer(byId[id].Remaining)} LEFT`
			end
			setText(Find.path(copy, "StateLabel"), text)
			copy:SetAttribute("Running", text ~= "OFF")
		end
		local live, left = runningLive()
		for _, copy in eventRows do
			local id = copy:GetAttribute("EntryId") :: string
			local text = if LiveEvents.ById[id] == nil then "ONE SHOT" elseif live == id then `RUNNING {LiveEvents.FormatTimer(left)}` else "OFF"
			setText(Find.path(copy, "StateLabel"), text)
			copy:SetAttribute("Running", live == id)
		end
		local status = if #list == 0 then "No admin abuse running." else `{#list} boost(s) running`
		setText(Find.path(root, "BoostStatus"), status)
		-- Boosts montrés seulement à un admin de la liste (attribut posé par AdminAbuseService), comme l'onglet ABUSE.
		local holder = if boostTemplate then boostTemplate.Parent else nil
		if holder and holder:IsA("GuiObject") then
			holder.Visible = localPlayer:GetAttribute(AdminAbuse.OnAttribute) == true
		end
	end
	paint()
	task.spawn(function()
		while ctx.alive() do
			if ctx.isOpen() then
				local ok, err = pcall(paint :: any) -- :: any : ancien solveur (pcall à une valeur)
				if not ok then
					ctx.reportOnce(`v7-paint:{err}`, `[Admin] {SECTION} : {err}`)
				end
			end
			task.wait(1)
		end
	end)
	pcall(ctx.buildTab, gui, SECTION, "BoostEventsTab", "BOOSTS & EVENTS")
	return table.clone(REPLACED)
end

return PanelV7
