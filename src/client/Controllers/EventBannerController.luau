--!strict
-- EventBannerController (client ; vague 51, a167, MAJ 0) : la bannière d'événement live UI_EventBanner de Clément
-- (facultative au contrat, Contract/UI ; noms proposés : Title, Timer, Effect). L'état vient des attributs du
-- Workspace posés par EventService (Config/LiveEvents : LiveEvent = Id du format, LiveEventEndsAt = fin, heure du
-- serveur) : rien n'est envoyé au serveur, rien n'est décidé ici.
--
-- Pendant un événement : écran allumé (Enabled), Title = DisplayName du format, Effect = son effet en une ligne,
-- Timer = temps restant (LiveEvents.FormatTimer : « 29:59 », « 1:05:00 »), refait chaque seconde. Hors événement
-- (ou Id inconnu du client) : écran éteint. Seuls Enabled et les trois textes sont touchés : ni taille, ni
-- position, ni style de Clément (la bannière est en bas ou au milieu de l'écran, jamais en haut).
-- a285 (21/11, L-240 point 3) : la chance du serveur en cours (attributs ServerLuck et ServerLuckEndsAt du Workspace,
-- MonetizationService) se montre dans la même bannière quand aucun événement live n'y est (l'événement passe
-- devant), seulement avec Monetization.ServerLuck.Enabled (SERVER_LUCK) : Title = « SERVER LUCK ×2 », Effect =
-- « Rarer boxes for everyone » (ServerLuck.Banner), Timer = temps restant. Un élément absent : son texte n'est pas
-- écrit, sans erreur ; écran absent : rien.
-- a425 (24/11, L-318 Q2) : le fourgon blindé de la casse du siècle (attributs du Workspace de Config/ArmoredVan,
-- StateAttribute « Soon » ou « Road » et EndsAtAttribute, posés par ArmoredVanService) passe après l'événement live et
-- avant la chance du serveur : Title et Effect de ArmoredVan.Banner[état], Timer = temps jusqu'au départ (Soon) ou
-- jusqu'à sa fuite (Road). Config/ArmoredVan absente (bancs) : rien de plus.
-- L-1045 (Clément 24/12, Features.TopBannerOrder, UI/TopSpace) : si on rallume le fourgon (ArmoredVanBanner), il s'efface tant
-- que RUN!, l'annonce d'un admin ou l'entrée de zone est à l'écran, puis revient, sans entrée. L-1053 (Features.TopAnnounceV4) : avec
-- l'écran UI_EventTop neuf (attribut EventTopV4 du joueur local), plus de fourgon ici.
-- 11/12 (admin abuse, Features.AdminAbuse ; Config/AdminAbuse) : le boost lancé sur tous les serveurs (attributs du
-- Workspace AdminAbuseBoost, AdminAbuseFactor, AdminAbuseEndsAt, posés par AdminAbuseService) se montre dans l'écran
-- facultatif de Clément UI_AdminAbuseBanner (Title « ADMIN ABUSE », Boost « ×3 LUCK », Effect, Timer), allumé à part ;
-- sans lui, dans UI_EventBanner, devant tout le reste (l'événement live revient à la fin du boost). Config/AdminAbuse
-- absente (faux arbre de banc) : rien de plus.
-- 12/12 (Cantin : plusieurs boosts à la fois) : les boosts en cours sont lus par AdminAbuse.ReadActive (attributs
-- AdminAbuseList, AdminAbuseFactor_<Id>, AdminAbuseEndsAt_<Id>). Un seul : comme avant. Plusieurs, jamais deux bannières
-- l'une sur l'autre : dans UI_AdminAbuseBanner, Title = « ADMIN ABUSE », Boost = « 3 BOOSTS », Effect et Timer vides, et
-- un rang par boost (« ×3 LUCK », « 12:34 ») : copies de List.Template de Clément (RowBoost, RowTimer facultatif), sinon
-- le repli du code (AdminAbuseRows, rangs gris lisibles sur téléphone) collé au cadre de la bannière, du côté du milieu
-- de l'écran. Dans UI_EventBanner : Effect = « ×3 LUCK 12:34 · ×2 CASH 5:00 », Timer = le plus proche de la fin.
-- L-791 (Features.AdminAbuseThemes ; AdminAbuse.ReadTheme) : thème en cours = son nom à la place de « ADMIN ABUSE » dans
-- Title (les deux écrans), et sa ligne (Theme.Line) dans Effect de UI_EventBanner quand un seul boost tourne. Le temps reste.
-- L-851 (Features.EventPillsV4 / …Dev, EventPillsController) : allumé, les boosts (admin abuse, événement live, chance du
-- serveur) passent par le ruban et les pastilles de l'autre contrôleur : ici ne reste que le fourgon blindé, et
-- UI_AdminAbuseBanner reste éteint (le carré « SPEED WEEKEND » disparaît). Coupé : tout comme avant.
--
-- API (client) :
--   EventBannerController.GetState() -> { Id: string?, Shown: boolean, Timer: string? }
--       Id = Id du format live, « ServerLuck » pour la chance du serveur, ou « AdminAbuse » (bannière partagée).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local LiveEvents = require(Shared:WaitForChild("Config"):WaitForChild("LiveEvents"))
local Monetization = require(Shared:WaitForChild("Config"):WaitForChild("Monetization"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
-- F-048 : repli signalé en DEV (Shared/FallbackSignal) ; module absent (faux arbres des bancs) : rien.
local FallbackSignal: any = (function(): any
	local module = Shared:FindFirstChild("FallbackSignal")
	return if module then (require :: any)(module) else { On = function() return false end, Report = function() end, Withdraw = function() end }
end)()

export type BannerState = {
	Id: string?,
	Shown: boolean,
	Timer: string?,
}

type Content = { Id: string, Title: string, Effect: string, Remaining: number, Boost: string? }

local SCREEN_NAME: string = LiveEvents.BannerScreen
local REFRESH = 1 -- s entre deux chronos
local LUCK = Monetization.ServerLuck
local LUCK_ID = "ServerLuck"
local VAN_ID = "ArmoredVan" -- a425

-- a425 : Config/ArmoredVan, protégée (absente d'un faux arbre de banc : pas de fourgon dans la bannière).
type VanBanner = { StateAttribute: string, EndsAtAttribute: string, Banner: { [string]: { Title: string, Effect: string } } }
-- L-598 (Clément, 02/12) : le fourgon n'est dans la bannière que si Features.ArmoredVanBanner (partout) ou
-- ArmoredVanBannerDev (jeu DEV, Config/ProductIds.IsDev) est allumé (éteints). Config/Features absente (faux arbre de
-- banc) : comportement d'avant, fourgon montré.
local function vanBannerOn(config: Instance): boolean
	local featuresModule = config:FindFirstChild("Features")
	if featuresModule == nil then
		return true
	end
	local ok, features = pcall(require, featuresModule :: any)
	if not ok or type(features) ~= "table" then
		return false
	end
	if (features :: any).ArmoredVanBanner == true then
		return true
	end
	if (features :: any).ArmoredVanBannerDev ~= true then
		return false
	end
	local ids = config:FindFirstChild("ProductIds")
	if ids == nil then
		return false
	end
	local okIds, result = pcall(require, ids :: any)
	return okIds and type(result) == "table" and (result :: any).IsDev == true
end

local function loadVan(): VanBanner?
	local ok, value = pcall(function(): any
		local config = Shared:FindFirstChild("Config")
		if config == nil or config:FindFirstChild("ArmoredVan") == nil or not vanBannerOn(config) then
			return nil
		end
		return require(Shared:WaitForChild("Config"):WaitForChild("ArmoredVan")) :: any
	end)
	if ok and type(value) == "table" and type(value.Banner) == "table" and type(value.StateAttribute) == "string" then
		return value
	end
	return nil
end
local VAN: VanBanner? = loadVan()

-- 11/12 : Config/AdminAbuse, protégée (absente d'un faux arbre de banc : pas d'admin abuse dans la bannière).
local ABUSE: any = (function(): any
	local ok, value = pcall(function(): any
		local config = Shared:FindFirstChild("Config")
		local module = if config then config:FindFirstChild("AdminAbuse") else nil
		return if module then (require :: any)(module) else nil
	end)
	return if ok and type(value) == "table" and type(value.ById) == "table" then value else nil
end)()
local ABUSE_ID = "AdminAbuse"

-- L-851 : mêmes règles que EventPillsController.On (Features.EventPillsV4, ou …Dev avec ProductIds.IsDev) ; Config absente
-- (faux arbre de banc) : coupé. Relu à chaque appel (LiveFeatures peut changer sans republier).
local function pillsOn(): boolean
	local ok, on = pcall(function(): boolean
		local config = Shared:FindFirstChild("Config")
		if config == nil or config:FindFirstChild("Features") == nil then
			return false
		end
		local features: any = (require :: any)(config:WaitForChild("Features"))
		if features.EventPillsV4 == true then
			return true
		end
		if features.EventPillsV4Dev ~= true or config:FindFirstChild("ProductIds") == nil then
			return false
		end
		local ids: any = (require :: any)(config:WaitForChild("ProductIds"))
		return ids.IsDev == true
	end)
	return ok and on == true
end

local EventBannerController = {}

-- F-074 (Features.HudMaskIntent / …Dev) : Controllers/UI/HudMask, lu au premier besoin s'il est là (banc sans lui :
-- Enabled écrit comme avant).
type HudMaskApi = { Write: (ScreenGui, boolean) -> (), IntentOn: () -> boolean }
local hudMaskApi: HudMaskApi | false | nil = nil

local function hudMask(): HudMaskApi?
	if hudMaskApi == nil then
		hudMaskApi = false
		local ui = script.Parent:FindFirstChild("UI")
		local module = if ui then ui:FindFirstChild("HudMask") else nil
		if module and module:IsA("ModuleScript") then
			local ok, result = pcall(require, module :: any)
			if ok and type(result) == "table" and type((result :: any).Write) == "function" and type((result :: any).IntentOn) == "function" then
				hudMaskApi = result :: any
			end
		end
	end
	return if hudMaskApi then hudMaskApi else nil
end

-- F-074 : allume ou éteint un écran de la bannière par HudMask.Write (interrupteur allumé : pendant un masque, seule
-- l'intention est gardée et rendue à la fin ; coupé : Enabled écrit, comme avant).
local function setEnabled(gui: ScreenGui, on: boolean)
	local mask = hudMask()
	if mask then
		mask.Write(gui, on)
	else
		gui.Enabled = on
	end
end

local function intentOn(): boolean
	local mask = hudMask()
	return mask ~= nil and mask.IntentOn()
end

local shownId: string? = nil
local timerText: string? = nil
local shown = false
local loop: thread? = nil

local function screen(): ScreenGui?
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local gui = if playerGui then playerGui:FindFirstChild(SCREEN_NAME) else nil
	return if gui and gui:IsA("ScreenGui") then gui else nil
end

local function setText(gui: Instance, path: string, text: string)
	local found = Find.path(gui, path)
	if found and found:IsA("TextLabel") then
		found.Text = text
	end
end

local function untilAttribute(name: string): number
	local endsAt = Workspace:GetAttribute(name)
	return if type(endsAt) == "number" then endsAt - Workspace:GetServerTimeNow() else 0
end

-- « ×2 », « ×1.5 ».
local function factorLabel(factor: number): string
	return if factor == math.floor(factor) then string.format("×%d", factor) else string.format("×%.1f", factor)
end

-- 12/12 : les boosts d'admin abuse en cours (attributs d'AdminAbuseService), dans l'ordre de lancement.
local function abuseList(): { any }
	local abuse = ABUSE
	if abuse == nil or type(abuse.ReadActive) ~= "function" then
		return {}
	end
	local ok, list = pcall(abuse.ReadActive, Workspace, Workspace:GetServerTimeNow())
	return if ok and type(list) == "table" then list else {}
end

local function shortOf(running: any): string
	return string.format(running.Boost.Short, (ABUSE :: any).FactorText(running.Factor))
end

-- 11/12 : le boost d'admin abuse en cours ; 12/12 : plusieurs = une ligne par boost dans Effect. nil = aucun.
local function abuseContent(): Content?
	local abuse = ABUSE
	local list = abuseList()
	if abuse == nil or #list == 0 then
		return nil
	end
	if #list == 1 then
		local running = list[1]
		local text = abuse.FactorText(running.Factor)
		return {
			Id = ABUSE_ID,
			Title = tostring(abuse.BannerTitle),
			Effect = string.format(running.Boost.Line, text),
			Remaining = running.Remaining,
			Boost = string.format(running.Boost.Short, text),
		}
	end
	local parts: { string } = {}
	local soonest = math.huge
	for _, running in list do
		table.insert(parts, `{shortOf(running)} {LiveEvents.FormatTimer(running.Remaining)}`)
		soonest = math.min(soonest, running.Remaining)
	end
	return {
		Id = ABUSE_ID,
		Title = tostring(abuse.BannerTitle),
		Effect = table.concat(parts, " · "),
		Remaining = soonest,
		Boost = `{#list} BOOSTS`,
	}
end

-- L-791 (Features.AdminAbuseThemes ; attributs AdminAbuseTheme et AdminAbuseThemeEndsAt d'AdminAbuseService) : thème en
-- cours, sinon nil.
local function abuseTheme(): any
	local abuse = ABUSE
	if abuse == nil or type(abuse.ReadTheme) ~= "function" then
		return nil
	end
	local ok, running = pcall(abuse.ReadTheme, Workspace, Workspace:GetServerTimeNow())
	return if ok and type(running) == "table" then running else nil
end

-- L-791 : titre de la bannière : le nom du thème en cours (« CLOVERFALL »), sinon `title` (« ADMIN ABUSE »).
local function themedTitle(title: string): string
	local running = abuseTheme()
	return if running then tostring(running.Theme.DisplayName) else title
end

local function abuseScreen(): ScreenGui?
	local abuse = ABUSE
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local gui = if abuse and playerGui then playerGui:FindFirstChild(abuse.BannerScreen) else nil
	return if gui and gui:IsA("ScreenGui") then gui else nil
end

-- Ce que la bannière montre : l'admin abuse (sans écran à lui), l'événement live, sinon la chance du serveur ; nil = rien.
local function currentContent(): Content?
	local pills = pillsOn() -- L-851 : boosts dans les pastilles, ici le fourgon seul
	if not pills and abuseScreen() == nil then
		local abuse = abuseContent()
		if abuse then
			local running = abuseTheme() -- L-791 : nom du thème et sa ligne (un seul boost en cours)
			if running then
				abuse.Title = tostring(running.Theme.DisplayName)
				if abuse.Boost ~= nil and not string.find(abuse.Boost, "BOOSTS", 1, true) then
					abuse.Effect = tostring(running.Theme.Line)
				end
			end
			return abuse
		end
	end
	local id = Workspace:GetAttribute(LiveEvents.IdAttribute)
	local format = if type(id) == "string" then LiveEvents.ById[id] else nil
	if format and not pills then
		return { Id = format.Id, Title = format.DisplayName, Effect = format.Effect, Remaining = untilAttribute(LiveEvents.EndsAtAttribute) }
	end
	local van = VAN -- a425 : le fourgon blindé, annoncé ou en route
	if van and Players.LocalPlayer:GetAttribute("EventTopV4") ~= true then -- L-1053 : il s'annonce dans UI_EventTop
		local state = Workspace:GetAttribute(van.StateAttribute)
		local text = if type(state) == "string" then van.Banner[state] else nil
		local left = untilAttribute(van.EndsAtAttribute)
		if text and left > 0 then
			return { Id = VAN_ID, Title = text.Title, Effect = text.Effect, Remaining = left }
		end
	end
	if pills or not LUCK.Enabled then
		return nil
	end
	-- 01/12 (L-583) : la chance du serveur ne compte pas pour un compte restreint ou dont la règle est encore inconnue
	-- (OpenLuck.ServerLuckFor) : pas de bannière qui la promet.
	if Players.LocalPlayer:GetAttribute("PaidRandomItems") ~= "allowed" then
		return nil
	end
	local factor = Workspace:GetAttribute(LUCK.Attribute)
	local left = untilAttribute(LUCK.EndsAtAttribute)
	if type(factor) ~= "number" or factor ~= factor or factor <= 1 or left <= 0 then
		return nil
	end
	return {
		Id = LUCK_ID,
		Title = string.format(LUCK.Banner.Title, factorLabel(factor)),
		Effect = LUCK.Banner.Effect,
		Remaining = left,
	}
end

-- 12/12 : rangs de la liste des boosts (plusieurs à la fois) dans UI_AdminAbuseBanner.
local ROWS_NAME = "AdminAbuseRows" -- repli du code (sans List.Template de Clément)
local ROW_HEIGHT = 28 -- px : lisible sur téléphone
local ROW_GAP = 4
local rows: { GuiObject } = {}
local rowsTemplate: GuiObject? = nil -- List.Template de Clément, ou nil (repli)

local function clearRows()
	for _, row in rows do
		row:Destroy()
	end
	table.clear(rows)
end

-- Cadre du repli : collé au cadre de la bannière (le parent de Boost), du côté du milieu de l'écran (au-dessous si la
-- bannière est dans la moitié haute, au-dessus sinon) ; hors d'un cadre qui coupe ses enfants.
local function fallbackRows(gui: ScreenGui): Frame
	local existing = gui:FindFirstChild(ROWS_NAME, true)
	if existing and existing:IsA("Frame") then
		return existing
	end
	local label = Find.path(gui, "Boost")
	local anchor: GuiObject? = nil
	if label and label.Parent and label.Parent:IsA("GuiObject") then
		anchor = label.Parent :: GuiObject
	elseif label and label:IsA("GuiObject") then
		anchor = label :: GuiObject
	end
	while anchor and anchor.ClipsDescendants and anchor.Parent and anchor.Parent:IsA("GuiObject") do
		anchor = anchor.Parent :: GuiObject
	end
	local frame = Instance.new("Frame")
	frame.Name = ROWS_NAME
	frame.BackgroundTransparency = 1
	frame.AutomaticSize = Enum.AutomaticSize.Y
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, ROW_GAP)
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = frame
	if anchor then
		local center = anchor.AbsolutePosition.Y + anchor.AbsoluteSize.Y / 2
		local lower = center > gui.AbsoluteSize.Y / 2
		frame.Size = UDim2.new(1, 0, 0, 0)
		frame.AnchorPoint = Vector2.new(0, if lower then 1 else 0)
		frame.Position = if lower then UDim2.new(0, 0, 0, -ROW_GAP) else UDim2.new(0, 0, 1, ROW_GAP)
		frame.ZIndex = anchor.ZIndex + 1
		frame.Parent = anchor
	else
		frame.Size = UDim2.new(0.4, 0, 0, 0)
		frame.AnchorPoint = Vector2.new(0.5, 1)
		frame.Position = UDim2.new(0.5, 0, 0.8, 0)
		frame.Parent = gui
	end
	return frame
end

local function fallbackRow(parent: Instance): GuiObject
	local row = Instance.new("TextLabel")
	row.Size = UDim2.new(1, 0, 0, ROW_HEIGHT)
	row.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	row.BackgroundTransparency = 0.35
	row.TextColor3 = Color3.fromRGB(255, 255, 255)
	row.Font = Enum.Font.GothamBold
	row.TextScaled = true
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = 22
	limit.MinTextSize = 12
	limit.Parent = row
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = row
	row.Parent = parent
	return row
end

-- Un rang par boost : copies de List.Template de Clément (RowBoost, RowTimer), sinon le repli du code.
local function showRows(gui: ScreenGui, list: { any })
	local found = Find.path(gui, "List.Template")
	local template: GuiObject? = if found and found:IsA("GuiObject") then found :: GuiObject else nil
	if template ~= rowsTemplate or (#rows > 0 and not rows[1]:IsDescendantOf(gui)) then -- autre modèle, écran recréé
		clearRows()
		rowsTemplate = template
	end
	if template then
		template.Visible = false
	end
	while #rows > #list do
		(table.remove(rows) :: GuiObject):Destroy()
	end
	while #rows < #list do
		local row: GuiObject
		if template then
			row = template:Clone()
			row.Parent = template.Parent
		else
			FallbackSignal.Report("EventBannerRow", "élément List.Template manquant : lignes grises du code", `PlayerGui.{SCREEN_NAME}.List.Template`)
			row = fallbackRow(fallbackRows(gui))
		end
		row.Name = `Row_{#rows + 1}`
		row.LayoutOrder = #rows + 1
		row.Visible = true
		table.insert(rows, row)
	end
	for index, running in list do
		local row = rows[index]
		local short = shortOf(running)
		local timer = LiveEvents.FormatTimer(running.Remaining)
		local boostLabel = if template then Find.path(row, "RowBoost") else row
		local timerLabel = if template then Find.path(row, "RowTimer") else nil
		local both = timerLabel == nil or not timerLabel:IsA("TextLabel")
		if boostLabel and boostLabel:IsA("TextLabel") then
			boostLabel.Text = if both then `{short}  {timer}` else short
		end
		if not both then
			(timerLabel :: TextLabel).Text = timer
		end
	end
end

-- 11/12 : UI_AdminAbuseBanner de Clément (Title, Boost, Timer, Effect) ; vrai tant qu'il montre un boost. 12/12 :
-- plusieurs boosts = un rang par boost (showRows).
local function refreshAbuse(): boolean
	local gui = abuseScreen()
	if gui == nil then
		clearRows()
		return false
	end
	if pillsOn() then -- L-851
		clearRows()
		setEnabled(gui, false) -- F-074
		return false
	end
	local list = abuseList()
	local abuse = ABUSE :: any
	if #list == 0 then
		clearRows()
		setEnabled(gui, false) -- F-074
		return false
	end
	setText(gui, "Title", themedTitle(tostring(abuse.BannerTitle))) -- L-791 : nom du thème en cours
	if #list == 1 then
		clearRows()
		local content = abuseContent() :: Content
		setText(gui, "Boost", content.Boost or "")
		setText(gui, "Effect", content.Effect)
		setText(gui, "Timer", LiveEvents.FormatTimer(content.Remaining))
	else
		setText(gui, "Boost", `{#list} BOOSTS`)
		setText(gui, "Effect", "")
		setText(gui, "Timer", "")
		showRows(gui, list)
	end
	setEnabled(gui, true) -- F-074
	return true
end

-- L-1045 : Controllers/UI/TopSpace ; absent (bancs) : nil.
local function topSpace(): any
	local ok, api = pcall(function(): any
		return require((script.Parent :: any).UI:FindFirstChild("TopSpace")) :: any
	end)
	return if ok and type(api) == "table" then api else nil
end

-- Écran à jour (allumé, textes) ; renvoie vrai tant qu'il y a quelque chose à montrer.
local function refresh(): boolean
	local abuseShown = refreshAbuse()
	local content = currentContent()
	local gui = screen()
	if content == nil then
		shownId, timerText, shown = nil, nil, false
		if gui then
			setEnabled(gui, false) -- F-074
		end
		return abuseShown
	end
	shownId = content.Id
	timerText = LiveEvents.FormatTimer(content.Remaining)
	shown = gui ~= nil
	if gui then
		setText(gui, "Title", content.Title)
		setText(gui, "Effect", content.Effect)
		setText(gui, "Timer", timerText :: string)
		local space: any = if content.Id == VAN_ID then topSpace() else nil
		setEnabled(gui, space == nil or space.Banner() == nil) -- F-074 ; L-1045
	end
	return true
end

local function onChanged()
	if not refresh() or loop ~= nil then
		return
	end
	loop = task.spawn(function()
		while refresh() do
			task.wait(REFRESH)
		end
		loop = nil
	end)
end

function EventBannerController.GetState(): BannerState
	return { Id = shownId, Shown = shown, Timer = timerText }
end

-- Retour testeur n°3 (05/12, Features.EventBannerResync / …Dev) : HudMask remet à la fin d'une poursuite la valeur
-- d'avant (allumée) d'un écran que ce contrôleur a éteint pendant le masque, avec l'ancien texte et un chrono figé.
-- Écran rallumé par un autre code : on revoit tout de suite ce qu'il y a à montrer (rien : il se recoupe).
-- F-074 : retiré avec Features.HudMaskIntent allumé (le masque rend alors l'extinction faite par refresh pendant le masque).
local function resyncOn(): boolean
	local ok, on = pcall(function(): boolean
		local config = Shared:FindFirstChild("Config")
		if config == nil or config:FindFirstChild("Features") == nil or config:FindFirstChild("ProductIds") == nil then
			return false -- faux arbre d'un banc : comme avant
		end
		local features: any = require(Shared:WaitForChild("Config"):WaitForChild("Features")) :: any
		local ids: any = require(Shared:WaitForChild("Config"):WaitForChild("ProductIds")) :: any
		return features.EventBannerResync == true or (features.EventBannerResyncDev == true and ids.IsDev == true)
	end)
	return ok and on == true
end
local function watchScreen(gui: Instance)
	if gui.Name ~= SCREEN_NAME or not gui:IsA("ScreenGui") then
		return
	end
	local screenGui = gui :: ScreenGui
	screenGui:GetPropertyChangedSignal("Enabled"):Connect(function()
		if screenGui.Enabled and resyncOn() and not intentOn() then
			onChanged()
		end
	end)
end

function EventBannerController.Start()
	pcall(function() -- protégé : un faux PlayerGui de banc n'a pas toujours ces signaux
		local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if playerGui then
			for _, child in playerGui:GetChildren() do
				watchScreen(child)
			end
			playerGui.ChildAdded:Connect(watchScreen) -- copie neuve de l'écran (ResetOnSpawn)
		end
	end)
	Workspace:GetAttributeChangedSignal(LiveEvents.IdAttribute):Connect(onChanged)
	Workspace:GetAttributeChangedSignal(LiveEvents.EndsAtAttribute):Connect(onChanged)
	if VAN then
		Workspace:GetAttributeChangedSignal((VAN :: VanBanner).StateAttribute):Connect(onChanged)
		Workspace:GetAttributeChangedSignal((VAN :: VanBanner).EndsAtAttribute):Connect(onChanged)
		local space = topSpace()
		if space then
			task.spawn(space.OnChange, onChanged) -- L-1045
		end
	end
	if LUCK.Enabled then
		Workspace:GetAttributeChangedSignal(LUCK.Attribute):Connect(onChanged)
		Workspace:GetAttributeChangedSignal(LUCK.EndsAtAttribute):Connect(onChanged)
	end
	local abuse = ABUSE
	if abuse then -- 11/12 : admin abuse ; 12/12 : liste, facteur et fin de chaque boost
		Workspace.AttributeChanged:Connect(function(name: string)
			if name == abuse.ListAttribute or string.sub(name, 1, #abuse.FactorPrefix) == abuse.FactorPrefix or string.sub(name, 1, #abuse.EndsAtPrefix) == abuse.EndsAtPrefix or (abuse.ThemeAttribute ~= nil and (name == abuse.ThemeAttribute or name == abuse.ThemeEndsAtAttribute)) then
				onChanged()
			end
		end)
	end
	onChanged()
end

return EventBannerController
