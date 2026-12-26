--!strict
-- EventTop/Announce (client ; L-1053, Clément 25/12, Features.TopAnnounceV4) : une annonce sur l'écran neuf de Clément, juste des lettres
-- et une icône. Module d'aide de EventTopController, chargé avec cet écran seulement. Règles et valeurs :
-- docs/claude/notes/2026-12-25_annonces_haut_ecran_v4.md, Config/EventTop.V4.
--
--   - Elle descend de derrière le bord, reste AnnounceTime s, puis ses textes s'effacent et son emblème file en arc jusqu'à la pastille
--     de l'événement, en bas à droite (EventPillsController), en rapetissant.
--   - Coupée (vol, entrée de zone, plus rien à annoncer), sans pastille où aller, ou mouvements réduits : elle remonte, ou s'efface.
-- Écrit dans la copie du joueur : textes, dégradés et images pris dans Looks, places et largeurs dites par ses attributs. Rien d'autre.
--
--   Announce.Play(view, panel, spec, plan)          jusqu'à ce que le haut soit libre (yield) ; l'emblème finit de voler tout seul
--     plan : Alive() faux : elle s'en va ; Leaving() : une offre lui laisse la place, elle attend un instant ; Leaves() : le haut est libre ;
--            Target() -> GuiObject? : l'icône où file l'emblème, ou nil ; Landed() : il y est, ou il n'a pas volé
--   Announce.Fly(view, icon, target, landed)        une copie d'`icon` vole de sa place à l'écran jusqu'à `target`, puis landed()

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Settings = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("EventTop")) :: any
local UI = script.Parent.Parent:WaitForChild("UI")
local Motion = require(UI:WaitForChild("Motion")) :: any
local TopMotion = require(UI:WaitForChild("TopMotion"))

export type Plan = { Alive: () -> boolean, Leaving: () -> boolean, Leaves: () -> (), Target: () -> GuiObject?, Landed: () -> () }

local V4 = Settings.V4

local Announce = {}

local function idle() end

local function setWidth(object: any, width: number)
	object.Size = UDim2.new(0, width, object.Size.Y.Scale, object.Size.Y.Offset)
end

local function numberOf(look: Instance?, name: string): number?
	local value = if look then look:GetAttribute(name) else nil
	return if type(value) == "number" then value else nil
end

-- « %d » = la zone ; sans zone connue, rien plutôt qu'une phrase à trou.
local function actionOf(look: Instance?, zone: number?): string?
	local action = if look then look:GetAttribute("Action") else nil
	if type(action) ~= "string" or action == "" then
		return nil
	elseif string.find(action, "%d", 1, true) == nil then
		return action
	end
	return if zone then (string.gsub(action, "%%d", tostring(zone))) else nil
end

-- Ce que l'écran neuf ajoute à StartEvent, une fois rempli comme avant (View.Fill).
local function dress(view: any, spec: any)
	local panel = view.gui.StartEvent
	local body = panel.Pop
	local look = view:LookOf(spec.Look)
	local wide = numberOf(look, "AnnounceWidth") or view.width
	setWidth(panel, wide)

	local announced = if look then look:GetAttribute("AnnounceTitle") else nil
	if type(announced) == "string" then
		body.EventTitle.Text = announced
	end
	local color = if look then look:FindFirstChild("Announce") else nil
	if color and color:IsA("UIGradient") then
		local own = body.EventTitle.Look
		own.Color, own.Rotation, own.Offset, own.Transparency = color.Color, color.Rotation, color.Offset, color.Transparency
	end
	local shadow = body:FindFirstChild("TitleShadow")
	if shadow then
		local title = body.EventTitle
		shadow.Text = title.Text
		setWidth(shadow, title.Size.X.Offset)
		-- Même place de gauche à droite, même si son point d'ancrage n'est pas celui du titre ; sa hauteur est à Clément.
		local left = title.Position.X.Offset - title.AnchorPoint.X * title.Size.X.Offset
		shadow.Position = UDim2.new(0, left + shadow.AnchorPoint.X * title.Size.X.Offset, shadow.Position.Y.Scale, shadow.Position.Y.Offset)
		shadow.Visible = true
	end
	local action = body:FindFirstChild("ActionText")
	if action then
		local text = actionOf(look, spec.Zone)
		action.Visible = text ~= nil
		action.Text = text or ""
	end

	local list = body.BoostList
	local lines: { any } = spec.Lines or {}
	local lineWidth = numberOf(look, "LineWidth") or V4.LineWidth
	local layout = list:FindFirstChildOfClass("UIListLayout")
	for _, line in lines do
		local copy = list:FindFirstChild(line.Look)
		setWidth(copy, lineWidth)
		copy.Pop.FactorLabel.Text = line.Factor or ""
	end
	local left = numberOf(look, "BoostLeft")
	if left and #lines > 0 then
		-- La liste a juste la largeur de ses copies : son bord gauche est celui de la première, quel que soit son alignement.
		local width = #lines * lineWidth + (#lines - 1) * (if layout then layout.Padding.Offset else 0)
		setWidth(list, width)
		list.Position = UDim2.new(0, left + list.AnchorPoint.X * width, list.Position.Y.Scale, list.Position.Y.Offset)
	end
