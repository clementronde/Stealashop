--!strict
-- TreadmillSoundCalm (L-743, Clément 10/12 : l'ancien son du tapis était « un enfer sur Terre » ; Features.TreadmillSoundCalm /
-- TreadmillSoundCalmDev) : la règle du son calme des gains du tapis, sans Roblox (testée par un banc). Une seule voix, un tic
-- au plus toutes les MinGap s (Config/TreadmillFX.GainPops.Calm et Rhythm.Sound.Calm) ; les gains plus rapprochés restent
-- affichés, sans son. Le Sound lui-même (un seul objet relancé) est géré par GainController.
--
--   TreadmillSoundCalm.Allow(last, now, minGap) -> boolean   vrai si now - last >= minGap (last nil : le premier sonne)

local TreadmillSoundCalm = {}

-- 1e-6 s de tolérance : des gains à exactement 1 / minGap par seconde, sommés en flottants, ne perdent pas un tic.
function TreadmillSoundCalm.Allow(last: number?, now: number, minGap: number): boolean
	if last == nil then
		return true
	end
	return now - last >= minGap - 1e-6
end

return TreadmillSoundCalm
