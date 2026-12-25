---------------------------------------------------------------- banc offresmoment, client
-- MODE : dev (le fichier tel quel, jeu DEV), prod (le fichier tel quel, jeu PROD : les trois interrupteurs coupés).
-- Attentes en littéraux. Panneaux des zones (Config/Zones) : force 2 (zone 2), 300 (3), 10 000 (4), 4 millions (6, à deux) ; Speed
-- 3 000 (2), 300 000 (3), 60 millions (4), 19 milliards (5), 30 000 milliards (6), 120 000 milliards (7, au DEV). Prix (Config/Economy, prix du début) :
-- Wrench 530, Machete 2 700, Tiki Club 28 000, Stone Axe 210 000, Crowbar 1 million ; présentoirs 600, 1 600, 6 000, 20 000, étage 900 000.
local DEV = MODE == "dev"
if FEEL_MODULE then FEEL_MODULE.Name = "PasUiFeel" end
for _, name in { "RarityFx", "HudMask", "Appear", "OfferGate", "TopSlot", "TopSpace", "PackShop" } do
	if UI_FOLDER:FindFirstChild(name) == nil then
		moduleScript(UI_FOLDER, name, `client/Controllers/UI/{name}.luau`)
	end
end
for _, name in { "MomentOfferController", "UnlockBannerController", "CashShortController", "HelpInviteController" } do
	moduleScript(CONTROLLERS, name, `client/Controllers/{name}.luau`)
end
moduleScript(CONTROLLERS, "RobuxShopController", "stub/RobuxShopController")
HEIST_MODULE:Destroy()
moduleScript(CONTROLLERS, "HeistController", "client/Controllers/HeistController.luau")
moduleScript(CONTROLLERS, "InviteController", "stub/Empty")
for id, image in { TOOL_Machete = "machete", TOOL_Crowbar = "crowbar", TOOL_TikiClub = "tiki", TOOL_Shovel = "shovel" } do
	new("Decal", { Name = "ICON_" .. id, Texture = image }, ICONS_FOLDER)
end
local DISPLAY_ICON = new("Decal", { Name = "UI_Icon_GP_Displays", Texture = "presentoir" }, ICONS_FOLDER)
local root = P1.Character.HumanoidRootPart
new("Humanoid", { Health = 100 }, P1.Character)
local HOME, STREET = Vector3.new(0, 3, 0), Vector3.new(500, 3, 0)
local plot = new("Model", { Name = "PLOT_1" }, Workspace)
new("Part", { Name = "Bounds", Size = Vector3.new(60, 40, 60), CFrame = CFrame.new(0, 10, 0) }, plot)
plot:SetAttribute("OwnerUserId", 101)
addTag(plot, "PlayerPlot")
for zone = 1, 7 do
	local store = new("Model", { Name = "STORE_Z" .. zone })
	store.PrimaryPart = new("Part", { Name = "Bounds", CFrame = CFrame.new(500 + zone * 300, 3, 0) }, store)
	store:SetAttribute("Zone", zone)
	store.Parent = Workspace
	addTag(store, "NPCStore")
end
local HUD = makeHud()

