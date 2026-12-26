--!nocheck
-- Banc alertepriorite (Cantin 26/12 : « quand on se fait braquer, il faut que ça soit prioritaire » ; Features.RobberyAlertFirst).
-- Vrai PvPService sur le faux Roblox d'a32. Attentes en littéraux : 8 s depuis le début de l'alerte, 15 studs de portée.
-- Régressions attrapées : alerte coupée dès que le casseur s'éloigne ; alerte qui traîne après un coup, une mort ou un départ, ou
-- au-delà de 8 s ; sirène relancée quand il revient ; casseur loin compté encore comme intrus ; quoi que ce soit de changé coupé.
local FEATURES = "shared/Config/Features.luau"
local function setFeature(name, value)
	local text, n = string.gsub(SOURCES[FEATURES], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1, `Features.{name} introuvable ({n})`)
	SOURCES[FEATURES] = text
end
local ON = SCENARIO == "on"
setFeature("RobberyAlertFirst", ON)
setFeature("RobberyAlertFirstDev", false)

SOURCES["stub/TelemetryService"] = [==[
local TelemetryService = {}
function TelemetryService.LogEconomy() end
function TelemetryService.LogEvent() end
return TelemetryService
]==]
SOURCES["stub/MonetizationService"] = [==[
local MonetizationService = {}
function MonetizationService.HasPass(player, key)
	return false
end
return MonetizationService
]==]
moduleScript(SERVICES, "TelemetryService", "stub/TelemetryService")
moduleScript(SERVICES, "MonetizationService", "stub/MonetizationService")
moduleScript(SERVICES, "SkillTreeService", "server/Services/SkillTreeService.luau")

startServer()
WindowService.GetPlotRegen = function()
	return 0
end
local ada = join("Ada", victimProfile())
local eve = join("Eve", newProfile())
local dan = join("Dan", newProfile())
local fay = join("Fay", newProfile())
local gus = join("Gus", newProfile())
advance(1.2)
local plot = shopOf(ada)
local S = refsOfShop(plot)
local FAR = S.origin * Vector3.new(0, 3, -400)
moveTo(ada, FAR)

-- Alertes reçues par Ada : { actif, voleur } depuis le rang `from`.
local function alerts(from)
	local list = remotes("TheftAlert", function(e)
		return true
	end)
	local out = {}
	for i = from + 1, #list do
		table.insert(out, { on = list[i].args[1] == true, thief = list[i].args[2] })
	end
	return out, #list
end
local function announced(player)
	return table.find(PvPService.GetIntruders(ada), player) ~= nil
end
local mark = 0
-- `player` devient l'intrus annoncé : porte cassée (une fois), puis dedans.
local function alertBy(player)
	_, mark = alerts(0)
	if not WindowService.IsBroken(windowIdOf(plot)) then
		assert(breakDoor(player, plot, 400), `{player.Name} n'a pas cassé la porte`)
	end
	moveTo(player, S.center)
	advance(0.3)
end
local function clean(player)
	moveTo(player, FAR)
	advance(10)
	_, mark = alerts(0)
end

section(`passe {SCENARIO} : il casse, puis s'éloigne`)
moveTo(eve, S.outside)
assert(breakDoor(eve, plot, 400), "porte pas cassée")
advance(0.3)
local list
list, mark = alerts(0)
check(#list == 1 and list[1].on and list[1].thief == eve and announced(eve), `porte cassée : une alerte (Eve) ({#list})`)
moveTo(eve, FAR)
advance(0.5)
list = alerts(mark)
if ON then
	check(#list == 0, `loin tout de suite : l'alerte reste ({#list} envoi)`)
	check(not announced(eve), "loin : plus comptée comme intruse (GetIntruders)")
	advance(5.5) -- 6,3 s environ depuis le début
	check(#alerts(mark) == 0, "toujours là après 6 s")
	advance(3) -- plus de 9 s
	list = alerts(mark)
	check(#list == 1 and not list[1].on, `finie après 8 s, une seule fois ({#list})`)
	advance(5)
	check(#alerts(mark) == 1, "rien de plus ensuite")
else
	check(#list == 1 and not list[1].on and not announced(eve), `coupé : finie dès qu'elle est loin ({#list})`)
end

section("il revient pendant ces 8 s")
clean(eve)
if ON then
	alertBy(eve)
	list = alerts(mark)
	check(#list == 1 and list[1].on, `Eve dedans : une alerte ({#list})`)
	moveTo(eve, FAR)
	advance(2)
	moveTo(eve, S.center)
	advance(1)
	check(#alerts(mark) == 1 and announced(eve), "revenue : de nouveau intruse, sans nouvelle alerte ni sirène relancée")
	advance(9)
	check(#alerts(mark) == 1, "restée dedans plus de 8 s : l'alerte continue")
	moveTo(eve, FAR)
	advance(0.5)
	list = alerts(mark)
	check(#list == 2 and not list[2].on, "partie après 8 s : finie tout de suite")
end

section("frappé, mort, parti du jeu : fin immédiate")
clean(eve)
alertBy(dan)
list = alerts(mark)
check(#list == 1 and list[1].thief == dan, "Dan dedans : alerte")
PvPService.KickOut(plot, dan, "banc")
moveTo(dan, FAR)
advance(0.3)
list = alerts(mark)
check(#list == 2 and not list[2].on, `Dan sorti par la défense : finie tout de suite ({#list})`)
alertBy(fay)
moveTo(fay, FAR)
fay.Character:FindFirstChildOfClass("Humanoid").Health = 0
advance(0.3)
list = alerts(mark)
check(#list == 2 and not list[2].on, `Fay morte loin : finie tout de suite ({#list})`)
alertBy(gus)
check(announced(gus), "Gus dedans")
leave(gus)
advance(0.3)
list = alerts(mark)
check(#list == 2 and not list[2].on, `Gus parti du jeu : finie tout de suite ({#list})`)

section("sortie")
check(not logHas("tick :", "WARN"), "aucune erreur dans les boucles des services")
summary(`scénario {SCENARIO}`)
