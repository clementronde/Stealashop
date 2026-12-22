--!nocheck
-- Partie « sol » de debut2212 (L-977 point 1) : UnboxService.PlaceLocked, vrai service, harnais de clicpose (AutoFloorPlace allumé).
advance(1000)
startServer()
local ada = join("Ada", newProfile())
local bob = join("Bob", newProfile())
advance(1.5)
local Unbox = serverModule("UnboxService")
local function shopPoint(player, lx, lz)
	return refsOfShop(shopOf(player)).origin * Vector3.new(lx, 0.3, lz)
end
local function now()
	return (Workspace or game:GetService("Workspace")):GetServerTimeNow()
end
local function gift(player, uid, lock)
	dataOf(player).Items[uid] = { Id = "Z3_Smartphone", Source = "NPC", At = 0, Zone = 3, AntiTheft = true, UnlockAt = now() + lock }
	return dataOf(player).Items[uid]
end
local PLACED = {}
Unbox.OnItemPlaced(function(player, uid)
	table.insert(PLACED, player.Name .. ":" .. uid)
end)

section("1. hors de sa boutique : rien, sans message")
local g1 = gift(ada, "g1", 180)
local promis = g1.UnlockAt
for nom, ou in { ["devant sa boutique"] = shopPoint(ada, 0, 45), couloir = CORRIDOR, ["boutique de Bob"] = shopPoint(bob, 0, 0) } do
	moveTo(ada, ou + Vector3.new(0, 3, 0))
	advance(0.05)
	check(Unbox.PlaceLocked(ada, "g1") == false and g1.Spot == nil and floorItemOf(ada, "g1") == nil, `{nom} : pas posé`)
end
check(#notifies(ada, "Put your item down inside your own shop.") == 0, "aucun message au joueur")

section("2. dans sa boutique : posé, heure promise gardée, compte à rebours")
standNear(ada, shopPoint(ada, 0, -20))
advance(0.05)
check(Unbox.PlaceLocked(ada, "g1") == true, "posé")
flush()
local model = floorItemOf(ada, "g1")
check(g1.Spot ~= nil and model ~= nil, "au sol de sa boutique")
check(g1.UnlockAt == promis and g1.AntiTheft == true, "UnlockAt du don gardée (180 s, pas les secondes de sa rareté)")
check(model ~= nil and model:GetAttribute("UnlockAt") == promis, "attribut UnlockAt du modèle : le compte à rebours BB_AntiTheft le lit")
check(#PLACED == 0, "OnItemPlaced pas émis : ni mesure, ni crédit Open Now payé dépensé")
local waiting = Unbox.GetWaiting(ada)
check(waiting.g1 == promis, "Open Now le voit (GetWaiting)")
check(Unbox.PlaceLocked(ada, "g1") == false and #PLACED == 0, "déjà posé : rien")

section("3. refus")
check(Unbox.PlaceLocked(ada, "absent") == false, "objet inconnu")
dataOf(ada).Items.libre = { Id = "Z3_Smartphone", Source = "NPC", At = 0, Zone = 3 }
check(Unbox.PlaceLocked(ada, "libre") == false and dataOf(ada).Items.libre.Spot == nil, "objet libre (sans antivol) : jamais posé")

section("4. Open Now : le reste de l'attente, puis reprise")
check(Unbox.SkipWait(ada, "g1", 180) ~= nil and g1.UnlockAt <= now(), "SkipWait de 180 s déverrouille tout de suite")
summary("debut2212 sol")
