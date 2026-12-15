--!nocheck
-- Banc lockshoprange (audit du 15/12 : LockShop relancé par script depuis le couloir). SCENARIO (posé par run.sh) :
--   on   Features.LockShopServerRange allumé (…Dev coupé : le faux Roblox n'est pas le jeu DEV) ;
--   off  coupé : exactement comme avant (aucun contrôle du personnage ni de la distance).
-- Attentes en littéraux : verrou de 30 s (Lock.BaseDuration, Curtain niveau 0), achat de 600 s (Lock 10 min). Porte du gabarit
-- d'a32 : vitre PlotDoor/Window à z local −39,5 (Leaf_L/Glass en x −3, y 4,1) ; « 5 studs » = z −44,5, « 40 studs » = z −79,5 ;
-- bouton au sol LockButton posé au fond de la boutique (x 20, z 30 : à plus de 70 studs de la porte).
-- Régressions attrapées : verrou armé de loin ou mort ; refus à 5 studs (portée trop courte, mauvaise pièce mesurée) ; bouton au
-- sol refusé quand il est loin de la porte ; achat LockFor soumis à la distance ; contrôle actif coupé.

local FEATURES = "shared/Config/Features.luau"
local function setFeature(name, value, optional)
	local text, n = string.gsub(SOURCES[FEATURES], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1 or (optional and n == 0), `Features.{name} introuvable ({n})`)
	SOURCES[FEATURES] = text
end
local ON = SCENARIO == "on"
setFeature("ShopLock", true)
setFeature("ShopLockFloorButton", true)
setFeature("ShopLockFloorButtonDev", false)
setFeature("LockNoCooldown", false)
setFeature("LockNoCooldownDev", false)
-- Facultatifs : absents d'un arbre d'avant le correctif (le banc doit alors rougir en « on », pas s'arrêter).
setFeature("LockShopServerRange", ON, true)
setFeature("LockShopServerRangeDev", false, true)

SOURCES["stub/TelemetryService"] = [==[
local TelemetryService = {}
function TelemetryService.LogEconomy() end
function TelemetryService.LogEvent() end
return TelemetryService
]==]
moduleScript(SERVICES, "TelemetryService", "stub/TelemetryService")
moduleScript(SERVICES, "SkillTreeService", "server/Services/SkillTreeService.luau")

-- Point local (x, y, z) d'une boutique (pivot au sol, avant vers −Z local).
local function at(shopModel, x, y, z)
	return (shopModel.PrimaryPart.CFrame * CFrame.new(0, -0.15, 0)) * Vector3.new(x, y, z)
end
local function addButton(shopModel)
	local button = make("Part", { Name = "LockButton", Anchored = true, CanCollide = false, Size = Vector3.new(4, 0.3, 4), CFrame = CFrame.new(at(shopModel, 20, 0.3, 30)) }, shopModel)
	local gui = make("BillboardGui", { Name = "Timer" }, button)
	make("TextLabel", { Name = "Label", Text = "LOCK" }, gui)
	return button
end

startServer()
local SkillTreeService = serverModule("SkillTreeService")
local ada = join("Ada", newProfile())
local bob = join("Bob", newProfile())
local cid = join("Cid", newProfile())
local dan = join("Dan", newProfile())
local eve = join("Eve", newProfile())
advance(1.2)
local shops = {}
for _, p in { ada, bob, cid, dan, eve } do
	shops[p] = shopOf(p)
end
local danButton = addButton(shops[dan])
addButton(shops[eve])
flush()

local function serverNow()
	return Workspace:GetServerTimeNow()
end
local function lockLeft(player)
	local u = shops[player]:GetAttribute("LockedUntil")
	return if type(u) == "number" then u - serverNow() else 0
end
local function lockShop(player)
	fireAs(player, "LockShop")
	flush()
end
local function place(player, x, z)
	moveTo(player, at(shops[player], x, 3, z))
	flush()
end
local function glassDistance(player)
	return (rootOf(player).Position - at(shops[player], -3, 4.1, -39.5)).Magnitude
end

section(`configuration (passe {SCENARIO})`)
check(shops[ada] and shops[bob] and shops[cid] and shops[dan] and shops[eve], "cinq boutiques données")
check(shops[ada] ~= shops[bob] and shops[dan] ~= shops[eve], "boutiques distinctes")
check(lockLeft(ada) == 0 and lockLeft(bob) == 0, "aucun verrou au départ")

section("Ada à 5 studs de sa porte : armé")
place(ada, 0, -44.5)
check(glassDistance(ada) < 7, `Ada près de la vitre ({glassDistance(ada)} studs)`)
lockShop(ada)
check(math.abs(lockLeft(ada) - 30) < 0.2, `verrou de 30 s (trouvé {lockLeft(ada)})`)

section("Bob à 40 studs de sa porte")
place(bob, 0, -79.5)
check(glassDistance(bob) > 39, `Bob loin de la vitre ({glassDistance(bob)} studs)`)
local bobNotes = #notifies(bob)
lockShop(bob)
if ON then
	check(lockLeft(bob) == 0, `refusé (verrou trouvé : {lockLeft(bob)} s)`)
	check(#notifies(bob) == bobNotes, "refus silencieux")
	check(bob:GetAttribute("LockReadyAt") == nil, "aucune recharge posée")
	advance(1)
	place(bob, 0, -44.5)
	lockShop(bob)
	check(math.abs(lockLeft(bob) - 30) < 0.2, `revenu à 5 studs : verrou de 30 s (trouvé {lockLeft(bob)})`)
else
	check(math.abs(lockLeft(bob) - 30) < 0.2, `coupé : verrou de 30 s comme avant (trouvé {lockLeft(bob)})`)
end

section("Cid mort devant sa porte")
place(cid, 0, -44.5)
kill(cid)
flush()
lockShop(cid)
if ON then
	check(lockLeft(cid) == 0, `mort : refusé (verrou trouvé : {lockLeft(cid)} s)`)
	advance(1)
	spawnCharacter(cid, at(shops[cid], 0, 3, -44.5))
	flush()
	lockShop(cid)
	check(math.abs(lockLeft(cid) - 30) < 0.2, `réapparu devant la porte : verrou de 30 s (trouvé {lockLeft(cid)})`)
else
	check(math.abs(lockLeft(cid) - 30) < 0.2, `coupé : mort, verrou de 30 s comme avant (trouvé {lockLeft(cid)})`)
end

section("bouton au sol, loin de la porte")
place(dan, 20, 30)
check(glassDistance(dan) > 60, `Dan au fond, loin de la vitre ({glassDistance(dan)} studs)`)
danButton.Touched:Fire(rootOf(dan))
flush()
check(math.abs(lockLeft(dan) - 30) < 0.2, `contact du bouton : verrou de 30 s (trouvé {lockLeft(dan)})`)
place(eve, 20, 30)
lockShop(eve)
check(math.abs(lockLeft(eve) - 30) < 0.2, `LockShop debout sur son bouton : verrou de 30 s (trouvé {lockLeft(eve)})`)

section("achat Lock 10 min (LockFor) de loin")
place(ada, 0, -79.5)
local before = lockLeft(ada)
check(before > 20 and before <= 30.01, `verrou d'Ada encore en cours ({before} s)`)
local ok, why = SkillTreeService.LockFor(ada, 600)
check(ok == true, `LockFor accepté loin de la porte ({tostring(why)})`)
check(math.abs(lockLeft(ada) - (before + 600)) < 0.2, `verrou prolongé de 600 s (avant {before}, reste {lockLeft(ada)})`)

section("sortie")
check(not logHas("mal formé", "WARN"), "aucun envoi de remote mal formé")
check(not logHas("tick :", "WARN"), "aucune erreur dans les boucles des services")
summary(`scénario {SCENARIO}`)
