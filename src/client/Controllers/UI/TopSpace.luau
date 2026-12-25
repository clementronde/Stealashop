--!strict
-- TopSpace (client ; Cantin 24/12, Features.TopNoOverlap) : le haut de l'écran, au centre, ne montre jamais deux cartes l'une sur
-- l'autre. Mots de Cantin : « quand je ramène un item, ça se chevauche avec la proposition d'acheter des trucs ». Module d'aide
-- des contrôleurs (sous-dossier UI : le Loader ne le démarre pas).
--
-- Une seule règle, lue sur ce qui est vraiment affiché (AbsolutePosition), pas sur une liste de cas :
--   - une offre (bandeau « Unlocked ») n'arrive que si sa place est libre, et repart dès qu'une autre carte la prend ;
--   - une carte qui répond au joueur (ITEM SECURED, YOU STOLE IT!, REVENGE!) ne peut pas attendre : elle se met dessous.
-- Les annonces ont leur file (UI/TopSlot) et la rangée des événements sa place (EventTop/Under) : lues ici, pas changées.
-- Coupé, module absent ou tailles inconnues : chacun garde sa place, comme avant.
--
-- L-1045 (Clément 24/12, Features.TopBannerOrder) : tout en haut, un seul bandeau à la fois, du plus fort au plus faible : RUN!,
-- annonce d'un admin, entrée de zone, fourgon, barre vers la zone suivante. Banner dit lequel des trois premiers est à l'écran ;
-- les plus faibles s'effacent devant lui (EventTopController : la rangée des événements ; EventBannerController : le fourgon ;
-- TreadmillGoalController : la barre) et reviennent après. L'annonce d'un admin attend la fin de RUN! (UI/TopSlot).
--
-- L-1053 (Clément 25/12, Features.TopAnnounceV4) : une entrée de zone qui descend (UI/TopMotion) compte à sa place d'arrivée.
-- L-1052 : la carte REVENGE compte avec sa bande des autres voleurs (Panel.Others), posée dessous, quand elle est montrée.
--
-- API (client) :
--   TopSpace.V4On() -> boolean                       L-1053 : l'interrupteur ; l'appelant regarde si son écran est neuf
--   TopSpace.OrderOn() -> boolean
--   TopSpace.Banner() -> "Run" | "Admin" | "Zone" | nil   le plus fort à l'écran, sortie comprise ; coupé : nil
--   TopSpace.OnChange(fn)                            fn() dès qu'une carte ou un bandeau du haut arrive ou part ; coupé : jamais appelé
--   TopSpace.Crowded() -> string?                    une carte du haut affichée, quelle que soit sa place (l'entrée de zone ne vient pas)
--   TopSpace.Leaving(object) -> boolean              la proposition d'achat ou le chrono, qui s'en vont, touchent encore `object`
--   TopSpace.RunBottom() -> number?                  px de l'écran entier sous RUN! au repos, avec l'écart
--   TopSpace.ZoneBottom() -> number?                 pareil sous l'entrée de zone du 24/12 (Icon_Zone<n>) ; écran d'avant : nil
--   TopSpace.On() -> boolean
--   TopSpace.Taken(object, rest, scale?) -> string?  la carte affichée qui toucherait `object` à la place `rest` ; nil : libre
--   TopSpace.Below(object, rest, scale?, anchor?) -> UDim2   `rest`, ou plus bas sous ce qui est affiché. scale : échelle passagère
--                                                    de l'objet (UIScale en cours) ; anchor : son AnchorPoint au repos

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LiveFeatures = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("LiveFeatures"))

type Card = { Screen: string, Path: string, List: boolean?, Soft: boolean?, Order: boolean?, Under: string? }
type Rect = { Left: number, Top: number, Right: number, Bottom: number }

local SWITCH = "TopNoOverlap"
local ORDER_SWITCH = "TopBannerOrder"
local GAP = 8 -- px, comme sous la rangée des événements (EventTop/Under, note de Clément)
local LOWEST = 0.75 -- part de la hauteur de l'écran : plus bas, la carte cacherait le jeu, elle garde sa place

