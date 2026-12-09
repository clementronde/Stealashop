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

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = (ReplicatedStorage :: any).Shared
local Balance = require(Shared.Config.Balance) :: any
local Switch = require(script.Parent.Switch) :: any

local SWITCH = "StoreSpeedCap"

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

return StoreSpeed
