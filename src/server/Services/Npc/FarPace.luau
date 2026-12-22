--!strict
-- FarPace (serveur ; N3, Cantin 21/12, Features.NpcFarPace / NpcFarPaceDev) : cadence des passants (PasserbyService) et des
-- témoins (WitnessService) en simple balade, loin de tout joueur. Leur boucle (0,1 s) passe à INTERVAL tant qu'aucun
-- joueur n'est à moins de NEAR studs ET que le point visé est à plus de GOAL_MARGIN studs : virages, pauses, passages
-- étroits, « ? », appels, photos et fuites gardent la cadence d'avant. Le Humanoid marche tout seul entre deux pas : rien
-- ne change à l'écran. La physique et sa réplication ne changent pas non plus (au-delà de 300 studs : Npc/FarFreeze). Lu à chaque pas ; coupé : comme avant.
--
--   FarPace.Players() -> { Vector3 }?                          positions des joueurs, une fois par pas ; nil : coupé
--   FarPace.Positions() -> { Vector3 }                         les mêmes, interrupteur coupé ou pas (Npc/FarFreeze)
--   FarPace.Skip(last, position, goal, now, players) -> boolean   vrai : ce PNJ attend (last = os.clock de son dernier pas)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LiveFeatures = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("LiveFeatures")) :: any

local SWITCH = "NpcFarPace"
local NEAR = 200 -- V0 : studs, à plat
local GOAL_MARGIN = 10 -- V0 : studs ; à 8 studs/s au plus, INTERVAL en parcourt 4
local INTERVAL = 0.5 -- V0 : secondes

local FarPace = {}

local function flatDistance(a: Vector3, b: Vector3): number
	local x, z = a.X - b.X, a.Z - b.Z
	return math.sqrt(x * x + z * z)
end

function FarPace.Positions(): { Vector3 }
	local list: { Vector3 } = {}
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
		if root and root:IsA("BasePart") then
			table.insert(list, root.Position)
		end
	end
	return list
end

function FarPace.Players(): { Vector3 }?
	return if LiveFeatures.On(SWITCH) == true then FarPace.Positions() else nil
end

function FarPace.Skip(last: number, position: Vector3, goal: Vector3, now: number, players: { Vector3 }): boolean
	if now - last >= INTERVAL or flatDistance(goal, position) <= GOAL_MARGIN then
		return false
	end
	for _, at in players do
		if flatDistance(at, position) <= NEAR then
			return false
		end
	end
	return true
end

return FarPace
