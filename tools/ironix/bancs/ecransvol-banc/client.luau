---------------------------------------------------------------- ecransvol : les écrans de vol chez un joueur (client)
-- MODE : ecran, coupe, affiche. Écrans refaits d'après la place DEV (noms, textes d'exemple, attributs). P1 = Alice (101).
SOURCES["stub/TheftAlertController"] = [==[
local A = { shown = false }
function A.IsShown() return A.shown end
return A
]==]
-- Produits « créés » et vente prête dans la copie ; MONEY_OPEN (global du banc) ferme ou ouvre les achats comme PurchasesBlocked.
MONEY_OPEN = false
for _, change in {
	{ "Config/Monetization", "\nlocal REVENGE_READY = %a+", "\nlocal REVENGE_READY = true" },
	{ "Config/Monetization", "(function Monetization%.RevengeOfferFor[^\n]*)", "%1\n\tif MONEY_OPEN ~= true then return nil end" },
	{ "Config/ProductIds", "\n\tRevenge2 = %d+,", "\n\tRevenge2 = 8849," },
} do
	local key, n = `shared/{change[1]}.luau`, 0
	SOURCES[key], n = string.gsub(SOURCES[key], change[2], change[3])
	assert(n == 1, `réglage du banc : {change[2]} ({n})`)
end
local ALERT_MODULE = moduleScript(CONTROLLERS, "TheftAlertController", "stub/TheftAlertController")
for _, name in { "RarityFx", "HudMask", "Appear", "OfferGate", "TopSlot", "PlayerView" } do
	if UI_FOLDER:FindFirstChild(name) == nil then
		moduleScript(UI_FOLDER, name, `client/Controllers/UI/{name}.luau`)
	end
end
local escapeFolder = folder(CONTROLLERS, "Escape")
moduleScript(escapeFolder, "SecuredBanner", "client/Controllers/Escape/SecuredBanner.luau")
moduleScript(CONTROLLERS, "VfxController", "fake/VfxController.luau")
local WANTED = moduleScript(CONTROLLERS, "WantedController", "client/Controllers/WantedController.luau")
local SCREENS = moduleScript(CONTROLLERS, "TheftScreensController", "client/Controllers/TheftScreensController.luau")

local NetServer = requireModule(ReplicatedStorage.Shared.Net.Net, "server")
local Items = requireModule(ReplicatedStorage.Shared.Config.Items, "client")
local AutoOffer = requireModule(ReplicatedStorage.Shared.AutoOffer, "client")
local HudMask = requireModule(UI_FOLDER.HudMask, "client")
local TopSlot = requireModule(UI_FOLDER.TopSlot, "client")
local Fx = requireModule(UI_FOLDER.RarityFx, "client")
local Alert = requireModule(ALERT_MODULE, "client")
local Chase = requireModule(CHASE_MODULE, "client")

local function itemOf(rarity)
	for _, item in Items.List do
		if item.Rarity == rarity and not item.TutorialOnly and not item.Exclusive then
			return item
		end
	end
	return nil
end
local common, epic, mythic = itemOf("Common"), itemOf("Epic"), itemOf("Mythic")
for _, item in { common, epic, mythic } do
	new("Decal", { Name = "ICON_" .. item.Id, Texture = "rbxassetid://ic-" .. item.Id }, ICONS_FOLDER)
end
local anims = folder(folder(ASSETS, "Animations"), "Player")
new("Animation", { Name = "RevengeDance" }, anims)
new("Animation", { Name = "VictimSad" }, anims)

local GREEN_TEXT = Color3.new(1, 1, 1)
local function text(panel, name, value)
	new("TextLabel", { Name = "F2R_Shadow_" .. name, Text = value }, panel)
	return new("TextLabel", { Name = name, Text = value, TextColor3 = GREEN_TEXT }, panel)
end
local function theftScreen(name, who)
	local gui = new("ScreenGui", { Name = name, Enabled = false, ResetOnSpawn = false })
	gui:SetAttribute("SideGap", 12)
	gui:SetAttribute("SmallScreenTop", 60)
	local panel = new("Frame", { Name = "Panel", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.038), Size = UDim2.fromOffset(576, 227) }, gui)
	new("ViewportFrame", { Name = who .. "View" }, panel)
	new("ImageLabel", { Name = who .. "Portrait", Visible = false }, panel)
	text(panel, who .. "Name", "PLAYER")
	new("ImageLabel", { Name = "ItemIcon", Image = "" }, panel)
	text(panel, "ItemName", "ITEM\nNAME")
	new("UIGradient", { Name = "UIGradient" }, text(panel, "ItemRarity", "RARITY"))
	text(panel, "ItemRate", "+$0/s")
	return gui, panel
