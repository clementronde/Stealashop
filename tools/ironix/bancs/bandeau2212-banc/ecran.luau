---------------------------------------------------------------- bandeau2212 : UI_Escape à l'arrivée d'un objet (client)
-- MODE : « on » (bandeau), « off » (interrupteur coupé), « trace » (état de l'écran image par image, comparé à la base par
-- run.sh ; TRACE_FROM = 5e argument envoyé, nil sur la base). Attentes écrites à la main d'après la note de Clément.
local WHITE = Color3.new(1, 1, 1)
local STYLES = { "StyleCommon", "StyleUncommon", "StyleRare", "StyleEpic", "StyleLegendary", "StyleMythic", "StyleSecret" }
local function buildEscape(without)
	local gui = makeEscape()
	new("Frame", { Name = "Veil", Visible = true, BackgroundTransparency = 0.5, Size = UDim2.fromScale(1, 1) }, gui)
	local fx = new("Frame", { Name = "SecuredFx", Visible = false, Size = UDim2.fromScale(1, 1) }, gui)
	local rain = new("Frame", { Name = "Rain", Size = UDim2.fromScale(1, 1) }, fx)
	new("ImageLabel", { Name = "Template", Visible = false, Size = UDim2.fromScale(0.04, 0.04) }, rain)
	local card = new("Frame", { Name = "Card", Visible = true, Size = UDim2.fromScale(0.2, 0.3) }, gui)
	new("UIScale", { Name = "TierScale", Scale = 1 }, card)
	new("ImageLabel", { Name = "ItemIcon" }, card)
	new("ViewportFrame", { Name = "Preview", Size = UDim2.fromScale(0.78, 0.78) }, card)
	new("TextLabel", { Name = "Weight", Text = "85 KG" }, card)
	new("TextLabel", { Name = "RarityTag", Text = "MAQUETTE!", Visible = false }, card)
	if without ~= "bandeau" then
		local banner = new("Frame", { Name = "SecuredBanner", Visible = false, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.09), Size = UDim2.fromScale(0.5, 0.2) }, gui)
		for _, name in STYLES do
			new("ImageLabel", { Name = name, Visible = name == "StyleRare", Size = UDim2.fromScale(1, 1) }, banner)
		end
		if without ~= "enfants" then
			new("ImageLabel", { Name = "Glow", Visible = true, Rotation = 10, Size = UDim2.fromScale(0.3, 1) }, banner)
			new("ImageLabel", { Name = "ItemIcon", Image = "rbxassetid://exemple", Size = UDim2.fromScale(0.2, 0.8) }, banner)
			new("TextLabel", { Name = "Title", Text = "ITEM SECURED!" }, banner)
			new("TextLabel", { Name = "ItemName", Text = "Exemple", TextColor3 = WHITE }, banner)
			new("ImageLabel", { Name = "TagPlate" }, banner)
			new("TextLabel", { Name = "Rarity", Text = "RARE", TextColor3 = WHITE }, banner)
			new("ImageLabel", { Name = "GainIcon" }, banner)
			new("TextLabel", { Name = "Income", Text = "+$1/s" }, banner)
		end
	end
	return gui
end
local gui = buildEscape()
local flashColor = Color3.fromRGB(255, 220, 60)
gui.Flash.BackgroundColor3 = flashColor
local escapeFolder = folder(CONTROLLERS, "Escape")
moduleScript(escapeFolder, "SecuredCard", "client/Controllers/Escape/SecuredCard.luau")
if SOURCES["client/Controllers/Escape/SecuredBanner.luau"] then
	moduleScript(escapeFolder, "SecuredBanner", "client/Controllers/Escape/SecuredBanner.luau")
end
for _, name in { "RarityFx", "HudMask", "Appear" } do
	if UI_FOLDER:FindFirstChild(name) == nil then
		moduleScript(UI_FOLDER, name, `client/Controllers/UI/{name}.luau`)
	end
end
moduleScript(CONTROLLERS, "VfxController", "fake/VfxController.luau")
local NetServer = requireModule(ReplicatedStorage.Shared.Net.Net, "server")
local Items = requireModule(ReplicatedStorage.Shared.Config.Items, "client")
local Feel = requireModule(FEEL_MODULE, "client")
taskLib.spawn(Feel.Start)
fine(0.1)
local function itemOf(rarity)
	for _, item in Items.List do
		if item.Rarity == rarity and not item.TutorialOnly then
			return item
		end
	end
	return nil
