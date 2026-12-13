---------------------------------------------------------------- scénarios veilmask (T-814 : voile et masque du HUD)
-- Après setup.luau du banc a50. VM_PASS = "on" (VeilMaskFix allumé) ou "off" (coupé). Modules RÉELS : Motion, Appear,
-- HudMask, UiMotionController. Un masque de scène (comme l'ouverture d'un colis : tout caché sauf UI_Unbox) cache UI_Veil.
PROPS.ScreenGui.DisplayOrder = PROPS.ScreenGui.DisplayOrder or 0
local playerGui = P1.PlayerGui
local client = StarterPlayerScripts.Client
local ctrl = folder(client, "ControllersVeilMask")
local ui = folder(ctrl, "UI")
local motionModule = moduleScript(ui, "Motion", "client/Controllers/UI/Motion.luau")
moduleScript(ui, "Appear", "client/Controllers/UI/Appear.luau")
local hudMaskModule = moduleScript(ui, "HudMask", "client/Controllers/UI/HudMask.luau")
CHASED = false
SOURCES["stub/ChaseControllerVeilMask"] = [==[
local ChaseController = {}
function ChaseController.IsChased() return CHASED end
return ChaseController
]==]
moduleScript(ctrl, "ChaseController", "stub/ChaseControllerVeilMask")
local controllerModule = moduleScript(ctrl, "UiMotionController", "client/Controllers/UiMotionController.luau")

local Features = requireModule(ReplicatedStorage.Shared.Config.Features, "client")
local Motion = requireModule(motionModule, "client")
local HudMask = requireModule(hudMaskModule, "client")
local UiMotionController = requireModule(controllerModule, "client")
taskLib.spawn(UiMotionController.Start)
Motion.SetSoundPlayer(function()
	return true
end)
step(0.1)

local function screen(name, enabled, order, attrs)
	local gui = new("ScreenGui", { Name = name, Enabled = enabled, DisplayOrder = order })
	for k, v in attrs or {} do
		gui:SetAttribute(k, v)
	end
	gui.Parent = playerGui
	return gui
end
local function near(a, b)
	return math.abs(a - b) < 0.02
end

local FIXED = VM_PASS == "on"
print("-- Interrupteur (" .. VM_PASS .. ")")
check(Features.VeilMaskFix == FIXED and Features.VeilMaskFixDev == FIXED, "V1 interrupteurs posés à " .. tostring(FIXED))

local veilGui = screen("UI_Veil", false, 2)
local veilFrame = new("Frame", { Name = "Veil", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0.62, Active = true }, veilGui)
local rewards = screen("UI_Rewards", false, 7, { ScreenGroup = "Menu" })
new("Frame", { Name = "Root", Size = UDim2.fromScale(0.5, 0.5) }, rewards)
local unbox = screen("UI_Unbox", false, 20)
new("Frame", { Name = "Root", Size = UDim2.fromScale(0.5, 0.5) }, unbox)
step(0.05)

-- Scène de colis : tout est caché sauf UI_Unbox et la fenêtre des récompenses (même forme que RevealController / les masques de scène).
local function sceneOn()
	HudMask.Push("VeilMaskScene", { KeepScreens = { "UI_Unbox", "UI_Rewards" } })
end
local function sceneOff()
	HudMask.Pop("VeilMaskScene")
end

---------------------------------------------------------------- 1. Hors masque : comportement inchangé
print("-- Sans masque")
Motion.Open(rewards)
step(0.5)
check(veilGui.Enabled and near(veilFrame.BackgroundTransparency, 0.62), "N1 fenêtre ouverte : voile allumé à 0,62")
Motion.Close(rewards)
step(0.6)
check(not rewards.Enabled and not veilGui.Enabled, "N2 fenêtre fermée : voile éteint")
check(near(veilFrame.BackgroundTransparency, 0.62) and veilGui.DisplayOrder == 2, "N3 valeurs de Clément remises (0,62, DisplayOrder 2)")
check(HudMask.IsShown(veilGui) == false, "N4 voile éteint pour le masque aussi")
sceneOn()
step(0.1)
sceneOff()
step(0.1)
check(not veilGui.Enabled, "N5 un masque posé puis retiré après la fermeture : voile toujours éteint")

---------------------------------------------------------------- 2. Fenêtre encore ouverte pendant le masque
print("-- Masque sur fenêtre ouverte")
Motion.Open(rewards)
step(0.5)
check(veilGui.Enabled, "M1 fenêtre ouverte, voile allumé")
sceneOn()
step(0.1)
check(not veilGui.Enabled and HudMask.IsMasked(veilGui), "M2 masque posé : voile caché par le masque")
check(HudMask.IsShown(veilGui) == true, "M3 le masque garde le voile « allumé » pour son code")
sceneOff()
step(0.1)
check(veilGui.Enabled, "M4 masque retiré, fenêtre toujours ouverte : voile revenu (comportement inchangé)")
Motion.Close(rewards)
step(0.6)
check(not veilGui.Enabled, "M5 fenêtre fermée ensuite : voile éteint")

---------------------------------------------------------------- 3. Le bug : fenêtre fermée pendant le masque (colis des récompenses)
print("-- Colis depuis les récompenses")
Motion.Open(rewards)
step(0.5)
sceneOn() -- l'ouverture du colis pose son masque : le voile est caché mais « allumé » pour le masque
step(0.1)
check(not veilGui.Enabled and HudMask.IsShown(veilGui) == true, "B1 masque posé, voile gardé « allumé » par le masque")
Motion.Close(rewards) -- les récompenses se ferment pendant le masque : UiMotionController éteint le voile
step(0.6)
check(not rewards.Enabled and not veilGui.Enabled, "B2 récompenses fermées pendant le masque : voile éteint")
check(HudMask.IsShown(veilGui) == not FIXED, "B3 voile « allumé » pour le masque seulement sans le correctif")
sceneOff()
step(0.2)
if FIXED then
	check(not veilGui.Enabled, "B4 allumé : masque retiré, le voile ne revient pas")
else
	check(veilGui.Enabled, "B4 coupé : comportement d'avant, le voile revient au Pop (le bug)")
end
step(1)
if FIXED then
	check(not veilGui.Enabled, "B5 allumé : toujours éteint une seconde après")
else
	check(veilGui.Enabled, "B5 coupé : le voile reste à l'écran")
end

---------------------------------------------------------------- 4. Après le bug : le voile sert de nouveau
print("-- Réouverture")
if veilGui.Enabled then
	veilGui.Enabled = false -- coupé : on éteint à la main ce que le bug a laissé
end
Motion.Open(rewards)
step(0.5)
check(veilGui.Enabled and near(veilFrame.BackgroundTransparency, 0.62), "R1 fenêtre rouverte : voile allumé")
Motion.Close(rewards)
step(0.6)
check(not veilGui.Enabled, "R2 refermée : voile éteint")
summary()
