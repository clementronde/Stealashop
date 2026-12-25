--!strict
-- ItemLoopController (a429, lot100 ; liaison L-339, Clément 24/11) : petite animation en boucle des objets du catalogue
-- v3 (Config/Items, Features.ItemsV3 / ItemsV3Dev). Chaque modèle animé de Clément a un AnimationController avec son
-- Animator et un dossier Animations avec l'objet Animation « Boucle » (Contract/Animations.ItemLoop) ; elle ne bouge
-- que des os, donc elle se joue en même temps que l'idle et le flottement d'ItemIdleController (qui déplacent les
-- pièces). Aucun script dans le modèle : tout se joue ici, en local, chez chaque joueur ; rien n'est envoyé au serveur.
--
-- Objets suivis : les objets exposés (tag DisplayItem, DisplayService) et portés ou lâchés (tag CarriedItem,
-- CarryService et HeldItemService), copies des modèles ITM_ qui gardent leur AnimationController et leurs Animations.
-- Un objet sans Boucle (les objets v2, Z4_LunettesDeStar) n'est pas suivi, sans message. La boucle est chargée par son
-- nom (jamais un ID), jouée en boucle tant que l'objet est à moins de Config/ItemIdle.LoopMaxDistance de la caméra,
-- arrêtée au-delà (contrôle toutes les LoopCheckInterval s) ; LoopEnabled = false : aucune boucle.
--
-- Chantier de fidélité, lot I (F-030, Features.ItemLoopPhase / ItemLoopPhaseDev) : la boucle ne part plus à 0 chez toutes
-- les copies d'un même objet (elles bougeaient ensemble) ; à chaque reprise elle démarre à une phase (0 à 1 de sa durée)
-- tirée de la position de l'objet, donc stable pour un objet qui ne bouge pas et différente d'une copie à l'autre. Aucune
-- durée ni courbe neuve : seul le point de départ dans la boucle de Clément change. Coupé : départ à 0, comme avant.
--
-- Perf phase 2 (Cantin 18/12, Features.AnimTrackCache / AnimTrackCacheDev) : la boucle est chargée une seule fois par
-- Animator (Shared/Anim/TrackCache) puis rejouée à chaque retour près de la caméra ; arrêtée sans être détruite ; ses
-- pistes sont libérées quand l'objet n'est plus suivi (détruit, remplacé, tag retiré). Coupé : chargée à chaque retour et
-- détruite à chaque arrêt, comme avant.
--
-- L-1018 (Clément 23/12) : objets articulés (Motor6D : les animaux des zones 8 à 12), même Boucle, mais seulement les
-- ItemIdle.JointedMaxPlaying plus proches de la caméra, à moins de JointedMaxDistance ; les autres restent à leur pose de
-- repos. Un objet sans Motor6D n'est ni compté ni limité : comme avant.
--
-- API (client) :
--   ItemLoopController.GetStats() -> { Tracked: number, Playing: number }   pour les tests
--   ItemLoopController.PhaseOf(position: Vector3) -> number                  phase 0 <= p < 1 (pour les tests)

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ItemIdle = require(Shared:WaitForChild("Config"):WaitForChild("ItemIdle"))
local Settings = require(Shared:WaitForChild("Config"):WaitForChild("Settings"))
local Animations = require(Shared:WaitForChild("Contract"):WaitForChild("Animations"))
local Features = require(Shared:WaitForChild("Config"):WaitForChild("Features")) :: any
local TrackCache = require(Shared:WaitForChild("Anim"):WaitForChild("TrackCache"))

local TAGS = { "DisplayItem", "CarriedItem" } -- posés par DisplayService, CarryService et HeldItemService (mêmes noms)
local FOLDER: string = Animations.FolderName
local LOOP_NAME: string = Animations.ItemLoop.Name
local FADE = 0.2 -- s, fondu d'entrée et de sortie de la boucle

type Entry = {
	model: Model,
	animator: Animator,
	animation: Animation,
	track: AnimationTrack?,
	jointed: boolean, -- L-1018 : articulé (Motor6D)
}

local entries: { [Model]: Entry } = {}

-- Config/ProductIds chargé s'il est là ; sans lui, IsDev faux (PROD), comme BoxModel.
local isDev = (function(): boolean
	local module = Shared:WaitForChild("Config"):FindFirstChild("ProductIds")
	if module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" then
			return (result :: any).IsDev == true
		end
	end
	return false
end)()

local ItemLoopController = {}

-- F-030 : lu à chaque reprise (Shared/LiveFeatures peut le changer sans republier).
local function phaseOn(): boolean
	return Features.ItemLoopPhase == true or (Features.ItemLoopPhaseDev == true and isDev)
end

-- Phase de départ d'après la position, par demi-stud : un tirage fixe (sinus fractionnaire), sans hasard ni état.
function ItemLoopController.PhaseOf(position: Vector3): number
	local cell = math.floor(position.X * 2) * 12.9898 + math.floor(position.Y * 2) * 37.719 + math.floor(position.Z * 2) * 78.233
	local value = math.sin(cell) * 43758.5453
	return value - math.floor(value)
end

