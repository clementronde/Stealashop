--!strict
-- TopMotion (client ; L-1053, Clément 25/12, Features.TopAnnounceV4) : les mouvements du haut de l'écran, les mêmes pour l'entrée de
-- zone et les annonces d'événement. L'ancienne monte hors de l'écran depuis où elle est, la nouvelle descend. Durées et courbes :
-- Config/EventTop.V4. Module d'aide des contrôleurs (sous-dossier UI : le Loader ne le démarre pas) ; chargé seulement avec un écran
-- neuf de Clément. Mouvements réduits (UI/Motion.IsReduced : VISUAL EFFECTS sur OFF, ULTRA PERFORMANCE, réglage de Roblox) : un simple
-- fondu, rien ne bouge.
-- Écrit : Position, ou les transparences le temps d'un fondu, rendues ensuite exactement. Coût : une connexion par image, seulement
-- pendant un mouvement.
--
-- API (client)
--   TopMotion.Drop(object, rest, delay, height?, done?)   entre et s'arrête à `rest` ; height : sa hauteur dessinée, en px, si son cadre
--                                                   n'a pas la bonne (UIScale dans un enfant)
--   TopMotion.Rise(object, rest, height?, done?)    s'en va par le haut ; done : une fois sortie
--   TopMotion.Copy(object, copy, rest, height?, done?)   `copy`, une copie de `object`, s'en va à sa place d'où il en est
--   TopMotion.Rest(object) -> UDim2?                sa place d'arrivée tant qu'elle entre ; nil : arrêtée, ou s'en va
--   TopMotion.Place(object, rest)                   sa place a changé (écran redimensionné) : écrite, ou visée si elle bouge
--   TopMotion.Stop(object, rest)                    arrêt net à `rest`, transparences rendues
--   TopMotion.Fade(object, time, skip?, done?)      s'efface, sauf `skip` et ce qu'il contient ; Stop rend les transparences
--   TopMotion.Play(key, time, delay, step, done?)   step(de 0 à 1) une fois par image ; une seule à la fois par clé
--   TopMotion.Cancel(key)

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local V4 = (require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("EventTop")) :: any).V4
local Motion = require(script.Parent:WaitForChild("Motion")) :: any

type Run = { At: number, Time: number, Step: (number) -> (), Done: (() -> ())? }
type Move = { Rest: UDim2, Away: number, Entering: boolean }
type Tint = { Object: any, Property: string, Shown: number }

local EDGE = 4 -- px : bien au-dessus du bord
local UNKNOWN = 0.5 -- écran jamais dessiné, taille inconnue : sorti d'une demi-hauteur d'écran

local TopMotion = {}

local runs: { [any]: Run } = {}
local moves: { [Instance]: Move } = {}
local tints: { [Instance]: { Tint } } = {} -- éléments dont les transparences ne sont pas celles de Clément
local connection: RBXScriptConnection? = nil

---------------------------------------------------------------- une valeur par image

local function step(dt: number)
	for key, run in table.clone(runs) do
		if runs[key] ~= run then
			continue -- remplacée ou arrêtée par une autre, dans cette image
		end
		run.At += dt
		run.Step(math.clamp(run.At / run.Time, 0, 1))
		if run.At >= run.Time and runs[key] == run then
			runs[key] = nil
			if run.Done then
				run.Done()
			end
		end
	end
	if next(runs) == nil and connection then
		connection:Disconnect()
		connection = nil
	end
end

function TopMotion.Play(key: any, time: number, delay: number, stepper: (number) -> (), done: (() -> ())?)
	runs[key] = { At = -delay, Time = time, Step = stepper, Done = done }
	stepper(0)
	if connection == nil then
		connection = RunService.Heartbeat:Connect(step)
	end
end

function TopMotion.Cancel(key: any)
	runs[key] = nil
end

---------------------------------------------------------------- transparences

local function tintsOf(object: Instance, skip: Instance?): { Tint }
	local list: { Tint } = {}
	local function add(item: Instance, property: string)
		local shown = (item :: any)[property]
		if type(shown) == "number" and shown < 1 then
			table.insert(list, { Object = item, Property = property, Shown = shown })
		end
	end
	local all = object:GetDescendants()
	table.insert(all, object)
	for _, item in all do
		if skip and (item == skip or item:IsDescendantOf(skip)) then
			continue
		elseif item:IsA("GuiObject") then
			add(item, "BackgroundTransparency")
			if item:IsA("TextLabel") or item:IsA("TextButton") then
				add(item, "TextTransparency")
				add(item, "TextStrokeTransparency")
			elseif item:IsA("ImageLabel") or item:IsA("ImageButton") then
				add(item, "ImageTransparency")
			end
		elseif item:IsA("UIStroke") then
			add(item, "Transparency")
		end
	end
	return list