-- List : cadre plus large que son dessin, mesuré sur ses enfants visibles. Soft : s'efface tout seul devant une carte du joueur
-- (chrono du braquage, entrée de zone), elle ne se décale donc pas pour lui. Order : compté avec TopBannerOrder seulement, à sa
-- taille au repos (RUN! grossit et bat). Under : son enfant qui dépasse dessous, compté quand il est montré.
local CARDS: { Card } = {
	{ Screen = "UI_Chase", Path = "RunBanner", Order = true },
	{ Screen = "UI_EventBanner", Path = "Banner", Order = true }, -- fourgon
	{ Screen = "UI_Escape", Path = "SecuredBanner" },
	{ Screen = "UI_Escape", Path = "Card" },
	{ Screen = "UI_StealWin", Path = "Panel" },
	{ Screen = "UI_Revenge", Path = "Panel", Under = "Others" },
	{ Screen = "UI_TheftAlert", Path = "Banner" },
	{ Screen = "UI_Wanted", Path = "List", List = true },
	{ Screen = "UI_Announce", Path = "Banner" },
	{ Screen = "UI_Announce", Path = "BigAnnounce" },
	{ Screen = "UI_Announce", Path = "BoxCard" },
	{ Screen = "UI_AnnounceChat", Path = "Root", List = true },
	{ Screen = "UI_AnnounceChat_Code", Path = "Root", List = true },
	{ Screen = "UI_Poll", Path = "Root" },
	{ Screen = "UI_Poll_F2R", Path = "Root" },
	{ Screen = "UI_AlarmTop", Path = "Announce" }, -- L-1043 (NightQuestController)
	{ Screen = "UI_AlarmTop", Path = "Reminder" },
	{ Screen = "UI_ZoneBanner", Path = "Banner", Soft = true },
	{ Screen = "UI_HUD", Path = "HeistTimer", Soft = true },
}
-- L-1045 : les trois bandeaux les plus forts, dans l'ordre ; Path : l'élément qui doit être visible dans l'écran.
type Banner = { Name: string, Screens: { string }, Path: string? }
local BANNERS: { Banner } = {
	{ Name = "Run", Screens = { "UI_Chase" }, Path = "RunBanner" },
	{ Name = "Admin", Screens = { "UI_AnnounceChat", "UI_AnnounceChat_Code", "UI_Announcement", "UI_Announcement_Code" } },
	{ Name = "Zone", Screens = { "UI_ZoneBanner" } },
}
-- Ce qui laisse la place à l'entrée de zone, le temps de sa propre sortie.
local OFFER_SCREEN = "UI_NextPurchase"
local LEAVING: { Card } = { { Screen = OFFER_SCREEN, Path = "Banner" }, { Screen = "UI_HUD", Path = "HeistTimer" } }
local EVENT_PANELS = { "StartEvent", "StartBoosts2", "StartBoosts3", "StartBoosts4", "StartBoosts5" }

local TopSpace = {}

function TopSpace.On(): boolean
	return LiveFeatures.On(SWITCH)
end

function TopSpace.OrderOn(): boolean
	return LiveFeatures.On(ORDER_SWITCH)
end

function TopSpace.V4On(): boolean
	return LiveFeatures.On("TopAnnounceV4")
end

local function rectOf(object: GuiObject): Rect?
	local at: Vector2?, size: Vector2? = object.AbsolutePosition, object.AbsoluteSize -- nil : faux écran d'un banc
	if at == nil or size == nil or size.X <= 0 or size.Y <= 0 then
		return nil
	end
	return { Left = at.X, Top = at.Y, Right = at.X + size.X, Bottom = at.Y + size.Y }
end

-- L'écran qui contient `object`.
local function screenOf(object: Instance): ScreenGui?
	local node: Instance? = object.Parent
	while node ~= nil and not node:IsA("ScreenGui") do
		node = node.Parent
	end
	return node :: ScreenGui?
