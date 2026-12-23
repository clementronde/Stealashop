--!nocheck
---------------------------------------------------------------- boutiquev38 (L-1008, 23/12)
local PASS = BV38_PASS
local HUD = buildHud(PLAYER_GUI)
local V2 = buildRobuxShopV2(PLAYER_GUI)
local content = v2El(V2, "Content")
for _, name in { "GamepassesSection", "BoostsSection", "CashSection" } do
	v2El(V2, name):Destroy()
end
local function s2(x, y) return UDim2.fromScale(x, y) end
local function text(parent, name, value)
	make("TextLabel", { Name = "F2R_Shadow_" .. name, Text = value, Visible = true }, parent)
	return make("TextLabel", { Name = name, Text = value, Visible = true }, parent)
end
-- Modèle de la v38 : Backdrop, Icon, textes, BuyButton.Content (Price, RobuxIcon) ; Src = son nom. `row` : textes relevés.
local function model(grid, name, row, visible, order)
	local card = make("Frame", { Name = name, Visible = visible, LayoutOrder = order, Size = s2(1, 1) }, grid)
	card:SetAttribute("Src", (string.gsub(name, "^Preview_", "Template_")))
	make("ImageLabel", { Name = "Backdrop", Image = "fond:" .. row.Key }, card)
	if not (PASS == "sansicone" and name == "Template") then
		make("ImageLabel", { Name = "Icon", Image = "image:" .. row.Key, Visible = true }, card)
	end
	if row.TitleMult then
		text(make("Frame", { Name = "PriceTag" }, card), "TitleMult", row.TitleMult)
	end
	if row.ItemName then
		text(if row.Title then make("Frame", { Name = "TitleRow" }, card) else card, "ItemName", row.ItemName)
	end
	if row.Title then
		text(card:FindFirstChild("TitleRow") or card, "Title", row.Title)
	end
	text(card, "Effect", row.Effect)
	if row.Best then
		text(make("Frame", { Name = "BestValue", Visible = true }, card), "Label", "BEST VALUE")
	end
	if row.Odds then
		text(make("TextButton", { Name = "ChancesButton", Text = "", Visible = true }, card), "Label", "ODDS")
	end
	local buy = make("TextButton", { Name = "BuyButton", Text = "" }, card)
	local inner = make("Frame", { Name = "Content", AbsoluteSize = Vector2.new(100, 45) }, buy)
	make("ImageLabel", { Name = "RobuxIcon", Position = s2(0.0575, 0.1707), Size = s2(0.2883, 0.6406) }, inner)
	text(inner, "Price", row.Price).FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal)
	for _, n in { "Price", "F2R_Shadow_Price" } do
		inner[n].Position, inner[n].Size = s2(0.3371, 0.1799), s2(0.5905, 0.7203)
	end
	if row.Owned then
		text(make("Frame", { Name = "Owned", Visible = false }, card), "OwnedLabel", "OWNED")
	end
	if row.Gift then
		make("TextButton", { Name = "GiftButton", Text = "", Visible = true }, card)
	end
end
local GRIDS = {}
-- Chaque Grid : Template (copie du premier modèle), puis Template_<Clé> caché et Preview_<Clé> visible par offre.
local function part(name, columns, rows)
	local frame = make("Frame", { Name = name, Size = s2(1, 0), Visible = true }, content)
	make("UIAspectRatioConstraint", { Name = "UIAspectRatioConstraint", AspectRatio = 2 }, frame)
	local grid = make("Frame", { Name = "Grid", Position = s2(0.0385, 0.3), Size = s2(0.9229, 0.7) }, frame)
	grid:SetAttribute("Columns", columns)
	make("UIGridLayout", { Name = "UIGridLayout", CellSize = s2(1 / columns, 1), CellPadding = s2(0.01, 0.03), FillDirectionMaxCells = columns }, grid)
	GRIDS[name] = grid
	model(grid, "Template", rows[1], false, 1)
	for index, row in rows do
		model(grid, "Template_" .. row.Key, row, false, index)
		model(grid, "Preview_" .. row.Key, row, true, index)
	end
	return frame
end
if PASS ~= "sansdeals" then
	part("DealsSection", 2, {
		{ Key = "DoubleSpeed", TitleMult = "×2", Title = "SPEED", Effect = "FOREVER", Price = "19" },
		{ Key = "DoubleCash", TitleMult = "×2", Title = "CASH", Effect = "FOREVER", Price = "19" },
	})
