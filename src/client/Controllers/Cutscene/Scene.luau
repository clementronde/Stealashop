--!strict
-- Cutscene/Scene (client ; L-982) : joue une des trois vues de Clément (HomeRunHitter, HomeRunVictim, Police) : Shared/Cutscene/Data
-- donne chaque image (caméra, places, porte de la cage, voile, visages, traits), à l'heure du serveur. Lancée par
-- CutsceneController. Copies : Cutscene/Cast ; interface : Cutscene/Overlay ; ce qui est caché : Cutscene/Hide ; vitre : le trou du
-- jeu (GlassThrow/Hole), sur une copie de Pane_FL ; sons : Shared/Cutscene/Sounds (L-1057).
--
-- Déroulé
--   - Préparation dès le message, sans rien montrer : copies des personnages, animations, modèles. Un manque, une erreur ou un joueur
--     occupé : rien n'a été pris, le serveur l'apprend et reprend la suite d'aujourd'hui.
--   - L-1050 point 3 (Features.HomeRunLastThief) : le repère Pane arrive à l'endroit réel du coup. La vitre qui éclate est celle que le
--     corps traverse là (Stage.Crossing), quand il la traverse ; aucune sur son trajet (dehors, par la porte) : rien n'éclate.
--   - Film court du home run (L-1050 point 3, Clément 25/12 ; Features.HomeRunShort) : Shared/Cutscene/Plan calcule le film à la place
--     réelle des deux joueurs, une seule fois, à l'image qui suit la préparation. t = 0 est le clic du frappeur, daté chez lui ; la personne frappée
--     commence à l'Impact. Chacun part à la réception, sans attendre l'autre, et jamais plus de LateMax s après le coup du serveur ; l'éjecté finit par ses plans « rue », « terre » et
--     « base » de Data, inchangés, avancés de Plan.AnimFrom s. Fumée et pièces : Cutscene/Effects.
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
local ShopGlass = require(Shared:WaitForChild("ShopGlass"))
local AnimPlayer = require(Shared:WaitForChild("Anim"):WaitForChild("AnimPlayer"))
local LoadingGate = require(Shared:WaitForChild("LoadingGate"))
local Data = require(Shared:WaitForChild("Cutscene"):WaitForChild("Data")) :: any
local Plan = require(Shared:WaitForChild("Cutscene"):WaitForChild("Plan"))
local Sounds = require(Shared:WaitForChild("Cutscene"):WaitForChild("Sounds"))
local Stage = require(Shared:WaitForChild("Cutscene"):WaitForChild("Stage"))
local Controllers = script.Parent.Parent
local Hole = require(Controllers:WaitForChild("GlassThrow"):WaitForChild("Hole"))
local HudDevice = require(Controllers:WaitForChild("UI"):WaitForChild("HudDevice"))
local HudMask = require(Controllers:WaitForChild("UI"):WaitForChild("HudMask"))
local Cast = require(script.Parent:WaitForChild("Cast"))
local Effects = require(script.Parent:WaitForChild("Effects"))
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
local NOOB = "ENV_Hub_InviteNoob"
local HIT_FROM = 2.9 -- s : après l'impact, le corps ne fait plus que partir
local GLASS_LEAD = 0.05 -- s : comme dans le film (Glass à 3,5 s, vitre passée à 3,55 s)
local ROOT_CLOSE = 0.06 -- s : une piste finie juste avant la fin de son plan tient jusqu'au bout
local CHEST = Vector3.new(0, 3, 0) -- film court : le rayon qui trouve la vitre ou le mur part de là, au-dessus des pieds
local SEE = 60 -- studs : sa portée

