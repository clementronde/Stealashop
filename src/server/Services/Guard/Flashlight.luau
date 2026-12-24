--!strict
-- Guard/Flashlight (serveur, 05/12) : module d'aide de GuardService et de Guard/DayAlert (sous-dossier : le Loader ne le
-- démarre pas). Interrupteur Features.GuardFlashlight (PROD) / GuardFlashlightDev (DEV et TEST) ; valeurs :
-- Config/Guards.Flashlight. Cantin (05/12) : « il faut que le vigile ait une vraie lampe torche lorsqu'il patrouille ».
--
-- Une lampe torche tenue en main droite (RightHand du R15) :
--   - déjà dans le modèle du vigile (TOOL_Guard_Flashlight posée par Clément) : laissée telle quelle ;
--   - sinon la copie de ReplicatedStorage/Assets/Guards/TOOL_Guard_Flashlight (puis ServerStorage), soudée à la main ;
--   - sinon une version grise du code : corps cylindrique sombre (Handle) et lentille claire en Neon, avec un HitPoint.
-- Prise : le repère de l'Attachment Grip de la lampe (facultatif) ou celui de Handle (avant = −Z) est posé sur
-- RightHand · Flashlight.Grip ; la lentille : l'Attachment HitPoint.
-- Toutes ses pièces : sans collision, sans masse, CanQuery et CanTouch coupés (ni rayons de vue, ni contacts) ; aucun
-- script (une copie livrée en est vidée).
-- Le faisceau : un Attachment du code (BeamName) dans le HumanoidRootPart, là où se trouve la lentille quand le bras est
-- au repos (pose lue sur les Motor6D ou les AnimationConstraint du rig, taille du vigile comprise ; sinon
-- Flashlight.LightOffset), tourné comme le HumanoidRootPart : la lumière garde l'avant du vigile et ne balance pas avec
-- la marche. La SpotLight du code s'y range (Guard/DayAlert pour le jour, GuardService.addFlashlight pour le rig de nuit
-- de remplacement) et la détection du vigile de jour part du même point (DayAlert.Eye) : la lampe dit vrai.
-- Aucune animation n'est créée ni modifiée : la pose du bras (lampe tenue devant soi) est à Clément.
--
-- API :
--   Flashlight.On() -> boolean
--   Flashlight.BeamName                        nom de l'Attachment du faisceau (« GuardFlashlightBeam »)
--   Flashlight.Equip(model) -> Attachment?     lampe en main et Attachment du faisceau (créés une fois ; nil sans racine)
--   Flashlight.Beam(model) -> Attachment?      l'Attachment du faisceau, s'il est posé
--   Flashlight.Unequip(model)                  retire ce que le code a posé (lampe du code et Attachment) ; la lampe que
--                                              Clément a posée dans le modèle reste

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Shared = (ReplicatedStorage :: any).Shared
local Guards = require(Shared.Config.Guards) :: any
local Switch = require(script.Parent.Switch) :: any

local SWITCH = "GuardFlashlight"
local BEAM_NAME = "GuardFlashlightBeam" -- Attachment du code dans le HumanoidRootPart
local CODE_ATTRIBUTE = "CodeFlashlight" -- posé sur la lampe que le code a ajoutée (retirée par Unequip)
local GUARD_FOLDER = "Guards" -- ReplicatedStorage/Assets/Guards, comme les modèles des vigiles
local HANDLE_NAME = "Handle"
local LENS_NAME = "HitPoint" -- Attachment à la lentille (contrat des TOOL_)
local GRIP_NAME = "Grip" -- Attachment facultatif : repère de prise (avant = −Z), sinon celui de Handle

local Flashlight = {}
Flashlight.BeamName = BEAM_NAME

local function cfg(): any
	return (Guards :: any).Flashlight
end

function Flashlight.On(): boolean
	return cfg() ~= nil and Switch.On(SWITCH)
end

local function rootOf(model: Model): BasePart?
	local root = model:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

function Flashlight.Beam(model: Model): Attachment?
	local root = rootOf(model)
	local beam = if root then root:FindFirstChild(BEAM_NAME) else nil
	return if beam and beam:IsA("Attachment") then beam else nil
end

-- Pièces d'un objet porté : aucune physique, aucun rayon, aucun contact.
local function quiet(part: BasePart)
	part.Anchored = false
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Massless = true
	part.CastShadow = false
end

local function parts(root: Instance): { BasePart }
	local list: { BasePart } = {}
	if root:IsA("BasePart") then
		table.insert(list, root)
	end
	for _, inst in root:GetDescendants() do
		if inst:IsA("BasePart") then
			table.insert(list, inst)
		end
	end
	return list
