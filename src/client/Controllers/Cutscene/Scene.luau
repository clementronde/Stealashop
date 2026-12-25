--!strict
-- Cutscene/Scene (client ; L-982) : joue une des trois vues de Clément (HomeRunHitter, HomeRunVictim, Police) : Shared/Cutscene/Data
-- donne chaque image (caméra, places, porte de la cage, voile, visages, traits), à l'heure du serveur. Lancée par
-- CutsceneController. Copies : Cutscene/Cast ; interface : Cutscene/Overlay ; ce qui est caché : Cutscene/Hide ; vitre : le trou du
-- jeu (GlassThrow/Hole), sur une copie de Pane_FL.
--
-- Déroulé
--   - Préparation dès le message, sans rien montrer : copies des personnages, animations, modèles. Un manque, une erreur ou un joueur
--     occupé : rien n'a été pris, le serveur l'apprend et reprend la suite d'aujourd'hui.
--   - L-1050 point 3 (Features.HomeRunLastThief) : le repère Pane arrive à l'endroit réel du coup. La vitre qui éclate est celle que le
--     corps traverse là (Stage.Crossing), quand il la traverse ; aucune sur son trajet (dehors, par la porte) : rien n'éclate.
--   - Première image à StartAt : caméra, HUD et marche pris, vrais personnages, vigiles, passants, camion et porte cachés.
--   - Main rendue (Config.Scenes.Control) : la marche revient. Ramené chez lui par le serveur, son vrai personnage prend la place de
--     la copie, et la caméra finit son mouvement autour de lui : elle garde son écart au personnage du film.
--   - Une seule sortie, finish : tout ce que la scène a pris est rendu là, chaque morceau protégé des autres. Elle s'arrête à la
--     première image où : la durée est passée ; il meurt ou change de personnage ; une caisse s'ouvre ; une autre scène prend la
--     caméra ; le serveur l'arrête (nuit) ; le code de la scène a une erreur ; au pire EndMargin s après la fin.
--
-- API (client) :
--   Scene.Busy() -> string?                  pourquoi aucune scène ne peut se jouer maintenant
--   Scene.Play(order, done)                  done(raison) une seule fois ; order : voir Order
--   Scene.Stop(id, reason) · Scene.IsPlaying() -> boolean

local CollectionService = game:GetService("CollectionService")
local GeometryService = game:GetService("GeometryService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SharedConfig = Shared:WaitForChild("Config")
local Config = require(SharedConfig:WaitForChild("Cutscene"))
local GlassThrow = require(SharedConfig:WaitForChild("GlassThrow"))
local HeistFeel = require(SharedConfig:WaitForChild("HeistFeel"))
local Settings = require(SharedConfig:WaitForChild("Settings")) :: any
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))
local AnimPlayer = require(Shared:WaitForChild("Anim"):WaitForChild("AnimPlayer"))
local LoadingGate = require(Shared:WaitForChild("LoadingGate"))
local Data = require(Shared:WaitForChild("Cutscene"):WaitForChild("Data")) :: any
local Stage = require(Shared:WaitForChild("Cutscene"):WaitForChild("Stage"))
local Controllers = script.Parent.Parent
local Hole = require(Controllers:WaitForChild("GlassThrow"):WaitForChild("Hole"))
local HudDevice = require(Controllers:WaitForChild("UI"):WaitForChild("HudDevice"))
local HudMask = require(Controllers:WaitForChild("UI"):WaitForChild("HudMask"))
local Cast = require(script.Parent:WaitForChild("Cast"))
local Hide = require(script.Parent:WaitForChild("Hide"))
local Overlay = require(script.Parent:WaitForChild("Overlay"))