export type Order = {
	Id: number,
	Scene: string,
	StartAt: number, -- heure serveur
	Other: Player?,
	Place: CFrame, -- repère Pane (home run) ou Street (police)
	Home: CFrame, -- repère Shop de ce joueur
	ItemId: string?,
	-- Film court. Place : les pieds de la personne frappée, -Z dans le sens du coup ; Home, chez le frappeur : ses pieds et son regard ;
	-- SwungAt : os.clock de son dernier clic.
	Short: boolean?,
	SwungAt: number?,
}
-- Le film court, calculé une seule fois.
type Short = {
	Made: Plan.Made,
	Sight: Stage.Sight,
	Phone: boolean,
	Puffs: { Plan.Puff },
	NextPuff: number,
	Pane: BasePart?, -- la vitre qu'il traverse
	Wall: Color3, -- la couleur du mur qu'il traverse
	Catch: any, -- clés de l'objet qui retombe dans la main
	Eye: CFrame?, -- caméra du retour
	Fov: number,
}
type Session = {
	Order: Order,
	Film: any, -- Data[Order.Scene]
	Duration: number,
	Control: number, -- « main rendue »
	ZeroAt: number, -- film court : os.clock de t = 0
	Short: Short?,
	Folder: Folder,
	View: Overlay.View,
	Sounds: Sounds.Track,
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

local function plotOf(player: Player?): Model?
	local index = if player then player:GetAttribute("PlotIndex") else nil
	for _, plot in CollectionService:GetTagged("PlayerPlot") do
		if index ~= nil and plot:GetAttribute("PlotIndex") == index and plot:IsA("Model") and plot:IsDescendantOf(Workspace) then
			return plot
		end
	end
	return nil
end

-- Ce que la map décide : le sens de l'envol, la vitre ou le mur, les caméras. Ce que la scène cache ne gêne pas.
local function shortOf(order: Order, folder: Folder): Short
	local hidden: { Instance } = { folder }
	local function hide(instance: Instance?)
		if instance then
			table.insert(hidden, instance)
		end
	end
	for _, tag in MOVING_TAGS do
		for _, model in CollectionService:GetTagged(tag) do
			hide(model)
		end
	end
	hide(Workspace:FindFirstChild(GLASS_FOLDER))
	hide(Workspace:FindFirstChild(NOOB, true))
	for _, player in { localPlayer, order.Other :: Player } do
		local plot = plotOf(player)
		hide(if plot then plot:FindFirstChild("PlotDoor") else nil)
	end
	local struck, way = order.Place.Position, order.Place.LookVector
	local sight = Stage.Sight(hidden, struck)
	local made: Plan.Made
	if order.Scene == "HomeRunHitter" then
		made = Plan.New(order.Home.Position, struck, order.Home.LookVector, sight)
	else -- commence à l'Impact : le pas du frappeur est fait, seul le sens du coup compte
		made = Plan.New(struck - way * Plan.Reach, struck, way, sight)
	end
	local touched = if made.Kind == "Open" then nil else sight(struck + CHEST, made.Frame.LookVector * SEE)
	local catch: any = nil
	for _, shot in Data.HomeRunHitter.Shots do
		if shot.Id == "loin" then
			catch = shot.Objects.StolenItem
		end
	end
	local phone = HudDevice.Kind() == "Phone"
	Effects.Load(phone)
	return {
		Made = made,
		Sight = sight,
		Phone = phone,
		Puffs = Plan.Smoke(made, phone),
		NextPuff = 1,
		Pane = if touched and made.Kind == "Glass" then touched.Part else nil,
		Wall = if touched then touched.Part.Color else Color3.new(1, 1, 1),
		Catch = catch,
		Eye = nil,
		Fov = 0,
	}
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
		function()
			current.Sounds.Stop(reason ~= "End")
		end,
		Effects.Clear,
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
		local noob = Workspace:FindFirstChild(NOOB, true)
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
	local short = current.Short
	if short then
		pane = short.Pane
	elseif LiveFeatures.On("HomeRunLastThief") then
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
	current.Pane, current.PaneCopy = pane, copy
	if string.sub(pane.Name, 1, #ShopGlass.NamePrefix) ~= ShopGlass.NamePrefix then
		current.Cover.Add(pane) -- vitrine d'un magasin : le jeu change lui-même sa transparence quand elle casse
		return
	end
	current.PaneBefore = pane.Transparency
	pane.Transparency = 1
end

local function open(current: Session)
	local camera = current.Camera
	current.Open = true
	current.Fov = camera.FieldOfView
	if current.Short then -- un retour de poursuite peut encore la faire varier : la rendre là la figerait
		local pending = camera:GetAttribute(FOV_BASE)
		current.Fov = if type(pending) == "number" then pending else Config.Short.RestFov
	end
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

-- La vitre éclate là où le corps la passe (`point`), dans le sens de son vol.
local function breakGlass(current: Session, point: Vector3, direction: Vector3)
	local copy = current.PaneCopy
	if copy == nil or current.Hole ~= nil then
		return
	end
	local hole = Hole.Begin(copy, point, direction, GlassThrow)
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

-- L'objet volé du film court : sur la tête du voleur, lâché au départ, puis dans la main du frappeur. nil : on ne le voit pas.
local function stolenAt(short: Short, struck: Cast.Person, t: number): CFrame?
	local made, times, item = short.Made, Plan.Times, Config.Short.Item
	if t >= times.Back then
		local key: CFrame = Data.Read(short.Catch, Plan.BackAnimFrom + t - times.Back)
		return Plan.Hitter(made, t) * Config.Short.ItemCatch * key
	elseif t >= times.Spark then
		return nil
	elseif t >= times.Launch then
		local x = t - times.Launch
		local feet = Plan.Victim(made, times.Launch)
		local rise = Vector3.new(0, item.Lift + item.Up * x - item.Fall * x * x, 0)
		return feet.Rotation * CFrame.Angles(0, math.rad(item.Spin * x), 0) + feet.Position + rise - made.Face.LookVector * (item.Back * x)
	end
	local head = struck.Model:FindFirstChild("Head")
	if head == nil or not head:IsA("BasePart") then
		return nil
	end
	return Plan.Victim(made, t).Rotation + head.Position + Vector3.new(0, head.Size.Y / 2, 0)
end

-- Une image du film court, du clic à la fin chez le frappeur, jusqu'au plan « rue » chez l'éjecté.
local function drawShort(current: Session, short: Short, t: number)
	local made, times = short.Made, Plan.Times
	local seen = current.Order.Scene == "HomeRunHitter"
	local hitter = current.People[if seen then "Player" else "Hitter"]
	local struck = current.People[if seen then "Thief" else "Player"]
	local back = t >= times.Back

	Cast.Pose(hitter, Plan.Hitter(made, t), "HomeRunHitter", if back then Plan.BackAnimFrom + t - times.Back else Plan.AnimFrom + t)
	if t < times.Spark then
		Cast.Pose(struck, Plan.Victim(made, t), if seen then "HomeRunThiefSeen" else "HomeRunVictim", Plan.AnimFrom + t)
		Cast.Face(struck, "Scared", "Scared", 1)
	else
		Cast.Away(struck)
	end
	local item = current.Props.StolenItem
	if item then
		local at = stolenAt(short, struck, t)
		if at then
			Cast.Place(item, at)
		else
			Cast.Away(item)
		end
	end

	while short.NextPuff <= #short.Puffs and short.Puffs[short.NextPuff].At <= t do
		local puff = short.Puffs[short.NextPuff]
		short.NextPuff += 1
		Effects.Emit(puff.Kind, puff.Where, puff.Count)
	end
	local eye: CFrame, fov: number
	if back then
		if short.Eye == nil then
			short.Eye, short.Fov = Plan.Back(made, short.Sight)
			Effects.Clear()
		end
		eye, fov = short.Eye :: CFrame, short.Fov
	else
		eye, fov = Plan.Camera(made, t)
	end
	local camera = current.Camera
	camera.CFrame = eye
	camera.Focus = eye * CFrame.new(0, 0, -20)
	camera.FieldOfView = fov
	current.Written = eye
	Effects.Show(Plan.Chips(made, t, eye.Position, short.Phone), short.Wall)

	local lines = Config.Short.SpeedLines
	current.View.Lines(if t >= lines[1] and t < lines[2] then t - lines[1] else nil, function(x: number, y: number, width: number, height: number): boolean
		return crowded(current, x, y, width, height)
	end)
	if made.Pass and made.Wall and t >= made.Pass then
		local rise = Plan.Feet(made, made.Pass).Y - made.Frame.Position.Y
		breakGlass(current, (made.Frame * CFrame.new(0, CHEST.Y + rise, -made.Wall)).Position, made.Frame.LookVector)
	end
end

local function step(current: Session): string?
	local order, film, short = current.Order, current.Film, current.Short
	local t = if order.Short then os.clock() - current.ZeroAt else Workspace:GetServerTimeNow() - order.StartAt
	if current.Humanoid.Health <= 0 or localPlayer.Character ~= current.Character then
		return "Dead"
	elseif t < 0 then
		return nil
	elseif not current.Open then
		local late = Workspace:GetServerTimeNow() - order.StartAt > Config.LateMax
		if order.Short and short == nil and not late then
			current.Short = shortOf(order, current.Folder) -- une image après les copies : pas les deux calculs dans la même
			return nil
		end
		if not loaded(current) or late then
			return if late then "Late" else nil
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
		if short and t > Config.Short.LastStart then
			current.ZeroAt += t - Config.Short.LastStart
			t = Config.Short.LastStart
		end
	end
	local camera = current.Camera
	local written = current.Written
	if Workspace.CurrentCamera ~= camera or camera.CameraType ~= Enum.CameraType.Scriptable
		or (written and (camera.CFrame.Position - written.Position).Magnitude > STOLEN) then
		return "Camera"
	elseif t >= current.Duration then
		return "End"
	end
	if not current.Walking and t >= current.Control then
		current.Walking = true
		RunService:UnbindFromRenderStep(WALK_STEP)
	end
	local pass = if short and short.Made.Pass then short.Made.Pass + Plan.AnimFrom else nil
	current.Sounds.Step(if short then t + Plan.AnimFrom else t, pass, short ~= nil and short.Made.Kind == "Glass")
	if short then
		local later = t + Plan.AnimFrom
		if order.Scene == "HomeRunHitter" or shotAt(film, later).Frame == "Pane" then
			drawShort(current, short, t)
			return nil
		end
		Effects.Clear()
		t = later -- le reste du film : les plans de Clément, à leur heure dans Data
	end

	local shot = shotAt(film, t)
	local frame = frameOf(current, shot, t)
	local eye, fov = Data.Read(shot.Camera, t)
	local inSpace = shot.Frame == "Space"
	local clock = t - shot.Start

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
		if name == "Cage" and door then
			current.Sounds.Door(door)
		end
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
		local body = shot.Roots.Thief or shot.Roots.Player
		local at: CFrame = Data.Read(body.Keys, current.GlassAt + GLASS_LEAD)
		current.Sounds.Glass()
		breakGlass(current, frame * (at.Position + Vector3.new(0, 3, 0)), frame.LookVector)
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
	local receivedAt = os.clock()
	local duration, control: number = film.Duration, Config.Scenes[order.Scene].Control
	local zeroAt = receivedAt - Plan.Times.Impact
	if order.Short then
		local times = Config.Short.Scenes[order.Scene]
		duration, control = times.Duration, times.Control
		if order.Scene == "HomeRunHitter" then
			-- Jamais après l'arrivée de son coup au serveur : un second clic entre-temps ferait durer le film plus que la protection.
			local since = Workspace:GetServerTimeNow() - order.StartAt - Plan.Times.Impact
			zeroAt = math.min(order.SwungAt or math.huge, receivedAt - since)
			if order.ItemId == nil then
				duration, control = Config.Short.NoItem, Config.Short.NoItem
			end
		end
	end
	local view = Overlay.new(playerGui, HudDevice.Kind() == "Phone")
	local folder = Instance.new("Folder")
	folder.Name = "_Cutscene"
	folder.Parent = Workspace
	local roots: { Instance } = {}
	for _, player in { localPlayer, order.Other :: Player } do
		local root = if player.Character then player.Character:FindFirstChild("HumanoidRootPart") else nil
		if root then
			table.insert(roots, root)
		end
	end
	local current: Session = {
		Order = order,
		Film = film,
		Duration = duration,
		Control = control,
		ZeroAt = zeroAt,
		Short = nil,
		Folder = folder,
		View = view,
		Sounds = Sounds.new(order.Scene, roots),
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
	local start = if order.Short then Config.LateMax else math.max(order.StartAt - Workspace:GetServerTimeNow(), 0)
	task.delay(start + duration + Config.EndMargin, stop("End"))
end

return Scene
