---------------------------------------------------------------- finitions2412 : carte « pas assez d'argent », manette, pastilles, aides
-- Boutique v38 de Clément (banc boutiquev38) : trois packs d'argent. Revenu 100 $/s, donc 10 min = 60 000 $, 1 h = 360 000 $,
-- 12 h = 4 320 000 $. Prix de Roblox du banc : 1029, 1119, 1699. Attentes en littéraux.
do
local ON = FIN_PASS == "on"
local logged = #LOG -- avertissements du démarrage : contrôleurs voisins absents de ce monde
V2.DisplayOrder = 7
local Cash = clientModule("CashShortController")
local OFFER = PLAYER_GUI:FindFirstChild("UI_CashShop")
local function packs(count) return OFFER.Window:FindFirstChild("Packs" .. count) end
local function shown() return packShopShown(OFFER) end
local function wait(seconds)
	flush()
	advance(seconds)
	flush()
end
for _, object in V2:GetDescendants() do -- le défilement jusqu'à une carte lit sa place
	if object:IsA("GuiObject") and object.AbsolutePosition == nil then
		object.AbsolutePosition, object.AbsoluteSize = Vector2.new(0, 0), Vector2.new(10, 10)
	end
end
local function closeShop()
	if V2.Enabled then
		click(v2El(V2, "CloseButton"))
		wait(1.5)
	end
end
closeShop()
check(V2.Enabled == false, "départ : boutique fermée")
local prompts, fires = #MARKET.prompts, #NET_FIRES
local function short(missing, name)
	NET_HANDLERS.CashShort(missing, name)
	wait(0.5)
