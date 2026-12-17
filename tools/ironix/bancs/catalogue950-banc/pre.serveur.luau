--!nocheck
-- Banc catalogue950, partie serveur (L-950, Cantin 17/12 tard). Vrais MonetizationService, DataService, DisplayService,
-- TrainingService, Config/Monetization, Shared/OpenLuck, Shared/ServerLuckStairs et Shared/ServerLuckKeep sur le faux Roblox
-- d'a53 (comme boutique1412) ; fausse DataStore des crédits (une table par nom de DataStore) et faux game:BindToClose posés ici.
-- Passe C950_PASS (run.sh) : « on » (Features.RobuxCatalogL950 allumé, Ids de banc), « off » (coupé, mêmes Ids de banc : rien
-- n'est vendu), « id0 » (allumé, Ids à 0 comme dans le dépôt : aucun achat possible).
-- Ids de banc : ×2 / ×4 / ×8 / ×16 / ×32 / ×64 Cash 9402 / 9404 / 9408 / 9416 / 9432 / 9464 ; ×2 Luck 9500 ;
-- Server Cash ×2 / ×4 / ×8 9612 / 9614 / 9618 ; Server Speed 9622 / 9624 / 9628. Attentes en littéraux.
-- Chaque section dit quelle régression elle attrape.
local PASS = C950_PASS
local ON = PASS ~= "off"
local IDS = PASS ~= "id0"
-- « reprise » : comme « on », sur un serveur neuf qui trouve des crédits (tests.reprise.luau).

---------------------------------------------------------------- fausse DataStore des crédits, faux BindToClose
DSS = { data = {}, calls = {}, names = {} }
if C950_CREDITS ~= nil then
	DSS.data = C950_CREDITS -- passe « reprise » : crédits rendus par un serveur arrêté
end
CLOSE_FNS = {}
local function dssCopy(value)
	if type(value) ~= "table" then
		return value
	end
	local copy = {}
	for k, v in value do
		copy[k] = dssCopy(v)
	end
	return copy
end
do
	local base = games.server
	local service = {
		GetDataStore = function(_, name)
			if not string.match(name, "^Server%a+Credit") then
				return base:GetService("DataStoreService"):GetDataStore(name)
			end
			table.insert(DSS.names, name)
			DSS.data[name] = DSS.data[name] or {}
			return {
				UpdateAsync = function(_, key, transform)
					table.insert(DSS.calls, { name = name, key = key })
					taskLib.wait(0.1)
					local result = transform(dssCopy(DSS.data[name][key]))
					if result ~= nil then
						DSS.data[name][key] = dssCopy(result)
					end
					return result
				end,
			}
		end,
	}
	games.server = setmetatable({
		GetService = function(_self, name)
			if name == "DataStoreService" then
				return service
			end
			return base:GetService(name)
		end,
		BindToClose = function(_self, fn)
			table.insert(CLOSE_FNS, fn)
		end,
	}, { __index = base })
end
local function callsTo(name)
	local n = 0
	for _, call in DSS.calls do
		if call.name == name then
			n += 1
		end
	end
	return n
end

advance(1000)
startServer()
local MS = serverModule("MonetizationService")
local TS = serverModule("TrainingService")
local Mon = sharedModule("Config/Monetization")
local OpenLuck = sharedModule("OpenLuck")
local GRANTED = Enum.ProductPurchaseDecision.PurchaseGranted
local LATER = Enum.ProductPurchaseDecision.NotProcessedYet

local function near(a, b, eps)
	return type(a) == "number" and math.abs(a - b) < (eps or 1e-9)
end
local function decisionName(d)
	return if d == GRANTED then "PurchaseGranted" elseif d == LATER then "NotProcessedYet" else tostring(d)
end
local function attr(name)
	return Workspace:GetAttribute(name)
end
local function left(name)
	local v = attr(name)
	return if type(v) == "number" then v - Workspace:GetServerTimeNow() else -1
end
-- Textes « en clair » reçus par `player` (remote Announce : 4e argument ; Notify : 1er).
local function count(player, text)
	local n = 0
	for _, e in remotes("Announce", function(e) return e.to == player end) do
		if e.args[4] == text then
			n += 1
		end
	end
	for _, e in remotes("Notify", function(e) return e.to == player end) do
		if e.args[1] == text then
			n += 1
		end
	end
	return n
end
local function prompts(player, id)
	local n = 0
	for _, e in MARKET.prompts do
		if e.player == player and e.kind == "Product" and e.id == id then
			n += 1
		end
	end
	return n
end
local function ask(player, key)
	fireAs(player, "PromptServerLuck", key)
	flush()
	advance(1.1)
end
local function income(player)
	return MS.GetIncomeMultiplier(player)
end
local function tread(player)
	return TS.GetGainMultiplier(player, "Treadmill")
end

