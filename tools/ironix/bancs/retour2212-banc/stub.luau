--!nocheck
-- Banc retour2212 : faux MemoryStoreService (carte triée en mémoire), ExperienceNotificationService et AnalyticsService.
ROWS = {} -- [clé] = { value, at }
local sorted = {
	SetAsync = function(_, key, value, _expiration, at)
		ROWS[key] = { value = value, at = at }
	end,
	RemoveAsync = function(_, key)
		ROWS[key] = nil
	end,
	UpdateAsync = function() end,
	GetRangeAsync = function()
		return {}
	end,
}
MemoryStoreStub = {
	GetSortedMap = function()
		return sorted
	end,
}
OPTIN = { prompts = 0, can = true, closed = {} }
OptInStub = {
	CanPromptOptInAsync = function()
		return OPTIN.can
	end,
	PromptOptIn = function()
		OPTIN.prompts += 1
	end,
	OptInPromptClosed = {
		Connect = function(_, f)
			table.insert(OPTIN.closed, f)
			return {
				Disconnect = function()
					local i = table.find(OPTIN.closed, f)
					if i then
						table.remove(OPTIN.closed, i)
					end
				end,
			}
		end,
	},
}
function closeOptIn()
	for _, f in table.clone(OPTIN.closed) do
		f()
	end
end
FUNNEL = {} -- « entonnoir/étape/nom »
AnalyticsStub = {
	LogFunnelStepEvent = function(_, _player, funnel, _session, step, name)
		table.insert(FUNNEL, `{funnel}/{step}/{name}`)
	end,
}
