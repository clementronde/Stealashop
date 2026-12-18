--!nocheck
-- Banc chargeprotege (Cantin 18/12, Features.ShopHiddenWhileLoading, Services/PvP/LoadingShield). SCENARIO (posé par run.sh) :
--   « on » / « off »  interrupteur allumé / coupé (variante …Dev coupée).
-- Joueurs « qui chargent » : Player.Presence lisible (Loading, puis Connected), comme en vrai ; les joueurs du harnais (join)
-- n'ont pas de Presence et ne sont jamais protégés (comportement des autres bancs inchangé).
-- Heure : now() du faux Roblox (= os.clock() des services).
-- Attendus écrits à la main (règle de Cantin), sans la formule du module : 5 objets exposés (victimProfile), MinSeconds 3,
-- MaxSeconds 60.
-- Régressions attrapées (« quelle régression passerait au vert ? ») :
--   - objets visibles pendant le chargement, ou jamais rendus visibles ; revenu coupé pendant le chargement ;
--   - porte cassable pendant le chargement ; prise permise sur une boutique ouverte d'une victime qui charge ;
--   - signal accepté trop tôt, sans Presence Connected, ou venu d'un autre joueur ; deuxième signal qui fait quelque chose ;
--   - protection éternelle sans signal (délai), ou tombée avant le délai ;
--   - action de jeu (coup, prise, sortie de sa boutique) qui ne lève pas la protection ;
--   - coupé : quoi que ce soit de changé.

local FEATURES = "shared/Config/Features.luau"
local function setFeature(name, value)
	local text, n = string.gsub(SOURCES[FEATURES], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1, `Features.{name} introuvable ({n})`)
	SOURCES[FEATURES] = text
end
local ON = SCENARIO == "on"
setFeature("ShopHiddenWhileLoading", ON)
setFeature("ShopHiddenWhileLoadingDev", false)

SOURCES["stub/TelemetryService"] = [==[
local TelemetryService = {}
function TelemetryService.LogEconomy() end
function TelemetryService.LogEvent() end
return TelemetryService
]==]
moduleScript(SERVICES, "TelemetryService", "stub/TelemetryService")
moduleScript(folder(SERVICES, "PvP"), "LoadingShield", "server/Services/PvP/LoadingShield.luau")

startServer()
local PvPConfig = sharedModule("Config/PvP")
local Shield = requireModule(SERVICES:FindFirstChild("PvP"):FindFirstChild("LoadingShield"), "server")
local GRAB = PvPConfig.StealGrabTime
local MSG = "This player is still loading!"
local LOADING = Enum.PlayerPresence.Loading
local CONNECTED = Enum.PlayerPresence.Connected

section(`valeurs (passe {SCENARIO})`)
check(PvPConfig.LoadingShield.MinSeconds == 3 and PvPConfig.LoadingShield.MaxSeconds == 60, "PvP.LoadingShield : MinSeconds 3, MaxSeconds 60 (V0)")

local function joinLoading(name, data)
	userIds += 1
	local p = make("Player", { Name = name, DisplayName = name, UserId = userIds, Presence = LOADING }, Players)
	make("Backpack", { Name = "Backpack" }, p)
	make("PlayerGui", { Name = "PlayerGui" }, p)
	Players.PlayerAdded:Fire(p)
	spawnCharacter(p, Vector3.new(0, 3, 0))
	DataService._load(p, data or newProfile())
	advance(0.2)
	return p
end
-- Objets exposés visibles dans la map (dossier DisplayItems de la parcelle), 0 s'il est absent.
local function exposedCount(p)
	local plot = shopOf(p)
	local f = if plot then plot:FindFirstChild("DisplayItems") else nil
	return if f then #f:GetChildren() else 0
