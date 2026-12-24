--!nocheck
-- Banc mesures2412, partie couloir : vrais StoreHeistService, CarryService, GuardService, BatService, WindowService, TelemetryService,
-- Telemetry/Quit et Telemetry/Friction (faux Roblox d'a202). Attentes en littéraux.
FULL = {} -- [joueur] = inventaire plein
SOURCES["stub/DisplayServiceMesures"] = [[
return { HasInventoryRoom = function(player) return FULL[player] ~= true end, OnCashOut = function() return function() end end }
]]
moduleScript(SERVICES, "DisplayService", "stub/DisplayServiceMesures")
SOURCES["stub/PvPServiceMesures"] = [[ return { OnTheftEnded = function() return function() end end, OnTheftStarted = function() return function() end end } ]]
moduleScript(SERVICES, "PvPService", "stub/PvPServiceMesures")
SOURCES["stub/ShopServiceMesures"] = [[ return { OnPurchase = function() return function() end end } ]]
moduleScript(SERVICES, "ShopService", "stub/ShopServiceMesures")
brancheMesures()
STORE_C = buildStore("STORE_Z2_Bijouterie", 2, 165, 1)
for zone, x in { 27, 120 } do
	local arche = make("Part", { Name = "Gate" .. zone, Anchored = true, CFrame = CFrame.new(x, 5, 0), Size = Vector3.new(1, 10, 60) }, MAP)
	arche:SetAttribute("Zone", zone)
	addTag(arche, "ZoneGate")
end
completeCorps()
startAll(true)
local Guards = serverModule("GuardService")
local A = player("Alice", Vector3.new(40, 3, 50))
local B = player("Bob", Vector3.new(100, 3, 2))
flush()
advance(1)
if DIAG then for _, l in LOG do if l.kind == "WARN" then print(l.text) end end end

local function payload(zone, store)
	return { Kind = "NPCItem", ItemId = "Z1_ChocolatDeDubai", Rarity = "Common", Zone = zone, StoreId = store, SlotId = store .. "/01", Luck = 1 }
end

section("sac plein : colis pas ouvert, objet pas repris")
local shelf = Heist.AddEventShelf({ Id = "Truck_Mesures", Zone = 1, Spots = { { CFrame = CFrame.new(40, 0.5, 44), Rarity = "Common" } }, Lifetime = 600 })
flush()
moveTo(A, Vector3.new(40, 3, 47), Vector3.new(0, 0, -1))
advance(1)
FULL[A] = true
local depuis = #ENVOIS
fireOpen(A, "Truck_Mesures/01")
check(#notifiesSince("Your inventory is full: make room before opening a box.", 0, A) == 1, "le message du jeu part toujours")
attendu("Blocked", A, depuis, "Blocked (Reason - BagFull, Zone - 1, Cohort - Back) = 1", "ouverture refusée : un envoi pour le début et la fin du maintien")
local dropId = Carry.PlaceItemDrop(payload(1, "Truck_ItemRain"), Vector3.new(100, 0, 0), 60)
FULL[B] = true
depuis = #ENVOIS
local function ramasse(p)
	fireAs(p, "GrabDropped", dropId, "Begin")
	advance(BatCfg.DroppedGrabTime + 0.05)
	fireAs(p, "GrabDropped", dropId, "End")
	flush()
end
ramasse(B)
check(not Carry.IsCarrying(B), "objet au sol pas ramassé")
attendu("Blocked", B, depuis, "Blocked (Reason - BagFull, Zone - 1, Cohort - Back) = 1", "objet au sol refusé : un envoi")
FULL[B] = nil
depuis = #ENVOIS
advance(3.1)
ramasse(B)
check(Carry.IsCarrying(B), "de la place : ramassé")
advance(1)
Carry.Fail(B, "InventoryFull")
flush()
attendu("Blocked", B, depuis, "", "rangement refusé dans la même minute : gardé pour l'envoi suivant")
advance(61)
Carry.StartCarry(B, payload(1, "STORE_Z1_Superette"))
advance(1)
Carry.Fail(B, "InventoryFull")
flush()
attendu("Blocked", B, depuis, "Blocked (Reason - BagFull, Zone - 1, Cohort - Back) = 3", "la minute d'après : la fin du maintien, le rangement et celui-ci")

section("objet perdu : coup de batte, mort")
depuis = #ENVOIS
moveTo(B, Vector3.new(100, 3, 2))
Carry.StartCarry(B, payload(1, "Truck_Mesures"))
advance(3)
moveTo(A, Vector3.new(95, 3, 2), Vector3.new(1, 0, 0))
equipBat(A)
fireAs(A, "SwingBat")
advance(0.5)
check(not Carry.IsCarrying(B), "coup porté, objet lâché")
attendu("GaveUp", B, depuis, "GaveUp (What - LootBat, Zone - 1, Cohort - Back) = 3", "perdu sur un coup après 3 s")
check(#envois("BatBoxKnockdown", A, depuis) == 1, "BatBoxKnockdown, la mesure d'avant, part toujours")
advance(5)
depuis = #ENVOIS
moveTo(B, Vector3.new(100, 3, -12))
Carry.StartCarry(B, payload(1, "Truck_Mesures"))
advance(2)
Carry.Fail(B, "Died")
flush()
attendu("GaveUp", B, depuis, "GaveUp (What - LootDied, Zone - 1, Cohort - Back) = 2", "perdu en mourant")
depuis = #ENVOIS
Carry.StartCarry(B, payload(1, "Truck_Mesures"))
advance(2)
Carry.Consume(B)
flush()
attendu("GaveUp", B, depuis, "", "rangé : rien de perdu")

section("attrapé par un vigile : vitesse sous celle du panneau")
local function attrape(store, zone, vitesse)
	advance(61)
	PROFILES[B].Stats.Speed = vitesse
	serverModule("StatsService").Refresh(B)
	flush()
	check((B:GetAttribute("ShownSpeed") or 0) >= vitesse, `Speed affichée posée ({tostring(B:GetAttribute("ShownSpeed"))})`)
	assert(breakHard(B, store), "vitrine pas cassée")
	advance(1.5)
	local n = 1
	while boxAt(store, n) == nil and n < 10 do n += 1 end
	openBox(B, store, n, 1)
	waitFor(function() return Carry.IsCarrying(B) or (itemAt(store, n) ~= nil and itemAt(store, n):GetAttribute("Landed") ~= false) end, 60)
	advance(0.5)
	assert(Carry.IsCarrying(B) or takeItem(B, store, n), "objet pas pris")
	depuis = #ENVOIS
	moveTo(B, Vector3.new(store:GetPivot().Position.X, 3, 0))
	waitFor(function() return not Carry.IsCarrying(B) end, 30)
	flush()
	check(#envois("GuardCatch", B, depuis) == 1, `attrapé en zone {zone} (GuardCatch, la mesure d'avant)`)
end
attrape(STORE_C, 2, 0)
attendu("Blocked", B, depuis, "Blocked (Reason - SpeedTooLow, Zone - 2, Cohort - Back) = 1", "Speed 0 en zone 2")
local perdu = envois("GaveUp", B, depuis)
check(#perdu == (if ALLUME then 1 else 0) and (not ALLUME or perdu[1].a == "What - LootCaught" and perdu[1].b == "Zone - 2"), `objet perdu en étant attrapé ({liste(perdu)})`)
advance(5)
attrape(STORE_C, 2, 1e9)
attendu("Blocked", B, depuis, "", "assez rapide pour la zone 2 : pas un blocage")
check(#envois("GaveUp", B, depuis) == (if ALLUME then 1 else 0), "mais l'objet est perdu")
check(not logHas("Friction :", "WARN"), "aucune erreur dans le relevé")
depose()
summary("couloir")
