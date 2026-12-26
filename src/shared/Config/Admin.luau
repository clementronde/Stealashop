--!strict
-- Panel admin (vague 29, liaison L-108 point 4 ; écran UI_Admin de Clément, docs/claude/notes/ui-admin.md) : qui
-- est admin et quelles commandes existent. Lu par le serveur (AdminService, qui décide et revalide tout) et par le
-- client (AdminController). Toutes les valeurs sont V0 proposées, absentes du doc.
--
-- Qui est admin (décidé par AdminService seul ; l'attribut IsAdmin = true du Player ne sert qu'à l'affichage) :
--   - en Studio, tout le monde (StudioEveryone) ;
--   - un UserId de UserIds ;
--   - un membre du groupe du studio de rang MinGroupRank ou plus. GroupId = 0 : le groupe propriétaire du jeu
--     (game.CreatorId quand game.CreatorType est Group). Aucun GroupId n'existait encore dans Config.
--
-- Remote AdminCommand(commandId, target?, value?, text?, text2?) (Net/Definitions) :
--   target = joueur visé, présent sur le serveur (absent = celui qui envoie) ; value (nombre), text et text2
--   (Id) = arguments de la commande, décrits dans Args. Le serveur revalide tout (bornes, Id connus).
--   Réponse au seul admin : AdminResult(commandId, ok, message), affiché dans UI_Admin.Root.StatusLabel.
--
-- Une commande : Id, Section (section de UI_Admin), Target (agit sur un joueur), StudioOnly (passe par un crochet
-- de test Studio : refusée sur un serveur en ligne pour l'instant), DevOnline (a506 : une commande StudioOnly aussi
-- permise sur un serveur en ligne des jeux DEV et TEST, Config/GameEnv.IsDevLike, jamais en PROD ; AdminService y
-- appelle le service directement, sans crochet), Args (texte lisible : ce que portent value, text et text2). Les
-- listes de choix (objets, raretés, auras…) viennent de Shared/AdminLists.

local DeepFreeze = require(script.Parent.DeepFreeze)

-- a486 : table de l'économie à appliquer par-dessus les nombres de ce fichier (Config/Economy.Override : la table 2
-- quand elle est active). nil avec la table 1, ou sans le module (bancs à liste de modules fixe, comme dans
-- Config/Items) : les nombres écrits dans ce fichier, qui SONT la table 1, ne sont jamais remplacés.
local ECO: any = (function(): any
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild("Economy")
	end)
	if found and module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" and type(result.Override) == "table" and type(result.Override.Version) == "number" then
			return result.Override
		end
	end
	return nil
end)()

-- Cantin 13/12 (décision n° 9 ; Features.AdminEventCleanup, ou AdminEventCleanupDev dans le jeu DEV, Config/ProductIds.IsDev) :
-- allumé, Night et Day ne sont plus dans OnlineEvents (plus bas). Config/Features et Config/ProductIds cherchés sans erreur
-- (bancs à liste de modules fixe : sans Config/Features, coupé ; sans Config/ProductIds, PROD).
local EVENT_CLEANUP: boolean = (function(): boolean
	local function sibling(name: string): any
		local found, module = pcall(function(): any
			return script.Parent:FindFirstChild(name)
		end)
		if not found or module == nil then
			return nil
		end
		local ok, result = pcall(require, module :: any)
		return if ok and type(result) == "table" then result else nil
	end
	local features = sibling("Features")
	if features == nil then
		return false
	elseif features.AdminEventCleanup == true then
		return true
	elseif features.AdminEventCleanupDev ~= true then
		return false
	end
	local ids = sibling("ProductIds")
	return ids ~= nil and ids.IsDev == true
end)()

-- Lot D du 16/12 (Features.AdminFixes1612, ou AdminFixes1612Dev dans le jeu DEV) : allumé, la commande GiveWeapon existe (plus
-- bas). Lu au chargement, comme EVENT_CLEANUP (sans Config/Features ni Config/ProductIds, bancs : coupé, 25 commandes comme avant).
local FIXES_1612: boolean = (function(): boolean
	local function sibling(name: string): any
		local found, module = pcall(function(): any
			return script.Parent:FindFirstChild(name)
		end)
		if not found or module == nil then
			return nil
		end
		local ok, result = pcall(require, module :: any)
		return if ok and type(result) == "table" then result else nil
	end
	local features = sibling("Features")
	if features == nil then
		return false
	elseif features.AdminFixes1612 == true then
		return true
	elseif features.AdminFixes1612Dev ~= true then
		return false
	end
	local ids = sibling("ProductIds")
	return ids ~= nil and ids.IsDev == true
end)()

export type Command = {
	Id: string,
	Section: string,
	Target: boolean,
	StudioOnly: boolean?,
	DevOnline: boolean?,
	Args: string,
}

