---------------------------------------------------------------- scénarios offrespeed2412 (L-977 point 7, 24/12)
-- Après setup.luau du banc a50. Chaque cas est une séance neuve (session) : une seule offre par séance. Attentes en dur.
-- L-977 : prix ; Ids des gamepasses du jeu DEV ; Texture des Decals d'Assets/Icons lues dans la place DEV le 24/12.
local STEPS = {
	{ key = "DoubleSpeed", n = 2, price = "19", id = 2099495015, image = "rbxassetid://78554076596799" },
	{ key = "DoubleTraining", n = 4, price = "49", id = 2098985017, image = "rbxassetid://116812137035186" },
	{ key = "TrainingTier8", n = 8, price = "99", id = 2104586746, image = "rbxassetid://110400435423589" },
	{ key = "TrainingTier16", n = 16, price = "199", id = 2110710142, image = "rbxassetid://100883583373022" },
	{ key = "TrainingTier32", n = 32, price = "399", id = 2108864025, image = "rbxassetid://101627263330421" },
	{ key = "TrainingTier64", n = 64, price = "799", id = 2108186338, image = "rbxassetid://124962656143661" },
}
local BEFORE_TEXT = '<font color="#FFD23A">Not fast enough?</font> ×2 Speed doubles your treadmill gains.'
local ADVICE_TEXT = '<font color="#FFD23A">Not strong enough?</font> Invite a friend to help you rob this store!'
local playerGui = P1.PlayerGui

local function udim2(x)
	return setmetatable({ X = { Scale = x, Offset = 0 }, Y = { Scale = 0.5, Offset = 0 } }, { __type = "UDim2" })
end
local assets = ReplicatedStorage:FindFirstChild("Assets") or folder(ReplicatedStorage, "Assets")
local empty = folder(assets, "Brouillons") -- un Decal du même nom sans image, avant le bon
local icons = folder(assets, "Icons")
for _, s in STEPS do
	new("Decal", { Name = `UI_Icon_GP_x{s.n}Training`, Texture = "" }, empty)
	new("Decal", { Name = `UI_Icon_GP_x{s.n}Training`, Texture = s.image }, icons)
end

-- Boutique Robux de Clément : l'onglet demandé, et son écran allumé.
SHOP_TABS = {}
SOURCES["stub/RobuxShopController"] = [==[
local S = {}
function S.OpenOn(tab)
	table.insert(SHOP_TABS, tab)
	game:GetService("Players").LocalPlayer.PlayerGui.UI_RobuxShop_v2.Enabled = true
	return true
end
return S
]==]

for zone = 1, 2 do
	local store = new("Model", { Name = "STORE_Z" .. zone })
	store.PrimaryPart = part("Bounds", SHOP_SPOT + Vector3.new(if zone == 2 then 0 else 200, 0, 0), Vector3.new(4, 4, 4), store)
	store:SetAttribute("Zone", zone)
	store.Parent = Workspace
	addTag(store, "NPCStore")
end

