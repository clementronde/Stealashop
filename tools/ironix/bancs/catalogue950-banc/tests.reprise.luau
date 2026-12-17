--!nocheck
-- Banc catalogue950, partie serveur, passe « reprise » (préambule : pre.serveur.luau, crédits posés par run.sh avant le
-- démarrage : C950_CREDITS). Un serveur neuf, interrupteur allumé, Ids de banc : le joueur 251 revient avec 1200 s de Server
-- Cash ×8 et 600 s de Server Speed ×2 rendus par un serveur arrêté. Attentes en littéraux.
-- Régressions attrapées : crédit jamais repris (payé puis perdu) ; repris deux fois ; repris par un autre joueur ; repris
-- dans la mauvaise famille ; pas annoncé.
section("R reprise après l'arrêt d'un serveur")
local jon = join("Jon", newProfile8(), 252) -- déjà là quand Ida arrive (il reçoit les annonces)
advance(3)
local ida = join("Ida", newProfile8(), 251)
advance(3)
check(attr("ServerCash") == 8 and attr("ServerCashBy") == "Ida" and near(left("ServerCashEndsAt"), 1200, 6), `Server Cash repris : ×{tostring(attr("ServerCash"))}, encore {math.floor(left("ServerCashEndsAt"))} s (×8, 1200 s)`)
check(attr("ServerSpeed") == 2 and near(left("ServerSpeedEndsAt"), 600, 6), `Server Speed repris : ×{tostring(attr("ServerSpeed"))}, encore {math.floor(left("ServerSpeedEndsAt"))} s (×2, 600 s)`)
check(near(income(jon), 8) and near(tread(jon), 2), `pour tout le serveur : Jon revenus ×{income(jon)} (8), tapis ×{tread(jon)} (2)`)
check(count(jon, "Ida's ×8 CASH resumed for 20 min!") == 1 and count(jon, "Ida's ×2 SPEED resumed for 10 min!") == 1, "reprises annoncées à Jon, une fois chacune")
check(#DSS.data.ServerCashCredit.Player_251 == 0 and #DSS.data.ServerSpeedCredit.Player_251 == 0, "crédits effacés de la DataStore à la reprise")
check(attr("ServerLuck") == nil, "aucune Server Luck née de ces crédits")
leave(ida)
advance(2)
local again = join("Ida", newProfile8(), 251)
advance(3)
check(attr("ServerCash") == 8 and near(left("ServerCashEndsAt"), 1200, 12) and attr("ServerCashQueuedMax") == nil, `retour d'Ida : rien repris en double (encore {math.floor(left("ServerCashEndsAt"))} s)`)
advance(1210, 0.5)
check(attr("ServerCash") == nil and near(income(jon), 1), "fin du crédit : plus de boost")
leave(again)
leave(jon)
summary("catalogue950 serveur reprise")
