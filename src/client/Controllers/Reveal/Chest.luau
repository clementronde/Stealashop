--!strict
-- Reveal/Chest (client, L-894 ; VFX-011 v5 d'Astra, validée par Clément le 13/12 ; Features.UnboxChestV5 /
-- UnboxChestV5Dev, lu au début de chaque ouverture ; valeurs : Config/RevealChest, Config/Unbox ; partition :
-- Reveal/ChestPlan). L'ouverture du colis v5, jouée par RevealController à la place de Reveal/Unbox et de la révélation
-- qui la suit (Grow, BB_Reveal) quand le serveur envoie un plan : la démo tools/clement/colis_ouverture_v11_demo.luau
-- portée dans le jeu (même partition, mêmes mouvements), sur des copies locales. Module d'aide (sous-dossier : le
-- Loader ne le démarre pas). Rien n'est décidé ici : rareté, objet, luck, cote finale, poids et revenu du serveur.
--
-- Chez l'ouvreur : caméra (Chest.Camera, appliquée par RevealController), textes (ScreenGui « ChestOpenText » du code,
-- ou copie de l'écran modèle Assets/UI/UI_ChestOpen de Clément : jamais masqué par HudMask), sons (un à la fois), perso
-- placé à côté du colis et posé sur l'image Impact d'Unbox_Open (Assets/Animations/Player), puis effacé en local à
-- l'ouverture. Chez les spectateurs : la scène 3D seule (ni caméra, ni textes, ni sons).
-- Ce qui est copié et posé (tout dans ctx.Folder, détruit par Chest.Destroy) : le colis (copie du colis du rayon, sinon
-- BOX_ de la rareté du départ du plan, sinon BOX_<rareté gagnée>), sa doublure, les fragments, une silhouette noire par
-- forme de l'index, l'objet gagné, les effets (Assets/FX, facultatifs) ; aucun script, aucun Highlight, aucun Neon.
-- Coût par image : les pièces du colis (une dizaine), la silhouette montrée (une seule mise à l'échelle par image, rien
-- si sa taille ne bouge pas), les fragments pendant la rupture seulement, quelques faisceaux ; un rayon de caméra.
--
-- API :
--   Chest.Enabled() -> boolean                l'interrupteur dans ce jeu (X, ou XDev dans le jeu DEV) ; illisible : false
--   Chest.Begin(ctx) -> (State?, string?)     nil et la raison : RevealController joue l'ouverture d'avant
--   Chest.Step(state, dt) -> string?          « Done » une fois, à la fin de la partition
--   Chest.Camera(state) -> (CFrame?, number?) plan et champ de vision de l'ouvreur
--   Chest.Release(state) -> fade?             champ de vision à rendre (Unbox.ScreenFade), une fois
--   Chest.Destroy(state)                      tout retiré, perso rendu
--   Chest.GetState(state) -> table            pour un banc

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local UnboxConfig = require(Config:WaitForChild("Unbox")) :: any
local ChestConfig = require(Config:WaitForChild("RevealChest")) :: any
local Items = require(Config:WaitForChild("Items")) :: any
local Rarities = require(Config:WaitForChild("Rarities")) :: any
local UnboxPlan = require(Shared:WaitForChild("UnboxPlan")) :: any
local BoxModel = require(Shared:WaitForChild("BoxModel")) :: any
local ChestPlan = require(script.Parent:WaitForChild("ChestPlan"))

local function optional(parent: Instance, name: string): any
	local module = parent:FindFirstChild(name)
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end
local ItemOdds: any = optional(Shared, "ItemOdds")
local Weight: any = optional(Config, "Weight")
local HideShelves: any = optional(script.Parent, "HideShelves")
-- Perf phase 2 (18/12) : Unbox_Open chargée une fois par Animator du perso puis rejouée (Features.AnimTrackCache).
local TrackCache: any = optional(Shared:WaitForChild("Anim"), "TrackCache")

local New = UnboxConfig.New
local Vfx = UnboxConfig.RevealVfx
local Crate = UnboxConfig.Crate
local Cine = UnboxConfig.Cinema
local T = ChestConfig.Text
local UP = Vector3.new(0, 1, 0)
local WHITE = Color3.new(1, 1, 1)
local SHADOW = Color3.fromRGB(15, 9, 24)
local AMBER = Color3.fromHex("FFB33B")
local NIGHT = Color3.fromHex("0B1231")
local GUI_NAME = "ChestOpenText"

local Chest = {}

