--!nocheck
---------------------------------------------------------------- banc l885 (L-885, écran des chances)
-- Variantes (run.sh) : on (ChanceDropScreen allumé, version grise du code), clement (allumé, écran de Clément sans RoundNote),
-- off (interrupteur du dépôt, coupé en PROD : comme avant).
-- Les attentes sont écrites sans les formules testées : arrondi vérifié sur des littéraux et sur la somme ENTIÈRE de la grille
-- 1e-10 (calculée ici sur les textes affichés), colis de la zone comptés dans Rarities.ZoneOdds (pas dans ChanceDetails).
local HUD = buildHud(PLAYER_GUI)
local V2 = buildRobuxShopV2(PLAYER_GUI)
V2.DisplayOrder = 30
P1:SetAttribute("Income", 100)
local ROBUX_SHOP = folder(CONTROLLERS, "RobuxShop")
moduleScript(ROBUX_SHOP, "TrainingTiers", "client/Controllers/RobuxShop/TrainingTiers.luau")
moduleScript(ROBUX_SHOP, "ChanceView", "client/Controllers/RobuxShop/ChanceView.luau")
moduleScript(CONTROLLERS:FindFirstChild("UI"), "PanelFocus", "client/Controllers/UI/PanelFocus.luau")
FAKE_ZONE = 0
moduleScript(CONTROLLERS, "ZoneGateController", "chancesvue/ZoneGateController")
v2El(V2, "BoostsSection.Grid.Template.Studs").ZIndex = 127
v2El(V2, "Crate.Title").ZIndex = 90

