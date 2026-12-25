--!strict
-- PanelF2R (L-910 point 8, décision de Cantin du 15/12 : le code s'adapte aux écrans F2R validés de Clément ; client) : le panneau
-- admin F2R de Clément (UI_Admin_F2R, structure de tools/clement/f2r_ui_admin_pret.luau), lu par AdminController quand
-- Features.AdminF2R (partout) ou AdminF2RDev (jeu DEV, TEST, LAB) est allumé. L'écran est pris sous le nom UI_Admin_F2R, ou sous
-- UI_Admin quand son Root porte l'attribut F2R du convertisseur (Clément le renommera). Coupé, ou sans cet écran : l'ancien écran
-- exactement comme avant. Le code lit et remplit l'écran : rien n'y est construit (pas de repli gris ni d'onglet copié) ; un
-- élément absent de la maquette laisse sa commande hors de l'écran. Le client n'envoie que les commandes d'avant (AdminCommand,
-- AdminPanel, AdminPoll) : AdminService et ses services décident et revalident tout.
--
--   - Onglets : Root.Tabs.<X>Tab n'ont pas d'attribut Page ; il est posé ici (PAGES) seulement si la section existe dans Root.Body.
--     PollsTab, MailTab, LogTab, StatsTab et AbuseTab sont des Frame : AdminController les écoute par InputBegan.
--   - Noms de la maquette pris pour les anciens (ALIASES) : PassKindButton (sorte Gamepass), LaunchEventButton (LAUNCH de l'abuse),
--     EnvChip (environnement, écrit seul : « DEV », « PROD »).
--   - GIVE : CashKindButton et SpeedKindButton ouvrent STATS (CashBox, SpeedBox) ; MegaKindButton montre
--     GiveSection.TargetBoostSection (v10, L-918 ; une autre sorte la cache ; absente, v9 : message « not in this screen yet ») ;
--     MutationButton fait défiler les mutations (« MUTATION: NONE ») ; ChoiceList.Template.EntryName (v10) ou ItemName (v9).
--   - L-918 (v10) : PLAYERS, ANNOUNCE, RESET (onglet ResetTab, ResetConfirm), STOP, MEGA et sondage en cours (PollLive) lus par
--     les modules d'avant ; les onglets sont des TextButton à enfant Selected (allumé sur l'onglet choisi par bindTabs).
--   - STATS : NowLabel de CashRow et SpeedRow = argent et vitesse de la cible (attributs Cash et Speed du joueur).
--
-- API (AdminController) :
--   PanelF2R.On() -> boolean ; PanelF2R.Is(gui) -> boolean ; PanelF2R.Prepare(gui)
--   PanelF2R.Find(root, name) -> Instance?          le nom, sinon son nom dans la maquette (ALIASES)
--   PanelF2R.BindKinds(ctx, showPage)               showPage(page) : la page de l'onglet choisi (bindTabs)
--   PanelF2R.BindNow(ctx)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))

local function optionalModule(folder: string?, name: string): any
	local ok, value = pcall(function(): any
		local parent: Instance = if folder then Shared:WaitForChild(folder) else Shared
		local module = parent:FindFirstChild(name)
		return if module then (require :: any)(module) else nil
	end)
	return if ok and type(value) == "table" then value else nil
end

local Format: any = optionalModule(nil, "Format")

local PanelF2R = {}

PanelF2R.Screen = "UI_Admin_F2R"

-- Onglet de la maquette → section de Root.Body (V0 : leurs noms).
local PAGES: { [string]: string } = {
	PlayersTab = "TargetSection",
	GiveTab = "GiveSection",
	TitlesTab = "TitlesSection",
	TeleportTab = "TeleportSection",
	AnnounceTab = "AnnounceSection",
	PollsTab = "PollsSection",
	MailTab = "MailSection",
	LogTab = "LogSection",
	StatsTab = "StatsSection",
	AbuseTab = "AdminAbuseSection",
	ResetTab = "DangerSection", -- L-918 : onglet RESET de la v10
}

-- Nom d'avant → nom de la maquette.
local ALIASES: { [string]: string } = {
	GamepassKindButton = "PassKindButton",
	LaunchAllButton = "LaunchEventButton",
	EnvLabel = "EnvChip",
}

function PanelF2R.On(): boolean
	local flags = optionalModule("Config", "Features")
	if flags == nil then
		return false
	end
	if flags.AdminF2R == true then
		return true
	end
	local ids = optionalModule("Config", "ProductIds")
	return flags.AdminF2RDev == true and ids ~= nil and ids.IsDev == true
end

-- Écran F2R : son nom de test, ou un Root posé par le convertisseur (attribut F2R = calque Figma).
function PanelF2R.Is(gui: Instance): boolean
	if gui.Name == PanelF2R.Screen then
		return true
	end
	local root = gui:FindFirstChild("Root")
	return root ~= nil and root:GetAttribute("F2R") ~= nil
