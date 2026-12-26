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
--     sont espacés du délai que le serveur impose (Admin.EventsAll.Cooldown). Point 1 du 26/12 : l'envoi (START ou STOP) vide le
--     choix ; Night et Day s'excluent. Seules les cartes que le serveur accepte, sur ce serveur ou sur tous, sont montrées
--     (ctx.eventShown). La nuit en cours est « Live » ; son STOP fait lever le jour. SELECT ALL : thèmes et boosts. STOP ALL
--     (StopAll) : boosts et thèmes partout, puis le camion, le fourgon et la Fortune Vault d'ici et l'événement live ; la nuit reste.
--   - Confirmation (ConfirmDialog, ConfirmScrim) avant un lancement sur tous les serveurs et avant toute annonce ; un arrêt part
--     tout de suite.
--   - Player (StatsTab) : StatsSection, TeleportSection, TitlesSection ou BaseSection, une à la fois (PlayerSubTabs) ; ordinateur sans
--     ces sous-onglets : les quatre ensemble. TargetSection (ordinateur) : pages Give, Player et Reset.
--   - Téléphone : PlayerMenu, LiveMenu et KindRow sont des volets ouverts par leur bouton ; PowerMenuButton et ScopeMenuButton
--     passent à la valeur suivante.
--   - Mega de GIVE (GiveSection.TargetBoostSection, commandes : Admin/TargetBoosts) : montré par MegaKindButton, caché par une autre
--     sorte. Écran sans cette section : MegaKindButton ouvre le panneau d'avant sur cette page (ctx.openMega) ; fermer et rouvrir le
--     panneau rend la v16.
--   - Annonce : ScopeThisButton / ScopeAllButton, ce serveur par défaut ; SendAllButton.Label dit la portée. Écran sans ce choix : tous
--     les serveurs.
--   - Titres de la semaine (WeeklyList, Admin/PanelV6b) : redemandés à l'ouverture de Titles ou de PlayerMenu, là où est la liste.
--   - Textes d'exemple de Clément remplacés : son joueur « Night Owl » (partout où il l'a écrit) devient la cible ; les autres au fur et
--     à mesure (sélection, puissance, portée, en cours…). ForceSection sans poids tapé : un poids tiré au hasard (« Empty = random »).
--
-- API (AdminController) :
--   PanelV16.Pick(playerGui) -> ScreenGui?              l'écran v16 à ouvrir sur cet appareil ; nil : le panneau d'aujourd'hui
--   PanelV16.Is(gui) -> boolean
--   PanelV16.Prepare(gui) -> State                      pages des onglets, volets fermés ; l'état va dans ctx.v16
--   PanelV16.Bind(ctx)                                  menus, sous-onglets, confirmation
--   PanelV16.BindEvents(ctx, fill, events)              page Events ; events : AdminLists « Events »
--   PanelV16.Scope(ctx, section, key, changed?) -> () -> boolean  vrai = THIS SERVER ; changed() à chaque choix
--   PanelV16.StopAll(ctx)                               STOP ALL
--   PanelV16.NightLeft(ctx) -> number?                  secondes de nuit qui restent ; nil : le jour, ou pas à l'admin d'y toucher
--   PanelV16.Confirm(ctx, title, text, onYes)
--   PanelV16.ShowPage(ctx, page)
--   PanelV16.Opened(ctx)                                panneau ouvert : la page gardée d'avant est remise à jour
--   PanelV16.Reset(ctx)                                 volets et confirmation fermés
--   PanelV16.StopPending()                              ce qui restait à lancer est abandonné (STOP ALL)
--   PanelV16.StatusText(commandId, ok, message) -> string   réponses d'un même LAUNCH réunies
--   PanelV16.PlayerEntries(ctx) -> { Entry }            joueurs gardés par PlayerSearchBox
--   PanelV16.PaintPlayers(copies)
--   PanelV16.PaintTarget(ctx)                           le nom et la tête de la cible, partout où l'écran les montre
--   PanelV16.PaintTitle(ctx) ; PanelV16.PaintChoice(ctx, name?, item?) ; PanelV16.PaintPreview(ctx, text)
--   PanelV16.PaintKind(ctx, buttons, chosen)            sorte de GIVE choisie
--   PanelV16.PaintRunning(copy, template, id)           icône d'un rang de RunningList
--   PanelV16.PaintZones(copies) ; PanelV16.PaintChoices(copies, rarityOf)   couleurs des cartes (celles de Clément)
-- ctx : celui du panneau v5 (Admin/PanelV5), plus v16 (State), megaOn(), openMega() et eventShown(id, all) (cartes que le serveur accepte).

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

local function catalog(name: string): any
	local module = Shared:WaitForChild("Config"):FindFirstChild(name)
	local ok, value = pcall(function(): any
		return if module then (require :: any)(module) else nil
	end)
	return if ok and type(value) == "table" and type(value.ById) == "table" then value else nil