end

-- alpha : 1 = comme Clément l'a fait, 0 = rien.
local function tint(object: Instance, alpha: number, skip: Instance?)
	local list = tints[object] or tintsOf(object, skip)
	tints[object] = list
	for _, item in list do
		item.Object[item.Property] = if alpha >= 1 then item.Shown else 1 - (1 - item.Shown) * alpha
	end
	if alpha >= 1 then
		tints[object] = nil
	end
end

function TopMotion.Fade(object: Instance, time: number, skip: Instance?, done: (() -> ())?)
	TopMotion.Play(object, time, 0, function(u: number)
		tint(object, 1 - u, skip)
	end, done)
end

---------------------------------------------------------------- entrer, sortir

-- Px à faire monter pour être hors de l'écran entier.
local function outside(object: any, rest: UDim2, height: number?): number
	local parent = object.Parent
	local screen, tall = parent.AbsoluteSize.Y, object.AbsoluteSize.Y
	if screen <= 0 or tall <= 0 then
		return math.max(screen, 400) * UNKNOWN
	end
	local shown = height or tall
	local middle = rest.Y.Scale * screen + rest.Y.Offset + (0.5 - object.AnchorPoint.Y) * tall
	local top = GuiService:GetInsetArea(Enum.ScreenInsets.None).Min.Y - parent.AbsolutePosition.Y -- le bord, dans les px de son parent
	return math.max(middle + shown / 2 - top, 0) + EDGE
end

local function write(object: any, move: Move)
	local rest = move.Rest
	object.Position = if move.Away == 0 then rest else UDim2.new(rest.X.Scale, rest.X.Offset, rest.Y.Scale, rest.Y.Offset - move.Away)
end

function TopMotion.Drop(object: GuiObject, rest: UDim2, delay: number, height: number?, done: (() -> ())?)
	local move: Move = { Rest = rest, Away = 0, Entering = true }
	local reduced = Motion.IsReduced()
	moves[object] = move
	TopMotion.Play(object, if reduced then V4.FadeTime else V4.DropTime, delay, function(u: number)
		if reduced then
			tint(object, u)
		else
			local back = V4.DropBack
			move.Away = outside(object, move.Rest, height) * -((back + 1) * (u - 1) ^ 3 + back * (u - 1) ^ 2)
		end
		write(object, move)
	end, function()
		moves[object] = nil
		(object :: any).Position = move.Rest
		if done then
			done()
		end
	end)
end

local function rise(object: GuiObject, rest: UDim2, from: number, height: number?, done: (() -> ())?)
	local move: Move = { Rest = rest, Away = from, Entering = false }
	local reduced = Motion.IsReduced()
	moves[object] = move
	TopMotion.Play(object, if reduced then V4.FadeTime else V4.RiseTime, 0, function(u: number)
		if reduced then
			tint(object, 1 - u)
		else
			move.Away = from + (math.max(outside(object, move.Rest, height), from) - from) * u * u
		end
		write(object, move)
	end, done)
end

function TopMotion.Rise(object: GuiObject, rest: UDim2, height: number?, done: (() -> ())?)
	local move = moves[object]
	rise(object, rest, if move then move.Away else 0, height, done)
end

function TopMotion.Copy(object: GuiObject, copy: GuiObject, rest: UDim2, height: number?, done: (() -> ())?)
	local move = moves[object]
	rise(copy, rest, if move then move.Away else 0, height, function()
		moves[copy], tints[copy] = nil, nil
		if done then
			done()
		end
	end)
end

function TopMotion.Rest(object: Instance): UDim2?
	local move = moves[object]
	return if move and move.Entering then move.Rest else nil
end

function TopMotion.Place(object: GuiObject, rest: UDim2)
	local move = moves[object]
	if move then
		move.Rest = rest
	else
		object.Position = rest
	end
end

function TopMotion.Stop(object: GuiObject, rest: UDim2)
	runs[object], moves[object] = nil, nil
	if tints[object] then
		tint(object, 1)
	end
	object.Position = rest
end

return TopMotion
