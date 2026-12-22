--!strict
-- « Qui a un gros objet » (Cantin 21/12 ; Features.TopItems / TopItemsDev) : réglages et codage. Lu par TopItemsService
-- (serveur) et TopItemsController (client). Aucun remote : le serveur pose deux attributs du Workspace, le client les lit.
--
--   Liste du serveur : le meilleur objet exposé (le plus gros $/s) de chaque joueur présent qu'on peut voler.
--   Liste du monde : les Rows meilleurs objets, un par joueur, tous serveurs confondus (OrderedDataStore).
--
-- Une seule requête suffit pour lire la liste du monde : l'entier rangé dit à la fois le revenu et l'objet.
--   entier = rang du revenu × 2^31 + empreinte de « ItemId|Taille|Effet »
--   rang du revenu = log10(1 + $/s) × 1e5 (0,0012 % près ; au plus 36e5 pour 1e36) ; 36e5 × 2^31 = 7,7e15 < 2^53.
-- L'empreinte évite une table de numéros à tenir à la main : un objet ajouté au catalogue marche tout de suite. Un objet
-- retiré ou renommé n'est plus reconnu : sa ligne saute jusqu'à la prochaine écriture du joueur.
--
-- API (sans yield) :
--   TopItems.Encode(itemId, size?, effect?, income) -> number      0 : objet inconnu ou revenu invalide
--   TopItems.Decode(code) -> { ItemId, Size, Effect, Income }?     nil : illisible ou objet inconnu
--   TopItems.StoreName(dev) -> string                              sans le suffixe du jeu TEST (DataService.GetDataSuffix)
--   TopItems.Key(userId) -> string, TopItems.UserIdOf(key) -> number?
--   TopItems.Pack(rows) -> { { any } }, TopItems.Unpack(list) -> { Row }     lignes <-> tableaux courts (attributs JSON)
--   TopItems.Collisions() -> number                                empreintes en double dans le catalogue (banc : 0)

local DeepFreeze = require(script.Parent.DeepFreeze)
local Items = require(script.Parent.Items)
local Leaderboard = require(script.Parent.Leaderboard)
local Mutations = require(script.Parent.Mutations)

export type Row = {
	UserId: number,
	Name: string,
	ItemId: string,
	Size: string?, -- Mutations.SizeById
	Effect: string?, -- Mutations.EffectById
	Income: number, -- $/s de l'objet, comme sur son étiquette
	Weight: number?, -- kg ; liste du serveur seulement
	Floor: number?, -- 1 ou 2 ; liste du serveur seulement
}

export type Decoded = { ItemId: string, Size: string?, Effect: string?, Income: number }

local HASH_SPAN = 2 ^ 31
local RANK_SCALE = 1e5
local MAX_INCOME = 1e36
local KEY_PREFIX = "User_"

