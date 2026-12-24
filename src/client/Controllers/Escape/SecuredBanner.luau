--!strict
-- SecuredBanner (22/12, L-999, Features.SecuredBanner ; client) : le bandeau de Clément (UI_Escape.SecuredBanner) quand le joueur
-- ramène un objet d'un magasin PNJ : il tombe du haut, reste, remonte. Il prend la place de Card, Banner, Veil et SecuredFx, cachés
-- pendant ce temps. Le flash, les sons, le champ de vision et l'extinction de l'écran restent à UiFeelController, qui l'appelle.
-- Note de Clément : docs/claude/notes/2026-12-22_bandeau_objet_vole.md ; durées et courbes : Config/UiMotion.SecuredBanner.
-- Position de repos, tailles et couleurs relues sur ses éléments ; tout ce qui est écrit ici est remis par Stop. Module d'aide
-- (sous-dossier : le Loader ne le démarre pas) ; élément absent : ignoré.
--
-- API (client) :
--   SecuredBanner.Find(screen) -> GuiObject?       le bandeau de cet écran ; nil : pas livré, l'appelant garde l'ancien écran
--   SecuredBanner.Play(screen, { ItemId, Income }) -> boolean   Income = revenu du serveur ($/s) ; faux : rien n'a été touché
--   SecuredBanner.Leave()                          remonte (Out.Time s) ; l'appelant éteint l'écran ensuite
--   SecuredBanner.Stop()                           tout revient comme Clément l'a posé

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local SPEC = require(Config:WaitForChild("UiMotion")).SecuredBanner
local Items = require(Config:WaitForChild("Items"))
local Rarities = require(Config:WaitForChild("Rarities"))
local Formulas = require(Config:WaitForChild("Formulas"))
local Format = require(Shared:WaitForChild("Format"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local RarityFx = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("RarityFx"))
local Motion = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("Motion"))

-- Cantin 24/12 (Features.TopNoOverlap) : le bandeau se met sous ce qui est déjà en haut (UI/TopSpace) et y reste s'il en arrive ;
-- les annonces attendent sa fin (UI/TopSlot). Modules absents (bancs) ou coupé : à sa place, comme avant.
local function helper(name: string): any
	local ui = script.Parent.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild(name) else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end
local SLOT_KEY = "Secured"
local WATCH = 0.1 -- s entre deux regards tant que le bandeau est à l'écran

export type Info = { ItemId: string, Income: number? }
type Saved = { object: Instance, property: string, value: any }
type State = {
	banner: GuiObject,
	rest: UDim2,
	anchor: Vector2, -- au repos : Motion.Center le change le temps de l'animation
	leaving: boolean?,
	saved: { Saved },
	created: { UIScale },
	tweens: { Tween },
	rarity: GuiObject?, -- élément où RarityFx est posé
}

local SecuredBanner = {}

local state: State? = nil

-- Écrit une propriété en gardant la valeur de Clément (la première seulement).
local function write(current: State, object: Instance, property: string, value: any)
	for _, saved in current.saved do
		if saved.object == object and saved.property == property then
			(object :: any)[property] = value
			return
		end
	end
	table.insert(current.saved, { object = object, property = property, value = (object :: any)[property] });
	(object :: any)[property] = value
end

local function play(current: State, tween: Tween)
	table.insert(current.tweens, tween)
	tween:Play()
end

