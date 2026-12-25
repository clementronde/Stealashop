--!strict
-- EventTop/View (client ; L-1030, Features.EventTop) : l'écran UI_EventTop de Clément (la copie du joueur), rempli et animé. Module
-- d'aide de EventTopController, qui décide quoi montrer ; ici, aucune règle de jeu.
--
-- Écrit : textes, visibilité, images et dégradés pris dans Looks, largeur des cartes et des titres (attributs de Looks), places, et les
-- UIScale « PopScale » (chacun sur un cadre posé par son milieu : tout grossit depuis le milieu). Jamais une police, un contour, une
-- couleur ni une taille à lui. Row.UIListLayout est retiré de la copie : la rangée est placée ici, pour que les cartes glissent.
-- Coût : une animation = un tween de Roblox ; rien n'est fait par image.
--
-- L-1053 (Features.TopAnnounceV4) : écran de Clément du 25/12 (View.IsV4) : seulement des annonces, montrées par EventTop/Announce ; la
-- rangée, la liste et les dernières secondes ne servent plus.
--
--   View.IsV4(gui) -> boolean             écran du 25/12 : un Looks.<Id> porte AnnounceTitle
--   View.Missing(gui, v4?) -> string?     premier élément du contrat absent (nil : écran complet)
--   View.new(gui, iconOf, v4?) -> View    prépare la copie, tout caché
--   view:Layout(kind, margin?, zone?) -> ()   échelles et marges pour la taille de l'écran ; kind = HudDevice.Kind() ; jamais à moins de
--                                         `margin` px du haut (télé, L-980), ni de `zone` px (sous l'entrée de zone, L-1050)
--   view:Widths() -> widths, maxWidth     pour Model.Row
--   view:Row(slots, now) / Tick(slots, now, beat) / ShowRow(on)   la rangée
--   view:Announce(panel, spec, alive)     une annonce, jusqu'à sa sortie (yield) ; alive() faux : elle sort tout de suite
--   view:Fill(panel, spec) -> { Part }    ses textes et ses couleurs, chaque élément à l'échelle 0 ; dans l'ordre d'entrée
--   view:Last(title, seconds?)            les 10 dernières secondes ; seconds = nil : caché
--   view:List(entries?, now)              la liste ; nil : cachée
--   view:Bottom(covered?) -> number?      px de l'écran entier sous ce qui est montré, avec l'écart ; nil : rien. Sous l'entrée de zone :
--                                         comme à sa place, rien d'autre ne se montre avec cette entrée

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local AdminAbuse = require(Config:WaitForChild("AdminAbuse")) :: any
local LiveEvents = require(Config:WaitForChild("LiveEvents")) :: any
local Settings = require(Config:WaitForChild("EventTop")) :: any
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local Format = require(Shared:WaitForChild("Format")) :: any
local Model = require(script.Parent:WaitForChild("Model"))

type Entry = Model.Entry
type Slot = Model.Slot
type Card = { Frame: any, Pop: UIScale, Template: string, Key: string, X: number, Width: number, Red: boolean }
export type Part = { Scale: UIScale, Time: number }
export type BoostLine = { Look: string, Factor: string?, Time: string }
export type Spec = {
	Look: string?,
	Event: string?,
	Title: string?,
	Time: string?,
	Lines: { BoostLine }?, -- StartEvent : BoostList ; StartBoosts2 à 5 : les cartes
	Same: boolean?, -- StartBoosts2 à 5 : même durée
	Mutation: { Name: string, Factor: string }?,
	Cash: string?,
	Items: string?,
	Zone: number?, -- L-1053 : « %d » d'Action
}

local TEXTS = Settings.Texts
local PANELS = { "StartEvent", "StartBoosts2", "StartBoosts3", "StartBoosts4", "StartBoosts5", "Recap", "LastSeconds", "ListPanel" }
local CARDS = { "CardFull", "CardShort", "Tile", "CardMore", "CardTarget" }
-- Éléments lus, par racine (Contract/UI en donne la même liste, avec les classes).
local NEEDED: { [string]: { string } } = {
	Row = { "DeviceScale" },
	RowHit = {},
	CardFull = { "Pop.PopScale", "Pop.Face.Look", "Pop.RedEdge", "Pop.RedFace", "Pop.Body.EventIcon", "Pop.Body.EventTitle.Look", "Pop.Body.BoostList.Template.Pop.Icon", "Pop.Body.BoostList.Template.Pop.FactorLabel", "Pop.Body.EffectText", "Pop.Body.EventTimer", "Pop.Mutation.MutationTag", "Pop.Mutation.MutationFactor" },
	CardShort = { "Pop.PopScale", "Pop.Face.Look", "Pop.RedEdge", "Pop.RedFace", "Pop.EventIcon", "Pop.FactorLabel", "Pop.EventTitle", "Pop.EventTimer" },
	Tile = { "Pop.PopScale", "Pop.Face.Look", "Pop.RedEdge", "Pop.RedFace", "Pop.EventIcon", "Pop.EventTimer" },
	CardMore = { "Pop.PopScale", "Pop.MoreLabel" },
	CardTarget = { "Pop.PopScale", "Pop.Face.Look", "Pop.RedEdge", "Pop.RedFace", "Pop.EventIcon", "Pop.TitleRow.EventTitle", "Pop.TitleRow.ZoneLabel", "Pop.EventTimer", "Pop.HPBar.Fill", "Pop.HPBar.HPText" },
	StartEvent = { "Pop.PopScale", "Pop.Face.Look", "Pop.EventIcon.PopScale", "Pop.EventTitle.PopScale", "Pop.EventTitle.Look", "Pop.EventTimer.PopScale", "Pop.BoostList.Template.Pop.PopScale", "Pop.BoostList.Template.Pop.Icon", "Pop.BoostList.Template.Pop.FactorLabel", "Pop.MutationRow.PopScale", "Pop.MutationRow.EffectText", "Pop.MutationRow.MutationFactor" },
	Recap = { "Pop.PopScale", "Pop.Face.Look", "Pop.EventIcon.PopScale", "Pop.EventTitle.PopScale", "Pop.CashGained.PopScale", "Pop.CashGained.AmountLabel", "Pop.ItemsGained.PopScale", "Pop.ItemsGained.Icon", "Pop.ItemsGained.AmountLabel" },
	LastSeconds = { "Pop.PopScale", "Pop.EventTitle", "Pop.EventNumber.PopScale" },
	ListPanel = { "Pop.PopScale", "Pop.List.UIListLayout", "Pop.List.Template.Look", "Pop.List.Template.Icon", "Pop.List.Template.BoostName", "Pop.List.Template.SourceText", "Pop.List.Template.EventTimer" },
	Looks = {},
}
for count = 2, 5 do
	local list = { "Pop.PopScale", "Pop.EventTitle.PopScale", "Pop.EventTimer.PopScale", "Pop.BoostList.Template.Pop.PopScale", "Pop.BoostList.Template.Pop.Face.Look" }
	if count == 2 then
		table.insert(list, "Pop.EventTitleSide.PopScale")
	end
	local kinds: { string } = if count <= 3 then { "SameTime", "OwnTime", "SameTimeLong", "OwnTimeLong" } else { "SameTime", "OwnTime" }
	for _, name in kinds do
		for _, child in { "Icon", "FactorLabel", "BoostName" } do
			table.insert(list, `Pop.BoostList.Template.Pop.{name}.{child}`)
		end
		if string.sub(name, 1, 3) == "Own" then
			table.insert(list, `Pop.BoostList.Template.Pop.{name}.EventTimer`)
		end
	end
	NEEDED[`StartBoosts{count}`] = list
end

local View = {}
View.__index = View

local function at(root: Instance, path: string): any
	return Find.path(root, path)
end

local ATTRIBUTES = { "ScalePhone", "ScaleLarge", "ScaleFull", "TopSmall", "TopPhone", "TopLarge", "TopTv", "MaxWidthSmall", "MaxWidthPhone" }

function View.IsV4(gui: Instance?): boolean
	local looks = if gui then gui:FindFirstChild("Looks") else nil
	local list: { Instance } = if looks then looks:GetChildren() else {}
	for _, look in list do
		if type(look:GetAttribute("AnnounceTitle")) == "string" then
			return true
		end
	end
	return false
end

function View.Missing(gui: Instance, v4: boolean?): string?
	for _, name in ATTRIBUTES do
		if type(gui:GetAttribute(name)) ~= "number" then
			return `attribut {name}`
		end
	end
	for root, paths in NEEDED do
		local found = gui:FindFirstChild(root)
		if found == nil then
			return root
		end
		for _, path in paths do
			if at(found, path) == nil and not (v4 and root == "StartEvent" and path == "Pop.Face.Look") then -- L-1053 : rien derrière les lettres
				return `{root}.{path}`
			end
		end
	end
	return nil
end

local function tween(object: Instance, time: number, style: Enum.EasingStyle, direction: Enum.EasingDirection, goal: { [string]: any })
	TweenService:Create(object, TweenInfo.new(time, style, direction), goal):Play()
end

-- Grossit depuis `from` fois la taille d'arrivée, Back Out.
local function pop(scale: UIScale, from: number, to: number, time: number)
	scale.Scale = from * to
	tween(scale, time, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Scale = to })
