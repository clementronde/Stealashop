--!strict
-- 09/12 (décision de Cantin : « fais pour que ça ne soit pas le cas ») : la chance du serveur achetée en Robux (Server
-- Luck, MonetizationService) n'est plus perdue quand le serveur s'arrête. Features.ServerLuckKeep (partout) ou
-- ServerLuckKeepDev (jeu DEV, TEST, LAB : Config/ProductIds.IsDev), lus à chaque appel (LiveFeatures.Hot). Coupé :
-- rien n'est lu ni écrit, la file est perdue à l'arrêt, comme avant. Réglages : Config/Monetization.ServerLuck.Keep.
--
-- Pourquoi une DataStore à part plutôt que le profil de l'acheteur :
--   - un seul chemin, que l'acheteur soit encore là ou parti (le cas courant : le dernier joueur part, le serveur vide
--     s'arrête), et quel que soit l'ordre de PlayerRemoving et de BindToClose à l'arrêt ;
--   - le mécanisme hors ligne de ProfileStore (MessageAsync) refuse tout dès ProfileStore.IsClosing, posé par son propre
--     BindToClose : il ne peut pas servir à l'arrêt ;
--   - UpdateAsync est atomique : la reprise lit ET efface les crédits dans la même écriture (jamais rendus deux fois).
--
-- Ce module ne touche à aucun service : la DataStore lui est passée (MonetizationService l'ouvre). Fonctions :
--   ServerLuckKeep.On() -> boolean
--   ServerLuckKeep.Credits(queue) -> { [userId]: { Credit } }
--       Temps pas encore joué des tranches de la file ({ multiplier, remaining, userId? }), par acheteur et par
--       facteur ; une tranche sans userId est ignorée ; un total sous Keep.MinSeconds aussi. Sans yield.
--   ServerLuckKeep.Clean(value) -> { Credit }
--       Entrées valides d'une valeur relue (facteur fini > 1, secondes finies > 0, bornées à Keep.MaxSeconds),
--       regroupées par facteur (secondes additionnées), plus fort facteur d'abord. Ne lève jamais.
--   ServerLuckKeep.Give(store, userId, credits) -> (boolean, string?)
--       Ajoute ces crédits à ceux déjà gardés pour ce joueur (UpdateAsync). Yield ; Keep.Attempts essais.
--   ServerLuckKeep.Take(store, userId) -> (boolean, { Credit }, string?)
--       Lit et efface en une écriture les crédits gardés pour ce joueur (UpdateAsync ; rien à prendre : aucune
--       écriture). Yield ; Keep.Attempts essais. false : rien de pris (les crédits restent pour la prochaine fois).
--   ServerLuckKeep.Minutes(seconds) -> number   durée annoncée, à la minute au-dessus (au moins 1)
--   ServerLuckKeep.Announce(player, credit, running, icon)
--       Annonce à tous d'une tranche reprise (Config/Announce comme l'achat ; texte Monetization.ServerLuck.Messages.Resumed).

local Config = script.Parent.Config
local Features = require(Config.Features) :: any
local Monetization = require(Config.Monetization) :: any

local isDev = false
pcall(function()
	isDev = (require(Config.ProductIds) :: any).IsDev == true
end)

export type Credit = { F: number, S: number }

local ServerLuckKeep = {}

local function settings(): any
	return Monetization.ServerLuck.Keep
end

local function finite(value: any): boolean
	return type(value) == "number" and value == value and math.abs(value) < math.huge
end

function ServerLuckKeep.On(): boolean
	return Features.ServerLuckKeep == true or (Features.ServerLuckKeepDev == true and isDev)
end

function ServerLuckKeep.KeyFor(userId: number): string
	return `Player_{userId}`
end

