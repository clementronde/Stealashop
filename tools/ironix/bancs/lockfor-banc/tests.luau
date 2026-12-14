--!nocheck
-- Banc lockfor (14/12, L-901, produit Robux « Lock 10 min » : SkillTreeService.LockFor(player, 600) au reçu d'achat).
-- SCENARIO (posé par run.sh) :
--   on          Features.ShopLock allumé ; LongLockFactor, LockNoGap et LockPlusFive coupés ; Bob a la Curtain niveau 1 ;
--   verrouoff   Features.ShopLock = false : LockFor renvoie false, aucun attribut posé.
-- Attentes en littéraux : 600 s ajoutées ; verrou normal de 40 s (30 s Lock.BaseDuration + 10 s de VIP bouchonné), recharge de 120 s ; 640 s = 40 + 600.
-- Régressions attrapées : durée mal ajoutée (écrasée au lieu de prolongée, fin comptée depuis le début du verrou en cours) ;
-- recharge (LockReadyAt) posée ; ×2 Long Lock ou bonus VIP appliqués ; yield dans le reçu ; porte cassée laissée ; verrou posé
-- éteint ou sans parcelle ; ancien jeton de fin qui lève le verrou prolongé.

local FEATURES = "shared/Config/Features.luau"
local function setFeature(name, value)
	local text, n = string.gsub(SOURCES[FEATURES], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1, `Features.{name} introuvable ({n})`)
	SOURCES[FEATURES] = text
end
local ON = SCENARIO == "on"
setFeature("ShopLock", ON)
for _, name in { "LongLockFactor", "LockNoGap", "LockPlusFive", "LockNoCooldown", "ShopLockFloorButton" } do
	setFeature(name, false)
	setFeature(name .. "Dev", false)
end
setFeature("LockBrokenDoor", false)
setFeature("LockBrokenDoorDev", false)

SOURCES["stub/TelemetryService"] = [==[
local TelemetryService = {}
function TelemetryService.LogEconomy() end
function TelemetryService.LogEvent() end
return TelemetryService
]==]
SOURCES["stub/MonetizationService"] = [==[
local MonetizationService = {}
function MonetizationService.HasPass(player, key)
	return true -- propriétaire de tout : Long Lock ne doit rien changer à LockFor
end
return MonetizationService
]==]
moduleScript(SERVICES, "TelemetryService", "stub/TelemetryService")
moduleScript(SERVICES, "MonetizationService", "stub/MonetizationService")
moduleScript(SERVICES, "SkillTreeService", "server/Services/SkillTreeService.luau")

startServer()
local SkillTreeService = serverModule("SkillTreeService")
SkillTreeService.GetLockBonus = function()
	return 10 -- bonus VIP : ne doit pas compter sur LockFor
end
local ada = join("Ada", victimProfile())
local bob = join("Bob", newProfile())
for _, p in { ada, bob } do
	giveBat(p)
end
advance(1.2)
startClient(ada)
advance(0.5)
local plot = shopOf(ada)
local id = windowIdOf(plot)
local S = refsOfShop(plot)

local function serverNow()
	return Workspace:GetServerTimeNow()
end
local function lockLeft()
	local u = plot:GetAttribute("LockedUntil")
	return if type(u) == "number" then u - serverNow() else 0
end

-- Appel dans une coroutine : elle doit finir sans avoir cédé (coroutine.resume rend la main sans « suspended » à la fin).
local function callNoYield(player, seconds)
	local co = coroutine.create(function()
		return SkillTreeService.LockFor(player, seconds)
	end)
	local ok, a, b = coroutine.resume(co)
	assert(ok, tostring(a))
	return coroutine.status(co) == "dead", a, b
end

section(`configuration (passe {SCENARIO})`)
check(SkillTreeService.LockFor ~= nil, "SkillTreeService.LockFor existe")

if not ON then
	section("verrou éteint")
	local done, ok, reason = callNoYield(ada, 600)
	check(done, "aucun yield")
	check(ok == false, `false (trouvé {tostring(ok)})`)
	check(type(reason) == "string" and #reason > 0, `raison donnée (« {tostring(reason)} »)`)
	check(plot:GetAttribute("LockedUntil") == nil and ada:GetAttribute("LockReadyAt") == nil, "aucun attribut posé")
else
	section("600 s depuis maintenant")
	local done, ok, reason = callNoYield(ada, 600)
	check(done, "aucun yield (la coroutine est finie, jamais suspendue)")
	check(ok == true and reason == nil, `true, sans raison (trouvé {tostring(ok)}, {tostring(reason)})`)
	check(math.abs(lockLeft() - 600) < 0.2, `verrou de 600 s : pas de bonus VIP ni ×2 (trouvé {lockLeft()})`)
	check(ada:GetAttribute("LockReadyAt") == nil, "aucune recharge ajoutée")
	advance(0.3)

	section("prolongé depuis la fin du verrou en cours")
	local before = plot:GetAttribute("LockedUntil")
	callNoYield(ada, 600)
	check(math.abs((plot:GetAttribute("LockedUntil") - before) - 600) < 0.01, "fin + 600 s exactement")
	check(math.abs(lockLeft() - 1200) < 0.5, `reste 1200 s (trouvé {lockLeft()})`)
	advance(601)
	check(plot:GetAttribute("LockedUntil") ~= nil and math.abs(lockLeft() - 599) < 1, `le premier délai de fin ne lève pas le verrou prolongé (reste {lockLeft()})`)
	advance(600)
	check(plot:GetAttribute("LockedUntil") == nil, "verrou levé à la fin prolongée")
	check(ada:GetAttribute("LockReadyAt") == nil, "toujours aucune recharge")

	section("après un verrou normal en recharge")
	fireAs(ada, "LockShop")
	flush()
	check(math.abs(lockLeft() - 40) < 0.2, `verrou normal de 40 s : 30 s + 10 s de VIP (trouvé {lockLeft()})`)
	check(math.abs((ada:GetAttribute("LockReadyAt") - serverNow()) - 160) < 0.2, "recharge normale : 40 s + 120 s")
	local readyBefore = ada:GetAttribute("LockReadyAt")
	callNoYield(ada, 600)
	check(math.abs(lockLeft() - 640) < 0.2, `40 s + 600 s = 640 s (trouvé {lockLeft()})`)
	check(ada:GetAttribute("LockReadyAt") == readyBefore, "LockReadyAt inchangé par LockFor")
	advance(641)
	check(plot:GetAttribute("LockedUntil") == nil, "verrou levé après 640 s")

	section("porte cassée refaite")
	WindowService.GetPlotRegen = function()
		return 0
	end
	local eve = join("Eve", newProfile())
	giveBat(eve)
	advance(0.5)
	check(breakDoor(eve, plot, 300), "Eve casse la porte d'Ada")
	moveTo(eve, S.center)
	advance(0.3)
	check(WindowService.IsBroken(id), "porte cassée")
	local done2, ok2 = callNoYield(ada, 600)
	check(done2 and ok2 == true, "LockFor accepté porte cassée (Features.LockBrokenDoor coupé)")
	check(not WindowService.IsBroken(id), "porte refaite")
	check(math.abs(lockLeft() - 600) < 0.5, `verrou de 600 s (trouvé {lockLeft()})`)

	section("pas de parcelle")
	local ghost = make("Folder", { Name = "Ghost" }, Workspace) -- ni joueur ni parcelle
	local doneG, okG, reasonG = callNoYield(ghost, 600)
	check(doneG and okG == false, `false (trouvé {tostring(okG)})`)
	check(type(reasonG) == "string" and #reasonG > 0, `raison donnée (« {tostring(reasonG)} »)`)
	local doneB, okB = callNoYield(bob, 0)
	check(doneB and okB == false, "durée 0 refusée")
	local _, okN = callNoYield(bob, -5)
	check(okN == false, "durée négative refusée")
	local _, okH = callNoYield(bob, 0 / 0)
	check(okH == false, "durée NaN refusée")
end

section("sortie")
check(not logHas("tick :", "WARN"), "aucune erreur dans les boucles des services")
check(not logHas("mal formé", "WARN"), "aucun envoi de remote mal formé")
summary(`scénario {SCENARIO}`)