end

local function setText(label: any, text: string)
	if label.Text ~= text then
		label.Text = text
	end
end

local function setWidth(object: any, width: number)
	object.Size = UDim2.new(0, width, object.Size.Y.Scale, object.Size.Y.Offset)
end

-- Ligne droite entre les points { x, y } ; en proportion avant le premier et après le dernier.
local function scaleAt(points: { { number } }, x: number): number
	local first, last = points[1], points[#points]
	if x <= first[1] then
		return first[2] * x / first[1]
	elseif x >= last[1] then
		return last[2] * x / last[1]
	end
	for index = 2, #points do
		local a, b = points[index - 1], points[index]
		if x <= b[1] then
			return a[2] + (b[2] - a[2]) * (x - a[1]) / (b[1] - a[1])
		end
	end
	return last[2]
end
View.ScaleAt = scaleAt

local function idle() end

function View.new(gui: any, iconOf: (string) -> string?, v4: boolean?): any
	local self: any = setmetatable({
		gui = gui,
		iconOf = iconOf,
		v4 = v4 == true,
		drop = 0, -- L-1053 : px (du panneau) dont l'annonce à l'écran est descendue
		lifted = false, -- L-1053 : l'annonce s'en va, le haut est libre
		flying = 0, -- L-1053 : emblèmes en vol
		leave = idle, -- L-1053 : posés par EventTop/Announce : l'annonce à l'écran s'en va ; elle reprend sa place, l'écran a changé
		moved = idle,
		width = gui.StartEvent.Size.X.Offset, -- L-1053 : largeur de Clément, sans AnnounceWidth
		row = gui.Row,
		cards = {} :: { [string]: Card },
		gap = 6,
		scale = 1,
		announce = 1,
		top = 8,
		home = 8, -- top, sans l'entrée de zone
		maxWidth = 500,
		listToken = 0,
		panel = nil :: string?, -- annonce, dernières secondes : ce qui a pris la place de la rangée
		rowOn = false,
		leavingUntil = 0, -- os.clock() : une carte finit de sortir
		rowWidth = 0,
	}, View)
	local layout = gui.Row:FindFirstChildOfClass("UIListLayout")
	if layout then
		self.gap = layout.Padding.Offset
		layout:Destroy()
	end
	for _, name in PANELS do
		gui[name].Visible = false
	end
	for _, name in CARDS do
		gui[name].Visible = false
	end
	gui.Row.Visible = false
	gui.RowHit.Visible = false
	-- Looks est une réserve, et un Folder ne cache pas ce qu'il contient : ses 14 icônes, pleine taille, couvraient tout l'écran dès
	-- qu'il s'allumait (Cantin, 24/12). Le code n'y lit que l'image et les couleurs.
	for _, object in gui.Looks:GetDescendants() do
		if object:IsA("GuiObject") then
			object.Visible = false
		end
	end
	return self
end

function View.Layout(self: any, kind: string, margin: number?, zone: number?)
	local gui = self.gui
	local size: Vector2 = gui.AbsoluteSize
	local width, height = size.X, size.Y
	if width <= 0 or height <= 0 then
		return
	end
	local phone = gui:GetAttribute("ScalePhone")
	self.scale = if height <= Settings.PhoneHeight
		then phone
		else scaleAt({ { Settings.PhoneHeight, phone }, { Settings.LargeHeight, gui:GetAttribute("ScaleLarge") }, { Settings.FullHeight, gui:GetAttribute("ScaleFull") } }, height)
	self.announce = scaleAt(if self.v4 then Settings.V4.AnnounceScale else Settings.AnnounceScale, width)
	local small = width <= (Settings.SmallWidth + Settings.PhoneWidth) / 2
	self.home = gui:GetAttribute(if kind == "Console" then "TopTv" elseif height >= Settings.BigHeight then "TopLarge" elseif small then "TopSmall" else "TopPhone")
	self.home = math.max(self.home, margin or 0)
	self.top = math.max(self.home, zone or 0)
	local narrow, large = gui:GetAttribute("MaxWidthSmall"), gui:GetAttribute("MaxWidthPhone")
	self.maxWidth = if width >= Settings.PhoneWidth
		then large
		else scaleAt({ { Settings.SmallWidth, narrow }, { Settings.PhoneWidth, large } }, width)
	gui.Row.DeviceScale.Scale = self.scale
	local middle = self.top + gui.Row.Size.Y.Offset / 2 * self.scale
	gui.Row.Position = UDim2.new(0.5, 0, 0, middle)
	gui.RowHit.Position = gui.Row.Position
	if self.v4 then
		self.moved()
		return
	end
	for _, name in PANELS do
		local panel = gui[name]
		local tall = panel.Size.Y.Offset / 2
		-- La liste s'ouvre sous la rangée ; les annonces prennent sa place, au même bord.
		panel.Position = UDim2.new(0.5, 0, 0, if name == "ListPanel" then self:Under(gui.Row.Size.Y.Offset, self.scale) + tall * self.scale else self.top + tall * self.announce)
	end
end

function View.Under(self: any, height: number, scale: number, top: number?): number
	return math.max((top or self.top) + (height + Settings.UnderGap) * scale, Settings.UnderMin)
end

-- covered (L-1045) : la rangée est cachée par un bandeau plus fort, elle va revenir ; ce qui se tient dessous garde sa place.
function View.Bottom(self: any, covered: boolean?): number?
	if self.gui.Enabled ~= true and not covered then
		return nil -- écran masqué (fenêtre ouverte, poursuite)
	elseif self.lifted then
		return nil
	elseif self.panel ~= nil then
		return self:Under(self.gui[self.panel].Size.Y.Offset + self.drop, self.announce, self.home)
	end
	return if self.rowOn then self:Under(self.row.Size.Y.Offset, self.scale, self.home) else nil
end

---------------------------------------------------------------- apparences

function View.LookOf(self: any, name: string?): any
	return if name then self.gui.Looks:FindFirstChild(name) else nil
end

local function gradient(target: any, source: any)
	if target and source then
		target.Color, target.Rotation, target.Offset, target.Transparency = source.Color, source.Rotation, source.Offset, source.Transparency
	end
end

local function picture(target: any, source: any)
	target.Image, target.ImageRectOffset, target.ImageRectSize = source.Image, source.ImageRectOffset, source.ImageRectSize
end

-- Nom affiché d'une entrée ou d'un boost : attribut Title de Looks, sinon celui de Config (LiveEvents, AdminAbuse).
function View.TitleOf(self: any, look: string?, event: string?): string
	local found = self:LookOf(look)
	local title = if found then found:GetAttribute("Title") else nil
	if type(title) == "string" then
		return title
	end
	local kind, id = string.match(look or "", "^(%a+)_(%w+)$")
	local format = if event then LiveEvents.ById[event] elseif kind == "Theme" then AdminAbuse.ThemeById[id] else nil
	return if format then format.DisplayName else ""
end

-- Couleurs et icône de Looks sur un cadre. Sans apparence (événement live) : les couleurs du modèle, l'image de son ancienne pastille.
function View.Dress(self: any, look: string?, event: string?, face: any, icon: any, title: any)
	local found = self:LookOf(look)
	if found then
		gradient(face, found:FindFirstChild("Face"))
		gradient(title, found:FindFirstChild("Title"))
		if icon and found:FindFirstChild("Icon") then
			picture(icon, found.Icon)
			icon.Visible = true
		end
		return
	end
	-- CardFull lui-même n'est jamais rempli (seulement ses copies) : il garde les couleurs de Clément.
	local model = self.gui.CardFull.Pop
	gradient(face, model.Face.Look)
	gradient(title, model.Body.EventTitle:FindFirstChild("Look"))
	if icon then
		local image = if event then self.iconOf(event) else nil
		icon.Visible = image ~= nil
		if image then
			icon.Image = image
		end
	end
end

function View.FullWidth(self: any, entry: Entry): number
	local look = self:LookOf(entry.Look)
	local width = if look then look:GetAttribute(if entry.Theme and entry.Mutation == nil then "WidthNoMutation" else "WidthFull") else nil
	local event = if entry.Event then Settings.Events[entry.Event] else nil
	return if type(width) == "number" then width elseif event then event.Width else self.gui.CardFull.Size.X.Offset
end

function View.Widths(self: any): (Model.Widths, number)
	local gui = self.gui
	return {
		CardShort = gui.CardShort.Size.X.Offset,
		Tile = gui.Tile.Size.X.Offset,
		CardMore = gui.CardMore.Size.X.Offset,
		Gap = self.gap,
		Full = function(entry: Entry): number
			return self:FullWidth(entry)
		end,
	}, self.maxWidth
end

---------------------------------------------------------------- rangée

local function clearClones(list: Instance)
	for _, child in list:GetChildren() do
		if child:IsA("GuiObject") and child.Name ~= "Template" then
			child:Destroy()
		end
	end
end

local function fromTemplate(list: any, name: string, order: number): any
	local copy = list.Template:Clone()
	copy.Name, copy.LayoutOrder, copy.Visible = name, order, true
	copy.Parent = list
	return copy
end

function View.FillCard(self: any, card: Card, slot: Slot, now: number)
	local body = card.Frame.Pop
	local entry = slot.Entry
	if entry == nil then
		setText(body.MoreLabel, string.format(TEXTS.More, slot.More or 0))
		return
	end
	local title = self:TitleOf(entry.Look, entry.Event)
	if slot.Template == "CardFull" then
		local inner = body.Body
		self:Dress(entry.Look, entry.Event, body.Face.Look, inner.EventIcon, inner.EventTitle:FindFirstChild("Look"))
		setText(inner.EventTitle, if entry.Factor then `{entry.Factor} {title}` else title)
		local parts: { Model.Part } = entry.Parts or {}
		inner.BoostList.Visible = #parts > 0
		clearClones(inner.BoostList)
		for index, part in parts do
			local line = fromTemplate(inner.BoostList, part.Look, index)
			self:Dress(part.Look, nil, nil, line.Pop.Icon, nil)
			setText(line.Pop.FactorLabel, part.Text)
		end
		local look = self:LookOf(entry.Look)
		local effect = if look then look:GetAttribute("Effect") elseif entry.Event and Settings.Events[entry.Event] then Settings.Events[entry.Event].Effect else nil
		inner.EffectText.Visible = #parts == 0 and type(effect) == "string"
		if type(effect) == "string" then
			setText(inner.EffectText, effect)
		end
		local mutation = entry.Mutation
		body.Mutation.Visible = mutation ~= nil
		if mutation then
			local tag = if look then look:GetAttribute("MutationTag") else nil
			setText(body.Mutation.MutationTag, if type(tag) == "string" then tag else string.format(TEXTS.MutationTag, mutation.Name))
			setText(body.Mutation.MutationFactor, mutation.Factor)
		else
			-- Sans la case des mutations, le corps prend toute la carte (Looks.WidthNoMutation, WidthFull d'un boost).
			inner.Position, inner.Size = UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1, 1)
		end
	elseif slot.Template == "CardTarget" then
		self:Dress(entry.Look, nil, body.Face.Look, body.EventIcon, body.TitleRow.EventTitle:FindFirstChild("Look"))
		setText(body.TitleRow.EventTitle, title)
		body.TitleRow.ZoneLabel.Visible = entry.Zone ~= nil
		if entry.Zone then
			setText(body.TitleRow.ZoneLabel, string.format(TEXTS.Zone, entry.Zone))
		end
	else
		self:Dress(entry.Look, entry.Event, body.Face.Look, body.EventIcon, if slot.Template == "CardShort" then body.EventTitle:FindFirstChild("Look") else nil)
		if slot.Template == "CardShort" then
			body.FactorLabel.Visible = entry.Factor ~= nil
			body.EventTitle.Visible = entry.Factor == nil
			setText(body.FactorLabel, entry.Factor or "")
			setText(body.EventTitle, title)
		end
	end
	self:FillTime(card, slot, now, false)
end

-- Temps, PV et fin en rouge d'une carte ; beat : une seconde vient de passer.
function View.FillTime(self: any, card: Card, slot: Slot, now: number, beat: boolean)
	local entry = slot.Entry
	if entry == nil then
		return
	end
	local body = card.Frame.Pop
	local left = entry.EndsAt - now
	setText(if slot.Template == "CardFull" then body.Body.EventTimer else body.EventTimer, LiveEvents.FormatTimer(left))
	if slot.Template == "CardTarget" then
		local fill = body.HPBar.Fill
		local part = entry.Progress or math.clamp((entry.HP or 0) / (entry.MaxHP or 1), 0, 1)
		fill.Size = UDim2.new(part, 0, fill.Size.Y.Scale, fill.Size.Y.Offset)
		setText(body.HPBar.HPText, if entry.Progress then string.format("%d%%", math.floor(entry.Progress * 100)) else `{Format.hp(entry.HP)} / {Format.hp(entry.MaxHP)}`)
	end
	local red = entry.Last and left <= Settings.LastSeconds
	if red ~= card.Red then
		card.Red = red
		body.RedEdge.Visible, body.RedFace.Visible = red, red
	end
	if red and beat then
		card.Pop.Scale = Settings.BeatFrom
		tween(card.Pop, Settings.BeatTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Scale = 1 })
	end