export type Context = {
	Id: string,
	Opener: boolean,
	Player: Player?,
	Store: Model?,
	ShelfBox: Instance?,
	Base: CFrame, -- pied du colis au sol de l'allée, LookVector vers l'allée (Reveal/Unbox.Place)
	Rarity: string,
	ItemId: string,
	Weight: number, -- kg du serveur
	FinalScale: number, -- taille finale de l'objet (RevealStarted)
	Plan: any, -- UnboxPlan.Plan du serveur
	Scale: any?, -- UnboxPlan.Scale (échelle d'affichage de la zone) ; nil : les vraies valeurs
	Word: string?, -- mot de la classe de taille (« COLOSSAL! »), nil : aucun
	IncomeText: string?, -- « +$1.2K/s » du serveur
	FormatWeight: (kg: number) -> string,
	LowEnd: boolean,
	Reduced: boolean, -- animations réduites : ni secousses, ni impulsions de caméra, ni entrées en grand des textes
	Folder: Instance,
	Hide: (part: BasePart) -> (),
}

type PartEntry = { part: BasePart, offset: CFrame, size: Vector3, lid: boolean, color: Color3, alpha: number }
type ModelEntry = { model: Model, parts: { [BasePart]: number }, scale: number, height: number, center: Vector3, applied: number? }
type Block = { part: BasePart, p: Vector3, v: Vector3, spin: Vector3, delay: number }
type Line = { holder: GuiObject, scale: UIScale, fill: TextLabel, shadow: TextLabel?, gradient: UIGradient?, strokes: { UIStroke }, size: number }

export type State = {
	ctx: Context,
	plan: ChestPlan.Partition,
	cues: { ChestPlan.Cue },
	t: number,
	last: number,
	done: boolean,
	released: boolean,
	destroyed: boolean,
	base: CFrame,
	side: number,
	created: { Instance },
	box: Model,
	parts: { PartEntry },
	hinge: Vector3,
	bodySize: Vector3,
	extents: Vector3,
	width: number,
	blocks: { Block },
	shapes: { ModelEntry },
	gain: ModelEntry,
	shown: number,
	gainShown: boolean,
	whiteDone: boolean,
	anchor: BasePart,
	points: { [string]: Attachment },
	light: PointLight,
	slit: Beam,
	backlights: { Beam },
	shards: { Beam },
	sides: { any },
	glitter: ParticleEmitter?,
	sounds: { [string]: Sound },
	playing: Sound?,
	stopAt: number,
	cueIndex: number,
	track: AnimationTrack?,
	charParts: { [Instance]: number },
	charFade: number,
	standHeight: number,
	gui: ScreenGui?,
	lines: { [string]: Line },
	clover: ImageLabel?,
	oddsBlock: GuiObject?,
	oddsScale: UIScale?,
	plates: { GuiObject },
	luckRow: GuiObject?,
	luckScale: UIScale?,
	stack: GuiObject?,
	stackScale: UIScale?,
	kgTier: number,
	kgPassed: number,
	camera: CFrame?,
	fov: number?,
	baseFov: number?,
	focus: Vector3,
	shelves: any?,
	shelfCheck: number,
	presentation: number,
	itemSize: Vector3,
	top: Vector3,
	gainHeight: number,
	cameraOffset: Vector3,
	perFrame: number, -- pièces touchées à la dernière image (banc, coût)
	widths: { [string]: number },
}

local function sat(x: number): number
	return math.clamp(x, 0, 1)
end
local out = ChestPlan.out
local smooth = ChestPlan.smooth

local function curve(points: { { number } }, t: number): number
	for i = 2, #points do
		local a, b = points[i - 1], points[i]
		if t <= b[1] then
			return a[2] + (b[2] - a[2]) * sat((t - a[1]) / (b[1] - a[1]))
		end
	end
	return points[#points][2]
end

local function impulse(age: number, length: number): number
	if age < 0 or age > length then
		return 0
	end
	local x = age / length
	return math.sin(math.pi * x) * (1 - x) * 1.61
end

-- Interrupteur ----------------------------------------------------------------------------------------------------

local switch: (() -> boolean)? = nil
function Chest.Enabled(): boolean
	if switch == nil then
		local ok, fn = pcall(function(): () -> boolean
			local features = require(Config:WaitForChild("Features")) :: any
			local ids = Config:FindFirstChild("ProductIds")
			local isDev = false
			if ids ~= nil and ids:IsA("ModuleScript") then
				local okIds, result = pcall(require, ids :: any)
				isDev = okIds and type(result) == "table" and (result :: any).IsDev == true
			end
			return function(): boolean
				return features.UnboxChestV5 == true or (features.UnboxChestV5Dev == true and isDev)
			end
		end)
		switch = if ok and type(fn) == "function" then fn else function(): boolean
			return false
		end
	end
	return (switch :: () -> boolean)()
end

-- Copies ----------------------------------------------------------------------------------------------------------

local function assets(): Instance?
	return ReplicatedStorage:FindFirstChild("Assets")
end

local function findIn(root: Instance?, path: { string }): Instance?
	local current = root
	for _, name in path do
		if current == nil then
			return nil
		end
		current = (current :: Instance):FindFirstChild(name)
	end
	return current
end

-- Copie propre (démo : copie) : ni script, ni son, ni effet, ni lumière, ni Highlight, ni Gui, ni étiquette ; pièces
-- ancrées, sans collision ni contact ; Neon en SmoothPlastic.
local function cleanCopy(source: Instance): Model?
	local ok, cloned = pcall(function(): Instance?
		return source:Clone()
	end)
	if not ok or cloned == nil then
		return nil
	end
	local copy = cloned :: Instance
	local model: Model
	if copy:IsA("Model") then
		model = copy
	else
		model = Instance.new("Model")
		copy.Parent = model
	end
	local all = model:GetDescendants()
	table.insert(all, model)
	for _, x in all do
		if x:IsA("LuaSourceContainer") or x:IsA("Highlight") or x:IsA("Sound") or x:IsA("Light") or x:IsA("ParticleEmitter")
			or x:IsA("Beam") or x:IsA("Trail") or x:IsA("LayerCollector") or x:IsA("ProximityPrompt") or x:IsA("AnimationController")
			or x:IsA("Animator")
		then
			x:Destroy()
		else
			for _, tag in x:GetTags() do
				x:RemoveTag(tag)
			end
			if x:IsA("BasePart") then
				x.Anchored = true
				x.CanCollide = false
				x.CanTouch = false
				x.CanQuery = false
				x.CastShadow = false
				if x.Material == Enum.Material.Neon then
					x.Material = Enum.Material.SmoothPlastic
				end
			end
		end
	end
	return model
end

local function itemTemplate(itemId: string): Instance?
	local def = Items.ById[itemId]
	local folder = findIn(assets(), { "Items" })
	local found = if folder and def then folder:FindFirstChild(def.Asset, true) else nil
	return if found and (found:IsA("Model") or found:IsA("BasePart")) then found else nil
end

local function boxSource(ctx: Context): Instance?
	if ctx.ShelfBox and (ctx.ShelfBox:IsA("Model") or ctx.ShelfBox:IsA("BasePart")) then
		return ctx.ShelfBox
	end
	local root = assets()
	if root == nil then
		return nil
	end
	local steps = ctx.Plan and ctx.Plan.Steps
	local first = if type(steps) == "table" and steps[1] then steps[1].Rarity else ctx.Rarity
	local zone = if ctx.ShelfBox then ctx.ShelfBox:GetAttribute(BoxModel.ZoneAttribute) else nil
	local okPick, found = pcall(BoxModel.Pick, root, zone, first)
	if okPick and found then
		return found
	end
	local boxes = root:FindFirstChild("Boxes")
	return if boxes then boxes:FindFirstChild(`BOX_{ctx.Rarity}`, true) else nil
end

-- Le corps du colis : Body (contrat, colis de zone), sinon sa PrimaryPart, sinon sa plus grosse pièce hors couvercle.
local function bodyOf(box: Model, lid: Instance): BasePart?
	local body = box:FindFirstChild("Body")
	if body and body:IsA("BasePart") then
		return body
	end
	if box.PrimaryPart and not box.PrimaryPart:IsDescendantOf(lid) then
		return box.PrimaryPart
	end
	local best: BasePart? = nil
	local volume = -1
	for _, d in box:GetDescendants() do
		if d:IsA("BasePart") and not d:IsDescendantOf(lid) then
			local v = d.Size.X * d.Size.Y * d.Size.Z
			if v > volume then
				best, volume = d, v
			end
		end
	end
	return best
end

local function newPart(name: string, parent: Instance): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Parent = parent
	return p
end

-- Silhouette noire ou objet gagné, mis à `presentation` studs de plus grand côté (démo : prepare), caché.
local function prepare(state: State, itemId: string, black: boolean, presentation: number): ModelEntry?
	local template = itemTemplate(itemId)
	local model = if template then cleanCopy(template) else nil
	if model == nil then
		return nil
	end
	local okScale = pcall(function()
		local size = model:GetExtentsSize()
		local longest = math.max(size.X, size.Y, size.Z, 1e-3)
		model:ScaleTo(model:GetScale() * presentation / longest)
	end)
	if not okScale then
		model:Destroy()
		return nil
	end
	local parts: { [BasePart]: number } = {}
	for _, x in model:GetDescendants() do
		if black and x:IsA("SpecialMesh") then
			x.TextureId = ""
		elseif black and (x:IsA("SurfaceAppearance") or x:IsA("Decal")) then
			x:Destroy()
		elseif x:IsA("BasePart") then
			if black then
				if x:IsA("MeshPart") then
					pcall(function()
						local target = x :: MeshPart
						target.TextureID = ""
					end)
				end
				if x:IsA("UnionOperation") then
					x.UsePartColor = true
				end
				x.Reflectance = 0
				x.Material = Enum.Material.SmoothPlastic
				x.Color = SHADOW
			end
			parts[x] = x.Transparency
			x.Transparency = 1
		end
	end
	model:PivotTo(state.base)
	local pivot = model:GetPivot()
	local frame, size = model:GetBoundingBox()
	model.Parent = state.ctx.Folder
	table.insert(state.created, model)
	return { model = model, parts = parts, scale = model:GetScale(), height = size.Y, center = pivot:PointToObjectSpace(frame.Position), applied = nil }
end

-- Candidats de l'index (ChestPlan.Catalogue) : cotes de rayon de Shared/ItemOdds, montrées à l'échelle de la zone.
local function poolOf(ctx: Context, target: number): { ChestPlan.Entry }
	if ItemOdds == nil then
		return {}
	end
	return ChestPlan.Catalogue(ctx.ItemId, ctx.Rarity, target, function(id: string): number?
		return ItemOdds.OneIn(id, nil)
	end, function(zone: number, oneIn: number): number
		return UnboxPlan.oddsShown(UnboxPlan.itemOddsShown(zone, oneIn, ctx.Scale))
	end)
end

-- Sons, textes ----------------------------------------------------------------------------------------------------

local function soundTemplate(name: string): Sound?
	local folder = findIn(assets(), { "Sounds" })
	local found = if folder then folder:FindFirstChild(name, true) else nil
	return if found and found:IsA("Sound") then found else nil
end

local function hex(value: string): Color3
	return Color3.fromHex(value)
end

local function seq(colors: { string }): ColorSequence
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, hex(colors[1])),
		ColorSequenceKeypoint.new(0.5, hex(colors[2])),
		ColorSequenceKeypoint.new(1, hex(colors[3])),
	})
end

local FONT: Font = (function(): Font
	local ok, font = pcall(function(): Font
		return Font.new(T.Font, Enum.FontWeight.Heavy, Enum.FontStyle.Italic)
	end)
	return if ok then font else Font.fromEnum(Enum.Font.GothamBlack)
end)()

-- Une ligne de texte de l'essai 4 (démo : ligne) : deux TextLabel frères (Shadow, Fill), contour arrondi, dégradé.
-- Dans l'écran modèle de Clément : l'élément `name` (son Fill et son Shadow) est repris tel quel.
local function line(state: State, parent: Instance, template: Instance?, name: string, size: number, stroke: string, shadowShift: number, z: number): Line
	local given = if template then template:FindFirstChild(name, true) else nil
	if given and given:IsA("GuiObject") then
		local fill = given:FindFirstChild("Fill", true)
		if fill and fill:IsA("TextLabel") then
			local shadow = given:FindFirstChild("Shadow", true)
			local scale = given:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
			scale.Parent = given
			local strokes: { UIStroke } = {}
			for _, d in given:GetDescendants() do
				if d:IsA("UIStroke") then
					table.insert(strokes, d)
				end
			end
			return {
				holder = given,
				scale = scale,
				fill = fill,
				shadow = if shadow and shadow:IsA("TextLabel") then shadow else nil,
				gradient = fill:FindFirstChildOfClass("UIGradient"),
				strokes = strokes,
				size = fill.TextSize,
			}
		end
	end
	local holder = Instance.new("Frame")
	holder.Name = name
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Size = UDim2.fromOffset(1400, size * 1.4)
	holder.ZIndex = z
	local scale = Instance.new("UIScale")
	scale.Parent = holder
	local strokeColor = hex(stroke)
	local strokes: { UIStroke } = {}
	local function label(labelName: string, zz: number): TextLabel
		local t = Instance.new("TextLabel")
		t.Name = labelName
		t.BackgroundTransparency = 1
		t.AnchorPoint = Vector2.new(0.5, 0.5)
		t.Size = UDim2.fromScale(1, 1)
		t.Position = UDim2.fromScale(0.5, 0.5)
		t.FontFace = FONT
		t.TextSize = size
		t.TextColor3 = WHITE
		t.ZIndex = zz
		t.Text = ""
		local s = Instance.new("UIStroke")
		s.Color = strokeColor
		s.Thickness = math.max(2, size * T.Thickness)
		s.LineJoinMode = Enum.LineJoinMode.Round
		s.Parent = t
		table.insert(strokes, s)
		t.Parent = holder
		return t
	end
	local shadow = label("Shadow", 1)
	shadow.TextColor3 = strokeColor
	shadow.Position = UDim2.new(0.5, 0, 0.5, size * 0.7 * shadowShift)
	local fill = label("Fill", 2)
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Parent = fill
	holder.Parent = parent
	return { holder = holder, scale = scale, fill = fill, shadow = shadow, gradient = gradient, strokes = strokes, size = size }
end

local function write(l: Line, text: string)
	if l.fill.Text ~= text then
		l.fill.Text = text
		if l.shadow then
			local target = l.shadow :: TextLabel
			target.Text = text
		end
	end
end

local function colors(l: Line, list: { string })
	local g = l.gradient
	if g then
		g.Color = seq(list)
	else
		l.fill.TextColor3 = hex(list[2])
	end
end

local function alpha(l: Line, a: number)
	l.fill.TextTransparency = a
	if l.shadow then
		local target = l.shadow :: TextLabel
		target.TextTransparency = a
	end
	for _, s in l.strokes do
		s.Transparency = a
	end
end

-- Sortie d'une ligne (démo : sortie) : le texte part en 0,2 s, l'ombre et le contour un peu avant.
local function fadeOut(l: Line, u: number)
	alpha(l, sat(1 - u / 0.2))
	local a = sat(1 - (u - 0.04) / 0.13)
	if l.shadow then
		local target = l.shadow :: TextLabel
		target.TextTransparency = a
	end
	if l.strokes[1] then
		l.strokes[1].Transparency = a
	end
