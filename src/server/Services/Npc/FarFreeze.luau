--!strict
-- FarFreeze (serveur ; Cantin 22/12 : « fige les PNJ à plus de 300 studs, vas-y » ; Features.NpcFarFreeze / NpcFarFreezeDev) :
-- passants (PasserbyService) et témoins (WitnessService) en simple balade, sans aucun joueur à NEAR studs ou moins depuis
-- DELAY s, et pas devant une vitrine : ancrés (tout le corps, caddie compris, est un seul assemblage avec le
-- HumanoidRootPart : plus de physique ni de position envoyée), machine à états du Humanoid arrêtée (plus de rayons vers le
-- sol) et animations arrêtées. Le service ne fait plus aucun pas pour eux. Entre 200 et 300 studs : Npc/FarPace.
-- Le service dit s'il est en simple balade (`strolling`) ; il réveille lui-même (Thaw) un PNJ avant de lui faire faire autre
-- chose (regard, « ? », cri, fuite, nuit) : les animations du moment sont rejouées par Thaw, donc toujours AVANT d'en changer.
-- Lu à chaque pas ; coupé : tous les figés repartent, comme avant.
--
--   FarFreeze.Players(known?) -> { Vector3 }?          positions des joueurs (known : déjà lues par FarPace) ; nil : coupé
--   FarFreeze.Hold(npc, strolling, players, now) -> boolean   vrai : figé, rien à faire à ce pas
--   FarFreeze.Thaw(npc) -> boolean                     le réveille ; vrai s'il était figé (au service de relancer sa marche)

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LiveFeatures = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("LiveFeatures")) :: any
local FarPace = require(script.Parent.FarPace)

local SWITCH = "NpcFarFreeze"
local NEAR = 300 -- Cantin 22/12 : studs, à plat
local DELAY = 2 -- V0 : s ; un joueur qui va et vient à 300 studs ne le fait pas clignoter
local WINDOW_CLEAR = 20 -- V0 : studs ; plus près d'une vitrine de magasin PNJ, il continue et se fige plus loin
local THAW_FADE = 0.2 -- V0 : s, fondu des animations rejouées
local STORE_TAG = "NPCStore"

type Played = { track: AnimationTrack, speed: number, time: number, weight: number }
export type Frozen = { Played }
-- Ce que ce module lit et écrit sur un PNJ des deux services.
export type Npc = {
	root: BasePart,
	humanoid: Humanoid,
	frozen: Frozen?, -- nil : pas figé
	farSince: number, -- os.clock depuis lequel il peut être figé ; 0 : non
}

local FarFreeze = {}

local function flatDistance(a: Vector3, b: Vector3): number
	local x, z = a.X - b.X, a.Z - b.Z
	return math.sqrt(x * x + z * z)
end

local function atWindow(position: Vector3): boolean
	for _, store in CollectionService:GetTagged(STORE_TAG) do
		local window = store:FindFirstChild("Window")
		if window and window:IsA("PVInstance") and flatDistance((window :: PVInstance):GetPivot().Position, position) <= WINDOW_CLEAR then
			return true
		end
	end
	return false
end

local function freeze(npc: Npc)
	local played: Frozen = {}
	npc.frozen = played
	npc.root.Anchored = true
	npc.humanoid.EvaluateStateMachine = false
	local animator = npc.humanoid:FindFirstChildOfClass("Animator")
	if animator then
		for _, track in animator:GetPlayingAnimationTracks() do
			if track.IsPlaying then -- pas celles en fondu de sortie : elles ne doivent pas repartir au réveil
				table.insert(played, { track = track, speed = track.Speed, time = track.TimePosition, weight = track.WeightTarget })
			end
			track:Stop(0)
		end
	end
end

function FarFreeze.Players(known: { Vector3 }?): { Vector3 }?
	if LiveFeatures.On(SWITCH) ~= true then
		return nil
	end
	return known or FarPace.Positions()
end

function FarFreeze.Thaw(npc: Npc): boolean
	npc.farSince = 0
	local played = npc.frozen
	if played == nil then
		return false
	end
	npc.frozen = nil
	npc.humanoid.EvaluateStateMachine = true
	npc.root.Anchored = false
	pcall(function()
		npc.root:SetNetworkOwner(nil) -- le serveur garde sa physique, comme à sa création
	end)
	for _, entry in played do
		entry.track:Play(THAW_FADE, entry.weight, entry.speed)
		entry.track.TimePosition = entry.time
	end
	return true
end

function FarFreeze.Hold(npc: Npc, strolling: boolean, players: { Vector3 }?, now: number): boolean
	local far = players ~= nil and strolling
	if far then
		local position = npc.root.Position
		for _, at in players :: { Vector3 } do
			if flatDistance(at, position) <= NEAR then
				far = false
				break
			end
		end
	end
	if not far then
		npc.farSince = 0
		return false
	end
	if npc.frozen ~= nil then
		return true
	end
	if npc.farSince == 0 then
		npc.farSince = now
	end
	if now - npc.farSince < DELAY or atWindow(npc.root.Position) then
		return false
	end
	freeze(npc)
	return true
end

return FarFreeze
