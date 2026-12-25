--!strict
-- Ids des offres Robux en DEV et en PROD (a285, 21/11 ; liaison L-067). DEV et PROD sont deux jeux Roblox
-- distincts : un gamepass ou un produit développeur créé dans PROD ne s'achète pas depuis DEV. Les Ids écrits
-- dans Config/Monetization et Config/Boosts (champ Id) sont ceux de PROD ; ceux de DEV sont ici, par clé.
--
-- Choix du jeu d'Ids (Environment) :
--   "Auto"  le jeu DEV (game.GameId = Balance.Profiles.DevGameId, comme la DataStore des profils) prend
--           les Ids de Dev ; tout autre jeu (PROD, Studio hors ligne, bancs) garde ceux de PROD ;
--   "Dev"   toujours les Ids de Dev ;  "Prod"  toujours ceux de PROD.
-- 0 = offre pas encore créée dans ce jeu : rien n'est vendu.
-- a485 (25/11) : état au 25/11 : les Ids des offres prêtes sont posés dans les deux jeux depuis a444 (24/11, commit
-- f1555856) : ×2 Cash, ×2/×4 Training, ×2 Speed, Auto Collect, Quick Lock (FastOpen), +4 Displays, Starter Pack, les 6 packs
-- d'argent et les 4 paliers d'Open Now. À 0 (pas créés, ne pas créer avant leur code) : VIP, Hydraulic Gloves,
-- Instant Shutter, ×3 Luck, Server Luck ×2/×4/×8, caisse exclusive ×1/×3/×10, Sleeping Guards. Règle : un Id posé ne se
-- supprime ni ne se réutilise jamais ; une offre retirée garde son Id, vente coupée sur le Creator Hub (Open Now 3 et 4).
--
-- Clés de Dev : la clé de l'offre (PassKey, ProductKey, clé d'un boost de Config/Boosts), OpenNow1 et OpenNow2
-- pour les paliers d'Ouvrir maintenant en vente (OpenNow3 et OpenNow4 : paliers coupés, Monetization RetiredTiers),
-- Crate1, Crate3 et Crate10 pour les lots de la caisse exclusive. Une clé absente vaut 0.
--
-- a500 (26/11, Cantin) : le jeu DEV et le jeu TEST sont reconnus par Config/GameEnv (le seul endroit qui le dit). En
-- « Auto », le jeu TEST (copie du DEV pour les testeurs) se comporte comme le DEV (IsDev vrai : variantes …Dev,
-- catalogue v3…), mais achats coupés : les Ids du DEV n'y existent pas, Pick y renvoie 0 pour toute offre (rien n'est
-- vendu, IsTest et PurchasesDisabled vrais). « Dev » et « Prod » forcent comme avant (jamais TEST).
--
-- Chef code (07/12) ; Cantin (11/12 : « dans le dev publié, on s'en fout, tu peux couper ») : les achats sont aussi
-- coupés, de la même façon que sur le jeu TEST (PurchasesDisabled vrai, Pick rend 0 pour toute offre : la boutique
-- s'ouvre, rien ne s'achète), quand Features.DevPublishedPurchases vaut false, en « Auto » et dans le jeu DEV PUBLIÉ
-- seulement (PurchasesCut). IsTest ne change pas (les badges restent donnés dans le jeu DEV). Jusqu'au 14/12 cet
-- interrupteur s'appelait V1CandidatePurchases (profil « V1 candidate », supprimé) : la clé de ConfigService est
-- désormais Feature_DevPublishedPurchases.
-- Cantin (07/12 : « on peut tester les achats sans vraiment acheter ») : dans Studio (RunService:IsStudio()), un achat
-- Robux est un achat de test (aucun Robux pris, ProcessReceipt appelé) : la coupure n'y joue JAMAIS, Studio garde les
-- achats du DEV (prix, fenêtres d'achat, reçus), pour tester les prix et les achats.
-- Chef code (07/12, repli côté sûr) : dans le jeu DEV publié, un CLIENT qui n'a pas encore reçu l'état du serveur
-- (Shared/LiveFeatures.ServerPending : il ne sait pas si le serveur coupe les achats) n'ouvre aucun achat :
-- PurchasesBlocked() le dit, lu au clic et à chaque mise à jour des cartes (Config/Monetization.PurchasesBlocked,
-- RobuxShopController, HudMenuController, ExclusiveShowcaseController). L'état reçu ensuite : achats ouverts ou coupés
-- selon Features.DevPublishedPurchases (relu à l'appel).
--
-- API : ProductIds.IsDev: boolean ; ProductIds.IsTest: boolean ; ProductIds.PurchasesDisabled: boolean ;
-- ProductIds.PurchasesCut: boolean (achats coupés par Features.DevPublishedPurchases) ; ProductIds.InStudio: boolean ;
-- ProductIds.Pick(key, prodId) -> number (l'Id à utiliser dans ce jeu) ;
-- ProductIds.PurchasesBlocked() -> (boolean, string?) : achats fermés MAINTENANT, et pourquoi ("Test", "Cut",
-- "Pending" : état du serveur pas reçu, "LateCut" : coupure reçue du serveur après le chargement) ; côté serveur, toujours
-- PurchasesDisabled ; IsDevFor et IsTestFor(environment, gameId), PurchasesCutFor(environment, gameId, features, studio?),
-- PurchasesBlockedFor(environment, gameId, features, studio?, pending?) (bancs).

local DeepFreeze = require(script.Parent.DeepFreeze)
local Balance = require(script.Parent.Balance)

-- a500 : Config/GameEnv chargé s'il est là ; sans lui (bancs à liste de modules fixe), le jeu DEV seul, par
-- Balance.Profiles.DevGameId, comme avant a500.
local GameEnv: any = (function(): any
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild("GameEnv")
	end)
	if found and module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" then
			return result
		end
	end
	return nil
end)()

-- Chef code (07/12) : Config/Features chargé s'il est là (bancs à liste de modules fixe : sans lui, aucune coupure).
-- Pas de boucle : Config/Features ne lit ce module qu'à la demande (Shared/LiveFeatures.On), jamais à son chargement.
local Features: any = (function(): any
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild("Features")
	end)
	if found and module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" then
			return result
		end
	end
	return nil
end)()

export type Environment = "Auto" | "Dev" | "Prod"

local ENVIRONMENT: Environment = "Auto" -- V0 proposé le 2026-11-21 (a285)

local Dev: { [string]: number } = {
	-- Gamepasses
	DoubleCash = 2099561059,
	DoubleTraining = 2098985017,
	DoubleSpeed = 2099495015, -- a319 (L-303) : x2 SPEED, gamepass permanent (a485 : 49 R$, Config/Monetization)
	VIP = 2121573950, -- L-804 : créé le 12/12 (249 R$)
	AutoCollect = 2101906271,
	FastOpen = 2098265079,
	ExtraStands = 2100029033,
	-- L-547 : paliers ×8 à ×64 de l'entraînement (Features.TrainingTiers), créés par Cantin le 05/12 (L-596)
	TrainingTier8 = 2104586746,
	TrainingTier16 = 2110710142,
	TrainingTier32 = 2108864025,
	TrainingTier64 = 2108186338,
	-- L-807 : paliers ×4 à ×16 de l'argent (Features.CashTiers), créés dans le DEV le 12/12 (PROD : à créer)
	CashTier4 = 2120464113,
	CashTier8 = 2120398049,
	CashTier16 = 2121195842,
	-- L-950 (Features.RobuxCatalogL950) : paliers ×32 et ×64 de l'argent (399 et 799 R$) et gamepass ×2 Luck permanent
	-- (199 R$) ; pas encore créés (au nom du groupe) : 0 = « Soon », rien vendu. PROD dans Config/Monetization.
	CashTier32 = 2130284387,
	CashTier64 = 2132330276,
	DoubleLuck = 2130140397,
	-- L-1035 (Features.LuckLadder) : paliers ×4 à ×64 de la Luck permanente, 49, 99, 199, 399, 799 R$ ; créés dans le DEV le 24/12 (oui
	-- de Cantin). PROD : pas créés, Ids à 0 dans Config/Monetization.
	LuckTier4 = 2129664133,
	LuckTier8 = 2132982867,
	LuckTier16 = 2133316304,
	LuckTier32 = 2133000655,
	LuckTier64 = 2133250349,
	HydraulicGloves = 0,
	-- Produits développeur
	StarterPack = 3735786424,
	Cash10 = 3735787184,
	Cash30 = 3735787374,
	Cash60 = 3735787436,
	Cash180 = 3735787830,
	Cash300 = 3735787886,
	Cash720 = 3735788027,
	OpenNow1 = 3735788091,
	OpenNow2 = 3735788288,
	OpenNow3 = 3735788351, -- a485 : palier coupé, ne jamais réutiliser ni supprimer (reçus en attente encore livrés)
	OpenNow4 = 3735788532, -- a485 : palier coupé, ne jamais réutiliser ni supprimer (reçus en attente encore livrés)
	Revenge = 0, -- entrée jamais créée (Config/Monetization, L-1002) : la copie se vend par les trois lignes suivantes
	-- L-1002 (Features.Revenge ; Config/Monetization.Revenge) : copie d'un objet volé par un joueur, 19, 49 et 99 R$. DEV : créés
	-- par Open Cloud le 23/12 (oui de Cantin). PROD : pas encore créés, Ids à 0 dans Config/Monetization = aucune offre.
	Revenge1 = 3750636395,
	Revenge2 = 3750636455,
	Revenge3 = 3750636463,
	InstantShutter = 0,
	Luck3 = 3736587667,
	-- a485 (L-351) : Shield30 retiré pour de bon (jamais créé) : plus de clé.
	ServerLuck2 = 3743231996, -- 11/12 : créé par Open Cloud (DEV)
	ServerLuck4 = 3743232055, -- 11/12 : créé par Open Cloud (DEV)
	ServerLuck8 = 3743232069, -- 11/12 : créé par Open Cloud (DEV)
	-- 14/12 (L-886, Features.VipAndX2Boosts) : ×2 Cash et ×2 Speed 30 min, 19 R$ chacun ; pas encore créés (« Soon »)
	CashX2 = 3746305065, -- 15/12 : créé par Open Cloud (DEV), 19 R$
	SpeedX2 = 3746305075, -- 15/12 : créé par Open Cloud (DEV), 19 R$
	-- 14/12 (L-901, Features.LockOffersL901) : Lock 10 min, 30 R$ ; pas encore créé (« Soon »)
	Lock10 = 3746305082, -- 15/12 : créé par Open Cloud (DEV), 30 R$
	-- L-981 (Features.BaseShieldShop ; Config/BaseShield.Offers) : bouclier de base 1 h, 24 h, 72 h, 19 / 59 / 119 R$ ; créés
	-- par Open Cloud le 26/12 (oui de Cantin). PROD : dans Config/Monetization.
	BaseShield1h = 3752439403,
	BaseShield24h = 3752439406,
	BaseShield72h = 3752439414,
	-- L-817, L-905 (Features.ContextOffers ; Config/ContextOffers) : Lock 30 min, porte d'un coup, vitrine d'un coup, Quick Grab ;
	-- pas encore créés (au nom du groupe) : 0 = jamais proposés. PROD dans Config/Monetization.
	ShopLock30 = 0,
	DoorSmash = 0,
	WindowSmash = 0,
	QuickGrab = 0,
	-- L-950 (Features.RobuxCatalogL950) : Server Cash et Server Speed ×2 / ×4 / ×8, 30 min pour tout le serveur, 19 / 49 / 99 R$ ;
	-- pas encore créés (au nom du groupe) : 0 = « Soon », rien vendu. PROD dans Config/Monetization.
	ServerCash2 = 3747321341,
	ServerCash4 = 3747321355,
	ServerCash8 = 3747321367,
	ServerSpeed2 = 3747321386,
	ServerSpeed4 = 3747321397,
	ServerSpeed8 = 3747321407,
	-- L-807 : packs de Speed (Features.SpeedPacks), créés dans le DEV le 12/12 (PROD : à créer)
	Speed10 = 3744146567,
	Speed30 = 3744146642,
	Speed60 = 3744146652,
	Speed180 = 3744146658,
	Speed480 = 3744146665,
	-- 12/12 soir (Cantin) : bulles payantes du tapis (Features.BubblesPaid), 3, 5, 9, 19 R$
	Bubble7 = 3746305060, -- 14/12 (Features.BubbleSevenPaid) : 2 R$, créé par Open Cloud (DEV) le 15/12
	Bubble10 = 3744209572,
	Bubble20 = 3744209585,
	Bubble50 = 3744209597,
	Bubble100 = 3744209610,
	-- Caisse exclusive
	Crate1 = 3744400457, -- 13/12 : créé au nom du groupe (DEV, en vente), 99 R$ ; PROD dans Config/Monetization
	Crate3 = 3744400478, -- 13/12 (DEV), 249 R$
	Crate10 = 3744400495, -- 13/12 (DEV), 799 R$
	-- Boosts du HUD (Config/Boosts) ; a319 : SpeedBoost retiré (devenu le gamepass DoubleSpeed ; le produit SpeedBoost n'a
	-- jamais été créé)
	SleepGuards = 3744353533, -- 13/12 : créé au nom du groupe (DEV, en vente), 79 R$ ; PROD dans Config/Boosts
	Invisible = 0, -- L-832 : pas encore créé (au nom du groupe, 79 R$) ; 0 = Ready faux, rien vendu ; PROD dans Config/Boosts
	-- L-440 (Features.CosmeticRobuxBuy ; Config/Monetization.ItemRobux) : un produit développeur par arme et par trail,
	-- clé Weapon<Id de Config/Tools> ou Trail<Id de Config/Cosmetics> (L-687 : pas les 7 premiers rangs de chaque
	-- famille, jamais vendus en Robux). Pas encore créés (au nom du groupe) : « Soon ».
	WeaponCrowbar = 3743216807, -- 11/12 : créé par Open Cloud (DEV)
	WeaponShovel = 3743216944, -- 11/12 : créé par Open Cloud (DEV)
	WeaponCactusClub = 3743216976, -- 11/12 : créé par Open Cloud (DEV)
	WeaponPickaxe = 3743217004, -- 11/12 : créé par Open Cloud (DEV)
	WeaponShipOar = 3743217181, -- 11/12 : créé par Open Cloud (DEV)
	WeaponHammer = 3743217211, -- 11/12 : créé par Open Cloud (DEV)
	WeaponAnchor = 3743217232, -- 11/12 : créé par Open Cloud (DEV)
	WeaponIcePick = 3743217262, -- 11/12 : créé par Open Cloud (DEV)
	WeaponSledgehammer = 3743217447, -- 11/12 : créé par Open Cloud (DEV)
	WeaponFireAxe = 3743217471, -- 11/12 : créé par Open Cloud (DEV)
	WeaponObsidianAxe = 3743217499, -- 11/12 : créé par Open Cloud (DEV)
	WeaponAngleGrinder = 3743217523, -- 11/12 : créé par Open Cloud (DEV)
	WeaponChainsaw = 3743217690, -- 11/12 : créé par Open Cloud (DEV)
	WeaponMagmaHammer = 3743217714, -- 11/12 : créé par Open Cloud (DEV)
	TrailWind = 3743217736, -- 11/12 : créé par Open Cloud (DEV)
	TrailSnow = 3743217760, -- 11/12 : créé par Open Cloud (DEV)
	TrailFootprints = 3743217942, -- 11/12 : créé par Open Cloud (DEV)
	TrailCandyCane = 3743217967, -- 11/12 : créé par Open Cloud (DEV)
	TrailAurora = 3743217990, -- 11/12 : créé par Open Cloud (DEV)
	TrailTurbo = 3743218011, -- 11/12 : créé par Open Cloud (DEV)
	TrailLightningTrail = 3743218163, -- 11/12 : créé par Open Cloud (DEV)
	TrailRainbow = 3743218182, -- 11/12 : créé par Open Cloud (DEV)
	TrailComet = 3743218198, -- 11/12 : créé par Open Cloud (DEV)
	TrailLava = 3743218218, -- 11/12 : créé par Open Cloud (DEV)
	TrailHyperspace = 3743218394, -- 11/12 : créé par Open Cloud (DEV)
	TrailGalaxyTrail = 3743218419, -- 11/12 : créé par Open Cloud (DEV)
	TrailPhoenix = 3743218448, -- 11/12 : créé par Open Cloud (DEV)
	TrailBlackHole = 3743218481, -- 11/12 : créé par Open Cloud (DEV)
	-- L-911 (Features.TreadmillAd) : récompense de la pub du tapis (×2 gains du tapis 30 s, reçu AdReward) ; pas encore créé :
	-- 0 = carte jamais montrée, rien demandé à AdService. PROD dans Config/Monetization.TreadmillAd.
	AdSpeedX2 = 3746331830, -- 15/12 : créé par Open Cloud (DEV), 19 R$, en vente (doc AdService : produit vendu normalement)
	-- L-467 partie 1 (Features.TreadmillLevelRobux) : « +1 LEVEL » du tapis, 5 paliers (Config/Monetization.LevelSkip). Créés le
	-- 15/12 au nom du groupe (DEV, prix du code, tarification gérée coupée) ; PROD dans Config/Monetization (pas encore créés).
	LevelSkip1 = 3746464663, -- 19 R$
	LevelSkip2 = 3746464669, -- 39 R$
	LevelSkip3 = 3746464674, -- 79 R$
	LevelSkip4 = 3746464678, -- 149 R$
	LevelSkip5 = 3746464680, -- 299 R$
	-- Cantin 17/12 (Features.OfflineX2) : ×2 des gains hors ligne (DoubleButton d'UI_Offline, Config/Monetization.OfflineDouble).
	-- Créé le 17/12 au nom du groupe (DEV, tarification gérée coupée), renommé « Offline Cash x2 » à 49 R$ ; PROD dans
	-- Config/Monetization (pas encore créé).
	OfflineX2 = 3746924766, -- 49 R$
	-- Cantin 18/12 (Features.RobuxGift ; Config/Monetization.Gifts) : produits « cadeau », un par offre offrable, clé
	-- « Gift<clé de l'offre> », au prix de l'offre, nom « Gift: <nom de l'offre> ». Pas encore créés (au nom du groupe) :
	-- 0 = bouton cadeau caché, rien vendu. PROD dans Config/Monetization (GIFT_PROD_IDS).
	GiftDoubleCash = 0,
	GiftDoubleTraining = 0,
	GiftDoubleSpeed = 0,
	GiftVIP = 3747523520,
	GiftAutoCollect = 3747523524,
	GiftFastOpen = 3747523528,
	GiftExtraStands = 3747523531,
	GiftTrainingTier8 = 0,
	GiftTrainingTier16 = 0,
	GiftTrainingTier32 = 0,
	GiftTrainingTier64 = 0,
	GiftCashTier4 = 0,
	GiftCashTier8 = 0,
	GiftCashTier16 = 0,
	GiftCashTier32 = 0,
	GiftCashTier64 = 0,
	GiftCash10 = 3747523534,
	GiftCash30 = 3747523538,
	GiftCash60 = 3747523541,
	GiftCash180 = 3747523544,
	GiftCash300 = 3747523548,
	GiftCash720 = 3747523622,
	GiftSpeed10 = 3747523624,
	GiftSpeed30 = 3747523627,
	GiftSpeed60 = 3747523631,
	GiftSpeed180 = 3747523636,
	GiftSpeed480 = 3747523640,
	GiftCashX2 = 3747523643,
	GiftSpeedX2 = 3747523647,
	GiftLock10 = 3747523652,
}

local function currentGameId(): number?
	local ok, id = pcall(function(): any
		return (game :: any).GameId
	end)
	return if ok and type(id) == "number" then id else nil
end

local function isDev(environment: Environment, gameId: number?): boolean
	if environment == "Dev" then
		return true
	elseif environment == "Prod" then
		return false
	end
	if GameEnv ~= nil then
		return GameEnv.IsDevLikeFor(gameId) == true -- a500 : DEV ou TEST
	end
	local devGameId = Balance.Profiles.DevGameId
	return gameId ~= nil and gameId ~= 0 and gameId == devGameId
end

-- a500 : le jeu TEST, en « Auto » seulement : traité comme le DEV, achats coupés.
local function isTest(environment: Environment, gameId: number?): boolean
	return environment == "Auto" and GameEnv ~= nil and GameEnv.IsTestFor(gameId) == true
end

-- Cantin (07/12) : ce serveur ou ce client tourne-t-il dans Studio ? (achats de test : aucun Robux pris)
local function inStudio(): boolean
	local ok, studio = pcall(function(): any
		return (game :: any):GetService("RunService"):IsStudio()
	end)
	return ok and studio == true
end

-- Le jeu DEV publié (hors Studio), en « Auto » : le seul endroit où Features.DevPublishedPurchases coupe les achats.
local function devPublished(environment: Environment, gameId: number?, studio: boolean?): boolean
	return environment == "Auto" and GameEnv ~= nil and GameEnv.IsDevFor(gameId) == true and studio ~= true
end

-- Chef code (07/12) : achats coupés par Features.DevPublishedPurchases = false, en « Auto » et
-- dans le jeu DEV publié seulement : jamais en PROD ni dans un autre jeu, quelle que soit la valeur lue (le jeu TEST est
-- déjà coupé par isTest), jamais dans Studio (achats de test, Cantin 07/12).
local function purchasesCut(environment: Environment, gameId: number?, features: any, studio: boolean?): boolean
	return devPublished(environment, gameId, studio) and type(features) == "table" and features.DevPublishedPurchases == false
end

-- Chef code (07/12) : achats fermés pour ce réglage, ce jeu et ces interrupteurs, `pending` disant que l'état du serveur
-- n'est pas encore reçu (client). Rend aussi la raison.
local function purchasesBlocked(environment: Environment, gameId: number?, features: any, studio: boolean?, pending: boolean?): (boolean, string?)
	if isTest(environment, gameId) then
		return true, "Test"
	elseif not devPublished(environment, gameId, studio) then
		return false, nil
	elseif pending == true then
		return true, "Pending"
	elseif type(features) == "table" and features.DevPublishedPurchases == false then
		return true, "Cut"
	end
	return false, nil
end

local GAME_ID = currentGameId()
local IN_STUDIO = inStudio()
local IS_DEV = isDev(ENVIRONMENT, GAME_ID)
local IS_TEST = isTest(ENVIRONMENT, GAME_ID)
local DEV_PUBLISHED = devPublished(ENVIRONMENT, GAME_ID, IN_STUDIO)
local PURCHASES_CUT = purchasesCut(ENVIRONMENT, GAME_ID, Features, IN_STUDIO)
local PURCHASES_OFF = IS_TEST or PURCHASES_CUT

-- Chef code (07/12) : Shared/LiveFeatures, cherché au premier appel seulement (jamais au chargement : c'est lui qui lit
-- ce module à la demande) ; absent (bancs à liste de modules fixe) : jamais d'attente.
local liveLooked = false
local liveModule: any = nil
local function serverPending(): boolean
	if not liveLooked then
		liveLooked = true
		local found, module = pcall(function(): any
			return script.Parent.Parent:FindFirstChild("LiveFeatures")
		end)
		if found and module ~= nil then
			local ok, result = pcall(require, module :: any)
			if ok and type(result) == "table" then
				liveModule = result
			end
		end
	end
	if liveModule == nil then
		return false
	end
	local pending: (() -> boolean)? = liveModule.ServerPending
	if pending == nil then
		return false
	end
	return pending() == true
end

local ProductIds = {
	Environment = ENVIRONMENT,
	IsDev = IS_DEV,
	IsTest = IS_TEST,
	-- Cantin (07/12) : dans Studio, un achat Robux est un achat de test : la coupure du DEV publié n'y joue pas.
	InStudio = IN_STUDIO,
	-- a500 : achats Robux coupés sur ce serveur (jeu TEST ; 07/12 : ou jeu DEV publié avec la coupure,
	-- PurchasesCut) : aucun Id, aucune fenêtre d'achat, aucun reçu accordé.
	PurchasesDisabled = PURCHASES_OFF,
	-- 07/12 : achats coupés par Features.DevPublishedPurchases = false (jeu DEV publié seulement), comme sur le jeu TEST.
	PurchasesCut = PURCHASES_CUT,
	Dev = Dev,
}

-- Chef code (07/12) : les achats Robux sont-ils fermés MAINTENANT ? Comme PurchasesDisabled, plus, dans le jeu DEV
-- publié, le client qui n'a pas encore reçu l'état du serveur ("Pending") ou qui a reçu en retard une coupure des
-- achats ("LateCut" : Features.DevPublishedPurchases relu ici, ce module ayant été chargé avec le fichier). Côté serveur,
-- hors du jeu DEV publié et dans Studio : exactement PurchasesDisabled.
function ProductIds.PurchasesBlocked(): (boolean, string?)
	if PURCHASES_OFF then
		return true, if IS_TEST then "Test" else "Cut"
	elseif not DEV_PUBLISHED then
		return false, nil -- PROD, Studio, tout autre jeu : rien de plus, rien n'est lu
	end
	local blocked, why = purchasesBlocked(ENVIRONMENT, GAME_ID, Features, IN_STUDIO, serverPending())
	return blocked, if why == "Cut" then "LateCut" else why
end

-- L'Id à utiliser dans ce jeu pour l'offre `key` dont l'Id PROD est `prodId`.
function ProductIds.Pick(key: string, prodId: number): number
	if PURCHASES_OFF then
		-- a500 : jeu TEST, rien n'est vendu ; 07/12 : de même dans le jeu DEV publié avec la coupure (PurchasesCut)
		return 0
	end
	if not IS_DEV then
		return prodId
	end
	local id = Dev[key]
	return if type(id) == "number" then id else 0
end

-- Bancs : le même choix pour un réglage et un GameId donnés.
function ProductIds.IsDevFor(environment: Environment, gameId: number?): boolean
	return isDev(environment, gameId)
end

function ProductIds.IsTestFor(environment: Environment, gameId: number?): boolean
	return isTest(environment, gameId)
end

-- 07/12 : les achats seraient-ils coupés par Features.DevPublishedPurchases pour ce réglage, ce GameId et ces interrupteurs ?
-- `studio` vrai : dans Studio (jamais coupés : achats de test).
function ProductIds.PurchasesCutFor(environment: Environment, gameId: number?, features: any, studio: boolean?): boolean
	return purchasesCut(environment, gameId, features, studio)
end

-- 07/12 : les achats seraient-ils fermés (et pourquoi) pour ce réglage, ce GameId, ces interrupteurs, dans Studio ou non,
-- `pending` disant que le client n'a pas encore reçu l'état du serveur ?
function ProductIds.PurchasesBlockedFor(environment: Environment, gameId: number?, features: any, studio: boolean?, pending: boolean?): (boolean, string?)
	return purchasesBlocked(environment, gameId, features, studio, pending)
end

export type ProductIds = typeof(ProductIds)

return DeepFreeze(ProductIds)
