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
-- API (client) :
--   TopSpace.On() -> boolean
--   TopSpace.Taken(object, rest) -> string?          la carte affichée qui toucherait `object` à la place `rest` ; nil : libre
--   TopSpace.Below(object, rest, scale?, anchor?) -> UDim2   `rest`, ou plus bas sous ce qui est affiché. scale : échelle passagère
--                                                    de l'objet (UIScale en cours) ; anchor : son AnchorPoint au repos

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LiveFeatures = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("LiveFeatures"))

type Card = { Screen: string, Path: string, List: boolean?, Soft: boolean? }
type Rect = { Left: number, Top: number, Right: number, Bottom: number }

local SWITCH = "TopNoOverlap"
local GAP = 8 -- px, comme sous la rangée des événements (EventTop/Under, note de Clément)
local LOWEST = 0.75 -- part de la hauteur de l'écran : plus bas, la carte cacherait le jeu, elle garde sa place

-- List : cadre plus large que son dessin, mesuré sur ses enfants visibles. Soft : s'efface tout seul devant une carte du joueur
-- (chrono du braquage, entrée de zone), elle ne se décale donc pas pour lui.
local CARDS: { Card } = {
	{ Screen = "UI_Escape", Path = "SecuredBanner" },
	{ Screen = "UI_Escape", Path = "Card" },
	{ Screen = "UI_StealWin", Path = "Panel" },
	{ Screen = "UI_Revenge", Path = "Panel" },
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

local TopSpace = {}

function TopSpace.On(): boolean
	return LiveFeatures.On(SWITCH)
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

local function cardRect(card: Card, object: GuiObject): Rect?
	if not card.List then
		return rectOf(object)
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

-- Les cartes affichées en ce moment, sauf celles de l'écran de `object`.
local function visibleCards(object: GuiObject, soft: boolean): { { Name: string, Rect: Rect } }
	local list = {}
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local own = screenOf(object)
	if playerGui == nil then
		return list
	end
	for _, card in CARDS do
		local screen = playerGui:FindFirstChild(card.Screen)
		local found = if screen and screen ~= own and (soft or not card.Soft) then screen:FindFirstChild(card.Path, true) else nil
		if screen and found and found:IsA("GuiObject") and shown(found, screen) then
			local rect = cardRect(card, found)
			if rect then
				table.insert(list, { Name = card.Screen .. "." .. card.Path, Rect = rect })
			end
		end
	end
	return list
end

-- Le rectangle qu'aura `object` à la place `rest` ; nil : tailles inconnues (écran pas encore dessiné).
local function rectAt(object: GuiObject, rest: UDim2, scale: number?, anchor: Vector2?): Rect?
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

function TopSpace.Taken(object: GuiObject, rest: UDim2): string?
	if not TopSpace.On() then
		return nil
	end
	local mine = rectAt(object, rest)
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

return TopSpace
