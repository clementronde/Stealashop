--!strict
-- AfkController (client, chantier de fidélité, lot B2, F-029 ; L-439 et L-526, Clément 27 et 28/11 ; Features.PlayerAnimsL526 /
-- PlayerAnimsL526Dev) : le joueur local AFK s'endort. Après AFK_SECONDS (2 min, le choix de Clément de L-439) sans bouger ni
-- toucher aux commandes, et pas sur un tapis, il joue Sleep (boucle 4 s, Idle, marqueur Snore, livrée par Clément) ; l'animation
-- s'arrête au premier mouvement, à la première touche, sur un tapis ou à la mort. Priorité Idle : la marche passe devant.
-- Les ZZZ (FX_AfkZzz) attendent l'accord de Clément sur l'aperçu : rien ici, le marqueur Snore leur est réservé.
-- Client seulement, rien n'est envoyé au serveur ; interrupteur lu à chaque tic, coupé = rien du tout, comme avant.
--
-- API :
--   AfkController.Step(state, dt, active) -> "Sleep" | "Wake" | nil   règle pure (banc) : `active` = bouge, touche, tapis ou mort
--   AfkController.NewState() -> State
--   AfkController.GetState() -> State                                 (banc)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local SLEEP_ANIMATION = "Sleep"
local AFK_SECONDS = 120 -- L-439 : « s'il est AFK 2 minutes » (Clément) ; pas dans Config/ : valeur de la demande, jamais touchée
local TICK = 0.25 -- s entre deux revues (la règle compte en secondes, pas en images)
local MOVE_SPEED = 0.5 -- studs/s au-dessus desquels le personnage « bouge » (dérive de physique exclue)
local TRAINING_MACHINE = "TrainingMachine" -- attribut du Player tenu par TrainingService (comme AnimationController)

export type State = { idle: number, asleep: boolean }

local AfkController = {}

local state: State = { idle = 0, asleep = false }
local inputSeen = false

function AfkController.NewState(): State
	return { idle = 0, asleep = false }
end

function AfkController.GetState(): State
	return state
end

-- Règle pure. Actif : le compteur repart de zéro (et l'animation s'arrête si elle jouait). Inactif : il monte, et passe
-- à Sleep une seule fois, à AFK_SECONDS.
function AfkController.Step(s: State, dt: number, active: boolean): string?
	if active then
		s.idle = 0
		if s.asleep then
			s.asleep = false
			return "Wake"
		end
		return nil
	end
	s.idle += dt
	if not s.asleep and s.idle >= AFK_SECONDS then
		s.asleep = true
		return "Sleep"
	end
	return nil
end

local function liveOn(): boolean
	local module = ReplicatedStorage:WaitForChild("Shared"):FindFirstChild("LiveFeatures")
	if module == nil or not module:IsA("ModuleScript") then
		return false
	end
	local ok, value = pcall(function(): any
		return (require(module) :: any).On("PlayerAnimsL526")
	end)
	return ok and value == true
end

local animationApi: any = nil
local function animations(): any
	if animationApi == nil then
		local module = script.Parent:FindFirstChild("AnimationController")
		if module and module:IsA("ModuleScript") then
			local ok, api = pcall(function(): any
				return require(module)
			end)
			if ok and type(api) == "table" then
				animationApi = api
			end
		end
	end
	return animationApi
end

-- Le joueur local est-il « actif » ? Touche enfoncée depuis le dernier tic, déplacement, saut en l'air, tapis, personnage absent
-- ou mort.
local function isActive(): boolean
	if inputSeen then
		inputSeen = false
		return true
	end
	local player = Players.LocalPlayer
	if player:GetAttribute(TRAINING_MACHINE) ~= nil then
		return true
	end
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if humanoid == nil or root == nil or not root:IsA("BasePart") or humanoid.Health <= 0 then
		return true
	end
	if humanoid.MoveDirection.Magnitude > 0 then
		return true
	end
	return (root :: BasePart).AssemblyLinearVelocity.Magnitude > MOVE_SPEED
end

local function apply(action: string?)
	if action == nil then
		return
	end
	local api = animations()
	if api == nil then
		return
	end
	if action == "Sleep" then
		pcall(api.PlayPlayer, SLEEP_ANIMATION)
	else
		pcall(api.StopPlayer, SLEEP_ANIMATION)
	end
end

function AfkController.Start()
	UserInputService.InputBegan:Connect(function(_input: InputObject, _processed: boolean)
		inputSeen = true
	end)
	local clock = 0
	RunService.Heartbeat:Connect(function(dt: number)
		clock += dt
		if clock < TICK then
			return
		end
		local elapsed = clock
		clock = 0
		if not liveOn() then
			if state.asleep or state.idle > 0 then
				apply(if state.asleep then "Wake" else nil)
				state = AfkController.NewState() -- interrupteur coupé en cours de route : plus rien, comme avant
			end
			return
		end
		apply(AfkController.Step(state, elapsed, isActive()))
	end)
end

return AfkController
