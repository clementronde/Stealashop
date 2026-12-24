--!strict
-- TreadmillRhythmController (client ; Cantin, 08/12 : « sur le tapis de course, je veux que les multiplicateurs se voient
-- dans la fréquence des gains et dans les foulées du personnage ») : rythme du tapis. Interrupteur
-- Features.TreadmillRhythm / TreadmillRhythmDev, lu à chaque image (Shared/LiveFeatures.On) ; coupé : rien ne change
-- (GainController garde l'affichage d'avant, foulées à 1, aucun « ×N »). Réglages : Config/TreadmillFX.Rhythm ; logique
-- pure : Shared/TreadmillRhythm (banc tapisrythme).
--
-- Rôle (joueur local seulement) :
--   - gains : GainController lui confie chaque hausse de Speed du tapis (Deliver, en Speed finale) ; l'horloge la
--     découpe en apparitions entières réparties sur la seconde qui suit (un crédit du serveur par seconde) :
--     BasePerSecond par seconde, × N pour un crédit d'une bulle ×N (N fois plus d'apparitions, même valeur chacune),
--     plafonnées (PC, téléphone) puis regroupées, même total. Chaque apparition : GainController.RhythmPop (copie de
--     BB_Gain, pop, montée, fondu, son limité), en colonnes au-delà de LaneRate par seconde. Aucun remote ;
--     L-1005 (Features.ZoneGoalV9) : barre de zone version 2 à l'écran : chaque apparition part vers elle, groupée avec ses
--     voisines (TreadmillGoalController.Credit, TakeGain) ; l'horloge, les foulées et le tic ne changent pas ;
--   - multiplicateur : attribut TreadmillMultiplier du Player, publié par TrainingService (Cantin, 09/12 : seule une
--     bulle accélère ; le pass grossit les apparitions, pas la cadence) : N dès la prise d'une bulle, puis celui de
--     chaque crédit, écrit juste avant lui ; lu à l'arrivée de chaque crédit (Deliver) ;
--   - foulées : vitesse de lecture de TreadmillRun (AnimationController.AdjustPlayer, AdjustSpeed seulement) =
--     TreadmillRhythm.Stride du multiplicateur en vigueur ; rendue à 1 à la descente ou interrupteur coupé ;
--   - bulle en cours (vidéo du 09/12) : Highlight passager de la couleur Speed sur le perso, monté en Flash.Rise s, tenu
--     tant que l'attribut vaut plus de 1 (de la prise au premier crédit sans bulle), puis fondu Flash.Fade s et détruit ;
--   - « ×N » à droite du nombre Speed du HUD pendant ce même temps, sur le tapis, net (élément facultatif de Clément
--     UI_HUD.SpeedMultiplier, sinon un petit TextLabel du code posé dans le nombre Speed, détruit à la fin).
--
-- API (client) :
--   TreadmillRhythmController.Deliver(amount) -> boolean   GainController : un crédit à faire défiler ; false coupé
--   TreadmillRhythmController.GetState() -> table          pour la barre de commande de Studio et les bancs

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Format = require(Shared:WaitForChild("Format"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))

local TreadmillRhythmController = {}

local FEATURE = "TreadmillRhythm"
local MULTIPLIER_ATTRIBUTE = "TreadmillMultiplier" -- TrainingService
local MACHINE_ATTRIBUTE = "TrainingMachine" -- TrainingService
local RUN_ANIMATION = "TreadmillRun" -- Contract/Animations
local HUD_SCREEN = "UI_HUD"
local SPEED_LABEL = "Speed" -- nombre Speed du HUD (contrat UI)

local IS_STUDIO = RunService:IsStudio()
local localPlayer = Players.LocalPlayer

local function optionalModule(parent: Instance?, name: string): any
	local module = if parent then parent:FindFirstChild(name) else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module)
	return if ok and type(result) == "table" then result else nil
end

local fx: any = optionalModule(Shared:FindFirstChild("Config"), "TreadmillFX")
local SPEC: any = if fx and type(fx.Rhythm) == "table" then fx.Rhythm else nil
local Logic: any = optionalModule(Shared, "TreadmillRhythm")
local LiveFeatures: any = optionalModule(Shared, "LiveFeatures")
local BubbleSounds: any = optionalModule(Shared, "BubbleSounds")
local BubbleConfig: any = optionalModule(Shared:FindFirstChild("Config"), "Bubbles")
local MarkerSounds: any = optionalModule(Shared:FindFirstChild("Anim"), "MarkerSounds")

