--!nocheck
-- Banc vitreferme (Cantin 12/12) : la vitre d'une boutique de joueur se referme même avec quelqu'un dedans.
-- SCENARIO (posé par run.sh) :
--   on          allumé : porte refaite à son heure avec Bob (voleur chargé) et Cy dedans, personne n'est déplacé, Bob garde
--               son objet et le dépose chez lui, Cy, resté dedans, peut encore voler (présentoir, dépôt) ; Dan, arrivé après, ne peut pas et doit recasser la porte ; Bob et Cy, sortis, perdent le droit.
--   reparation  allumé : après l'éjection de Bob par le propriétaire (PvPService.KickOut), la réparation attend toujours
--               que Cy sorte ; la reconstruction à l'heure normale, elle, ne l'attend pas.
--   off         ShopGlassRebuildWithInside coupé : l'ancienne attente (porte cassée tant qu'un intrus est dedans).
--   sansvitre   ShopGlassExitThrough coupé (pas de sortie à pied) : l'ancienne attente, sinon il serait enfermé.
--   verrou      boutique verrouillée (LockedUntil, grille) : l'ancienne attente ; verrou fini : porte refaite.
-- Heure de la reconstruction relevée le 12/12 (pas recalculée) : 30 s après la casse (PvP.StealDuration 10 +
-- Balance.Window.RebuildDelay 20 ; les deux valeurs sont contrôlées ci-dessous).

local FEATURES = "shared/Config/Features.luau"
local function setFeature(name, value)
	local text, n = string.gsub(SOURCES[FEATURES], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1, `Features.{name} introuvable ({n})`)
	SOURCES[FEATURES] = text
end

local hasRule = string.find(SOURCES["shared/ShopGlassExit.luau"] or "", "function ShopGlassExit.RebuildWithInside", 1, true) ~= nil
local on = SCENARIO ~= "off"
setFeature("ShopGlassExitThrough", SCENARIO ~= "sansvitre")
setFeature("ShopGlassExitThroughDev", SCENARIO ~= "sansvitre")
setFeature("ShopLock", true)
if string.find(SOURCES[FEATURES], "\n%s+ShopGlassRebuildWithInside = ") then
	setFeature("ShopGlassRebuildWithInside", on)
	setFeature("ShopGlassRebuildWithInsideDev", on)
end

startServer()
local PvP = sharedModule("Config/PvP")
local Balance = sharedModule("Config/Balance")
check(PvP.StealDuration == 10 and Balance.Window.RebuildDelay == 20, "relevé du 12/12 : porte refaite 30 s après la casse (10 + 20)")
check(hasRule, "Shared/ShopGlassExit.RebuildWithInside présent")
local REBUILD_AT = 30

local function serverNow()
	return Workspace:GetServerTimeNow()
end

local ada = join("Ada", victimProfile())
local bob = join("Bob", newProfile())
local cy = join("Cy", newProfile())
local dan = join("Dan", newProfile())
advance(1.2)
local shop = shopOf(ada)
local S = refsOfShop(shop)
local doorId = windowIdOf(shop)
local index = shop:GetAttribute("PlotIndex")

-- Prise avec ses deux étapes (StealItem "Begin" puis "End").
local function grab(player, slot)
	standBy(player, shop, slot)
	fireAs(player, "StealItem", index, slot, "Begin")
	advance(PvP.StealGrabTime + 0.2)
	fireAs(player, "StealItem", index, slot, "End")
	flush()
	return CarryService.IsCarrying(player)
end
local function positionOf(player)
	return rootOf(player).Position
end
local function stayed(player, before)
	return (positionOf(player) - before).Magnitude < 0.01
end
local function insideShop(player)
	local bounds = shop:FindFirstChild("Bounds")
	local p = bounds.CFrame:PointToObjectSpace(positionOf(player))
	local h = bounds.Size / 2
	return math.abs(p.X) <= h.X and math.abs(p.Y) <= h.Y and math.abs(p.Z) <= h.Z
end
local function glassSolid()
	local window = shop:FindFirstChild("PlotDoor"):FindFirstChild("Window")
	for _, d in window:GetDescendants() do
		if d:IsA("BasePart") and d.Name == "Glass" and d.CanCollide ~= true then
			return false
		end
	end
	return true
end

section(`scénario {SCENARIO} : casse, Bob prend un objet, Cy entre`)
check(breakDoor(bob, shop), "Bob casse la porte d'Ada")
local t0 = serverNow()
check(shop:GetAttribute("StealOpen") == true, "ouverte au vol")