end

-- L'élément et tous les cadres qui le contiennent sont montrés, écran compris.
local function shown(object: Instance, screen: Instance): boolean
	local node: Instance? = object
	while node ~= nil and node ~= screen do
		if node:IsA("GuiObject") and not node.Visible then
			return false
		end
		node = node.Parent
	end
	return screen:IsA("ScreenGui") and screen.Enabled
end

-- Le rectangle à la taille au repos : l'échelle passagère de RUN! (entrée, battement) n'y compte pas ; il grossit autour de son
-- point d'ancrage du moment (UI/Motion le met au milieu).
local function restRect(object: GuiObject): Rect?
	local rect = rectOf(object)
	local uiScale = object:FindFirstChildOfClass("UIScale")
	local scale = if uiScale then uiScale.Scale else 1
	if rect == nil or scale <= 0 or scale == 1 then
		return rect
	end
	local pivot, width, height = object.AnchorPoint, rect.Right - rect.Left, rect.Bottom - rect.Top
	local left = rect.Left + pivot.X * width * (1 - 1 / scale)
	local top = rect.Top + pivot.Y * height * (1 - 1 / scale)
	return { Left = left, Top = top, Right = left + width / scale, Bottom = top + height / scale }
end

-- L-1053 : place d'arrivée d'un élément qui entre (UI/TopMotion) ; nil : il ne bouge pas, ou le module n'est pas là.
local function arrival(object: GuiObject): UDim2?
	local module = script.Parent:FindFirstChild("TopMotion")
	local ok, rest = pcall(function(): any
		return (require(module :: any) :: any).Rest(object)
	end)
	return if ok then rest else nil
end

local rectAt: (object: GuiObject, rest: UDim2, scale: number?, anchor: Vector2?) -> Rect? -- plus bas

local function arrivalRect(object: GuiObject): Rect?
	local rest = if TopSpace.V4On() then arrival(object) else nil
	return if rest then rectAt(object, rest) else nil
end

-- L-1052 : px que `name`, un enfant montré, dépasse sous `object`.
local function below(object: GuiObject, name: string?): number
	local child = if name then object:FindFirstChild(name) else nil
	local own = rectOf(object)
	local rect = if child and child:IsA("GuiObject") and child.Visible then rectOf(child) else nil
	return if own and rect then math.max(rect.Bottom - own.Bottom, 0) else 0
end

local function cardRect(card: Card, object: GuiObject): Rect?
	if card.Order then
		return restRect(object)
	elseif card.Under then
		local rect = rectOf(object)
		if rect then
			rect.Bottom += below(object, card.Under)
		end
		return rect
	elseif not card.List then
		return (if card.Soft then arrivalRect(object) else nil) or rectOf(object)
	end
	local all: Rect? = nil
	for _, child in object:GetChildren() do
		local rect = if child:IsA("GuiObject") and child.Visible then rectOf(child) else nil
		if rect then
			local sum: Rect = all or rect
			all = {
				Left = math.min(sum.Left, rect.Left),
				Top = math.min(sum.Top, rect.Top),
				Right = math.max(sum.Right, rect.Right),
				Bottom = math.max(sum.Bottom, rect.Bottom),
			}
		end
	end
	return all
end

local function touches(a: Rect, b: Rect): boolean
	return a.Left < b.Right and b.Left < a.Right and a.Top < b.Bottom and b.Top < a.Bottom
end

-- Le rectangle de `card` si elle est affichée en ce moment ; `own` : écran laissé de côté.
local function shownRect(card: Card, own: Instance?): Rect?
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local screen = if playerGui then playerGui:FindFirstChild(card.Screen) else nil
	local found = if screen and screen ~= own and screen:IsA("ScreenGui") and screen.Enabled then screen:FindFirstChild(card.Path, true) else nil
	return if screen and found and found:IsA("GuiObject") and shown(found, screen) then cardRect(card, found) else nil
end