local Commands: { Command } = {
	-- StatsSection : montant ajouté (1 à MaxAmount).
	{ Id = "GiveCash", Section = "Stats", Target = true, Args = "value = amount" },
	{ Id = "GiveSpeed", Section = "Stats", Target = true, Args = "value = amount" },
	-- BaseSection : niveau acheté de Config/Upgrades (0 au MaxLevel) ; boutique et rayons : 1 à 5.
	{ Id = "SetTreadmill", Section = "Base", Target = true, Args = "value = level (0 to MaxLevel)" },
	-- Niveau de boutique k (ShopStageService : k rayons montrés) : le minimum de présentoirs pour l'atteindre.
	{ Id = "SetShopLevel", Section = "Base", Target = true, Args = "value = shop level (1 to 5)" },
	-- k rayons pleins : 4 × (k − 1) présentoirs achetés.
	{ Id = "SetRayons", Section = "Base", Target = true, Args = "value = rayons (1 to 5)" },
	-- GiveSection, une commande par sorte.
	{ Id = "GiveItem", Section = "Give", Target = true, Args = "text = ItemId, text2 = mutation Id (optional), value = zone (Secret only, optional)" },
	{ Id = "GiveBox", Section = "Give", Target = true, Args = "text = rarity Id, value = zone (optional)" },
	{ Id = "GiveAura", Section = "Give", Target = true, Args = "text = aura Id" },
	{ Id = "GiveTrail", Section = "Give", Target = true, Args = "text = trail Id" },
	-- a506 (Cantin, 27/11 : vidéos de Clément sur TEST) : GivePotion, GiveGamepass et SetSkill aussi en ligne sur DEV et TEST.
	{ Id = "GivePotion", Section = "Give", Target = true, StudioOnly = true, DevOnline = true, Args = "text = potion Id" },
	-- Drapeau de test pour la session (crochet MonetizationTest) : jamais un achat ni un reçu.
	{ Id = "GiveGamepass", Section = "Give", Target = true, StudioOnly = true, DevOnline = true, Args = "text = pass key (VIP…)" },
	-- Pas encore à l'écran : niveau d'une compétence de l'arbre.
	{ Id = "SetSkill", Section = "Base", Target = true, StudioOnly = true, DevOnline = true, Args = "text = skill Id, value = level" },
	-- EventsSection : Truck (value = zone, au hasard sinon), Night ou Day (value = durée en s, facultative),
	-- Fortune, FortuneOpen, FortuneSeal (vague 39, Fortune Tower ; sans value) : Studio seulement (refusés en ligne
	-- par AdminService). Vague 51 (a167) : un Id de Config/LiveEvents (événement live sur ce serveur, tout de suite)
	-- ou StopLiveEvent (arrête l'événement live en cours), permis en ligne.
	{ Id = "StartEvent", Section = "Events", Target = false, Args = "text = event Id, value = zone or seconds (optional)" },
	-- TeleportSection : 0 = zone safe (sa boutique), 1 à 6 = zone.
	{ Id = "Teleport", Section = "Teleport", Target = true, Args = "value = zone (0 to 6)" },
	-- DangerSection : text = ResetConfirm (le client l'envoie au second clic). Le joueur est renvoyé du serveur,
	-- son profil est vidé juste avant la sauvegarde (achats Robux gardés).
	-- N9 (Cantin 21/12, Features.ProdProfileReset / …Dev) : text2 = nom de la cible, permise en PROD aux admins de UserIds, copie
	-- du profil d'abord ; text = RestoreConfirm rend la dernière copie.
	{ Id = "ResetProfile", Section = "Danger", Target = true, Args = "text = ResetConfirm (or RestoreConfirm), text2 = target name" },
	-- a527 (Cantin, 28/11, pour une vidéo ; Features.AdminForceUnbox / AdminForceUnboxDev) : ForceSection. Le prochain colis
	-- que l'admin ouvre LUI-MÊME (rayon PNJ ou d'événement) donne cet objet, à ce poids, avec cette mutation d'effet ;
	-- une seule fois, puis effacé (aussi au départ du joueur). text = ForceClear : choix effacé.
	{ Id = "ForceNextUnbox", Section = "Force", Target = false, Args = "text = ItemId (or ForceClear), value = kg, text2 = effect mutation Id (optional)" },
	-- 11/12 (Clément, validé par Cantin ; Features.AdminAbuse / AdminAbuseDev) : onglet ADMIN ABUSE (AdminAbuseSection). Un
	-- boost de Config/AdminAbuse pour TOUS les serveurs (AdminAbuseService), admins de UserIds seulement ; text = StopAll
	-- (AdminAbuse.StopId) les arrête tous partout, text = Stop (StopOneId) arrête le seul boost de text2. 12/12 : plusieurs
	-- boosts à la fois, multiplicateur et durée tapés (Config/AdminAbuse : bornes, formats).
	{ Id = "AdminAbuse", Section = "AdminAbuse", Target = false, Args = "text = boost Id (or StopAll, or Stop with text2 = boost Id), value = multiplier (0.1 to 100), text2 = duration (15, 2.5, 90m, 2h, 1h30)" },
	-- 11/12 (Cantin ; Features.AdminAnnounce / AdminAnnounceDev) : onglet ANNOUNCE (AnnounceSection). Un message pour TOUS
	-- les joueurs de TOUS les serveurs (AdminAnnounceService, Config/AdminAnnounce), admins de UserIds seulement. Envoyée
	-- par le remote AdminAnnounce (texte de 150 caractères, trop long pour AdminCommand).
	{ Id = "Announce", Section = "Announce", Target = false, Args = "text = message (1 to 150 characters), value = seconds (3 to 120, optional)" },
	-- L-797 (Clément, 12/12, vidéos ; Features.AdminTargetBoosts / AdminTargetBoostsDev ; Config/AdminTarget) : section
	-- TargetBoostSection, pour le joueur ciblé (AdminTargetService ; admins de UserIds seulement, permises en PROD, toujours au
	-- journal). text = Config/AdminTarget.ClearText retire le boost ou le titre donné.
	{ Id = "MegaLuck", Section = "TargetBoost", Target = true, Args = "value = luck factor (more than 1, up to 1000) for the next box, or text = Clear" },
	{ Id = "MegaLock", Section = "TargetBoost", Target = true, Args = "text = duration (10s to 24h: 45s, 10, 90m, 2h) or Clear" },
	{ Id = "MegaForce", Section = "TargetBoost", Target = true, Args = "text = duration (10s to 24h; 5 min if empty) or Clear" },
	{ Id = "GiveTitle", Section = "TargetBoost", Target = true, Args = "text = title Id of Config/Titles (this session), or Clear" },
	-- L-856 (panneau v5, Features.AdminPanelV5 / AdminPanelV5Dev ; refusées coupé) : l'admin abuse sur CE serveur seulement
	-- (mêmes arguments qu'AdminAbuse ; rien n'est écrit dans le MemoryStore ni publié), et le RESET d'un seul poste de la cible
	-- (PanelV5.ResetStats ; text2 = ResetConfirm, tapé par l'admin). ResetStat n'est pas dans ProdSafety.Allowed (refusée en PROD).
	{ Id = "AdminAbuseHere", Section = "AdminAbuse", Target = false, Args = "like AdminAbuse, on THIS server only" },
	{ Id = "ResetStat", Section = "Danger", Target = true, Args = "text = stat Id of PanelV5.ResetStats, text2 = ResetConfirm" },
	-- L-901 point 3 (Clément 13/12 ; Features.AdminEventsAllServers / AdminEventsAllServersDev ; refusée coupé) : StartEvent sur
	-- TOUS les serveurs, comme ALL SERVERS d'ANNOUNCE (EventsAll plus bas) ; admins de UserIds seulement, permise en PROD pour les
	-- seuls événements permis en ligne, toujours au journal.
	{ Id = "StartEventAll", Section = "Events", Target = false, Args = "text = event Id (OnlineEvents, Config/LiveEvents or StopLive), value = zone (Truck, optional)" },
}

-- Lot D du 16/12 (L-935 point 3, Clément : « sans arme, impossible de tester la Fortune Vault ») : GIVE WEAPON, une arme de
-- Config/Tools donnée à la cible et équipée (ToolService.Grant, Equip). Seulement allumé (FIXES_1612) ; admins de UserIds
-- seulement (AdminService) ; absente de la liste blanche de la PROD (ProdSafety.Allowed).
if FIXES_1612 then
	table.insert(Commands, { Id = "GiveWeapon", Section = "Give", Target = true, Args = "text = tool Id of Config/Tools" })
end

local ById: { [string]: Command } = {}
for _, command in Commands do
	assert(ById[command.Id] == nil, `Config.Admin : commande en double {command.Id}`)
	ById[command.Id] = command
end

local Admin = {
	-- UserId des admins hors Studio. 296770611 : le compte IRONIX01 (décision de Cantin du 25/11, a442). Vaut aussi
	-- pour la commande /feature des interrupteurs (LiveFeaturesService). 5011925897 : le compte charmentvideo de
	-- Clément, propriétaire du groupe RoundStone Studio, qui tourne ses vidéos sur le jeu TEST (Cantin, 27/11, a506).
	UserIds = { 296770611, 5011925897 } :: { number },
	-- Groupe du studio : 0 = le groupe propriétaire du jeu (game.CreatorId) ; pas de contrôle par groupe si le jeu
	-- n'appartient pas à un groupe.
	GroupId = 0,
	-- Rang minimal dans ce groupe. V0 proposé (Cantin, 23/11, audit a272 F2, à confirmer) : 255, le propriétaire seul
	-- (avant 254 : tout futur rôle ≥ 254 du groupe, qui servira aux jeux suivants, aurait été admin en PROD). Les
	-- autres admins en ligne passent par UserIds.
	MinGroupRank = 255,
	-- V0 proposé (Cantin, 23/11, audit a272 F2) : le rang est relu toutes les RankRefreshSeconds s pour chaque joueur
	-- (attribut IsAdmin à jour), et juste avant une commande s'il a été lu il y a plus de RankMaxAge s : un membre
	-- rétrogradé perd ses droits sans se reconnecter. Lu par GroupService:GetGroupsAsync (Player:GetRankInGroup garde
	-- sa première réponse toute la session côté serveur).
	RankRefreshSeconds = 300,
	RankMaxAge = 60,
	-- En Studio, tout le monde est admin.
	StudioEveryone = true,
	-- Borne des montants donnés (l'échelle des stats va vers les milliards, L-108 point 1).
	MaxAmount = 1e15,
	-- Mot envoyé par le client au second clic de ResetProfileButton.
	ResetConfirm = "RESET",
	-- N9 (Features.ProdProfileReset) : mot tapé à la place de ResetConfirm pour rendre au joueur la dernière copie de son profil.
	RestoreConfirm = "RESTORE",
	-- a527 : texte de ForceNextUnbox qui efface le choix (ClearButton de ForceSection) ; jamais un ItemId (banc a527).
	ForceClear = "Clear",
	-- L-1055 (26/12) : attribut de l'admin, vrai tant que son prochain colis est choisi (ForceNextUnbox), absent sinon ; posé par AdminService.
	NextBoxAttribute = "AdminNextBox",
	-- Événements de StartEvent (Rain plus tard). Vague 39 : Fortune (une vitrine de la Fortune Tower tout de suite,
	-- remplace celle en jeu), FortuneOpen (la vitrine fermée en jeu s'ouvre, butin), FortuneSeal (elle se referme).
	-- Van (Cantin, 05/12) : un fourgon blindé tout de suite (crochet ArmoredVanNow d'ArmoredVanService), Studio seulement.
	Events = { "Truck", "Night", "Day", "Van", "Fortune", "FortuneOpen", "FortuneSeal" },
	-- Cantin (11/12, Features.AdminWorldEventsOnline) : événements du monde permis hors de Studio, et en PROD (V0 du chef :
	-- la Fortune Tower reste en Studio, elle est coupée jusqu à la MAJ 2). Attribut posé par le serveur sur chaque admin
	-- (OnlineEventsAttribute, texte « Truck,Van,… ») quand l interrupteur est allumé : le client ne fait que l afficher.
	-- Cantin 13/12 (décision n° 9, EVENT_CLEANUP plus haut) : sans Night ni Day (SkipTo les refuse toujours hors de Studio) ;
	-- coupé : la liste d'avant. L-1055 (26/12) : là où SkipTo les accepte (NightCycleService.CanSkip : jeu DEV avec NightQuests), AdminService
	-- les permet sur CE serveur et les ajoute à l'attribut ; jamais sur tous les serveurs, jamais avec les règles de la PROD.
	OnlineEvents = if EVENT_CLEANUP then { "Truck", "Van" } else { "Truck", "Van", "Night", "Day" },
	OnlineEventsAttribute = "AdminOnlineEvents",
	-- Vague 51 (a167) : Id de StartEvent qui arrête l'événement live en cours (les Id des événements live viennent
	-- de Config/LiveEvents, ajoutés à la liste « Events » par Shared/AdminLists).
	StopLiveEvent = "StopLive",
	-- Lot D du 16/12 (L-935 point 13, Features.AdminFixes1612 / …Dev, lu par AdminService à chaque appel) : Id de StartEvent qui
	-- arrêtent tout de suite le camion, le fourgon ou la vitrine de la Fortune Tower en jeu, sur CE serveur (V0), sans rien
	-- lâcher (TruckEventService.Stop, ArmoredVanService.Stop, FortuneTowerService.Stop ; une vitrine déjà ouverte n'est jamais
	-- retirée : son butin reste, message Opened). Permis là où l'événement lui-même l'est
	-- (OnlineEvents en ligne ; Fortune en Studio seulement). Clé = Id de l'événement de Events.
	StopEvents = { Truck = "StopTruck", Van = "StopVan", Fortune = "StopFortune" } :: { [string]: string },
	StopMessages = {
		Stopped = "%s stopped on THIS server.",
		NoneRunning = "No %s in play.",
		Opened = "The Fortune vault is already open: its loot stays.",
		Unavailable = "%s can't be stopped here.",
		Weapon = "Gave %s to %s (equipped).",
		UnknownWeapon = "Unknown weapon.",
	},
	-- Cantin (10/12, avant la sortie V1) : panneau admin sûr en PROD, derrière Features.AdminProdSafety / AdminProdSafetyDev
	-- (AdminService décide, AdminController affiche). Valeurs V0 proposées, à confirmer par Cantin.
	ProdSafety = {
		-- Seules commandes permises sur un serveur PROD (vrai ou simulé) : les cadeaux, les événements live et le
		-- téléport. Toute autre commande y est refusée par le serveur (argent, vitesse, niveaux, compétences, reset,
		-- prochain colis, potion, gamepass, aura). StartEvent : seulement un Id de Config/LiveEvents ou StopLiveEvent.
		Allowed = { "GiveItem", "GiveBox", "GiveTrail", "StartEvent", "Teleport", "MegaLuck", "MegaLock", "MegaForce", "GiveTitle" } :: { string },
		-- Simulation (pour tester sans la PROD) : attribut texte de ServerScriptService, posé à la main (barre de
		-- commande de Studio en Play côté serveur, ou console serveur F9 du jeu DEV) ; SimulateValue = ce serveur suit
		-- les règles de la PROD (bandeau « PROD (simulated) »), sans jamais écrire le journal dans une DataStore.
		SimulateAttribute = "AdminSimulateEnv",
		SimulateValue = "PROD",
		-- Attributs posés par le serveur sur chaque admin (le client les lit, il n'en décide rien) : environnement
		-- (texte montré : PROD, PROD (simulated), DEV, TEST, Studio) et règles de la PROD en vigueur (true, sinon absent).
		EnvAttribute = "AdminEnv",
		RulesAttribute = "AdminProdRules",
		-- Journal durable (PROD réelle seulement) : DataStore LogStore, une clé par jour UTC (« 2026-12-10 »), valeur
		-- { Entries = { … }, Lost = n, Trimmed = n }. File en mémoire vidée toutes les LogFlushSeconds s et à la fermeture
		-- du serveur (BindToClose) : une UpdateAsync par jour présent dans la file.
		LogStore = "AdminLog_v1",
		-- Audit du 15/12 (Features.RtbfKeysFix / …Dev) : clé d'un admin dans LogStore, LogUserKey .. UserId (« User_296770611 »),
		-- ses seules lignes, au plus LogMaxPerKey ; modèle d'effacement RTBF à déclarer : clé standard « User_{UserId} », portée global.
		LogUserKey = "User_",
		LogFlushSeconds = 30,
		-- Lignes gardées en mémoire au plus entre deux écritures (au-delà : les plus anciennes perdues, comptées dans Lost).
		LogMaxQueue = 200,
		-- Lignes gardées au plus par clé de jour (au-delà : les plus anciennes retirées, comptées dans Trimmed).
		LogMaxPerKey = 1000,
		-- Audit 13/12 (AdminDenyLogThrottle) : au plus une ligne du journal (et un warn) par non-admin et par intervalle (secondes), par serveur.
		DenyLogSeconds = 60,
		-- Longueur maximale des arguments et du message d'une ligne du journal.
		LogTextMax = 120,
		Messages = {
			Refused = "Not allowed on the live game (PROD).",
		},
		-- N9 (Cantin 21/12, Features.ProdProfileReset / …Dev) : réponses de ResetProfile (%s = raison ou nom), et message au joueur
		-- renvoyé du serveur après une restauration.
		ResetMessages = {
			ListedOnly = "Only a listed admin can do this.",
			Busy = "Already in progress for this player.",
			CopyFailed = "Copy failed (%s): nothing erased.",
			NoCopy = "No copy to restore (%s): nothing changed.",
			Left = "%s left: nothing erased.",
			Bought = "%s: a purchase came in during the copy, nothing erased. Try again.",
			ResetDone = "%s: profile copied (%s), resetting now",
			RestoreDone = "%s: restoring the last copy (%s) now",
			-- Au départ du joueur (journal ; NotDone aussi à l'admin). %s = nom, puis clé de la copie du profil remplacé, ou raison.
			Done = "%s: reset done, copy %s",
			Restored = "%s: restore done, copy of the replaced profile %s",
			NotDone = "%s NOT changed (%s): profile kept as it was.",
			KickedRestore = "An admin restored your progress. Rejoin to get it back!",
			RestoreHint = "Bought cash, speed and treadmill levels are lost too.\n%s = bring back the last copy",
		},
	},
	-- Textes du jeu (anglais).
	Messages = {
		Kicked = "An admin reset your progress. Rejoin to start fresh!",
		StudioOnly = "Studio only for now.",
		ConfirmReset = "Click again to confirm",
		Ready = "Ready.",
		Sent = "Sent...",
		TargetSelf = "Target: you",
		TargetOther = "Target: %s",
	},
	-- L-856 (Clément, accord de Cantin 14/12 ; UI-019 v5, Features.AdminPanelV5 / AdminPanelV5Dev). Valeurs V0.
	PanelV5 = {
		-- text2 de la commande Announce (remote AdminAnnounce, argument here) : l'annonce reste sur ce serveur.
		ScopeHere = "Here",
		-- Postes du RESET (commande ResetStat), dans l'ordre de DangerSection.ResetList ; « Profile » = ResetProfile (tout le
		-- profil, achats Robux gardés). Cash : l'argent seul ; Speed : la vitesse seule ; Base : machine et présentoirs à 0 ;
		-- Titles : titres donnés par un admin retirés ; Boosts : méga tirage, méga lock et méga force de la cible retirés.
		ResetStats = {
			{ Id = "Cash", Label = "CASH" },
			{ Id = "Speed", Label = "SPEED" },
			{ Id = "Base", Label = "BASE LEVELS" },
			{ Id = "Titles", Label = "GIVEN TITLES" },
			{ Id = "Boosts", Label = "TARGET BOOSTS" },
			{ Id = "Profile", Label = "WHOLE PROFILE" },
		} :: { { Id: string, Label: string } },
		-- Cantin 14/12 (« tu peux le mettre en prod en vrai ») : avec le panneau v5 allumé, ces dons sont aussi permis sur un
		-- serveur PROD (AdminProdSafety), mais seulement à un admin de UserIds (jamais par le seul rang du groupe), montant borné
		-- par MaxAmount (AdminService), et chaque don va au journal admin (AdminLog_v1), même sans AdminProdSafety.
		ProdGive = { "GiveCash", "GiveSpeed" } :: { string },
		-- Relecture du 14/12 (V0) : borne d'un don qui arrête une faute de frappe : argent ≤ max(CashIncomeSeconds × revenu par
		-- seconde actuel de la cible, CashFloor) ; vitesse ≤ max(SpeedFactor × sa vitesse actuelle, SpeedFloor).
		GiveCaps = { CashIncomeSeconds = 1000, CashFloor = 1e15, SpeedFactor = 10, SpeedFloor = 1e12 },
		-- Délai entre deux commandes du même LAUNCH de l'admin abuse (s) : sous le débit du remote AdminCommand (5 par s).
		LaunchGap = 0.25,
		Messages = {
			Off = "Admin panel v5 is off (Features.AdminPanelV5).",
			UnknownStat = "Unknown reset.",
			ConfirmFirst = "Type RESET to confirm.",
			ResetDone = "%s: %s reset",
			ScopeHere = "this server chosen",
			TooMuch = "Too much at once: %s max for %s (typo?).",
			Inexact = "Speed too big for an exact gift.",
		},
	},
	-- L-901 point 3 (Features.AdminEventsAllServers / …Dev) : commande StartEventAll, un événement lancé sur tous les serveurs.
	-- Mêmes règles qu'ANNOUNCE (AdminAnnounceService) : admins de UserIds seulement, une commande au plus toutes les Cooldown s par
	-- admin (sur son serveur), message { V = Version, Kind = "Event", Nonce, Event, Value, SentAt, By, ByName, Job } publié sur Topic
	-- (MessagingService, transport d'AdminAbuseService), sans rattrapage (un serveur qui démarre après ne le rejoue pas). Chaque
	-- serveur qui le reçoit le revalide : version, sorte, expéditeur de UserIds, événement permis en ligne ICI, Value entière de 1 à
	-- MaxValue, heure pas dans le futur (ClockSkew s) ni plus vieille que MaxAge s, Nonce jamais vu ; puis le lance comme StartEvent
	-- (ses propres refus : camion de nuit, événement live déjà en cours…). Valeurs V0.
	EventsAll = {
		Topic = "AdminEvents_v1",
		Version = 1,
		Cooldown = 10,
		MaxAge = 30,
		ClockSkew = 60,
		MaxValue = 86400,
		Messages = {
			Off = "All-servers events are off (Features.AdminEventsAllServers).",
			NotListed = "All servers: listed admins only.",
			NotOnline = "This event can't be sent to all servers.",
			Cooldown = "Wait %d s before the next all-servers event.",
			Sent = "%s sent to ALL servers. This server: %s",
			SentLocal = "%s on THIS server only (%s). This server: %s",
		},
	},
	-- L-892 point 7 / L-857 (Clément 13/12 ; panneau Admin v6, étude agents/fix-1412/etude-admin-v6-rapport.md) : onglets de
	-- lecture et d'action du panneau, par le remote AdminPanel (tab, a, b, c) et la réponse AdminPanelData (tab, json) ; serveur :
	-- AdminPanelService (admin de UserIds revérifié à chaque appel, interrupteur de l'onglet, débit). Valeurs V0.
	PanelV6 = {
		-- Attribut posé par le serveur sur chaque admin de UserIds : onglets v6 permis, séparés par des virgules (« Log,Mail »).
		TabsAttribute = "AdminPanelTabs",
		-- Un appel au plus toutes les QueryGap s par admin et par onglet (en plus du débit du remote).
		QueryGap = 1,
		-- LOG : lignes gardées en mémoire sur ce serveur (toutes les commandes du panneau, interrupteur AdminLogTab allumé), lignes
		-- envoyées au plus, jours relus dans le journal durable AdminLog_v1 (PROD réelle seulement : il n'est écrit qu'en PROD), et
		-- durée de la copie d'une clé de jour lue (s).
		RecentMax = 100,
		LogMax = 100,
		LogDays = 2,
		LogCacheSeconds = 30,
		-- MAIL : jours proposés (aujourd'hui et les MailDays − 1 d'avant, jours UTC comme les clés de Feedback_v1), messages envoyés
		-- au plus (les plus récents), caractères gardés par message, durée de la copie d'une clé de jour lue (s).
		MailDays = 7,
		MailMax = 50,
		MailTextMax = 300,
		MailCacheSeconds = 30,
		-- SWITCHES (AdminSwitchesService ; règle acceptée par Clément le 13/12 : noms de Config/LiveFeatures.Hot seulement, 24 h) :
		-- surcharge d'admin de LiveFeatures sur ce serveur ou sur tous, retirée au bout de Hours h. Allowed (relecture profonde du
		-- 14/12, V0 à faire valider par Cantin) : les SEULS interrupteurs pilotables depuis le panneau, en littéraux, pris dans Hot :
		-- vigiles et poursuite, discrétion côté client, sons, décor des ouvertures et de l'UI. Jamais l'argent, les objets, les
		-- sauvegardes, les achats, la première minute ou le tuto, le PvP. Tout autre nom de Hot (et tout nom ajouté plus tard à Hot)
		-- est verrouillé : Creator Hub ou « /feature » seulement (décision C2).
		-- Tous les serveurs : MessagingService (Topic) et MemoryStore (SortedMap StoreName, une clé
		-- KeyPrefix .. nom, expiration fin + StoreMargin s, StoreRange clés relues toutes les PollSeconds s) ; ClockSkew = écart
		-- d'horloge toléré (s) entre deux serveurs.
		Switches = {
			Hours = 24,
			Allowed = {
				"GuardScale", "GuardScaleDev", "GuardDayPatrol", "GuardDayPatrolDev", "GuardAlert", "GuardAlertDev", "GuardFlashlight",
				"GuardFlashlightDev", "GuardLightCone", "GuardLightConeDev", "GuardPatrolSmooth", "GuardPatrolSmoothDev", "GuardNavV2",
				"GuardNavV2Dev", "NightRoutes", "NightRoutesDev", "GuardInspect", "GuardInspectDev", "GuardConeMatch", "GuardConeMatchDev",
				"GuardConeEdgeFix", "GuardConeEdgeFixDev", "GuardNoticeTrot", "GuardNoticeTrotDev", "GuardNoticeTrot2x",
				"GuardNoticeTrot2xDev", "GuardConeInstantRed", "GuardConeInstantRedDev", "GuardStateReadable", "GuardStateReadableDev",
				"SeenEdgeSignal", "SeenEdgeSignalDev", "GuardLostSearch", "GuardLostSearchDev", "GuardReturnSmooth", "GuardReturnSmoothDev",
				"GuardReturnThroughShutter", "GuardReturnThroughShutterDev", "GuardSignsV2", "GuardSignsV2Dev", "GuardRunUnstick",
				"GuardRunUnstickDev", "GuardStoreExitStop", "GuardStoreExitStopDev", "ChaseCloseFactor", "ChaseCloseFactorDev",
				"ChaseIntercept", "ChaseInterceptDev", "ChaseCloseIntercept", "ChaseCloseInterceptDev", "ChaseFaceThief",
				"ChaseFaceThiefDev", "ChaseCloseSmooth", "ChaseCloseSmoothDev", "ChaseResumeCalm", "ChaseResumeCalmDev", "ChaseOnTake",
				"ChaseOnTakeDev", "ChaseOnStoreExit", "ChaseOnStoreExitDev", "ChaseToSafeLine", "ChaseToSafeLineDev", "StealthLightOnCarry",
				"StealthLightOnCarryDev", "StealthZoneDim", "StealthZoneDimDev", "ChaseMusicOnSpotted", "ChaseMusicOnSpottedDev",
				"SoundPass", "SoundPassDev", "TreadmillSoundCalm", "TreadmillSoundCalmDev", "TreadmillGainSoundOff",
				"TreadmillGainSoundOffDev", "ClientMarkerSounds", "ClientMarkerSoundsDev", "VanBillboardDistance", "VanBillboardDistanceDev",
				"CarryWeightLabel", "CarryWeightLabelDev", "UnboxItemRoll", "UnboxItemRollDev", "UnboxRollOdds", "UnboxRollOddsDev",
				"UnboxOddsCountUp", "UnboxOddsCountUpDev", "UnboxSmokeClear", "UnboxSmokeClearDev", "UnboxRevealGrow", "UnboxRevealGrowDev",
				"UnboxHideOthers", "UnboxHideOthersDev", "UnboxHideShelves", "UnboxHideShelvesDev", "UnboxCamera", "UnboxCameraDev",
				"UnboxCinemaV2", "UnboxCinemaV2Dev", "TreadmillPopsScatter", "TreadmillPopsScatterDev", "ShopTabHitFix", "ShopTabHitFixDev",
				"LockpickSkin", "LockpickSkinDev", "HeistNoTimer", "HeistNoTimerDev", "IndexMutations",
			} :: { string },
			Topic = "AdminSwitches_v1",
			StoreName = "AdminSwitches_v1",
			KeyPrefix = "Switch_",
			StoreMargin = 120,
			StoreRange = 200,
			PollSeconds = 60,
			ClockSkew = 60,
			Messages = {
				NotHot = "%s is not a live switch (Config/LiveFeatures.Hot).",
				Locked = "%s is not allowed from the panel (Creator Hub only).",
				BadAction = "Use on, off or reset.",
				BadScope = "Pick THIS SERVER or ALL SERVERS.",
				Here = "%s %s on THIS server (24 h).",
				All = "%s %s sent to ALL servers (24 h).",
				AllFailed = "%s %s on this server only: other servers not reached.",
				Refused = "Switch not changed.",
			},
		},
		-- L-856 (Clément, L-892 point 8 « OK V0 » ; maquette UI-019 v7 POLLS et écran joueur UI_Poll ; Features.AdminPollsTab) :
		-- sondage de l'admin sur CE serveur (V0 : pas de bouton THIS / ALL dans la maquette), un à la fois (AdminPollService).
		-- Question et réponses filtrées par Roblox (TextService) avant d'être montrées ; Durations = choix de la maquette (30 S,
		-- 1 MIN, 2 MIN) ; un vote par joueur et par sondage (définitif) ; résultat montré ResultSeconds s à la fin ; état envoyé
		-- aux joueurs au plus toutes les StateGap s pendant les votes. Valeurs V0.
		Polls = {
			Durations = { 30, 60, 120 } :: { number },
			QuestionMax = 80,
			AnswerMax = 30,
			MinAnswers = 2,
			MaxAnswers = 4,
			ResultSeconds = 10,
			StateGap = 1,
			Messages = {
				Bad = "Type a question and 2 to 4 answers.",
				BadDuration = "Pick 30 s, 1 min or 2 min.",
				Running = "A poll is running: END NOW first.",
				NoPoll = "No poll running.",
				Filter = "Text filter unavailable: poll not sent.",
				Launched = "Poll launched on THIS server (%d s).",
				Ended = "Poll ended.",
			},
		},
		-- L-856 (Clément ; maquette UI-019 v7 TITLES ; Features.AdminTitlesTab) : titres de la semaine (Config/Titles, Weekly), remis
		-- à zéro le lundi 00:00 UTC (semaine de Config/WeeklyLeaderboard), donnés par AWARD au n° 1 du classement lié ; et GIVE TITLE
		-- pour toujours (champ TitlesGranted du profil). AdminTitlesService. Un titre de la semaine ne se donne qu'une fois par
		-- semaine, même sur deux serveurs (MemoryStore, clé « W<semaine>_<Id> », UpdateAsync) ; puis la DataStore Store (clé =
		-- UserId du gagnant, RTBF ; { Week, Ids }) ; budget DataStore d'au moins MinBudget, sinon refusé. Topic : le serveur où est le
		-- gagnant relit sa clé. Board : classement lu (Speed = LeaderboardService ; WeeklyIncome, WeeklySteals =
		-- WeeklyLeaderboardService). Valeurs V0 ; FASTEST = n° 1 de la Vitesse de tous les temps (aucun compteur de la semaine).
		Titles = {
			Weekly = {
				{ Id = "Fastest", Board = "Speed" },
				{ Id = "Richest", Board = "WeeklyIncome" },
				{ Id = "BestThief", Board = "WeeklySteals" },
			} :: { { Id: string, Board: string } },
			Store = "AdminWeeklyTitles_v1",
			MemoryMap = "AdminWeeklyTitles_v1",
			Topic = "AdminWeeklyTitles_v1",
			MemoryMargin = 3600, -- s gardés après la fin de la semaine
			MinBudget = 5,
			CacheSeconds = 30, -- copie des AWARD lus (MemoryStore) pour la liste
			Messages = {
				NoHolder = "Nobody holds this board yet.",
				Already = "Already awarded this week.",
				Changed = "The leader changed: check the list again.",
				Budget = "Saves are busy: try again in a minute.",
				Failed = "Award not saved: try again.",
				Awarded = "%s: weekly title %s until Monday.",
				Unknown = "Unknown weekly title.",
			},
		},
		Messages = {
			Off = "This admin tab is off.",
			Wait = "Too fast, wait a second.",
			Unknown = "Unknown admin tab.",
			BadDay = "Pick one of the last 7 days.",
			MailStudio = "Studio: mailbox messages are read on the online game only.",
		},
	},
	Commands = Commands,
	ById = ById,
}

-- a486 (économie « B/T », Config/Economy) : avec la table 2, la borne des montants donnés vaut 1e30, au-dessus de tout
-- montant possible (un gros joueur y atteint 33Qi en 30 jours). Remplacée ici, après coup : la ligne MaxAmount plus
-- haut reste la table 1 (1e15). La même borne pour `value` du remote AdminCommand (Net/Definitions) ; AdminService
-- revalide toujours le montant.
if ECO ~= nil then
	assert(type(ECO.AdminMaxAmount) == "number", "Config/Admin : AdminMaxAmount absent de Config/Economy")
	Admin.MaxAmount = ECO.AdminMaxAmount
end

export type Admin = typeof(Admin)

return DeepFreeze(Admin)