if SCENARIO == "on" then
	check(grab(bob, 1), "Bob prend l'objet du présentoir 1")
	local theft = PvPService.GetTheft(bob)
	local uid = if theft then theft.ItemUid else nil
	moveTo(cy, S.center)
	moveTo(dan, S.outside)
	advance(t0 + REBUILD_AT - 2 - serverNow(), 0.1)
	check(WindowService.IsBroken(doorId), "2 s avant l'heure : toujours cassée")
	local bobAt, cyAt = positionOf(bob), positionOf(cy)
	advance(3, 0.1)
	check(not WindowService.IsBroken(doorId), "à son heure : la porte est refaite, Bob et Cy dedans")
	check(shop:GetAttribute("StealOpen") == true, "fenêtre de vol restée ouverte pour ceux qui sont dedans")
	check(glassSolid(), "verre remis solide (de dehors, on ne passe plus)")
	check(stayed(bob, bobAt) and insideShop(bob), "Bob n'est pas téléporté : toujours dedans")
	check(stayed(cy, cyAt) and insideShop(cy), "Cy n'est pas téléporté : toujours dedans")
	check(#notifies(bob, "The door is fixed") == 0 and #notifies(cy, "The door is fixed") == 0, "pas de message DoorBack")
	check(CarryService.IsCarrying(bob) and PvPService.GetTheft(bob) ~= nil, "Bob porte toujours l'objet volé")
	advance(2, 0.1)
	check(stayed(bob, bobAt) and stayed(cy, cyAt), "2 s plus tard : toujours pas déplacés (sortie porte intacte coupée)")

	section("après la reconstruction : le nouvel arrivant ne vole pas, l'intrus resté dedans oui")
	check(not grab(dan, 4), "Dan, arrivé après la reconstruction, ne peut pas prendre (il doit recasser)")
	check(DataService.Get(ada).Items["v-donut"] ~= nil, "l'objet du présentoir 4 reste à Ada")
	check(grab(cy, 2), "Cy, resté dedans, prend l'objet du présentoir 2 après la reconstruction")
	local cyTheft = PvPService.GetTheft(cy)
	local cyUid = if cyTheft then cyTheft.ItemUid else nil
	runHome(cy, shop)
	check(not CarryService.IsCarrying(cy) and cyUid ~= nil and DataService.Get(cy).Items[cyUid] ~= nil and DataService.Get(ada).Items[cyUid] == nil, "Cy sort à travers la vitre et dépose chez lui")

	section("Bob sort avec l'objet et le dépose chez lui")
	runHome(bob, shop)
	check(not CarryService.IsCarrying(bob), "Bob a déposé")
	check(uid ~= nil and DataService.Get(bob).Items[uid] ~= nil and DataService.Get(ada).Items[uid] == nil, "l'objet est à Bob (même uid), plus à Ada")
	check(not grab(bob, 3), "Bob, sorti de la boutique, ne peut plus prendre (il doit recasser)")
	check(not grab(cy, 3), "Cy, sorti aussi, ne peut plus prendre")

	section("Dan, dehors, doit recasser la porte")
	moveTo(dan, S.outside)
	advance(0.5)
	check(not WindowService.IsBroken(doorId) and not insideShop(dan), "Dan dehors, porte intacte")
	check(breakDoor(dan, shop), "Dan recasse la porte")
	check(shop:GetAttribute("StealOpen") == true, "de nouveau ouverte au vol")
	check(grab(cy, 3), "Cy, après la nouvelle casse, peut voler de nouveau")
elseif SCENARIO == "reparation" then
	moveTo(bob, S.center + Vector3.new(4, 0, 0))
	moveTo(cy, S.center)
	advance(1)
	check(PvPService.KickOut(shop, bob, "banc vitreferme"), "Bob éjecté (comme après un coup du propriétaire)")
	check(not insideShop(bob), "Bob sorti devant la porte")
	advance(2, 0.1)
	check(WindowService.IsBroken(doorId), "Cy encore dedans : la réparation après l'éjection l'attend (comme avant)")
	local cyAt = positionOf(cy)
	advance(t0 + REBUILD_AT + 1 - serverNow(), 0.1)
	check(not WindowService.IsBroken(doorId), "à l'heure normale : refaite avec Cy dedans")
	check(stayed(cy, cyAt) and insideShop(cy), "Cy n'est pas téléporté")
else
	moveTo(bob, S.center + Vector3.new(4, 0, 0))
	moveTo(cy, S.center)
	if SCENARIO == "verrou" then
		shop:SetAttribute("LockedUntil", serverNow() + 300)
	end
	advance(t0 + REBUILD_AT + 2 - serverNow(), 0.1)
	check(WindowService.IsBroken(doorId) and shop:GetAttribute("StealOpen") == true, "après l'heure : toujours cassée, Bob et Cy dedans (ancienne attente)")
	advance(30, 0.5)
	check(WindowService.IsBroken(doorId), "60 s après la casse : toujours cassée (pas de limite)")
	if SCENARIO == "verrou" then
		local cyAt = positionOf(cy)
		shop:SetAttribute("LockedUntil", nil)
		advance(0.6)
		check(not WindowService.IsBroken(doorId), "verrou fini : porte refaite, Cy encore dedans")
		check(stayed(cy, cyAt), "Cy n'est pas téléporté (sortie à pied)")
	else
		moveTo(bob, S.outside)
		moveTo(cy, S.outside + Vector3.new(4, 0, 0))
		advance(0.6)
		check(not WindowService.IsBroken(doorId), "boutique vide : porte refaite")
	end
end

section("sortie")
check(not logHas("tick :", "WARN"), "aucune erreur dans les boucles des services")
summary(`scénario {SCENARIO}`)
