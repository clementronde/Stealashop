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
-- d'argent et les 4 paliers d'Open Now. À 0 (pas créés, ne pas créer avant leur code) : VIP, Hydraulic Gloves, Revenge,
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
-- Chef code (07/12, séance « V1 candidate ») : les achats sont aussi coupés, de la même façon que sur le jeu TEST
-- (PurchasesDisabled vrai, Pick rend 0 pour toute offre : la boutique s'ouvre, rien ne s'achète), quand
-- Features.V1CandidatePurchases vaut false, en « Auto » et dans le jeu DEV seulement (PurchasesCut). Le fichier le
-- laisse à true : rien ne change ; le profil V1Candidate le met à false (Config/LaunchProfile). IsTest ne change pas
-- (les badges restent donnés dans le jeu DEV).
--
-- API : ProductIds.IsDev: boolean ; ProductIds.IsTest: boolean ; ProductIds.PurchasesDisabled: boolean ;
-- ProductIds.PurchasesCut: boolean (achats coupés par Features.V1CandidatePurchases) ;
-- ProductIds.Pick(key, prodId) -> number (l'Id à utiliser dans ce jeu) ; IsDevFor et IsTestFor(environment, gameId),
-- PurchasesCutFor(environment, gameId, features) (bancs).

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
	VIP = 0,
	AutoCollect = 2101906271,
	FastOpen = 2098265079,
	ExtraStands = 2100029033,
	-- L-547 : paliers ×8 à ×64 de l'entraînement (Features.TrainingTiers), créés par Cantin le 05/12 (L-596)
	TrainingTier8 = 2104586746,
	TrainingTier16 = 2110710142,
	TrainingTier32 = 2108864025,
	TrainingTier64 = 2108186338,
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
	Revenge = 0,
	InstantShutter = 0,
	Luck3 = 3736587667,
	-- a485 (L-351) : Shield30 retiré pour de bon (jamais créé) : plus de clé.
	ServerLuck2 = 0,
	ServerLuck4 = 0,
	ServerLuck8 = 0,
	-- Caisse exclusive
	Crate1 = 0,
	Crate3 = 0,
	Crate10 = 0,
	-- Boosts du HUD (Config/Boosts) ; a319 : SpeedBoost retiré (devenu le gamepass DoubleSpeed ; le produit SpeedBoost n'a
	-- jamais été créé)
	SleepGuards = 0,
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

-- Chef code (07/12) : achats coupés par Features.V1CandidatePurchases = false (séance V1 candidate), en « Auto » et
-- dans le jeu DEV seulement : jamais en PROD ni dans un autre jeu, quelle que soit la valeur lue (le jeu TEST est
-- déjà coupé par isTest).
local function purchasesCut(environment: Environment, gameId: number?, features: any): boolean
	return environment == "Auto"
		and GameEnv ~= nil
		and GameEnv.IsDevFor(gameId) == true
		and type(features) == "table"
		and features.V1CandidatePurchases == false
end

local GAME_ID = currentGameId()
local IS_DEV = isDev(ENVIRONMENT, GAME_ID)
local IS_TEST = isTest(ENVIRONMENT, GAME_ID)
local PURCHASES_CUT = purchasesCut(ENVIRONMENT, GAME_ID, Features)
local PURCHASES_OFF = IS_TEST or PURCHASES_CUT

local ProductIds = {
	Environment = ENVIRONMENT,
	IsDev = IS_DEV,
	IsTest = IS_TEST,
	-- a500 : achats Robux coupés sur ce serveur (jeu TEST ; 07/12 : ou séance V1 candidate du jeu DEV, PurchasesCut) :
	-- aucun Id, aucune fenêtre d'achat, aucun reçu accordé.
	PurchasesDisabled = PURCHASES_OFF,
	-- 07/12 : achats coupés par Features.V1CandidatePurchases = false (jeu DEV seulement), comme sur le jeu TEST.
	PurchasesCut = PURCHASES_CUT,
	Dev = Dev,
}

-- L'Id à utiliser dans ce jeu pour l'offre `key` dont l'Id PROD est `prodId`.
function ProductIds.Pick(key: string, prodId: number): number
	if PURCHASES_OFF then
		return 0 -- a500 : jeu TEST, rien n'est vendu ; 07/12 : de même pendant une séance V1 candidate (PurchasesCut)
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

-- 07/12 : les achats seraient-ils coupés par Features.V1CandidatePurchases pour ce réglage, ce GameId et ces interrupteurs ?
function ProductIds.PurchasesCutFor(environment: Environment, gameId: number?, features: any): boolean
	return purchasesCut(environment, gameId, features)
end

export type ProductIds = typeof(ProductIds)

return DeepFreeze(ProductIds)