local gain: any = nil -- GainController
local anim: any = nil -- AnimationController
local zoneGoal: any = nil -- TreadmillGoalController (L-1005)
local clock: any = if SPEC and Logic then Logic.new(SPEC, false) else nil
local wasOn = false
local lastMultiplier: number? = nil -- dernier attribut vu (nil : pas encore lu)
local appliedMultiplier = 1 -- multiplicateur en vigueur dans l'horloge (pour la sortie de Studio)
local strideSet = false -- une vitesse de lecture ≠ 1 a été posée sur TreadmillRun
local flash: Highlight? = nil
local made: TextLabel? = nil -- « ×N » fait par le code (sans élément de Clément)
local madeConnections: { RBXScriptConnection } = {}
local labelText: string? = nil -- texte du « ×N » montré (nil : caché)
local shownOn: Instance? = nil -- TextLabel qui le montre (élément de Clément ou celui du code)

local function sibling(name: string): any
	local module = script.Parent:FindFirstChild(name)
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module)
	return if ok then result else nil
end

local function isOn(): boolean
	local live = LiveFeatures
	if clock == nil or live == nil then
		return false
	end
	local ok, on = pcall(live.On, FEATURE)
	return ok and on == true
end

local function isPhone(): boolean
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local function onTreadmill(): boolean
	return localPlayer:GetAttribute(MACHINE_ATTRIBUTE) == "Treadmill"
end

local function readMultiplier(): number
	local value = localPlayer:GetAttribute(MULTIPLIER_ATTRIBUTE)
	if type(value) == "number" and value == value and value > 0 and value < math.huge then
		return value
	end
	return 1
end

-- L-703 (Features.BubbleSounds, Config/Bubbles.Sounds) : le tic des pops du rythme pendant la bulle. Un seul Sound (copie de
-- Treadmill_BoostTick dans SoundService, relancée à chaque tic), au plus TickMaxPerSecond tics par seconde (Shared/BubbleSounds
-- .newTicker : au-delà, un tic tous les N pops), hauteur ±TickJitter au hasard (jamais liée au ×N). Volume et vitesse de
-- l'objet de Clément : jamais réécrits. Sound absent ou interrupteur coupé : aucun tic.
local tickRandom = Random.new()
local ticker: any = nil
local tickSound: Sound? = nil
local tickBase = 1

local function tickOn(): boolean
	local live = LiveFeatures
	if live == nil or BubbleSounds == nil or BubbleConfig == nil or MarkerSounds == nil then
		return false
	end
	local ok, on = pcall(live.On, "BubbleSounds")
	return ok and on == true
end

-- Lot G (L-935 point 18) : Features.HudFixes1612 (ou ...Dev en DEV), lu à chaque gain.
local function hudFixesOn(): boolean
	local live = LiveFeatures
	if live == nil then
		return false
	end
	local ok, on = pcall(live.On, "HudFixes1612")
	return ok and on == true
end

local function playTick(now: number)
	if not tickOn() then
		return
	end
	local names = BubbleConfig.Sounds
	if ticker == nil then
		ticker = BubbleSounds.newTicker(names.TickMaxPerSecond)
	end
	if not ticker:Allow(now) then
		return
	end
	local sound = tickSound
	if sound == nil or sound.Parent == nil then
		local template = MarkerSounds.find(names.Tick)
		if template == nil then
			return
		end
		local copy = template:Clone()
		copy.Parent = game:GetService("SoundService")
		sound = copy
		tickSound = copy
		tickBase = template.PlaybackSpeed
	end
	local tick = sound :: Sound
	tick.PlaybackSpeed = tickBase * BubbleSounds.Jitter(tickRandom:NextNumber(), names.TickJitter)
	tick.TimePosition = 0
	tick:Play()
end

local function speedColor(): Color3
	local api = gain
	if api and type(api.SpeedColor) == "function" then
		local ok, color = pcall(api.SpeedColor)
		if ok and typeof(color) == "Color3" then
			return color
		end
	end
	return Color3.fromHex("4FD2FF") -- UiMotion.FloatGain.Colors.Speed
end

------------------------------------------------------------------------------
-- Activation : le perso vire à la couleur Speed, puis revient en fondu
------------------------------------------------------------------------------

