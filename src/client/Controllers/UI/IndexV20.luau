--!strict
-- UI/IndexV20 (L-1064, Clément 26/12 ; Features.IndexV20 / IndexV20Dev, client) : ce que l'Index v20 a de propre, pour
-- IndexController (qui garde les données, les clics et les réclamations). Spécification : docs/claude/notes/2026-12-26_index_v20.md ;
-- modèle qui marche : la fonction preview de tools/clement/index-v20/exemple_ui_index_v20.luau. Module d'aide rangé dans
-- Controllers/UI : le Loader ne le démarre pas. Sans lui (bancs à liste de modules fixe) : l'Index d'avant.
--
--   IndexV20.Is(inst) -> boolean             l'écran de Clément, reconnu à son attribut UiLot (nommé UI_Index_v20 ou UI_Index)
--   IndexV20.Visual(item) -> (carte, fiche, Box)   Config/IndexVisual ; objet absent : DisplayName, image entière
--   IndexV20.Lines(text) -> number           lignes d'un nom
--   IndexV20.Arrange(frame, key)             copie les attributs <key>Pos et <key>Size dans Position et Size
--   IndexV20.Fit(image, box, ratio)          partie dessinée de l'image (gauche, haut, droite, bas) à la taille de sa case
--   IndexV20.Icon(frame, paths, texture?, box, ratio)   image et place des icônes `paths` (et de leur ombre)
--   IndexV20.Backdrop(gui, frame, name)      fond de `frame` = l'image en attribut `name` de l'écran (« Card_Rare »)
--   IndexV20.Backdrops(gui) -> { string }    toutes ces images, à précharger
--   IndexV20.Pager(list, track, model) -> Pager    défilement d'une zone à la fois (voir plus bas)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Items = require(Shared:WaitForChild("Config"):WaitForChild("Items"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local Motion = require(script.Parent:WaitForChild("Motion"))

export type Box = { number }
type Visual = { Card: string, Panel: string, Box: Box }
type Table = { Items: { [string]: Visual }, Zones: { [number]: Box }, Prizes: { [string]: Box } }

local TABLE = (require(Shared:WaitForChild("Config"):WaitForChild("IndexVisual")) :: any) :: Table

local LOT = "index_v20"
local SCREENS = { "UI_Index_v20", "UI_Index" } -- un aperçu (_PHONE_CLAUDE) porte aussi l'attribut : jamais pris
local WHOLE: Box = { 0, 0, 1, 1 } -- Box inconnue : l'image entière
local BACKDROPS = { "^Card_%a+$", "^Item_%a+$", "^Zone_%d+$", "^Prize_%d+$" }

local IndexV20 = {
	Screen = SCREENS[1],
	-- V0 de la note : curseur et barre UNLOCKED jamais plus petits.
	ThumbMin = 0.125,
	FillMin = 0.045,
}

function IndexV20.Is(inst: Instance): boolean
	return inst:IsA("ScreenGui") and table.find(SCREENS, inst.Name) ~= nil and inst:GetAttribute("UiLot") == LOT
end

function IndexV20.Visual(item: Items.Item): (string, string, Box)
	local visual = TABLE.Items[item.Id]
	if visual == nil then
		return item.DisplayName, item.DisplayName, WHOLE
	end
	return visual.Card, visual.Panel, visual.Box
end

function IndexV20.ZoneBox(zone: number): Box
	return TABLE.Zones[zone] or WHOLE
end

function IndexV20.PrizeBox(iconName: string?): Box
	return (if iconName then TABLE.Prizes[iconName] else nil) or WHOLE
end

function IndexV20.Lines(text: string): number
	return select(2, string.gsub(text, "\n", "")) + 1
end

function IndexV20.Arrange(frame: Instance, key: string)
	for _, descendant in frame:GetDescendants() do
		local position = descendant:GetAttribute(key .. "Pos")
		if position ~= nil then
			local object = descendant :: any
			object.Position = position
			object.Size = descendant:GetAttribute(key .. "Size")
		end
	end
end

function IndexV20.Fit(image: GuiObject, box: Box, ratio: number)
	local s = math.min(ratio / (box[3] - box[1]), 1 / (box[4] - box[2]))
	image.Size = UDim2.fromScale(s / ratio, s)
	-- Motion.Placed : la fiche rejoue son sursaut (recentré) quand on touche une autre carte pendant le premier.
	image.Position = Motion.Placed(image, UDim2.fromScale(0.5 - (box[1] + box[3]) / 2 * s / ratio, 0.5 - (box[2] + box[4]) / 2 * s))
end

