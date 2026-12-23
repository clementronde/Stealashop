--!nocheck
section("Map longue : l'impact suit la Config")
-- 2,34 + 0,7 + 0,55 = 3,59 s ; fin à + 2,35 = 5,94 s
playTo(2, 3.5)
check(ui("Scene.Banner.FaceIncoming").Visible and not ui("Scene.Banner.FaceCrash").Visible, "3,5 s : le camion n'est pas encore tombé")
advance(3.65 - age())
check(ui("Scene.Banner.FaceCrash").Visible, "3,65 s : TRUCK CRASH!")
advance(5.9 - age())
check(Scene.IsPlaying(), "5,9 s : encore en scène")
advance(0.1)
check(not Scene.IsPlaying() and leftovers() == "", "6 s : finie, tout est rendu")

section("Départ normal : annoncé une seconde avant, jamais la nuit")
Workspace:SetAttribute("TruckSpawnNow", "Leave")
flush()
local night = serverModule("NightCycleService")
local announcedAt, placedAt
Workspace:GetAttributeChangedSignal("TruckZone"):Connect(function()
	if Workspace:GetAttribute("TruckZone") then announcedAt = announcedAt or now() end
end)
CollectionService:GetInstanceAddedSignal("EventTruck"):Connect(function() placedAt = placedAt or now() end)
FRAME = 1 / 10
advance(12 * 60 + 5)
check(announcedAt ~= nil and placedAt ~= nil and placedAt - announcedAt >= 0.99 and placedAt - announcedAt <= 1.25, `posé {string.format("%.2f", (placedAt or 0) - (announcedAt or 0))} s après l'annonce`)
Workspace:SetAttribute("TruckSpawnNow", "Leave")
flush()
announcedAt, placedAt = nil, nil
while announcedAt == nil do advance(0.1) end
night._set("Warning", 60)
advance(3)
check(currentTruck() == nil and Workspace:GetAttribute("TruckZone") == nil, "l'alerte commence pendant l'annonce : pas de camion, attributs retirés")
night._set("Night", 60)
advance(30)
check(currentTruck() == nil, "rien la nuit")
night._set("Day", 900)
advance(40)
check(currentTruck() ~= nil, "il vient le jour suivant, sans attendre un nouveau tirage")
