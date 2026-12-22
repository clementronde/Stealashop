--!nocheck
---------------------------------------------------------------- banc oddsfix (Cantin 18/12, vue des chances)
-- Variantes (run.sh) : on (OddsViewFix du dépôt, allumé), off (OddsViewFix et OddsViewFixDev coupés : comme avant).
-- Attentes en littéraux (objets et chances de la caisse, textes de démonstration de Clément) ; les chances par rareté des
-- offres de Luck sont recalculées à part par ChanceDetails.Box (pas par ForOffer ni par la vue).
local HUD = buildHud(PLAYER_GUI)
local V2 = buildRobuxShopV2(PLAYER_GUI)
V2.DisplayOrder = 30
P1:SetAttribute("Income", 100)
local ROBUX_SHOP = folder(CONTROLLERS, "RobuxShop")
moduleScript(ROBUX_SHOP, "TrainingTiers", "client/Controllers/RobuxShop/TrainingTiers.luau")
moduleScript(ROBUX_SHOP, "ChanceView", "client/Controllers/RobuxShop/ChanceView.luau")
moduleScript(CONTROLLERS:FindFirstChild("UI"), "PanelFocus", "client/Controllers/UI/PanelFocus.luau")
moduleScript(CONTROLLERS, "ZoneGateController", "oddsfix/ZoneGateController")
v2El(V2, "BoostsSection.Grid.Template.Studs").ZIndex = 127
v2El(V2, "Crate.Title").ZIndex = 90

local FIX = VARIANTE ~= "off"
local TINT = VARIANTE == "on" or VARIANTE == "avantp3"
-- LuckP3 (Cantin 18/12 soir, allumé partout) : le ×3 Luck est une dose à part (champ Dose, pas Personal) et toute Luck
-- monte les mutations d'effet et les poids.
local P3 = VARIANTE == "on" or VARIANTE == "notint"

-- ChancesButton de Clément (carte des boosts et caisse), comme dans UI_RobuxShop_v2 du DEV.
make("TextButton", { Name = "ChancesButton", Text = "", Visible = true }, v2El(V2, "BoostsSection.Grid.Template"))
make("TextButton", { Name = "ChancesButton", Text = "", Visible = true }, v2El(V2, "Crate"))

