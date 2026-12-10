--!strict
-- Guard/ChaseResume (serveur, Cantin 10/12 ; bug 2 de docs/claude/notes/2026-12-10_poursuite-bugs.md) : module d'aide de
-- GuardService (sous-dossier : le Loader ne le démarre pas). Calcul pur (des nombres, aucun service Roblox), joué hors
-- Studio par le banc bugs1012. Interrupteur Features.ChaseResumeCalm (PROD) / ChaseResumeCalmDev (DEV et TEST), lu par
-- GuardService à chaque pas (Guard/Switch) ; valeurs : Config/Chase.Resume (règle complète en commentaire là-bas).
--
-- Cause du bond (« poursuite V3 de … à 139.1 studs/s (écart 80.2, distance de croisière 37.8, sa marche 75.5) ») : à la
-- reprise d'un objet tombé, la loi V3 (Guard/ChaseLaw.Speed) voit l'écart créé par la projection et donne son retour
-- marche + ReturnGain × (écart − D) = 75,5 + 1,5 × 42,4 = 139,1 studs/s, sous le seul plafond 3,5 × la marche.
--
-- API :
--   ChaseResume.LawGap(cfgV3, walk, gap) -> (number, boolean)
--       Reprise : l'écart donné à la loi (au plus la distance de croisière D de Guard/ChaseLaw.Distance) et si la reprise
--       continue (false dès que l'écart est revenu à D : la loi d'avant reprend).
--   ChaseResume.Ceiling(cfg, zoneSpeed, walk) -> number
--       Plafond de WalkSpeed : cfg.ZoneCapFactor × zoneSpeed, au moins la marche du voleur si cfg.KeepUpWithThief ;
--       math.huge si le facteur ou la vitesse de zone sont illisibles (rien ne change).

local ChaseLaw = require(script.Parent.ChaseLaw) :: any

local ChaseResume = {}

local function positive(value: any): boolean
	return type(value) == "number" and value == value and value > 0 and value < math.huge
end

function ChaseResume.LawGap(cfgV3: any, walk: number, gap: number): (number, boolean)
	local distance: number = ChaseLaw.Distance(cfgV3, walk)
	if gap ~= gap or gap <= distance then
		return gap, false
	end
	return distance, true
end

function ChaseResume.Ceiling(cfg: any, zoneSpeed: number, walk: number): number
	local factor = if type(cfg) == "table" then cfg.ZoneCapFactor else nil
	if not positive(factor) or not positive(zoneSpeed) then
		return math.huge
	end
	local cap = (factor :: number) * zoneSpeed
	if cfg.KeepUpWithThief ~= false and positive(walk) and walk > cap then
		cap = walk
	end
	return cap
end

return ChaseResume
