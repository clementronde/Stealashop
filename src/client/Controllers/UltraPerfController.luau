--!strict
-- UltraPerfController (client ; Cantin 25/12 : « un mode genre ultra performance où vraiment on réduit à fond, à fond, à fond
-- pour vraiment les téléphones pourris […] pour vraiment qu'ils puissent quand même jouer ») : ce que le réglage ULTRA
-- PERFORMANCE coupe chez ce joueur, en plus de PERFORMANCE MODE et de VISUAL EFFECTS sur OFF (Config/Settings.Flag et
-- VfxReduced, lus par les autres contrôleurs). Valeurs et exceptions : Config/Settings.Ultra. Features.UltraPerf.
--
-- Rien du jeu ne change : ni portée, ni vitesse, ni collision, ni invite, ni texte, ni barre de PV ; vigiles, objets, témoins
-- (leur « ? » annonce la police) et flèches du tuto restent visibles.
--
-- Comment, du plus lourd au moins lourd, au plus PerFrame éléments et FrameBudget s par image :
--   ParticleEmitter              Lifetime = 0 : ni débit ni Emit (doc de Roblox) ; particules en vie effacées
--   Beam, Trail                  LocalTransparencyModifier = 1 : pas dessinés chez ce joueur
--   lumières                     Range = 0 (donc sans ombre)
--   Highlight, Fire, Smoke, Sparkles, Clouds, BloomEffect, SunRaysEffect    Enabled = false
--   jardin du hub, passants      pièces à LocalTransparencyModifier = 1
--   animations au loin           Workspace.ClientAnimatorThrottling
-- Ces propriétés sont prises exprès : les contrôleurs qui allument et éteignent les effets (nuit, auras, halos, trails, scènes)
-- écrivent Enabled, Rate ou Brightness, qui gardent donc leur valeur du moment. Enabled n'est pris que là où rien d'autre
-- n'existe : rallumé pendant le mode, l'élément est éteint de nouveau et rendu allumé ensuite.
--
-- Valeur d'avant : attribut WAS posé chez ce joueur sur l'effet (une copie faite pendant le mode l'emporte, et sera rendue juste
-- elle aussi) ; table `hidden` pour les pièces. Rendue à OFF, ou dès que l'élément quitte la place (streaming, réserve d'effets) ;
-- une valeur changée entre-temps par un autre code est laissée. Ce qui arrive pendant le mode passe par la même file.
-- Éteint : aucune écoute, aucune boucle, sauf la proposition (un relevé toutes les Offer.Every s, une fois par session).
--
-- API (client, bancs) : UltraPerfController.GetState() -> { On, Hidden, Waiting, Offered }

local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Settings = require(Shared:WaitForChild("Config"):WaitForChild("Settings"))
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))
local PerfLite = require(Shared:WaitForChild("PerfLite"))

local ULTRA = Settings.Ultra
local OFFER = ULTRA.Offer
local WAS = "UltraPerfWas" -- attribut local : valeur d'avant
local LOADING_SCREEN = "UI_Loading"
local NO_LIFE = NumberRange.new(0)

type Kind = { property: string, cut: any, light: boolean? } -- light : porte une information sous Ultra.KeepUnder
local LIFE: Kind = { property = "Lifetime", cut = NO_LIFE }
local RIBBON: Kind = { property = "LocalTransparencyModifier", cut = 1, light = true }
local LIGHT: Kind = { property = "Range", cut = 0, light = true }
local SWITCH: Kind = { property = "Enabled", cut = false }
local KINDS: { [string]: Kind } = {
	ParticleEmitter = LIFE,
	Beam = RIBBON,
	Trail = RIBBON,
	PointLight = LIGHT,
	SpotLight = LIGHT,
	SurfaceLight = LIGHT,
	Highlight = SWITCH,
	Fire = SWITCH,
	Smoke = SWITCH,
	Sparkles = SWITCH,
	Clouds = SWITCH,
	BloomEffect = SWITCH,
	SunRaysEffect = SWITCH,
}
-- Une recherche dans la map par image, la plus rentable d'abord.
local SCANS = { "ParticleEmitter", "Beam, Trail, Light", "Highlight, Fire, Smoke, Sparkles, Clouds, BloomEffect, SunRaysEffect" }

local localPlayer = Players.LocalPlayer

local UltraPerfController = {}

local on = false
local round = 0 -- change à chaque bascule : une recherche en route s'arrête
local queue: { Instance } = {}
local head = 1
local draining = false
local watched: { [Instance]: RBXScriptConnection? } = {} -- éléments tenus à Enabled = false
local hidden: { [Instance]: number } = {} -- pièce ou image cachée → son LocalTransparencyModifier d'avant
local groups: { [Instance]: RBXScriptConnection? } = {} -- décor ou passants suivis → arrivées de leurs pièces
local links: { RBXScriptConnection } = {}
local throttling: any = nil -- Workspace.ClientAnimatorThrottling d'avant
local warned = false
local offered = false

