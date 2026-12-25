--!nocheck
-- Banc argentmanque, client : vrais CashShortController, RobuxShopController, Shared/CashShort, HudMask et Motion sur l'écran v2
-- d'a208. Revenu du joueur : 10 $/s, donc Cash10 = 6 000 $, Cash30 = 18 000 $, Cash60 = 36 000 $, Cash180 = 108 000 $,
-- Cash300 = 180 000 $, Cash720 = 432 000 $ (10 $/s × 60 × minutes). Ids de PROD de Config/Monetization.
local PASS = AM_PASS
local OPENS = PASS == "client" or PASS == "carte"
local HUD = buildHud(PLAYER_GUI)
local V2 = buildRobuxShopV2(PLAYER_GUI)
moduleScript(CONTROLLERS, "CashShortController", "client/Controllers/CashShortController.luau")
moduleScript(CONTROLLERS, "ChaseController", "fake/ChaseController.luau")
local uiFolder = CONTROLLERS:FindFirstChild("UI")
if uiFolder:FindFirstChild("HudMask") == nil then
	moduleScript(uiFolder, "HudMask", "client/Controllers/UI/HudMask.luau")
end
local OFFER = nil
if PASS == "carte" then
	OFFER = make("ScreenGui", { Name = "UI_CashOffer", Enabled = false, ResetOnSpawn = false }, PLAYER_GUI)
	local card = make("Frame", { Name = "Card" }, OFFER)
	make("TextLabel", { Name = "Message", Text = "exemple" }, card)
	make("TextLabel", { Name = "ItemName", Text = "exemple" }, card)
	make("TextLabel", { Name = "Missing", Text = "exemple" }, card)
	make("TextLabel", { Name = "Price", Text = "0" }, make("TextButton", { Name = "BuyButton", Text = "" }, card))
	make("TextButton", { Name = "MoreButton", Text = "" }, card)
	make("TextButton", { Name = "CloseButton", Text = "" }, card)
end
P1:SetAttribute("Income", 10)
layoutV2(V2)
startClient()
local HudMask = requireModule(uiFolder:FindFirstChild("HudMask"), "client")
local Controller = clientModule("CashShortController")
local list = v2El(V2, "List")
local CARD_Y = { Cash10 = 1600, Cash30 = 1620, Cash60 = 1640, Cash180 = 1660, Cash300 = 1680, Cash720 = 1700 }
local function layout()
	layoutV2(V2)
	for key, y in CARD_Y do
		local card = v2Card(V2, key)
		if card then
			card.AbsolutePosition = Vector2.new(0, V2_LIST_TOP + y - list.CanvasPosition.Y)
		end
	end
end
local function settle()
	flush()
	advance(1.5)
	layout()
end
local function short(missing, name)
	NET_HANDLERS.CashShort(missing, name)
	settle()
end
local function closeShop()
	if V2.Enabled then
		click(v2El(V2, "CloseButton"))
		settle()
	end
	list.CanvasPosition = Vector2.new(0, 0)
	layout()
end
local function why()
	local last = Controller.GetState().Last
	return if last then `{last.Mode}/{tostring(last.Why)}/{tostring(last.Key)}` else "aucun"
end

section(`P0 préparation ({PASS})`)
check(type(NET_HANDLERS.CashShort) == "function", "CashShortController écoute le remote CashShort")
click(hudButton(HUD, "RobuxShopButton"))
settle()
check(V2.Enabled == true and v2Card(V2, "Cash30") ~= nil, "boutique ouverte une fois par son bouton : cartes des packs faites")
closeShop()
check(V2.Enabled == false, "boutique fermée")
local fires, prompts = #NET_FIRES, #MARKET.prompts

