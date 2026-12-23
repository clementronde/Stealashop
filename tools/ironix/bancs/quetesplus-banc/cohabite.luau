--!nocheck
-- Banc quetesplus, cohabitation : un profil passe du nouveau code (QP_STEP 1), à l'ancien (2), puis au nouveau (3). QP_PROFILE =
-- les quêtes sauvegardées par l'étape d'avant.
advance(1000)
forceFeatures()
startServer()
questTest("days 100")
addStores(1, 2)
addStores(2, 2)
local data = profile(3, 2)
data.Quests = QP_PROFILE
local ada = join("Ada", data, 9001)
advance(1.5)
section(`cohabitation, étape {QP_STEP}`)
if QP_STEP == 1 then
	setPlus(ada, { "NewStore", "HitTruck", "TreadmillLong" })
	dataOf(ada).Quests.List[3].Id = "Treadmill"
	fireList(STOWED, ada, "u1", "Z1_Brocoli", "STORE_Z1_1")
	check(progress(ada, 1) == 1, "nouveau serveur : 1/3")
elseif QP_STEP == 2 then
	check(Quests.PlusList == nil, "étape 2 : bien l'ancien code")
	check(table.concat(idsOf(ada), " ") == "Heist OpenBoxes Treadmill", `ancien serveur : 3 quêtes qu'il connaît ({table.concat(idsOf(ada), " ")})`)
	check(ada:GetAttribute("Quest1Progress") == 1 and ada:GetAttribute("Quest1Goal") == 3 and ada:GetAttribute("Quest3Goal") == 300, "progression et objectifs lus")
	fireList(STOWED, ada, "u2", "Z1_Brocoli", "STORE_Z1_1")
	fireList(STOWED, ada, "u3", "Z1_Brocoli", "STORE_Z1_1")
	check(ada:GetAttribute("Quest1Progress") == 3, "elle avance et se finit")
	local cash = dataOf(ada).Cash
	for slot, entry in dataOf(ada).Quests.List do
		entry.Progress = entry.Goal
		claimQuest(ada, slot)
	end
	check(dataOf(ada).Cash > cash and dataOf(ada).Quests.List[3].Claimed > 0, "réclamées et payées")
	check(dataOf(ada).Quests.List[1].Plus == "NewStore" and dataOf(ada).Quests.Plus.Bonus == 0, "champs neufs gardés tels quels")
else
	check(table.concat(idsOf(ada), " ") == "NewStore HitTruck TreadmillLong" and ada:GetAttribute("Quest1Claimed") == true, "retour : les vraies quêtes, toujours réclamées")
	local cash = dataOf(ada).Cash
	for slot = 1, 3 do
		claimQuest(ada, slot)
	end
	advance(15)
	check(#notifies(ada, "All quests done!") == 1 and dataOf(ada).Quests.Plus.Bonus > 0, "le bonus dû est donné, une fois")
	check(dataOf(ada).Cash > cash, "bonus versé")
	advance(30)
	check(#notifies(ada, "All quests done!") == 1, "pas deux")
end
print("PROFIL " .. literal(dataOf(ada).Quests))
summary("cohabite")
