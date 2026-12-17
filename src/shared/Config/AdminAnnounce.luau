--!strict
-- Annonces des admins (Cantin, 11/12, jeu public) : section ANNOUNCE du panneau admin (onglet à part, AnnounceSection),
-- un message envoyé à TOUS les joueurs de TOUS les serveurs, montré en haut de l'écran, au-dessus de toutes les UI.
-- Lu par AdminAnnounceService (serveur : filtre, MessagingService, validation), AdminService (commande Announce, remote
-- AdminAnnounce), AdminController (onglet) et AdminAnnouncementController (bandeau). Derrière Features.AdminAnnounce
-- (partout) / AdminAnnounceDev (jeu DEV, TEST, LAB). Toutes les valeurs sont V0 proposées (Cantin, 11/12), absentes du doc.
--
-- V0 : pas de rattrapage. Une annonce ne vit que dans les messages MessagingService : un serveur qui démarre après
-- l'envoi ne la montre pas, un joueur qui arrive pendant qu'elle est affichée non plus.

local DeepFreeze = require(script.Parent.DeepFreeze)

local AdminAnnounce = {
	-- Longueur du message en caractères (UTF-8), après nettoyage (balises < > et caractères de contrôle retirés).
	MinLength = 1,
	MaxLength = 150,
	-- Durée d'affichage en secondes (nombre entier) ; DefaultSeconds quand la case du panneau est vide.
	MinSeconds = 3,
	MaxSeconds = 120, -- 12/12 (Cantin, V0) : de 3 à 120 s, au choix de l'admin (avant : 30)
	DefaultSeconds = 8,
	-- Limite d'envoi : une annonce au plus toutes les Cooldown s par admin (sur le serveur où il joue).
	Cooldown = 10,
	-- Cantin 17/12 (Features.AdminAnnounceNoCooldown / …Dev) : allumé, plus de Cooldown ni de « Wait » ; seul garde-fou, invisible :
	-- le débit du remote AdminAnnounce (Net/Definitions, RatePerSecond = 1 : un double clic dans la même seconde n'envoie qu'une
	-- annonce). Coupé : Cooldown, comme avant.
	-- Cantin 17/12 (Features.AdminAnnounceClear / …Dev) : bouton ClearAnnounceButton de la section ANNOUNCE (remote
	-- AdminAnnounceClear) : retire tout de suite les annonces écrites de cet admin, montrées ou en attente dans la file du haut,
	-- sur ce serveur et, si sa dernière annonce est partie à tous les serveurs, partout (message Kind = "Clear" sur Topic).
	-- MessagingService : sujet et version du format { V, Kind = "Announce", Nonce, Text, Seconds, SentAt, By, ByName, Job }.
	Topic = "AdminAnnounce_v1",
	Version = 1,
	-- Écart d'horloge toléré entre deux serveurs (s) : un message daté de plus tard que maintenant + ClockSkew est refusé.
	ClockSkew = 60,
	-- Attribut posé sur chaque admin de Config/Admin.UserIds quand l'interrupteur est allumé : l'onglet ANNOUNCE n'est
	-- montré qu'alors.
	OnAttribute = "AdminAnnounceOn",
	-- Bandeau (client) : écran facultatif de Clément (Contract/UI : Banner, Banner.Message), sinon le repli construit par
	-- le code. DisplayOrder : au-dessus de tous les écrans du jeu (le plus haut connu : UI_Loading, 1000 ; dans le code,
	-- 100 au plus) ; au moment d'afficher, le contrôleur monte encore au-dessus du plus haut ScreenGui du PlayerGui.
	Screen = "UI_Announcement",
	DisplayOrder = 10000, -- 17/12 : au-dessus du film V29 de Clément (ShelfOpen/V29/Rendu, 9900) ; avant : 1001
	-- Apparition et disparition du bandeau (s).
	FadeIn = 0.2,
	FadeOut = 0.25,
	-- L-856 (Clément, UI-019 v5 ; Features.AdminPanelV5 / AdminPanelV5Dev) : annonces façon chat. Écran facultatif de Clément
	-- UI_AnnounceChat (Root, Line caché : Avatar, AuthorLabel, MessageLabel), sinon un repli gris construit par le code. Une ligne
	-- par annonce (tête et nom de l'auteur, texte sans fond), ChatSeconds s chacune, puis elle s'efface en ChatFade s ; au plus
	-- ChatMaxLines lignes (la plus ancienne part la première). Valeurs V0 (7 s : demande de Clément).
	ChatScreen = "UI_AnnounceChat",
	ChatSeconds = 7,
	ChatFade = 0.4,
	ChatMaxLines = 5,
	-- L-895 (Clément, UI-019 grande annonce ; Features.AdminAnnounceBig / AdminAnnounceBigDev) : allumé, au plus ChatMaxLinesBig
	-- lignes (3 : à 667 × 317, 4 annonces de 2 lignes dépassent l'écran) et Root.FitScale (UIScale de Clément) =
	-- clamp(min(largeur / FitRefWidth, hauteur / FitRefHeight), FitMin, FitMax), avec le ViewportSize du joueur.
	-- Coupé : ChatMaxLines et FitScale intact, comme avant. Envoi : MaxLengthBig (AdminAnnounceService.MaxLength).
	ChatMaxLinesBig = 3,
	-- Longueur permise à l'envoi allumé (Clément : au-delà de 2 lignes l'annonce finit par « ... ») ; coupé : MaxLength (150).
	MaxLengthBig = 70,
	FitRefWidth = 667,
	FitRefHeight = 317,
	FitMin = 0.8,
	FitMax = 2.8,
	-- Textes du jeu (anglais), réponses au panneau admin.
	Messages = {
		Off = "Announcements are off (Features.AdminAnnounce).",
		NotListed = "Announcements: listed admins only.",
		BadLength = "Message must be %d to %d characters.",
		BadSeconds = "Duration must be %d to %d seconds.",
		Cooldown = "Wait %d s before the next announcement.",
		Busy = "Already sending an announcement.",
		FilterFailed = "Text filter failed: announcement not sent. Try again.",
		Sent = "Announcement sent to all servers (%d s).",
		SentFiltered = "Announcement sent to all servers (%d s). Some words were filtered.",
		SentLocal = "Announcement shown on THIS server only (%s)",
		-- Cantin 17/12 (Features.AdminAnnounceClear) : réponses au bouton ClearAnnounceButton.
		ClearOff = "Clearing announcements is off (Features.AdminAnnounceClear).",
		Cleared = "Your announcement was removed on all servers.",
		ClearedLocal = "Your announcement was removed on THIS server.",
		ClearedLocalFailed = "Your announcement was removed on THIS server only (%s)",
		Clearing = "Removing your announcement...",
	},
}

export type AdminAnnounce = typeof(AdminAnnounce)

return DeepFreeze(AdminAnnounce)
