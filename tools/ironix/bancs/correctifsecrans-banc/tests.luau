---------------------------------------------------------------- scénarios correctifsecrans (Features.ScreenFixes2212)
-- Après setup.luau du banc a50. CE_PASS = "on" (allumé : défauts corrigés) ou "off" (coupé : chaque défaut encore là).
-- Un masque = HudMask.Push avec KeepScreens vide, comme la poursuite ou une grande fenêtre. Durées et textes en dur.
local ON = CE_PASS == "on"
local playerGui = P1.PlayerGui
local ctrl = folder(StarterPlayerScripts.Client, "ControllersCE")
local ui = folder(ctrl, "UI")
for key in SOURCES do
	local name = string.match(key, "^client/Controllers/UI/([^/]+)%.luau$")
	if name then
		moduleScript(ui, name, key)
	end
end
local function controller(name)
	return moduleScript(ctrl, name, "client/Controllers/" .. name .. ".luau")
end
local HudMask = requireModule(ui.HudMask, "client")
local OfferGate = requireModule(ui.OfferGate, "client")
local Motion = requireModule(ui.Motion, "client")
local AutoOffer = requireModule(ReplicatedStorage.Shared.AutoOffer, "client")

local function screen(name)
	return new("ScreenGui", { Name = name, Enabled = false }, playerGui)
end
local function maskOn()
	HudMask.Push("CE", { KeepScreens = {} })
end
local function maskOff()
	HudMask.Pop("CE")
end
-- `fixed` attendu interrupteur allumé, son contraire (le défaut) coupé.
local function fixedIs(value, fixed, label)
	if ON then
		check(value == fixed, label)
	else
		check(value == not fixed, label .. " [coupé : le défaut d'avant]")
	end
end
local function click(button)
	button.Activated:Fire()
	step(0.05)
end

---------------------------------------------------------------- 1. UI_HelpInvite (B2)
print("-- UI_HelpInvite")
local helpGui = screen("UI_HelpInvite")
local helpCard = new("Frame", { Name = "Card" }, helpGui)
new("TextLabel", { Name = "Message" }, helpCard)
new("TextButton", { Name = "InviteButton" }, helpCard)
local helpClose = new("TextButton", { Name = "CloseButton" }, helpCard)
local HelpInvite = requireModule(controller("HelpInviteController"), "client")
taskLib.spawn(HelpInvite.Start)
local store = new("Model", { Name = "STORE_Z1" })
store.PrimaryPart = part("Bounds", SHOP_SPOT, Vector3.new(4, 4, 4), store)
store:SetAttribute("Zone", 2)
store.Parent = Workspace
addTag(store, "NPCStore")
P1:SetAttribute("Damage", 0)
P1:SetAttribute("ShownSpeed", 0)

-- a) sans la file : la minuterie de 10 s tombe pendant qu'une fenêtre cache la carte
HelpInvite.Show("Strength")
step(3)
check(helpGui.Enabled == true and HelpInvite.GetState().Shown == true, "H1 carte affichée")
maskOn()
step(1)
fixedIs(HelpInvite.GetState().Shown, true, "H2 cachée par le masque, elle va revenir : GetState la dit affichée")
step(7) -- 11 s après l'ouverture : les 10 s sont passées
maskOff()
step(0.1)
fixedIs(helpGui.Enabled, false, "H3 minuterie passée sous le masque : la carte ne revient pas")
step(30)
fixedIs(helpGui.Enabled, false, "H4 30 s plus tard : toujours éteinte (avant : collée jusqu'au X)")
helpGui.Enabled = false
-- b) masque plus court que la minuterie : la carte revient, puis s'éteint à l'heure
HelpInvite.Show("Strength")
step(1)
maskOn()
step(2)
maskOff()
step(0.1)
check(helpGui.Enabled == true, "H5 masque court : la carte revient")
step(8)
check(helpGui.Enabled == false, "H6 et s'éteint seule à 10 s")
-- c) croix : inchangée
HelpInvite.Show("Speed")
click(helpClose)
step(0.5)
check(helpGui.Enabled == false, "H7 la croix ferme la carte")
-- d) vraie capture, file commune allumée : le joueur ouvre une fenêtre, yieldToPlayer ferme sous le masque
step(100) -- Cooldown de 60 s, écart de 20 s de la file
NetS.Server.CatchScene:Fire(P1, false, "", 0)
step(2)
check(helpGui.Enabled == true and AutoOffer.Current() == "HelpInvite", "H8 capture : la carte prend son tour dans la file")
maskOn()
step(1)
check(AutoOffer.Current() == nil, "H9 fenêtre ouverte : la carte s'efface, sa place est rendue")
maskOff()
step(0.1)
fixedIs(helpGui.Enabled, false, "H10 fenêtre fermée : la carte ne revient pas")
step(30)
fixedIs(helpGui.Enabled, false, "H11 30 s plus tard : toujours éteinte")
HudMask.SetShown(helpGui, false)
-- e) montrée pendant un masque : aucune image allumée, rendue à la fin, puis éteinte à l'heure
maskOn()
HelpInvite.Show("Strength")
check(helpGui.Enabled == false, "H12 montrée sous un masque : rien à l'écran")
maskOff()
step(0.1)
check(helpGui.Enabled == true, "H13 rendue à la fin du masque")
step(10.5)
check(helpGui.Enabled == false, "H14 éteinte à l'heure")