local CLEMENT = VARIANTE == "clement" or VARIANTE == "clementoff"
-- 18/12 (Cantin, Features.OddsViewFix allumé dans le dépôt) : offres de Luck sans lignes d'objet, caisse sans lignes de
-- rareté ; le reste du banc inchangé (banc oddsfix pour le détail).
local FIX = REPO_SWITCHES.OddsViewFix == "true"
local ON = VARIANTE == "on" or VARIANTE == "clement" or VARIANTE == "clementoff"
if CLEMENT then
	local template = v2El(V2, "BoostsSection.Grid.Template")
	local button = make("TextButton", { Name = "ChancesButton", Text = "", Visible = true }, template)
	make("TextLabel", { Name = "OddsLabel", Text = "SAMPLE" }, button)
	local crateButton = make("TextButton", { Name = "ChancesButton", Text = "", Visible = true }, v2El(V2, "Crate"))
	make("TextLabel", { Name = "OddsLabel", Text = "SAMPLE" }, crateButton)
	local screen = make("ScreenGui", { Name = "UI_ChanceDetails", Enabled = false, ResetOnSpawn = false, DisplayOrder = 5 })
	local root = make("Frame", { Name = "Root" }, screen)
	make("TextLabel", { Name = "Title", Text = "title" }, root)
	make("TextLabel", { Name = "Note", Text = "note" }, root)
	make("TextButton", { Name = "Close", Text = "X" }, root)
	local zoneBar = make("Frame", { Name = "ZoneBar" }, root)
	make("TextButton", { Name = "PrevButton", Text = "<" }, zoneBar)
	make("TextButton", { Name = "NextButton", Text = ">" }, zoneBar)
	make("TextLabel", { Name = "ZoneName", Text = "Z" }, zoneBar)
	local tabs = make("Frame", { Name = "BoxTabs" }, root)
	local tab = make("TextButton", { Name = "Template", Text = "", Visible = false, LayoutOrder = 0, Position = UDim2.fromScale(0, 0), Size = UDim2.fromScale(1, 0.2) }, tabs)
	make("TextLabel", { Name = "BoxName", Text = "box" }, tab)
	local body = make("ScrollingFrame", { Name = "Body" }, root)
	for _, pair in { { "Shelf", "BoxName" }, { "Rarities", "RarityName" }, { "Items", "ItemName" } } do
		local section = make("Frame", { Name = pair[1] }, body)
		local heading = make("TextLabel", { Name = "Heading", Text = "h" }, section)
		for _, titleName in { "NowTitle", "AfterTitle", "WhenActiveTitle" } do
			make("TextLabel", { Name = titleName, Text = "t", Visible = true }, heading)
		end
		-- 18/12 (OddsViewFix) : Position et Size comme tout GuiObject de Roblox (le faux n'en donne pas par défaut).
		local row = make("Frame", { Name = "Template", Visible = false, LayoutOrder = 1, Position = UDim2.fromScale(0, 0.1), Size = UDim2.fromScale(1, 0.1) }, section)
		make("TextLabel", { Name = pair[2], Text = "n" }, row)
		make("TextLabel", { Name = "Now", Text = "0" }, row)
		make("TextLabel", { Name = "After", Text = "0" }, row)
		make("TextLabel", { Name = "WhenActive", Text = "0" }, row)
	end
	screen.Parent = PLAYER_GUI
end

startClient()
local CD = sharedModule("ChanceDetails")
local Rarities = sharedModule("Config/Rarities")
local Zones = sharedModule("Config/Zones")
local ItemsCfg = sharedModule("Config/Items")
local InventoryState = sharedModule("InventoryState")

local function card(key)
	return v2Card(V2, key)
end
local function chancesButton(root)
	return root and root:FindFirstChild("ChancesButton", true)
end
local function view()
	return PLAYER_GUI:FindFirstChild("UI_ChanceDetails") or PLAYER_GUI:FindFirstChild("UI_ChanceDetailsFallback")
end
local function textIn(root, name)
	local label = root and root:FindFirstChild(name, true)
	if label and label.Text == "" then
		label = label:FindFirstChildWhichIsA("TextLabel", true) or label
	end
	return label and label.Text or "?"
end
local function rowsOf(prefix)
	local out = {}
	local v = view()
	for _, d in (v and v:GetDescendants() or {}) do
		if string.sub(d.Name, 1, #prefix) == prefix then
			out[string.sub(d.Name, #prefix + 1)] = d
		end
	end
	return out
end
local function count(map)
	local n = 0
	for _ in map do
		n += 1
	end
	return n
end
-- Un texte « 12.3456% » en entiers de 1e-10 point ; nil si ce n'est pas un pourcentage.
local function unitsOf(text)
	if text == "0%" then
		return 0
	end
	local whole, fraction = string.match(text, "^(%d+)%.(%d+)%%$")
	if whole == nil or #fraction > 10 then
		return nil
	end
	return tonumber(whole) * 10 ^ 10 + tonumber(fraction .. string.rep("0", 10 - #fraction))
end
local function openFor(key)
	if key == "Crate" then
		click(chancesButton(v2El(V2, "Crate")))
	else
		click(chancesButton(card(key)))
	end
	advance(0.2)
end
local function zoneOf()
	return string.match(textIn(view(), "ZoneName"), "^Zone (%d+)$")
end
local function itemOfZone(zone)
	local ids = {}
	for id, def in ItemsCfg.ById do
		if def.Zone == zone and InventoryState.IsSafeId(id) then
			table.insert(ids, id)
		end
	end
	table.sort(ids)
	return ids[1]
end
local function setInventory(zones)
	local items = {}
	for index, zone in zones do
		table.insert(items, { Uid = "u" .. index, ItemId = itemOfZone(zone), Income = 1 })
	end
	P1:SetAttribute(InventoryState.Attribute, InventoryState.Encode({ Items = items }))
end
-- Colis d'une zone d'après Rarities.ZoneOdds (la table de la Config, pas ChanceDetails).
local function boxesOfZone(zone)
	local out = {}
	for id, weight in Rarities.ZoneOdds[zone] do
		if weight > 0 then
			out[id] = true
		end
	end
	return out
end

---------------------------------------------------------------- A interrupteurs
section("A interrupteurs")
check(REPO_SWITCHES.ChanceDropScreen == "true" and REPO_SWITCHES.ChanceDropScreenDev == "true", `dépôt : ChanceDropScreen true en PROD et en DEV (T-819 passé) ({REPO_SWITCHES.ChanceDropScreen}, {REPO_SWITCHES.ChanceDropScreenDev})`)
check(Monetization.ChanceDrop == ON, `Monetization.ChanceDrop = {tostring(ON)}`)

---------------------------------------------------------------- B arrondi (ChanceDetails.Texts), littéraux
section("B ChanceDetails.Texts")
local function same(list, wanted)
	if #list ~= #wanted then
		return false
	end
	for index, text in wanted do
		if list[index] ~= text then
			return false
		end
	end
	return true
end
local t1 = CD.Texts({ 50, 30, 20 })
check(same(t1, { "50.00%", "30.00%", "20.00%" }), `50, 30, 20 : {table.concat(t1, " ")}`)
local t2 = CD.Texts({ 3.19123456, 96.80876544 })
check(same(t2, { "3.1912%", "96.8088%" }), `3,19123456 et 96,80876544 : 4 décimales, somme 100 ({table.concat(t2, " ")})`)
local t3 = CD.Texts({ 99.99999, 0.00001 })
check(same(t3, { "99.99999%", "0.00001%" }), `99,99999 et 0,00001 : la plus petite écrite, jamais « < » ({table.concat(t3, " ")})`)
local t4 = CD.Texts({ 0.0042, 0, 99.9958 })
check(same(t4, { "0.0042%", "0%", "99.9958%" }), `0 reste « 0% » ({table.concat(t4, " ")})`)
local t5 = CD.Texts({ 33.33333333, 33.33333333, 33.33333334 })
check(unitsOf(t5[1]) + unitsOf(t5[2]) + unitsOf(t5[3]) == 100 * 10 ^ 10, `trois tiers : somme exacte ({table.concat(t5, " ")})`)
local t6 = CD.Texts({ 40, 40 })
check(same(t6, { "40.00%", "40.00%" }), `colonne qui ne fait pas 100 : rien d'ajusté ({table.concat(t6, " ")})`)
check(CD.Text(0.0042) == "0.0042%" and CD.Text(3.19123456) == "3.19%", "ChanceDetails.Text (coupé, comme avant) inchangé")

---------------------------------------------------------------- C boutique et boutons Odds
section("C boutons Odds")
click(hudButton(HUD, "RobuxShopButton"))
advance(1.2)
check(V2.Enabled == true, "écran v2 ouvert")
local luckButton = chancesButton(card("ServerLuck2"))
check(luckButton ~= nil and luckButton.Visible ~= false, "ServerLuck2 : ChancesButton montré")
if not CLEMENT then
	local minSize = luckButton and luckButton:FindFirstChildWhichIsA("UISizeConstraint")
	check(minSize ~= nil and minSize.MinSize.Y >= 44, "bouton gris : au moins 44 px de haut")
	if ON then
		check(minSize ~= nil and minSize.MinSize.X >= 44, "interrupteur allumé : pastille, au moins 44 px de large aussi")
		local crateButton = chancesButton(v2El(V2, "Crate"))
		local crateMin = crateButton and crateButton:FindFirstChildWhichIsA("UISizeConstraint")
		check(crateMin ~= nil and crateMin.MinSize.X >= 44 and crateMin.MinSize.Y >= 44, "caisse : pastille de 44 px")
	else
		check(minSize ~= nil and minSize.MinSize.X == 0, "interrupteur coupé : le bouton gris comme avant (aucune largeur mini)")
	end
else
	check(luckButton ~= nil and luckButton:GetAttribute("CodeFallback") == nil and luckButton:FindFirstChildWhichIsA("UISizeConstraint") == nil, "bouton de Clément : aucune contrainte posée par le code")
end

---------------------------------------------------------------- D titre et mention
section("D titre, mention d'arrondi")
for _, key in { "ServerLuck2", "Luck3", "Crate" } do
	openFor(key)
	local v = view()
	check(v ~= nil and v.Enabled == true, `{key} : vue ouverte`)
	local title = textIn(v, "Title")
	local note = textIn(v, "Note")
	if ON then
		check(title == "DROP CHANCES (%)", `{key} : titre « DROP CHANCES (%) » ({title})`)
		local mention = "Probabilities are rounded"
		if CLEMENT then
			mention = "ounded to 5 digits" -- 24/12 (L-970) : la mention courte, la note tient sur deux lignes au téléphone
			check(string.find(note, mention, 1, true) ~= nil, `{key} : mention à la suite de Note (pas de RoundNote chez Clément)`)
		else
			local roundNote = v:FindFirstChild("RoundNote", true)
			check(roundNote ~= nil and roundNote.Visible == true and string.find(roundNote.Text, mention, 1, true) ~= nil, `{key} : mention dans RoundNote`)
			check(string.find(note, mention, 1, true) == nil, `{key} : Note garde sa ligne`)
		end
	else
		check(string.find(title, "Real chances (%) ·", 1, true) == 1, `{key} : titre d'avant ({title})`)
		check(string.find(note, "rounded", 1, true) == nil, `{key} : aucune mention d'arrondi`)
		local roundNote = v:FindFirstChild("RoundNote", true)
		check(roundNote == nil or roundNote.Visible == false, `{key} : RoundNote caché`)
	end
end

---------------------------------------------------------------- E zone d'ouverture
section("E zone d'ouverture")
FAKE_ZONE = 0
openFor("ServerLuck2")
check(zoneOf() == "1", `aucun objet, aucune zone connue : zone 1 ({zoneOf()})`)
setInventory({ 1, 4, 2 })
openFor("ServerLuck2")
check(zoneOf() == (if ON then "4" else "1"), `objets des zones 1, 4, 2 : {if ON then "meilleure zone 4" else "comme avant, zone 1"} ({zoneOf()})`)
FAKE_ZONE = 2
openFor("ServerLuck2")
check(zoneOf() == (if ON then "4" else "2"), `en zone 2, objets jusqu'à la 4 : {if ON then "4" else "2, comme avant"} ({zoneOf()})`)
setInventory({ 3 })
FAKE_ZONE = 5
openFor("ServerLuck2")
check(zoneOf() == "5", `en zone 5, objets de zone 3 : zone 5 ({zoneOf()})`)
if ON then
	click(view():FindFirstChild("PrevButton", true))
	advance(0.1)
	check(zoneOf() == "4", `PrevButton : les autres zones restent accessibles ({zoneOf()})`)
	click(view():FindFirstChild("NextButton", true))
	click(view():FindFirstChild("NextButton", true))
	advance(0.1)
	check(zoneOf() == "6", `NextButton : zone 6 ({zoneOf()})`)
end
P1:SetAttribute(InventoryState.Attribute, nil)

---------------------------------------------------------------- F colis de la zone, textes
section("F colis de chaque zone, textes")
FAKE_ZONE = 0
setInventory({})
openFor("ServerLuck2")
-- Le contrôleur garde la dernière zone connue (5) : on revient à la zone 1 par les flèches.
for _ = 1, #Zones do
	click(view():FindFirstChild("PrevButton", true))
end
advance(0.1)
local seen = 0
for zone = 1, #Zones do
	check(zoneOf() == tostring(zone), `zone {zone} affichée ({zoneOf()})`)
	local wanted = boxesOfZone(zone)
	local tabs = rowsOf("Box_")
	local shelf = rowsOf("Shelf_")
	local complete = count(tabs) == count(wanted) and count(shelf) == count(wanted)
	for id in wanted do
		complete = complete and tabs[id] ~= nil and shelf[id] ~= nil
	end
	check(complete, `zone {zone} : tous les colis de la zone en onglets et en rayons ({count(wanted)} dans Rarities.ZoneOdds ; {count(tabs)} onglets, {count(shelf)} rayons)`)
	-- Chaque colonne de chaque caisse choisie : somme ENTIÈRE 100 % (colonnes montrées), aucun « < », que des pourcentages.
	local ids = {}
	for id in tabs do
		table.insert(ids, id)
	end
	table.sort(ids)
	for _, boxId in ids do
		click(rowsOf("Box_")[boxId])
		advance(0.1)
		local v = view()
		local bad = 0
		for _, d in v:GetDescendants() do
			if d:IsA("TextLabel") and d.Parent and d.Parent.Name ~= "Template" and string.find(d.Text, "%%$") and d.Name ~= "Title" and d.Name ~= "Heading" and d.Name ~= "Note" and d.Name ~= "RoundNote" then
				if string.find(d.Text, "<", 1, true) or (ON and unitsOf(d.Text) == nil) then
					bad += 1
				end
			end
		end
		check(bad == 0, `zone {zone}, caisse {boxId} : aucun « < », que des pourcentages ({bad} texte(s) faux)`)
		if FIX then
			check(count(rowsOf("Item_")) == 0, `zone {zone}, {boxId} : OddsViewFix, aucune ligne d'objet sur une offre de Luck ({count(rowsOf("Item_"))})`)
		end
		if ON then
			local specs = { { "Shelf_", "Now" }, { "Shelf_", "After" }, { "Rarity_", "Now" }, { "Rarity_", "After" }, { "Item_", "Now" }, { "Item_", "After" } }
			if FIX then
				specs = { { "Shelf_", "Now" }, { "Shelf_", "After" }, { "Rarity_", "Now" }, { "Rarity_", "After" } }
			end
			for _, spec in specs do
				local sum, rows = 0, rowsOf(spec[1])
				local valid = count(rows) > 0
				for _, frame in rows do
					local label = frame:FindFirstChild(spec[2], true)
					local units = label and unitsOf(label.Text)
					if units == nil then
						valid = false
					else
						sum += units
					end
				end
				check(valid and sum == 100 * 10 ^ 10, `zone {zone}, {boxId}, {spec[1]}{spec[2]} : somme écrite = 100 % exactement ({sum / 10 ^ 10})`)
			end
		else
			local rows, matches = rowsOf("Rarity_"), true
			local expected = CD.ForOffer("ServerLuck2", CD.PartsOf(P1), zone)
			for _, entry in expected.Boxes do
				if entry.Box == boxId then
					for _, line in entry.Rarities do
						local frame = rows[line.Id]
						local label = frame and frame:FindFirstChild("Now", true)
						matches = matches and label ~= nil and label.Text == CD.Text(line.Now)
					end
				end
			end
			check(matches, `zone {zone}, {boxId} : textes de ChanceDetails.Text comme avant`)
		end
		seen += 1
	end
	if zone < #Zones then
		click(view():FindFirstChild("NextButton", true))
		advance(0.1)
	end
end
check(seen >= #Zones, `{seen} caisses parcourues`)

-- Zone 6 (Secret à 0,045 % des colis) : jamais « 0% » ni « < ».
if ON then
	local rows = rowsOf("Rarity_")
	for _, id in { "Secret", "Mythic" } do
		local frame = rows[id]
		local label = frame and frame:FindFirstChild("Now", true)
		check(label ~= nil and label.Text ~= "0%" and not string.find(label.Text, "<", 1, true), `zone 6 : {id} écrit en vrai pourcentage ({label and label.Text})`)
	end
end

---------------------------------------------------------------- G caisse exclusive (Now seulement, chances fixes)
section("G caisse exclusive")
openFor("Crate")
if FIX then
	check(count(rowsOf("Rarity_")) == 0 and count(rowsOf("Item_")) == 6, `caisse : OddsViewFix, 6 lignes d'objet et aucune de rareté ({count(rowsOf("Item_"))}, {count(rowsOf("Rarity_"))})`)
end
if ON then
	for _, prefix in (if FIX then { "Item_" } else { "Rarity_", "Item_" }) do
		local sum, rows = 0, rowsOf(prefix)
		local valid = count(rows) > 0
		for _, frame in rows do
			local units = unitsOf(frame:FindFirstChild("Now", true).Text)
			if units == nil then
				valid = false
			else
				sum += units
			end
		end
		check(valid and sum == 100 * 10 ^ 10, `caisse, {prefix}Now : somme écrite = 100 % exactement ({sum / 10 ^ 10})`)
	end
end

---------------------------------------------------------------- H titres de colonnes dans Heading (L-583, UI-025 v2)
if CLEMENT then
	section("H Heading fixes et NowTitle, AfterTitle, WhenActiveTitle")
	openFor("ServerLuck2")
	local v = view()
	local titled = VARIANTE == "clement"
	for _, name in { "Shelf", "Rarities", "Items" } do
		local heading = v:FindFirstChild(name, true):FindFirstChild("Heading")
		if titled then
			check(heading.Text == "h", `{name}.Heading non réécrit (« {heading.Text} »)`)
			check(heading.NowTitle.Text == (if WITHOUT_WITH then "WITHOUT" else "Now") and heading.NowTitle.Visible == true, `{name}.Heading.NowTitle = « {if WITHOUT_WITH then "WITHOUT" else "Now"} » (« {heading.NowTitle.Text} »)`)
			check(heading.AfterTitle.Visible == true and heading.AfterTitle.Text == (if WITHOUT_WITH then "WITH" else "After buying"), `{name}.Heading.AfterTitle = « {if WITHOUT_WITH then "WITH" else "After buying"} » (« {heading.AfterTitle.Text} »)`)
			check(heading.WhenActiveTitle.Visible == false and heading.WhenActiveTitle.Text == "t", `{name}.Heading.WhenActiveTitle caché (aucun Server Luck en cours : pas de colonne « quand actif »), non écrit`)
		else
			check(heading.Text ~= "h", `coupé : {name}.Heading réécrit comme avant (« {heading.Text} »)`)
			check(heading.NowTitle.Text == "t" and heading.AfterTitle.Text == "t", `coupé : {name} : NowTitle et AfterTitle non touchés`)
		end
	end
	openFor("Crate")
	local rarities = view():FindFirstChild("Rarities", true):FindFirstChild("Heading")
	if titled then
		check(rarities.Text == "h" and rarities.NowTitle.Text == "Chance", `caisse : Heading fixe, NowTitle = « Chance » (« {rarities.NowTitle.Text} »)`)
		check(rarities.AfterTitle.Visible == false and rarities.WhenActiveTitle.Visible == false, "caisse : After et WhenActive cachés (colonne absente)")
	end
end

click(view():FindFirstChild("Close", true))
check(view().Enabled == false, "Close ferme la vue")
check(not logHas("ERREUR"), "aucune erreur")
summary(`banc l885 {VARIANTE}`)
