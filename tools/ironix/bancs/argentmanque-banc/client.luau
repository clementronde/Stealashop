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
for _, name in { "HudMask", "PackShop" } do
	if uiFolder:FindFirstChild(name) == nil then
		moduleScript(uiFolder, name, `client/Controllers/UI/{name}.luau`)
	end
end
local function ensure(parent, class, name)
	return parent:FindFirstChild(name) or make(class, { Name = name }, parent)
end
SOURCES["fake/UnlockBannerController.luau"] = "return { TreadmillIcon = function() return 'img:tapis' end }"
local OFFER = nil
if PASS == "carte" then
	OFFER = buildPackShop("Cash", make, PLAYER_GUI)
	moduleScript(CONTROLLERS, "UnlockBannerController", "fake/UnlockBannerController.luau")
	local icons = ensure(ensure(ReplicatedStorage, "Folder", "Assets"), "Folder", "Icons")
	for name, texture in { ICON_TOOL_Plunger = "img:plunger", ICON_Trail_Vent = "img:vent", UI_Icon_Displays = "img:presentoirs" } do
		make("Decal", { Name = name, Texture = texture }, icons)
	end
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
local function short(missing, name, icon)
	NET_HANDLERS.CashShort(missing, name, icon)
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

local PackShop = requireModule(uiFolder:FindFirstChild("PackShop"), "client")
local function shown() return packShopShown(OFFER) end
local function header() return packShopHeader(OFFER) end
local function packs(count) return OFFER.Window:FindFirstChild("Packs" .. count) end
local function cross()
	for count = 1, 3 do
		if packs(count).Visible then click(packs(count).CloseButton) end
	end
	settle()
end