-- f) PanelFocus coupé (Motion ne prévient alors pas HudMask) : même résultat
Workspace:SetAttribute("PanelFocusTest", false)
HelpInvite.Show("Strength")
step(1)
maskOn()
step(12)
maskOff()
step(0.1)
fixedIs(helpGui.Enabled, false, "H15 sans PanelFocus : la carte ne revient pas non plus")
HudMask.SetShown(helpGui, false)
Workspace:SetAttribute("PanelFocusTest", nil)

---------------------------------------------------------------- 2. File des offres : HideWhenClosed
print("-- OfferGate.HideWhenClosed")
step(100)
local offerGui = screen("UI_Offer")
offerGui.Enabled = true
OfferGate.Show("FreeGift")
OfferGate.HideWhenClosed("FreeGift", offerGui)
step(1)
check(OfferGate.Mine("FreeGift") == true, "O1 offre à l'écran : sa place est prise")
maskOn()
step(2)
fixedIs(OfferGate.Mine("FreeGift"), true, "O2 cachée par un masque, elle va revenir : la place est gardée")
maskOff()
step(1)
check(offerGui.Enabled == true, "O3 l'offre revient")
fixedIs(OfferGate.Mine("FreeGift"), true, "O4 toujours sa place : pas de deuxième offre par-dessus")
offerGui.Enabled = false
step(1)
check(OfferGate.Mine("FreeGift") == false, "O5 fermée : la place est rendue")

---------------------------------------------------------------- 3. UI_StarterPack
print("-- UI_StarterPack")
local packGui = screen("UI_StarterPack")
local packCard = new("Frame", { Name = "Card" }, packGui)
new("TextButton", { Name = "BuyButton" }, packCard)
local packTimer = new("TextLabel", { Name = "Timer" }, packCard)
local noThanks = new("TextButton", { Name = "NoThanksButton" }, packGui)
local packModule = controller("StarterPackOfferController")
-- Une offre par séance : un contrôleur neuf (module recopié) à chaque scénario.
local pack: any = nil
local copies = 0
local function openPack(seconds)
	step(300) -- écarts de la file (20 s, 180 s entre deux grandes offres)
	AutoOffer.Reset()
	P1:SetAttribute("StarterPackAutoOpen", nil)
	copies += 1
	local module = moduleScript(ctrl, "StarterPackOfferController" .. copies, "client/Controllers/StarterPackOfferController.luau")
	pack = requireModule(module, "client")
	P1:SetAttribute("StarterPackEndsAt", Workspace:GetServerTimeNow() + seconds)
	P1:SetAttribute("StarterPackAutoOpen", true)
	pack.Start()
	step(1)
end
openPack(60)
check(packGui.Enabled == true and packTimer.Text == "Ends in 1:00", "S1 offre ouverte, minuteur qui tourne", packTimer.Text)
maskOn()
step(10)
maskOff()
step(1)
check(packGui.Enabled == true, "S2 masque fini avant l'offre : l'offre revient")
if ON then
	check(packTimer.Text == "Ends in 0:49", "S3 minuteur à l'heure", packTimer.Text)
else
	check(packTimer.Text == "Ends in 1:00", "S3 minuteur [coupé : figé, comme avant]", packTimer.Text)
