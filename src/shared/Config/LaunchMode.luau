--!strict
-- Choix du profil de fonctions au démarrage d'un serveur (Cantin, 07/12 : « crée le mode V1 candidate sur le DEV. Je
-- veux pouvoir le sélectionner pour une séance de validation et garder le DEV habituel pour les chantiers en cours. Le
-- choix prend effet au démarrage d'un nouveau serveur, avant le chargement des profils. »).
--
-- Deux profils :
--   Dev          le DEV habituel : Config/Features tel qu'il est écrit, strictement comme avant (profil par défaut) ;
--   V1Candidate  la configuration prévue pour la sortie de la V1 (Config/LaunchProfile, généré par
--                tools/ironix/profil-lancement.pl). Règle de Cantin du 10/12 : « DEV moins les exclusions de Cantin » :
--                toute fonction allumée dans le DEV (X ou XDev) est allumée, sauf celles que Cantin a exclues
--                explicitement (et les outils de test coupés pour une raison technique) ; chaque fonction est lue par
--                son X, toute variante XDev éteinte.
--                Achats Robux pendant une séance candidate (chef code et Cantin, 07/12 ; Config/ProductIds) :
--                  - dans Studio : PERMIS. Un achat y est un achat de test (« This is a test purchase », aucun Robux
--                    pris, ProcessReceipt appelé comme d'habitude) : c'est là que se testent les prix et les achats ;
--                  - dans le jeu DEV publié : COUPÉS (Features.V1CandidatePurchases à false dans le profil) : la
--                    boutique s'ouvre avec les offres du jour J, chaque carte dit « Not available in test », rien ne
--                    s'achète ; à permettre seulement par la clé Feature_V1CandidatePurchases = true (Configs du DEV) ;
--                  - dans le jeu DEV publié, un client qui n'a pas encore reçu l'état du serveur (il ignore si la
--                    séance est candidate) n'ouvre aucun achat jusqu'à sa réception, quel que soit le profil.
--
-- Comment choisir (le choix ne vaut que pour le serveur qui démarre ; un serveur lancé ne change jamais de profil) :
--   Studio      en Edit, avant le Play, dans la barre de commande :
--                   game.ServerScriptService:SetAttribute("LaunchProfile", "V1Candidate")
--               retour au DEV habituel :
--                   game.ServerScriptService:SetAttribute("LaunchProfile", nil)
--               ("Dev" force le DEV habituel même si la clé distante ci-dessous demande V1Candidate.) L'attribut reste
--               dans la place tant qu'on ne le retire pas : il vaut pour tous les Play de cette place, jamais hors Studio.
--   Jeu publié  Creator Hub > le jeu DEV > Configs : une clé booléenne « LaunchProfile_V1Candidate » = true, publiée ;
--               false ou clé absente : le DEV habituel. Lue au démarrage dans la même réponse de ConfigService que les
--               clés Feature_X, avec le même délai (Config/LiveFeatures.BootWaitSeconds). Elle vaut aussi pour un Play
--               de Studio sans attribut (DÉCISION OUVERTE : V0 ainsi).
-- Priorité : attribut de Studio > clé distante > Dev.
--
-- Où c'est branché : Shared/LiveFeatures (le seul point commun de toutes les lectures de Config/Features) pose le profil
-- sous les clés Feature_X avant de rendre la table : commande d'admin > clé Feature_X > profil > fichier. Le serveur dit
-- le profil aux clients par un attribut du module Config/Features, posé avant ReadyAttribute : le client le lit dans
-- la même attente (ClientWaitSeconds au plus) et applique le même module généré.
--
-- Si la configuration distante tarde (aucune réponse dans BootWaitSeconds) : le serveur démarre sur le profil Dev (ou
-- sur celui de l'attribut de Studio). Si la réponse tardive demande un autre profil, RIEN n'en est appliqué (un profil à
-- moitié chargé serait un mélange jamais joué) : le serveur garde son profil toute sa vie et le dit tout de suite
-- (ligne d'erreur dans la sortie, message à l'écran des admins) ; il faut un nouveau serveur.
--
-- Lu par Shared/LaunchProfile (logique), LaunchProfileService et LaunchProfileController (rapport de démarrage).

local DeepFreeze = require(script.Parent.DeepFreeze)

local LaunchMode = {
	-- false = aucun profil nulle part : ni attribut ni clé lus, Config/Features comme avant.
	Enabled = true,
	-- Le profil sans aucun changement.
	Default = "Dev",
	-- Jeux où un profil peut se charger (Config/GameEnv). La PROD et tout autre jeu : jamais, quelle que soit la valeur
	-- posée. DÉCISION OUVERTE (Cantin : « uniquement sur le DEV » ; le brief du chef disait « DEV/TEST ») : V0 = le jeu
	-- DEV seul ; TEST et LAB ignorent la demande et le disent dans la sortie.
	Games = { Dev = true, Test = false, Lab = false },
	-- Studio : attribut (texte) de ServerScriptService, lu par le serveur seulement.
	StudioAttribute = "LaunchProfile",
	-- ConfigService : clé booléenne KeyPrefix .. <profil> (« LaunchProfile_V1Candidate »).
	KeyPrefix = "LaunchProfile_",
	-- Attributs du module Config/Features posés par le serveur avant ReadyAttribute (lus par les clients).
	ProfileAttribute = "LaunchProfile",
	FingerprintAttribute = "LaunchProfileFingerprint",
	-- Attributs du même module posés par LaunchProfileService une fois les services chargés : la valeur en vigueur de
	-- chaque interrupteur côté serveur (une lettre par interrupteur, dans l'ordre des noms), les valeurs lues par les
	-- modules de Config côté serveur, l'alerte en cours (absent : aucune).
	FlagsAttribute = "LaunchFlags",
	ReadingsAttribute = "LaunchReadings",
	AlertAttribute = "LaunchAlert",
	-- Client : attente maximale de FlagsAttribute avant de comparer (au-delà : « pas reçu », dit dans la sortie).
	ClientCompareWaitSeconds = 20,
	-- Toutes les lignes du mode dans la sortie commencent ainsi (serveur et client).
	LogPrefix = "[V1Candidate]",
	-- Alerte (profil demandé pas chargé, ancienne économie…) : message à l'écran des admins à leur arrivée, puis toutes
	-- les AlertRepeatSeconds s tant qu'elle dure. Contrôle toutes les WatchSeconds s (réponse tardive de ConfigService).
	AlertRepeatSeconds = 60,
	WatchSeconds = 2,
	-- Textes montrés aux seuls admins (remote Notify, 200 caractères au plus), en anglais comme le reste du jeu.
	Messages = {
		Loaded = "V1 CANDIDATE profile loaded: %d on, %d off, %d gap(s). See [V1Candidate] in the output.",
		-- %s : la raison en bref, puis la table de l'économie en vigueur.
		NotLoaded = "V1 CANDIDATE was requested but is NOT loaded (%s). This server runs the usual DEV, economy table %s. Start a new server.",
		NotLoadedOld = "V1 CANDIDATE was requested but is NOT loaded (%s). This server runs the OLD economy (table %s). Start a new server.",
		OldEconomy = "V1 CANDIDATE runs on the OLD economy (table %s). Profiles are converted. Stop and check the output.",
		-- Serveur publié dont ConfigService n'a pas répondu au démarrage (%s : la table de l'économie en vigueur).
		ConfigUnread = "Remote config was not read at startup: this server runs the usual DEV (economy table %s). If a V1 CANDIDATE session was announced, start a new server.",
		Gaps = "V1 CANDIDATE: %d value(s) differ from the launch table. See [V1Candidate] in the output.",
		ClientGap = "V1 CANDIDATE: this client reads %d switch(es) differently from the server. See the client output.",
		ClientProfile = "The server runs the %s profile but this client did NOT load it. Rejoin, and check the client output.",
	},
	-- Parcours de la première séance (LaunchProfileService, LaunchProfileController) : lignes datées dans la sortie,
	-- seulement quand un profil est chargé. Rien n'est posé dans la place.
	Course = {
		Enabled = true,
		PollSeconds = 1,
		-- Écran de la boutique Robux dont le client relève les cartes à l'ouverture (nom du ScreenGui).
		ShopScreen = "UI_RobuxShop_v2",
	},
}

export type LaunchMode = typeof(LaunchMode)

return DeepFreeze(LaunchMode)
