--!nocheck
---------------------------------------------------------------- shopshield (L-981, 23/12)
local PASS = SS_PASS
local V38 = PASS ~= "v26"
local CENTER = PASS ~= "coupe"
local HUD = buildHud(PLAYER_GUI)
local V2 = buildRobuxShopV2(PLAYER_GUI)
local content = v2El(V2, "Content")
for _, name in { "GamepassesSection", "BoostsSection" } do
	v2El(V2, name):Destroy()
end
local HEAVY = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal)
local function s2(x, y) return UDim2.fromScale(x, y) end
-- Bouton des cartes à paliers, relevé dans la place DEV (23/12) : largeur du bouton en px à 667, 844 et 1920 de large (chaîne
-- Root, Window, List, Grid des deux écrans), cadre Content, prix, ombre, icône, contours.
local LOOK = if V38
	then { -- UI_RobuxShop_v2_F2R, GamepassesSection.Grid.Template
		widths = { 100, 100, 174 },
		area = Vector2.new(100, 45),
		buttonAt = { 0.5753, 0.6154 }, buttonSize = { 0.3861, 0.3147 },
		price = { 0.3371, 0.1799, 0.5905, 0.7203 }, shadow = { 0.3551, 0.2251 }, icon = { 0.0575, 0.1707, 0.2883, 0.6406 },
		stroke = 0.07, over = 0,
	}
	else { -- UI_RobuxShop_v2, GamepassesSection.Grid.Template.Card
		widths = { 79.1, 100.2, 158.2 },
		area = Vector2.new(94.96, 27.77),
		buttonAt = { 0.5790, 0.6292 }, buttonSize = { 0.3816, 0.3300 },
		price = { 0.4052, -0.2567, 0.5016, 1.2696 }, shadow = { 0.4052, -0.2151 }, icon = { 0.1422, -0.0480, 0.2389, 0.8867 },
		stroke = 0.0258, over = 0.0751,
	}
local function label(parent, name, value, props)
	local all = { Name = name, Text = value, FontFace = HEAVY, Visible = true }
	for k, v in props or {} do
		all[k] = v
	end
	return make("TextLabel", all, parent)
end
local function buyButton(card, value, laid)
	local L = LOOK
	local buy = make("TextButton", { Name = "BuyButton", Text = "", Position = s2(L.buttonAt[1], L.buttonAt[2]), Size = s2(L.buttonSize[1], L.buttonSize[2]) }, card)
	local inner = make("Frame", { Name = "Content", AbsoluteSize = if laid then L.area else Vector2.new(0, 0) }, buy)
	local icon = make("Frame", { Name = "RobuxIcon", Position = s2(L.icon[1], L.icon[2]), Size = s2(L.icon[3], L.icon[4]) }, inner)
	if L.over > 0 then
		for _, x in { L.over, 0, -L.over } do
			make("ImageLabel", { Name = "Outline", Position = s2(x, 0.0671), Size = s2(1, 0.8658) }, icon)
		end
	end
	label(inner, "F2R_Shadow_Price", value, { Position = s2(L.shadow[1], L.shadow[2]), Size = s2(L.price[3], L.price[4]) })
	local price = label(inner, "Price", value, { Position = s2(L.price[1], L.price[2]), Size = s2(L.price[3], L.price[4]) })
	make("UIStroke", { Name = "UIStroke", Thickness = L.stroke }, price)
	return buy
end
local function frameIn(parent, name, order)
	return make("Frame", { Name = name, Visible = false, LayoutOrder = order, Size = s2(1, 1) }, parent)
