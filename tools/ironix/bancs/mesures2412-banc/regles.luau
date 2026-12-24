--!nocheck
-- Banc mesures2412, partie regles (monde.luau) : nuit, tuto, première partie, évènement général, serveur qui ferme. Attentes en littéraux.
local ada = arrive(true)
flush()
local data = PROFILS[ada]
local etape = FAUX.TutorialService.OnStepChanged
local function sauter(secondes)
	advance(secondes, 0.5)
end
local function etapes()
	local noms = {}
	for _, e in envois("FirstSession", ada) do table.insert(noms, `{(string.gsub(e.a, "Step %- ", ""))}:{e.valeur}`) end
	return table.concat(noms, " ")
end

section("pendant le tuto")
FAUX.TutorialService.OnStepChanged(ada, 3, "Start")
sauter(2)
ada:SetAttribute("TrainingMachine", "Treadmill")
sauter(4)
ada:SetAttribute("TrainingMachine", nil)
flush()
attendu("GaveUp", ada, 0, "", "tapis quitté pendant le tuto : TutoAction le dit déjà")
lance("achat", ada, "Upgrade", "Treadmill", 100, 1)
data.Lifetime.Heists = 1
lance("coup", ada, "W1", "NPC", magasin, 5)
lance("casse", { Kind = "NPC", Model = magasin, Breaker = ada, WindowId = "W1" })
flush()
check(etapes() == "", `aucune étape avant la fin du tuto ({etapes()})`)
sauter(31)
local perdu = envois("Lost", ada)
check(#perdu == (if ALLUME then 1 else 0) and (not ALLUME or perdu[1].b == "Phase - Tuto3"), `perdu à l'étape 3 du tuto ({liste(perdu)})`)
local n = #envois("Lost", ada)
envoi(ada, "LiveEventStart", { "Event - Disco", "Source - Clock" }, 1)
sauter(40)
check(#envois("Lost", ada) == n, "un événement général n'est pas une action du joueur : pas de nouveau passage à vide")

section("première partie, chaque étape une fois")
sauter(3) -- 1080 s d'horloge, 80 s de partie
FAUX.TutorialService.OnStepChanged(ada, 0, "End")
data.Tutorial.Done = true
sauter(1)
local debut = etapes()
lance("coup", ada, "W1", "NPC", magasin, 5)
lance("coup", ada, "W1", "NPC", magasin, 5)
flush()
lance("range", ada, "u1", "Z1_ChocolatDeDubai", "S")
flush()
check(string.find(etapes(), "Item2", 1, true) == nil, "un seul braquage réussi : pas encore le deuxième objet")
data.Lifetime.Heists = 2
lance("range", ada, "u2", "Z1_ChocolatDeDubai", "S")
lance("range", ada, "u3", "Z1_ChocolatDeDubai", "S")
lance("achat", ada, "Upgrade", "Treadmill", 100, 2)
lance("achat", ada, "Trail", "Dust", 100, nil)
lance("achat", ada, "Tool", "Machete", 550, nil)
PHASE = "Warning"
sauter(1)
PHASE = "Night"
sauter(2)
PHASE = "Day"
flush()
local sans = (string.gsub(etapes(), ":%d+", ""))
check(sans == (if ALLUME then "TutoDone Heist2 Item2 Upgrade1 Weapon1 Night1" else ""), `dans l'ordre où il les fait ({sans})`)
check(debut == (if ALLUME then "TutoDone:81" else ""), `valeur : secondes depuis l'arrivée ({debut})`)
sauter(1730)
sans = (string.gsub(etapes(), "^.*Night1:%d+ ?", ""))
check(sans == (if ALLUME then "Min05:300 Min10:600 Min20:1200 Min30:1800" else ""), `5, 10, 20 et 30 min ({sans})`)

section("captures")
local depuis = #ENVOIS
lance("capture", ada, 6, true, false)
flush()
attendu("Blocked", ada, depuis, "", "attrapée la nuit : pas une question de vitesse")
lance("capture", ada, 6, false, true)
flush()
attendu("Blocked", ada, depuis, "Blocked (Reason - SpeedTooLow, Zone - 6, Cohort - New) = 1", "attrapée de jour, trop lente")
sauter(61)
depuis = #ENVOIS
lance("capture", ada, 1, false, true)
flush()
attendu("Blocked", ada, depuis, "", "zone 1 : aucune vitesse demandée")

section("ancien joueur")
local bob = arrive(false)
flush()
lance("achat", bob, "Tool", "Machete", 550, nil)
lance("coup", bob, "W1", "NPC", magasin, 5)
sauter(1810)
check(#envois("FirstSession", bob) == 0, "aucune étape de première partie")

section("départs")
lance("volFin", ada, bob, "Z1_ChocolatDeDubai", "Returned", "Bat")
lance("volFin", ada, bob, "Z1_ChocolatDeDubai", "Stolen", "Deposited")
flush()
depuis = #ENVOIS
part(bob)
attendu("LeaveSpot", bob, depuis, "LeaveSpot (Zone - 0, Blocked - None, Cohort - Back) = 1", "une fois, et un vol raté ne compte pas")
FERMETURE.IsClosing = true
depuis = #ENVOIS
part(ada)
check(#envois("SessionEnd", ada, depuis) == 1 and envois("SessionEnd", ada, depuis)[1].a == "LastAction - Shutdown", "serveur qui ferme : SessionEnd le dit, comme avant")
check(#envois("LeaveSpot", ada, depuis) + #envois("SessionTech", ada, depuis) + #envois("EscMenu", ada, depuis) == 0, "aucun départ compté : ce n'est pas le joueur qui part")
check(not logHas("Friction :", "WARN") and not logHas("Friction pas démarré", "WARN"), "aucune erreur dans le relevé")
summary("regles")
