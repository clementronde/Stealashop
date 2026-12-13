--!strict
-- VanCountdown (partagé, Cantin 14/12 : « pour l'armored van, quand c'est marqué NEXT ZONE IN 14 seconds, il faut que le 14
-- secondes soit réactif : 14, 13, 12, un vrai décompte, sinon on ne sait pas où on en est ») : le texte du `Timer` de la
-- jauge BB_VanGauge (« NEXT ZONE IN 14s », posé par Clément, jamais écrit par le code jusqu'ici). Calcul pur : le client
-- (ArmoredVanController) l'écrit chaque seconde d'après l'attribut EndsAt du fourgon (heure serveur de la fin du trajet,
-- posé par ArmoredVanService), sans remote ni attribut de plus. Les paliers sont ceux de ArmoredVanService.V2Step.
-- Interrupteur Features.VanCountdown (PROD) / VanCountdownDev (DEV et TEST) ; coupé : le Timer garde son texte fixe.
-- Valeurs : Config/ArmoredVan.V2.Countdown.
--
-- API :
--   VanCountdown.Switch                                              nom de l'interrupteur
--   VanCountdown.Text(remaining, travelTime, stepTime, count, texts) -> string
--       remaining = secondes avant la fin du trajet (EndsAt - heure serveur) ; texts = { Next = "… %ds", Last = "…" }

local VanCountdown = {}

VanCountdown.Switch = "VanCountdown"

function VanCountdown.Text(remaining: number, travelTime: number, stepTime: number, count: number, texts: { Next: string, Last: string }): string
	local elapsed = math.clamp(travelTime - remaining, 0, travelTime)
	local step = math.clamp(math.floor(elapsed / stepTime) + 1, 1, count)
	if step >= count then
		return texts.Last
	end
	local left = math.max(math.ceil(step * stepTime - elapsed - 1e-6), 1)
	return string.format(texts.Next, left)
end

return VanCountdown