end
local function steal(thief, plot, slot)
	standBy(thief, plot, slot)
	local index = plot:GetAttribute("PlotIndex")
	fireAs(thief, "StealItem", index, slot, "Begin")
	advance(GRAB + 0.1)
	fireAs(thief, "StealItem", index, slot, "End")
	flush()
	local took = CarryService.IsCarrying(thief)
	if took then
		CarryService.Fail(thief, "Bat") -- l'objet revient sur son présentoir ; le voleur peut recommencer
		advance(0.3)
	end
	return took
end
local function expectHidden(p, label)
	if ON then
		check(exposedCount(p) == 0, `{label} : objets exposés absents de la map ({exposedCount(p)})`)
	else
		check(exposedCount(p) == 5, `coupé, {label} : 5 objets exposés visibles ({exposedCount(p)})`)
	end
end

section("arrivée")
local bob = join("Bob", newProfile())
local ada = joinLoading("Ada", victimProfile())
local adaJoin = now()
local cy = joinLoading("Cy", victimProfile())
local cyJoin = now()
advance(0.3)
expectHidden(ada, "Ada charge")
expectHidden(cy, "Cy charge")
check((ada:GetAttribute("Income") or 0) > 0, `revenu d'Ada compté pendant le chargement ({ada:GetAttribute("Income")} $/s)`)
local plotA = shopOf(ada)
check(plotA ~= nil and plotA:FindFirstChild("DisplayItems") == nil or not ON, "le dossier DisplayItems est hors de la map")
check(exposedCount(bob) == 0 and shopOf(bob):FindFirstChild("DisplayItems") ~= nil, "Bob (sans Presence, harnais) : boutique visible, rien de caché")

section("signal trop tôt")
check(now() - cyJoin < 3, "moins de 3 s après l'arrivée de Cy")
cy.Presence = CONNECTED
fireAs(cy, "LoadingFinished")
flush()
advance(0.2)
expectHidden(cy, "signal de Cy trop tôt, refusé")
cy.Presence = LOADING

section("porte d'un joueur qui charge")
local before = #notifies(bob, MSG)
local broken, hits = breakDoor(bob, plotA, 120)
local sent = #notifies(bob, MSG) - before
if ON then
	check(not broken, `porte d'Ada intacte après {hits} coups`)
	check(sent >= 1 and sent <= math.ceil(hits * 0.11 / 3) + 1, `message « still loading » au frappeur, borné ({sent} en {hits} coups)`)
else
	check(broken, `coupé : porte cassée comme avant ({hits} coups)`)
	check(sent == 0, "coupé : aucun message")
end
expectHidden(ada, "Ada après les coups de Bob")

section("signal sans Presence Connected, et signal d'un autre joueur")
check(now() - adaJoin > 3, "plus de 3 s après l'arrivée d'Ada")
fireAs(ada, "LoadingFinished")
flush()
advance(0.2)
expectHidden(ada, "Presence encore Loading, signal refusé")
advance(1.1) -- remote limité à 1 appel par seconde (Net/Definitions)
fireAs(bob, "LoadingFinished")
flush()
advance(0.2)
expectHidden(ada, "signal de Bob : Ada toujours cachée")
expectHidden(cy, "signal de Bob : Cy toujours cachée")

section("signal de fin accepté")
ada.Presence = CONNECTED
advance(1.1)
fireAs(ada, "LoadingFinished")
flush()
advance(0.2)
check(exposedCount(ada) == 5, `Ada a fini : ses 5 objets sont visibles ({exposedCount(ada)})`)
expectHidden(cy, "Cy charge encore")
local ok2, why2 = Shield.Signal(ada, now())
check(ok2 == false and why2 == "NotShielded", `deuxième signal refusé ({tostring(ok2)}, {why2})`)
advance(1.1)
fireAs(ada, "LoadingFinished")
flush()
advance(0.2)
check(exposedCount(ada) == 5, "deuxième signal par le remote : rien ne change")
if not WindowService.IsBroken(windowIdOf(plotA)) then
	check(breakDoor(bob, plotA, 300), "Ada a fini : sa porte se casse")
