--!strict
-- BaseShieldDomeController (client, L-981 ; Features.BaseShieldDome) : le dôme de Clément autour d'une boutique tant que son bouclier
-- de base dure (Config/BaseShield), chez tous les joueurs. Notice : docs/claude/notes/2026-12-26_dome_bouclier.md ; réglages :
-- BaseShield.Dome.
--   Relevé toutes les Interval s : attributs de la parcelle (fin, palier, propriétaire, fond) et du propriétaire (étage). La copie de
--   FX_Shield_<palier> vit dans Workspace/BaseShieldDomes, hors de la parcelle. Palier, taille ou propriétaire changé : remplacée.
--   LinesInside ne se voit que de l'intérieur (caméra à moins d'un rayon du centre).
--   Bouclier qui s'allume : les tuiles montent du sol au sommet, puis le dôme ; qui finit : elles tombent. Déjà actif à l'arrivée du
--   joueur, parcelle libérée, trop loin, ou une autre animation en cours : posé ou retiré d'un coup.
--   VISUAL EFFECTS sur OFF ou ULTRA PERFORMANCE : le dôme reste (il dit une règle du jeu), sans particules ni animation.
-- Rien à toucher, cliquer ni viser : aucune collision, invisible aux rayons (caméra, coups). Modèle absent : rien. Rien n'est envoyé au
-- serveur. Pas fait : l'effet d'un coup reçu (son point d'impact n'arrive pas ici) et le temps restant sur Root/TimerPoint.

local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local BaseShield = require(Config:WaitForChild("BaseShield"))
local Settings = require(Config:WaitForChild("Settings"))
local ShopBuild = require(Config:WaitForChild("ShopBuild"))
local ShopGrowth = require(Config:WaitForChild("ShopGrowth"))
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))
local ShopFloor = require(Shared:WaitForChild("ShopFloor"))
local ShopInside = require(Shared:WaitForChild("ShopInside"))

local DOME = BaseShield.Dome
local PLOT_TAG = "PlayerPlot"
local OWNER_ATTRIBUTE = "OwnerUserId" -- PlotService ; 0 : parcelle libre
local FLOOR_STANDS_ATTRIBUTE = "FloorStands" -- DisplayService, sur le Player
local INSIDE = "LinesInside"
local LINES = "Lines"
local TILE = "TileRim"
local RISING = { INSIDE, LINES, "Veil", "Glow" } -- cachés pendant que les tuiles montent

type Spot = { Radius: number, Z: number }
type Dome = {
	key: string,
	owner: number,
	copy: Model,
	root: BasePart,
	radius: number,
	scale: number,
	rest: { [string]: number }, -- transparence de Clément, par pièce
	inside: BasePart?,
	emitters: { ParticleEmitter },
}
type Cell = { at: CFrame, size: Vector3 }
type Named = { name: string, cell: Cell }

local BaseShieldDomeController = {}

local localPlayer = Players.LocalPlayer
local folder: Folder? = nil
local domes: { [Model]: Dome } = {}
local bare: { [Model]: number } = {} -- parcelle vue sans bouclier au dernier relevé → son propriétaire

-- L'animation en cours, une seule à la fois.
local moving: { dome: Dome?, finish: () -> (), link: RBXScriptConnection }? = nil
local pool: { BasePart } = {} -- tuiles gardées d'une animation à l'autre

local function setTransparency(part: Instance?, value: number)
	if part and part:IsA("BasePart") and part.Transparency ~= value then
		part.Transparency = value
	end
end

local function stopMoving()
	local current = moving
	if current == nil then
		return
	end
	moving = nil
	current.link:Disconnect()
	for _, tile in pool do
		tile.Parent = nil
	end
	current.finish()
end

local function play(dome: Dome?, seconds: number, step: (t: number) -> (), finish: () -> ())
	local start = os.clock()
	local link = RunService.PreRender:Connect(function()
		local t = os.clock() - start
		if t < seconds then
			step(t)
		else
			stopMoving()
		end
	end)
	moving = { dome = dome, finish = finish, link = link }
	step(0)
end

local function tileLimit(): number
	return if UserInputService.PreferredInput == Enum.PreferredInput.Touch then DOME.TilesTouch else DOME.Tiles
end

