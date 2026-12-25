---------------------------------------------------------------- revengeliste2512 : jusqu'à trois voleurs dans UI_Revenge
-- MODE : liste, coupe, sans. Écran refait d'après la place DEV et la note du 25/12. P1 = Alice (101), la victime.
SOURCES["stub/TheftAlertController"] = [==[
local A = { shown = false }
function A.IsShown() return A.shown end
return A
]==]
-- Produits « créés » et vente prête dans la copie ; MONEY_OPEN ferme ou ouvre les achats comme PurchasesBlocked.
MONEY_OPEN = true
for _, change in {
	{ "Config/Monetization", "\nlocal REVENGE_READY = %a+", "\nlocal REVENGE_READY = true" },
	{ "Config/Monetization", "(function Monetization%.RevengeOfferFor[^\n]*)", "%1\n\tif MONEY_OPEN ~= true then return nil end" },
	{ "Config/ProductIds", "\n\tRevenge1 = %d+,", "\n\tRevenge1 = 8819," },
	{ "Config/ProductIds", "\n\tRevenge2 = %d+,", "\n\tRevenge2 = 8849," },
	{ "Config/ProductIds", "\n\tRevenge3 = %d+,", "\n\tRevenge3 = 8899," },
} do
	local key, n = `shared/{change[1]}.luau`, 0
	SOURCES[key], n = string.gsub(SOURCES[key], change[2], change[3])
	assert(n == 1, `réglage du banc : {change[2]} ({n})`)
end
PROPS.TextButton.GuiState = "Enum.GuiState.Idle"
moduleScript(CONTROLLERS, "TheftAlertController", "stub/TheftAlertController")
for _, name in { "RarityFx", "HudMask", "Appear", "OfferGate", "TopSlot", "PlayerView" } do
	if UI_FOLDER:FindFirstChild(name) == nil then
		moduleScript(UI_FOLDER, name, `client/Controllers/UI/{name}.luau`)
	end
end
moduleScript(folder(CONTROLLERS, "Escape"), "SecuredBanner", "client/Controllers/Escape/SecuredBanner.luau")
moduleScript(CONTROLLERS, "VfxController", "fake/VfxController.luau")
moduleScript(CONTROLLERS, "WantedController", "client/Controllers/WantedController.luau")
local SCREENS = moduleScript(CONTROLLERS, "TheftScreensController", "client/Controllers/TheftScreensController.luau")

local NetServer = requireModule(ReplicatedStorage.Shared.Net.Net, "server")
local Items = requireModule(ReplicatedStorage.Shared.Config.Items, "client")
local HudMask = requireModule(UI_FOLDER.HudMask, "client")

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

local function text(parent, name, value)
	new("TextLabel", { Name = "F2R_Shadow_" .. name, Text = value }, parent)
	return new("TextLabel", { Name = name, Text = value, TextColor3 = Color3.new(1, 1, 1) }, parent)
end
-- La bande, sous le panneau : deux lignes d'une moitié. `without` : un élément laissé de côté dans Row_3.
local function band(panel, without)
	local others = new("Frame", { Name = "Others", Visible = false, Position = UDim2.new(0, 0, 1, 6), Size = UDim2.new(1, 0, 0, 90) }, panel)
	for index = 2, 3 do
		local row = new("Frame", { Name = "Row_" .. index, Position = UDim2.fromScale(if index == 2 then 0 else 0.51, 0), Size = UDim2.fromScale(0.49, 1) }, others)
		text(row, "ThiefName", "THIEF " .. index)
		text(row, "ItemName", "ITEM " .. index)
		text(row, "ItemRate", "+$0/s")
		new("ImageLabel", { Name = "ItemIcon", Image = "" }, row)
		text(new("Frame", { Name = "GetBackButton" }, row), "PriceText", "0")
		if not (without and index == 3) then
			new("TextButton", { Name = "Hit_GetBack", Size = UDim2.fromOffset(74, 46) }, row)
		end
	end
	return others