end

-- Largeur d'un texte (px) : mesurée en tâche de fond une fois (TextService), estimée tant qu'elle ne l'est pas.
local measured: { [string]: number } = {}
local function widthOf(text: string, size: number): number
	local key = `{size}:{text}`
	local w = measured[key]
	if w then
		return w
	end
	measured[key] = #text * size * 0.62
	task.spawn(function()
		local ok, bounds = pcall(function(): Vector2
			local params = Instance.new("GetTextBoundsParams")
			params.Text = text
			params.Font = FONT
			params.Size = size
			params.Width = 4000
			return game:GetService("TextService"):GetTextBoundsAsync(params)
		end)
		if ok and typeof(bounds) == "Vector2" then
			measured[key] = bounds.X
		end
	end)
	return measured[key]
end

local function grouped(value: number): string
	if value >= 1_000_000 then
		return UnboxPlan.formatOdds(value)
	end
	local text = tostring(math.floor(value))
	local res = string.gsub(string.reverse(text), "(%d%d%d)", "%1,")
	res = string.gsub(string.reverse(res), "^,", "")
	return res
end

local function cloverImage(): string
	local root = assets()
	local fx = findIn(root, { "FX" })
	local own = if fx then fx:FindFirstChild(ChestConfig.Clover, true) else nil
	if own then
		if own:IsA("Decal") or own:IsA("Texture") then
			return own.Texture
		elseif own:IsA("ImageLabel") then
			return own.Image
		end
	end
	local rain = findIn(fx, ChestConfig.CloverRain)
	if rain and rain:IsA("ParticleEmitter") then
		return rain.Texture
	end
	return ChestConfig.CloverFallback
end

local function buildGui(state: State)
	local ctx = state.ctx
	local player = Players.LocalPlayer
	local playerGui = if player then player:FindFirstChildOfClass("PlayerGui") else nil
	if playerGui == nil then
		return
	end
	local template = findIn(assets(), { "UI", ChestConfig.Screen })
	local gui: ScreenGui
	if template and template:IsA("ScreenGui") then
		gui = template:Clone()
	else
		gui = Instance.new("ScreenGui")
		template = nil
	end
	gui.Name = GUI_NAME -- jamais « UI_* » : HudMask ne le cache pas
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 20
	for _, d in gui:GetDescendants() do
		if d:IsA("LuaSourceContainer") then
			d:Destroy()
		end
	end
	local lines = state.lines
	-- Luck : ligne verte et trèfle unique à gauche.
	local row = Instance.new("Frame")
	row.Name = "LuckRow"
	row.BackgroundTransparency = 1
	row.AnchorPoint = Vector2.new(0.5, 0.5)
	row.Position = UDim2.fromScale(0.5, T.Luck.Y)
	row.Size = UDim2.fromOffset(1, 1)
	row.ZIndex = 7
	row.Visible = false
	row.Parent = gui
	local rowScale = Instance.new("UIScale")
	rowScale.Parent = row
	lines.Luck = line(state, row, template, "Luck", T.Luck.Size, T.Luck.Stroke, T.Luck.Shadow, 2)
	colors(lines.Luck, { Vfx.WeightColors[2].Top, Vfx.WeightColors[2].Mid, Vfx.WeightColors[2].Bottom })
	lines.Luck.holder.Position = UDim2.fromOffset(T.Luck.Gap, 0)
	local givenClover = if template then template:FindFirstChild("Clover", true) else nil
	local clover: ImageLabel
	if givenClover and givenClover:IsA("ImageLabel") then
		clover = givenClover
	else
		clover = Instance.new("ImageLabel")
		clover.Name = "Clover"
		clover.BackgroundTransparency = 1
		clover.Size = UDim2.fromOffset(T.Luck.Clover, T.Luck.Clover)
		clover.ScaleType = Enum.ScaleType.Fit
		clover.AnchorPoint = Vector2.new(0.5, 0.5)
		clover.Image = cloverImage()
	end
	clover.Parent = row
	state.clover = clover
	state.luckRow = row
	state.luckScale = rowScale
	-- Cote : « 1 IN » blanc et le nombre, plaques translucides derrière.
	local block = Instance.new("Frame")
	block.Name = "Odds"
	block.BackgroundTransparency = 1
	block.AnchorPoint = Vector2.new(0.5, 0.5)
	block.Position = UDim2.fromScale(0.5, T.Odds.Y)
	block.Size = UDim2.fromOffset(10, 10)
	block.ZIndex = 14
	block.Visible = false
	block.Parent = gui
	local blockScale = Instance.new("UIScale")
	blockScale.Parent = block
	for i = 1, 4 do
		local plate = Instance.new("Frame")
		plate.Name = `Plate_{i}`
		plate.AnchorPoint = Vector2.new(0.5, 0.5)
		plate.Position = UDim2.fromScale(0.5, 0.5)
		plate.BackgroundColor3 = hex(T.Odds.Plate)
		plate.BackgroundTransparency = T.Odds.PlateAlpha
		plate.BorderSizePixel = 0
		plate.ZIndex = i
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0.5, 0)
		corner.Parent = plate
		plate.Parent = block
		state.plates[5 - i] = plate
	end
	lines.OneIn = line(state, block, template, "OneIn", T.Odds.Size, T.Odds.Stroke, 0, 10)
	lines.Number = line(state, block, template, "Number", T.Odds.Size, T.Odds.Stroke, 0, 11)
	for _, key in { "OneIn", "Number" } do
		local l = lines[key]
		if l.shadow then
			local target = l.shadow :: TextLabel
			target.Visible = false
		end
		l.holder.Size = UDim2.fromOffset(600, T.Odds.Size * 1.4)
		l.fill.TextXAlignment = Enum.TextXAlignment.Left
	end
	write(lines.OneIn, "1 IN")
	colors(lines.OneIn, { "FFFFFF", "FFFFFF", "FFFFFF" })
	state.oddsBlock = block
	state.oddsScale = blockScale
	-- Pile : nom, rareté, classe, poids ; revenu en bas.
	local stack = Instance.new("Frame")
	stack.Name = "Stack"
	stack.BackgroundTransparency = 1
	stack.AnchorPoint = Vector2.new(0.5, 0.5)
	stack.Size = UDim2.fromOffset(1, 1)
	stack.ZIndex = 6
	stack.Visible = false
	stack.Parent = gui
	local stackScale = Instance.new("UIScale")
	stackScale.Parent = stack
	state.stack = stack
	state.stackScale = stackScale
	lines.ItemName = line(state, stack, template, "ItemName", T.Name.Size, T.Name.Stroke, T.Name.Shadow, 1)
	lines.Rarity = line(state, stack, template, "Rarity", T.Rarity.Size, T.Rarity.Stroke, T.Rarity.Shadow, 2)
	lines.SizeClass = line(state, stack, template, "SizeClass", T.Class.Size, T.Class.Stroke, T.Class.Shadow, 3)
	lines.Weight = line(state, stack, template, "Weight", T.Weight.Size, T.Weight.Stroke, T.Weight.Shadow, 4)
	lines.Income = line(state, gui, template, "Income", T.Income.Size, T.Income.Stroke, T.Income.Shadow, 7)
	local rarityShadow = lines.Rarity.shadow
	if rarityShadow and template == nil then
		rarityShadow.TextColor3 = hex(T.Rarity.Shade)
		lines.Rarity.strokes[1].Color = hex(T.Rarity.Shade)
	end
	local def = Items.ById[ctx.ItemId]
	local info = Rarities.ById[ctx.Rarity]
	write(lines.ItemName, if def then def.DisplayName else ctx.ItemId)
	colors(lines.ItemName, T.Name.Colors)
	write(lines.Rarity, `{if info then info.DisplayNameUpper else string.upper(ctx.Rarity)}!`)
	colors(lines.Rarity, T.Rarity.Colors)
	write(lines.SizeClass, ctx.Word or "")
	colors(lines.SizeClass, T.Class.Colors)
	write(lines.Income, ctx.IncomeText or "")
	colors(lines.Income, { Vfx.WeightColors[2].Top, Vfx.WeightColors[2].Mid, Vfx.WeightColors[2].Bottom })
	lines.Income.holder.Position = UDim2.fromScale(0.5, T.Income.Y)
	lines.Income.holder.Visible = false
	lines.SizeClass.holder.Visible = false
	gui.Parent = playerGui
	state.gui = gui
	table.insert(state.created, gui)
end

-- Début -------------------------------------------------------------------------------------------------------------

local function beamTo(state: State, name: string, texture: string?): Beam
	local b = Instance.new("Beam")
	b.Name = name
	if texture then
		b.Texture = texture
	end
	local a0 = Instance.new("Attachment")
	a0.Name = name .. "A"
	a0.Parent = state.anchor
	local a1 = Instance.new("Attachment")
	a1.Name = name .. "B"
	a1.Parent = state.anchor
	b.Attachment0 = a0
	b.Attachment1 = a1
	b.FaceCamera = true
	b.LightEmission = 1
	b.LightInfluence = 0
	b.Segments = 10
	b.Enabled = false
	b.Parent = state.anchor
	return b
end

local function point(state: State, name: string, at: Vector3): Attachment
	local a = Instance.new("Attachment")
	a.Name = name
	a.Position = at
	a.Parent = state.anchor
	state.points[name] = a
	return a
end

local function emitterFrom(fxName: string, child: string, at: Attachment): ParticleEmitter?
	local fx = findIn(assets(), { "FX", fxName })
	local source = if fx then fx:FindFirstChild(child, true) else nil
	if source == nil or not source:IsA("ParticleEmitter") then
		return nil
	end
	local e = source:Clone()
	e.Enabled = false
	e.Rate = 0
	e.Parent = at
	return e