end

local function slotKey(slot: Slot): string
	return if slot.Entry then slot.Entry.Key else "More"
end

function View.Row(self: any, slots: { Slot }, now: number)
	local gui, cards = self.gui, self.cards :: { [string]: Card }
	local total = self.gap * math.max(#slots - 1, 0)
	local wanted: { [string]: boolean } = {}
	for _, slot in slots do
		total += slot.Width
		wanted[slotKey(slot)] = true
	end
	self.rowWidth = total
	for key, card in cards do
		if not wanted[key] then
			cards[key] = nil
			local frame = card.Frame
			self.leavingUntil = os.clock() + Settings.LeaveTime
			tween(card.Pop, Settings.LeaveTime, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { Scale = 0 })
			task.delay(Settings.LeaveTime, function()
				frame:Destroy()
			end)
		end
	end
	local x, fresh = -total / 2, 0
	for _, slot in slots do
		local key = slotKey(slot)
		local card: Card? = cards[key]
		local from: number? = if card then card.X + (card.Width - slot.Width) / 2 else nil -- même milieu si la forme change
		if card and card.Template ~= slot.Template then
			card.Frame:Destroy()
			card = nil
		end
		local current: Card
		if card then
			current = card
		else
			local frame = gui[slot.Template]:Clone()
			frame.Name = key
			local scale = frame.Pop.PopScale
			current = { Frame = frame, Pop = scale, Template = slot.Template, Key = key, X = x, Width = slot.Width, Red = false }
			cards[key] = current
			if from == nil then
				local wait = fresh * Settings.CardGap
				fresh += 1
				if wait <= 0 then
					pop(scale, Settings.CardFrom, 1, Settings.CardTime)
				else
					scale.Scale = 0
					task.delay(wait, function()
						if cards[key] == current then
							pop(scale, Settings.CardFrom, 1, Settings.CardTime)
						end
					end)
				end
			end
			frame.Visible = true
			frame.Parent = gui.Row
		end
		self:FillCard(current, slot, now)
		setWidth(current.Frame, slot.Width)
		local goal = UDim2.new(0.5, x, 0, 0)
		if from == nil then
			current.Frame.Position = goal
		elseif from ~= x then
			current.Frame.Position = UDim2.new(0.5, from, 0, 0)
			tween(current.Frame, Settings.GlideTime, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, { Position = goal })
		end
		current.X, current.Width = x, slot.Width
		x += slot.Width + self.gap
	end
	gui.RowHit.Size = UDim2.new(0, math.max(total * self.scale, 44), 0, gui.CardFull.Size.Y.Offset * self.scale + 4)
	self:ShowRow(self.rowOn or #slots > 0)
end

function View.Tick(self: any, slots: { Slot }, now: number, beat: boolean)
	for _, slot in slots do
		local card = self.cards[slotKey(slot)]
		if card then
			self:FillTime(card, slot, now, beat)
		end
	end
end

-- La rangée est montrée, sauf quand une annonce ou les dernières secondes ont pris sa place.
function View.ShowRow(self: any, on: boolean)
	self.rowOn = on and next(self.cards) ~= nil
	local visible = on and self.panel == nil
	self.row.Visible = visible
	self.gui.RowHit.Visible = visible and self.rowOn
end

---------------------------------------------------------------- annonces

local function hidePart(part: any)
	part.PopScale.Scale = 0
end

function View.Fill(self: any, name: string, spec: Spec): { Part }
	local body = self.gui[name].Pop
	local parts: { Part } = {}
	local function part(object: any, time: number)
		hidePart(object)
		table.insert(parts, { Scale = object.PopScale, Time = time })
	end
	if name == "StartEvent" then
		self:Dress(spec.Look, spec.Event, at(body, "Face.Look"), body.EventIcon, body.EventTitle.Look)
		local look = self:LookOf(spec.Look)
		local title = spec.Title or ""
		setText(body.EventTitle, title)
		local width = if look then look:GetAttribute("TitleWidth") else nil
		local wide: number = if type(width) == "number" then width else math.min(#title * Settings.CharWidth, Settings.TitleMax)
		setWidth(body.EventTitle, wide)
		body.EventTitle.Position = UDim2.new(0, Settings.TitleLeft + wide / 2, body.EventTitle.Position.Y.Scale, body.EventTitle.Position.Y.Offset)
		setText(body.EventTimer, spec.Time or "")
		part(body.EventIcon, Settings.TitleTime)
		part(body.EventTitle, Settings.TitleTime)
		part(body.EventTimer, Settings.PartTime)
		local lines: { BoostLine } = spec.Lines or {}
		body.BoostList.Visible = #lines > 0
		clearClones(body.BoostList)
		for index, line in lines do
			local copy = fromTemplate(body.BoostList, line.Look, index)
			self:Dress(line.Look, nil, nil, copy.Pop.Icon, nil)
			setText(copy.Pop.FactorLabel, if line.Factor then `{line.Factor} {self:TitleOf(line.Look, nil)}` else self:TitleOf(line.Look, nil))
			part(copy.Pop, Settings.PartTime)
		end
		local mutation = spec.Mutation
		body.MutationRow.Visible = mutation ~= nil
		if mutation then
			setText(body.MutationRow.EffectText, string.format(TEXTS.Mutation, mutation.Name))
			setText(body.MutationRow.MutationFactor, mutation.Factor)
			part(body.MutationRow, Settings.PartTime)
		end
	elseif name == "Recap" then
		self:Dress(spec.Look, nil, body.Face.Look, body.EventIcon, body.EventTitle:FindFirstChild("Look"))
		self:Dress(spec.Look, nil, nil, body.ItemsGained.Icon, nil)
		setText(body.EventTitle, string.format(TEXTS.Over, spec.Title or ""))
		body.CashGained.Visible, body.ItemsGained.Visible = spec.Cash ~= nil, spec.Items ~= nil
		setText(body.CashGained.AmountLabel, spec.Cash or "")
		setText(body.ItemsGained.AmountLabel, spec.Items or "")
		part(body.EventIcon, Settings.TitleTime)
		part(body.EventTitle, Settings.TitleTime)
		part(body.CashGained, Settings.PartTime)
		part(body.ItemsGained, Settings.PartTime)
	else -- StartBoosts2 à StartBoosts5
		local same = spec.Same == true
		local side = body:FindFirstChild("EventTitleSide")
		body.EventTitle.Visible = not (side and same)
		if side then
			side.Visible = same
		end
		part(if side and same then side else body.EventTitle, Settings.TitleTime)
		body.EventTimer.Visible = same
		setText(body.EventTimer, spec.Time or "")
		part(body.EventTimer, Settings.PartTime)
		local lines: { BoostLine } = spec.Lines or {}
		local list = body.BoostList
		local long = false
		for _, line in lines do
			local look = self:LookOf(line.Look)
			long = long or (look ~= nil and look:GetAttribute("LongName") ~= nil)
		end
		local frameName = if same then "SameTime" else "OwnTime"
		if long and list.Template.Pop:FindFirstChild(frameName .. "Long") then
			frameName ..= "Long"
		end
		clearClones(list)
		for index, line in lines do
			local copy = fromTemplate(list, line.Look, index)
			local look = self:LookOf(line.Look)
			local wide = list.Template:GetAttribute("WideWidth")
			if type(wide) == "number" and look and look:GetAttribute("LongName") ~= nil then
				setWidth(copy, wide)
			end
			for _, kind in { "SameTime", "OwnTime", "SameTimeLong", "OwnTimeLong" } do
				local frame = copy.Pop:FindFirstChild(kind)
				if frame then
					frame.Visible = kind == frameName
				end
			end
			local frame = copy.Pop[frameName]
			self:Dress(line.Look, nil, copy.Pop.Face.Look, frame.Icon, nil)
			setText(frame.FactorLabel, line.Factor or "")
			setText(frame.BoostName, self:TitleOf(line.Look, nil))
			if not same then
				setText(frame.EventTimer, line.Time)
			end
			part(copy.Pop, Settings.PartTime)
		end
	end
	return parts
end

-- Une annonce : le panneau grossit, puis ses éléments l'un après l'autre ; elle reste AnnounceTime s en tout, puis sort.
function View.Announce(self: any, name: string, spec: Spec, alive: () -> boolean)
	local parts = self:Fill(name, spec)
	local panel = self.gui[name]
	local body = panel.Pop

	self.panel = name
	self:ShowRow(self.rowOn)
	panel.Visible = true
	pop(body.PopScale, Settings.PanelFrom, self.announce, Settings.PanelTime)
	local start, next_ = os.clock(), 1
	while alive() do
		local spent = os.clock() - start
		if spent >= Settings.AnnounceTime - 0.001 then
			break
		end
		local due = if next_ <= #parts then Settings.PanelTime + (next_ - 1) * Settings.PartGap else math.huge
		if spent >= due - 0.001 then
			pop(parts[next_].Scale, Settings.PartFrom, 1, parts[next_].Time)
			next_ += 1
		else
			-- Au plus 0,1 s : un vol qui commence coupe l'annonce.
			task.wait(math.min(due - spent, 0.1, Settings.AnnounceTime - spent))
		end
	end
	tween(body.PopScale, Settings.LeaveTime, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { Scale = 0 })
	task.wait(Settings.LeaveTime)
	panel.Visible = false
	if self.panel == name then
		self.panel = nil
	end
end

function View.Last(self: any, title: string, seconds: number?)
	local panel = self.gui.LastSeconds
	if seconds == nil then
		if self.panel == "LastSeconds" then
			self.panel = nil
			panel.Visible = false
			self:ShowRow(self.rowOn)
		end
		return
	end
	local body = panel.Pop
	setText(body.EventTitle, string.format(TEXTS.EndsIn, title))
	setText(body.EventNumber, tostring(seconds))
	if self.panel == nil then
		self.panel = "LastSeconds"
		self:ShowRow(self.rowOn)
		panel.Visible = true
		pop(body.PopScale, Settings.PanelFrom, self.announce, Settings.PanelTime)
	end
	local number = body.EventNumber.PopScale
	number.Scale = Settings.BeatFrom
	tween(number, Settings.BeatTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Scale = 1 })
end

---------------------------------------------------------------- liste

-- « ×2 EVENT · ×2 AD », « ZONE 3 · 18.3K / 30K », « ×1.5 SPEED · ×1.5 CASH »
local function sourceText(entry: Entry): string
	local words: { string } = {}
	for _, source in entry.Sources do
		table.insert(words, if source.Factor then `{AdminAbuse.FactorText(source.Factor)} {source.Text}` else source.Text)
	end
	if entry.Zone then
		table.insert(words, string.format(TEXTS.Zone, entry.Zone))
	end
	if entry.HP and entry.MaxHP then
		table.insert(words, `{Format.hp(entry.HP)} / {Format.hp(entry.MaxHP)}`)
	end
	if #words == 0 then
		local event = if entry.Event then Settings.Events[entry.Event] else nil
		table.insert(words, if event then event.Effect else TEXTS.Event)
	end
	return table.concat(words, TEXTS.Separator)
end

function View.List(self: any, entries: { Entry }?, now: number)
	local panel = self.gui.ListPanel
	local list = panel.Pop.List
	if entries == nil or #entries == 0 then
		self.listOpen = false
		panel.Visible = false
		clearClones(list)
		return
	end
	local signature: { string } = {}
	for _, entry in entries do
		table.insert(signature, entry.Key)
	end
	local same = table.concat(signature, ",")
	if not self.listOpen or self.listKeys ~= same then
		clearClones(list)
		for index, entry in entries do
			local line = fromTemplate(list, entry.Key, index)
			self:Dress(entry.Look, entry.Event, line.Look, line.Icon, nil)
		end
		self.listKeys = same
	end
	for _, entry in entries do
		local line = list[entry.Key]
		local title = self:TitleOf(entry.Look, entry.Event)
		setText(line.BoostName, if entry.Factor then `{entry.Factor} {title}` else title)
		setText(line.SourceText, sourceText(entry))
		setText(line.EventTimer, LiveEvents.FormatTimer(entry.EndsAt - now))
	end
	-- Hauteur du panneau de Clément pour ses 5 lignes, une ligne de plus ou de moins à la fois ; réduit s'il dépasse l'écran.
	local step = list.Template.Size.Y.Offset + list.UIListLayout.Padding.Offset
	local tall = #entries * step - list.UIListLayout.Padding.Offset + 16
	panel.Size = UDim2.new(panel.Size.X.Scale, panel.Size.X.Offset, 0, tall)
	local top = self:Under(self.row.Size.Y.Offset, self.scale)
	local scale = math.min(self.scale, (self.gui.AbsoluteSize.Y - top - 8) / tall)
	panel.Position = UDim2.new(0.5, 0, 0, top + tall * scale / 2)
	if not self.listOpen then
		self.listOpen = true
		panel.Visible = true
		pop(panel.Pop.PopScale, Settings.CardFrom, scale, Settings.CardTime)
	end
end

return View
