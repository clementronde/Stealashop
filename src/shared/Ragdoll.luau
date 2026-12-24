--!strict
-- Ragdoll d'un personnage R15, commun au serveur (a503, 26/11) : sorti tel quel de GlassThrowService (a315), qui
-- l'utilise toujours, et repris par BatService (coup de batte libre dans le couloir, Features.BatFreePvP). Serveur
-- seulement : rien ici ne lit ni n'écrit d'argent, de stats ou de remote.
--
-- Apply : chaque Motor6D actif (sauf Root et Neck : le Neck coupé tue le Humanoid) est coupé et remplacé par une
-- BallSocketConstraint entre deux Attachment placés à ses C0 et C1, avec les angles de `settings` ; les membres
-- heurtent le sol (CanCollide à true, sauf le HumanoidRootPart). Tout ce qui est posé s'appelle `settings.Name`.
-- Restore : tout est retiré, les articulations rallumées et les CanCollide rendus tels qu'ils étaient.
-- L-1049 (24/12) : les avatars R15 que Roblox crée ont des AnimationConstraint à la place des Motor6D (partout à partir du
-- 18/02/2027). Apply les coupe de la même façon, Root et Neck gardés. Ces avatars portent déjà leurs BallSocketConstraint
-- (réglées pour chaque articulation), que l'AnimationConstraint retient : une fois coupée, elles suffisent, rien n'est posé.
-- Sans rotule entre les deux pièces, une BallSocketConstraint comme ci-dessus, sur les deux Attachment de l'articulation
-- (jamais déplacés : la reprise des animations en dépend). Un rig mélangé suit chaque règle, articulation par articulation.
-- SetOwner : propriétaire réseau des pièces libres du personnage (nil = le serveur simule).
-- a600 (02/12, settings.BodyOnly, capture de jour sous Features.CatchThrowV2) : seules les 15 pièces du corps R15
-- (BODY_PARTS, enfants directs du personnage) heurtent le décor ; toutes les autres BaseParts du personnage (racine,
-- poignées d'accessoires, boîte d'aura CosmeticAura et pièces des FX_Aura_* ou des trails, outil, objet porté) passent
-- à CanCollide false ; Restore rend à chacune sa valeur d'avant. Sans BodyOnly : comme avant.
--
-- API :
--   Ragdoll.Apply(character, root, settings, state)   remplit state.Joints et state.Collide
--   Ragdoll.Restore(state)                             les vide
--   Ragdoll.SetOwner(character, owner?)
--   Ragdoll.BodyParts(character) -> { BasePart }       a600 : les pièces du corps R15 présentes

export type Joint = { Motor: Motor6D | AnimationConstraint, Made: { Instance } }
export type State = { Joints: { Joint }, Collide: { [BasePart]: boolean } }
export type Settings = { Name: string, UpperAngle: number, Twist: number, BodyOnly: boolean? }

-- a600 : les 15 pièces du corps d'un R15 (sans le HumanoidRootPart).
local BODY_PARTS = {
	"Head",
	"UpperTorso",
	"LowerTorso",
	"LeftUpperArm",
	"LeftLowerArm",
	"LeftHand",
	"RightUpperArm",
	"RightLowerArm",
	"RightHand",
	"LeftUpperLeg",
	"LeftLowerLeg",
	"LeftFoot",
	"RightUpperLeg",
	"RightLowerLeg",
	"RightFoot",
}

local Ragdoll = {}

function Ragdoll.BodyParts(character: Model): { BasePart }
	local list: { BasePart } = {}
	for _, name in BODY_PARTS do
		local part = character:FindFirstChild(name)
		if part ~= nil and part:IsA("BasePart") then
			table.insert(list, part :: BasePart)
		end
	end
	return list
end

local function addSocket(settings: Settings, a0: Attachment, a1: Attachment, parent: BasePart): BallSocketConstraint
	local socket = Instance.new("BallSocketConstraint")
	socket.Name = settings.Name
	socket.Attachment0 = a0
	socket.Attachment1 = a1
	socket.LimitsEnabled = true
	socket.UpperAngle = settings.UpperAngle
	socket.TwistLimitsEnabled = true
	socket.TwistLowerAngle = -settings.Twist
	socket.TwistUpperAngle = settings.Twist
	socket.Parent = parent
	return socket