local KEY = "Cutscene" -- masque du HUD
local CAMERA_STEP, WALK_STEP = "CutsceneCamera", "CutsceneWalk"
local FOV_BASE = "UnboxFovBase" -- attribut de la caméra lu par UiFeelController : le vrai champ, si une poursuite commence
local WANTED = "UI_Wanted" -- la carte WANTED fait partie de la scène
local STOLEN = 3 -- studs : écart avec la dernière caméra posée qui dit qu'un autre code l'a prise (une secousse fait moins)
local NEAR = 30 -- studs : son vrai personnage est bien arrivé près de la copie
local MOVING_FOLDERS = { "ActiveGuards", "GuardLightCones", "ActivePassersby", "WitnessCrowd" }
local MOVING_TAGS = { "WitnessNpc", "EventTruck", "ArmoredVan" }
local GLASS_FOLDER = "_GlassThrowFX" -- GlassThrowController
local HIT_FROM = 2.9 -- s : après l'impact, le corps ne fait plus que partir
local GLASS_LEAD = 0.05 -- s : comme dans le film (Glass à 3,5 s, vitre passée à 3,55 s)
local ROOT_CLOSE = 0.06 -- s : une piste finie juste avant la fin de son plan tient jusqu'au bout

export type Order = {
	Id: number,
	Scene: string,
	StartAt: number, -- heure serveur
	Other: Player?,
	Place: CFrame, -- repère Pane (home run) ou Street (police)
	Home: CFrame, -- repère Shop de ce joueur
	ItemId: string?,
}
type Session = {
	Order: Order,
	Film: any, -- Data[Order.Scene]
	Folder: Folder,
	View: Overlay.View,
	Frames: { [string]: CFrame },
	People: { [string]: Cast.Person },
	Space: Cast.Person?,
	Props: { [string]: Cast.Prop },
	Cover: Hide.Cover,
	Character: Model,
	Root: BasePart,
	Humanoid: Humanoid,
	Camera: Camera,
	Fov: number,
	Links: { RBXScriptConnection },
	Open: boolean, -- la caméra est prise
	Walking: boolean, -- la marche est rendue
	Following: boolean, -- son vrai personnage a remplacé la copie
	Written: CFrame?,
	Prompts: boolean?,
	Pane: BasePart?,
	PaneBefore: number?,
	PaneCopy: BasePart?,
	GlassAt: number, -- s : la vitre éclate
	Hole: any?,
	Spark: boolean,
	Done: (reason: string) -> (),
}

local Scene = {}

local localPlayer = Players.LocalPlayer
local session: Session? = nil

local function reducedMotion(): boolean
	local ok, value = pcall(function(): any
		return (GuiService :: any).ReducedMotionEnabled
	end)
	return ok and value == true
end

function Scene.Busy(): string?
	local character = localPlayer.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local camera = Workspace.CurrentCamera
	if character == nil or humanoid == nil or humanoid.Health <= 0 or character:FindFirstChild("HumanoidRootPart") == nil then
		return "Dead"
	elseif Settings.VfxReduced(localPlayer) or reducedMotion() then
		return "Reduced"
	elseif not LoadingGate.IsDone(localPlayer) then
		return "Loading"
	elseif localPlayer:GetAttribute("RevealProtected") == true then
		return "Unbox"
	elseif camera == nil or camera.CameraType ~= Enum.CameraType.Custom then
		return "Camera"
	end
	return nil
end

-- Préparation ------------------------------------------------------------------------------------------------------

local function asset(folder: string, name: string): Instance
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local parent = if assets then assets:FindFirstChild(folder) else nil
	local found = if parent then parent:FindFirstChild(name) else nil
	assert(found, `{folder}/{name} absent`)
	return found
end

-- « HomeRunHitter », ou « NPC_Police:PoliceCatchScene » : une animation du modèle.
local function animationOf(name: string): Animation
	local model, own = string.match(name, "^(.-):(.+)$")
	local folder = if model then AnimPlayer.modelFolder(asset("Guards", model)) else AnimPlayer.playerFolder()
	local animation = AnimPlayer.findAnimation(folder, own or name)
	assert(animation, `animation {name} absente`)
	return animation
end

-- Rôles du film, avec leurs animations ; ceux de la vue de l'espace à part.
local function rolesOf(film: any): ({ [string]: { [string]: Animation } }, { [string]: Animation }?)
	local roles: { [string]: { [string]: Animation } } = {}
	local space: { [string]: Animation }? = nil
	for _, shot in film.Shots do
		for role, root in shot.Roots do
			local list: { [string]: Animation }
			if shot.Frame == "Space" then
				list = space or {}
				space = list
			else
				list = roles[role] or {}
				roles[role] = list
			end
			list[root.Animation] = animationOf(root.Animation)
		end
	end
	return roles, space
