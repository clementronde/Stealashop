--!strict
-- Compte à rebours de fête (idée 8 du 22/12 ; Features.CelebrationCountdown / …Dev, éteint partout) : dans la dernière minute avant
-- une heure choisie, tout le serveur voit un décompte, puis feux d'artifice, pluie d'objets et un titre pour ceux qui sont là.
-- Lu par CountdownService (serveur), Config/LiveEvents (format et pastille) et Config/Titles (titre). Valeurs et textes : V0.
--
-- Aucune date ici : un admin lance l'événement au panneau, ou les heures (une par passage : Paris, New York, Los Angeles…) se
-- lisent à chaud dans la clé ConfigKey (Creator Hub > le jeu > Configs), en secondes unix (UTC), séparées par des virgules.

local DeepFreeze = require(script.Parent.DeepFreeze)

local Countdown = {
	EventId = "Countdown", -- Id du format dans Config/LiveEvents

	-- La fête : son nom, le mot de zéro et le titre donné (un Id de Titles). Une autre fête : changer ces trois lignes et AJOUTER
	-- une ligne à Titles, sans jamais en retirer (un titre retiré disparaît chez ceux qui l'ont gagné).
	Party = "NEW YEAR",
	Wish = "HAPPY NEW YEAR!",
	TitleId = "NewYear",
	Titles = {
		{ Id = "NewYear", Label = "MIDNIGHT CREW", Desc = "Was here at zero on New Year" },
	},

	Seconds = 60, -- s de décompte
	-- Lancé par un admin moins de SnapWithin s avant une heure lue à chaud ou un multiple de SnapTo s (heure ronde) : le décompte vise
	-- cette heure exacte, la même sur tous les serveurs ; sinon il dure Seconds.
	SnapWithin = 300,
	SnapTo = 3600,
	-- Deux passages d'un même serveur sont à PassageGap s au moins : un clic de trop juste après zéro est refusé. Pas plus que
	-- SnapWithin - Seconds : un essai lancé trop tôt ne doit jamais bloquer la vraie heure.
	PassageGap = 240,

	Marks = { 30, 10 }, -- s restantes d'une annonce, en plus de celle du départ
	MarkHold = 3, -- s à l'écran d'une annonce de Marks (la file du haut doit être libre à zéro)
	LastSeconds = 5, -- les dernières secondes, une par une (Notify)

	Volleys = 6, -- salves de feux d'artifice, une toutes les VolleyGap s
	VolleyGap = 5,
	RainSeconds = 5 * 60, -- s de pluie d'objets (Config/ItemRain : rien ne tombe la nuit)

	ConfigKey = "Countdown_UnixTimes",
	RefreshSeconds = 60, -- s entre deux lectures de la clé : la poser 2 min au moins avant l'heure
	MaxTimes = 8, -- heures gardées au plus

	TickInterval = 0.2,

	Messages = {
		Effect = "Be here at zero: fireworks, item rain and a title to keep",
		In = "%s IN %s",
		Detail = "Be here at zero: fireworks and a title to keep!",
		Last = "%d...",
		Cancelled = "The countdown was cancelled.",
		Title = "You were here at zero: title %s unlocked!",
		-- Réponses à l'admin.
		Started = "%s countdown: zero in %s",
		StartedAlone = "%s countdown: zero in %s. Another event is running: it keeps going, and item rain only comes if it ends first.",
		Running = "The countdown is already running.",
		Done = "This countdown was just played on this server.",
	},
}

assert(Countdown.PassageGap <= Countdown.SnapWithin - Countdown.Seconds, "Config/Countdown : PassageGap trop long")

return DeepFreeze(Countdown)
