--!nocheck
---------------------------------------------------------------- banc oddsfix (Cantin 18/12, vue des chances)
-- Variantes (run.sh) : on (OddsViewFix du dépôt, allumé), off (OddsViewFix et OddsViewFixDev coupés : comme avant).
-- Attentes en littéraux (objets et chances de la caisse, textes de démonstration de Clément) ; les chances par rareté des
-- offres de Luck sont recalculées à part par ChanceDetails.Box (pas par ForOffer ni par la vue).
-- l970 et l970liste (L-970) : le même écran avec Root.PickTabs et Root.Mutations de Clément ; section E pour « on » aussi.
local HUD = buildHud(PLAYER_GUI)
local V2 = buildRobuxShopV2(PLAYER_GUI)
V2.DisplayOrder = 30
P1:SetAttribute("Income", 100)
local ROBUX_SHOP = folder(CONTROLLERS, "RobuxShop")
moduleScript(ROBUX_SHOP, "TrainingTiers", "client/Controllers/RobuxShop/TrainingTiers.luau")
moduleScript(ROBUX_SHOP, "ChanceView", "client/Controllers/RobuxShop/ChanceView.luau")
moduleScript(CONTROLLERS:FindFirstChild("UI"), "PanelFocus", "client/Controllers/UI/PanelFocus.luau")
if CONTROLLERS:FindFirstChild("UI"):FindFirstChild("PressedState") == nil then
	moduleScript(CONTROLLERS:FindFirstChild("UI"), "PressedState", "client/Controllers/UI/PressedState.luau")
end
moduleScript(CONTROLLERS, "ZoneGateController", "oddsfix/ZoneGateController")
v2El(V2, "BoostsSection.Grid.Template.Studs").ZIndex = 127
v2El(V2, "Crate.Title").ZIndex = 90

local FIX = VARIANTE ~= "off"
local L970 = VARIANTE == "l970" or VARIANTE == "l970liste"
local TINT = VARIANTE == "on" or VARIANTE == "avantp3" or L970
-- LuckP3 (Cantin 18/12 soir, allumé partout) : le ×3 Luck est une dose à part (champ Dose, pas Personal) et toute Luck
-- monte les mutations d'effet et les poids.
local P3 = VARIANTE == "on" or VARIANTE == "notint" or L970

-- ChancesButton de Clément (carte des boosts et caisse), comme dans UI_RobuxShop_v2 du DEV.
make("TextButton", { Name = "ChancesButton", Text = "", Visible = true }, v2El(V2, "BoostsSection.Grid.Template"))
make("TextButton", { Name = "ChancesButton", Text = "", Visible = true }, v2El(V2, "Crate"))