end

local function decay(first: number, peak: number): NumberSequence
	return NumberSequence.new({ NumberSequenceKeypoint.new(0, first), NumberSequenceKeypoint.new(0.24, peak, peak * 0.32), NumberSequenceKeypoint.new(1, 0) })
end

local function characterOf(ctx: Context): Model?
	local player = ctx.Player
	return if player then player.Character else nil
end

-- Côté du perso : celui où il y a le plus de place (rayons à côté du colis), +X de la scène sinon.
local function sideOf(ctx: Context): number
	local base = ctx.Base
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local exclude: { Instance } = { ctx.Folder }
	for _, p in Players:GetPlayers() do
		if p.Character then
			table.insert(exclude, p.Character)
		end
	end
	params.FilterDescendantsInstances = exclude
	local origin = base.Position + UP * 2
	local reach = 6
	local function free(direction: Vector3): number
		local ok, hit = pcall(function(): RaycastResult?
			return Workspace:Raycast(origin, direction * reach, params)
		end)
		return if ok and hit then (hit.Position - origin).Magnitude else reach
	end
	return if free(-base.RightVector) > free(base.RightVector) + 0.25 then -1 else 1
end

function Chest.Begin(ctx: Context): (State?, string?)
	local source = boxSource(ctx)
	local box = if source then cleanCopy(source) else nil
	if box == nil then
		return nil, "colis introuvable"
	end
	local lid = box:FindFirstChild("Lid")
	if lid == nil then
		box:Destroy()
		return nil, "colis sans Lid (contrat)"
	end
	local body = bodyOf(box, lid)
	local winner = itemTemplate(ctx.ItemId)
	if body == nil or winner == nil then
		box:Destroy()
		return nil, if body == nil then "colis sans corps" else `modèle de {ctx.ItemId} absent`
	end
	-- Mesures (démo) : plus grand côté de l'objet à sa taille finale, hauteur du colis.
	local okDim, dim = pcall(function(): Vector3
		local m = winner :: any
		return if m:IsA("Model") then m:GetExtentsSize() else m.Size
	end)
	local itemSize: Vector3 = if okDim and typeof(dim) == "Vector3" then dim else Vector3.new(2, 2, 2)
	local okBox, boxSize = pcall(function(): Vector3
		return box:GetExtentsSize()
	end)
	local extents: Vector3 = if okBox and typeof(boxSize) == "Vector3" then boxSize else Vector3.new(2, 2, 2)
	local side = math.max(itemSize.X, itemSize.Y, itemSize.Z) * math.max(ctx.FinalScale, 0.01)
	local rawPlan = ctx.Plan
	local from, to, mins = ChestPlan.LuckRange(rawPlan)
	local target = ChestPlan.Target(rawPlan, ctx.Scale)
	local word = ctx.Word ~= nil and Weight ~= nil and type(Weight.ColossalFrom) == "number" and ctx.Weight >= Weight.ColossalFrom
	local partition, why = ChestPlan.Build({
		Rarity = ctx.Rarity,
		Kg = ctx.Weight,
		Side = side,
		BoxHeight = extents.Y,
		LuckFrom = from,
		LuckTo = to,
		LuckMins = mins,
		Target = target,
		Pool = poolOf(ctx, target),
		WinnerId = ctx.ItemId,
		Word = word,
	})
	if partition == nil then
		box:Destroy()
		return nil, why
	end
	local p = partition :: ChestPlan.Partition
	local base = ctx.Base
	local anchor = newPart("ChestOrigin", ctx.Folder)
	anchor.Transparency = 1
	anchor.Size = Vector3.new(0.1, 0.1, 0.1)
	anchor.CFrame = base
	local state: State = {
		ctx = ctx,
		plan = p,
		cues = {},
		t = 0,
		last = -1,
		done = false,
		released = false,
		destroyed = false,
		base = base,
		side = if ctx.Opener then sideOf(ctx) else 1,
		created = { anchor },
		box = box,
		parts = {},
		hinge = Vector3.zero,
		bodySize = body.Size,
		extents = extents,
		width = extents.X * p.grow,
		blocks = {},
		shapes = {},
		gain = nil :: any,
		shown = 0,
		gainShown = false,
		whiteDone = false,
		anchor = anchor,
		points = {},
		light = nil :: any,
		slit = nil :: any,
		backlights = {},
		shards = {},
		sides = {},
		glitter = nil,
		sounds = {},
		playing = nil,
		stopAt = 0,
		cueIndex = 1,
		track = nil,
		charParts = {},
		charFade = 0,
		standHeight = 3,
		gui = nil,
		lines = {},
		clover = nil,
		oddsBlock = nil,
		oddsScale = nil,
		plates = {},
		luckRow = nil,
		luckScale = nil,
		stack = nil,
		stackScale = nil,
		kgTier = 1,
		kgPassed = -1,
		camera = nil,
		fov = nil,
		baseFov = nil,
		focus = base.Position,
		shelves = nil,
		shelfCheck = 0,
		presentation = 1,
		itemSize = itemSize,
		top = base.Position,
		gainHeight = 1,
		cameraOffset = Vector3.zero,
		perFrame = 0,
		widths = {},
	}
	-- Colis : charnière sur l'arête arrière haute du corps ; doublure sombre et liserés or (démo).
	box:PivotTo(base)
	local rest = box:GetPivot()
	local bodyCenter = rest:PointToObjectSpace(body.Position)
	state.hinge = bodyCenter + Vector3.new(0, body.Size.Y / 2, body.Size.Z / 2)
	local function lining(x: number, y: number, z: number, dx: number, dz: number, color: string)
		local m = newPart("Lining", box)
		m.Size = Vector3.new(dx, 0.035, dz)
		m.CFrame = rest * CFrame.new(x, y, z)
		m.Color = hex(color)
		m.Material = Enum.Material.SmoothPlastic
	end
	lining(bodyCenter.X, state.hinge.Y + 0.012, bodyCenter.Z, body.Size.X * 0.94, body.Size.Z * 0.92, "281B36")
	for _, i in { -1, 1 } do
		lining(bodyCenter.X + i * body.Size.X * 0.475, state.hinge.Y + 0.018, bodyCenter.Z, 0.065, body.Size.Z * 0.94, "F2B761")
	end
	for _, x in box:GetDescendants() do
		if x:IsA("BasePart") then
			table.insert(state.parts, { part = x, offset = rest:ToObjectSpace(x.CFrame), size = x.Size, lid = x:IsDescendantOf(lid), color = x.Color, alpha = x.Transparency })
		end
	end
	box.Name = "ChestBox"
	box.Parent = ctx.Folder
	table.insert(state.created, box)
	if ctx.ShelfBox then
		for _, x in ctx.ShelfBox:GetDescendants() do
			if x:IsA("BasePart") then
				ctx.Hide(x)
			end
		end
		if ctx.ShelfBox:IsA("BasePart") then
			ctx.Hide(ctx.ShelfBox)
		end
	end
	-- Fragments : bois et ferrures du corps (jamais le capot), trajectoires fixes (graine du RevealId).
	local width = state.width
	local share = if ctx.LowEnd then ChestConfig.LowEndShare else 1
	local fragments = math.max(1, math.floor((ChestConfig.FragmentsBase + ChestConfig.FragmentsPerRank * p.rank) * share))
	local seed = 1103
	for i = 1, #ctx.Id do
		seed = (seed * 31 + string.byte(ctx.Id, i)) % 2147483647
	end
	local random = Random.new(seed)
	local function r(a: number, b: number): number
		return random:NextNumber(a, b)
	end
	for j = 1, fragments do
		local m = newPart("Fragment", ctx.Folder)
		local c = width * r(0.023, 0.055)
		m.Size = Vector3.new(c * r(1.1, 2.4), c, c * r(0.35, 0.8))
		m.Material = body.Material
		m.Transparency = 1
		m.Color = if j % 10 == 0 then hex("FFECC7") elseif j % 4 == 0 then hex("F8A934") else body.Color
		m.CFrame = base
		local x = r(-0.47, 0.47)
		local block: Block = {
			part = m,
			p = Vector3.new(x, r(0.08, 0.38), r(-0.31, 0.27)),
			v = Vector3.new(math.sign(x) * r(0.14, 0.66), r(0.12, 0.66), r(-0.46, 0.35)),
			spin = Vector3.new(r(-7, 7), r(-6, 6), r(-8, 8)),
			delay = r(0, 0.14),
		}
		table.insert(state.blocks, block)
		table.insert(state.created, m)
	end
	-- Silhouettes (une par forme) et objet gagné, au même plus grand côté (démo : presentation).
	local longest = math.max(itemSize.X, itemSize.Y, itemSize.Z, 1e-3)
	local presentation = width * (1.12 + 0.18 * sat(1 - 2 * itemSize.X / longest))
	state.presentation = presentation
	for k, shape in p.shapes do
		local entry = prepare(state, shape.id, true, presentation)
		if entry then
			entry.model.Name = `Shape_{shape.id}`
			state.shapes[k] = entry -- modèle absent : rien à cette place (les autres gardent leur rang)
		end
	end
	local gain = prepare(state, ctx.ItemId, false, presentation)
	if gain == nil then
		Chest.Destroy(state)
		return nil, `copie de {ctx.ItemId} impossible`
	end
	gain.model.Name = "ChestItem"
	state.gain = gain
	state.gainHeight = gain.height
	-- Effets (Assets/FX facultatifs) : lumière, fente, contre-jours, éclats, gerbes, fumée.
	local heart = point(state, "Heart", Vector3.new(0, 1, 0))
	local light = Instance.new("PointLight")
	light.Name = "Glow"
	light.Brightness = 0
	light.Parent = heart
	state.light = light
	local column = findIn(assets(), { "FX", ChestConfig.Fx.Column })
	local envelope = if column then column:FindFirstChild("Envelope", true) else nil
	local envelopeTexture = if envelope and envelope:IsA("Beam") then envelope.Texture else nil
	for i = 1, 4 do
		state.backlights[i] = beamTo(state, "Backlight", envelopeTexture)
	end
	local shardCount = math.floor(ChestConfig.Shards[p.rank] * share)
	for i = 1, shardCount do
		state.shards[i] = beamTo(state, "Shard", nil)
	end
	state.slit = beamTo(state, "Slit", nil)
	state.glitter = emitterFrom(ChestConfig.Fx.Column, "Glitter", heart)
	if state.glitter then
		local target = state.glitter :: ParticleEmitter
		target.Lifetime = NumberRange.new(0.11, 0.21)
	end
	for _, i in { -1, 1 } do
		local at = point(state, `Crown{i}`, Vector3.new(i, 2, 0))
		local stars = emitterFrom(ChestConfig.Fx.Ambient, "Sparkles4", at)
		local confetti = emitterFrom(ChestConfig.Fx.Confetti, "Confetti", at)
		local smokeAt = point(state, `Dust{i}`, Vector3.new(i, 1, 0))
		local smoke = emitterFrom(ChestConfig.Fx.Chips, "ChipDust", smokeAt)
		local glowAt = point(state, `Flank{i}`, Vector3.new(i, 2, 0))
		local glow = emitterFrom(ChestConfig.Fx.Column, "Stars", glowAt)
		local arc: { Beam } = {}
		if p.rank >= 3 and not ctx.LowEnd then
			for j = 1, 7 do
				arc[j] = beamTo(state, "Branch", nil)
			end
		end
		at.Orientation = Vector3.new(0, 0, -i * 90)
		for _, e in { stars, confetti, glow } do
			if e then
				e.EmissionDirection = Enum.NormalId.Top
				e.Speed = NumberRange.new(width * 1.1, width * 3.1)
				e.SpreadAngle = Vector2.new(78, 78)
				e.Drag = 3
				e.Lifetime = NumberRange.new(0.19, 0.32)
				e.LightEmission = 0.85
				e.LightInfluence = 0
				e.Transparency = NumberSequence.new(0.01, 0.65)
			end
		end
		if stars then
			stars.Size = decay(width * 0.055, width * 0.14)
		end
		if confetti then
			confetti.Size = decay(width * 0.019, width * 0.038)
			confetti.RotSpeed = NumberRange.new(-240, 240)
			confetti.Rotation = NumberRange.new(0, 90)
			confetti.LightEmission = 0.32
		end
		if glow then
			glow.Size = decay(width * 0.043, width * 0.094)
			glow.Lifetime = NumberRange.new(0.26, Crate.TopHold)
			glow.Speed = NumberRange.new(width * 0.87, width * 1.55)
		end
		if smoke then
			smoke.Texture = ChestConfig.SmokeTexture
			smoke.Size = decay(width * 0.13, width * 0.32)
			smoke.Speed = NumberRange.new(width * 0.4, width * 1.15)
			smoke.SpreadAngle = Vector2.new(75, 75)
			smoke.Lifetime = NumberRange.new(0.17, New.React.Time)
			smoke.Transparency = NumberSequence.new(0.26, 1)
			smoke.LightEmission = 0.10
			smoke.LightInfluence = 0.24
			smoke.Acceleration = Vector3.new(0, width * 1.4, 0)
		end
		table.insert(state.sides, { side = i, at = at, stars = stars, confetti = confetti, smoke = smoke, smokeAt = smokeAt, glow = glow, glowAt = glowAt, arc = arc })
	end
	-- Chez l'ouvreur : sons, textes, perso, meubles qui coupent la vue.
	local lengths: { [string]: number } = {}
	if ctx.Opener then
		for _, entry in ChestConfig.Sounds do
			local template = soundTemplate(entry.Name)
			if template then
				local s = template:Clone()
				s.Looped = false
				s.PlayOnRemove = false
				s:Stop()
				s.Parent = anchor
				state.sounds[entry.Name] = s
				if s.TimeLength > 0 and s.PlaybackSpeed > 0 then
					lengths[entry.Name] = s.TimeLength / s.PlaybackSpeed
				end
			end
		end
		pcall(buildGui, state)
		local camera = Workspace.CurrentCamera
		state.baseFov = if camera then camera.FieldOfView else nil
		if HideShelves and ctx.Store then
			local keep = { base.Position }
			local character = characterOf(ctx)
			local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
			if root and root:IsA("BasePart") then
				table.insert(keep, root.Position)
			end
			local okShelves, session = pcall(HideShelves.New, { store = ctx.Store, floorY = base.Position.Y, keep = keep, exclude = { ctx.Folder } })
			state.shelves = if okShelves then session else nil
		end
	end
	state.cues = ChestPlan.Cues(p, lengths)
	-- Perso : posé à côté du colis, Unbox_Open tenue sur l'image Impact (vitesse 0, la scène règle son temps).
	local character = characterOf(ctx)
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if humanoid and root and root:IsA("BasePart") then
		state.standHeight = humanoid.HipHeight + root.Size.Y / 2
		if ctx.Opener then
			local animator = humanoid:FindFirstChildOfClass("Animator")
			local folder = findIn(assets(), { "Animations", "Player" })
			local animation = if folder then folder:FindFirstChild(New.OpenSequence.Action.Anim) else nil
			if animator and animation and animation:IsA("Animation") then
				local okTrack, track = pcall(function(): AnimationTrack?
					if TrackCache then
						return TrackCache.Load(animator, animation)
					end
					return animator:LoadAnimation(animation)
				end)
				if okTrack and track then
					track.Looped = false
					track.Priority = Enum.AnimationPriority.Action
					track:Play(0, 1, 0)
					state.track = track
				end
			end
		end
	end
	Chest.Step(state, 0)
	return state, nil
