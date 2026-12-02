--!strict
-- Reveal/Card (client, L-568 ; chef UI 2026-11-29, benchmark des ouvertures, points 8, 9 et 13 ; validé par Cantin en DEV
-- le 02/12) : la carte BB_Reveal au-dessus de l'objet révélé. Module d'aide de RevealController (sous-dossier : le Loader
-- ne le démarre pas). Valeurs : Config/Reveal.Card. Seulement avec Features.RevealCardV2 (partout) ou RevealCardV2Dev
-- (jeu DEV, Config/ProductIds.IsDev) ; coupé, RevealController fait exactement comme avant.
--   - Enabled() -> boolean : l'interrupteur, lu à chaque appel (LiveFeatures : rallumable sans republier).
--   - Reduced() -> boolean : « animations réduites » (Settings.VfxReduced, ou ReducedMotionEnabled de Roblox).
--   - IsNew(player, itemId) -> boolean : l'objet n'est pas dans l'Index de ce joueur (attribut Index.Attribute posé par
--     IndexService). L'objet sorti d'un colis n'y entre qu'une fois ramené en zone safe (IndexService.Discover) : lu au
--     début de la scène, il dit si c'est une première obtention. Attribut absent (profil pas encore chargé) : false.
--   - Begin(board) -> State? (après l'écriture des textes) : chaque enfant visible de Lines (texte, contour, fond,
--     image, UIStroke) passe à la transparence 1, puis Step les montre un par un selon RevealOrder (rang parmi les
--     lignes visibles ; sans RevealOrder : avec les dernières), à RevealStagger s d'écart : fondu de FadeTime s et
--     UIScale de RevealPop à 1 en PopTime s (Back Out). Rien ne jaillit. nil : rien à faire (aucune ligne).
--   - Step(state, dt) -> boolean : vrai une fois tout montré (valeurs d'origine remises exactement, UIScale du code retiré).
--   - Finish(state) : tout montré d'un coup (fin de scène, animations réduites).
--   - Lift(board) -> number? : moitié de la hauteur de la carte en studs (Size.Y.Scale), nil pour une carte en pixels.
--   - FocusSeconds(rarity) -> number : secondes de HUD caché au moment fort (0 : rien).
--   - FocusSpec() -> HudMask.Spec : le masque inverse (FocusHide, FocusAlso).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Reveal = require(Config:WaitForChild("Reveal"))
local Features = require(Config:WaitForChild("Features"))
local ProductIds = require(Config:WaitForChild("ProductIds"))
local Logic = require(script.Parent:WaitForChild("Logic"))

local CFG = Reveal.Card

-- Facultatifs (arbre d'un banc sans eux) : réglage des effets et Index.
local function optional(name: string): any
	local module = Config:FindFirstChild(name)
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end
local SettingsConfig: any = optional("Settings")
local IndexConfig: any = optional("Index")

local Card = {}

type Prop = { instance: Instance, property: string, value: number }
type Line = {
	object: GuiObject,
	slot: number,
	props: { Prop },
	scale: UIScale?,
	scaleBase: number,
	created: boolean,
	done: boolean,
}
export type State = {
	t: number,
	stagger: number,
	pop: number,
	lines: { Line },
	finished: boolean,
}

function Card.Enabled(): boolean
	local f: any = Features
	return f.RevealCardV2 == true or (f.RevealCardV2Dev == true and ProductIds.IsDev == true)
end

function Card.Reduced(): boolean
	if SettingsConfig and type(SettingsConfig.VfxReduced) == "function" then
		local ok, reduced = pcall(SettingsConfig.VfxReduced, Players.LocalPlayer)
		if ok and reduced == true then
			return true
		end
	end
	local ok, value = pcall(function(): any
		return (game:GetService("GuiService") :: any).ReducedMotionEnabled
	end)
	return ok and value == true
end

function Card.IsNew(player: Player?, itemId: string): boolean
	if player == nil or IndexConfig == nil or type(IndexConfig.Decode) ~= "function" then
		return false
	end
	local text = player:GetAttribute(IndexConfig.Attribute)
	if type(text) ~= "string" then
		return false
	end
	local ok, discovered = pcall(IndexConfig.Decode, text)
	if not ok or type(discovered) ~= "table" then
		return false
	end
	return discovered[itemId] ~= true
end

local function numberAttribute(board: Instance, name: string, fallback: number): number
	local value = board:GetAttribute(name)
	if type(value) == "number" and value == value and value >= 0 and value < 10 then
		return value
	end
	return fallback
end

-- Propriétés de transparence de `object` et de ses descendants (valeurs d'origine) ; celles déjà à 1 ne bougent pas.
local function collect(object: Instance, out: { Prop })
	local function add(instance: Instance, property: string)
		local value = (instance :: any)[property]
		if type(value) == "number" and value < 1 then
			table.insert(out, { instance = instance, property = property, value = value })
		end
	end
	local function visit(instance: Instance)
		if instance:IsA("TextLabel") or instance:IsA("TextButton") or instance:IsA("TextBox") then
			add(instance, "TextTransparency")
			add(instance, "TextStrokeTransparency")
		end
		if instance:IsA("ImageLabel") or instance:IsA("ImageButton") then
			add(instance, "ImageTransparency")
		end
		if instance:IsA("GuiObject") then
			add(instance, "BackgroundTransparency")
		elseif instance:IsA("UIStroke") then
			add(instance, "Transparency")
		end
	end
	visit(object)
	for _, descendant in object:GetDescendants() do
		visit(descendant)
	end
end

local function setAlpha(line: Line, alpha: number)
	for _, prop in line.props do
		local value = if alpha >= 1 then prop.value else 1 + (prop.value - 1) * alpha
		pcall(function()
			(prop.instance :: any)[prop.property] = value
		end)
	end
end

local function settle(line: Line)
	if line.done then
		return
	end
	line.done = true
	setAlpha(line, 1)
	local scale = line.scale
	if scale then
		if line.created then
			scale:Destroy()
		else
			scale.Scale = line.scaleBase
		end
	end
end

function Card.Begin(board: Instance): State?
	local container: Instance = board:FindFirstChild(CFG.Lines, true) or board
	local visible: { GuiObject } = {}
	for _, child in container:GetChildren() do
		if child:IsA("GuiObject") and child.Visible then
			table.insert(visible, child)
		end
	end
	if #visible == 0 then
		return nil
	end
	-- Rangs : les RevealOrder distincts des lignes visibles, dans l'ordre (pas de trou pour une ligne cachée).
	local orders: { number } = {}
	for _, object in visible do
		local value = object:GetAttribute(CFG.OrderAttribute)
		if type(value) == "number" and table.find(orders, value) == nil then
			table.insert(orders, value)
		end
	end
	table.sort(orders)
	local last = math.max(#orders - 1, 0)
	local state: State = {
		t = 0,
		stagger = numberAttribute(board, CFG.StaggerAttribute, CFG.Stagger),
		pop = numberAttribute(board, CFG.PopAttribute, CFG.Pop),
		lines = {},
		finished = false,
	}
	for _, object in visible do
		local value = object:GetAttribute(CFG.OrderAttribute)
		local index = if type(value) == "number" then table.find(orders, value) else nil
		local line: Line = {
			object = object,
			slot = if index then index - 1 else last,
			props = {},
			scale = nil,
			scaleBase = 1,
			created = false,
			done = false,
		}
		collect(object, line.props)
		local existing = object:FindFirstChildOfClass("UIScale")
		if existing then
			line.scale = existing
			line.scaleBase = existing.Scale
		else
			local scale = Instance.new("UIScale")
			scale.Name = CFG.ScaleName
			scale.Parent = object
			line.scale = scale
			line.created = true
		end
		local scale = line.scale
		if scale then
			scale.Scale = line.scaleBase * state.pop
		end
		setAlpha(line, 0)
		table.insert(state.lines, line)
	end
	return state
end

function Card.Step(state: State, dt: number): boolean
	if state.finished then
		return true
	end
	state.t += dt
	local all = true
	for _, line in state.lines do
		if line.done then
			continue
		end
		local since = state.t - line.slot * state.stagger
		if since <= 0 then
			all = false
			continue
		end
		local fade = if CFG.FadeTime > 0 then math.min(since / CFG.FadeTime, 1) else 1
		local grow = if CFG.PopTime > 0 then math.min(since / CFG.PopTime, 1) else 1
		if fade >= 1 and grow >= 1 then
			settle(line)
			continue
		end
		all = false
		setAlpha(line, fade)
		local scale = line.scale
		if scale and scale.Parent ~= nil then
			scale.Scale = line.scaleBase * (state.pop + (1 - state.pop) * Logic.backOut(grow))
		end
	end
	if all then
		state.finished = true
	end
	return all
end

function Card.Finish(state: State)
	for _, line in state.lines do
		settle(line)
	end
	state.finished = true
end

function Card.Lift(board: BillboardGui): number?
	local y = board.Size.Y
	if y.Scale > 0 and y.Offset == 0 then
		return y.Scale / 2
	end
	return nil
end

function Card.FocusSeconds(rarity: string): number
	local value = (CFG.FocusSeconds :: any)[rarity]
	return if type(value) == "number" and value > 0 then value else 0
end

function Card.FocusSpec(): { HideScreens: { string }, Also: { string } }
	return { HideScreens = table.clone(CFG.FocusHide), Also = table.clone(CFG.FocusAlso) }
end

return Card
