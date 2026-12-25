--!nocheck
-- Le coffre qui vient tout seul, scène allumée ou coupée (VAULT = false). HEURE : la seconde de sa pose, comparée par run.sh à celle du service d'avant (même tirage).
local posed, said
FRAME = 0.1
CollectionService:GetInstanceAddedSignal("FortuneVault"):Connect(function() posed = posed or now() end)
Workspace:GetAttributeChangedSignal("VaultPosition"):Connect(function() if Workspace:GetAttribute("VaultPosition") then said = said or now() end end)
while posed == nil and now() < 3700 do advance(10) end
print(`HEURE {posed}`)
check(posed ~= nil and posed >= 2400 and posed <= 3601, `première vitrine entre 40 et 60 min ({posed})`)
if AVANT then return end
check(said ~= nil and posed - said >= 0.99 and posed - said <= 1.25, `annoncée une seconde avant ({posed and said and posed - said})`)
local service = serverModule("NightCycleService")
-- Pendant l'annonce suivante, un camion arrive : elle attend qu'il parte, puis est annoncée de nouveau.
FT.Stop()
posed, said = nil, nil
while said == nil and now() < 7600 do advance(0.5) end
check(said ~= nil and posed == nil, "deuxième annonce")
local truck = make("Model", { Name = "EventTruck" }, Workspace)
addTag(truck, "EventTruck")
advance(1.5)
check(posed == nil and noAttrs(), "un camion arrive pendant l'annonce : pas de vitrine, attributs retirés")
advance(60)
check(posed == nil and noAttrs(), "… elle attend tant qu'il est là")
truck:Destroy()
said = nil
advance(1.5)
if VAULT == false then
	check(posed ~= nil and posed == said, "parti, scène coupée : elle vient tout de suite, comme avant")
else
	check(posed ~= nil and said ~= nil and posed - said >= 0.99, "parti : annoncée de nouveau, puis là une seconde après")
end
-- L'alerte de la nuit pendant l'annonce.
FT.Stop()
posed, said = nil, nil
while said == nil and now() < 15000 do advance(0.5) end
check(said ~= nil and posed == nil, "troisième annonce")
service._set("Warning", 30)
advance(1.5)
check(posed == nil and noAttrs(), "l'alerte de la nuit commence : elle ne vient pas")
service._set("Night", 60)
advance(20)
service._set("Day")
advance(20)
check(posed == nil and noAttrs(), "aube : elle attend encore")
advance(15)
check(posed ~= nil, "30 s après l'aube : elle vient")
advance(182)
check(coffre() == nil and noAttrs(), "pas cassée en 180 s : refermée, attributs retirés")