end

-- La lampe livrée par Clément (Assets/Guards), copiée et vidée de ses scripts ; nil si absente.
local function delivered(name: string): Instance?
	for _, service in { ReplicatedStorage, ServerStorage } :: { Instance } do
		local assets = service:FindFirstChild("Assets")
		local folder = if assets then assets:FindFirstChild(GUARD_FOLDER) else nil
		local found = if folder then folder:FindFirstChild(name) else nil
		if found and (found:IsA("Model") or found:IsA("BasePart")) then
			local copy = found:Clone()
			for _, inst in copy:GetDescendants() do
				if inst:IsA("LuaSourceContainer") then
					inst:Destroy()
				end
			end
			return copy
		end
	end
	return nil
end

-- Version grise du code : un Model (Handle, Lens) ; l'axe des cylindres (X) tourné vers l'avant (−Z) de la lampe.
local function grey(name: string): Model
	local c = cfg()
	local model = Instance.new("Model")
	model.Name = name
	local along = CFrame.Angles(0, math.rad(90), 0)
	local body = Instance.new("Part")
	body.Name = HANDLE_NAME
	body.Shape = Enum.PartType.Cylinder
	body.Size = Vector3.new(c.BodyLength, c.BodyDiameter, c.BodyDiameter)
	body.Color = c.BodyColor
	body.Material = Enum.Material.SmoothPlastic
	body.CFrame = along
	body.Parent = model
	local lens = Instance.new("Part")
	lens.Name = "Lens"
	lens.Shape = Enum.PartType.Cylinder
	lens.Size = Vector3.new(c.LensThickness, c.LensDiameter, c.LensDiameter)
	lens.Color = c.LensColor
	lens.Material = Enum.Material.Neon
	lens.CFrame = CFrame.new(0, 0, -(c.BodyLength + c.LensThickness) / 2) * along
	lens.Parent = model
	local tip = Instance.new("Attachment")
	tip.Name = LENS_NAME
	-- Dans le repère du corps (tourné par `along`) : la face avant de la lentille, sur l'axe.
	tip.CFrame = body.CFrame:ToObjectSpace(CFrame.new(0, 0, -c.BodyLength / 2 - c.LensThickness))
	tip.Parent = body
	-- Repère de prise (avant = −Z, axe du cylindre) : le corps tourné par `along` ne peut pas en servir.
	local grip = Instance.new("Attachment")
	grip.Name = GRIP_NAME
	grip.CFrame = along:Inverse()
	grip.Parent = body
	model.PrimaryPart = body
	return model
end

-- Repère de prise d'une lampe (avant = −Z) : son Attachment Grip s'il y en a un, sinon le repère de la pièce tenue.
local function gripOf(torch: Instance, handle: BasePart): CFrame
	local grip = torch:FindFirstChild(GRIP_NAME, true)
	if grip and grip:IsA("Attachment") then
		return grip.WorldCFrame
	end
	return handle.CFrame
end

-- La pièce tenue : Handle, sinon la PrimaryPart, sinon la première pièce.
local function handleOf(torch: Instance): BasePart?
	if torch:IsA("BasePart") then
		return torch
	end
	local handle = torch:FindFirstChild(HANDLE_NAME, true)
	if handle and handle:IsA("BasePart") then
		return handle
	end
	local primary = if torch:IsA("Model") then torch.PrimaryPart else nil
	if primary then
		return primary
	end
	return parts(torch)[1]
end

-- La main au repos, dans le repère de `root` : produit des C0 · C1⁻¹ des Motor6D de la main jusqu'à la racine (pose du
-- rig sans animation). L-1049 : ou des deux Attachment des AnimationConstraint, celles des vigiles de Clément et des
-- avatars de Roblox (une pièce qui a les deux : son Motor6D). nil si la chaîne ne se lit pas.
local function restOf(model: Model, root: BasePart, hand: BasePart): CFrame?
	local joints: { [BasePart]: { Part0: BasePart?, Offset: CFrame } } = {}
	for _, inst in model:GetDescendants() do
		if inst:IsA("Motor6D") then
			local part1 = inst.Part1
			if part1 then
				joints[part1] = { Part0 = inst.Part0, Offset = inst.C0 * inst.C1:Inverse() }
			end
		elseif inst:IsA("AnimationConstraint") then
			local a0, a1 = inst.Attachment0, inst.Attachment1
			local part0 = if a0 then a0.Parent else nil
			local part1 = if a1 then a1.Parent else nil
			if a0 and a1 and part0 and part1 and part0:IsA("BasePart") and part1:IsA("BasePart") and joints[part1] == nil then
				joints[part1] = { Part0 = part0, Offset = a0.CFrame * a1.CFrame:Inverse() }
			end
		end
	end
	local rel = CFrame.identity
	local part: BasePart = hand
	for _ = 1, 12 do
		if part == root then
			return rel
		end
		local joint = joints[part]
		local part0 = if joint then joint.Part0 else nil
		if joint == nil or part0 == nil then
			return nil
		end
		rel = joint.Offset * rel
		part = part0
	end
	return nil
