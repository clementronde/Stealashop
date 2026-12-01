--!strict
-- Guard/ChaseRamp (serveur ; Cantin et le conseiller, 01/12 : essai DEV en zone 3 ; Config/Chase.V3.Ramp, interrupteur
-- Features.ChaseRamp / ChaseRampDev) : module d'aide de GuardService (sous-dossier : le Loader ne le démarre pas).
-- Calcul pur (des nombres, aucun service Roblox).
--
-- Rampe de rapprochement du vigile de magasin de jour en poursuite V3, SOUS le panneau seulement (r = Speed affichée du
-- porteur ÷ panneau de la zone, r < 1, zones de Ramp.Zones, jamais la zone 1). Au panneau et au-dessus : rien ne change
-- (option A, la loi de Guard/ChaseLaw).
--   Déclenchement (une fois par poursuite, observable en jeu : attribut ChaseRampAt du modèle du vigile, et une ligne de
--   journal) = début de la croisière stable des traces du 01/12 (docs/claude/poursuite/mesure-2026-12-01-DEV-zone3.md) :
--   le porteur fuit à pleine course (ChaseLaw.Flee = 1), la vitesse que donne la loi n'a plus que LawSlack studs/s
--   au-dessus de la base du vigile (le surplus du retour a fondu), et le vigile court vraiment (vitesse au sol au moins
--   la marche du porteur − SpeedSlack). Vol 1 du 01/12 (0,5 ×) : 3,64 s, écart 26,4, 182 studs avant la safe.
--   Ensuite : vitesse ≥ marche du porteur + Gain × (1 − r) × k × fuite, k montant de 0 à 1 en Seconds s ; la loi garde
--   le dessus quand elle donne plus (porteur qui s'arrête, demi-tour). Rapprochement total visé à pleine course :
--   Gain × (1 − r) studs/s (0,5 × : 7,5).
--
-- API :
--   ChaseRamp.Step(state, cfg, zone, ratio, lawSpeed, base, walk, groundSpeed, flee, now) -> (number, boolean)
--       Vitesse du vigile, et vrai à l'image où la rampe se déclenche. `state.rampAt` (os.clock du déclenchement) est
--       tenu par l'appelant, remis à nil à chaque nouvelle poursuite.

local ChaseRamp = {}

export type Config = {
	Zones: { [number]: boolean },
	Gain: number,
	Seconds: number,
	LawSlack: number,
	SpeedSlack: number,
}

export type State = { rampAt: number? }

local function finite(value: any): boolean
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

function ChaseRamp.Step(
	state: State,
	cfg: Config?,
	zone: number,
	ratio: number,
	lawSpeed: number,
	base: number,
	walk: number,
	groundSpeed: number,
	flee: number,
	now: number
): (number, boolean)
	if cfg == nil or type(cfg.Zones) ~= "table" or cfg.Zones[zone] ~= true or zone == 1 then
		return lawSpeed, false
	end
	if not (finite(ratio) and ratio >= 0 and ratio < 1) or not (finite(walk) and walk > 0) or not finite(lawSpeed) then
		return lawSpeed, false
	end
	local started = false
	if state.rampAt == nil then
		if flee >= 1 and lawSpeed <= base + cfg.LawSlack and groundSpeed >= walk - cfg.SpeedSlack then
			state.rampAt = now
			started = true
		else
			return lawSpeed, false
		end
	end
	local seconds = if finite(cfg.Seconds) and cfg.Seconds > 0 then cfg.Seconds else 1
	local k = math.clamp((now - (state.rampAt :: number)) / seconds, 0, 1)
	local target = walk + cfg.Gain * (1 - ratio) * k * math.clamp(flee, 0, 1)
	return math.max(lawSpeed, target), started
end

return ChaseRamp