end
step(60)
fixedIs(packGui.Enabled, false, "S4 heure écoulée : l'offre se ferme")
packGui.Enabled = false
openPack(20)
maskOn()
step(30)
maskOff()
step(1)
fixedIs(packGui.Enabled, false, "S5 heure écoulée pendant le masque : l'offre ne revient pas")
packGui.Enabled = false
openPack(600)
maskOn()
step(1)
pack.Close()
maskOff()
step(1)
fixedIs(packGui.Enabled, false, "S6 Close (bouton B) sous un masque : l'offre ne revient pas")
packGui.Enabled = false
-- Masque posé pendant l'animation de fermeture (Motion) : l'extinction ne se voyait pas.
openPack(600)
noThanks.Activated:Fire()
step(0.02)
check(packGui.Enabled == true, "S7 NO THANKS : la fermeture est animée")
maskOn()
step(1)
maskOff()
step(1)
fixedIs(packGui.Enabled, false, "S8 masque pendant la fermeture animée : l'offre ne revient pas")
packGui.Enabled = false
-- Offre achetée : son minuteur la ferme puis s'arrête ; le masque arrive en pleine sortie.
openPack(600)
P1:SetAttribute("StarterPackEndsAt", nil)
for _ = 1, 100 do
	if Motion.GetState(packGui) == "Closing" then
		break
	end
	step(0.02)
end
check(packGui.Enabled == true and Motion.GetState(packGui) == "Closing", "S9 achetée : l'offre est en pleine sortie")
maskOn()
step(2)
maskOff()
step(1)
fixedIs(packGui.Enabled, false, "S10 achetée, masque en pleine sortie : l'offre ne revient pas")
packGui.Enabled = false
-- Le joueur ouvre une autre fenêtre du même groupe : Motion la ferme, puis le masque de la fenêtre la prend en pleine sortie.
packGui:SetAttribute("ScreenGroup", "Menu")
local other = screen("UI_Index")
other:SetAttribute("ScreenGroup", "Menu")
openPack(600)
Motion.Open(other)
step(0.02)
check(packGui.Enabled == true, "S11 autre fenêtre ouverte : l'offre est en pleine sortie")
maskOn()
step(2)
other.Enabled = false
maskOff()
step(1)
fixedIs(packGui.Enabled, false, "S12 autre fenêtre fermée : l'offre ne revient pas")
packGui.Enabled = false
P1:SetAttribute("StarterPackEndsAt", nil)

---------------------------------------------------------------- 4. UI_Feedback (B3)
print("-- UI_Feedback")
local fbGui = screen("UI_Feedback")
local fbWindow = new("Frame", { Name = "Window" }, fbGui)
local fbBox = new("TextBox", { Name = "MessageBox", Text = "" }, fbWindow)
local fbSend = new("TextButton", { Name = "SendButton", Active = true }, fbWindow)
local fbClose = new("TextButton", { Name = "CloseButton" }, fbWindow)
new("TextLabel", { Name = "CharCount" }, fbWindow)
local fbStatus = new("TextLabel", { Name = "Status" }, fbWindow)
local sent = 0
NetS.Server.SendFeedback:Connect(function()
	sent += 1
end)
local Feedback = requireModule(controller("FeedbackController"), "client")
Feedback.Start()
Feedback.Open()
fbBox.Text = "The treadmill is great but the guard is too fast"
click(fbSend)
check(sent == 1 and fbStatus.Text == "Sending...", "F1 message parti", sent)
NetS.Server.FeedbackResult:Fire(P1, "Cooldown", "Please wait a few seconds before sending another message.")
step(0.2)
click(fbSend) -- moins d'1 s après : Net le jette, aucune réponse
check(sent == 1 and fbStatus.Text == "Sending...", "F2 deuxième appui jeté par le débit, sans réponse", sent)
step(20)
fixedIs(fbSend.Active, true, "F3 sans réponse : SEND se rend")
fixedIs(fbStatus.Text ~= "Sending...", true, "F4 « Sending... » ne reste pas figé")
click(fbSend)
fixedIs(sent == 2, true, "F5 un nouvel appui part")
NetS.Server.FeedbackResult:Fire(P1, "TooShort", "x")
step(20)
check(fbStatus.Text == "x" and fbSend.Active == true, "F6 réponse arrivée : l'attente finie n'écrase pas son texte", fbStatus.Text)
click(fbSend)
NetS.Server.FeedbackResult:Fire(P1, "Sent", "Thanks! Your message was sent to the team.")
step(1.7)
check(fbGui.Enabled == false, "F7 envoyé : fermé 1,5 s après, comme avant")
Feedback.Open()
fbBox.Text = "Another long enough message"
click(fbSend)
NetS.Server.FeedbackResult:Fire(P1, "Sent", "Thanks! Your message was sent to the team.")
step(0.5)
click(fbClose)
Feedback.Open()
step(2)
fixedIs(fbGui.Enabled, true, "F8 refermé puis rouvert avant 1,5 s : la fenêtre rouverte reste")
Feedback.Open()
maskOn()
step(0.5)
fixedIs(Feedback.IsOpen(), true, "F9 cachée par un masque : IsOpen la dit ouverte")
Feedback.Close()
check(Feedback.IsOpen() == false, "F10 fermée sous le masque")
maskOff()
step(0.1)
fixedIs(fbGui.Enabled, false, "F11 fermée sous un masque : elle ne revient pas")
-- Écran recopié (réapparition) pendant un masque : la fenêtre ouverte l'est encore après.
Feedback.Open()
fbBox.Text = "Half written"
maskOn()
step(0.1)
local fbCopy = fbGui:Clone()
fbCopy.Enabled = false
fbCopy.Parent = playerGui
step(0.1)
HudMask.Refresh()
fbGui:Destroy()
maskOff()
step(0.1)
fixedIs(fbCopy.Enabled, true, "F12 écran recopié sous un masque : il reste ouvert")
fbCopy.Enabled = false

