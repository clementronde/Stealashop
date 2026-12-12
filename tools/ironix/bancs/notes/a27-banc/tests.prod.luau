--!nocheck
-- G. Hors de Studio : l'horaire marche, le crochet admin est écouté en ligne (f3db0ddf, 13/12), pas de lignes d'aide.

local TruckEvent = sharedModule("Config/TruckEvent")
startServer()

section("G. Hors de Studio")
local seen = 0
ON_FRAME = function()
	if seen == 0 and #trucks() > 0 then
		seen = now()
	end
end
advance(TruckEvent.SpawnIntervalMax + 1, 0.25)
check(seen >= TruckEvent.SpawnIntervalMin and seen <= TruckEvent.SpawnIntervalMax + 1.5, `G2 l'horaire marche hors de Studio (camion à {seen} s)`)
ON_FRAME = nil
-- Le lancement admin en ligne est voulu (AdminWorldEventsOnline allumé, posé par pre.prod) : le crochet est écouté,
-- un camion en zone 3 remplace celui de l'horaire et l'attribut est effacé.
Workspace:SetAttribute("TruckSpawnNow", 3)
flush()
advance(1)
local hooked = currentTruck()
check(hooked ~= nil and hooked:GetAttribute("Zone") == 3 and Workspace:GetAttribute("TruckSpawnNow") == nil, "G1 TruckSpawnNow écouté en ligne : un camion en zone 3, attribut effacé")
check(not logHas("[TruckEventService] camion n°"), "G3 pas de lignes d'aide au test hors de Studio")
check(not logHas("[Contrat]"), "G4 (le ContractChecker ne tourne qu'en Studio)")

summary("scénario hors Studio")
