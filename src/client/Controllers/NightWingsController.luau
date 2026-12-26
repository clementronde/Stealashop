--!strict
-- NightWingsController (client, L-1043 ; Features.NightWings, avec NightQuests, lus au chargement) : les ailes de chauve-souris de Clément
-- au dos de chaque joueur qui a gagné 2 nuits (Config/NightQuests.Has, attribut répliqué NightsSurvived). Chacun les pose chez lui, sur
-- lui et sur les autres : rien n'est envoyé. Notice : docs/claude/notes/2026-12-26_ailes_nuit.md ; réglages : Config/NightQuests.Wings.
--   Posées : copie du modèle dans le personnage, soudée à UpperTorso, sans collision, masse, contact ni requête. Dans le personnage
--     exprès : ce qui le cache (Invisible, ouverture d'un colis, scènes, première personne) les cache aussi. Archivable = false : une
--     copie du personnage (Cutscene/Cast, UI/PlayerView) n'en a pas. Refaites à la réapparition, ou si le buste change de pièce ou de
--     taille ; absentes sous un déguisement (cabine d'essayage), qu'elles trahiraient.
--   Mouvement : angles() et transforms() sont le module de Clément, tel quel. Loin ou hors de l'écran : rien n'est calculé, elles restent
--     figées. VISUAL EFFECTS sur OFF ou ULTRA PERFORMANCE : gardées, immobiles, à demi repliées (V0).
--   Accessoires de dos : transparents chez ce client tant que les ailes sont là, puis rendus.
--
-- API (bancs) : NightWingsController.Worn(player) -> Model?     ses ailes, chez ce client

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
local Disguise = require(Config:WaitForChild("Disguise"))
local NightQuests = require(Config:WaitForChild("NightQuests"))
local Settings = require(Config:WaitForChild("Settings"))

local WINGS = NightQuests.Wings
local TORSO = "UpperTorso"
local TRAINING_ATTRIBUTE = "TrainingMachine" -- TrainingService : il court sur place, sur le tapis
local SIDES = { [1] = "D", [-1] = "G" }

type Side = { [string]: Motor6D } -- « A » à « D »
type Wings = {
	character: Model,
	torso: BasePart,
	size: Vector3,
	copy: Model,
	sides: { [number]: Side }, -- 1 : aile droite, -1 : gauche
	course: number,
	still: boolean, -- immobiles (VISUAL EFFECTS sur OFF)
	hidden: { [Instance]: number }, -- accessoires de dos : pièce ou image cachée -> sa transparence d'avant
}

local NightWingsController = {}

local worn: { [Player]: Wings } = {}
local reduced = false

-- AILES DE NUIT, mouvement (Clément). ANGLES(t, course) rend cinq angles en degres ; course va de 0 (a l'arret) a 1 (il court).
local sin, rad = math.sin, math.rad
local function angles(t: number, course: number)
	local r, c = 1.3 * t, 7.5 * t
	local function m(a: number, b: number) return a + (b - a) * course end
	return m(60 + 2.5 * sin(r + 0), 52 + -10 * sin(c + 0)), m(-14 + 1.5 * sin(r + 0.6), -3 + 8 * sin(c + 0.8)), m(34 + 3 * sin(r + 0), 10 + 12 * sin(c + -0.6)), m(-58 + -4 * sin(r + 0), -18 + -18 * sin(c + -0.6)), m(32 + 3 * sin(r + 0), 8 + 16 * sin(c + -1.1))
end
-- Transform de chaque Motor6D ; cote = 1 pour l'aile droite (…D), -1 pour la gauche (…G)
local function transforms(t: number, course: number, cote: number)
	local arr, lev, b, c, d = angles(t, course)
	return {
		A = CFrame.Angles(0, rad(-arr * cote), 0) * CFrame.Angles(0, 0, rad(lev * cote)),
		B = CFrame.Angles(rad(b), 0, 0), C = CFrame.Angles(rad(c), 0, 0), D = CFrame.Angles(rad(d), 0, 0),
	}
end

local function pose(wings: Wings, t: number, course: number)
	for sign, side in wings.sides do
		local moves: { [string]: CFrame } = transforms(t, course, sign) :: any
		for piece, transform in moves do
			local motor = side[piece]
			if motor then
				motor.Transform = transform
			end
		end
	end
end

local function template(): Model?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local effects = if assets then assets:FindFirstChild("FX") else nil
	local model = if effects then effects:FindFirstChild(WINGS.Asset) else nil
	return if model and model:IsA("Model") and model.PrimaryPart ~= nil then model else nil
end

local function build(character: Model, torso: BasePart): Wings?
	local source = template()
	if source == nil then
		return nil
	end
	local copy = source:Clone()
	local scale = math.clamp(torso.Size.X / WINGS.Width, WINGS.MinScale, WINGS.MaxScale)
	copy:ScaleTo(copy:GetScale() * scale)
	local base = copy.PrimaryPart :: BasePart
	local motors: { [string]: Motor6D } = {}
	for _, inst in copy:GetDescendants() do
		if inst:IsA("BasePart") then
			inst.Anchored = false
			inst.CanCollide = false
			inst.CanTouch = false
			inst.CanQuery = false
			inst.Massless = true
		elseif inst:IsA("Motor6D") then
			motors[inst.Name] = inst
		end
	end
	local sides: { [number]: Side } = {}
	for sign, letter in SIDES do
		local side: Side = {}
		for _, piece in { "A", "B", "C", "D" } do
			side[piece] = motors[piece .. letter]
		end
		sides[sign] = side
	end
	local point = copy:FindFirstChild(WINGS.Point, true)
	local held = if point and point:IsA("Attachment") then point.WorldCFrame else copy:GetPivot()
	local weld = Instance.new("Weld")
	weld.Name = "NightWingsWeld"
	weld.Part0, weld.Part1 = torso, base
	weld.C0 = CFrame.new(0, WINGS.Lift * scale, torso.Size.Z / 2 + WINGS.Gap)
	weld.C1 = base.CFrame:ToObjectSpace(held)
	copy:PivotTo(torso.CFrame * weld.C0 * held:ToObjectSpace(copy:GetPivot())) -- déjà en place quand la soudure prend
	weld.Parent = base
	copy.Archivable = false
	local wings: Wings = {
		character = character,
		torso = torso,
		size = torso.Size,
		copy = copy,
		sides = sides,
		course = 0,
		still = false,
		hidden = {},
	}
	pose(wings, os.clock(), 0)
	copy.Parent = character
	return wings
end

-- Refait à chaque passage : un accessoire peut arriver après les ailes (tenue changée).
local function hideBack(wings: Wings)
	for _, child in wings.character:GetChildren() do
		if child:IsA("Accessory") and child.AccessoryType == Enum.AccessoryType.Back then
			for _, inst in child:GetDescendants() do
				local shown: any = if inst:IsA("BasePart") or inst:IsA("Decal") then inst else nil
				if shown and shown.Transparency ~= 1 then
					wings.hidden[inst] = shown.Transparency
					shown.Transparency = 1
				end
			end
		end
	end
end

local function remove(player: Player)
	local wings = worn[player]
	if wings == nil then
		return
	end
	worn[player] = nil
	wings.copy:Destroy()
	for inst, before in wings.hidden do
		if (inst :: any).Transparency == 1 then
			(inst :: any).Transparency = before
		end
	end
end

-- Le personnage et le buste de `player`, s'il doit porter les ailes.
local function bearer(player: Player): (Model?, BasePart?)
	local character = player.Character
	if
		character == nil
		or not character:IsDescendantOf(Workspace)
		or not NightQuests.Has(player:GetAttribute(NightQuests.CountAttribute), "Aura")
		or player:GetAttribute(Disguise.Attributes.Zone) ~= nil
	then
		return nil, nil
	end
	local torso = character:FindFirstChild(TORSO)
	return character, if torso and torso:IsA("BasePart") then torso else nil
end

local function review()
	reduced = Settings.VfxReduced(Players.LocalPlayer)
	for player in worn do
		if player.Parent ~= Players then
			remove(player)
		end
	end
	for _, player in Players:GetPlayers() do
		local character, torso = bearer(player)
		local wings: Wings? = worn[player]
		if
			wings
			and (wings.character ~= character or wings.torso ~= torso or wings.size ~= wings.torso.Size or wings.copy.Parent ~= character)
		then
			remove(player)
			wings = nil
		end
		if wings == nil and character and torso then
			wings = build(character, torso)
			worn[player] = wings :: any
		end
		if wings then
			hideBack(wings)
		end
	end
end

local function visible(camera: Camera, position: Vector3): boolean
	if (position - camera.CFrame.Position).Magnitude > WINGS.Far then
		return false
	end
	local at = camera:WorldToViewportPoint(position)
	if at.Z <= 0 then
		return false
	end
	local view = camera.ViewportSize
	local margin = WINGS.ScreenMargin / at.Z * view.Y / (2 * math.tan(math.rad(camera.FieldOfView) / 2))
	return at.X > -margin and at.X < view.X + margin and at.Y > -margin and at.Y < view.Y + margin
end

local function isRunning(player: Player, character: Model): boolean
	if player:GetAttribute(TRAINING_ATTRIBUTE) ~= nil then
		return true
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if root == nil or not root:IsA("BasePart") then
		return false
	end
	local velocity = root.AssemblyLinearVelocity
	return Vector3.new(velocity.X, 0, velocity.Z).Magnitude > WINGS.RunSpeed
end

local function step(dt: number)
	local camera = Workspace.CurrentCamera
	local now = os.clock()
	for player, wings in worn do
		if wings.torso.Parent ~= wings.character then
			remove(player) -- buste remplacé : elles tomberaient jusqu'au prochain passage
		elseif reduced then
			if not wings.still then
				wings.still = true
				wings.course = 0
				pose(wings, 0, 0)
			end
		else
			wings.still = false
			if camera and visible(camera, wings.torso.Position) then
				local change = dt / WINGS.GlideTime
				wings.course = math.clamp(wings.course + (if isRunning(player, wings.character) then change else -change), 0, 1)
				pose(wings, now, wings.course)
			end
		end
	end
end

function NightWingsController.Worn(player: Player): Model?
	local wings = worn[player]
	return if wings then wings.copy else nil
end

function NightWingsController.Start()
	if not NightQuests.Has(#NightQuests.Tiers, "Aura") then
		return -- interrupteur coupé, ou modèle pas dans la place
	end
	RunService.PreSimulation:Connect(step) -- après les animations, qui écrivent aussi les Motor6D.Transform
	while true do
		review()
		task.wait(WINGS.Interval)
	end
end

return NightWingsController
