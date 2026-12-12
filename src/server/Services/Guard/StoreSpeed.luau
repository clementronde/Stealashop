--!strict
-- Guard/StoreSpeed (serveur, Cantin 09/12 : « le vigile, sa vitesse quand il court dans le magasin : environ 5 à 10 % moins
-- vite que la vitesse maximum du joueur dans le magasin, pour qu'il lui coure après mais qu'on puisse s'en sortir ») :
-- module d'aide de GuardService (sous-dossier : le Loader ne le démarre pas). Interrupteur Features.StoreSpeedCap (PROD) /
-- StoreSpeedCapDev (DEV et TEST), lu à chaque appel ; valeur : Balance.StoreSpeedCap.GuardFactor.
--
-- Un vigile de jour (magasin PNJ) qui court après un joueur (poursuite, ou course de la ronde sur un joueur repéré) :
-- tant que ce joueur est dans un magasin PNJ (StatsService.InStore, le même contrôle que sa vitesse limitée), sa
-- WalkSpeed est au plus GuardFactor × la WalkSpeed du joueur (posée par le serveur : colis ou objet porté compris),
-- jamais plus que la vitesse que le code lui donnait. Joueur arrêté ou coincé : sa WalkSpeed ne change pas, le vigile le
-- rejoint et l'attrape au contact comme avant. Joueur immobilisé (WalkSpeed 0 : étourdi, cinématique) ou dehors :
-- rien ne change. Coupé : rien ne change.
--
-- API :
--   StoreSpeed.On() -> boolean
--   StoreSpeed.Factor() -> number                                      Balance.StoreSpeedCap.GuardFactor (0 : illisible)
--   StoreSpeed.Cap(speed, targetWalk, targetInStore, factor) -> number calcul pur (bancs)
--
-- L-795 (Clément 12/12, vu en PROD : « le vigile court à sa vitesse max dans le magasin, on ne peut pas lui échapper ») :
-- interrupteur Features.GuardStoreSpeedMatch (PROD) / GuardStoreSpeedMatchDev (DEV et TEST), lu à chaque appel. Un vigile
-- de jour qui court après un joueur et qui est LUI-MÊME dans le volume Bounds d'un magasin PNJ (Shared/StoreZone, la
-- règle du joueur) court au plus à la vitesse que le magasin impose au joueur (Balance.SafeZoneSpeed.WalkSpeed, celle
-- que StatsService lui donne dans un magasin), où que soit le joueur (encore dedans ou déjà sorti). Sorti du magasin :
-- rien ne change. S'ajoute à la règle d'au-dessus (la plus basse des deux gagne). Coupé : rien ne change.
--   StoreSpeed.MatchOn() -> boolean
--   StoreSpeed.StoreWalk() -> number                                   Balance.SafeZoneSpeed.WalkSpeed (0 : illisible)
--   StoreSpeed.GuardInStore(root) -> boolean                           ce HumanoidRootPart est dans un magasin PNJ
--   StoreSpeed.Match(speed, guardInStore, storeWalk) -> number         calcul pur (bancs)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = (ReplicatedStorage :: any).Shared
local Balance = require(Shared.Config.Balance) :: any
local Switch = require(script.Parent.Switch) :: any
-- L-795 : Shared/StoreZone (faux arbres des bancs sans lui : jamais « dans un magasin »).
local StoreZone: any = (function(): any
	local module = Shared:FindFirstChild("StoreZone")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module)
	local value: any = result
	return if ok and type(value) == "table" then value else nil
end)()

local SWITCH = "StoreSpeedCap"
local MATCH_SWITCH = "GuardStoreSpeedMatch" -- L-795

local StoreSpeed = {}

local function finitePositive(value: any): boolean
	return type(value) == "number" and value == value and value > 0 and value < math.huge
end

function StoreSpeed.On(): boolean
	return Switch.On(SWITCH)
end

function StoreSpeed.Factor(): number
	local settings = Balance.StoreSpeedCap
	local factor = if type(settings) == "table" then settings.GuardFactor else nil
	return if finitePositive(factor) then factor :: number else 0
end

function StoreSpeed.Cap(speed: number, targetWalk: number, targetInStore: boolean, factor: number): number
	if not targetInStore or not finitePositive(targetWalk) or not finitePositive(factor) then
		return speed
	end
	return math.min(speed, factor * targetWalk)
end

-- L-795 ----------------------------------------------------------------------------------------------------------------

function StoreSpeed.MatchOn(): boolean
	return Switch.On(MATCH_SWITCH)
end

function StoreSpeed.StoreWalk(): number
	local settings = Balance.SafeZoneSpeed
	local walk = if type(settings) == "table" then settings.WalkSpeed else nil
	return if finitePositive(walk) then walk :: number else 0
end

function StoreSpeed.GuardInStore(root: BasePart?): boolean
	if StoreZone == nil or root == nil or typeof(root) ~= "Instance" or not (root :: Instance):IsA("BasePart") then
		return false
	end
	return StoreZone.Contains((root :: BasePart).Position) ~= nil
end

function StoreSpeed.Match(speed: number, guardInStore: boolean, storeWalk: number): number
	if not guardInStore or not finitePositive(storeWalk) then
		return speed
	end
	return math.min(speed, storeWalk)
end

return StoreSpeed
