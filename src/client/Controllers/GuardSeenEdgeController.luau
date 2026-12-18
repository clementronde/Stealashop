--!strict
-- GuardSeenEdgeController (client, Cantin 07/12 : « pour le signal au bord de mon écran, prépare une version activable
-- pour l'essai. Il doit suivre ce que le serveur voit de mon personnage, même si un autre joueur est aussi dans le
-- magasin. Je veux essayer d'abord avec le vigile et sa lampe seuls, puis activer le signal pour juger s'il apporte
-- vraiment quelque chose »). Interrupteur Features.SeenEdgeSignal (PROD) / SeenEdgeSignalDev (DEV et TEST), ÉTEINT
-- PARTOUT par défaut, lu à chaque pas (Shared/LiveFeatures, Config/LiveFeatures.Hot) : Cantin l'allume pendant l'essai
-- par « /feature SeenEdgeSignalDev on » (et « off »). Demande Features.GuardStateReadable (les états par joueur).
--
-- Un liseré au bord de l'écran, montré seulement tant que le serveur voit CE joueur : l'état « Seen » posé pour lui
-- (attribut GuardSign_<UserId> de Guard/Readable, Shared/WitnessGauge.SignAttributes) sur un vigile de ronde au moins.
-- Un autre joueur vu dans le même magasin ne l'allume pas. Il s'éteint dès que le serveur ne le voit plus (FadeOut s).
-- Pendant le « ! » (état Chase) : éteint, sauf Guards.Readable.Edge.InChase (il n'y a plus de contrôle de vue en poursuite).
-- Version grise du code, à habiller par Clément : un ScreenGui « SeenEdge_Code » créé dans le PlayerGui (aucun script
-- dedans, aucun écran de Clément touché), quatre cadres dégradés sur les quatre bords ; valeurs : Guards.Readable.Edge.
-- Rien n'est décidé ici ni envoyé au serveur. Interrupteur coupé : rien n'est créé ; coupé en route : le ScreenGui est détruit.
--
-- API (client, bancs et barre de commande) :
--   GuardSeenEdgeController._State() -> (ScreenGui?, number, boolean)   l'écran du code, son opacité (0 à 1), vu ou non

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Guards = require(Shared:WaitForChild("Config"):WaitForChild("Guards")) :: any
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures")) :: any
local WitnessGauge = require(Shared:WaitForChild("WitnessGauge")) :: any
local PerfLite = require(Shared:WaitForChild("PerfLite")) -- Cantin 18/12 (MobilePerfLite)

local SWITCH = "SeenEdgeSignal"
local READABLE_SWITCH = "GuardStateReadable"
local GUI_NAME = "SeenEdge_Code"
local DISPLAY_ORDER = -5 -- sous le HUD et les fenêtres : un liseré de fond

local GuardSeenEdgeController = {}

local player = Players.LocalPlayer
local gui: ScreenGui? = nil
local gradients: { UIGradient } = {}
local frames: { Frame } = {}
local alpha = 0 -- opacité en cours (0 : éteint, 1 : allumé)
local shownAlpha = -1
local shownThickness = -1
local seenNow = false

local function cfg(): any
	local readable = (Guards :: any).Readable
	return if readable ~= nil then readable.Edge else nil
end

local function destroy()
	local current = gui
	if current then
		gui = nil
		current:Destroy()
	end
	table.clear(gradients)
	table.clear(frames)
	alpha = 0
	shownAlpha = -1
	shownThickness = -1
end

-- Un bord : cadre uni de la teinte du liseré, dégradé de transparence du bord de l'écran vers l'intérieur.
local function edge(parent: Instance, name: string, anchor: Vector2, position: UDim2, rotation: number, color: Color3)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.AnchorPoint = anchor
	frame.Position = position
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	frame.Active = false
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = rotation
	gradient.Transparency = NumberSequence.new(1, 1)
	gradient.Parent = frame
	frame.Parent = parent
	table.insert(frames, frame)
	table.insert(gradients, gradient)
end

local function create(): ScreenGui?
	local c = cfg()
	local playerGui = if player then player:FindFirstChildOfClass("PlayerGui") else nil
	if c == nil or playerGui == nil then
		return nil
	end
	local made = Instance.new("ScreenGui")
	made.Name = GUI_NAME
	made.IgnoreGuiInset = true
	made.ResetOnSpawn = false
	made.DisplayOrder = DISPLAY_ORDER
	made.Enabled = false
	-- Rotation du dégradé : 0 de gauche à droite, 90 de haut en bas, 180 de droite à gauche, 270 de bas en haut.
	edge(made, "Top", Vector2.new(0, 0), UDim2.fromScale(0, 0), 90, c.Color)
	edge(made, "Bottom", Vector2.new(0, 1), UDim2.fromScale(0, 1), 270, c.Color)
	edge(made, "Left", Vector2.new(0, 0), UDim2.fromScale(0, 0), 0, c.Color)
	edge(made, "Right", Vector2.new(1, 0), UDim2.fromScale(1, 0), 180, c.Color)
	made.Parent = playerGui
	gui = made
	return made
end

-- Le serveur voit-il CE joueur ? L'état posé pour lui sur un vigile de ronde (tag de Guard/DayAlert).
local cachedSign: string? = nil
local function liteSign(): string
	local name = cachedSign
	if name == nil then
		name = WitnessGauge.SignAttributes(player.UserId)
		cachedSign = name
	end
	return name :: string
end

local guardSet: { [Instance]: boolean }? = nil
local function liteGuards(): { [Instance]: boolean }
	local set = guardSet
	if set == nil then
		local fresh: { [Instance]: boolean } = {}
		for _, model in CollectionService:GetTagged(WitnessGauge.GuardTag) do
			fresh[model] = true
		end
		CollectionService:GetInstanceAddedSignal(WitnessGauge.GuardTag):Connect(function(model: Instance)
			fresh[model] = true
		end)
		CollectionService:GetInstanceRemovedSignal(WitnessGauge.GuardTag):Connect(function(model: Instance)
			fresh[model] = nil
		end)
		guardSet = fresh
		set = fresh
	end
	return set :: { [Instance]: boolean }
end

local function seen(): boolean
	local c = cfg()
	if player == nil or c == nil then
		return false
	end
	-- MobilePerfLite (Cantin 18/12) : nom d'attribut et liste des vigiles tenus d'avance (mêmes instances que GetTagged,
	-- par les signaux du tag) au lieu d'une chaîne et d'une liste neuves à chaque image. Coupé : comme avant.
	if PerfLite.On() then
		local signName = liteSign()
		for model in liteGuards() do
			local sign = model:GetAttribute(signName)
			if sign == "Seen" or (sign == "Chase" and c.InChase == true) then
				return true
			end
		end
		return false
	end
	local signName = WitnessGauge.SignAttributes(player.UserId)
	for _, model in CollectionService:GetTagged(WitnessGauge.GuardTag) do
		local sign = model:GetAttribute(signName)
		if sign == "Seen" or (sign == "Chase" and c.InChase == true) then
			return true
		end
	end
	return false
end

local function step(dt: number)
	local c = cfg()
	if c == nil or LiveFeatures.On(SWITCH) ~= true or LiveFeatures.On(READABLE_SWITCH) ~= true then
		if gui ~= nil then
			destroy()
		end
		seenNow = false
		return
	end
	seenNow = seen()
	local existing = gui
	if existing == nil or existing.Parent == nil then
		if not seenNow then
			return -- rien à montrer : rien n'est créé avant la première fois
		end
		destroy()
		existing = create()
	end
	if existing == nil then
		return
	end
	local current: ScreenGui = existing
	local rate = if seenNow then 1 / math.max(c.FadeIn, 1e-3) else -1 / math.max(c.FadeOut, 1e-3)
	alpha = math.clamp(alpha + rate * math.max(dt, 0), 0, 1)
	-- Largeur des bords : une part du petit côté de l'écran.
	local size = current.AbsoluteSize
	local thickness = math.floor(math.min(size.X, size.Y) * c.Thickness + 0.5)
	if thickness ~= shownThickness then
		shownThickness = thickness
		for _, frame in frames do
			frame.Size = if frame.Name == "Top" or frame.Name == "Bottom" then UDim2.new(1, 0, 0, thickness) else UDim2.new(0, thickness, 1, 0)
		end
	end
	if alpha ~= shownAlpha then
		shownAlpha = alpha
		local sequence = NumberSequence.new(1 - alpha * (1 - math.clamp(c.Transparency, 0, 1)), 1)
		for _, gradient in gradients do
			gradient.Transparency = sequence
		end
		current.Enabled = alpha > 0
	end
end

function GuardSeenEdgeController.Start()
	RunService.RenderStepped:Connect(step)
end

function GuardSeenEdgeController._State(): (ScreenGui?, number, boolean)
	return gui, alpha, seenNow
end

return GuardSeenEdgeController
