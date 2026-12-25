--!nocheck
-- Banc wanted2212 (Cantin 21/12). SCENARIO : « on », « off » (Features du fichier), « mut-<nom> ». Voir run.sh.
-- Attendus écrits à la main : croix 2,5 s, sortie comptée 2 studs hors du volume, façade à z local −40.

local MUTANT = string.match(SCENARIO, "^mut%-(.+)$")
local ON = SCENARIO ~= "off"
local function patch(key, from, to)
	local source = string.gsub(SOURCES[key], "\r", "")
	local at, stop = string.find(source, from, 1, true)
	assert(at, `patch introuvable dans {key} : {from}`)
	SOURCES[key] = string.sub(source, 1, at - 1) .. to .. string.sub(source, stop + 1)
end
local function setFeature(name, value)
	local key = "shared/Config/Features.luau"
	local text, n = string.gsub(SOURCES[key], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1, `Features.{name} introuvable ({n})`)
	SOURCES[key] = text
end
if ON then
	setFeature("WantedList", true)
end
for _, name in { "ShopGlassExitThrough", "ShopGlassRebuildWithInside", "ShopInsideBackWall", "NoIntactDoorEject" } do
	setFeature(name, true)
end
setFeature("RobbedOneDisplay", false) -- L-1050 (25/12) : croix seulement après un coup de batte, vu par le banc braquee2512 ; ici, la règle d'avant
local SERVICE, CONTROLLER = "server/Services/WantedService.luau", "client/Controllers/WantedController.luau"
local MUTANTS = {
	sortie = { SERVICE, "if not PvPService.IsInside(intruder, plot, EXIT_MARGIN) then", "if false then" },
	seuil = { SERVICE, "local EXIT_MARGIN = 2", "local EXIT_MARGIN = 0" },
	casse = { SERVICE, "local open = plot:GetAttribute(OPEN_ATTRIBUTE) == true", "local open = true" },
	objet = { SERVICE, "return theft ~= nil and theft.Victim == owner", "return false" },
	destinataire = { SERVICE, "Net.Server.Wanted:Fire(owner, ", "Net.Server.Wanted:Fire(intruder, " },
	croix = { CONTROLLER, 'setVisible(row :: GuiObject, "Cross", entry.Crossed)', "" },
	retour = { CONTROLLER, "current.Visit += 1", "" },
	film = { CONTROLLER, "HudMask.SetShown(gui, next(entries) ~= nil and not waiting)", "gui.Enabled = next(entries) ~= nil and not waiting" },
}
if MUTANT then
	patch(table.unpack((assert(MUTANTS[MUTANT], "mutant inconnu"))))
end

SOURCES["stub/TelemetryService"] = "local T = {} function T.LogEconomy() end function T.LogEvent() end return T"
moduleScript(SERVICES, "TelemetryService", "stub/TelemetryService")
moduleScript(SERVICES, "WantedService", SERVICE)
moduleScript(folder(SERVICES, "PvP"), "ShopAttack", "server/Services/PvP/ShopAttack.luau")
moduleScript(SERVICES:FindFirstChild("PvP"), "RobRules", "server/Services/PvP/RobRules.luau")
moduleScript(CONTROLLERS:FindFirstChild("UI"), "HudMask", "client/Controllers/UI/HudMask.luau")
moduleScript(CONTROLLERS, "WantedController", CONTROLLER)
local thumbnails = 0
function Methods.GetUserThumbnailAsync(_self, userId)
	thumbnails += 1
	taskLib.wait(0.1)
	return `rbxthumb://{userId}`
end

startServer()
local ada, bob, cy, dan = join("Ada", victimProfile()), join("Bob", newProfile()), join("Cy", newProfile()), join("Dan", newProfile())
advance(1)
CLIENT_PLAYER = ada
Players.LocalPlayer = ada
local Wanted = clientModule("WantedController")
local HudMask = requireModule(CONTROLLERS:FindFirstChild("UI"):FindFirstChild("HudMask"), "client")
taskLib.spawn(Wanted.Start)
flush()

local plot, bobPlot = shopOf(ada), shopOf(bob)
local S = refsOfShop(plot)
local street = S.outside + S.front * 20
-- Écran gris au contrat : Template visible par erreur (le code doit le cacher), cadre décoratif autour du nom.
local function screenFor()
	local gui = make("ScreenGui", { Name = "UI_Wanted", Enabled = false, ResetOnSpawn = true })
	local list = make("Frame", { Name = "List", Visible = true, AbsoluteSize = { X = 0, Y = 0 } }, gui) -- AbsoluteSize : absente du faux d'a32
	local template = make("Frame", { Name = "Template", Visible = true }, list)
	make("ImageLabel", { Name = "Avatar", Image = "", Visible = true }, template)
	make("TextLabel", { Name = "PlayerName", Text = "PLAYER", Visible = true }, make("Frame", { Name = "Plate", Visible = true }, template))
	make("Frame", { Name = "Holding", Visible = false }, template)
	make("ImageLabel", { Name = "Cross", Visible = false }, template)
	gui.Parent = ada.PlayerGui
	ada.PlayerGui.ChildAdded:Fire(gui)
	return gui