end

-- Image -------------------------------------------------------------------------------------------------------------

local function play(state: State, t: number)
	local cues = state.cues
	while state.cueIndex <= #cues and cues[state.cueIndex].at <= t do
		local cue = cues[state.cueIndex]
		state.cueIndex += 1
		local sound = state.sounds[cue.sound]
		local current = state.playing
		if current then
			current:Stop() -- un seul son à la fois
		end
		state.playing = nil
		if sound and cue.length > 0 then
			sound.Volume = cue.volume
			sound.TimePosition = 0
			sound:Play()
			state.playing = sound
			state.stopAt = cue.at + cue.length
		end
	end
	local current = state.playing
	if current and t >= state.stopAt then
		current:Stop()
		state.playing = nil
	end
end

local function place(state: State, entry: ModelEntry, k: number, y: number, angleY: number, arrival: number)
	local model = entry.model
	local want = entry.scale * k
	if entry.applied == nil or math.abs((entry.applied :: number) - want) > want * 0.002 then
		pcall(function()
			model:ScaleTo(want)
		end)
		entry.applied = want
	end
	model:PivotTo(state.base * CFrame.new(0, y + entry.height * k * 0.5, -state.width * 0.085 * (1 - arrival)) * CFrame.Angles(0, angleY, 0) * CFrame.new(-entry.center * k))
end

local function showModel(entry: ModelEntry?, visible: boolean, color: Color3?)
	if entry == nil then
		return
	end
	for part, a in entry.parts do
		part.Transparency = if visible then a else 1
		if color then
			part.Color = color
		end
	end
end