end
local Titles: any = catalog("Titles")
local Rarities: any = catalog("Rarities")

type Entry = { Id: string, Label: string }
type EventEntry = { Id: string, Label: string, Kind: string, Key: string, Icon: string? } -- Kind : « Theme », « Boost » ou « Event »
type Order = { command: string, value: number?, text: string, text2: string? }
export type State = {
	phone: boolean,
	page: string,
	single: boolean, -- page Player : une section à la fois (PlayerSubTabs)
	sub: string, -- section montrée par la page Player quand single
	selected: { [string]: boolean }, -- EntryId de EventList
	pending: (() -> ())?, -- ce que lance YES
	drawers: { GuiObject },
	names: { { label: any, text: string } }, -- étiquettes où Clément a écrit SAMPLE_PLAYER, avec leur texte
	samples: { [string]: TextLabel? }, -- clé de SAMPLES → étiquette
	levels: { [string]: string }, -- <Ligne>LevelLabel → son texte d'exemple (le nombre y est remplacé ; Admin/PanelV5)
	mega: GuiObject?, -- GiveSection.TargetBoostSection ; visible = Mega ouvert
	kinds: { buttons: { [string]: GuiButton }, chosen: string }?, -- dernier PaintKind
	askWeekly: (() -> ())?, -- demande des titres de la semaine (posée par Admin/PanelV6b, si le serveur les permet)
}

local PanelV16 = {}

local PC_SCREEN, PHONE_SCREEN = "UI_Admin_V16", "UI_Admin_V16_Phone"
local EVENTS_SECTION = "AdminAbuseSection"
local PLAYER_PAGE = "StatsSection"
local TITLES_SECTION = "TitlesSection"
local MEGA_BUTTON = "MegaKindButton"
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
local SAMPLE_PLAYER = "Night Owl"
-- Étiquettes sans nom à elles (celui du convertisseur peut changer) : retrouvées par leur texte d'exemple, dans leur section.
local SAMPLES: { [string]: { section: string, text: string } } = {
	Choice = { section = "GiveSection", text = "Selected: " },
	Preview = { section = "AnnounceSection", text = "Sale night in 5 minutes" },
	Title = { section = "TitlesSection", text = " has: " },
}
local FILLED_LATER = { "AbuseStatus", "CountLabel", "PollStatus", "ConfirmText", "TreadmillLevelLabel", "ShopLevelLevelLabel", "RayonsLevelLabel" }
local MODEL_ICON = "Theme:Cloverfall" -- l'événement dont l'image est dans les modèles d'EventList et de RunningList
-- Couleurs des cartes, relevées dans tools/clement/ui_admin_v16_2026-12-22.luau (entrées Sample_*) : bord (Fill_2), haut et bas du
-- dégradé (Fill_3). Une carte qu'il n'a pas dessinée : PLAIN, le gris de sa « Safe zone ».
type CardLook = { edge: string, top: string, bottom: string }
local function look(edge: string, top: string, bottom: string): CardLook
	return { edge = edge, top = top, bottom = bottom }
end
local PLAIN = look("#343948", "#858ea5", "#5d6781")
local TRUCK = look("#1a4680", "#5da3ff", "#307ee6")
local LUCK = look("#3c6618", "#94d65a", "#6db82c")
local SPEED = look("#13597a", "#51c1f7", "#22a0dc")
local VIOLET = look("#4a3280", "#aa82ff", "#8659e6")
local EVENT_LOOKS: { [string]: CardLook } = { -- clé d'EventList
	["Theme:Cloverfall"] = look("#1e6b2e", "#63de7d", "#36c153"),
	["Theme:MoneyRain"] = look("#0c6251", "#45cfb5", "#15b092"),
	["Theme:SpeedStorm"] = look("#805a00", "#ffc333", "#e6a200"),
	["Theme:Disco"] = look("#74256b", "#ed6ede", "#d143c1"),
	["Theme:MeteorShower"] = look("#803a13", "#ff9051", "#e66822"),
	["Boost:Luck"] = LUCK,
	["Boost:Cash"] = look("#76580b", "#f1c045", "#d59e14"),
	["Boost:Speed"] = SPEED,
	["Boost:Glass"] = look("#0c636f", "#47d1e5", "#16b2c8"),
	["Boost:Trucks"] = TRUCK,
	["Event:Truck"] = TRUCK,
	["Event:Van"] = look("#414862", "#9ba7d0", "#7582b0"),
	["Event:ItemRain"] = VIOLET,
	["Event:LuckRush"] = LUCK, -- V0 : même effet que le boost
	["Event:TrainingWeekend"] = SPEED, -- V0 : même effet que le boost
}
local ZONE_LOOKS: { [string]: CardLook } = { -- « 0 » = zone safe
	["0"] = PLAIN,
	["1"] = look("#643310", "#d4854c", "#b55c1c"),
	["2"] = look("#15406b", "#5599de", "#2672c1"),
	["3"] = look("#641e25", "#d2626e", "#b33543"),
	["4"] = look("#50381e", "#b38d63", "#906636"),
	["5"] = look("#392a6c", "#8e76e0", "#674cc2"),
	["6"] = look("#104f47", "#4cb1a5", "#1c8e80"),
}
local RARITY_LOOKS: { [string]: CardLook } = {
	Common = look("#464a54", "#a3aab9", "#7e8697"),
	Uncommon = look("#10603c", "#4ccc92", "#1cac6b"),
	Rare = look("#184678", "#59a3f3", "#2a7ed8"),
	Epic = VIOLET, -- V0 : pas dans ses exemples, le violet de son ITEM RAIN
	Legendary = look("#7a5400", "#f7b933", "#dc9700"),
	Mythic = look("#78192d", "#f35b7b", "#d82d51"),
	Secret = look("#701316", "#e65155", "#ca2227"),
}
local NIGHT, DAY = "Night", "Day" -- Id de Admin.Events
local NIGHT_PHASE, NIGHT_ENDS_AT = "NightPhase", "NightPhaseEndsAt" -- attributs du Workspace (NightCycleService)
-- Attribut du Workspace posé dès l'annonce de l'arrivée (TruckEventService, ArmoredVanService, FortuneTowerService) : à arrêter aussi, avant même le modèle.
local COMING: { [string]: string } = { Truck = "TruckPosition", Van = "VanPosition", Fortune = "VaultPosition" }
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

