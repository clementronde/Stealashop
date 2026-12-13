---------------------------------------------------------------- banc l881, écrans (L-881 points 5 et 6)
-- Après setup.luau du banc a50. L881_PASS = "on" (RewardsUnboxTidy allumé) ou "off" (coupé : comportement d'avant,
-- constaté). Modules RÉELS : Motion, Appear, HudMask, NotifyController, OfflineController. L'ouverture d'un colis est
-- jouée par son masque (HudMask, clé « Reveal », tout caché sauf UI_Unbox, comme RevealController).
PROPS.ScreenGui.DisplayOrder = PROPS.ScreenGui.DisplayOrder or 0
local playerGui = P1.PlayerGui
local client = StarterPlayerScripts.Client
local ctrl = folder(client, "ControllersL881")
local ui = folder(ctrl, "UI")
local motionModule = moduleScript(ui, "Motion", "client/Controllers/UI/Motion.luau")
moduleScript(ui, "Appear", "client/Controllers/UI/Appear.luau")
local hudMaskModule = moduleScript(ui, "HudMask", "client/Controllers/UI/HudMask.luau")
local notifyModule = moduleScript(ctrl, "NotifyController", "client/Controllers/NotifyController.luau")
local offlineModule = moduleScript(ctrl, "OfflineController", "client/Controllers/OfflineController.luau")

local Features = requireModule(ReplicatedStorage.Shared.Config.Features, "client")
local Motion = requireModule(motionModule, "client")
local HudMask = requireModule(hudMaskModule, "client")
Motion.SetSoundPlayer(function()
	return true
end)
local ON = L881_PASS == "on"
print("-- Interrupteur (" .. L881_PASS .. ")")
check((Features.RewardsUnboxTidy == true) == ON and Features.RewardsUnboxTidyDev == false, "I1 RewardsUnboxTidy posé à " .. tostring(ON))

local function screen(name, enabled, order, attrs)
	local gui = new("ScreenGui", { Name = name, Enabled = enabled, DisplayOrder = order })
	for k, v in attrs or {} do
		gui:SetAttribute(k, v)
	end
	gui.Parent = playerGui
	return gui
end
local function sceneOn()
	HudMask.Push("Reveal", { KeepScreens = { "UI_Unbox" } })
end
local function sceneOff()
	HudMask.Pop("Reveal")
end

-- Écrans de Clément (formes du relevé de Studio) : UI_Toast.Stack.Template, UI_Offline (groupe Menu), UI_Rewards (Menu).
local toast = screen("UI_Toast", true, 30)
local stack = new("Frame", { Name = "Stack", Size = UDim2.fromScale(0.27, 0.2) }, toast)
new("TextLabel", { Name = "Template", Visible = false, Text = "" }, stack)
local offline = screen("UI_Offline", false, 9, { ScreenGroup = "Menu" })
new("Frame", { Name = "Root", Size = UDim2.fromScale(0.5, 0.5) }, offline)
new("TextLabel", { Name = "Amount", Text = "" }, offline)
new("TextButton", { Name = "ClaimButton" }, offline)
new("TextButton", { Name = "DoubleButton" }, offline)
local rewards = screen("UI_Rewards", false, 7, { ScreenGroup = "Menu" })
new("Frame", { Name = "Root", Size = UDim2.fromScale(0.5, 0.5) }, rewards)
local unbox = screen("UI_Unbox", false, 20)
new("Frame", { Name = "Root", Size = UDim2.fromScale(0.5, 0.5) }, unbox)

-- Écran de chargement passé (Shared/LoadingGate : sans lui, le faux Roblox n'a pas time()).
local LoadingGate = requireModule(ReplicatedStorage.Shared.LoadingGate, "client")
P1:SetAttribute(LoadingGate.Attribute, true)
local Notify = requireModule(notifyModule, "client")
local Offline = requireModule(offlineModule, "client")
taskLib.spawn(Notify.Start)
taskLib.spawn(Offline.Start)
step(0.1)

---------------------------------------------------------------- 5. Messages du bas pendant l'ouverture
print("-- Point 5 : UI_Toast pendant l'ouverture")
Notify.Show("Hors scène", "Info")
step(0.1)
check(#Notify.GetShown() == 1 and #Notify.GetPending() == 0, "T1 hors scène : montré tout de suite (inchangé)")
step(4)
check(#Notify.GetShown() == 0, "T2 parti après sa tenue")
sceneOn()
step(0.1)
Notify.Show("Quest complete!", "Success")
step(0.2)
if ON then
	check(#Notify.GetShown() == 0 and #Notify.GetPending() == 1, "T3 allumé : pendant la scène, le message attend")
else
	check(#Notify.GetShown() == 1, "T3 coupé : montré par-dessus la scène (le défaut, constaté)")
end
Notify.Show("Quest complete!", "Success")
step(0.2)
if ON then
	check(#Notify.GetPending() == 1 and Notify.GetPending()[1].Count == 2, "T4 allumé : le même message attendu deux fois est compté (×2)")
end
sceneOff()
step(0.1)
local shown = Notify.GetShown()
check(#shown == 1 and shown[1].Message == "Quest complete!", "T5 fin de scène : le message est à l'écran")
check(#Notify.GetPending() == 0, "T6 plus rien n'attend")
step(4)

---------------------------------------------------------------- 6. UI_Offline et la fin d'un masque
print("-- Point 6 : UI_Offline")
P1:SetAttribute("OfflinePending", 64900)
step(4) -- Offline.OpenDelay (3 s) puis une vérification
check(offline.Enabled, "O1 gain en attente : UI_Offline ouvert (inchangé)")
Motion.Open(rewards) -- une fenêtre du même groupe (Menu) : Offline se ferme, la somme reste en attente
step(0.6)
check(rewards.Enabled and not offline.Enabled, "O2 récompenses ouvertes : UI_Offline fermé")
sceneOn() -- le colis du jour s'ouvre : masque de scène
step(0.1)
Motion.Close(rewards) -- les récompenses se ferment, le groupe est libre pendant la scène
HudMask.NoteClosed(rewards) -- ce que fait UI/Motion.Close en jeu (PanelFocus allumé) pour un écran masqué
step(1.5)
check(not offline.Enabled, "O3 pendant la scène : rien d'ouvert à l'écran (masque)")
if ON then
	check(HudMask.IsShown(offline) == false, "O4 allumé : pas rouvert sous le masque (rien de gardé « allumé »)")
else
	check(HudMask.IsShown(offline) == true, "O4 coupé : rouvert sous le masque, gardé « allumé » par HudMask (le défaut)")
end
sceneOff()
if ON then
	check(not offline.Enabled, "O5 allumé : fin du masque, l'écran ne surgit pas avec elle")
else
	check(offline.Enabled, "O5 coupé : la fin du masque le rallume d'un coup (le défaut, constaté)")
end
step(1)
check(offline.Enabled, "O6 après la scène : UI_Offline rouvert, la somme attend toujours")
check(P1:GetAttribute("OfflinePending") == 64900, "O7 aucune somme touchée")
summary()