local function pose(state: State, t: number)
	local p = state.plan
	local ctx = state.ctx
	local reduced = ctx.Reduced
	local base = state.base
	local B, T0, H, white, P, D, L = p.open, p.color, p.shapesAt, p.white, p.burst, p.turn, p.pose
	local d, r = t - B, t - T0
	local pop = New.LuckPop.Time
	local hits = p.hits
	local av = sat((t - p.departs[1]) / (hits[#hits] - p.departs[1]))
	local _, reached = ChestPlan.Luck(p, t)
	local tier, lastHit, delta, bond = ChestPlan.Hit(p, t)
	local force = tier / #hits
	local rel = sat(delta / ChestPlan.Hop(p, math.max(1, tier)))
	local nextHit = if tier == 0 then hits[1] else (hits[tier + 1] or B)
	local milestone = p.milestone
	local beforeHit = sat(1 - (nextHit - t) / milestone.Crush)
	local spring = if tier > 0 then curve(Vfx.Spring, delta * New.ActionSpeed) * (1 - rel) else 0
	local flash = math.max(0, 1 - rel)
	local shake = if reduced then 0 else bond * math.sin(2 * math.pi * milestone.Hz * delta) * milestone.Amp * (0.25 + force)
	local feint = p.strong and t >= p.feint and t < B
	local tension = if feint and t < B - 0.08 and not reduced then math.sin(math.pi * sat((t - p.feint) / (B - p.feint - 0.08))) else 0
	local info = Rarities.ById[ctx.Rarity]
	local color: Color3 = if info and info.Rainbow then Color3.fromHSV((0.56 + t * 0.21) % 1, 0.76, 1) elseif info then info.Color else WHITE
	local grow = 1 + (p.grow - 1) * (0.6 * av + 0.4 * smooth(av))
	local squeeze = if d >= 0 or (p.strong and t > B - 0.08) then 0 else beforeHit * milestone.CrushY + New.React.Squash * flash * 0.35
	local burstQ = if t >= white then 1 else sat((t - P) / New.React.Time)
	local poof = if t >= P + New.React.Time * 0.5 then 1 else smooth((burstQ - 0.08) / 0.42)
	if ChestConfig.ShapesHideCrate then
		poof = math.max(poof, smooth((t - H) / ChestConfig.HideTime))
	end
	local back = smooth((t - p.lift) / p.course)
	local shrink = (1 - 0.51 * back) * (1 - 0.24 * poof)
	local sx = grow * (1 + squeeze * 0.55 - spring * 0.21) * shrink
	local sy = grow * (1 + spring - squeeze) * shrink
	local lift = out(t / p.intro)
	local width = state.width
	local centerY = math.sin(math.pi * lift) * New.BoxHop * 0.36 + bond * New.React.Jump * 0.16 * force
	local foot = base * CFrame.new(0, centerY - width * 0.018 * back, (1 - lift) * New.BoxOut + width * 0.265 * back)
		* CFrame.Angles(0, 0, shake + tension * milestone.Amp * math.sin(t * milestone.Hz * 6))
	local open = sat((t - p.lift) / p.course)
	local angle = ChestPlan.Lid(p, t)
	local k = Vector3.new(sx, sy, sx)
	local axis = state.hinge * k
	local lidFrame = foot * CFrame.new(axis) * CFrame.Angles(math.rad(angle), 0, 0) * CFrame.new(-axis)
	local dark = back * 0.72
	local touched = 0
	local crateGone = poof >= 1 and t > H
	for _, e in state.parts do
		local part = e.part
		if crateGone then
			if part.Transparency < 1 then
				part.Transparency = 1
				touched += 1
			end
			continue
		end
		part.Size = e.size * k
		local localFrame = CFrame.new(e.offset.Position * k) * e.offset.Rotation
		part.CFrame = (if e.lid then lidFrame else foot) * localFrame
		part.Color = e.color:Lerp(NIGHT, dark)
		part.Transparency = e.alpha + (1 - e.alpha) * poof
		touched += 1
	end
	for _, block in state.blocks do
		local q = sat((burstQ - block.delay) / (1 - block.delay))
		local part = block.part
		if q > 0 and q < 1 then
			local at = block.p + block.v * q - UP * (q * q * 0.82)
			local spin = block.spin * q
			part.CFrame = base * CFrame.new(width * Vector3.new(at.X + math.sign(at.X) * 0.46 * out(q / 0.45), math.max(0.028, at.Y), at.Z + 0.26))
				* CFrame.Angles(spin.X, spin.Y, spin.Z)
			part.Transparency = 1 - smooth(q / 0.20) * (1 - smooth((q - 0.54) / 0.46))
			touched += 1
		elseif part.Transparency < 1 then
			part.Transparency = 1
			touched += 1
		end
	end
	local h = state.extents.Y * grow
	local bodyTop = state.hinge.Y * grow
	local fuite = if d < 0 then math.max(bond * (0.2 + 0.8 * force), (reached / #p.steps) * (if feint then 0.89 else 0.57)) else math.sin(math.pi * open)
	if crateGone then
		fuite = 0
	end
	local slit = state.slit
	slit.Enabled = fuite > 0.01
	if slit.Enabled then
		slit.Color = ColorSequence.new(WHITE, color:Lerp(WHITE, 0.72))
		slit.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.18, 1 - fuite * 0.69),
			NumberSequenceKeypoint.new(0.82, 1 - fuite * 0.69),
			NumberSequenceKeypoint.new(1, 1),
		})
		slit.Width0 = h * (0.045 + 0.023 * bond) * fuite
		slit.Width1 = slit.Width0
		for i, at in { slit.Attachment0, slit.Attachment1 } do
			local target = at :: Attachment
			target.Position = base:PointToObjectSpace(foot:PointToWorldSpace(Vector3.new((i - 1.5) * state.bodySize.X * sx * 0.94, axis.Y + bond * h * 0.074, -state.extents.Z * sx * 0.51)))
		end
	end
	-- Perso de l'ouvreur : à côté du colis, Unbox_Open sur l'image Impact ; effacé en local après l'ouverture.
	local character = characterOf(ctx)
	if character then
		if ctx.Opener then
			local root = character:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") then
				local x = state.extents.X * grow / 2 + New.StandFaceGap + 0.15 - beforeHit * 0.22 + bond * 0.22 + New.Recoil * smooth(d / New.RecoilTime)
				pcall(function()
					root.AssemblyLinearVelocity = Vector3.zero
					root.CFrame = base * CFrame.new(state.side * x, state.standHeight, 0) * CFrame.Angles(0, state.side * math.pi / 2, 0)
				end)
			end
			local track = state.track
			if track and track.Length > 0 then
				local action = New.OpenSequence.Action
				local key = UnboxPlan.actionTime(action) * action.Impacts[1]
				local at = key * sat((t - p.intro) / (hits[1] - p.intro))
				if t >= B then
					at = key + d
				elseif tier > 0 then
					local span = nextHit - lastHit
					at = key + math.min(0.19, span * 0.45) * math.sin(2 * math.pi * sat(delta / span))
				end
				pcall(function()
					track.TimePosition = math.min(at, track.Length - 0.001)
				end)
			end
		end
		local fade = smooth(d / pop)
		if fade > 0 and state.charFade < 1 then
			if next(state.charParts) == nil then
				for _, x in character:GetDescendants() do
					if x:IsA("BasePart") or x:IsA("Decal") then
						state.charParts[x] = (x :: any).LocalTransparencyModifier
					end
				end
			end
			for x, before in state.charParts do
				local target = x :: any
				target.LocalTransparencyModifier = math.max(before, fade)
			end
			state.charFade = fade
		end
	end
	-- Index : une silhouette noire à la fois, sur place ; la gagnante blanchit ; puis l'objet en couleur.
	local index = ChestPlan.Shape(p, t)
	local shape = p.shapes[index]
	local age = t - shape.start
	local dark2 = t >= H and t < white
	local holding = dark2 and shape.bait and t >= shape.top
	local rise = smooth((t - H) / math.min(New.Overexpose, white - H))
	local peak = if r < 0 then 0 elseif r < 0.08 then out(r / 0.08) else 1 - smooth((r - 0.08) / 0.12)
	local arrival = sat((t - D) / Crate.ItemGrow)
	local turn = math.rad(360) * smooth(arrival)
	local scale = 0.82 * (1 + 0.12 * peak) + 0.18 * out(arrival) + (New.GrowBounce - 1) * 0.36 * math.sin(math.pi * arrival)
	local altitude = (bodyTop + 0.59 * width) * rise * (1 - smooth(arrival)) + math.sin(math.pi * arrival) * width * 0.18
	local gainHeight = state.gainHeight
	local visibleShape = if t >= H and r < 0 then index else 0
	if visibleShape ~= state.shown then
		showModel(state.shapes[state.shown], false, nil)
		showModel(state.shapes[visibleShape], true, nil)
		state.shown = visibleShape
	end
	if t >= white and not state.whiteDone then
		state.whiteDone = true
		showModel(state.shapes[visibleShape], visibleShape ~= 0, WHITE)
	end
	local entry = state.shapes[visibleShape]
	if entry then
		local k2 = 0.82
		if dark2 then
			local attack = math.min(0.06, (shape.stop - shape.start) * 0.4)
			k2 *= 1 - (if index == #p.shapes then 0.06 else 0.16) * (1 - out(age / attack))
			if holding then
				local held = t - shape.top
				local m = shape.milestone
				local freeze = if m then m.Freeze else 0
				local crush = if m then m.Crush else 0
				if held < shape.hold - freeze then
					k2 *= 1 + 0.04 * math.sin(math.pi * held / shape.hold)
				end
				if crush > 0 and m then
					k2 *= 1 - m.CrushY * smooth((held - shape.hold + freeze + crush) / crush)
				end
			end
		end
		place(state, entry, k2, bodyTop + 0.59 * width + gainHeight * 0.41 - entry.height * k2 * 0.5, 0, 0)
		touched += 1
	end
	local gain = state.gain
	state.top = base:PointToWorldSpace(Vector3.new(0, altitude + gainHeight * scale, -width * 0.085 * (1 - arrival)))
	if (r >= 0) ~= (state.gainShown == true) then
		state.gainShown = r >= 0
		showModel(gain, r >= 0, nil)
	end
	if r >= 0 then
		place(state, gain, scale, altitude, turn, arrival)
		touched += 1
	end
	state.perFrame = touched
	-- Caméra (ouvreur) : rapprochée sur la caisse, puis sur l'objet ; orbite courte du côté du perso.
	local mix = smooth(open)
	local presentation = state.presentation
	local topMost = math.max(bodyTop + state.bodySize.Z * grow, bodyTop + width * 0.59 + gainHeight * 0.91)
	local near = math.max(ChestConfig.Camera.Near, h * 1.95, state.extents.X * grow * 1.18)
	local alone = smooth(arrival)
	local distance = near + (math.max(topMost * 0.982, width * 1.36, ChestConfig.Camera.MinOpen) - near) * mix + (1 - lift) * 3
	distance += (math.max(ChestConfig.Camera.MinItem, presentation * 1.19, gainHeight * 1.32) - distance) * alone
	local aim = h * 0.72 + (topMost * 0.612 - h * 0.72) * mix
	aim += (gainHeight * 0.59 - aim) * alone + gainHeight * 0.25 * math.sin(math.pi * arrival)
	local sweep = math.rad(Cine.V2.OrbitMax) * (0.28 + 0.09 * p.rank)
	local yaw = 0.18 + sweep * (1 - av) * 0.40 + 0.25 * math.sin(math.pi * open) - 0.18 * mix
	local tilt = 0
	if not reduced then
		tilt = if tier > 1 then ({ 0, 0.08, 0.15, 0.24 })[math.min(tier, 4)] * impulse(delta, 0.10) else 0
		tilt += 0.35 * impulse(d, 0.12) + (if p.rank == 7 then 0.60 else 0.45) * impulse(r, 0.14) - 0.12 * impulse(t - L, 0.08)
	end
	local textPlace = smooth((t - T0) / New.React.Time)
	local itemCenter = altitude + gainHeight * scale * 0.5
	local final = math.max(distance, gainHeight * scale * 1.54)
	distance += (final - distance) * textPlace
	aim += (itemCenter + distance * (if p.word then 0.116 else 0.068) - aim) * textPlace
	local look = base:PointToWorldSpace(Vector3.new(0, aim, 0))
	local offset = base:VectorToWorldSpace(Vector3.new(state.side * math.sin(yaw), 0.245 - 0.12 * alone, -math.cos(yaw)))
	state.focus = look
	state.cameraOffset = offset * distance
	state.camera = CFrame.lookAt(look + offset * distance, look) * CFrame.Angles(math.rad(tilt), 0, 0)
	state.fov = Cine.Camera.Fov - (if reduced then 0 else ChestConfig.Camera.Zoom) * smooth((t - white + 0.15) / 0.15) * (1 - smooth(r / 0.12))
	-- Lumière et faisceaux.
	local subject = altitude + gainHeight * scale * 0.5
	local heart = state.points.Heart
	heart.Position = Vector3.new(0, if r >= 0 then math.max(0.6, subject * 0.72) else bodyTop, -state.extents.Z * grow * 0.21 * (1 - mix))
	local light = state.light
	light.Color = if t < T0 then hex("FFF0BE") else color:Lerp(AMBER, 0.29)
	light.Range = if d < 0 then width * 0.46 else width * 0.96
	light.Brightness = if r >= 0 then 0.20 + peak * 0.64 + 0.14 * alone elseif d >= 0 then 0.85 * (1 - mix) else fuite * 0.16
	local intensity = if r >= 0 then (0.12 + 0.19 * peak) * (1 - alone) elseif d >= 0 then 0.55 * math.sin(math.pi * open) else 0
	for i, b in state.backlights do
		b.Enabled = intensity > 0.01 and (i <= 2 or p.rank >= 4)
		if b.Enabled then
			local sign = if i % 2 == 1 then -1 else 1
			local wide = i > 2
			local origin = if r >= 0 then subject else bodyTop
			b.Width0 = width * (if wide then 0.24 else 0.13)
			b.Width1 = b.Width0 * 1.35
			local a0 = b.Attachment0 :: Attachment
			a0.Position = Vector3.new(sign * width * 0.21, origin * 0.78, width * 0.6)
			local a1 = b.Attachment1 :: Attachment
			a1.Position = Vector3.new(sign * width * (if wide then 1.18 else 0.71), origin + width * (if wide then 0.58 else 1.06) + sign * width * 0.10, width * 0.68)
			b.Color = ColorSequence.new(color:Lerp(AMBER, 0.25), color)
			b.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.24, 1 - intensity), NumberSequenceKeypoint.new(1, 1) })
		end
	end
	local dim = state.itemSize
	local ratio = presentation / math.max(dim.X, dim.Y, dim.Z, 1e-3)
	local radiusX = math.max(0.90 * dim.X * ratio, 0.75 * dim.Y * ratio, width)
	local radiusY = math.max(0.65 * dim.Y * ratio, width * 0.68)
	local depth = math.max(0.08 * width, dim.Z * ratio * 0.54)
	local second = p.rank == 7 and r >= 0.13
	local u = if second then sat((r - 0.13) / 0.18) else sat(r / New.React.Time)
	local budget = #state.shards
	for i, b in state.shards do
		b.Enabled = u > 0 and u < 1 and (not second or i % 3 ~= 0)
		if b.Enabled then
			local a = (i - 0.22) * math.pi * 2 / budget + 0.105 * math.sin(i * 15) + (if second then 0.26 else 0)
			local dir = Vector3.new(math.cos(a) * radiusX * 1.30, math.sin(a) * radiusY * 1.23, 0)
			local start = Vector3.new(0, subject, depth)
			local size = (1 + 0.31 * math.sin(11 * i + 0.4)) * (if second then 1.25 else 1) * (if p.rank == 7 then 1.14 else 1)
			local a0 = b.Attachment0 :: Attachment
			a0.Position = start + dir * size * (0.19 + 0.78 * smooth(u))
			local a1 = b.Attachment1 :: Attachment
			a1.Position = start + dir * size * (0.46 + 0.54 * out(u))
			b.Width0 = width * (0.014 + 0.013 * (i % 3)) * math.sin(math.pi * math.sqrt(u))
			b.Width1 = 0.001
			b.Color = ColorSequence.new(WHITE, if i % 3 == 0 then color else AMBER)
			b.Transparency = NumberSequence.new(0.01 + 0.96 * u * u, 0.42 + 0.57 * u * u)
		end
	end
	local function passed(v: number): boolean
		return state.last < v and t >= v
	end
	local function emit(e: ParticleEmitter?, n: number, c: Color3)
		if e and n > 0 then
			e.Color = ColorSequence.new(c, WHITE)
			e:Emit(n)
		end
	end
	local share = if ctx.LowEnd then ChestConfig.LowEndShare else 1
	if tier > 0 and passed(lastHit) then
		emit(state.glitter, 2 + tier, AMBER)
	end
	if passed(p.lift) then
		emit(state.glitter, 6 + p.rank, AMBER)
	end
	local zig = { { 0.21, 0.04 }, { 0.41, 0.21 }, { 0.38, 0.13 }, { 0.63, 0.32 }, { 0.58, 0.22 }, { 0.87, 0.44 }, { 0.63, 0.09 }, { 0.78, 0.13 } }
	for _, g in state.sides do
		local i = g.side
		local charge = if t < B and tier >= 3 then bond * force else 0
		local arcGain = if p.strong and r >= 0 then math.max(0, 1 - r / 0.24) else 0
		for j, b in g.arc do
			b.Enabled = charge > 0 or arcGain > 0
			if b.Enabled then
				local function vertex(kk: number): Vector3
					local xy = zig[kk]
					local x, y = xy[1], xy[2]
					if arcGain > 0 then
						local reach = radiusX * (if p.rank == 7 then 1.50 else 1.18) * (if second then 1.25 else 1)
						local vertical = (y - 0.09) * (if i == 1 then 1 else -1) + (if i < 0 then x * 0.18 else 0)
						return Vector3.new(i * reach * x, subject + radiusY * vertical * 1.24, depth)
					end
					return Vector3.new(i * state.extents.X * grow * (0.39 + x * 0.45), bodyTop + h * (y - 0.035), -0.06 * width)
				end
				local a0 = b.Attachment0 :: Attachment
				a0.Position = vertex(if j == 6 then 3 else j)
				local a1 = b.Attachment1 :: Attachment
				a1.Position = vertex(j + 1)
				b.Width0 = width * (0.013 * charge + 0.034 * arcGain) * (if j > 5 then 0.48 else 1)
				b.Width1 = b.Width0 * (if j == 5 or j == 7 then 0.02 else 0.88)
				b.Color = ColorSequence.new(WHITE, if arcGain > 0 then AMBER else hex("FFB789"))
				b.Transparency = NumberSequence.new(0.1, 0.18)
			end
		end
		if passed(T0) or (p.rank == 7 and passed(T0 + 0.13)) then
			local n = math.floor(ChestConfig.Confetti[p.rank] * share + 0.5)
			if second then
				n = math.round(n * 0.65)
			end
			local stars = math.ceil(n / 3)
			local shift = (if i < 0 then 0.42 else 0.53) * (if p.rank == 7 then 1.19 else 1) * (if second then 1.25 else 1)
			g.at.Position = Vector3.new(i * radiusX * shift, subject + radiusY * (if i < 0 then -0.25 else 0.13), depth)
			emit(g.stars, stars, AMBER)
			emit(g.confetti, n - stars, color)
		end
		if passed(P) and t < white then
			g.smokeAt.Position = Vector3.new(i * width * (if i < 0 then 0.60 else 0.71), width * (if i < 0 then 0.15 else 0.08), width * 0.22)
			emit(g.smoke, math.floor(((if i < 0 then 5 else 2) + p.rank) * share + 0.5), hex("CFB799"))
		end
		if passed(white) and g.smoke then
			g.smoke:Clear()
			g.smoke.TimeScale = 0
		end
		if passed(L) then
			g.glowAt.Position = Vector3.new(i * width * 0.23, gainHeight * (if i < 0 then 0.24 else 0.56), 0.05 * width)
			emit(g.glow, 1 + p.rank, AMBER)
		end
	end
