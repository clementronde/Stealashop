--!nocheck
---------------------------------------------------------------- luckpaliers, partie boutique (L-1035)
-- Passes sur l'écran v38 (LP_PASS) :
--   deals     DealsSection avec les cartes de Clément du 24/12 : une par palier de Cash, de Speed et de Luck ; l'ancienne petite carte
--             ×2 LUCK est encore dans GamepassesSection ;
--   famille   DealsSection avec les seules cartes ×2 (la carte d'un palier manque) ;
--   secours   DealsSection sans carte Luck : la petite carte de GamepassesSection ;
--   prod      le fichier tel quel dans le jeu PROD, écran de « deals » : interrupteur éteint ;
--   zero      comme « deals », Ids à 0 (paliers pas créés).
-- L'écran d'aujourd'hui : tests.actuel.luau.
local PASS = LP_PASS
local ON = PASS ~= "prod"
local HUD = buildHud(PLAYER_GUI)
local V2 = buildRobuxShopV2(PLAYER_GUI)
local content = v2El(V2, "Content")
for _, name in { "GamepassesSection", "BoostsSection", "CashSection" } do
	v2El(V2, name):Destroy()
end
local function s2(x, y) return UDim2.fromScale(x, y) end
local function text(parent, name, value, visible)
	make("TextLabel", { Name = "F2R_Shadow_" .. name, Text = value, Visible = visible ~= false }, parent)
	return make("TextLabel", { Name = name, Text = value, Visible = visible ~= false }, parent)
end
local GRIDS = {}
local function section38(name, columns)
	local frame = make("Frame", { Name = name, Size = s2(1, 0), Visible = true }, content)
	make("UIAspectRatioConstraint", { Name = "UIAspectRatioConstraint", AspectRatio = 2 }, frame)
	local grid = make("Frame", { Name = "Grid", Position = s2(0.0385, 0.3), Size = s2(0.9229, 0.7) }, frame)
	grid:SetAttribute("Columns", columns)
	make("UIGridLayout", { Name = "UIGridLayout", CellSize = s2(1 / columns, 1), CellPadding = s2(0.01, 0.03), FillDirectionMaxCells = columns }, grid)
	GRIDS[name] = grid
	return grid
end
local function base(grid, key, odds)
	local card = make("Frame", { Name = "Template_" .. key, Visible = false, Size = s2(1, 1) }, grid)
	card:SetAttribute("Src", `{grid.Parent.Name}/{key}`)
	make("ImageLabel", { Name = "Icon", Image = "image:" .. key, Visible = true }, card)
	text(card, "Effect", "FOREVER")
	if odds then
		text(make("TextButton", { Name = "ChancesButton", Text = "", Visible = false }, card), "Label", "ODDS")
	end
	local buy = make("TextButton", { Name = "BuyButton", Text = "" }, card)
	local inner = make("Frame", { Name = "Content", AbsoluteSize = Vector2.new(100, 45) }, buy)
	make("ImageLabel", { Name = "RobuxIcon", Position = s2(0.0575, 0.1707), Size = s2(0.2883, 0.6406) }, inner)
	text(inner, "Price", "0").FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal)
	for _, n in { "Price", "F2R_Shadow_Price" } do
		inner[n].Position, inner[n].Size = s2(0.3371, 0.1799), s2(0.5905, 0.7203)
	end
	return card
end
-- Grande carte du 24/12 (modèles de sa note) ; textes d'exemple faux exprès.
local function large(grid, key, last, odds)
	local card = base(grid, key, odds)
	text(card, "TitleMult", "?")
	text(card, "Title", "Sample!")
	text(card, "GainFrom", "9x")
	make("ImageLabel", { Name = "GainArrow", Visible = true }, card)
	text(card, "Gain", "9x")
	if last then
		make("Frame", { Name = "DisabledVeil", Visible = false }, card)
		text(card, "MaxGain", "9x", false)
	end