-- Cantin (09/12, vidéo) : à la prise d'une bulle, le perso vire à la couleur en Flash.Rise s et la garde jusqu'à la fin du
-- bonus (flashOff), puis fond en Flash.Fade s.
local function flashOn()
	local character = localPlayer.Character
	local spec = SPEC.Flash
	local current = flash
	if current ~= nil and current.Parent == nil then
		flash = nil -- perso remplacé
	end
	if character == nil or flash ~= nil then
		return -- déjà allumé (bulle plus forte pendant le bonus) : il reste
	end
	local color = speedColor()
	local highlight = Instance.new("Highlight")
	highlight.Name = spec.Name
	highlight.FillColor = color
	highlight.OutlineColor = color
	highlight.FillTransparency = 1
	highlight.OutlineTransparency = 1
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	highlight.Adornee = character
	highlight.Parent = character
	flash = highlight
	TweenService:Create(highlight, TweenInfo.new(spec.Rise, Enum.EasingStyle.Linear), { FillTransparency = 0, OutlineTransparency = 0 })
		:Play()
end

local function flashOff()
	local highlight = flash
	if highlight == nil then
		return
	end
	flash = nil
	if highlight.Parent == nil then
		return
	end
	local fade = TweenService:Create(
		highlight,
		TweenInfo.new(SPEC.Flash.Fade, Enum.EasingStyle.Linear),
		{ FillTransparency = 1, OutlineTransparency = 1 }
	)
	fade.Completed:Connect(function()
		highlight:Destroy()
	end)
	fade:Play()
end

------------------------------------------------------------------------------
-- « ×N » à droite du nombre Speed du HUD
------------------------------------------------------------------------------

local function hudScreen(): Instance?
	local gui = localPlayer:FindFirstChildOfClass("PlayerGui")
	return if gui then gui:FindFirstChild(HUD_SCREEN) else nil
end

local function dropMade()
	for _, connection in madeConnections do
		connection:Disconnect()
	end
	madeConnections = {}
	local label = made
	made = nil
	if label then
		label:Destroy()
	end
end

-- Le « ×N » du code, posé dans le nombre Speed (enfant du TextLabel : la mise en page de sa ligne ne le déplace pas),
-- juste à droite de son texte ; rien de l'élément de Clément n'est changé.
local function makeLabel(speed: TextLabel): TextLabel
	local spec = SPEC.Label
	local label = Instance.new("TextLabel")
	label.Name = spec.Name
	label.BackgroundTransparency = 1
	label.AnchorPoint = Vector2.new(0, 0.5)
	label.AutomaticSize = Enum.AutomaticSize.X
	label.TextScaled = false
	label.TextWrapped = false
	label.FontFace = speed.FontFace
	label.TextColor3 = speedColor()
	label.TextStrokeColor3 = speed.TextStrokeColor3
	label.TextStrokeTransparency = speed.TextStrokeTransparency
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.ZIndex = speed.ZIndex
	for _, child in speed:GetChildren() do
		if child:IsA("UIStroke") then
			child:Clone().Parent = label -- même contour sombre que le nombre
		end
	end
	local function place()
		local height = speed.AbsoluteSize.Y * spec.Size
		label.Size = UDim2.new(0, 0, 0, math.max(1, height))
		label.TextSize = math.max(8, math.floor(height))
		local half = speed.TextBounds.X / 2
		local alignment = speed.TextXAlignment
		if alignment == Enum.TextXAlignment.Left then
			label.Position = UDim2.new(0, speed.TextBounds.X + spec.Gap, 0.5, 0)
		elseif alignment == Enum.TextXAlignment.Right then
			label.Position = UDim2.new(1, spec.Gap, 0.5, 0)
		else
			label.Position = UDim2.new(0.5, half + spec.Gap, 0.5, 0)
		end
	end
	place()
	table.insert(madeConnections, speed:GetPropertyChangedSignal("TextBounds"):Connect(place))
	table.insert(madeConnections, speed:GetPropertyChangedSignal("AbsoluteSize"):Connect(place))
	label.Parent = speed
	return label
end

-- Montre `text` (« ×2 ») à droite du compteur Speed, ou le cache (nil). Net : ni fondu ni pop (vidéo).
local function showLabel(text: string?)
	local where = shownOn
	if text == labelText and (text == nil or (where ~= nil and where.Parent ~= nil)) then
		return -- déjà montré (ou caché) ; sinon le HUD n'était pas prêt : on réessaie à l'image suivante
	end
	labelText = text
	shownOn = nil
	local screen = hudScreen()
	local element = if screen then Find.path(screen, SPEC.Label.Element) else nil
	if element and element:IsA("TextLabel") then
		dropMade()
		local own = element :: TextLabel
		own.Text = text or ""
		own.Visible = text ~= nil
		shownOn = own
		return
	end
	if text == nil then
		dropMade()
		return
	end
	local speed = if screen then Find.path(screen, SPEED_LABEL) else nil
	if speed == nil or not speed:IsA("TextLabel") then
		return
	end
	local label = made
	if label == nil or label.Parent ~= speed then
		dropMade()
		label = makeLabel(speed :: TextLabel)
		made = label
	end
	local shown = label :: TextLabel
	shown.Text = text
	shownOn = shown
