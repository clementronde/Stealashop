--!strict
-- Guard/SafeReturn (serveur, Cantin 18/12) : module d'aide de GuardService (sous-dossier : le Loader ne le démarre pas).
-- Interrupteur Features.GuardSafeReturnFade / …Dev ; valeurs : Config/Guards.SafeReturn. Lecture seule : GuardService
-- marque le vigile (_SafeReturnMark), le fait marcher, s'effacer, réapparaître chez lui et reprendre sa ronde.
--
-- Cantin : « si celui qu'il pourchassait est arrivé dans la zone safe, tu le fais marcher 3 secondes vers son magasin, puis
-- un fondu de disparition et tu le téléportes directement dans son magasin » (bug : revenu voler dans le même magasin, le
-- vigile encore dans le couloir le pourchassait depuis le couloir).
--
-- API :
--   SafeReturn.On() -> boolean
--   SafeReturn.WalkTime() -> number ; SafeReturn.FadeOut() -> number ; SafeReturn.FadeIn() -> number   (s, ≥ 0, finis)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Guards = require((ReplicatedStorage :: any).Shared.Config.Guards) :: any
local Switch = require(script.Parent.Switch) :: any

local SWITCH = "GuardSafeReturnFade"

local SafeReturn = {}

-- Une durée de Guards.SafeReturn, ou `default` si elle manque ou n'est pas un nombre fini ≥ 0.
local function seconds(name: string, default: number): number
	local cfg = Guards.SafeReturn
	local value = if type(cfg) == "table" then cfg[name] else nil
	return if type(value) == "number" and value >= 0 and value < math.huge then value else default
end

function SafeReturn.On(): boolean
	return type(Guards.SafeReturn) == "table" and Switch.On(SWITCH)
end

function SafeReturn.WalkTime(): number
	return seconds("WalkTime", 3)
end

function SafeReturn.FadeOut(): number
	return seconds("FadeOut", 0.4)
end

function SafeReturn.FadeIn(): number
	return seconds("FadeIn", 0.4)
end

return SafeReturn