end
local function revengeScreen(kind)
	local gui = new("ScreenGui", { Name = "UI_Revenge", Enabled = false, ResetOnSpawn = false })
	gui:SetAttribute("SideGap", 12)
	gui:SetAttribute("SmallScreenTop", 60)
	local panel = new("Frame", { Name = "Panel", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.038), Size = UDim2.fromOffset(576, 227) }, gui)
	if kind ~= "absente" then
		band(panel, kind == "incomplete")
	end
	-- Tout le reste après la bande, dans un cadre pour quelques-uns : le piège des mêmes noms.
	new("ViewportFrame", { Name = "ThiefView" }, panel)
	new("ImageLabel", { Name = "ThiefPortrait", Visible = false }, panel)
	text(panel, "ThiefName", "PLAYER")
	new("ImageLabel", { Name = "ItemIcon", Image = "" }, panel)
	text(panel, "ItemName", "ITEM NAME")
	text(panel, "ItemRarity", "RARITY")
	text(panel, "ItemRate", "+$0/s")
	text(panel, "CopyLabel", "YOU GET A COPY")
	text(panel, "ActionLabel", "GET IT BACK")
	text(new("Frame", { Name = "GetBackButton" }, panel), "PriceText", "0")
	new("TextButton", { Name = "Hit_GetBack" }, panel)
	new("TextButton", { Name = "Hit_Close" }, panel)
	gui.Parent = PLAYER_GUI
	return gui, panel
end

local screenKind = if MODE == "sans" then "absente" else "bande"
local gui, panel = revengeScreen(screenKind)
new("Frame", { Name = "TopLeftRow", Visible = true }, makeHud())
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
local Screens = requireModule(SCREENS, "client")
taskLib.spawn(requireModule(NOTIFY_MODULE, "client").Start)
taskLib.spawn(Screens.Start)
fine(0.1)

local CALLS = {}
ReplicatedStorage.Remotes.RevengeBuy.OnServerEvent:Connect(function(_, ...)
	table.insert(CALLS, table.concat({ ... }, "|"))
end)
local function asked(expected) -- les demandes parties depuis le dernier contrôle, dans l'ordre
	local got = table.concat(CALLS, " ")
	table.clear(CALLS)
	return got == expected, got
end
local function offer(id, thief, name, item, income, price)
	NetServer.Server.RevengeOffer:Fire(P1, id, thief, name, item.Id, income, price, nil, nil)
end
local function answer(id, value)
	NetServer.Server.RevengeState:Fire(P1, id, value)
end
local function root(place)
	return if place == 1 then panel else panel.Others["Row_" .. place]
end
local function own(place, name) -- enfant direct du panneau ou de la ligne (PriceText : dans son bouton), et son ombre
	local parent = if name == "PriceText" then root(place).GetBackButton else root(place)
	for _, child in parent:GetChildren() do
		if child.Name == name then
			local shadow = parent:FindFirstChild("F2R_Shadow_" .. name)
			return if shadow == nil or shadow.Text == child.Text then child.Text else `{child.Text} (ombre {shadow.Text})`
		end
	end
	return nil
end
local function line(place) -- « nom|prix » d'une place, ou « - » cachée
	if place > 1 and (panel.Others.Visible == false or root(place).Visible == false) then
		return "-"
	end
	return `{own(place, "ThiefName")}|{own(place, "PriceText")}`
end
local function lines()
	return if gui.Enabled then `{line(1)} {line(2)} {line(3)}` else "éteint"
end
local function click(place)
	local button = root(place).Hit_GetBack
	button.InputBegan:Fire({ UserInputType = "Enum.UserInputType.Touch" })
	button.Activated:Fire()
end
local function close()
	panel.Hit_Close.Activated:Fire()
	fine(0.5)
end
local function is(expected, label)
	local got = lines()
	check(got == expected, `{label} ({got})`)
end
local function buys(expected, label)
	fine(0.05)
	local ok, got = asked(expected)
	check(ok, `{label} (demandé : {got})`)
end
-- Bob (301) Épique 1 000 $/s à 49, Cy (302) Mythique 90 000 à 99, Dan (303) Commun 5 à 19.
local function three(suffix)
	offer("bob" .. suffix, 301, "Bob", epic, 1000, 49)
	offer("cy" .. suffix, 302, "Cy", mythic, 90000, 99)
	offer("dan" .. suffix, 303, "Dan", common, 5, 19)
end