end
local gamepasses = part("GamepassesSection", 2, {
	{ Key = "ExtraStands", ItemName = "+4", Title = "DISPLAYS", Effect = "Unlocks with\nFloor 1", Price = "349", Owned = true, Gift = true },
	{ Key = "DoubleLuck", ItemName = "×2 LUCK", Effect = "FOREVER", Price = "199", Odds = true, Owned = true },
	{ Key = "AutoCollect", ItemName = "AUTO COLLECT", Effect = "ANYWHERE", Price = "99", Owned = true, Gift = true },
	{ Key = "FastOpen", ItemName = "LONG LOCK", Effect = "×2 LONGER", Price = "99", Owned = true, Gift = true },
})
local vip = make("Frame", { Name = "VipFeatured", Position = s2(0.0385, 0.1), Size = s2(0.9229, 0.2) }, gamepasses)
text(vip, "ItemName", "VIP")
text(make("Frame", { Name = "Content" }, make("TextButton", { Name = "BuyButton", Text = "" }, vip)), "Price", "249")
part("SpeedSection", 3, {
	{ Key = "Speed480", ItemName = "8 HOURS", Effect = "+57.6K", Price = "399", Gift = true },
	{ Key = "Speed60", ItemName = "1 HOUR", Effect = "+7.2K", Price = "79", Gift = true },
	{ Key = "Speed10", ItemName = "10 MINUTES", Effect = "+1.2K", Price = "19", Gift = true },
})
part("CashSection", 3, {
	{ Key = "Cash720", ItemName = "12 HOURS", Effect = "+$5.2M", Price = "699", Best = true, Gift = true },
	{ Key = "Cash60", ItemName = "1 HOUR", Effect = "+$432K", Price = "119", Gift = true },
	{ Key = "Cash10", ItemName = "10 MINUTES", Effect = "+$72K", Price = "29", Gift = true },
})
part("BoostsSection", 2, {
	{ Key = "Luck3", ItemName = "LUCK BOOST ×3", Effect = "30 MIN", Price = "79", Odds = true },
	{ Key = "SleepGuards", ItemName = "GUARDS + POLICE", Effect = "SLEEP 60S", Price = "79" },
})
part("ShieldSection", 3, {
	{ Key = "BaseShield1h", ItemName = nil, Effect = "-", Price = "19" },
	{ Key = "BaseShield24h", ItemName = nil, Effect = "-", Price = "59" },
	{ Key = "BaseShield72h", ItemName = nil, Effect = "-", Price = "119" },
}).Visible = false
-- Modèles de la v26 hors de l'écran, encore dans la place : la v38 ne doit pas les prendre quand elle a le sien.
model(make("Folder", { Name = "UI_Gamepasses_v26" }, ReplicatedStorage), "Template_DoubleLuck", { Key = "V26", ItemName = "Sample", Effect = "Sample", Price = "" }, false, 1)
V2_OFFSETS = { GamepassesSection = 900, CashSection = 1500, SpeedSection = 1900, BoostsSection = 2200 }
layoutV2(V2)
-- Icônes de la Config présentes dans ReplicatedStorage/Assets ; celles de Speed 3 h et du ×16 manquent exprès.
local assets = ReplicatedStorage:FindFirstChild("Assets") or folder(ReplicatedStorage, "Assets")
for _, name in { "UI_Icon_DP_Cash_2", "UI_Icon_DP_Cash_4", "UI_Icon_DP_Cash_5", "UI_Icon_DP_Cash_6", "UI_Icon_DP_Speed_2", "UI_Icon_GP_x2Cash", "UI_Icon_GP_x4Cash", "UI_Icon_SpeedBoost", "UI_Icon_GP_FastOpen", "UI_Icon_GP_AutoCollect", "UI_Icon_DP_Luck3", "UI_Icon_Sleep", "UI_Icon_GP_Displays" } do
	make("Decal", { Name = name, Texture = "config:" .. name }, assets)
end
moduleScript(CONTROLLERS:FindFirstChild("UI"), "UiMatch", "client/Controllers/UI/UiMatch.luau")
do
	local f = folder(CONTROLLERS, "RobuxShop")
	moduleScript(f, "ChanceView", "client/Controllers/RobuxShop/ChanceView.luau")
	moduleScript(f, "TrainingTiers", "client/Controllers/RobuxShop/TrainingTiers.luau")
end
postPrices()
P1:SetAttribute("Income", 100)
P1:SetAttribute("PaidRandomItems", "allowed")
P1:SetAttribute("ExtraStandsReady", true)
startClient()
local function settle()
	flush()
	advance(1.2)
	flush()
	advance(1.2)
