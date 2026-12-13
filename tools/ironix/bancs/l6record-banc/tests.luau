--!nocheck
-- Banc l6record (13/12, audit n° 5, lot L6a ; Features.LeaderboardIncomeNow / LeaderboardIncomeNowDev) : le record
-- « Most money/s » (Lifetime.BestIncome, écriture de l'OrderedDataStore) et le revenu de la semaine (WeeklyBoard) ne
-- gardent pas un boost qui vient de finir. Vrais LeaderboardService, WeeklyLeaderboardService, DisplayService,
-- MonetizationService, DataService sur le faux Roblox d'a53. Bouchons branchés comme les vrais services :
--   HubService   : GetFriendBonus (FRIEND_BONUS[joueur]) ajouté à DisplayService.GetIncomeBonus (HubService.Init) ;
--   EventService : Factor("Income") (EVENT_INCOME) multiplié dans DisplayService.GetIncomeMultiplier et dans
--                  MonetizationService.GetTemporaryIncomeMultiplier (EventService.Init : admin abuse, ×2 du samedi).
-- La fenêtre du défaut : le facteur du moment retombe tout de suite, l'attribut Income seulement au prochain passage de
-- DisplayService (au plus une fois par seconde) ; un appel de TrackBest dans cette fenêtre est celui de writeAll (toutes
-- les 120 s) ou du départ.
-- Attendus en littéraux : Z3_BouleANeige rapporte 2500 $/s (relevé dans ce faux jeu, vérifié par l'attribut Income
-- au repos) ; ×2 = 5000 ; ami +15 % = 2875 ; ×100 = 250000 ; Z2_ChapeauDePirate 10 $/s, avec un ami 11,5 arrondi à 12.
-- Passe L6_PASS (run.sh) : « on » et « dev » (allumé), « off » (coupé : défaut reproduit, comme avant).
-- Chaque section dit quelle régression elle attrape.
local PASS = L6_PASS
local ON = PASS ~= "off"

FRIEND_BONUS = {}
EVENT_INCOME = 1
SOURCES["stub/HubService"] = [==[
local DisplayService = require(script.Parent.DisplayService)
local HubService = {}
function HubService.GetFriendBonus(player)
	return FRIEND_BONUS[player] or 0
end
function HubService.Init()
	local baseBonus = DisplayService.GetIncomeBonus
	DisplayService.GetIncomeBonus = function(player)
		return baseBonus(player) + HubService.GetFriendBonus(player)
	end
end
return HubService
]==]
SOURCES["stub/EventService"] = [==[
local DisplayService = require(script.Parent.DisplayService)
local MonetizationService = require(script.Parent.MonetizationService)
local EventService = {}
function EventService.Factor(kind)
	return if kind == "Income" then EVENT_INCOME else 1
end
function EventService.Init()
	local baseIncome = DisplayService.GetIncomeMultiplier
	DisplayService.GetIncomeMultiplier = function(player)
		return baseIncome(player) * EventService.Factor("Income")
	end
	local baseTemporary = MonetizationService.GetTemporaryIncomeMultiplier
	MonetizationService.GetTemporaryIncomeMultiplier = function(player)
		return baseTemporary(player) * EventService.Factor("Income")
	end
end
return EventService
]==]
SOURCES["stub/LeaderboardStatueService"] = "return { Show = function() end }"

advance(1000)
startServer()
moduleScript(SERVICES, "HubService", "stub/HubService")
moduleScript(SERVICES, "EventService", "stub/EventService")
moduleScript(SERVICES, "LeaderboardStatueService", "stub/LeaderboardStatueService")
moduleScript(SERVICES, "LeaderboardService", "server/Services/LeaderboardService.luau")
moduleScript(SERVICES, "WeeklyLeaderboardService", "server/Services/WeeklyLeaderboardService.luau")
serverModule("HubService").Init()
serverModule("EventService").Init()
local LS = serverModule("LeaderboardService")
LS.Init()
local WL = serverModule("WeeklyLeaderboardService")
WL.Init()
local MS = serverModule("MonetizationService")
local Live = sharedModule("LiveFeatures")
local Features = sharedModule("Config/Features")
local Leaderboard = sharedModule("Config/Leaderboard")
local Weekly = sharedModule("Config/WeeklyLeaderboard")
local WEEKLY = Features.WeeklyLeaderboards == true

local function best(p)
	return dataOf(p).Lifetime.BestIncome
end
local function weekly(p)
	return WL.ValueOf(p, "WeeklyIncome")
end
-- Remet les deux records à `value` (un scénario ne masque pas le suivant).
local function resetRecords(p, value)
	dataOf(p).Lifetime.BestIncome = value
	if WEEKLY then
		dataOf(p).WeeklyBoard.BestIncome = value
	end
end
local function profileWith(itemId, zone, uid)
	local data = newProfile8()
	addItem(data, uid, itemId, 1, zone)
	return data
end
local function weeklyOk(p, want)
	return not WEEKLY or near(weekly(p), want, 1e-6)
end

---------------------------------------------------------------- 0. interrupteurs
-- Régressions attrapées : le code lit un autre nom que celui de Config/Features (correctif jamais allumé) ; la variante
-- Dev oubliée ; allumé hors du jeu DEV par la seule variante Dev.
section(`0 interrupteurs (passe {PASS})`)
check(type(Features.LeaderboardIncomeNow) == "boolean" and type(Features.LeaderboardIncomeNowDev) == "boolean", "LeaderboardIncomeNow et LeaderboardIncomeNowDev déclarés")
check(Live.On("LeaderboardIncomeNow") == ON, `LiveFeatures.On("LeaderboardIncomeNow") = {tostring(ON)}`)
if PASS == "dev" then
	check(Features.LeaderboardIncomeNow == false and Features.LeaderboardIncomeNowDev == true, "dev : allumé par la seule variante Dev (fichier tel quel)")
end
check(WEEKLY, "classements de la semaine allumés (sinon les vérifications de la semaine ne comptent pas)")

---------------------------------------------------------------- 1. le record monte encore
-- Régressions attrapées : le revenu recalculé vaut 0 ou nil (record figé) ; plus suivi au changement de l'attribut
-- Income ni au chargement ; un deuxième objet exposé ne compte pas.
section("1 record qui monte")
local eli = join("Eli", (function()
	local data = profileWith("Z3_BouleANeige", 3, "e1")
	addItem(data, "e2", "Z2_LongueVue", 2, 2)
	return data
end)(), 64)
advance(2)
check(eli:GetAttribute("Income") == 2750, `Eli : 2500 + 250 = 2750 $/s affichés ({tostring(eli:GetAttribute("Income"))})`)
check(best(eli) == 2750, `Eli : record monté sans appel du banc (chargement, attribut Income) : 2750 ({tostring(best(eli))})`)
check(LS.RecordIncome(eli) == 2750 and LS.ValueOf(eli, "Income") == 2750, "RecordIncome et ValueOf : 2750")
check(weeklyOk(eli, 2750), "semaine : 2750")

---------------------------------------------------------------- 2. boost ×2 argent qui finit
-- Régressions attrapées : le record ou la semaine gardent le ×2 de la seconde qui suit la fin du boost (défaut n° 5) ; le
-- boost en cours compté dans le record.
section("2 boost ×2 fini")
local ada = join("Ada", profileWith("Z3_BouleANeige", 3, "a1"), 61)
advance(2)
check(ada:GetAttribute("Income") == 2500, `Ada : 2500 $/s affichés ({tostring(ada:GetAttribute("Income"))})`)
LS.TrackBest(ada)
check(best(ada) == 2500 and weeklyOk(ada, 2500), `record et semaine : 2500 ({tostring(best(ada))})`)
MS.AddCashBoost(ada, 10)
advance(2)
check(ada:GetAttribute("Income") == 5000, `boost en cours : 5000 affichés ({tostring(ada:GetAttribute("Income"))})`)
LS.TrackBest(ada)
check(best(ada) == 2500 and weeklyOk(ada, 2500), `boost en cours : record et semaine 2500 ({tostring(best(ada))})`)
local found = false
for _ = 1, 30 * 12 do
	advance(FRAME)
	if MS.GetTemporaryIncomeMultiplier(ada) == 1 and ada:GetAttribute("Income") == 5000 then
		found = true
		LS.TrackBest(ada) -- comme writeAll, dans la seconde qui suit la fin du boost
		break
	end
end
check(found, "fenêtre trouvée : boost fini, attribut Income pas encore remis")
local want = if ON then 2500 else 5000
check(best(ada) == want, `boost fini : record {want} ({tostring(best(ada))})`)
check(weeklyOk(ada, want), `boost fini : semaine {want}`)
advance(2)
check(ada:GetAttribute("Income") == 2500, "attribut remis à 2500")
LS.TrackBest(ada)
check(best(ada) == want, `un record gonflé reste (maximum, décision de Cantin) : {want}`)

---------------------------------------------------------------- 3. ami qui part
-- Régressions attrapées : le record garde les 15 % d'un ami parti dans la seconde qui suit (défaut n° 5) ; l'ami présent
-- compté dans le record.
section("3 ami parti")
resetRecords(ada, 2500)
FRIEND_BONUS[ada] = 0.15
advance(2)
check(ada:GetAttribute("Income") == 2875, `ami présent : 2875 affichés ({tostring(ada:GetAttribute("Income"))})`)
LS.TrackBest(ada)
check(near(best(ada), 2500, 1e-6) and weeklyOk(ada, 2500), `ami présent : record et semaine 2500 ({tostring(best(ada))})`)
FRIEND_BONUS[ada] = nil -- HubService retire la paire tout de suite
check(ada:GetAttribute("Income") == 2875, "fenêtre : attribut Income pas encore remis")
LS.TrackBest(ada)
want = if ON then 2500 else 2875
check(near(best(ada), want, 1e-6), `ami parti : record {want} ({tostring(best(ada))})`)
check(weeklyOk(ada, want), `ami parti : semaine {want}`)
advance(2)

---------------------------------------------------------------- 4. admin abuse ×100 qui finit
-- Régressions attrapées : le record garde le ×100 d'un événement fini (même seconde sur tous les serveurs).
section("4 admin abuse ×100 fini")
resetRecords(ada, 2500)
EVENT_INCOME = 100
advance(2)
check(ada:GetAttribute("Income") == 250000, `événement en cours : 250000 affichés ({tostring(ada:GetAttribute("Income"))})`)
LS.TrackBest(ada)
check(best(ada) == 2500 and weeklyOk(ada, 2500), `événement en cours : record et semaine 2500 ({tostring(best(ada))})`)
EVENT_INCOME = 1
check(ada:GetAttribute("Income") == 250000, "fenêtre : attribut Income pas encore remis")
LS.TrackBest(ada)
want = if ON then 2500 else 250000
check(best(ada) == want, `événement fini : record {want} ({tostring(best(ada))})`)
check(weeklyOk(ada, want), `événement fini : semaine {want}`)
advance(2)

---------------------------------------------------------------- 5. arrondi du revenu affiché
-- Régressions attrapées : allumé, le record ne suit plus l'arrondi de l'attribut Income (Formulas.RoundIncome) et change
-- au repos par rapport à avant (10 × 1,15 = 11,5 affiché 12 : record 12 / 1,15 dans les deux passes).
section("5 arrondi")
local dov = join("Dov", profileWith("Z2_ChapeauDePirate", 2, "d1"), 63)
advance(2)
check(dov:GetAttribute("Income") == 10 and best(dov) == 10, `Dov : 10 $/s, record 10 ({tostring(best(dov))})`)
FRIEND_BONUS[dov] = 0.15
advance(2)
check(dov:GetAttribute("Income") == 12, `Dov avec un ami : 11,5 affiché 12 ({tostring(dov:GetAttribute("Income"))})`)
LS.TrackBest(dov)
check(near(best(dov), 10.4347826, 1e-6), `Dov : record 12 / 1,15 = 10,4347826 comme avant ({tostring(best(dov))})`)
FRIEND_BONUS[dov] = nil
advance(2)

---------------------------------------------------------------- 6. départ juste après le départ d'un ami
-- Régressions attrapées : l'écriture du départ (OrderedDataStore de tous les temps et de la semaine) garde le bonus de
-- l'ami parti avant (ordre des PlayerRemoving) ; allumé, un compte déjà oublié par DisplayService fait baisser ou
-- effacer le record.
section("6 départ")
local bea = join("Bea", profileWith("Z3_BouleANeige", 3, "b1"), 62)
advance(2)
check(best(bea) == 2500, `Bea : record 2500 ({tostring(best(bea))})`)
FRIEND_BONUS[bea] = 0.15
advance(2)
check(bea:GetAttribute("Income") == 2875, "Bea avec un ami : 2875 affichés")
FRIEND_BONUS[bea] = nil -- l'ami part, puis Bea dans la même seconde
leave(bea)
local function written(prefix, decode)
	for name, data in ODS_WRITES do
		if string.sub(name, 1, #prefix) == prefix and data["62"] ~= nil then
			return decode(data["62"])
		end
	end
	return nil
end
want = if ON then 2500 else 2875
local allTime = written(Leaderboard.Stats.Income.Store, function(v)
	return Leaderboard.Decode("Income", v)
end)
check(allTime ~= nil and near(allTime, want, 1e-3), `départ : écrit {want} pour tous les temps ({tostring(allTime)})`)
if WEEKLY then
	local week = written(Weekly.Stats.WeeklyIncome.Store, function(v)
		return Weekly.Decode("WeeklyIncome", v)
	end)
	check(week ~= nil and near(week, want, 1e-3), `départ : écrit {want} pour la semaine ({tostring(week)})`)
end

---------------------------------------------------------------- 7. DisplayService illisible
-- Régressions attrapées : allumé, une erreur de DisplayService casse le record (0 ou erreur) au lieu de revenir à
-- l'attribut ; aucune ligne pour le dire.
section("7 DisplayService en erreur")
do
	local Display = serverModule("DisplayService")
	local realGetIncome = Display.GetIncome
	Display.GetIncome = function()
		error("panne de banc")
	end
	clearLog()
	local ok, value = pcall(LS.RecordIncome, eli)
	Display.GetIncome = realGetIncome
	check(ok and value == 2750, `RecordIncome sans DisplayService : l'attribut, 2750 ({tostring(value)})`)
	if ON then
		check(logHas("revenu du moment illisible", nil, "server"), "une ligne dans la sortie")
	end
end

summary(`scénario l6record {PASS}`)