-- Copie de StarterGui.UI_ChanceDetails de la place DEV (relevé par MCP le 18/12) : positions, exemples Preview_*, aucun
-- UIListLayout, pas de Shelf, titres de colonnes ColNow / ColAfter frères de Heading.
local DEMO_ITEMS = { "Decorated Tree", "Golden Reindeer", "Crystal Snowflake", "Santa's Sleigh", "Snow Globe" }
local DEMO_RARITIES = { "RARE", "UNCOMMON", "COMMON" }
do
	local screen = make("ScreenGui", { Name = "UI_ChanceDetails", Enabled = false, ResetOnSpawn = false, DisplayOrder = 5 })
	local root = make("Frame", { Name = "Root" }, screen)
	make("Frame", { Name = "Body" }, root)
	local close = make("TextButton", { Name = "Close", Text = "" }, root)
	make("TextLabel", { Name = "XLabel", Text = "X" }, close)
	make("TextLabel", { Name = "Title", Text = "DROP CHANCES (%) · ×3 LUCK" }, root)
	make("TextLabel", { Name = "Note", Text = "The ×3 Luck boosts the boxes you open. " }, root)
	make("TextLabel", { Name = "Heading", Text = "BOX", Visible = false }, root)
	local tabs = make("Frame", { Name = "BoxTabs" }, root)
	local function tabLike(name, y, text, visible)
		local tab = make("TextButton", { Name = name, Text = "", Visible = visible, LayoutOrder = 0, Position = UDim2.new(0.0428569987, 0, y, -5), Size = UDim2.new(0.914286017, 0, 0.25, 10) }, tabs)
		make("Frame", { Name = "Relief" }, tab)
		make("Frame", { Name = "Pressed", Visible = false }, tab)
		make("TextLabel", { Name = "F2R_Shadow_BoxName", Text = text }, tab)
		make("TextLabel", { Name = "BoxName", Text = text }, tab)
	end
	tabLike("Template", 0.0340909995, "COMMON", false)
	tabLike("Preview_1", 0.0340909995, "COMMON", true)
	tabLike("Preview_2", 0.375, "UNCOMMON", true)
	tabLike("Preview_3", 0.715909004, "RARE", true)
	local zoneBar = make("Frame", { Name = "ZoneBar" }, root)
	make("TextButton", { Name = "PrevButton", Text = "" }, zoneBar)
	make("TextButton", { Name = "NextButton", Text = "" }, zoneBar)
	make("TextLabel", { Name = "ZoneName", Text = "ZONE 3" }, zoneBar)

	local rarities = make("Frame", { Name = "Rarities" }, root)
	make("TextLabel", { Name = "Heading", Text = "ITEM RARITY" }, rarities)
	make("TextLabel", { Name = "ColNow", Text = "NOW" }, rarities)
	make("TextLabel", { Name = "ColAfter", Text = "AFTER" }, rarities)
	local function rarityRow(name, y, rarity, now, after, visible)
		local row = make("Frame", { Name = name, Visible = visible, LayoutOrder = 0, Position = UDim2.new(0, 0, y, 0), Size = UDim2.new(1, 0, 0.253333002, 0) }, rarities)
		make("Frame", { Name = "Pill" }, row)
		make("TextLabel", { Name = "RarityName", Text = rarity }, row)
		make("TextLabel", { Name = "Now", Text = now }, row)
		make("TextLabel", { Name = "After", Text = after }, row)
	end
	rarityRow("Template", 0.146667004, "RARE", "0.94%", "3.19%", false)
	rarityRow("Preview_1", 0.146667004, "RARE", "0.94%", "3.19%", true)
	rarityRow("Preview_2", 0.426667005, "UNCOMMON", "72.96%", "71.30%", true)
	rarityRow("Preview_3", 0.706667006, "COMMON", "26.10%", "25.51%", true)

	local items = make("Frame", { Name = "Items" }, root)
	make("TextLabel", { Name = "Heading", Text = "ITEMS" }, items)
	make("TextLabel", { Name = "ColNow", Text = "NOW" }, items)
	make("TextLabel", { Name = "ColAfter", Text = "AFTER" }, items)
	local function itemRow(name, y, item, visible)
		local row = make("Frame", { Name = name, Visible = visible, LayoutOrder = 0, Position = UDim2.new(0, 0, y, 0), Size = UDim2.new(0.973684013, 0, 0.159574002, 0) }, items)
		make("TextLabel", { Name = "ItemName", Text = item }, row)
		make("TextLabel", { Name = "Now", Text = "0.27%" }, row)
		make("TextLabel", { Name = "After", Text = "0.91%" }, row)
	end
	itemRow("Template", 0.117021002, "Decorated Tree", false)
	for index, y in { 0.117021002, 0.297872007, 0.47872299, 0.659573972, 0.840426028 } do
		itemRow("Preview_" .. index, y, DEMO_ITEMS[index], true)
	end
	make("Frame", { Name = "ScrollTrack" }, items)
	make("Frame", { Name = "ScrollThumb" }, items)
	screen.Parent = PLAYER_GUI
end

startClient()
local CD = sharedModule("ChanceDetails")
local Rarities = sharedModule("Config/Rarities")
local ItemsCfg = sharedModule("Config/Items")

local function view()
	return PLAYER_GUI:FindFirstChild("UI_ChanceDetails")
end
local function el(path)
	local node = view()
	for part in string.gmatch(path, "[^%.]+") do
		node = node and node:FindFirstChild(part)
	end
	return node
end
-- Montré à l'écran : visible lui et chacun de ses parents jusqu'à l'écran.
local function shown(node)
	while node and not node:IsA("ScreenGui") do
		if node:IsA("GuiObject") and node.Visible == false then
			return false
		end
		node = node.Parent
	end
	return node ~= nil and node.Enabled == true
