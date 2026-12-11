--!strict
-- AdminController (vague 29, liaison L-108 point 4 ; client) : le panel admin, écran UI_Admin et bouton
-- UI_HUD.AdminButton de Clément (docs/claude/notes/ui-admin.md). Le serveur (AdminService) décide de tout : qui est
-- admin, chaque commande et chaque argument. Ce contrôleur n'envoie que des Id et des nombres (remote
-- AdminCommand, Config/Admin) et affiche la réponse (AdminResult) dans Root.StatusLabel.
--
--   - AdminButton (caché par Clément) : montré seulement quand le serveur a posé l'attribut IsAdmin = true sur le
--     joueur ; il ouvre et ferme UI_Admin (UI/Motion, groupe ScreenGroup « Menu », Motion.SetCloser). Attribut
--     retiré : bouton caché, écran fermé. Vague 38 (L-135 point 3) : caché aussi tant qu'un autre écran le demande
--     (SetHidden ; PawnShopController pendant le dialogue UI_PawnShop.Dialog, qui passait dessus), remontré ensuite.
--   - Listes (PlayerList, ChoiceList, MutationList, EventList, ZoneList) : une copie du Template caché par entrée,
--     EntryName = le texte, Selected allumé sur l'entrée choisie ; entrées de Shared/AdminLists (Config), joueurs
--     de Players (tenus à jour pendant que l'écran existe).
--   - TargetSection : le joueur choisi est la cible de toutes les actions ; soi-même par défaut (TargetLabel
--     « Target: you »). Joueur parti : retour à soi.
--   - StatsSection et BaseSection : le nombre tapé dans la boîte (« 1.5M », « 2B », « 10,000 » acceptés) part
--     avec la commande du bouton (GiveCash, GiveSpeed, SetTreadmill, SetShopLevel, SetRayons ; GiveStrength et SetBench
--     retirés avec le banc, rééquilibrage v2).
--   - GiveSection : KindRow choisit la sorte (Selected allumé), SearchBox filtre ChoiceList, MutationTitle et
--     MutationList ne sont montrés que pour un objet ; GiveButton envoie GiveItem, GiveBox, GiveAura, GiveTrail,
--     GivePotion ou GiveGamepass.
--   - EventList : un clic lance l'événement (StartEvent) ; ZoneList : un clic téléporte la cible (Teleport).
--   - ResetProfileButton : premier clic, StatusLabel « Click again to confirm » ; second clic dans les
--     RESET_WINDOW s, ResetProfile part avec le mot de confirmation.
--   - ForceSection (a527, Cantin 28/11) : ForceButton envoie ForceNextUnbox avec l'objet et la mutation choisis dans
--     GiveSection (sorte Item) et le poids tapé dans WeightBox (« 10000 », « 10K ») ; ClearButton efface le choix.
--     Absente de l'écran : un repli gris est construit sous GiveSection (seul ajout du code dans l'écran de Clément).
--   - RollSection (Cantin 06/12, Features.UnboxItemRoll ; jeu DEV ou Studio seulement) : RollNaturalButton,
--     RollNormalButton, RollFeintButton posent la variante du défilement d'objets de tes ouvertures (Reveal/RollChoice,
--     local, décoratif, rien n'est envoyé au serveur). Absente : un repli gris construit sous ForceSection.
--   - ContextBar (Cantin 10/12, Features.AdminProdSafety ; attributs AdminEnv et AdminProdRules posés par le serveur) :
--     EnvLabel (« Game: PROD », dit par le serveur), ScopeLabel (« This server · N players »), TargetNameLabel
--     (« Target: @pseudo ») et TargetAvatar (Players:GetUserThumbnailAsync). Absent : un repli gris construit ici, en
--     bas de l'écran. Règles de la PROD en vigueur : les boutons des commandes que le serveur refuserait sont cachés
--     (Visible rendu quand les règles tombent). Attributs absents (interrupteur coupé) : rien ne change.
-- Ce qui est touché dans l'écran de Clément : Enabled, Visible de AdminButton, des Selected, de MutationTitle /
-- MutationList et des copies de Template, les textes de StatusLabel, TargetLabel et EntryName. Écran recréé
-- (ResetOnSpawn) : rebranché, fermé.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Admin = require(Shared:WaitForChild("Config"):WaitForChild("Admin"))
local AdminLists = require(Shared:WaitForChild("AdminLists"))
local LiveEvents = require(Shared:WaitForChild("Config"):WaitForChild("LiveEvents")) -- 10/12 : événements permis en PROD
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local Motion = require(script.Parent:WaitForChild("UI"):WaitForChild("Motion"))

type Entry = AdminLists.Entry

-- Une liste de l'écran : son Template et les copies posées.
type List = {
	template: GuiButton,
	copies: { GuiButton },
}

