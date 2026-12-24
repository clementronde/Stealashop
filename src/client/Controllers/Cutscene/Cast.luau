--!strict
-- Cutscene/Cast (client ; L-982) : les copies locales d'une scène : personnages (avatars des joueurs, policier), leurs animations et
-- visages, la batte, l'objet volé, l'enseigne, la cage. Rien ne touche aux vrais personnages. Module d'aide de Cutscene/Scene.
--   - Personnage : racine ancrée, posée à chaque image par la scène ; l'animation ne porte que le corps, lue à l'heure de la scène
--     (vitesse 0, TimePosition), jamais laissée à elle-même. La personne frappée est copiée pendant son vol : les articulations que
--     le ragdoll a coupées sont rallumées et ses attaches retirées, sur la copie.
--   - Visage : Scared et Sad sont les images de Clément posées sur l'avant de la tête ; Own, le visage du joueur.
--   - Tout est créé dans le dossier donné : le détruire retire tout.
--
-- API :
--   Cast.Person(source, folder, animations) -> Person      animations : { [nom] = Animation } ; erreur si une articulation manque
--   Cast.Loaded(person) -> boolean                         toutes ses animations sont arrivées
--   Cast.Pose(person, feet, name, time) · Cast.Face(person, from, to, k) · Cast.Hold(person, tool)
--   Cast.Prop(source, folder) -> Prop · Cast.Item(itemId, folder, height) -> Prop? · Cast.Place(prop, at, door?)
--   Cast.Away(thing)                                       hors de la vue, jusqu'au prochain Pose ou Place

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Items = require(Shared:WaitForChild("Config"):WaitForChild("Items"))
local Stage = require(Shared:WaitForChild("Cutscene"):WaitForChild("Stage"))

export type Person = {
	Model: Model,
	Root: BasePart,
	Rise: number, -- de la racine aux pieds
	Tracks: { [string]: AnimationTrack },
	Playing: AnimationTrack?,
	Own: { [Decal]: number }, -- visage du joueur, et sa transparence
	Faces: { [string]: Decal },
}
export type Prop = { Model: PVInstance, Offset: CFrame, Door: PVInstance?, DoorRest: CFrame }

local KEPT = { "BasePart", "Accoutrement", "Clothing", "ShirtGraphic", "BodyColors", "CharacterMesh", "Humanoid" }
local REMOVED = { "LuaSourceContainer", "Sound", "LayerCollector", "Highlight", "ProximityPrompt", "ForceField", "ParticleEmitter", "Trail", "Beam", "Fire", "Smoke", "Sparkles", "Light" }
local CARRIED = "CarryVisual" -- objet porté (CarryService), s'il est dans le personnage
local FACES = { "Scared", "Sad" }
local AWAY = CFrame.new(0, 2000, 0)

local Cast = {}

local function isAny(instance: Instance, classes: { string }): boolean
	for _, class in classes do
		if instance:IsA(class) then
			return true
		end
	end
	return false
end

-- Ni script, ni son, ni effet, ni tag ; rien ne heurte ni n'est vu par un rayon.
local function inert(root: Instance)
	local all = root:GetDescendants()
	table.insert(all, root)
	for _, instance in all do
		if instance ~= root and isAny(instance, REMOVED) then
			instance:Destroy()
			continue
		end
		for _, tag in CollectionService:GetTags(instance) do
			CollectionService:RemoveTag(instance, tag)
		end
		if instance:IsA("BasePart") then
			instance.CanCollide = false
			instance.CanTouch = false
			instance.CanQuery = false
		end
	end
end

-- Les attaches d'un ragdoll (Shared/Ragdoll : une BallSocketConstraint et ses deux Attachment du même nom) s'en vont, les
-- articulations se rallument.
local function mend(model: Model)
	for _, instance in model:GetDescendants() do
		if instance:IsA("BallSocketConstraint") then
			local a, b = instance.Attachment0, instance.Attachment1
			if a ~= nil and a.Name == instance.Name then
				a:Destroy()
				if b ~= nil and b.Name == instance.Name then
					b:Destroy()
				end
				instance:Destroy()
			end
		elseif instance:IsA("Motor6D") then
			instance.Enabled = true
		elseif instance:IsA("AnimationConstraint") then
			instance.Enabled = true
		end
	end