local function paintCard(card: Instance, colors: CardLook)
	local edge, face = card:FindFirstChild("Fill_2"), card:FindFirstChild("Fill_3")
	local gradient = if face then face:FindFirstChildOfClass("UIGradient") else nil
	if edge and edge:IsA("GuiObject") and gradient then
		edge.BackgroundColor3 = Color3.fromHex(colors.edge)
		gradient.Color = ColorSequence.new(Color3.fromHex(colors.top), Color3.fromHex(colors.bottom))
	end
end

local function hook(ctx: any, root: Instance, path: string, handler: () -> ())
	local button = Find.path(root, path)
	if button and button:IsA("GuiButton") then
		ctx.connect(ctx.activated(button):Connect(handler))
	end
end

local function factorText(value: number): string
	return (string.gsub(AdminAbuse.FactorText(value), "×", "x")) -- la v16 écrit « x2 »
end

-- Boutons dont un seul est choisi (portée, filtres), posés par Clément sans enfant Selected : `chosen` porte l'habillage du choix (ses
-- cadres Fill, Rim…), les autres l'habillage au repos. Chacun reçoit une copie de l'habillage qui lui manque ; l'attribut Selected
-- (Admin/PanelV5, PanelV6 et ce module le posent) dit lequel se voit.
local function dress(chosen: Instance?, others: { Instance })
	local rest = others[1]
	if chosen == nil or #others == 0 or chosen:FindFirstChild("Selected", true) ~= nil then
		return
	end
	local function parts(button: Instance): { GuiObject }
		local found: { GuiObject } = {}
		for _, child in button:GetChildren() do
			if child:IsA("Frame") then
				table.insert(found, child)
			end
		end
		return found
	end
	local function color(button: Instance): any
		local label = button:FindFirstChild("Label")
		return if label and label:IsA("TextLabel") then label.TextColor3 else nil
	end
	local onModel, offModel = parts(chosen), parts(rest)
	local onColor, offColor = color(chosen), color(rest)
	local buttons = table.clone(others)
	table.insert(buttons, chosen)
	local looks: { { button: Instance, on: { GuiObject }, off: { GuiObject } } } = {}
	for _, button in buttons do
		local own = parts(button)
		local copies: { GuiObject } = {}
		for _, part in if button == chosen then offModel else onModel do
			local copy: GuiObject = part:Clone()
			table.insert(copies, copy)
		end
		table.insert(looks, { button = button, on = if button == chosen then own else copies, off = if button == chosen then copies else own })
	end
	for _, look in looks do
		for _, set in { look.on, look.off } do
			for _, part in set do
				part.Parent = look.button
			end
		end
		local function paint()
			local on = look.button:GetAttribute("Selected") == true
			for _, part in look.on do
				part.Visible = on
			end
			for _, part in look.off do
				part.Visible = not on
			end
			local label = look.button:FindFirstChild("Label")
			if label and label:IsA("TextLabel") and onColor ~= nil and offColor ~= nil then
				label.TextColor3 = if on then onColor else offColor
			end
		end
		look.button:GetAttributeChangedSignal("Selected"):Connect(paint)
		paint()
	end
end

local function findAll(root: Instance, names: { string }): { Instance }
	local found: { Instance } = {}
	for _, name in names do
		local object = Find.path(root, name)
		if object then
			table.insert(found, object)
		end
	end
	return found
end

-- Texte d'un bouton : son étiquette Label.
local function setMenuText(button: Instance?, text: string)
	if button == nil then
		return
	end
	local label = Find.path(button, "Label")
	if label and label:IsA("TextLabel") then
		label.Text = text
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

