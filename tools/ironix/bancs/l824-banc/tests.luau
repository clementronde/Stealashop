--!nocheck
-- Banc l824 (13/12, L-824 : tuto sans batte ni braquage ; batte sur une vitrine PNJ). SCENARIO (posé par run.sh) :
--   « on » / « off »          TutorialSafe et BatGlassHint allumés / coupés (variantes …Dev coupées), ToolService en bouchon ;
--   « toolon » / « tooloff »  TutorialSafe allumé / coupé, vrai ToolService (la batte donnée et retirée).
-- Régressions attrapées (pr-test-analyzer : « quelle régression passerait au vert ? ») :
--   - le voleur protégé à la place de la victime (test d'IsActive sur le mauvais joueur) : section « voleur dans son tuto » ;
--   - seule la porte protégée, pas la prise au présentoir d'une boutique déjà ouverte : section « prise » ;
--   - la protection qui reste après la fin du tuto (cache figé) : section « fin du tuto » ;
--   - un joueur hors tuto protégé, ou coupé qui protège encore : passes off et victime hors tuto ;
--   - message sans limite de débit (coups à 5 par seconde) : nombre de messages borné ;
--   - batte rendue au réapparaître pendant le tuto, ou jamais rendue à la fin ; joueur sans tuto privé de batte ;
--   - message de la batte sans délai, derrière le joueur, loin, ou sur une vitrine cassée ; message coupé qui s'affiche.

local FEATURES = "shared/Config/Features.luau"
local function setFeature(name, value)
	local text, n = string.gsub(SOURCES[FEATURES], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1, `Features.{name} introuvable ({n})`)
	SOURCES[FEATURES] = text
end
local TOOL = SCENARIO == "toolon" or SCENARIO == "tooloff"
local ON = SCENARIO == "on" or SCENARIO == "toolon"
for _, name in { "TutorialSafe", "BatGlassHint" } do
	setFeature(name, ON)
	setFeature(name .. "Dev", false)
end

TUTO = {}
SOURCES["stub/TutorialService"] = [==[
local TutorialService = {}
function TutorialService.IsActive(player)
	return TUTO[player] == true
end
return TutorialService
]==]
moduleScript(SERVICES, "TutorialService", "stub/TutorialService")
SOURCES["stub/TelemetryService"] = [==[
local TelemetryService = {}
function TelemetryService.LogEconomy() end
function TelemetryService.LogEvent() end
return TelemetryService
]==]
moduleScript(SERVICES, "TelemetryService", "stub/TelemetryService")
if TOOL then
	SERVICES:FindFirstChild("ToolService"):Destroy()
	moduleScript(SERVICES, "ToolService", "server/Services/ToolService.luau")
end

startServer()
local Bat = sharedModule("Config/Bat")
local MSG = "This player is still in the tutorial!"

if TOOL then
	local ToolService = serverModule("ToolService")
	local function setStep(p, step)
		p:SetAttribute("TutorialStep", step)
		advance(0.1)
	end
	section(`batte et tuto (passe {SCENARIO})`)
	local eve = join("Eve", newProfile())
	local fred = join("Fred", newProfile())
	advance(0.5)
	check(batOf(eve) ~= nil and batOf(fred) ~= nil, "batte donnée à l'arrivée (profil chargé, pas de tuto)")
	setStep(eve, 1)
	if ON then
		check(batOf(eve) == nil, "tuto commencé : batte retirée du Backpack")
		check(eve:GetAttribute("BatHidden") == true, "attribut BatHidden posé")
	else
		check(batOf(eve) ~= nil and eve:GetAttribute("BatHidden") == nil, "coupé : batte gardée, aucun attribut")
	end
	check(batOf(fred) ~= nil and fred:GetAttribute("BatHidden") == nil, "Fred (sans tuto) garde sa batte")
	spawnCharacter(eve, Vector3.new(0, 3, 0))
	advance(0.5)
	check((batOf(eve) == nil) == ON, if ON then "réapparition pendant le tuto : toujours pas de batte" else "coupé : batte redonnée à la réapparition")
	setStep(eve, 12)
	check((batOf(eve) == nil) == ON, "étape suivante : rien ne change")
	setStep(eve, 0)
	check(batOf(eve) ~= nil, "fin du tuto (TutorialStep = 0) : batte donnée")
	check(eve:GetAttribute("BatHidden") == nil, "attribut BatHidden retiré")
	humanoidOf(eve):EquipTool(batOf(eve))
	advance(0.1)
	check(ToolService.IsHoldingBat(eve), "la batte rendue est la vraie (IsHoldingBat en main)")
	-- Batte en main quand le tuto (re)commence (crochet TutorialReset de Studio).
	setStep(eve, 1)
	check(ToolService.IsHoldingBat(eve) == not ON, if ON then "batte en main retirée au début du tuto" else "coupé : batte gardée en main")
	setStep(eve, 0)
	spawnCharacter(eve, Vector3.new(0, 3, 0))
	advance(0.5)
	local count = 0
	for _, container in { eve.Character, eve:FindFirstChild("Backpack") } do
		for _, child in container:GetChildren() do
			if child:IsA("Tool") and child:GetAttribute("BatTool") == true then
				count += 1
			end
		end
	end
	check(count == 1, `une seule batte après fin du tuto et réapparition ({count})`)
	section("sortie")
	check(not logHas("ToolService", "WARN"), "ToolService sans erreur")
	summary(`scénario {SCENARIO}`)
	return
end

local ada = join("Ada", victimProfile())
local bob = join("Bob", newProfile())
local cy = join("Cy", newProfile())
local dan = join("Dan", victimProfile())
for _, p in { ada, bob, cy, dan } do
	giveBat(p)
end
advance(1.2)
local plotA = shopOf(ada)
local function steal2(player, plot, slot)
	standBy(player, plot, slot)
	local index = plot:GetAttribute("PlotIndex")
	fireAs(player, "StealItem", index, slot, "Begin")
	advance(1.0)
	fireAs(player, "StealItem", index, slot, "End")
	flush()
	return CarryService.IsCarrying(player)
end
local plotD = shopOf(dan)
local idA = windowIdOf(plotA)

section(`porte d'un joueur dans son tuto (passe {SCENARIO})`)
TUTO[ada] = true
local before = #notifies(bob, MSG)
local broken, hits = breakDoor(bob, plotA, 300)
local sent = #notifies(bob, MSG) - before
if ON then
	check(not broken, `porte d'Ada intacte après {hits} coups`)
	check(sent >= 1 and sent <= math.ceil(hits * 0.11 / 3) + 1, `message au voleur, au plus un toutes les 3 s ({sent} en {hits} coups, {string.format("%.1f", hits * 0.11)} s)`)
else
	check(broken, `coupé : porte cassée comme avant ({hits} coups)`)
	check(sent == 0, "coupé : aucun message")
end

section("prise au présentoir d'une boutique déjà ouverte")
if not WindowService.IsBroken(idA) then
	TUTO[ada] = false
	check(breakDoor(bob, plotA, 300), "Ada hors tuto : la porte se casse")
	TUTO[ada] = true
end
advance(0.3)
before = #notifies(bob, MSG)
local took = steal2(bob, plotA, 1)
if ON then
	check(not took, "prise refusée (victime dans son tuto)")
	check(#notifies(bob, MSG) > before, "message « still in the tutorial » au voleur")
else
	check(took, "coupé : prise acceptée comme avant")
end

section("fin du tuto")
if ON then
	TUTO[ada] = false
	advance(0.3)
	check(steal2(bob, plotA, 1), "tuto fini : la même prise passe")
end

section("voleur dans son tuto, victime hors tuto")
TUTO[cy] = true
TUTO[dan] = false
local brokenD = breakDoor(cy, plotD, 300)
check(brokenD, "Cy (dans son tuto) casse la porte de Dan")
advance(0.3)
check(steal2(cy, plotD, 2), "Cy vole Dan")

section("batte devant une vitrine PNJ")
local store = make("Model", { Name = "STORE_Banc_l824" })
local glass = make("Part", { Name = "Window", Anchored = true, Size = Vector3.new(12, 8, 1), CFrame = CFrame.new(200, 4, 200) }, store)
addTag(store, "NPCStore")
store.Parent = Workspace
advance(0.2)
local eve = join("Eve", newProfile())
giveBat(eve)
advance(0.5)
humanoidOf(eve):EquipTool(batOf(eve))
local front = Vector3.new(200, 3, 195) -- 4,5 studs devant la vitre
local function swing(position, look)
	moveTo(eve, position, look)
	advance(Bat.Cooldown + 0.1)
	local n = #notifies(eve, Bat.Messages.UseTool or "Use your tool")
	fireAs(eve, "SwingBat")
	flush()
	return #notifies(eve, Bat.Messages.UseTool or "Use your tool") - n
end
local first = swing(front, Vector3.new(0, 0, 1))
check(first == (if ON then 1 else 0), if ON then "coup face à la vitre : message « Use your tool to break windows! »" else "coupé : aucun message")
if ON then
	check(Bat.Messages.UseTool == "Use your tool to break windows!" and Bat.GlassHintInterval == 5, "texte de Clément, délai V0 de 5 s")
	check(swing(front, Vector3.new(0, 0, 1)) == 0, "deuxième coup tout de suite : pas de nouveau message")
	advance(Bat.GlassHintInterval)
	check(swing(front, Vector3.new(0, 0, -1)) == 0, "dos à la vitre : rien")
	check(swing(Vector3.new(200, 3, 180), Vector3.new(0, 0, 1)) == 0, "à 19,5 studs : rien")
	check(swing(front, Vector3.new(0, 0, 1)) == 1, "après le délai, face à la vitre : de nouveau le message")
	advance(Bat.GlassHintInterval)
	glass:SetAttribute("Broken", true)
	check(swing(front, Vector3.new(0, 0, 1)) == 0, "vitrine cassée : rien")
	glass:SetAttribute("Broken", nil)
end
check(holdsBat(eve), "la batte reste en main (arme inchangée)")

section("sortie")
check(not logHas("tick :", "WARN"), "aucune erreur dans les boucles des services")
check(not logHas("mal formé", "WARN"), "aucun envoi de remote mal formé")
summary(`scénario {SCENARIO}`)