end
local function revengeScreen()
	local gui, panel = theftScreen("UI_Revenge", "Thief")
	text(panel, "Title", "REVENGE!")
	text(panel, "CopyLabel", "YOU GET A COPY")
	text(panel, "ActionLabel", "GET IT BACK")
	text(new("Frame", { Name = "GetBackButton" }, panel), "PriceText", "0")
	new("TextButton", { Name = "Hit_GetBack" }, panel)
	new("TextButton", { Name = "Hit_Close" }, panel)
	gui.Parent = PLAYER_GUI
	return gui
end
local function winScreen()
	local gui, panel = theftScreen("UI_StealWin", "Victim")
	text(panel, "Title", "YOU STOLE IT!")
	new("TextButton", { Name = "Hit_Skip" }, panel)
	gui.Parent = PLAYER_GUI
	return gui
end
-- Affiche de Clément : 84,9 % de la hauteur de List (100 px ici), 172 % quand il porte un objet.
local function wantedScreen()
	local gui = new("ScreenGui", { Name = "UI_Wanted", Enabled = false, ResetOnSpawn = false })
	local list = new("Frame", { Name = "List", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 62), Size = UDim2.fromOffset(600, 100) }, gui)
	new("UIListLayout", { Padding = { Scale = 0, Offset = 6 } }, list)
	local template = new("Frame", { Name = "Template", Visible = false, Size = UDim2.fromScale(0.85, 1) }, list)
	template:SetAttribute("NormalSize", UDim2.fromScale(0.85, 1))
	template:SetAttribute("WideSize", UDim2.fromScale(1.72, 1))
	local holding = new("Frame", { Name = "Holding", Visible = false }, template)
	new("ImageLabel", { Name = "ItemIcon", Image = "" }, holding)
	new("Frame", { Name = "RatePill" }, holding)
	new("TextLabel", { Name = "ItemRate", Text = "" }, holding)
	for _, spec in { { "Avatar", "ImageLabel" }, { "PlayerName", "TextLabel" }, { "Cross", "ImageLabel" } } do
		local part = new(spec[2], { Name = spec[1], Position = UDim2.fromScale(0.5, 0.5), Visible = spec[1] ~= "Cross" }, template)
		part:SetAttribute("NormalPosition", UDim2.fromScale(0.5, 0.5))
		part:SetAttribute("WidePosition", UDim2.fromScale(0.26, 0.5))
	end
	local more = new("Frame", { Name = "More", Visible = false, Size = UDim2.fromScale(0.42, 0.35) }, list)
	new("TextLabel", { Name = "Label", Text = "" }, more)
	gui.Parent = PLAYER_GUI
	return gui
end

local Wanted = requireModule(WANTED, "client")
local wantedGui = wantedScreen()
taskLib.spawn(Wanted.Start)
local function wanted(id, name, inside, holding, itemId)
	NetServer.Server.Wanted:Fire(P1, id, name, inside, holding, itemId)
	fine(0.1)
end

