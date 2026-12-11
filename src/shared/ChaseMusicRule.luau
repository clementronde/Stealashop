--!strict
-- ChaseMusicRule (Cantin 11/12 ; Features.ChaseMusicOnSpotted / ChaseMusicOnSpottedDev) : la règle de la musique du vol,
-- sans Roblox (testée par un banc). Avec le braquage discret, porter l'objet pris ne veut plus dire être poursuivi : la
-- musique du vol (MUS_Steal, lancée à la prise) ne joue que si un vigile (de jour, de nuit, policier) poursuit vraiment le
-- joueur local (ChaseController.IsChased) ; sinon le fond continue. Interrupteur coupé : elle joue dès la prise, comme avant.
--
--   ChaseMusicRule.StealAllowed(ruleOn, carrying, chased) -> boolean   MUS_Steal peut-elle viser le joueur ?

local ChaseMusicRule = {}

function ChaseMusicRule.StealAllowed(ruleOn: boolean, carrying: boolean, chased: boolean): boolean
	return carrying and (chased or not ruleOn)
end

return ChaseMusicRule
