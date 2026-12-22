--!nocheck
-- Banc l786 (12/12, L-786 point 1 : verrou de la boutique sans recharge). SCENARIO (posé par run.sh) :
--   on   Features.LockNoCooldown allumé : trou de 30 s (LOCK_GAP) après la fin du verrou, rien de plus ;
--   off  coupé : recharge de Lock.Cooldown (120) s, comme avant.
-- Régressions attrapées : recharge de 120 s restée avec l'interrupteur ; plus aucun trou (boutique imprenable) ; trou
-- appliqué coupé ; fiche « Recharges in 120s » encore montrée allumé, ou retirée coupé.

local FEATURES = "shared/Config/Features.luau"
local function setFeature(name, value)
	local text, n = string.gsub(SOURCES[FEATURES], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1, `Features.{name} introuvable ({n})`)
	SOURCES[FEATURES] = text
end
local ON = SCENARIO == "on"
setFeature("ShopLock", true)
setFeature("LockNoCooldown", ON)
setFeature("LockNoCooldownDev", false)
-- 23/12 : LockShopServerRange coupé (audit 15/12, 9e752d85 : verrou seulement près de sa porte, allumé partout le 17/12 ; ici, personne
-- n'a de corps devant la boutique). Allumé : banc lockshoprange.
setFeature("LockShopServerRange", false)
setFeature("LockShopServerRangeDev", false)
-- LockNoGap coupé : le trou de 30 s testé ici a été retiré ensuite (L-901 point 2, Clément 14/12). Allumé : banc longlock.
setFeature("LockNoGap", false)
setFeature("LockNoGapDev", false)

-- SkillTreeService (vrai) et TelemetryService (bouchon) ajoutés au faux arbre d'a32.
SOURCES["stub/TelemetryService"] = [==[
local TelemetryService = {}
function TelemetryService.LogEconomy() end
function TelemetryService.LogEvent() end
return TelemetryService
]==]
moduleScript(SERVICES, "TelemetryService", "stub/TelemetryService")
moduleScript(SERVICES, "SkillTreeService", "server/Services/SkillTreeService.luau")

startServer()
local SkillTree = sharedModule("Config/SkillTree")
local Lock = SkillTree.Lock
local ada = join("Ada", victimProfile())
local bob = join("Bob", newProfile())
advance(1.2)
local shop = shopOf(ada)
local function serverNow()
	return Workspace:GetServerTimeNow()
end
local function lockLeft()
	local u = shop:GetAttribute("LockedUntil")
	return if type(u) == "number" then u - serverNow() else 0
end
local function lastNote(player)
	local l = notifies(player)
	return if #l > 0 then l[#l].args[1] else nil
end
local function lock()
	fireAs(ada, "LockShop")
	flush()
end

section(`configuration (passe {SCENARIO})`)
check(Lock.BaseDuration == 30 and Lock.Cooldown == 120 and Lock.Gap == nil, `Lock : 30 s offertes, recharge 120, table Lock d'avant (trouvé {Lock.BaseDuration}, {Lock.Cooldown})`)
check(SkillTree.LockCooldown() == (if ON then 30 else 120), `SkillTree.LockCooldown() = {if ON then 30 else 120} (trouvé {SkillTree.LockCooldown()})`)
local desc = SkillTree.ById.Curtain.Description
if ON then
	check(string.find(desc, "Recharges", 1, true) == nil, `fiche Lock sans recharge : « {desc} »`)
else
	check(string.find(desc, "Recharges in 120s", 1, true) ~= nil, `fiche Lock d'avant : « {desc} »`)
end

section("verrou, puis trou ou recharge")
lock()
check(math.abs(lockLeft() - 30) < 0.2, `verrou de 30 s (trouvé {lockLeft()})`)
local readyAt = ada:GetAttribute("LockReadyAt")
local want = if ON then 60 else 150
check(type(readyAt) == "number" and math.abs(readyAt - serverNow() - want) < 0.2, `LockReadyAt = fin + {want - 30} s (dans {readyAt and readyAt - serverNow()} s)`)
advance(31)
check(shop:GetAttribute("LockedUntil") == nil, "après 30 s : verrou fini")
lock()
check(string.find(lastNote(ada) or "", "Lock recharging: ", 1, true) == 1, `juste après la fin : refusé (« {lastNote(ada)} »)`)
check(shop:GetAttribute("LockedUntil") == nil, "pas de verrou pendant le trou")
advance(30)
lock()
if ON then
	check(lockLeft() > 29, `trou de 30 s passé : verrou de nouveau permis (reste {lockLeft()})`)
else
	check(string.find(lastNote(ada) or "", "Lock recharging: ", 1, true) == 1 and lockLeft() == 0, `coupé : encore en recharge 60 s après la fin (« {lastNote(ada)} »)`)
	advance(90)
	lock()
	check(lockLeft() > 29, "coupé : verrou permis 120 s après la fin")
end

section("sortie")
check(not logHas("mal formé", "WARN"), "aucun envoi de remote mal formé")
check(not logHas("tick :", "WARN"), "aucune erreur dans les boucles des services")
summary(`scénario {SCENARIO}`)