-- Les tuiles du dôme, du sol au sommet (attaches C001 à C277 de Root).
local function cellsOf(dome: Dome): { Cell }
	local found: { Named } = {}
	for _, point in dome.root:GetChildren() do
		local radius = point:GetAttribute("CellRadius")
		if point:IsA("Attachment") and type(radius) == "number" and string.match(point.Name, "^C%d+$") then
			local r = radius * dome.scale
			table.insert(found, {
				name = point.Name,
				cell = { at = dome.root.CFrame * point.CFrame, size = Vector3.new(2 * r, 0.3, 1.73 * r) },
			})
		end
	end
	table.sort(found, function(a: Named, b: Named): boolean
		return a.name < b.name
	end)
	local cells: { Cell } = {}
	for index, entry in found do
		cells[index] = entry.cell
	end
	return cells
end

local function placeTile(index: number, source: BasePart, cell: Cell, transparency: number): BasePart
	local known: BasePart? = pool[index]
	local tile = known or source:Clone()
	pool[index] = tile
	tile.Color = source.Color
	tile.Size = cell.size
	tile.CFrame = cell.at
	tile.Transparency = transparency
	tile.Parent = folder
	return tile
end

local function showInside(dome: Dome, eye: Vector3?)
	local inside = dome.inside
	if inside == nil or (moving ~= nil and moving.dome == dome) then
		return
	end
	local within = eye ~= nil and (eye - dome.root.Position).Magnitude < dome.radius
	local shown = inside:GetAttribute("ShownTransparency")
	setTransparency(inside, if within then (if type(shown) == "number" then shown else dome.rest[LINES] or 0) else 1)
end

