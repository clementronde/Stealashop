--!strict
-- Truck/Scene (client ; L-1029, Features.TruckCutscene / …Dev) : la mise en scène A de Clément, 4,6 s à l'arrivée du camion.
-- Lancée par TruckSceneController. Caméra : Truck/Shots ; portes et caisses : Truck/Cargo ; fumée : Truck/Smoke ; textes :
-- partie Scene de UI_TruckGuide (absente : la scène se joue sans texte). Temps comptés depuis l'apparition du camion, heure du
-- serveur ; valeurs dans Config/TruckEvent.Cutscene.
-- L-1050 point 16 : la même scène pour l'arrivée du coffre de la Fortune Tower (Truck.Event, donné par TruckSceneController) : mêmes
-- conditions, même caméra, même sortie, avec ses plans à lui ; ni portes et caisses, ni fumée, ni textes, ni alarme du camion.
-- Fourgon blindé (Clément, 26/12, Features.VanCutscene / …Dev) : les plans et les durées du camion, avec ses textes (Event.Texts) ; il
-- roule, donc les plans se déplacent avec lui (Event.Follow), sa place étant lue sur son modèle à chaque image.
--
-- Une seule sortie, finish : tout ce que la scène a pris (caméra, champ, HUD, marche, fumée, copie du camion, textes) est rendu
-- là, chaque morceau protégé des autres, au plus tard EndMargin s après la fin prévue. Elle s'arrête à la première image où :
-- on passe exprès (skips) ; le joueur n'est plus libre (Scene.Busy) ; son personnage
-- meurt, part ou change ; le camion part, explose ou n'est toujours pas là quand la caméra arrive (TruckBy) ; une autre scène
-- prend la caméra ; le code de la scène a une erreur.
-- Le joueur ne marche pas pendant la scène (Humanoid:Move(0) après le pas du ControlModule, comme GuardViewController) : rien à
-- rebrancher ensuite, une touche tenue reprend tout de suite.
-- Passer (Clément, 26/12 : il ne l'avait jamais vue, un pas ou un coup la coupait) : rien avant « Tap to skip » plus SkipAfter s ;
-- ensuite un clic, un toucher, Espace ou A de la manette (le même saut), s'il est neuf : ni tenu depuis avant, ni la suite d'une
-- série (joueur qui frappe ou saute : moins de SkipFresh s après le précédent). Jamais une touche de déplacement, ni le stick, ni
-- un doigt posé sur le stick du téléphone.
--
-- API (client) :
--   Scene.Busy() -> string?       pourquoi la scène ne peut pas se jouer maintenant (nil : elle peut)
--   Scene.Play(truck, done) -> boolean     truck : { Zone, Spawn, SpawnedAt, Event? } ; done(raison) une seule fois, à la fin
--   Scene.Stop(reason)
--   Scene.IsPlaying() -> boolean
--   Scene.Street() -> Vector3     sens de la rue, à plat

local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TruckEvent = require(Shared:WaitForChild("Config"):WaitForChild("TruckEvent"))
local LoadingGate = require(Shared:WaitForChild("LoadingGate"))
local MarkerSounds = require(Shared:WaitForChild("Anim"):WaitForChild("MarkerSounds"))
local Settings = require(Shared:WaitForChild("Config"):WaitForChild("Settings")) :: any
local Controllers = script.Parent.Parent
local HudMask = require(Controllers:WaitForChild("UI"):WaitForChild("HudMask"))
local Cargo = require(script.Parent:WaitForChild("Cargo"))
local Gui = require(script.Parent:WaitForChild("Gui"))
local Shots = require(script.Parent:WaitForChild("Shots"))
local Smoke = require(script.Parent:WaitForChild("Smoke"))

local CUT = TruckEvent.Cutscene
local KEY = "Truck" -- masque du HUD, fumée, écran
local CAMERA_STEP, WALK_STEP = "TruckSceneCamera", "TruckSceneWalk"
local TRUCK_TAG = "EventTruck"
local FOV_BASE = "UnboxFovBase" -- attribut de la caméra lu par UiFeelController : le vrai champ, si une poursuite commence

-- Ce qui arrive, s'il ne s'agit pas du camion.
export type Event = {
	Cut: any, -- même forme que TruckEvent.Cutscene : caméra (Truck/Shots), TruckBy, EndMargin
	Impact: number, -- s après l'apparition
	Tag: string, -- tag de son modèle, cherché à sa place
	Side: number?, -- côté de la rue du Z de ses plans ; nil : lu sur le repère, comme le camion
	Follow: boolean?, -- il roule : les plans le suivent
	Texts: Texts?, -- mots de l'écran du camion ; nil : écran éteint
}
-- Un mot absent : sa ligne reste vide (le camion les a tous). Icon : à la place de celle du camion.
export type Texts = { Incoming: string, IncomingZone: string?, Crash: string?, CrashZone: string?, Crates: string?, Hit: string, Icon: string? }
export type Truck = { Zone: number, Spawn: CFrame, SpawnedAt: number, Event: Event? }
type Session = {
	View: Shots.View,
	Truck: Truck,
	Event: Event,
	Camera: Camera,
	CameraType: Enum.CameraType,
	Fov: number,
	Character: Model,
	Root: BasePart,
	Humanoid: Humanoid,
	Connections: { RBXScriptConnection },
	Cargo: Cargo.Cargo?,
	Written: CFrame?,
	Crashed: boolean,
	Alarmed: boolean,
	SkipFrom: number?, -- instant où l'on peut passer ; nil : « Tap to skip » pas encore là
	Pressed: number, -- instant du dernier geste qui passerait
	Carry: Vector3?, -- chemin fait depuis l'apparition (Event.Follow)
	Undress: { () -> () }, -- ce que dress a changé à l'écran
	Done: (reason: string) -> (),
}

local TRUCK: Event = {
	Cut = CUT,
	Impact = TruckEvent.ArriveDriveTime + TruckEvent.ArriveSkidTime + TruckEvent.ArriveTipTime,
	Tag = TRUCK_TAG,
	Side = nil,
	Texts = CUT.Texts :: any,
}

local Scene = {}

local localPlayer = Players.LocalPlayer
local session: Session? = nil

local function controller(name: string): any
	local module = Controllers:FindFirstChild(name)
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end

local function says(name: string, method: string): boolean
	local api = controller(name)
	if api == nil or type(api[method]) ~= "function" then
		return false
	end
	local ok, value = pcall(api[method])
	return ok and value == true
end

local function body(): (Model?, BasePart?, Humanoid?)
	local character = localPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if character == nil or root == nil or not root:IsA("BasePart") or humanoid == nil or humanoid.Health <= 0 then
		return nil, nil, nil
	end
	return character, root :: BasePart, humanoid
end

local FALLEN = { [Enum.HumanoidStateType.FallingDown] = true, [Enum.HumanoidStateType.Ragdoll] = true, [Enum.HumanoidStateType.Physics] = true }

-- Une fenêtre ouverte (attribut ScreenGroup, le groupe des fenêtres : UI/Motion), même cachée par le masque de la scène.
local function windowOpen(): boolean
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	for _, child in if playerGui then playerGui:GetChildren() else {} do
		local group = if child:IsA("ScreenGui") then child:GetAttribute("ScreenGroup") else nil
		if type(group) == "string" and group ~= "" and HudMask.IsShown(child :: ScreenGui) then
			return true
		end
	end
	return GuiService.MenuIsOpen or UserInputService:GetFocusedTextBox() ~= nil
end

-- Le joueur est-il occupé ? Relu à chaque image pendant la scène.
function Scene.Busy(): string?
	local _, root, humanoid = body()
	if root == nil or humanoid == nil then
		return "Dead"
	elseif humanoid.PlatformStand or FALLEN[humanoid:GetState()] or localPlayer:GetAttribute("BatStun") ~= nil or localPlayer:GetAttribute("GuardStunned") == true then
		return "Down"
	elseif localPlayer:GetAttribute("Carrying") ~= nil or localPlayer:GetAttribute("StealthStore") ~= nil then
		return "Heist" -- porte un objet, ou dans un magasin qu'il braque
	elseif localPlayer:GetAttribute("RevealProtected") == true then
		return "Unbox"
	elseif says("ChaseController", "IsChased") then
		return "Chased"
	elseif says("TheftAlertController", "IsShown") then
		return "Robbed" -- on vole sa boutique
	end
	local step = localPlayer:GetAttribute("TutorialStep")
	if type(step) == "number" and step > 0 then
		return "Tutorial"
	elseif not LoadingGate.IsDone(localPlayer) then
		return "Loading"
	end
	return if windowOpen() then "Window" else nil
end

-- Avant de commencer seulement : une autre scène tient la caméra ou le HUD.
local function taken(): string?
	local camera = Workspace.CurrentCamera
	if camera == nil or camera.CameraType ~= Enum.CameraType.Custom then
		return "Camera"
	end
	return if HudMask.IsActive() then "Screen" else nil
end

-- Pendant la scène : une autre scène vient-elle de prendre la caméra ?
local function stolen(current: Session): boolean
	local camera = Workspace.CurrentCamera
	if camera ~= current.Camera or camera.CameraType ~= Enum.CameraType.Scriptable then
		return true
	end
	local written = current.Written
	return written ~= nil and (camera.CFrame.Position - written.Position).Magnitude > 0.05
end

local function catching(): boolean
	local api = controller("CatchSceneController")
	local ok, state = pcall(function(): any
		return if api then api.GetState() else nil
	end)
	return ok and type(state) == "table" and state.Active == true
end

local function sound(name: string, position: Vector3)
	local template = MarkerSounds.find(name)
	if template == nil then
		return
	end
	local holder = Instance.new("Attachment")
	holder.Name = "TruckSceneSound"
	holder.Position = position
	holder.Parent = Workspace.Terrain
	MarkerSounds.playSound(template, holder)
	task.delay(10, function()
		holder:Destroy()
	end)
end

-- Textes ---------------------------------------------------------------------------------------------------------

local function show(path: string, on: boolean)
	local object = Gui.Find(path, "GuiObject")
	if object and object.Visible ~= on then
		object.Visible = on
	end
end

local function write(path: string, text: string)
	local label = Gui.Find(path, "TextLabel")
	if label and label.Text ~= text then
		label.Text = text
	end
end

-- Taille de l'apparition, `after` s après : de From à 1, Back Out.
local function pop(path: string, after: number, spec: { From: number, Time: number })
	local scale = Gui.Find(path, "UIScale")
	if scale then
		local u = math.clamp(after / spec.Time, 0, 1) - 1
		scale.Scale = spec.From + (1 - spec.From) * (1 + 2.70158 * u * u * u + 1.70158 * u * u)
	end
end

-- Batte : au repos à Rest, sur Hit à chaque instant de BatHitsAfter.
local function swing(after: number): number
	local spec = CUT.BatSwing
	local reach = 0
	for _, hit in CUT.BatHitsAfter do
		reach = math.max(reach, 1 - math.abs(after - hit) / spec.Time)
	end
	return spec.Rest + (spec.Hit - spec.Rest) * reach
end

-- L'écran porte le camion (ombre du titre, icône) : le temps d'un autre événement, les siens ; rendus à la fin de la scène.
local function dress(current: Session, words: Texts)
	local function put(path: string, class: string, property: string, value: string?)
		local object = if value then Gui.Find(path, class) else nil
		if object then
			local before = object[property]
			object[property] = value
			table.insert(current.Undress, function()
				object[property] = before
			end)
		end
	end
	put("Scene.Banner.FaceIncoming.TitleShadow", "TextLabel", "Text", words.Incoming)
	put("Scene.Banner.EventIcon", "ImageLabel", "Image", words.Icon)
end

local function texts(current: Session, words: Texts, t: number)
	if Gui.Find("Scene", "GuiObject") == nil then
		return
	end
	local after = t - current.View.Impact
	local back = after >= (CUT.Plans[#CUT.Plans].After :: number) -- retour : il ne reste que le bandeau
	show("Scene", true)
	show("Scene.SkipLabel", t >= CUT.SkipLabelAt)
	show("Scene.Banner", t >= CUT.BannerAt)
	pop("Scene.Banner.Pop.PopScale", t - CUT.BannerAt, CUT.Pop)
	local crash = if after >= 0 then words.Crash else nil
	show("Scene.Banner.FaceIncoming", crash == nil)
	show("Scene.Banner.FaceCrash", crash ~= nil)
	write("Scene.Banner.EventTitle", crash or words.Incoming)
	write("Scene.Banner.EventText", string.format((if crash then words.CrashZone else words.IncomingZone) or "", current.Truck.Zone))
	local hit = after >= CUT.HitAfter
	show("Scene.Prompt", (hit or (words.Crates ~= nil and after >= CUT.CratesAfter)) and not back)
	show("Scene.Prompt.CratesText", not hit)
	show("Scene.Prompt.HitText", hit)
	write("Scene.Prompt.CratesText", words.Crates or "")
	write("Scene.Prompt.HitText", words.Hit)
	pop("Scene.Prompt.Pop.PopScale", after - (if hit then CUT.HitAfter else CUT.CratesAfter), CUT.PromptPop)
	show("Scene.Bat", hit and not back)
	local bat = Gui.Find("Scene.Bat", "GuiObject")
	local wood = Gui.Find("Scene.Bat.Swing", "GuiObject")
	if bat and wood and hit and not back then
		local last = CUT.Plans[#CUT.Plans].Look -- sur le camion, là où regarde la caméra
		local spawn = current.Truck.Spawn.Position + (current.Carry or Vector3.zero)
		local at = current.Camera:WorldToViewportPoint(spawn + current.View.Street * last.X + Vector3.new(0, last.Y, 0))
		bat.Position = UDim2.fromOffset(at.X, at.Y)
		wood.Rotation = swing(after)
	end
end

local function clearTexts()
	for _, path in { "Scene", "Scene.Banner", "Scene.Prompt", "Scene.Bat" } do
		show(path, false)
	end
	for _, path in { "Scene.Banner.Pop.PopScale", "Scene.Prompt.Pop.PopScale" } do
		local scale = Gui.Find(path, "UIScale")
		if scale then
			scale.Scale = 1
		end
	end
	local wood = Gui.Find("Scene.Bat.Swing", "GuiObject")
	if wood then
		wood.Rotation = 0
	end
	Gui.Want(KEY, false)
end

-- Déroulé --------------------------------------------------------------------------------------------------------

-- CameraSubject n'est jamais touché par la scène : rien à rendre, même après une réapparition.
local function giveCamera(current: Session)
	local camera = current.Camera
	camera:SetAttribute(FOV_BASE, nil)
	camera.FieldOfView = current.Fov
	if catching() then
		return -- la capture l'a prise : c'est elle qui la rend
	end
	local live = Workspace.CurrentCamera or camera
	live.CameraType = if current.CameraType ~= Enum.CameraType.Scriptable then current.CameraType else Enum.CameraType.Custom
end

local function finish(current: Session, reason: string)
	if session ~= current then
		return
	end
	session = nil
	local steps: { () -> () } = {
		function()
			RunService:UnbindFromRenderStep(CAMERA_STEP)
		end,
		function()
			RunService:UnbindFromRenderStep(WALK_STEP)
		end,
		function()
			giveCamera(current)
		end,
		function()
			HudMask.Pop(KEY)
		end,
		clearTexts,
		function()
			Smoke.Release(KEY)
		end,
		function()
			if current.Cargo then
				current.Cargo.Destroy()
			end
		end,
		function()
			local truck = controller("TruckController")
			if truck then
				truck.HoldArrival(false)
			end
		end,
	}
	for _, undress in current.Undress do
		table.insert(steps, undress)
	end
	for _, connection in current.Connections do
		connection:Disconnect()
	end
	for _, step in steps do
		local ok, err = pcall(step :: any)
		if not ok then
			warn(`[TruckScene] fin de scène : {err}`)
		end
	end
	current.Done(reason)
end

-- À plat : le coffre est encore en l'air quand la caméra arrive.
local function arrived(tag: string, position: Vector3): boolean
	for _, model in CollectionService:GetTagged(tag) do
		if model:IsA("Model") and model:IsDescendantOf(Workspace) and ((model:GetPivot().Position - position) * Vector3.new(1, 0, 1)).Magnitude < 5 then
			return true
		end
	end
	return false
end

-- Où en est celui qui roule ; nil : pas (encore) reçu. Cassé (ExplodedAt, ArmoredVanService) : ce n'est plus lui.
local function rolling(tag: string): Vector3?
	for _, model in CollectionService:GetTagged(tag) do
		if model:IsA("Model") and model:IsDescendantOf(Workspace) and model:GetAttribute("ExplodedAt") == nil then
			return model:GetPivot().Position
		end
	end
	return nil
end

-- Une image. Renvoie la raison de s'arrêter, ou nil.
local function step(current: Session): string?
	local busy = Scene.Busy()
	if busy then
		return busy
	elseif stolen(current) then
		return "Camera"
	end
	local view, truck, event = current.View, current.Truck, current.Event
	local t = Workspace:GetServerTimeNow() - truck.SpawnedAt
	local here = if event.Follow then rolling(event.Tag) else nil
	if here then
		current.Carry = here - truck.Spawn.Position
	end
	if t >= Shots.End(view) then
		return "End"
	elseif t >= event.Cut.TruckBy and t < view.Impact and not (if event.Follow then here ~= nil else arrived(event.Tag, truck.Spawn.Position)) then
		return "NoTruck"
	end
	if current.SkipFrom == nil and t >= CUT.SkipLabelAt then
		current.SkipFrom = t + CUT.SkipAfter
	end
	local eye, at, fov = Shots.At(view, t, current.Root.Position - view.Root, current.Carry)
	local frame = CFrame.lookAt(eye, at)
	if Settings.Flag(localPlayer, "Shake") then -- réglage du joueur CAMERA SHAKE
		frame += frame:VectorToWorldSpace(Shots.Shake(view, t))
	end
	current.Camera.CFrame = frame
	current.Camera.Focus = CFrame.new(at)
	current.Camera.FieldOfView = fov
	current.Written = frame
	if event ~= TRUCK then
		if event.Texts then
			texts(current, event.Texts, t)
		end
		return nil -- le reste est au camion ; le coffre bouge et sonne sans la scène (FortuneTowerController)
	end

	local api = controller("TruckController")
	if current.Cargo == nil and api then
		local arrival = api.GetArrival()
		if arrival then
			api.HoldArrival(true)
			current.Cargo = Cargo.New(arrival)
		end
	end
	if current.Cargo then
		current.Cargo.Step(t, view.Impact)
	end
	if t >= view.Impact - CUT.Smoke.Before then
		Smoke.Hold(KEY, truck.Spawn)
	end
	if t >= view.Impact and not current.Crashed then
		current.Crashed = true
		sound(CUT.CrashSound, truck.Spawn.Position)
	end
	if CUT.AlarmAtReturn and t >= view.Plans[#view.Plans].T and not current.Alarmed then
		current.Alarmed = true
		if api then
			api.SoundAlarm()
		end
	end
	texts(current, CUT.Texts :: any, t)
	return nil
end

-- Un doigt posé là où Roblox lit la marche (TouchGui du PlayerModule).
local function onStick(at: Vector3): boolean
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	local touch = if playerGui then playerGui:FindFirstChild("TouchGui") else nil
	if touch == nil then
		return false
	end
	for _, name in { "DynamicThumbstickFrame", "ThumbstickFrame" } do
		local stick = touch:FindFirstChild(name, true)
		if stick and stick:IsA("GuiObject") and stick.Visible then
			local from, size = stick.AbsolutePosition, stick.AbsoluteSize
			if at.X >= from.X and at.X <= from.X + size.X and at.Y >= from.Y and at.Y <= from.Y + size.Y then
				return true
			end
		end
	end
	return false
end

-- Ce geste passe-t-il la scène ? (règle en tête du fichier ; InputBegan ne part qu'à l'appui, jamais pour un geste tenu)
local function skips(current: Session, input: InputObject): boolean
	local kind = input.UserInputType
	if kind == Enum.UserInputType.Touch then
		if onStick(input.Position) then
			return false
		end
	elseif kind ~= Enum.UserInputType.MouseButton1 and input.KeyCode ~= Enum.KeyCode.Space and input.KeyCode ~= Enum.KeyCode.ButtonA then
		return false
	end
	local t = Workspace:GetServerTimeNow() - current.Truck.SpawnedAt
	local fresh = t - current.Pressed >= CUT.SkipFresh
	current.Pressed = t
	return fresh and current.SkipFrom ~= nil and t >= current.SkipFrom
end

function Scene.IsPlaying(): boolean
	return session ~= nil
end

function Scene.Stop(reason: string)
	if session then
		finish(session, reason)
	end
end

-- Sens de la rue, à plat : de l'arche de la plus petite zone chargée à celle de la plus grande (TruckEventService,
-- corridorDirection) ; moins de deux arches chargées : l'axe X, celui du couloir.
function Scene.Street(): Vector3
	local first: Vector3?, last: Vector3? = nil, nil
	local low, high = math.huge, -math.huge
	for _, gate in CollectionService:GetTagged("ZoneGate") do
		local zone = gate:GetAttribute("Zone")
		if type(zone) == "number" and gate:IsA("PVInstance") and gate:IsDescendantOf(Workspace) then
			local position = (gate :: PVInstance):GetPivot().Position
			if zone < low then
				low, first = zone, position
			end
			if zone > high then
				high, last = zone, position
			end
		end
	end
	if first and last and low < high then
		local direction = Vector3.new(last.X - first.X, 0, last.Z - first.Z)
		if direction.Magnitude > 1e-3 then
			return direction.Unit
		end
	end
	return Vector3.new(1, 0, 0)
end

function Scene.Play(truck: Truck, done: (reason: string) -> ()): boolean
	local reason = Scene.Busy() or taken()
	local character, root, humanoid = body()
	if session ~= nil or reason or character == nil or root == nil or humanoid == nil then
		done(reason or "Dead")
		return false
	end
	local camera = Workspace.CurrentCamera :: Camera
	local way = Scene.Street()
	local event = truck.Event or TRUCK
	local current: Session = {
		View = Shots.New({
			Cut = event.Cut,
			Impact = event.Impact,
			Spawn = truck.Spawn.Position,
			Street = way,
			Side = event.Side or Shots.Side(truck.Spawn.LookVector, way),
			Eye = camera.CFrame.Position,
			Look = camera.CFrame.LookVector,
			Fov = camera.FieldOfView,
			Root = root.Position,
		}),
		Truck = truck,
		Event = event,
		Camera = camera,
		CameraType = camera.CameraType,
		Fov = camera.FieldOfView,
		Character = character,
		Root = root,
		Humanoid = humanoid,
		Connections = {},
		Cargo = nil,
		Written = nil,
		Crashed = false,
		Alarmed = false,
		SkipFrom = nil,
		Pressed = -math.huge,
		Carry = nil,
		Undress = {},
		Done = done,
	}
	session = current
	local function stop(why: string): (...any) -> ()
		return function(...: any)
			finish(current, why)
		end
	end
	local ok, err = pcall(function()
		local links = current.Connections
		table.insert(links, humanoid.Died:Connect(stop("Dead")))
		table.insert(links, localPlayer.CharacterRemoving:Connect(stop("Dead")))
		table.insert(links, localPlayer.CharacterAdded:Connect(stop("Dead")))
		-- Une caisse qui s'ouvre toute seule (achat, cadeau) : la caméra est rendue avant qu'elle la prenne.
		table.insert(links, localPlayer:GetAttributeChangedSignal("RevealProtected"):Connect(stop("Unbox")))
		table.insert(links, UserInputService.InputBegan:Connect(function(input: InputObject)
			if skips(current, input) then
				finish(current, "Skip")
			end
		end))
		camera.CameraType = Enum.CameraType.Scriptable
		camera:SetAttribute(FOV_BASE, current.Fov)
		HudMask.Push(KEY, { KeepScreens = { CUT.Screen } })
		local words = event.Texts
		if words then
			if event ~= TRUCK then
				dress(current, words)
			end
			Gui.Want(KEY, true)
			for _, path in { "Scene.Banner", "Scene.Prompt", "Scene.Bat" } do
				Gui.Scale(path)
			end
		end
		RunService:BindToRenderStep(WALK_STEP, Enum.RenderPriority.Input.Value + 2, function()
			humanoid:Move(Vector3.zero, false)
		end)
		local function frame()
			local fine, why = pcall(step, current)
			if not fine then
				warn(`[TruckScene] scène arrêtée : {why}`)
				finish(current, "Error")
			elseif why then
				finish(current, why)
			end
		end
		RunService:BindToRenderStep(CAMERA_STEP, Enum.RenderPriority.Camera.Value + 1, frame)
		frame() -- dès maintenant : pas une image du HUD sur la caméra prise
	end)
	if not ok then
		warn(`[TruckScene] scène pas lancée : {err}`)
		finish(current, "Error")
	end
	-- Filet : images arrêtées (fenêtre du jeu réduite) ou horloge folle, tout est rendu quand même.
	task.delay(math.max(Shots.End(current.View) - (Workspace:GetServerTimeNow() - truck.SpawnedAt), 0) + event.Cut.EndMargin, stop("Timeout"))
	return ok
end

return Scene
