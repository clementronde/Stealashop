-- Banc mesures2412, juste après le faux Roblox : ce qui lui manque pour TelemetryService.
function Methods.GetNetworkPing()
	return PING
end
do
	local function item(nom)
		return { Name = nom }
	end
	rawset(Enum, "AnalyticsCustomFieldKeys", { CustomField01 = item("CustomField01"), CustomField02 = item("CustomField02"), CustomField03 = item("CustomField03") })
	rawset(Enum, "AnalyticsEconomyFlowType", { Source = item("Source"), Sink = item("Sink") })
	rawset(Enum, "AnalyticsEconomyTransactionType", { GetEnumItems = function()
		return { item("IAP"), item("Shop"), item("Gameplay"), item("TimedReward"), item("Onboarding"), item("ContextualPurchase") }
	end })
end