-- Regroupe { facteur → secondes } en liste triée (plus fort facteur d'abord), sans les restes trop courts.
local function listOf(byFactor: { [number]: number }, minSeconds: number): { Credit }
	local list: { Credit } = {}
	for factor, seconds in byFactor do
		if seconds >= minSeconds then
			table.insert(list, { F = factor, S = seconds })
		end
	end
	table.sort(list, function(a: Credit, b: Credit): boolean
		return a.F > b.F
	end)
	return list
end

function ServerLuckKeep.Credits(queue: { any }): { [number]: { Credit } }
	local keep = settings()
	local byUser: { [number]: { [number]: number } } = {}
	for _, slice in queue do
		local userId, factor, remaining = slice.userId, slice.multiplier, slice.remaining
		if finite(userId) and finite(factor) and factor > 1 and finite(remaining) and remaining > 0 then
			local byFactor = byUser[userId]
			if byFactor == nil then
				byFactor = {}
				byUser[userId] = byFactor
			end
			byFactor[factor] = (byFactor[factor] or 0) + remaining
		end
	end
	local out: { [number]: { Credit } } = {}
	for userId, byFactor in byUser do
		local list = listOf(byFactor, keep.MinSeconds)
		if #list > 0 then
			out[userId] = list
		end
	end
	return out
end

function ServerLuckKeep.Clean(value: any): { Credit }
	local keep = settings()
	local byFactor: { [number]: number } = {}
	if type(value) == "table" then
		for _, entry in value do
			if type(entry) == "table" then
				local factor, seconds = entry.F, entry.S
				if finite(factor) and factor > 1 and finite(seconds) and seconds > 0 then
					byFactor[factor] = math.min(keep.MaxSeconds, (byFactor[factor] or 0) + seconds)
				end
			end
		end
	end
	return listOf(byFactor, 0)
end

-- Fusionne deux listes de crédits (secondes additionnées par facteur).
local function merge(old: any, add: { Credit }): { Credit }
	local all = ServerLuckKeep.Clean(old)
	for _, credit in add do
		table.insert(all, { F = credit.F, S = credit.S })
	end
	return ServerLuckKeep.Clean(all)
end

-- Keep.Attempts essais de `try` (yield), Keep.RetryDelay s entre deux ; renvoie le dernier (ok, erreur).
local function attempts(try: () -> ()): (boolean, string?)
	local keep = settings()
	local lastError: string? = nil
	for attempt = 1, math.max(1, keep.Attempts) do
		if attempt > 1 then
			task.wait(keep.RetryDelay)
		end
		local ok, err = pcall(try :: any) -- :: any : sinon l'ancien solveur croit que pcall ne renvoie qu'une valeur
		if ok then
			return true, nil
		end
		lastError = tostring(err)
	end
	return false, lastError
end

function ServerLuckKeep.Give(store: any, userId: number, credits: { Credit }): (boolean, string?)
	if #credits == 0 then
		return true, nil
	end
	return attempts(function()
		store:UpdateAsync(ServerLuckKeep.KeyFor(userId), function(old: any): any
			return merge(old, credits)
		end)
	end)
end

function ServerLuckKeep.Take(store: any, userId: number): (boolean, { Credit }, string?)
	local taken: { Credit } = {}
	local ok, err = attempts(function()
		taken = {}
		store:UpdateAsync(ServerLuckKeep.KeyFor(userId), function(old: any): any
			-- Appelée à nouveau si l'écriture est reprise : seul le dernier appel compte.
			taken = ServerLuckKeep.Clean(old)
			if #taken == 0 then
				return nil -- rien à prendre : aucune écriture
			end
			return {}
		end)
	end)
	if not ok then
		return false, {}, err
	end
	return true, taken, nil
end

function ServerLuckKeep.Minutes(seconds: number): number
	return math.max(1, math.ceil(seconds / 60 - 1e-6))
end

function ServerLuckKeep.Announce(player: Player, credit: Credit, running: number?, icon: string?)
	local ok, err = pcall(function()
		local Announce = require(script.Parent.Announce) :: any
		local Settings = require(Config.Announce) :: any
		local minutes = ServerLuckKeep.Minutes(credit.S)
		local label, length = `×{credit.F}`, `{minutes} min`
		local plain = string.format(Monetization.ServerLuck.Messages.Resumed, player.DisplayName, label, length)
		local luck = string.format('<font color="#%s">×%d LUCK</font>', Settings.ServerLuckColor, credit.F)
		local message = `{player.DisplayName}'s {luck} resumed!`
		local detail: string
		if running and running > credit.F then
			detail = (string.gsub(Settings.ServerLuckQueuedDetail, "{current}", `×{running}`))
			detail = (string.gsub(detail, "{length}", length))
		else
			detail = (string.gsub(Settings.ServerLuckDetail, "{length}", length))
		end
		local icons = if icon then `{icon}|{Settings.ServerLuckIcon}` else Settings.ServerLuckIcon
		Announce.send(message, detail, icons, plain)
	end)
	if not ok then
		warn(`[ServerLuckKeep] annonce de la reprise pour {player.Name} : {err}`)
	end
end

return ServerLuckKeep
