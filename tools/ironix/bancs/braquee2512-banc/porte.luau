--!nocheck
-- Banc braquee2512, point 4 (Clément 25/12 : « la réparation ne commence que quand la boutique est vidée de tous les voleurs » ;
-- Features.RepairWhenEmpty). Attendus en littéraux : ouvriers au plus tôt 25 s après la casse, 5 s de travail, porte à 30 s ;
-- joueur immobile dedans : ouvriers à 85 s, porte à 90 s. SCENARIO « porte », « portecoupe » (réparation à l'heure, comme avant).
local FEATURES = "shared/Config/Features.luau"
local ON = SCENARIO ~= "portecoupe"
local function setFeature(name, value)
	local text, n = string.gsub(SOURCES[FEATURES], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1, `Features.{name} introuvable ({n})`)
	SOURCES[FEATURES] = text
end
for _, name in { "ShopGlassExitThrough", "ShopGlassExitThroughDev", "ShopLock", "ShopGlassRebuildWithInside", "ShopGlassRebuildWithInsideDev", "WindowRepairWorkers", "WindowRepairWorkersDev" } do
	setFeature(name, true)
end
setFeature("RepairWhenEmpty", ON)
setFeature("RepairWhenEmptyDev", ON)
startServer()
local function serverNow()
	return Workspace:GetServerTimeNow()
end
local ada, bob, cy = join("Ada", victimProfile()), join("Bob", newProfile()), join("Cy", newProfile())
advance(1.2)
local shop = shopOf(ada)
local S = refsOfShop(shop)
local doorId = windowIdOf(shop)
local street = S.outside + S.front * 20
local function workersAt()
	return shop:GetAttribute("WindowRepairAt")
end
local function broken()
	return WindowService.IsBroken(doorId)
end
local function close(a, b, eps)
	return type(a) == "number" and math.abs(a - b) <= (eps or 0.3)
end
local t0 = 0
local function at(t)
	advance(t0 + t - serverNow(), 0.1)
end
local function smash()
	moveTo(cy, street)
	assert(breakDoor(bob, shop), "porte cassée")
	t0 = serverNow()
	advance(0.2)
end

section("un voleur reste dedans")
smash()
check(workersAt() == nil, "rien d'annoncé à la casse")
moveTo(bob, S.center)
at(25.6)
check((workersAt() ~= nil) == not ON, if ON then "à 25,6 s, il est dedans : pas d'ouvriers" else "coupé : ouvriers à 25 s, même avec lui dedans")
at(30.6)
check(broken() == ON, if ON then "à 30,6 s : porte toujours ouverte" else "coupé : porte refaite à 30 s")
if not ON then
	check(not logHas("tick :", "WARN"), "aucune erreur dans les boucles des services")
	summary(`scénario {SCENARIO}`)
	return
end
moveTo(bob, street)
local out = serverNow()
advance(0.6, 0.1)
local started = workersAt()
check(close(started, out), "sorti : les ouvriers commencent tout de suite")
advance(out + 4.6 - serverNow(), 0.1)
check(broken(), "4,6 s après : ils travaillent encore, porte ouverte")
advance(out + 5.7 - serverNow(), 0.1)
check(not broken() and workersAt() == started, "ils ont fini : la porte est là, une seule scène")
check(shop:GetAttribute("StealOpen") == nil, "fenêtre de vol fermée")

section("un voleur entre pendant la réparation")
smash()
moveTo(bob, street)
at(25.5)
check(close(workersAt(), t0 + 25), "boutique vide : ouvriers à 25 s, comme avant")
at(27.5)
moveTo(cy, S.center)
advance(0.5, 0.1)
check(workersAt() == nil and broken(), "Cy entre : ils s'en vont")
at(33)
check(broken() and workersAt() == nil, "la porte attend")
moveTo(cy, street)
out = serverNow()
advance(4.6, 0.1)
check(close(workersAt(), out) and broken(), "Cy sorti : tout recommence, 5 s entières")
advance(1.1, 0.1)
check(not broken(), "puis la porte revient")

section("vide depuis longtemps : à l'heure d'avant")
smash()
moveTo(bob, street)
at(29.6)
check(broken(), "pas avant 30 s")
at(30.4)
check(not broken(), "à 30 s")

section("joueur immobile dedans : pas de blocage sans fin, et il peut sortir")
smash()
moveTo(bob, S.center)
at(84.6)
check(broken() and workersAt() == nil, "à 84,6 s : on l'attend encore")
at(85.8)
check(close(workersAt(), t0 + 85, 0.5), "à 85 s : ouvriers quand même")
local place = rootOf(bob).Position
at(91)
check(not broken(), "à 90 s : porte refaite")
check((rootOf(bob).Position - place).Magnitude < 0.01, "ni poussé, ni sorti de force")
check(sharedModule("ShopGlassExit").LetsWalkOut(shop, serverNow()), "la vitre le laisse sortir à pied")
check(shop:GetAttribute("StealOpen") == true, "il peut encore voler et repartir avec l'objet, comme avant")
moveTo(bob, street)
advance(0.5, 0.1)
check(shop:GetAttribute("StealOpen") == nil, "sorti : c'est fini")

section("boutique verrouillée, porte cassée, voleur dedans : jamais refermée sur lui")
smash()
moveTo(bob, S.center)
at(20)
shop:SetAttribute("LockedUntil", serverNow() + 300)
at(120)
check(broken() and workersAt() == nil, "à 120 s : la porte attend toujours")
shop:SetAttribute("LockedUntil", nil)
moveTo(bob, street)
advance(6.2, 0.1)
check(not broken(), "sorti : réparée")

section("porte refermée d'un coup (verrou)")
smash()
moveTo(bob, S.center)
advance(1)
check(WindowService.Rebuild(doorId) and workersAt() == nil, "un voleur enfermé dedans : pas d'ouvriers")
moveTo(bob, street)
advance(1)
smash()
moveTo(bob, street)
advance(1)
check(WindowService.Rebuild(doorId) and close(workersAt(), serverNow(), 0.1), "boutique vide : ouvriers à cet instant, comme avant")

section("le voleur frappé est mis dehors : porte réparée tout de suite, comme avant")
advance(1)
smash()
moveTo(bob, S.center)
moveTo(cy, S.center + Vector3.new(4, 0, 0))
advance(0.5)
check(PvPService.KickOut(shop, bob, "banc") and broken(), "Bob dehors, Cy encore dedans : la porte attend")
moveTo(cy, street)
advance(0.5, 0.1)
check(not broken(), "Cy dehors : réparée")
check(not logHas("tick :", "WARN"), "aucune erreur dans les boucles des services")
summary(`scénario {SCENARIO}`)
