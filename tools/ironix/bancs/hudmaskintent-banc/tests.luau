---------------------------------------------------------------- scénarios hudmaskintent (F-074, lot C du chantier de fidélité)
-- Après setup.luau du banc a50. HMI_PASS = "on" (HudMaskIntent allumé) ou "off" (coupé). Modules RÉELS : HudMask,
-- ZoneBannerController, EventBannerController, Config (Features, LiveEvents, UiMotion, Zones…). Bouchons : ChaseController
-- (IsChased) et ZoneGateController (OnZoneChanged, GetZone). Une poursuite = un masque qui cache tout le HUD (KeepScreens vide),
-- comme ChaseFeelController. Signaux de propriété immédiats (ext-motion) : une écriture qui ne change rien ne part pas.
-- Attentes écrites en dur.
-- Propriétés lues par le fondu de ZoneBannerController et ses couleurs, absentes du faux Roblox d'a50.
for _, class in { "TextLabel", "Frame" } do
	PROPS[class] = PROPS[class] or {}
	local props = PROPS[class]
	props.BackgroundTransparency = props.BackgroundTransparency or 1
	if class == "TextLabel" then
		props.TextTransparency = props.TextTransparency or 0
		props.TextStrokeTransparency = props.TextStrokeTransparency or 1
		props.TextColor3 = props.TextColor3 or Color3.new(1, 1, 1)
		props.Text = props.Text or ""
	end
end
local playerGui = P1.PlayerGui
local client = StarterPlayerScripts.Client
local ctrl = folder(client, "ControllersHudMaskIntent")
local ui = folder(ctrl, "UI")
local hudMaskModule = moduleScript(ui, "HudMask", "client/Controllers/UI/HudMask.luau")
CHASED = false
SOURCES["stub/ChaseControllerHMI"] = [==[
local ChaseController = {}
function ChaseController.IsChased() return CHASED end
return ChaseController
]==]
SOURCES["stub/ZoneGateControllerHMI"] = [==[
local ZoneGateController = {}
function ZoneGateController.OnZoneChanged(_fn) end
function ZoneGateController.GetZone() return 2 end
return ZoneGateController
]==]
moduleScript(ctrl, "ChaseController", "stub/ChaseControllerHMI")
moduleScript(ctrl, "ZoneGateController", "stub/ZoneGateControllerHMI")
local zoneModule = moduleScript(ctrl, "ZoneBannerController", "client/Controllers/ZoneBannerController.luau")
local eventModule = moduleScript(ctrl, "EventBannerController", "client/Controllers/EventBannerController.luau")

local Features = requireModule(ReplicatedStorage.Shared.Config.Features, "client")
local HudMask = requireModule(hudMaskModule, "client")

local ON = HMI_PASS == "on"
print("-- Interrupteur (" .. HMI_PASS .. ")")
check(Features.HudMaskIntent == ON and Features.HudMaskIntentDev == ON, "I1 interrupteurs posés à " .. tostring(ON))
check(type(HudMask.Write) == "function" and type(HudMask.IntentOn) == "function", "I2 HudMask.Write et HudMask.IntentOn existent")
if type(HudMask.IntentOn) == "function" then
	check(HudMask.IntentOn() == ON, "I3 HudMask.IntentOn() = " .. tostring(ON))
end

local function screen(name)
	local gui = new("ScreenGui", { Name = name, Enabled = false })
	gui.Parent = playerGui
	return gui
end
local function label(parent, name)
	return new("TextLabel", { Name = name, Text = "" }, parent)
end
-- Nombre d'écritures qui changent Enabled à partir de maintenant. Le masque (ou un correctif local) qui rallume puis
-- recoupe l'écran en donne 2 (une image allumée dans le jeu à signaux différés) ; 0 = l'écran n'a jamais bougé.
local function lights(gui)
	local counter = { n = 0 }
	gui:GetPropertyChangedSignal("Enabled"):Connect(function()
		counter.n += 1
	end)
	return counter
end

local function chaseOn()
	CHASED = true
	HudMask.Push("ChaseHMI", { KeepScreens = {} })
end
local function chaseOff()
	CHASED = false
	HudMask.Pop("ChaseHMI")
end

---------------------------------------------------------------- 1. Bandeau d'entrée de zone (UI_ZoneBanner)
local zoneGui = screen("UI_ZoneBanner")
local banner = new("Frame", { Name = "Banner" }, zoneGui)
label(banner, "ZoneName")
local advice = new("Frame", { Name = "Advice" }, zoneGui)
label(advice, "Speed")
label(advice, "Damage")
label(zoneGui, "Difficulty")
local ZoneBanner = requireModule(zoneModule, "client")
taskLib.spawn(ZoneBanner.Start)
step(0.1)

print("-- Zone : sans masque")
ZoneBanner.Show(2)
step(0.1)
check(zoneGui.Enabled == true, "Z1 passage d'arche : bandeau allumé")
step(6) -- FadeIn 0,35 + Hold 3 + FadeOut 0,6 (UiMotion.ZoneBanner) : largement fini
check(zoneGui.Enabled == false and ZoneBanner.GetState().Shown == false, "Z2 fin du fondu : bandeau éteint, comme avant")

print("-- Zone : bandeau éteint par son code pendant la poursuite")
ZoneBanner.Show(2)
step(0.5)
check(zoneGui.Enabled == true, "Z3 bandeau allumé avant la poursuite")
chaseOn()
step(0.1)
check(zoneGui.Enabled == false and HudMask.IsMasked(zoneGui), "Z4 poursuite : bandeau caché par le masque")
step(2) -- RUN! : saut au fondu de sortie (0,6 s), puis hide()
check(ZoneBanner.GetState().Shown == false, "Z5 le contrôleur a éteint son bandeau pendant le masque")
if ON then
	check(HudMask.IsShown(zoneGui) == false, "Z6 allumé : le masque garde l'extinction (intention du propriétaire)")
