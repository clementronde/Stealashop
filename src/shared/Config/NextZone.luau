--!strict
-- Compte à rebours de la prochaine zone (L-721, Clément et Cantin, 10/12) : le mur de fin de la zone 6 (Part grise
-- NextZoneWall, SurfaceGui SG_NextZone, TextLabel Title et Countdown, posés par Clément) montre le temps restant avant
-- la prochaine mise à jour. Lu par NextZoneService (serveur : lit la date) et NextZoneController (client : écrit les
-- textes). Interrupteurs : Features.NextZoneCountdown (partout) et NextZoneCountdownDev (jeu DEV et TEST).
-- Décision de Cantin (10/12) : « NEW ZONE SOON » pour l'instant, AUCUNE date affichée tant qu'il n'en a pas confirmé une.
-- Unités : secondes unix (UTC), secondes.

local DeepFreeze = require(script.Parent.DeepFreeze)

local NextZone = {
	-- Date de la prochaine mise à jour, en secondes unix (UTC). 0 = aucune date : le mur dit « NEW ZONE / SOON ».
	-- Ne jamais écrire ici la date de la mise à jour : elle se règle sans republier par ConfigService (ConfigKey).
	DefaultUnix = 0,
	-- Creator Hub > le jeu > Configs : clé de type nombre (secondes unix, UTC), publiée. Absente, 0 ou illisible :
	-- DefaultUnix. DEV et PROD sont deux jeux : chacun a sa propre clé.
	ConfigKey = "NextZone_UnixTime",
	-- Le serveur relit ConfigService toutes les RefreshSeconds s et pose le résultat dans l'attribut UnixAttribute du
	-- Workspace (nombre ; 0 = aucune date), que les clients lisent.
	RefreshSeconds = 60,
	UnixAttribute = "NextZoneUnix",
	-- Noms du contrat (Contract/Models.NextZoneWall) : cherchés dans Workspace/Map par leur nom, jamais par chemin.
	WallName = "NextZoneWall",
	GuiName = "SG_NextZone",
	TitleName = "Title",
	CountdownName = "Countdown",
	-- Pas de date, ou date passée : le mur dit « NEW ZONE » (Title) et « SOON » (Countdown), deux mots lisibles chacun
	-- sur leur étiquette. Avec une date, Title reprend le texte posé par Clément (« NEW ZONE IN »).
	SoonTitle = "NEW ZONE",
	SoonCountdown = "SOON",
	-- Dernier jour : sous DaySeconds s restantes, le format passe de « 6d 23h 59m » à « 23h 59m 59s ».
	DaySeconds = 86400,
	-- Client : recherche du mur (le streaming peut l'amener tard) et de ses étiquettes, toutes les SearchSeconds s.
	SearchSeconds = 5,
}

return DeepFreeze(NextZone)