end
if ON then
	---------------------------------------------------------------- 1. la petite boutique (souris), packs et prix de la boutique v38
	section("1 petite boutique : seulement les packs qui suffisent")
	FIN.tweens = {}
	short(7000, "Plunger")
	check(not V2.Enabled and shown() == "Packs3 : Cash10 +$60K 1029, Cash60 +$360K 1119, Cash720 +$4.3M 1699", `7 000 $ manquent : les trois, au prix de Roblox ({shown()})`)
	check(packShopHeader(OFFER) == "You need $7K more | to buy Plunger | ", packShopHeader(OFFER))
	local opening = nil
	for _, tween in FIN.tweens do
		if tween.On == "Packs3" and opening == nil then
			opening = tween
		end
	end
	check(opening ~= nil and near(opening.To, 1) and near(opening.Anchor.X, 0.5) and near(opening.Anchor.Y, 0.5), `ouverture : grandit depuis le centre ({if opening then `{opening.From}, {opening.To}` else "aucune"})`)
	local price, icon = packs(3).Cash60.BuyButton.Content.Price, packs(3).Cash60.BuyButton.Content.RobuxIcon
	wait(1)
	check(price.Position ~= UDim2.fromScale(0.45, 0.14) and icon.Position ~= UDim2.fromScale(0.17, 0.1), `prix et icône centrés ensemble (L-981) ({tostring(price.Position)}, {tostring(icon.Position)})`)
	short(100000, "Slap Hand")
	check(shown() == "Packs2 : Cash60 +$360K 1119, Cash720 +$4.3M 1699", `100 000 $, encore ouverte : 1 h et 12 h ({shown()})`)
	short(4320000, "Slap Hand")
	check(shown() == "Packs1 : Cash720 +$4.3M 1699", `4 320 000 $ : 12 heures, au dollar près ({shown()})`)
	click(packs(1).CloseButton)
	wait(1)
	short(4320001, "Slap Hand")
	check(shown() == "fermée" and not V2.Enabled, `un dollar de plus : rien ne s'ouvre ({shown()}, {tostring(V2.Enabled)})`)

	section("1 petite boutique : l'achat ne part que de BuyButton")
	short(7000, "Plunger")
	wait(6)
	check(#MARKET.prompts == prompts, "ouverte 6 s : aucune fenêtre d'achat")
	click(packs(3).CloseButton)
	wait(1)
	check(shown() == "fermée" and #MARKET.prompts == prompts, "CloseButton : fermée, rien d'acheté")
	short(100000, "Slap Hand")
	click(packs(2).Cash60.BuyButton)
	wait(1)
	check(#MARKET.prompts == prompts + 1 and MARKET.prompts[#MARKET.prompts].id == 3735788938, `BuyButton : une fenêtre, le pack d'1 heure ({#MARKET.prompts - prompts})`)
	prompts = #MARKET.prompts
	check(#NET_FIRES == fires, "rien n'est envoyé au serveur")
end

---------------------------------------------------------------- 2. la carte à la manette, par-dessus une fenêtre
section(`2 carte à la manette ({FIN_PASS})`)
local essai = PLAYER_GUI:FindFirstChild("UI_Essai")
FIN.input("Gamepad")
essai.Enabled = true
wait(0.5)
check(FIN.gui.SelectedObject == essai.Root.FirstButton, "fenêtre dessous : son bouton choisi")
short(100000, "Slap Hand")
do -- PadFixes2412 ou non : écran neuf du 25/12, fenêtre comme les autres (Motion.SetCloser)
	local first = FIN.gui.SelectedObject
	check(OFFER.Enabled and first ~= nil and first:IsDescendantOf(packs(2)) and first.Name == "BuyButton", `petite boutique par-dessus : un de ses BuyButton choisi ({tostring(first)})`)
	FIN.select(packs(2).Cash720.BuyButton)
	wait(0.5)
	check(FIN.gui.SelectedObject == packs(2).Cash720.BuyButton, "le joueur va sur l'autre pack : la sélection y reste")
	check(FIN.pressB() == true, "B : pris")
	wait(1)
	check(not OFFER.Enabled and essai.Enabled and FIN.gui.SelectedObject == essai.Root.FirstButton, "B : la carte seule se ferme, la fenêtre dessous reprend la sélection")
	check(#MARKET.prompts == prompts, "B n'achète rien")
	short(100000, "Slap Hand")
	FIN.select(packs(2).Cash60.BuyButton)
	FIN.pressA()
	wait(1)
	check(#MARKET.prompts == prompts + 1 and MARKET.prompts[#MARKET.prompts].id == 3735788938 and not OFFER.Enabled, `A sur BuyButton : une fenêtre d'achat, la carte se ferme ({#MARKET.prompts - prompts})`)
	prompts = #MARKET.prompts
end
essai.Enabled = false
wait(0.5)
check(FIN.gui.SelectedObject == nil, "plus de fenêtre : la sélection est rendue")
for _, name in { "KeyboardAndMouse", "Touch" } do
	FIN.input(name)
	short(100000, "Slap Hand")
	check(OFFER.Enabled and FIN.gui.SelectedObject == nil, `{name} : carte ouverte, aucune sélection`)
	click(packs(2).CloseButton)
	wait(1)
	check(not OFFER.Enabled, `{name} : CloseButton la ferme`)
end

---------------------------------------------------------------- 3. la boîte aux lettres
section(`3 boîte aux lettres ({FIN_PASS})`)
local feedback = PLAYER_GUI:FindFirstChild("UI_Feedback")
local window = feedback.Window
local prompt = Workspace:FindFirstChild("Mailbox"):FindFirstChildOfClass("ProximityPrompt")
local Feedback = clientModule("FeedbackController")
local function sent()
	local list = {}
	for _, fire in NET_FIRES do
		if fire.name == "SendFeedback" then
			table.insert(list, fire.args[1])
		end
	end
	return list
end
local function openBox()
	prompt.Triggered:Fire(P1)
	wait(0.5)
end
FIN.input("Gamepad")
openBox()
check(feedback.Enabled, "invite : l'écran s'ouvre")
if ON then
	check(FIN.gui.SelectedObject == window.BugButton, `BUG choisi, pas la croix ({tostring(FIN.gui.SelectedObject)})`)
	FIN.select(window.IdeaButton)
	FIN.pressA()
	wait(0.3)
	check(window.IdeaButton.Pressed.Visible and not window.BugButton.Pressed.Visible, "A sur IDEA : IDEA enfoncé")
	FIN.select(window.MessageBox)
	wait(0.5)
	check(FIN.gui.SelectedObject == window.MessageBox, "la case du message garde la sélection (Roblox y ouvre le clavier)")
	window.MessageBox.Text = "More zones would be great"
	FIN.select(window.SendButton)
	FIN.pressA()
	check(#sent() == 1 and sent()[1] == "[IDEA] More zones would be great", `A sur SEND : envoyé une fois ({#sent()}, {tostring(sent()[1])})`)
	NET_HANDLERS.FeedbackResult("Sent", "Thanks!")
	wait(2)
	check(not feedback.Enabled and FIN.gui.SelectedObject == nil, "merci : fermée, la sélection est rendue")
	openBox()
	check(FIN.pressB() == true and not feedback.Enabled and FIN.gui.SelectedObject == nil, "B : pris, fermée, le perso remarche")
	check(Feedback.IsOpen() == false, "fermée pour son contrôleur aussi")
	check(FIN.pressB() == false, "B sans fenêtre : laissé au jeu")
	openBox()
	FIN.pressB()
	wait(0.5)
	check(not feedback.Enabled, "rouverte puis refermée par B")
else
	check(FIN.gui.SelectedObject == nil, "coupé : aucune sélection, comme avant")
	check(FIN.pressB() == false and feedback.Enabled, "coupé : B laissé au jeu, l'écran reste, comme avant")
	click(window.Header.CloseButton)
	wait(0.5)
end
for _, name in { "KeyboardAndMouse", "Touch" } do
	FIN.input(name)
	openBox()
	check(feedback.Enabled and FIN.gui.SelectedObject == nil, `{name} : ouverte, aucune sélection`)
	click(window.BugButton)
	check(window.BugButton.Pressed.Visible and not window.IdeaButton.Pressed.Visible, `{name} : BUG choisi`)
	click(window.Header.CloseButton)
	wait(0.5)
	check(not feedback.Enabled, `{name} : la croix ferme`)
end

---------------------------------------------------------------- 4. la bulle des pastilles
section(`4 bulle des pastilles ({FIN_PASS})`)
Workspace:SetAttribute("ServerLuck", nil)
P1:SetAttribute("CashX2Until", Workspace:GetServerTimeNow() + 600)
Workspace:SetAttribute("LiveEvent", "ItemRain")
Workspace:SetAttribute("LiveEventEndsAt", Workspace:GetServerTimeNow() + 600)
wait(1.5)
local Pills = clientModule("EventPillsController")
local keys = Pills.GetState().Pills
local pillsScreen = PLAYER_GUI:FindFirstChild("UI_EventPills")
check(pillsScreen ~= nil and #keys >= 2, `au moins deux pastilles ({table.concat(keys, " ")})`)
local first, second = pillsScreen.Pills["Pill_" .. keys[1]], pillsScreen.Pills["Pill_" .. keys[2]]
local function open()
	return `{tostring(first.Bubble.Visible)} {tostring(second.Bubble.Visible)}`
end
FIN.input("KeyboardAndMouse")
first.Hit.MouseEnter:Fire()
check(open() == "true false", `souris : le survol ouvre ({open()})`)
first.Hit.MouseLeave:Fire()
check(open() == "false false", "souris : la sortie ferme")
click(first.Hit)
check(open() == "false false", "souris : le clic n'ouvre pas, comme avant")
FIN.input("Touch")
click(first.Hit)
check(open() == "true false", "doigt : le toucher ouvre")
wait(5.2)
check(open() == "false false", "doigt : refermée seule après 5 s")
click(first.Hit)
click(first.Hit)
check(open() == "false false", "doigt : le deuxième toucher ferme")
FIN.select(first.Hit)
check(open() == "false false", "une sélection au doigt n'ouvre rien")
FIN.select(nil)
FIN.input("Gamepad")
FIN.select(first.Hit)
if ON then
	check(open() == "true false" and first.Bubble.BubbleName.Text ~= "", `manette : pastille choisie, bulle ouverte ({open()})`)
	wait(7)
	check(open() == "true false", "manette : ouverte tant que la pastille est choisie")
	FIN.select(second.Hit)
	check(open() == "false true", `manette : la suivante, sa bulle seule ({open()})`)
	check(FIN.pressB() == true and open() == "false false" and FIN.gui.SelectedObject == nil, "B : la sélection est rendue, la bulle se ferme")
	FIN.select(first.Hit)
	FIN.input("KeyboardAndMouse")
	check(open() == "false false", "retour à la souris : la bulle ne reste pas")
	first.Hit.MouseEnter:Fire()
	check(open() == "true false", "puis le survol marche comme avant")
	first.Hit.MouseLeave:Fire()
else
	check(open() == "false false", "coupé : rien ne s'ouvre à la manette, comme avant")
end
FIN.select(nil)

---------------------------------------------------------------- 5. aides des touches
section(`5 aides L1, R1 et B ({FIN_PASS})`)
local bar, back = PLAYER_GUI:FindFirstChild("UI_Hotbar").Bar, PLAYER_GUI:FindFirstChild("UI_PadHints").PadBack
local function hints()
	return `{tostring(bar.PadPrev.Visible)} {tostring(bar.PadNext.Visible)} {tostring(back.Visible)}`
end
FIN.input("KeyboardAndMouse")
essai.Enabled = true
wait(0.5)
check(hints() == "false false false", `souris, fenêtre ouverte : aucune aide ({hints()})`)
FIN.input("Touch")
wait(0.5)
check(hints() == "false false false", "doigt : aucune aide")
essai.Enabled = false
FIN.input("Gamepad")
wait(0.5)
if ON then
	check(hints() == "true true false", `manette : L1 et R1, pas B sans fenêtre ({hints()})`)
	check(bar.PadPrev.Image == "touche:ButtonL1" and bar.PadNext.KeyIcon.Image == "touche:ButtonR1", `images de la manette branchée ({bar.PadPrev.Image}, {bar.PadNext.KeyIcon.Image})`)
	essai.Enabled = true
	wait(0.5)
	check(hints() == "true true true" and back.KeyIcon.Image == "touche:ButtonB", `fenêtre ouverte : B aussi ({hints()}, {back.KeyIcon.Image})`)
	check(FIN.pressB() == true, "et B la ferme")
	wait(1)
	check(not essai.Enabled and hints() == "true true false", "fermée : l'aide B part")
	local offline = PLAYER_GUI:FindFirstChild("UI_Offline")
	offline.Enabled = true
	wait(0.5)
	check(hints() == "true true false" and FIN.pressB() == false, "UI_Offline, que B ne ferme pas : pas d'aide B")
	offline.Enabled = false
	-- vrai masque des fenêtres : tout est caché, sauf l'aide B
	local ui = CONTROLLERS:FindFirstChild("UI")
	local HudMask, PanelFocus = requireModule(ui:FindFirstChild("HudMask"), "client"), requireModule(ui:FindFirstChild("PanelFocus"), "client")
	essai.Enabled = true
	HudMask.Push("Essai", PanelFocus.Spec({ essai }, { "UI_Essai" }))
	wait(0.5)
	check(PLAYER_GUI:FindFirstChild("UI_Hotbar").Enabled == false and PLAYER_GUI:FindFirstChild("UI_PadHints").Enabled and back.Visible, "sous une fenêtre qui masque tout : la barre est cachée, l'aide B reste")
	HudMask.Pop("Essai")
	for _, name in { "Touch", "KeyboardAndMouse" } do
		FIN.input("Gamepad")
		wait(0.3)
		check(hints() == "true true true", `avant de passer à {name} : trois aides`)
		FIN.input(name)
		check(hints() == "false false false", `{name} : toutes cachées tout de suite ({hints()})`)
	end
	essai.Enabled = false
	bar.PadNext:Destroy()
	back:Destroy()
	FIN.input("Gamepad")
	wait(0.5)
	check(bar.PadPrev.Visible, "aides absentes : les autres marchent")
else
	essai.Enabled = true
	wait(0.5)
	check(hints() == "false false false" and bar.PadPrev.Image == "", `coupé : rien de montré ni d'écrit ({hints()})`)
end
FIN.input("KeyboardAndMouse")
local complaints = {}
for index, line in LOG do
	if index > logged and line.kind == "WARN" and line.side == "client" then
		table.insert(complaints, line.text)
	end
end
check(#complaints == 0, `aucun avertissement du client ({table.concat(complaints, " ; ")})`)
summary(`finitions2412 {FIN_PASS}`)
end
