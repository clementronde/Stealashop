---------------------------------------------------------------- bandeau2212 : carte d'un pack d'argent acheté (client)
-- Vrais PurchasedCardController, HudMask, Motion, NotifyController, Net ; ChaseController bouchonné (CHASE.chased).
for _, name in { "RarityFx", "HudMask", "Appear" } do
	if UI_FOLDER:FindFirstChild(name) == nil then
		moduleScript(UI_FOLDER, name, `client/Controllers/UI/{name}.luau`)
	end
end
local CARD = moduleScript(CONTROLLERS, "PurchasedCardController", "client/Controllers/PurchasedCardController.luau")
local CHASE = requireModule(CHASE_MODULE, "client")
local NetServer = requireModule(ReplicatedStorage.Shared.Net.Net, "server")
local HudMask = requireModule(UI_FOLDER.HudMask, "client")
local Motion = requireModule(MOTION_MODULE, "client")
local Feel = requireModule(FEEL_MODULE, "client")

local function buildCard(parent, without)
	local gui = new("ScreenGui", { Name = "UI_Obtained", Enabled = false })
	new("Frame", { Name = "Dim", Size = UDim2.fromScale(1, 1) }, gui)
	local card = new("Frame", { Name = "Card", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.5, 0.5) }, gui) -- 640 × 360, coin (320, 180)
	new("ImageLabel", { Name = "Case", Size = UDim2.fromScale(1, 1) }, card)
	new("ImageLabel", { Name = "Icon", Image = "rbxassetid://exemple" }, card)
	new("TextLabel", { Name = "Title", Text = "PURCHASED!" }, card)
	new("TextLabel", { Name = "Tag", Text = "EXEMPLE" }, card)
	new("TextLabel", { Name = "ItemName", Text = "Exemple" }, card)
	-- Maquette : icône de 64 px (x 480 à 544), texte de 160 px centré dans Gain (x 480 à 800) : bord gauche 560, écart 16 px.
	new("ImageLabel", { Name = "GainIcon", Position = UDim2.fromScale(0.25, 0.6), Size = UDim2.fromScale(0.1, 0.1) }, card)
	if without ~= "Gain" then
		local gain = new("TextLabel", { Name = "Gain", Text = "+$1,234,567,890", TextBounds = Vector2.new(160, 20), Position = UDim2.fromScale(0.25, 0.6), Size = UDim2.fromScale(0.5, 0.1) }, card)
		gain:GetPropertyChangedSignal("Text"):Connect(function()
			gain.TextBounds = Vector2.new(#gain.Text * 10, 20)
		end)
	end
	new("TextButton", { Name = "OkButton", Text = "OK", Position = UDim2.fromScale(0.3, 0.8), Size = UDim2.fromScale(0.4, 0.15) }, card)
	gui.Parent = parent
	return gui
end
local gui = buildCard(PLAYER_GUI)
local starter = new("ScreenGui", { Name = "UI_Obtained", Enabled = false }, StarterGuiStub)
local hud = new("ScreenGui", { Name = "UI_HUD", Enabled = true }, PLAYER_GUI)
local closed = new("ScreenGui", { Name = "UI_Index", Enabled = false }, PLAYER_GUI)
local alert = new("ScreenGui", { Name = "UI_TheftAlert", Enabled = true }, PLAYER_GUI)
local shop = new("ScreenGui", { Name = "UI_RobuxShop_v2", Enabled = true }, PLAYER_GUI)
local shopCard = new("Frame", { Name = "Offer_Cash30" }, shop)
new("ImageLabel", { Name = "Icon", Image = "rbxassetid://boutique-30" }, shopCard)
new("Decal", { Name = "UI_Icon_DP_Cash_1", Texture = "rbxassetid://pack-10" }, folder(ASSETS, "UiIcons"))
local toast, stack = makeToast()
local function toasts(pattern)
	local n = 0
	for _, d in stack:GetDescendants() do
		if d.ClassName == "TextLabel" and d.Name ~= "Template" and string.find(d.Text, pattern, 1, true) then
			n += 1
		end
	end
	return n
end
local Notify = requireModule(NOTIFY_MODULE, "client")
if Notify.Start then
	taskLib.spawn(Notify.Start)
end
local Card = requireModule(CARD, "client")
taskLib.spawn(Card.Start)
fine(0.1)
local function buy(key, amount)
	NetServer.Server.PurchaseShown:Fire(P1, key, amount, `+msg-{key} added to your cash!`)
end
local function tap(x, y)
	gui.Dim.InputBegan:Fire({ UserInputType = "Enum.UserInputType.Touch", Position = Vector3.new(x, y, 0) })
end
local function ok()
	gui.Card.OkButton.Activated:Fire()
end
local function free()
	return hud.Enabled == true and shop.Enabled == true and closed.Enabled == false and toast.Parent ~= nil and not HudMask.IsActive()
end
local function open(key)
	return gui.Enabled == true and Card.GetState().Shown == key
end

print("\n== M. Montant et textes")
buy("Cash10", 2600000)
fine(0.3)
check(open("Cash10"), "carte ouverte")
check(gui.Card.Gain.Text == "+$2.6M", `montant du serveur ({gui.Card.Gain.Text})`)
check(gui.Card.Tag.Text == "CASH PACK" and gui.Card.ItemName.Text == "10 MINUTES OF CASH" and gui.Card.Title.Text == "PURCHASED!", "CASH PACK, nom du pack, titre de Clément")
check(gui.Card.Icon.Image == "rbxassetid://pack-10", `image du pack (Decal de la boutique : {gui.Card.Icon.Image})`)
-- « +$2.6M » = 6 caractères = 60 px, centré dans 480 à 800 : bord gauche 610 ; droite de l'icône à 594, gauche à 530
check(near(gui.Card.GainIcon.AbsolutePosition.X, 530, 0.5), `GainIcon à gauche du texte, écart de la maquette ({gui.Card.GainIcon.AbsolutePosition.X})`)
check(hud.Enabled == false and shop.Enabled == false, "reste de l'UI caché (HUD, boutique)")
check(alert.Enabled == true, "l'alerte de vol reste")
check(toasts("added to your cash") == 0, "pas de petit message en plus")
check(gui.Dim.Selectable == false, "manette : Dim jamais choisi")

print("\n== F. Fermeture")
tap(640, 360)
fine(0.5)
check(open("Cash10"), "toucher dans la carte : rien")
tap(10, 10)
fine(0.5)
check(gui.Enabled == false and Card.GetState().Shown == nil, "toucher sur Dim : fermée")
check(free(), "UI rendue telle quelle (boutique ouverte, Index fermé)")
buy("Cash30", 500)
fine(0.3)
check(open("Cash30") and gui.Card.Gain.Text == "+$500" and gui.Card.ItemName.Text == "30 MINUTES OF CASH", "achat suivant : 500 $")
check(gui.Card.Icon.Image == "rbxassetid://boutique-30", "sans Decal : l'image de la carte de la boutique")
check(near(gui.Card.GainIcon.AbsolutePosition.X, 535, 0.5), `GainIcon suit le nouveau texte, 50 px ({gui.Card.GainIcon.AbsolutePosition.X})`)
ok()
fine(0.5)
check(gui.Enabled == false and free(), "OkButton : fermée, UI rendue")
do
	local popup = requireModule(ReplicatedStorage.Shared.Config.Gamepad, "client").Popups.UI_Obtained
	check(popup ~= nil and popup.Module == "PurchasedCardController" and type(Card[popup.Close]) == "function", "manette : ButtonB appelle Close (Config/Gamepad.Popups)")
	buy("Cash10", 1)
	fine(0.3)
	Card[popup.Close]()
	fine(0.5)
	check(gui.Enabled == false and free(), "Close : fermée, UI rendue")
end

print("\n== Q. File : une à la fois, dans l'ordre, aucune perdue")
buy("Cash10", 100)
buy("Cash30", 200)
fine(0.05)
buy("Cash60", 300)
fine(0.5)
local order = {}
for _ = 1, 3 do
	table.insert(order, gui.Card.Gain.Text)
	ok()
	fine(0.8)
end
check(table.concat(order, " ") == "+$100 +$200 +$300", `ordre ({table.concat(order, " ")})`)
check(gui.Enabled == false and free(), "file vide : UI rendue")

print("\n== W. Attente : vol, magasin, ouverture, poursuite, arrivée")
local function waits(label, on, off)
	on()
	buy("Cash10", 700)
	fine(1)
	check(gui.Enabled == false and Card.GetState().Waiting == 1, `{label} : la carte attend`)
	off()
	fine(0.5)
	check(open("Cash10") and gui.Card.Gain.Text == "+$700", `{label} fini : elle s'ouvre`)
	-- et l'inverse : le moment arrive carte ouverte
	on()
	fine(0.6)
	check(gui.Enabled == false and not HudMask.IsActive("PurchasedCard"), `{label} carte ouverte : rangée, son masque retiré`)
	off()
	fine(0.6)
	check(open("Cash10") and gui.Card.Gain.Text == "+$700", `{label} fini : elle revient`)
	ok()
	fine(0.5)
	check(free(), `{label} : UI rendue`)
end
local function attribute(name, value)
	return function() P1:SetAttribute(name, value) end, function() P1:SetAttribute(name, nil) end
end
waits("objet porté", attribute("Carrying", "Epic"))
waits("dans un magasin", attribute("StealthStore", "Store_1"))
waits("ouverture d'un colis", attribute("RevealProtected", true))
waits("poursuite", function() CHASE.chased = true end, function() CHASE.chased = false end)
waits("capture", function() HudMask.Push("Catch", { KeepScreens = { "UI_Caught" } }) end, function() HudMask.Pop("Catch") end)
do
	local escape = makeEscape()
	Feel.Escape("Premium", "Rare")
	buy("Cash10", 700)
	fine(1)
	check(gui.Enabled == false and Feel.GetEscapeState().Active == true, "écran d'arrivée : la carte attend")
	fine(2.5)
	check(open("Cash10"), "arrivée finie : elle s'ouvre")
	ok()
	fine(0.5)
	escape:Destroy()
end

print("\n== D. Mort et réapparition, écran éteint par un autre code")
buy("Cash10", 800)
fine(0.4)
gui:Destroy()
fine(0.5)
check(Card.GetState().Waiting == 1 and free(), "écran détruit : la carte attend sa copie, l'UI n'est pas bloquée")
check(toasts("msg-Cash10") == 0, "pas de message pendant la réapparition")
gui = buildCard(PLAYER_GUI)
fine(0.5)
check(open("Cash10") and gui.Card.Gain.Text == "+$800", "remontrée sur la copie neuve")
ok()
fine(0.5)
check(gui.Enabled == false and free(), "son OkButton marche, UI rendue")
buy("Cash10", 800)
fine(0.4)
gui.Enabled = false
fine(0.5)
check(free() and Card.GetState().Shown == nil, "éteinte par un autre code : le masque ne reste pas")

print("\n== N. Fenêtre ouverte (PanelFocus) : la carte n'est pas cachée par son masque")
check(table.find(UiMotionC.PanelFocus.Keep, "UI_Obtained") ~= nil, "UI_Obtained gardé sous le masque des fenêtres")

print("\n== A. Écran absent ou incomplet : le message d'avant")
gui:Destroy()
starter:Destroy()
buy("Cash10", 900)
fine(0.5)
check(toasts("msg-Cash10 added to your cash!") == 1 and Card.GetState().Waiting == 0, "UI_Obtained absent : le message")
check(free(), "rien de masqué")
gui = buildCard(PLAYER_GUI, "Gain")
buy("Cash30", 900)
fine(0.5)
check(toasts("msg-Cash30 added to your cash!") == 1 and gui.Enabled == false, "sans Gain : le message, carte jamais ouverte")
check(not logHas("en erreur", "WARN"), "aucune erreur")
summary()
