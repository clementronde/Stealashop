--!nocheck
-- Banc l6record : faux DataStoreService (OrderedDataStore en mémoire), branché dans le faux Roblox d'a53 par run.sh.
-- ODS_WRITES[nom][clé] = dernière valeur écrite.
ODS_WRITES = {}
FAKE_DSS = {
	GetOrderedDataStore = function(_, name)
		ODS_WRITES[name] = ODS_WRITES[name] or {}
		local data = ODS_WRITES[name]
		return {
			SetAsync = function(_, key, value)
				assert(type(value) == "number" and value == math.floor(value), "valeur entière")
				data[key] = value
			end,
			GetSortedAsync = function(_, ascending, size)
				local list = {}
				for k, v in data do
					table.insert(list, { key = k, value = v })
				end
				table.sort(list, function(a, b)
					return if ascending then a.value < b.value else a.value > b.value
				end)
				while #list > size do
					table.remove(list)
				end
				return { GetCurrentPage = function()
					return list
				end, IsFinished = true }
			end,
		}
	end,
	GetRequestBudgetForRequestType = function()
		return 100
	end,
}