end

local function decalFrom(source: Instance): Decal
	local decal: Decal
	if source:IsA("Decal") then
		decal = source:Clone()
	else
		decal = Instance.new("Decal")
		decal.Texture = if source:IsA("ImageLabel") then source.Image elseif source:IsA("StringValue") then source.Value else ""
	end
	decal.Face = Enum.NormalId.Front
	decal.Transparency = 1
	return decal
end

function Cast.Person(source: Model, folder: Instance, animations: { [string]: Animation }): Person
	local archivable = source.Archivable
	source.Archivable = true -- un personnage ne se copie pas sinon
	local copy: Model? = source:Clone()
	source.Archivable = archivable
	assert(copy, "personnage pas copié")
	for _, child in copy:GetChildren() do
		if child.Name == CARRIED or not isAny(child, KEPT) then
			child:Destroy()
		end
	end
	inert(copy)
	mend(copy)
	local root, humanoid = copy:FindFirstChild("HumanoidRootPart"), copy:FindFirstChildOfClass("Humanoid")
	assert(root and root:IsA("BasePart") and humanoid, "personnage incomplet")
	for _, part in copy:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = part == root
			part.LocalTransparencyModifier = 0
		end
	end
	root.Transparency = 1
	copy.PrimaryPart = root
	humanoid.EvaluateStateMachine = false
	humanoid.PlatformStand = false
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	local person: Person = {
		Model = copy,
		Root = root,
		Rise = humanoid.HipHeight + root.Size.Y / 2,
		Tracks = {},
		Playing = nil,
		Own = {},
		Faces = {},
	}
	local head = copy:FindFirstChild("Head")
	if head then
		for _, child in head:GetChildren() do
			if child:IsA("Decal") then
				person.Own[child] = child.Transparency
			end
		end
		for _, name in FACES do
			local image = Stage.Find("Face" .. name)
			if image then
				local decal = decalFrom(image)
				decal.Name = "Face" .. name
				decal.Parent = head
				person.Faces[name] = decal
			end
		end
	end
	root.CFrame = AWAY
	copy.Name = "CutscenePerson"
	copy.Parent = folder
	local animator = humanoid:FindFirstChildOfClass("Animator")
	if animator == nil then
		local made = Instance.new("Animator")
		made.Parent = humanoid
		animator = made
	end
	for _, track in (animator :: Animator):GetPlayingAnimationTracks() do
		track:Stop(0)
	end
	for name, animation in animations do
		local track = (animator :: Animator):LoadAnimation(animation)
		person.Tracks[name] = track
	end
	return person
end

function Cast.Loaded(person: Person): boolean
	for _, track in person.Tracks do
		if track.Length <= 0 then
			return false
		end
	end
	return true
end

-- `feet` : les pieds de la racine, et son sens.
function Cast.Pose(person: Person, feet: CFrame, name: string, time: number)
	person.Root.CFrame = feet * CFrame.new(0, person.Rise, 0)
	local track = person.Tracks[name]
	if person.Playing ~= track then
		if person.Playing then
			person.Playing:Stop(0)
		end
		person.Playing = track
		track:Play(0, 1, 0)
	end
	track.TimePosition = math.clamp(time, 0, math.max(track.Length - 0.001, 0))
end

-- Du visage `from` au visage `to`, à la part `k`.
function Cast.Face(person: Person, from: string, to: string, k: number)
	local function weight(name: string): number
		return math.max(if name == to then k else 0, if name == from then 1 - k else 0)
	end
	for name, decal in person.Faces do
		decal.Transparency = 1 - weight(name)
	end
	for decal, before in person.Own do
		decal.Transparency = 1 - (1 - before) * weight("Own")
	end
end