if MODE ~= "liste" then
	local function oneByOne(label)
		three(label)
		fine(1.3)
		check(gui.Enabled and own(1, "ThiefName") == "CY" and own(1, "PriceText") == "99" and Screens.GetState().Offers == 2, `{label} : le plus fort seul, à 99`)
		check(own(1, "ItemRate") == "+$90K/s" and panel.ItemIcon.Image == "rbxassetid://ic-" .. mythic.Id, `{label} : son revenu et son icône dans le grand panneau`)
		if panel:FindFirstChild("Others") then
			check(panel.Others.Visible == false and own(2, "ThiefName") == "THIEF 2" and own(2, "PriceText") == "0" and own(3, "PriceText") == "0", `{label} : la bande reste éteinte, jamais écrite`)
			root(2).Hit_GetBack.Activated:Fire()
		end
		panel.Hit_GetBack.Activated:Fire()
		buys("cy" .. label, `{label} : un seul vol demandé, le sien`)
		answer("cy" .. label, "Cancelled")
		fine(11.6)
		check(gui.Enabled == true, `{label} : encore là avant 12 s`)
		fine(0.6)
		check(gui.Enabled == false, `{label} : 12 s, parti`)
		fine(1.3)
		check(gui.Enabled and own(1, "ThiefName") == "BOB" and own(1, "PriceText") == "49", `{label} : puis Bob, 49`)
		answer("bob" .. label, "Limit")
		fine(1.6)
		check(gui.Enabled and own(1, "ThiefName") == "DAN" and own(1, "PriceText") == "19", `{label} : puis Dan, 19`)
		-- Même voleur : chacun son tour, comme avant.
		offer("dan2" .. label, 303, "Dan", epic, 10, 49)
		answer("dan" .. label, "Display")
		fine(1.6)
		check(gui.Enabled and own(1, "PriceText") == "49" and Screens.GetState().Offers == 0, `{label} : l'autre vol de Dan est encore proposé, comme avant`)
		close()
		check(gui.Enabled == false and not HudMask.IsActive(), `{label} : fermé, HUD rendu`)
	end
	oneByOne(if MODE == "coupe" then "coupé" else "sans bande")
	if MODE == "sans" then
		gui:Destroy()
		gui, panel = revengeScreen("incomplete")
		oneByOne("bande incomplète")
	end
	check(not logHas("TheftScreens", "WARN"), "aucune erreur")
	summary()
	return
end

print("\n== Trois vols de suite : trois lignes, chacune son objet et son prix")
three("1")
for _ = 1, 120 do
	advance(1 / 60)
	if gui.Enabled then
		break
	end