end
local gamepasses = make("Frame", { Name = "GamepassesSection", Size = s2(1, 0) }, content)
local gpGrid = make("Frame", { Name = "Grid" }, gamepasses)
local gpCard = frameIn(gpGrid, "Template", 1)
label(gpCard, "ItemName", "AUTO COLLECT")
label(gpCard, "Effect", "FOREVER")
make("ImageLabel", { Name = "Icon", Image = "rbxassetid://1" }, gpCard)
buyButton(gpCard, "99", V38) -- v26 : carte pas encore mise en page au clonage (AbsoluteSize à 0, posée plus bas)
local boosts = make("Frame", { Name = "BoostsSection", Size = s2(1, 0) }, content)
local bGrid = make("Frame", { Name = "Grid" }, boosts)
local bCard = frameIn(bGrid, "Template", 1)
bCard:SetAttribute("Src", "Boosts")
label(bCard, "ItemName", "SAMPLE")
label(bCard, "Effect", "SAMPLE")
make("ImageLabel", { Name = "Icon", Image = "rbxassetid://1" }, bCard)
buyButton(bCard, "79", true)
if V38 then -- comme la vraie v38 : une carte à elle pour l'offre ; sans carte, une offre n'est pas montrée (Clément 24/12)
	local card = frameIn(bGrid, "Template_SleepGuards", 2)
	label(card, "ItemName", "GUARDS + POLICE")
	label(card, "Effect", "SLEEP 60S")
	make("ImageLabel", { Name = "Icon", Image = "rbxassetid://1" }, card)
	buyButton(card, "79", true)
	local cash = v2El(V2, "CashSection").Grid
	local pack = cash.Template:Clone()
	pack.Name, pack.Visible = "Template_Cash10", false
	pack.Parent = cash
end
if not V38 then
	for _, name in { "Template_Cash", "Template_Speed" } do
		local card = frameIn(bGrid, name, 1)
		label(card, "ItemName", "SAMPLE")
		buyButton(card, "19", true)
	end
end
-- ShieldSection de Clément (v2916) : Template (copie de la 1 h), un modèle et un exemple par durée.
local shield, sGrid
local SHIELD = {
	{ Key = "BaseShield1h", Text = "1 HOUR", Price = "19", Id = 9101, X = { 0.4833, 0.1897 } },
	{ Key = "BaseShield24h", Text = "24 HOURS", Price = "59", Id = 9102, X = { 0.4551, 0.1615 } },
	{ Key = "BaseShield72h", Text = "72 HOURS", Price = "119", Id = 9103, X = { 0.4293, 0.1357 } },
}
if V38 then
	shield = make("Frame", { Name = "ShieldSection", Size = s2(1, 0), Visible = false, LayoutOrder = 75 }, content)
	make("UIAspectRatioConstraint", { Name = "UIAspectRatioConstraint", AspectRatio = 1.8782894611358643 }, shield)
	label(shield, "Subtitle", "NOBODY CAN ROB YOUR SHOP", { Position = s2(0.1051, 0.1875), Size = s2(0.7898, 0.0647) })
	sGrid = make("Frame", { Name = "Grid", Position = s2(0.0385, 0.2895), Size = s2(0.9229, 0.7105) }, shield)
	make("UIGridLayout", { Name = "UIGridLayout", CellSize = s2(0.3218, 1), CellPadding = s2(0.0173, 0), FillDirectionMaxCells = 3 }, sGrid)
	local function shieldCard(name, row, order, visible)
		local card = frameIn(sGrid, name, order)
		card.Visible = visible
		card:SetAttribute("Src", name)
		make("ImageLabel", { Name = "Backdrop", Image = "rbxassetid://" .. row.Key }, card)
		label(card, "F2R_Shadow_Duration", row.Text)
		label(card, "Duration", row.Text)
		if row.Key == "BaseShield72h" then
			label(make("Frame", { Name = "BestValue" }, card), "Label", "BEST VALUE")
		end
		local buy = buyButton(card, row.Price, true)
		buy.Position, buy.Size = s2(0.3479, 0.75), s2(0.5932, 0.2037)
		buy.Content.Price.Position, buy.Content.RobuxIcon.Position = s2(row.X[1], 0.1728), s2(row.X[2], 0.1439)
		local gift = make("TextButton", { Name = "GiftButton", Text = "", Visible = true }, card)
		make("ImageLabel", { Name = "GiftIcon" }, gift)
	end
	shieldCard("Template", SHIELD[1], 1, false)
	for index, row in SHIELD do
		if not (PASS == "partiel" and row.Key == "BaseShield24h") then
			shieldCard(`Template_{row.Key}`, row, index, false)
		end
		shieldCard(`Preview_{row.Key}`, row, index, true)
	end
end
moduleScript(CONTROLLERS:FindFirstChild("UI"), "UiMatch", "client/Controllers/UI/UiMatch.luau")
layoutV2(V2)