end

-- L-1049 : distance (studs) de `point` à la pièce la plus proche de la lampe (0 : dedans).
local function gapTo(torch: Instance, point: Vector3): number
	local best = math.huge
	for _, part in parts(torch) do
		local at, half = part.CFrame:PointToObjectSpace(point), part.Size / 2
		local dx = math.max(math.abs(at.X) - half.X, 0)
		local dy = math.max(math.abs(at.Y) - half.Y, 0)
		local dz = math.max(math.abs(at.Z) - half.Z, 0)
		best = math.min(best, Vector3.new(dx, dy, dz).Magnitude)
	end
	return best
end

function Flashlight.Equip(model: Model): Attachment?
	local c = cfg()
	local root = rootOf(model)
	if c == nil or root == nil then
		return nil
	end
	local existing = Flashlight.Beam(model)
	if existing then
		return existing
	end
	local found = model:FindFirstChild(c.Hand, true)
	local hand: BasePart? = if found and found:IsA("BasePart") then found else nil
	local lensInHand: CFrame? = nil
	if hand then
		local torch: Instance? = model:FindFirstChild(c.ModelName, true)
		if torch == nil then
			local made: Instance = delivered(c.ModelName) or grey(c.ModelName)
			made.Name = c.ModelName
			made:SetAttribute(CODE_ATTRIBUTE, true)
			local handle = handleOf(made)
			if handle then
				-- Tout le modèle suit son repère de prise, posé sur la main (Grip de Config/Guards.Flashlight) ; puis soudé.
				local target = hand.CFrame * c.Grip
				local ref = gripOf(made, handle)
				if made:IsA("Model") then
					made:PivotTo(target * ref:ToObjectSpace(made:GetPivot()))
				else
					handle.CFrame = target * ref:ToObjectSpace(handle.CFrame)
				end
				for _, part in parts(made) do
					quiet(part)
					if part ~= handle then
						local weld = Instance.new("WeldConstraint")
						weld.Part0 = handle
						weld.Part1 = part
						weld.Parent = handle
					end
				end
				local grip = Instance.new("WeldConstraint")
				grip.Name = "FlashlightGrip"
				grip.Part0 = hand
				grip.Part1 = handle
				grip.Parent = handle
				made.Parent = model
				torch = made
			else
				made:Destroy()
			end
		end
		-- La lentille dans le repère de la main (HitPoint, sinon le bout avant de la pièce tenue). L-1049 : un HitPoint loin
		-- de sa lampe (LensMaxGap ; 2,4 à 3,5 studs sur Guard_Z2, Z3, Z4 et Z6 au 24/12) compte comme absent : le faisceau et
		-- la détection partiraient du vide. Corrigé dans le modèle, il sert de nouveau.
		local tip = if torch then torch:FindFirstChild(LENS_NAME, true) else nil
		if torch and tip and tip:IsA("Attachment") and gapTo(torch, tip.WorldPosition) <= c.LensMaxGap then
			lensInHand = hand.CFrame:ToObjectSpace(tip.WorldCFrame)
		elseif torch then
			local handle = handleOf(torch)
			if handle then
				lensInHand = hand.CFrame:ToObjectSpace(handle.CFrame * CFrame.new(0, 0, -handle.Size.Z / 2))
			end
		end
	end
	local offset: Vector3 = c.LightOffset
	local rest = if hand then restOf(model, root, hand) else nil
	if rest and lensInHand then
		offset = (rest * lensInHand).Position
	end
	local beam = Instance.new("Attachment")
	beam.Name = BEAM_NAME
	beam.CFrame = CFrame.new(offset) -- tourné comme le HumanoidRootPart : vers son avant
	beam.Parent = root
	return beam
end

function Flashlight.Unequip(model: Model)
	local beam = Flashlight.Beam(model)
	if beam then
		beam:Destroy()
	end
	local c = cfg()
	local torch: Instance? = if c then model:FindFirstChild(c.ModelName, true) else nil
	if torch and torch:GetAttribute(CODE_ATTRIBUTE) == true then
		torch:Destroy()
	end
end

return Flashlight
