--!strict
-- ZoneLifeController (client ; L-1038, Clément 24/12 ; Features.ZoneCalmMoments, ZoneAmbience) : quand il ne se passe rien dans
-- sa zone, le joueur voit passer un petit objet (parapluie, crabe, traîneau, boule d'herbes) ; au Château, une petite pluie calme.
-- Visuel seulement, chez ce joueur : aucun remote, aucune collision, aucune récompense.
--
-- Ce contrôleur décide seulement QUAND ; ce qu'on voit est le module de Clément, Shared/ZoneLife, repris tel quel. Règle et durées :
-- docs/claude/notes/2026-12-24_zones_vivantes.md, Config/ZoneMoments. Un moment part si tout est vrai : dans la zone depuis
-- StayTime ; dans la rue (ni magasin, ni boutique) ; ni poursuivi, ni un vigile qui poursuit quelqu'un à moins de GuardRange ; ni
-- événement, camion ou fourgon dans la zone ; ni ouverture de colis, scène ou fenêtre ; le jour ; assez de temps depuis le dernier.
-- V0 du code : rien non plus pendant le tuto. VISUAL EFFECTS OFF, ou mouvements réduits de Roblox : rien.
-- Une condition tombe en route : Scene.Stop, l'objet rapetisse, la pluie s'arrête et le sol sèche ; jamais coupé d'un coup. La
-- zone quittée : pareil, puis les pièces sont détruites.
--
-- La lumière de la pluie passe par EventThemeController.SetVeil (sous les événements et la nuit). Pendant une ouverture de colis,
-- elle ne bouge plus : le film des gros objets relit l'Atmosphere à son départ et la remet à sa fin.
--
-- Coût : un regard par seconde ; une connexion par image seulement tant qu'un moment joue. Modèle ou repère absent : rien, sans
-- message. Erreur : une ligne, tout est rangé, plus rien jusqu'à la prochaine arrivée. Interrupteurs lus au démarrage ; les deux
-- coupés : ni boucle, ni écoute, ni pièce.
--
-- API (client, bancs) : ZoneLifeController.GetState() -> { Zone, Scene, Playing, Stopping, Veil }

local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Settings = require(Config:WaitForChild("Settings"))
local ZoneMoments = require(Config:WaitForChild("ZoneMoments"))
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))
local StoreZone = require(Shared:WaitForChild("StoreZone"))
local ZoneLife = require(Shared:WaitForChild("ZoneLife"))
local Controllers = script.Parent
local HudMask = require(Controllers:WaitForChild("UI"):WaitForChild("HudMask"))
local ChaseController = require(Controllers:WaitForChild("ChaseController"))
local EventDecorController = require(Controllers:WaitForChild("EventDecorController"))
local EventThemeController = require(Controllers:WaitForChild("EventThemeController"))
local NotifyController = require(Controllers:WaitForChild("NotifyController"))
local ShatterController = require(Controllers:WaitForChild("ShatterController"))
local ZoneGateController = require(Controllers:WaitForChild("ZoneGateController"))

type Moment = ZoneMoments.Moment

local CALM_SWITCH, RAIN_SWITCH = "ZoneCalmMoments", "ZoneAmbience"
local GUARDS_FOLDER, TARGET_ATTRIBUTE = "ActiveGuards", "TargetUserId" -- GuardService
local VEHICLE_TAGS = { "EventTruck", "ArmoredVan" } -- TruckEventService, ArmoredVanService
local OPENING_ATTRIBUTE = "RevealProtected" -- StoreHeistService : une ouverture de colis de ce joueur

local localPlayer = Players.LocalPlayer
local random = Random.new()

local ZoneLifeController = {}

local scene: ZoneLife.Scene? = nil -- pièces de la zone où il est, rangées entre deux moments
local sceneZone = 0
local sceneLight = false -- construite au réglage allégé
local origins: { [number]: Vector3 } = {} -- repères déjà trouvés (ils ne bougent pas)
local nextOrigin = 0
local zone, zoneSince = 0, 0
local nextMoment, nextRain = 0, 0
local link: RBXScriptConnection? = nil -- un moment joue
local startedAt, nextCheck, stopping = 0, 0, false
local veilWanted, veilSent = 0, 0
local failed = false

------------------------------------------------------------------------------
-- Conditions
------------------------------------------------------------------------------

local function isPhone(): boolean
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch
end

-- Qualité graphique réglée à la main, 0 : automatique (ou illisible).
local function quality(): number
	local ok, level = pcall(function(): any
		return ((UserSettings() :: any):GetService("UserGameSettings") :: any).SavedQualityLevel.Value
	end)
	return if ok and type(level) == "number" then level else 0
end

local function wantsLight(): boolean
	return isPhone() or Settings.Flag(localPlayer, "Perf") or ShatterController.IsLowEnd()
end