-- L'UIScale de l'élément (celui de Clément s'il y en a un, sinon un passager) et sa valeur de repos.
local function scaleOf(current: State, object: GuiObject): (UIScale, number)
	local found = object:FindFirstChildOfClass("UIScale")
	if found then
		local own = found :: UIScale
		write(current, own, "Scale", own.Scale)
		return own, own.Scale
	end
	local made = Instance.new("UIScale")
	made.Name = SPEC.ScaleName
	made.Parent = object
	Motion.Center(object, made) -- L-1025 : grossit autour de son centre
	table.insert(current.created, made)
	return made, 1
end

local function setText(current: State, path: string, text: string): TextLabel?
	local label = Find.path(current.banner, path)
	if label == nil or not label:IsA("TextLabel") then
		return nil
	end
	write(current, label, "Text", text)
	return label :: TextLabel
end

local function fill(current: State, info: Info, def: Items.Item)
	local rarity = Rarities.ById[def.Rarity]
	setText(current, "ItemName", string.upper(def.DisplayName)) -- L-1042 : en capitales ; sans RarityFx : il reste blanc
	local label = setText(current, "Rarity", rarity.DisplayNameUpper)
	if label then
		current.rarity = label
		RarityFx.Apply(label, def.Rarity)
	end
	-- Revenu du serveur tel quel ; absent (serveur sans revenu) : le même repli que la carte (CatchSceneController).
	local income: number = info.Income or Formulas.RoundIncome(Formulas.ItemIncome(def.Id, nil))
	setText(current, "Income", `+{Format.money(income)}/s`)
	local icon = Find.path(current.banner, "ItemIcon")
	if icon and icon:IsA("ImageLabel") then
		local ok, image = pcall(function(): string?
			return (require(Shared:WaitForChild("Contract"):WaitForChild("Icons")) :: any).get(def.Id)
		end)
		if ok and type(image) == "string" and image ~= "" then
			write(current, icon, "Image", image)
		else
			write(current, icon, "Visible", false) -- objet sans icône livrée : jamais l'image d'exemple
		end
	end
	local style = SPEC.StylePrefix .. (SPEC.StyleOf[def.Rarity] or def.Rarity)
	for _, child in current.banner:GetDescendants() do
		if child:IsA("GuiObject") and string.sub(child.Name, 1, #SPEC.StylePrefix) == SPEC.StylePrefix then
			write(current, child, "Visible", child.Name == style)
		end
	end
	local glow = Find.path(current.banner, "Glow")
	if glow and glow:IsA("GuiObject") then
		local period = SPEC.GlowPeriod[def.Rarity]
		write(current, glow, "Visible", period ~= nil)
		if period then
			local from = (glow :: GuiObject).Rotation
			write(current, glow, "Rotation", from)
			-- un tour entier, plus long que l'affichage : la rotation ne s'arrête jamais à l'écran
			play(current, TweenService:Create(glow, TweenInfo.new(period, Enum.EasingStyle.Linear), { Rotation = from + 360 }))
		end
	end
end

local function above(current: State): UDim2
	return current.rest - UDim2.new(0, 0, SPEC.Drop, 0)
end

function SecuredBanner.Find(screen: ScreenGui): GuiObject?
	local found = Find.path(screen, SPEC.Name)
	return if found and found:IsA("GuiObject") then found :: GuiObject else nil
end

-- Sa place en ce moment ; `scale` : échelle passagère du bandeau.
local function placeOf(current: State, scale: number): UDim2
	local space = helper("TopSpace")
	return if space and space.On() then space.Below(current.banner, current.rest, scale, current.anchor) else current.rest
end

function SecuredBanner.Stop()
	local current = state
	state = nil
	if current == nil then
		return
	end
	local slot = helper("TopSlot")
	if slot then
		slot.Release(SLOT_KEY)
	end
	for _, tween in current.tweens do
		tween:Cancel()
	end
	for _, scale in current.created do
		local object = scale.Parent
		scale:Destroy()
		if object and object:IsA("GuiObject") then
			Motion.Uncenter(object, scale)
		end
	end
	if current.rarity then
		RarityFx.Clear(current.rarity)
	end
	for _, saved in current.saved do
		if saved.object.Parent ~= nil then
			(saved.object :: any)[saved.property] = saved.value
		end
	end
end

function SecuredBanner.Play(screen: ScreenGui, info: Info): boolean
	SecuredBanner.Stop()
	local banner = SecuredBanner.Find(screen)
	local def = Items.ById[info.ItemId]
	if banner == nil or def == nil then
		return false
	end
	local current: State = { banner = banner, rest = banner.Position, anchor = banner.AnchorPoint, saved = {}, created = {}, tweens = {}, rarity = nil }
	state = current
	for _, name in SPEC.Hide do
		local part = Find.path(screen, name)
		if part and part:IsA("GuiObject") then
			write(current, part, "Visible", false)
		end
	end
	write(current, banner, "Visible", false)
	write(current, banner, "Position", above(current))
	fill(current, info, def)
	local scale, full = scaleOf(current, banner)
	scale.Scale = full * SPEC.In.From
	local space, slot = helper("TopSpace"), helper("TopSlot")
	local spaced = space ~= nil and space.On()
	if spaced and slot and slot.On() then
		slot.Hold(SLOT_KEY, SPEC.In.Delay + SPEC.Hold + SPEC.Out.Time)
	end
	task.delay(SPEC.In.Delay, function()
		if state ~= current or banner.Parent == nil then
			return
		end
		local target = placeOf(current, SPEC.In.From)
		banner.Visible = true
		local tweenInfo = TweenInfo.new(SPEC.In.Time, SPEC.In.Style, SPEC.In.Direction)
		play(current, TweenService:Create(banner, tweenInfo, { Position = Motion.Placed(banner, target) }))
		play(current, TweenService:Create(scale, tweenInfo, { Scale = full }))
		if not spaced then
			return
		end
		task.wait(SPEC.In.Time)
		while state == current and not current.leaving do
			local want = placeOf(current, 1)
			if want ~= target then
				target = want
				play(current, TweenService:Create(banner, TweenInfo.new(SPEC.Out.Time, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = Motion.Placed(banner, want) }))
			end
			task.wait(WATCH)
		end
	end)
	local icon = Find.path(banner, "ItemIcon")
	if icon and icon:IsA("GuiObject") then
		local pop, rest = scaleOf(current, icon :: GuiObject)
		local rise = TweenInfo.new(SPEC.Pop.Time / 2, SPEC.Pop.Style, SPEC.Pop.Direction)
		local fall = TweenInfo.new(SPEC.Pop.Time / 2, SPEC.Pop.ReturnStyle, SPEC.Pop.Direction)
		task.delay(SPEC.Pop.Delay, function()
			if state == current and pop.Parent ~= nil then
				play(current, TweenService:Create(pop, rise, { Scale = rest * SPEC.Pop.Peak }))
			end
		end)
		task.delay(SPEC.Pop.Delay + SPEC.Pop.Time / 2, function()
			if state == current and pop.Parent ~= nil then
				play(current, TweenService:Create(pop, fall, { Scale = rest }))
			end
		end)
	end
	return true
end

function SecuredBanner.Leave()
	local current = state
	if current == nil or current.banner.Parent == nil then
		return
	end
	current.leaving = true
	local info = TweenInfo.new(SPEC.Out.Time, SPEC.Out.Style, SPEC.Out.Direction)
	play(current, TweenService:Create(current.banner, info, { Position = Motion.Placed(current.banner, above(current)) }))
end

return SecuredBanner
