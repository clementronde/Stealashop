--!strict
-- ShopLockGateController (client, L-606) : une grille de fer tombe devant la porte d'une boutique de joueur qu'on ne peut
-- pas voler en ce moment (Clément, 03/12 : « la vitre est juste pareil, juste il y a un texte »).
--
-- Quand (lu ici, rien n'est décidé ici, rien n'est envoyé au serveur) :
--   - verrou du propriétaire : attribut LockedUntil de la parcelle (Config/SkillTree.Lock.UntilAttribute, heure serveur
--     de fin, posé par SkillTreeService) dans le futur : la grille est vue par tous, propriétaire compris ;
--   - interdiction du joueur local sur cette boutique (attribut RobCooldown_<PlotIndex> du joueur local, heure serveur de
--     fin, posé par PvPService ; le « ROB AGAIN IN 42s » du panneau BB_ShopInfo) : la grille est vue par lui seul, même
--     porte cassée (il ne peut ni entrer ni voler).
--     Cantin 21/12 (Features.RobBanDistinct / …Dev, relu à chaque tour) : plus de grille pour cette interdiction, qui
--     passait pour un verrou « vu par un seul joueur » ; la grille = le vrai verrou, le même pour tous (panneau : PvPController).
--   Le serveur ne pose rien de plus : ces deux attributs suffisent (réponse à la question de L-606).
-- Interrupteur : Features.ShopLockGate (partout) ou ShopLockGateDev (jeu DEV, Config/ProductIds.IsDev), relu à chaque tour
-- (rallumable sans republier). Éteint : aucune grille (les grilles posées remontent), exactement comme avant.
--
-- Quoi : une copie locale (jamais répliquée) de WIN_Plot_LockGate de Clément (ReplicatedStorage/Assets, n'importe quel
-- sous-dossier ; Contract/Models.PlotLockGate, facultatif), vidée de ses scripts, sans collision, mise à la largeur de la
-- porte (pivot en bas au centre, face avant −Z vers la rue) ; sinon une grille V0 en barres de métal construite ici.
-- Rangée dans Workspace/LocalShopGates sous le nom « <parcelle>_LockGate ». Elle descend d'une hauteur de porte en
-- FALL_TIME s en apparaissant, puis remonte en s'effaçant en RISE_TIME s à la fin. Visuel seulement : aucune collision,
-- la règle reste au serveur (coups ignorés pendant le verrou, voleur interdit sorti).
-- La porte : PlotDoor/Window (Model aux vantaux Leaf_L et Leaf_R, qui coulissent chez le propriétaire, PlotDoorController) ;
-- la largeur est la somme des deux vantaux et le centre leur milieu, donc juste même porte ouverte ; sans vantaux, la
-- boîte de la vitre. Le côté rue : à l'opposé du volume Bounds de la parcelle.
--
-- API (client), pour les tests dans Studio :
--   ShopLockGateController.GetGates() -> { [string]: { Shut: boolean, Source: string } }
--       grilles posées, par nom de parcelle : Shut (descendue ou qui descend), Source ("WIN_Plot_LockGate" ou "V0").

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Features = require(Config:WaitForChild("Features"))
local ProductIds = require(Config:WaitForChild("ProductIds"))
local SkillTree = require(Config:WaitForChild("SkillTree"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
-- F-048 : repli signalé en DEV (Shared/FallbackSignal) ; module absent (faux arbres des bancs) : rien.
local FallbackSignal: any = (function(): any
	local module = Shared:FindFirstChild("FallbackSignal")
	return if module then (require :: any)(module) else { On = function() return false end, Report = function() end, Withdraw = function() end }
end)()

local PLOT_TAG = "PlayerPlot" -- contrat 2.1
local DOOR_NAME = "PlotDoor"
local WINDOW_NAME = "Window"
local LEAF_NAMES = { "Leaf_L", "Leaf_R" }
local BOUNDS_NAME = "Bounds"
local PLOT_INDEX_ATTRIBUTE = "PlotIndex"
local ROB_COOLDOWN_FORMAT = "RobCooldown_%d" -- sur le joueur local, posé par PvPService
local ASSETS_NAME = "Assets"
local GATE_ASSET = "WIN_Plot_LockGate" -- Contract/Models.PlotLockGate
local FOLDER_NAME = "LocalShopGates"
local GATE_SUFFIX = "_LockGate"

-- V0 proposés, absents du doc (à juger par Clément) : tour de contrôle, temps de la descente et de la remontée, écart
-- devant la vitre côté rue, grille de repli (barres, traverses, couleur).
local REFRESH = 0.2
local FALL_TIME = 0.35
local RISE_TIME = 0.6
local FRONT_GAP = 0.15
local BAR_SPACING = 0.9
local BAR_THICKNESS = 0.25
local RAIL_HEIGHT = 0.35
local GATE_COLOR = Color3.fromRGB(62, 64, 70)
local GATE_MATERIAL = Enum.Material.DiamondPlate

type Gate = {
	plot: Model,
	model: Model,
	parts: { BasePart },
	closed: CFrame, -- pivot descendu
	lift: number, -- hauteur de la course
	alpha: number, -- 0 en haut et invisible, 1 descendue
	shut: boolean, -- cible : descendue
	source: string,
}

local localPlayer = Players.LocalPlayer

local ShopLockGateController = {}

local gates: { [Model]: Gate } = {}
local folder: Folder? = nil
local motion: RBXScriptConnection? = nil

local function enabled(): boolean
	return Features.ShopLockGate == true or (Features.ShopLockGateDev == true and ProductIds.IsDev == true)
end

local function numberAttribute(instance: Instance, name: string): number?
	local value = instance:GetAttribute(name)
	return if type(value) == "number" then value else nil
end

-- Vrai si la grille doit être descendue sur cette boutique, pour le joueur local.
local function shutFor(plot: Model, now: number): boolean
	local lockedUntil = numberAttribute(plot, SkillTree.Lock.UntilAttribute)
	if lockedUntil and lockedUntil > now then
		return true
	end
	if Features.RobBanDistinct == true or (Features.RobBanDistinctDev == true and ProductIds.IsDev == true) then
		return false
	end
	local index = numberAttribute(plot, PLOT_INDEX_ATTRIBUTE)
	local endsAt = if index then numberAttribute(localPlayer, string.format(ROB_COOLDOWN_FORMAT, index)) else nil
	return endsAt ~= nil and endsAt > now
end

local function getFolder(): Folder
	local current = folder
	if current and current.Parent then
		return current
	end
	local created = Instance.new("Folder")
	created.Name = FOLDER_NAME
	created.Parent = Workspace
	folder = created
	return created
end

local function boxOf(instance: Instance): (CFrame?, Vector3?)
	if instance:IsA("BasePart") then
		return instance.CFrame, instance.Size
	elseif instance:IsA("Model") then
		if instance:FindFirstChildWhichIsA("BasePart", true) == nil then
			return nil, nil -- streaming : pas encore de pièce
		end
		return instance:GetBoundingBox()
	end
	return nil, nil
end

-- Étendue d'une boîte (cf, size) le long de l'axe `axis` (unitaire).
local function extentAlong(cf: CFrame, size: Vector3, axis: Vector3): number
	return math.abs(cf.RightVector:Dot(axis)) * size.X + math.abs(cf.UpVector:Dot(axis)) * size.Y + math.abs(cf.LookVector:Dot(axis)) * size.Z
end

local function doorOf(plot: Model): Instance?
	local door = plot:FindFirstChild(DOOR_NAME, true)
	local window = if door then door:FindFirstChild(WINDOW_NAME, true) else nil
	return window or plot:FindFirstChild(WINDOW_NAME, true)
end

-- Pivot de la grille descendue (en bas au centre de la porte, LookVector vers la rue), largeur et hauteur de la porte.
local function doorFrame(plot: Model): (CFrame?, number, number)
	local window = doorOf(plot)
	if window == nil then
		return nil, 0, 0
	end
	local cf, size = boxOf(window)
	if cf == nil or size == nil then
		return nil, 0, 0
	end
	-- Axe mince = la normale de la vitre ; l'autre axe horizontal = le long de la façade.
	local normal: Vector3, along: Vector3, width: number
	if size.X < size.Z then
		normal, along, width = cf.RightVector, cf.LookVector, size.Z
	else
		normal, along, width = cf.LookVector, cf.RightVector, size.X
	end
	normal = Vector3.new(normal.X, 0, normal.Z)
	along = Vector3.new(along.X, 0, along.Z)
	if normal.Magnitude < 1e-3 or along.Magnitude < 1e-3 then
		return nil, 0, 0
	end
	normal, along = normal.Unit, along.Unit
	local center = cf.Position
	local height = extentAlong(cf, size, Vector3.yAxis)
	local depth = extentAlong(cf, size, normal)
	-- Vantaux : leur largeur cumulée et leur milieu (justes même quand ils ont coulissé chez le propriétaire).
	local leafCenters: { Vector3 } = {}
	local leafWidth = 0
	for _, name in LEAF_NAMES do
		local leaf = window:FindFirstChild(name, true)
		if leaf == nil then
			continue
		end
		local lcf, lsize = boxOf(leaf)
		if lcf and lsize then
			table.insert(leafCenters, lcf.Position)
			leafWidth += extentAlong(lcf, lsize, along)
		end
	end
	if #leafCenters == #LEAF_NAMES and leafWidth > 0 then
		local middle = (leafCenters[1] + leafCenters[2]) / 2
		center += along * (middle - center):Dot(along)
		width = leafWidth
	end
	-- Côté rue : à l'opposé du volume Bounds.
	local bounds = plot:FindFirstChild(BOUNDS_NAME, true)
	if bounds and bounds:IsA("BasePart") and (bounds.Position - center):Dot(normal) > 0 then
		normal = -normal
	end
	local bottom = center - Vector3.yAxis * (height / 2) + normal * (depth / 2 + FRONT_GAP)
	return CFrame.lookAt(bottom, bottom + normal), width, height
end

local function findAsset(): Model?
	local assets = ReplicatedStorage:FindFirstChild(ASSETS_NAME)
	local found = if assets then assets:FindFirstChild(GATE_ASSET, true) else nil
	if found and found:IsA("Model") then
		return found
	end
	return nil
end

local function bar(parent: Instance, name: string, size: Vector3, cframe: CFrame)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cframe
	part.Color = GATE_COLOR
	part.Material = GATE_MATERIAL
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
end

-- Grille de repli : barres verticales et trois traverses, pivot en bas au centre (`pivot`).
local function buildFallback(pivot: CFrame, width: number, height: number): Model
	local model = Instance.new("Model")
	local count = math.max(3, math.floor(width / BAR_SPACING) + 1)
	local inner = width - BAR_THICKNESS
	for i = 1, count do
		local x = -inner / 2 + inner * (i - 1) / (count - 1)
		bar(model, `Bar_{i}`, Vector3.new(BAR_THICKNESS, height, BAR_THICKNESS), pivot * CFrame.new(x, height / 2, 0))
	end
	for i, y in { RAIL_HEIGHT / 2, height / 2, height - RAIL_HEIGHT / 2 } do
		bar(model, `Rail_{i}`, Vector3.new(width, RAIL_HEIGHT, BAR_THICKNESS * 0.6), pivot * CFrame.new(0, y, -BAR_THICKNESS * 0.4))
	end
	model.WorldPivot = pivot
	return model
end

-- Copie de la grille de Clément à la largeur de la porte, ou nil (absente, ou non copiable).
local function copyAsset(pivot: CFrame, width: number): Model?
	local asset = findAsset()
	local copy = if asset then asset:Clone() else nil
	if copy == nil then
		return nil
	end
	for _, descendant in copy:GetDescendants() do
		if descendant:IsA("LuaSourceContainer") then
			descendant:Destroy()
		end
	end
	local _, size = copy:GetBoundingBox()
	if size.X > 1e-3 then
		local factor = math.clamp(width / size.X, 0.1, 10)
		pcall(function()
			copy:ScaleTo(copy:GetScale() * factor)
		end)
	end
	copy:PivotTo(pivot)
	return copy
end

local function setAlpha(gate: Gate, alpha: number)
	gate.alpha = alpha
	-- Descente accélérée (chute), apparition sur la première moitié.
	local drop = (1 - alpha) * (1 - alpha)
	gate.model:PivotTo(gate.closed + Vector3.yAxis * (gate.lift * drop))
	local fade = 1 - math.min(1, alpha * 2)
	for _, part in gate.parts do
		part.LocalTransparencyModifier = fade
	end
end

local function destroyGate(gate: Gate)
	if gates[gate.plot] == gate then
		gates[gate.plot] = nil
	end
	gate.model:Destroy()
end

local function stepMotion(dt: number)
	local moving = false
	for _, gate in table.clone(gates) do
		local target = if gate.shut then 1 else 0
		if gate.alpha == target then
			if target == 0 then
				destroyGate(gate)
			end
			continue
		end
		moving = true
		local speed = if gate.shut then 1 / FALL_TIME else 1 / RISE_TIME
		local alpha = if gate.shut then math.min(1, gate.alpha + dt * speed) else math.max(0, gate.alpha - dt * speed)
		setAlpha(gate, alpha)
	end
	if not moving and next(gates) == nil and motion then
		motion:Disconnect()
		motion = nil
	end
end

local function ensureMotion()
	if motion == nil then
		motion = RunService.Heartbeat:Connect(stepMotion)
	end
end

local function makeGate(plot: Model): Gate?
	local pivot, width, height = doorFrame(plot)
	if pivot == nil or width <= 0 or height <= 0 then
		return nil -- porte pas encore là (streaming) : au prochain tour
	end
	local source = GATE_ASSET
	local model = copyAsset(pivot, width)
	if model == nil then
		FallbackSignal.Report("LockGate", "modèle absent : grille grise du code", `ReplicatedStorage.Assets.{GATE_ASSET}`)
		source = "V0"
		model = buildFallback(pivot, width, height)
	end
	local built = model :: Model
	built.Name = plot.Name .. GATE_SUFFIX
	local parts: { BasePart } = {}
	for _, descendant in built:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
			descendant.CastShadow = false
			table.insert(parts, descendant)
		end
	end
	local _, size = built:GetBoundingBox()
	local gate: Gate = {
		plot = plot,
		model = built,
		parts = parts,
		closed = built:GetPivot(),
		lift = math.max(height, size.Y),
		alpha = 0,
		shut = true,
		source = source,
	}
	setAlpha(gate, 0)
	built.Parent = getFolder()
	gates[plot] = gate
	return gate
end

local function refresh()
	local on = enabled()
	local now = Workspace:GetServerTimeNow()
	local seen: { [Model]: boolean } = {}
	if on then
		for _, instance in CollectionService:GetTagged(PLOT_TAG) do
			if not instance:IsA("Model") or not Find.inMap(instance) then
				continue
			end
			local plot = instance :: Model
			seen[plot] = true
			local shut = shutFor(plot, now)
			local gate: Gate? = gates[plot]
			if shut and gate == nil then
				gate = makeGate(plot)
			end
			if gate then
				gate.shut = shut
			end
		end
	end
	for plot, gate in gates do
		if not seen[plot] then
			if plot.Parent == nil then
				destroyGate(gate) -- parcelle retirée : tout de suite
			else
				gate.shut = false
			end
		end
	end
	if next(gates) ~= nil then
		ensureMotion()
	end
end

function ShopLockGateController.GetGates(): { [string]: { Shut: boolean, Source: string } }
	local result: { [string]: { Shut: boolean, Source: string } } = {}
	for plot, gate in gates do
		result[plot.Name] = { Shut = gate.shut, Source = gate.source }
	end
	return result
end

function ShopLockGateController.Start()
	while true do
		local ok, err = pcall(function()
			refresh()
		end)
		if not ok then
			warn(`[ShopLockGateController] {err}`)
		end
		task.wait(REFRESH)
	end
end

return ShopLockGateController