-- L'outil dans la main droite, à sa prise d'aujourd'hui (Tool.Grip).
function Cast.Hold(person: Person, tool: Instance)
	local hand = person.Model:FindFirstChild("RightHand")
	local copy = tool:Clone()
	inert(copy)
	local handle = copy:FindFirstChild("Handle", true)
	assert(hand and hand:IsA("BasePart") and handle and handle:IsA("BasePart"), "batte ou main absente")
	local grip = hand:FindFirstChild("RightGripAttachment")
	local holder = Instance.new("Model") -- pas un Tool : le Humanoid ne s'en occupe pas
	holder.Name = "Bat"
	for _, child in copy:GetChildren() do
		child.Parent = holder
	end
	for _, part in holder:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = false
			part.Massless = true
		end
	end
	local weld = Instance.new("Weld")
	weld.Part0, weld.Part1 = hand, handle
	weld.C0 = if grip and grip:IsA("Attachment") then grip.CFrame else CFrame.new(0, -hand.Size.Y / 2, 0) * CFrame.Angles(-math.pi / 2, 0, 0)
	weld.C1 = if tool:IsA("Tool") then tool.Grip else CFrame.identity
	weld.Parent = handle
	holder.Parent = person.Model
	copy:Destroy()
end

local function anchored(source: Instance, folder: Instance): PVInstance
	local copy: Instance? = source:Clone()
	assert(copy and copy:IsA("PVInstance"), `{source.Name} : pas un modèle copiable`)
	inert(copy)
	local all = copy:GetDescendants()
	table.insert(all, copy)
	for _, part in all do
		if part:IsA("BasePart") then
			part.Anchored = true
		end
	end
	copy.Parent = folder
	return copy
end

function Cast.Prop(source: Instance, folder: Instance): Prop
	local copy = anchored(source, folder)
	local door = copy:FindFirstChild("Door")
	local prop: Prop = {
		Model = copy,
		Offset = CFrame.identity,
		Door = if door and door:IsA("PVInstance") then door else nil,
		DoorRest = if door and door:IsA("PVInstance") then copy:GetPivot():ToObjectSpace(door:GetPivot()) else CFrame.identity,
	}
	copy:PivotTo(AWAY)
	return prop
end

-- L'objet volé, à `height` studs de haut ; sa place est le milieu de son dessous.
function Cast.Item(itemId: string, folder: Instance, height: number): Prop?
	local def = Items.ById[itemId]
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local items = if assets then assets:FindFirstChild("Items") else nil
	local template = if items and def then items:FindFirstChild(def.Asset, true) else nil
	if template == nil or not template:IsA("PVInstance") then
		return nil
	end
	local copy = anchored(template, folder)
	local model: Model
	if copy:IsA("Model") then
		model = copy
	else
		model = Instance.new("Model")
		model.Parent = folder
		copy.Parent = model
		model.PrimaryPart = copy :: BasePart
	end
	local function box(): (Vector3, Vector3)
		local pivot = model:GetPivot()
		local low: Vector3, high: Vector3 = Vector3.one * math.huge, Vector3.one * -math.huge
		for _, part in model:GetDescendants() do
			if part:IsA("BasePart") then
				local at, half = pivot:ToObjectSpace(part.CFrame), part.Size / 2
				for _, x in { -1, 1 } do
					for _, y in { -1, 1 } do
						for _, z in { -1, 1 } do
							local corner = at * Vector3.new(half.X * x, half.Y * y, half.Z * z)
							low = low:Min(corner)
							high = high:Max(corner)
						end
					end
				end
			end
		end
		return low, high
	end
	local low, high = box()
	if high.Y - low.Y < 1e-3 or high.Y == -math.huge then
		model:Destroy()
		return nil
	end
	model:ScaleTo(model:GetScale() * height / (high.Y - low.Y))
	local bottom, top = box()
	local prop: Prop = {
		Model = model,
		Offset = CFrame.new(-(bottom.X + top.X) / 2, -bottom.Y, -(bottom.Z + top.Z) / 2),
		Door = nil,
		DoorRest = CFrame.identity,
	}
	model:PivotTo(AWAY)
	return prop
end

-- `door` : ouverture de la porte de la cage, en degrés, autour de son pivot.
function Cast.Place(prop: Prop, at: CFrame, door: number?)
	local pivot = at * prop.Offset
	prop.Model:PivotTo(pivot)
	if prop.Door and door then
		prop.Door:PivotTo(pivot * prop.DoorRest * CFrame.Angles(0, math.rad(door), 0))
	end
end

function Cast.Away(thing: Person | Prop)
	local person = thing :: any
	if person.Root then
		(person :: Person).Root.CFrame = AWAY
	else
		(thing :: Prop).Model:PivotTo(AWAY)
	end
end

return Cast
