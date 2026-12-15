--!strict
-- TargetBoosts (L-797, Clément 12/12, pour ses vidéos ; client) : la section TargetBoostSection du panneau admin UI_Admin,
-- branchée par AdminController (Bind, avant ses onglets). Boosts pour le joueur CIBLÉ du panneau (TargetSection.PlayerList ;
-- son nom est aussi dans la pastille d'en-tête et dans BoostStatus) : méga tirage, méga lock, méga force, titre. Le client
-- n'envoie que des nombres et des Id (remote AdminCommand, commandes MegaLuck, MegaLock, MegaForce, GiveTitle de
-- Config/Admin) : AdminTargetService décide et revalide tout. Montrée seulement quand le serveur a posé AdminTargetOn = true
-- sur l'admin (Features.AdminTargetBoosts / …Dev, admins de Config/Admin.UserIds).
--
-- Éléments (Contract/UI, tous facultatifs ; absents : un repli gris au style du panneau, construit ici une fois par écran,
-- et un onglet TargetBoostTab copié du premier de Root.Tabs) :
--   MegaLuckBox + MegaLuckButton     facteur tapé (« 1000 », « ×250 ») : chance de SA prochaine ouverture de colis
--   MegaLockBox + MegaLockButton     durée tapée (« 45s », « 10 », « 2h » ; vide : Config/AdminTarget.MegaLock.DefaultSeconds)
--   MegaForceBox + MegaForceButton   durée tapée (vide : 5 min) : vitrines PNJ cassées d'un coup
--   TitleList.Template (EntryName, Selected) + GiveTitleButton, RemoveTitleButton : titres de Config/Titles
--   ClearBoostsButton                retire méga tirage, méga lock et méga force de la cible
--   BoostStatus                      « @Pseudo · next box ×1000 · lock 9:59 · force 4:59 · title OWNER » (attributs posés
--                                    par le serveur sur la cible)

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

local AdminTarget: any = optionalConfig("AdminTarget")
local AdminAbuse: any = optionalConfig("AdminAbuse")
local Titles: any = optionalConfig("Titles")

local TargetBoosts = {}

TargetBoosts.Section = "TargetBoostSection"
TargetBoosts.Tab = "TargetBoostTab"

local ROW_HEIGHT = 44 -- px : hauteur minimale d'un bouton sur téléphone

local localPlayer = Players.LocalPlayer

-- Attribut posé par le serveur sur l'admin quand la section est permise.
function TargetBoosts.OnAttributeName(): string
	return if AdminTarget ~= nil then AdminTarget.OnAttribute else "AdminTargetOn"
end

function TargetBoosts.IsOn(): boolean
	return AdminTarget ~= nil and AdminAbuse ~= nil and localPlayer:GetAttribute(AdminTarget.OnAttribute) == true
end

