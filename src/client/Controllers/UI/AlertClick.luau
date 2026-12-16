--!strict
-- AlertClick (L-935 point 28, Clément 16/12 : « cliquer sur un ! ouvre directement l'écran concerné » ; Cantin 17/12 : au clic
-- sur le « ! », pas d'ouverture seule ; Features.AlertBadgeOpens / AlertBadgeOpensDev, lu à chaque appui et à chaque ouverture ;
-- client). Module d'aide de Motion (rangé dans Controllers/UI : le Loader ne le démarre pas), servi aux contrôleurs par
-- Motion.AlertClicks et Motion.AlertTab.
--
-- Cause : les pastilles « ! » de Clément (UI/AlertBadge : un Frame, enfant de son bouton) sont posées à cheval sur le coin
-- du bouton (alerts_claimall_build : centre à 0,975 × 0,1 du bouton, plus de la moitié dehors ; TabAlert des onglets
-- au-dessus du bord). Roblox ne donne le clic d'un bouton que dans son propre rectangle : un appui sur la partie de la
-- pastille qui dépasse n'ouvrait rien.
--
-- Allumé :
--   - Wire(owner, fire) : un appui sur une pastille allumée (enfant de `owner` dont le nom finit par « Alert », sans autre
--     bouton entre les deux), relâché sans glisser (ClickZone.TouchSlop px), appelle fire(input) : le même clic que le
--     bouton. Si le bouton a reçu le même appui (InputBegan de `owner` à SAME_PRESS s près, pastille posée sur lui), c'est
--     le bouton qui clique : rien en plus (jamais deux clics, donc jamais un écran ouvert puis refermé).
--   - Pick(current, order, pending) : l'onglet à montrer à l'ouverture par le bouton à pastille : l'onglet actuel s'il a
--     quelque chose à faire, sinon le premier de `order` qui en a, sinon l'actuel (V0).
-- Coupé : aucun clic donné par une pastille, Pick n'est pas appelé (Motion.AlertTab rend l'onglet actuel) : comme avant.
--
-- API (client) :
--   AlertClick.On() -> boolean
--   AlertClick.Wire(owner, fire)                 une fois par élément (sans effet la deuxième fois)
--   AlertClick.Pick(current, order, pending) -> string

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UiMotion = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("UiMotion"))

local MOUSE1 = Enum.UserInputType.MouseButton1
local TOUCH = Enum.UserInputType.Touch
local SUFFIX = "Alert" -- IndexAlert, RewardsAlert, TabAlert, SlotAlert, WorldTab.Alert… (Contract/UI)
local SAME_PRESS = 0.1 -- V0 proposé, absent du doc : s entre l'appui vu par la pastille et par son bouton (le même appui)
local SLOP = UiMotion.ClickZone.TouchSlop -- px de glissé au-delà desquels ce n'est plus un clic (liste qui défile)
local MAX_PRESSES = 8 -- appuis sans relâché gardés au plus

type Press = {
	owner: GuiObject,
	badge: GuiObject,
	input: InputObject,
	kind: Enum.UserInputType,
	x: number,
	y: number,
	at: number,
	fire: (InputObject) -> (),
}

local AlertClick = {}

local wired: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local ownerAt: { [Instance]: number } = setmetatable({}, { __mode = "k" }) :: any
local presses: { Press } = {}
local listening: boolean? = nil

function AlertClick.On(): boolean
	local ok, value = pcall(function(): any
		local shared = ReplicatedStorage:FindFirstChild("Shared")
		local module = if shared then shared:FindFirstChild("LiveFeatures") else nil
		if module == nil or not module:IsA("ModuleScript") then
			return false
		end
		return (require(module :: any) :: any).On("AlertBadgeOpens")
	end)
	return ok and value == true
end

local function positionOf(input: InputObject): (number?, number?)
	local ok, x, y = pcall(function(): (number, number)
		local position = input.Position
		return position.X, position.Y
	end)
	if ok and type(x) == "number" and type(y) == "number" then
		return x, y
	end
	return nil, nil
end

local function onEnded(input: InputObject)
	local kind = input.UserInputType
	if kind ~= MOUSE1 and kind ~= TOUCH then
		return
	end
	for index = #presses, 1, -1 do
		local press = presses[index]
		if (kind == MOUSE1 and press.kind == MOUSE1) or press.input == input then
			table.remove(presses, index)
			local seen = ownerAt[press.owner]
			local same = seen ~= nil and math.abs(seen - press.at) <= SAME_PRESS
			local x, y = positionOf(input)
			local still = x ~= nil and y ~= nil and math.abs(x - press.x) <= SLOP and math.abs(y - press.y) <= SLOP
			if not same and still and press.badge.Visible and press.badge.Parent ~= nil and AlertClick.On() then
				task.spawn(press.fire, input)
			end
		end
	end
end

-- InputEnded de UserInputService, branché une fois ; false sans lui (faux Roblox d'un banc).
local function listen(): boolean
	if listening == nil then
		listening = pcall(function()
			(game:GetService("UserInputService") :: any).InputEnded:Connect(onEnded)
		end)
	end
	return listening == true
end

-- Pastilles de `owner` : GuiObject « …Alert » sous lui, sans autre bouton entre les deux (une pastille d'un bouton imbriqué
-- est à ce bouton).
local function badgesOf(owner: Instance): { GuiObject }
	local found: { GuiObject } = {}
	for _, descendant in owner:GetDescendants() do
		if descendant:IsA("GuiObject") and string.sub(descendant.Name, -#SUFFIX) == SUFFIX then
			local parent = descendant.Parent
			while parent ~= nil and parent ~= owner and not parent:IsA("GuiButton") do
				parent = parent.Parent
			end
			if parent == owner then
				table.insert(found, descendant :: GuiObject)
			end
		end
	end
	return found
end

function AlertClick.Wire(owner: GuiObject, fire: (InputObject) -> ())
	if wired[owner] then
		return
	end
	wired[owner] = true
	local badges = badgesOf(owner)
	if #badges == 0 or not listen() then
		return
	end
	owner.InputBegan:Connect(function(input: InputObject)
		local kind = input.UserInputType
		if kind == MOUSE1 or kind == TOUCH then
			ownerAt[owner] = os.clock()
		end
	end)
	for _, badge in badges do
		badge.InputBegan:Connect(function(input: InputObject)
			local kind = input.UserInputType
			if (kind ~= MOUSE1 and kind ~= TOUCH) or not AlertClick.On() then
				return
			end
			local x, y = positionOf(input)
			if x == nil or y == nil then
				return
			end
			if #presses >= MAX_PRESSES then
				table.remove(presses, 1)
			end
			table.insert(presses, { owner = owner, badge = badge, input = input, kind = kind, x = x, y = y, at = os.clock(), fire = fire })
		end)
	end
end

function AlertClick.Pick(current: string, order: { string }, pending: (string) -> boolean): string
	if pending(current) then
		return current
	end
	for _, name in order do
		if pending(name) then
			return name
		end
	end
	return current
end

return AlertClick
