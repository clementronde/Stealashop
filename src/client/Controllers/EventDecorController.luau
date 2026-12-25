--!strict
-- EventDecorController (L-1023, Clément 24/12, accord de Cantin ; Features.EventDiscoReflections, EventDiscoReflectionsPhone,
-- EventVolcano, EventMeteorDrops) : le décor de DISCO et de METEOR SHOWER chez ce client. Le serveur décide et publie
-- ReplicatedStorage/EventScene (EventActionsService ; Shared/EventDecor) ; ici on dessine, dans la zone où se trouve le joueur :
--   DISCO          la boule au milieu de SA rue (elle le suit quand il change de zone), le ciel du soir, les taches, rayons, lampes
--                  et façades (EventDecor/DiscoScene) ; la boule s'ouvre à l'heure du serveur. La soirée (lumière baissée) passe par
--                  SkyController.SetEvening, seul maître de ces réglages ; tout est remis à la fin, au STOP, et reste juste après une
--                  mort (rien n'est attaché au personnage). Clément 25/12 (« plein d'éléments super saturés pendant 2-3 s ») : la
--                  scène, réglée pour le soir, n'est construite que la soirée tombée ; le ciel change à mi-chemin.
--                  L-1050 (Features.EventZones) : une seule boule, celle que le serveur promène d'une rue à l'autre (BallFrom, BallTo…) ;
--                  ses taches et ses rayons la suivent, les façades restent celles de la rue du joueur.
--   METEOR SHOWER  l'éruption, les fumées, les roches en vol et leur ouverture (EventDecor/VolcanoScene), le ciel du volcan.
-- VISUAL EFFECTS OFF : la boule et le volcan restent, sans taches, lampes ni fumée. Téléphone : ses réglages téléphone ; DISCO sur
-- téléphone sans EventDiscoReflectionsPhone : la boule et le ciel, sans taches ni lampes.
-- Rien ne tourne par image tant qu'aucune scène n'est publiée (un relevé par seconde, sans création).
-- L-1057 (Clément 25/12, Features.MomentSounds) : ici, la caisse de DISCO qui touche le sol (Event_CrateLand, avec ou sans décor) et la
-- fin du volcan (Volcano_End) ; le réveil, l'explosion et les météores sont dans VolcanoScene. Son absent : rien.
--
-- API (client, bancs) : EventDecorController.GetState() -> { Kind, Zone, Effects, Evening, Sky, Loop, Errors } ; Poll() ; Step(dt)

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"):WaitForChild("EventActions"))
local Settings = require(Shared:WaitForChild("Config"):WaitForChild("Settings"))
local EventDecor = require(Shared:WaitForChild("EventDecor"))
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))