-- Repli de la section, au style du panneau (copies de CashBox, GiveButton, ResetProfileButton, EventList.Template) : dans
-- Root.Body (sinon à côté de GiveSection). nil sans place.
local function build(ctx: any): Instance?
	local gui: ScreenGui = ctx.gui
	local body = Find.path(gui, "Body")
	local give = Find.path(gui, "GiveSection")
	local parent = body or (if give then give.Parent else nil)
	if parent == nil then
		ctx.reportOnce("target-boosts", `[Admin] UI_Admin.Body introuvable : {TargetBoosts.Section} pas construite`)
		return nil
	end
	local section = Instance.new("Frame")
	section.Name = TargetBoosts.Section
	section.BackgroundTransparency = 1
	section.Size = UDim2.new(1, 0, 0, 0)
	section.AutomaticSize = Enum.AutomaticSize.Y
	section.LayoutOrder = 1002
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = section
	local order = 0
	local function place(object: GuiObject)
		order += 1
		object.LayoutOrder = order
		object.Parent = section
	end
	local function label(name: string, text: string)
		local made = Instance.new("TextLabel")
		made.Name = name
		made.BackgroundTransparency = 1
		made.Size = UDim2.new(1, 0, 0, 28)
		made.TextScaled = true
		made.Text = text
		place(made)
	end
	-- Une ligne : case (60 %) et bouton (38 %).
	local function row(boxName: string, placeholder: string, buttonName: string, text: string)
		local line = Instance.new("Frame")
		line.Name = boxName .. "Row"
		line.BackgroundTransparency = 1
		line.Size = UDim2.new(1, 0, 0, ROW_HEIGHT)
		local box = ctx.copyOr(gui, "CashBox", "TextBox", "TextBox", boxName)
		box.Text = ""
		box.PlaceholderText = placeholder
		box.ClearTextOnFocus = false
		box.Position = UDim2.fromScale(0, 0)
		box.Size = UDim2.new(0.6, 0, 1, 0)
		box.Parent = line
		local button = ctx.copyOr(gui, "GiveButton", "GuiButton", "TextButton", buttonName)
		button.AnchorPoint = Vector2.new(1, 0)
		button.Position = UDim2.fromScale(1, 0)
		button.Size = UDim2.new(0.38, 0, 1, 0)
		ctx.setButtonText(button, text)
		button.Parent = line
		place(line)
	end
	local function button(name: string, path: string, text: string)
		local made = ctx.copyOr(gui, path, "GuiButton", "TextButton", name)
		made.Size = UDim2.new(1, 0, 0, ROW_HEIGHT)
		ctx.setButtonText(made, text)
		place(made)
	end
	local luck, lock, force = AdminTarget.MegaLuck, AdminTarget.MegaLock, AdminTarget.MegaForce
	label("TargetBoostTitle", "TARGET BOOSTS · the player chosen in TARGET")
	label("BoostStatus", "")
	row("MegaLuckBox", `Luck ×{luck.MinFactor} to ×{luck.MaxFactor} (next box only)`, "MegaLuckButton", "MEGA LUCK")
	row("MegaLockBox", `Lock {AdminAbuse.MinutesText(lock.MinSeconds / 60)} to {AdminAbuse.MinutesText(lock.MaxSeconds / 60)} ({AdminAbuse.MinutesText(lock.DefaultSeconds / 60)} if empty)`, "MegaLockButton", "MEGA LOCK")
	row("MegaForceBox", `Force {AdminAbuse.MinutesText(force.MinSeconds / 60)} to {AdminAbuse.MinutesText(force.MaxSeconds / 60)} ({AdminAbuse.MinutesText(force.DefaultSeconds / 60)} if empty)`, "MegaForceButton", "MEGA FORCE")
	button("ClearBoostsButton", "ResetProfileButton", "CLEAR BOOSTS")
	label("TitleTitle", "Title (this session)")
	local frame = Instance.new("Frame")
	frame.Name = "TitleList"
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.new(1, 0, 0, 0)
	frame.AutomaticSize = Enum.AutomaticSize.Y
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(0.31, 0, 0, ROW_HEIGHT)
	grid.CellPadding = UDim2.new(0.02, 0, 0, 6)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = frame
	local template = ctx.copyOr(gui, "EventList.Template", "GuiButton", "TextButton", "Template")
	if template:IsA("TextButton") and template:FindFirstChild("EntryName", true) == nil then
		local name = Instance.new("TextLabel")
		name.Name = "EntryName"
		name.BackgroundTransparency = 1
		name.Size = UDim2.fromScale(1, 1)
		name.TextScaled = true
		name.Parent = template
		template.Text = ""
	end
	template.Visible = false
	template.Parent = frame
	place(frame)
	button("GiveTitleButton", "GiveButton", "GIVE TITLE")
	button("RemoveTitleButton", "ResetProfileButton", "REMOVE TITLE")
	section.Parent = parent
	return section
end

local function trimmed(box: TextBox?): string
	return if box then (string.gsub(box.Text, "^%s*(.-)%s*$", "%1")) else ""
end

-- Durée tapée valide (vide : celle par défaut du serveur) ; faux + message sinon.
local function durationOk(text: string, rule: any): boolean
	if text == "" then
		return true
	end
	local minutes = AdminAbuse.ParseMinutes(text)
	return minutes ~= nil and minutes * 60 >= rule.MinSeconds - 0.001 and minutes * 60 <= rule.MaxSeconds + 0.001
end

local function left(endsAt: any): number
	return if type(endsAt) == "number" then math.max(0, endsAt - Workspace:GetServerTimeNow()) else 0
end

local function clock(seconds: number): string
	local s = math.ceil(seconds)
	local h = s // 3600
	local m = (s % 3600) // 60
	return if h > 0 then string.format("%d:%02d:%02d", h, m, s % 60) else string.format("%d:%02d", m, s % 60)
end

