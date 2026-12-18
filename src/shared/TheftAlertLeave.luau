--!strict
-- Cantin (18/12, Features.TheftAlertLeavesTreadmill) : une alerte de vol active envoyée à la victime la sort du tapis, comme un
-- saut (TrainingService.Stop rend la vitesse et la rotation, le client prend la batte ensuite). Sans alerte active, hors séance
-- ou interrupteur coupé : rien. Dépendances passées par l'appelant (PvPService), pour le banc.

export type Deps = {
	On: () -> boolean,
	IsTraining: (victim: any) -> boolean,
	Stop: (victim: any) -> (),
}

local TheftAlertLeave = {}

-- Vrai si la séance de `victim` vient d'être arrêtée.
function TheftAlertLeave.Apply(victim: any, active: boolean, deps: Deps): boolean
	if not active or not deps.On() or not deps.IsTraining(victim) then
		return false
	end
	deps.Stop(victim)
	return true
end

return TheftAlertLeave