end
click(hudButton(HUD, "RobuxShopButton"))
settle()
check(V2.Enabled == true, "boutique ouverte")
check(#MARKET.prompts == 0, "aucune fenêtre sans clic")

local function shadowOk(e)
	local shadow = e and e.Parent:FindFirstChild("F2R_Shadow_" .. e.Name)
	return shadow ~= nil and shadow.Text == e.Text and shadow.Visible == e.Visible
end
-- Un cas : l'offre `key` est dans `grid`, copiée de `src`, avec ces textes, cette image, le prix lu chez Roblox, et son clic ouvre
-- la fenêtre de SON produit. `want` : ItemName, Title, TitleMult, Effect (false : caché ou absent), Icon (false : cachée).
local function offer(key, grid, src, want)
	local c = v2Card(V2, key)
	check(c ~= nil and c.Visible and c.Parent == GRIDS[grid], `{key} : dans {grid} ({if c then c.Parent.Parent.Name else "absente"})`)
	if c == nil then
		return
	end
	check(c:GetAttribute("Src") == src, `{key} : copie de {src} ({tostring(c:GetAttribute("Src"))})`)
	for _, name in { "ItemName", "Title", "TitleMult", "Effect" } do
		local e = c:FindFirstChild(name, true)
		local shown = if e and e.Visible then e.Text else false
		check(shown == (want[name] or false), `{key} : {name} « {tostring(shown)} »`)
		check(e == nil or shadowOk(e), `{key} : ombre de {name}`)
	end
	local icon = c:FindFirstChild("Icon", true)
	check((if icon.Visible then icon.Image else false) == want.Icon, `{key} : image {tostring(if icon.Visible then icon.Image else false)}`)
	check((c:FindFirstChild("BestValue") ~= nil and c.BestValue.Visible) == (want.Best == true), `{key} : BEST VALUE {tostring(want.Best == true)}`)
	local odds = c:FindFirstChild("ChancesButton")
	check((odds ~= nil and odds.Visible) == (want.Odds == true), `{key} : ODDS {tostring(want.Odds == true)}`)
	local gift = c:FindFirstChild("GiftButton")
	check(gift == nil or gift.Visible == false, `{key} : cadeau caché (coupé)`)
	local price, buy = c:FindFirstChild("Price", true), c:FindFirstChild("BuyButton", true)
	check(buy.Visible and price.Text == tostring(PRICES[key][2]) and shadowOk(price), `{key} : prix lu chez Roblox ({price.Text})`)
	-- Prix sur Template (posé pour une autre offre) ou sur une carte à paliers : centré ; sinon, place de Clément.
	local moved = math.abs(c:FindFirstChild("RobuxIcon", true).Position.X.Scale - 0.0575) > 1e-6
	check(moved == (src == "Template" or grid == "DealsSection"), `{key} : prix {if moved then "centré" else "à la place de Clément"}`)
	local before, fires = #MARKET.prompts, #NET_FIRES
	click(buy)
	advance(0.2)
	local last = MARKET.prompts[#MARKET.prompts]
	if key == "ExtraStands" then -- sa fenêtre est ouverte par le serveur (étage de la boutique vérifié)
		check(#MARKET.prompts == before and #NET_FIRES == fires + 1 and NET_FIRES[#NET_FIRES].name == "PromptExtraStands", "ExtraStands : une demande au serveur")
		return
	end
	check(#MARKET.prompts == before + 1 and last.id == PRICES[key][1], `{key} : une fenêtre, son produit ({#MARKET.prompts - before}, {if last then last.id else "aucune"})`)
end
local function absent(key, why)
	check(v2Card(V2, key) == nil, `{key} absente ({why})`)
end
local function cards(grid)
	local n = 0
	for _, child in GRIDS[grid]:GetChildren() do
		if string.sub(child.Name, 1, 6) == "Offer_" then
			n += 1
		end
	end
	return n
end

section("C1 aucun exemple à l'écran")
for name, grid in GRIDS do
	for _, child in grid:GetChildren() do
		if child:IsA("GuiObject") then
			check(string.sub(child.Name, 1, 6) == "Offer_" or child.Visible == false, `{name} : {child.Name} pas un exemple visible`)
		end
	end
	check(grid.Parent.Visible == (cards(name) > 0), `{name} : {if grid.Parent.Visible then "montrée" else "cachée"}, {cards(name)} carte(s)`)
end
if PASS == "v38" or PASS == "bouclier" then
	section("C2 un cas par offre")
	offer("DoubleCash", "DealsSection", "Template_DoubleCash", { TitleMult = "×2", Title = "CASH", Effect = "FOREVER", Icon = "image:DoubleCash" })
	offer("DoubleSpeed", "DealsSection", "Template_DoubleSpeed", { TitleMult = "×2", Title = "SPEED", Effect = "FOREVER", Icon = "image:DoubleSpeed" })
	offer("ExtraStands", "GamepassesSection", "Template_ExtraStands", { ItemName = "+4", Title = "DISPLAYS", Effect = "Unlocks with\nFloor 1", Icon = "image:ExtraStands" })
	offer("DoubleLuck", "GamepassesSection", "Template_DoubleLuck", { ItemName = "×2 LUCK", Effect = "FOREVER", Icon = "image:DoubleLuck", Odds = true })
	offer("AutoCollect", "GamepassesSection", "Template_AutoCollect", { ItemName = "AUTO COLLECT", Effect = "ANYWHERE", Icon = "image:AutoCollect" })
	offer("FastOpen", "GamepassesSection", "Template_FastOpen", { ItemName = "LONG LOCK", Effect = "×2 LONGER", Icon = "image:FastOpen" })
	-- 100 $/s : 10 min = 60 000 $, 30 min = 180 000 $, 1 h = 360 000 $, 3 h = 1,08 M$, 5 h = 1,8 M$, 12 h = 4,32 M$ (le jeu écrit une décimale, sans
	-- arrondir au-dessus).
	offer("Cash10", "CashSection", "Template_Cash10", { ItemName = "10 MINUTES", Effect = "+$60K", Icon = "image:Cash10" })
	offer("Cash30", "CashSection", "Template", { ItemName = "30 MINUTES", Effect = "+$180K", Icon = "config:UI_Icon_DP_Cash_2" })
	offer("Cash60", "CashSection", "Template_Cash60", { ItemName = "1 HOUR", Effect = "+$360K", Icon = "image:Cash60" })
	offer("Cash180", "CashSection", "Template", { ItemName = "3 HOURS", Effect = "+$1M", Icon = "config:UI_Icon_DP_Cash_4" })
	offer("Cash300", "CashSection", "Template", { ItemName = "5 HOURS", Effect = "+$1.8M", Icon = "config:UI_Icon_DP_Cash_5" })
	offer("Cash720", "CashSection", "Template_Cash720", { ItemName = "12 HOURS", Effect = "+$4.3M", Icon = "image:Cash720", Best = true })
	-- Gain du tapis pas encore reçu : la durée, jamais le montant d'exemple.
	offer("Speed10", "SpeedSection", "Template_Speed10", { ItemName = "10 MINUTES", Effect = "10 MIN OF TREADMILL", Icon = "image:Speed10" })
	offer("Speed30", "SpeedSection", "Template", { ItemName = "30 MINUTES", Effect = "30 MIN OF TREADMILL", Icon = "config:UI_Icon_DP_Speed_2" })
	offer("Speed60", "SpeedSection", "Template_Speed60", { ItemName = "1 HOUR", Effect = "1 HOUR OF TREADMILL", Icon = "image:Speed60" })
	offer("Speed180", "SpeedSection", "Template", { ItemName = "3 HOURS", Effect = "3 HOURS OF TREADMILL", Icon = false })
	offer("Speed480", "SpeedSection", "Template_Speed480", { ItemName = "8 HOURS", Effect = "8 HOURS OF TREADMILL", Icon = "image:Speed480" })
	offer("Luck3", "BoostsSection", "Template_Luck3", { ItemName = "LUCK BOOST ×3", Effect = "30 MIN", Icon = "image:Luck3", Odds = true })
	offer("SleepGuards", "BoostsSection", "Template_SleepGuards", { ItemName = "GUARDS + POLICE", Effect = "SLEEP 60S", Icon = "image:SleepGuards" })
	offer("CashX2", "BoostsSection", "Template", { ItemName = "×2 CASH", Effect = "×2 INCOME · 30 MIN", Icon = "config:UI_Icon_GP_x2Cash" })
	offer("SpeedX2", "BoostsSection", "Template", { ItemName = "×2 SPEED", Effect = "×2 TREADMILL SPEED · 30 MIN", Icon = "config:UI_Icon_SpeedBoost" })
	if PASS == "bouclier" then
		absent("Lock10", "bouclier en vente")
		for _, key in { "BaseShield1h", "BaseShield24h", "BaseShield72h" } do
			offer(key, "ShieldSection", "Template_" .. key, { Effect = "-", Icon = "image:" .. key })
		end
	else
		offer("Lock10", "BoostsSection", "Template", { ItemName = "LOCK 10 MIN", Effect = "YOUR SHOP LOCKED FOR 10 MIN", Icon = "config:UI_Icon_GP_FastOpen" })
		absent("BaseShield1h", "pas en vente")
	end
	absent("VIP", "carte du haut")
	check(vip:FindFirstChild("Price", true).Text == "1249", "VIP du haut : prix lu chez Roblox")
	for _, row in { { "DealsSection", 2 }, { "GamepassesSection", 4 }, { "CashSection", 6 }, { "SpeedSection", 5 }, { "BoostsSection", if PASS == "bouclier" then 4 else 5 } } do
		check(cards(row[1]) == row[2], `{row[1]} : {cards(row[1])} carte(s), aucune en double`)
	end

	section("C3 paliers : la carte dit et vend le palier suivant")
	P1:SetAttribute("SpeedPackGain", 7200)
	for _, row in { { "DoubleCash", "CashTier4", "×4", "CASH" }, { "DoubleSpeed", "DoubleTraining", "×4", "SPEED" }, { "CashTier4", "CashTier8", "×8", "CASH" }, { "CashTier8", "CashTier16", "×16", "CASH" }, { "CashTier16", "CashTier32", "×32", "CASH" }, { "CashTier32", "CashTier64", "×64", "CASH" }, { "DoubleTraining", "TrainingTier8", "×8", "SPEED" }, { "TrainingTier8", "TrainingTier16", "×16", "SPEED" }, { "TrainingTier16", "TrainingTier32", "×32", "SPEED" }, { "TrainingTier32", "TrainingTier64", "×64", "SPEED" } } do
		P1:SetAttribute("Pass" .. row[1], true)
		settle()
		absent(row[1], "possédé")
		local base = if row[4] == "CASH" then "DoubleCash" else "DoubleSpeed"
		offer(row[2], "DealsSection", "Template_" .. base, { TitleMult = row[3], Title = row[4], Effect = "FOREVER", Icon = "image:" .. base })
		check(cards("DealsSection") == 2, "une seule carte par échelle")
	end
	for _, key in { "CashTier64", "TrainingTier64" } do
		P1:SetAttribute("Pass" .. key, true)
		settle()
		local c = v2Card(V2, key)
		check(c ~= nil and c:FindFirstChild("Price", true).Text == "MAX" and c:FindFirstChild("RobuxIcon", true).Visible == false and c:FindFirstChild("TitleMult", true).Text == "×64", `{key} possédé : ×64, MAX`)
		local before = #MARKET.prompts
		click(c:FindFirstChild("BuyButton", true))
		advance(0.2)
		check(#MARKET.prompts == before, `{key} possédé : rien de vendu`)
	end
	-- Speed : 7 200 par seconde de tapis : 10 min = 4,32 M.
	check(v2Card(V2, "Speed10"):FindFirstChild("Effect").Text == "+4.3M", `Speed 10 min : « {v2Card(V2, "Speed10"):FindFirstChild("Effect").Text} »`)
	P1:SetAttribute("PassAutoCollect", true)
	settle()
	local auto = v2Card(V2, "AutoCollect")
	check(auto.Owned.Visible and not auto.BuyButton.Visible, "Auto Collect possédé : OWNED")
elseif PASS == "sansdeals" then
	-- Les échelles vont dans GamepassesSection, sur Template : nom, effet et icône de la Config.
	offer("DoubleCash", "GamepassesSection", "Template", { ItemName = "×2 Cash", Effect = "Doubles all your income", Icon = "config:UI_Icon_GP_x2Cash" })
	offer("DoubleSpeed", "GamepassesSection", "Template", { ItemName = "×2 Speed", Effect = "×2 speed on the treadmill", Icon = false })
	P1:SetAttribute("PassDoubleCash", true)
	settle()
	offer("CashTier4", "GamepassesSection", "Template", { ItemName = "×4 Cash", Effect = "×4 all your income", Icon = "config:UI_Icon_GP_x4Cash" })
elseif PASS == "sansicone" then
	-- Template sans Icon : son image est peut-être dans son fond ; une offre sans son modèle n'est pas montrée.
	for _, key in { "Cash30", "Cash180", "Cash300", "Speed30", "Speed180", "CashX2", "SpeedX2", "Lock10" } do
		absent(key, "ni modèle ni Icon")
	end
	offer("Cash60", "CashSection", "Template_Cash60", { ItemName = "1 HOUR", Effect = "+$360K", Icon = "image:Cash60" })
	offer("DoubleCash", "DealsSection", "Template_DoubleCash", { TitleMult = "×2", Title = "CASH", Effect = "FOREVER", Icon = "image:DoubleCash" })
	check(cards("CashSection") == 3 and cards("SpeedSection") == 3 and cards("BoostsSection") == 2, "seulement les offres qui ont leur modèle")
end
summary(`boutiquev38 {PASS}`)