end
-- Petites cartes d'avant : « ×2 CASH » (sans GainArrow), « ×2 LUCK » (ItemName).
local function small(grid, key, title)
	local card = base(grid, key, title == nil)
	if title then
		text(card, "TitleMult", "×2")
		text(card, "Title", title)
	else
		text(card, "ItemName", "×2 LUCK")
		text(make("Frame", { Name = "Owned", Visible = false }, card), "OwnedLabel", "OWNED")
	end
end
local CASH = { "DoubleCash", "CashTier4", "CashTier8", "CashTier16", "CashTier32", "CashTier64" }
local SPEED = { "DoubleSpeed", "DoubleTraining", "TrainingTier8", "TrainingTier16", "TrainingTier32", "TrainingTier64" }
local deals = section38("DealsSection", if PASS == "secours" then 2 else 1)
if PASS == "secours" then
	small(deals, "DoubleCash", "CASH")
	small(deals, "DoubleSpeed", "SPEED")
else
	for _, ladder in { CASH, SPEED, LUCK_KEYS } do
		for i, key in ladder do
			if i == 1 or PASS ~= "famille" then
				large(deals, key, i == 6, ladder == LUCK_KEYS)
			end
		end
	end
end
small(section38("GamepassesSection", 2), "DoubleLuck", nil)
V2_OFFSETS = { GamepassesSection = 900, DealsSection = 300 }
layoutV2(V2)
local crate = v2El(V2, "Crate")
if ON then
	local extra = crate:FindFirstChild("Odd_6", true) -- caisse à 5 objets du DEV, écran à 5 cases
	if extra then
		extra:Destroy()
	end
end
make("TextButton", { Name = "ChancesButton", Text = "", Visible = true }, crate)
do -- écran des chances de Clément, réduit à ce que le code lit : pas de RoundNote, l'arrondi va dans Note
	local screen = make("ScreenGui", { Name = "UI_ChanceDetails", Enabled = false, DisplayOrder = 50 })
	local root = make("Frame", { Name = "Root" }, screen)
	for _, name in { "Title", "Note" } do
		make("TextLabel", { Name = name, Text = "sample" }, root)
	end
	make("TextButton", { Name = "Close", Text = "" }, root)
	for name, label in { Rarities = "RarityName", Items = "ItemName" } do
		local frame = make("Frame", { Name = name }, root)
		make("TextLabel", { Name = "ColNow", Text = "NOW" }, frame)
		make("TextLabel", { Name = "ColAfter", Text = "AFTER" }, frame)
		local row = make("Frame", { Name = "Template", Visible = false, Size = s2(1, 0.2), Position = s2(0, 0.1), LayoutOrder = 0 }, frame)
		for _, cell in { label, "Now", "After", "WhenActive" } do
			make("TextLabel", { Name = cell, Text = "sample" }, row)
		end
	end
	screen.Parent = PLAYER_GUI
end
moduleScript(CONTROLLERS:FindFirstChild("UI"), "UiMatch", "client/Controllers/UI/UiMatch.luau")
LP_AVANT()
P1:SetAttribute("Income", 100)
P1:SetAttribute("PaidRandomItems", "allowed")
local function luckKnown(on) -- 25/12 : la réponse de Roblox sur ce que le joueur possède (PassKnown<Clé>), pour toute l'échelle
	for _, key in { "DoubleLuck", "LuckTier4", "LuckTier8", "LuckTier16", "LuckTier32", "LuckTier64" } do
		P1:SetAttribute("PassKnown" .. key, on)
	end
end
luckKnown(true)
startClient()
local function settle()
	flush()
	advance(1.2)
	flush()
	advance(1.2)