local function appear(dome: Dome)
	local source = dome.copy:FindFirstChild(TILE)
	local cells = cellsOf(dome)
	if source == nil or not source:IsA("BasePart") or #cells == 0 then
		return
	end
	for _, name in RISING do
		setTransparency(dome.copy:FindFirstChild(name), 1)
	end
	local limit = math.min(tileLimit(), #cells)
	local laid = 0
	play(dome, DOME.AppearTime, function(t: number)
		local target = math.ceil(#cells * t / DOME.AppearTime)
		while laid < target do
			laid += 1
			-- Plus de tuile libre (téléphone) : la plus basse monte.
			placeTile((laid - 1) % limit + 1, source, cells[laid], dome.rest[LINES] or 0)
		end
	end, function()
		for _, name in RISING do
			setTransparency(dome.copy:FindFirstChild(name), dome.rest[name] or 1)
		end
		local camera = Workspace.CurrentCamera
		showInside(dome, if camera then camera.CFrame.Position else nil)
	end)
end

-- Les tuiles tombent une par une, du sommet au sol ; le dôme est retiré juste après l'appel.
local function fall(dome: Dome)
	local source = dome.copy:FindFirstChild(TILE)
	local cells = cellsOf(dome)
	if source == nil or not source:IsA("BasePart") or #cells == 0 then
		return
	end
	local count = math.min(tileLimit(), #cells)
	local clear = dome.rest[LINES] or 0
	local tiles: { BasePart } = {}
	local from: { CFrame } = {}
	for index = 1, count do
		local cell = cells[#cells - (index - 1) * #cells // count]
		tiles[index] = placeTile(index, source, cell, clear)
		from[index] = cell.at
	end
	play(nil, DOME.FallSpread + DOME.FallTime, function(t: number)
		for index, tile in tiles do
			local q = math.min((t - (index - 1) / count * DOME.FallSpread) / DOME.FallTime, 1)
			if q > 0 and tile.Transparency < 1 then
				tile.CFrame = from[index] - Vector3.new(0, DOME.FallHeight * q * q, 0)
				tile.Transparency = clear + (1 - clear) * q
			end
		end
	end, function() end)
end

local function remove(plot: Model, animated: boolean)
	local dome = domes[plot]
	if dome == nil then
		return
	end
	domes[plot] = nil
	if moving and moving.dome == dome then
		stopMoving()
	end
	if animated and moving == nil then
		fall(dome)
	end
	dome.copy:Destroy()
end

local function build(plot: Model, key: string, owner: number, tier: number, spot: Spot): Dome?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local effects = if assets then assets:FindFirstChild("FX") else nil
	local template = if effects then effects:FindFirstChild(string.format(DOME.Model, tier)) else nil
	if template == nil or not template:IsA("Model") or template.PrimaryPart == nil then
		return nil
	end
	local copy = template:Clone()
	local reference = template:GetAttribute("Radius")
	local scale = spot.Radius / (if type(reference) == "number" and reference > 0 then reference else DOME.Base.Radius)
	copy:ScaleTo(copy:GetScale() * scale)
	copy:PivotTo(plot:GetPivot() * CFrame.new(0, 0, spot.Z))
	local inside = copy:FindFirstChild(INSIDE)
	local dome: Dome = {
		key = key,
		owner = owner,
		copy = copy,
		root = copy.PrimaryPart :: BasePart,
		radius = spot.Radius,
		scale = scale,
		rest = {},
		inside = if inside and inside:IsA("BasePart") then inside else nil,
		emitters = {},
	}
	for _, inst in copy:GetDescendants() do
		if inst:IsA("BasePart") then
			inst.Anchored = true
			inst.CanCollide = false
			inst.CanTouch = false
			inst.CanQuery = false
			dome.rest[inst.Name] = inst.Transparency
		elseif inst:IsA("ParticleEmitter") then
			table.insert(dome.emitters, inst)
		end
	end
	return dome
end

local function numberOf(inst: Instance, attribute: string): number
	local value = inst:GetAttribute(attribute)
	return if type(value) == "number" then value else 0
end

-- Taille et centre du dôme : boutique de départ, agrandie, ou avec l'étage.
local function spotOf(plot: Model, owner: number): Spot
	local player = Players:GetPlayerByUserId(owner)
	if player and ShopFloor.Bought(numberOf(player, ShopBuild.SlotsAttribute), numberOf(player, FLOOR_STANDS_ATTRIBUTE)) then
		return DOME.Floor
	end
	local back = ShopInside.BackWall(plot) -- nil : boutique entière
	return if back == nil or back > (ShopGrowth.MinBack or back) then DOME.Grown else DOME.Base
end

local function review()
	local now = Workspace:GetServerTimeNow()
	local camera = Workspace.CurrentCamera
	local eye = if camera then camera.CFrame.Position else nil
	local calm = Settings.VfxReduced(localPlayer)
	local animated = not calm and not GuiService.ReducedMotionEnabled
	if not animated then
		stopMoving()
	end
	local seen: { [Model]: boolean } = {}
	local unshielded: { [Model]: number } = {}
	for _, plot in if LiveFeatures.On("BaseShieldDome") then CollectionService:GetTagged(PLOT_TAG) else {} do
		if not plot:IsA("Model") or not plot:IsDescendantOf(Workspace) then
			continue
		end
		seen[plot] = true
		local owner = numberOf(plot, OWNER_ATTRIBUTE)
		local dome: Dome? = domes[plot]
		if owner == 0 or BaseShield.Left(plot, now) <= 0 then
			unshielded[plot] = owner
			if dome then
				local near = eye ~= nil and (eye - dome.root.Position).Magnitude < DOME.AnimDistance
				remove(plot, animated and near and dome.owner == owner)
			end
			continue
		end
		local tier = math.max(numberOf(plot, BaseShield.TierAttribute), 1)
		local spot = spotOf(plot, owner)
		local key = `{owner} {tier} {spot.Radius}`
		if dome and dome.key ~= key then
			remove(plot, false)
			dome = nil
		end
		if dome == nil then
			local made = build(plot, key, owner, tier, spot)
			if made == nil then
				continue
			end
			domes[plot] = made
			dome = made
			made.copy.Parent = folder
			local near = eye ~= nil and (eye - made.root.Position).Magnitude < DOME.AnimDistance
			if animated and near and moving == nil and bare[plot] == owner then
				appear(made)
			end
		end
		local shown = dome :: Dome
		for _, emitter in shown.emitters do
			if emitter.Enabled == calm then
				emitter.Enabled = not calm
			end
		end
		showInside(shown, eye)
	end
	bare = unshielded
	for plot in domes do
		if not seen[plot] then
			remove(plot, false)
		end
	end
end

function BaseShieldDomeController.Start()
	local made = Instance.new("Folder")
	made.Name = "BaseShieldDomes"
	made.Parent = Workspace
	folder = made
	while true do
		review()
		task.wait(DOME.Interval)
	end
end

return BaseShieldDomeController