end
local FIXED = { Heading = true, ColNow = true, ColAfter = true, ColWhenActive = true, Template = true, ScrollTrack = true, ScrollThumb = true }
-- Lignes montrées d'une section (Rarities, Items, BoxTabs) : nom -> cadre.
local function shownRows(sectionName)
	local out, n = {}, 0
	local frame = el("Root." .. sectionName)
	for _, child in (frame and frame:GetChildren() or {}) do
		-- OddsConform (18/12) : les lignes de mutation (Mutation_<Id>) se comptent à part (mutationRows).
		if child:IsA("GuiObject") and not FIXED[child.Name] and shown(child) and string.sub(child.Name, 1, 9) ~= "Mutation_" then
			out[child.Name] = child
			n += 1
		end
	end
	return out, n
end
local function mutationRows()
	local n = 0
	local frame = el("Root.Rarities")
	for _, child in (frame and frame:GetChildren() or {}) do
		if child:IsA("GuiObject") and string.sub(child.Name, 1, 9) == "Mutation_" and shown(child) then
			n += 1
		end
	end
	return n
end
local function previewsLeft()
	local n = 0
	for _, d in view():GetDescendants() do
		if string.sub(d.Name, 1, 8) == "Preview_" then
			n += 1
		end
	end
	return n
end
local function visibleTexts()
	local out = {}
	for _, d in view():GetDescendants() do
		if (d:IsA("TextLabel") or d:IsA("TextButton")) and shown(d) then
			out[d.Text] = true
		end
	end
	return out
end
-- Lignes posées l'une sous l'autre (aucun chevauchement) et dans leur cadre (bas <= 1).
local function stacked(rows)
	local list = {}
	for _, frame in rows do
		table.insert(list, frame)
	end
	table.sort(list, function(a, b)
		return a.Position.Y.Scale < b.Position.Y.Scale
	end)
	for index, frame in list do
		local bottom = frame.Position.Y.Scale + frame.Size.Y.Scale
		if bottom > 1 + 1e-6 then
			return false, `{frame.Name} dépasse le cadre (bas {bottom})`
		end
		local nextFrame = list[index + 1]
		if nextFrame and nextFrame.Position.Y.Scale < bottom - 1e-6 then
			return false, `{frame.Name} et {nextFrame.Name} se chevauchent`
		end
	end
	return true, `{#list} ligne(s)`
end
local function openFor(key)
	if key == "Crate" then
		click(v2El(V2, "Crate"):FindFirstChild("ChancesButton"))
	else
		click(v2Card(V2, key):FindFirstChild("ChancesButton", true))
	end
	advance(0.2)
end
local function percentOf(text)
	return tonumber(string.match(text or "", "^([%d%.]+)%%$"))
end

---------------------------------------------------------------- A interrupteurs
section("A interrupteurs")
check(REPO_SWITCHES.OddsViewFix == "true" and REPO_SWITCHES.OddsViewFixDev == "true", `dépôt : OddsViewFix et OddsViewFixDev à true (plus de différence DEV / PROD) ({REPO_SWITCHES.OddsViewFix}, {REPO_SWITCHES.OddsViewFixDev})`)
check(REPO_SWITCHES.OddsRarityTint == "true" and REPO_SWITCHES.OddsRarityTintDev == "true", `dépôt : OddsRarityTint et OddsRarityTintDev à true ({REPO_SWITCHES.OddsRarityTint}, {REPO_SWITCHES.OddsRarityTintDev})`)

click(hudButton(HUD, "RobuxShopButton"))
advance(1.2)
check(V2.Enabled == true, "boutique ouverte")

---------------------------------------------------------------- B caisse exclusive
section("B caisse exclusive")
openFor("Crate")
check(view() ~= nil and view().Enabled == true, "caisse : vue des chances ouverte (écran de Clément)")
-- Monetization.Crate (validé par Cantin le 21/11), en littéraux : objet -> texte attendu (ChanceDropScreen allumé).
local CRATE = {
	Exclusive_DiscoBall = "30.00%",
	Exclusive_GoldenGramophone = "30.00%",
	Exclusive_GoldenRocket = "25.00%",
	Exclusive_CrystalSkull = "10.00%",
	Exclusive_NeonJukebox = "4.00%",
	Exclusive_GoldenPlanet = "1.00%",
}
local CELLS = 6
if sharedModule("Config/Features").ExclusiveCrateFive == true then -- L-985 (Cantin 22/12) : 5 objets, sans la fusée
	CELLS = 5
	CRATE = {
		Exclusive_DiscoBall = "60.00%",
		Exclusive_GoldenGramophone = "25.00%",
		Exclusive_CrystalSkull = "10.00%",
		Exclusive_NeonJukebox = "4.00%",
		Exclusive_GoldenPlanet = "1.00%",
	}