end

local function sourceOf(role: string, order: Order): Model
	local source: Instance? = nil
	if role == "Player" then
		source = localPlayer.Character
	elseif role == "Cop" then
		source = asset("Guards", Config.Cop)
	else
		source = if order.Other then order.Other.Character else nil
	end
	assert(source and source:IsA("Model"), `{role} absent`)
	return source
end

local function prepare(order: Order, current: Session)
	local film = current.Film
	local folder = current.Folder
	local roles, space = rolesOf(film)
	for role, animations in roles do
		current.People[role] = Cast.Person(sourceOf(role, order), folder, animations)
	end
	if space then
		current.View.FillSpace()
		local person = Cast.Person(sourceOf("Player", order), current.View.World, space)
		person.Model:ScaleTo(person.Model:GetScale() * Config.SpaceScale)
		person.Rise *= Config.SpaceScale
		current.Space = person
	end
	for role in roles do
		if role == "Hitter" or (role == "Player" and order.Scene == "HomeRunHitter") then
			Cast.Hold(current.People[role], asset("Tools", Config.Bat))
		end
	end
	for _, shot in film.Shots do
		for name in shot.Objects or {} do
			if current.Props[name] then
				continue
			end
			local prop: Cast.Prop? = nil
			if name == "StolenItem" then
				prop = if order.ItemId then Cast.Item(order.ItemId, folder, Config.ItemHeight) else nil
			elseif name == "Cage" then
				prop = Cast.Prop(Stage.Find("FX_CatchCage") :: Instance, folder)
			else -- SignPost, SignBoard
				local sign = Stage.Find("FX_HomeRunSign") :: any
				prop = Cast.Prop(sign[string.sub(name, 5)], folder)
			end
			if prop then
				current.Props[name] = prop
			end
		end
	end
end

local function loaded(current: Session): boolean
	for _, person in current.People do
		if not Cast.Loaded(person) then
			return false
		end
	end
	return current.Space == nil or Cast.Loaded(current.Space)
end

-- Fin ---------------------------------------------------------------------------------------------------------------

local function finish(current: Session, reason: string)
	if session ~= current then
		return
	end
	session = nil
	for _, link in current.Links do
		link:Disconnect()
	end
	local steps: { () -> () } = {
		function()
			RunService:UnbindFromRenderStep(CAMERA_STEP)
		end,
		function()
			RunService:UnbindFromRenderStep(WALK_STEP)
		end,
		function()
			if not current.Open then
				return
			end
			local camera = current.Camera
			camera:SetAttribute(FOV_BASE, nil)
			camera.FieldOfView = current.Fov
			if reason ~= "Camera" then -- sinon l'autre scène la tient : c'est elle qui la rend
				(Workspace.CurrentCamera or camera).CameraType = Enum.CameraType.Custom
			end
		end,
		function()
			HudMask.Pop(KEY)
		end,
		function()
			if current.Prompts ~= nil then
				ProximityPromptService.Enabled = current.Prompts
			end
		end,
		current.Cover.Restore,
		function()
			local pane = current.Pane
			if pane and current.PaneBefore and pane.Transparency == 1 then
				pane.Transparency = current.PaneBefore
			end
		end,
		function()
			if current.Hole then
				Hole.Repair(current.Hole)
			end
		end,
		current.View.Destroy,
		function()
			current.Folder:Destroy()
		end,
	}
	for _, step in steps do
		local ok, err = pcall(step :: any)
		if not ok then
			warn(`[Cutscene] fin de scène : {err}`)
		end
	end
	current.Done(reason)
end

-- Ouverture : la scène prend l'écran ---------------------------------------------------------------------------------

local function plotOf(player: Player?): Model?
	local index = if player then player:GetAttribute("PlotIndex") else nil
	for _, plot in CollectionService:GetTagged("PlayerPlot") do
		if index ~= nil and plot:GetAttribute("PlotIndex") == index and plot:IsA("Model") and plot:IsDescendantOf(Workspace) then
			return plot
		end
	end
	return nil