end
for _, rarity in { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret" } do
	local item = itemOf(rarity)
	if item and ICONS_FOLDER:FindFirstChild("ICON_" .. item.Id) == nil then
		new("Decal", { Name = "ICON_" .. item.Id, Texture = "rbxassetid://ic-" .. item.Id }, ICONS_FOLDER)
	end
end
local function fire(item, income, from, weight)
	NetServer.Server.ItemSecured:Fire(P1, item.Id, income, weight, nil, from)
end

if MODE == "trace" then
	local function text(v)
		local kind = if type(v) == "table" and getmetatable(v) then getmetatable(v).__type else type(v)
		if kind == "Color3" then
			return string.format("%.4f,%.4f,%.4f", v.R, v.G, v.B)
		elseif kind == "UDim2" then
			return string.format("%.5f,%.2f,%.5f,%.2f", v.X.Scale, v.X.Offset, v.Y.Scale, v.Y.Offset)
		elseif kind == "number" then
			return string.format("%.5f", v)
		elseif kind == "string" or kind == "boolean" then
			return tostring(v)
		end
		return tostring(kind)
	end
	local function frame(label)
		local lines = {}
		local list = gui:GetDescendants()
		table.insert(list, 1, gui)
		for _, inst in list do
			local props = {}
			for k, v in rawget(inst, "_props") do
				table.insert(props, `{k}={text(v)}`)
			end
			table.sort(props)
			table.insert(lines, `{inst.ClassName}:{table.concat(props, ";")}`)
		end
		print(`TRACE {label} fov={string.format("%.3f", Workspace.CurrentCamera.FieldOfView)} sons={#SOUNDS_PLAYED} {table.concat(lines, "|")}`)
	end
	local function run(label, seconds)
		for i = 1, math.floor(seconds * 30 + 0.5) do
			step(1 / 30)
			frame(`{label}.{i}`)
		end
	end
	local function send(item, income, weight)
		if TRACE_FROM then
			NetServer.Server.ItemSecured:Fire(P1, item.Id, income, weight, nil, TRACE_FROM)
		else
			NetServer.Server.ItemSecured:Fire(P1, item.Id, income, weight)
		end
	end
	math.randomseed(7)
	send(itemOf("Legendary"), 1234, 12)
	run("legendaire", 3)
	send(itemOf("Common"), 5, 3)
	run("commun", 1)
	send(itemOf("Mythic"), nil, nil)
	run("second", 1)
	Feel.RevealFlash()
	run("revelation-pendant", 2)
	Feel.RevealFlash()
	run("revelation", 1)
	print("0 vérification(s), 0 échec(s)")
	return
end

local banner = gui.SecuredBanner
local rest = snapshot(gui)
local function y()
	return banner.Position.Y.Scale
end
local function scale(object)
	local found = object:FindFirstChildOfClass("UIScale")
	return if found then found.Scale else 1
end
local function shownStyles()
	local list = {}
	for _, name in STYLES do
		if banner[name].Visible then
			table.insert(list, name)
		end
	end
	return table.concat(list, "+")
end
local function restored()
	return sameAs(rest, gui)
end

if MODE == "off" then
	print("\n== Interrupteur coupé : la carte, même pour un objet de magasin")
	fire(itemOf("Mythic"), 1000, "Store")
	fine(0.3)
	check(banner.Visible == false and gui.Card.Visible == true and gui.Veil.Visible == true, "bandeau caché, Card et Veil montrés")
	check(gui.Banner.Title.Text == "Item secured!", "ancien Banner rempli")
	fine(2.1)
	check(gui.Enabled == true, "2,40 s : encore à l'écran (2,3 + 0,15)")
	fine(0.1)
	check(gui.Enabled == false, "2,50 s : éteint")
	check(restored())
	summary()
	return
end

print("\n== C. Chronologie du bandeau (note de Clément)")
local epic = itemOf("Epic")
local sounds0 = #SOUNDS_PLAYED
fire(epic, 1234, "Store")
check(gui.Enabled == true and gui.Flash.BackgroundTransparency < 0.1, "0 : flash à l'écran")
local epicColor = requireModule(ReplicatedStorage.Shared.Config.Rarities, "client").ById.Epic.Color
check(sameColor(gui.Flash.BackgroundColor3, epicColor), "0 : flash à la couleur de la rareté, comme avant")
check(gui.Card.Visible == false and gui.Banner.Visible == false and gui.Veil.Visible == false and gui.SecuredFx.Visible == false, "0 : Card, Banner, Veil et SecuredFx cachés")
fine(0.09)
check(banner.Visible == false, "0,09 : bandeau pas encore là")
fine(0.02)
check(banner.Visible == true and near(y(), 0.09 - 0.23, 0.05) and near(scale(banner), 0.8, 0.05), `0,11 : arrive de 0,23 au-dessus, échelle 0,8 ({y()} ; {scale(banner)})`)
fine(0.12)
check(y() > 0.09 and scale(banner) > 1, `0,23 : Back Out, dépasse son repos ({y()} ; {scale(banner)})`)
fine(0.06)
check(near(scale(banner.ItemIcon), 1, 0.02), "0,29 : icône encore à 1")
fine(0.07)
check(near(y(), 0.09, 1e-6) and scale(banner) == 1, `0,36 : posé à la position de Clément ({y()})`)
check(gui.Card.Visible == false, "0,36 : Card toujours cachée (après son ancien délai de 0,1 s)")
fine(0.05)
check(near(scale(banner.ItemIcon), 1.16, 0.01), `0,41 : icône à 1,16 ({scale(banner.ItemIcon)})`)
fine(0.13)
check(near(scale(banner.ItemIcon), 1, 1e-6), "0,54 : icône revenue à 1")
fine(1.24)
check(near(y(), 0.09, 1e-6) and banner.Visible, "1,78 : il est resté")
fine(0.12)
check(near(y(), 0.09 - 0.0575, 0.015), `1,90 : remonte en Quad In, un quart du chemin à mi-temps ({y()})`)
fine(0.09)
check(gui.Enabled == true and y() < -0.09, `1,99 : presque remonté, écran encore allumé ({y()})`)
fine(0.03)
check(gui.Enabled == false, "2,02 : écran éteint")
check(restored())
local names = {}
for i = sounds0 + 1, #SOUNDS_PLAYED do
	names[SOUNDS_PLAYED[i].name] = true
end
check(names.Heist_SafeFlash and names.Heist_Escape, "les deux sons d'arrivée joués")

print("\n== R. Textes, fond et Glow par rareté")
local EXPECT = { -- rareté = { style, texte, Glow, degrés en 1 s }
	Common = { "StyleCommon", "COMMON", false },
	Uncommon = { "StyleUncommon", "UNCOMMON", false },
	Rare = { "StyleRare", "RARE", false },
	Epic = { "StyleEpic", "EPIC", false },
	Legendary = { "StyleLegendary", "LEGENDARY", true, 22.5 },
	Mythic = { "StyleMythic", "MYTHIC", true, 30 },
	Secret = { "StyleSecret", "SECRET", true, 30 },
}
local Fx = requireModule(UI_FOLDER.RarityFx, "client")
local seen = 0
local function look(item, want)
	fire(item, 2500000, "Store")
	fine(0.5)
	check(shownStyles() == want[1], `{item.Rarity} : un seul fond, {want[1]} ({shownStyles()})`)
	check(banner.ItemName.Text == string.upper(item.DisplayName) and sameColor(banner.ItemName.TextColor3, WHITE) and Fx.GetKind(banner.ItemName) == nil, `{item.Rarity} : nom « {item.DisplayName} », blanc, sans RarityFx`)
	check(banner.Rarity.Text == want[2] and Fx.GetKind(banner.Rarity) ~= nil, `{item.Rarity} : « {want[2]} » avec RarityFx ({banner.Rarity.Text})`)
	check(banner.Income.Text == "+$2.5M/s", `{item.Rarity} : revenu du serveur ({banner.Income.Text})`)
	check(banner.ItemIcon.Image == ICONS_FOLDER["ICON_" .. item.Id].Texture, `{item.Rarity} : icône de l'objet`)
	check(banner.Glow.Visible == want[3], `{item.Rarity} : Glow {want[3]}`)
	local before = banner.Glow.Rotation
	fine(1)
	check(near(banner.Glow.Rotation - before, want[4] or 0, 0.2), `{item.Rarity} : Glow tourne de {want[4] or 0}° en 1 s ({banner.Glow.Rotation - before})`)
	fine(0.7)
	check(gui.Enabled == false, `{item.Rarity} : fini`)
	check(restored())
end
for rarity, want in EXPECT do
	local item = itemOf(rarity)
	if item then
		seen += 1
		look(item, want)
	end
end
check(seen >= 6, `au moins six raretés vues ({seen})`)
new("Decal", { Name = "ICON_Z1_Divin", Texture = "rbxassetid://divin" }, ICONS_FOLDER)
look(Items.ById.Z1_Divin, { "StyleSecret", "DIVINE", true, 30 }) -- aucun au catalogue : faux objet de pre.luau

print("\n== V. Objet volé à un joueur, ou origine absente : la carte d'avant")
for _, from in { "Player", "absent" } do
	fire(epic, 50, if from == "absent" then nil else from)
	fine(0.3)
	check(banner.Visible == false and gui.Card.Visible == true and gui.Veil.Visible == true and gui.Banner.Title.Text == "Item secured!", `{from} : Card, Veil et Banner, pas de bandeau`)
	fine(2.1)
	check(gui.Enabled == true, `{from} : 2,40 s, encore là (durées d'avant)`)
	fine(0.2)
	check(gui.Enabled == false, `{from} : éteint`)
	check(restored())
end

print("\n== S. Second vol pendant l'affichage")
fire(epic, 50, "Store")
fine(1)
local rare = itemOf("Rare")
fire(rare, 999, "Store")
fine(0.05)
check(banner.Visible == false and gui.Enabled == true, "le bandeau repart du début")
fine(0.45)
check(banner.ItemName.Text == string.upper(rare.DisplayName) and banner.Income.Text == "+$999/s" and shownStyles() == "StyleRare" and near(y(), 0.09, 1e-6), "le second objet, posé au même endroit")
fine(1.2)
check(gui.Enabled == true and near(y(), 0.09, 1e-6), "la fin du premier ne coupe pas le second")
fine(0.4)
check(gui.Enabled == false, "fini 2 s après le second")
check(restored())
fire(epic, 50, "Store")
fine(0.5)
fire(epic, 50, "Player")
fine(0.3)
check(banner.Visible == false and gui.Card.Visible == true, "magasin puis joueur : la carte remplace le bandeau")
fine(2.5)
check(restored())
fire(epic, 50, "Store")
fine(0.6)
Feel.RevealFlash()
fine(0.1)
check(banner.Visible == true and gui.Card.Visible == false, "révélation pendant le bandeau : il reste, la carte reste cachée")
fine(1.6)
check(gui.Enabled == false, "fini")
check(restored())

print("\n== N. Revenu absent, icône absente")
NetServer.Server.ItemSecured:Fire(P1, epic.Id, nil, nil, nil, "Store")
fine(0.5)
check(string.match(banner.Income.Text, "^%+%$[%d%.]+%a*/s$") ~= nil and banner.Income.Text ~= "+$1/s", `sans revenu : repli du catalogue ({banner.Income.Text})`)
fine(2)
ICONS_FOLDER["ICON_" .. epic.Id]:Destroy()
fire(epic, 50, "Store")
fine(0.5)
check(banner.ItemIcon.Visible == false, "sans icône : jamais l'image d'exemple")
fine(2)
check(restored())

print("\n== F. FLASHING LIGHTS sur OFF (attribut FlashFx, Config/Settings.Toggles)")
P1:SetAttribute("FlashFx", false)
for _, case in { { "arrivée", function() fire(epic, 50, "Store") end }, { "objet d'un joueur", function() fire(epic, 50, "Player") end }, { "révélation", function() Feel.RevealFlash() end } } do
	case[2]()
	local lit = gui.Flash.BackgroundTransparency
	for _ = 1, 20 do
		fine(0.03)
		if gui.Enabled then
			lit = math.min(lit, gui.Flash.BackgroundTransparency)
		end
	end
	check(lit == 1, `{case[1]} : aucun flash`, lit)
	fine(3)
	check(restored())
end
P1:SetAttribute("FlashFx", nil)
fire(epic, 50, "Store")
check(gui.Flash.BackgroundTransparency < 0.1, "réglage rendu : le flash revient")
fine(3)

print("\n== D. Réapparition : copie neuve de l'écran")
fire(epic, 50, "Store")
fine(0.5)
gui:Destroy()
gui = buildEscape()
banner = gui.SecuredBanner
rest = snapshot(gui)
fine(2)
check(restored())
check(gui.Enabled == false and Feel.GetEscapeState().Active == false, "la copie neuve n'est pas touchée")
fire(epic, 50, "Store")
fine(0.5)
check(banner.Visible == true and near(y(), 0.09, 1e-6), "vol suivant : le bandeau joue sur la copie neuve")
fine(2)
check(restored())

print("\n== A. Éléments absents de la place")
gui:Destroy()
gui = buildEscape("enfants")
fire(epic, 50, "Store")
fine(0.5)
check(gui.SecuredBanner.Visible == true and gui.Enabled == true, "bandeau sans enfants : joué sans erreur")
fine(2)
check(gui.Enabled == false and gui.SecuredBanner.Visible == false, "puis rendu")
gui:Destroy()
gui = buildEscape("bandeau")
fire(epic, 50, "Store")
fine(0.3)
check(gui.Enabled == true and gui.Card.Visible == true and gui.Banner.Title.Text == "Item secured!", "sans SecuredBanner : l'écran d'aujourd'hui")
fine(2.5)
check(gui.Enabled == false, "éteint")
gui:Destroy()
fire(epic, 50, "Store")
fine(0.5)
for _, line in LOG do
	if line.kind == "WARN" and string.find(line.text, "en erreur", 1, true) then
		print("  ERREUR " .. line.text)
	end
end
check(not logHas("en erreur", "WARN"), "sans UI_Escape : aucune erreur, ni avant")
summary()
