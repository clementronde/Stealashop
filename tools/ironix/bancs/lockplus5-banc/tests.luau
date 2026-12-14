--!nocheck
-- Banc lockplus5 (14/12, Clément précisé par Cantin : « chaque amélioration Lock donne plus 5 »). SCENARIO (posé par run.sh) :
--   on      Features.LockPlusFive allumé, arbre sans la liste : niveaux 0, 1, 2 = 30, 35, 40 s, étiquettes « 30s », « 35s », « 40s » ;
--   off     coupé : 30, 45, 60 s, étiquettes « 30s », « 45s », « 60s » (comme avant) ;
--   onlist  allumé avec la liste de L-801 (UpgradesList) : niveaux 0 à 4 = 30, 35, 40, 45, 50 s.
-- Attentes en littéraux. Régressions attrapées : +15 s par niveau gardé allumé ; interrupteur sans effet ; étiquettes ou bonus de
-- tuile restés à l'ancienne valeur ; durée du verrou accepté (LockShop) qui ne suit pas Effects ; coupé, autre chose que 45 et 60.

local FEATURES = "shared/Config/Features.luau"
local function setFeature(name, value)
	local text, n = string.gsub(SOURCES[FEATURES], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1, `Features.{name} introuvable ({n})`)
	SOURCES[FEATURES] = text
end
local ON = SCENARIO ~= "off"
local LIST = SCENARIO == "onlist"
setFeature("ShopLock", true)
setFeature("LockNoCooldown", false)
setFeature("LockNoCooldownDev", false)
setFeature("UpgradesList", LIST)
setFeature("UpgradesListDev", false)
setFeature("SkillTreeV2", LIST)
setFeature("SkillTreeV2Dev", false)
setFeature("LockPlusFive", ON)
setFeature("LockPlusFiveDev", false)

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
local curtain = SkillTree.ById.Curtain

-- Attentes écrites en littéraux, par niveau 0, 1, 2 (…).
local SECONDS, LABELS, BONUS
if LIST then
	SECONDS, LABELS, BONUS = { [0] = 30, 35, 40, 45, 50 }, { [0] = "30s", "35s", "40s", "45s", "50s" }, { [0] = "+0s", "+5s", "+10s", "+15s", "+20s" }
elseif ON then
	SECONDS, LABELS, BONUS = { [0] = 30, 35, 40 }, { [0] = "30s", "35s", "40s" }, { [0] = "+0s", "+5s", "+10s" }
else
	SECONDS, LABELS, BONUS = { [0] = 30, 45, 60 }, { [0] = "30s", "45s", "60s" }, { [0] = "+0s", "+15s", "+30s" }
end
local MAX = if LIST then 4 else 2

section(`configuration (passe {SCENARIO})`)
check(curtain ~= nil and curtain.MaxLevel == MAX, `Curtain : {MAX} niveaux (trouvé {curtain and curtain.MaxLevel})`)
check(SkillTree.Lock.BaseDuration == 30 and SkillTree.Lock.Cooldown == 120, "Lock : 30 s offertes, recharge 120 s")
for level = 0, MAX do
	local effect = if level == 0 then 30 else curtain.Effects[level]
	check(effect == SECONDS[level], `niveau {level} : {SECONDS[level]} s (trouvé {effect})`)
	check(curtain.Labels[level] == LABELS[level], `niveau {level} : étiquette « {LABELS[level]} » (trouvé « {curtain.Labels[level]} »)`)
	check(curtain.Bonus ~= nil and curtain.Bonus[level] == BONUS[level], `niveau {level} : bonus de tuile « {BONUS[level]} » (trouvé « {curtain.Bonus and curtain.Bonus[level]} »)`)
end
check(#curtain.Effects == MAX, `Effects a {MAX} valeurs (trouvé {#curtain.Effects})`)
check(curtain.Prices[1] == 2_600 and curtain.Prices[2] == 27_000, "prix des niveaux 1 et 2 inchangés (2 600, 27 000)")

section("serveur : durée du verrou accepté par niveau")
local function serverNow()
	return Workspace:GetServerTimeNow()
end
local names = { [0] = "Ada", "Bob", "Cy", "Dan", "Eve" }
for level = 0, MAX do
	local data = newProfile()
	data.SkillTree = { Curtain = level }
	local player = join(names[level], data)
	advance(1.2)
	local shop = shopOf(player)
	fireAs(player, "LockShop")
	flush()
	local u = shop:GetAttribute("LockedUntil")
	local left = if type(u) == "number" then u - serverNow() else 0
	check(math.abs(left - SECONDS[level]) < 0.5, `niveau {level} : verrou de {SECONDS[level]} s (trouvé {left})`)
	local l = notifies(player)
	local last = if #l > 0 then l[#l].args[1] else "rien"
	check(last == `Shop locked for {SECONDS[level]}s!`, `niveau {level} : message « Shop locked for {SECONDS[level]}s! » (trouvé « {last} »)`)
	local r = player:GetAttribute("LockReadyAt")
	check(type(r) == "number" and math.abs((r - serverNow()) - (SECONDS[level] + 120)) < 0.5, `niveau {level} : recharge 120 s après la fin (inchangée)`)
end

section("sortie")
check(not logHas("tick :", "WARN"), "aucune erreur dans les boucles des services")
check(not logHas("mal formé", "WARN"), "aucun envoi de remote mal formé")
summary(`scénario {SCENARIO}`)