-- Titre porté par `who`, sinon celui qu'un admin lui a donné ; nil : aucun, ou pas encore lu.
local function titleOf(who: Player): string?
	if Titles == nil then
		return nil
	end
	local title = Titles.ById[who:GetAttribute(Titles.EquippedAttribute) or ""] or Titles.ById[who:GetAttribute("AdminGivenTitle") or ""]
	return if title then title.Label else nil
end

-- Marge du haut des listes : en Scale, Roblox la compte sur toute la hauteur défilante (209 objets : une rangée de vide). Ramenée à la
-- hauteur visible, celle de la maquette de Clément.
local function fitListPadding(gui: Instance)
	for _, found in gui:GetDescendants() do
		local list = if found:IsA("UIPadding") then found.Parent else nil
		if list and list:IsA("ScrollingFrame") then
			local padding = found :: UIPadding
			local top = padding.PaddingTop.Scale
			local function fit()
				padding.PaddingTop = UDim.new(0, math.round(top * list.AbsoluteSize.Y))
			end
			if top > 0 then
				list:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
				fit()
			end
		end
	end
end

function PanelV16.Prepare(gui: ScreenGui): State
	fitListPadding(gui)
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
	local state: State = {
		phone = gui.Name == PHONE_SCREEN, page = "", single = true, sub = PLAYER_PAGE, selected = {}, pending = nil, drawers = {}, names = {},
		samples = {}, levels = {}, mega = nil, kinds = nil, askWeekly = nil,
	}
	for name in SUB_TABS do
		state.single = state.single and Find.path(gui, `PlayerSubTabs.{name}`) ~= nil
	end
	for _, name in FILLED_LATER do
		local label = Find.path(gui, name)
		if label and label:IsA("TextLabel") then
			if string.find(label.Text, "%d") then
				state.levels[name] = label.Text
			end
			label.Text = ""
		end
	end
	for key, sample in SAMPLES do
		local section = Find.path(gui, sample.section)
		local labels: { Instance } = if section then section:GetDescendants() else {}
		for _, label in labels do
			if state.samples[key] == nil and label:IsA("TextLabel") and string.find(label.Text, sample.text, 1, true) then
				state.samples[key] = label
				label.RichText = false -- texte tapé ou nom de joueur : aucune balise interprétée
				label.Text = ""
			end
		end
	end
	for _, label in gui:GetDescendants() do
		if (label:IsA("TextLabel") or label:IsA("TextButton")) and string.find((label :: any).Text, SAMPLE_PLAYER, 1, true) then
			table.insert(state.names, { label = label, text = (label :: any).Text })
		end
	end
	dress(Find.path(gui, "AdminAbuseSection.ScopeThisButton"), findAll(gui, { "AdminAbuseSection.ScopeAllButton" }))
	dress(Find.path(gui, "LogSection.FilterAll"), findAll(gui, { "LogSection.FilterMe", "LogSection.FilterBans", "LogSection.FilterEvents" }))
	dress(Find.path(gui, "KindRow.ItemKindButton"), findAll(gui, {
		"KindRow.BoxKindButton", "KindRow.WeaponKindButton", "KindRow.TrailKindButton", "KindRow.GamepassKindButton", "KindRow.PotionKindButton",
	}))
	-- Titres : seul TESTER porte l'anneau du choix ; les autres en reçoivent une copie (Admin/TargetBoosts l'allume sur le choisi).
	local ring = Find.path(gui, "TitlesSection.TitleTesterButton.Selected")
	for _, button in findAll(gui, { "TitleOwnerButton", "TitleOgButton", "TitleVipButton" }) do
		if ring and button:FindFirstChild("Selected") == nil then
			ring:Clone().Parent = button
		end
	end
	for _, button in findAll(gui, { "TitleOwnerButton", "TitleOgButton", "TitleTesterButton", "TitleVipButton" }) do
		show(button:FindFirstChild("Selected"), false)
	end
	-- Rôle de l'admin : son titre, sinon rien (l'exemple dit OWNER à tout le monde).
	local role = Find.path(gui, "Header.RoleChip")
	if role then
		local title = titleOf(localPlayer)
		show(role, title ~= nil)
		setMenuText(role, title or "")
	end
	-- Fenêtre comme UI_Admin : du groupe des menus (Motion, manette), et le reste de l'UI caché (PanelFocus la connaît par son nom).
	if gui:GetAttribute("ScreenGroup") == nil then
		gui:SetAttribute("ScreenGroup", "Menu")
	end
	if gui:GetAttribute("Focus") == nil then
		gui:SetAttribute("Focus", true)
	end
	return state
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

-- Titres de la semaine relus quand `holder` s'ouvre, si WeeklyList est dedans.
local function askWeekly(ctx: any, holder: Instance?)
	local state: State = ctx.v16
	local ask = state.askWeekly
	if ask ~= nil and holder and Find.path(holder, "WeeklyList") ~= nil then
		ask()
	end