end

-- L-1049 : la pièce d'un Attachment. Pas toujours son parent : les rotules des épaules de Roblox sont sur un Attachment
-- « JointRotation » rangé dans le RigAttachment.
local function partOf(attachment: Attachment?): BasePart?
	return if attachment then attachment:FindFirstAncestorWhichIsA("BasePart") else nil
end

-- L-1049 : le personnage a-t-il déjà une rotule allumée entre ces deux pièces ?
local function hasSocket(character: Model, part0: BasePart, part1: BasePart): boolean
	for _, inst in character:GetDescendants() do
		if inst:IsA("BallSocketConstraint") and inst.Enabled then
			local a, b = partOf(inst.Attachment0), partOf(inst.Attachment1)
			if (a == part0 and b == part1) or (a == part1 and b == part0) then
				return true
			end
		end
	end
	return false
end

-- L-1049 : coupe une AnimationConstraint ; la rotule de l'avatar prend le relais, sinon une rotule posée ici.
local function cutConstraint(character: Model, constraint: AnimationConstraint, settings: Settings, state: State)
	local a0, a1 = constraint.Attachment0, constraint.Attachment1
	local part0, part1 = partOf(a0), partOf(a1)
	if a0 == nil or a1 == nil or part0 == nil or part1 == nil or not constraint.Enabled then
		return
	end
	local made: { Instance } = {}
	if not hasSocket(character, part0, part1) then
		table.insert(made, addSocket(settings, a0, a1, part0))
	end
	constraint.Enabled = false
	table.insert(state.Joints, { Motor = constraint, Made = made })
end

function Ragdoll.Apply(character: Model, root: BasePart, settings: Settings, state: State)
	for _, motor in character:GetDescendants() do
		if motor.Name == "Root" or motor.Name == "Neck" then
			continue
		end
		if motor:IsA("AnimationConstraint") then
			cutConstraint(character, motor, settings, state)
			continue
		end
		if not motor:IsA("Motor6D") then
			continue
		end
		local m = motor :: Motor6D
		local part0, part1 = m.Part0, m.Part1
		if part0 == nil or part1 == nil or not m.Enabled then
			continue
		end
		local a0 = Instance.new("Attachment")
		a0.Name = settings.Name
		a0.CFrame = m.C0
		a0.Parent = part0
		local a1 = Instance.new("Attachment")
		a1.Name = settings.Name
		a1.CFrame = m.C1
		a1.Parent = part1
		local socket = addSocket(settings, a0, a1, part0)
		m.Enabled = false
		table.insert(state.Joints, { Motor = m, Made = { socket, a0, a1 } })
	end
	-- Les membres heurtent le sol (le Humanoid les laisse traverser d'habitude).
	-- a600 (BodyOnly) : seulement les pièces du corps ; tout le reste, racine comprise, ne heurte plus rien.
	local body: { [BasePart]: boolean }? = nil
	if settings.BodyOnly == true then
		local set: { [BasePart]: boolean } = {}
		for _, part in Ragdoll.BodyParts(character) do
			set[part] = true
		end
		body = set
	end
	for _, part in character:GetDescendants() do
		if not part:IsA("BasePart") then
			continue
		end
		local p = part :: BasePart
		if body ~= nil then
			state.Collide[p] = p.CanCollide
			p.CanCollide = body[p] == true
		elseif p ~= root then
			state.Collide[p] = p.CanCollide
			p.CanCollide = true
		end
	end
end

function Ragdoll.Restore(state: State)
	for _, joint in state.Joints do
		for _, made in joint.Made do
			made:Destroy()
		end
		if joint.Motor.Parent ~= nil then
			(joint.Motor :: any).Enabled = true
		end
	end
	table.clear(state.Joints)
	for part, collide in state.Collide do
		if part.Parent ~= nil then
			part.CanCollide = collide
		end
	end
	table.clear(state.Collide)
end

function Ragdoll.SetOwner(character: Model, owner: Player?)
	for _, part in character:GetDescendants() do
		if part:IsA("BasePart") and not (part :: BasePart).Anchored then
			pcall(function()
				(part :: BasePart):SetNetworkOwner(owner)
			end)
		end
	end
end

return Ragdoll
