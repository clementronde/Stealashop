--!nocheck
-- Banc coteobjet, vol : l'objet volé et déposé garde la cote de l'ouverture de la victime (dans les deux passes : coupé, une
-- cote déjà gardée n'est pas perdue).
moduleScript(folder(SERVICES, "PvP"), "RobRules", "server/Services/PvP/RobRules.luau")
startServer()
local SPEED = sharedModule("Config/Balance").Carry.StolenItemWalkSpeed
local adaData = victimProfile()
adaData.Items["v-soda"].Odds = 7777
local ada = join("Ada", adaData)
local bobData = newProfile()
local bob = join("Bob", bobData)
giveBat(bob)
advance(1.2)
local plot = shopOf(ada)
section("vol " .. CO_PASS)
check(breakDoor(bob, plot), "Bob casse la porte")
for slot, uid in { "v-soda", "v-chips" } do
	check(steal(bob, plot, slot), `Bob prend {uid}`)
	runHome(bob, plot, SPEED)
	advance(4)
	check(bobData.Items[uid] ~= nil and adaData.Items[uid] == nil, `{uid} est chez Bob`)
end
check(bobData.Items["v-soda"] and bobData.Items["v-soda"].Odds == 7777, "la cote 7777 a suivi l'objet volé")
check(bobData.Items["v-chips"] and bobData.Items["v-chips"].Odds == nil, "objet sans cote : toujours sans")
summary("banc coteobjet vol " .. CO_PASS)