end
check(gui.Enabled and panel.AbsolutePosition.Y + 227 + 6 + 90 <= 0, `au départ, la bande aussi est au-dessus de l'écran ({panel.AbsolutePosition.Y})`)
fine(0.5)
is("CY|99 BOB|49 DAN|19", "le plus fort en grand, puis Bob et Dan")
check(sameUDim2(panel.Position, UDim2.fromScale(0.5, 0.038)), "panneau à la place de Clément")
check(own(1, "ItemRate") == "+$90K/s" and own(2, "ItemRate") == "+$1K/s" and own(3, "ItemRate") == "+$5/s", `chacun son revenu ({own(1, "ItemRate")}, {own(2, "ItemRate")}, {own(3, "ItemRate")})`)
check(panel.ItemIcon.Image == "rbxassetid://ic-" .. mythic.Id and root(2).ItemIcon.Image == "rbxassetid://ic-" .. epic.Id and root(3).ItemIcon.Image == "rbxassetid://ic-" .. common.Id, "chacun son icône")
check(sameUDim2(root(2).Size, UDim2.fromScale(0.49, 1)) and sameUDim2(root(3).Size, UDim2.fromScale(0.49, 1)), "la moitié chacune")
check(root(2).ItemName.Visible == false and root(2):FindFirstChild("F2R_Shadow_ItemName").Visible == false and root(3).ItemName.Visible == false and panel.ItemName.Visible, "sans le nom de l'objet dans les lignes")
check(#CALLS == 0, "rien demandé sans toucher")

print("\n== Un achat à la fois, celui de la ligne touchée")
click(2)
click(3)
click(1)
click(2)
buys("bob1", "Row_2 demande le vol de Bob, une seule fois, et lui seul")
check(own(2, "ThiefName") == "ONE MOMENT..." and own(2, "PriceText") == "49" and own(1, "ActionLabel") == "GET IT BACK" and own(3, "ThiefName") == "DAN", "« ONE MOMENT... » sur la ligne touchée seulement")
answer("bob1", "Opened")
offer("eve1", 304, "Eve", mythic, 500000, 99)
fine(20)
is("CY|99 ONE MOMENT...|49 DAN|19", "fenêtre d'achat ouverte 20 s : rien ne part, rien ne change de place")
click(1)
click(3)
buys("", "fenêtre ouverte : les autres boutons ne demandent rien")
answer("bob1", "Cancelled")
fine(0.2)
is("CY|99 BOB|49 DAN|19", "annulé : la ligne reste, la quatrième attend toujours")
fine(1.1)
click(3)
buys("dan1", "Row_3 demande le vol de Dan")
answer("dan1", "Retry")
fine(0.2)
is("CY|99 BOB|49 DAN|19", "à refaire : la ligne reste")
click(3)
buys("dan1", "Dan se redemande")
answer("dan1", "Busy")
fine(1.1)
click(1)
buys("cy1", "le panneau demande le vol de Cy")

print("\n== Acheté : la ligne part, la quatrième entre, la plus forte passe en grand")
answer("cy1", "Opened")
fine(3)
answer("cy1", "Display")
fine(0.05)
is("EVE|99 BOB|49 DAN|19", "Eve, 500 000 $/s, prend la grande place")
check(own(1, "ItemRate") == "+$500K/s", "avec son revenu")
click(1)
buys("", "0,05 s après le changement : ce doigt visait l'offre d'avant")
fine(0.6)
click(1)
buys("eve1", "0,65 s : Eve se demande")
answer("eve1", "Inventory")
fine(0.3)
is("EVE|99 BOB|49 DAN|19", "livrée 0,05 s après le toucher : rien ne bouge sous le doigt")
check(own(1, "ActionLabel") == "ONE MOMENT...", "son bouton ne propose plus rien")
click(1)
buys("", "une offre finie ne se redemande pas")
fine(1.2)
is("BOB|49 DAN|19 -", "1 s sans toucher : Bob passe en grand, Dan seul dans la bande")
check(own(1, "ActionLabel") == "GET IT BACK", "le bouton de Bob est prêt")
check(sameUDim2(root(2).Size, UDim2.fromScale(1, 1)) and root(2).ItemName.Visible and root(2):FindFirstChild("F2R_Shadow_ItemName").Visible and own(2, "ItemName") == string.upper(common.DisplayName), "deux voleurs : Row_2 sur toute la largeur, avec le nom de l'objet et son ombre")
answer("dan1", "Expired")
fine(0.2)
is("BOB|49 - -", "Dan expiré : bande éteinte")
fine(0.3)
click(1)
buys("bob1", "Bob, toujours le bon vol")
answer("bob1", "Limit")
fine(0.4)
check(gui.Enabled == false and Screens.GetState().Offers == 0 and not HudMask.IsActive(), "limite du jour, plus personne : écran rangé, HUD rendu")

print("\n== La croix ferme les trois")
three("2")
fine(1.4)
close()
check(gui.Enabled == false and Screens.GetState().Offers == 0, "fermé, rien en attente")
fine(3)
check(gui.Enabled == false and #CALLS == 0, "rien ne revient")
three("3")
offer("eve3", 304, "Eve", common, 1, 19)
fine(1.4)
close()
fine(1.4)
is("EVE|19 - -", "la quatrième, jamais montrée, vient après la croix")
close()

print("\n== Durées : 18 s à deux ou trois, 12 s seul")
three("4")
fine(1.1)
fine(17.5)
check(gui.Enabled == true, "trois : encore là à 17,5 s")
fine(1)
check(gui.Enabled == false and Screens.GetState().Offers == 0, "18 s : les trois partent")
offer("bob5", 301, "Bob", epic, 1000, 49)
offer("dan5", 303, "Dan", common, 5, 19)
fine(1.1)
is("BOB|49 DAN|19 -", "deux")
fine(17.5)
check(gui.Enabled == true, "deux : encore là à 17,5 s")
fine(1)
check(gui.Enabled == false, "18 s")
offer("bob6", 301, "Bob", epic, 1000, 49)
fine(1.1)
is("BOB|49 - -", "un seul : bande éteinte")
fine(11.4)
check(gui.Enabled == true, "un : encore là à 11,4 s")
fine(1)
check(gui.Enabled == false, "12 s")

print("\n== Le même voleur, deux vols")
local function bobTwice(suffix)
	offer("bobA" .. suffix, 301, "Bob", epic, 1000, 49)
	offer("bobB" .. suffix, 301, "Bob", mythic, 2000, 99)
	offer("cy" .. suffix, 302, "Cy", common, 5, 19)
	offer("bobC" .. suffix, 301, "Bob", common, 1, 19) -- la quatrième, en attente
	fine(1.4)
end
bobTwice("7")
is("BOB|99 BOB|49 CY|19", "ses deux vols se proposent")
click(2)
buys("bobA7", "chaque ligne garde son vol, même voleur ou pas")
answer("bobA7", "Opened")
fine(2)
answer("bobA7", "Display")
fine(0.2)
is("CY|19 - -", "copie livrée : ses autres vols partent, celui qui attendait compris")
check(Screens.GetState().Offers == 0, "plus rien de Bob en attente")
close()
bobTwice("8")
click(1)
buys("bobB8", "le plus fort")
answer("bobB8", "Limit")
fine(0.2)
click(2)
buys("", "refusé pour la journée : son autre ligne ne demande plus rien, tout de suite")
fine(1.3)
is("CY|19 - -", "puis elle part")
close()
bobTwice("9")
answer("bobB9", "Expired")
fine(0.2)
is("BOB|49 CY|19 BOB|19", "une offre expirée ne retire que la sienne")
close()

print("\n== Un nouveau vol pendant l'affichage")
offer("bobX", 301, "Bob", epic, 1000, 49)
fine(4)
click(1)
buys("bobX", "Bob seul se demande")
offer("cyX", 302, "Cy", mythic, 90000, 99)
fine(2)
is("BOB|49 - -", "demande en cours : Cy attend")
answer("bobX", "Cancelled")
fine(0.3)
is("CY|99 BOB|49 -", "annulé : Cy entre, le plus fort en grand")
click(1)
click(2)
buys("", "places qui viennent de changer : ces deux doigts n'achètent rien")
fine(1.2)
click(2)
buys("bobX", "puis Row_2 demande bien Bob")
answer("bobX", "Cancelled")
fine(0.1)
offer("danX", 303, "Dan", epic, 5000, 49)
fine(0.6)
is("CY|99 BOB|49 -", "touché il y a moins d'une seconde : rien ne change de place")
fine(0.5)
is("CY|99 DAN|49 BOB|49", "1 s sans toucher : Dan entre à sa place")
fine(17.3)
check(gui.Enabled == true, "18 s de nouveau après l'arrivée de Dan")
fine(1)
check(gui.Enabled == false, "puis tout part")
offer("bobY", 301, "Bob", epic, 1000, 49)
fine(2)
panel.Hit_GetBack.GuiState = "Enum.GuiState.Press"
offer("cyY", 302, "Cy", mythic, 90000, 99)
fine(3)
is("BOB|49 - -", "doigt posé sur le bouton : rien ne change dessous")
panel.Hit_GetBack.GuiState = "Enum.GuiState.Idle"
fine(0.2)
is("CY|99 BOB|49 -", "doigt levé : Cy entre")
close()

print("\n== Dérangé, puis de retour")
three("Z")
fine(1.1)
fine(6)
P1:SetAttribute("Carrying", "Epic")
fine(0.5)
check(gui.Enabled == false and Screens.GetState().Offers == 3, "objet porté : les trois se rangent")
P1:SetAttribute("Carrying", nil)
fine(1.4)
is("CY|99 BOB|49 DAN|19", "les trois reviennent")
fine(10)
check(gui.Enabled == true, "pour le temps qui leur restait (12 s sur 18)")
fine(2)
check(gui.Enabled == false and Screens.GetState().Offers == 0, "pas plus")

print("\n== Serveur muet, achats fermés")
three("M")
fine(1.4)
click(3)
fine(21)
is("CY|99 BOB|49 DAN|19", "muet 20 s : la ligne se rend")
check(asked("danM"), "une seule demande pendant ce temps")
click(2)
buys("bobM", "et une autre ligne peut se demander")
answer("bobM", "Cancelled")
MONEY_OPEN = false
fine(0.2)
click(2)
buys("", "achats fermés : rien ne part")
check(toasts("isn't open yet") == 1 and own(1, "ActionLabel") == "COMING SOON", "un message, et le grand bouton le dit")
close()
check(not logHas("TheftScreens", "WARN") and not logHas("PlayerView", "WARN"), "aucune erreur")
summary()