end

function PanelF2R.Prepare(gui: Instance)
	local tabs = Find.path(gui, "Tabs")
	local body = Find.path(gui, "Body")
	if tabs == nil or body == nil then
		return
	end
	for _, tab in tabs:GetChildren() do
		local page = PAGES[tab.Name]
		if page ~= nil and tab:IsA("GuiObject") and tab:GetAttribute("Page") == nil and body:FindFirstChild(page) ~= nil then
			tab:SetAttribute("Page", page)
		end
	end
end

function PanelF2R.Find(root: Instance, name: string): Instance?
	local found = Find.path(root, name)
	if found == nil and ALIASES[name] ~= nil then
		found = Find.path(root, ALIASES[name])
	end
	return found
end

-- Selected d'un bouton de KindRow (son enfant Selected).
local function mark(button: Instance, on: boolean)
	local selected = button:FindFirstChild("Selected", true)
	if selected and selected:IsA("GuiObject") then
		selected.Visible = on
	end
end

function PanelF2R.BindKinds(ctx: any, showPage: (string) -> ())
	-- L-918 (v10) : MEGA montre GiveSection.TargetBoostSection (cartes MEGA LUCK, LOCK, FORCE, posées par-dessus la liste) ;
	-- une autre sorte de GIVE la cache. Sans cette section (v9) : le message d'avant.
	local mega = Find.path(ctx.gui, "KindRow.MegaKindButton")
	local boosts = Find.path(ctx.gui, "GiveSection.TargetBoostSection")
	local drawn = boosts ~= nil
	if ctx.v16 ~= nil and not drawn then
		return -- L-1055 : MegaKindButton ouvre le panneau d'avant (Admin/PanelV16) ; ni CASH ni SPEED dans GIVE
	end
	if mega and mega:IsA("GuiButton") and boosts and boosts:IsA("GuiObject") then
		local section = boosts :: GuiObject
		local megaButton = mega :: GuiButton
		local kindRow = megaButton.Parent :: Instance
		local function showMega()
			for _, child in kindRow:GetChildren() do
				if child:IsA("GuiButton") then
					mark(child, child == megaButton)
				end
			end
			section.Visible = true
		end
		ctx.showMega = showMega -- L-1055 : MEGA de la v16
		ctx.connect(ctx.activated(megaButton):Connect(showMega))
		for _, child in kindRow:GetChildren() do
			if child:IsA("GuiButton") and child ~= megaButton and child.Name ~= "CashKindButton" and child.Name ~= "SpeedKindButton" then
				ctx.connect(ctx.activated(child):Connect(function()
					section.Visible = false
					mark(megaButton, false)
					mark(child, true)
				end))
			end
		end
	end
	local routes: { { button: string, page: string?, text: string } } = {
		{ button = "CashKindButton", page = "StatsSection", text = "CASH: type an amount in STATS, then GIVE." },
		{ button = "SpeedKindButton", page = "StatsSection", text = "SPEED: type an amount in STATS, then GIVE." },
	}
	if boosts == nil then
		table.insert(routes, { button = "MegaKindButton", page = nil, text = "MEGA LUCK, LOCK and FORCE are not in this screen yet." })
	end
	for _, route in routes do
		local button = Find.path(ctx.gui, `KindRow.{route.button}`)
		if button and button:IsA("GuiButton") then
			ctx.connect(ctx.activated(button):Connect(function()
				if route.page ~= nil then
					showPage(route.page)
				end
				ctx.setStatus(route.text)
			end))
		end
	end
end

-- NowLabel de STATS : argent et vitesse de la cible, tant que l'écran est branché (lus quand il est ouvert).
function PanelF2R.BindNow(ctx: any)
	local rows: { { label: TextLabel, attribute: string, money: boolean } } = {}
	local wanted: { { row: string, attribute: string, money: boolean } } = {
		{ row = "CashRow", attribute = "Cash", money = true },
		{ row = "SpeedRow", attribute = "Speed", money = false },
	}
	for _, info in wanted do
		local label = Find.path(ctx.gui, `{info.row}.NowLabel`)
		if label and label:IsA("TextLabel") then
			table.insert(rows, { label = label :: TextLabel, attribute = info.attribute, money = info.money })
		end
	end
	if #rows == 0 then
		return
	end
	local function paint()
		local who: Player = ctx.chosen()
		for _, row in rows do
			local value = who:GetAttribute(row.attribute)
			local text = "?"
			if type(value) == "number" then
				text = if Format == nil then tostring(value) elseif row.money then Format.money(value) else Format.short(value)
			end
			row.label.Text = if ctx.v16 ~= nil then `Now: {text}` else `now {text}`
		end
	end
	paint()
	task.spawn(function()
		while ctx.alive() do
			if ctx.isOpen() then
				paint()
			end
			task.wait(0.5)
		end
	end)
end

return PanelF2R