if MODE == "affiche" then
	print("\n== L'objet porté et l'affiche large")
	local function row(id)
		return wantedGui.List:FindFirstChild("Wanted_" .. id)
	end
	wanted(201, "Bob", true, false)
	check(wantedGui.Enabled and row(201).Holding.Visible == false and sameUDim2(row(201).Size, UDim2.fromScale(0.85, 1)), "Bob dedans, mains vides : affiche normale")
	wanted(201, "Bob", true, true, epic.Id)
	local r = row(201)
	check(r.Holding.Visible and r.Holding.ItemIcon.Visible and r.Holding.ItemIcon.Image == "rbxassetid://ic-" .. epic.Id, "il prend un objet : son icône")
	check(r.Holding.ItemRate.Text == "$15.6M/s" and r.Holding.ItemRate.Visible and r.Holding.RatePill.Visible, `son revenu, celui de l'alerte de vol ({epic.Id} : {r.Holding.ItemRate.Text})`)
	check(sameUDim2(r.Size, UDim2.fromScale(1.72, 1)) and sameUDim2(r.Avatar.Position, UDim2.fromScale(0.26, 0.5)) and sameUDim2(r.Cross.Position, UDim2.fromScale(0.26, 0.5)), "affiche large, éléments aux places larges")
	wanted(201, "Bob", false, true) -- déposé : le serveur ne sait plus quel objet
	check(row(201).Cross.Visible and row(201).Holding.ItemIcon.Image == "rbxassetid://ic-" .. epic.Id and row(201).Holding.ItemIcon.Visible, "sorti : croix, et l'objet qu'il avait")
	wanted(201, "Bob", true, false)
	check(sameUDim2(row(201).Size, UDim2.fromScale(0.85, 1)) and sameUDim2(row(201).Avatar.Position, UDim2.fromScale(0.5, 0.5)) and row(201).Cross.Visible == false, "revenu sans objet : affiche normale")
	wanted(202, "Cy", true, true, "Z9_Inconnu")
	check(row(202).Holding.ItemRate.Visible == false and row(202).Holding.RatePill.Visible == false, "objet inconnu : pas de pastille vide")
	print("\n== Plus d'affiches que de place : 600 px, affiche 91 px (large 178), pastille « +N » 48")
	for i = 3, 6 do
		wanted(200 + i, "P" .. i, true, false)
	end
	-- Cy 178 + 5 × 91 = 633 − 6 = 627 > 600 ; reste 552 : 178 + 4 × 91 = 542 − 6 : cinq affiches, une comptée
	local seen = 0
	for id = 201, 206 do
		seen += if row(id).Visible then 1 else 0
	end
	check(seen == 5 and row(206).Visible == false and wantedGui.List.More.Visible and wantedGui.List.More.Label.Text == "+1", `cinq affiches et « +1 » ({seen}, {wantedGui.List.More.Label.Text})`)
	wanted(206, "P6", true, true, common.Id)
	-- deux larges 356 + 2 × 91 = 538 − 6 : quatre affiches, deux comptées ; P6 porte un objet : montré
	check(row(206).Visible and row(202).Visible and row(204).Visible == false and row(205).Visible == false and wantedGui.List.More.Label.Text == "+2", `le porteur passe devant ({wantedGui.List.More.Label.Text})`)
	for id = 203, 206 do
		wanted(id, "P", false, false)
	end
	fine(3)
	check(row(201).Visible and row(202).Visible and wantedGui.List.More.Visible == false, "de nouveau la place : plus de « +N »")
	print("\n== Avec l'alerte de vol : dessous, sur les cinq tailles d'écran")
	-- Bandeau posé par Clément : 36,49 % de la largeur (486,6 px au plus), 3,548 fois plus large que haut, à 1,03 % du haut ;
	-- List : 22,05 % de la hauteur, de 86 à 129 px, à 62 px du haut. Attendus calculés à la main, à 1 px près.
	local list = wantedGui.List
	local alert = new("ScreenGui", { Name = "UI_TheftAlert", Enabled = false }, PLAYER_GUI)
	local banner = new("Frame", { Name = "Banner", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.0103) }, alert)
	for _, case in {
		{ "petit téléphone", 667, 375, 243.4, 68.6, 86, 78.5 },
		{ "téléphone", 844, 390, 308, 86.8, 86, 96.8 },
		{ "tablette", 1180, 820, 430.6, 121.4, 129, 135.8 },
		{ "PC", 1920, 1080, 486.6, 137.1, 129, 154.2 },
		{ "console", 1920, 1080, 486.6, 137.1, 129, 154.2 },
	} do
		SCREEN_SIZE = Vector2.new(case[2], case[3])
		banner.Size = UDim2.fromOffset(case[4], case[5])
		list.Size = UDim2.new(1, 0, 0, case[6])
		fine(0.2)
		check(wantedGui.Enabled and near(list.AbsolutePosition.Y, 62, 0.01), `{case[1]}, sans alerte : à 62 px, la place de Clément`)
		alert.Enabled = true
		fine(0.2)
		check(wantedGui.Enabled and near(list.AbsolutePosition.Y, case[7], 1), `{case[1]} : dessous, à {case[7]} px ({list.AbsolutePosition.Y})`)
		check(list.AbsolutePosition.Y >= banner.AbsolutePosition.Y + banner.AbsoluteSize.Y and list.AbsolutePosition.Y + list.AbsoluteSize.Y <= case[3] / 2, `{case[1]} : ne cache rien du bandeau, ne passe pas le milieu de l'écran`)
		alert.Enabled = false
		fine(0.2)
	end
	alert.Enabled = true
	fine(0.2)
	local placed = list.AbsolutePosition.Y
	local scale = new("UIScale", { Name = "MotionScale", Scale = 0.2 }, banner)
	fine(0.2)
	check(list.AbsolutePosition.Y == placed and wantedGui.Enabled, "bandeau en train de s'ouvrir : les affiches ne bougent pas")
	scale:Destroy()
	banner.Size = UDim2.fromOffset(486, 450)
	fine(0.2)
	check(wantedGui.Enabled == false and #Wanted.GetState() == 2, "pas la place : elles attendent, les intrus sont retenus")
	alert.Enabled = false
	fine(0.2)
	check(wantedGui.Enabled and near(list.AbsolutePosition.Y, 62, 0.01), "alerte finie : elles reviennent à la place de Clément")
	check(not logHas("WantedController", "WARN"), "aucune erreur")
	summary()
	return
end

---------------------------------------------------------------- écrans d'un vol
local escape = makeEscape()
new("Frame", { Name = "Veil", Visible = true }, escape)
new("Frame", { Name = "Card", Visible = true }, escape)
new("Frame", { Name = "SecuredFx", Visible = false }, escape)
local revengeGui, winGui = revengeScreen(), winScreen()
local hud = makeHud()
local topRow = new("Frame", { Name = "TopLeftRow", Visible = true }, hud)
local _, stack = makeToast()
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
local Feel = requireModule(FEEL_MODULE, "client")
local Screens = requireModule(SCREENS, "client")
taskLib.spawn(Notify.Start)
taskLib.spawn(Feel.Start)
taskLib.spawn(Screens.Start)
fine(0.1)

-- Bob (301), le voleur, chargé chez Alice : effets, son, outil et objet porté dans son personnage.
local function player(id, name)
	local p = new("Player", { Name = name, UserId = id, DisplayName = name })
	local character = new("Model", { Name = name })
	new("Part", { Name = "HumanoidRootPart", Size = Vector3.new(2, 2, 1), CFrame = CFrame.new(50, 3, 0) }, character)
	new("Part", { Name = "Head", Size = Vector3.new(1, 5, 1), CFrame = CFrame.new(50, 3, 0) }, character)
	new("Humanoid", { Name = "Humanoid" }, character)
	new("Script", { Name = "Mauvais" }, character)
	new("Tool", { Name = "Batte" }, character)
	new("ParticleEmitter", { Name = "Aura" }, character.Head)
	new("Model", { Name = "CarryVisual" }, character)
	character.Parent = Workspace
	p.Character = character
	p.Parent = Players
	return p
end
local bob = player(301, "Bob")
local function offer(id, item, income, price, thief, name)
	NetServer.Server.RevengeOffer:Fire(P1, id, thief or 301, name or "Bob", item.Id, income, price, nil, nil)
end
local function answer(id, value)
	NetServer.Server.RevengeState:Fire(P1, id, value)
end
local function win(item, income, victim, name)
	NetServer.Server.StealWin:Fire(P1, victim or 301, name or "Bob", item.Id, income)
	NetServer.Server.ItemSecured:Fire(P1, item.Id, income, nil, nil, "Player")
end
local CALLS = {}
ReplicatedStorage.Remotes.RevengeBuy.OnServerEvent:Connect(function(_, ...)
	table.insert(CALLS, { name = "RevengeBuy", args = { ... } })
end)
local function buys()
	local list = {}
	for _, call in CALLS do
		if call.name == "RevengeBuy" then
			table.insert(list, call.args[1])
		end
	end
	return list
end
local function sameTwice(panel, name, value)
	local label, shadow = panel:FindFirstChild(name, true), panel:FindFirstChild("F2R_Shadow_" .. name, true)
	return label.Text == value and shadow.Text == value
end
local function state()
	return Screens.GetState()
end
local panel = revengeGui.Panel

if MODE == "coupe" then
	print("\n== Interrupteurs coupés")
	offer("vol-1", epic, 1000, 49)
	wanted(301, "Bob", true, true, epic.Id)
	win(epic, 1000)
	fine(0.3)
	check(escape.Enabled and escape.Card.Visible and escape.Banner.Title.Text == "Item secured!", "voleur : la carte ITEM SECURED d'avant")
	fine(4)
	check(revengeGui.Enabled == false and winGui.Enabled == false and wantedGui.Enabled == false, "aucun des trois écrans")
	check(sameTwice(panel, "ThiefName", "PLAYER") and panel.Hit_GetBack ~= nil and state().Offers == 0 and state().Wins == 0, "écrans jamais touchés, rien en attente")
	check(topRow.Visible and not HudMask.IsActive() and #THUMBNAILS == 0, "HUD intact")
	summary()
	return
end

print("\n== Achats fermés : l'écran, son vrai prix, chaque élément")
Alert.shown = true
offer("Closed_1", epic, 1234, 49)
fine(3)
check(revengeGui.Enabled == false and state().Offers == 1, "alerte de vol encore là : il attend")
Alert.shown = false
fine(0.8)
check(revengeGui.Enabled == false, "0,8 s après l'alerte : pas encore")
fine(0.4)
check(revengeGui.Enabled == true and state().Shown == "Revenge", "1 s après : montré")
check(sameTwice(panel, "ThiefName", "BOB") and sameTwice(panel, "ItemName", string.upper(epic.DisplayName)) and sameTwice(panel, "ItemRarity", "EPIC"), "voleur, objet, rareté, et leurs ombres")
check(sameTwice(panel, "ItemRate", "+$1.23K/s") or sameTwice(panel, "ItemRate", "+$1.2K/s"), `revenu ({panel.ItemRate.Text})`)
check(sameTwice(panel, "PriceText", "49"), `prix prévu : 49 ({panel.GetBackButton.PriceText.Text})`)
check(sameTwice(panel, "ActionLabel", "COMING SOON") and state().Closed == true, "le bouton dit que ce n'est pas ouvert")
check(panel.CopyLabel.Text == "YOU GET A COPY" and panel.Title.Text == "REVENGE!", "textes fixes de Clément gardés")
check(panel.ItemIcon.Image == "rbxassetid://ic-" .. epic.Id and panel.ItemIcon.Visible, "icône de l'objet")
check(Fx.GetKind(panel.ItemRarity) == "Static" and panel.ItemRarity.UIGradient.Enabled == false, "couleur de la rareté à la place du vert d'exemple")
local view = panel.ThiefView
local world = view:FindFirstChildOfClass("WorldModel")
local copy = if world then world:FindFirstChild("Bob") else nil
check(copy ~= nil and view.CurrentCamera ~= nil and view.Visible and panel.ThiefPortrait.Visible == false, "avatar 3D du voleur, pas le portrait")
check(copy ~= nil and copy:FindFirstChild("Head") ~= nil and copy:FindFirstChild("Mauvais") == nil and copy:FindFirstChild("Batte") == nil and copy:FindFirstChild("CarryVisual") == nil and copy:FindFirstChild("Aura", true) == nil, "sans script, outil, effet ni objet porté")
check(bob.Character:FindFirstChild("Batte") ~= nil and bob.Character:FindFirstChild("Aura", true) ~= nil, "le vrai personnage n'est pas touché")
check(#TRACKS == 1 and TRACKS[1].name == "RevengeDance" and TRACKS[1].looped == true, "RevengeDance en boucle")
check(topRow.Visible == false and hud.Enabled == true, "rangée du haut cachée, le reste du HUD là")
fine(0.3)
check(sameUDim2(panel.Position, UDim2.fromScale(0.5, 0.038)), "posé à la place de Clément")
panel.Hit_GetBack.Activated:Fire()
fine(0.2)
check(#buys() == 0 and toasts("isn't open yet") == 1 and state().Phase == "Idle" and revengeGui.Enabled, "toucher : un message, rien n'est demandé au serveur, l'écran reste")
fine(10.6) -- 0,2 (0,8 + 0,4 − 1) + 0,3 + 0,2 + 10,6 = 11,3 s
check(revengeGui.Enabled == true, "11,3 s : encore là")
fine(1.2)
check(revengeGui.Enabled == false and state().Shown == nil, "12 s : parti")
check(topRow.Visible and not HudMask.IsActive() and world.Parent == nil and view.CurrentCamera == nil, "HUD rendu, avatar détruit")
check(sameUDim2(panel.Position, UDim2.fromScale(0.5, 0.038)), "place de Clément remise")

print("\n== Plusieurs vols : le plus fort d'abord, un à la fois ; fermeture")
offer("Closed_2", common, 5, 19)
offer("Closed_3", mythic, 90000, 99)
fine(1.3)
check(sameTwice(panel, "ItemRarity", "MYTHIC") and panel.GetBackButton.PriceText.Text == "99" and state().Offers == 1, "le Mythique d'abord, 99")
panel.Hit_Close.Activated:Fire()
fine(0.1)
check(revengeGui.Enabled == true, "0,1 s : il sort encore (0,15 s)")
fine(0.2)
check(revengeGui.Enabled == false, "fermé")
fine(1.4)
check(revengeGui.Enabled and sameTwice(panel, "ItemRarity", "COMMON") and panel.GetBackButton.PriceText.Text == "19" and state().Offers == 0, "puis le Commun, 19")
panel.Hit_Close.Activated:Fire()
fine(0.5)

print("\n== Moments où il attend, et où il se range")
local function waits(label, on, off)
	on()
	offer("Closed_w", epic, 10, 49)
	fine(1.6)
	check(revengeGui.Enabled == false and state().Offers == 1, `{label} : il attend`)
	off()
	fine(0.7)
	check(revengeGui.Enabled == false, `{label} fini depuis 0,7 s : pas encore`)
	fine(0.7)
	check(revengeGui.Enabled == true, `{label} fini : montré`)
	on()
	fine(0.4)
	check(revengeGui.Enabled == false and state().Offers == 1, `{label}, écran ouvert : rangé`)
	off()
	fine(1.4)
	check(revengeGui.Enabled == true, `{label} fini : il revient`)
	panel.Hit_Close.Activated:Fire()
	fine(0.5)
	check(state().Offers == 0 and topRow.Visible, `{label} : fermé pour de bon`)
end
local function attribute(name, value)
	return function() P1:SetAttribute(name, value) end, function() P1:SetAttribute(name, nil) end
end
waits("tuto", attribute("TutorialStep", 4))
waits("objet porté", attribute("Carrying", "Epic"))
waits("dans un magasin", attribute("StealthStore", "Store_1"))
waits("ouverture d'un colis", attribute("RevealProtected", true))
waits("autre alerte de vol", function() Alert.shown = true end, function() Alert.shown = false end)
waits("poursuite", function() Chase.chased = true end, function() Chase.chased = false end)
waits("capture", function() HudMask.Push("Catch", { KeepScreens = {} }) end, function() HudMask.Pop("Catch") end)
local window = new("ScreenGui", { Name = "UI_Index", Enabled = false }, PLAYER_GUI)
window:SetAttribute("ScreenGroup", "Menu")
waits("autre fenêtre", function() window.Enabled = true end, function() window.Enabled = false end)
wanted(302, "Cy", true, false)
offer("Closed_w", epic, 10, 49)
fine(2)
check(revengeGui.Enabled == false and wantedGui.Enabled, "un intrus dans la boutique (cartes WANTED, même place) : il attend")
wanted(302, "Cy", false, false)
fine(4.2)
check(revengeGui.Enabled == true and wantedGui.Enabled == false, "l'intrus parti : montré")
panel.Hit_Close.Activated:Fire()
fine(0.5)
AutoOffer.Show("StarterPack", os.clock())
offer("Closed_w", epic, 10, 49)
fine(1.6)
check(revengeGui.Enabled == false, "offre automatique à l'écran : il attend")
AutoOffer.Hide("StarterPack", os.clock())
fine(1.4)
check(revengeGui.Enabled == true and AutoOffer.Turn("FreeGift", os.clock()) == false, "puis montré, et les offres automatiques attendent")
fine(9)
P1:SetAttribute("Carrying", "Epic")
fine(1.5) -- moins de 3 s restantes
P1:SetAttribute("Carrying", nil)
fine(2)
check(revengeGui.Enabled == false and state().Offers == 0, "dérangé à la fin de ses 12 s : il ne revient pas")

print("\n== Barre de Roblox trop près : plus bas")
TOPBAR.Min.X = 345 -- panneau de 352 à 928 : 7 px, moins que SideGap
offer("Closed_w", epic, 10, 49)
fine(1.7)
check(sameUDim2(panel.Position, UDim2.new(0.5, 0, 0, 60)), "à 60 px du haut")
panel.Hit_Close.Activated:Fire()
fine(0.5)
TOPBAR.Min.X = 0

print("\n== Voleur parti ou inconnu : le portrait")
offer("Closed_p", epic, 10, 49, 999, "Zoe")
fine(1.6)
check(view.Visible == false and panel.ThiefPortrait.Visible and panel.ThiefPortrait.Image == "rbxthumb://999" and sameTwice(panel, "ThiefName", "ZOE"), "portrait de Zoe, pas d'avatar")
panel.Hit_Close.Activated:Fire()
fine(0.5)

print("\n== Achats ouverts : demande, attente, réponses")
MONEY_OPEN = true
offer("vol-1", epic, 10, 49)
fine(1.4)
check(state().Closed == false and sameTwice(panel, "ActionLabel", "GET IT BACK"), "« GET IT BACK »")
panel.Hit_GetBack.Activated:Fire()
panel.Hit_GetBack.Activated:Fire()
fine(0.2)
check(#buys() == 1 and buys()[1] == "vol-1" and sameTwice(panel, "ActionLabel", "ONE MOMENT..."), "une seule demande, l'identifiant du vol seul, le bouton attend")
answer("vol-1", "Opened")
fine(20)
check(revengeGui.Enabled == true and state().Phase == "Opened", "fenêtre d'achat ouverte : les 12 s sont arrêtées")
panel.Hit_GetBack.Activated:Fire()
fine(0.2)
check(#buys() == 1, "touché pendant que la fenêtre est ouverte : pas de deuxième demande")
answer("vol-1", "Cancelled")
fine(0.2)
check(state().Phase == "Idle" and sameTwice(panel, "ActionLabel", "GET IT BACK"), "fermée sans achat : le bouton revient")
fine(1.1)
panel.Hit_GetBack.Activated:Fire()
fine(0.2)
check(#buys() == 2, "il se redemande")
answer("vol-1", "Inventory")
fine(0.4)
check(revengeGui.Enabled == false and state().Offers == 0, "copie livrée : fini")
offer("vol-2", epic, 10, 49)
fine(1.4)
panel.Hit_GetBack.Activated:Fire()
fine(21)
check(revengeGui.Enabled and state().Phase == "Idle", "serveur muet 20 s : le bouton se rend")
answer("vol-2", "Limit")
fine(0.4)
check(revengeGui.Enabled == false, "limite du jour : fini")
offer("vol-3", epic, 10, 49)
answer("vol-3", "Expired")
fine(2)
check(revengeGui.Enabled == false and state().Offers == 0, "offre finie pendant l'attente : jamais montrée")
offer("vol-4", epic, 10, 49)
fine(1.4)
MONEY_OPEN = false
fine(0.2)
panel.Hit_GetBack.Activated:Fire()
fine(0.2)
check(sameTwice(panel, "ActionLabel", "COMING SOON") and #buys() == 3, "achats coupés en route : fermé, rien demandé")
panel.Hit_Close.Activated:Fire()
fine(0.5)
P1:SetAttribute("Carrying", "Epic")
offer("vol-5", epic, 10, 49)
fine(601)
P1:SetAttribute("Carrying", nil)
fine(2)
check(revengeGui.Enabled == false and state().Offers == 0, "plus de 10 min après le vol : oubliée")

print("\n== Le voleur : YOU STOLE IT!")
local won = winGui.Panel
local sounds, tracks = #SOUNDS_PLAYED, #TRACKS
win(epic, 1234)
fine(0.05)
check(winGui.Enabled and state().Shown == "StealWin", "montré tout de suite")
check(sameTwice(won, "VictimName", "BOB") and sameTwice(won, "ItemName", string.upper(epic.DisplayName)) and sameTwice(won, "ItemRarity", "EPIC") and string.sub(won.ItemRate.Text, 1, 4) == "+$1.", "victime, objet, rareté, revenu")
check(won.ItemIcon.Image == "rbxassetid://ic-" .. epic.Id and won.Title.Text == "YOU STOLE IT!", "icône, titre de Clément")
check(TRACKS[tracks + 1] ~= nil and TRACKS[tracks + 1].name == "VictimSad", "VictimSad en boucle")
check(escape.Enabled and escape.Card.Visible == false and escape.Banner.Visible == false and escape.Veil.Visible == false, "la carte ITEM SECURED cachée")
check(escape.Flash.BackgroundTransparency < 1, "le flash reste")
NetServer.Server.Notify:Fire(P1, "You stole the X: it's in your hand", "Info")
fine(0.5)
check(toasts("in your hand") == 0, "le message attend")
local names = {}
for i = sounds + 1, #SOUNDS_PLAYED do
	names[SOUNDS_PLAYED[i].name] = true
end
check(names.Heist_Escape and not names.Heist_SafeFlash, "un seul son d'arrivée (L-1057, 26/12)")
fine(1.7)
check(winGui.Enabled and escape.Card.Visible == true and escape.Banner.Visible == true and escape.Veil.Visible == true and escape.SecuredFx.Visible == false and escape.Enabled == false, "2,25 s : UI_Escape éteint et remis comme avant, le panneau encore là")
fine(0.6)
check(winGui.Enabled == false and toasts("in your hand") == 1, "2,5 s : parti, puis le message")
check(topRow.Visible and not HudMask.IsActive(), "HUD rendu")
wanted(302, "Cy", true, false)
win(epic, 1234)
fine(0.1)
check(winGui.Enabled and wantedGui.Enabled == false, "un intrus chez lui : cartes WANTED cachées sous le panneau")
won.Hit_Skip.Activated:Fire()
fine(0.3)
check(winGui.Enabled == false and wantedGui.Enabled == true, "toucher : fini, les cartes WANTED reviennent")
wanted(302, "Cy", false, false)
fine(3)
win(epic, 10)
win(common, 20, 999, "Zoe")
fine(0.3)
check(sameTwice(won, "VictimName", "BOB") and escape.Card.Visible == false, "deux vols de suite : le premier")
fine(2.7)
check(winGui.Enabled and sameTwice(won, "VictimName", "ZOE") and won.VictimPortrait.Visible, "puis le second")
fine(3)
check(winGui.Enabled == false and escape.Card.Visible == true and escape.Veil.Visible == true, "fini, carte remise")
offer("Closed_w", epic, 10, 49)
fine(1.4)
win(epic, 10)
fine(0.5)
check(winGui.Enabled and revengeGui.Enabled == false, "jamais les deux ensemble : YOU STOLE IT! passe devant")
fine(6)
check(winGui.Enabled == false and revengeGui.Enabled, "puis GET IT BACK revient")
panel.Hit_Close.Activated:Fire()
fine(0.5)

print("\n== La carte d'avant quand StealWin ne joue pas")
local function oldCard(label)
	fine(0.3)
	check(winGui.Parent == nil or winGui.Enabled == false, `{label} : pas de panneau`)
	check(escape.Enabled and escape.Card.Visible and escape.Banner.Title.Text == "Item secured!", `{label} : la carte d'avant`)
	fine(3)
end
NetServer.Server.ItemSecured:Fire(P1, epic.Id, 10, nil, nil, "Player")
oldCard("vol au bot")
P1:SetAttribute("TutorialStep", 3)
win(epic, 10)
oldCard("pendant le tuto")
P1:SetAttribute("TutorialStep", 0)
winGui:Destroy()
win(epic, 10)
oldCard("écran absent")
revengeGui:Destroy()
offer("Closed_w", epic, 10, 49)
fine(2)
check(state().Offers == 0 and not HudMask.IsActive(), "UI_Revenge absent : offre oubliée, rien de bloqué")
for _, line in LOG do
	if line.kind == "WARN" and (string.find(line.text, "TheftScreens", 1, true) or string.find(line.text, "PlayerView", 1, true)) then
		print("  ERREUR " .. line.text)
	end
end
check(not logHas("TheftScreens", "WARN") and not logHas("PlayerView", "WARN"), "aucune erreur")
summary()