-- Les cartes affichées en ce moment, sauf celles de l'écran de `object`.
local function visibleCards(object: GuiObject, soft: boolean): { { Name: string, Rect: Rect } }
	local list = {}
	local own, order = screenOf(object), TopSpace.OrderOn()
	for _, card in CARDS do
		local rect = if (soft or not card.Soft) and (order or not card.Order) then shownRect(card, own) else nil
		if rect then
			table.insert(list, { Name = card.Screen .. "." .. card.Path, Rect = rect })
		end
	end
	return list
end

-- Le rectangle qu'aura `object` à la place `rest` ; nil : tailles inconnues (écran pas encore dessiné).
function rectAt(object: GuiObject, rest: UDim2, scale: number?, anchor: Vector2?): Rect?
	local parent: any = object.Parent
	local size: Vector2? = object.AbsoluteSize
	if parent == nil or parent.AbsoluteSize == nil or parent.AbsolutePosition == nil or size == nil or size.X <= 0 or size.Y <= 0 then
		return nil
	end
	local factor = 1 / math.max(scale or 1, 0.01)
	local width, height = size.X * factor, size.Y * factor
	local own = anchor or object.AnchorPoint
	local left = parent.AbsolutePosition.X + parent.AbsoluteSize.X * rest.X.Scale + rest.X.Offset - own.X * width
	local top = parent.AbsolutePosition.Y + parent.AbsoluteSize.Y * rest.Y.Scale + rest.Y.Offset - own.Y * height
	return { Left = left, Top = top, Right = left + width, Bottom = top + height }
end

-- L-1053 : l'annonce d'un événement, sur l'écran neuf (attribut EventTopV4 : EventTopController). Une offre ne vient pas avec elle, et
-- lui laisse la place si elle est déjà là.
local function eventBefore(object: GuiObject): boolean
	local screen = screenOf(object)
	if screen == nil or screen.Name ~= OFFER_SCREEN or Players.LocalPlayer:GetAttribute("EventTopV4") ~= true then
		return false
	end
	local events = if screen.Parent then screen.Parent:FindFirstChild("UI_EventTop") else nil
	for _, name in EVENT_PANELS do
		local panel = if events then events:FindFirstChild(name) else nil
		if events and panel and shown(panel, events) then
			return true
		end
	end
	return false
end

function TopSpace.Taken(object: GuiObject, rest: UDim2, scale: number?): string?
	if not TopSpace.On() then
		return nil
	elseif eventBefore(object) then
		return "UI_EventTop"
	end
	local mine = rectAt(object, rest, scale)
	if mine == nil then
		return nil
	end
	for _, card in visibleCards(object, true) do
		if touches(mine, card.Rect) then
			return card.Name
		end
	end
	return nil
end

function TopSpace.Below(object: GuiObject, rest: UDim2, scale: number?, anchor: Vector2?): UDim2
	if not TopSpace.On() then
		return rest
	end
	local mine = rectAt(object, rest, scale, anchor)
	if mine == nil then
		return rest
	end
	local cards = visibleCards(object, false)
	local screen = screenOf(object)
	for _, card in CARDS do
		if card.Under and screen and screen.Name == card.Screen and object.Name == card.Path then
			mine.Bottom += below(object, card.Under) / math.max(scale or 1, 0.01)
		end
	end
	local origin = if screen then screen.AbsolutePosition.Y else 0
	-- Rangée des événements (EventTop/Under) : son bas, en px de l'écran entier.
	local row = Players.LocalPlayer:GetAttribute("EventTopBottom")
	if type(row) == "number" and screen and screen.IgnoreGuiInset then
		table.insert(cards, { Name = "UI_EventTop.Row", Rect = { Left = mine.Left, Top = origin, Right = mine.Right, Bottom = origin + row - GAP } })
	end
	local shift = 0
	for _ = 1, #cards do -- sous une carte, il peut y en avoir une autre
		local moved: Rect = { Left = mine.Left, Top = mine.Top + shift, Right = mine.Right, Bottom = mine.Bottom + shift }
		local lower = shift
		for _, card in cards do
			if touches(moved, card.Rect) then
				lower = math.max(lower, card.Rect.Bottom + GAP - mine.Top)
			end
		end
		if lower == shift then
			break
		end
		shift = lower
	end
	if shift <= 0 or (screen and mine.Bottom + shift > origin + screen.AbsoluteSize.Y * LOWEST) then
		return rest
	end
	return rest + UDim2.fromOffset(0, math.ceil(shift))