-- Ce qui peut passer dans la zone `index` avec les réglages du joueur ; nil et la raison sinon (sans raison : rien de prévu ici).
local function momentOf(index: number): (Moment?, string?)
	local moment = ZoneMoments.Zones[index]
	if moment == nil then
		return nil, nil
	elseif not LiveFeatures.On(if moment.Layers then RAIN_SWITCH else CALM_SWITCH) then
		return nil, "it is switched off"
	elseif Settings.VfxReduced(localPlayer) or GuiService.ReducedMotionEnabled then
		return nil, "visual effects are off"
	elseif moment.Layers then
		local level = quality()
		if level > 0 and level < ZoneMoments.RainMinQuality then
			return nil, "graphics quality is too low"
		end
	end
	return moment, nil
end

local function position(): Vector3?
	local character = localPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if root == nil or not root:IsA("BasePart") or humanoid == nil or humanoid.Health <= 0 then
		return nil
	end
	return root.Position
end

local function guardChasing(here: Vector3): boolean
	local folder = Workspace:FindFirstChild(GUARDS_FOLDER)
	for _, guard in if folder then folder:GetChildren() else {} do
		local target = guard:GetAttribute(TARGET_ATTRIBUTE)
		if type(target) == "number" and target > 0 and guard:IsA("Model") then
			if (guard:GetPivot().Position - here).Magnitude < ZoneMoments.GuardRange then
				return true
			end
		end
	end
	return false
end

local function vehicleIn(index: number): boolean
	for _, tag in VEHICLE_TAGS do
		for _, vehicle in CollectionService:GetTagged(tag) do
			if vehicle:IsA("Model") and vehicle:IsDescendantOf(Workspace) then
				local at = vehicle:GetAttribute("Zone") -- le camion ; le fourgon roule : sa zone est celle de sa place
				if (if type(at) == "number" then at else ZoneGateController.ZoneAt(vehicle:GetPivot().Position)) == index then
					return true
				end
			end
		end
	end
	return false
end

-- Ce qui empêche un moment de partir ou de continuer dans la zone `index` (les attentes sont à part) ; nil : rien.
local function blocked(index: number): string?
	local _, off = momentOf(index)
	if off ~= nil then
		return off
	end
	local here = position()
	if here == nil then
		return "you have no character"
	elseif ZoneGateController.GetZone() ~= index then
		return "you left the zone"
	elseif StoreZone.Contains(here) ~= nil then
		return "you are in a store"
	elseif Workspace:GetAttribute("NightPhase") == "Night" then
		return "it is night"
	elseif ChaseController.IsChased() or guardChasing(here) then
		return "a guard is chasing"
	elseif EventThemeController.GetState().Theme ~= nil or EventDecorController.GetState().Kind ~= nil then
		return "an event is on"
	elseif vehicleIn(index) then
		return "a truck is in the street"
	elseif localPlayer:GetAttribute(OPENING_ATTRIBUTE) == true then
		return "a box is opening"
	end
	local camera = Workspace.CurrentCamera
	if HudMask.IsActive() or camera == nil or camera.CameraType ~= Enum.CameraType.Custom then
		return "a window or a scene is on" -- toute fenêtre et toute scène pose un masque du HUD ou prend la caméra
	end
	local step = localPlayer:GetAttribute("TutorialStep")
	return if type(step) == "number" and step > 0 then "the tutorial is on" else nil
end

------------------------------------------------------------------------------
-- Pièces
------------------------------------------------------------------------------