end
local function row(gui, player)
	return gui:FindFirstChild("Wanted_" .. player.UserId, true)
end
local function part(gui, player, name)
	local r = row(gui, player)
	return (r and r:FindFirstChild(name, true)) or {} -- ligne absente : le contrôle échoue, le banc continue
end
local function sent(player)
	return remotes("Wanted", function(e)
		return player == nil or e.args[1] == player.UserId
	end)
end
local function last(player)
	local list = sent(player)
	local e = list[#list]
	return if e then `{e.to.Name}:{e.args[2]}:{e.args[3]}:{e.args[4]}` else nil
end

local GRAB = sharedModule("Config/PvP").StealGrabTime
local function grab(thief, slot)
	standBy(thief, plot, slot)
	fireAs(thief, "StealItem", plot:GetAttribute("PlotIndex"), slot, "Begin")
	advance(GRAB + 0.1)
	fireAs(thief, "StealItem", plot:GetAttribute("PlotIndex"), slot, "End")
	flush()
	return CarryService.IsCarrying(thief)
end

section("porte intacte, puis casse sans entrer")
moveTo(cy, street)
moveTo(dan, street)
moveTo(bob, S.center)
advance(1)
check(#sent() == 0, "dedans porte intacte (sans casse) : pas WANTED")
moveTo(bob, street)
advance(0.5)
check(breakDoor(bob, plot, 300), "Bob casse la porte d'Ada")
advance(0.6)
check(#sent() == 0, "casseur devant la porte : pas WANTED")
check(#theftAlerts(ada) >= 1, "l'alerte de vol, elle, est partie comme avant")

if not ON then
	section("coupé")
	local gui = screenFor()
	moveTo(bob, S.center)
	advance(1)
	check(grab(bob, 1), "Bob vole un objet")
	moveTo(bob, street)
	advance(3)
	check(#sent() == 0, "aucun message Wanted")
	check(gui.Enabled == false and row(gui, bob) == nil and #Wanted.GetState() == 0, "écran jamais touché")
	check(gui:FindFirstChild("Template", true).Visible == true, "modèle laissé tel quel")
	check(not logHas("WantedService", "WARN") and not logHas("WantedController", "WARN"), "aucune erreur")
	summary(`scénario {SCENARIO}`)
	return
end

section("entrée, sans écran puis avec")
moveTo(bob, S.center)
advance(0.6)
check(#sent() == 1 and last(bob) == "Ada:Bob:true:false", `un message, à Ada seule (trouvé {#sent()}, {last(bob)})`)
check(ada.PlayerGui:FindFirstChild("UI_Wanted") == nil and #Wanted.GetState() == 1, "sans écran : rien de créé, l'intrus est retenu")
local gui = screenFor()
advance(0.3)
check(gui.Enabled == true and row(gui, bob) ~= nil and row(gui, bob).Visible, "écran arrivé après : allumé, ligne de Bob")
check(gui:FindFirstChild("Template", true).Visible == false, "modèle caché")
check(part(gui, bob, "PlayerName").Text == "Bob", "nom")
check(part(gui, bob, "Avatar").Image == `rbxthumb://{bob.UserId}`, "vignette")
check(part(gui, bob, "Holding").Visible == false and part(gui, bob, "Cross").Visible == false, "ni objet ni croix")

section("seuil et étage")
moveTo(bob, S.outside + S.front * -5) -- 1,5 stud devant la façade
advance(0.6)
check(#sent() == 1, "1,5 stud hors du volume : toujours compté, aucun message")
moveTo(bob, S.center + Vector3.new(0, 20, 0))
advance(0.6)
check(#sent() == 1 and #Wanted.GetState() == 1, "à l'étage : toujours dedans")

section("objet pris, film, sortie avec l'objet")
check(grab(bob, 1), "Bob prend un objet")
advance(0.3)
check(last(bob) == "Ada:Bob:true:true" and part(gui, bob, "Holding").Visible, "il porte mon objet : Holding")
moveTo(cy, S.center)
advance(0.3)
check(part(gui, cy, "PlayerName").Text == "Cy" and part(gui, cy, "Holding").Visible == false, "deuxième intrus, sans objet")
local first, second = row(gui, bob), row(gui, cy)
check(first ~= nil and second ~= nil and second.LayoutOrder > first.LayoutOrder, "ordre d'arrivée")
moveTo(bob, street)
advance(0.3)
check(last(bob) == "Ada:Bob:false:true", `sorti avec l'objet (trouvé {last(bob)})`)
check(part(gui, bob, "Cross").Visible and part(gui, bob, "Holding").Visible, "croix rouge sur la ligne de Bob")
check(part(gui, cy, "Cross").Visible == false, "pas de croix sur Cy")
advance(1.9)
check(row(gui, bob) ~= nil, "2,2 s après : ligne encore là")
advance(0.7)
check(row(gui, bob) == nil and row(gui, cy) ~= nil and gui.Enabled, "2,9 s après : ligne partie, Cy reste")

section("film d'ouverture")
local REVEAL = sharedModule("Config/Reveal")
HudMask.Push(REVEAL.MaskKey, { KeepScreens = table.clone(REVEAL.KeepScreens) })
check(gui.Enabled == false, "film : écran masqué")
moveTo(dan, S.center)
advance(0.5)
check(gui.Enabled == false and #Wanted.GetState() == 2, "Dan entre pendant le film : retenu, rien à l'écran")
HudMask.Pop(REVEAL.MaskKey)
check(gui.Enabled == true and row(gui, dan) ~= nil, "film fini : écran rendu avec Cy et Dan")
HudMask.Push(REVEAL.MaskKey, { KeepScreens = table.clone(REVEAL.KeepScreens) })
moveTo(dan, street)
moveTo(cy, street)
advance(3.5)
HudMask.Pop(REVEAL.MaskKey)
advance(0.3)
check(gui.Enabled == false and #Wanted.GetState() == 0, "tous sortis pendant le film : écran éteint après")

section("retour pendant la croix")
moveTo(cy, S.center)
advance(0.4)
moveTo(cy, street)
advance(1)
check(part(gui, cy, "Cross").Visible, "croix")
moveTo(cy, S.center)
advance(0.4)
check(part(gui, cy, "Cross").Visible == false, "revenue : croix enlevée")
moveTo(cy, street)
advance(1.5) -- 2,9 s après la première sortie, 1,5 s après la seconde
check(row(gui, cy) ~= nil and part(gui, cy, "Cross").Visible, "l'ancienne sortie n'enlève pas la ligne")
advance(1.5)
check(row(gui, cy) == nil, "la seconde, si")

section("autres sorties : mort, éjecté, porte refaite, déconnecté")
moveTo(cy, S.center)
advance(0.4)
kill(cy)
advance(0.4)
check(last(cy) == "Ada:Cy:false:false", "mort : sorti")
moveTo(dan, S.center)
advance(0.4)
check(last(dan) == "Ada:Dan:true:false", "Dan dedans")
check(PvPService.KickOut(plot, dan, "banc"), "Dan mis dehors")
advance(0.4)
check(last(dan) == "Ada:Dan:false:false", "éjecté : sorti")
CarryService.Fail(bob, "Bat")
advance(3) -- boutique vide après l'éjection : la porte se répare (PvPService)
check(plot:GetAttribute("StealOpen") == nil and breakDoor(bob, plot, 300), "porte réparée, Bob la recasse")
moveTo(bob, S.center)
advance(0.4)
local before = #sent(bob)
check(last(bob) == "Ada:Bob:true:false", `Bob dedans, sans objet (trouvé {last(bob)})`)
WindowService.Rebuild(windowIdOf(plot))
advance(1)
local kept = Wanted.GetState()
check(not WindowService.IsBroken(windowIdOf(plot)), "porte refaite derrière lui")
check(#sent(bob) == before and #kept == 1 and kept[1].Name == "Bob" and not kept[1].Crossed, "Bob toujours WANTED")
local copy = screenFor()
advance(0.3)
check(copy.Enabled and part(copy, bob, "PlayerName").Text == "Bob", "copie neuve de l'écran : remplie")
leave(bob)
advance(0.4)
check(last(bob) == "Ada:Bob:false:false" and part(copy, bob, "Cross").Visible, "déconnecté : croix")
advance(3)
check(#Wanted.GetState() == 0 and copy.Enabled == false, "plus personne : écran éteint")
for _, e in sent() do
	if e.to ~= ada then
		check(false, `message envoyé à {e.to.Name}`)
	end
end
check(thumbnails == 3, `une vignette demandée par joueur (trouvé {thumbnails})`)

section("propriétaire parti")
local eve = join("Eve", newProfile())
moveTo(eve, S.center)
leave(ada)
advance(1)
check(not logHas("WantedService", "WARN") and not logHas("WantedController", "WARN") and not logHas("tick", "WARN"), "aucune erreur")
check(next(serverModule("WantedService").GetWanted(ada)) == nil, "liste oubliée")
summary(`scénario {SCENARIO}`)