local ui, S -- séance : écrans, modules
local BOUGHT -- BuyItem reçus par le serveur
local CLEAN = { "TutorialStep", "Carrying", "StealthStore", "RevealProtected", "TrainingMachine", "FloorStands", "ExtraStandsReady", "PassExtraStands", "PassKnownExtraStands" }
-- opts : attributs du joueur ; robux = false : pas de bouton Robux de Clément ; edit() : sources changées ; at : place du joueur
local function session(opts)
	opts = opts or {}
	newSession()
	restoreSources()
	if opts.edit then opts.edit() end
	for _, name in { "UI_SpeedShop", "UI_NextPurchase", "UI_RobuxShop_v2", "UI_Inventory", "UI_TheftAlert", "UI_HelpInvite" } do
		local old = PLAYER_GUI:FindFirstChild(name)
		if old then old:Destroy() end
	end
	for _, name in CLEAN do P1:SetAttribute(name, nil) end
	local base = { Cash = 0, OwnedTools = "Fists,Wrench", EquippedTool = "Wrench", OwnedCosmetics = "Dust", Damage = 10, ShownSpeed = 1e18, TreadmillLevel = 0, DisplaySlotsLevel = 0, FloorStands = 8 }
	for name, value in base do P1:SetAttribute(name, value) end
	for name, value in opts.set or {} do P1:SetAttribute(name, value) end
	root.CFrame = CFrame.new(opts.at or STREET)
	table.clear(PROMPTS)
	table.clear(SHOP_OPENS)
	table.clear(ROBLOX_PRICE)
	NO_CARD, BOUGHT = false, {}
	HUD.HeistTimer.Visible = false
	ui = { gui = new("ScreenGui", { Name = "UI_NextPurchase", ResetOnSpawn = false, IgnoreGuiInset = true }) }
	local banner = new("Frame", { Name = "Banner", Visible = false, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(960, 20), Size = UDim2.fromOffset(609, 166) }, ui.gui)
	ui.banner = banner
	for _, name in { "StyleTrail", "StyleWeapon", "StyleUpgrade", "StyleZone" } do new("ImageLabel", { Name = name, Image = "" }, banner) end
	for _, name in { "Title", "ItemName", "Price" } do new("TextLabel", { Name = name, Text = "" }, banner) end
	new("ImageLabel", { Name = "PriceIcon" }, banner)
	new("ImageLabel", { Name = "Icon", Image = "tapis" }, banner)
	local row = new("Frame", { Name = "ValueRow", Visible = false }, banner)
	row:SetAttribute("Gap", 0.018)
	row:SetAttribute("IconSpeed", "vitesse")
	row:SetAttribute("IconStrength", "force")
	new("ImageLabel", { Name = "ValueIcon" }, row)
	new("ImageLabel", { Name = "Arrow" }, row)
	for _, name in { "ValueBefore", "ValueAfter", "ValueOnly" } do new("TextLabel", { Name = name, Text = "" }, row) end
	new("Frame", { Name = "Owned", Visible = false }, banner)
	ui.buy = new("TextButton", { Name = "BuyButton" }, banner)
	ui.close = new("TextButton", { Name = "CloseButton" }, banner)
	new("Frame", { Name = "Fill", Size = UDim2.fromScale(1, 1) }, new("Frame", { Name = "TimerBar" }, banner))
	if opts.robux ~= false then
		ui.robux = new("TextButton", { Name = "RobuxBuyButton", Visible = true }, banner)
		ui.robuxPrice = new("TextLabel", { Name = "RobuxPrice", Text = "exemple" }, new("Frame", { Name = "Content" }, ui.robux))
	end
	ui.gui.Parent = PLAYER_GUI
	ui.shop = new("ScreenGui", { Name = "UI_RobuxShop_v2", Enabled = false }, PLAYER_GUI)
	ui.shop:SetAttribute("ScreenGroup", "Menu")
	ui.inventory = new("ScreenGui", { Name = "UI_Inventory", Enabled = false }, PLAYER_GUI)
	ui.inventory:SetAttribute("ScreenGroup", "Menu")
	ui.theft = new("ScreenGui", { Name = "UI_TheftAlert", Enabled = false, IgnoreGuiInset = true }, PLAYER_GUI)
	new("Frame", { Name = "Banner", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(960, 11), Size = UDim2.fromOffset(487, 137) }, ui.theft)
	ui.help = new("ScreenGui", { Name = "UI_HelpInvite", Enabled = false })
	local card = new("Frame", { Name = "Card" }, ui.help)
	new("TextLabel", { Name = "Message", Text = "" }, card)
	new("TextButton", { Name = "InviteButton" }, card)
	new("TextButton", { Name = "CloseButton" }, card)
	ui.speed = new("TextButton", { Name = "SpeedButton", Visible = false }, card)
	new("TextLabel", { Name = "Amount", Text = "88" }, new("Frame", { Name = "Price" }, ui.speed))
	ui.help.Parent = PLAYER_GUI
	S = { Net = requireModule(ReplicatedStorage.Shared.Net.Net, "server") }
	S.Net.Server.BuyItem:Connect(function(_player, id)
		table.insert(BOUGHT, id)
		if P1:GetAttribute("Cash") < (opts.price or 0) then -- le vrai refus (ShopService) : banc argentmanque et partie serveur
			S.Net.Server.CashShort:Fire(P1, opts.price - P1:GetAttribute("Cash"), id)
		end
	end)
	for _, name in { "ChaseController", "HeistController", "HudController", "CashShortController", "UnlockBannerController", "HelpInviteController", "MomentOfferController" } do
		S[name] = requireModule(CONTROLLERS[name], "client")
		if S[name].Start then taskLib.spawn(S[name].Start) end
	end
	S.ChaseController.chased = false
	S.Queue = requireModule(ReplicatedStorage.Shared.AutoOffer, "client")
	S.Mask = requireModule(UI_FOLDER.HudMask, "client")
	step(1.5)
end
-- Le bandeau est à l'écran (reparti, le faux Roblox le laisse au-dessus, Visible).
local function up() return ui.banner.Visible and ui.banner.AbsolutePosition.Y + ui.banner.AbsoluteSize.Y > 0 end
local seen = false -- vu à l'écran depuis le dernier moment
local function pass(seconds)
	for _ = 1, math.ceil(seconds * 10) do
		step(0.1)
		seen = seen or up()
	end
end
local function fail(zone, seconds) -- vitrine pas cassée à temps, dans la zone `zone`
	seen = false
	S.Net.Server.MomentOffer:Fire(P1, "Weapon", zone)
	pass(seconds or 2)
end
local function full(seconds) -- « All your displays are full! »
	seen = false
	S.Net.Server.MomentOffer:Fire(P1, "Displays")
	pass(seconds or 2)
end
local function text(name) return ui.banner:FindFirstChild(name, true).Text end
local function shown() return if up() and S.Queue.Current() == "MomentOffer" then ui.banner:GetAttribute("ItemId") else nil end
local function click(button)
	button.Activated:Fire()
	step(0.1)