-- Tout ce que le module attend est-il livré ? (il l'attendrait sans fin, et sans le dire)
local function delivered(moment: Moment): boolean
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local fx = if assets then assets:FindFirstChild("FX") else nil
	local folder = if fx then fx:FindFirstChild("ZoneLife") else nil
	local model = if folder then folder:FindFirstChild(moment.Model) else nil
	if model == nil then
		return false
	end
	for _, name in moment.Pieces do
		local part = model:FindFirstChild(name)
		if part == nil or not part:IsA("BasePart") or typeof(part:GetAttribute("Offset")) ~= "CFrame" then
			return false
		end
	end
	for _, name in (moment.Layers or {}) :: { string } do
		local box = model:FindFirstChild(name)
		if box == nil or not box:IsA("BasePart") or box:FindFirstChildOfClass("ParticleEmitter") == nil then
			return false
		end
		for _, attribute in ZoneMoments.LayerAttributes do
			if type(box:GetAttribute(attribute)) ~= "number" then
				return false
			end
		end
	end
	return true
end

local function clear()
	if scene ~= nil then
		scene.Destroy()
		scene = nil
	end
end

local function prepare(index: number, moment: Moment)
	if scene ~= nil or not delivered(moment) then
		return
	end
	local origin: Vector3? = origins[index]
	if origin == nil then
		if os.clock() < nextOrigin then
			return
		end
		nextOrigin = os.clock() + ZoneMoments.OriginRetry
		origin = ZoneLife.Origin(index)
		if origin == nil then
			return
		end
		origins[index] = origin :: Vector3
	end
	sceneZone, sceneLight = index, wantsLight()
	scene = (ZoneLife :: any)[moment.Make](origin, sceneLight)
end

------------------------------------------------------------------------------
-- Un moment, du départ à la fin
------------------------------------------------------------------------------

-- Voile de la pluie, au centième (une écriture de la lumière par pas visible, pas par image).
local function setVeil(force: number)
	veilWanted = math.round(force * 100) / 100
	if veilWanted ~= veilSent and localPlayer:GetAttribute(OPENING_ATTRIBUTE) ~= true then
		veilSent = veilWanted
		EventThemeController.SetVeil(veilSent, ZoneLife.RainLight)
	end
end

local function finish()
	if link ~= nil then
		link:Disconnect()
		link = nil
		nextMoment = os.clock() + random:NextNumber(ZoneMoments.GapMin, ZoneMoments.GapMax)
	end
	setVeil(0)
end

-- Erreur : une ligne, tout est rangé, plus rien ensuite.
local function protect(run: () -> ())
	local ok, err = pcall(run :: any) -- :: any : l'ancien solveur croit que pcall ne renvoie qu'une valeur
	if not ok and not failed then
		failed = true
		warn(`[ZoneLifeController] {err}`)
		finish()
		clear()
	end
end

local function step()
	local current = scene
	local camera = Workspace.CurrentCamera
	if current == nil or camera == nil then
		return
	end
	local now = os.clock()
	local t = now - startedAt
	if not stopping and now >= nextCheck then
		nextCheck = now + ZoneMoments.CheckTime
		if blocked(sceneZone) ~= nil then
			stopping = true
			current.Stop(t)
		end
	end
	local running, force = current.Step(t, camera.CFrame)
	setVeil(force)
	if not running then
		finish()
	end
end

local function play(index: number, moment: Moment)
	if sceneLight ~= wantsLight() then -- réglages changés depuis la construction
		clear()
		prepare(index, moment)
	end
	startedAt = os.clock()
	nextCheck, stopping = startedAt + ZoneMoments.CheckTime, false
	if moment.Layers then
		nextRain = startedAt + random:NextNumber(ZoneMoments.RainGapMin, ZoneMoments.RainGapMax)
	end
	link = RunService.PreRender:Connect(function()
		protect(step)
	end)
end

local function poll()
	setVeil(veilWanted) -- voile retenu pendant une ouverture de colis
	local now = os.clock()
	local here = ZoneGateController.GetZone()
	if here ~= zone or position() == nil then
		zone, zoneSince = here, now
	end
	if link ~= nil then
		return
	end
	local moment = momentOf(here)
	if moment == nil or sceneZone ~= here then
		clear()
	end
	if moment == nil then
		return
	end
	prepare(here, moment)
	if scene == nil or now - zoneSince < ZoneMoments.StayTime or now < nextMoment or (moment.Layers and now < nextRain) then
		return
	end
	if blocked(here) == nil then
		play(here, moment)
	end
end

-- Commande « /moment » : le moment de cette zone sans attendre ; les autres conditions restent, et la réponse dit laquelle manque.
local function test()
	local here = ZoneGateController.GetZone()
	local moment, why = momentOf(here)
	if link ~= nil then
		why = "one is already playing"
	elseif moment == nil then
		why = why or "none is planned here"
	else
		if sceneZone ~= here then
			clear()
		end
		nextOrigin = 0
		prepare(here, moment)
		why = blocked(here)
		if scene == nil then
			why = if delivered(moment) then "the street is not loaded yet" else `{moment.Model} is not in the place`
		end
	end
	if why == nil and moment ~= nil then
		play(here, moment)
		NotifyController.Show(string.format(ZoneMoments.Messages.Playing, here, moment.Make), "Info")
	else
		NotifyController.Show(string.format(ZoneMoments.Messages.Refused, here, tostring(why)), "Warning")
	end
end

------------------------------------------------------------------------------

function ZoneLifeController.GetState(): { Zone: number, Scene: number?, Playing: boolean, Stopping: boolean, Veil: number }
	return { Zone = zone, Scene = if scene ~= nil then sceneZone else nil, Playing = link ~= nil, Stopping = link ~= nil and stopping, Veil = veilSent }
end

function ZoneLifeController.Start()
	if not LiveFeatures.On(CALM_SWITCH) and not LiveFeatures.On(RAIN_SWITCH) then
		return
	end
	nextRain = os.clock() + ZoneMoments.RainFirst
	localPlayer:GetAttributeChangedSignal(ZoneMoments.TestAttribute):Connect(function()
		if not failed then
			protect(test)
		end
	end)
	while not failed do
		protect(poll)
		task.wait(ZoneMoments.PollTime)
	end
end

return ZoneLifeController