end

local function askShownTitles(ctx: any)
	local titles = Find.path(ctx.gui, TITLES_SECTION)
	if titles and titles:IsA("GuiObject") and titles.Visible then
		askWeekly(ctx, titles)
	end
end

function PanelV16.Opened(ctx: any)
	askShownTitles(ctx)
end

function PanelV16.ShowPage(ctx: any, page: string)
	local state: State = ctx.v16
	local body = Find.path(ctx.gui, "Body") :: Instance
	state.page = page
	for _, name in PAGES do
		show(Find.path(body, name), name == page)
	end
	for _, name in PLAYER_SECTIONS do
		show(Find.path(body, name), page == PLAYER_PAGE and (not state.single or name == state.sub))
	end
	show(Find.path(body, "ForceSection"), page == "GiveSection") -- « My next box » : l'objet choisi dans GIVE
	show(Find.path(ctx.gui, "PlayerSubTabs"), state.single and page == PLAYER_PAGE)
	for name, section in SUB_TABS do
		mark(Find.path(ctx.gui, `PlayerSubTabs.{name}`), section == state.sub)
	end
	local target = TARGET_PAGES[page] == true
	if state.phone then
		for name, own in PAGES do -- « EVENTS » : le nom de l'onglet ouvert
			local label = if own == page then Find.path(ctx.gui, `Tabs.{name}.Label`) else nil
			if label and label:IsA("TextLabel") then
				setText(ctx.gui, "Header.Title", string.upper(label.Text))
			end
		end
		show(Find.path(ctx.gui, "Header.PlayerMenuButton"), target) -- l'un ou l'autre, comme la page Events de Clément
		show(Find.path(ctx.gui, "Header.LiveMenuButton"), not target)
	else
		show(Find.path(ctx.gui, "TargetSection"), target)
	end
	PanelV16.Reset(ctx)
	askShownTitles(ctx)
end

local function over(object: GuiObject, point: Vector3): boolean
	local from, size = object.AbsolutePosition, object.AbsoluteSize
	return point.X >= from.X and point.X <= from.X + size.X and point.Y >= from.Y and point.Y <= from.Y + size.Y
end

-- Mega de GIVE : sa section posée par-dessus la page, ouverte par MegaKindButton, fermée par une autre sorte (ou par
-- Admin/TargetBoosts quand le serveur ne la permet plus).
local function bindMega(ctx: any, section: GuiObject)
	ctx.v16.mega = section
	section.Visible = false
	ctx.connect(section:GetPropertyChangedSignal("Visible"):Connect(function()
		local kinds = ctx.v16.kinds
		if kinds then
			PanelV16.PaintKind(ctx, kinds.buttons, kinds.chosen)
		end
	end))
	local row = Find.path(ctx.gui, "GiveSection.KindRow") :: Instance
	for _, child in row:GetDescendants() do
		if child:IsA("GuiButton") then
			hook(ctx, row, child.Name, function()
				section.Visible = child.Name == MEGA_BUTTON
			end)
		end
	end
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
	local mega = Find.path(gui, "GiveSection.TargetBoostSection")
	if mega and mega:IsA("GuiObject") then
		bindMega(ctx, mega)
	else
		show(Find.path(gui, "KindRow.MegaKindButton"), ctx.megaOn())
		hook(ctx, gui, "KindRow.MegaKindButton", ctx.openMega)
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
					if open then
						askWeekly(ctx, drawer)
					end
				end)
				-- Un appui sur le voile, hors du volet et de son bouton, le referme.
				local dim, panel, opener = drawer:FindFirstChild("Dim"), drawer:FindFirstChild("Fill"), Find.path(gui, button)
				local weekly = drawer:FindFirstChild("WeeklyPanel") -- PlayerMenu : les titres de la semaine, à côté du volet
				if dim and dim:IsA("GuiObject") and panel and panel:IsA("GuiObject") and opener and opener:IsA("GuiObject") then
					ctx.connect(dim.InputBegan:Connect(function(input: InputObject)
						local touch = input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1
						local onWeekly = weekly ~= nil and weekly:IsA("GuiObject") and over(weekly, input.Position)
						if touch and not onWeekly and not over(panel, input.Position) and not over(opener, input.Position) then
							drawer.Visible = false
						end
					end))
				end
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
	end
	if state.single then
		for name, section in SUB_TABS do
			hook(ctx, gui, `PlayerSubTabs.{name}`, function()
				state.sub = section
				PanelV16.ShowPage(ctx, PLAYER_PAGE)
			end)
		end
	end
	PanelV16.Reset(ctx)
end