end
local function nothing(label)
	check(not seen and not up() and #SHOP_OPENS == 0 and #PROMPTS == 0 and #BOUGHT == 0, `{label} : rien ({tostring(ui.banner:GetAttribute("ItemId"))}, {#SHOP_OPENS}, {#PROMPTS}, {#BOUGHT})`)
	check(S.Queue.Current() == nil, `{label} : aucune place gardée dans la file ({tostring(S.Queue.Current())})`)
end
local function timer(on) -- le chrono d'une vitrine (remote HeistTimer de WindowService)
	S.Net.Server.HeistTimer:Fire(P1, "STORE_Z3", if on then Workspace:GetServerTimeNow() + 30 else 0, true)
	step(0.1)
end
-- Les moments interdits, un par un : { nom, commence, finit }.
local FORBIDDEN = {
	{ "pendant le tuto", function() P1:SetAttribute("TutorialStep", 3) end, function() P1:SetAttribute("TutorialStep", 0) end },
	{ "en portant un objet", function() P1:SetAttribute("Carrying", "uid-1") end, function() P1:SetAttribute("Carrying", nil) end },
	{ "poursuivi", function() S.ChaseController.chased = true end, function() S.ChaseController.chased = false end },
	{ "dans un magasin", function() P1:SetAttribute("StealthStore", "STORE_Z3") end, function() P1:SetAttribute("StealthStore", nil) end },
	{ "chrono de braquage à l'écran", function() timer(true) end, function() timer(false) end },
	{ "vitrine cassée, chrono caché", function() S.Net.Server.HeistTimer:Fire(P1, "STORE_Z3", Workspace:GetServerTimeNow() + 30, false) step(0.1) end, function() timer(false) end },
	{ "pendant une ouverture", function() P1:SetAttribute("RevealProtected", true) end, function() P1:SetAttribute("RevealProtected", nil) end },
	{ "pendant une cinématique", function() S.Mask.Push("Reveal", { KeepScreens = { "UI_Unbox" } }) end, function() S.Mask.Pop("Reveal") end },
}
-- `moment()` déclenche l'offre, `item` son article ; mêmes interdits pour les deux propositions du bandeau.
local function interdits(moment, item, options)
	for _, case in FORBIDDEN do
		session(options)
		case[2]()
		moment(3)
		case[3]()
		pass(22)
		nothing(`{item}, {case[1]} : le message seul, même une fois fini`)
		moment()
		check(shown() == item, `{item}, {case[1]} : fini, la fois d'après la propose ({tostring(shown())})`)
	end
	for _, case in FORBIDDEN do -- le moment commence juste après le message : elle attend, puis arrive
		session(options)
		moment(0.2)
		case[2]()
		pass(5)
		check(not seen and not up() and #SHOP_OPENS == 0, `{item}, {case[1]} juste après le message : rien`)
		case[3]()
		step(3)
		check(shown() == item, `{item}, {case[1]} : fini dans les 20 s, elle arrive ({tostring(shown())})`)
		case[2]()
		step(1.5)
		check(shown() == nil and not up(), `{item}, {case[1]} : le bandeau remonte dès que ça commence`)
		case[3]()
	end
	-- Une fenêtre ouverte, une autre offre à l'écran, une carte du haut : attendre, ou abandonner sans compter.
	session(options)
	ui.inventory.Enabled = true
	moment(6)
	nothing(`{item}, inventaire ouvert`)
	ui.inventory.Enabled = false
	step(2)
	check(shown() == item, `{item} : inventaire refermé, elle arrive ({tostring(shown())})`)
	ui.inventory.Enabled = true
	step(1.5)
	check(not up(), `{item} : une fenêtre s'ouvre, le bandeau remonte`)
	session(options)
	ui.inventory.Enabled = true
	moment(25)
	ui.inventory.Enabled = false
	pass(3)
	nothing(`{item}, inventaire ouvert plus de 20 s : abandonnée`)
	moment()
	check(shown() == item, `{item} : abandonnée, elle ne compte pas ({tostring(shown())})`)
	session(options)
	S.Queue.Show("StarterPack", now())
	moment(25)
	check(not up() and S.Queue.Current() == "StarterPack", `{item} : jamais par-dessus une autre offre`)
	session(options)
	ui.theft.Enabled = true
	moment(4)
	nothing(`{item}, alerte de vol en haut`)
	ui.theft.Enabled = false
	step(2)
	check(shown() == item, `{item} : alerte finie, elle arrive ({tostring(shown())})`)
end

---------------------------------------------------------------- 1. Speed
local function catch(zone, night)
	root.CFrame = CFrame.new(500 + zone * 300, 3, 20)
	S.Net.Server.CatchScene:Fire(P1, night == true, "", 0)
	step(3)
	local kind = S.HelpInviteController.GetState().Kind
	return if ui.help.Enabled then kind else nil
end
local LADDER = { "DoubleSpeed", "DoubleTraining", "TrainingTier8", "TrainingTier16", "TrainingTier32", "TrainingTier64" }
local function slow(speed)
	session({ set = { Damage = 1e18, ShownSpeed = speed or 0 } }) -- assez fort partout : seul l'offre ou le conseil de vitesse
	for _, key in LADDER do
		P1:SetAttribute("Pass" .. key, nil)
		P1:SetAttribute("PassKnown" .. key, true)
	end
end
print("== Speed")
for zone, need in { 0, 3e3, 300e3, 60e6, 19e9, 30e12, if DEV then 120e12 else nil } do
	if zone == 1 then continue end
	slow(need * 0.999)
	local want = if DEV or zone == 2 then "SpeedOffer" else "Speed"
	local got = catch(zone)
	check(got == want, `zone {zone}, Speed juste sous le panneau : {want} ({tostring(got)})`)
	check(#PROMPTS == 0, `zone {zone} : aucune fenêtre d'achat sans clic`)
	slow(need)
	got = catch(zone)
	check(got == nil, `zone {zone}, Speed du panneau : rien ({tostring(got)})`)
end
slow()
check(catch(1) == nil, "zone 1 : son panneau ne demande aucune Speed, rien")
slow()
check(catch(3, true) == "Speed", "zone 3, la nuit : le conseil, pas l'offre")
slow()
P1:SetAttribute("TutorialStep", 3)
check(catch(3) == nil, "zone 3, pendant le tuto : rien")
slow()
local first, second = catch(if DEV then 5 else 2), nil
step(200)
second = catch(if DEV then 3 else 2)
check(first == "SpeedOffer" and second == "Speed", `une seule par partie, toutes zones confondues : l'offre puis le conseil ({tostring(first)}, {tostring(second)})`)

-- Son attente de 20 s et le chrono d'une vitrine (relecture du 24/12).
slow()
root.CFrame = CFrame.new(500 + 2 * 300, 3, 20)
S.Net.Server.CatchScene:Fire(P1, false, "", 0)
timer(true) -- rattrapé, il refrappe aussitôt
step(6)
if DEV then
	check(not ui.help.Enabled, "un chrono court pendant l'attente : l'offre de Speed attend")
	timer(false)
	step(1.5)
	check(ui.help.Enabled and S.HelpInviteController.GetState().Kind == "SpeedOffer", "chrono fini dans les 20 s : elle arrive")
	timer(true)
	step(1)
	check(not ui.help.Enabled and S.Queue.Current() == nil, "un chrono démarre, offre à l'écran : elle se referme et rend sa place")
	timer(false)
	slow()
	ui.speed:Destroy() -- sans le bouton de Clément : la boutique Robux s'ouvre sur l'onglet
	catch(3)
	check(#SHOP_OPENS == 1 and ui.shop.Enabled, "sans SpeedButton : la boutique s'ouvre pour l'offre")
	timer(true)
	step(1)
	check(not ui.shop.Enabled, "un chrono démarre : la boutique ouverte pour l'offre se referme")
	timer(false)
else
	check(ui.help.Enabled, "coupé : l'offre de la zone 2 ignore le chrono, comme avant")
	step(1)
	check(ui.help.Enabled, "coupé : elle reste à l'écran, comme avant")
	timer(false)
end

---------------------------------------------------------------- 1 bis. Speed : la petite boutique (L-977 point 7, 25/12 ; Features.SpeedPackOffer)
print("== petite boutique Speed")
for zone = 2, 7 do
	new("Decal", { Name = "UI_Icon_Zone" .. zone, Texture = "zone" .. zone }, ICONS_FOLDER)
end
local speedShop
local function slowShop(speed, packs)
	slow(speed)
	speedShop = buildPackShop("Speed", function(class, props, parent) -- ce faux Roblox calcule les tailles et ne connaît que ses propriétés
		for _, name in { "DisplayOrder", "Selectable", "FontFace", "AbsoluteSize", "AbsolutePosition" } do props[name] = nil end
		return new(class, props, parent)
	end, PLAYER_GUI)
	table.clear(SHOP_BUYS)
	SPEED_PACKS = packs
end
local function shopSeen() return packShopShown(speedShop) end
-- Zone 4 : 60 millions au panneau. 14 millions affichés : il en manque 46 (l'exemple de la fiche de Clément).
local PACKS = { { Key = "Speed10", Amount = 44.2e6, Price = 19 }, { Key = "Speed60", Amount = 265e6, Price = 79 }, { Key = "Speed480", Amount = 2.1e9 } }
slowShop(14e6, PACKS)
local advice = catch(4)
if DEV then
	check(shopSeen() == "Packs2 : Speed480 +2.1B Buy, Speed60 +265M 79" and advice == nil, `il manque 46 M : 1 h et 8 h, jamais 10 min (44,2 M) ; prix pas lu : « Buy » ({shopSeen()}, {tostring(advice)})`)
	check(packShopHeader(speedShop) == "You need 46M more Speed | to outrun Zone 4 guards | zone4", `les textes de Clément ({packShopHeader(speedShop)})`)
	check(S.Queue.Current() == "SpeedOffer" and #SHOP_BUYS == 0 and #PROMPTS == 0, "elle a sa place dans la file ; rien d'acheté sans clic")
	step(12)
	check(speedShop.Enabled, "12 s après : toujours là, le joueur la ferme")
	click(speedShop.Window.Packs2.Speed60.BuyButton)
	step(1)
	check(table.concat(SHOP_BUYS, " ") == "Speed60" and not speedShop.Enabled and #PROMPTS == 0, `achat du pack cliqué, et d'aucun gamepass ({table.concat(SHOP_BUYS, " ")})`)
	check(S.Queue.Current() == nil, "fermée : sa place est rendue")
	step(200)
	check(catch(4) == "Speed" and not speedShop.Enabled, "une seule par partie : ensuite le conseil")
	slowShop(15.8e6, PACKS)
	catch(4)
	check(string.find(shopSeen(), "^Packs3") ~= nil, `il manque 44,2 M tout juste : les trois ({shopSeen()})`)
	timer(true)
	step(1)
	check(not speedShop.Enabled and S.Queue.Current() == nil, "un chrono démarre : elle se referme et rend sa place")
	timer(false)
	slowShop(14e6, PACKS)
	catch(4)
	check(speedShop.Enabled, "ouverte")
	ui.inventory.Enabled = true
	step(1)
	check(not speedShop.Enabled, "le joueur ouvre une fenêtre : elle s'efface")
	ui.inventory.Enabled = false
	slowShop(0, { PACKS[1], PACKS[2] })
	check(catch(5) == "Speed" and not speedShop.Enabled, "aucun pack ne suffit (zone 5) : le conseil, comme avant")
	slowShop(0, nil)
	check(catch(4) == "Speed" and not speedShop.Enabled and #PROMPTS == 0, "achats fermés : le conseil")
	slowShop(60e6, PACKS)
	check(catch(4) == nil and not speedShop.Enabled, "Speed du panneau : rien")
	slowShop(0, PACKS)
	check(catch(4, true) == "Speed" and not speedShop.Enabled, "la nuit : le conseil")
	slowShop(0, PACKS)
	for _, key in LADDER do P1:SetAttribute("Pass" .. key, true) end
	catch(4)
	check(string.find(shopSeen(), "^Packs2") ~= nil, `tous les gamepasses Speed possédés : les packs restent utiles ({shopSeen()})`)
	slowShop(0, PACKS)
	speedShop.Window.Packs1:Destroy()
	check(catch(4) == "SpeedOffer" and not speedShop.Enabled, "écran incomplet : l'offre du gamepass, comme avant")
else
	check(not speedShop.Enabled and advice == "Speed", `jeu PROD, interrupteur coupé : jamais ouverte ({shopSeen()}, {tostring(advice)})`)
	slowShop(0, PACKS)
	check(catch(2) == "SpeedOffer" and not speedShop.Enabled, "zone 2 : l'offre du gamepass, comme avant")
end
speedShop:Destroy()

if not DEV then
	print("== coupé (jeu PROD, le fichier tel quel) : rien pour l'arme ni les présentoirs")
	session()
	fail(3, 25)
	nothing("vitrine trop dure")
	session({ at = HOME })
	full(25)
	nothing("présentoirs pleins")
	session({ set = { DisplaySlotsLevel = 13, ExtraStandsReady = true, PassKnownExtraStands = true } })
	full(25)
	nothing("présentoirs pleins, tout acheté")
	session({ set = { Cash = 3000 } })
	step(2)
	check(up() and ui.banner:GetAttribute("ItemId") == "Machete" and S.Queue.Current() == "UnlockBanner", `le bandeau ordinaire est toujours là ({tostring(ui.banner:GetAttribute("ItemId"))})`)
	check(not ui.robux.Visible, "bandeau ordinaire : pas de bouton Robux")
	summary()
	return
end

---------------------------------------------------------------- 2. Vitrine trop dure
print("== arme")
session()
S.Net.Server.MomentOffer:Fire(P1, "Weapon", 3)
step(0.8)
check(not up(), "0,8 s après le message : il se lit seul")
step(0.7)
check(shown() == "Machete", `zone 3 (300), force 10, Wrench en main : la Machete ({tostring(shown())})`)
step(1)
check(text("Title") == "NEW WEAPON!" and text("ItemName") == "MACHETE" and text("Price") == "$2.7K", `son nom et son prix ({text("Title")}, {text("ItemName")}, {text("Price")})`)
check(ui.banner.Icon.Image == "machete" and ui.banner.StyleWeapon.Visible and not ui.banner.StyleUpgrade.Visible, `son image ({ui.banner.Icon.Image})`)
check(ui.banner.ValueRow.Visible and text("ValueBefore") == "10" and text("ValueAfter") == "22", `puissance avant et après ({text("ValueBefore")}, {text("ValueAfter")})`)
check(#BOUGHT == 0 and #PROMPTS == 0 and #SHOP_OPENS == 0, "rien n'est acheté ni ouvert sans clic")
step(10)
check(not up() and S.Queue.Current() == nil, "elle repart seule et rend sa place")
step(60)
fail(3, 25)
nothing("deuxième échec, même arme : une fois par partie")
P1:SetAttribute("OwnedTools", "Fists,Wrench,Machete")
P1:SetAttribute("EquippedTool", "Machete")
P1:SetAttribute("Damage", 22)
fail(3)
check(shown() == "TikiClub" and text("Price") == "$28K", `Machete achetée, encore trop faible : le Tiki Club ({tostring(shown())}, {text("Price")})`)

session({ set = { Damage = 300 } })
fail(3, 25)
nothing("force égale au panneau, coups trop lents")
session({ set = { Damage = 299 } })
fail(3)
check(shown() == "Machete", "force juste sous le panneau : proposée")
session({ set = { Damage = 300 } })
fail(4)
check(shown() == "Machete", "le panneau de la zone de la vitrine : 300 suffit en zone 3, pas en zone 4")
session()
fail(nil, 25)
nothing("zone inconnue")

-- Assez riche : une autre offre est à l'écran, puis se ferme ; l'offre du moment passe avant le bandeau ordinaire.
local function rich(cash, moment)
	S.Queue.Show("Notifications", now())
	P1:SetAttribute("Cash", cash)
	moment(1.5)
	S.Queue.Reset()
	S.Queue.Want("MomentOffer", true) -- Reset oublie aussi qui attend
	step(3)
end
session()
rich(1_200_000, function(seconds) fail(3, seconds) end)
check(shown() == "Crowbar" and text("Price") == "$1M", `1,2 million en poche : la meilleure qu'il peut payer, la Crowbar ({tostring(shown())}, {text("Price")})`)
click(ui.buy)
check(#BOUGHT == 1 and BOUGHT[1] == "Crowbar", `BUY : BuyItem("Crowbar") seul ({#BOUGHT})`)
check(up(), "BUY : le bandeau attend la réponse du serveur")
P1:SetAttribute("OwnedTools", "Fists,Wrench,Crowbar")
step(0.2)
check(ui.banner.Owned.Visible and not ui.buy.Visible, "achat confirmé : OWNED")
step(2)
check(not up() and S.Queue.Current() == nil and #PROMPTS == 0 and #SHOP_OPENS == 0, "puis il remonte")

session({ price = 2700, set = { Cash = 20 } })
fail(3, 3)
click(ui.buy)
check(#BOUGHT == 1 and BOUGHT[1] == "Machete", `pas assez d'argent : l'achat part quand même au serveur ({#BOUGHT})`)
step(1)
check(#SHOP_OPENS == 1 and SHOP_OPENS[1].tab == "Cash", `refusé : la boutique s'ouvre sur l'argent, comme tout refus ({#SHOP_OPENS}, {SHOP_OPENS[1] and SHOP_OPENS[1].tab})`)
check(not up() and #PROMPTS == 0, "bandeau reparti, aucune fenêtre d'achat")

session({ set = { OwnedTools = "Fists,Wrench,Crowbar" } })
fail(3, 25)
nothing("une meilleure arme déjà possédée, pas en main")
local everything = {}
for _, tool in requireModule(ReplicatedStorage.Shared.Config.Tools, "client").List do table.insert(everything, tool.Id) end
session({ set = { OwnedTools = table.concat(everything, ","), EquippedTool = everything[#everything] } })
fail(6, 25)
nothing("toutes les armes possédées")

session()
fail(3, 3)
click(ui.close)
step(1)
check(not up(), "la croix ferme")
step(60)
fail(3, 25)
nothing("fermée : vue, pas reproposée")
session()
fail(3, 2) -- à l'écran depuis moins de 2 s
timer(true)
step(1)
check(not up(), "il refrappe aussitôt : le bandeau remonte")
timer(false)
step(30)
fail(3)
check(shown() == "Machete", `coupée avant d'être lue : la fois d'après la propose ({tostring(shown())})`)
step(3)
timer(true)
step(1)
timer(false)
step(30)
fail(3, 25)
nothing("coupée après 3 s : vue, elle compte")
session({ edit = function() editSource("shared/Config/Features.luau", "\tUnlockBannerActionDev = true,", "\tUnlockBannerActionDev = false,"); editSource("shared/Config/Features.luau", "\tUnlockBannerAction = true,", "\tUnlockBannerAction = false,") end })
fail(3, 25)
nothing("bandeau coupé (UnlockBannerAction)")
session({ edit = function() editSource("shared/Config/Features.luau", "\tWeaponOfferOnFailDev = true,", "\tWeaponOfferOnFailDev = false,") end })
fail(3, 25)
nothing("interrupteur de l'arme coupé")
full()
check(not up(), "hors de sa boutique : pas de présentoir")
root.CFrame = CFrame.new(HOME)
full()
check(shown() == "DisplaySlots", "… celui des présentoirs reste allumé")
interdits(function(seconds) fail(3, seconds) end, "Machete")

-- La fin du chrono et l'offre partent au même instant du serveur (WindowService) : le HUD montre encore le chrono à cette image.
session()
timer(true)
S.Net.Server.HeistTimer:Fire(P1, "STORE_Z3", 0)
check(S.HudController.IsHeistTimerShown(), "même image : le HUD montre encore le chrono")
fail(3)
check(shown() == "Machete", `chrono fini et offre dans la même image : elle arrive ({tostring(shown())})`)
session()
timer(true)
seen = false
S.Net.Server.MomentOffer:Fire(P1, "Weapon", 3)
S.Net.Server.HeistTimer:Fire(P1, "STORE_Z3", 0)
pass(2)
check(shown() == "Machete", `même image, dans l'autre ordre : elle arrive aussi ({tostring(shown())})`)
session()
fail(3, 0.2)
S.Net.Server.HeistTimer:Fire(P1, "STORE_Z3", Workspace:GetServerTimeNow() + 30, true)
pass(4)
S.Net.Server.HeistTimer:Fire(P1, "STORE_Z3", 0)
S.Net.Server.MomentOffer:Fire(P1, "Weapon", 3)
pass(2)
check(shown() == "Machete", `il a refrappé et raté encore pendant l'attente : une seule offre, la bonne ({tostring(shown())})`)

print("== bouton Robux facultatif")
local CROWBAR = { set = { OwnedTools = "Fists,Wrench,Machete,TikiClub,StoneAxe", EquippedTool = "StoneAxe" } }
session(CROWBAR)
fail(4)
check(shown() == "Crowbar" and ui.robux.Visible and ui.robuxPrice.Text == "19", `Crowbar en vente en Robux : 19 ({tostring(shown())}, {ui.robuxPrice.Text})`)
step(1)
check(#PROMPTS == 0, "aucune fenêtre d'achat sans clic")
click(ui.robux)
local CROWBAR_ID = requireModule(ReplicatedStorage.Shared.Config.Monetization, "client").ItemRobux.ByItem.Crowbar.Id
check(#PROMPTS == 1 and PROMPTS[1].kind == "Product" and PROMPTS[1].id == CROWBAR_ID and CROWBAR_ID ~= 0, `son clic ouvre la fenêtre de la Crowbar ({#PROMPTS})`)
check(#BOUGHT == 0, "et rien en argent du jeu")
step(1)
check(not up(), "le bandeau remonte")
session(CROWBAR)
ROBLOX_PRICE[CROWBAR_ID] = 21
fail(4, 2.5)
check(ui.robuxPrice.Text == "21", `prix lu chez Roblox : 21 ({ui.robuxPrice.Text})`)
session()
fail(3)
check(shown() == "Machete" and not ui.robux.Visible, "Machete, jamais vendue en Robux : bouton caché")
click(ui.robux)
check(#PROMPTS == 0, "bouton caché : rien ne s'ouvre")
local function closed() editSource("shared/Config/ProductIds.luau", "function ProductIds.PurchasesBlocked(): (boolean, string?)\n", "function ProductIds.PurchasesBlocked(): (boolean, string?)\n\tdo return true, \"Pending\" end\n") end
session({ set = CROWBAR.set, edit = closed })
fail(4)
check(shown() == "Crowbar" and not ui.robux.Visible, "achats Robux fermés : l'arme en argent du jeu seulement")
session({ set = CROWBAR.set, robux = false })
fail(4)
check(shown() == "Crowbar", "sans le bouton de Clément : l'argent du jeu seul")
session({ set = { Cash = 1_200_000 } })
step(1)
check(up() and ui.banner:GetAttribute("ItemId") == "Crowbar" and S.Queue.Current() == "UnlockBanner" and not ui.robux.Visible, "bandeau ordinaire de la Crowbar : pas de bouton Robux")

---------------------------------------------------------------- 3. Présentoirs pleins
print("== présentoirs")
session({ at = HOME })
full(3)
check(shown() == "DisplaySlots" and ui.banner:GetAttribute("Kind") == "Upgrade", `4 présentoirs : le 5e ({tostring(shown())})`)
check(text("Title") == "NEW DISPLAY!" and text("ItemName") == "+1 DISPLAY" and text("Price") == "$600", `son nom et son prix ({text("Title")}, {text("ItemName")}, {text("Price")})`)
check(ui.banner.Icon.Image == "presentoir" and not ui.banner.ValueRow.Visible, `image des présentoirs, pas de valeurs du tapis ({ui.banner.Icon.Image})`)
check(not ui.robux.Visible and #SHOP_OPENS == 0 and #BOUGHT == 0, "ni Robux ni achat sans clic")
step(60)
full(25)
nothing("encore plein, même présentoir : une fois par partie")
P1:SetAttribute("DisplaySlotsLevel", 1)
rich(5000, full)
check(shown() == "DisplaySlots" and text("Price") == "$1.6K", `le 5e acheté : le 6e, 1 600 $ ({tostring(shown())}, {text("Price")})`)
click(ui.buy)
check(#BOUGHT == 1 and BOUGHT[1] == "DisplaySlots", `BUY : BuyItem("DisplaySlots") ({#BOUGHT})`)
P1:SetAttribute("DisplaySlotsLevel", 2)
step(0.2)
check(ui.banner.Owned.Visible and text("ItemName") == "+1 DISPLAY", `achat confirmé par le niveau : OWNED, le nom reste ({text("ItemName")})`)
step(2)
check(not up() and S.Queue.Current() == nil, "puis il remonte")
session({ at = HOME, price = 600, set = { Cash = 20 } })
full(3)
click(ui.buy)
step(1)
check(#BOUGHT == 1 and #SHOP_OPENS == 1 and SHOP_OPENS[1].tab == "Cash" and not up(), `pas assez d'argent : refusé, la boutique sur l'argent ({#BOUGHT}, {#SHOP_OPENS})`)
-- Le niveau change ailleurs (panneau de la boutique) pendant que le bandeau est à l'écran (relecture du 24/12) : jamais un achat à un
-- prix pas montré. Le clic part avant le contrôle du bandeau (0,2 s), puis sans clic il remonte seul.
for _, case in {
	{ "présentoir 8 affiché, acheté au panneau : la suite est l'étage, 900 000 $", { DisplaySlotsLevel = 3 }, "DisplaySlotsLevel", 4, "$20K" },
	{ "place d'étage affichée, une place de moins posée", { DisplaySlotsLevel = 12 }, "FloorStands", 7, "$28T" },
} do
	for _, clicks in { true, false } do
		session({ at = HOME, set = case[2] })
		full(3)
		check(shown() == "DisplaySlots" and text("Price") == case[5], `{case[1]} : bandeau à {case[5]} ({text("Price")})`)
		P1:SetAttribute("Cash", 1e30)
		P1:SetAttribute(case[3], case[4])
		if clicks then
			ui.buy.Activated:Fire()
			check(#BOUGHT == 0, `{case[1]} : BUY n'envoie rien ({#BOUGHT})`)
		end
		step(1)
		check(#BOUGHT == 0 and shown() == nil, `{case[1]}, {if clicks then "clic" else "sans clic"} : le bandeau remonte ({tostring(shown())}, {#BOUGHT})`)
	end
end
session({ at = STREET })
full(25)
nothing("hors de sa boutique (le serveur n'y vend pas)")
root.CFrame = CFrame.new(HOME)
full()
check(shown() == "DisplaySlots", "revenu chez lui : proposé, rien n'a compté")
session({ at = HOME, set = { DisplaySlotsLevel = 4 } })
full(3)
check(text("ItemName") == "2ND FLOOR" and text("Price") == "$900K", `le bas est plein : l'étage, 900 000 $ ({text("ItemName")}, {text("Price")})`)
DISPLAY_ICON.Texture = ""
session({ at = HOME })
full()
check(ui.banner.Icon.Image == "", `image pas livrée : aucune, jamais celle du tapis ({ui.banner.Icon.Image})`)
DISPLAY_ICON.Texture = "presentoir"
session({ at = HOME, edit = function() editSource("shared/Config/Features.luau", "\tDisplayOfferOnFullDev = true,", "\tDisplayOfferOnFullDev = false,") end })
full(25)
nothing("interrupteur des présentoirs coupé")
interdits(full, "DisplaySlots", { at = HOME })

print("== bandeau ordinaire du tapis")
for _, clicks in { true, false } do -- même défaut, plus ancien : tapis niveau 2 affiché (150 $), monté au panneau
	session({ at = HOME, set = { Cash = 200, OwnedCosmetics = "Dust,Confetti,Foam" } })
	step(1)
	check(up() and ui.banner:GetAttribute("ItemId") == "Treadmill" and text("Price") == "$150", `tapis à 150 $ ({tostring(ui.banner:GetAttribute("ItemId"))}, {text("Price")})`)
	P1:SetAttribute("Cash", 1e30)
	P1:SetAttribute("TreadmillLevel", 1)
	if clicks then
		ui.buy.Activated:Fire()
		check(#BOUGHT == 0, `tapis monté au panneau, puis BUY : rien n'est envoyé ({#BOUGHT})`)
	end
	step(1)
	check(#BOUGHT == 0 and not up(), `tapis monté au panneau, {if clicks then "clic" else "sans clic"} : le bandeau remonte ({#BOUGHT})`)
end
session({ at = HOME, set = { Cash = 200, OwnedCosmetics = "Dust,Confetti,Foam" } })
step(1)
click(ui.buy)
check(#BOUGHT == 1 and BOUGHT[1] == "Treadmill", `tapis inchangé : BUY l'achète ({#BOUGHT})`)
P1:SetAttribute("TreadmillLevel", 1)
step(0.5)
check(up() and ui.banner.Owned.Visible, "son propre achat ne referme pas le bandeau : OWNED")

print("== carte +4 Displays")
local function all(extra) -- 4 + 4 présentoirs en bas, l'étage et ses 8 places
	local set = { DisplaySlotsLevel = 13, ExtraStandsReady = true, PassKnownExtraStands = true }
	for name, value in extra or {} do set[name] = value end
	return { set = set, at = HOME }
end
local function opened() return if #SHOP_OPENS == 0 then "aucune" else `{SHOP_OPENS[1].tab}/{tostring(SHOP_OPENS[1].key)}/{#SHOP_OPENS}` end
session(all())
full()
check(opened() == "Gamepasses/ExtraStands/1", `tout acheté : la boutique sur la carte +4 Displays ({opened()})`)
check(not up() and #PROMPTS == 0 and #BOUGHT == 0, "ni bandeau, ni fenêtre d'achat")
step(5)
check(S.Queue.Current() == "ExtraStands", "elle garde sa place tant que la boutique est ouverte")
ui.shop.Enabled = false
step(1)
check(S.Queue.Current() == nil, "boutique fermée : place rendue")
step(300)
full(25)
check(#SHOP_OPENS == 1, `une fois par partie ({#SHOP_OPENS})`)
session(all({ DisplaySlotsLevel = 12 }))
full()
check(shown() == "DisplaySlots" and #SHOP_OPENS == 0, "il reste une place de l'étage : l'argent du jeu d'abord")
for label, extra in {
	["déjà achetée"] = { PassExtraStands = true },
	["Roblox n'a pas répondu"] = { PassKnownExtraStands = false },
	["pas utilisable dans sa boutique"] = { ExtraStandsReady = false },
} do
	session(all(extra))
	full(25)
	nothing(`+4 Displays, {label}`)
end
session(all())
NO_CARD = true
full(25)
nothing("+4 Displays, pas de carte dans l'écran")
local options = all()
options.edit = closed
session(options)
full(25)
nothing("+4 Displays, achats Robux fermés")
options.edit = function() editSource("shared/Config/Features.luau", "\tRobuxShop = true,", "\tRobuxShop = false,") end
session(options)
full(25)
nothing("+4 Displays, boutique Robux coupée")
for _, case in FORBIDDEN do
	session(all())
	case[2]()
	full(25)
	nothing(`+4 Displays, {case[1]}`)
	case[3]()
end
session(all())
S.Queue.Show("StarterPack", now())
step(1)
S.Queue.Hide("StarterPack", now())
full(25)
check(#SHOP_OPENS == 0, "moins de 3 min après une autre offre Robux : rien")
step(180)
full()
check(opened() == "Gamepasses/ExtraStands/1", `… et la fois d'après, oui ({opened()})`)
session(all())
S.Queue.Show("Notifications", now())
full(1.5)
P1:SetAttribute("PassExtraStands", true)
S.Queue.Reset()
pass(3)
nothing("+4 Displays achetée en attendant son tour")
summary()
