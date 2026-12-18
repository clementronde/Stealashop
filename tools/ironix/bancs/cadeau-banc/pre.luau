--!nocheck
-- Banc cadeau (Cantin 18/12, Features.RobuxGift), préambule : fausse DataStore des cadeaux (« GiftInbox », une table par nom),
-- avec lecture (GetAsync), écriture (UpdateAsync), pannes (DSS.fail) et journal des appels (DSS.calls). Toute autre DataStore :
-- absente, comme dans le faux Roblox d'a53.
DSS = { data = {}, calls = {}, names = {}, fail = false, delay = 0.1 }
if CADEAU_QUEUE ~= nil then
	DSS.data = CADEAU_QUEUE -- cadeaux déjà gardés par un autre serveur
end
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
			if not string.match(name, "^GiftInbox") then
				return base:GetService("DataStoreService"):GetDataStore(name)
			end
			table.insert(DSS.names, name)
			DSS.data[name] = DSS.data[name] or {}
			return {
				GetAsync = function(_, key)
					table.insert(DSS.calls, { name = name, key = key, kind = "Get" })
					taskLib.wait(DSS.delay)
					if DSS.fail then
						error("HTTP 503 (fausse DataStore)", 0)
					end
					return dssCopy(DSS.data[name][key])
				end,
				UpdateAsync = function(_, key, transform)
					table.insert(DSS.calls, { name = name, key = key, kind = "Update" })
					taskLib.wait(DSS.delay)
					if DSS.fail then
						error("HTTP 503 (fausse DataStore)", 0)
					end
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
	}, { __index = base })
end
-- Cadeaux gardés pour ce UserId dans la fausse DataStore.
function queueOf(userId)
	local store = DSS.data.GiftInbox
	return (store and store[`Player_{userId}`]) or {}
end
moduleScript(SERVICES, "GiftService", "server/Services/GiftService.luau")
