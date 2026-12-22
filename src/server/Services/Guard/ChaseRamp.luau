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
-- Zones de Ramp.Margin (01/12, zone 6, Cantin : « le panneau doit représenter le minimum pratique pour réussir une
-- fuite propre ») : à la place du rapprochement fixe, le vigile vise un écart de M(r) studs au bord de la zone safe :
-- rapprochement = (écart − M(r)) ÷ (distance restante jusqu'à la safe ÷ marche), recalculé à chaque pas (il se rattrape
-- s'il a pris du retard), monté en Seconds s, jamais négatif ; M(r) = AtPanel − Slope × (1 − r), pour tout r (au panneau,
-- une bonne fuite arrive de justesse ; dessous, M négatif = capture avant la safe ; au-dessus, la marge grandit).
--
-- Margin.LawSlack (22/12, L-979, zone 2) : LawSlack propre à la zone, facultatif. Grand : la rampe part dès que le vigile
-- est lancé, sans attendre la croisière stable (trajet de 4 s, trop court pour elle).
--
-- API :
--   ChaseRamp.Step(state, cfg, zone, ratio, lawSpeed, base, walk, groundSpeed, flee, now, gap?, rest?) -> (number, boolean)
--       Vitesse du vigile, et vrai à l'image où la rampe se déclenche. `state.rampAt` (os.clock du déclenchement) est
--       tenu par l'appelant, remis à nil à chaque nouvelle poursuite. `gap` (écart à plat jusqu'à la position estimée du
--       voleur) et `rest` (distance à plat jusqu'à la zone safe) : seulement pour les zones de Ramp.Margin.

local ChaseRamp = {}

export type Margin = { AtPanel: number, Slope: number, LawSlack: number? }

export type Config = {
	Zones: { [number]: boolean },
	Margin: { [number]: Margin }?,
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
	now: number,
	gap: number?,
	rest: number?
): (number, boolean)
	if cfg == nil or type(cfg.Zones) ~= "table" or cfg.Zones[zone] ~= true or zone == 1 then
		return lawSpeed, false
	end
	local margin: Margin? = if type(cfg.Margin) == "table" then (cfg.Margin :: { [number]: Margin })[zone] else nil
	if margin ~= nil and not (finite(margin.AtPanel) and finite(margin.Slope) and finite(gap) and finite(rest)) then
		margin = nil -- marge visée illisible ou sans écart ni distance : la rampe fixe
	end
	local underPanel = finite(ratio) and ratio >= 0 and ratio < 1
	if not (finite(ratio) and ratio >= 0) or (margin == nil and not underPanel) or not (finite(walk) and walk > 0)
		or not finite(lawSpeed)
	then
		return lawSpeed, false
	end
	local started = false
	if state.rampAt == nil then
		local slack = if margin ~= nil and finite(margin.LawSlack) then margin.LawSlack :: number else cfg.LawSlack
		if flee >= 1 and lawSpeed <= math.max(base, walk) + slack and groundSpeed >= walk - cfg.SpeedSlack then
			state.rampAt = now
			started = true
		else
			return lawSpeed, false
		end
	end
	local seconds = if finite(cfg.Seconds) and cfg.Seconds > 0 then cfg.Seconds else 1
	local k = math.clamp((now - (state.rampAt :: number)) / seconds, 0, 1)
	local closing
	if margin ~= nil then
		local aim = margin.AtPanel - margin.Slope * (1 - ratio)
		local timeLeft = math.max((rest :: number) / walk, 0.5)
		closing = math.max(((gap :: number) - aim) / timeLeft, 0)
	else
		closing = cfg.Gain * (1 - ratio)
	end
	local target = walk + closing * k * math.clamp(flee, 0, 1)
	return math.max(lawSpeed, target), started
end

return ChaseRamp