section("C1 UI_CashShop présente : seulement les packs qui suffisent")
short(7000, "Plunger", "TOOL_Plunger")
check(V2.Enabled == false and shown() == "Packs2 : Cash60 +$36K Buy, Cash720 +$432K Buy", `il manque 7 000 $ : 1 h et 12 h, jamais 10 min (6 000 $) ; prix pas encore lus : « Buy » ({shown()})`)
check(header() == "You need $7K more | to buy Plunger | img:plunger", `ce qui manque, pourquoi, son image ({header()})`)
check(packs(2).Header.Position == UDim2.fromScale(0.55, 0.07), `Header recentré sur le texte le plus large : 0,5 + (400 - 300) / 2 / 1000 ({tostring(packs(2).Header.Position)})`)
packs(2).Header.Need.TextBounds = Vector2.new(360, 40)
flush()
check(packs(2).Header.Position == UDim2.fromScale(0.52, 0.07), `texte plus large à l'image suivante : recentré ({tostring(packs(2).Header.Position)})`)
check(packs(2).Enough.Text == "Every pack here is enough!" and packs(2).Title.Text == "NOT ENOUGH", "les textes de Clément ne sont pas touchés")
MARKET.info[3735788938] = { PriceInRobux = 1119 }
MARKET.info[3735788993] = { PriceInRobux = 1699 }
advance(32) -- nouvel essai de lecture des prix (30 s)
check(string.find(shown(), "Cash60 +$36K 1119", 1, true) ~= nil, `prix reçu de Roblox, boutique encore ouverte : 1119 ({shown()})`)
check(#MARKET.prompts == prompts, "ouverte plus de 30 s : aucune fenêtre d'achat sans clic")
cross()
check(shown() == "fermée" and V2.Enabled == false and #MARKET.prompts == prompts, "CLOSE : fermée, rien d'autre")
short(6000, "Sweat", "Trail_Vent")
check(string.find(shown(), "^Packs3 : Cash10 %+%$6K") ~= nil and header() == "You need $6K more | to buy Sweat | img:vent", `6 000 $, au dollar près : les trois ({shown()}, {header()})`)
short(36001, "Treadmill", "Treadmill")
check(string.find(shown(), "^Packs1 : Cash720 %+%$432K") ~= nil and header() == "You need $36K more | to buy Treadmill | img:tapis", `un autre refus, boutique encore ouverte : une seule disposition, le pack de 12 h ({shown()}, {header()})`)
cross()
short(100, "Display Stands", "DisplaySlots")
check(header() == "You need $100 more | to buy Display Stands | img:presentoirs", `présentoir ({header()})`)
short(100, "Quick Grab", "rbxassetid://5")
check(header() == "You need $100 more | to buy Quick Grab | rbxassetid://5", `compétence : son image ({header()})`)
short(100, "Spring Boots")
check(header() == "You need $100 more | to buy Spring Boots | ", `équipement sans image : vide, jamais celle d'avant ({header()})`)
cross()

section("C2 aucun pack ne suffit : rien ne s'ouvre")
short(432001, "Reinforced Door")
check(shown() == "fermée" and V2.Enabled == false and why() == "None/NoPack/nil", `un dollar de plus que le plus gros : le message seul ({shown()}, {why()})`)
short(432000, "Reinforced Door")
check(string.find(shown(), "^Packs1") ~= nil, `432 000 $ : le plus gros suffit ({shown()})`)
cross()

section("C3 BUY : le pack cliqué, une seule fenêtre d'achat")
short(100, "Plunger")
local buy = packs(3).Cash60.BuyButton
click(buy)
settle()
local p = MARKET.prompts[#MARKET.prompts]
check(#MARKET.prompts == prompts + 1 and p.kind == "Product" and p.id == 3735788938, `une fenêtre d'achat, produit Cash60 3735788938 ({#MARKET.prompts - prompts}, {if p then tostring(p.id) else "aucune"})`)
check(shown() == "fermée" and V2.Enabled == false, "petite boutique fermée, grande boutique fermée")
click(buy)
settle()
check(#MARKET.prompts == prompts + 1, "un clic de plus une fois fermée : rien")
check(#NET_FIRES == fires, "rien n'est envoyé au serveur")
prompts = #MARKET.prompts

section("C4 par-dessus une fenêtre ouverte (vrai masque PanelFocus)")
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
advance(2)
check(OFFER.Enabled == true and weapon.Enabled == true and V2.Enabled == false, `refus dans la boutique d'armes : visible par-dessus, la fenêtre reste derrière ({tostring(OFFER.Enabled)}, {tostring(weapon.Enabled)}, {tostring(V2.Enabled)})`)
cross()
check(OFFER.Enabled == false and weapon.Enabled == true, "CLOSE : la boutique d'armes est toujours là")
HudMask.Pop("WindowHud")
weapon:Destroy()
flush()
advance(0.5)

section("C5 le joueur n'est plus libre")
short(7000, "Plunger")
AM_CHASED = true
advance(0.6)
flush()
check(shown() == "fermée" and PackShop.GetState().Kind == nil, `une poursuite commence : fermée ({shown()})`)
short(7000, "Plunger")
check(shown() == "fermée" and why() == "None/Chased/nil", `pendant la poursuite : rien ({why()})`)
AM_CHASED = false
advance(2)
check(shown() == "fermée", "poursuite finie : elle ne revient pas seule")
P1:SetAttribute("TutorialStep", 3)
short(7000, "Plunger")
check(shown() == "fermée" and V2.Enabled == false and why() == "None/Tutorial/nil", `pendant le tuto : ni petite ni grande boutique ({why()})`)
P1:SetAttribute("TutorialStep", 0)

P1:SetAttribute("Income", 20)
short(400000, "Plunger")
check(string.find(shown(), "^Packs1 : Cash720 %+%$864K") ~= nil, `revenu 20 $/s : 12 h = 864 000 $ ({shown()})`)
P1:SetAttribute("Income", 15)
advance(0.6)
flush()
check(string.find(shown(), "^Packs1 : Cash720 %+%$648K") ~= nil, `revenu qui baisse, le pack suffit encore : le montant suit ({shown()})`)
P1:SetAttribute("Income", 5)
advance(0.6)
flush()
check(shown() == "fermée" and #MARKET.prompts == prompts, `12 h = 216 000 $, il en manque 400 000 : la boutique se ferme ({shown()})`)
P1:SetAttribute("Income", 10)

section("C6 une seule des deux boutiques, et l'écran incomplet")
local speed = buildPackShop("Speed", make, PLAYER_GUI)
short(7000, "Plunger")
local free = function() return false end
P1:SetAttribute("SpeedPackGain", 1) -- 1 de Speed par seconde : 10 min = 600, 1 h = 3 600, 8 h = 28 800
local amounts = { { Key = "Speed60", Amount = 3600 }, { Key = "Speed480", Amount = 28800 } }
check(PackShop.Fits("Speed", amounts) == true and PackShop.Fits("Speed", { amounts[1] }) == false, "Fits : les deux plus gros oui ; 1 h sans 8 h, aucune disposition")
check(PackShop.Open("Speed", { Need = "n", Target = "t", Image = "", Missing = 1000, Packs = amounts, Busy = free }) == true, "la boutique Speed s'ouvre")
settle()
check(shown() == "fermée" and string.find(packShopShown(speed), "^Packs2 : Speed480 %+28.8K [^,]+, Speed60 %+3.6K") ~= nil, `celle du cash s'est fermée ({shown()}, {packShopShown(speed)})`)
PackShop.Close()
settle()
check(speed.Enabled == false and PackShop.GetState().Kind == nil, "Close : fermée")
check(PackShop.Open("Speed", { Need = "n", Target = "t", Image = "", Missing = 1000, Packs = amounts, Busy = function() return true end }) == false and speed.Enabled == false, "joueur occupé : elle ne s'ouvre pas")
P1:SetAttribute("SpeedPackGain", 0.2)
check(PackShop.Open("Speed", { Need = "n", Target = "t", Image = "", Missing = 1000, Packs = amounts, Busy = free }) == false and speed.Enabled == false, "montant relu à l'ouverture : 1 h ne donne plus que 720, elle ne s'ouvre pas")
packs(2).CloseButton:Destroy()
short(7000, "Plunger")
check(OFFER.Enabled == false and V2.Enabled == true and list.CanvasPosition.Y == 1620, `écran incomplet (une croix manque) : la boutique Robux, comme sans lui ({tostring(OFFER.Enabled)}, Y = {list.CanvasPosition.Y})`)
check(#MARKET.prompts == prompts, "aucune fenêtre d'achat")
summary(`client {PASS}`)
