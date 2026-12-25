--!strict
-- Compte à rebours de la prochaine zone (L-721, Clément et Cantin, 10/12) : le mur de fin de la zone 6 (Part grise
-- NextZoneWall, SurfaceGui SG_NextZone, TextLabel Title et Countdown, posés par Clément) montre le temps restant avant
-- la prochaine mise à jour. Lu par NextZoneService (serveur : lit la date) et NextZoneController (client : écrit les
-- textes). Interrupteurs : Features.NextZoneCountdown (partout) et NextZoneCountdownDev (jeu DEV et TEST).
-- Décision de Cantin (11/12, remplace celle du 10/12 « aucune date ») : « la date du mur pour les nouvelles zones, c'est
-- la date de la prochaine mise à jour, samedi 16 h » : sans date ponctuelle, le mur compte jusqu'au prochain rendez-vous
-- de la MAJ (Codes.NextUpdateAt, celui d'UpdateCountdown : samedi 16 h de Paris, heure d'été comprise).
-- Unités : secondes unix (UTC), secondes.

local DeepFreeze = require(script.Parent.DeepFreeze)

local NextZone = {
	-- Plus lu par le code depuis le 11/12 (la date par défaut est le prochain rendez-vous de la MAJ) ; gardé à 0.
	DefaultUnix = 0,
	-- Cantin 17/12 tard (« le compteur est pour ce samedi 16 h ; mets-le au samedi 16 h de la semaine prochaine ») : sans clé
	-- Configs, le mur ne vise jamais avant cette date ; ensuite, le rendez-vous
	-- du samedi reprend. 0 = aucun plancher. Appliqué par Codes.NextUpdateAt : « NEXT UPDATE IN » de la fenêtre Rewards suit aussi (25/12).
	-- 24/12 (Cantin : « tu mets 7 jours, samedi prochain ») : du 26/12/2026 au samedi 02/01/2027, 16 h de Paris = 15 h UTC.
	NotBefore = 1798902000,
	-- Creator Hub > le jeu > Configs : clé de type nombre (secondes unix, UTC), publiée. > 0 : date ponctuelle (prioritaire).
	-- Absente, 0 ou illisible : le prochain rendez-vous de la MAJ. Négative (V0 : -1) : « NEW ZONE / SOON », sans
	-- republier. DEV et PROD sont deux jeux : chacun a sa propre clé.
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
	-- Clé négative, ou date passée (jusqu'à la relecture suivante) : le mur dit « NEW ZONE » (Title) et « SOON » (Countdown), deux mots lisibles chacun
	-- sur leur étiquette. Avec une date, Title reprend le texte posé par Clément (« NEW ZONE IN »).
	SoonTitle = "NEW ZONE",
	SoonCountdown = "SOON",
	-- Dernier jour : sous DaySeconds s restantes, le format passe de « 6d 23h 59m » à « 23h 59m 59s ».
	DaySeconds = 86400,
	-- Client : recherche du mur (le streaming peut l'amener tard) et de ses étiquettes, toutes les SearchSeconds s.
	SearchSeconds = 5,
}

return DeepFreeze(NextZone)
