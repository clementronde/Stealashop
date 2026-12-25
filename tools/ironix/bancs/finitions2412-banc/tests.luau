---------------------------------------------------------------- finitions2412 : carte « pas assez d'argent », manette, pastilles, aides
-- Boutique v38 de Clément (banc boutiquev38) : trois packs d'argent. Revenu 100 $/s, donc 10 min = 60 000 $, 1 h = 360 000 $,
-- 12 h = 4 320 000 $. Prix de Roblox du banc : 1029, 1119, 1699. Attentes en littéraux.
do
local ON = FIN_PASS == "on"
local logged = #LOG -- avertissements du démarrage : contrôleurs voisins absents de ce monde
V2.DisplayOrder = 7
local Cash = clientModule("CashShortController")
local OFFER = PLAYER_GUI:FindFirstChild("UI_CashOffer")
local card = OFFER.Card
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
local function images()
	local shown = {}
	for _, image in card.PackImages:GetChildren() do
		if image.Visible then
			table.insert(shown, image.Name)
		end
	end
	return table.concat(shown, " ")
end
local function both(parent, name)
	local text, shadow = parent:FindFirstChild(name).Text, parent:FindFirstChild("F2R_Shadow_" .. name).Text
	return if text == shadow then text else `{text} / ombre {shadow}`
end