-- Ce qui est en cours sur `who` (attributs posés par AdminTargetService).
function TargetBoosts.StatusText(who: Player): string
	local parts: { string } = { `@{who.Name}` }
	local luck = who:GetAttribute(AdminTarget.LuckAttribute)
	if type(luck) == "number" then
		table.insert(parts, `next box {AdminAbuse.FactorText(luck)}`)
	end
	local lockLeft = left(who:GetAttribute(AdminTarget.LockEndsAtAttribute))
	if lockLeft > 0 then
		table.insert(parts, `lock {clock(lockLeft)}`)
	end
	local forceLeft = left(who:GetAttribute(AdminTarget.ForceEndsAtAttribute))
	if forceLeft > 0 then
		table.insert(parts, `force {clock(forceLeft)}`)
	end
	local title = who:GetAttribute(AdminTarget.TitleAttribute)
	if type(title) == "string" then
		table.insert(parts, `title {title}`)
	end
	if #parts == 1 then
		table.insert(parts, "no boost")
	end
	return table.concat(parts, " · ")
end

-- L-918 (v10, RichText) : « ACTIVE ON » en vert, le reste en blanc ; `escape` protège le texte inséré.
function TargetBoosts.RichStatusText(who: Player, escape: (string) -> string): string
	local luck = who:GetAttribute(AdminTarget.LuckAttribute)
	local lockLeft = left(who:GetAttribute(AdminTarget.LockEndsAtAttribute))
	local forceLeft = left(who:GetAttribute(AdminTarget.ForceEndsAtAttribute))
	local name = escape(who.Name)
	local title = who:GetAttribute(AdminTarget.TitleAttribute)
	local titleText = if type(title) == "string" then ` · TITLE {escape(title)}` else ""
	if type(luck) ~= "number" and lockLeft <= 0 and forceLeft <= 0 and titleText == "" then
		return `NO BOOST ON<font color="#FFFFFF"> {name}</font>`
	end
	local luckText = if type(luck) == "number" then AdminAbuse.FactorText(luck) else "off"
	local lockText = if lockLeft > 0 then clock(lockLeft) else "off"
	local forceText = if forceLeft > 0 then clock(forceLeft) else "off"
	return `ACTIVE ON<font color="#FFFFFF"> {name}\nLUCK {luckText} · LOCK {lockText} · FORCE {forceText}{titleText}</font>`
end

function TargetBoosts.Show(ctx: any)
	if ctx.f2r == true then
		-- L-918 (v10) : la section est dans GIVE, montrée par MegaKindButton (Admin/PanelF2R) ; permise ou non par le serveur,
		-- c'est ce bouton qui est montré ou caché (la section aussi, coupée).
		local section = Find.path(ctx.gui, TargetBoosts.Section)
		if section == nil then
			return
		end
		local on = TargetBoosts.IsOn()
		local mega = Find.path(ctx.gui, "KindRow.MegaKindButton")
		if mega and mega:IsA("GuiObject") then
			mega.Visible = on
		end
		if not on and section:IsA("GuiObject") then
			section.Visible = false
		end
		return
	end
	ctx.showPage(ctx.gui, TargetBoosts.Section, TargetBoosts.IsOn())
end