-- Copie de StarterGui.UI_ChanceDetails de la place DEV (relevé par MCP le 18/12) : positions, exemples Preview_*, aucun
-- UIListLayout, pas de Shelf, titres de colonnes ColNow / ColAfter frères de Heading.
local DEMO_ITEMS = { "Decorated Tree", "Golden Reindeer", "Crystal Snowflake", "Santa's Sleigh", "Snow Globe" }
local DEMO_RARITIES = { "RARE", "UNCOMMON", "COMMON" }
-- parts (L-970) : nil = l'écran d'aujourd'hui ; "l970" = PickTabs et Mutations sans mise en page (exemples Preview_*, comme
-- Rarities) ; "l970liste" = les deux dans un cadre Choices à UIListLayout (comme BoxTabs du DEV) ; "incomplet" = PickTabs
-- sans Template et Mutations.Template sans Now.
local function buildClementScreen(parts)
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
		make("TextLabel", { Name = "F2R_Shadow_BoxName", Text = text, Position = UDim2.fromScale(0.0508, 0.3136) }, tab)
		make("TextLabel", { Name = "BoxName", Text = text, Position = UDim2.fromScale(0.028, 0.175) }, tab)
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
	make("TextLabel", { Name = "ColWhenActive", Text = "WHEN ACTIVE", Visible = false }, rarities) -- dans la place depuis (relevé du 24/12)
	local function rarityRow(name, y, rarity, now, after, visible)
		local row = make("Frame", { Name = name, Visible = visible, LayoutOrder = 0, Position = UDim2.new(0, 0, y, 0), Size = UDim2.new(1, 0, 0.253333002, 0) }, rarities)
		make("Frame", { Name = "Pill" }, row)
		make("TextLabel", { Name = "RarityName", Text = rarity }, row)
		make("TextLabel", { Name = "Now", Text = now }, row)
		make("TextLabel", { Name = "After", Text = after }, row)
		make("TextLabel", { Name = "WhenActive", Text = "", Visible = false }, row)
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
	if parts ~= nil then
		local list = parts == "l970liste"
		local function holderOf(section)
			if not list then
				return section
			end
			local choices = make("ScrollingFrame", { Name = "Choices" }, section)
			make("UIListLayout", { Name = "UIListLayout" }, choices)
			return choices
		end
		local pickTabs = make("Frame", { Name = "PickTabs" }, root)
		local pickHolder = holderOf(pickTabs)
		local function pickTab(name, x, text, visible)
			local tab = make("TextButton", { Name = name, Text = "", Visible = visible, LayoutOrder = 0, Position = UDim2.new(x, 0, 0, 0), Size = UDim2.new(0.18, 0, 1, 0) }, pickHolder)
			make("Frame", { Name = "Relief" }, tab)
			make("Frame", { Name = "Pressed", Visible = false }, tab)
			make("TextLabel", { Name = "BoxName", Text = text, Position = UDim2.fromScale(0.028, 0.175) }, tab)
		end
		if parts ~= "incomplet" then
			pickTab("Template", 0.01, "LOCKPICK 0/4", false)
		end
		pickTab("Preview_1", 0.01, "LOCKPICK 0/4", true)
		pickTab("Preview_2", 0.21, "LOCKPICK 1/4", true)
		local mutations = make("Frame", { Name = "Mutations" }, root)
		make("TextLabel", { Name = "Heading", Text = "MUTATIONS" }, mutations)
		make("TextLabel", { Name = "ColNow", Text = "NOW" }, mutations)
		make("TextLabel", { Name = "ColAfter", Text = "AFTER" }, mutations)
		make("TextLabel", { Name = "ColWhenActive", Text = "WHEN ACTIVE" }, mutations)
		local mutationHolder = holderOf(mutations)
		local function mutationRow(name, y, visible)
			local row = make("Frame", { Name = name, Visible = visible, LayoutOrder = 0, Position = UDim2.new(0, 0, y, 0), Size = UDim2.new(1, 0, 0.08, 0) }, mutationHolder)
			make("Frame", { Name = "Pill" }, row)
			make("TextLabel", { Name = "RarityName", Text = "SHINY" }, row)
			if parts ~= "incomplet" then
				make("TextLabel", { Name = "Now", Text = "1.11%" }, row)
			end
			make("TextLabel", { Name = "After", Text = "2.22%" }, row)
			make("TextLabel", { Name = "WhenActive", Text = "3.33%" }, row)
		end
		mutationRow("Template", 0.1, false)
		mutationRow("Preview_1", 0.1, true)
		mutationRow("Preview_2", 0.19, true)
	end
	screen.Parent = PLAYER_GUI
	return screen
end
buildClementScreen(if L970 then VARIANTE else nil)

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
	local frame = el(if L970 then "Root.Mutations" else "Root.Rarities")
	for _, child in (frame and frame:GetDescendants() or {}) do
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