---------------------------------------------------------------- 5. UI_Poll
print("-- UI_Poll")
local pollGui = screen("UI_Poll")
new("TextLabel", { Name = "QuestionLabel" }, pollGui)
local pollTimer = new("TextLabel", { Name = "TimerLabel" }, pollGui)
new("TextButton", { Name = "CloseButton" }, pollGui)
local Poll = requireModule(controller("PollController"), "client")
Poll.Start()
local function sendPoll(id, seconds)
	JSON[id] = { Id = id, Question = "Next zone?", Answers = { "Bank", "Casino" }, Counts = { 0, 0 }, Total = 0, EndsAt = Workspace:GetServerTimeNow() + seconds }
	NetS.Server.PollState:Fire(P1, id)
	step(0.1)
end
local function endPoll()
	NetS.Server.PollState:Fire(P1, "")
	step(0.1)
end
sendPoll("p1", 100)
check(pollGui.Enabled == true and pollTimer.Text == "1:40", "P1 sondage montré", pollTimer.Text)
maskOn()
step(10)
maskOff()
step(1.1)
check(pollGui.Enabled == true, "P2 masque fini : le sondage revient")
local pollBefore = pollTimer.Text
step(3)
fixedIs(pollTimer.Text ~= pollBefore, true, "P3 son minuteur tourne encore")
maskOn()
endPoll()
maskOff()
step(0.1)
fixedIs(pollGui.Enabled, false, "P4 sondage fini sous un masque : il ne revient pas")
pollGui.Enabled = false
sendPoll("p2", 100)
maskOn()
step(0.1)
Poll.Close()
maskOff()
step(0.1)
fixedIs(pollGui.Enabled, false, "P5 fermé (bouton B) sous un masque : il ne revient pas")
endPoll()
pollGui.Enabled = false

---------------------------------------------------------------- 6. UI_TutorialFocus (B4)
print("-- UI_TutorialFocus")
local focusGui = screen("UI_TutorialFocus")
local focus = new("Frame", { Name = "Focus" }, focusGui)
new("UIStroke", { Name = "Veil", Enabled = true, Transparency = 0.6 }, focus)
local hotbar = screen("UI_Hotbar")
hotbar.Enabled = true
local slot = new("Frame", { Name = "Slot1", Visible = true }, hotbar)
rawset(Workspace, "CurrentCamera", nil)
local Tuto = requireModule(controller("TutorialController"), "client")
Tuto.Start()
NetS.Server.TutorialStep:Fire(P1, 3, nil, nil, nil, nil)
Tuto.SetGuiTarget(slot)
step(0.5)
check(focusGui.Enabled == true and Tuto.GetState().Focus == true, "T1 cadre posé sur la case de la barre")
maskOn() -- poursuite : la barre et le cadre sont cachés
step(1)
Tuto.SetGuiTarget(nil) -- la consigne suivante n'a pas de cadre
step(1)
maskOff()
step(0.5)
fixedIs(focusGui.Enabled, false, "T2 cadre retiré sous le masque : ni voile ni cadre au retour")
step(20)
fixedIs(focusGui.Enabled, false, "T3 20 s plus tard : toujours éteint")
Tuto.SetGuiTarget(slot)
step(0.5)
check(focusGui.Enabled == true, "T4 consigne suivante avec un cadre : il s'allume")
maskOn()
step(1)
maskOff()
step(0.5)
check(focusGui.Enabled == true and Tuto.GetState().Focus == true, "T5 même cadre avant et après le masque : il revient")
Tuto.SetGuiTarget(nil)
step(0.5)
check(focusGui.Enabled == false, "T6 cadre retiré sans masque : éteint, comme avant")
summary()