function IndexV20.Icon(frame: Instance, paths: { string }, texture: string?, box: Box, ratio: any)
	for _, path in paths do
		local image = Find.path(frame, path)
		if image and (image:IsA("ImageLabel") or image:IsA("ImageButton")) then
			local label = image :: any
			if texture and label.Image ~= texture then
				label.Image = texture
			end
			if type(ratio) == "number" and ratio > 0 then
				IndexV20.Fit(label, box, ratio)
			end
		end
	end
end

function IndexV20.Backdrop(gui: Instance, frame: Instance?, name: string)
	local image = gui:GetAttribute(name)
	local backdrop = if frame then frame:FindFirstChild("Backdrop") else nil
	if type(image) == "string" and image ~= "" and backdrop and backdrop:IsA("ImageLabel") and backdrop.Image ~= image then
		backdrop.Image = image
	end
end

function IndexV20.Backdrops(gui: Instance): { string }
	local images: { string } = {}
	for name, value in gui:GetAttributes() do
		for _, pattern in BACKDROPS do
			if string.match(name, pattern) and type(value) == "string" and value ~= "" then
				table.insert(images, value)
			end
		end
	end
	return images
end

------------------------------------------------------------------------------
-- Défilement d'une zone à la fois
------------------------------------------------------------------------------
-- Une section remplit la liste : `rank` est la zone voulue et la liste s'arrête toujours à (rank - 1) x la hauteur d'une
-- section. Le défilement de Roblox reste allumé (il suit le doigt, annule le clic d'une carte glissée, retient la molette) ;
-- ce module décide seulement où il s'arrête :
--   - molette : un cran = une zone (les petits pas d'un pavé tactile s'additionnent) ;
--   - doigt : au relâché, la zone voisine si le glissement passe SWIPE de la hauteur, sinon la même (élan coupé) ;
--   - ScrollTrack et son curseur : appui ou glissement, la zone à cette hauteur ;
--   - manette : une carte sélectionnée montre sa zone (Select) ; stick ou autre mouvement : la zone la plus proche, SETTLE s
--     après le dernier mouvement.
-- La hauteur est relue à chaque arrêt et à chaque changement de taille : ouverture animée, écran tourné, rien à refaire.
-- Fermé : aucun signal d'entrée branché.

-- V0 du code (pas dans la note) : glissement d'une zone à l'autre, part de la hauteur qui change de zone, repos avant recalage.
local SLIDE = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local SWIPE = 0.12
local SETTLE = 0.12
local WHEEL_PAUSE = 0.3 -- s sans molette : les petits pas repartent de zéro
local STILL = 1 -- px : la liste est à sa place
local TRACK_REACH = 2 -- la piste fait 8 px de large : prise à deux largeurs de chaque côté (la liste et la fiche sont plus loin)

local TOUCH = Enum.UserInputType.Touch
local MOUSE1 = Enum.UserInputType.MouseButton1
local MOVE = Enum.UserInputType.MouseMovement
local WHEEL = Enum.UserInputType.MouseWheel

export type Pager = {
	Open: () -> (),
	Close: () -> (),
	Go: (rank: number, instant: boolean?) -> (),
	Fit: () -> (), -- tailles changées : hauteur du canevas, et la liste revient à sa zone
	Moved: () -> (), -- CanvasPosition changée
	Rank: () -> number,
}

local function inside(object: GuiObject, point: Vector3, reach: number): boolean
	local at, size = object.AbsolutePosition, object.AbsoluteSize
	local extra = size.X * reach
	return point.X >= at.X - extra and point.X <= at.X + size.X + extra and point.Y >= at.Y and point.Y <= at.Y + size.Y
end

-- sections() : les sections affichées, dans l'ordre (la première donne la hauteur).
function IndexV20.Pager(list: ScrollingFrame, track: GuiObject?, sections: () -> { GuiObject }): Pager
	local rank = 1
	local opened = false
	local tween: Tween? = nil
	local touch: { input: InputObject, y: number }? = nil
	local grab: any = nil -- appui sur la piste : l'InputObject du doigt, ou MOUSE1
	local wheel, wheelAt = 0, -math.huge
	local settling = 0
	local inputs: { RBXScriptConnection } = {}

	local function height(): number
		local first = sections()[1]
		return if first then first.AbsoluteSize.Y else 0
	end

	local function target(): number
		return (rank - 1) * height()
	end

	local function stop()
		local current = tween
		tween = nil
		if current then
			current:Cancel()
		end
		list.ScrollingEnabled = true
	end

	local function place()
		local y = target()
		if math.abs(list.CanvasPosition.Y - y) > 0.01 then
			list.CanvasPosition = Vector2.new(0, y)
		end
	end

	local function go(wanted: number, instant: boolean?)
		rank = math.clamp(wanted, 1, math.max(#sections(), 1))
		stop()
		if instant or Motion.IsReduced() or math.abs(list.CanvasPosition.Y - target()) <= STILL then
			place()
			return
		end
		local created = TweenService:Create(list, SLIDE, { CanvasPosition = Vector2.new(0, target()) })
		tween = created
		created.Completed:Connect(function()
			if tween == created then
				stop()
				place() -- taille changée pendant le glissement
			end
		end)
		created:Play()
	end

	-- Mouvement que ce module n'a pas demandé (élan, stick) : après SETTLE s de repos, la zone la plus proche.
	local function moved()
		if not opened or tween ~= nil or touch ~= nil or math.abs(list.CanvasPosition.Y - target()) <= STILL then
			return
		end
		settling += 1
		local token = settling
		task.delay(SETTLE, function()
			local h = height()
			if token == settling and opened and tween == nil and touch == nil and h > 0 then
				go(math.round(list.CanvasPosition.Y / h) + 1)
			end
		end)
	end

	local function trackRank(y: number): number
		local bar = track :: GuiObject
		local share = (y - bar.AbsolutePosition.Y) / math.max(bar.AbsoluteSize.Y, 1)
		return math.floor(share * #sections()) + 1
	end

	local function onBegan(input: InputObject)
		local kind = input.UserInputType
		if kind ~= TOUCH and kind ~= MOUSE1 then
			return
		end
		if track and inside(track, input.Position, TRACK_REACH) then
			grab = if kind == TOUCH then input else MOUSE1
			go(trackRank(input.Position.Y))
		elseif kind == TOUCH and touch == nil and inside(list, input.Position, 0) then
			stop() -- le doigt reprend la liste
			touch = { input = input, y = input.Position.Y }
		end
	end

	local function onChanged(input: InputObject)
		local kind = input.UserInputType
		if kind == WHEEL then
			if not inside(list, input.Position, 0) then
				return
			end
			local now = os.clock()
			wheel = (if now - wheelAt > WHEEL_PAUSE then 0 else wheel) + input.Position.Z
			wheelAt = now
			if math.abs(wheel) >= 1 then
				local step = if wheel > 0 then -1 else 1
				wheel = 0
				go(rank + step)
			end
		elseif grab ~= nil and (input == grab or (kind == MOVE and grab == MOUSE1)) then
			local wanted = math.clamp(trackRank(input.Position.Y), 1, math.max(#sections(), 1))
			if wanted ~= rank then
				go(wanted)
			end
		end
	end

	local function onEnded(input: InputObject)
		if grab ~= nil and (input == grab or (grab == MOUSE1 and input.UserInputType == MOUSE1)) then
			grab = nil
		end
		local start = touch
		if start == nil or input ~= start.input then
			return
		end
		touch = nil
		local delta = input.Position.Y - start.y
		local step = 0
		if input.UserInputState ~= Enum.UserInputState.Cancel and math.abs(delta) > SWIPE * height() then
			step = if delta < 0 then 1 else -1
		end
		go(rank + step)
		if tween ~= nil then
			list.ScrollingEnabled = false -- coupe l'élan du doigt ; rendu à l'arrêt (stop)
		end
	end

	local function close()
		opened = false
		for _, connection in inputs do
			connection:Disconnect()
		end
		table.clear(inputs)
		touch, grab, wheel = nil, nil, 0
		stop()
	end

	return {
		Open = function()
			close()
			opened = true
			local service = game:GetService("UserInputService")
			table.insert(inputs, service.InputBegan:Connect(onBegan))
			table.insert(inputs, service.InputChanged:Connect(onChanged))
			table.insert(inputs, service.InputEnded:Connect(onEnded))
		end,
		Close = close,
		Go = go,
		Moved = moved,
		Fit = function()
			-- Canevas en part de la fenêtre (donc juste aussi pendant l'ouverture animée) : la dernière zone s'arrête à sa place.
			local h, window, count = height(), list.AbsoluteWindowSize.Y, #sections()
			if count == 0 or h <= 0 or window <= 0 then
				return
			end
			local part = h / window
			local wanted = (count - 1) * part + math.max(part, 1)
			if list.AutomaticCanvasSize ~= Enum.AutomaticSize.None then
				list.AutomaticCanvasSize = Enum.AutomaticSize.None
			end
			if math.abs(list.CanvasSize.Y.Scale - wanted) > 1e-3 or list.CanvasSize.Y.Offset ~= 0 then
				list.CanvasSize = UDim2.new(0, 0, wanted, 0)
			end
			if tween == nil and touch == nil then
				settling += 1 -- un recalage en attente compterait avec l'ancienne hauteur
				place()
			end
		end,
		Rank = function(): number
			return rank
		end,
	}
end

return IndexV20
