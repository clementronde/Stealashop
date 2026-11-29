--!strict
-- a500 (26/11, Cantin) : le seul endroit qui dit dans quel jeu Roblox tourne ce serveur (ou ce client) : DEV, TEST ou
-- PROD. Module feuille, sans aucun require (Economy, Balance, ProductIds et DataService le lisent sans boucle).
--
--   DEV   « Steal a Shop [DEV] »   GameId 10774974820 (liaison, L-001)
--   TEST  « Steal a shop [TEST] »  GameId 10778712931, copie du DEV pour les testeurs : traité comme le DEV
--         (Config/ProductIds.IsDev, Config/Economy.IsDev, variantes …Dev), mais achats
--         Robux et badges coupés (ProductIds.IsTest, ProductIds.PurchasesDisabled : les Ids du DEV n'y existent pas)
--   LAB   « 11292026_1 » (groupe du studio)  GameId 10779757060, place 97573431489081 (29/11, Cantin) : place d'essais
--         isolée (ses propres DataStores) pour les Plays automatiques ; traitée exactement comme le jeu TEST (IsTestFor
--         vrai : comme le DEV, achats Robux et badges coupés)
--   PROD  tout autre jeu : la PROD (GameId 10774998269), Studio hors ligne (GameId 0), les bancs
--
-- Le réglage « Auto / Dev / Prod » reste Config/ProductIds.Environment.
--
-- API :
--   GameEnv.DevGameId, GameEnv.TestGameId, GameEnv.ProdGameId: number
--   GameEnv.IsDevFor(gameId) -> boolean        le jeu DEV seulement
--   GameEnv.IsTestFor(gameId) -> boolean       le jeu TEST seulement
--   GameEnv.IsDevLikeFor(gameId) -> boolean    DEV ou TEST (tout ce qui se comporte comme le DEV)
--   GameEnv.GameId: number?                    game.GameId de ce serveur (nil s'il est illisible)
--   GameEnv.IsDev, GameEnv.IsTest, GameEnv.IsDevLike: boolean    les mêmes règles pour ce serveur
--   GameEnv.TestStoreName: string              DataStore des profils du jeu TEST (a501)
--   GameEnv.TestDataSuffix: string             suffixe des autres DataStores du jeu TEST (classements), tiré du même nom

local DEV_GAME_ID = 10774974820
local TEST_GAME_ID = 10778712931
local PROD_GAME_ID = 10774998269
local LAB_GAME_ID = 10779757060

-- a501 (26/11, Cantin) : reset du TEST = changer TestStoreName et republier la place TEST.
-- Le jeu TEST a ses propres DataStores : les profils dans TestStoreName, les classements (tous et de la semaine) avec
-- TestDataSuffix au bout de leur nom ; un seul nom à changer remet tout à zéro. DEV et PROD ne sont pas touchés.
local TEST_STORE_NAME = "PlayerData_TEST_20261126"
-- Suffixe court (« _T20261126 ») : un nom de DataStore Roblox fait 50 caractères au plus.
local TEST_DATA_SUFFIX = "_T" .. (string.match(TEST_STORE_NAME, "(%d+)$") or TEST_STORE_NAME)

local function known(gameId: number?): boolean
	return type(gameId) == "number" and gameId ~= 0
end

local function isDevFor(gameId: number?): boolean
	return known(gameId) and gameId == DEV_GAME_ID
end

local function isTestFor(gameId: number?): boolean
	return known(gameId) and (gameId == TEST_GAME_ID or gameId == LAB_GAME_ID)
end

local function isDevLikeFor(gameId: number?): boolean
	return isDevFor(gameId) or isTestFor(gameId)
end

local function currentGameId(): number?
	local ok, id = pcall(function(): any
		return (game :: any).GameId
	end)
	return if ok and type(id) == "number" then id else nil
end

local GAME_ID = currentGameId()

local GameEnv = {
	DevGameId = DEV_GAME_ID,
	TestGameId = TEST_GAME_ID,
	ProdGameId = PROD_GAME_ID,
	LabGameId = LAB_GAME_ID,
	IsLab = GAME_ID == LAB_GAME_ID,
	TestStoreName = TEST_STORE_NAME,
	TestDataSuffix = TEST_DATA_SUFFIX,
	IsDevFor = isDevFor,
	IsTestFor = isTestFor,
	IsDevLikeFor = isDevLikeFor,
	GameId = GAME_ID,
	IsDev = isDevFor(GAME_ID),
	IsTest = isTestFor(GAME_ID),
	IsDevLike = isDevLikeFor(GAME_ID),
}

export type GameEnv = typeof(GameEnv)

return table.freeze(GameEnv)