-- Deux échelles (Ids PROD de Config/Monetization), prix lus chez Roblox : à elles deux, tous les prix de la Config et au-dessus.
local LADDERS = {
	{ { "DoubleCash", 2098559046 }, { "CashTier4", 2122408070 }, { "CashTier8", 2121100330 }, { "CashTier16", 2121910179 }, { "CashTier32", 2130740395 }, { "CashTier64", 2129846397 } },
	{ { "DoubleSpeed", 2101984255 }, { "DoubleTraining", 2099849032 }, { "TrainingTier8", 2109367253 }, { "TrainingTier16", 2108941461 }, { "TrainingTier32", 2109745236 }, { "TrainingTier64", 2108738091 } },
}
local PRICES = if V38
	then { { 19, 49, 99, 199, 399, 799 }, { 29, 59, 119, 249, 499, 1299 } }
	else { { 19, 30, 69, 149, 299, 799 }, { 79, 179, 349, 699, 899, 999 } }
for l, ladder in LADDERS do
	for rung, row in ladder do
		MARKET.info[row[2]] = { PriceInRobux = PRICES[l][rung] }
	end
end
for index, price in { 19, 59, 119 } do
	MARKET.info[9100 + index] = { PriceInRobux = price }
end
P1:SetAttribute("Income", 100)
P1:SetAttribute("PaidRandomItems", "allowed")
startClient()

local function settle()
	flush()
	advance(1.2)
	flush()
	advance(1.2)
end
local function near(a, b, by) return math.abs(a - b) <= (by or 1e-6) end
local function el(key, name)
	local c = v2Card(V2, key)
	return c and c:FindFirstChild(name, true)
end

section(`D0 le bouclier se vend au DEV ({PASS})`)
check(SS_REPO.shopDev == "true" and SS_REPO.dev == "crees", `vente au DEV, trois produits créés ({SS_REPO.shopDev}, {SS_REPO.dev})`)
check(SS_REPO.prod == "zero" or SS_REPO.prod == "crees", `PROD : trois Ids à 0, ou trois Ids créés ({SS_REPO.prod})`)

click(hudButton(HUD, "RobuxShopButton"))
section(`O1 ouverture ({PASS})`)
flush()
advance(0.3) -- la mesure rend la main 0,1 s ; prochaine mise à jour des cartes 1 s après l'ouverture
if V38 and CENTER then
	check(el("DoubleCash", "Price").Text == "19" and not near(el("DoubleCash", "RobuxIcon").Position.X.Scale, LOOK.icon[1]), "×2 Cash placée dès que la largeur du prix est connue")