end
local itemRows, itemCount = shownRows("Items")
local rarityRows, rarityCount = shownRows("Rarities")
if FIX then
	check(itemCount == CELLS, `caisse : exactement {CELLS} lignes d'objet montrées ({itemCount})`)
	local good = 0
	for id, text in CRATE do
		local row = itemRows["Item_" .. id]
		local now = row and row:FindFirstChild("Now")
		local name = row and row:FindFirstChild("ItemName")
		local def = ItemsCfg.ById[id]
		if now and now.Text == text and name and def and name.Text == def.DisplayName then
			good += 1
		else
			check(false, `caisse : {id} = {text}, nom {def and def.DisplayName} (lu : {now and now.Text}, {name and name.Text})`)
		end
	end
	check(good == CELLS, `caisse : les {CELLS} objets de Monetization.Crate.Items aux chances attendues ({good}/{CELLS})`)
	check(rarityCount == 0 and el("Root.Rarities").Visible == false, `caisse : aucune ligne de rareté montrée ({rarityCount})`)
	check(previewsLeft() == 0, `caisse : aucune ligne d'exemple Preview_* restante ({previewsLeft()})`)
	local texts = visibleTexts()
	local demo = 0
	for _, name in DEMO_ITEMS do
		demo += if texts[name] then 1 else 0
	end
	check(demo == 0, `caisse : aucun objet de démonstration montré ({demo})`)
	local ok, why = stacked(itemRows)
	check(ok, `caisse : lignes l'une sous l'autre dans le cadre Items ({why})`)
	check(el("Root.Items.ColAfter").Visible == false and el("Root.Items.ColNow").Visible ~= false, "caisse : titre AFTER caché (une seule colonne), NOW gardé")
	check(shown(el("Root.BoxTabs")) == false and shown(el("Root.ZoneBar")) == false, "caisse : ni onglets de colis ni zones")
else
	check(previewsLeft() == 11, `coupé : les 11 lignes d'exemple de Clément restent ({previewsLeft()})`)
	check(itemRows.Preview_1 ~= nil and itemRows.Preview_1.ItemName.Text == "Decorated Tree", "coupé : l'exemple « Decorated Tree » reste montré, comme avant")
	check(rarityCount > 0, `coupé : section des raretés montrée, comme avant ({rarityCount})`)
end