if not OPENS then
	section(`P1 rien ne s'ouvre ({PASS})`)
	short(7000, "Plunger")
	check(V2.Enabled == false, `refus faute d'argent : boutique fermée ({tostring(V2.Enabled)})`)
	if PASS ~= "off" then
		check(why() == "None/Closed/nil", `achats fermés : le message seul ({why()})`)
	else
		check(why() == "aucun", `interrupteur coupé : rien de lu ({why()})`)
	end
	check(#MARKET.prompts == prompts and #NET_FIRES == fires, "ni fenêtre d'achat, ni envoi au serveur")
	summary(`client {PASS}`)
	return
end

if PASS == "client" then
	section("P1 la boutique s'ouvre sur l'argent, arrêtée sur le pack qui couvre")
	short(7000, "Plunger")
	check(V2.Enabled == true, "il manque 7 000 $ : boutique ouverte")
	check(list.CanvasPosition.Y == 1620, `arrêtée sur Cash30 (18 000 $) : CanvasPosition.Y = {list.CanvasPosition.Y}`)
	check(why() == "Shop/nil/Cash30", `plan : {why()}`)
	closeShop()
	short(6000, "Sweat")
	check(V2.Enabled == true and list.CanvasPosition.Y == 1600, `il manque 6 000 $ : Cash10 (Y = {list.CanvasPosition.Y})`)
	closeShop()
	short(200000, "Treadmill")
	check(V2.Enabled == true and list.CanvasPosition.Y == 1700, `il manque 200 000 $ : Cash720 (Y = {list.CanvasPosition.Y})`)
	closeShop()
	short(500000, "Reinforced Door")
	check(V2.Enabled == true and list.CanvasPosition.Y == 1500, `il manque 500 000 $, aucun pack ne couvre : CashSection (Y = {list.CanvasPosition.Y})`)
	short(7000, "Spring Boots")
	check(V2.Enabled == true and list.CanvasPosition.Y == 1620, `boutique déjà ouverte : elle reste ouverte et défile sur Cash30 (Y = {list.CanvasPosition.Y})`)
	check(#MARKET.prompts == prompts, `aucune fenêtre d'achat sans clic ({#MARKET.prompts - prompts})`)
	check(#NET_FIRES == fires, `rien n'est envoyé au serveur ({#NET_FIRES - fires})`)
	closeShop()

	section("P2 moments interdits : le message seul")
	local function forbidden(label, key, set, clear)
		set()
		flush()
		advance(0.3)
		short(7000, "Plunger")
		check(V2.Enabled == false and why() == `None/{key}/nil`, `{label} : boutique fermée ({tostring(V2.Enabled)}, {why()})`)
		clear()
		flush()
		advance(0.3)
		closeShop()
	end
	forbidden("pendant le tuto", "Tutorial", function() P1:SetAttribute("TutorialStep", 3) end, function() P1:SetAttribute("TutorialStep", 0) end)
	forbidden("en portant un objet", "Carrying", function() P1:SetAttribute("Carrying", "uid-1") end, function() P1:SetAttribute("Carrying", nil) end)
	forbidden("poursuivi", "Chased", function() AM_CHASED = true end, function() AM_CHASED = false end)
	forbidden("dans un magasin", "InStore", function() P1:SetAttribute("StealthStore", 2) end, function() P1:SetAttribute("StealthStore", nil) end)
	forbidden("pendant une ouverture de colis", "Scene", function() P1:SetAttribute("RevealProtected", true) end, function() P1:SetAttribute("RevealProtected", nil) end)
	forbidden("pendant une cinématique (masque du HUD)", "Scene", function() HudMask.Push("Reveal", { KeepScreens = { "UI_Unbox" } }) end, function() HudMask.Pop("Reveal") end)
	short(7000, "Plunger")
	check(V2.Enabled == true and list.CanvasPosition.Y == 1620, "tout fini : la boutique s'ouvre de nouveau")
	check(#MARKET.prompts == prompts and #NET_FIRES == fires, "ni fenêtre d'achat, ni envoi au serveur")
	summary(`client {PASS}`)
	return
end

section("C1 carte UI_CashOffer présente : la carte à la place de la boutique")
local function el(path) return v2El(OFFER, path) end
short(7000, "Plunger")
check(OFFER.Enabled == true and V2.Enabled == false, `carte ouverte, boutique fermée ({tostring(OFFER.Enabled)}, {tostring(V2.Enabled)})`)
check(el("Card.Message").Text == "exemple", `Message : le texte de Clément, pas écrit (L-1039) ({el("Card.Message").Text})`)
check(el("Card.ItemName").Text == "Plunger", `ItemName : {el("Card.ItemName").Text}`)
check(el("Card.Missing").Text == "You need $7K more", `Missing : {el("Card.Missing").Text}`)
check(el("Card.BuyButton.Price").Text == "Buy", `prix pas encore lu chez Roblox : « Buy », jamais les 69 de la Config ({el("Card.BuyButton.Price").Text})`)
MARKET.info[3735788830] = { PriceInRobux = 1069 }
advance(32) -- nouvel essai de lecture du prix (30 s), puis la carte le relit
check(OFFER.Enabled == true and el("Card.BuyButton.Price").Text == "1069", `prix reçu de Roblox, carte encore ouverte : 1069 ({el("Card.BuyButton.Price").Text})`)
check(why() == "Card/nil/Cash30" and Controller.GetState().Card == "Cash30", `plan : {why()}`)
check(#MARKET.prompts == prompts, "aucune fenêtre d'achat sans clic")
click(el("Card.CloseButton"))
settle()
check(OFFER.Enabled == false and V2.Enabled == false and #MARKET.prompts == prompts, "CLOSE : carte fermée, rien d'autre")

section("C2 MORE : la boutique sur l'argent")
short(7000, "Plunger")
click(el("Card.MoreButton"))
settle()
check(OFFER.Enabled == false and V2.Enabled == true, `carte fermée, boutique ouverte ({tostring(OFFER.Enabled)}, {tostring(V2.Enabled)})`)
check(list.CanvasPosition.Y == 1620, `arrêtée sur Cash30 (Y = {list.CanvasPosition.Y})`)
check(#MARKET.prompts == prompts, "aucune fenêtre d'achat")
closeShop()

section("C3 BUY : le plus petit pack qui couvre")
short(20000, "Treadmill")
check(OFFER.Enabled == true and Controller.GetState().Card == "Cash60", `il manque 20 000 $ : pack Cash60 ({tostring(Controller.GetState().Card)})`)
click(el("Card.BuyButton"))
settle()
local p = MARKET.prompts[#MARKET.prompts]
check(#MARKET.prompts == prompts + 1 and p.kind == "Product" and p.id == 3735788938, `une fenêtre d'achat, produit Cash60 3735788938 ({#MARKET.prompts - prompts}, {if p then tostring(p.id) else "aucune"})`)
check(OFFER.Enabled == false and V2.Enabled == false, "carte fermée, boutique fermée")
check(#NET_FIRES == fires, "rien n'est envoyé au serveur")
prompts = #MARKET.prompts

section("C4 carte ouverte, puis un refus qu'aucun pack ne couvre")
short(7000, "Plunger")
check(OFFER.Enabled == true and V2.Enabled == false, "carte ouverte")
short(500000, "Reinforced Door")
check(OFFER.Enabled == true and V2.Enabled == false, `Cantin 25/12 : la carte reste, la boutique ne s'ouvre pas sans explication ({tostring(OFFER.Enabled)}, {tostring(V2.Enabled)})`)
check(el("Card.ItemName").Text == "Reinforced Door" and el("Card.Missing").Text == "You need $500K more", `elle dit pourquoi : {el("Card.ItemName").Text}, {el("Card.Missing").Text}`)
check(el("Card.BuyButton").Visible == false and why() == "Card/nil/nil", `aucun pack ne suffit : pas de BUY ({tostring(el("Card.BuyButton").Visible)}, {why()})`)
click(el("Card.MoreButton"))
settle()
check(OFFER.Enabled == false and V2.Enabled == true and list.CanvasPosition.Y == 1500 and #MARKET.prompts == prompts, `MORE : la boutique, sur CashSection (Y = {list.CanvasPosition.Y})`)
closeShop()
short(7000, "Plunger")
check(el("Card.BuyButton").Visible == true and Controller.GetState().Card == "Cash30", "refus suivant qu'un pack couvre : BUY revient")
click(el("Card.CloseButton"))
settle()

section("C5 par-dessus une fenêtre ouverte (vrai masque PanelFocus)")
if uiFolder:FindFirstChild("PanelFocus") == nil then
	moduleScript(uiFolder, "PanelFocus", "client/Controllers/UI/PanelFocus.luau")
end
local PanelFocus = requireModule(uiFolder:FindFirstChild("PanelFocus"), "client")
local weapon = make("ScreenGui", { Name = "UI_WeaponShop", Enabled = true, ResetOnSpawn = false }, PLAYER_GUI)
HudMask.Push("WindowHud", PanelFocus.Spec({ weapon }, { "UI_RobuxShop_v2", "UI_WeaponShop" }))
flush()
advance(0.5)
check(HUD.Enabled == false and weapon.Enabled == true, `UI_WeaponShop ouvert : le HUD est masqué, la fenêtre reste ({tostring(HUD.Enabled)}, {tostring(weapon.Enabled)})`)
short(7000, "Plunger")
advance(0.5)
check(OFFER.Enabled == true and weapon.Enabled == true and V2.Enabled == false, `refus dans la boutique d'armes : carte visible par-dessus, la fenêtre reste derrière ({tostring(OFFER.Enabled)}, {tostring(weapon.Enabled)}, {tostring(V2.Enabled)})`)
click(el("Card.CloseButton"))
settle()
check(OFFER.Enabled == false and weapon.Enabled == true, "CLOSE : la boutique d'armes est toujours là")
HudMask.Pop("WindowHud")
weapon:Destroy()
flush()
advance(0.5)

section("C6 cas sans carte")
P1:SetAttribute("TutorialStep", 3)
short(7000, "Plunger")
check(OFFER.Enabled == false and V2.Enabled == false and why() == "None/Tutorial/nil", `pendant le tuto : ni carte ni boutique ({why()})`)
P1:SetAttribute("TutorialStep", 0)
el("Card.MoreButton"):Destroy()
short(7000, "Plunger")
check(OFFER.Enabled == false and V2.Enabled == true and list.CanvasPosition.Y == 1620, `carte sans MoreButton : ouverture directe de la boutique ({tostring(OFFER.Enabled)}, Y = {list.CanvasPosition.Y})`)
check(#MARKET.prompts == prompts, "aucune fenêtre d'achat")
summary(`client {PASS}`)