end

local function coverWorld(current: Session, mine: Model?, hit: Model?)
	local cover = current.Cover
	for _, player in Players:GetPlayers() do
		if player.Character then
			cover.Add(player.Character)
		end
		if player ~= localPlayer then
			table.insert(current.Links, player.CharacterAdded:Connect(cover.Add :: any))
		end
	end
	for _, name in MOVING_FOLDERS do
		local folder = Workspace:FindFirstChild(name)
		if folder then
			cover.Add(folder)
		end
	end
	for _, tag in MOVING_TAGS do
		for _, model in CollectionService:GetTagged(tag) do
			if model:IsDescendantOf(Workspace) then
				cover.Add(model)
			end
		end
	end
	local function coverDoor(plot: Model?)
		local door = if plot then plot:FindFirstChild("PlotDoor") else nil
		local window = if door then door:FindFirstChild("Window") else nil
		if window then
			cover.Add(window)
		end
	end
	coverDoor(mine)
	coverDoor(hit)
	if current.Order.Scene ~= "Police" then
		local noob = Workspace:FindFirstChild("ENV_Hub_InviteNoob", true)
		if noob then
			cover.Add(noob)
		end
		-- Le vrai coup a peut-être troué la même vitre : ses éclats et son verre givré ne sont pas dans la scène.
		local function coverGlass(folder: Instance)
			if folder.Name == GLASS_FOLDER then
				cover.Add(folder, function(piece: Instance): boolean
					return piece.Name == `GlassFrost_{if current.Pane then current.Pane.Name else "Pane_FL"}` or string.sub(piece.Name, 1, 11) == "GlassShard_"
				end)
			end
		end
		for _, child in Workspace:GetChildren() do
			coverGlass(child)
		end
		table.insert(current.Links, Workspace.ChildAdded:Connect(coverGlass))
	end
end

-- La vraie vitre est cachée par sa transparence, et non par LocalTransparencyModifier : GlassThrow/Hole s'en sert et remettrait 1.
local function coverPane(current: Session, plot: Model)
	local pane = Stage.PaneOf(plot)
	if LiveFeatures.On("HomeRunLastThief") then
		local first, t: number? = current.Film.Shots[1], nil
		local role = if first.Roots.Thief then "Thief" else "Player"
		pane = nil
		for _, shot in current.Film.Shots do
			if pane == nil and shot.Frame == "Pane" and not shot.SlideTo and shot.Roots[role] then
				pane, t = Stage.Crossing(plot, current.Frames.Pane, shot.Roots[role].Keys, math.max(shot.Start, HIT_FROM), shot.End)
			end
		end
		current.GlassAt = (t or 0) - GLASS_LEAD
	end
	if pane == nil then
		return
	end
	local copy = pane:Clone()
	copy:ClearAllChildren()
	copy.LocalTransparencyModifier = 0
	copy.Anchored = true
	copy.CanCollide = false
	copy.CanQuery = false
	copy.CanTouch = false
	copy.Parent = current.Folder
	current.Pane, current.PaneBefore, current.PaneCopy = pane, pane.Transparency, copy
	pane.Transparency = 1
end

local function open(current: Session)
	local camera = current.Camera
	current.Open = true
	current.Fov = camera.FieldOfView
	camera:SetAttribute(FOV_BASE, current.Fov)
	camera.CameraType = Enum.CameraType.Scriptable
	HudMask.Push(KEY, { KeepScreens = { WANTED }, Also = HeistFeel.NeverMask })
	current.Prompts = ProximityPromptService.Enabled
	ProximityPromptService.Enabled = false
	local mine = plotOf(localPlayer)
	local hit = if current.Order.Scene == "HomeRunVictim" then plotOf(current.Order.Other) else mine
	if current.Order.Scene ~= "Police" and hit then
		coverPane(current, hit)
	end
	coverWorld(current, mine, hit)
	local humanoid = current.Humanoid
	RunService:BindToRenderStep(WALK_STEP, Enum.RenderPriority.Input.Value + 2, function()
		humanoid:Move(Vector3.zero, false)
		humanoid.Jump = false
	end)
