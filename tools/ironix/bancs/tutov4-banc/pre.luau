-- Banc tutov4 : ajouts purs aux faux services de la mise en place (injectés avant « démarrage », donc avant
-- TutorialService.Init) : coups acceptés (WindowService.OnHit), règle d'entrée tardive (NoLateEntry), braquage sous
-- surveillance (Stealth, lampe), point d'apparition (PlotService.GetSpawnOverride), poings en main (ToolService.HoldTool),
-- mesures (faux TutorialTelemetry qui note chaque appel).
HIT_LISTENERS = {}
FakeWindow.OnHit = function(listener)
	table.insert(HIT_LISTENERS, listener)
	return function() end
end
function acceptHit(player, storeName)
	for _, listener in table.clone(HIT_LISTENERS) do
		taskLib.spawn(listener, player, storeName, "NPC", STORES[storeName], 1)
	end
end
NO_LATE = true
FakeHeist.NoLateEntry = function()
	return NO_LATE
end
STEALTH = true
LIT = {}
FakeHeist.Stealth = {
	On = function()
		return STEALTH
	end,
	Attribute = "StealthStore",
}
FakeGuard.IsInGuardLight = function(player, _store)
	return LIT[player] == true
end
FakePlot.GetSpawnOverride = function(_player)
	return nil, nil
end
HELD_TOOL = {}
FakeTool.HoldTool = function(player)
	HELD_TOOL[player] = (HELD_TOOL[player] or 0) + 1
	return true
end
TELEMETRY = {}
do
	local m = moduleScript(ServicesFolder, "TutorialTelemetry", "fake/TutorialTelemetry")
	CACHES.server[m] = {
		Action = function(player, action, variant)
			table.insert(TELEMETRY, { player = player, action = action, variant = variant })
		end,
		Delay = function(player, action, seconds)
			table.insert(TELEMETRY, { player = player, action = "Delay:" .. action, seconds = seconds })
		end,
	}
end
-- Faux DataService : AddCash, comme le vrai (ajout pur ; bancs a199 et tutov3).
FakeData.AddCash = function(player, amount)
	local data = PROFILES[player]
	if data == nil or type(amount) ~= "number" or amount <= 0 then
		return nil
	end
	data.Cash += amount
	return data.Cash
end
