--!nocheck
-- Le fourgon de l'horaire (demi-heure pile), scène allumée ou coupée (VAN = false).
local on = VAN ~= false
FRAME = 0.1
local said, posed
Workspace:GetAttributeChangedSignal("VanPosition"):Connect(function() if Workspace:GetAttribute("VanPosition") then said = now() end end)
CollectionService:GetInstanceAddedSignal("ArmoredVan"):Connect(function() posed = now() end)
advance(1798 - now(), 0.5)
check(said == nil and posed == nil and Workspace:GetAttribute("ArmoredVanState") == "Soon", "avant l'heure : annoncé par la bannière, comme avant")
advance(2.6)
if on then
	check(said ~= nil and said >= 1800 and said <= 1800.6 and posed == nil, `à l'heure : sa place est dite ({said})`)
	check(Workspace:GetAttribute("ArmoredVanState") == "Soon" and AV.HoldsTruck(), "la bannière reste, aucun camion ne vient")
	advance(1)
	check(posed ~= nil and posed - said >= 0.99 and posed - said <= 1.15, `parti une seconde après ({posed and posed - said})`)
else
	check(said == nil and posed ~= nil and posed >= 1800 and posed <= 1800.6, `parti à l'heure ({posed})`)
end
check(Workspace:GetAttribute("ArmoredVanState") == "Road", "bannière : en route")
advance(151, 0.5)
check(fourgon() == nil and Workspace:GetAttribute("VanPosition") == nil and Workspace:GetAttribute("VanSpawnedAt") == nil and Workspace:GetAttribute("ArmoredVanState") == nil, "échappé au bout de 150 s, tout est retiré")
if on then
	-- La nuit tombe pendant l'annonce suivante : il attend le jour.
	said, posed = nil, nil
	advance(3598 - now(), 0.5)
	while said == nil and now() < 3602 do advance(0.1) end
	check(said ~= nil and posed == nil, "annonce suivante")
	NIGHT._set("Night", 60)
	advance(1.5)
	check(posed == nil and Workspace:GetAttribute("VanPosition") == nil and Workspace:GetAttribute("ArmoredVanState") == nil and AV.HoldsTruck(), "nuit pendant l'annonce : il ne part pas, attributs retirés, toujours dû")
	said = nil
	advance(58)
	NIGHT._set("Day")
	advance(19)
	check(posed == nil and said == nil, "aube : il attend 20 s, comme avant")
	advance(3)
	check(said ~= nil and posed ~= nil and posed - said >= 0.99, "puis il est annoncé, et part")
	-- Rue ouverte la nuit (DEV) : la nuit ne l'arrête pas.
	AV.Stop()
	Workspace:SetAttribute("NightStreetOpen", true)
	said, posed = nil, nil
	advance(5398 - now(), 0.5)
	while said == nil and now() < 5402 do advance(0.1) end
	NIGHT._set("Night", 60)
	advance(1.5)
	check(posed ~= nil, "rue ouverte la nuit : il part quand même")
end
