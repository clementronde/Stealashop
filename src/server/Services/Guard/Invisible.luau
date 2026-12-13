--!strict
-- Guard/Invisible (serveur ; L-832, règle de Cantin du 14/12 : « tu es invisible aux vigiles, tu es invisible aux autres
-- joueurs, et tu es visible seulement quand tu as un item sur toi […] quand tu as un item, tu es de nouveau visible par
-- les vigiles, […] la course-poursuite qui se lance, etc. ») : module d'aide de GuardService (sous-dossier : le Loader ne
-- le démarre pas), branché comme Guard/Sleep. Boost Robux « Invisible » (Config/Boosts, clé Invisible), vendu avec
-- Features.InvisibleBoost (InvisibleBoostDev dans le jeu DEV) ; l'état vient d'InvisibleService (attribut InvisibleEndsAt).
-- Interrupteur coupé (Live faux) ou InvisibleService absent : personne n'est caché, exactement comme avant.
--
-- Règle (Hidden, la même que chez les clients, InvisibleController) : caché tant que sa fin n'est pas passée ET qu'il ne
-- tient ni ne porte d'objet (attributs HeldItem et Carrying du Player absents). Caché, pour les vigiles de jour, de nuit,
-- les policiers et les conducteurs :
--   - GuardService.hiddenFromNight (repérage du vigile de nuit, jauge et lampe du vigile de jour, IsInGuardLight, départ
--     discret au portage) : pas vu ;
--   - spawnGuard (vigile pour un intrus à la fin du chrono, vigile de ronde réveillé) et StartDriverChase (policier appelé
--     par un témoin) : personne ne part pour lui ;
--   - Hold (GuardService.update, chaque image) : un vigile qui le poursuit (Wait, Chase) le perd et abandonne (giveUp,
--     comme un abandon ordinaire) ; une capture déjà lancée (Catch) va à son terme. Visible de nouveau (objet pris) : repérage
--     et poursuite normaux, une poursuite en cours continue.
--
-- API :
--   Invisible.Bind(giveUp)                 GuardService.Start : sa fonction d'abandon
--   Invisible.Hidden(player) -> boolean    caché aux vigiles maintenant
--   Invisible.Hold(guard, now) -> boolean  GuardService.update : true = cible perdue, rien d'autre ce tour

local Players = game:GetService("Players")

local REASON = "cible invisible (boost Invisible)"
local PURSUIT = { Wait = true, Chase = true }

local Invisible = {}

-- InvisibleService (cherché au premier besoin ; absent d'un banc : personne n'est caché).
local service: any = nil
local function serviceOf(): any
	if service == nil then
		local ok, result = pcall(function(): any
			return (require :: any)((script.Parent.Parent :: any).InvisibleService)
		end)
		service = if ok and type(result) == "table" and type(result.Hidden) == "function" then result else false
	end
	return if service then service else nil
end

local giveUp: ((any, string) -> ())? = nil

function Invisible.Bind(fn: (any, string) -> ())
	giveUp = fn
end

function Invisible.Hidden(player: any): boolean
	if typeof(player) ~= "Instance" or not (player :: Instance):IsA("Player") or (player :: Player).Parent ~= Players then
		return false
	end
	local s = serviceOf()
	if s == nil then
		return false
	end
	local ok, hidden = pcall(s.Hidden, player)
	return ok and hidden == true
end

function Invisible.Hold(guard: any, _now: number): boolean
	if giveUp == nil or not PURSUIT[guard.state] then
		return false
	end
	local target = guard.target
	if target == nil or not Invisible.Hidden(target) then
		return false
	end
	(giveUp :: (any, string) -> ())(guard, REASON)
	return true
end

return Invisible