local TopItems = {
	-- Attributs du Workspace (JSON de Pack), absents tant que rien n'est publié.
	ServerAttribute = "TopItemsServer",
	WorldAttribute = "TopItemsWorld",

	Rows = 20, -- V0 : lignes de la liste du monde
	SpareRows = 10, -- V0 : lignes lues en plus, pour les comptes cachés et les objets retirés du catalogue
	SampleInterval = 5, -- V0 : secondes entre deux relevés des boutiques du serveur
	WriteInterval = 300, -- V0 : secondes entre deux écritures (un joueur dont l'objet n'a pas changé n'écrit rien)
	ReadInterval = 300, -- V0 : secondes entre deux lectures de la liste du monde
	FirstReadDelay = 20, -- V0 : première lecture après le démarrage du serveur
	-- V0 : une boutique vide n'est crue qu'après ce temps de présence (elle s'installe après le profil) ; sans lui, une
	-- arrivée effacerait la ligne du joueur dans la liste du monde.
	SettleSeconds = 60,
	MinBudget = 5, -- V0 : sous ce budget de requêtes, l'écriture attend le tour suivant (comme Config/Leaderboard)
	Store = "TopItemsV1", -- « V1 » : version du codage ci-dessus

	Messages = {
		YourShop = "Your shop",
		Shop = "%s's shop",
		UpperFloor = "%s's shop, floor 2",
		EmptyServer = "Nothing to steal right now",
		EmptyWorld = "No items yet",
	},
}

local function identity(itemId: string, size: string?, effect: string?): string
	return `{itemId}|{size or ""}|{effect or ""}`
end

local function hash(text: string): number
	local value = 5381
	for index = 1, #text do
		value = (value * 65599 + string.byte(text, index)) % HASH_SPAN -- < 2^48 : exact ; 65599 : aucun doublon au catalogue
	end
	return value
end

-- [empreinte] = objet et mutation ; construite à la première lecture (tout le catalogue × les mutations).
local known: { [number]: { ItemId: string, Size: string?, Effect: string? } }? = nil
local collisions = 0

local function catalogue(): { [number]: { ItemId: string, Size: string?, Effect: string? } }
	local built = known
	if built then
		return built
	end
	local ids: { string } = {}
	for id in Items.ById do
		table.insert(ids, id)
	end
	table.sort(ids) -- en cas d'empreinte en double, le même gagnant sur tous les serveurs
	local sizes: { string } = { "" }
	for id in Mutations.SizeById do
		table.insert(sizes, id)
	end
	table.sort(sizes)
	local effects: { string } = { "" }
	for id in Mutations.EffectById do
		table.insert(effects, id)
	end
	table.sort(effects)
	local map: { [number]: { ItemId: string, Size: string?, Effect: string? } } = {}
	for _, id in ids do
		for _, size in sizes do
			for _, effect in effects do
				local key = hash(identity(id, size, effect))
				if map[key] ~= nil then
					collisions += 1
				else
					map[key] = {
						ItemId = id,
						Size = if size ~= "" then size else nil,
						Effect = if effect ~= "" then effect else nil,
					}
				end
			end
		end
	end
	known = map
	return map
end

function TopItems.Collisions(): number
	catalogue()
	return collisions
end

function TopItems.Encode(itemId: string, size: string?, effect: string?, income: number): number
	if Items.ById[itemId] == nil or type(income) ~= "number" or income ~= income or income <= 0 then
		return 0
	end
	local rank = math.round(math.log10(1 + math.min(income, MAX_INCOME)) * RANK_SCALE)
	if rank <= 0 then
		return 0
	end
	return rank * HASH_SPAN + hash(identity(itemId, size, effect))
end

function TopItems.Decode(code: any): Decoded?
	if type(code) ~= "number" or code ~= code or code < HASH_SPAN or code >= 2 ^ 53 then
		return nil
	end
	local rank = math.floor(code / HASH_SPAN)
	local found = catalogue()[code - rank * HASH_SPAN]
	if found == nil then
		return nil
	end
	-- Arrondi à 4 chiffres (l'écart du rang est plus petit) : 1 200 $/s se relit 1 200, pas 1 199,99 (« $1.19K »).
	local income = 10 ^ (rank / RANK_SCALE) - 1
	local unit = 10 ^ (math.floor(math.log10(math.max(income, 1e-3))) - 3)
	return {
		ItemId = found.ItemId,
		Size = found.Size,
		Effect = found.Effect,
		Income = math.round(income / unit) * unit,
	}
end

-- Une table de l'économie ne se compare pas à l'autre : même suffixe que les classements (Config/Leaderboard).
function TopItems.StoreName(dev: boolean): string
	return `{TopItems.Store}{Leaderboard.EconomySuffix}{if dev then Leaderboard.DevSuffix else ""}`
end

-- Clé « User_<UserId> » : la forme que Roblox sait effacer seul (droit à l'effacement, modèle « User_{UserId} »).
function TopItems.Key(userId: number): string
	return `{KEY_PREFIX}{string.format("%d", userId)}`
end

function TopItems.UserIdOf(key: any): number?
	local digits = if type(key) == "string" then string.match(key, `^{KEY_PREFIX}(%d+)$`) else nil
	return if digits then tonumber(digits) else nil
end

-- Des tableaux, pas des dictionnaires : le JSON d'une même liste est toujours le même texte (attribut réécrit seulement
-- quand la liste change).
function TopItems.Pack(rows: { Row }): { { any } }
	local list: { { any } } = {}
	for _, row in rows do
		table.insert(list, {
			row.UserId,
			row.Name,
			row.ItemId,
			row.Size or "",
			row.Effect or "",
			row.Income,
			row.Weight or 0,
			row.Floor or 0,
		} :: { any })
	end
	return list
end

function TopItems.Unpack(list: any): { Row }
	local rows: { Row } = {}
	if type(list) ~= "table" then
		return rows
	end
	for _, entry in list do
		if type(entry) == "table" and type(entry[1]) == "number" and Items.ById[entry[3]] ~= nil and type(entry[6]) == "number" then
			table.insert(rows, {
				UserId = entry[1],
				Name = tostring(entry[2]),
				ItemId = entry[3],
				Size = if entry[4] ~= "" then entry[4] else nil,
				Effect = if entry[5] ~= "" then entry[5] else nil,
				Income = entry[6],
				Weight = if type(entry[7]) == "number" and entry[7] > 0 then entry[7] else nil,
				Floor = if type(entry[8]) == "number" and entry[8] > 0 then entry[8] else nil,
			})
		end
	end
	return rows
end

export type TopItems = typeof(TopItems)

return DeepFreeze(TopItems)
