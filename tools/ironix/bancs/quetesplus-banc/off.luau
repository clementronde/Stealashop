--!nocheck
-- Banc quetesplus, partie « off » : QuestsPlus coupé.
advance(1000)
forceFeatures()
startServer()
questTest("days 100")
addStores(1, 2)
addStores(2, 2)
local ada = join("Ada", profile(3, 2), 9001)
local bob = join("Bob", profile(3, 2), 9002)
advance(1.5)
section("coupé")
local seen = {}
for _ = 1, 600 do
	dataOf(ada).Quests.Day = 0
	for _, entry in QuestService.GetState(ada).List do
		seen[entry.Id] = true
	end
end
check(sorted(seen) == "BreakWindow EarnCash Heist OpenBoxes StealPlayer Treadmill", `tirage : les 6 d'avant ({sorted(seen)})`)
check(dataOf(ada).Quests.Plus == nil and dataOf(ada).Quests.List[1].Plus == nil, "rien de neuf dans le profil")
setQuests(ada, { "StealPlayer" }, { 3 })
fireList(PVP_ENDED, ada, bob, "Z1_Brocoli", "Stolen", "Stowed")
fireList(PVP_ENDED, ada, bob, "Z1_Brocoli", "Stolen", "Stowed")
check(progress(ada, 1) == 2 and dataOf(ada).Quests.Plus == nil, "vols au même joueur : tous comptés, comme avant")
setQuests(ada, { "Heist", "OpenBoxes", "BreakWindow" })
for slot, entry in dataOf(ada).Quests.List do
	entry.Progress = entry.Goal
	claimQuest(ada, slot)
end
advance(15)
check(#notifies(ada, "All quests done!") == 0, "3 réclamées : pas de bonus")
-- Tirée quand c'était allumé : va jusqu'à minuit, sans bonus.
setPlus(ada, { "NewStore", "HitTruck", "HitPlayer" })
fireList(STOWED, ada, "u1", "Z1_Brocoli", "STORE_Z1_1")
fireList(BAT, ada, bob, "Free")
fireList(BAT, ada, bob, "Free")
check(progress(ada, 1) == 1 and progress(ada, 3) == 1 and ada:GetAttribute("Quest1") == "NewStore", "quête en plus déjà tirée : avance et se lit toujours")
for slot, entry in dataOf(ada).Quests.List do
	entry.Progress = entry.Goal
	claimQuest(ada, slot)
end
advance(15)
check(dataOf(ada).Quests.List[3].Claimed > 0 and #notifies(ada, "All quests done!") == 0, "réclamée, sans bonus")
summary("off")