end

-- Une image ---------------------------------------------------------------------------------------------------------

local function shotAt(film: any, t: number): any
	local found = film.Shots[1]
	for _, shot in film.Shots do
		if t >= shot.Start then
			found = shot
		end
	end
	return found
end

local function frameOf(current: Session, shot: any, t: number): CFrame
	local frame = current.Frames[shot.Frame]
	if shot.SlideTo then
		local k = math.clamp((t - shot.Slide[1]) / (shot.Slide[2] - shot.Slide[1]), 0, 1)
		frame = frame:Lerp(current.Frames[shot.SlideTo], k * k * (3 - 2 * k))
	end
	return frame
end

-- Cette piste se voit-elle à `t` ? Pas avant sa première clé ; après la dernière, seulement si elle finit avec son plan.
local function shows(keys: { { number } }, shot: any, t: number): boolean
	local last = keys[#keys][1]
	return t >= keys[1][1] and (t <= last or last >= shot.End - ROOT_CLOSE)
end

local function faceAt(faces: any, t: number): (string, string, number)
	local from, to, since = faces[1][2], faces[1][2], faces[1][1]
	for index = 2, #faces do
		if t >= faces[index][1] then
			from, to, since = faces[index - 1][2], faces[index][2], faces[index][1]
		end
	end
	return from, to, math.clamp((t - since) / Config.FaceFrames, 0, 1)
end

local function valueAt(keys: { { number } }?, t: number): number
	if keys == nil or t < keys[1][1] then
		return 0
	end
	for index = #keys, 1, -1 do
		local key, nextKey = keys[index], keys[index + 1]
		if t >= key[1] then
			return if nextKey then key[2] + (nextKey[2] - key[2]) * (t - key[1]) / (nextKey[1] - key[1]) else key[2]
		end
	end
	return 0
end

local function fragment(part: BasePart, sites: { any }): { any }?
	return GeometryService:FragmentAsync(part, sites, { CollisionFidelity = Enum.CollisionFidelity.Box }) :: any
end

-- La vitre éclate là où le corps la passe.
local function breakGlass(current: Session, shot: any, frame: CFrame)
	local copy = current.PaneCopy
	if copy == nil or current.Hole ~= nil then
		return
	end
	local body = shot.Roots.Thief or shot.Roots.Player
	local point = frame * ((Data.Read(body.Keys, current.GlassAt + GLASS_LEAD) :: CFrame).Position + Vector3.new(0, 3, 0))
	local hole = Hole.Begin(copy, point, frame.LookVector, GlassThrow)
	current.Hole = hole
	local random = Random.new()
	task.spawn(Hole.Carve, hole, GlassThrow, fragment, current.Folder, function(): number
		return random:NextNumber()
	end)
end

-- L'étincelle dans le ciel, là où la personne disparaît (effet de Clément, facultatif).
local function spark(current: Session, at: Vector3)
	current.Spark = true
	local source = Stage.Find(Config.Spark)
	if source == nil then
		return
	end
	local copy = source:Clone()
	if copy:IsA("PVInstance") then
		copy:PivotTo(CFrame.new(at))
	end
	copy.Parent = current.Folder
	for _, emitter in copy:GetDescendants() do
		if emitter:IsA("ParticleEmitter") then
			local amount = emitter:GetAttribute("EmitCount")
			emitter:Emit(if type(amount) == "number" then amount else 1)
		end
	end
end

-- Vrai si un personnage visible occupe cette part de l'écran.
local function crowded(current: Session, x: number, y: number, width: number, height: number): boolean
	local camera = current.Camera
	local size = camera.ViewportSize
	for _, person in current.People do
		local at, visible = camera:WorldToViewportPoint(person.Root.Position)
		if visible and at.Z > 0 then
			local tall = 8 / (2 * at.Z * math.tan(math.rad(camera.FieldOfView) / 2)) -- 8 studs, bras levés compris
			local wide = tall * size.Y / size.X
			if math.abs(x - at.X / size.X) < (width + wide) / 2 and math.abs(y - at.Y / size.Y) < (height + tall) / 2 + width * 0.15 then
				return true
			end
		end
	end
	return false
end

-- Son vrai personnage prend la place de la copie, une fois ramené chez lui.
local function takeOver(current: Session, feet: CFrame)
	local root = current.Root
	if (root.Position - feet.Position).Magnitude > NEAR then
		return
	end
	local standing = feet * CFrame.new(0, current.Humanoid.HipHeight + root.Size.Y / 2, 0)
	current.Character:PivotTo(standing * root.CFrame:ToObjectSpace(current.Character:GetPivot()))
	root.AssemblyLinearVelocity = Vector3.zero
	current.Cover.Show(current.Character)
	current.Following = true
end

local function step(current: Session): string?
	local order, film = current.Order, current.Film
	local t = Workspace:GetServerTimeNow() - order.StartAt
	if current.Humanoid.Health <= 0 or localPlayer.Character ~= current.Character then
		return "Dead"
	elseif t < 0 then
		return nil
	elseif not current.Open then
		if not loaded(current) or t > Config.LateMax then
			return if t > Config.LateMax then "Late" else nil
		end
		local busy = Scene.Busy()
		if busy then
			return busy
		end
		if order.Scene == "Police" and not Stage.Loaded(order.Place) then
			local spare = Stage.Spot(Stage.Fallback())
			if spare == nil then
				return "Street"
			end
			current.Frames.Street = spare
		end
		open(current)
	end
	local camera = current.Camera
	local written = current.Written
	if Workspace.CurrentCamera ~= camera or camera.CameraType ~= Enum.CameraType.Scriptable
		or (written and (camera.CFrame.Position - written.Position).Magnitude > STOLEN) then
		return "Camera"
	elseif t >= film.Duration then
		return "End"
	end

	local shot = shotAt(film, t)
	local frame = frameOf(current, shot, t)
	local eye, fov = Data.Read(shot.Camera, t)
	local inSpace = shot.Frame == "Space"
	local clock = t - shot.Start

	if not current.Walking and t >= Config.Scenes[order.Scene].Control then
		current.Walking = true
		RunService:UnbindFromRenderStep(WALK_STEP)
	end

	local slide = Vector3.zero
	for role, person in current.People do
		local track = if inSpace then nil else shot.Roots[role]
		if track == nil or not shows(track.Keys, shot, t) then
			Cast.Away(person)
			continue
		end
		local feet = frame * (Data.Read(track.Keys, t) :: CFrame)
		if role == "Player" and current.Walking and order.Scene ~= "HomeRunHitter" then
			if not current.Following then
				takeOver(current, feet)
			end
			if current.Following then
				Cast.Away(person)
				local gone = current.Root.Position - feet.Position
				slide = Vector3.new(gone.X, 0, gone.Z)
				continue
			end
		end
		Cast.Pose(person, feet, track.Animation, track.From + clock)
	end
	for name, prop in current.Props do
		local keys = if shot.Objects then shot.Objects[name] else nil
		if keys == nil or not shows(keys, shot, t) then
			Cast.Away(prop)
			continue
		end
		local at, door = Data.Read(keys, t)
		Cast.Place(prop, frame * at, door)
	end

	local view = current.View
	view.ShowSpace(inSpace)
	if inSpace then
		local scaled = eye.Rotation + eye.Position * Config.SpaceWorld
		view.Camera.CFrame = scaled
		view.Camera.FieldOfView = fov
		local person, track = current.Space :: Cast.Person, shot.Roots.Player
		local key: CFrame = Data.Read(track.Keys, t)
		Cast.Pose(person, scaled * (key.Rotation + key.Position * Config.SpaceScale), track.Animation, track.From + clock)
	else
		camera.CFrame = frame * eye + slide
		camera.Focus = camera.CFrame * CFrame.new(0, 0, -20)
		camera.FieldOfView = fov
		current.Written = camera.CFrame
	end

	if shot.Face then
		local person = if inSpace then current.Space else current.People[shot.Face.Who]
		if person then
			Cast.Face(person, faceAt(shot.Face, t))
		end
	end
	view.White(valueAt(shot.White, t))
	local age: number? = nil
	for _, line in shot.SpeedLines or {} do
		if t >= line[1] and t < line[2] then
			age = t - line[1]
		end
	end
	view.Lines(age, function(x: number, y: number, width: number, height: number): boolean
		return crowded(current, x, y, width, height)
	end)

	if current.PaneCopy and t >= current.GlassAt and shot.Frame == "Pane" and not shot.SlideTo then
		breakGlass(current, shot, frame)
	end
	if order.Scene == "HomeRunHitter" and not current.Spark and t >= Config.SparkAt then
		local keys = shot.Roots.Thief.Keys
		spark(current, (frame * (Data.Read(keys, keys[#keys][1]) :: CFrame)).Position)
	end
	return nil
end

-- API ---------------------------------------------------------------------------------------------------------------

function Scene.IsPlaying(): boolean
	return session ~= nil
end

function Scene.Stop(id: number, reason: string)
	if session and session.Order.Id == id then
		finish(session, reason)
	end
end

function Scene.Play(order: Order, done: (reason: string) -> ())
	local film = Data[order.Scene]
	local ready = Stage.Assets(if order.Scene == "Police" then "Police" else "HomeRun") ~= nil
	local busy = Scene.Busy()
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	if session ~= nil or film == nil or not ready or playerGui == nil or busy then
		done(busy or (if session ~= nil then "Playing" else "Missing"))
		return
	end
	local character = localPlayer.Character :: Model
	local view = Overlay.new(playerGui, HudDevice.Kind() == "Phone")
	local folder = Instance.new("Folder")
	folder.Name = "_Cutscene"
	folder.Parent = Workspace
	local current: Session = {
		Order = order,
		Film = film,
		Folder = folder,
		View = view,
		Frames = {
			Pane = order.Place,
			Street = order.Place,
			Shop = order.Home,
			Avenue = Stage.Avenue(order.Place.Y),
			Space = CFrame.identity,
		},
		People = {},
		Space = nil,
		Props = {},
		Cover = Hide.new(),
		Character = character,
		Root = character:FindFirstChild("HumanoidRootPart") :: BasePart,
		Humanoid = character:FindFirstChildOfClass("Humanoid") :: Humanoid,
		Camera = Workspace.CurrentCamera :: Camera,
		Fov = 70,
		Links = {},
		Open = false,
		Walking = false,
		Following = false,
		Written = nil,
		Prompts = nil,
		Pane = nil,
		PaneBefore = nil,
		PaneCopy = nil,
		GlassAt = Config.GlassAt,
		Hole = nil,
		Spark = false,
		Done = done,
	}
	session = current
	local function stop(why: string): (...any) -> ()
		return function()
			finish(current, why)
		end
	end
	local ok, err = pcall(function()
		prepare(order, current)
		local links = current.Links
		table.insert(links, current.Humanoid.Died:Connect(stop("Dead")))
		table.insert(links, localPlayer.CharacterRemoving:Connect(stop("Dead")))
		-- Une caisse qui s'ouvre toute seule (achat, cadeau) : la caméra est rendue avant qu'elle la prenne.
		table.insert(links, localPlayer:GetAttributeChangedSignal("RevealProtected"):Connect(stop("Unbox")))
		RunService:BindToRenderStep(CAMERA_STEP, Enum.RenderPriority.Camera.Value + 2, function()
			local fine, why = pcall(step, current)
			if not fine then
				warn(`[Cutscene] scène arrêtée : {why}`)
				finish(current, "Error")
			elseif why then
				finish(current, why)
			end
		end)
	end)
	if not ok then
		warn(`[Cutscene] scène pas lancée : {err}`)
		finish(current, "Error")
		return
	end
	-- Filet : images arrêtées (fenêtre du jeu réduite), tout est rendu quand même.
	task.delay(math.max(order.StartAt - Workspace:GetServerTimeNow(), 0) + film.Duration + Config.EndMargin, stop("End"))
end

return Scene
