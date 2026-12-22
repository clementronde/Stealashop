--!strict
-- Roi de la colline (Cantin 21/12 : « une zone et un drapeau, on éjecte les autres à la batte, retour rapide, celui qui
-- reste le plus longtemps dedans gagne un objet » ; Features.HillEvent / HillEventDev). Lu par HillService (serveur) et
-- HillController (client). Le format (titre, bannière, pastille, durée) est dans Config/LiveEvents, Id EventId : un
-- événement live comme les autres, lancé par un admin (StartEvent) ou par une ligne du planning.
--
-- Toutes les valeurs sont V0, absentes du doc, à régler en jeu. Unités : secondes, studs.

local DeepFreeze = require(script.Parent.DeepFreeze)

local Hill = {
	EventId = "HillKing",
	-- Contrat proposé : un Model (ou une pièce) taggé, dont la pièce `Bounds` est le volume qui compte.
	ZoneTag = "HillZone",
	BoundsName = "Bounds",

	TickInterval = 0.25, -- relevé des joueurs dans la zone
	MaxStep = 1, -- temps compté au plus en un relevé (serveur figé un instant)

	MinPlayers = 2, -- joueurs sur le serveur pour lancer et pour marquer : seul, on ne gagne rien
	MinScore = 10, -- temps tenu au moins pour gagner l'objet
	MinDayLeft = 60, -- jour restant au moins pour lancer ; à la tombée de la nuit la manche finit et le gagnant est désigné

	-- Immobile : moins de AfkStuds en AfkSeconds ; il ne marque plus et ne bloque plus les autres tant qu'il ne bouge pas.
	AfkSeconds = 15,
	AfkStuds = 3,

	-- Objet du gagnant (Prize/Grant) : un colis de SA zone de référence (la plus haute braquée), aux chances des rayons, la
	-- plus haute rareté × 1,5. C'est le lot BOX de la roue et du cadeau de 15 min : environ un braquage réussi de plus.
	Prize = { Kind = "ZoneBox", Rule = "BestZone" },
	OwedRetry = 2, -- inventaire plein : nouvel essai toutes les OwedRetry s, tant que le gagnant est sur ce serveur

	LeaderGap = 10, -- entre deux annonces de changement de tête
	HintGap = 12, -- entre deux messages à un joueur qui ne marque pas, pour la même raison
	LastCall = 30, -- annonce du meneur quand il reste ce temps

	-- État répliqué, écrit par HillService seul, absent hors événement.
	StateAttribute = "HillState", -- Workspace : « Empty », « Held » ou « Contested »
	KingAttribute = "HillKing", -- Workspace : UserId de celui qui marque en ce moment
	ScoreAttribute = "HillScore", -- Player : secondes tenues, entières

	-- Écran facultatif de Clément (HillController) ; %d = secondes.
	Screen = "UI_Hill",
	ScoreText = "%ds",
	StatusTexts = {
		Empty = "THE HILL IS FREE",
		Contested = "CONTESTED!",
		Held = "%s HOLDS THE HILL",
	} :: { [string]: string },

	-- Textes du jeu, en anglais (Notify, au plus 200 caractères).
	Messages = {
		Started = "KING OF THE HILL! Stay ALONE at the flag to score. Bat the others out! %s left.",
		Enter = "You're on the hill! You score while no one else is inside.",
		Leader = "%s takes the lead on the hill: %ds!",
		LastCall = "%d seconds left! %s leads the hill with %ds.",
		LastCallNone = "%d seconds left! No one leads the hill yet.",
		Winner = "%s is the KING OF THE HILL with %ds!",
		NoWinner = "The hill is over: no one held it long enough.",
		Cancelled = "King of the Hill was stopped.",
		Prize = "You won the hill! %s", -- %s = message du lot (« Rare Golden Lamp… »)
		PrizeFull = "You won the hill, but your inventory is full: free a slot to get your item!",
	},
	-- Pourquoi un joueur dans la zone ne marque pas (HillService.blockOf) ; raison sans texte : rien n'est dit.
	Hints = {
		Carry = "You can't score while carrying an item.",
		Shield = "You can't score under your beginner shield.",
		Tutorial = "Finish the tutorial to play King of the Hill.",
		Idle = "Move to keep scoring!",
	} :: { [string]: string },
	-- Refus de lancement, lus par l'admin.
	Refusals = {
		NoZone = "King of the Hill: no hill in this map.",
		BadPlace = "King of the Hill: the hill must be in the corridor, outside the safe zone.",
		NoBat = "King of the Hill: free bat PvP is off.",
		Players = "King of the Hill: %d players needed.",
		Night = "King of the Hill: too close to night, try again at dawn.",
	},
}

export type Hill = typeof(Hill)

return DeepFreeze(Hill)