-- Sorte choisie, ou Mega quand sa section est ouverte ; téléphone : écrite aussi sur KindMenuButton (le volet des sortes est fermé), avec
-- le texte de son propre bouton.
function PanelV16.PaintKind(ctx: any, buttons: { [string]: GuiButton }, chosen: string)
	local state: State = ctx.v16
	state.kinds = { buttons = buttons, chosen = chosen }
	local section = state.mega
	local megaButton = if section then Find.path(ctx.gui, `KindRow.{MEGA_BUTTON}`) else nil
	local megaOpen = section ~= nil and section.Visible and megaButton ~= nil
	for name, button in buttons do
		mark(button, name == chosen and not megaOpen)
	end
	mark(megaButton, megaOpen)
	local shown: Instance? = if megaOpen then megaButton else buttons[chosen]
	local label = if shown then Find.path(shown, "Label") else nil
	if label and label:IsA("TextLabel") then
		setMenuText(Find.path(ctx.gui, "KindMenuButton"), label.Text)
	end
end

------------------------------------------------------------------------------
-- Portée
------------------------------------------------------------------------------

local scopes: { [string]: boolean } = {} -- clé de section → THIS SERVER ; gardé entre deux ouvertures, comme le panneau v5

function PanelV16.Scope(ctx: any, section: Instance, key: string, changed: (() -> ())?): () -> boolean
	if #findAll(section, { "ScopeThisButton", "ScopeAllButton", "ScopeMenuButton" }) == 0 then
		return function(): boolean
			return false -- pas de choix dans cet écran (annonce : « Send to all servers »)
		end
	end
	if scopes[key] == nil then
		scopes[key] = true
	end
	local function choose(here: boolean)
		scopes[key] = here
		mark(Find.path(section, "ScopeThisButton"), here)
		mark(Find.path(section, "ScopeAllButton"), not here)
		setMenuText(Find.path(section, "ScopeMenuButton"), if here then "To: this server" else "To: all servers")
		setMenuText(Find.path(section, "SendAllButton"), if here then "Send to this server" else "Send to all servers") -- annonce
	end
	local function pick(here: boolean)
		choose(here)
		if changed then
			changed()
		end
	end
	hook(ctx, section, "ScopeThisButton", function()
		pick(true)
	end)
	hook(ctx, section, "ScopeAllButton", function()
		pick(false)
	end)
	hook(ctx, section, "ScopeMenuButton", function()
		pick(not scopes[key])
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

function PanelV16.NightLeft(ctx: any): number?
	if Workspace:GetAttribute(NIGHT_PHASE) ~= NIGHT or not ctx.eventShown(DAY, false) then
		return nil
	end
	local endsAt = Workspace:GetAttribute(NIGHT_ENDS_AT)
	return if type(endsAt) == "number" then math.max(0, endsAt - Workspace:GetServerTimeNow()) else 0
end

-- Commande d'un événement, selon la portée choisie sur la page (`all` : tous les serveurs).
local function eventCommand(all: boolean): string
	return if all then "StartEventAll" else "StartEvent"
end

-- Ce qui est en cours sur ce serveur : clé d'EventList → secondes qui restent (0 : sans chrono).
local function runningNow(ctx: any): { [string]: number }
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
	local night = PanelV16.NightLeft(ctx)
	if night ~= nil then
		running[`Event:{NIGHT}`] = night
	end
	return running
end

-- La page Events vise-t-elle tous les serveurs ? (événements : seulement avec Features.AdminEventsAllServers)
local function eventsForAll(): boolean
	return scopes[EVENTS_SECTION] == false and PanelV5.FlagOn("AdminEventsAllServers")
end

-- « Ends every event » : chaque arrêt par la fonction de fin de son service (AdminAbuseService, EventService, Stop du camion, du fourgon et
-- de la Fortune Vault) : ce qui est déjà tombé, porté ou ouvert reste aux joueurs. La nuit n'est pas un événement : elle continue.
function PanelV16.StopAll(ctx: any)
	local orders: { Order } = { { command = "AdminAbuse", text = AdminAbuse.StopId } }
	for _, id in { "Truck", "Van", "Fortune" } do
		local coming = COMING[id]
		if PanelV5.StopIdFor(id) ~= nil or (coming ~= nil and Workspace:GetAttribute(coming) ~= nil and PanelV5.FlagOn("AdminFixes1612")) then
			table.insert(orders, { command = "StartEvent", text = Admin.StopEvents[id] })
		end
	end
	if type(Workspace:GetAttribute(LiveEvents.IdAttribute)) == "string" then
		table.insert(orders, { command = eventCommand(eventsForAll()), text = Admin.StopLiveEvent }) -- en dernier : il peut attendre son délai
	end
	sendAll(ctx, orders)
end

function PanelV16.BindEvents(ctx: any, fill: any, events: { Entry })
	local state: State = ctx.v16
	local section = Find.path(ctx.gui, EVENTS_SECTION) :: Instance
	local paint: () -> ()
	local here = PanelV16.Scope(ctx, section, EVENTS_SECTION, function()
		paint()
	end)
	local entries = eventEntries(events)
	local list = ctx.listOf(section, "EventList.Template")

	local function allowed(entry: EventEntry): boolean
		if entry.Kind == "Event" then
			return ctx.eventShown(entry.Id, eventsForAll())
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

	paint = function()
		local running = runningNow(ctx)
		local live = 0
		for _ in running do
			live += 1
		end
		for index, copy in list.copies do
			local entry = entries[index]
			local left = running[entry.Key]
			copy.Visible = allowed(entry)
			mark(copy, state.selected[entry.Key] == true)
			copy:SetAttribute("Running", left ~= nil)
			-- Au repos, rien : StateLabel et ActionLabel de Clément sont vides, l'anneau et la coche disent le choix.
			setText(copy, "StateLabel", if left == nil then "" elseif left > 0 then `Live {LiveEvents.FormatTimer(left)}` else "Live")
		end
		setMenuText(Find.path(ctx.gui, "LiveMenuButton"), `Live: {live}`)
		if state.phone then
			local count = #chosen()
			setMenuText(Find.path(section, "ClearButton"), if count > 0 then `Clear ({count})` else "Clear")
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
		local other = if key == `Event:{NIGHT}` then DAY elseif key == `Event:{DAY}` then NIGHT else nil
		if other then
			state.selected[`Event:{other}`] = nil
		end
		paint()
	end)
	for index, copy in list.copies do
		paintCard(copy, EVENT_LOOKS[entries[index].Key] or PLAIN)
		local icon = Find.path(copy, "RowIcon")
		if icon and icon:IsA("ImageLabel") and entries[index].Key ~= MODEL_ICON then
			icon.Image = entries[index].Icon or "" -- sans icône connue (Config) : rien, jamais celle d'un autre
		end
	end
	paint()

	-- Puissance : FactorBox tapée, sinon la valeur choisie.
	local factor: number = AdminAbuse.Presets[1]
	local factorBox = ctx.textBox(section, "FactorBox")
	local presets: { Entry } = {}
	for _, preset in AdminAbuse.Presets do
		table.insert(presets, { Id = tostring(preset), Label = factorText(preset) })
	end
	local factors = if state.phone then nil else ctx.listOf(section, "FactorList.Template")
	local function paintFactor()
		local typed = trimmed(factorBox)
		if factors then
			for _, copy in factors.copies do
				mark(copy, typed == "" and tonumber(copy:GetAttribute("EntryId")) == factor)
			end
		end
		setMenuText(Find.path(section, "PowerMenuButton"), `Boost {factorText(factor)}`)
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
			state.selected[entry.Key] = entry.Kind ~= "Event" and allowed(entry)
		end
		paint()
	end)
	hook(ctx, section, "ClearButton", function()
		table.clear(state.selected)
		paint()
	end)

	local function sendChoice(orders: { Order })
		sendAll(ctx, orders)
		table.clear(state.selected) -- sinon le choix d'avant repart avec le suivant
		paint()
	end
	hook(ctx, section, "LaunchEventButton", function()
		local picked = chosen()
		if waiting then
			ctx.setStatus("Still launching the last selection. STOP cancels it.")
			return
		end
		if #picked == 0 then
			ctx.setStatus("Pick one or more events first.")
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
				table.insert(orders, { command = eventCommand(eventsForAll()), text = entry.Id })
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
			sendChoice(orders)
			return
		end
		PanelV16.Confirm(ctx, "ALL SERVERS", `Launch on ALL servers: {table.concat(names, ", ")}?`, function()
			sendChoice(orders)
		end)
	end)
	hook(ctx, section, "StopEventButton", function()
		local running = runningNow(ctx)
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
				table.insert(orders, { command = eventCommand(eventsForAll()), text = Admin.StopLiveEvent })
			elseif entry.Id == NIGHT then
				table.insert(orders, { command = "StartEvent", text = DAY })
			else
				table.insert(orders, { command = "StartEvent", text = Admin.StopEvents[entry.Id] })
			end
		end
		if #orders == 0 then
			ctx.setStatus(if waiting then "Launch cancelled." else "Nothing selected is running.")
			PanelV16.StopPending()
			return
		end
		sendChoice(orders)
	end)

	task.spawn(function()
		while ctx.alive() do
			if ctx.isOpen() then
				paint()
				PanelV16.PaintTitle(ctx)
			end
			task.wait(1)
		end
	end)
