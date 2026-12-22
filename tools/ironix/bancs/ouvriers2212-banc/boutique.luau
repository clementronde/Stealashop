--!nocheck
-- Banc ouvriers2212, côté serveur, porte de la boutique d'un joueur (faux Roblox d'a32, comme vitreferme ; vrais
-- PvPService, WindowService, PlotService…). Porte refaite 30 s après la casse (10 + 20, contrôlé par vitreferme) : ouvriers
-- annoncés à 25 s. Boutique verrouillée (ancienne attente) : la porte attend, les ouvriers aussi.
local FEATURES = "shared/Config/Features.luau"
local ON = SCENARIO ~= "boutiquecoupe"
local function setFeature(name, value)
	local text, n = string.gsub(SOURCES[FEATURES], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1, `Features.{name} introuvable ({n})`)
	SOURCES[FEATURES] = text
end
for _, name in { "ShopGlassExitThrough", "ShopGlassExitThroughDev", "ShopLock", "ShopGlassRebuildWithInside", "ShopGlassRebuildWithInsideDev" } do
	setFeature(name, true)
end
setFeature("WindowRepairWorkers", ON)
setFeature("WindowRepairWorkersDev", ON)
startServer()
local function serverNow()
	return Workspace:GetServerTimeNow()
end
local ada = join("Ada", victimProfile())
local bob = join("Bob", newProfile())
advance(1.2)
local shop = shopOf(ada)
local S = refsOfShop(shop)
local doorId = windowIdOf(shop)
local function repairAt()
	return shop:GetAttribute("WindowRepairAt")
end
local function close(a, b)
	return type(a) == "number" and math.abs(a - b) <= 0.15
end
section(SCENARIO .. " : porte cassée, refaite à son heure avec un intrus dedans")
check(breakDoor(bob, shop), "B1 Bob casse la porte d'Ada")
local t0 = serverNow()
check(repairAt() == nil, "B2 rien d'annoncé à la casse")
moveTo(bob, S.center)
advance(t0 + 24.6 - serverNow(), 0.1)
check(repairAt() == nil, "B3 rien à 24,6 s")
local place = rootOf(bob).Position
advance(t0 + 25.3 - serverNow(), 0.1)
check(if ON then close(repairAt(), t0 + 25) else repairAt() == nil, "B4 ouvriers à 25 s")
advance(t0 + 29.7 - serverNow(), 0.1)
check(WindowService.IsBroken(doorId), "B5 porte encore ouverte à 29,7 s (temps du vol inchangé)")
advance(t0 + 30.3 - serverNow(), 0.1)
check(not WindowService.IsBroken(doorId), "B6 porte refaite à 30,3 s")
check(if ON then close(repairAt(), t0 + 25) else repairAt() == nil, "B7 pas de 2e scène à la fermeture")
check((rootOf(bob).Position - place).Magnitude < 0.01, "B8 Bob, dedans, n'est ni poussé ni déplacé")

section(SCENARIO .. " : refaite tout de suite (verrou, bot parti), puis recassée")
moveTo(bob, S.outside)
advance(2)
check(breakDoor(bob, shop), "V1 recassée")
check(repairAt() == nil, "V2 une nouvelle casse retire l'heure (arrêt net des ouvriers)")
advance(3, 0.1)
local now = serverNow()
check(WindowService.Rebuild(doorId), "V3 refaite à 3 s")
check(if ON then close(repairAt(), now) else repairAt() == nil, "V4 ouvriers à cet instant")
advance(1, 0.1)
check(breakDoor(bob, shop) and repairAt() == nil, "V5 recassée pendant les ouvriers : heure retirée")

section(SCENARIO .. " : boutique verrouillée avec un intrus, la porte attend")
t0 = serverNow()
moveTo(bob, S.center)
shop:SetAttribute("LockedUntil", serverNow() + 300)
advance(t0 + 34 - serverNow(), 0.1)
check(WindowService.IsBroken(doorId) and repairAt() == nil, "G1 à 34 s : porte encore cassée, pas d'ouvriers pour rien")
shop:SetAttribute("LockedUntil", nil)
now = serverNow()
advance(0.6)
check(not WindowService.IsBroken(doorId), "G2 verrou fini : porte refaite")
check(if ON then type(repairAt()) == "number" and repairAt() >= now and repairAt() <= now + 0.6 else repairAt() == nil, "G3 ouvriers à ce moment")
check(not logHas("tick :", "WARN"), "aucune erreur dans les boucles des services")
summary(`scénario {SCENARIO}`)