end
settle()
check(V2.Enabled == true, "boutique ouverte")
check(#MARKET.prompts == 0, "aucune fenêtre d'achat sans clic")

section(`S1 cartes du bouclier ({PASS})`)
local ONSALE = PASS ~= "eteint" and PASS ~= "id0"
if V38 then
	check(shield.Visible == ONSALE, `ShieldSection {if ONSALE then "montrée" else "cachée"} ({tostring(shield.Visible)})`)
	for _, child in sGrid:GetChildren() do
		check(string.sub(child.Name, 1, 8) ~= "Preview_", `pas d'exemple laissé ({child.Name})`)
		if string.sub(child.Name, 1, 8) == "Template" then
			check(child.Visible == false, `{child.Name} reste caché`)
		end
	end
end
for index, row in SHIELD do
	local shown = ONSALE and not (PASS == "partiel" and row.Key == "BaseShield24h")
	local c = v2Card(V2, row.Key)
	check((c ~= nil) == shown, `{row.Key} {if shown then "montré" else "absent partout"}`)
	if c and V38 then
		check(c.Parent == sGrid and c.Visible, `{row.Key} dans ShieldSection.Grid`)
		check(c:GetAttribute("Src") == `Template_{row.Key}`, `{row.Key} : copie de son modèle ({tostring(c:GetAttribute("Src"))})`)
		check(el(row.Key, "Duration").Text == row.Text and el(row.Key, "F2R_Shadow_Duration").Text == row.Text, `{row.Key} : Duration de Clément « {el(row.Key, "Duration").Text} »`)
		check(el(row.Key, "Backdrop").Image == "rbxassetid://" .. row.Key, `{row.Key} : image de Clément gardée`)
		check(el(row.Key, "GiftButton").Visible == false, `{row.Key} : bouton cadeau caché (pas d'offre cadeau)`)
		check(near(el(row.Key, "Price").Position.X.Scale, row.X[1]) and near(el(row.Key, "RobuxIcon").Position.X.Scale, row.X[2]), `{row.Key} : prix et icône aux places de Clément`)
	elseif c then
		check(c.Parent == bGrid and c:GetAttribute("Src") == "Boosts", `{row.Key} dans BoostsSection, comme avant`)
	end
	if c then
		check(el(row.Key, "Price").Text == row.Price, `{row.Key} : prix lu chez Roblox ({el(row.Key, "Price").Text})`)
		local before = #MARKET.prompts
		click(el(row.Key, "BuyButton"))
		advance(0.2)
		local last = MARKET.prompts[#MARKET.prompts]
		check(#MARKET.prompts == before + 1 and last.id == row.Id, `{row.Key} : une fenêtre, produit {row.Id} ({if last then last.id else "aucune"})`)
	end
end
if ONSALE and PASS ~= "partiel" and V38 then
	check(v2Card(V2, "BaseShield1h").LayoutOrder < v2Card(V2, "BaseShield24h").LayoutOrder and v2Card(V2, "BaseShield24h").LayoutOrder < v2Card(V2, "BaseShield72h").LayoutOrder, "ordre 1 h, 24 h, 72 h")
	check(near(shield.UIAspectRatioConstraint.AspectRatio, 1.8782894611, 1e-4) and near(sGrid.Size.Y.Scale, 0.7105), "hauteurs de Clément gardées (une rangée)")
end
-- Défilement (précision de Clément, 23/12) : la hauteur de la liste suit la section montrée.
-- Sans elle, 3,02 largeurs (24/12 : un seul pack d'argent et aucun pack de Speed, les offres sans carte ne s'affichent plus ; 4,22
-- avant) ; avec elle, 1 / 1,8783 de plus (sa hauteur) et 0,04 (l'écart du banc entre deux blocs) : 3,5924.
if V38 then
	local tall = 1 / v2El(V2, "Content").UIAspectRatioConstraint.AspectRatio
	check(near(tall, if ONSALE then 3.5924 else 3.02, 1e-3), `hauteur de la liste {tall}`)
end
-- Attente changée exprès (Clément, 23 et 24/12 : « Oui, retire-le ») : la v38 n'a pas de carte Lock 10 min, bouclier en vente ou non.
check((v2Card(V2, "Lock10") ~= nil) == (not ONSALE and not V38), "Lock 10 min retiré")
local boostKeys = 0
for _, child in bGrid:GetChildren() do
	if string.sub(child.Name, 1, 16) == "Offer_BaseShield" then
		boostKeys += 1
	end
end
check(boostKeys == (if V38 then 0 else 3), `BoostsSection : {boostKeys} carte(s) du bouclier`)

-- Prix des cartes à paliers. Rendu recalculé en px pour chaque largeur d'écran, depuis les places écrites et les largeurs de
-- chiffres relevées : ce que le joueur voit, sans la formule du code.
local L = LOOK
local ICON_RATIO = L.icon[3] / L.icon[4]
local function measure(key, text, width)
	local price, shadow, icon = el(key, "Price"), el(key, "F2R_Shadow_Price"), el(key, "RobuxIcon")
	local height = width * L.area.Y / L.area.X
	local size = price.Size.Y.Scale * height -- TextScaled : la hauteur du cadre
	local ink = SS_WIDTHS[text] / 100 * size
	local left = (icon.Position.X.Scale - L.over * icon.Size.X.Scale) * width
	local right = width - (math.max(price.Position.X.Scale, shadow.Position.X.Scale) * width + ink + L.stroke * size)
	return left, right, ink, price.Size.X.Scale * width, size
end
local function checkPrice(key, text)
	local price, shadow, icon, buy = el(key, "Price"), el(key, "F2R_Shadow_Price"), el(key, "RobuxIcon"), el(key, "BuyButton")
	check(price ~= nil and price.Text == text and shadow.Text == text, `{key} : « {if price then price.Text else "?"} »`)
	check(near(buy.Position.X.Scale, L.buttonAt[1]) and near(buy.Position.Y.Scale, L.buttonAt[2]) and near(buy.Size.X.Scale, L.buttonSize[1]) and near(buy.Size.Y.Scale, L.buttonSize[2]), `{key} : BuyButton pas touché`)
	if not CENTER then
		check(near(price.Position.X.Scale, L.price[1]) and near(price.Size.X.Scale, L.price[3]) and near(icon.Position.X.Scale, L.icon[1]), `{key} {text} : places de la maquette`)
		return
	end
	for _, width in L.widths do
		local left, right, ink, box = measure(key, text, width)
		check(left >= 6 and right >= 6, string.format("%s %s, bouton de %.0f px : %.1f px à gauche, %.1f px à droite", key, text, width, left, right))
		check(near(left, right, 1), string.format("%s %s, bouton de %.0f px : centrés ensemble (%.1f / %.1f)", key, text, width, left, right))
		check(box > ink * 1.05, string.format("%s %s : le cadre du prix (%.0f px) ne réduit pas le chiffre (%.0f px)", key, text, box, ink))
	end
	check(near(icon.Size.X.Scale / icon.Size.Y.Scale, ICON_RATIO, 1e-4), `{key} {text} : icône pas déformée`)
	check(near(price.Position.Y.Scale + price.Size.Y.Scale / 2, L.price[2] + L.price[4] / 2, 1e-4) and near(icon.Position.Y.Scale + icon.Size.Y.Scale / 2, L.icon[2] + L.icon[4] / 2, 1e-4), `{key} {text} : hauteurs du milieu gardées`)
	check(near(price.Size.Y.Scale / L.price[4], icon.Size.X.Scale / L.icon[3], 1e-4) and price.Size.Y.Scale <= L.price[4] + 1e-6, `{key} {text} : icône et chiffre réduits du même facteur, jamais grossis`)
	check(near(shadow.Position.X.Scale - price.Position.X.Scale, (L.shadow[1] - L.price[1]) * price.Size.Y.Scale / L.price[4], 1e-4) and near(shadow.Size.X.Scale, price.Size.X.Scale), `{key} {text} : l'ombre suit`)
end

-- v26 : la carte reçoit sa taille après sa pose (mise en page) ; avant, places de la maquette.
local function layCard(key)
	local inner = el(key, "Content")
	if inner.AbsoluteSize.X == 0 then
		if CENTER then
			check(near(el(key, "Price").Position.X.Scale, L.price[1]), `{key} : pas placé avant sa mise en page`)
		end
		inner.AbsoluteSize = L.area
		flush()
	end
end
section(`P1 prix de chaque palier ({PASS})`)
for l, ladder in LADDERS do
	for rung, row in ladder do
		local key, text = row[1], tostring(PRICES[l][rung])
		settle()
		if v2Card(V2, key) == nil then
			check(false, `{key} : carte absente`)
			continue
		end
		layCard(key)
		checkPrice(key, text)
		P1:SetAttribute("Pass" .. key, true)
	end
end
section(`P2 dernier palier possédé, puis texte sans chiffre ({PASS})`)
settle()
for _, key in { "CashTier64", "TrainingTier64" } do
	local price, icon = el(key, "Price"), el(key, "RobuxIcon")
	check(price.Text == "MAX" and icon.Visible == false, `{key} : MAX, sans icône`)
	check(near(price.Position.X.Scale, L.price[1]) and near(price.Size.X.Scale, L.price[3]) and near(price.Size.Y.Scale, L.price[4]) and near(icon.Position.X.Scale, L.icon[1]) and near(icon.Size.X.Scale, L.icon[3]), `{key} : MAX aux places de Clément`)
end
for text, count in SS_MEASURES do
	check(count == 1, `{text} mesuré une seule fois ({count})`)
end
check((next(SS_MEASURES) ~= nil) == CENTER, "mesures seulement interrupteur allumé")
-- Écran v26 : une carte hors échelle garde ses places, quel que soit son prix (v38 : sur Template, elle est centrée, banc boutiquev38).
local fast = el("FastOpen", "Price")
check(V38 or fast ~= nil and near(fast.Position.X.Scale, L.price[1]) and near(fast.Size.X.Scale, L.price[3]), "carte hors échelle : places de Clément")

summary(`shopshield {PASS}`)