type Screen = {
	gui: ScreenGui,
	connections: { RBXScriptConnection },
	status: TextLabel?,
	targetLabel: TextLabel?,
	chipLabel: TextLabel?, -- 11/12 : pastille de l'en-tête (Header.TargetChip.TargetChipLabel), visible sur tous les onglets
	players: List?,
	choices: List?,
	mutations: List?,
	mutationTitle: GuiObject?,
	search: TextBox?,
	kindButtons: { [string]: GuiButton },
	resetLabel: TextLabel?,
	resetText: string?,
	-- Cantin (10/12, AdminProdSafety) : bandeau de contexte, liste des événements, éléments cachés par les règles de la
	-- PROD (avec leur Visible d'avant, rendu quand les règles tombent).
	bar: Bar?,
	events: List?,
	ruleHidden: { [GuiObject]: boolean },
}

-- Bandeau de contexte (ContextBar de Clément, sinon le repli gris construit ici).
type Bar = {
	frame: GuiObject,
	env: TextLabel?,
	scope: TextLabel?,
	target: TextLabel?,
	avatar: ImageLabel?,
}

local SCREEN = "UI_Admin"
local HUD = "UI_HUD"
local HUD_BUTTON = "AdminButton"
local ADMIN_ATTRIBUTE = "IsAdmin"
local RESET_WINDOW = 5 -- V0 : secondes pour le second clic de ResetProfileButton

-- Sortes de GiveSection : bouton de KindRow, liste de AdminLists, commande.
local KINDS: { { button: string, list: string, command: string } } = {
	{ button = "ItemKindButton", list = "Items", command = "GiveItem" },
	-- Vague 52 (a170) : GiveBox donne un objet de la rareté choisie, libre (a158 : plus de colis) ; nom du bouton gardé.
	{ button = "BoxKindButton", list = "Boxes", command = "GiveBox" },
	{ button = "AuraKindButton", list = "Auras", command = "GiveAura" },
	{ button = "TrailKindButton", list = "Trails", command = "GiveTrail" },
	{ button = "PotionKindButton", list = "Potions", command = "GivePotion" },
	{ button = "GamepassKindButton", list = "Gamepasses", command = "GiveGamepass" },
}

-- Boutons des lignes : boîte lue, commande envoyée.
local ROWS: { { button: string, box: string, command: string } } = {
	{ button = "GiveCashButton", box = "CashBox", command = "GiveCash" },
	{ button = "GiveSpeedButton", box = "SpeedBox", command = "GiveSpeed" },
	{ button = "SetTreadmillButton", box = "TreadmillBox", command = "SetTreadmill" },
	{ button = "SetShopLevelButton", box = "ShopLevelBox", command = "SetShopLevel" },
	{ button = "SetRayonsButton", box = "RayonsBox", command = "SetRayons" },
}

local SUFFIXES: { [string]: number } = { k = 1e3, m = 1e6, b = 1e9, t = 1e12 }

local IS_STUDIO = RunService:IsStudio()

local AdminController = {}

local localPlayer = Players.LocalPlayer
local net: any = nil
local screen: Screen? = nil
local isOpen = false
local target: Player? = nil -- nil = soi
local kindIndex = 1
local choiceId: string? = nil
local mutationId = ""
local resetArmedAt: number? = nil
local hudButton: GuiButton? = nil
local hiddenBy: { [string]: boolean } = {} -- vague 38 : écrans qui cachent AdminButton (SetHidden)
local reported: { [string]: boolean } = {}

local function reportOnce(key: string, message: string)
	if IS_STUDIO and not reported[key] then
		reported[key] = true
		warn(message)
	end
end

local function isAdmin(): boolean
	return localPlayer:GetAttribute(ADMIN_ATTRIBUTE) == true
end

-- « 1.5M » → 1 500 000 ; nil si illisible.
function AdminController.ParseNumber(text: string): number?
	local clean = string.lower((string.gsub(text, "[%s,_%$]", "")))
	local digits, suffix = string.match(clean, "^([%d%.]+)(%a?)$")
	local value = if digits then tonumber(digits) else nil
	if value == nil then
		return nil
	end
	if suffix ~= nil and suffix ~= "" then
		local factor = SUFFIXES[suffix]
		if factor == nil then
			return nil
		end
		value *= factor
	end
	return value
end

------------------------------------------------------------------------------
-- Statut et envoi
------------------------------------------------------------------------------

local function setStatus(text: string)
	local current = screen
	local label = if current then current.status else nil
	if label then
		label.Text = text
	end
end

-- 11/12 (bug Cantin : la pastille du haut restait sur « Target: You ») : le texte de la cible, le même partout
-- (TargetLabel, pastille d'en-tête). Soi : « Target: You » ; sinon « Target: <DisplayName> (@Name) ».
local function targetText(chosen: Player?): string
	if chosen == nil or chosen == localPlayer then
		return "Target: You"
	end
	return `Target: {chosen.DisplayName} (@{chosen.Name})`
end

local refreshPlayers: (Screen) -> ()

local function targetOrNil(): Player?
	local chosen = target
	if chosen ~= nil and chosen.Parent == Players and chosen ~= localPlayer then
		return chosen
	end
	return nil
end

------------------------------------------------------------------------------
-- Sûreté en PROD (Cantin, 10/12 ; Features.AdminProdSafety, Config/Admin.ProdSafety) : le serveur pose sur l'admin
-- l'environnement (EnvAttribute, texte) et les règles de la PROD (RulesAttribute) ; le client ne fait que les montrer
-- (bandeau) et cacher les boutons que le serveur refuserait. Attributs absents (interrupteur coupé) : rien ne change.
------------------------------------------------------------------------------

local SAFETY = Admin.ProdSafety
local BAR_HEIGHT = 40 -- V0 : hauteur du repli gris du bandeau (px)
local AVATAR_SIZE = 36 -- V0 : côté de l'avatar du repli (px)

local function contextEnv(): string?
	local env = localPlayer:GetAttribute(SAFETY.EnvAttribute)
	return if type(env) == "string" then env else nil
end

local function prodRules(): boolean
	return localPlayer:GetAttribute(SAFETY.RulesAttribute) == true
end

-- Ce que le serveur permettrait en PROD (pour l'affichage seulement : le serveur reste seul juge).
local function prodAllows(commandId: string, text: string?): boolean
	if table.find(SAFETY.Allowed, commandId) == nil then
		return false
	end
	if commandId == "StartEvent" then
		-- 11/12 (AdminWorldEventsOnline) : événements du monde permis, liste posée par le serveur sur l admin.
		local online = localPlayer:GetAttribute((Admin :: any).OnlineEventsAttribute or "AdminOnlineEvents")
		local listed = text ~= nil and type(online) == "string" and table.find(string.split(online, ","), text) ~= nil
		return text ~= nil and (text == Admin.StopLiveEvent or LiveEvents.ById[text] ~= nil or listed)
	end
	return true
end

local function labelIn(root: Instance, name: string): TextLabel?
	local found = Find.path(root, name)
	return if found and found:IsA("TextLabel") then found :: TextLabel else nil
end

-- ContextBar de Clément (EnvLabel, ScopeLabel, TargetNameLabel, TargetAvatar), sinon un repli gris construit ici, en bas
-- de l'écran (au-dessus du reste de UI_Admin), aux mêmes noms.
local function contextBar(gui: ScreenGui): Bar
	local existing = Find.path(gui, "ContextBar")
	if existing and existing:IsA("GuiObject") then
		local avatar = Find.path(existing, "TargetAvatar")
		return {
			frame = existing :: GuiObject,
			env = labelIn(existing, "EnvLabel"),
			scope = labelIn(existing, "ScopeLabel"),
			target = labelIn(existing, "TargetNameLabel"),
			avatar = if avatar and avatar:IsA("ImageLabel") then avatar :: ImageLabel else nil,
		}
	end
	local frame = Instance.new("Frame")
	frame.Name = "ContextBar"
	frame.AnchorPoint = Vector2.new(0.5, 1)
	frame.Position = UDim2.new(0.5, 0, 1, -8)
	frame.Size = UDim2.new(0.6, 0, 0, BAR_HEIGHT)
	frame.ZIndex = 10
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Padding = UDim.new(0.01, 0)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = frame
	local avatar = Instance.new("ImageLabel")
	avatar.Name = "TargetAvatar"
	avatar.Size = UDim2.new(0, AVATAR_SIZE, 0, AVATAR_SIZE)
	avatar.LayoutOrder = 1
	avatar.ZIndex = 10
	avatar.Parent = frame
	local function label(name: string, order: number): TextLabel
		local made = Instance.new("TextLabel")
		made.Name = name
		made.Size = UDim2.new(0.3, 0, 1, 0)
		made.LayoutOrder = order
		made.TextScaled = true
		made.BackgroundTransparency = 1
		made.ZIndex = 10
		made.Text = ""
		made.Parent = frame
		return made
	end
	local bar: Bar = {
		frame = frame,
		env = label("EnvLabel", 2),
		scope = label("ScopeLabel", 3),
		target = label("TargetNameLabel", 4),
		avatar = avatar,
	}
	frame.Parent = gui
	return bar
end

local thumbnails: { [number]: string } = {}

local function updateBar(current: Screen)
	local env = contextEnv()
	local bar = current.bar
	if env == nil then
		-- Interrupteur coupé : pas de bandeau (celui de Clément, s'il existe, est caché).
		local frame = if bar then bar.frame else Find.path(current.gui, "ContextBar")
		if frame and frame:IsA("GuiObject") then
			frame.Visible = false
		end
		return
	end
	if bar == nil then
		bar = contextBar(current.gui)
		current.bar = bar
	end
	local shown = bar :: Bar
	shown.frame.Visible = true
	if shown.env then
		shown.env.Text = `Game: {env}`
	end
	local count = #Players:GetPlayers()
	if shown.scope then
		shown.scope.Text = `This server · {count} player{if count == 1 then "" else "s"}`
	end
	local chosen = targetOrNil() or localPlayer
	if shown.target then
		shown.target.Text = targetText(chosen)
	end
	local avatar = shown.avatar
	if avatar then
		local userId = chosen.UserId
		local cached = thumbnails[userId]
		avatar.Image = cached or ""
		if cached == nil then
			task.spawn(function()
				local ok, image = pcall(function(): any
					return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
				end)
				if ok and type(image) == "string" then
					thumbnails[userId] = image
					if (targetOrNil() or localPlayer).UserId == userId then
						avatar.Image = image
					end
				end
			end)
		end
	end
end

local refreshChoices: (Screen) -> ()

-- Cache (PROD) ou rend (sinon) un élément selon les règles ; garde son Visible d'avant.
local function ruleHide(current: Screen, object: Instance?, hide: boolean)
	if object == nil or not object:IsA("GuiObject") then
		return
	end
	local gui = object :: GuiObject
	local saved = current.ruleHidden[gui]
	if hide then
		if saved == nil then
			current.ruleHidden[gui] = gui.Visible
		end
		gui.Visible = false
	elseif saved ~= nil then
		current.ruleHidden[gui] = nil
		gui.Visible = saved
	end
end

local function applyRules(current: Screen)
	local rules = prodRules()
	local gui = current.gui
	for _, row in ROWS do
		ruleHide(current, Find.path(gui, row.button), rules and not prodAllows(row.command))
	end
	for _, info in KINDS do
		ruleHide(current, current.kindButtons[info.button], rules and not prodAllows(info.command))
	end
	ruleHide(current, Find.path(gui, "ResetProfileButton"), rules and not prodAllows("ResetProfile"))
	ruleHide(current, Find.path(gui, "ForceSection.ForceButton"), rules and not prodAllows("ForceNextUnbox"))
	ruleHide(current, Find.path(gui, "ForceSection.ClearButton"), rules and not prodAllows("ForceNextUnbox"))
	local events = current.events
	if events then
		for _, copy in events.copies do
			local id = copy:GetAttribute("EntryId")
			ruleHide(current, copy, rules and not prodAllows("StartEvent", if type(id) == "string" then id else nil))
		end
	end
	-- Sorte de GiveSection refusée en PROD : retour à la première sorte permise.
	if rules and not prodAllows(KINDS[kindIndex].command) then
		for index, info in KINDS do
			if prodAllows(info.command) then
				kindIndex = index
				choiceId = nil
				refreshChoices(current)
				break
			end
		end
	end
end

local function send(commandId: string, value: number?, text: string?, text2: string?)
	if net == nil then
		setStatus("Admin remote unavailable.")
		return
	end
	local command = Admin.ById[commandId]
	local who = if command and command.Target then targetOrNil() else nil
	if command and command.Target and target ~= nil and who == nil then
		-- Cible choisie mais partie : ne jamais retomber sur soi sans le dire.
		target = nil
		if screen then
			refreshPlayers(screen)
		end
		setStatus("Target left the server. Back to You.")
		return
	end
	setStatus(Admin.Messages.Sent)
	net.Client.AdminCommand:Fire(commandId, who, value, text, text2)
end

------------------------------------------------------------------------------
-- Listes
------------------------------------------------------------------------------

local function listOf(gui: Instance, path: string): List?
	local found = Find.path(gui, path)
	if found == nil or not found:IsA("GuiButton") then
		reportOnce(`list:{path}`, `[Admin] {SCREEN}.{path} introuvable ou pas un bouton : liste vide`)
		return nil
	end
	local template = found :: GuiButton
	template.Visible = false
	return { template = template, copies = {} }
end

local function setSelected(button: GuiButton, on: boolean)
	local selected = button:FindFirstChild("Selected", true)
	if selected and selected:IsA("GuiObject") then
		(selected :: GuiObject).Visible = on
	end
end

-- Remplace les copies de `list` par une par entrée ; `isChosen(id)` allume Selected ; `onClick(id)`.
local function fill(current: Screen, list: List?, entries: { Entry }, isChosen: (string) -> boolean, onClick: (string) -> ())
	if list == nil then
		return
	end
	for _, copy in list.copies do
		copy:Destroy()
	end
	table.clear(list.copies)
	for index, entry in entries do
		local copy = list.template:Clone()
		copy.Name = `Entry_{index}`
		copy.LayoutOrder = index
		local label = copy:FindFirstChild("EntryName", true)
		if label and (label:IsA("TextLabel") or label:IsA("TextButton")) then
			(label :: any).Text = entry.Label
		end
		setSelected(copy, isChosen(entry.Id))
		copy:SetAttribute("EntryId", entry.Id)
		copy.Visible = true
		copy.Parent = list.template.Parent
		table.insert(current.connections, Motion.Activated(copy):Connect(function()
			onClick(entry.Id)
		end))
		table.insert(list.copies, copy)
	end
end

local function repaintSelection(list: List?, isChosen: (string) -> boolean)
	if list == nil then
		return
	end
	for _, copy in list.copies do
		local id = copy:GetAttribute("EntryId")
		setSelected(copy, type(id) == "string" and isChosen(id))
	end
end

local function chooseTarget(current: Screen, id: string)
	local userId = tonumber(id)
	local chosen: Player? = nil
	for _, player in Players:GetPlayers() do
		if player.UserId == userId then
			chosen = player
		end
	end
	target = if chosen == localPlayer then nil else chosen
	refreshPlayers(current)
end

refreshPlayers = function(current: Screen)
	local chosen = targetOrNil()
	target = chosen
	local text = targetText(chosen)
	if current.targetLabel then
		current.targetLabel.Text = text
	end
	if current.chipLabel then
		current.chipLabel.Text = text
	end
	local entries: { Entry } = { { Id = tostring(localPlayer.UserId), Label = `{localPlayer.Name} (you)` } }
	for _, player in Players:GetPlayers() do
		if player ~= localPlayer then
			table.insert(entries, { Id = tostring(player.UserId), Label = player.Name })
		end
	end
	local selectedId = tostring(if chosen then chosen.UserId else localPlayer.UserId)
	fill(current, current.players, entries, function(id: string): boolean
		return id == selectedId
	end, function(id: string)
		chooseTarget(current, id)
	end)
	updateBar(current) -- 10/12 : cible et nombre de joueurs du bandeau
end

refreshChoices = function(current: Screen)
	local kind = KINDS[kindIndex]
	for index, info in KINDS do
		local button = current.kindButtons[info.button]
		if button then
			setSelected(button, index == kindIndex)
		end
	end
	local isItem = kind.list == "Items"
	if current.mutationTitle then
		(current.mutationTitle :: GuiObject).Visible = isItem
	end
	local mutationFrame = if current.mutations then current.mutations.template.Parent else nil
	if mutationFrame and mutationFrame:IsA("GuiObject") then
		mutationFrame.Visible = isItem
	end
	local query = string.lower(if current.search then current.search.Text else "")
	local entries: { Entry } = {}
	for _, entry in AdminLists.Entries(kind.list) do
		if query == "" or string.find(string.lower(entry.Label), query, 1, true) or string.find(string.lower(entry.Id), query, 1, true) then
			table.insert(entries, entry)
		end
	end
	local function isChosen(id: string): boolean
		return id == choiceId
	end
	fill(current, current.choices, entries, isChosen, function(id: string)
		choiceId = id
		repaintSelection(current.choices, isChosen)
	end)
end

------------------------------------------------------------------------------
-- Écran
------------------------------------------------------------------------------

local function close()
	isOpen = false
	local current = screen
	if current then
		Motion.Close(current.gui)
	end
end

local function onActivated(current: Screen, path: string, handler: () -> ())
	local found = Find.path(current.gui, path)
	if found == nil or not found:IsA("GuiButton") then
		reportOnce(`button:{path}`, `[Admin] {SCREEN}.{path} introuvable ou pas un bouton : pas branché`)
		return
	end
	table.insert(current.connections, Motion.Activated(found :: GuiButton):Connect(function()
		handler()
	end))
end

local function textBox(gui: Instance, name: string): TextBox?
	local found = Find.path(gui, name)
	return if found and found:IsA("TextBox") then found :: TextBox else nil
end

-- a527 : ForceSection de Clément, sinon un repli gris construit ici (une fois par écran), juste après GiveSection :
-- WeightBox, ForceButton, ClearButton (contrat : Contract/UI, éléments facultatifs). nil sans GiveSection où le poser.
local function forceSection(gui: ScreenGui): Instance?
	local existing = Find.path(gui, "ForceSection")
	if existing then
		return existing
	end
	local give = Find.path(gui, "GiveSection")
	local parent = if give then give.Parent else nil
	if give == nil or parent == nil or not give:IsA("GuiObject") then
		reportOnce("force", `[Admin] {SCREEN}.GiveSection introuvable : ForceSection pas construite`)
		return nil
	end
	local section = Instance.new("Frame")
	section.Name = "ForceSection"
	section.BackgroundTransparency = 1
	section.Size = UDim2.new(1, 0, 0, 0)
	section.AutomaticSize = Enum.AutomaticSize.Y
	section.LayoutOrder = (give :: GuiObject).LayoutOrder + 1
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.Padding = UDim.new(0.02, 0)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = section
	local function cell(class: string, name: string, text: string, order: number): GuiObject
		local object = Instance.new(class :: any) :: any
		object.Name = name
		object.Size = UDim2.new(0.3, 0, 0, 44) -- 44 px : hauteur minimale d'un bouton sur téléphone
		object.LayoutOrder = order
		object.TextScaled = true
		object.Text = text
		object.Parent = section
		return object
	end
	local box = cell("TextBox", "WeightBox", "", 1) :: any
	box.PlaceholderText = "kg (10000, 10K)"
	box.ClearTextOnFocus = false
	cell("TextButton", "ForceButton", "Force next box", 2)
	cell("TextButton", "ClearButton", "Clear", 3)
	section.Parent = parent
	return section
end

-- Cantin 06/12 (Features.UnboxItemRoll, aperçu) : variante du défilement d'objets imposée aux ouvertures de l'admin
-- (Reveal/RollChoice, purement local et décoratif : ni remote, ni argent, ni tirage, ni résultat). Seulement dans le jeu
-- DEV (Config/ProductIds.IsDev, jeu TEST compris) ou en Studio, interrupteur allumé. Boutons : variante, texte.
local ROLL_MODES: { { button: string, mode: string, text: string } } = {
	{ button = "RollNaturalButton", mode = "Natural", text = "Roll: natural" },
	{ button = "RollNormalButton", mode = "Normal", text = "Roll: normal" },
	{ button = "RollFeintButton", mode = "Feint", text = "Roll: feint" },
}

local function rollChoice(): any
	local folder = script.Parent:FindFirstChild("Reveal")
	local module = if folder then folder:FindFirstChild("RollChoice") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end

local function rollAllowed(): boolean
	local ok, on = pcall(function(): boolean
		local config = Shared:WaitForChild("Config")
		local Features = require(config:WaitForChild("Features")) :: any
		local ProductIds = require(config:WaitForChild("ProductIds")) :: any
		local dev = ProductIds.IsDev == true
		if not (dev or IS_STUDIO) then
			return false
		end
		return Features.UnboxItemRoll == true or (Features.UnboxItemRollDev == true and dev)
	end)
	return ok and on == true
end

-- RollSection de Clément, sinon un repli gris construit ici (une fois par écran), juste après ForceSection (ou
-- GiveSection). nil hors DEV et Studio, interrupteur coupé, ou sans section où la poser.
local function rollSection(gui: ScreenGui): Instance?
	if not rollAllowed() then
		return nil
	end
	local existing = Find.path(gui, "RollSection")
	if existing then
		return existing
	end
	local after = Find.path(gui, "ForceSection") or Find.path(gui, "GiveSection")
	local parent = if after then after.Parent else nil
	if after == nil or parent == nil or not after:IsA("GuiObject") then
		reportOnce("roll", `[Admin] {SCREEN}.ForceSection introuvable : RollSection pas construite`)
		return nil
	end
	local section = Instance.new("Frame")
	section.Name = "RollSection"
	section.BackgroundTransparency = 1
	section.Size = UDim2.new(1, 0, 0, 0)
	section.AutomaticSize = Enum.AutomaticSize.Y
	section.LayoutOrder = (after :: GuiObject).LayoutOrder + 1
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.Padding = UDim.new(0.02, 0)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = section
	for order, info in ROLL_MODES do
		local button = Instance.new("TextButton")
		button.Name = info.button
		button.Size = UDim2.new(0.3, 0, 0, 44) -- 44 px : hauteur minimale d'un bouton sur téléphone
		button.LayoutOrder = order
		button.TextScaled = true
		button.Text = info.text
		button.Parent = section
	end
	section.Parent = parent
	return section
end

-- Onglets de gauche (Root.Tabs, Clément) : chaque bouton porte l'attribut Page = nom d'une section de Root.Body ; un clic
-- n'affiche que cette section. Sans onglets, tout reste visible. ForceSection et RollSection (construites par le code)
-- suivent la page de GiveSection. Page par défaut : le premier onglet dans l'ordre de la liste.
local function bindTabs(current: Screen, gui: ScreenGui)
	local tabs = Find.path(gui, "Tabs")
	local body = Find.path(gui, "Body")
	if tabs == nil or body == nil then
		return
	end
	local buttons: { GuiButton } = {}
	for _, child in tabs:GetChildren() do
		if child:IsA("GuiButton") and type(child:GetAttribute("Page")) == "string" then
			table.insert(buttons, child)
		end
	end
	table.sort(buttons, function(a: GuiButton, b: GuiButton): boolean
		return a.LayoutOrder < b.LayoutOrder
	end)
	local function show(page: string)
		for _, section in body:GetChildren() do
			if section:IsA("GuiObject") then
				local name = section.Name
				local own = if name == "ForceSection" or name == "RollSection" then "GiveSection" else name
				section.Visible = own == page
			end
		end
		for _, button in buttons do
			local on = button:GetAttribute("Page") == page
			button:SetAttribute("Selected", on)
			setSelected(button, on)
		end
		if body:IsA("ScrollingFrame") then
			body.CanvasPosition = Vector2.zero
		end
	end
	for _, button in buttons do
		table.insert(current.connections, Motion.Activated(button):Connect(function()
			show(button:GetAttribute("Page") :: string)
		end))
	end
	if #buttons > 0 then
		show(buttons[1]:GetAttribute("Page") :: string)
	end
end

local function bind(gui: ScreenGui)
	local old = screen
	if old then
		for _, connection in old.connections do
			connection:Disconnect()
		end
	end
	isOpen = false
	resetArmedAt = nil
	gui.Enabled = false -- fermé jusqu'au bouton du HUD
	Motion.SetCloser(gui, close)

	local status = Find.path(gui, "StatusLabel")
	local targetLabel = Find.path(gui, "TargetLabel")
	local chipLabel = Find.path(gui, "TargetChipLabel")
	local mutationTitle = Find.path(gui, "MutationTitle")
	local resetButton = Find.path(gui, "ResetProfileButton")
	local resetLabel = if resetButton then resetButton:FindFirstChild("Label", true) else nil
	local current: Screen = {
		gui = gui,
		connections = {},
		status = if status and status:IsA("TextLabel") then status :: TextLabel else nil,
		targetLabel = if targetLabel and targetLabel:IsA("TextLabel") then targetLabel :: TextLabel else nil,
		chipLabel = if chipLabel and chipLabel:IsA("TextLabel") then chipLabel :: TextLabel else nil,
		players = listOf(gui, "PlayerList.Template"),
		choices = listOf(gui, "ChoiceList.Template"),
		mutations = listOf(gui, "MutationList.Template"),
		mutationTitle = if mutationTitle and mutationTitle:IsA("GuiObject") then mutationTitle :: GuiObject else nil,
		search = textBox(gui, "SearchBox"),
		kindButtons = {},
		resetLabel = if resetLabel and resetLabel:IsA("TextLabel") then resetLabel :: TextLabel else nil,
		resetText = nil,
		bar = nil,
		events = nil,
		ruleHidden = {},
	}
	current.resetText = if current.resetLabel then current.resetLabel.Text else nil
	screen = current
	setStatus(Admin.Messages.Ready)

	onActivated(current, "CloseButton", close)

	for _, row in ROWS do
		local box = textBox(gui, row.box)
		onActivated(current, row.button, function()
			local value = if box then AdminController.ParseNumber(box.Text) else nil
			if value == nil then
				setStatus("Type a number first.")
				return
			end
			send(row.command, value)
		end)
	end

	for index, info in KINDS do
		local found = Find.path(gui, info.button)
		if found and found:IsA("GuiButton") then
			current.kindButtons[info.button] = found :: GuiButton
			table.insert(current.connections, Motion.Activated(found :: GuiButton):Connect(function()
				if kindIndex ~= index then
					kindIndex = index
					choiceId = nil
					refreshChoices(current)
				end
			end))
		else
			reportOnce(`kind:{info.button}`, `[Admin] {SCREEN}.{info.button} introuvable : sorte pas branchée`)
		end
	end
	local search = current.search
	if search then
		table.insert(current.connections, search:GetPropertyChangedSignal("Text"):Connect(function()
			refreshChoices(current)
		end))
	end
	local function mutationChosen(id: string): boolean
		return id == mutationId
	end
	fill(current, current.mutations, AdminLists.Entries("Mutations"), mutationChosen, function(id: string)
		mutationId = id
		repaintSelection(current.mutations, mutationChosen)
	end)
	onActivated(current, "GiveButton", function()
		local kind = KINDS[kindIndex]
		local chosen = choiceId
		if chosen == nil then
			setStatus("Pick something to give first.")
			return
		end
		if kind.list == "Items" and mutationId ~= "" then
			send(kind.command, nil, chosen, mutationId)
		else
			send(kind.command, nil, chosen)
		end
	end)

	-- a527 : ForceSection (prochain colis de l'admin) : objet et mutation choisis dans GiveSection (sorte Item).
	local force = forceSection(gui)
	local weightBox = if force then textBox(force, "WeightBox") else nil
	onActivated(current, "ForceSection.ForceButton", function()
		local chosen = choiceId
		if KINDS[kindIndex].list ~= "Items" or chosen == nil then
			setStatus("Pick an item in Give first.")
			return
		end
		local kg = if weightBox then AdminController.ParseNumber(weightBox.Text) else nil
		if kg == nil then
			setStatus("Type a weight first (10000, 10K).")
			return
		end
		send("ForceNextUnbox", kg, chosen, if mutationId ~= "" then mutationId else nil)
	end)
	onActivated(current, "ForceSection.ClearButton", function()
		send("ForceNextUnbox", nil, Admin.ForceClear)
	end)

	-- Cantin 06/12 (UnboxItemRoll) : RollSection, variante du défilement de tes prochaines ouvertures (choix local, gardé
	-- jusqu'au suivant).
	if rollSection(gui) then
		for _, info in ROLL_MODES do
			onActivated(current, `RollSection.{info.button}`, function()
				local choice = rollChoice()
				if choice and choice.Set(info.mode) then
					setStatus(`Unbox roll: {info.mode} (your next openings)`)
				else
					setStatus("Unbox roll unavailable.")
				end
			end)
		end
	end

	bindTabs(current, gui)

	current.events = listOf(gui, "EventList.Template")
	fill(current, current.events, AdminLists.Entries("Events"), function(_id: string): boolean
		return false
	end, function(id: string)
		send("StartEvent", nil, id)
	end)
	fill(current, listOf(gui, "ZoneList.Template"), AdminLists.Entries("Zones"), function(_id: string): boolean
		return false
	end, function(id: string)
		send("Teleport", tonumber(id))
	end)

	onActivated(current, "ResetProfileButton", function()
		local now = os.clock()
		local armed = resetArmedAt
		if armed ~= nil and now - armed <= RESET_WINDOW then
			resetArmedAt = nil
			if current.resetLabel and current.resetText then
				current.resetLabel.Text = current.resetText
			end
			send("ResetProfile", nil, Admin.ResetConfirm)
			return
		end
		resetArmedAt = now
		setStatus(Admin.Messages.ConfirmReset)
		if current.resetLabel then
			current.resetLabel.Text = Admin.Messages.ConfirmReset
		end
		task.delay(RESET_WINDOW, function()
			if resetArmedAt == now then
				resetArmedAt = nil
				if current.resetLabel and current.resetText then
					current.resetLabel.Text = current.resetText
				end
			end
		end)
	end)

	table.insert(current.connections, Players.PlayerAdded:Connect(function()
		refreshPlayers(current)
	end))
	table.insert(current.connections, Players.PlayerRemoving:Connect(function(player: Player)
		if player == target then
			target = nil
			setStatus(`{player.Name} left the server. Target is back to You.`)
		end
		task.defer(refreshPlayers, current)
	end))
	refreshPlayers(current)
	refreshChoices(current)
	applyRules(current) -- 10/12 (AdminProdSafety) : boutons refusés en PROD cachés
end

local function open()
	if not isAdmin() then
		return
	end
	local current = screen
	if current == nil or current.gui.Parent == nil then
		local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
		local found = if playerGui then playerGui:FindFirstChild(SCREEN) else nil
		if found == nil or not found:IsA("ScreenGui") then
			reportOnce("screen", `[Admin] écran {SCREEN} absent de PlayerGui : le panel ne s'ouvre pas`)
			return
		end
		bind(found :: ScreenGui)
		current = screen
	end
	if current == nil then
		return
	end
	isOpen = true
	refreshPlayers(current)
	Motion.Open(current.gui)
end

local function toggleScreen()
	if isOpen then
		close()
	else
		open()
	end
end

local function showButton()
	local button = hudButton
	if button then
		button.Visible = isAdmin() and next(hiddenBy) == nil
	end
	if not isAdmin() and isOpen then
		close()
	end
end

-- Vague 38 (L-135 point 3) : `reason` (ex. « PawnShop ») cache AdminButton tant qu'il le demande ; le bouton revient
-- quand plus aucun écran ne le cache (et seulement pour un admin). Le panel ouvert reste ouvert.
function AdminController.SetHidden(reason: string, hidden: boolean)
	if hidden then
		hiddenBy[reason] = true
	else
		hiddenBy[reason] = nil
	end
	showButton()
end

local function bindHud(gui: Instance)
	local found = Find.path(gui, HUD_BUTTON)
	if found == nil or not found:IsA("GuiButton") then
		reportOnce("hud", `[Admin] {HUD}.{HUD_BUTTON} introuvable ou pas un bouton : le panel ne s'ouvre pas`)
		return
	end
	local button = found :: GuiButton
	if hudButton == button then
		return
	end
	hudButton = button
	Motion.Activated(button):Connect(toggleScreen)
	showButton()
end

------------------------------------------------------------------------------

function AdminController.Start()
	local ok, result = pcall(function()
		return require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
	end)
	if ok then
		net = result
		net.Client.AdminResult:Connect(function(_commandId: string, _ok: boolean, message: string)
			setStatus(message)
		end)
	end
	localPlayer:GetAttributeChangedSignal(ADMIN_ATTRIBUTE):Connect(showButton)
	-- Cantin (10/12, AdminProdSafety) : environnement ou règles changés par le serveur (simulation posée ou retirée).
	local function onContext()
		local current = screen
		if current then
			updateBar(current)
			applyRules(current)
		end
	end
	localPlayer:GetAttributeChangedSignal(SAFETY.EnvAttribute):Connect(onContext)
	localPlayer:GetAttributeChangedSignal(SAFETY.RulesAttribute):Connect(onContext)

	local playerGui = localPlayer:WaitForChild("PlayerGui")
	playerGui.ChildAdded:Connect(function(child: Instance)
		if not child:IsA("ScreenGui") then
			return
		end
		if child.Name == SCREEN then
			bind(child :: ScreenGui)
		elseif child.Name == HUD then
			bindHud(child)
		end
	end)
	local existing = playerGui:FindFirstChild(SCREEN)
	if existing and existing:IsA("ScreenGui") then
		bind(existing :: ScreenGui)
	end
	local hud = playerGui:FindFirstChild(HUD)
	if hud and hud:IsA("ScreenGui") then
		bindHud(hud)
	end
end

return AdminController
