--!strict
-- Logique pure du compte à rebours de la prochaine zone (L-721 ; aucun service Roblox : testable hors Studio).
-- Réglages : Config/NextZone. Texte du mur à partir de la date (secondes unix) et de l'heure du serveur.

local NextZoneCountdown = {}

export type Text = { soon: boolean, countdown: string? }

-- Temps restant écrit : « 6d 23h 59m » (au moins daySeconds restantes, minutes arrondies vers le bas), puis
-- « 23h 59m 59s » le dernier jour. Les secondes sont arrondies vers le haut (jamais 0 avant la date).
function NextZoneCountdown.Format(remaining: number, daySeconds: number): string
	local total = math.max(0, math.ceil(remaining))
	if total >= daySeconds then
		local days = total // 86400
		local hours = (total % 86400) // 3600
		local minutes = (total % 3600) // 60
		return string.format("%dd %02dh %02dm", days, hours, minutes)
	end
	return string.format("%02dh %02dm %02ds", total // 3600, (total % 3600) // 60, total % 60)
end

-- unix <= 0 (aucune date), illisible ou passé : soon = true. Sinon le texte du compte à rebours.
function NextZoneCountdown.Compute(unix: number, now: number, daySeconds: number): Text
	if type(unix) ~= "number" or unix ~= unix or unix <= 0 or unix - now <= 0 then
		return { soon = true, countdown = nil }
	end
	return { soon = false, countdown = NextZoneCountdown.Format(unix - now, daySeconds) }
end

return NextZoneCountdown