---------------------------------------------------------------- F titres de colonnes (24/12) : ColNow, ColAfter, ColWhenActive
if FIX then
	section("F titres de colonnes")
	local live = sharedModule("LiveFeatures")
	local baseOn, cut = live.On, {}
	live.On = function(name)
		return cut[name] ~= true and baseOn(name)
	end
	local function titles(sectionName)
		local frame = "Root." .. sectionName
		local third = el(frame .. ".ColWhenActive")
		return `{el(frame .. ".ColNow").Text}|{el(frame .. ".ColAfter").Text}|{third.Text}|{if shown(third) then "montré" else "caché"}`
	end
	local SECTIONS = if L970 then { "Rarities", "Mutations" } else { "Rarities" }
	local function expect(label, wanted)
		for _, name in SECTIONS do
			check(titles(name) == wanted, `{label}, {name} : {wanted} (lu : {titles(name)})`)
		end
	end
	for _, key in { "ServerLuck2", "Luck3" } do
		openFor(key)
		expect(key, "WITHOUT|WITH|WHEN ACTIVE|caché")
	end
	-- Interrupteurs coupés en route : les textes de Clément reviennent, puis les titres justes au rallumage.
	cut.ChanceHeadingTitles = true
	openFor("ServerLuck2")
	expect("ChanceHeadingTitles coupé", "NOW|AFTER|WHEN ACTIVE|caché")
	cut.ChanceHeadingTitles = nil
	openFor("ServerLuck2")
	expect("rallumé", "WITHOUT|WITH|WHEN ACTIVE|caché")
	cut.OddsWithoutWith = true
	openFor("ServerLuck2")
	expect("OddsWithoutWith coupé", "NOW|AFTER|WHEN ACTIVE|caché")
	-- Une ×4 Server Luck part pendant que la vue de la ×2 est ouverte (sa carte quitte la boutique) : troisième colonne.
	local chanceView = requireModule(ROBUX_SHOP:FindFirstChild("ChanceView"), "client")
	Workspace:SetAttribute("ServerLuck", 4)
	chanceView.Refresh()
	expect("OddsWithoutWith coupé, ×2 en attente", "NOW|AFTER|WHEN ACTIVE|montré") -- 24/12 (L-970) : avant, « When your ×2 is active »
	cut.OddsWithoutWith = nil
	chanceView.Refresh()
	expect("rallumé, ×4 en cours", "WITHOUT|WITH|WHEN ACTIVE|caché")
	Workspace:SetAttribute("ServerLuck", nil)
	advance(1.2)
	openFor("Crate")
	check(el("Root.Items.ColNow").Text == "NOW", `caisse : le titre de Clément reste ({el("Root.Items.ColNow").Text})`)
	-- Un Heading qui porte ses titres (L-583) les garde : ColNow et ColAfter rendus.
	local heading = el("Root.Rarities.Heading")
	local own = { make("TextLabel", { Name = "NowTitle", Text = "t" }, heading), make("TextLabel", { Name = "AfterTitle", Text = "t" }, heading) }
	openFor("ServerLuck2")
	check(own[1].Text == "WITHOUT" and own[2].Text == "WITH" and titles("Rarities") == "NOW|AFTER|WHEN ACTIVE|caché", `Heading.NowTitle et AfterTitle posés : écrits là, ColNow et ColAfter rendus ({own[1].Text}, {own[2].Text} ; {titles("Rarities")})`)
	-- WhenActiveTitle posé aussi : le code y écrit « WHEN ACTIVE » (24/12, L-970), jamais une phrase plus longue que sa colonne.
	local third = make("TextLabel", { Name = "WhenActiveTitle", Text = "t" }, heading)
	cut.OddsWithoutWith = true
	Workspace:SetAttribute("ServerLuck", 4)
	chanceView.Refresh()
	check(third.Text == "WHEN ACTIVE" and shown(third), `Heading.WhenActiveTitle, ×2 en attente : « {third.Text} »`)
	Workspace:SetAttribute("ServerLuck", nil)
	cut.OddsWithoutWith = nil
	third:Destroy()
	advance(1.2)
	own[1]:Destroy()
	own[2]:Destroy()
	live.On = baseOn
end

