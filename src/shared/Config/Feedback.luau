--!strict
-- Boîte aux lettres du hub (Clément, validée par Cantin le 11/12 ; Features.FeedbackBox / FeedbackBoxDev) : le joueur
-- s'approche de la boîte, un petit écran (UI_Feedback) s'ouvre, il écrit un message et envoie. Le serveur filtre le
-- texte (TextService:FilterStringAsync, obligatoire), borne la longueur, le nombre par jour et le délai entre deux
-- messages, puis le range dans la DataStore Store (une clé par jour UTC). Lu par FeedbackService (serveur : règles,
-- stockage, commande « /feedback ») et FeedbackController (client : prompt, écran). Toutes les valeurs sont V0
-- proposées (Cantin, 11/12), absentes du doc.
--
-- Lecture des messages : commande de chat « /feedback [n] » (admin seulement, AdminService.IsAdmin) ou Open Cloud
-- DataStore : DataStore « Feedback_v1 » (portée global), clé « AAAA-MM-JJ » (jour UTC), valeur
-- { Entries = { { t, uid, v, zone, job, text } … }, Lost = n, Trimmed = n }. Audit du 15/12 (Features.RtbfKeysFix / …Dev,
-- droit à l'effacement) : entrées écrites sans uid (clé partagée par tous les joueurs).

local DeepFreeze = require(script.Parent.DeepFreeze)

local Feedback = {
	-- Tag posé par Clément sur l'objet « boîte aux lettres » du hub (Model ou pièce) ; le prompt se pose dessus.
	Tag = "FeedbackBox",
	-- Écran de Clément (contrat : Contract/UI) ; absent, une version grise est construite par le code.
	ScreenName = "UI_Feedback",
	-- Longueur du message en caractères (après nettoyage des espaces et des caractères de contrôle).
	MinLength = 10,
	MaxLength = 300,
	-- Au plus PerDay messages par joueur et par jour UTC (compté dans le profil, valable sur tous les serveurs), et au
	-- moins CooldownSeconds s entre deux.
	PerDay = 5,
	CooldownSeconds = 25,
	-- L-858 (13/12 ; Features.FeedbackKind / FeedbackKindDev) : catégorie du message, choisie sur l'écran (BugButton ou
	-- IdeaButton). Elle voyage dans le texte de SendFeedback, en préfixe exact (Net/Definitions inchangé) : le serveur
	-- l'enlève (Feedback.Unwrap), refuse tout texte sans préfixe connu (« BadKind ») et range la clé « kind » dans l'entrée.
	-- Interrupteur coupé : texte brut sans préfixe, entrées sans « kind », comme avant.
	Kinds = { bug = "[BUG] ", idea = "[IDEA] " },
	-- Limite en octets de SendFeedback (miroir de Net/Definitions) et plus long préfixe : le client borne la saisie à
	-- WireMaxBytes - PrefixMaxBytes octets pour que préfixe + texte passent toujours Net.
	WireMaxBytes = 1200,
	PrefixMaxBytes = 7,
	-- Prompt de proximité (côté client).
	PromptAction = "Send feedback",
	PromptObject = "Mailbox",
	PromptDistance = 10,
	PromptHold = 0.3,
	-- DataStore : une UpdateAsync par jour présent dans la file, vidée toutes les FlushSeconds s et à la fermeture.
	Store = "Feedback_v1",
	FlushSeconds = 30,
	MaxQueue = 200, -- messages gardés en mémoire entre deux écritures (au-delà : les plus anciens perdus, comptés dans Lost)
	MaxPerKey = 1000, -- messages gardés par clé de jour (au-delà : les plus anciens retirés, comptés dans Trimmed)
	-- Commande de chat d'admin : « /feedback [n] » liste les n derniers messages dans la sortie du serveur.
	ChatAlias = "/feedback",
	ReadDefault = 10,
	ReadMax = 30,
	ReadDays = 7, -- jours relus au plus pour trouver n messages
	-- Repli DEV seulement (aucune boîte taggée dans la map) : petite pièce posée près du point d'apparition.
	FallbackName = "Mailbox_Fallback",
	FallbackDelay = 5,
	-- Textes du jeu (anglais). Le serveur envoie Status (clé de Messages) et le texte.
	Messages = {
		Sent = "Thanks! Your message was sent to the team.",
		Empty = "Write a message first.",
		TooShort = "Write a bit more (at least %d characters).",
		TooLong = "Too long (at most %d characters).",
		Cooldown = "Please wait a few seconds before sending another message.",
		DayLimit = "That's enough for today, thank you! Come back tomorrow.",
		FilterFailed = "We couldn't check your message right now. Try again later.",
		Unavailable = "Feedback is not available right now.",
		PickKind = "Pick BUG or IDEA first.",
		BadKind = "We couldn't send that. Please close the window and try again.",
		Disabled = "Feedback is not available right now.",
	},
}

-- Texte propre : sauts de ligne unifiés, caractères de contrôle retirés (sauf le saut de ligne), espaces de tête et de
-- fin retirés, au plus deux sauts de ligne de suite.
function Feedback.Normalize(text: string): string
	local clean = string.gsub(text, "\r\n?", "\n")
	clean = string.gsub(clean, "[%z\1-\9\11\12\14-\31\127]", "")
	clean = string.gsub(clean, "\n\n\n+", "\n\n")
	clean = string.match(clean, "^%s*(.-)%s*$") or ""
	return clean
end

export type Status = "Ok" | "Empty" | "TooShort" | "TooLong"

-- Contrôle de longueur d'un texte déjà nettoyé : (statut, longueur en caractères). UTF-8 invalide = Empty.
function Feedback.Check(text: string): (Status, number)
	local length = utf8.len(text)
	if length == nil or length == 0 then
		return "Empty", 0
	elseif length < Feedback.MinLength then
		return "TooShort", length
	elseif length > Feedback.MaxLength then
		return "TooLong", length
	end
	return "Ok", length
end

-- Texte du joueur pour un statut (« %d » rempli avec la borne).
function Feedback.Message(status: string): string
	local text = (Feedback.Messages :: any)[status] or Feedback.Messages.Unavailable
	if status == "TooShort" then
		return string.format(text, Feedback.MinLength)
	elseif status == "TooLong" then
		return string.format(text, Feedback.MaxLength)
	end
	return text
end

-- Clé de jour UTC d'une date.
function Feedback.DayKey(unix: number): string
	return os.date("!%Y-%m-%d", unix) :: string
end

-- Texte envoyé au serveur : la catégorie (clé de Kinds) en préfixe.
function Feedback.Wrap(kind: string, text: string): string
	return ((Feedback.Kinds :: any)[kind] :: string) .. text
end

-- Sépare le préfixe de catégorie du texte : (clé de Kinds, texte), ou (nil, texte) si aucun préfixe exact ne commence le
-- texte (faux, inconnu, minuscules, espace de tête).
function Feedback.Unwrap(raw: string): (string?, string)
	for kind, prefix in Feedback.Kinds :: any do
		if string.sub(raw, 1, #prefix) == prefix then
			return kind, string.sub(raw, #prefix + 1)
		end
	end
	return nil, raw
end

export type Feedback = typeof(Feedback)

return DeepFreeze(Feedback)
