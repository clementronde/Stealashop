-- perfserveur : juste après startBanc(). La liste d'exclusions posée ou gardée (Guard/Nav.KeepFilter), comptée.
do
	local nav = serverModule("GuardService")._Nav
	if nav and nav.KeepFilter then
		local keep = nav.KeepFilter
		nav.KeepFilter = function(list, both)
			local same = keep(list, both)
			if same then
				PS_KEPT += 1
			else
				PS_SET += 1
			end
			return same
		end
	end
end
function psComptes(label, frames, a)
	local s = frames * FRAME
	print(string.format("COMPTES %s : %.1f s, rayons %.0f/s, boîtes %.0f/s, chemins %.2f/s, vitesses d'animation %.1f/s (dont %.1f/s inchangées)",
		label, s, (RAYCASTS - a.r) / s, ((BLOCKCASTS or 0) - a.b) / s, (PS_PATHS - a.p) / s, (PS_SPEEDS - a.v) / s, (PS_SAME - a.m) / s))
end
function psDepuis()
	return { r = RAYCASTS, b = BLOCKCASTS or 0, p = PS_PATHS, v = PS_SPEEDS, m = PS_SAME, f = PS_FRAMES }
end
PS_DEBUT = psDepuis()