------------------------------------------------------------------------------
-- Un effet
------------------------------------------------------------------------------

local function kept(inst: Instance, kind: Kind): boolean
	if ULTRA.KeepOutlines[inst.Name] then
		return true
	elseif not kind.light then
		return false
	end
	local node = inst.Parent
	while node ~= nil and node ~= Workspace do
		if ULTRA.KeepUnder[node.Name] or CollectionService:HasTag(node, ULTRA.KeepTag) then
			return true
		end
		node = node.Parent
	end
	return false
end

local function cut(effect: any, kind: Kind)
	if kept(effect, kind) then
		return
	end
	if effect:GetAttribute(WAS) == nil then
		effect:SetAttribute(WAS, effect[kind.property])
	end
	effect[kind.property] = kind.cut
	if kind == LIFE then
		effect:Clear()
	elseif kind == SWITCH and watched[effect] == nil then
		watched[effect] = effect:GetPropertyChangedSignal("Enabled"):Connect(function()
			if effect.Enabled then
				effect:SetAttribute(WAS, true)
				effect.Enabled = false
			end
		end)
	end
end

local function giveBack(inst: Instance, kind: Kind)
	local link = watched[inst]
	if link then
		watched[inst] = nil
		link:Disconnect()
	end
	local was = inst:GetAttribute(WAS)
	if was == nil then
		return
	end
	inst:SetAttribute(WAS, nil)
	local value = (inst :: any)[kind.property]
	if (if kind == LIFE then value.Max == 0 else value == kind.cut) then
		(inst :: any)[kind.property] = was
	end
end

------------------------------------------------------------------------------
-- Décor caché : verdure du jardin, passants
------------------------------------------------------------------------------

local function isDecor(model: Instance): boolean
	for _, word in ULTRA.DecorKeep do
		if string.find(model.Name, word, 1, true) then
			return false
		end
	end
	return true
end

local function hide(inst: Instance, solidToo: boolean)
	if hidden[inst] ~= nil or not (inst:IsA("BasePart") or inst:IsA("Decal")) then
		return
	elseif inst:IsA("BasePart") and inst.CanCollide and not solidToo then
		return
	end
	hidden[inst] = (inst :: any).LocalTransparencyModifier;
	(inst :: any).LocalTransparencyModifier = 1
end

local function show(inst: Instance)
	local before = hidden[inst]
	if before == nil then
		return
	end
	hidden[inst] = nil
	if (inst :: any).LocalTransparencyModifier == 1 then
		(inst :: any).LocalTransparencyModifier = before
	end
end

-- Rend le nombre d'éléments lus (budget de l'image).
local function hideGroup(root: Instance): number
	if groups[root] ~= nil then
		return 1
	end
	local solidToo = root.Name == ULTRA.Passers
	groups[root] = root.DescendantAdded:Connect(function(inst: Instance)
		hide(inst, solidToo)
	end)
	local list = root:GetDescendants()
	for _, inst in list do
		hide(inst, solidToo)
	end
	return #list
end

------------------------------------------------------------------------------
-- File : au plus PerFrame éléments et FrameBudget s par image
------------------------------------------------------------------------------

local function handle(inst: Instance): number
	local kind = KINDS[inst.ClassName]
	if not on then
		if kind then
			giveBack(inst, kind)
		else
			show(inst)
		end
	elseif not (inst:IsDescendantOf(Workspace) or inst:IsDescendantOf(Lighting)) then
		return 1 -- repartie avant son tour
	elseif kind then
		cut(inst, kind)
	else
		return hideGroup(inst)
	end
	return 1
end

local function drain()
	while head <= #queue do
		local started = os.clock()
		local done = 0
		while head <= #queue and done < ULTRA.PerFrame and os.clock() - started < ULTRA.FrameBudget do
			local inst = queue[head]
			head += 1
			local ok, result = pcall(handle, inst)
			done += if ok then result else 1
			if not ok and not warned then
				warned = true
				warn(`[UltraPerf] {inst.ClassName} {inst.Name} : {result}`)
			end
		end
		if head <= #queue then
			RunService.Heartbeat:Wait()
		end
	end
	table.clear(queue)
	head = 1
	draining = false
end

local function push(inst: Instance)
	table.insert(queue, inst)
	if not draining then
		draining = true
		task.defer(drain)
	end
end

------------------------------------------------------------------------------
-- Allumer, éteindre
------------------------------------------------------------------------------

local function onAdded(inst: Instance)
	if KINDS[inst.ClassName] ~= nil or (inst.Name == ULTRA.Passers and inst.Parent == Workspace) then
		push(inst)
	end
end

