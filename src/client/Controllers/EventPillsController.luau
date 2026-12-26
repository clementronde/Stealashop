--!strict
-- EventPillsController (client ; L-851, Clément 13/12, UI-016 v4 validée ; Features.EventPillsV4 / EventPillsV4Dev) : à
-- chaque boost en cours (admin abuse, événement live, chance du serveur), un RUBAN sans fond en haut (« ×2 LUCK 6 MIN », de
-- la couleur de l'événement, contour noir, 10 s, puis il s'efface) et une PASTILLE en bas à droite (la vraie icône, ×N blanc à
-- contour noir en bas à droite) avec sa BULLE au survol (PC) ou au toucher (téléphone) : nom, ligne `Line`, « 5:42 LEFT ».
-- Police Montserrat Heavy à contour noir. Rien n'est envoyé au serveur, rien n'est décidé ici : l'état vient des attributs
-- du Workspace (AdminAbuseService, EventService, MonetizationService), comme EventBannerController.
--
-- Lot G du 16/12 (F-043 ; Features.EventPillsF2R / …Dev) : si l'écran de Clément UI_EventPills_F2R (Figma vers Roblox, dans
-- PlayerGui) est là et complet, l'écran de jeu en est un CLONE : Pill_*, Ribbon et Bubble sont clonés tels quels (tailles,
-- dégradés, contours, polices) ; le code n'écrit que les textes (nom, ligne, ×N, temps), l'image de l'icône, la visibilité et
-- l'ordre. Aucune écriture de Size, Position, couleur ni UIStroke sur un clone ; le Catalogue de la maquette est retiré du clone.
-- L'écran construit ci-dessous reste le REPLI : interrupteur coupé, écran absent ou incomplet. Coupé : exactement comme avant.
--
-- Écran construit par le code (Clément l'autorise ; sa version Studio reprendrait les mêmes noms) : UI_EventPills
--   Ribbon (Frame, liste) > Ribbon_<Clé> (TextLabel, un par boost)
--   Pills (Frame, liste) > Pill_<Clé> (Frame) > Icon (ImageLabel) ou Glyph (TextLabel de repli), FactorLabel (TextLabel,
--     « ×2 », absent si le boost n'a pas de ×N), Hit (TextButton transparent : survol, toucher), Bubble (Frame) > BubbleName,
--     BubbleLine, BubbleTimer (TextLabel).
-- Clé = « Live_<Id> », « ServerLuck » ou « Abuse_<Id du boost> ». Allumé : EventBannerController ne montre plus que le
-- fourgon blindé dans UI_EventBanner (le carré « SPEED WEEKEND » disparaît) et laisse UI_AdminAbuseBanner éteint.
--
-- L-875 (Features.BoostPillsAll / …Dev, indépendant d'EventPillsV4) : chaque boost acheté qui dure (Config/LiveEvents.
-- BoostPills : Sleeping Guards, ×3 Luck, ×2 Luck du cadeau, ×2 Cash et ×2 Speed de 30 min) a sa pastille « Boost_<Nom> » tant
-- que son heure de fin (attribut du Workspace ou du joueur local) n'est pas passée ; un rachat qui repousse la fin = un
-- nouveau ruban et la même pastille, au nouveau temps. Coupé : aucune pastille de boost.
-- L-851, fin (Features.EventPillsV4Finish / …Dev) : icônes de Clément (LiveEvents.PillSources : Decal nommé sous
-- ReplicatedStorage/Assets, ou Icon de « Pill_<Clé> » dans son écran converti UI_EventPills_F2R) à la place des signes de
-- repli, et sur PC les tailles du téléphone (pastilles, ruban, bulle). Coupé : comme avant.
-- Cantin 17/12 (Features.TopAnnounceQueue / …Dev) : le ruban attend son tour dans la file du haut (Controllers/UI/TopSlot),
-- partagée avec les annonces d'UI_Announce et des admins : un ruban à la fois, RIBBON_SECONDS s chacun puis son fondu ; un
-- boost fini avant son tour n'a plus de ruban (V0). Les pastilles n'attendent pas. Coupé : comme avant.
-- L-1030 (Features.EventTop / …Dev) : tant que l'attribut EventTopOn du joueur local est vrai (posé par EventTopController), événements et
-- boosts à durée passent par UI_EventTop : ici, ni ruban ni pastille pour eux. Les bonus permanents (amis, VIP, ×N Cash, ×N Speed ; Cantin
-- 23/12) gardent leurs pastilles en bas à droite, sans le ×2 argent à durée. Attribut retiré : comme avant.
-- L-1050 point 10 (Clément 25/12 ; Features.EventDisplay) : avec UI_EventTop aussi, toutes les pastilles restent en bas à droite
-- (événements, boosts et ×2 argent à durée compris), sans ruban : l'annonce du haut le remplace. Coupé : la ligne L-1030.
-- L-980 (Features.PadFixes2412) : à la manette, la bulle s'ouvre quand la pastille est choisie et se ferme quand elle ne l'est plus.
-- L-1053 (Clément 25/12, Features.TopAnnounceV4) : avec son écran UI_EventTop neuf (Follow, appelé par EventTopController), une seule
-- pastille par événement, la plus à droite, avec son temps écrit dessous (« 4:32 », « 1h ») : thème (ses boosts sont dedans), événement
-- live, boost d'admin, camion, fourgon, coffre ; image : son emblème dans Looks. Elle ne vient qu'une fois son annonce finie, quand son
-- emblème arrive. Les boosts et les bonus du joueur se rangent à sa gauche ; au téléphone trois cases en tout, à gauche du bouton de
-- saut (UI/HudDevice.EventCell), puis « +N », dont la bulle donne les noms. Écran d'avant, ou coupé : rien de tout ça.
--
-- L-1057 (Clément 25/12, Features.MomentSounds) : le ruban d'un événement (admin, événement live) part avec le son « un événement
-- commence » (EventTop/StartSound), un seul pour tous les boosts lancés ensemble.
--
-- API (client) :
--   EventPillsController.On() -> boolean                       interrupteur lu à chaque appel
--   EventPillsController.ImageOf(key) -> string?               image de la pastille d'un événement live (« Live_ItemRain »)
--   EventPillsController.BoostsOn() -> boolean                 L-875 : Features.BoostPillsAll (ou …Dev en DEV)
--   EventPillsController.Collect(workspace, now, luckAllowed, options?) -> { Entry }   pure : boosts en cours, dans l'ordre ;
--       options : { Events: boolean? (faux : sans événements ni admin abuse), Player: Instance? (boosts achetés de ce
--       joueur et du serveur ; nil : aucun), Finish: boolean? (sources d'icônes de Clément) }
--   EventPillsController.RibbonText(entry) -> string           « ×2 LUCK 6 MIN »
--   EventPillsController.DurationText(seconds) -> string       « 6 MIN », « 45 S », « 1 H 30 »
--   EventPillsController.GetState() -> { Ribbons: { string }, Pills: { string }, Open: string? }
--   EventPillsController.Follow(source: Source?)               L-1053 : d'où viennent les événements ; nil : comme avant
--   EventPillsController.Refresh()                             L-1053 : à revoir tout de suite
--   EventPillsController.Cell(key) -> GuiObject?               L-1053 : l'icône de cette pastille, à sa place ; nil : pas de case
--   EventPillsController.Land(key)                             L-1053 : l'emblème est arrivé : petit rebond, puis le temps

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local LiveEvents = require(Shared:WaitForChild("Config"):WaitForChild("LiveEvents"))
local Monetization = require(Shared:WaitForChild("Config"):WaitForChild("Monetization"))
-- F-048 : repli signalé en DEV (Shared/FallbackSignal) ; module absent (faux arbres des bancs) : rien.
local FallbackSignal: any = (function(): any
	local module = Shared:FindFirstChild("FallbackSignal")
	return if module then (require :: any)(module) else { On = function() return false end, Report = function() end, Withdraw = function() end }
end)()

export type Entry = {
	Key: string,
	Name: string, -- bulle : nom (le thème en cours pour un boost de thème)
	Line: string, -- bulle : l'effet
	Short: string, -- ruban : « LUCK »
	Factor: string?, -- « ×2 », absent = pas de ×N
	Color: string, -- « #RRGGBB »
	Icon: string?,
	Glyph: string?,
	Sources: { string }?, -- L-851 fin, L-875 : icônes de Clément à essayer avant Icon et Glyph
	EndsAt: number,
	Remaining: number,
	Sig: string, -- change quand le boost est relancé (autre facteur ou autre fin) : nouveau ruban
	Event: boolean?, -- L-1053 : son temps est écrit dessous
	Empty: boolean?, -- L-1053 : sa case est gardée, son emblème arrive
	Look: any?, -- L-1053 : l'image de Looks à recopier
	Lock: any?, -- Features.TutoGiftShown : le cadenas de Looks, recopié tel quel sur la case du cadeau
}

-- L-1053 : voir pillSource (EventTopController).
-- Gift : le cadeau du tuto (Features.TutoGiftShown), à gauche des événements.
type Extra = { Key: string, Name: string, Line: string, EndsAt: number, Gift: boolean? }
export type Source = {
	Collect: () -> ({ Extra }, { [string]: boolean }),
	State: (key: string) -> string?,
	Look: (key: string) -> any,
}

local RIBBON_SECONDS = 10
local FADE_SECONDS = 0.45 -- fondu du ruban qui part (écran construit par le code) ; file du haut : attendu avant la suite
local REFRESH = 1
local YELLOW = "#FFD23F"
local LUCK = Monetization.ServerLuck

-- Config/AdminAbuse, protégée (absente d'un faux arbre de banc : pas d'admin abuse).
local ABUSE: any = (function(): any
	local ok, value = pcall(function(): any
		local config = Shared:FindFirstChild("Config")
		local module = if config then config:FindFirstChild("AdminAbuse") else nil
		return if module then (require :: any)(module) else nil
	end)
	return if ok and type(value) == "table" and type(value.ById) == "table" then value else nil
end)()

local EventPillsController = {}

-- Interrupteur `name` : Features[name], ou Features[name .. "Dev"] dans le jeu DEV (ProductIds.IsDev). Config absente (faux
-- arbre de banc) : coupé, comme avant.
local function switchOn(name: string): boolean
	local ok, on = pcall(function(): boolean
		local config = Shared:FindFirstChild("Config")
		if config == nil or config:FindFirstChild("Features") == nil then
			return false
		end
		local features: any = (require :: any)(config:WaitForChild("Features"))
		if features[name] == true then
			return true
		end
		if features[name .. "Dev"] ~= true or config:FindFirstChild("ProductIds") == nil then
			return false
		end
		local ids: any = (require :: any)(config:WaitForChild("ProductIds"))
		return ids.IsDev == true
	end)
	return ok and on == true
end

function EventPillsController.On(): boolean
	return switchOn("EventPillsV4")
end

function EventPillsController.BoostsOn(): boolean
	return switchOn("BoostPillsAll")
end

-- Lot G du 16/12 (L-929 point 2 ; Features.HudFixes1612) : les bonus de BottomRow (HudMenuController.BonusList) sont aussi des
-- pastilles, sans ruban : « Bonus_Friend », « Bonus_Vip », « Bonus_Cash », « Bonus_Training » (textes et images :
-- Config/HudFixes1612.Bonus). Coupé : aucune pastille de bonus.
function EventPillsController.BonusOn(): boolean
	return switchOn("HudFixes1612")
end

-- Lot G du 16/12 (F-043) : pastilles clonées depuis UI_EventPills_F2R (repli : l'écran construit par le code).
function EventPillsController.F2ROn(): boolean
	return switchOn("EventPillsF2R")
end

local function finishOn(): boolean
	return switchOn("EventPillsV4Finish")
end

-- L-851, 18/12 (Features.EventPillsFix851 / …Dev) : bulle du repli lisible, et repli remplacé par l'écran de Clément dès qu'il
-- arrive dans PlayerGui. Coupé : comme avant.
local function fix851On(): boolean
	return switchOn("EventPillsFix851")
end

local function finite(value: any): number?
	return if type(value) == "number" and value == value and value > -math.huge and value < math.huge then value else nil
end

local function factorLabel(factor: number): string
	return if factor == math.floor(factor) then string.format("×%d", factor) else string.format("×%.1f", factor)
end

function EventPillsController.DurationText(seconds: number): string
	if seconds < 60 then
		return string.format("%d S", math.max(1, math.round(seconds)))
	end
	local minutes = math.round(seconds / 60)
	if minutes < 60 then
		return `{minutes} MIN`
	end
	local hours, rest = minutes // 60, minutes % 60
	return if rest == 0 then `{hours} H` else `{hours} H {rest}`
end

function EventPillsController.RibbonText(entry: Entry): string
	local duration = EventPillsController.DurationText(entry.Remaining)
	return if entry.Factor then `{entry.Factor} {entry.Short} {duration}` else `{entry.Short} {duration}`
end

-- L-875 : boosts achetés en cours (LiveEvents.BoostPills), ajoutés à `list` dans l'ordre de la liste.
local function collectBoosts(list: { Entry }, workspace: Instance, player: Instance, now: number)
	for _, boost in LiveEvents.BoostPills do
		local holder = if boost.Holder == "Workspace" then workspace else player
		local endsAt = finite(holder:GetAttribute(boost.EndsAt))
		local factor: string? = boost.Factor
		local raw: number? = nil
		if boost.FactorAttribute then
			raw = finite(holder:GetAttribute(boost.FactorAttribute))
			factor = if raw and raw > 1 then factorLabel(raw) else nil
		end
		if endsAt and endsAt > now and (boost.FactorAttribute == nil or factor ~= nil) then
			table.insert(list, {
				Key = boost.Key,
				Name = string.format(boost.Name, factor or ""),
				Line = string.upper(boost.Line),
				Short = boost.Short,
				Factor = factor,
				Color = boost.Color,
				Icon = boost.Icon,
				Glyph = boost.Glyph,
				Sources = boost.Sources,
				EndsAt = endsAt,
				Remaining = endsAt - now,
				Sig = `{raw or factor or ""}|{math.floor(endsAt)}`,
			})
		end
	end
end

-- Lot G : pastilles des bonus permanents (ou du boost ×2 argent, avec son temps restant) à la suite de `list`.
local function collectBonuses(list: { Entry }, now: number)
	pcall(function()
		local hudMenu = script.Parent:FindFirstChild("HudMenuController")
		local api: any = if hudMenu and hudMenu:IsA("ModuleScript") then require(hudMenu) else nil
		local look: any = ((require :: any)(Shared:WaitForChild("Config"):WaitForChild("HudFixes1612")) :: any).Bonus
		if api == nil or type(api.BonusList) ~= "function" then
			return
		end
		local bonusList: { any } = (api.BonusList :: any)(now)
		for _, bonus: any in bonusList do
			local cfg: any = look[bonus.Key]
			local factor: string = (string.gsub(bonus.Amount, "^x", "×"))
			local seconds: number? = if type(bonus.Seconds) == "number" and bonus.Seconds > 0 then bonus.Seconds else nil
			table.insert(list, {
				Key = `Bonus_{bonus.Key}`,
				Name = string.format(cfg.Name, factor),
				Line = string.upper(cfg.Line),
				Short = cfg.Name,
				Factor = factor,
				Color = cfg.Color,
				Icon = (cfg.Icon or bonus.Image) :: string?,
				Glyph = cfg.Glyph,
				Sources = cfg.Sources :: { string }?,
				EndsAt = if seconds then now + seconds else math.huge,
				Remaining = seconds or math.huge,
				Sig = factor,
			})
		end
	end)
end

-- L-851 fin : sources d'icônes de Clément d'une pastille d'événement (LiveEvents.PillSources), avec son image de secours.
local function withSources(entry: Entry, finish: boolean): Entry
	local extra = if finish then LiveEvents.PillSources[entry.Key] else nil
	if extra then
		entry.Sources = extra.Sources
		if extra.Icon then
			entry.Icon = extra.Icon
		end
	end
	return entry
end

-- Les boosts en cours, dans l'ordre : événement live, chance du serveur, boosts d'admin abuse (ordre de lancement), puis
-- les boosts achetés (L-875).
export type CollectOptions = { Events: boolean?, Player: Instance?, Finish: boolean? }

function EventPillsController.Collect(workspace: Instance, now: number, luckAllowed: boolean, options: CollectOptions?): { Entry }
	local list: { Entry } = {}
	local events = options == nil or options.Events ~= false
	local finish = options ~= nil and options.Finish == true
	local player = if options then options.Player else nil
	if not events then
		if player then
			collectBoosts(list, workspace, player, now)
		end
		return list
	end
	-- Événement live (EventService).
	local id = workspace:GetAttribute(LiveEvents.IdAttribute)
	local format = if type(id) == "string" then LiveEvents.ById[id] else nil
	local pill = if format then LiveEvents.Pills[format.Id] else nil
	local endsAt = finite(workspace:GetAttribute(LiveEvents.EndsAtAttribute))
	if format and pill and endsAt and endsAt > now then
		table.insert(list, withSources({
			Key = `Live_{format.Id}`,
			Name = format.DisplayName,
			Line = format.Effect,
			Short = pill.Short,
			Factor = pill.Factor,
			Color = pill.Color,
			Icon = pill.Icon,
			Glyph = pill.Glyph,
			EndsAt = endsAt,
			Remaining = endsAt - now,
			Sig = tostring(math.floor(endsAt)),
		}, finish))
	end
	-- Chance du serveur (MonetizationService), pas pour un compte restreint (L-583).
	local luck = LiveEvents.Pills.ServerLuck
	local luckFactor = finite(workspace:GetAttribute(LUCK.Attribute))
	local luckEnds = finite(workspace:GetAttribute(LUCK.EndsAtAttribute))
	if LUCK.Enabled and luckAllowed and luck and luckFactor and luckEnds and luckFactor > 1 and luckEnds > now then
		table.insert(list, {
			Key = "ServerLuck",
			Name = "SERVER LUCK",
			Line = string.upper(LUCK.Banner.Effect),
			Short = luck.Short,
			Factor = factorLabel(luckFactor),
			Color = luck.Color,
			Icon = luck.Icon,
			Glyph = luck.Glyph,
			EndsAt = luckEnds,
			Remaining = luckEnds - now,
			Sig = `{luckFactor}|{math.floor(luckEnds)}`,
		})
	end
	-- L-950 (Features.RobuxCatalogL950) : Server Cash et Server Speed en cours (MonetizationService, attributs du Workspace de
	-- Config/Monetization.ServerBoosts), une pastille « ServerCash » / « ServerSpeed » chacune, comme la chance du serveur ;
	-- image et signe de repli : ceux des pastilles ×2 Cash et ×2 Speed (LiveEvents.BoostPills). Sans tranche : rien.
	local serverBoosts: any = (Monetization :: any).ServerBoosts
	for _, kind in if type(serverBoosts) == "table" then serverBoosts.Kinds else {} do
		local spec = serverBoosts[kind]
		local boostFactor = finite(workspace:GetAttribute(spec.Attribute))
		local boostEnds = finite(workspace:GetAttribute(spec.EndsAtAttribute))
		if boostFactor and boostEnds and boostFactor > 1 and boostEnds > now then
			local look: any = nil
			for _, boost in LiveEvents.BoostPills do
				if boost.Key == `Boost_{kind}X2` then
					look = boost
				end
			end
			table.insert(list, {
				Key = `Server{kind}`,
				Name = `SERVER {spec.Word}`,
				Line = string.upper(spec.Line),
				Short = spec.Word,
				Factor = factorLabel(boostFactor),
				Color = `#{spec.Color}`,
				Icon = if look then look.Icon else nil,
				Glyph = if look then look.Glyph else nil,
				Sources = if look then look.Sources else nil,
				EndsAt = boostEnds,
				Remaining = boostEnds - now,
				Sig = `{boostFactor}|{math.floor(boostEnds)}`,
			})
		end
	end
	-- Admin abuse : un boost = une pastille ; le thème en cours (CLOVERFALL) donne son nom aux boosts qu'il a lancés.
	local abuse = ABUSE
	if abuse and type(abuse.ReadActive) == "function" then
		local ok, running = pcall(abuse.ReadActive, workspace, now)
		local themeRunning: any = nil
		if ok and type(running) == "table" and #running > 0 and type(abuse.ReadTheme) == "function" then
			local okTheme, found = pcall(abuse.ReadTheme, workspace, now)
			themeRunning = if okTheme and type(found) == "table" then found else nil
		end
		for _, item in if ok and type(running) == "table" then running else {} do
			local boost = item.Boost
			local text = abuse.FactorText(item.Factor)
			local name = tostring(boost.Name)
			if themeRunning then
				for _, entry in themeRunning.Theme.Boosts do
					if entry.Boost == boost.Id then
						name = tostring(themeRunning.Theme.DisplayName)
					end
				end
			end
			table.insert(list, withSources({
				Key = `Abuse_{boost.Id}`,
				Name = name,
				Line = string.upper(string.format(boost.Line, text)),
				Short = tostring(boost.Name),
				Factor = text,
				Color = tostring(boost.Color),
				Icon = boost.Icon,
				Glyph = boost.Glyph,
				EndsAt = item.EndsAt,
				Remaining = item.Remaining,
				Sig = `{item.Factor}|{math.floor(item.EndsAt)}`,
			}, finish))
		end
	end
	if player then
		collectBoosts(list, workspace, player, now)
	end
	return list
end

---------------------------------------------------------------- écran
local function isTouch(): boolean
	local ok, touch = pcall(function(): boolean
		local input = game:GetService("UserInputService") :: any
		return input.PreferredInput == (Enum :: any).PreferredInput.Touch
	end)
	return ok and touch == true
end

local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local object: any = (Instance.new :: any)(class)
	for key, value in props do
		object[key] = value
	end
	if parent then
		object.Parent = parent
	end
	return object
end

-- L-851 fin, L-875 : image d'une icône de Clément nommée `name` : l'Icon (Image non vide) de la pastille `name` de
-- l'écran converti UI_EventPills_F2R (nom « Pill_<Clé> »), sinon la Texture du premier Decal `name` sous
-- ReplicatedStorage/Assets (Assets/Icons d'abord). Gardée en mémoire (trouvée ou non) : cherchée une fois par nom.
local iconCache: { [string]: string | false } = {}
local function clementIcon(name: string): string?
	local cached = iconCache[name]
	if type(cached) == "string" then
		return cached
	elseif cached == false then
		return nil
	end
	local found: string? = nil
	pcall(function()
		if string.sub(name, 1, 5) == "Pill_" then
			local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
			local screen = if playerGui then playerGui:FindFirstChild("UI_EventPills_F2R") else nil
			if screen then
				for _, descendant in screen:GetDescendants() do
					local icon: any = if descendant.Name == name then descendant:FindFirstChild("Icon") else nil
					if icon and icon:IsA("ImageLabel") and icon.Image ~= "" then
						found = icon.Image
						break
					end
				end
			end
			return
		end
		local assets = ReplicatedStorage:FindFirstChild("Assets")
		if assets == nil then
			return
		end
		local icons = assets:FindFirstChild("Icons")
		local roots: { Instance } = if icons then { icons, assets } else { assets }
		for _, root in roots do
			for _, descendant in root:GetDescendants() do
				if descendant.Name == name and descendant:IsA("Decal") and (descendant :: any).Texture ~= "" then
					found = (descendant :: any).Texture
					return
				end
			end
		end
	end)
	iconCache[name] = found or false
	return found
end

-- Image de la pastille : la première source de Clément trouvée, sinon Icon (nil : le signe de repli).
local function imageOf(entry: Entry): string?
	local sources: { string } = entry.Sources or {}
	for _, name in sources do
		local image = clementIcon(name)
		if image then
			return image
		end
	end
	return entry.Icon
end

function EventPillsController.ImageOf(key: string): string?
	local pill = LiveEvents.Pills[string.sub(key, 6)]
	local extra = LiveEvents.PillSources[key]
	return imageOf({ Sources = if extra then extra.Sources else nil, Icon = if extra and extra.Icon then extra.Icon elseif pill then pill.Icon else nil } :: any)
end

-- Tailles du téléphone : sur téléphone, ou sur PC avec EventPillsV4Finish (L-871 : « ne pas agrandir »).
local function small(): boolean
	return isTouch() or finishOn()
end

local function color(hex: string): Color3
	return Color3.fromHex(hex)
end

local function heavy(): Font
	return Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy)
end

-- Texte Montserrat Heavy à contour noir (jointure arrondie : pas de pointes).
local function styleText(label: any, size: number, hex: string, stroke: number)
	label.BackgroundTransparency = 1
	label.FontFace = heavy()
	label.TextSize = size
	label.TextColor3 = color(hex)
	local outline: any = make("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = stroke }, label)
	pcall(function()
		outline.LineJoinMode = Enum.LineJoinMode.Round
	end)
end

type PillUi = { Frame: any, Bubble: any, Name: any, Line: any, Timer: any, Factor: any?, Entry: Entry, Image: string?, Time: any?, TimeAt: number? }

local gui: any = nil
local ribbonFrame: any = nil
local pillsFrame: any = nil
local pills: { [string]: PillUi } = {}
local order: { string } = {}
local ribbons: { [string]: any } = {}
local ribbonKeys: { string } = {}
local known: { [string]: string } = {}
local openKey: string? = nil
local openToken = 0
local loop: thread? = nil
local f2rMode = false -- lot G : l'écran en cours est un clone d'UI_EventPills_F2R
local pillTemplate: any = nil
local ribbonTemplate: any = nil
-- L-1053
local source: Source? = nil
local started = false
local homeRight: number?, homeBottom: number? = nil, nil -- marges de l'écran de Clément, en part de sa taille ; nil : pas encore lues
local cellSize: number? = nil -- px, au téléphone ; ailleurs celle de Clément
local retries = 0

-- Lot G (F-043) : l'écran de Clément UI_EventPills_F2R, complet : Ribbon (TextLabel), Pills > Pill_* (Icon, FactorLabel, Hit,
-- Bubble > BubbleName, BubbleLine, BubbleTimer). Rend l'écran, la pastille et le ruban modèles ; nil : le repli.
local function findF2R(): (any?, any?, any?)
	local found: { any } = {}
	pcall(function()
		local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
		local screen: any = if playerGui then playerGui:FindFirstChild("UI_EventPills_F2R") else nil
		local ribbon: any = if screen then screen:FindFirstChild("Ribbon") else nil
		local list: any = if screen then screen:FindFirstChild("Pills") else nil
		if ribbon == nil or list == nil or not ribbon:IsA("TextLabel") then
			return
		end
		for _, child: any in list:GetChildren() do
			if string.sub(child.Name, 1, 5) == "Pill_" and child:IsA("GuiObject") then
				local icon, factor, hit, bubble = child:FindFirstChild("Icon"), child:FindFirstChild("FactorLabel"), child:FindFirstChild("Hit"), child:FindFirstChild("Bubble")
				if icon and factor and hit and bubble and icon:IsA("ImageLabel") and factor:IsA("TextLabel") and hit:IsA("GuiButton") then
					local ok = true
					for _, name in { "BubbleName", "BubbleLine", "BubbleTimer" } do
						local label: any = bubble:FindFirstChild(name)
						ok = ok and label ~= nil and label:IsA("TextLabel")
					end
					if ok then
						found = { screen, ribbon, child }
						return
					end
				end
			end
		end
	end)
	return found[1], found[2], found[3]
end

local removeRibbon: (key: string, fade: boolean) -> ()

local function ensureGui(): boolean
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if gui ~= nil and gui.Parent ~= nil then
		-- L-851 : le premier boost (un bonus permanent dès l'arrivée) construit l'écran avant que StarterGui soit copié dans
		-- PlayerGui ; le repli restait alors toute la partie. Dès que l'écran de Clément est là et complet, le repli est
		-- retiré (rubans et pastilles ; `known` gardé : pas de ruban rejoué) et l'écran refait en clone.
		if f2rMode or not fix851On() or playerGui == nil or playerGui:FindFirstChild("UI_EventPills_F2R") == nil then
			return true
		end
		if not EventPillsController.F2ROn() or findF2R() == nil then
			return true
		end
		openKey = nil
		openToken += 1
		for key in table.clone(ribbons) do
			removeRibbon(key, false)
		end
		for _, ui in pills do
			ui.Frame:Destroy()
		end
		table.clear(pills)
		gui:Destroy()
		gui = nil
	end
	if playerGui == nil then
		return false
	end
	f2rMode = false
	homeRight, homeBottom, cellSize = nil, nil, nil
	if EventPillsController.F2ROn() then
		local screen, ribbon, pill = findF2R()
		if not (screen and ribbon and pill) then
			FallbackSignal.Report(
				"EventPills",
				if playerGui:FindFirstChild("UI_EventPills_F2R")
					then "écran incomplet : Ribbon (TextLabel) et Pills > Pill_* (Icon, FactorLabel, Hit, Bubble…) attendus"
					else "écran absent",
				"PlayerGui.UI_EventPills_F2R"
			)
		end
		if screen and ribbon and pill then
			-- Clone de l'écran de Clément : le catalogue de la maquette et la pastille d'exemple sont retirés, la pastille et le
			-- ruban d'exemple gardés comme modèles ; la liste de pastilles reçoit un rangement (UIListLayout), rien d'autre.
			f2rMode = true
			pillTemplate = pill:Clone()
			ribbonTemplate = ribbon:Clone()
			gui = screen:Clone()
			gui.Name = "UI_EventPills"
			gui.Enabled = true
			for _, name in { "Catalogue", "Ribbon" } do
				local extra = gui:FindFirstChild(name)
				if extra then
					extra:Destroy()
				end
			end
			pillsFrame = gui:FindFirstChild("Pills")
			for _, child: any in pillsFrame:GetChildren() do
				if string.sub(child.Name, 1, 5) == "Pill_" then
					child:Destroy()
				end
			end
			-- La maquette pose la pastille en bas à droite (AnchorPoint 1,1) : la liste garde ce coin, sans écrire Position.
			local anchor = pill.Position
			make("UIPadding", { PaddingRight = UDim.new(1 - anchor.X.Scale, 0), PaddingBottom = UDim.new(1 - anchor.Y.Scale, 0) }, pillsFrame)
			make("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Right,
				VerticalAlignment = Enum.VerticalAlignment.Bottom,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 6),
			}, pillsFrame)
			ribbonFrame = nil
			gui.Parent = playerGui
			return true
		end
	end
	local touch = isTouch()
	gui = make("ScreenGui", { Name = "UI_EventPills", ResetOnSpawn = false, IgnoreGuiInset = false, DisplayOrder = 8 }, playerGui)
	ribbonFrame = make("Frame", {
		Name = "Ribbon",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.02),
		Size = UDim2.fromScale(0.9, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, gui)
	make("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 2),
	}, ribbonFrame)
	-- Bas à droite ; sur téléphone au-dessus du bouton de saut de Roblox.
	pillsFrame = make("Frame", {
		Name = "Pills",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 1),
		-- PC : au-dessus du compteur de nuit d'UI_HUD (à 0,97 elles le recouvraient ; Play du 15/12).
		Position = if touch then UDim2.fromScale(0.985, 0.62) else UDim2.fromScale(0.99, 0.9),
		-- PC avec EventPillsV4Finish : environ 66 px de haut sur un écran de 1080, comme sur un téléphone (17 % de 390).
		Size = if touch then UDim2.fromScale(0.5, 0.17) elseif finishOn() then UDim2.fromScale(0.4, 0.062) else UDim2.fromScale(0.4, 0.11),
	}, gui)
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
	}, pillsFrame)
	return true
end

local function closeBubble()
	local key = openKey
	openKey = nil
	openToken += 1
	local ui = if key then pills[key] else nil
	if ui then
		ui.Bubble.Visible = false
	end
end

local function openBubble(key: string)
	if openKey == key then
		return
	end
	closeBubble()
	local ui = pills[key]
	if ui == nil then
		return
	end
	openKey = key
	ui.Bubble.Visible = true
	if isTouch() then -- le toucher n'a pas de « quitter » : la bulle se referme seule
		local token = openToken
		task.delay(5, function()
			if openToken == token then
				closeBubble()
			end
		end)
	end
end

-- Lot G : la pastille est un clone de la pastille de Clément ; le code écrit image, textes et visibilité.
local function buildPillF2R(entry: Entry): PillUi
	local frame: any = pillTemplate:Clone()
	frame.Name = `Pill_{entry.Key}`
	local icon: any = frame:FindFirstChild("Icon")
	local image = imageOf(entry)
	if image then
		icon.Image = image
	else
		icon.Visible = false -- pas d'icône : pas celle de l'exemple de la maquette
	end
	local factor: any = frame:FindFirstChild("FactorLabel")
	if entry.Factor then
		factor.Text = entry.Factor
	else
		factor.Visible = false
	end
	local bubble: any = frame:FindFirstChild("Bubble")
	bubble.Visible = false
	frame.Parent = pillsFrame
	local ui: PillUi = {
		Frame = frame,
		Bubble = bubble,
		Name = bubble:FindFirstChild("BubbleName"),
		Line = bubble:FindFirstChild("BubbleLine"),
		Timer = bubble:FindFirstChild("BubbleTimer"),
		Factor = if entry.Factor then factor else nil,
		Entry = entry,
	}
	return ui
end

-- L-980 (Features.PadFixes2412) : Shared/Gamepad ; nil coupé, ou module absent (faux arbre d'un banc) : comme avant.
local function padApi(): any
	local ok, api = pcall(function(): any
		return (require :: any)(Shared:FindFirstChild("Gamepad"))
	end)
	return if ok and type(api) == "table" and api.FixesOn() then api else nil
end

-- L-980 : à la manette, la bulle est ouverte tant que la pastille est choisie (Select, puis la croix ou le stick).
local function openOnSelect(hit: any, key: string)
	local pad = padApi()
	if pad == nil then
		return
	end
	pcall(function() -- faux Roblox d'un ancien banc sans ces deux signaux : la souris et le doigt seuls
		hit.SelectionGained:Connect(function()
			if pad.IsActive() then
				openBubble(key)
			end
		end)
		hit.SelectionLost:Connect(function()
			if openKey == key then
				closeBubble()
			end
		end)
	end)
end

local function buildPill(entry: Entry): PillUi
	if f2rMode then
		local ui = buildPillF2R(entry)
		local hit: any = ui.Frame:FindFirstChild("Hit")
		local key = entry.Key
		hit.MouseEnter:Connect(function()
			if not isTouch() then
				openBubble(key)
			end
		end)
		hit.MouseLeave:Connect(function()
			if openKey == key and not isTouch() then
				closeBubble()
			end
		end)
		hit.Activated:Connect(function()
			if isTouch() then
				if openKey == key then
					closeBubble()
				else
					openBubble(key)
				end
			end
		end)
		openOnSelect(hit, key)
		return ui
	end
	local text = if small() then 16 else 22
	local fix = fix851On()
	local frame = make("Frame", { Name = `Pill_{entry.Key}`, BackgroundTransparency = 1, Size = UDim2.fromScale(0, 1), ZIndex = 2 }, pillsFrame)
	-- Largeur 0 + FitWithinMaxSize (le défaut) donnait une pastille de 0 × 0, invisible (Play du 15/12).
	make("UIAspectRatioConstraint", { AspectRatio = 1, DominantAxis = Enum.DominantAxis.Height, AspectType = Enum.AspectType.ScaleWithParentSize }, frame)
	local image = imageOf(entry)
	if image then
		make("ImageLabel", { Name = "Icon", BackgroundTransparency = 1, Image = image, ScaleType = Enum.ScaleType.Fit, Size = UDim2.fromScale(1, 1), ZIndex = 2 }, frame)
	else
		local glyph = make("TextLabel", { Name = "Glyph", Text = entry.Glyph or "?", TextScaled = true, Size = UDim2.fromScale(1, 1), ZIndex = 2 }, frame)
		styleText(glyph, 24, "#FFFFFF", 2)
	end
	local factor: any = nil
	if entry.Factor then
		factor = make("TextLabel", {
			Name = "FactorLabel",
			Text = entry.Factor,
			TextScaled = true,
			TextXAlignment = Enum.TextXAlignment.Right,
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.fromScale(1, 1),
			Size = UDim2.fromScale(0.6, 0.4),
			ZIndex = 4,
		}, frame)
		styleText(factor, 24, "#FFFFFF", 2)
	end
	-- Zone de survol et de toucher : toute la pastille (66 px et plus sur téléphone).
	local hit = make("TextButton", { Name = "Hit", Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 5 }, frame)
	local bubble = make("Frame", {
		Name = "Bubble",
		Visible = false,
		BackgroundColor3 = Color3.fromRGB(16, 16, 22),
		BackgroundTransparency = 0.05,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, 0, 0, -6),
		-- L-851 (correctif de Clément, 18/12) : largeur 0 + AutomaticSize XY + retour à la ligne coupait les mots (« LUC »).
		Size = if fix then UDim2.fromOffset(if small() then 224 else 280, 0) else UDim2.fromOffset(0, 0),
		AutomaticSize = if fix then Enum.AutomaticSize.Y else Enum.AutomaticSize.XY,
		ZIndex = 10,
	}, frame)
	make("UICorner", { CornerRadius = UDim.new(0, 3) }, bubble)
	make("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 2 }, bubble)
	make("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }, bubble)
	make("UISizeConstraint", { MaxSize = Vector2.new(300, 400) }, bubble)
	make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, bubble)
	local function line(name: string, order: number, hex: string): any
		local label = make("TextLabel", {
			Name = name,
			Text = "",
			LayoutOrder = order,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			-- L-851 : trois lignes pour l'effet, une pour le titre et une pour le temps.
			Size = if fix then UDim2.new(1, 0, 0, (if order == 2 then 3 else 1) * text + 4) else UDim2.fromOffset(0, 0),
			AutomaticSize = if fix then Enum.AutomaticSize.None else Enum.AutomaticSize.XY,
			ZIndex = 10,
		}, bubble)
		styleText(label, text, hex, 2)
		if fix then
			label.TextScaled = true
			make("UITextSizeConstraint", { MinTextSize = 10, MaxTextSize = text }, label)
		end
		return label
	end
	local ui: PillUi = {
		Frame = frame,
		Bubble = bubble,
		Name = line("BubbleName", 1, entry.Color),
		Line = line("BubbleLine", 2, "#FFFFFF"),
		Timer = line("BubbleTimer", 3, YELLOW),
		Factor = factor,
		Entry = entry,
	}
	local key = entry.Key
	hit.MouseEnter:Connect(function()
		if not isTouch() then
			openBubble(key)
		end
	end)
	hit.MouseLeave:Connect(function()
		if openKey == key and not isTouch() then
			closeBubble()
		end
	end)
	hit.Activated:Connect(function()
		if isTouch() then
			if openKey == key then
				closeBubble()
			else
				openBubble(key)
			end
		end
	end)
	openOnSelect(hit, key)
	return ui
end

function removeRibbon(key: string, fade: boolean)
	local label = ribbons[key]
	ribbons[key] = nil
	local at = table.find(ribbonKeys, key)
	if at then
		table.remove(ribbonKeys, at)
	end
	if label == nil then
		return
	end
	if fade and not f2rMode then -- lot G : le ruban de Clément n'est pas fondu par le code (aucune écriture de contour)
		local ok = pcall(function()
			local tween = game:GetService("TweenService"):Create(label, TweenInfo.new(0.4), { TextTransparency = 1 })
			tween:Play()
			task.delay(FADE_SECONDS, function()
				label:Destroy()
			end)
		end)
		if not ok then
			label:Destroy()
		end
	else
		label:Destroy()
	end
end

-- Cantin 17/12 (Features.TopAnnounceQueue / …Dev ; Controllers/UI/TopSlot) : le ruban passe par la file du haut, partagée
-- avec les annonces (UI_Announce) et les annonces des admins ; nil coupé ou module absent (comme avant).
local function topSlot(): any
	local parent = script.Parent -- absent d'un faux arbre de banc : coupé
	local folder = if parent then parent:FindFirstChild("UI") else nil
	local module = if folder then folder:FindFirstChild("TopSlot") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok: boolean, result: any = pcall(require, module)
	return if ok and type(result) == "table" and result.On() == true then result else nil
end

local function showRibbon(entry: Entry): any
	local key = entry.Key
	if ribbons[key] then
		removeRibbon(key, false)
	end
	local label: any
	if f2rMode then
		label = ribbonTemplate:Clone()
		label.Name = `Ribbon_{key}`
		label.Text = EventPillsController.RibbonText(entry)
		label.Parent = gui
	else
		label = make("TextLabel", {
			Name = `Ribbon_{key}`,
			Text = EventPillsController.RibbonText(entry),
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			TextWrapped = true,
			LayoutOrder = #ribbonKeys + 1,
		}, ribbonFrame)
		styleText(label, if small() then 22 else 40, entry.Color, 3)
	end
	ribbons[key] = label
	table.insert(ribbonKeys, key)
	return label
end

-- Cantin 17/12 tard (Features.PurchaseRibbonOff / …Dev) : plus de ruban pour un boost acheté (chance du serveur, Sleeping Guards,
-- ×2 Cash, ×2 Speed, ×3 Luck, Invisible… : l'annonce d'achat suffit, la pastille reste). V0 : les événements d'admin (Live_, Abuse_)
-- gardent leur ruban. Coupé : comme avant.
local function noRibbon(key: string): boolean
	if string.sub(key, 1, 5) == "Live_" or string.sub(key, 1, 6) == "Abuse_" then
		return false
	end
	return switchOn("PurchaseRibbonOff")
end

-- L-1057 : EventTop/StartSound ; absent (bancs) : nil.
local startSound: any = (function(): any
	local ok, api = pcall(function(): any
		return (require :: any)((script.Parent :: any):FindFirstChild("EventTop"):FindFirstChild("StartSound"))
	end)
	return if ok and type(api) == "table" then api else nil
end)()

-- `launched` : le lancement qui vient de commencer (StartSound.Group), nil sans son.
local function addRibbon(entry: Entry, launched: any)
	local key = entry.Key
	local function sound()
		if launched then
			startSound.Play(launched)
		end
	end
	local slot = topSlot()
	if slot then
		-- File du haut : le ruban attend son tour, reste RIBBON_SECONDS s, s'efface, puis rend la main. V0 : un boost fini
		-- (ou l'écran retiré) avant son tour n'a plus de ruban.
		slot.Enqueue("Ribbon", function()
			if known[key] == nil or gui == nil or gui.Parent == nil then
				return
			end
			local label = showRibbon(entry)
			sound()
			task.wait(RIBBON_SECONDS)
			if ribbons[key] == label then
				removeRibbon(key, true)
				if not f2rMode then
					task.wait(FADE_SECONDS)
				end
			end
		end)
		return
	end
	local label = showRibbon(entry)
	sound()
	task.delay(RIBBON_SECONDS, function()
		if ribbons[key] == label then
			removeRibbon(key, true)
		end
	end)
end

---------------------------------------------------------------- L-1053 : les événements à droite, les boosts à leur gauche

local function v4Settings(): any
	return ((require :: any)(Shared:WaitForChild("Config"):WaitForChild("EventTop")) :: any).V4
end

local function shortTime(seconds: number): string
	return if seconds >= 3600 then `{math.floor(seconds / 3600)}h` else LiveEvents.FormatTimer(seconds)
end

-- La liste d'avant, événements d'abord ; ceux dont l'annonce n'est pas finie n'y sont pas.
local function arrange(from: Source, list: { Entry }): { Entry }
	local extras, given = from.Collect()
	local events: { Entry }, others: { Entry } = {}, {}
	local gifts: { Entry } = {}
	for _, extra in extras do
		local look = from.Look(extra.Key)
		table.insert(if extra.Gift then gifts else events, {
			Key = extra.Key, Name = extra.Name, Line = extra.Line, Short = extra.Name, Color = YELLOW,
			Icon = if look then look.Image else nil, EndsAt = extra.EndsAt,
			Remaining = extra.EndsAt - Workspace:GetServerTimeNow(), Sig = tostring(math.floor(extra.EndsAt)),
		} :: any)
	end
	for _, entry in list do
		local launched = string.sub(entry.Key, 1, 5) == "Live_" or string.sub(entry.Key, 1, 6) == "Abuse_"
		if not given[entry.Key] then
			table.insert(if launched then events else others, entry)
		end
	end
	for _, entry in gifts do
		local look = from.Look(entry.Key)
		entry.Lock = if look then look.Parent:FindFirstChild("Lock") else nil
		table.insert(events, entry)
	end
	local out: { Entry } = {}
	for _, entry in events do
		local state = from.State(entry.Key)
		if state ~= "Wait" then
			local look = from.Look(entry.Key)
			entry.Event, entry.Empty, entry.Look = true, state == "Fly", look
			if look then
				entry.Icon, entry.Sources = look.Image, nil
			end
			table.insert(out, entry)
		end
	end
	return table.move(others, 1, #others, #out + 1, out)
end

-- Trop de pastilles pour la place : la dernière case dit combien il en reste, sa bulle dit lesquelles.
local function limit(list: { Entry }, cells: number): { Entry }
	if #list <= cells then
		return list
	end
	local v4 = v4Settings()
	local out, names = {}, {}
	for index, entry in list do
		if index < cells then
			table.insert(out, entry)
		else
			table.insert(names, entry.Name)
		end
	end
	local text = string.format(v4.More, #names)
	table.insert(out, {
		Key = "More", Name = string.format(v4.MoreName, #names), Line = table.concat(names, " · "), Short = text, Factor = text, Color = "#FFFFFF",
		EndsAt = math.huge, Remaining = math.huge, Sig = text,
	} :: any)
	return out
end

-- Place des pastilles : celle de l'écran de Clément, ou plus loin du bouton de saut et de « Night in ». Rend le nombre de cases ; nil :
-- écran pas encore dessiné, à refaire à l'image suivante.
local function placeCorner(): number?
	local area, size: Vector2 = pillsFrame.AbsolutePosition, pillsFrame.AbsoluteSize
	local padding = pillsFrame:FindFirstChildOfClass("UIPadding")
	local first: any = nil
	for _, ui in pills do
		first = first or ui.Frame
	end
	local tall: number = if first then first.AbsoluteSize.Y else 0
	if size.X <= 0 or gui.AbsoluteSize.X <= 0 then
		return nil
	end
	-- Écran de Clément : pillsFrame est tout l'écran, ses marges placent la liste. Écran du code : la liste a sa taille.
	if homeRight == nil or homeBottom == nil then
		homeRight = if padding then padding.PaddingRight.Scale else 1 - pillsFrame.Position.X.Scale
		homeBottom = if padding then padding.PaddingBottom.Scale else 1 - pillsFrame.Position.Y.Scale
	end
	local whole: Vector2, corner: Vector2 = gui.AbsoluteSize, gui.AbsolutePosition
	if padding then
		whole, corner = size, area
	end
	local time = v4Settings().Corner.Time
	local hudDevice = (require :: any)((script.Parent :: any).UI:FindFirstChild("HudDevice")) :: any
	local cell = hudDevice.EventCell({
		Right = corner.X + whole.X * (1 - (homeRight :: number)), Bottom = corner.Y + whole.Y * (1 - (homeBottom :: number)),
		Size = tall, Gap = 6, Under = tall * (time.Height + time.Gap), Cells = math.huge, Phone = false,
	})
	cellSize = if cell.Phone then cell.Size else nil
	local right, bottom = corner.X + whole.X - cell.Right, corner.Y + whole.Y - cell.Bottom
	if padding then
		padding.PaddingRight, padding.PaddingBottom = UDim.new(0, right), UDim.new(0, bottom)
	else
		pillsFrame.Position = UDim2.new(1, -right, 1, -bottom)
		if cellSize then
			pillsFrame.Size = UDim2.new(pillsFrame.Size.X.Scale, pillsFrame.Size.X.Offset, 0, cellSize)
		end
	end
	return if tall > 0 or cell.Phone then cell.Cells else nil
end

-- Ce que l'écran neuf ajoute à une pastille : son emblème, son temps dessous.
local function finishPill(ui: PillUi)
	local entry, frame = ui.Entry, ui.Frame
	local icon = frame:FindFirstChild("Icon")
	if entry.Look and icon then
		icon.Image, icon.ImageRectOffset, icon.ImageRectSize = entry.Look.Image, entry.Look.ImageRectOffset, entry.Look.ImageRectSize
	end
	if entry.Lock then
		local lock = entry.Lock:Clone()
		lock.Parent = frame -- montré avec l'image (dressPill)
	end
	if not entry.Event then
		return
	end
	local label: any
	if f2rMode then
		label = pillTemplate:FindFirstChild("FactorLabel"):Clone()
	else
		label = make("TextLabel", { TextScaled = true, ZIndex = 4 }, nil)
		styleText(label, 24, "#FFFFFF", 2)
	end
	local corner = v4Settings().Corner
	local time = if cellSize then corner.PhoneTime else corner.Time
	label.Name = "TimeLabel"
	label.Text = ""
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.LineHeight = 1 -- celle du modèle (1,22) rapetisserait les chiffres
	label.AnchorPoint = Vector2.new(0.5, 0)
	label.Position = UDim2.fromScale(0.5, 1 + time.Gap)
	label.Size = UDim2.fromScale(1, time.Height) -- pas plus large : le bouton de saut et la pastille d'à côté sont tout près
	label.Parent = frame
	ui.Time = label
end

local function dressPill(ui: PillUi, entry: Entry, index: number)
	ui.Frame.LayoutOrder = -index -- le premier est à droite
	if cellSize and f2rMode then
		ui.Frame.Size = UDim2.fromOffset(cellSize, cellSize)
	end
	local here = not entry.Empty
	for _, name in { "Icon", "Glyph", "Lock" } do
		local picture = ui.Frame:FindFirstChild(name)
		if picture then
			picture.Visible = here and (name == "Glyph" or ui.Image ~= nil)
		end
	end
	if ui.Factor then
		ui.Factor.Visible = here
	end
	if ui.Time then
		ui.Time.Visible = here and os.clock() >= (ui.TimeAt or 0)
		ui.Time.Text = shortTime(entry.Remaining)
	end
end

local function clearAll()
	closeBubble()
	for key in table.clone(ribbons) do
		removeRibbon(key, false)
	end
	for _, ui in pills do
		ui.Frame:Destroy()
	end
	table.clear(pills)
	table.clear(order)
	table.clear(known)
	if gui then
		gui:Destroy()
		gui = nil
	end
	f2rMode = false
end

local function luckAllowed(): boolean
	return Players.LocalPlayer:GetAttribute("PaidRandomItems") == "allowed"
end

-- Écran à jour ; vrai tant qu'il y a un boost (les chronos de la bulle tournent).
local function refresh(): boolean
	local top = Players.LocalPlayer:GetAttribute("EventTopOn") == true -- L-1030
	local from = source -- L-1053
	local moved = top and not switchOn("EventDisplay") and from == nil -- L-1050
	local events = from ~= nil or EventPillsController.On() and not moved
	local boosts = EventPillsController.BoostsOn() and not moved -- L-875
	local bonuses = EventPillsController.BonusOn() -- lot G
	if not events and not boosts and not bonuses then
		clearAll()
		return false
	end
	local options: CollectOptions = {
		Events = events,
		Player = if boosts then Players.LocalPlayer :: Instance else nil,
		Finish = finishOn(),
	}
	local list = EventPillsController.Collect(Workspace, Workspace:GetServerTimeNow(), luckAllowed(), options)
	if bonuses then
		collectBonuses(list, if moved then math.huge else Workspace:GetServerTimeNow()) -- L-1030 : au bout du temps, les permanents seuls
	end
	if from then
		list = arrange(from, list)
	end
	if #list == 0 then
		clearAll()
		return false
	end
	if not ensureGui() then
		return false
	end
	if from then
		local cells = placeCorner()
		if cells then
			retries = 0
			list = limit(list, cells)
		elseif retries < 5 then
			retries += 1
			task.delay(0, EventPillsController.Refresh) -- écran ou première pastille pas encore dessinés ; ensuite, une fois par seconde
		end
	end
	local present: { [string]: boolean } = {}
	for index, entry in list do
		present[entry.Key] = true
		if known[entry.Key] ~= entry.Sig then -- nouveau boost, ou relancé : un ruban de 10 s
			local fresh = known[entry.Key] == nil -- L-1057 : relancé pendant qu'il tourne, un ruban mais pas de son
			known[entry.Key] = entry.Sig
			local live = string.sub(entry.Key, 1, 5) == "Live_" or string.sub(entry.Key, 1, 6) == "Abuse_"
			local launched = if startSound and live then startSound.Group(entry.Key, entry.Sig) else nil
			if not top and string.sub(entry.Key, 1, 6) ~= "Bonus_" and not noRibbon(entry.Key) then -- lot G : un bonus permanent n'a pas de ruban ; Cantin 17/12 : un boost acheté non plus
				addRibbon(entry, if fresh then launched else nil)
			end
			local old = pills[entry.Key]
			if old then -- relancé : pastille refaite (icône, ×N)
				if openKey == entry.Key then
					closeBubble()
				end
				old.Frame:Destroy()
				pills[entry.Key] = nil
			end
		end
		-- Cantin 23/12 (« il manque l'icône pour les amis ») : FriendBoost se montre dès l'arrivée, parfois avant que UI_HUD (son
		-- image) soit là : la pastille est refaite quand son image arrive.
		local before = pills[entry.Key]
		if before and bonuses and string.sub(entry.Key, 1, 6) == "Bonus_" and before.Image == nil and imageOf(entry) ~= nil then
			if openKey == entry.Key then
				closeBubble()
			end
			before.Frame:Destroy()
			pills[entry.Key] = nil
		end
		local ui = pills[entry.Key]
		if ui == nil then
			ui = buildPill(entry)
			ui.Image = imageOf(entry)
			pills[entry.Key] = ui
			if from then
				finishPill(ui)
			end
		end
		ui.Entry = entry
		ui.Frame.LayoutOrder = index
		if from then
			dressPill(ui, entry, index)
		end
		ui.Name.Text = entry.Name
		ui.Line.Text = entry.Line
		local permanent = entry.Remaining == math.huge -- lot G : un bonus sans durée n'a pas de chrono
		ui.Timer.Text = if permanent then "" else `{LiveEvents.FormatTimer(entry.Remaining)} LEFT`
		ui.Timer.Visible = not permanent
	end
	for key, ui in table.clone(pills) do
		if not present[key] then
			if openKey == key then
				closeBubble()
			end
			ui.Frame:Destroy()
			pills[key] = nil
			known[key] = nil
			if ribbons[key] then
				removeRibbon(key, false)
			end
		end
	end
	table.clear(order)
	for _, entry in list do
		table.insert(order, entry.Key)
	end
	return true
end

local function onChanged()
	if not refresh() or loop ~= nil then
		return
	end
	loop = task.spawn(function()
		while true do
			task.wait(REFRESH)
			if not refresh() then
				break
			end
		end
		loop = nil
	end)
end

function EventPillsController.Follow(new: Source?)
	if source == new then
		return
	end
	source = new
	if started then
		clearAll() -- une pastille se fait autrement avec et sans
		onChanged()
	end
end

function EventPillsController.Refresh()
	if started and source then
		onChanged()
	end
end

function EventPillsController.Cell(key: string): GuiObject?
	local ui = pills[key]
	return if ui then ui.Frame:FindFirstChild("Icon") else nil
end

function EventPillsController.Land(key: string)
	local ui = pills[key]
	local icon = if ui then ui.Frame:FindFirstChild("Icon") else nil
	if ui == nil or icon == nil then
		return
	end
	local v4 = v4Settings()
	ui.TimeAt = os.clock() + v4.LandTime
	if ui.Time then
		ui.Time.Visible = false
	end
	local motion = (require :: any)((script.Parent :: any).UI:FindFirstChild("Motion")) :: any
	motion.Pop(icon, v4.LandFrom, TweenInfo.new(v4.LandTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
	task.delay(v4.LandTime, EventPillsController.Refresh)
end

function EventPillsController.GetState(): { Ribbons: { string }, Pills: { string }, Open: string? }
	return { Ribbons = table.clone(ribbonKeys), Pills = table.clone(order), Open = openKey }
end

function EventPillsController.Start()
	started = true
	if startSound then
		startSound.Begin()
	end
	local watched: { [string]: boolean } = { [LiveEvents.IdAttribute] = true, [LiveEvents.EndsAtAttribute] = true }
	if LUCK.Enabled then
		watched[LUCK.Attribute] = true
		watched[LUCK.EndsAtAttribute] = true
	end
	-- L-875 : attributs des boosts achetés (heure de fin, facteur), du Workspace ou du joueur local.
	local mine: { [string]: boolean } = {}
	for _, boost in LiveEvents.BoostPills do
		local into = if boost.Holder == "Workspace" then watched else mine
		into[boost.EndsAt] = true
		if boost.FactorAttribute then
			into[boost.FactorAttribute] = true
		end
	end
	pcall(function()
		Players.LocalPlayer.AttributeChanged:Connect(function(name: string)
			if mine[name] or (EventPillsController.BonusOn() and (string.sub(name, 1, 4) == "Pass" or name == "FriendBonus" or name == "CashBoostEndsAt")) then
				onChanged()
			end
		end)
	end)
	local abuse = ABUSE
	Workspace.AttributeChanged:Connect(function(name: string)
		if
			watched[name]
			or (
				abuse ~= nil
				and (
					name == abuse.ListAttribute
					or string.sub(name, 1, #abuse.FactorPrefix) == abuse.FactorPrefix
					or string.sub(name, 1, #abuse.EndsAtPrefix) == abuse.EndsAtPrefix
					or name == abuse.ThemeAttribute
					or name == abuse.ThemeEndsAtAttribute
				)
			)
		then
			onChanged()
		end
	end)
	pcall(function()
		Players.LocalPlayer:GetAttributeChangedSignal("PaidRandomItems"):Connect(onChanged)
	end)
	pcall(function()
		Players.LocalPlayer:GetAttributeChangedSignal("EventTopOn"):Connect(onChanged) -- L-1030
	end)
	-- L-980 : le joueur reprend la souris, le clavier ou le doigt : la bulle d'une pastille encore choisie ne reste pas.
	local pad = padApi()
	if pad then
		pad.OnChanged(function(active: boolean)
			if not active then
				closeBubble()
			end
		end)
	end
	-- L-851 : l'écran de Clément arrive après le premier boost (copie de StarterGui) : il remplace le repli tout de suite
	-- (ensureGui), sans attendre le tour suivant ; un instant plus tard, le temps que ses enfants arrivent.
	if fix851On() then
		pcall(function()
			local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
			if playerGui then
				playerGui.ChildAdded:Connect(function(child: Instance)
					if child.Name == "UI_EventPills_F2R" then
						task.delay(0.1, onChanged)
					end
				end)
			end
		end)
	end
	onChanged()
end

return EventPillsController