end

-- Textes de l'ouvreur (démo : coteLab, textesLab).
local function texts(state: State, t: number)
	local gui = state.gui
	if gui == nil then
		return
	end
	local p = state.plan
	local ctx = state.ctx
	local lines = state.lines
	local camera = Workspace.CurrentCamera
	local view = if camera then camera.ViewportSize else Vector2.new(T.RefWidth, T.RefHeight)
	local unit = math.min(view.Y / T.RefHeight, view.X / T.RefWidth)
	local reduced = ctx.Reduced
	local function entry(u: number): number
		return if reduced then 1 else 1 + T.Entry * (1 - out((u - 1 / 24) / T.EntryTime))
	end
	local B, T0, H, white, L = p.open, p.color, p.shapesAt, p.white, p.pose
	-- Luck : de l'arrivée du colis à l'ouverture.
	local row = state.luckRow :: GuiObject
	row.Visible = t >= p.intro and t < B
	if row.Visible then
		local value = ChestPlan.Luck(p, t)
		local shown = UnboxPlan.scaledLuck(ctx.Plan, value, ctx.Scale)
		local text = UnboxPlan.luckText(shown)
		write(lines.Luck, text)
		local tier, _, delta = ChestPlan.Hit(p, t)
		local bump = if tier > 1 and not reduced then 1 + T.LuckBump * (1 - sat(delta / Vfx.PulseTime)) ^ 2 else 1
		local target = state.luckScale :: UIScale
		target.Scale = unit * entry(t - p.intro) * bump
		fadeOut(lines.Luck, B - t)
		local clover = state.clover
		if clover then
			clover.Position = UDim2.fromOffset(-widthOf(text, T.Luck.Size) / 2, 0)
			clover.ImageTransparency = sat(1 - (B - t) / 0.2)
		end
	end
	-- Cote : des silhouettes au blanc.
	local block = state.oddsBlock :: GuiObject
	block.Visible = t >= H and t < T0
	if block.Visible then
		local _, value = ChestPlan.Shape(p, t)
		local _, before = ChestPlan.Shape(p, t - 1 / 24)
		local number = grouped(value)
		local size = T.Odds.Size
		local wIn = widthOf("1 IN", size)
		local wNumber = widthOf(number, size)
		local gap = size * 0.3
		local total = wIn + gap + wNumber
		local progress = sat((t - H) / (white - H))
		local target = state.oddsScale :: UIScale
		target.Scale = unit * (0.83 + 0.29 * progress) * (if value ~= before and not reduced then 1 + T.OddsBump else 1)
		write(lines.Number, number)
		local palette = T.OddsColors
		colors(lines.Number, if progress < palette.Lavender_At then palette.White elseif progress < palette.Gold_At then palette.Lavender else palette.Gold)
		lines.OneIn.holder.Position = UDim2.fromOffset(-total / 2 + 300, 0)
		lines.Number.holder.Position = UDim2.fromOffset(-total / 2 + wIn + gap + 300, 0)
		for i, plate in state.plates do
			plate.Size = UDim2.fromOffset(total * (0.7 + i * 0.16), size * (0.75 + i * 0.28))
		end
	end
	-- Pile : nom, rareté, poids (deux compteurs : le poids ici, la cote au-dessus), classe ; revenu en bas.
	local stack = state.stack :: GuiObject
	stack.Visible = t >= p.stack
	lines.Income.holder.Visible = t >= L
	if not stack.Visible then
		return
	end
	local u = t - p.stack
	local kilos = ChestPlan.Kg(p, t)
	local tierIndex = 1
	for i, c in Vfx.WeightColors do
		if kilos >= c.From then
			tierIndex = i
		end
	end
	if tierIndex ~= state.kgTier then
		state.kgTier, state.kgPassed = tierIndex, t
	end
	local c = Vfx.WeightColors[tierIndex]
	local pulse = if reduced then 0 else c.Pulse * (1 - sat((t - state.kgPassed) / Vfx.PulseTime)) ^ 2
	write(lines.Weight, ctx.FormatWeight(kilos))
	colors(lines.Weight, { c.Top, c.Mid, c.Bottom })
	local wordOn = p.word and t >= p.wordAt
	local springScale = 1
	if not (wordOn or reduced or (pulse > 0 and t - state.kgPassed < Vfx.PulseOverSpring)) then
		local list = Vfx.WeightSpring
		for i = 2, #list do
			local a, b = list[i - 1], list[i]
			if u <= b[1] then
				local x = sat((u - a[1]) / (b[1] - a[1]))
				if i > 2 then
					x = (1 - math.cos(x * math.pi)) * 0.5
				end
				local fromV = if i == 3 then T.WeightAttack else a[2]
				local toV = if i == 2 then T.WeightAttack else b[2]
				springScale = fromV + (toV - fromV) * x
				break
			end
		end
	end
	lines.Weight.scale.Scale = (T.WeightScale[tierIndex] or 1) * (1 + pulse) * springScale
	lines.Weight.holder.Position = UDim2.fromOffset(0, -8)
	lines.SizeClass.holder.Visible = wordOn
	local height = T.StackHeight
	if wordOn then
		local age = t - p.wordAt
		local x = sat(age / 0.33) - 1
		local sc = if reduced then 1 else 1 - 0.7 * (2.70158 * x ^ 3 + 1.70158 * x ^ 2)
		local lift = math.max(0, sc - 1) * 60
		local e = 1 - (1 - sat(age / Vfx.SizeClass.RarityTime)) ^ 2
		lines.SizeClass.scale.Scale = sc
		lines.SizeClass.holder.Position = UDim2.fromOffset(0, -67)
		lines.Rarity.scale.Scale = 1 - (1 - Vfx.SizeClass.RarityScale) * e
		lines.Rarity.holder.Position = UDim2.fromOffset(0, -155 - lift + 10 * e)
		lines.ItemName.holder.Position = UDim2.fromOffset(0, -227 - lift + 18 * e)
		height = 258 + lift - 18 * e
	else
		lines.Rarity.holder.Position = UDim2.fromOffset(0, -78)
		lines.ItemName.holder.Position = UDim2.fromOffset(0, -142)
	end
	-- La pile suit le haut projeté de l'objet.
	local top = state.top
	local screenY, screenX = view.Y * 0.4, view.X * 0.5
	if camera then
		local v = camera:WorldToViewportPoint(top)
		screenX, screenY = v.X, v.Y
	end
	local y = screenY - 12 - ((not p.word and p.kg >= Vfx.Milestones[2].At) and 20 * unit or 0)
	local baseScale = 0.39 + 0.61 * smooth(u / math.max(L - p.stack, 1e-3))
	local target = state.stackScale :: UIScale
	target.Scale = math.min(unit * baseScale * entry(u), math.max(0.01, (y - 6) / height))
	stack.Position = UDim2.fromOffset(screenX, y)
	lines.Income.scale.Scale = unit * (1 + (if reduced then 0 else T.LuckBump) * (1 - sat((t - L) / Vfx.PulseTime)) ^ 2)
	for _, key in { "ItemName", "Rarity", "Weight", "SizeClass", "Income" } do
		fadeOut(lines[key], p.finish - t)
	end