-- Parti de la place : rendu tout de suite (streaming, réserve d'effets gardée hors de la place).
local function onRemoving(inst: Instance)
	local kind = KINDS[inst.ClassName]
	if kind then
		giveBack(inst, kind)
	elseif hidden[inst] ~= nil then
		show(inst)
	end
	local group = groups[inst]
	if group then
		groups[inst] = nil
		group:Disconnect()
	end
end

local function decorAdded(model: Instance)
	if isDecor(model) then
		push(model)
	end
end

local function waitQueue(mine: number): boolean
	repeat
		RunService.Heartbeat:Wait()
	until not draining or mine ~= round
	return mine == round
end

-- fn sur chaque effet de la place et de Lighting ; faux si le réglage a changé en route.
local function sweep(mine: number): boolean
	for _, effect in Lighting:GetChildren() do
		onAdded(effect)
	end
	for _, selector in SCANS do
		for _, inst in PerfLite.Scan(selector) do
			if KINDS[inst.ClassName] ~= nil and (on or inst:GetAttribute(WAS) ~= nil) then
				push(inst)
			end
		end
		if not waitQueue(mine) then
			return false
		end
	end
	return true
end

local function start(mine: number)
	table.insert(links, Workspace.DescendantAdded:Connect(onAdded))
	table.insert(links, Workspace.DescendantRemoving:Connect(onRemoving))
	table.insert(links, Lighting.ChildAdded:Connect(onAdded))
	pcall(function()
		throttling = (Workspace :: any).ClientAnimatorThrottling;
		(Workspace :: any).ClientAnimatorThrottling = (Enum :: any).ClientAnimatorThrottlingMode.Enabled
	end)
	if not sweep(mine) then
		return
	end
	local passers = Workspace:FindFirstChild(ULTRA.Passers)
	if passers then
		push(passers)
	end
	table.insert(links, CollectionService:GetInstanceAddedSignal(ULTRA.DecorTag):Connect(decorAdded))
	for _, model in CollectionService:GetTagged(ULTRA.DecorTag) do
		decorAdded(model)
	end
end

local function stop(mine: number)
	for _, link in links do
		link:Disconnect()
	end
	table.clear(links)
	-- Rendu étalé sur plusieurs images : ce qui quitte la map entre-temps (outil rangé…) est rendu à sa sortie, aucune recherche ne le
	-- trouverait plus.
	local leaving = Workspace.DescendantRemoving:Connect(onRemoving)
	for _, group in groups do
		if group then
			group:Disconnect()
		end
	end
	table.clear(groups)
	if throttling ~= nil then
		pcall(function()
			(Workspace :: any).ClientAnimatorThrottling = throttling
		end)
		throttling = nil
	end
	for inst in hidden do
		push(inst)
	end
	for inst in watched do
		push(inst) -- parti de Lighting pendant le mode : rendu quand même
	end
	sweep(mine)
	leaving:Disconnect()
end

local function apply()
	local wanted = Settings.UltraPerf(localPlayer)
	if wanted == on then
		return
	end
	on = wanted
	round += 1
	table.clear(queue) -- ce qui attendait n'est plus à faire : la nouvelle recherche reprend tout
	head = 1
	if on then
		start(round)
	else
		stop(round)
	end
end

------------------------------------------------------------------------------
-- Proposition
------------------------------------------------------------------------------

-- Rien n'est relevé pendant le chargement, une pause du jeu, le tuto, ou la fenêtre en arrière-plan (Roblox y ralentit l'image).
local function measurable(playerGui: Instance, focused: boolean): boolean
	local step = localPlayer:GetAttribute("TutorialStep")
	return focused
		and playerGui:FindFirstChild(LOADING_SCREEN) == nil
		and not localPlayer.GameplayPaused
		and not (type(step) == "number" and step > 0)
end

local function offerLoop()
	local playerGui = localPlayer:WaitForChild("PlayerGui")
	local focused = true
	UserInputService.WindowFocusReleased:Connect(function()
		focused = false
	end)
	UserInputService.WindowFocused:Connect(function()
		focused = true
	end)
	local total, count = 0, 0
	while true do
		task.wait(OFFER.Every)
		if round > 0 then
			return -- allumé, ou essayé puis éteint pendant cette session
		elseif not measurable(playerGui, focused) then
			total, count = 0, 0
			continue
		end
		local ok, frame = pcall(function(): number
			return (Stats :: any).FrameTime
		end)
		if not ok or type(frame) ~= "number" or frame <= 0 then
			continue
		end
		total += frame
		count += 1
		if count * OFFER.Every < OFFER.Time then
			continue
		end
		if total / count > 1 / OFFER.Fps then
			offered = true
			local notify = require(script.Parent:WaitForChild("NotifyController") :: ModuleScript) :: any
			notify.Show(OFFER.Text)
			return
		end
		total, count = 0, 0
	end
end

function UltraPerfController.GetState(): { On: boolean, Hidden: number, Waiting: number, Offered: boolean }
	local count = 0
	for _ in hidden do
		count += 1
	end
	return { On = on, Hidden = count, Waiting = #queue - head + 1, Offered = offered }
end

function UltraPerfController.Start()
	if not LiveFeatures.On("UltraPerf") or not LiveFeatures.On("SettingsFix") then
		return
	end
	localPlayer:GetAttributeChangedSignal(Settings.UltraAttribute):Connect(apply)
	apply()
	offerLoop()
end

return UltraPerfController
