--!strict
-- DataService (DEV-004) : sauvegarde des joueurs avec ProfileStore (Partie 1, 9.1, 9.3, 9.5, 9.6).
--
-- Rôle : charge le profil d'un joueur à son arrivée (clé « Player_<UserId> »), le met à
-- la version courante du schéma (migrations), complète les champs manquants depuis le
-- modèle, puis le libère à son départ. ProfileStore pose un verrou de session : un profil
-- n'est actif que sur un seul serveur à la fois, ce qui empêche toute duplication.
-- Aucune donnée ne vient du client : ce service n'a aucun remote.
-- L-911 (Features.PreRollWait / PreRollWaitDev, Shared/PreRoll) : allumé, un joueur encore devant la pub de chargement
-- (Player.Presence pas Connected) voit son profil chargé pendant la pub (PREROLL-1712) mais donné au jeu (Get, OnProfileLoaded)
-- seulement à Connected (au plus PreRoll.MaxWait s depuis l'arrivée, puis quand même) : awaitPreRoll.
--
-- API (côté serveur uniquement) :
--   DataService.Get(player) -> Data?
--       Données du joueur si son profil est chargé et actif, sinon nil (toujours vérifier).
--       On lit et on modifie directement la table renvoyée ; ProfileStore la sauvegarde
--       (toutes les 5 min, au départ du joueur et à l'arrêt du serveur). Ne jamais garder
--       cette table après un yield sans rappeler Get : le profil a pu être libéré.
--   DataService.WaitFor(player, timeout?) -> Data?
--       Attend le chargement (yield) au plus `timeout` secondes (60 par défaut) ;
--       nil si le joueur part, si le chargement échoue ou si le délai est dépassé.
--   DataService.IsLoaded(player) -> boolean
--   DataService.OnProfileLoaded(listener) -> déconnexion
--       listener(player) est appelé pour chaque profil chargé, y compris ceux déjà
--       chargés au moment de l'abonnement (pas de course au démarrage). Il peut yield.
--   DataService.OnProfileReleasing(listener) -> déconnexion
--       listener(player) est appelé juste avant la libération du profil, quand le joueur
--       part : dernier moment pour écrire dans Get(player). Il ne doit pas yield.
--       À utiliser à la place de Players.PlayerRemoving pour toute écriture au départ.
--   DataService.AddCash(player, amount) -> number?
--       Ajoute `amount` (nombre fini ≥ 0) à l'argent ; renvoie le nouveau solde, ou nil
--       si le profil n'est pas chargé ou si le montant est invalide.
--   DataService.SpendCash(player, amount) -> boolean
--       Retire `amount` si le joueur l'a ; false sinon (rien n'est retiré).
--   DataService.OnCashChanged(listener) -> déconnexion
--       listener(player, cash) après chaque AddCash ou SpendCash (côté serveur).
--       L'argent ne se modifie que par AddCash et SpendCash.
--       Argent au-delà de 2^53 (08/12, risque de sortie V1, Features.BigMoneySafe / BigMoneySafeDev) : un double
--       n'y garde plus les unités (écart de 128 $ à 1e18, de 65 536 $ à 3e20) et `Cash + 1000` peut ne rien changer.
--       Allumé : la part d'un ajout ou d'un retrait que Cash ne peut pas écrire est gardée en mémoire (« reste »,
--       somme exacte de Knuth) et rejoint Cash à l'opération suivante ; seul le dernier reste (moins d'un demi-écart)
--       se perd au départ du joueur, sous la précision de la sauvegarde. Sous 2^53 : exactement comme éteint.
--       Un retrait de tout l'argent (renaissance) vide aussi le reste ; un ajout qui ferait passer Cash à l'infini
--       est refusé (nil), un profil à l'infini ne se sauvegarderait plus. Éteint : comme avant.
--   DataService.Save(player) -> boolean
--       Demande tout de suite une sauvegarde du profil (Profile:Save de ProfileStore, lancée en
--       tâche de fond : sans yield ici) ; false si le profil n'est pas chargé. Pour une écriture qui
--       ne doit pas attendre la sauvegarde automatique (5 min) : le transfert d'un objet volé
--       (PvPService, 9.6 et 14.3), sauvegardé chez la victime puis chez le voleur.
--   DataService.SaveAsync(player, isSaved) -> boolean
--       Yield. Demande une sauvegarde et attend qu'elle soit écrite : true dès que
--       isSaved(saved) renvoie true, saved = la dernière version sauvegardée du profil
--       (Profile.LastSavedData de ProfileStore, à ne pas modifier) ; false si le profil se ferme
--       avant (joueur parti, session reprise) ou n'est pas chargé. Une sauvegarde ratée est reprise
--       par la sauvegarde automatique ou celle du départ : l'attente continue jusque-là. Pour les
--       achats Robux (9.6, MonetizationService) : PurchaseGranted seulement quand le PurchaseId est
--       sauvegardé, comme le recommande ProfileStore.
--   DataService.SavedState(player, isSaved) -> boolean?
--       Sans yield. true si la dernière version écrite du profil (LastSavedData) vérifie isSaved, false sinon,
--       nil si le profil est fermé ou pas chargé. Pour PvP/VictimFirst (Cantin 09/12, Features.StealSaveVictimFirst).
--   DataService.GetDiamonds(player) -> number
--       Vague 59 (a191, L-182 point 10) : diamants du profil (entier ≥ 0) ; 0 si le profil n'est pas chargé
--       ou si le champ manque ou est invalide. Lecture seule : aucun gain ni achat encore.
--   DataService.NewData() -> Data
--       Copie neuve du modèle d'un nouveau profil (remise à zéro du panel admin, AdminService).
--   DataService.BackupAsync(player, by, action) -> (string?, string?, Data?)
--       Yield. N9 (Cantin 21/12, Features.ProdProfileReset, AdminService) : copie le profil chargé, tel qu'à l'appel, dans une
--       DataStore à part, « ProfileBackup_<UserId> » (droit à l'effacement : modèle de DataStore ProfileBackup_{UserId}), clé =
--       date UTC « 20261221-183012 », valeur { UserId, Store, At, By (UserId de l'admin), Action, Data }. Une clé déjà prise n'est jamais
--       réécrite. Renvoie la clé (et le profil copié, à ne pas modifier), ou nil et la raison (rien d'écrit de sûr : l'appelant
--       n'efface rien). Pas de réponse en BACKUP_TIMEOUT s : nil, et une réponse plus tardive ne fait plus rien. Ne touche pas au
--       profil.
--   DataService.ReadBackupAsync(player, key) -> (Data?, string?)
--       Yield. Le profil de cette copie, à la version et au catalogue d'objets courants ; nil et la raison si elle est absente,
--       illisible, d'un autre joueur ou d'une autre DataStore de profils. N'écrit rien.
--   DataService.GetStoreName() -> string
--       Nom de la DataStore des profils de ce serveur (vague 40 : « PlayerData » en PROD, Balance.Profiles.
--       DevStoreName dans le jeu DEV).
--   DataService.StoreNameFor(gameId) -> string
--       Le même choix pour un GameId donné (bancs).
--
-- Attribut du Player (écrit seulement ici) : Cash, l'argent du profil, posé au chargement puis à
-- chaque AddCash ou SpendCash. Le HUD l'affiche (HudController, DEV-021) ; il ne sert qu'à
-- l'affichage : le code serveur lit Get(player).Cash.
--
-- Exemple (dans un autre service) :
--   local DataService = require(script.Parent.DataService)
--   DataService.OnProfileLoaded(function(player)
--       local data = DataService.Get(player)
--       if data then
--           print(player.Name, "a", data.Cash, "$")
--       end
--   end)
--   if DataService.SpendCash(player, price) then
--       -- l'achat est payé : donner l'objet
--   end
--
-- Studio : sans « Accès Studio aux services d'API », ProfileStore passe tout seul en mode
-- mock (rien n'est sauvegardé) ; ce service l'écrit dans la sortie au démarrage.
--
-- Versions du schéma : v1 = section 9.5 ; v2 (2026-11-07) = même forme, ItemId du catalogue
-- d'objets v2 (Config/Items, liaison L-045 ; voir MIGRATIONS[2]) ; v3 (2026-11-08, DEV-100) =
-- boutique Robux : Monetization et Boosts ajoutés, Purchases[PurchaseId] = date du don (voir
-- MIGRATIONS[3]) ; v4 (2026-11-08, DEV-111) = index des objets : Index[ItemId] = date de la
-- découverte (IndexService), les objets déjà possédés comptés comme découverts (voir MIGRATIONS[4]) ;
-- v5 (2026-11-08, L-086) = colis posés sur les présentoirs : Boxes rangé par numéro de présentoir, file
-- BoxQueue des colis sans présentoir (voir MIGRATIONS[5]) ; v6 (2026-11-08, DEV-102) = gains hors ligne :
-- Offline = heure et revenu de la dernière présence (OfflineService ; voir MIGRATIONS[6]) ; v7 (2026-11-09,
-- L-089) = colis dans l'inventaire, ouverts au sol de la boutique : Boxes rangé par uid de colis, plus de
-- BoxQueue (voir MIGRATIONS[7]) ; v8 (2026-11-09, DEV-101) = récompenses quotidiennes et de temps de jeu :
-- Rewards (RewardService ; voir MIGRATIONS[8]).
-- Vague 31 (L-112) : au chargement, après la migration, les colis du profil deviennent des objets de
-- l'inventaire (convertBoxes, plus bas), sans changement de version ; idempotent. Vague 50 (a158) : toujours,
-- sans lire Features.ShelfOpen ; le champ Boxes reste dans le profil (gabarit), vide après le chargement.
-- Nouvelle version du schéma (ex. v9 de la Partie 2) :
--   1. ajouter les champs dans Types/Profile et dans TEMPLATE ci-dessous ;
--   2. ajouter MIGRATIONS[9] (transforme un profil v8 en v9 ; ce qui est seulement
--      nouveau est complété depuis TEMPLATE, inutile de le recopier) ;
--   3. passer CURRENT_VERSION à 9.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Catalog = require(ReplicatedStorage.Shared.Config.Items)
local ProfileTypes = require(ReplicatedStorage.Shared.Types.Profile)

-- Features.BigMoneySafe (partout) ou BigMoneySafeDev (jeu DEV et TEST, Config/ProductIds.IsDev), lus à chaque
-- opération (table vivante de Features) ; modules absents ou en erreur (bancs) : éteint, comme avant.
local BIG_MONEY: { features: any, isDev: boolean }? = (function(): { features: any, isDev: boolean }?
	local ok, result = pcall(function(): any
		local config = ReplicatedStorage.Shared.Config
		local features = require(config.Features) :: any
		local productIds = require(config.ProductIds) :: any
		return { features = features, isDev = productIds.IsDev == true }
	end)
	return if ok and type(result) == "table" then result else nil
end)()
local BIG_MONEY_FROM = 2 ^ 53 -- dernier entier exact d'un double

-- Features.ShutdownCashSafe / ShutdownCashSafeDev (08/12), lus au moment de la dernière sauvegarde (voir
-- releaseProfile) ; mêmes modules que BigMoneySafe, absents ou en erreur : éteint, comme avant.
local function shutdownCashSafe(): boolean
	local flags = BIG_MONEY
	if flags == nil then
		return false
	end
	return flags.features.ShutdownCashSafe == true or (flags.features.ShutdownCashSafeDev == true and flags.isDev)
end

local Server = (script.Parent :: Instance).Parent :: Instance
local ProfileStore = require(Server:WaitForChild("Packages"):WaitForChild("ProfileStore") :: ModuleScript) :: any

type Data = ProfileTypes.Data
export type PlayerListener = (player: Player) -> ()
export type CashListener = (player: Player, cash: number) -> ()

-- Ce que ce service utilise d'un profil ProfileStore.
type StoreProfile = {
	Data: Data,
	Key: string,
	LastSavedData: any, -- dernière version écrite dans la DataStore (lecture seule)
	IsActive: (self: StoreProfile) -> boolean,
	Save: (self: StoreProfile) -> (),
	Reconcile: (self: StoreProfile) -> (),
	EndSession: (self: StoreProfile) -> (),
	AddUserId: (self: StoreProfile, userId: number) -> (),
	OnSessionEnd: { Connect: (self: any, listener: () -> ()) -> any },	OnAfterSave: { Connect: (self: any, listener: (lastSavedData: any) -> ()) -> { Disconnect: (self: any) -> () } },
}

type Store = {
	StartSessionAsync: (self: Store, key: string, params: { Cancel: () -> boolean }) -> StoreProfile?,
}

-- Nom de la DataStore des joueurs, selon le jeu (Balance.Profiles, vague 40) : PROD et tout autre jeu
-- gardent Balance.Profiles.StoreName (« PlayerData », ne jamais le changer : un autre nom = profils vides) ;
-- seul le jeu DEV (game.GameId = DevGameId) lit DevStoreName (remise à zéro des profils DEV de Cantin,
-- 2026-11-14). Aucune DataStore n'est effacée : l'ancienne « PlayerData » du jeu DEV reste intacte.
-- a500 (26/11) : le jeu TEST (copie du DEV pour les testeurs) lit lui aussi DevStoreName, dans sa propre DataStore
-- (un autre jeu Roblox) : DEV ou TEST dit par Config/GameEnv.IsDevLikeFor ; sans GameEnv (bancs à liste de modules
-- fixe), le jeu DEV seul, comme avant.
-- a501 (26/11) : le jeu TEST lit désormais GameEnv.TestStoreName (et suffixe ses classements, voir dataSuffixFor).
local GameEnv: any = (function(): any
	local found, module = pcall(function(): any
		return ReplicatedStorage.Shared.Config:FindFirstChild("GameEnv")
	end)
	if found and module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" and type(result.IsDevLikeFor) == "function" then
			return result
		end
	end
	return nil
end)()

local function storeNameFor(gameId: number?): string
	local profiles = Balance.Profiles
	local base: string = profiles.StoreName
	local devName: string = profiles.DevStoreName
	-- a501 (26/11, Cantin) : le jeu TEST a sa propre DataStore de profils, GameEnv.TestStoreName (reset du TEST =
	-- changer ce nom dans Config/GameEnv et republier la place TEST).
	if GameEnv ~= nil and GameEnv.IsTestFor(gameId) == true then
		local testName: any = GameEnv.TestStoreName
		if type(testName) == "string" and testName ~= "" then
			return testName
		end
	end
	local devLike = if GameEnv ~= nil
		then GameEnv.IsDevLikeFor(gameId) == true
		else gameId ~= nil and gameId ~= 0 and gameId == profiles.DevGameId
	if devLike and devName ~= "" then
		return devName
	end
	return base
end

-- a501 : suffixe des autres DataStores (classements) ; GameEnv.TestDataSuffix sur le jeu TEST, "" partout ailleurs.
local function dataSuffixFor(gameId: number?): string
	if GameEnv ~= nil and GameEnv.IsTestFor(gameId) == true then
		local suffix: any = GameEnv.TestDataSuffix
		if type(suffix) == "string" then
			return suffix
		end
	end
	return ""
end

local function currentGameId(): number?
	local ok, value = pcall(function(): any
		return (game :: any).GameId
	end)
	return if ok and type(value) == "number" then value else nil
end

local STORE_NAME = storeNameFor(currentGameId())
local DATA_SUFFIX = dataSuffixFor(currentGameId())
-- Délai par défaut de WaitFor, en secondes. V0 proposé, absent du doc : ProfileStore
-- reprend une session bloquée sur un autre serveur au bout d'environ 40 s.
local DEFAULT_WAIT_TIMEOUT = 60

-- Version courante du schéma de sauvegarde (section 9.5 ; v2 : catalogue d'objets v2 ; v3 : boutique
-- Robux ; v4 : index des objets ; v5 : colis sur les présentoirs ; v6 : gains hors ligne ; v7 : colis
-- dans l'inventaire ; v8 : récompenses).
local CURRENT_VERSION = 8

-- Attribut du Player lu par le HUD (même nom dans HudController).
local CASH_ATTRIBUTE = "Cash"
-- Fusion57 (vague 63, a209) : solde de diamants publié pour DiamondBalance (Config/ShopFx.Diamonds.Attribute) ; aucun
-- code ne change encore les diamants : publié au chargement du profil seulement.
local DIAMONDS_ATTRIBUTE = "Diamonds"
local PROFILE_LOADED_ATTRIBUTE = "ProfileLoaded" -- a532 : true quand le profil est chargé (écran de chargement)

-- Modèle d'un nouveau profil, schéma v8 (forme de la section 9.5, plus la boutique Robux, l'index, les
-- gains hors ligne, les colis rangés par uid et les récompenses).
-- Il sert aussi à compléter les champs manquants d'un profil existant (Profile:Reconcile de
-- ProfileStore).
local TEMPLATE: Data = {
	Version = CURRENT_VERSION,
	Cash = 0,
	Stats = { Speed = 0, Strength = 0 },
	Upgrades = { Treadmill = 0, Bench = 0, DisplaySlots = 0, UnboxBenches = 0 }, -- UnboxBenches : sans effet depuis la v5 (L-086)
	Tools = { Owned = { "Fists" }, Equipped = "Fists" },
	Cosmetics = { Auras = {}, Trails = {}, EquippedAura = nil, EquippedTrail = nil },
	Items = {},
	Display = {},
	Vault = {},
	Boxes = {}, -- v7 : [uid du colis] = colis dans l'inventaire ou posé au sol de la boutique (UnboxService)
	Tutorial = { Step = 0, Done = false, Gifts = {} }, -- Gifts : vague 61 (a199), dons du tuto déjà versés
	Lifetime = { Heists = 0, Steals = 0, Defenses = 0, PlaySeconds = 0, BestIncome = 0 }, -- BestIncome : vague 50 (a161), LeaderboardService
	Purchases = {}, -- [PurchaseId] = os.time() du don (MonetizationService)
	PendingGrants = {}, -- 29/11 : [PurchaseId] = don payé à refaire (MonetizationService), sans changement de version
	Monetization = { Passes = {}, StarterPack = false, OpenNowCredit = 0 }, -- v3
	Boosts = { Cash = 0 }, -- v3
	Index = {}, -- v4 : [ItemId] = os.time() de la découverte (IndexService)
	Offline = { LastSeenAt = 0, Income = 0 }, -- v6 : 0 = heure inconnue, aucun gain hors ligne (OfflineService)
	-- v8 : calendrier (aucun jour réclamé) et temps de jeu du jour (aucun jour compté) (RewardService)
	Rewards = {
		Daily = { Streak = 0, LastDay = 0 },
		Playtime = { Day = 0, Seconds = 0, Claimed = {} },
		Weekly = { Week = 0, Days = 0, LastDay = 0, ClaimedWeek = 0 }, -- a166, coffre hebdomadaire (facultatif)
	},
	Rebirths = 0, -- vague 51 (a164) : renaissances faites (RebirthService), sans changement de version
	Diamonds = 0, -- vague 59 (a191, L-182 point 10) : diamants (DataService.GetDiamonds), sans changement de version
	IndexMutations = {}, -- vague GC6 (a410) : [ItemId] = { [Effet] = os.time() } (IndexService), sans changement de version
	ShopLayout = 0, -- a280 (L-294) : échelle de la boutique (Shared/ShopFloor), passée à 1 au chargement par ShopFloor.Migrate
	-- a430 (L-325 (3)) : classements de la semaine (WeeklyLeaderboardService) ; Week = 0 : compteurs posés à la première
	-- lecture ; Pending = semaines finies dont la récompense attend le joueur. Sans changement de version.
	WeeklyBoard = { Week = 0, BestIncome = 0, StealsAt = 0, Rewarded = {}, Pending = {} },
	-- a429 (L-327 point 2) : catalogue d'objets des ItemId du profil (2 ou 3), passé à celui de Config/Items au
	-- chargement (switchCatalog) ; 2 pour tout profil d'avant. Sans changement de version.
	ItemCatalog = 2,
	-- a515 (Cantin, 27/11) : garde du corps et garde de porte retirés des profils DEV et TEST (removeRetiredDefenses) ;
	-- true une fois fait. Sans changement de version.
	DefensesRetired = false,
	-- L-394 / L-741 (Features.PlayerTitles) : titre montré au-dessus de la tête, un Id de Config/Titles ; "" = aucun
	-- (PlayerTitleService). Sans changement de version.
	Title = "",
	-- Cantin (11/12, Features.PlayerTitles) : titre OG gagné (profil créé la première semaine après la sortie,
	-- PlayerTitleService) ; true pour toujours une fois gagné, jamais remis à false. Sans changement de version.
	TitleOG = false,
	-- Clément (11/12, Features.GroupJoinGift) : cadeau du groupe du studio donné (GroupGiftService) ; true pour toujours
	-- une fois donné. Sans changement de version.
	GroupGift = false,
	-- Cantin (12/12, Features.GroupGiftClaim) : secondes de jeu qui restent sur la chance ×2 du cadeau du groupe
	-- (GroupGiftService), décomptées en ligne seulement ; 0 = aucune. Sans changement de version.
	GroupGiftLuckLeft = 0,
	-- L-1004 (Cantin 22/12, Features.LoadingBreak) : arrivée déjà vue, l'écran de chargement cassé (ArrivalService, écrit une
	-- fois). Sans changement de version.
	LoadingBreakSeen = false,
}

-- Journal d'une migration : chaque ligne part dans la sortie, préfixée du joueur et de sa clé.
-- warning = true (orange) pour ce qui change la valeur d'un objet ou reste douteux.
type MigrationLog = (message: string, warning: boolean?) -> ()

type ItemIdChange = "Same" | "Renamed" | "Retired" | "Unknown" | "Invalid"

-- ItemId v2 d'un ItemId lu dans un profil v1 : inchangé s'il est au catalogue v2, renommé ou
-- remplacé s'il est dans Catalog.RenamedV1 ou Catalog.RetiredV1, gardé tel quel sinon.
local function itemIdV2(id: any): (any, ItemIdChange)
	if type(id) ~= "string" then
		return id, "Invalid"
	end
	if Catalog.Resolve(id) ~= nil then -- a429 : un ItemId v2 reste « Same » avec la v3 allumée (renommé après, switchCatalog)
		return id, "Same"
	end
	local renamed = Catalog.RenamedV1[id]
	if renamed then
		return renamed, "Renamed"
	end
	local replacement = Catalog.RetiredV1[id]
	if replacement then
		return replacement, "Retired"
	end
	return id, "Unknown"
end

-- Écrit le changement d'un ItemId ; `what` = « objet <uid> » ou « colis de l'établi <n> ».
-- `change` : un ItemIdChange (typé string : l'ancien solveur l'élargit après les comparaisons).
local function logItemId(log: MigrationLog, what: string, old: any, new: any, change: string)
	if change == "Renamed" then
		log(`{what} : {old} renommé {new} (catalogue v2)`)
	elseif change == "Retired" then
		log(`{what} : {old}, retiré du catalogue v2, remplacé par {new}`, true)
	elseif change == "Unknown" then
		log(`{what} : ItemId « {old} » inconnu du catalogue v2, gardé tel quel (ignoré par le jeu)`, true)
	elseif change == "Invalid" then
		log(`{what} : ItemId absent ou qui n'est pas un texte ({tostring(old)}), gardé tel quel`, true)
	end
end

-- v1 → v2 (catalogue d'objets v2, 2026-11-07, liaison L-045). Même forme de profil, seuls les
-- ItemId changent ; rien n'est effacé et chaque changement est écrit dans la sortie :
--   - Items[uid].Id : un ItemId renommé prend son nouveau nom (Z4_Montre → Z4_MontreEnOr,
--     Z5_Vase → Z5_VaseAncien) ; un ItemId retiré devient l'objet qui le remplace (règle dans
--     Config/Items, RetiredV1 : premier objet tirable de même zone et de même rareté, sinon de la
--     rareté la plus proche en dessous). L'objet garde son uid, sa source, son heure et sa zone ; sa
--     rareté suit le catalogue (Items ne la stocke pas) ;
--   - Boxes[n] : même règle pour ItemId, et Rarity remise à celle de l'objet au catalogue v2, pour
--     tous les colis (5.7 : la rareté d'un colis est celle de son objet ; plusieurs objets v1 ont
--     changé de rareté). ReadyAt ne change pas : l'attente promise reste la même ;
--   - un ItemId inconnu (ni au catalogue v2 ni dans ces tables) est gardé tel quel, avec un
--     avertissement : les services l'ignorent sans planter (DisplayService, UnboxService).
local function migrateToV2(data: any, log: MigrationLog)
	local items = data.Items
	if type(items) == "table" then
		for uid, entry in items do
			if type(entry) ~= "table" then
				log(`Items[{tostring(uid)}] n'est pas une table : gardé tel quel`, true)
				continue
			end
			local old = entry.Id
			local new, change = itemIdV2(old)
			if change == "Renamed" or change == "Retired" then
				entry.Id = new
			end
			logItemId(log, `objet {tostring(uid)}`, old, new, change)
		end
	end

	local boxes = data.Boxes
	if type(boxes) == "table" then
		for key, box in boxes do
			local what = `colis de l'établi {tostring(key)}`
			if type(box) ~= "table" then
				log(`{what} : n'est pas une table, gardé tel quel`, true)
				continue
			end
			local old = box.ItemId
			local new, change = itemIdV2(old)
			if change == "Renamed" or change == "Retired" then
				box.ItemId = new
			end
			logItemId(log, what, old, new, change)
			local item = if change == "Unknown" or change == "Invalid" then nil else Catalog.Resolve(new) -- a429 : même rareté en v2 et en v3
			if item and box.Rarity ~= item.Rarity then
				log(`{what} : rareté {tostring(box.Rarity)} remise à {item.Rarity}, celle de {item.Id} au catalogue v2`)
				box.Rarity = item.Rarity
			end
		end
	end
end

-- v2 → v3 (boutique Robux, 2026-11-08, DEV-100). Monetization et Boosts sont seulement nouveaux
-- (complétés depuis TEMPLATE). Purchases : la valeur devient la date du don (os.time()), pour que
-- MonetizationService borne l'historique en retirant les plus anciens ; un ancien true (jamais écrit
-- avant la v3) devient 0, le plus ancien. Un Purchases qui n'est pas une table (profil abîmé) repart
-- vide, avec un avertissement.
local function migrateToV3(data: any, log: MigrationLog)
	local purchases = data.Purchases
	if purchases == nil then
		return -- complété depuis TEMPLATE
	end
	if type(purchases) ~= "table" then
		log(`Purchases n'est pas une table ({tostring(purchases)}) : repart vide`, true)
		data.Purchases = {}
		return
	end
	local converted = 0
	for purchaseId, value in purchases do
		if type(value) ~= "number" then
			purchases[purchaseId] = 0
			converted += 1
		end
	end
	if converted > 0 then
		log(`Purchases : {converted} achat(s) au format v3 (date du don inconnue : 0)`)
	end
end

-- v3 → v4 (index des objets, 2026-11-08, DEV-111 ; IndexService). Index est nouveau : [ItemId] =
-- os.time() de la découverte. Tout objet du catalogue que le joueur possède déjà compte comme
-- découvert : ceux de Items, qui contient l'inventaire, les présentoirs et le coffre-fort (Display et
-- Vault n'y renvoient que par uid). Date : l'obtention de sa plus ancienne copie (At), maintenant si
-- elle est illisible. Ne comptent pas : un colis encore sur un établi (son objet reste caché jusqu'à
-- l'ouverture, 5.7) et un ItemId inconnu du catalogue. Un Index déjà là (jamais écrit avant la v4)
-- garde ses entrées lisibles ; un Index qui n'est pas une table repart vide, avec un avertissement.
local function migrateToV4(data: any, log: MigrationLog)
	local now = os.time()
	local index: { [string]: number } = {}
	local old = data.Index
	if type(old) == "table" then
		for itemId, at in old do
			if type(itemId) == "string" and Catalog.Resolve(itemId) ~= nil and type(at) == "number" and at == at then
				index[itemId] = at
			end
		end
	elseif old ~= nil then
		log(`Index n'est pas une table ({tostring(old)}) : repart vide`, true)
	end
	local counted = 0
	local items = data.Items
	if type(items) == "table" then
		for _, entry in items do
			local itemId = if type(entry) == "table" then entry.Id else nil
			if type(itemId) == "string" and Catalog.Resolve(itemId) ~= nil then
				local obtained = entry.At
				local at = if type(obtained) == "number" and obtained == obtained and obtained > 0 then obtained else now
				local known = index[itemId]
				if known == nil then
					counted += 1
					index[itemId] = at
				elseif at < known then
					index[itemId] = at
				end
			end
		end
	end
	data.Index = index
	if counted > 0 then
		log(`Index : {counted} objet(s) déjà possédé(s) compté(s) comme découvert(s)`)
	end
end

-- v4 → v5 (colis sur les présentoirs, 2026-11-08, L-086 ; UnboxService). Plus d'établis : Boxes passe
-- de [numéro d'établi] à [numéro de présentoir]. Chaque colis en attente sur un établi, dans l'ordre des
-- numéros d'établi, va sur le premier présentoir débloqué et libre : débloqué = Balance.Display.StartSlots
-- + niveau Upgrades.DisplaySlots, au plus MaxSlots (les présentoirs bonus de la boutique Robux ne sont pas
-- connus ici) ; libre = sans objet dans Display (même une entrée douteuse, que DisplayService retirera
-- plus tard) et sans colis déjà déplacé. Sans place, le colis va dans BoxQueue (nouveau), la file des
-- colis à poser : UnboxService le pose tout seul dès qu'un présentoir se libère. Aucun colis n'est
-- perdu : ReadyAt, Tier, Zone, ItemId et Rarity ne changent pas, et un colis illisible part aussi dans
-- la file, tel quel. Upgrades.UnboxBenches reste dans le profil, sans effet. Un Boxes qui n'est pas une
-- table (profil abîmé) est gardé tel quel dans la file, avec un avertissement.
local function migrateToV5(data: any, log: MigrationLog)
	local queue: { any } = {}
	local oldQueue = data.BoxQueue
	if type(oldQueue) == "table" then
		for _, box in oldQueue do
			table.insert(queue, box)
		end
	elseif oldQueue ~= nil then
		log(`BoxQueue n'est pas une table ({tostring(oldQueue)}) : repart vide`, true)
	end
	local boxes = data.Boxes
	local moved: { [string]: any } = {}
	if type(boxes) == "table" then
		local upgrades = data.Upgrades
		local level = if type(upgrades) == "table" then upgrades.DisplaySlots else nil
		local bought = if type(level) == "number" and level == level then math.max(0, math.floor(level)) else 0
		local unlocked = math.min(Balance.Display.StartSlots + bought, Balance.Display.MaxSlots)
		local display: { [string]: any } = if type(data.Display) == "table" then data.Display else {}
		-- Établis dans l'ordre de leur numéro (les clés qui ne sont pas des numéros à la fin).
		local keys: { any } = {}
		for key in boxes do
			table.insert(keys, key)
		end
		table.sort(keys, function(a: any, b: any): boolean
			local na, nb = tonumber(a), tonumber(b)
			if na ~= nil and nb ~= nil then
				return na < nb
			elseif na ~= nil or nb ~= nil then
				return na ~= nil
			end
			return tostring(a) < tostring(b)
		end)
		for _, key in keys do
			local box = boxes[key]
			local target: string? = nil
			if type(box) == "table" then
				for index = 1, unlocked do
					local slot = tostring(index)
					if display[slot] == nil and moved[slot] == nil then
						target = slot
						break
					end
				end
			end
			if target ~= nil then
				moved[target] = box
				log(`colis de l'établi {tostring(key)} posé sur le présentoir {target}`)
			else
				table.insert(queue, box)
				local why = if type(box) == "table" then "aucun présentoir libre" else "colis illisible"
				log(`colis de l'établi {tostring(key)} mis dans la file des colis à poser ({why})`, true)
			end
		end
	elseif boxes ~= nil then
		table.insert(queue, boxes)
		log(`Boxes n'est pas une table ({tostring(boxes)}) : gardé dans la file des colis à poser`, true)
	end
	data.Boxes = moved
	data.BoxQueue = queue
end

-- v5 → v6 (gains hors ligne, 2026-11-08, DEV-102 ; OfflineService). Offline est nouveau : complété depuis
-- TEMPLATE (LastSeenAt = 0, heure inconnue : aucun gain hors ligne au premier retour, puisqu'on ne sait
-- pas depuis quand le joueur est parti). Rien d'autre ne change. Un Offline déjà là (jamais écrit avant
-- la v6) garde ses valeurs lisibles (nombres finis ≥ 0) ; une valeur illisible repart à 0, un Offline qui
-- n'est pas une table repart du modèle, avec un avertissement.
local function migrateToV6(data: any, log: MigrationLog)
	local offline = data.Offline
	if offline == nil then
		return -- complété depuis TEMPLATE
	end
	if type(offline) ~= "table" then
		log(`Offline n'est pas une table ({tostring(offline)}) : repart du modèle (aucun gain hors ligne au retour)`, true)
		data.Offline = { LastSeenAt = 0, Income = 0 }
		return
	end
	for _, field in { "LastSeenAt", "Income" } do
		local value = offline[field]
		if value ~= nil and not (type(value) == "number" and value == value and value >= 0 and value < math.huge) then
			log(`Offline.{field} illisible ({tostring(value)}) : remis à 0`, true)
			offline[field] = 0
		end
	end
end

-- v6 → v7 (colis dans l'inventaire, 2026-11-09, L-089 ; UnboxService, InventoryService). Plus de colis sur
-- les présentoirs ni de file : chaque colis possédé est rangé sous un uid neuf (HttpService:GenerateGUID,
-- jamais deux fois le même dans le profil) et va dans l'inventaire (Spot absent), d'abord ceux des
-- présentoirs dans l'ordre de leur numéro, puis ceux de la file dans son ordre. Choix le plus sûr : un
-- point du sol de la boutique ne peut pas se vérifier ici (pas de parcelle), alors qu'un colis de
-- l'inventaire se repose où le joueur veut. Aucun colis n'est perdu : Tier, Zone, ItemId, Rarity,
-- Mutation et ReadyAt ne changent pas (ReadyAt reste l'heure promise : à la pose, le colis s'ouvre au
-- plus tard à cette heure-là, UnboxService). At = maintenant (ordre de la barre). Un colis illisible
-- (pas une table) est gardé tel quel sous son uid, avec un avertissement : UnboxService et
-- InventoryService l'ignorent sans le retirer. Un Boxes ou un BoxQueue qui n'est pas une table est
-- gardé de la même façon (un colis illisible de plus). BoxQueue est retiré du profil.
local function migrateToV7(data: any, log: MigrationLog)
	local now = os.time()
	local boxes: { [string]: any } = {}
	local count = 0
	local function add(box: any, what: string)
		-- HttpService lu ici seulement (un profil sans colis n'en a pas besoin).
		local HttpService = game:GetService("HttpService")
		local uid = HttpService:GenerateGUID(false)
		while boxes[uid] ~= nil do
			uid = HttpService:GenerateGUID(false)
		end
		if type(box) == "table" then
			box.Spot = nil
			box.At = now
		else
			log(`{what} illisible ({tostring(box)}) : gardé tel quel dans l'inventaire, sous l'uid {uid}`, true)
		end
		boxes[uid] = box
		count += 1
	end
	local old = data.Boxes
	if type(old) == "table" then
		-- Présentoirs dans l'ordre de leur numéro (les clés qui ne sont pas des numéros à la fin).
		local keys: { any } = {}
		for key in old do
			table.insert(keys, key)
		end
		table.sort(keys, function(a: any, b: any): boolean
			local na, nb = tonumber(a), tonumber(b)
			if na ~= nil and nb ~= nil then
				return na < nb
			elseif na ~= nil or nb ~= nil then
				return na ~= nil
			end
			return tostring(a) < tostring(b)
		end)
		for _, key in keys do
			add(old[key], `colis du présentoir {tostring(key)}`)
		end
	elseif old ~= nil then
		add(old, "Boxes")
	end
	local queue = data.BoxQueue
	if type(queue) == "table" then
		for position, box in queue do
			add(box, `colis n° {tostring(position)} de la file`)
		end
	elseif queue ~= nil then
		add(queue, "BoxQueue")
	end
	data.Boxes = boxes
	data.BoxQueue = nil
	if count > 0 then
		log(`{count} colis rangé(s) dans l'inventaire (présentoirs et file des colis à poser)`)
	end
end

-- v7 → v8 (récompenses quotidiennes et de temps de jeu, 2026-11-09, DEV-101 ; RewardService). Rewards est
-- nouveau : complété depuis TEMPLATE (aucun jour réclamé : le joueur commence à J1 ; aucun temps de jeu
-- compté). Rien d'autre ne change. Un Rewards déjà là (jamais écrit avant la v8) garde ses valeurs
-- lisibles : nombres entiers finis ≥ 0 (Streak au plus 7), Claimed en table ; une valeur illisible repart
-- du modèle, un Rewards (ou Daily, Playtime) qui n'est pas une table aussi, avec un avertissement.
local function migrateToV8(data: any, log: MigrationLog)
	local rewards = data.Rewards
	if rewards == nil then
		return -- complété depuis TEMPLATE
	end
	if type(rewards) ~= "table" then
		log(`Rewards n'est pas une table ({tostring(rewards)}) : repart du modèle (calendrier à J1)`, true)
		data.Rewards = nil -- complété depuis TEMPLATE
		return
	end
	local function readable(value: any, max: number?): boolean
		return type(value) == "number" and value == value and value >= 0 and value % 1 == 0 and value <= (max or math.huge) and value < math.huge
	end
	for _, part in { "Daily", "Playtime" } do
		local value = rewards[part]
		if value ~= nil and type(value) ~= "table" then
			log(`Rewards.{part} n'est pas une table ({tostring(value)}) : repart du modèle`, true)
			rewards[part] = nil
		end
	end
	local daily = rewards.Daily
	if type(daily) == "table" then
		for field, max in { Streak = 7, LastDay = math.huge } :: { [string]: number } do
			if daily[field] ~= nil and not readable(daily[field], max) then
				log(`Rewards.Daily.{field} illisible ({tostring(daily[field])}) : remis à 0`, true)
				daily[field] = 0
			end
		end
	end
	local playtime = rewards.Playtime
	if type(playtime) == "table" then
		for _, field in { "Day", "Seconds" } do
			local value = playtime[field]
			if value ~= nil and not (type(value) == "number" and value == value and value >= 0 and value < math.huge) then
				log(`Rewards.Playtime.{field} illisible ({tostring(value)}) : remis à 0`, true)
				playtime[field] = 0
			end
		end
		if playtime.Claimed ~= nil and type(playtime.Claimed) ~= "table" then
			log(`Rewards.Playtime.Claimed n'est pas une table ({tostring(playtime.Claimed)}) : repart vide`, true)
			playtime.Claimed = {}
		end
	end
end

-- MIGRATIONS[n] fait passer un profil de la version n - 1 à la version n, en place, et écrit ce
-- qu'elle change avec `log`. Un profil sans Version est traité comme une version 0. La v1 est la
-- première : rien à transformer, Reconcile complète tout depuis TEMPLATE. Les champs seulement
-- nouveaux d'une version viennent de TEMPLATE, inutile de les recopier.
local MIGRATIONS: { [number]: (data: any, log: MigrationLog) -> () } = {
	[1] = function(_data: any, _log: MigrationLog) end,
	[2] = migrateToV2,
	[3] = migrateToV3,
	[4] = migrateToV4,
	[5] = migrateToV5,
	[6] = migrateToV6,
	[7] = migrateToV7,
	[8] = migrateToV8,
}

-- Vague 31 (L-112 ; agent a105) : les colis s'ouvrent désormais sur le rayon du magasin.
-- Au chargement, chaque colis déjà rangé dans le profil (Boxes, dans l'inventaire ou posé au sol : son contenu
-- ItemId, Rarity et Mutation est déjà tiré) devient un objet de l'inventaire, sans antivol (il a déjà été
-- rapporté) : Items[uid] = { Id = ItemId, Source = "NPC", At, Zone, Mutation }, sous l'uid du colis (une case
-- de la barre du bas qui le montrait montre l'objet), sinon sous un uid neuf. Sans changement de version
-- (aucun champ nouveau dans Boxes ni dans Items). Idempotent : le colis quitte Boxes dans la même exécution,
-- et un objet déjà présent sous cet uid avec le même ItemId (conversion déjà faite) n'est pas recréé. Un colis
-- illisible (pas une table, ItemId inconnu du catalogue) reste dans Boxes, tel quel. Mutation : celle du colis,
-- jamais sur un objet TutorialOnly. Vague 50 (a158) : plus aucun colis n'est donné ni rangé pendant la partie.
local function convertBoxes(data: any, log: MigrationLog)
	local boxes, items = data.Boxes, data.Items
	if type(boxes) ~= "table" or type(items) ~= "table" or next(boxes) == nil then
		return
	end
	-- Lu ici seulement (un profil sans colis n'en a pas besoin, comme HttpService).
	local Mutations = require(ReplicatedStorage.Shared.Config.Mutations)
	local converted, kept = 0, 0
	for boxUid: any, box: any in table.clone(boxes) :: any do
		local def = if type(box) == "table" and type(box.ItemId) == "string" then Catalog.ById[box.ItemId] else nil
		if def == nil then
			kept += 1
			continue
		end
		local existing = items[boxUid]
		if type(existing) == "table" and existing.Id == def.Id then
			boxes[boxUid] = nil -- déjà converti (garde-fou) : jamais deux exemplaires
			continue
		end
		local uid = boxUid
		if existing ~= nil or type(uid) ~= "string" then
			local HttpService = game:GetService("HttpService") -- lu ici seulement, comme MIGRATIONS[7]
			uid = HttpService:GenerateGUID(false)
			while items[uid] ~= nil do
				uid = HttpService:GenerateGUID(false)
			end
		end
		local zone = if type(box.Zone) == "number" and box.Zone == box.Zone then box.Zone else def.Zone
		local at = if type(box.At) == "number" and box.At == box.At then box.At else os.time()
		local mutation = if def.TutorialOnly then nil else Mutations.Sanitize(box.Mutation)
		items[uid] = { Id = def.Id, Source = "NPC", At = at, Zone = zone, Mutation = mutation }
		boxes[boxUid] = nil
		converted += 1
	end
	if converted > 0 or kept > 0 then
		log(`ouverture sur le rayon (L-112) : {converted} colis devenu(s) objet(s) de l'inventaire, {kept} colis illisible(s) gardé(s)`, kept > 0)
	end
end

-- a429 (L-327 point 2, L-339) : les ItemId du profil passent au catalogue actif (Config/Items.Version), au chargement,
-- sans changement de version : V0 proposé (Cantin, 24/11) : table de renommage Items.V2ToV3 (objet de même zone, même
-- rareté et même rang dans l'index ; rien n'est perdu ni remis à zéro), et Items.V3ToV2 si l'interrupteur est recoupé.
-- Champ ItemCatalog du profil (2 par défaut) : un profil déjà passé n'est jamais renommé deux fois (Z4_LunettesDeStar
-- est dans les deux catalogues, à deux raretés). Renomme Items[uid].Id, Boxes[uid].ItemId, les clés d'Index (date
-- la plus ancienne gardée) et d'IndexMutations (effets réunis). Un ItemId hors des tables (objet exclusif, inconnu)
-- reste tel quel.
local function switchCatalog(data: any, log: MigrationLog)
	local want = Catalog.Version
	local have = if type(data.ItemCatalog) == "number" then data.ItemCatalog else 2
	if have == want then
		return
	end
	local map: { [string]: string } = if want == 3 then Catalog.V2ToV3 else Catalog.V3ToV2
	local renamed = 0
	local indexed = 0
	if type(data.Items) == "table" then
		for _, entry in data.Items do
			if type(entry) == "table" and type(entry.Id) == "string" and map[entry.Id] ~= nil then
				entry.Id = map[entry.Id]
				renamed += 1
			end
		end
	end
	if type(data.Boxes) == "table" then
		for _, box in data.Boxes do
			if type(box) == "table" and type(box.ItemId) == "string" and map[box.ItemId] ~= nil then
				box.ItemId = map[box.ItemId]
				renamed += 1
			end
		end
	end
	if type(data.Index) == "table" then
		local index: { [any]: any } = {}
		for id, at in data.Index do
			local key = if type(id) == "string" then map[id] or id else id
			if key ~= id then
				indexed += 1
			end
			local known = index[key]
			index[key] = if type(known) == "number" and type(at) == "number" then math.min(known, at) else known or at
		end
		data.Index = index
	end
	if type(data.IndexMutations) == "table" then
		local columns: { [any]: any } = {}
		for id, effects in data.IndexMutations do
			local key = if type(id) == "string" then map[id] or id else id
			local known = columns[key]
			if type(known) == "table" and type(effects) == "table" then
				for effect, at in effects do
					local before = known[effect]
					known[effect] = if type(before) == "number" and type(at) == "number" then math.min(before, at) else before or at
				end
			else
				columns[key] = known or effects
			end
		end
		data.IndexMutations = columns
	end
	data.ItemCatalog = want
	if renamed > 0 or indexed > 0 then
		log(`catalogue d'objets v{have} → v{want} (L-327) : {renamed} objet(s) ou colis et {indexed} entrée(s) de l'index renommé(s)`)
	end
end

-- Audit 13/12 (I3x, lot L6b) : un objet dont l'ItemId n'est plus dans aucun catalogue (ni l'actif, Items.Resolve, ni
-- l'autre catalogue ou une zone à thème coupée, Items.OtherAssets) est invisible, ni exposable ni vendable, sans un mot.
-- Au chargement, une ligne orange en donne la liste (10 ItemId au plus). Rien n'est retiré ni remplacé : une table de
-- remplacement est une décision à prendre avant tout retrait d'objet.
local function warnUnknownItems(data: any, log: MigrationLog)
	if type(data.Items) ~= "table" then
		return
	end
	local counts: { [string]: number } = {}
	local total = 0
	for _, entry in data.Items do
		local id = if type(entry) == "table" then entry.Id else nil
		if type(id) == "string" and Catalog.Resolve(id) == nil and Catalog.OtherAssets[`ITM_{id}`] ~= true then
			counts[id] = (counts[id] or 0) + 1
			total += 1
		end
	end
	if total == 0 then
		return
	end
	local ids: { string } = {}
	for id, count in counts do
		table.insert(ids, if count > 1 then `{id} ×{count}` else id)
	end
	table.sort(ids)
	if #ids > 10 then
		ids = { table.unpack(ids, 1, 10) }
		table.insert(ids, "…")
	end
	log(`{total} objet(s) dont l'ItemId est sorti du catalogue v{Catalog.Version} (invisibles, ni exposables ni vendables ; gardés tels quels) : {table.concat(ids, ", ")}`, true)
end

-- Messages d'expulsion, lus par le joueur : en anglais (L-036).
local MESSAGES = {
	LoadFailed = "Your save couldn't be loaded. Please come back in a moment.",
	SessionEnded = "Your game was closed on this server, probably because it opened on another one. Rejoin to keep playing.",
	TooNew = "The game was just updated. Join a new server to get your progress back.",
	MigrationFailed = "Your save couldn't be updated. Please come back in a moment. If it keeps happening, let us know.",
}

local DataService = {}
DataService.Priority = 1 -- démarre avant les autres services

function DataService.GetStoreName(): string
	return STORE_NAME
end

function DataService.StoreNameFor(gameId: number?): string
	return storeNameFor(gameId)
end

-- a501 : suffixe à ajouter au nom des autres DataStores du jeu (classements) : non vide sur le jeu TEST seulement.
function DataService.GetDataSuffix(): string
	return DATA_SUFFIX
end

function DataService.DataSuffixFor(gameId: number?): string
	return dataSuffixFor(gameId)
end

local store: Store? = nil
local profiles: { [Player]: StoreProfile } = {}
local loading: { [Player]: boolean } = {}
local joinedAt: { [Player]: number } = {}
local loadedListeners: { PlayerListener } = {}
local releasingListeners: { PlayerListener } = {}
local cashListeners: { CashListener } = {}
-- BigMoneySafe : reste en mémoire de chaque joueur (voir l'en-tête, OnCashChanged), toujours 0 sous 2^53.
local cashCarry: { [Player]: number } = {}

local function deepCopy<T>(value: T): T
	if type(value) ~= "table" then
		return value :: any -- le nouveau solveur ne voit pas qu'une valeur affinée reste un T
	end
	local copy = {}
	for key, child in value :: any do
		copy[key] = deepCopy(child)
	end
	return (copy :: any) :: T
end

-- a486 (Cantin, 25/11 ; note d'a479 « économie B/T », section 9) : un profil sauvegardé dans une autre table de
-- l'économie que celle du serveur (Config/Economy.Version) y est converti au chargement, dans les deux sens, sans
-- changement de version (champ Economy du profil, absent = 1 ; Shared/EconomyProfile) : argent par la courbe des
-- armes, Speed par la courbe des panneaux (avec le meilleur trail possédé), meilleurs revenus au rapport du revenu
-- des objets exposés. Objets, armes, auras, trails, niveaux, arbre et achats ne sont jamais touchés. Avec la table 1
-- et un profil d'avant (sans champ Economy), rien n'est écrit. Sur une copie : en cas d'erreur, le profil reste tel
-- quel (et sera converti au chargement suivant). 09/12 (A9) : la table 2 « poids » (WeightIncomeV2) compte comme une
-- table à part, la 3 (Config/Economy.ProfileKey) : passer de la 2 à la 3 ou de la 3 à la 2 convertit aussi.
local function switchEconomy(data: any, log: MigrationLog)
	-- Lus ici seulement, comme ItemWeight ; un arbre sans Config/Economy (ou sans Shared/EconomyProfile) n'a qu'une table.
	local economyModule = ReplicatedStorage.Shared.Config:FindFirstChild("Economy")
	local profileModule = ReplicatedStorage.Shared:FindFirstChild("EconomyProfile")
	if economyModule == nil or profileModule == nil then
		return
	end
	local Economy = require(economyModule :: any) :: any
	-- 09/12 (A9) : tables de profil 1, 2 et 3 (table 2 « poids » ; Config/Economy.ProfileTables), lues dans le profil
	-- par EconomyProfile.ProfileVersion (champs Economy et EconomyWeightV2 ; anciens profils : son en-tête).
	local EconomyProfile = require(profileModule :: any) :: any
	local tables = Economy.ProfileTables
	local want: number = Economy.ProfileKey
	local have: number = EconomyProfile.ProfileVersion(data)
	if have == want then
		return
	end
	-- Meilleur trail possédé (multiplicateur de la Speed affichée ; le même dans les deux tables).
	local Cosmetics = require(ReplicatedStorage.Shared.Config.Cosmetics) :: any
	local trail = 1
	if type(data.Cosmetics) == "table" and type(data.Cosmetics.Trails) == "table" then
		for _, id in data.Cosmetics.Trails do
			local cosmetic = if type(id) == "string" then Cosmetics.ById[id] else nil
			if cosmetic and cosmetic.Kind == "Trail" and type(cosmetic.Multiplier) == "number" then
				trail = math.max(trail, cosmetic.Multiplier)
			end
		end
	end
	-- Objets exposés : leur rareté et la part de leur revenu qui ne dépend pas de la table (zone, rang) ; a497 : et leur
	-- revenu dans chaque table (Formulas.ItemIncomeIn), la zone ne comptant pas de la même façon dans les deux.
	local Rarities = require(ReplicatedStorage.Shared.Config.Rarities) :: any
	local Formulas = require(ReplicatedStorage.Shared.Config.Formulas) :: any
	local shown: { { Rarity: string, Factor: number, Before: number?, After: number? } } = {}
	if type(data.Display) == "table" and type(data.Items) == "table" then
		for _, uid in data.Display do
			local entry = if type(uid) == "string" then data.Items[uid] else nil
			local item = if type(entry) == "table" and type(entry.Id) == "string" then Catalog.ById[entry.Id] else nil
			local rarity = if item then Rarities.ById[item.Rarity] else nil
			if item and rarity and type(rarity.Income) == "number" and rarity.Income > 0 then
				local ok, income = pcall(Formulas.ItemIncome, item.Id)
				local okBefore, before = pcall(Formulas.ItemIncomeIn, item.Id, tables[have])
				local okAfter, after = pcall(Formulas.ItemIncomeIn, item.Id, tables[want])
				if ok and type(income) == "number" then
					local row: { Rarity: string, Factor: number, Before: number?, After: number? } = {
						Rarity = item.Rarity :: string,
						Factor = (income :: number) / rarity.Income,
						Before = if okBefore and type(before) == "number" then before else nil,
						After = if okAfter and type(after) == "number" then after else nil,
					}
					table.insert(shown, row)
				end
			end
		end
	end
	local copy = deepCopy(data)
	local lines = EconomyProfile.Convert(copy, want, {
		TrailMultiplier = trail,
		IncomeRatio = EconomyProfile.IncomeRatio(shown, have, want),
	})
	for key, value in copy do
		data[key] = value
	end
	-- 09/12 (A9) : un champ retiré par la conversion (EconomyWeightV2, de retour à la table 1) l'est aussi du profil.
	for key in data do
		if copy[key] == nil then
			data[key] = nil
		end
	end
	for _, line in lines or {} do
		log(line)
	end
end

-- a515 (Cantin, 27/11) : le garde du corps (Bodyguards) et le garde de porte (DoorGuard) sont retirés du jeu pour la V1
-- (Features.Bodyguards / BodyguardsDev et DoorGuard / DoorGuardDev coupés) ; ceux qui les ont achetés sur DEV ou TEST
-- les perdent, sans remboursement : leurs niveaux sont retirés du champ SkillTree du profil (le seul où ils sont gardés ;
-- ShopDefenseService ne sauvegarde rien), une fois par profil (DefensesRetired = true ensuite, même sans rien à
-- retirer). Jamais dans le store de PROD (Balance.Profiles.StoreName, « PlayerData ») : seulement les profils DEV et
-- TEST, chargés par ProfileStore (storeName = celui de ce serveur). Les autres nœuds de l'arbre restent (DoorGuard
-- s'ouvrait avec Bodyguards 1 : tous deux retirés). Renvoie le nombre de niveaux retirés (nil : pas lancée).
local RETIRED_DEFENSES = { "Bodyguards", "DoorGuard" }
local function removeRetiredDefenses(data: any, log: MigrationLog, storeName: string): number?
	if storeName == Balance.Profiles.StoreName or data.DefensesRetired == true then
		return nil
	end
	local removed = 0
	local tree = data.SkillTree
	if type(tree) == "table" then
		for _, id in RETIRED_DEFENSES do
			if tree[id] ~= nil then
				log(`défenses retirées (a515) : {id} niveau {tostring(tree[id])} retiré, sans remboursement`)
				tree[id] = nil
				removed += 1
			end
		end
	end
	data.DefensesRetired = true
	return removed
end

-- L-1034 (Cantin, 24/12) : une arme retirée de la vente et remplacée par une autre (Config/Tools.Replaced : Sail Axe par Bearded Axe
-- quand son modèle est dans la place ; vide sinon, et en PROD tant que la zone 9 est fermée : rien n'est écrit). Qui a l'ancienne
-- reçoit la nouvelle, sans payer, équipée si l'ancienne l'était. À chaque chargement, sans marque : déjà fait, rien ne change.
-- L'ancienne reste dans Owned, sans effet (le jeu ignore une arme hors de sa liste) : interrupteur coupé ou ancienne version du
-- jeu remise, le joueur l'a encore (poings en main jusqu'à ce qu'il la reprenne).
local function replaceWeapons(data: any, log: MigrationLog)
	local module = ReplicatedStorage.Shared.Config:FindFirstChild("Tools") -- lu ici seulement, comme Config/Economy (switchEconomy)
	local replaced: any = if module ~= nil then (require(module :: any) :: any).Replaced else nil
	for old, new in replaced or {} do
		local tools = data.Tools
		if table.find(tools.Owned, old) == nil then
			continue
		end
		local given = table.find(tools.Owned, new) == nil
		if given then
			table.insert(tools.Owned, new)
		end
		local equipped = tools.Equipped == old
		if equipped then
			tools.Equipped = new
		end
		if given or equipped then
			log(`arme {old} remplacée par {new}{if given then ", donnée" else ""}{if equipped then ", équipée" else ""} (L-1034)`)
		end
	end
end

local function isSaving(): boolean
	return ProfileStore.DataStoreState == "Access"
end

-- Les profils de ce serveur sont-ils vraiment sauvegardés ? (faux : Studio sans accès aux services d'API, mode mock)
function DataService.IsSaving(): boolean
	return isSaving()
end

local function kick(player: Player, message: string)
	if player.Parent == Players then
		player:Kick(message)
	end
end

-- Renvoie une fonction qui retire `listener` de `list`.
local function subscribe<T>(list: { T }, listener: T): () -> ()
	table.insert(list, listener)
	return function()
		local index = table.find(list, listener)
		if index then
			table.remove(list, index)
		end
	end
end

-- Met `data` à la version courante. "TooNew" : profil écrit par une version plus
-- récente du jeu (serveur pas encore à jour) ; on n'y touche pas.
local function migrate(data: any, log: MigrationLog): "Ok" | "TooNew"
	local version = if type(data.Version) == "number" then data.Version else 0
	if version > CURRENT_VERSION then
		return "TooNew"
	end
	for target = version + 1, CURRENT_VERSION do
		local step = MIGRATIONS[target]
		if step == nil then
			error(`migration vers la v{target} absente`)
		end
		step(data, function(message: string, warning: boolean?)
			log(`migration v{target} : {message}`, warning)
		end)
		data.Version = target
	end
	return "Ok"
end

-- Écritures du départ : écouteurs d'OnProfileReleasing (plaques encaissées, tapis, boost…) puis temps de jeu.
local function runReleasing(player: Player, profile: StoreProfile)
	for _, listener in table.clone(releasingListeners) do
		local ok, err = pcall(listener, player)
		if not ok then
			warn(`[DataService] OnProfileReleasing ({player.Name}) : {err}`)
		end
	end
	local started = joinedAt[player]
	if started and profile:IsActive() then
		profile.Data.Lifetime.PlaySeconds += math.max(0, os.time() - started)
	end
end

-- L-911 puis PREROLL-1712 (Cantin 17/12, recommandation Roblox du 14/12 : le jeu se charge derrière la pub ; Features.PreRollWait
-- / PreRollWaitDev, Shared/PreRoll) : le profil est chargé, migré et complété PENDANT la pub de chargement, mais n'est donné au
-- jeu (profiles[player], OnProfileLoaded, attribut ProfileLoaded) qu'à Player.Presence = Connected. D'ici là Get(player) rend
-- nil : ni parcelle (rien à voler), ni revenus, ni tapis, ni tuto, ni minuteurs, ni écriture du départ. Secours : au plus
-- PreRoll.MaxWait s depuis l'arrivée (signal de fin de pub qui ne vient jamais), jamais d'attente de plus quand Connected vient.
-- Rend true si le joueur est toujours là. Coupé : rien n'est lu, aucune attente, comme avant. Une erreur (module absent ou cassé)
-- donne le profil au jeu quand même, jamais un chargement bloqué pour toujours.
local function awaitPreRoll(player: Player, arrived: number): boolean
	-- step : une attente plus courte qu'une lecture de Presence (PreRoll.Step) n'est pas une pub (joueur PC, pub refusée).
	local waitedOk, presence, waited, step = pcall(function(): (string, number, number)
		local PreRoll = require(ReplicatedStorage.Shared.PreRoll) :: any
		local result, seconds = PreRoll.WaitConnected(player, math.max(0, PreRoll.MaxWait - (os.clock() - arrived)))
		return result, seconds, PreRoll.Step
	end)
	if not waitedOk then
		warn(`[DataService] {player.Name} : attente de la pub de chargement en erreur ({presence}), profil chargé quand même`)
	elseif presence == "Timeout" then
		warn(`[DataService] {player.Name} : toujours pas Connected après {math.floor(os.clock() - arrived)} s (pub de chargement ?), profil chargé quand même`)
	elseif presence == "Connected" and waited >= step then
		print(`[DataService] {player.Name} : pub de chargement finie après {string.format("%.1f", os.clock() - arrived)} s, profil déjà chargé`)
	end
	return player.Parent == Players
end

local function loadProfile(player: Player)
	if store == nil or loading[player] or profiles[player] then
		return
	end
	local activeStore = store :: Store
	loading[player] = true
	local arrived = os.clock() -- PREROLL-1712 : le délai de secours de la pub de chargement compte depuis l'arrivée
	local key = `Player_{player.UserId}`

	local ok, result = pcall(function(): StoreProfile?
		return activeStore:StartSessionAsync(key, {
			-- Arrête d'essayer si le joueur est parti pendant le chargement.
			Cancel = function(): boolean
				return player.Parent ~= Players
			end,
		})
	end)
	loading[player] = nil

	if not ok then
		warn(`[DataService] {player.Name} ({key}) : erreur au chargement : {result}`)
		kick(player, MESSAGES.LoadFailed)
		return
	end
	local profile = result
	if profile == nil then
		-- Joueur parti, serveur en arrêt, ou session impossible à ouvrir (ProfileStore abandonne après 120 s).
		if player.Parent == Players then
			warn(`[DataService] {player.Name} ({key}) : session impossible à ouvrir`)
		end
		kick(player, MESSAGES.LoadFailed)
		return
	end
	if player.Parent ~= Players then
		profile:EndSession()
		return
	end

	-- Migration sur une copie : en cas d'erreur, la sauvegarde d'origine reste intacte.
	local migrated = deepCopy(profile.Data)
	local function migrationLog(message: string, warning: boolean?)
		local line = `[DataService] {player.Name} ({key}) : {message}`
		if warning then
			warn(line)
		else
			print(line)
		end
	end
	local migrateOk, status = pcall(migrate, migrated, migrationLog)
	if not migrateOk then
		warn(`[DataService] {player.Name} ({key}) : échec de la migration : {status}`)
		profile:EndSession()
		kick(player, MESSAGES.MigrationFailed)
		return
	end
	if status == "TooNew" then
		warn(`[DataService] {player.Name} ({key}) : profil en v{profile.Data.Version}, ce serveur ne connaît que la v{CURRENT_VERSION}`)
		profile:EndSession()
		kick(player, MESSAGES.TooNew)
		return
	end
	profile.Data = migrated
	profile:Reconcile()
	-- a429 (L-327) : ItemId au catalogue actif (v2 ou v3), avant convertBoxes qui lit Config/Items.
	local switched, switchProblem = pcall(switchCatalog :: any, profile.Data, migrationLog)
	if not switched then
		warn(`[DataService] {player.Name} ({key}) : passage au catalogue v{Catalog.Version} impossible ({switchProblem}), objets gardés tels quels`)
	end
	-- a486 : profil dans la table de l'économie du serveur (switchEconomy), après le catalogue (ItemId à jour).
	local switchedEconomy, economyProblem = pcall(switchEconomy :: any, profile.Data, migrationLog)
	if not switchedEconomy then
		warn(`[DataService] {player.Name} ({key}) : conversion de l'économie impossible ({economyProblem}), profil gardé tel quel`)
	end
	-- a515 : garde du corps et garde de porte retirés des profils DEV et TEST, une fois (removeRetiredDefenses).
	local retired, retiredProblem = pcall(removeRetiredDefenses :: any, profile.Data, migrationLog, STORE_NAME)
	if not retired then
		warn(`[DataService] {player.Name} ({key}) : retrait des défenses impossible ({retiredProblem}), profil gardé tel quel`)
	end
	-- L-1034 : Sail Axe remplacée par Bearded Axe, si elle est en vente sur ce serveur (replaceWeapons).
	local swapped, swapProblem = pcall(replaceWeapons :: any, profile.Data, migrationLog)
	if not swapped then
		warn(`[DataService] {player.Name} ({key}) : remplacement d'arme impossible ({swapProblem}), armes gardées telles quelles`)
	end
	-- Vague 31 (L-112) : colis déjà rangés → objets de l'inventaire (convertBoxes), avant tout écouteur.
	-- Vague 50 (a158) : sans condition (plus aucun colis rangé ni ouvert en base, quel que soit Features.ShelfOpen).
	local converted, problem = pcall(convertBoxes :: any, profile.Data, migrationLog) -- :: any : sinon l'ancien solveur croit que pcall ne renvoie qu'une valeur
	if not converted then
		warn(`[DataService] {player.Name} ({key}) : conversion des colis impossible ({problem}), colis gardés`)
	end
	-- Vague 62 (a203, Cantin) : un objet sans poids reçoit celui de son ancienne mutation de taille (ItemWeight.Migrate,
	-- Config/Weight.Legacy : au moins son revenu d'avant), sans changement de version (champ facultatif Items[uid].Weight).
	local weighed, weightProblem = pcall(function()
		local ItemWeight = require(ReplicatedStorage.Shared.ItemWeight) :: any -- lu ici seulement, comme Config/Mutations (convertBoxes)
		local count = ItemWeight.Migrate(profile.Data.Items)
		if count > 0 then
			migrationLog(`poids (vague 62) : {count} objet(s) pesé(s)`)
		end
	end)
	if not weighed then
		warn(`[DataService] {player.Name} ({key}) : poids des objets impossible ({weightProblem}), objets gardés tels quels`)
	end
	-- a280 (L-294, Cantin le 2026-11-23) : passage à la boutique à 8 présentoirs en bas puis l'étage acheté, une fois, dès que
	-- le Floor_2 du gabarit est là (ShopFloor.Migrate : même nombre de places, objets des présentoirs 9 à 20 montés à l'étage
	-- ou rendus à l'inventaire) ; champ ShopLayout, sans changement de version.
	local laidOut, layoutProblem = pcall(function()
		local ShopFloor = require(ReplicatedStorage.Shared.ShopFloor) :: any -- lu ici seulement, comme ItemWeight
		local floor = ShopFloor.TemplateFloor()
		local note = if floor then ShopFloor.Migrate(profile.Data, ShopFloor.Capacity(floor)) else nil
		if note then
			migrationLog(note)
		end
	end)
	if not laidOut then
		warn(`[DataService] {player.Name} ({key}) : passage à la boutique à étage impossible ({layoutProblem}), boutique gardée telle quelle`)
	end
	-- Audit 13/12 (I3x) : objets hors de tout catalogue, après les conversions (ItemId à jour) ; une ligne, rien n'est changé.
	local listed, listProblem = pcall(warnUnknownItems :: any, profile.Data, migrationLog)
	if not listed then
		warn(`[DataService] {player.Name} ({key}) : relevé des objets hors catalogue impossible ({listProblem})`)
	end
	profile:AddUserId(player.UserId)

	-- Fin de session sans départ du joueur : profil repris par un autre serveur.
	-- (À l'arrêt du serveur, Roblox expulse déjà tout le monde avec son propre message.)
	-- Features.ShutdownCashSafe / ShutdownCashSafeDev (08/12, relecture des échecs silencieux) : à l'arrêt du serveur
	-- (BindToClose de ProfileStore, « Shutdown ») ou à une reprise par un autre serveur (« External »), ProfileStore
	-- lance la dernière sauvegarde sans passer par releaseProfile : OnLastSave, puis OnSessionEnd (qui vide
	-- profiles[player] ci-dessous), puis l'écriture. Le PlayerRemoving qui suit trouvait le profil déjà vidé : aucun
	-- écouteur d'OnProfileReleasing, l'argent des plaques perdu sans un mot. Allumé : les écritures du départ se font
	-- ici, avant l'écriture finale (profil encore actif, Signal de ProfileStore lancé sans attente). Départ normal :
	-- releaseProfile a déjà vidé profiles[player] avant EndSession, rien n'est refait. Éteint : comme avant.
	local lastSave = (profile :: any).OnLastSave
	if lastSave ~= nil then
		lastSave:Connect(function(_reason: string)
			if profiles[player] == profile and shutdownCashSafe() then
				runReleasing(player, profile)
			end
		end)
	end
	profile.OnSessionEnd:Connect(function()
		profiles[player] = nil
		joinedAt[player] = nil
		cashCarry[player] = nil
		if not ProfileStore.IsClosing then
			kick(player, MESSAGES.SessionEnded)
		end
	end)

	-- PREROLL-1712 (awaitPreRoll) : profil prêt, donné au jeu seulement à la fin de la pub. Parti pendant la pub : la session
	-- se ferme sur la sauvegarde chargée (jamais un profil vide), sans écriture du départ ; session reprise par un autre
	-- serveur pendant la pub : OnSessionEnd l'a déjà expulsé. loading garde le joueur d'un second chargement d'ici là.
	loading[player] = true
	local stays = awaitPreRoll(player, arrived)
	loading[player] = nil
	if not stays or not profile:IsActive() then
		profile:EndSession()
		return
	end

	profiles[player] = profile
	joinedAt[player] = os.time()
	cashCarry[player] = nil -- BigMoneySafe : reste repart de 0 à chaque chargement
	player:SetAttribute(CASH_ATTRIBUTE, profile.Data.Cash)
	player:SetAttribute(DIAMONDS_ATTRIBUTE, DataService.GetDiamonds(player))
	local mode = if isSaving() then "" else ", mode mock : non sauvegardé"
	print(`[DataService] {player.Name} : profil {key} chargé (v{profile.Data.Version}{mode})`)

	for _, listener in table.clone(loadedListeners) do
		task.spawn(listener, player)
	end
	-- a532 : profil prêt, pour l'écran de chargement du client (LoadingConfig.ProfileAttribute).
	player:SetAttribute(PROFILE_LOADED_ATTRIBUTE, true)
end

-- Départ normal (Players.PlayerRemoving). profiles[player] est vidé AVANT EndSession : la dernière sauvegarde
-- (OnLastSave « Manual ») voit alors que les écritures du départ sont faites et ne les refait pas.
local function releaseProfile(player: Player)
	local profile = profiles[player]
	if profile == nil then
		return
	end
	runReleasing(player, profile)
	profiles[player] = nil
	joinedAt[player] = nil
	cashCarry[player] = nil -- BigMoneySafe : moins d'un demi-écart de Cash, sous la précision de la sauvegarde
	profile:EndSession()
end

local function notifyCash(player: Player, cash: number)
	player:SetAttribute(CASH_ATTRIBUTE, cash)
	for _, listener in table.clone(cashListeners) do
		task.spawn(listener, player, cash)
	end
end

local function isValidAmount(amount: number): boolean
	return type(amount) == "number" and amount == amount and amount >= 0 and amount < math.huge
end

function DataService.Get(player: Player): Data?
	local profile = profiles[player]
	if profile ~= nil and profile:IsActive() then
		return profile.Data
	end
	return nil
end

-- Date de création du profil (secondes unix : ProfileCreateTime de ProfileStore, posé à la toute première arrivée du
-- compte dans ce jeu, mock compris) ; nil : profil pas chargé, ou date absente (0). Lu par PlayerTitleService (OG).
function DataService.CreatedAt(player: Player): number?
	local profile = profiles[player]
	if profile ~= nil and profile:IsActive() then
		local created = (profile :: any).FirstSessionTime
		if type(created) == "number" and created > 0 then
			return created
		end
	end
	return nil
end

function DataService.IsLoaded(player: Player): boolean
	return DataService.Get(player) ~= nil
end

function DataService.WaitFor(player: Player, timeout: number?): Data?
	local deadline = os.clock() + (timeout or DEFAULT_WAIT_TIMEOUT)
	while true do
		local data = DataService.Get(player)
		if data ~= nil then
			return data
		end
		-- Un chargement raté expulse le joueur : la boucle s'arrête alors aussi.
		if player.Parent ~= Players or os.clock() >= deadline then
			return nil
		end
		task.wait()
	end
end

function DataService.OnProfileLoaded(listener: PlayerListener): () -> ()
	local disconnect = subscribe(loadedListeners, listener)
	for player in table.clone(profiles) do
		if DataService.IsLoaded(player) then
			task.spawn(listener, player)
		end
	end
	return disconnect
end

function DataService.OnProfileReleasing(listener: PlayerListener): () -> ()
	return subscribe(releasingListeners, listener)
end

function DataService.OnCashChanged(listener: CashListener): () -> ()
	return subscribe(cashListeners, listener)
end

local function bigMoneySafe(): boolean
	local flags = BIG_MONEY
	if flags == nil then
		return false
	end
	return flags.features.BigMoneySafe == true or (flags.features.BigMoneySafeDev == true and flags.isDev)
end

-- Somme exacte de Knuth : s = a + b arrondi, et ce que l'arrondi a laissé de côté (a + b = s + e exactement).
local function twoSum(a: number, b: number): (number, number)
	local s = a + b
	local bb = s - a
	return s, (a - (s - bb)) + (b - bb)
end

-- BigMoneySafe : Cash + delta + reste, nouveau Cash et nouveau reste (gardé seulement à 2^53 et plus : en dessous,
-- les dollars entiers sont exacts et le calcul est celui d'avant). false si le résultat n'est pas fini.
local function bigMoneySum(player: Player, cash: number, delta: number): (boolean, number, number)
	local carry = cashCarry[player] or 0
	local s, e = twoSum(cash, delta)
	local total, rest = twoSum(s, e + carry)
	if total ~= total or total == math.huge or total == -math.huge then
		return false, cash, carry
	end
	if total < 0 then
		return true, 0, 0 -- reste négatif plus grand que Cash : moins d'un demi-écart, laissé au joueur
	end
	return true, total, if math.abs(total) >= BIG_MONEY_FROM then rest else 0
end

function DataService.AddCash(player: Player, amount: number): number?
	local data = DataService.Get(player)
	if data == nil or not isValidAmount(amount) then
		return nil
	end
	if bigMoneySafe() then
		local finite, total, carry = bigMoneySum(player, data.Cash, amount)
		if not finite then
			return nil
		end
		data.Cash = total
		cashCarry[player] = (if carry ~= 0 then carry else nil) :: any
	else
		data.Cash += amount
	end
	notifyCash(player, data.Cash)
	return data.Cash
end

function DataService.SpendCash(player: Player, amount: number): boolean
	local data = DataService.Get(player)
	if data == nil or not isValidAmount(amount) or data.Cash < amount then
		return false
	end
	if bigMoneySafe() then
		if amount == data.Cash then
			data.Cash = 0 -- tout l'argent part (renaissance) : le reste aussi
			cashCarry[player] = nil
		else
			local _, total, carry = bigMoneySum(player, data.Cash, -amount)
			data.Cash = total
			cashCarry[player] = (if carry ~= 0 then carry else nil) :: any
		end
	else
		data.Cash -= amount
	end
	notifyCash(player, data.Cash)
	return true
end

function DataService.GetDiamonds(player: Player): number
	local data = DataService.Get(player)
	local diamonds: any = if data then data.Diamonds else nil
	if type(diamonds) ~= "number" or diamonds ~= diamonds or diamonds < 0 or diamonds == math.huge then
		return 0
	end
	return math.floor(diamonds)
end

function DataService.Save(player: Player): boolean
	local profile = profiles[player]
	if profile == nil or not profile:IsActive() then
		return false
	end
	local ok, err = pcall(function()
		profile:Save()
	end)
	if not ok then
		warn(`[DataService] {player.Name} : sauvegarde immédiate impossible : {err}`)
		return false
	end
	return true
end

function DataService.SaveAsync(player: Player, isSaved: (saved: any) -> boolean): boolean
	local profile = profiles[player]
	if profile == nil or not profile:IsActive() then
		return false
	end
	local confirmed = false
	local function check(saved: any)
		if confirmed or type(saved) ~= "table" then
			return
		end
		local ok, result = pcall(isSaved, saved)
		confirmed = ok and result == true
	end
	check(profile.LastSavedData)
	if confirmed then
		return true
	end
	local connection = profile.OnAfterSave:Connect(check)
	local ok, err = pcall(function()
		profile:Save()
	end)
	if not ok then
		warn(`[DataService] {player.Name} : sauvegarde demandée impossible ({err}) : attente de la suivante`)
	end
	-- Profil fermé avant la confirmation (départ) : false, mais la sauvegarde de fin de session de
	-- ProfileStore contient quand même ce qui a été écrit dans Data.
	while not confirmed and profile:IsActive() do
		task.wait()
	end
	connection:Disconnect()
	return confirmed
end

-- Cantin 09/12 (Features.StealSaveVictimFirst, PvP/VictimFirst) : la dernière version écrite du profil vérifie-t-elle
-- isSaved ? Sans yield, sans rien sauvegarder. true : oui ; false : pas encore (ou isSaved en erreur) ; nil : profil
-- fermé ou pas chargé (sa sauvegarde de fin de session, si elle a lieu, contient ce qui a été écrit dans Data).
function DataService.SavedState(player: Player, isSaved: (saved: any) -> boolean): boolean?
	local profile = profiles[player]
	if profile == nil or not profile:IsActive() then
		return nil
	end
	local saved = profile.LastSavedData
	if type(saved) ~= "table" then
		return false
	end
	local ok, result = pcall(isSaved, saved)
	return ok and result == true
end

-- Vague 29 (panel admin, L-108 point 4) : copie neuve du modèle d'un nouveau profil (schéma courant), pour la
-- remise à zéro d'AdminService. Sans yield.
function DataService.NewData(): Data
	return deepCopy(TEMPLATE)
end

-- N9 (Cantin 21/12) : copie et relecture d'un profil avant une remise à zéro par un admin (voir l'en-tête).
local BACKUP_STORE = "ProfileBackup_" -- + UserId ; ne jamais renommer (copies oubliées)

-- V0 : attente maximale d'une copie ou de sa lecture, en secondes.
local BACKUP_TIMEOUT = 10

-- Appel au DataStore borné dans le temps : (ok, résultat ou erreur), ou (nil, nil) sans réponse à temps ; `expired()` dit à l'appel
-- encore en route qu'on ne l'attend plus.
local function callInTime(call: (expired: () -> boolean) -> any): (boolean?, any)
	local deadline = os.clock() + BACKUP_TIMEOUT
	local done, ok, result = false, false, nil :: any
	task.spawn(function()
		local callOk, callResult = pcall(call, function(): boolean
			return os.clock() >= deadline
		end)
		ok, result, done = callOk, callResult, true
	end)
	while not done do
		if os.clock() >= deadline then
			return nil, nil
		end
		task.wait(0.1)
	end
	return ok, result
end

local function backupStore(player: Player): any
	return (game:GetService("DataStoreService") :: any):GetDataStore(BACKUP_STORE .. tostring(player.UserId))
end

function DataService.BackupAsync(player: Player, by: number, action: string): (string?, string?, Data?)
	local data = DataService.Get(player)
	if data == nil then
		return nil, "profile not loaded", nil
	end
	if not isSaving() then
		return nil, "no save access on this server", nil
	end
	local at = os.time()
	local key = os.date("!%Y%m%d-%H%M%S", at) :: string
	local record = { UserId = player.UserId, Store = STORE_NAME, At = at, By = by, Action = action, Data = deepCopy(data) }
	local taken = false
	local ok, result = callInTime(function(expired: () -> boolean): any
		return backupStore(player):UpdateAsync(key, function(old: any): ...any
			taken = old ~= nil
			if taken or expired() then
				return nil
			end
			return record, if player.UserId > 0 then { player.UserId } else nil
		end)
	end)
	if ok == nil then
		warn(`[DataService] {player.Name} : copie du profil {key} sans réponse en {BACKUP_TIMEOUT} s, abandonnée`)
		return nil, `no answer in {BACKUP_TIMEOUT} s`, nil
	elseif not ok then
		warn(`[DataService] {player.Name} : copie du profil {key} ratée : {result}`)
		return nil, "save error", nil
	elseif taken then
		return nil, "try again", nil
	elseif type(result) ~= "table" or type(result.Data) ~= "table" then
		return nil, "not written", nil
	end
	print(`[DataService] {player.Name} ({player.UserId}) : profil copié dans « {BACKUP_STORE}{player.UserId} », clé {key}`)
	return key, nil, record.Data
end

function DataService.ReadBackupAsync(player: Player, key: string): (Data?, string?)
	if not isSaving() then
		return nil, "no save access on this server"
	end
	local ok, record = callInTime(function(): any
		return (backupStore(player):GetAsync(key)) -- parenthèses : la valeur seule, sans DataStoreKeyInfo
	end)
	if ok == nil then
		return nil, `no answer in {BACKUP_TIMEOUT} s`
	elseif not ok then
		warn(`[DataService] {player.Name} : copie {key} illisible : {record}`)
		return nil, "read error"
	end
	if type(record) ~= "table" or type(record.Data) ~= "table" then
		return nil, "copy missing"
	elseif record.UserId ~= player.UserId or record.Store ~= STORE_NAME then
		return nil, "copy of another profile"
	end
	local data = deepCopy(record.Data)
	local function copyLog(message: string, warning: boolean?)
		local line = `[DataService] {player.Name}, copie {key} : {message}`
		if warning then
			warn(line)
		else
			print(line)
		end
	end
	local migrated, status = pcall(function(): string
		local result = migrate(data, copyLog)
		if result == "Ok" then
			switchCatalog(data, copyLog)
		end
		return result
	end)
	if not migrated or status ~= "Ok" then
		warn(`[DataService] {player.Name} : copie {key} pas mise à jour : {status}`)
		return nil, "copy from another version"
	end
	return data, nil
end

function DataService.Init()
	for version = 1, CURRENT_VERSION do
		if MIGRATIONS[version] == nil then
			error(`[DataService] MIGRATIONS[{version}] manque pour CURRENT_VERSION = {CURRENT_VERSION}`)
		end
	end

	store = ProfileStore.New(STORE_NAME, TEMPLATE)

	Players.PlayerAdded:Connect(loadProfile)
	Players.PlayerRemoving:Connect(releaseProfile)
	-- Joueurs arrivés avant le démarrage du service (Studio, Play rapide).
	for _, player in Players:GetPlayers() do
		task.spawn(loadProfile, player)
	end
end

function DataService.Start()
	-- ProfileStore teste l'accès aux DataStores au lancement (en Studio, cela prend un instant).
	while ProfileStore.DataStoreState == "NotReady" do
		task.wait()
	end
	local state = ProfileStore.DataStoreState
	if DATA_SUFFIX ~= "" then
		-- a501 : jeu TEST, ses propres DataStores (profils et classements).
		print(`[DataService] jeu TEST : profils lus dans « {STORE_NAME} », classements suffixés « {DATA_SUFFIX} » (reset du TEST = changer Config/GameEnv.TestStoreName et republier)`)
	elseif STORE_NAME ~= Balance.Profiles.StoreName then
		-- Vague 40 : jeu DEV, profils remis à zéro (Balance.Profiles) ; l'ancienne DataStore reste intacte.
		print(`[DataService] jeu DEV : profils lus dans « {STORE_NAME} » (remise à zéro du 2026-11-14) ; « {Balance.Profiles.StoreName} » n'est ni lue ni effacée`)
	end
	if state == "Access" then
		if RunService:IsStudio() then
			print(`[DataService] Studio avec accès aux services d'API : les profils sont réellement sauvegardés (DataStore « {STORE_NAME} » de cette expérience)`)
		else
			print(`[DataService] DataStore « {STORE_NAME} » actif`)
		end
	elseif state == "NoInternet" then
		warn("[DataService] pas d'accès Internet : mode mock de ProfileStore, aucune sauvegarde dans cette session")
	else
		warn("[DataService] Studio sans « Accès Studio aux services d'API » : mode mock de ProfileStore, aucune sauvegarde dans cette session. Pour tester la sauvegarde : Paramètres du jeu > Sécurité > Enable Studio Access to API Services.")
	end
end

return DataService