-- L-1057 : absent (bancs), comme avant.
local moments: any = (function(): any
	local module = Shared:FindFirstChild("MomentSounds")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

local EventDecorController = {}

local THEME_ATTRIBUTE = "AdminAbuseTheme" -- Workspace, AdminAbuseService
local CRATE_PREFIX = "EventShelf_" .. Config.StoreIdPrefix -- rayon d'une caisse de l'événement (StoreHeistService.AddEventShelf)
local LANDED_ATTRIBUTE = "Landed" -- StoreHeistService : faux pendant la chute
local CRATE_SOUND, CRATE_GAP = "Event_CrateLand", 0.1 -- s : les caisses tombées ensemble, un seul son
local VOLCANO_END = "Volcano_End"
local JOIN_GRACE = 2 -- s : comme Config/EventTop.JoinGrace, un volcan déjà là à l'arrivée du joueur ne se réveille pas
local RELAUNCH = 0.5 -- s : METEOR SHOWER relancé, le décor revient aussitôt, ce n'est pas la fin
local listenFrom = math.huge -- os.clock()
local volcanoAt: any = nil -- début (At) du dernier volcan construit : refait en route (réglage changé), il ne se réveille pas
local crateAt = -math.huge

local ZONE_HOLD = 2 -- relevés (s) dans une autre rue avant que la boule y passe
local SKY_AT = 0.5 -- DISCO : part de la soirée où le ciel change

local scene: any = nil -- DiscoScene ou VolcanoScene en cours
local sceneBase: Vector3? = nil -- L-1050 : rue où elle a été construite ; la boule s'en éloigne (Step, shift)
local sceneKey: string? = nil -- ce qui l'a construite (début, zone, effets) : change = reconstruite
local kind: string? = nil
local zone: number? = nil
local effects = false
local otherZone: number? = nil
local otherCount = 0
local evening = 0 -- force de la soirée, 0 à 1
local eveningWanted = 0
local eventSky: Sky? = nil -- ciel de l'événement, dans Lighting
local realSky: Sky? = nil -- ciel de Clément, rangé pendant ce temps
local skyName: string? = nil
local loop: RBXScriptConnection? = nil
local errors = 0 -- relevés ou images en erreur (bancs)

local function sibling(name: string): any
	local ok, value = pcall(function(): any
		local module = script.Parent:FindFirstChild(name)
		return if module then (require :: any)(module) else nil
	end)
	return if ok and type(value) == "table" then value else nil
end

local function part(name: string): any
	return (require :: any)(script.Parent:WaitForChild("EventDecor"):WaitForChild(name))
end

local function isPhone(): boolean
	local ok, phone = pcall(function(): boolean
		return (UserInputService :: any).PreferredInput == (Enum :: any).PreferredInput.Touch
	end)
	return ok and phone == true
end

local function position(): Vector3?
	local character = Players.LocalPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root ~= nil and root:IsA("BasePart") then root.Position else nil
end

local function setEvening(force: number)
	local sky = sibling("SkyController")
	if sky ~= nil and type(sky.SetEvening) == "function" then
		(sky.SetEvening :: any)(force)
	end
end

-- Ciel de l'événement à la place de celui de Clément, rangé puis remis tel quel.
local function setSky(name: string?)
	if name == skyName then
		return
	end
	if eventSky ~= nil then
		eventSky:Destroy()
		eventSky = nil
	end
	if realSky ~= nil then
		realSky.Parent = Lighting
		realSky = nil
	end
	skyName = nil
	local assets = EventDecor.Assets()
	local template = if name ~= nil and assets ~= nil then assets:FindFirstChild(name) else nil
	if name ~= nil and template ~= nil and template:IsA("Sky") then
		realSky = Lighting:FindFirstChildOfClass("Sky")
		local copy = template:Clone()
		if realSky ~= nil then
			realSky.Parent = nil
		end
		copy.Parent = Lighting
		eventSky = copy
		skyName = name
	end
end

local function clearScene()
	if scene ~= nil then
		scene:Destroy()
	end
	scene, sceneKey, sceneBase = nil, nil, nil
end

-- L-1050 : point au sol sous la boule promenée par le serveur ; nil : pas de promenade.
local function strollAt(folder: Instance, now: number): Vector3?
	local from, to = folder:GetAttribute("BallFrom"), folder:GetAttribute("BallTo")
	local at, time = folder:GetAttribute("BallAt"), folder:GetAttribute("BallTime")
	if typeof(from) ~= "Vector3" or typeof(to) ~= "Vector3" or type(at) ~= "number" or type(time) ~= "number" then
		return nil
	end
	return EventDecor.Disco.BallAt(from, to, now - at, time)
end

-- Un relevé : ce que le serveur publie, où est le joueur, ses réglages ; construit, déplace ou retire la scène.
local function refresh()
	local folder = EventDecor.Scene()
	local published = if folder then folder:GetAttribute("Kind") else nil
	local wanted: string? = if type(published) == "string" and EventDecor.Ready(published) then published else nil
	if wanted == EventDecor.Kinds.Volcano and not LiveFeatures.On(EventDecor.Switches.Volcano) then
		wanted = nil
	end
	local phone = isPhone()
	local reduced = Settings.VfxReduced(Players.LocalPlayer)
	if wanted == nil or folder == nil then
		if kind == EventDecor.Kinds.Volcano and moments and moments.Has(VOLCANO_END) then
			task.delay(RELAUNCH, function()
				if kind == nil then
					moments.Play(VOLCANO_END)
				end
			end)
		end
		kind, zone = nil, nil
		clearScene()
		eveningWanted = 0
		if evening == 0 then
			setSky(nil)
		end
		return
	end
	kind = wanted
	local assets = EventDecor.Assets() :: Instance
	if wanted == EventDecor.Kinds.Disco then
		local middles: { [number]: any } = {}
		for name, value in folder:GetAttributes() do
			local index = tonumber(string.match(name, "^Ball_(%d+)$"))
			if index ~= nil and typeof(value) == "Vector3" then
				middles[index] = value
			end
		end
		local here = position()
		local near = if here then EventDecor.NearestZone(middles, here) else nil
		if zone == nil or middles[zone] == nil then
			zone = near
		elseif near ~= nil and near ~= zone then -- il a changé de rue : la boule l'y rejoint après ZONE_HOLD relevés
			otherCount = if near == otherZone then otherCount + 1 else 1
			otherZone = near
			if otherCount >= ZONE_HOLD then
				zone, otherCount = near, 0
			end
		else
			otherCount = 0
		end
		effects = not reduced and LiveFeatures.On(if phone then EventDecor.Switches.DiscoPhone else EventDecor.Switches.Disco)
		eveningWanted = 1
		if evening >= SKY_AT then
			setSky(EventDecor.Models.DiscoSky)
		end
		local base: any = if zone then middles[zone] else nil
		if LiveFeatures.On("EventZones") then
			local to = folder:GetAttribute("BallTo") -- pas encore publiée : au prochain relevé
			base = if typeof(to) == "Vector3" then to else nil
		end
		local key = `{folder:GetAttribute("At")}|{zone}|{effects}|{phone}`
		if base == nil then
			clearScene()
		elseif key ~= sceneKey then
			clearScene()
			if evening >= 1 then -- avant, ses faisceaux s'ajouteraient au plein jour ; step rappelle refresh dès que la soirée est tombée
				scene = part("DiscoScene").new({ Assets = assets, Base = base, Phone = phone, Effects = effects, Evening = true, Position = position })
				sceneKey, sceneBase = key, base
			end
		end
	else
		zone, effects, eveningWanted = nil, not reduced, 0
		setSky(EventDecor.Models.VolcanoSky)
		local template = assets:FindFirstChild(EventDecor.Models.Volcano) :: Instance
		local key = `{folder:GetAttribute("At")}|{effects}|{phone}`
		if key ~= sceneKey then
			clearScene()
			local at = folder:GetAttribute("At")
			local wakes = at ~= volcanoAt and os.clock() >= listenFrom -- L-1057
			volcanoAt = at
			scene = part("VolcanoScene").new({ Assets = assets, Scene = folder, Place = template:GetAttribute("Place"), Phone = phone, Effects = effects, Position = position, Decor = Config.Decor, Wakes = wakes })
			sceneKey = key
		end
	end
end

local function step(dt: number)
	if evening ~= eveningWanted then
		local pace = dt / math.max(Config.Decor.FadeTime, 0.1)
		local before = evening
		evening = if eveningWanted > evening then math.min(eveningWanted, evening + pace) else math.max(eveningWanted, evening - pace)
		setEvening(evening * evening * (3 - 2 * evening))
		if evening == 0 and kind == nil then
			setSky(nil)
		elseif kind == EventDecor.Kinds.Disco and ((before < SKY_AT and evening >= SKY_AT) or (before < 1 and evening >= 1)) then
			refresh() -- le ciel, puis la scène, sans attendre le relevé suivant
		end
	end
	local current, folder = scene, EventDecor.Scene()
	if current ~= nil and folder ~= nil then
		local now = Workspace:GetServerTimeNow()
		local at = folder:GetAttribute("At")
		local t = now - (if type(at) == "number" then at else now)
		if kind == EventDecor.Kinds.Disco then
			local openAt = folder:GetAttribute("OpenAt")
			local ball = if sceneBase ~= nil then strollAt(folder, now) else nil
			current:Step(t, dt, if type(openAt) == "number" then EventDecor.Disco.Opening(now - openAt, Config.Decor.BallOpenHold) else 0, if ball then ball - sceneBase :: Vector3 else nil)
		else
			current:Step(t, dt, now)
		end
	elseif current == nil and evening == 0 and eveningWanted == 0 and loop ~= nil then
		loop:Disconnect() -- plus rien à dessiner : aucun travail par image
		loop = nil
	end
end

local function poll()
	local ok, err = pcall(refresh :: any) -- :: any : l'ancien solveur croit que pcall ne renvoie qu'une valeur
	if not ok then
		errors += 1
		warn(`[EventDecorController] {err}`)
	end
	if (scene ~= nil or evening ~= eveningWanted) and loop == nil then
		loop = RunService.Heartbeat:Connect(function(dt: number)
			local okStep, errStep = pcall(step :: any, dt)
			if not okStep then
				errors += 1
				warn(`[EventDecorController] {errStep}`)
			end
		end)
	end
end

function EventDecorController.GetState(): { Kind: string?, Zone: number?, Effects: boolean, Evening: number, Sky: boolean, Loop: boolean, Errors: number }
	return { Kind = kind, Zone = zone, Effects = scene ~= nil and effects, Evening = evening, Sky = eventSky ~= nil, Loop = loop ~= nil, Errors = errors }
end

-- L-1057 : un rayon d'événement arrive ; pendant DISCO, sa caisse s'entend quand elle touche le sol, une fois.
local function watchCrate(shelf: Instance)
	if moments == nil or string.sub(shelf.Name, 1, #CRATE_PREFIX) ~= CRATE_PREFIX or Workspace:GetAttribute(THEME_ATTRIBUTE) ~= Config.DiscoTheme then
		return
	end
	local heard = false
	local function follow(box: Instance)
		if box:GetAttribute(LANDED_ATTRIBUTE) ~= false or not box:IsA("PVInstance") then
			return
		end
		box:GetAttributeChangedSignal(LANDED_ATTRIBUTE):Connect(function()
			if heard or box:GetAttribute(LANDED_ATTRIBUTE) ~= true then
				return
			end
			heard = true
			if os.clock() - crateAt >= CRATE_GAP then
				crateAt = os.clock()
				moments.PlayAt(CRATE_SOUND, box:GetPivot().Position)
			end
		end)
	end
	shelf.DescendantAdded:Connect(follow)
	for _, descendant in shelf:GetDescendants() do
		follow(descendant)
	end
end

EventDecorController.Poll = poll -- bancs
EventDecorController.Step = step -- bancs

function EventDecorController.Start()
	listenFrom = os.clock() + JOIN_GRACE
	if moments then
		Workspace.ChildAdded:Connect(watchCrate)
	end
	ReplicatedStorage.ChildAdded:Connect(function(child: Instance)
		if child.Name == EventDecor.SceneName then
			poll()
		end
	end)
	ReplicatedStorage.ChildRemoved:Connect(function(child: Instance)
		if child.Name == EventDecor.SceneName then
			poll()
		end
	end)
	task.spawn(function()
		while true do
			poll()
			task.wait(1)
		end
	end)
end

return EventDecorController