local live = 0
local ui -- la séance en cours
-- owned : clés possédées ; opts.unknown : clés sans réponse de Roblox ; opts.offer / button = false : pas posés par Clément ;
-- opts.bare : ni ombre ni attributs Place.
local function session(owned, opts)
	opts = opts or {}
	live += 1
	step(30) -- les minuteries de la séance d'avant (10 s de la carte, 20 s d'attente) sont finies
	forgetClient()
	for _, name in { "UI_HelpInvite", "UI_RobuxShop_v2" } do
		local old = playerGui:FindFirstChild(name)
		if old then
			old:Destroy()
		end
	end
	table.clear(PROMPTS)
	table.clear(SHOP_TABS)
	for _, s in STEPS do
		P1:SetAttribute("Pass" .. s.key, if table.find(owned, s.key) then true else nil)
		P1:SetAttribute("PassKnown" .. s.key, if table.find(opts.unknown or {}, s.key) then nil else true)
	end
	P1:SetAttribute("Damage", 0)
	P1:SetAttribute("ShownSpeed", 0)
	ui = { shop = new("ScreenGui", { Name = "UI_RobuxShop_v2", Enabled = false }, playerGui) }
	ui.shop:SetAttribute("ScreenGroup", "Menu")
	ui.gui = new("ScreenGui", { Name = "UI_HelpInvite", Enabled = false })
	local card = new("Frame", { Name = "Card" }, ui.gui)
	ui.icon = new("ImageLabel", { Name = "Icon", Image = "rbxassetid://102094661385258" }, card)
	ui.message = new("TextLabel", { Name = "Message", Text = "" }, card)
	ui.invite = new("TextButton", { Name = "InviteButton" }, card)
	ui.close = new("TextButton", { Name = "CloseButton" }, card)
	if opts.button ~= false then
		ui.button = new("TextButton", { Name = "SpeedButton", Visible = false }, card)
		ui.box = new("Frame", { Name = "Price", Position = udim2(0.11) }, ui.button)
		ui.amount = new("TextLabel", { Name = "Amount", Text = "88" }, ui.box)
		if not opts.bare then
			ui.shadow = new("TextLabel", { Name = "F2R_Shadow_Amount", Text = "88" }, ui.box)
			for index, s in STEPS do
				ui.box:SetAttribute("Place" .. s.price, udim2(0.2 + index / 100)) -- Place19 = 0.21 … Place799 = 0.26
			end
		end
	end
	if opts.offer ~= false then
		ui.offer = new("Frame", { Name = "SpeedOffer", Visible = false }, card)
		ui.offerIcon = new("ImageLabel", { Name = "OfferIcon", Image = "rbxassetid://1" }, ui.offer)
		ui.offerTitle = new("TextLabel", { Name = "OfferTitle", Text = "NOT FAST ENOUGH?" }, ui.offer)
		ui.offerLine = new("TextLabel", { Name = "OfferLine", Text = "Get ×N Speed!" }, ui.offer)
	end
	ui.gui.Parent = playerGui
	local ctrl = folder(StarterPlayerScripts.Client, "ControllersOS" .. live)
	local uiFolder = folder(ctrl, "UI")
	for _, name in { "Motion", "HudMask", "OfferGate" } do
		moduleScript(uiFolder, name, `client/Controllers/UI/{name}.luau`)
	end
	moduleScript(ctrl, "RobuxShopController", "stub/RobuxShopController")
	ui.help = requireModule(moduleScript(ctrl, "HelpInviteController", "client/Controllers/HelpInviteController.luau"), "client")
	ui.queue = requireModule(ReplicatedStorage.Shared.AutoOffer, "client")
	taskLib.spawn(ui.help.Start)
	step(1)
end
local function catch(night)
	NetS.Server.CatchScene:Fire(P1, night == true, "", 0)
	step(2)
end
local function click(button)
	button.Activated:Fire()
	step(1)
end
local function shows() -- ce que la carte montre
	if not ui.gui.Enabled then
		return "rien"
	end
	return if ui.button and ui.button.Visible then "offre" else "conseil"