---------------------------------------------------------------- G note du bas : deux lignes au plus (24/12, L-970)
-- Au téléphone la note fait 192 × 25 px : deux lignes de 36 caractères au plus pour une offre du joueur ou la caisse. Elle garde ce qui
-- fait les vraies chances : la somme des ×N sans et avec l'offre, sa durée, le crochetage, l'arrondi.
section("G note")
for key, wanted in {
	Luck3 = (if VARIANTE ~= "avantp3" then "Your Luck adds up: ×1 → ×3, 30 min" else "Only you · 30 min") .. "\nNo lockpick · rounded to 5 digits",
	Crate = "Chance of each item in one crate\nRounded to 5 digits",
} do
	openFor(key)
	local note = el("Root.Note").Text
	check(note == wanted, `{key} : note « {string.gsub(note, "\n", " / ")} »`)
	local lines = string.split(note, "\n")
	local longest = 0
	for _, line in lines do
		longest = math.max(longest, utf8.len(line))
	end
	check(#lines <= 2 and longest <= 36, `{key} : {#lines} ligne(s), {longest} caractères au plus`)
end

---------------------------------------------------------------- E crochetage et mutations : à leur place (L-970)
if VARIANTE == "on" or L970 then
	section("E crochetage et mutations (L-970)")
	local PICK_TEXTS = { "Lockpick 0/4", "Lockpick 1/4", "Lockpick 2/4", "Lockpick 3/4", "Lockpick 4/4" }
	-- Mutations d'effet dans l'ordre de Config/Mutations, « No mutation », puis les 5 classes de poids : 13 lignes.
	local MUTATION_TEXTS = {
		"Mutation: Shiny", "No mutation", "Weight: under 250 kg", "Weight: Huge (250 kg+)", "Weight: Colossal (2.5 t+)",
		"Weight: Titan (50 t+)", "Weight: Cosmic (100 t+)",
	}
	-- Clones `prefix` d'une section, dans l'ordre d'affichage (LayoutOrder).
	local function clonesIn(sectionName, prefix)
		local out = {}
		local frame = el("Root." .. sectionName)
		for _, child in (frame and frame:GetDescendants() or {}) do
			if child:IsA("GuiObject") and string.sub(child.Name, 1, #prefix) == prefix then
				table.insert(out, child)
			end
		end
		table.sort(out, function(a, b)
			return a.LayoutOrder < b.LayoutOrder
		end)
		return out
	end
	-- Toutes les chances montrées : « Rarity_Common.Now » -> texte, plus la note ; quelle que soit la section.
	local function snapshot()
		local out = { Note = el("Root.Note").Text }
		for _, d in view():GetDescendants() do
			if (string.sub(d.Name, 1, 7) == "Rarity_" or string.sub(d.Name, 1, 9) == "Mutation_") and shown(d) then
				for _, column in { "RarityName", "Now", "After" } do
					local cell = d:FindFirstChild(column)
					out[`{d.Name}.{column}`] = if cell and shown(cell) then cell.Text else "absent"
				end
			end
		end
		return out
	end
	local function sameAs(a, b)
		local n = 0
		for key, text in a do
			n += 1
			if b[key] ~= text then
				return false, `{key} : {text} / {b[key]}`
			end
		end
		for key in b do
			if a[key] == nil then
				return false, `{key} en trop`
			end
		end
		return true, `{n} textes`
	end
	local function pickTabNamed(count)
		return clonesIn(if L970 then "PickTabs" else "BoxTabs", "Pick_" .. count)[1]
	end

	-- Sans la compétence : aucun onglet de crochetage, rangée cachée.
	openFor("ServerLuck2")
	check(#clonesIn("BoxTabs", "Pick_") == 0 and #clonesIn("PickTabs", "Pick_") == 0, "sans la compétence : aucun onglet Lockpick")
	check(not L970 or shown(el("Root.PickTabs")) == false, "sans la compétence : la rangée PickTabs est cachée, ses exemples avec")
	local noSkill = el("Root.Note").Text
	check(noSkill == "Luck adds up: ×1 → ×2, starts right away\nNo lockpick · rounded to 5 digits", `sans la compétence : la note le dit (« {string.gsub(noSkill, "\n", " / ")} »)`)

	local tree = sharedModule("Config/SkillTree")
	P1:SetAttribute(tree.AttributePrefix .. "BoxLuck", 1)
	local HOME, OTHER = "BoxTabs", "PickTabs"
	local MUT_HOME, MUT_OTHER = "Rarities", "Mutations"
	if L970 then
		HOME, OTHER, MUT_HOME, MUT_OTHER = OTHER, HOME, MUT_OTHER, MUT_HOME
	end
	local withParts = {}
	for _, key in { "ServerLuck2", "Luck3" } do
		openFor(key)
		local tabs = clonesIn(HOME, "Pick_")
		local texts = {}
		for index, tab in tabs do
			texts[index] = tab.BoxName.Text
		end
		check(table.concat(texts, "|") == table.concat(PICK_TEXTS, "|"), `{key} : 5 onglets Lockpick 0/4 à 4/4, dans l'ordre, dans {HOME} ({table.concat(texts, "|")})`)
		check(#clonesIn(OTHER, "Pick_") == 0, `{key} : aucun onglet Lockpick dans {OTHER}`)
		local visible = 0
		for _, tab in tabs do
			visible += if shown(tab) then 1 else 0
		end
		check(visible == 5, `{key} : les 5 onglets se voient ({visible})`)
		check(previewsLeft() == 0, `{key} : aucun exemple Preview_* ({previewsLeft()})`)
		local rows = clonesIn(MUT_HOME, "Mutation_")
		check(#rows == 13 and #clonesIn(MUT_OTHER, "Mutation_") == 0, `{key} : 13 lignes de mutation et de poids dans {MUT_HOME}, aucune dans {MUT_OTHER} ({#rows}, {#clonesIn(MUT_OTHER, "Mutation_")})`)
		local names = {}
		for index, row in rows do
			names[index] = row.RarityName.Text
		end
		local got = table.concat({ names[1], names[8], names[9], names[10], names[11], names[12], names[13] }, "|")
		check(got == table.concat(MUTATION_TEXTS, "|"), `{key} : mutations, « No mutation », puis poids, dans l'ordre ({got})`)
		for count = 0, 4 do
			click(pickTabNamed(count))
			advance(0.1)
			local selected, pressed = {}, {}
			for _, tab in clonesIn(HOME, "Pick_") do
				if tab:GetAttribute("Selected") == true then
					table.insert(selected, tab.BoxName.Text)
				end
				if tab.Pressed.Visible and not tab.Relief.Visible then
					table.insert(pressed, tab.BoxName.Text)
				end
			end
			check(table.concat(selected, ",") == PICK_TEXTS[count + 1] and table.concat(pressed, ",") == PICK_TEXTS[count + 1], `{key}, clic {PICK_TEXTS[count + 1]} : lui seul choisi et enfoncé ({table.concat(selected, ",")} ; {table.concat(pressed, ",")})`)
			withParts[key .. count] = snapshot()
		end
		check(el("Root.Note").Text:find("\nLockpick 4/4 · rounded to 5 digits", 1, true) ~= nil, `{key} : la note dit le résultat choisi`)
	end
	-- Littéraux de l'étude Luck P3 (28,4 % d'objets mutés sous ×2 Server à 4/4, 42,6 % sous ×3 Luck à 4/4) : le reste sans
	-- mutation. À 0,001 point près : la plus grande ligne porte l'arrondi des autres (colonne à 100 % juste, L-885).
	for name, percent in { ServerLuck24 = 71.6, Luck34 = 57.4 } do
		local text = withParts[name]["Mutation_None.After"]
		check(math.abs((percentOf(text) or 0) - percent) < 0.001, `{name} (4/4) : No mutation {percent} % ({text})`)
	end
	check(not sameAs(withParts.Luck30, withParts.Luck34), "×3 Luck : 0/4 et 4/4 ne montrent pas les mêmes chances")

	if VARIANTE == "l970" then
		-- Sans mise en page : les onglets côte à côte au pas de ses exemples (0,20), les lignes l'une sous l'autre, resserrées.
		openFor("ServerLuck2")
		local good = 0
		for index, tab in clonesIn("PickTabs", "Pick_") do
			local x = ({ 0.01, 0.21, 0.41, 0.61, 0.81 })[index]
			if math.abs(tab.Position.X.Scale - x) < 1e-6 and tab.Position.Y.Scale == 0 and math.abs(tab.Size.X.Scale - 0.18) < 1e-6 and tab.Size.Y.Scale == 1 then
				good += 1
			end
		end
		check(good == 5, `PickTabs : 5 onglets côte à côte, à leur taille ({good}/5)`)
		local rows = clonesIn("Mutations", "Mutation_")
		local ok, why = stacked(rows)
		check(ok and math.abs(rows[1].Position.Y.Scale - 0.1) < 1e-6, `Mutations : 13 lignes l'une sous l'autre dans leur cadre ({why})`)
	elseif VARIANTE == "l970liste" then
		-- Sa mise en page place les clones : le code ne touche ni Position ni Size.
		local moved = 0
		for _, tab in clonesIn("PickTabs", "Pick_") do
			moved += if tab.Position.X.Scale == 0.01 and tab.Size.X.Scale == 0.18 and tab.Parent.Name == "Choices" then 0 else 1
		end
		for _, row in clonesIn("Mutations", "Mutation_") do
			moved += if row.Position.Y.Scale == 0.1 and row.Size.Y.Scale == 0.08 and row.Parent.Name == "Choices" then 0 else 1
		end
		check(moved == 0, `UIListLayout : aucun clone déplacé par le code ({moved})`)
	end
	if L970 then
		-- Rarities retrouve sa place : ses lignes seules, au pas et à la hauteur de ses exemples (0,28 et 0,2533).
		openFor("ServerLuck2")
		local rarityRows = clonesIn("Rarities", "Rarity_")
		check(math.abs(rarityRows[1].Position.Y.Scale - 0.146667004) < 1e-6 and (#rarityRows > 3 or math.abs(rarityRows[1].Size.Y.Scale - 0.253333002) < 1e-6), `Rarities : ses {#rarityRows} lignes seules, plus serrées par les mutations`)
		check(shown(el("Root.Mutations.ColAfter")) and el("Root.Mutations.ColWhenActive").Visible == false, "Mutations : titre AFTER montré, WHEN ACTIVE caché (deux colonnes)")
		check(el("Root.Mutations.Heading").Text == "MUTATIONS", "Mutations : le Heading de Clément n'est jamais réécrit")
		openFor("Crate")
		check(shown(el("Root.PickTabs")) == false and shown(el("Root.Mutations")) == false, "caisse : ni rangée Lockpick ni section Mutations")
		-- Les mêmes chances sur l'écran d'aujourd'hui (sans les deux éléments), puis sur un écran à moitié posé.
		for _, parts in { "aujourd'hui", "incomplet" } do
			view():Destroy()
			buildClementScreen(if parts == "incomplet" then parts else nil)
			local same, seen = 0, ""
			for _, key in { "ServerLuck2", "Luck3" } do
				openFor(key)
				for count = 0, 4 do
					click(clonesIn("BoxTabs", "Pick_" .. count)[1])
					advance(0.1)
					local ok, why = sameAs(withParts[key .. count], snapshot())
					same += if ok then 1 else 0
					seen = if ok then seen else why
				end
			end
			check(same == 10, `écran {parts} : mêmes chances et même note, 2 offres × 5 résultats ({same}/10 {seen})`)
			check(#clonesIn("BoxTabs", "Pick_") == 5 and #clonesIn("Rarities", "Mutation_") == 13, `écran {parts} : onglets dans BoxTabs, mutations sous les raretés`)
			check(parts ~= "incomplet" or (shown(el("Root.PickTabs")) == false and shown(el("Root.Mutations")) == false), "écran incomplet : PickTabs et Mutations cachés, leurs exemples avec")
		end
	end
end

click(el("Root.Close"))
check(view().Enabled == false, "Close ferme la vue")
check(not logHas("ERREUR"), "aucune erreur")
summary(`banc oddsfix {VARIANTE}`)