end

------------------------------------------------------------------------------
-- Joueurs
------------------------------------------------------------------------------

function PanelV16.PlayerEntries(ctx: any): { Entry }
	local query = string.lower(trimmed(Find.path(ctx.gui, "PlayerSearchBox"))) -- nom affiché, pseudo ou « @pseudo »
	local hasUserLabel = Find.path(ctx.gui, "PlayerList.Template.UserLabel") ~= nil -- « (you) » y est écrit (PaintPlayers)
	local entries: { Entry } = {}
	local function add(player: Player, label: string)
		if query == "" or string.find(string.lower(`{player.DisplayName}\n@{player.Name}`), query, 1, true) ~= nil then
			table.insert(entries, { Id = tostring(player.UserId), Label = label })
		end
	end
	add(localPlayer, if hasUserLabel then localPlayer.DisplayName else `{localPlayer.DisplayName} (you)`)
	for _, player in Players:GetPlayers() do
		if player ~= localPlayer then
			add(player, player.DisplayName)
		end
	end
	return entries
end

local heads: { [number]: string } = {}

local function paintHead(avatar: Instance?, userId: number)
	if avatar == nil or not avatar:IsA("ImageLabel") then
		return
	end
	local image = avatar
	image:SetAttribute("UserId", userId)
	image.Image = heads[userId] or ""
	if heads[userId] == nil then
		task.spawn(function()
			local ok, head = pcall(function(): any
				return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
			end)
			if ok and type(head) == "string" then
				heads[userId] = head
				if image:GetAttribute("UserId") == userId then
					image.Image = head
				end
			end
		end)
	end