end

------------------------------------------------------------------------------
-- Horloge
------------------------------------------------------------------------------

local function setStride(speed: number)
	local api = anim
	if api == nil or api.AdjustPlayer == nil then
		return
	end
	if (api.AdjustPlayer :: any)(RUN_ANIMATION, speed) then
		strideSet = speed ~= 1
	end
end

local function off()
	if strideSet then
		setStride(1)
		strideSet = false
	end
	flashOff()
	showLabel(nil)
end

local function step()
	local on = isOn()
	if not on then
		if wasOn then
			wasOn = false
			lastMultiplier = nil
			off()
		end
		return
	end
	wasOn = true
	local now = os.clock()
	local multiplier = readMultiplier()
	local previous = lastMultiplier
	if multiplier ~= previous then
		lastMultiplier = multiplier
		clock:SetMultiplier(multiplier, now)
		if IS_STUDIO and previous ~= nil then
			print(`[Rythme] ×{Format.short(multiplier)} annoncé par le serveur (avant ×{Format.short(previous)}) : pris au crédit suivant`)
		end
	end
	for _, emit in clock:Step(now) do
		local api = gain
		if api ~= nil and api.RhythmPop ~= nil then
			if zoneGoal == nil or not zoneGoal.TakeGain(emit.value) then
				(api.RhythmPop :: any)(`+{Format.short(emit.value)}`, emit.lane)
			end
			-- Lot G (L-935 point 18, Features.HudFixes1612) : le tic à chaque gain affiché, aussi sans bulle. Coupé : seulement avec une bulle.
			if multiplier > 1 or hudFixesOn() then
				playTick(now)
			end
		end
	end
	local state = clock:State()
	if state.Multiplier ~= appliedMultiplier then
		appliedMultiplier = state.Multiplier
		if IS_STUDIO then
			print(
				`[Rythme] crédit ×{Format.short(state.Multiplier)} : {string.format("%g", state.Rate)} gains par seconde, foulées ×{string.format("%.2f", state.Stride)}`
			)
		end
	end
	local treadmill = onTreadmill()
	if treadmill then
		setStride(state.Stride)
	elseif strideSet then
		setStride(1)
	end
	-- Bulle en cours (attribut du serveur : de la prise au premier crédit sans bulle) : « ×N » et éclair tenus, puis fondu.
	local boosted = treadmill and multiplier > 1
	if boosted then
		flashOn()
	else
		flashOff()
	end
	showLabel(if boosted then string.format(SPEC.Label.Text, string.format("%g", multiplier)) else nil)
end

function TreadmillRhythmController.Deliver(amount: number): boolean
	if not isOn() then
		return false
	end
	clock:SetPhone(isPhone())
	-- Multiplicateur lu avant le crédit : le serveur l'écrit juste avant chaque crédit, c'est celui de ce crédit.
	local multiplier = readMultiplier()
	if multiplier ~= lastMultiplier then
		step()
	end
	clock:Deliver(amount, os.clock())
	if zoneGoal ~= nil then
		zoneGoal.Credit(amount)
	end
	return true
end

function TreadmillRhythmController.GetState(): { [string]: any }
	local state: { [string]: any } = if clock then clock:State() else {}
	state.On = isOn()
	state.Attribute = localPlayer:GetAttribute(MULTIPLIER_ATTRIBUTE)
	state.Label = labelText
	state.Flash = flash ~= nil
	return state
end

function TreadmillRhythmController.Start()
	if clock == nil then
		return -- Config/TreadmillFX.Rhythm ou Shared/TreadmillRhythm absent : rien
	end
	gain = sibling("GainController")
	anim = sibling("AnimationController")
	local goal = sibling("TreadmillGoalController")
	zoneGoal = if type(goal) == "table" and goal.TakeGain ~= nil then goal else nil
	RunService.Heartbeat:Connect(function()
		local ok, err = pcall(step :: any) -- :: any : l'ancien solveur croit que pcall ne renvoie qu'une valeur
		if not ok and IS_STUDIO then
			warn(`[Rythme] {err}`)
		end
	end)
end

return TreadmillRhythmController