end
click(hudButton(HUD, "RobuxShopButton"))
settle()
check(V2.Enabled == true and #MARKET.prompts == 0, "boutique ouverte, aucune fenêtre d'achat sans clic")

local function cardsOf(keys) -- cartes à l'écran, toutes sections comprises
	local out = {}
	for _, grid in GRIDS do
		for _, child in grid:GetChildren() do
			local key = string.match(child.Name, "^Offer_(.+)$")
			if key and table.find(keys, key) then
				table.insert(out, child)
			end
		end
	end
	return out
end
local function shown(card, name)
	local e = card:FindFirstChild(name, true)
	return if e == nil then "-" elseif not e.Visible then "caché" else tostring(e.Text)
end
local function shadowed(card, name)
	local e = card:FindFirstChild(name, true)
	local shadow = e and e.Parent:FindFirstChild("F2R_Shadow_" .. name)
	return shadow == nil or (shadow.Text == e.Text and shadow.Visible == e.Visible)
end
local function reads(card)
	local parts = {}
	for _, name in { "TitleMult", "Title", "ItemName", "GainFrom", "Gain", "MaxGain" } do
		table.insert(parts, shown(card, name))
	end
	return table.concat(parts, "|")
end
local function press(card)
	local before = #MARKET.prompts
	click(card:FindFirstChild("BuyButton", true))
	advance(0.2)
	local last = MARKET.prompts[#MARKET.prompts]
	return #MARKET.prompts - before, if last then last.id else 0
end
local function own(key, value)
	P1:SetAttribute("Pass" .. key, value)
end
local function view()
	return PLAYER_GUI:FindFirstChild("UI_ChanceDetails")
end
local function odds(button)
	click(button)
	advance(0.2)
	local screen = view()
	local rows = {}
	for _, d in screen:GetDescendants() do
		local id = string.match(d.Name, "^Rarity_(.+)$") or string.match(d.Name, "^Item_(.+)$")
		if id and d:FindFirstChild("Now") then
			rows[id] = { d.Now.Text, d:FindFirstChild("After") and d.After.Text }
		end
	end
	return screen.Root.Note.Text, rows
end
local function close()
	click(view().Root.Close)
end

---------------------------------------------------------------- 1. la carte Luck, de 0 à 6 paliers
section(`1 une carte Luck ({PASS})`)
-- Lignes : TitleMult | Title | ItemName | GainFrom | Gain | MaxGain
local LARGE = { "DOUBLE|Luck!|-|1x|2x|-", "×4|Luck!|-|2x|4x|-", "×8|Luck!|-|4x|8x|-", "×16|Luck!|-|8x|16x|-", "×32|Luck!|-|16x|32x|-", "×64|Luck!|-|32x|64x|caché", "×64|Luck!|-|caché|caché|64x" }
local FAMILY = table.clone(LARGE)
FAMILY[6], FAMILY[7] = "×64|Luck!|-|32x|64x|-", "×64|Luck!|-|caché|64x|-"
local SMALL = { "-|-|×2 LUCK|-|-|-", "-|-|×4 LUCK|-|-|-", "-|-|×8 LUCK|-|-|-", "-|-|×16 LUCK|-|-|-", "-|-|×32 LUCK|-|-|-", "-|-|×64 LUCK|-|-|-", "-|-|×64 LUCK|-|-|-" }
local TEXTS = if PASS == "famille" then FAMILY elseif PASS == "secours" then SMALL else LARGE
if ON then
	for i = 0, 6 do
		if i > 0 then
			own(LUCK_KEYS[i], true)
			settle()
		end
		local at = math.min(i + 1, 6)
		local key = LUCK_KEYS[at]
		local cards = cardsOf(LUCK_KEYS)
		check(#cards == 1 and cards[1].Name == "Offer_" .. key, `{i} palier(s) : une seule carte Luck à l'écran, {key} ({#cards}, {cards[1] and cards[1].Name})`)
		local card = cards[1]
		local model = if PASS == "secours" then "GamepassesSection/DoubleLuck" elseif PASS == "famille" then "DealsSection/DoubleLuck" else "DealsSection/" .. key
		check(card:GetAttribute("Src") == model and card.Parent == GRIDS[if PASS == "secours" then "GamepassesSection" else "DealsSection"], `{key} : carte {model} ({card:GetAttribute("Src")})`)
		check(card.Icon.Image == "image:" .. string.match(model, "/(.+)$") and card.Icon.Visible, `{key} : l'image de la carte de Clément ({card.Icon.Image})`)
		check(reads(card) == TEXTS[i + 1], `{key} : « {reads(card)} », attendu « {TEXTS[i + 1]} »`)
		local okShadow = true
		for _, name in { "TitleMult", "Title", "ItemName", "GainFrom", "Gain", "MaxGain", "Price" } do
			okShadow = okShadow and shadowed(card, name)
		end
		check(okShadow, `{key} : chaque ombre suit son texte`)
		check(shown(card, "Effect") == "FOREVER", `{key} : FOREVER gardé`)
		local button = card:FindFirstChild("ChancesButton", true)
		check(button ~= nil and button.Visible, `{key} : bouton ODDS montré`)
		local arrow = card:FindFirstChild("GainArrow", true)
		if i < 6 then
			local price = if PASS == "zero" then "Soon" else tostring(1000 + at)
			check(shown(card, "Price") == price and (arrow == nil or arrow.Visible), `{key} : prix « {shown(card, "Price")} », attendu « {price} »`)
			local opened, id = press(card)
			check(opened == (if PASS == "zero" then 0 else 1) and (opened == 0 or id == LUCK_IDS[at]), `{key} : {opened} fenêtre d'achat, produit {id}`)
		else
			local buyButton = card:FindFirstChild("BuyButton", true)
			if PASS == "secours" then
				check(card.Owned.Visible and shown(card, "OwnedLabel") == "MAX" and not buyButton.Visible, `×64 possédé : MAX ({shown(card, "OwnedLabel")})`)
			else
				check(shown(card, "Price") == "MAX" and buyButton.Visible and card:FindFirstChild("RobuxIcon", true).Visible == false and arrow.Visible == false, `×64 possédé : MAX, ni logo Robux ni flèche ({shown(card, "Price")})`)
				check(PASS == "famille" or card.DisabledVeil.Visible, "×64 possédé : voile")
			end
			check(press(card) == 0, "×64 possédé : rien de vendu")
		end
		-- ODDS : sans, puis avec ce palier, sur la zone 1 (sans crochetage) ; attendus de attentes.luau.
		local note, rows = odds(button)
		local lucks = { 1, 2, 4, 8, 16, 32, 64 }
		check(note == `Your Luck adds up: ×{lucks[at]} → ×{lucks[at + 1]}, forever\nNo lockpick · rounded to 5 digits`, `{key}, ODDS : « {string.gsub(note, "\n", " / ")} »`)
		check(view().Root.Rarities.ColNow.Text == "WITHOUT" and view().Root.Rarities.ColAfter.Text == "WITH", `{key}, ODDS : colonnes WITHOUT et WITH`)
		local want = { { 99.4980355967, 0.5019644033 }, { 98.6725339364, 1.3274660636 }, { 97.0619533225, 2.9380466775 }, { 93.9935377525, 6.0064622475 }, { 88.4041069037, 11.5958930963 }, { 79.0075609491, 20.9924390509 }, { 65.1564867525, 34.8435132475 } }
		local good = rows.Common ~= nil and rows.Uncommon ~= nil
		for column = 1, 2 do
			for n, id in { "Common", "Uncommon" } do
				local got = good and tonumber((string.gsub(rows[id][column], "%%", "")))
				good = good and got ~= nil and math.abs(got - want[at + column - 1][n]) < 0.001
			end
		end
		check(good, `{key}, ODDS : {rows.Common and table.concat(rows.Common, " → ")} Commun, {rows.Uncommon and table.concat(rows.Uncommon, " → ")} Peu commun`)
		close()
		-- Caisse payante, avant l'achat : cases et note à la Luck du joueur.
		if PASS == "deals" then
			local cells = { "60% 25% 10% 4% 1%", "20% 50% 20% 8% 2%", "0% 40% 40% 16% 4%", "0% 0% 60% 32% 8%", "0% 0% 20% 64% 16%", "0% 0% 0% 68% 32%", "0% 0% 0% 36% 64%" }
			local got = {}
			for n = 1, 5 do
				table.insert(got, v2El(V2, `Crate.Odd_{n}.Chance`).Text)
			end
			check(crate.Visible and table.concat(got, " ") == cells[i + 1], `caisse à {i} palier(s) : « {table.concat(got, " ")} »`)
			local crateNote, items = odds(crate:FindFirstChild("ChancesButton"))
			local notes = { "Chance of each item in one crate\nRounded to 5 digits", "Chance of each item at Luck ×2\nOdds per crate · rounded to 5 digits", "Luck ×4: always Legendary or better\nOdds per crate · rounded to 5 digits", "Luck ×8: always Mythic or better\nOdds per crate · rounded to 5 digits", "Luck ×16: always Mythic or better\nOdds per crate · rounded to 5 digits", "Luck ×32: always Secret or better\nOdds per crate · rounded to 5 digits", "Luck ×64: always Secret or better\nOdds per crate · rounded to 5 digits" }
			check(crateNote == notes[i + 1], `caisse à {i} palier(s), ODDS : « {string.gsub(crateNote, "\n", " / ")} »`)
			check(items.Exclusive_DiscoBall ~= nil and items.Exclusive_DiscoBall[1] == ({ "60.00%", "20.00%", "0%", "0%", "0%", "0%", "0%" })[i + 1], `caisse à {i} palier(s) : l'Épique à {items.Exclusive_DiscoBall and items.Exclusive_DiscoBall[1]}`)
			close()
		end
	end
	-- Un palier remboursé ou un essai : la carte revient au palier vendu.
	own("LuckTier64", nil)
	settle()
	local back = cardsOf(LUCK_KEYS)[1]
	check(back.Name == "Offer_LuckTier64" and reads(back) == TEXTS[6] and shown(back, "Price") ~= "MAX", `×64 repris : de nouveau à vendre (« {reads(back)} »)`)
	own("LuckTier64", true)
	P1:SetAttribute("PassTrialLuckTier64", true)
	settle()
	back = cardsOf(LUCK_KEYS)[1]
	check(back.Name == "Offer_LuckTier64" and shown(back, "Price") ~= "MAX", "×64 en essai gratuit : pas possédé, encore à vendre")
	if PASS ~= "zero" then
		check(press(back) == 1, "×64 en essai : achetable")
	end
	for _, key in LUCK_KEYS do
		own(key, nil)
	end
	P1:SetAttribute("PassTrialLuckTier64", nil)
	own("LuckTier16", true)
	settle()
	local jumped = cardsOf(LUCK_KEYS)
	check(#jumped == 1 and jumped[1].Name == "Offer_LuckTier32", `×16 acheté seul : carte ×32 ({jumped[1] and jumped[1].Name})`)
	-- Compte que la règle Roblox restreint, ou dont la règle n'est pas lue : aucun palier vendu.
	for _, policy in { "restricted", "inconnue" } do
		P1:SetAttribute("PaidRandomItems", if policy == "restricted" then policy else nil)
		settle()
		check(press(cardsOf(LUCK_KEYS)[1]) == 0, `règle du compte {policy} : aucune fenêtre d'achat`)
	end
	P1:SetAttribute("PaidRandomItems", "allowed")
	advance(3)
	-- 25/12 (relecture des achats) : un seul palier sans réponse de Roblox (celui de l'ancien pass à 199 R$, par exemple) : rien ne se vend.
	settle()
	P1:SetAttribute("PassKnownLuckTier8", nil)
	check(press(cardsOf(LUCK_KEYS)[1]) == 0, "possession du ×8 pas encore dite par Roblox : aucune fenêtre d'achat")
	advance(3)
	P1:SetAttribute("PassKnownLuckTier8", true)
	settle()
	if PASS ~= "zero" then
		check(press(cardsOf(LUCK_KEYS)[1]) == 1, "réponse arrivée : la carte se vend")
		advance(3)
	end
else
	-- Interrupteur éteint (PROD) : la ×2 Luck de GamepassesSection à son prix Roblox, textes de Clément, aucun palier.
	for i = 0, 6 do
		if i > 0 then
			own(LUCK_KEYS[i], true)
			settle()
		end
		local cards = cardsOf(LUCK_KEYS)
		check(#cards == 1 and cards[1].Name == "Offer_DoubleLuck" and cards[1].Parent == GRIDS.GamepassesSection, `{i} palier(s) : la ×2 Luck seule, dans GamepassesSection ({#cards})`)
		check(reads(cards[1]) == "-|-|×2 LUCK|-|-|-", `textes de Clément (« {reads(cards[1])} »)`)
		if i == 0 then
			check(shown(cards[1], "Price") == "1201", `prix de Roblox ({shown(cards[1], "Price")})`)
			local opened, id = press(cards[1])
			check(opened == 1 and id == 2130518376, `achat de la ×2 Luck PROD ({id})`)
		else
			check(cards[1].Owned.Visible and shown(cards[1], "OwnedLabel") == "OWNED" and press(cards[1]) == 0, "possédée : OWNED, rien de vendu")
		end
	end
	for _, key in LUCK_KEYS do
		own(key, nil)
	end
	-- Interrupteur recoupé après une vente : un palier plus haut compte toujours, la ×2 ne lui apporterait rien. Un essai ne compte pas.
	settle()
	check(#cardsOf(LUCK_KEYS) == 1, "sans palier : la ×2 Luck proposée")
	own("LuckTier8", true)
	settle()
	check(#cardsOf(LUCK_KEYS) == 0, `×8 déjà payé, interrupteur recoupé : la ×2 Luck n'est plus proposée ({#cardsOf(LUCK_KEYS)})`)
	P1:SetAttribute("PassTrialLuckTier8", true)
	settle()
	check(#cardsOf(LUCK_KEYS) == 1, "×8 en essai seulement : la ×2 Luck proposée")
	P1:SetAttribute("PassTrialLuckTier8", nil)
	own("LuckTier8", nil)
	settle()
	local note = odds(cardsOf(LUCK_KEYS)[1]:FindFirstChild("ChancesButton", true))
	check(note == "Your Luck adds up: ×1 → ×2, forever\nNo lockpick · rounded to 5 digits", `ODDS de la ×2 Luck : « {note} »`)
	close()
end

---------------------------------------------------------------- 2. Cash et Speed : textes des grandes cartes
section(`2 Cash et Speed ({PASS})`)
for word, ladder in { Cash = CASH, Speed = SPEED } do
	for i = 0, 6 do
		if i > 0 then
			own(ladder[i], true)
			settle()
		end
		local cards = cardsOf(ladder)
		local want = if PASS == "secours" then `{({ "×2", "×4", "×8", "×16", "×32", "×64", "×64" })[i + 1]}|{string.upper(word)}|-|-|-|-` else string.gsub((if PASS == "famille" then FAMILY else LARGE)[i + 1], "Luck", word)
		check(#cards == 1 and cards[1].Name == "Offer_" .. ladder[math.min(i + 1, 6)] and reads(cards[1]) == want, `{word}, {i} palier(s) : « {cards[1] and reads(cards[1])} », attendu « {want} »`)
		check((shown(cards[1], "Price") == "MAX") == (i == 6), `{word}, {i} palier(s) : prix « {shown(cards[1], "Price")} »`)
		check(cards[1]:FindFirstChild("ChancesButton", true) == nil or cards[1]:FindFirstChild("ChancesButton", true).Visible == false, `{word} : pas de bouton ODDS`)
	end
end
for _, prompt in MARKET.prompts do
	check(prompt.id ~= 0 and prompt.id ~= nil, `aucune fenêtre d'achat du produit 0 ({tostring(prompt.id)})`)
end
check(not logHas("ERREUR"), "aucune erreur")
summary(`luckpaliers boutique {PASS}`)