end

-- Meubles qui coupent la vue (HideShelves) et mur : la caméra s'arrête devant un mur, les meubles sont cachés.
local function clearView(state: State, dt: number)
	local cam = state.camera
	if cam == nil then
		return
	end
	local focus = state.focus
	local from = cam.Position
	local skip: { Instance } = { state.ctx.Folder }
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(skip, player.Character)
		end
	end
	local shelves = state.shelves
	if shelves and HideShelves then
		state.shelfCheck -= dt
		local okLook, through = pcall(HideShelves.Look, shelves, from, { focus, state.base.Position + UP })
		if okLook and type(through) == "table" then
			for _, inst in through do
				table.insert(skip, inst)
			end
		end
		if state.shelfCheck <= 0 then
			state.shelfCheck = 0.1
			pcall(HideShelves.Claim, shelves, from, { focus, state.base.Position + UP })
		end
	end
	local offset = from - focus
	local ok, hit = pcall(function(): RaycastResult?
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = skip
		params.RespectCanCollide = true
		return Workspace:Raycast(focus, offset, params)
	end)
	if ok and hit then
		local reach = math.max((hit.Position - focus).Magnitude - 0.5, 1)
		state.camera = cam.Rotation + (focus + offset.Unit * reach)
	end
end

function Chest.Step(state: State, dt: number): string?
	if state.destroyed then
		return nil
	end
	state.t += dt
	local p = state.plan
	local t = math.min(state.t, p.finish)
	local ok, err = pcall(function()
		pose(state, t)
	end)
	if not ok then
		warn(`[Reveal/Chest] image en erreur ({err}) : fin de la scène`)
		state.t = p.finish
		t = p.finish
	end
	if state.ctx.Opener then
		pcall(texts, state, t)
		play(state, t)
		pcall(clearView, state, dt)
	end
	state.last = t
	if t >= p.finish and not state.done then
		state.done = true
		local current = state.playing
		if current and current.IsPlaying and state.stopAt > p.finish then
			current:Stop()
		end
		-- Le joueur reprend la main (RevealDone) : perso rendu et geste arrêté tout de suite ; l'objet reste posé.
		local track = state.track
		if track then
			state.track = nil
			pcall(function()
				track:Stop(0.15)
			end)
		end
		for inst, value in state.charParts do
			if inst.Parent ~= nil then
				pcall(function()
					(inst :: any).LocalTransparencyModifier = value
				end)
			end
		end
		table.clear(state.charParts)
		state.charFade = 1
		return "Done"
	end
	return nil
end

function Chest.Camera(state: State): (CFrame?, number?)
	return state.camera, state.fov
end

-- Fondu du champ de vision rendu à RevealController (Unbox.ScreenFade) ; meubles rendus. Une fois.
function Chest.Release(state: State): any
	if state.released then
		return nil
	end
	state.released = true
	local shelves = state.shelves
	if shelves and HideShelves then
		pcall(HideShelves.Release, shelves)
	end
	local camera = Workspace.CurrentCamera
	if not state.ctx.Opener or camera == nil or state.baseFov == nil then
		return nil
	end
	return { fovFrom = camera.FieldOfView, fovTo = state.baseFov, fovLast = camera.FieldOfView, edgeFrom = 0, glow = nil, screen = nil, wasEnabled = false }
end

function Chest.Destroy(state: State)
	if state.destroyed then
		return
	end
	local fade = Chest.Release(state)
	state.destroyed = true
	if fade then
		local camera = Workspace.CurrentCamera
		if camera and fade.fovTo then
			camera.FieldOfView = fade.fovTo
		end
	end
	local current = state.playing
	if current then
		current:Stop()
	end
	local track = state.track
	if track then
		pcall(function()
			track:Stop(0.15)
		end)
	end
	for inst, value in state.charParts do
		if inst.Parent ~= nil then
			pcall(function()
				local target = inst :: any
				target.LocalTransparencyModifier = value
			end)
		end
	end
	table.clear(state.charParts)
	for _, inst in state.created do
		inst:Destroy()
	end
	table.clear(state.created)
end

function Chest.GetState(state: State): { [string]: any }
	local p = state.plan
	local index, value = ChestPlan.Shape(p, math.min(state.t, p.finish))
	return {
		T = state.t,
		Done = state.done,
		Finish = p.finish,
		Shape = index,
		Shown = state.shown,
		Odds = value,
		Target = p.target,
		Lid = ChestPlan.Lid(p, math.min(state.t, p.finish)),
		Cues = #state.cues,
		PerFrame = state.perFrame,
		Created = #state.created,
		Gui = state.gui ~= nil,
		Focus = state.focus,
		Sounds = (function(): number
			local n = 0
			for _ in state.sounds do
				n += 1
			end
			return n
		end)(),
	}
end

return Chest
