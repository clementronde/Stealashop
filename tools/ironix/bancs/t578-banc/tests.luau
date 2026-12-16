--!nocheck
-- Banc t578 (16/12, agent de test, fiche T-578 ; Features.LeaderboardHideDevs) : les deux comptes des développeurs
-- (Config/Leaderboard.HiddenUserIds : 296770611 IRONIX01, 5011925897 charmentvideo) ne sont ni écrits, ni lus, ni montrés
-- dans les classements de tout temps et de la semaine, ni sur les statues du n° 1, même présents sur le serveur avec le
-- plus gros revenu. Vrais LeaderboardService et WeeklyLeaderboardService sur le faux Roblox d'a53 (assemblage du banc
-- l6record, faux DataStoreService en mémoire de l6record/pre.luau) ; LeaderboardStatueService bouchonné (Show noté).
-- Attendus en littéraux (UserId). Passe T578_PASS (run.sh) : « on » (fichier tel quel, interrupteur allumé) et « off »
-- (LeaderboardHideDevs = false : les développeurs réapparaissent, preuve que le banc distingue les deux cas).
local PASS = T578_PASS
local ON = PASS ~= "off"
local DEV_A, DEV_B, ANA = 296770611, 5011925897, 61

SHOWN = {}
SOURCES["stub/LeaderboardStatueService"] = "return { Show = function(stat, userId) SHOWN[stat] = userId end }"

advance(1000)
startServer()
moduleScript(SERVICES, "LeaderboardStatueService", "stub/LeaderboardStatueService")
moduleScript(SERVICES, "LeaderboardService", "server/Services/LeaderboardService.luau")
moduleScript(SERVICES, "WeeklyLeaderboardService", "server/Services/WeeklyLeaderboardService.luau")
local LS = serverModule("LeaderboardService")
LS.Init()
local WL = serverModule("WeeklyLeaderboardService")
WL.Init()
local Features = sharedModule("Config/Features")
local Leaderboard = sharedModule("Config/Leaderboard")

local function keysEverywhere(id)
	local found = {}
	for name, data in ODS_WRITES do
		if data[tostring(id)] ~= nil then
			table.insert(found, name)
		end
	end
	return found
end
local function inRows(rows, id)
	for _, row in rows do
		if row.UserId == id then
			return true
		end
	end
	return false
end

---------------------------------------------------------------- 0. interrupteur et liste
-- Régressions attrapées : interrupteur renommé ou coupé ; un UserId retiré de la liste.
section(`0 interrupteur (passe {PASS})`)
check(Features.LeaderboardHideDevs == ON, `LeaderboardHideDevs = {tostring(ON)}`)
local listed = {}
for _, id in Leaderboard.HiddenUserIds do
	listed[id] = true
end
check(listed[DEV_A] == true and listed[DEV_B] == true, "HiddenUserIds contient 296770611 et 5011925897")
check(LS.IsHidden(DEV_A) == ON and LS.IsHidden(DEV_B) == ON, `IsHidden des deux comptes = {tostring(ON)}`)
check(LS.IsHidden(ANA) == false, "IsHidden d'un joueur ordinaire = false")

---------------------------------------------------------------- 1. présents sur le serveur, plus gros revenu
-- Régressions attrapées : l'écriture de tout temps ou de la semaine ne regarde plus IsHidden ; Rows montre un joueur
-- présent sans le filtre ; la statue reçoit le n° 1 brut.
section("1 présents sur le serveur")
local function profileWith(itemId, zone, uid)
	local data = newProfile8()
	addItem(data, uid, itemId, 1, zone)
	return data
end
local ana = join("Ana", profileWith("Z2_ChapeauDePirate", 2, "a1"), ANA)
local devA = join("IRONIX01", profileWith("Z3_BouleANeige", 3, "d1"), DEV_A)
local devB = join("charmentvideo", profileWith("Z3_BouleANeige", 3, "d2"), DEV_B)
advance(2)
check((devA:GetAttribute("Income") or 0) > (ana:GetAttribute("Income") or 0), "les développeurs ont un plus gros revenu qu'Ana")
LS.TrackBest(ana)
LS.TrackBest(devA)
LS.TrackBest(devB)
LS.Step(1e6)
WL.Step(1e6)
local anaStores = keysEverywhere(ANA)
local hasAll, hasWeek = false, false
for _, name in anaStores do
	if string.find(name, "Leaderboard_Income", 1, true) then
		hasAll = true
	end
	if string.find(string.lower(name), "week", 1, true) then
		hasWeek = true
	end
end
check(hasAll, `Ana écrite dans le classement de tout temps ({table.concat(anaStores, ", ")})`)
check(hasWeek, "Ana écrite dans un classement de la semaine")
local writtenA, writtenB = keysEverywhere(DEV_A), keysEverywhere(DEV_B)
if ON then
	check(#writtenA == 0 and #writtenB == 0, `aucune écriture des développeurs ({table.concat(writtenA, ", ")} / {table.concat(writtenB, ", ")})`)
else
	check(#writtenA > 0 and #writtenB > 0, "coupé : les développeurs sont écrits comme tout le monde")
end
local rowsAll = LS.Rows("Income")
check(inRows(rowsAll, ANA), "tout temps : Ana montrée")
check(inRows(rowsAll, DEV_A) == not ON and inRows(rowsAll, DEV_B) == not ON, `tout temps : développeurs montrés = {tostring(not ON)}`)
local rowsWeek = WL.Rows("WeeklyIncome")
check(inRows(rowsWeek, ANA), "semaine : Ana montrée")
check(inRows(rowsWeek, DEV_A) == not ON and inRows(rowsWeek, DEV_B) == not ON, `semaine : développeurs montrés = {tostring(not ON)}`)
if ON then
	check(SHOWN.WeeklyIncome == ANA, `statue Money/s : Ana, jamais un développeur ({tostring(SHOWN.WeeklyIncome)})`)
else
	check(SHOWN.WeeklyIncome == DEV_A or SHOWN.WeeklyIncome == DEV_B, `coupé : statue Money/s à un développeur ({tostring(SHOWN.WeeklyIncome)})`)
end

---------------------------------------------------------------- 2. absents du serveur, déjà dans les classements
-- Régressions attrapées : la lecture du classement (GetSortedAsync) ne filtre plus un développeur écrit avant le 05/12.
section("2 lecture filtrée")
ana.Parent = nil
devA.Parent = nil
devB.Parent = nil
pcall(function()
	game:GetService("Players").PlayerRemoving:Fire(devA)
end)
advance(2)
for name, data in ODS_WRITES do
	if data[tostring(ANA)] ~= nil then
		data[tostring(DEV_A)] = data[tostring(ANA)] * 1000
		data[tostring(DEV_B)] = data[tostring(ANA)] * 999
	end
end
LS.Step(2e6)
WL.Step(2e6)
local rowsAll2 = LS.Rows("Income")
local rowsWeek2 = WL.Rows("WeeklyIncome")
check(inRows(rowsAll2, DEV_A) == not ON and inRows(rowsAll2, DEV_B) == not ON, `tout temps lu : développeurs montrés = {tostring(not ON)}`)
check(inRows(rowsWeek2, DEV_A) == not ON and inRows(rowsWeek2, DEV_B) == not ON, `semaine lue : développeurs montrés = {tostring(not ON)}`)
if ON then
	check(SHOWN.WeeklyIncome ~= DEV_A and SHOWN.WeeklyIncome ~= DEV_B, `statue après lecture : pas un développeur ({tostring(SHOWN.WeeklyIncome)})`)
end

summary(`scénario t578 {PASS}`)