else
	check(HudMask.IsShown(zoneGui) == true, "Z6 coupé : le masque garde l'ancienne valeur « allumé » (comme avant)")
end
local zoneLights = lights(zoneGui)
chaseOff()
step(0.5)
check(zoneGui.Enabled == false, "Z7 fin de la poursuite : bandeau éteint")
if ON then
	check(zoneLights.n == 0, "Z8 allumé : aucune image allumée à la fin du masque", zoneLights.n)
else
	check(zoneLights.n >= 1, "Z8 coupé : rallumé une fois par le masque puis rééteint par le correctif a237 (comme avant)")
end
step(2)
check(zoneGui.Enabled == false, "Z9 toujours éteint 2 s après")

print("-- Zone : passage d'arche sous une fenêtre ouverte (masque sans poursuite)")
HudMask.Push("PanelHMI", { KeepScreens = {} })
step(0.1)
local zoneLights2 = lights(zoneGui)
ZoneBanner.Show(2)
step(0.1)
check(zoneGui.Enabled == false, "Z10 masque posé : bandeau pas montré par-dessus")
if ON then
	check(zoneLights2.n == 0 and HudMask.IsShown(zoneGui) == true, "Z11 allumé : intention « allumé » gardée sans image allumée")
else
	check(zoneLights2.n >= 1 and HudMask.IsShown(zoneGui) == true, "Z11 coupé : allumé puis recaché par le masque (comme avant)")
end
HudMask.Pop("PanelHMI")
step(0.1)
check(zoneGui.Enabled == true, "Z12 fenêtre fermée pendant le bandeau : bandeau rendu")
step(6)
check(zoneGui.Enabled == false, "Z13 fin du fondu : bandeau éteint")

---------------------------------------------------------------- 2. Bannière d'événement (UI_EventBanner)
-- AttributeChanged du Workspace (admin abuse, lu par EventBannerController.Start) absent du faux Roblox d'a50 : signal muet.
rawset(Workspace, "AttributeChanged", newSignal())
local eventGui = screen("UI_EventBanner")
label(eventGui, "Title")
label(eventGui, "Effect")
label(eventGui, "Timer")
local EventBanner = requireModule(eventModule, "client")
taskLib.spawn(EventBanner.Start)
step(0.1)

local function eventOn(id, seconds)
	Workspace:SetAttribute("LiveEventEndsAt", Workspace:GetServerTimeNow() + seconds)
	Workspace:SetAttribute("LiveEvent", id)
end
local function eventOff()
	Workspace:SetAttribute("LiveEvent", nil)
	Workspace:SetAttribute("LiveEventEndsAt", nil)
end

print("-- Événement : sans masque")
eventOn("LuckRush", 600)
step(0.2)
check(eventGui.Enabled == true and EventBanner.GetState().Id == "LuckRush", "E1 événement : bannière allumée")
eventOff()
step(1.5)
check(eventGui.Enabled == false and EventBanner.GetState().Shown == false, "E2 fin de l'événement : bannière éteinte")

print("-- Événement : fini pendant la poursuite")
eventOn("LuckRush", 600)
step(0.2)
check(eventGui.Enabled == true, "E3 bannière allumée avant la poursuite")
chaseOn()
step(0.1)
check(eventGui.Enabled == false and HudMask.IsMasked(eventGui), "E4 poursuite : bannière cachée par le masque")
eventOff()
step(1.5)
check(EventBanner.GetState().Shown == false, "E5 le contrôleur a éteint sa bannière pendant le masque")
if ON then
	check(HudMask.IsShown(eventGui) == false, "E6 allumé : le masque garde l'extinction (intention du propriétaire)")
else
	check(HudMask.IsShown(eventGui) == true, "E6 coupé : le masque garde l'ancienne valeur « allumé » (comme avant)")
end
local eventLights = lights(eventGui)
chaseOff()
step(0.5)
check(eventGui.Enabled == false, "E7 fin de la poursuite : bannière éteinte")
if ON then
	check(eventLights.n == 0, "E8 allumé : aucune image allumée à la fin du masque", eventLights.n)
else
	check(eventLights.n >= 1, "E8 coupé : rallumée une fois par le masque puis recoupée par EventBannerResync (comme avant)")
end

print("-- Événement : commencé pendant la poursuite, toujours en cours à la fin")
chaseOn()
step(0.1)
local eventLights2 = lights(eventGui)
eventOn("SaleNight", 600)
step(0.5)
check(eventGui.Enabled == false, "E9 poursuite : bannière pas montrée par-dessus")
if ON then
	check(eventLights2.n == 0 and HudMask.IsShown(eventGui) == true, "E10 allumé : intention « allumé » gardée sans image allumée")
else
	check(eventLights2.n >= 1 and HudMask.IsShown(eventGui) == true, "E10 coupé : allumée puis recachée par le masque (comme avant)")
end
step(3)
chaseOff()
step(0.2)
check(eventGui.Enabled == true, "E11 fin de la poursuite : bannière rendue")
local title = eventGui:FindFirstChild("Title")
check(title ~= nil and title.Text == "SALE NIGHT", "E12 bannière à jour (titre du nouvel événement)", title and title.Text)
local timer = eventGui:FindFirstChild("Timer")
local before = timer and timer.Text
step(2.2)
check(timer ~= nil and timer.Text ~= before, "E13 chrono qui tourne après la poursuite (pas figé)", tostring(before) .. " -> " .. tostring(timer and timer.Text))
eventOff()
step(1.5)
check(eventGui.Enabled == false, "E14 fin de l'événement : bannière éteinte")
summary()