end

-- « Bobby has: VIP » : le titre de la cible.
function PanelV16.PaintTitle(ctx: any)
	local label = ctx.v16.samples.Title
	if label then
		local who: Player = ctx.chosen()
		label.Text = `{who.DisplayName} has: {titleOf(who) or "no title"}`
	end
end

-- « Selected: Treasure Chest (Rare, Zone 2) » : le choix de GIVE ; `item` : l'objet de Config/Items, nil pour une autre sorte.
function PanelV16.PaintChoice(ctx: any, name: string?, item: any)
	local label = ctx.v16.samples.Choice
	if label == nil then
		return
	end
	local facts: { string } = {}
	if item then
		local rarity = if Rarities then Rarities.ById[item.Rarity] else nil
		table.insert(facts, if rarity then rarity.DisplayName else item.Rarity)
		if item.Zone then -- un Secret n'a pas de zone
			table.insert(facts, `Zone {item.Zone}`)
		end
	end
	label.Text = if name == nil then "Nothing selected"
		elseif #facts > 0 then `Selected: {name} ({table.concat(facts, ", ")})`
		else `Selected: {name}`
end

function PanelV16.PaintPreview(ctx: any, text: string)
	local label = ctx.v16.samples.Preview
	if label then
		label.Text = text
	end
end

function PanelV16.PaintTarget(ctx: any)
	PanelV16.PaintTitle(ctx)
	local who: Player = ctx.chosen()
	for _, entry in ctx.v16.names do
		local name: string = if entry.label.RichText == true then ctx.richEscape(who.DisplayName) else who.DisplayName
		entry.label.Text = string.gsub(entry.text, SAMPLE_PLAYER, function(): string
			return name
		end)
	end
	paintHead(Find.path(ctx.gui, "PlayerMenuButton.Avatar"), who.UserId)
end

-- Icône d'un rang « en cours » (`id` : celui d'AdminController) : celle de Config, celle du modèle pour CLOVERFALL, sinon rien.
function PanelV16.PaintRunning(copy: Instance, template: Instance, id: string)
	local icon, model = Find.path(copy, "Icon"), Find.path(template, "Icon")
	if icon == nil or model == nil or not icon:IsA("ImageLabel") or not model:IsA("ImageLabel") then
		return
	end
	local boost = AdminAbuse.ById[id]
	local image: string? = if boost then boost.Icon else nil
	if id == AdminAbuse.ThemeStopId then
		local theme = AdminAbuse.ReadTheme(Workspace, Workspace:GetServerTimeNow())
		image = if theme and `Theme:{theme.Theme.Id}` == MODEL_ICON then model.Image else nil
	elseif id == `Event:{Admin.StopLiveEvent}` then
		local pill = LiveEvents.Pills[Workspace:GetAttribute(LiveEvents.IdAttribute) or ""]
		image = if pill then pill.Icon else nil
	end
	icon.Image = image or ""
end

function PanelV16.PaintZones(copies: { GuiButton })
	for _, copy in copies do
		paintCard(copy, ZONE_LOOKS[tostring(copy:GetAttribute("EntryId"))] or PLAIN)
	end
end

-- Cartes de GIVE à la couleur de leur rareté ; `rarityOf(id)` nil (arme, trail, gamepass…) : PLAIN.
function PanelV16.PaintChoices(copies: { GuiButton }, rarityOf: (string) -> string?)
	for _, copy in copies do
		local rarity = rarityOf(tostring(copy:GetAttribute("EntryId")))
		paintCard(copy, if rarity then RARITY_LOOKS[rarity] or PLAIN else PLAIN)
	end
end

function PanelV16.PaintPlayers(copies: { GuiButton })
	for _, copy in copies do
		local userId = tonumber(copy:GetAttribute("EntryId")) or 0
		for _, player in Players:GetPlayers() do
			if player.UserId == userId then
				setText(copy, "UserLabel", if player == localPlayer then `@{player.Name}  (you)` else `@{player.Name}`)
			end
		end
		paintHead(Find.path(copy, "Avatar"), userId)
	end
end

return PanelV16