---------------------------------------------------------------- C ×2 Server Luck et ×3 Luck
for _, spec in { { key = "ServerLuck2", field = "Server", factor = 2 }, if P3 then { key = "Luck3", field = "Dose", factor = 3 } else { key = "Luck3", field = "Personal" } } do
	section(`C {spec.key}`)
	openFor(spec.key)
	local tabs, tabCount = shownRows("BoxTabs")
	local zone = tonumber(string.match(el("Root.ZoneBar.ZoneName").Text, "(%d+)$"))
	local items, nItems = shownRows("Items")
	local rows, nRows = shownRows("Rarities")
	if FIX then
		check(nItems == 0 and el("Root.Items").Visible == false, `{spec.key} : aucune ligne d'objet montrée ({nItems})`)
		local itemClones = 0
		for _, d in view():GetDescendants() do
			itemClones += if string.sub(d.Name, 1, 5) == "Item_" then 1 else 0
		end
		check(itemClones == 0, `{spec.key} : aucune ligne d'objet clonée ({itemClones})`)
		check(previewsLeft() == 0, `{spec.key} : aucune ligne d'exemple ({previewsLeft()})`)
		local chosen
		for name, tab in tabs do
			if tab:GetAttribute("Selected") == true then
				chosen = string.match(name, "^Box_(.+)$")
			end
		end
		local wantedTabs = 0
		for _, weight in Rarities.ZoneOdds[zone] do
			wantedTabs += if weight > 0 then 1 else 0
		end
		check(tabCount == wantedTabs, `{spec.key} : un onglet par colis de la zone {zone} ({tabCount} / {wantedTabs} dans Rarities.ZoneOdds)`)
		local tabOk, tabWhy = stacked(tabs)
		check(tabOk, `{spec.key} : onglets l'un sous l'autre ({tabWhy})`)
		check(chosen ~= nil, `{spec.key} : un colis choisi ({chosen})`)
		-- Chances par rareté recalculées à part : ChanceDetails.Box sans puis avec le facteur acheté.
		local parts = CD.PartsOf(P1)
		local boosted = table.clone(parts)
		boosted[spec.field] = spec.factor or sharedModule("Config/ShelfOpen").LuckV2.PersonalFactor
		local before = CD.Box(zone, chosen, parts)
		local after = CD.Box(zone, chosen, boosted)
		local function textsFor(lines)
			local values, byId = {}, {}
			for index, line in lines do
				values[index] = line.Percent
			end
			for index, text in CD.Texts(values) do
				byId[lines[index].Id] = text
			end
			return byId
		end
		local nowTexts, afterTexts = textsFor(before.Rarities), textsFor(after.Rarities)
		local ids = {}
		for id in nowTexts do
			ids[id] = true
		end
		for id in afterTexts do
			ids[id] = true
		end
		local wanted, matched = 0, 0
		for id in ids do
			wanted += 1
			local row = rows["Rarity_" .. id]
			local now, afterLabel = row and row:FindFirstChild("Now"), row and row:FindFirstChild("After")
			local nameLabel = row and row:FindFirstChild("RarityName")
			local nowWanted, afterWanted = nowTexts[id] or "0%", afterTexts[id] or "0%"
			if now and afterLabel and now.Text == nowWanted and afterLabel.Text == afterWanted and afterLabel.Visible ~= false and nameLabel and nameLabel.Text == Rarities.ById[id].DisplayName then
				matched += 1
			else
				check(false, `{spec.key}, {chosen}, {id} : Now {nowWanted} → After {afterWanted} (lu : {now and now.Text} → {afterLabel and afterLabel.Text})`)
			end
		end
		check(nRows == wanted and matched == wanted and wanted > 0, `{spec.key}, zone {zone}, colis {chosen} : {wanted} lignes de rareté, Now et After = ChanceDetails.Box ({matched}/{nRows})`)
		-- OddsConform : la Server Luck montre aussi ses 8 lignes de mutation d'effet (7 effets et « No mutation ») ; ×3 Luck aucune.
		-- LuckP3 : les deux offres montrent ces 8 lignes et les 5 classes de poids (Normal, Huge, Colossal, Titan, Cosmic) : 13.
		local wantMutations = if P3 then 13 elseif spec.field == "Server" and CD.ConformOn() then 8 else 0
		check(mutationRows() == wantMutations, `{spec.key} : {wantMutations} ligne(s) de mutation ({mutationRows()})`)
		local changed = false
		for id in ids do
			changed = changed or (nowTexts[id] or "0%") ~= (afterTexts[id] or "0%")
		end
		check(changed, `{spec.key} : la luck change au moins une rareté (Now ≠ After)`)
		local rarest, rarestOrder = nil, -1
		for id in ids do
			if Rarities.ById[id].Order > rarestOrder then
				rarest, rarestOrder = id, Rarities.ById[id].Order
			end
		end
		local rr = rows["Rarity_" .. rarest]
		check(rr and (percentOf(rr.After.Text) or 0) > (percentOf(rr.Now.Text) or 0), `{spec.key} : la rareté la plus haute ({rarest}) monte avec le boost ({rr and rr.Now.Text} → {rr and rr.After.Text})`)
		local rowOk, rowWhy = stacked(rows)
		check(rowOk, `{spec.key} : lignes de rareté l'une sous l'autre dans leur cadre ({rowWhy})`)
		check(el("Root.Rarities.ColAfter").Visible ~= false, `{spec.key} : titre AFTER montré`)
		local texts = visibleTexts()
		local demo = 0
		for _, name in DEMO_ITEMS do
			demo += if texts[name] then 1 else 0
		end
		check(demo == 0, `{spec.key} : aucun objet de démonstration montré ({demo})`)
		-- Autre colis : mêmes règles.
		for name, tab in tabs do
			local other = string.match(name, "^Box_(.+)$")
			if other ~= chosen then
				click(tab)
				advance(0.1)
				local _, n2 = shownRows("Items")
				local r2, m2 = shownRows("Rarities")
				local expected = CD.Box(zone, other, parts)
				check(n2 == 0 and m2 == #expected.Rarities and m2 > 0, `{spec.key}, colis {other} : {#expected.Rarities} lignes de rareté, aucune d'objet ({m2}, {n2})`)
				break
			end
		end
	else
		check(nItems > 0, `coupé : {spec.key} montre des objets, comme avant ({nItems})`)
		check(previewsLeft() == 11, `coupé : exemples de Clément restés ({previewsLeft()})`)
	end
end

---------------------------------------------------------------- C2 pastilles de rareté (L-967)
if FIX then
	section("C2 pastilles de rareté")
	openFor("ServerLuck2")
	local rows, n = shownRows("Rarities")
	-- Couleurs en littéraux (planche de Clément, Config/Rarities) pour les deux raretés les plus fréquentes.
	local LITERAL = { Common = Color3.fromHex("#B0B7C3"), Uncommon = Color3.fromHex("#2FE08F") }
	local neutral = el("Root.Rarities.Template.Pill").BackgroundColor3
	local tinted, plain, literal = 0, 0, 0
	for name, row in rows do
		local id = string.match(name, "^Rarity_(.+)$")
		local pill = row:FindFirstChild("Pill")
		if pill and pill.BackgroundColor3 == Rarities.ById[id].Color then
			tinted += 1
		end
		if pill and pill.BackgroundColor3 == neutral then
			plain += 1
		end
		if LITERAL[id] and pill and pill.BackgroundColor3 == LITERAL[id] then
			literal += 1
		end
	end
	if TINT then
		check(n > 1 and tinted == n, `pastilles : chaque ligne de rareté prend la couleur de sa rareté ({tinted}/{n})`)
		check(literal >= 1, `pastilles : couleur littérale de Common / Uncommon ({literal})`)
		check(el("Root.Rarities.Template.Pill").BackgroundColor3 == neutral, "pastilles : le gabarit de Clément reste intact")
	else
		check(plain == n and n > 1, `pastilles coupées : fond neutre de Clément gardé ({plain}/{n})`)
	end
	-- Caisse : lignes d'objet sans pastille, rien ne casse.
	openFor("Crate")
	local _, nItems = shownRows("Items")
	check(nItems == CELLS, `pastilles : la caisse montre toujours ses {CELLS} objets, sans pastille ({nItems})`)
end

---------------------------------------------------------------- D zone 6 (le plus de colis et de raretés)
if FIX then
	section("D ServerLuck2, zone 6")
	openFor("ServerLuck2")
	for _ = 1, 5 do
		click(el("Root.ZoneBar.NextButton"))
		advance(0.1)
	end
	check(el("Root.ZoneBar.ZoneName").Text == "Zone 6", `zone 6 affichée ({el("Root.ZoneBar.ZoneName").Text})`)
	local tabs, tabCount = shownRows("BoxTabs")
	local wantedTabs = 0
	for _, weight in Rarities.ZoneOdds[6] do
		wantedTabs += if weight > 0 then 1 else 0
	end
	local tabOk, tabWhy = stacked(tabs)
	check(tabCount == wantedTabs and tabOk, `zone 6 : {wantedTabs} onglets l'un sous l'autre dans BoxTabs ({tabCount} ; {tabWhy})`)
	for name, tab in tabs do
		click(tab)
		advance(0.1)
		local rows, nRows = shownRows("Rarities")
		local _, nItems = shownRows("Items")
		local ok, why = stacked(rows)
		local box = string.match(name, "^Box_(.+)$")
		local expected = CD.Box(6, box, CD.PartsOf(P1))
		check(ok and nItems == 0 and nRows == #expected.Rarities, `zone 6, colis {box} : {#expected.Rarities} raretés l'une sous l'autre, aucun objet ({nRows} ; {why})`)
	end
end

click(el("Root.Close"))
check(view().Enabled == false, "Close ferme la vue")
check(not logHas("ERREUR"), "aucune erreur")
summary(`banc oddsfix {VARIANTE}`)