end

-- `icon`, là où il est à l'écran, file en arc jusqu'à `target` (l'emblème d'une annonce ; l'objet de UI_TutoReward).
function Announce.Fly(view: any, icon: any, target: GuiObject, landed: () -> ())
	local gui = view.gui
	local origin: Vector2 = gui.AbsolutePosition
	local size: Vector2 = icon.AbsoluteSize
	local from = icon.AbsolutePosition + size / 2 - origin
	local copy = icon:Clone()
	local scale = copy:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	scale.Scale = 1
	scale.Parent = copy
	copy.Name = "FlyingIcon"
	copy.AnchorPoint = Vector2.new(0.5, 0.5)
	copy.Size = UDim2.fromOffset(size.X, size.Y)
	copy.Position = UDim2.fromOffset(from.X, from.Y)
	copy.Parent = gui
	view.flying += 1
	TopMotion.Play(copy, V4.FlyTime, 0, function(u: number)
		-- Relu à chaque image : la pastille se décale si un boost arrive ou part pendant le vol.
		local to = target.AbsolutePosition + target.AbsoluteSize / 2 - origin
		local bend = Vector2.new(from.X + (to.X - from.X) * V4.FlyBend, from.Y + (to.Y - from.Y) * (1 - V4.FlyBend))
		local k = if u < 0.5 then 2 * u * u else 1 - 2 * (1 - u) * (1 - u) -- Quad, InOut
		local at = from * ((1 - k) * (1 - k)) + bend * (2 * k * (1 - k)) + to * (k * k)
		copy.Position = UDim2.fromOffset(at.X, at.Y)
		scale.Scale = 1 + (target.AbsoluteSize.Y / math.max(size.Y, 1) - 1) * k
	end, function()
		view.flying -= 1
		copy:Destroy()
		landed()
	end)
end

function Announce.Play(view: any, name: string, spec: any, plan: Plan)
	local panel = view.gui[name]
	local body = panel.Pop
	for _, part in view:Fill(name, spec) do
		part.Scale.Scale = 1 -- elle descend d'un bloc
	end
	view.drop = 0
	if name == "StartEvent" then
		dress(view, spec)
		view.drop = if spec.Mutation then 0 else V4.NoMutationDrop
	end

	-- Sa place : le bord du haut de Clément, agrandie autour de son milieu.
	local function place(): (UDim2, number)
		body.PopScale.Scale = view.announce
		local tall = panel.Size.Y.Offset * view.announce
		return UDim2.new(0.5, 0, 0, view.top + view.drop * view.announce + tall / 2), tall
	end
	local rest, tall = place()
	local leftAt: number? = nil
	local function leave()
		if leftAt then
			return
		end
		leftAt = os.clock()
		TopMotion.Rise(panel, rest, tall)
		task.delay(V4.NextDelay, plan.Leaves) -- pas avant : ce qui est dessous passerait sur elle
	end
	view.panel, view.leave = name, leave
	view.moved = function()
		rest, tall = place()
		TopMotion.Place(panel, rest)
	end
	panel.Visible = true
	TopMotion.Drop(panel, rest, V4.OfferWait, tall) -- au-dessus du bord, le temps qu'une offre s'en aille
	local from = os.clock()
	while leftAt == nil and plan.Alive() and plan.Leaving() and os.clock() - from < V4.OfferWait - 0.05 do
		task.wait()
	end
	if leftAt == nil then
		-- NextDelay : l'entrée de zone qu'elle remplace monte, ce qui est dessous glisse.
		TopMotion.Drop(panel, rest, V4.NextDelay, tall)
	end

	local untilAt = os.clock() + V4.NextDelay + V4.AnnounceTime
	while leftAt == nil and plan.Alive() and untilAt - os.clock() > 0.001 do
		task.wait(math.min(untilAt - os.clock(), 0.1)) -- au plus 0,1 s : un vol qui commence coupe l'annonce
	end
	local flies = leftAt == nil and plan.Alive() and not Motion.IsReduced() and body:FindFirstChild("EventIcon") ~= nil and body.EventIcon.Visible
	local target = if flies then plan.Target() else nil
	if target and leftAt == nil then
		leftAt = os.clock()
		TopMotion.Fade(panel, V4.TextFade, body.EventIcon)
		task.wait(V4.TextFade)
		Announce.Fly(view, body.EventIcon, target, plan.Landed)
		plan.Leaves()
	else
		leave()
		task.wait(math.max((leftAt :: number) + V4.RiseTime - os.clock(), 0))
		plan.Landed()
	end
	panel.Visible = false
	TopMotion.Stop(panel, rest)
	if view.panel == name then
		view.panel, view.leave, view.moved = nil, idle, idle
	end
end

return Announce