if ON then
	---------------------------------------------------------------- 1. la carte (souris)
	section("1 carte : le pack proposé")
	FIN.tweens = {}
	short(7000, "Plunger")
	check(OFFER.Enabled and not V2.Enabled, "7 000 $ manquent : la carte, pas la boutique")
	check(both(card, "Message") == "NOT ENOUGH CASH!", `Message : le texte de Clément, pas touché ({both(card, "Message")})`)
	check(both(card, "ItemName") == "Plunger" and both(card, "Missing") == "You need $7K more", `ItemName, Missing ({both(card, "ItemName")}, {both(card, "Missing")})`)
	check(both(card, "PackAmount") == "+$60K", `PackAmount : le montant du pack de 10 min ({both(card, "PackAmount")})`)
	check(images() == "Cash10", `PackImages : Cash10 seule ({images()})`)
	check(both(card.BuyButton, "Price") == "1029", `Price : le chiffre de Roblox, rien d'autre ({both(card.BuyButton, "Price")})`)
	local opening = nil
	for _, tween in FIN.tweens do
		if tween.On == "Card" and opening == nil then
			opening = tween
		end
	end
	check(opening ~= nil and near(opening.From, 0.9) and near(opening.To, 1) and near(opening.Time, 0.15), `ouverture : 0,9 à 1 en 0,15 s ({if opening then `{opening.From}, {opening.To}, {opening.Time}` else "aucune"})`)
	check(opening ~= nil and near(opening.Anchor.X, 0.5) and near(opening.Anchor.Y, 0.5), "ouverture : depuis le centre de la carte")
	check(near(card.AnchorPoint.X, 0) and card.Position == UDim2.fromScale(0.2, 0.2) and card:FindFirstChildOfClass("UIScale") == nil, `ensuite : place de Clément rendue ({tostring(card.Position)})`)
	short(100000, "Slap Hand")
	check(images() == "Cash60" and both(card, "PackAmount") == "+$360K" and both(card.BuyButton, "Price") == "1119", `100 000 $ manquent, carte encore ouverte : 1 heure, jamais 30 min que la boutique ne montre pas ({images()}, {both(card, "PackAmount")}, {both(card.BuyButton, "Price")})`)
	short(4320000, "Slap Hand")
	check(images() == "Cash720" and both(card, "PackAmount") == "+$4.3M" and both(card.BuyButton, "Price") == "1699", `4 320 000 $ : 12 heures, au dollar près ({images()}, {both(card, "PackAmount")}, {both(card.BuyButton, "Price")})`)

	section("1 carte : le plus gros pack ne couvre pas")
	short(4320001, "Slap Hand")
	check(OFFER.Enabled and not V2.Enabled and not card.BuyButton.Visible, `un dollar de plus : la carte reste, sans BUY (Cantin 25/12) ({tostring(OFFER.Enabled)}, {tostring(V2.Enabled)})`)
	check(images() == "Cash720" and both(card, "PackAmount") == "", `l'image du plus gros pack, aucun montant promis ({images()}, « {both(card, "PackAmount")} »)`)
	click(card.CloseButton)
	wait(1)
	short(9000000, "Slap Hand")
	check(OFFER.Enabled and not V2.Enabled and not card.BuyButton.Visible, "9 M$ manquent : la carte, jamais la boutique directement")
	click(card.CloseButton)
	wait(1)

	section("1 carte : l'achat ne part que de BuyButton")
	short(7000, "Plunger")
	wait(6)
	check(#MARKET.prompts == prompts, "carte ouverte 6 s : aucune fenêtre d'achat")
	click(card.CloseButton)
	wait(1)
	check(not OFFER.Enabled and #MARKET.prompts == prompts, "CloseButton : fermée, rien d'acheté")
	short(7000, "Plunger")
	click(card.MoreButton)
	wait(1.5)
	check(not OFFER.Enabled and V2.Enabled and #MARKET.prompts == prompts, "MoreButton : la boutique, rien d'acheté")
	closeShop()
	short(100000, "Slap Hand")
	click(card.BuyButton)
	wait(1)
	check(#MARKET.prompts == prompts + 1 and MARKET.prompts[#MARKET.prompts].id == 3735788938, `BuyButton : une fenêtre, le pack d'1 heure ({#MARKET.prompts - prompts})`)
	prompts = #MARKET.prompts
	card.PackImages:FindFirstChild("Cash10"):Destroy()
	short(7000, "Plunger")
	check(OFFER.Enabled and images() == "", "image du pack absente : les autres restent cachées, la carte s'ouvre")
	click(card.CloseButton)
	wait(1)
	local spare = card.PackImages
	spare.Parent = nil
	card.PackAmount:Destroy()
	short(7000, "Plunger")
	check(OFFER.Enabled, "sans PackImages ni PackAmount (facultatifs) : la carte s'ouvre")
	click(card.CloseButton)
	wait(1)
	spare.Parent = card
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
if ON then
	check(OFFER.Enabled and FIN.gui.SelectedObject == card.BuyButton, `carte par-dessus : BuyButton choisi ({tostring(FIN.gui.SelectedObject)})`)
	FIN.select(card.MoreButton)
	wait(0.5)
	check(FIN.gui.SelectedObject == card.MoreButton, "le joueur va sur MoreButton : la sélection y reste")
	check(FIN.pressB() == true, "B : pris")
	wait(1)
	check(not OFFER.Enabled and essai.Enabled and FIN.gui.SelectedObject == essai.Root.FirstButton, "B : la carte seule se ferme, la fenêtre dessous reprend la sélection")
	check(#MARKET.prompts == prompts, "B n'achète rien")
	short(100000, "Slap Hand")
	FIN.pressA()
	wait(1)
	check(#MARKET.prompts == prompts + 1 and MARKET.prompts[#MARKET.prompts].id == 3735788938 and not OFFER.Enabled, `A sur BuyButton : une fenêtre d'achat, la carte se ferme ({#MARKET.prompts - prompts})`)
	prompts = #MARKET.prompts
	short(100000, "Slap Hand")
	FIN.select(card.MoreButton)
	FIN.pressA()
	wait(1.5)
	check(V2.Enabled and #MARKET.prompts == prompts, "A sur MoreButton : la boutique")
	closeShop()
else
	check(OFFER.Enabled and FIN.gui.SelectedObject == essai.Root.FirstButton, "coupé : la sélection reste dans la fenêtre dessous, comme avant")
	click(card.CloseButton)
	wait(1)
end
essai.Enabled = false
wait(0.5)
check(FIN.gui.SelectedObject == nil, "plus de fenêtre : la sélection est rendue")
for _, name in { "KeyboardAndMouse", "Touch" } do
	FIN.input(name)
	short(100000, "Slap Hand")
	check(OFFER.Enabled and FIN.gui.SelectedObject == nil, `{name} : carte ouverte, aucune sélection`)
	click(card.CloseButton)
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