-- L'Animator de l'AnimationController du modèle et son objet Animation « Boucle », ou nil.
local function find(model: Model): (Animator?, Animation?)
	local folder = model:FindFirstChild(FOLDER)
	local animation = if folder then folder:FindFirstChild(LOOP_NAME) else nil
	if animation == nil or not animation:IsA("Animation") or (animation :: Animation).AnimationId == "" then
		return nil, nil
	end
	local controller = model:FindFirstChildOfClass("AnimationController")
	local animator = if controller then controller:FindFirstChildOfClass("Animator") else nil
	if animator == nil then
		return nil, nil
	end
	return animator, animation :: Animation
end

local function stop(entry: Entry)
	local current = entry.track
	entry.track = nil
	if current ~= nil then
		local active: AnimationTrack = current
		pcall(function()
			active:Stop(FADE)
			if not TrackCache.Enabled() then
				active:Destroy()
			end
		end)
	end
end

local function play(entry: Entry)
	if entry.track ~= nil then
		return
	end
	local found = TrackCache.Load(entry.animator, entry.animation)
	if found == nil then
		return
	end
	local loaded: AnimationTrack = found
	loaded.Looped = true
	loaded:Play(FADE)
	entry.track = loaded
	if phaseOn() then
		local phase = ItemLoopController.PhaseOf(entry.model:GetPivot().Position)
		local function apply()
			if loaded.Length > 0 and rawequal(entry.track, loaded) then
				loaded.TimePosition = phase * loaded.Length
			end
		end
		if loaded.Length > 0 then
			apply()
		else
			-- Durée connue seulement une fois l'animation chargée : un seul départ décalé, puis le signal se déconnecte.
			local connection: RBXScriptConnection? = nil
			connection = loaded:GetPropertyChangedSignal("Length"):Connect(function()
				apply()
				if connection ~= nil then
					connection:Disconnect()
				end
			end)
		end
	end
end

local function untrack(model: Instance)
	local entry = entries[model :: Model]
	if entry then
		entries[model :: Model] = nil
		stop(entry)
		TrackCache.Release(entry.animator)
	end
end

local function track(inst: Instance)
	if not inst:IsA("Model") or entries[inst :: Model] ~= nil then
		return
	end
	local model = inst :: Model
	local animator, animation = find(model)
	if animator == nil or animation == nil then
		return
	end
	entries[model] = { model = model, animator = animator, animation = animation, track = nil, jointed = model:FindFirstChildWhichIsA("Motor6D", true) ~= nil }
end

-- L-1018 : objets articulés qui jouent leur boucle, les plus proches de `eye`.
local function nearestJointed(eye: Vector3?): { [Model]: boolean }
	type Near = { model: Model, distance: number }
	local found: { Near } = {}
	for model, entry in entries do
		if entry.jointed and eye ~= nil and model:IsDescendantOf(Workspace) then
			local distance = (model:GetPivot().Position - eye).Magnitude
			if distance <= ItemIdle.JointedMaxDistance then
				table.insert(found, { model = model, distance = distance })
			end
		end
	end
	table.sort(found, function(a: Near, b: Near): boolean
		return a.distance < b.distance
	end)
	local chosen: { [Model]: boolean } = {}
	for index, near in found do
		if index > ItemIdle.JointedMaxPlaying then
			break
		end
		chosen[near.model] = true
	end
	return chosen
end

-- Distance caméra ↔ objet : boucle jouée de près, arrêtée de loin ou quand l'objet a quitté la place.
local function refresh()
	local camera = Workspace.CurrentCamera
	-- ULTRA PERFORMANCE (Cantin 25/12) : aucune boucle, comme sans caméra.
	local eye = if camera and not Settings.UltraPerf(Players.LocalPlayer) then camera.CFrame.Position else nil
	local range: number = ItemIdle.LoopMaxDistance
	local chosen = nearestJointed(eye)
	for model, entry in entries do
		if not model:IsDescendantOf(Workspace) then
			if model.Parent == nil then
				untrack(model)
			else
				stop(entry)
			end
			continue
		end
		local near = if entry.jointed then chosen[model] == true else eye ~= nil and (model:GetPivot().Position - eye).Magnitude <= range
		if near then
			play(entry)
		else
			stop(entry)
		end
	end
end

function ItemLoopController.GetStats(): { Tracked: number, Playing: number }
	local tracked, playing = 0, 0
	for _, entry in entries do
		tracked += 1
		if entry.track ~= nil then
			playing += 1
		end
	end
	return { Tracked = tracked, Playing = playing }
end

function ItemLoopController.Start()
	if ItemIdle.LoopEnabled ~= true then
		return
	end
	for _, tag in TAGS do
		CollectionService:GetInstanceAddedSignal(tag):Connect(track)
		CollectionService:GetInstanceRemovedSignal(tag):Connect(untrack)
		for _, inst in CollectionService:GetTagged(tag) do
			track(inst)
		end
	end
	local interval: number = ItemIdle.LoopCheckInterval
	task.spawn(function()
		while true do
			refresh()
			task.wait(interval)
		end
	end)
end

return ItemLoopController