-- Branche la section (de Clément, sinon le repli) ; avant les onglets d'AdminController, qui doivent voir l'onglet.
-- ctx : gui, reportOnce, copyOr, setButtonText, buildTab, showPage, listOf, fill, repaintSelection, onActivated(path,
-- handler), textBox, labelIn, send, setStatus, chosen() (cible : un Player, soi par défaut), alive() (écran encore
-- branché), isOpen().
function TargetBoosts.Bind(ctx: any)
	if AdminTarget == nil or AdminAbuse == nil then
		return
	end
	local gui: ScreenGui = ctx.gui
	local section = Find.path(gui, TargetBoosts.Section)
	local titleSection: Instance? = nil
	if ctx.f2r == true then
		-- L-910 : maquette F2R, titres dans TitlesSection ; L-918 (v10) : méga dans GiveSection.TargetBoostSection. Rien n'y est construit.
		titleSection = Find.path(gui, "TitlesSection")
		if section == nil then
			section = titleSection
		end
		if section == nil then
			return
		end
	end
	if section == nil then
		local ok, built = pcall(build, ctx)
		section = if ok then built else nil
		if not ok then
			ctx.reportOnce("target-boosts-build", `[Admin] repli de {TargetBoosts.Section} raté : {built}`)
		end
	end
	if section == nil then
		return
	end
	pcall(ctx.buildTab, gui, TargetBoosts.Section, TargetBoosts.Tab, "TARGET BOOSTS")
	local root = section :: Instance
	local S = root.Name -- TargetBoostSection (L-910 : TitlesSection de la maquette F2R)
	local luckBox: TextBox? = ctx.textBox(root, "MegaLuckBox")
	local lockBox: TextBox? = ctx.textBox(root, "MegaLockBox")
	local forceBox: TextBox? = ctx.textBox(root, "MegaForceBox")
	local status: TextLabel? = ctx.labelIn(root, "BoostStatus")
	ctx.onActivated(`{S}.MegaLuckButton`, function()
		local rule = AdminTarget.MegaLuck
		local factor = AdminAbuse.ParseFactor(trimmed(luckBox))
		if factor == nil or factor <= rule.MinFactor or factor > rule.MaxFactor then
			ctx.setStatus(string.format(AdminTarget.Messages.BadFactor, tostring(rule.MinFactor), tostring(rule.MaxFactor)))
			return
		end
		ctx.send("MegaLuck", factor)
	end)
	local function durationButton(name: string, box: TextBox?, commandId: string, rule: any)
		ctx.onActivated(`{S}.{name}`, function()
			local text = trimmed(box)
			if not durationOk(text, rule) then
				ctx.setStatus(string.format(AdminTarget.Messages.BadDuration, AdminAbuse.MinutesText(rule.MinSeconds / 60), AdminAbuse.MinutesText(rule.MaxSeconds / 60)))
				return
			end
			ctx.send(commandId, nil, if text ~= "" then text else nil)
		end)
	end
	durationButton("MegaLockButton", lockBox, "MegaLock", AdminTarget.MegaLock)
	durationButton("MegaForceButton", forceBox, "MegaForce", AdminTarget.MegaForce)
	ctx.onActivated(`{S}.ClearBoostsButton`, function()
		for _, id in { "MegaLuck", "MegaLock", "MegaForce" } do
			ctx.send(id, nil, AdminTarget.ClearText)
		end
	end)
	-- Titres de Config/Titles (VIP compris quand l'offre est allumée).
	local titles: Instance = titleSection or root -- L-918 (v10) : TitlesSection, à part de la section méga
	local T = titles.Name
	local chosenTitle: string? = nil
	local list = ctx.listOf(titles, "TitleList.Template")
	local entries = {}
	for _, title in (if Titles then Titles.List else {}) :: { any } do
		if title.Weekly ~= true then -- L-856 : un titre de la semaine se donne par AWARD (WeeklyList), jamais par GIVE TITLE
			table.insert(entries, { Id = title.Id, Label = title.Label })
		end
	end
	local function isChosen(id: string): boolean
		return id == chosenTitle
	end
	ctx.fill(list, entries, isChosen, function(id: string)
		chosenTitle = id
		ctx.repaintSelection(list, isChosen)
	end)
	if list == nil and ctx.f2r == true then
		-- L-910 : maquette F2R, un bouton fixe par titre (TitleRow.Title<Id>Button, « TitleOgButton » pour OG) ; le choisi a Selected.
		local buttons: { [string]: Instance } = {}
		for _, entry in entries do
			for _, child in titles:GetDescendants() do
				if child:IsA("GuiButton") and string.lower(child.Name) == string.lower(`Title{entry.Id}Button`) then
					buttons[entry.Id] = child
				end
			end
		end
		local function paint()
			for id, button in buttons do
				local selected = button:FindFirstChild("Selected", true)
				if selected and selected:IsA("GuiObject") then
					selected.Visible = id == chosenTitle
				end
			end
		end
		for id, button in buttons do
			ctx.onActivated(`{T}.{button.Name}`, function()
				chosenTitle = id
				paint()
			end)
		end
		paint()
	end
	ctx.onActivated(`{T}.GiveTitleButton`, function()
		if chosenTitle == nil then
			ctx.setStatus("Pick a title first.")
			return
		end
		ctx.send("GiveTitle", nil, chosenTitle)
	end)
	ctx.onActivated(`{T}.RemoveTitleButton`, function()
		ctx.send("GiveTitle", nil, AdminTarget.ClearText)
	end)
	TargetBoosts.Show(ctx)
	local label = status
	if label == nil then
		return
	end
	local shown: TextLabel = label
	task.spawn(function()
		while ctx.alive() do
			if ctx.isOpen() and shown.Parent ~= nil then
				shown.Text = if ctx.f2r == true and ctx.richEscape ~= nil
					then TargetBoosts.RichStatusText(ctx.chosen(), ctx.richEscape)
					else TargetBoosts.StatusText(ctx.chosen())
			end
			task.wait(1)
		end
	end)
end

return TargetBoosts
