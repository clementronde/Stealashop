--!nocheck
-- Banc quetesplus, MESURE=1 : total moyen gagné par jour (les 3 quêtes, et le bonus), tirages réels, vrai Config, trois niveaux.
advance(1000)
forceFeatures()
startServer()
questTest("days 100")
for zone = 1, 6 do
	addStores(zone, 2)
end
local N = 6000
local grant = requireModule(SERVICES:FindFirstChild("Prize"):FindFirstChild("Grant"), "server")
for n = 1, 3 do
	join(`Autre{n}`, profile(3, 2), 9100 + n)
end
for index, level in { { "zone 1", 1, 2 }, { "zone 3", 3, 4 }, { "zone 6", 6, 4 } } do
	local player = join(`N{index}`, profile(level[2], level[3]), 9200 + index)
	advance(2)
	for _, alone in { false, true } do
		if alone then
			for _, other in Players:GetPlayers() do
				PROTECTED[other] = other ~= player
			end
		end
		local minutes, boost, box, top, potion = 0, 0, 0, 0, 0
		for _ = 1, N do
			dataOf(player).Quests.Day = 0
			for _, entry in QuestService.GetState(player).List do
				local r = Quests.ById[entry.Id].Reward
				if r.Kind == "Cash" then minutes += r.Minutes
				elseif r.Kind == "Boost" then boost += r.Minutes
				elseif r.Kind == "Box" then if r.Rank == "Top" then top += 1 else box += 1 end
				else potion += 1 end
			end
		end
		local bonus = if QP_PASS == "on" then Quests.Bonus.Minutes else 0
		print(string.format("MESURE %s | %s | %s | 1 min = %d $ | argent %.2f min + bonus %d = %.2f min = %.0f $ | boost ×2 %.2f min | caisse rang 2 %.3f | meilleure caisse %.3f | potion %.3f",
			QP_PASS, level[1], if alone then "seul" else "3 autres", grant.CashAmount(player, 1), minutes / N, bonus, minutes / N + bonus, grant.CashAmount(player, 1) * (minutes / N + bonus), boost / N, box / N, top / N, potion / N))
		table.clear(PROTECTED)
	end
end
check(true, "mesure faite")
summary("mesure")