end

---------------------------------------------------------------- L-1045 : un seul bandeau tout en haut

function TopSpace.Banner(): string?
	local playerGui = if TopSpace.OrderOn() then Players.LocalPlayer:FindFirstChildOfClass("PlayerGui") else nil
	if playerGui == nil then
		return nil
	end
	for _, banner in BANNERS do
		for _, name in banner.Screens do
			local screen = playerGui:FindFirstChild(name)
			local object = if screen and banner.Path then screen:FindFirstChild(banner.Path, true) else screen
			if screen and object and shown(object, screen) then
				return banner.Name
			end
		end
	end
	return nil
end

local listeners: { () -> () } = {}

local function changed()
	for _, fn in listeners do
		task.spawn(fn)
	end
end

function TopSpace.OnChange(fn: () -> ())
	if not TopSpace.OrderOn() then
		return
	end
	table.insert(listeners, fn)
	if #listeners > 1 then
		return
	end
	local paths: { [string]: { string } } = {} -- écran : ses éléments suivis en plus d'Enabled
	for _, banner in BANNERS do
		for _, name in banner.Screens do
			paths[name] = {}
		end
	end
	for _, cards in { CARDS, LEAVING } do
		for _, card in cards do
			paths[card.Screen] = paths[card.Screen] or {}
			table.insert(paths[card.Screen], card.Path)
		end
	end
	local function watch(screen: Instance)
		if paths[screen.Name] == nil or not screen:IsA("ScreenGui") then
			return
		end
		screen:GetPropertyChangedSignal("Enabled"):Connect(changed)
		for _, path in paths[screen.Name] do
			local object = screen:FindFirstChild(path, true)
			if object and object:IsA("GuiObject") then
				object:GetPropertyChangedSignal("Visible"):Connect(changed)
			end
		end
		changed()
	end
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	playerGui.ChildAdded:Connect(watch)
	for _, screen in playerGui:GetChildren() do
		watch(screen)
	end
end

function TopSpace.Crowded(): string?
	for _, card in CARDS do
		if not card.Soft and not card.Order and shownRect(card, nil) then
			return card.Screen .. "." .. card.Path
		end
	end
	return nil
end

function TopSpace.Leaving(object: GuiObject): boolean
	local mine = arrivalRect(object) or rectOf(object)
	for _, card in LEAVING do
		local rect = shownRect(card, nil)
		if rect and mine and touches(rect, mine) then
			return true
		end
	end
	return false
end

function TopSpace.RunBottom(): number?
	local rect = shownRect(CARDS[1], nil)
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local screen = if playerGui then playerGui:FindFirstChild(CARDS[1].Screen) else nil
	return if rect and screen and screen:IsA("ScreenGui") then rect.Bottom - screen.AbsolutePosition.Y + GAP else nil
end

-- L-1050 point 14 : la rangée des événements se met dessous (EventTopController).
function TopSpace.ZoneBottom(): number?
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local screen = if playerGui then playerGui:FindFirstChild("UI_ZoneBanner") else nil
	local banner = if screen then screen:FindFirstChild("Banner") else nil
	if screen == nil or banner == nil or not screen:IsA("ScreenGui") or not banner:IsA("GuiObject") or banner:GetAttribute("Icon_Zone1") == nil or not shown(banner, screen) then
		return nil
	end
	local rect = arrivalRect(banner) or restRect(banner)
	return if rect then rect.Bottom - screen.AbsolutePosition.Y + GAP else nil
end

return TopSpace