end
check(steal(bob, plotA, 1), "Ada a fini : Bob vole un objet exposé")

section("délai sans signal")
advance(cyJoin + 59 - now())
expectHidden(cy, "Cy à 59 s sans signal")
local plotC = shopOf(cy)
if ON then
	check(Shield.IsShielded(cy, now()), "Cy encore protégée à 59 s")
	local n = #notifies(bob, MSG)
	local b = breakDoor(bob, plotC, 3)
	check(not b and #notifies(bob, MSG) >= n, "porte de Cy refusée à 59 s")
end
advance(cyJoin + 60.5 - now())
check(exposedCount(cy) == 5, `Cy à 60,5 s sans signal : protection tombée, 5 objets visibles ({exposedCount(cy)})`)
check(not Shield.IsShielded(cy, now()), "Cy n'est plus protégée")
check(breakDoor(bob, plotC, 300), "porte de Cy cassée après le délai")
check(steal(bob, plotC, 2), "Bob vole Cy après le délai")

section("action de jeu : coup sur une vitre")
local dan = joinLoading("Dan", victimProfile())
advance(0.5)
expectHidden(dan, "Dan charge")
breakDoor(dan, shopOf(bob), 1)
advance(0.2)
check(exposedCount(dan) == 5, `Dan frappe une vitre : protection tombée tout de suite ({exposedCount(dan)})`)

section("action de jeu : prise d'un objet")
local fay = joinLoading("Fay", victimProfile())
advance(0.5)
expectHidden(fay, "Fay charge")
fireAs(fay, "StealItem", plotA:GetAttribute("PlotIndex"), 2, "Begin")
flush()
advance(0.2)
check(exposedCount(fay) == 5, `Fay tente une prise : protection tombée tout de suite ({exposedCount(fay)})`)

section("action de jeu : sortie de sa boutique")
leave(dan) -- 5 boutiques dans le faux monde
leave(fay)
advance(0.5)
local eve = joinLoading("Eve", victimProfile())
local plotE = shopOf(eve)
local SE = refsOfShop(plotE)
moveTo(eve, SE.center)
advance(0.5)
expectHidden(eve, "Eve dans sa boutique")
if ON then
	check(Shield.SeenInside(eve), "Eve vue dans sa boutique")
end
moveTo(eve, Vector3.new(0, 3, 0)) -- au milieu du hub, loin de toute boutique
advance(0.5)
check(exposedCount(eve) == 5, `Eve sort de sa boutique : protection tombée ({exposedCount(eve)})`)

section("prise sur une boutique ouverte d'un joueur qui charge (cas forcé : porte cassée de force)")
leave(eve)
advance(0.5)
local gil = joinLoading("Gil", victimProfile())
local plotG = shopOf(gil)
local realCanBeHit = WindowService.CanBeHit
WindowService.CanBeHit = function()
	return true
end
local forced = breakDoor(bob, plotG, 300)
WindowService.CanBeHit = realCanBeHit
check(forced, "porte de Gil cassée de force (le banc contourne la règle)")
advance(0.3)
local beforeG = #notifies(bob, MSG)
local tookG = steal(bob, plotG, 1)
if ON then
	check(not tookG, "prise refusée : Gil charge encore")
	check(#notifies(bob, MSG) > beforeG, "message « still loading » au voleur")
	expectHidden(gil, "Gil toujours cachée")
else
	check(tookG, "coupé : prise acceptée comme avant")
end

section("départ")
leave(gil)
advance(0.3)
check(Shield.IsShielded(gil, now()) == false, "départ : plus rien de suivi pour Gil")

section("sortie")
check(not logHas("PvPService", "ERR"), "PvPService sans erreur")
check(not logHas("tick", "WARN"), "pas d'étape en erreur")
summary(`scénario {SCENARIO}`)