end
local function silent(label) -- ni offre, ni boutique, ni fenêtre d'achat ; le conseil d'avant à la place
	check(shows() == "conseil" and #SHOP_TABS == 0 and #PROMPTS == 0, `{label} : aucune offre, ni carte ni boutique (lu {shows()}, {#SHOP_TABS}, {#PROMPTS})`)
end
local function keysUpTo(index)
	local keys = {}
	for i = 1, index do
		table.insert(keys, STEPS[i].key)
	end
	return keys
end

if OS_PASS == "dev" then
	print("-- les six paliers, sur la carte de Clément")
	for index, s in STEPS do
		session(keysUpTo(index - 1))
		catch()
		local tag = `×{s.n}`
		check(shows() == "offre" and ui.offer.Visible and not ui.invite.Visible, tag .. " : la carte montre l'offre")
		check(not ui.icon.Visible and not ui.message.Visible, tag .. " : l'icône et le conseil laissent la place")
		check(ui.offerLine.Text == `Get ×{s.n} Speed!`, `{tag} : « Get ×{s.n} Speed! » (lu « {ui.offerLine.Text} »)`)
		check(ui.offerIcon.Image == s.image, `{tag} : son icône (lu {ui.offerIcon.Image})`)
		check(ui.offerTitle.Text == "NOT FAST ENOUGH?", tag .. " : OfferTitle jamais écrit")
		check(ui.amount.Text == s.price, `{tag} : prix {s.price} (lu {ui.amount.Text})`)
		check(ui.shadow.Text == s.price, `{tag} : ombre du prix {s.price} (lu {ui.shadow.Text})`)
		check(near(ui.box.Position.X.Scale, 0.2 + index / 100), `{tag} : prix à la place Place{s.price} (lu {ui.box.Position.X.Scale})`)
		check(#PROMPTS == 0 and #SHOP_TABS == 0, tag .. " : aucune fenêtre d'achat sans clic")
		click(ui.button)
		check(#PROMPTS == 1 and PROMPTS[1].id == s.id and PROMPTS[1].player == P1, `{tag} : le clic achète {s.key} ({s.id}, lu {PROMPTS[1] and PROMPTS[1].id})`)
		check(not ui.gui.Enabled, tag .. " : carte fermée après le clic")
		step(200)
		catch()
		check(shows() == "conseil" and not ui.offer.Visible and ui.icon.Visible and ui.message.Visible and ui.invite.Visible and ui.message.Text == ADVICE_TEXT, tag .. " : 2e capture, le conseil d'avant et plus d'offre")
		check(#PROMPTS == 1 and #SHOP_TABS == 0, tag .. " : une offre par séance")
	end

	print("-- jamais un palier possédé, ni un palier inconnu")
	session({ "TrainingTier16" })
	catch()
	check(ui.offerLine.Text == "Get ×32 Speed!" and ui.amount.Text == "399", "×16 acheté seul, hors jeu : ×32, 399")
	session(keysUpTo(6))
	catch()
	silent("×64 possédé")
	check(not ui.offer.Visible and ui.icon.Visible and ui.message.Visible, "×64 possédé : le conseil garde son icône et son texte")
	session({ "TrainingTier64" })
	catch()
	silent("×64 possédé seul")
	session(keysUpTo(6), { button = false })
	catch()
	silent("×64 possédé, sans SpeedButton")
	for _, s in STEPS do
		session({}, { unknown = { s.key } })
		catch()
		silent(`Roblox n'a pas répondu pour {s.key}`)
	end
	session({ "DoubleSpeed" }, { unknown = { "TrainingTier64" } })
	catch()
	silent("×2 possédé, ×64 inconnu")
	P1:SetAttribute("PassKnownTrainingTier64", true)
	step(200)
	catch()
	check(shows() == "offre" and ui.offerLine.Text == "Get ×4 Speed!" and ui.amount.Text == "49", "réponse arrivée : ×4 à la capture suivante")

	print("-- essai gratuit de ×2 Speed en cours (Pass et PassTrial posés par le serveur)")
	session({ "DoubleSpeed" })
	P1:SetAttribute("PassTrialDoubleSpeed", true)
	catch()
	check(shows() == "offre" and ui.offerLine.Text == "Get ×4 Speed!", "en essai : jamais ×2, le palier au-dessus")
	P1:SetAttribute("PassDoubleSpeed", nil) -- l'essai finit, la carte est à l'écran
	P1:SetAttribute("PassTrialDoubleSpeed", nil)
	step(0.2)
	click(ui.button)
	check(#PROMPTS == 1 and PROMPTS[1].id == 2098985017, `essai fini avant le clic : le bouton achète le palier affiché, ×4 (lu {PROMPTS[1] and PROMPTS[1].id})`)

	print("-- achat entre l'affichage et le clic")
	session({})
	catch()
	P1:SetAttribute("PassDoubleSpeed", true)
	click(ui.button)
	check(#PROMPTS == 0 and not ui.gui.Enabled, `×2 affiché puis acheté : aucune fenêtre, carte fermée (lu {#PROMPTS})`)
	session({ "DoubleSpeed" })
	catch()
	P1:SetAttribute("PassTrainingTier8", true)
	click(ui.button)
	check(#PROMPTS == 0 and not ui.gui.Enabled, `×4 affiché, ×8 acheté : aucune fenêtre pour un palier devenu inutile (lu {#PROMPTS})`)

	print("-- achat pendant l'attente de son tour")
	for _, button in { true, false } do
		local label = if button then "carte" else "boutique"
		session({}, { button = button })
		ui.queue.Show("Notifications", 0)
		catch()
		check(shows() == "rien" and #SHOP_TABS == 0, label .. " : pas son tour, rien")
		for _, s in STEPS do
			P1:SetAttribute("Pass" .. s.key, true)
		end
		ui.queue.Reset()
		step(3)
		check(shows() == "rien" and #SHOP_TABS == 0 and #PROMPTS == 0, label .. " : ×64 acheté en attendant, rien")
		check(ui.queue.Current() == nil, label .. " : sa place est rendue")
	end
	session({})
	ui.queue.Show("Notifications", 0)
	catch()
	P1:SetAttribute("PassDoubleSpeed", true)
	ui.queue.Reset()
	step(3)
	check(shows() == "offre" and ui.offerLine.Text == "Get ×4 Speed!" and ui.amount.Text == "49" and ui.queue.Current() == "SpeedOffer", "×2 acheté en attendant : ×4 à son tour, dans la file")

	print("-- replis")
	session(keysUpTo(3), { offer = false })
	catch()
	check(shows() == "offre" and ui.message.Visible and ui.icon.Visible, "sans SpeedOffer : l'offre dans Message, l'icône reste")
	check(ui.message.Text == '<font color="#FFD23A">Not fast enough?</font> Get ×16 Speed!', `sans SpeedOffer : « Not fast enough? » en jaune puis « Get ×16 Speed! » (lu « {ui.message.Text} »)`)
	check(ui.amount.Text == "199" and ui.shadow.Text == "199", "sans SpeedOffer : prix 199 et son ombre")
	click(ui.button)
	check(#PROMPTS == 1 and PROMPTS[1].id == 2110710142, "sans SpeedOffer : le clic achète ×16")
	session({ "DoubleSpeed" }, { button = false })
	catch()
	check(#SHOP_TABS == 1 and SHOP_TABS[1] == "Gamepasses" and shows() == "rien" and #PROMPTS == 0, "sans SpeedButton : la boutique sur Gamepasses, sans carte ni achat")
	session({}, { bare = true })
	catch()
	check(ui.amount.Text == "19" and near(ui.box.Position.X.Scale, 0.11), "sans ombre ni attribut Place : prix 19, à la place posée par Clément")
	icons.UI_Icon_GP_x8Training.Texture = ""
	session(keysUpTo(2))
	catch()
	check(ui.offerIcon.Image == "" and ui.offerLine.Text == "Get ×8 Speed!", `icône absente : vide, jamais celle d'un autre palier (lu « {ui.offerIcon.Image} »)`)
	icons.UI_Icon_GP_x8Training.Texture = STEPS[3].image

	print("-- quand l'offre ne sort pas")
	session({})
	P1:SetAttribute("Damage", 1e12)
	catch(true)
	check(#SHOP_TABS == 0 and #PROMPTS == 0 and not (ui.button.Visible or ui.offer.Visible), "la nuit : pas d'offre")
	step(200)
	P1:SetAttribute("ShownSpeed", 1e12)
	catch()
	check(shows() == "rien" and not ui.offer.Visible, "assez de vitesse : rien")
	P1:SetAttribute("ShownSpeed", 0)
	at(ROOT1, SHOP_SPOT + Vector3.new(200, 0, 0))
	catch()
	check(not ui.button.Visible and not ui.offer.Visible, "attrapé en zone 1 : pas d'offre")
	at(ROOT1, SHOP_SPOT)
	step(200)
	catch()
	check(shows() == "offre", "de jour en zone 2 : l'offre")
	ui.shop.Enabled = true
	step(1)
	check(not ui.gui.Enabled and ui.queue.Current() == nil, "le joueur ouvre une fenêtre : la carte s'efface, sa place est rendue")
elseif OS_PASS == "publie" then
	print("-- DEV publié : achats fermés tant que l'état du serveur n'est pas reçu (Monetization.PurchasesBlocked)")
	local pending = true
	local function follow()
		requireModule(ReplicatedStorage.Shared.LiveFeatures, "client").ServerPending = function()
			return pending
		end
	end
	session({ "DoubleSpeed" })
	follow()
	catch()
	silent("achats fermés")
	pending = false
	step(200)
	catch()
	check(shows() == "offre" and ui.offerLine.Text == "Get ×4 Speed!", `achats ouverts : ×4 (lu {shows()}, {#SHOP_TABS})`)
	pending = true
	click(ui.button)
	check(#PROMPTS == 0 and not ui.gui.Enabled, `refermés avant le clic : aucune fenêtre (lu {#PROMPTS})`)
elseif OS_PASS == "prod" then
	print("-- interrupteur coupé (PROD, fichier tel quel) : l'offre ×2 d'avant")
	session({})
	catch()
	check(shows() == "offre" and ui.message.Text == BEFORE_TEXT, `texte d'avant (lu « {ui.message.Text} »)`)
	check(ui.message.Visible and ui.icon.Visible and not ui.offer.Visible and ui.offerLine.Text == "Get ×N Speed!" and ui.offerIcon.Image == "rbxassetid://1", "SpeedOffer reste cachée, jamais remplie")
	check(ui.amount.Text == "19" and near(ui.box.Position.X.Scale, 0.11), "prix 19, pas déplacé")
	click(ui.button)
	check(#PROMPTS == 1 and PROMPTS[1].id == 2101984255, "le clic achète ×2 Speed")
	for _, s in STEPS do
		session({ s.key })
		catch()
		silent(`×{s.n} possédé, comme avant`)
	end
	session({}, { unknown = { "DoubleSpeed" } })
	catch()
	silent("×2 inconnu")
	session({}, { unknown = { "TrainingTier64" } })
	catch()
	check(shows() == "offre" and ui.message.Text == BEFORE_TEXT, "×64 inconnu : ×2 proposé, comme avant")
	session({}, { button = false })
	catch()
	check(#SHOP_TABS == 1 and SHOP_TABS[1] == "Gamepasses" and shows() == "rien", "sans SpeedButton : la boutique, comme avant")
elseif OS_PASS == "test" or OS_PASS == "publiecoupe" then
	print("-- achats coupés : " .. OS_PASS)
	session({})
	catch()
	silent("achats coupés")
	session({ "DoubleSpeed" }, { button = false })
	catch()
	silent("achats coupés, sans SpeedButton")
else
	print("-- DEV, TrainingTiers coupé : ×2 Speed (PassKey)")
	session({}, { unknown = { "TrainingTier8", "TrainingTier64" } })
	catch()
	check(shows() == "offre" and ui.offerLine.Text == "Get ×2 Speed!" and ui.amount.Text == "19", `×2, 19, sans attendre les paliers pas en vente (lu {shows()}, « {ui.offerLine.Text} »)`)
	click(ui.button)
	check(#PROMPTS == 1 and PROMPTS[1].id == 2099495015, "le clic achète ×2 Speed")
	session({ "DoubleSpeed" })
	catch()
	silent("×2 possédé, échelle coupée")
end
summary()
