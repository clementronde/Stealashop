--!strict
-- DecorLoopController (client ; 23/12, docs/claude/notes/2026-12-23_valide_matin/petit_dragon.md) : joue les décors animés de
-- Clément (petit dragon de la zone 11 ENV_Z11_OeufDragon ; samouraï de la zone 7 quand il sera posé sous la même forme).
-- Un décor animé = un Model ENV_* avec un AnimationController (Animator dedans) et Animations/Boucle ; ZoneMapService (serveur)
-- lui pose le tag DecorLoop. Aucun script dans le modèle, rien n'est envoyé au serveur.
--
-- À RANGE studs ou moins de la caméra : la boucle tourne. Au-delà : arrêtée, effets et lumière éteints. Un contrôle
-- toutes les CHECK s (une distance par décor), rien par image.
--
-- Marqueur « Souffle » de la boucle (réglages de Clément, en attributs) :
--   ParticleEmitter avec EmitCount ou Duree : attendre Delai (0 sans lui), puis Emit(EmitCount), sinon Enabled pendant Duree s ;
--   PointLight, SpotLight ou SurfaceLight avec Eclat : allumée à Eclat, redescend à 0 en Duree s, puis éteinte.
-- Un effet sans ces attributs n'est jamais touché.
--
-- Interrupteur : Features.DecorLoops / DecorLoopsDev, relu à chaque contrôle. Coupé : décors immobiles.
-- API : DecorLoopController.GetStats() -> { Tracked: number, Playing: number }   (bancs)

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures")) :: any
local TrackCache = require(Shared:WaitForChild("Anim"):WaitForChild("TrackCache"))

local TAG = "DecorLoop" -- ZoneMapService
local RANGE = 250 -- studs (note de Clément : jamais plus loin)
local CHECK = 0.25 -- s
local FADE = 0.2 -- s, comme ItemLoopController
local MARKER = "Souffle"

type Entry = {
	model: Model,
	track: AnimationTrack?,
	link: RBXScriptConnection?,
	breath: number, -- change à chaque souffle et à chaque arrêt : les attentes d'avant ne font plus rien
}

local entries: { [Model]: Entry } = {}

local DecorLoopController = {}

local function number(instance: Instance, name: string): number?
	local value = instance:GetAttribute(name)
	return if type(value) == "number" and value >= 0 then value else nil
end

-- Les effets du souffle : émetteurs et lumières qui portent les attributs de Clément.
local function eachEffect(model: Model, onEmitter: (ParticleEmitter) -> (), onLight: (any) -> ())
	for _, instance in model:GetDescendants() do
		if instance:IsA("ParticleEmitter") then
			if number(instance, "EmitCount") or number(instance, "Duree") then
				onEmitter(instance)
			end
		elseif instance:IsA("Light") and number(instance, "Eclat") then
			onLight(instance)
		end
	end
end

local function quiet(entry: Entry)
	entry.breath += 1
	eachEffect(entry.model, function(emitter)
		emitter.Enabled = false
	end, function(light)
		light.Enabled = false
		light.Brightness = 0
	end)
end

local function breathe(entry: Entry)
	entry.breath += 1
	local breath = entry.breath
	local function later(seconds: number, action: () -> ())
		task.delay(seconds, function()
			if entry.breath == breath then
				action()
			end
		end)
	end
	eachEffect(entry.model, function(emitter)
		later(number(emitter, "Delai") or 0, function()
			local count = number(emitter, "EmitCount")
			if count then
				emitter:Emit(count)
				return
			end
			emitter.Enabled = true
			later(number(emitter, "Duree") or 0, function()
				emitter.Enabled = false
			end)
		end)
	end, function(light)
		local time = number(light, "Duree") or 0
		light.Brightness = number(light, "Eclat") or 0
		light.Enabled = true
		TweenService:Create(light, TweenInfo.new(time, Enum.EasingStyle.Linear), { Brightness = 0 }):Play()
		later(time, function()
			light.Enabled = false
		end)
	end)
end

local function stop(entry: Entry)
	local track = entry.track
	if track == nil then
		return
	end
	entry.track = nil
	if entry.link then
		entry.link:Disconnect()
		entry.link = nil
	end
	pcall(function()
		track:Stop(FADE)
		if not TrackCache.Enabled() then
			track:Destroy()
		end
	end)
	quiet(entry)
end

local function play(entry: Entry)
	if entry.track ~= nil then
		return
	end
	-- Cherchés à chaque reprise : le modèle peut sortir du streaming et revenir.
	local folder = entry.model:FindFirstChild("Animations")
	local animation = if folder then folder:FindFirstChild("Boucle") else nil
	local controller = entry.model:FindFirstChildOfClass("AnimationController")
	local animator = if controller then controller:FindFirstChildOfClass("Animator") else nil
	if animator == nil or animation == nil or not animation:IsA("Animation") or animation.AnimationId == "" then
		return
	end
	local track = TrackCache.Load(animator, animation)
	if track == nil then
		return
	end
	track.Looped = true
	entry.track = track
	entry.link = track:GetMarkerReachedSignal(MARKER):Connect(function()
		breathe(entry)
	end)
	track:Play(FADE)
end

local function refresh()
	local camera = Workspace.CurrentCamera
	local on = camera ~= nil and LiveFeatures.On("DecorLoops")
	for model, entry in entries do
		if on and (model:GetPivot().Position - (camera :: Camera).CFrame.Position).Magnitude <= RANGE then
			play(entry)
		else
			stop(entry)
		end
	end
end

function DecorLoopController.GetStats(): { Tracked: number, Playing: number }
	local tracked, playing = 0, 0
	for _, entry in entries do
		tracked += 1
		if entry.track ~= nil then
			playing += 1
		end
	end
	return { Tracked = tracked, Playing = playing }
end

function DecorLoopController.Start()
	local function add(instance: Instance)
		if instance:IsA("Model") and entries[instance] == nil then
			entries[instance] = { model = instance, track = nil, link = nil, breath = 0 }
		end
	end
	CollectionService:GetInstanceAddedSignal(TAG):Connect(add)
	CollectionService:GetInstanceRemovedSignal(TAG):Connect(function(instance: Instance)
		local entry = entries[instance :: Model]
		if entry then
			entries[instance :: Model] = nil
			stop(entry)
		end
	end)
	for _, instance in CollectionService:GetTagged(TAG) do
		add(instance)
	end
	while true do
		refresh()
		task.wait(CHECK)
	end
end

return DecorLoopController
