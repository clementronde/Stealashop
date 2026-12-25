--!nocheck
---------------------------------------------------------------- catalogue950, partie boutique (L-950, Cantin 17/12 tard)
-- Vrai RobuxShopController sur le faux Roblox d'a39, écran v26 comme boutique1412 (aucune carte Preview_*, BoostsSection.Grid
-- avec Template, Template_Cash, Template_Speed, Template_OpenNow), plus les modèles de Clément hors de l'écran, posés ici comme
-- dans le DEV : ReplicatedStorage.UI_Gamepasses_v26.Template_DoubleLuck (Shadow + Card : ItemName, Effect, BuyButton.Content.Price,
-- GiftButton, Owned) et ReplicatedStorage.UI_ServerBoosts_v26.Template_ServerLuck / _ServerCash / _ServerSpeed (Shadow + Card :
-- TitleMult, Title, GainFrom, GainArrow, Gain, Effect, BuyButton.Content.Price, GiftButton), racines masquées, textes d'exemple
-- de la maquette (« DOUBLE », « 1x », « 2x », « 30 MINUTES »). Chaque modèle porte l'attribut Src (son nom).
-- Passe C950_PASS : « on » (Ids de banc), « off » (coupé), « id0 » (allumé, Ids à 0 comme le dépôt), « max » (on, avec les
-- cartes v8.6 : Features.RobuxTierCardsV86). Attentes en littéraux.
local PASS = C950_PASS
local ON = PASS ~= "off"
local IDS = PASS ~= "id0"
-- « max » : comme « on », avec Features.RobuxTierCardsV86 allumé (règle MAX de Clément écrite sur la carte du dernier palier).
local V86 = PASS == "max"
local HUD = buildHud(PLAYER_GUI)
local V2 = buildRobuxShopV2(PLAYER_GUI)
local function shadowed(parent, class, name, text)
	make(class, { Name = "F2R_Shadow_" .. name, Text = text }, parent)
	return make(class, { Name = name, Text = text }, parent)
end
local function buyButton(parent)
	local buy = make("TextButton", { Name = "BuyButton", Text = "" }, parent)
	local content = make("Frame", { Name = "Content" }, buy)
	make("ImageLabel", { Name = "RobuxIcon" }, content)
	shadowed(content, "TextLabel", "Price", "")
	return buy
end
local function card26(parent, name)
	local frame = make("Frame", { Name = name, Visible = false, Size = UDim2.fromScale(1, 1) }, parent)
	frame:SetAttribute("Src", name)
	make("ImageLabel", { Name = "Icon", Image = "rbxassetid://1" }, frame)
	make("TextLabel", { Name = "ItemName", Text = "Sample" }, frame)
	make("TextLabel", { Name = "Effect", Text = "Sample effect" }, frame)
	make("TextButton", { Name = "GiftButton", Text = "", Visible = true }, frame)
	buyButton(frame)
	return frame
end
local function grid26(section, gridName, templates)
	local grid = make("Frame", { Name = gridName }, section)
	for _, name in templates do
		card26(grid, name)
	end
	return grid
end
v2El(V2, "Tabs"):Destroy()
local content = v2El(V2, "Content")
for _, name in { "GamepassesSection", "BoostsSection", "CashSection" } do
	v2El(V2, name):Destroy()
end
grid26(make("Frame", { Name = "GamepassesSection", Size = UDim2.fromScale(1, 0) }, content), "Grid", { "Template" })
grid26(make("Frame", { Name = "BoostsSection", Size = UDim2.fromScale(1, 0) }, content), "Grid", { "Template", "Template_Cash", "Template_Speed", "Template_OpenNow" })
local cashSection = make("Frame", { Name = "CashSection", Size = UDim2.fromScale(1, 0) }, content)
grid26(cashSection, "Grid", { "Template" })
grid26(cashSection, "GridLarge", { "Template" })
grid26(cashSection, "GridWide", { "Template" })
local speedSection = make("Frame", { Name = "SpeedSection", Size = UDim2.fromScale(1, 0) }, content)
grid26(speedSection, "Grid", { "Template" })
grid26(speedSection, "GridLarge", { "Template" })
V2_OFFSETS.SpeedSection = 1900
layoutV2(V2)

-- Modèles de Clément hors de l'écran (DEV v2719, v2720, v2727).
local function outside(folderName, name, build)
	local folder = ReplicatedStorage:FindFirstChild(folderName) or make("Folder", { Name = folderName }, ReplicatedStorage)
	local root = make("Frame", { Name = name, Visible = false, Size = UDim2.fromScale(1, 1) }, folder)
	root:SetAttribute("Src", name)
	make("Frame", { Name = "Shadow" }, root)
	local card = make("Frame", { Name = "Card" }, root)
	make("ImageLabel", { Name = "Icon", Image = "rbxassetid://" .. name }, card)
	make("ImageLabel", { Name = "Watermark", Image = "rbxassetid://wm" .. name }, card)
	build(card)
	make("Frame", { Name = "F2R_Shadow_GiftButton", Visible = true }, card)
	make("TextButton", { Name = "GiftButton", Text = "", Visible = true }, card)
	buyButton(card)
	return root
end
outside("UI_Gamepasses_v26", "Template_DoubleLuck", function(card)
	shadowed(card, "TextLabel", "ItemName", "Double Luck")
	shadowed(card, "TextLabel", "Effect", "Sample")
	local owned = make("Frame", { Name = "Owned", Visible = false }, card)
	make("TextLabel", { Name = "OwnedLabel", Text = "OWNED" }, owned)
end)
for _, name in { "Template_ServerLuck", "Template_ServerCash", "Template_ServerSpeed" } do
	outside("UI_ServerBoosts_v26", name, function(card)
		shadowed(card, "TextLabel", "TitleMult", "DOUBLE")
		shadowed(card, "TextLabel", "Title", "Server Luck!")
		shadowed(card, "TextLabel", "GainFrom", "1x")
		make("ImageLabel", { Name = "GainArrow", Visible = true }, card)
		shadowed(card, "TextLabel", "Gain", "2x")
		shadowed(card, "TextLabel", "Effect", "30 MINUTES")
	end)
end

moduleScript(CONTROLLERS:FindFirstChild("UI"), "UiMatch", "client/Controllers/UI/UiMatch.luau")
for id, price in { [9402] = 19, [9404] = 49, [9408] = 99, [9416] = 199, [9432] = 399, [9464] = 799, [9500] = 199, [9612] = 19, [9614] = 49, [9618] = 99, [9622] = 19, [9624] = 49, [9628] = 99 } do
	MARKET.info[id] = { PriceInRobux = price }
end
P1:SetAttribute("Income", 100)
P1:SetAttribute("PaidRandomItems", "allowed")
for _, key in { "DoubleLuck", "LuckTier4", "LuckTier8", "LuckTier16", "LuckTier32", "LuckTier64" } do -- 25/12 : Roblox a répondu pour l'échelle
	P1:SetAttribute("PassKnown" .. key, true)
end
startClient()
click(hudButton(HUD, "RobuxShopButton"))
advance(0.5)
flush()
advance(1.2)
check(V2.Enabled == true, "écran v26 ouvert")

local function card(key)
	return v2Card(V2, key)
end
local function where(key)
	local c = card(key)
	return if c then `{c.Parent.Parent.Name}.{c.Parent.Name}/{c:GetAttribute("Src")}` else "absente"
end
local function el(key, name)
	local c = card(key)
	return c and c:FindFirstChild(name, true)
end
local function text(key, name)
	local e = el(key, name)
	return if e then e.Text else "?"
end
local function vis(key, name)
	local e = el(key, name)
	return if e then tostring(e.Visible) else "absent"
end
local function refresh()
	advance(1.3)
	flush()
	advance(0.2)
end
local function promptCount(kind, id)
	local n = 0
	for _, e in MARKET.prompts do
		if e.kind == kind and e.id == id then
			n += 1
		end
	end
	return n
end
local function fires(key)
	local n = 0
	for _, e in NET_FIRES do
		if e.name == "PromptServerLuck" and e.args[1] == key then
			n += 1
		end
	end
	return n
end
local function buy(key)
	click(el(key, "BuyButton"))
	advance(0.2)
end
refresh()

---------------------------------------------------------------- B1 gamepass ×2 Luck
-- Régressions attrapées : carte dans le mauvais modèle ou la mauvaise grille ; textes d'exemple laissés ; ombres F2R pas
-- suivies ; image du modèle remplacée ; GiftButton montré ; achat possible avec un Id 0 ou pour un compte restreint ; Owned
-- pas montré une fois possédé ; carte montrée interrupteur coupé.
section(`B1 gamepass ×2 Luck ({PASS})`)
if ON then
	check(where("DoubleLuck") == "GamepassesSection.Grid/Template_DoubleLuck", `carte dans GamepassesSection.Grid, modèle de Clément ({where("DoubleLuck")})`)
	check(card("DoubleLuck") ~= nil and card("DoubleLuck").Visible == true, "carte montrée (le modèle est masqué)")
	check(text("DoubleLuck", "ItemName") == "×2 Luck" and text("DoubleLuck", "F2R_Shadow_ItemName") == "×2 Luck", `ItemName et son ombre : « {text("DoubleLuck", "ItemName")} », « {text("DoubleLuck", "F2R_Shadow_ItemName")} »`)
	-- Texte de LuckP3 (Cantin 18/12 : le gamepass joue sur les rayons, la roue et la caisse, et s'additionne).
	check(text("DoubleLuck", "Effect") == "×2 Luck: shelf boxes, wheel & crate, forever · adds up" and text("DoubleLuck", "F2R_Shadow_Effect") == "×2 Luck: shelf boxes, wheel & crate, forever · adds up", `Effect et son ombre : « {text("DoubleLuck", "Effect")} »`)
	local price = if IDS then "199" else "Soon"
	check(text("DoubleLuck", "Price") == price and text("DoubleLuck", "F2R_Shadow_Price") == price, `Price et son ombre : « {text("DoubleLuck", "Price")} » (attendu « {price} »)`)
	check(el("DoubleLuck", "Icon").Image == "rbxassetid://Template_DoubleLuck" and el("DoubleLuck", "Watermark").Image == "rbxassetid://wmTemplate_DoubleLuck", "image et filigrane du modèle gardés")
	check(vis("DoubleLuck", "GiftButton") == "false" and vis("DoubleLuck", "F2R_Shadow_GiftButton") == "false", "GiftButton et son ombre cachés")
	check(vis("DoubleLuck", "Owned") == "false" and vis("DoubleLuck", "BuyButton") == "true", "pas possédé : BuyButton montré, Owned caché")
	local model = ReplicatedStorage.UI_Gamepasses_v26.Template_DoubleLuck
	check(model.Visible == false and model.Parent.Name == "UI_Gamepasses_v26" and model:FindFirstChild("ItemName", true).Text == "Double Luck", "le modèle de Clément n'est ni déplacé ni réécrit")
	-- Compte restreint : aucune fenêtre.
	P1:SetAttribute("PaidRandomItems", "restricted")
	buy("DoubleLuck")
	check(promptCount("GamePass", 9500) == 0, "compte restreint : aucune fenêtre d'achat")
	P1:SetAttribute("PaidRandomItems", "allowed")
	refresh()
	advance(2.5)
	buy("DoubleLuck")
	check(promptCount("GamePass", 9500) == (if IDS then 1 else 0), `clic : {promptCount("GamePass", 9500)} fenêtre(s) d'achat du gamepass (attendu {if IDS then 1 else 0})`)
	check(promptCount("GamePass", 0) == 0 and promptCount("Product", 0) == 0, "jamais de fenêtre d'achat de l'Id 0")
	-- Possédé : Owned à la place du bouton.
	P1:SetAttribute("PassDoubleLuck", true)
	refresh()
	check(vis("DoubleLuck", "Owned") == "true" and vis("DoubleLuck", "BuyButton") == "false", `possédé : Owned {vis("DoubleLuck", "Owned")}, BuyButton {vis("DoubleLuck", "BuyButton")}`)
	check(text("DoubleLuck", "OwnedLabel") == "OWNED", "texte d'Owned de Clément gardé")
else
	check(card("DoubleLuck") == nil, "coupé : aucune carte ×2 Luck")
end

---------------------------------------------------------------- B2 échelle Cash
-- Régressions attrapées : carte qui saute un palier ; ×32 ou ×64 montré coupé ; pas de MAX au dernier ; achat du dernier
-- palier possédé ; achat avec un Id 0.
section(`B2 échelle Cash ({PASS})`)
check(card("DoubleCash") ~= nil and card("CashTier32") == nil and card("CashTier64") == nil, "sans palier : carte ×2 Cash seule")
for _, key in { "DoubleCash", "CashTier4", "CashTier8", "CashTier16" } do
	P1:SetAttribute("Pass" .. key, true)
end
refresh()
if ON then
	check(card("CashTier32") ~= nil and card("CashTier16") == nil and card("CashTier64") == nil, "×16 possédé : la carte avance à ×32")
	check(text("CashTier32", "ItemName") == "×32 Cash", `nom « {text("CashTier32", "ItemName")} »`)
	check(text("CashTier32", "Price") == (if IDS then "399" else "Soon"), `prix « {text("CashTier32", "Price")} »`)
	buy("CashTier32")
	check(promptCount("GamePass", 9432) == (if IDS then 1 else 0), `clic ×32 : {promptCount("GamePass", 9432)} fenêtre(s)`)
	P1:SetAttribute("PassCashTier32", true)
	refresh()
	check(card("CashTier64") ~= nil and card("CashTier32") == nil, "×32 possédé : la carte avance à ×64")
	check(text("CashTier64", "ItemName") == "×64 Cash" and text("CashTier64", "Price") == (if IDS then "799" else "Soon"), `×64 Cash : « {text("CashTier64", "ItemName")} », « {text("CashTier64", "Price")} »`)
	P1:SetAttribute("PassCashTier64", true)
	refresh()
	if V86 then
		check(card("CashTier64") ~= nil and text("CashTier64", "Price") == "MAX" and vis("CashTier64", "BuyButton") == "true", `×64 possédé, cartes v8.6 : MAX (« {text("CashTier64", "Price")} »)`)
	else
		check(card("CashTier64") ~= nil and vis("CashTier64", "BuyButton") == "false", `×64 possédé : carte gardée, bouton d'achat caché ({vis("CashTier64", "BuyButton")})`)
	end
	buy("CashTier64")
	check(promptCount("GamePass", 9464) == 0, "MAX : aucun achat")
else
	check(card("CashTier16") ~= nil and card("CashTier32") == nil and card("CashTier64") == nil, "coupé : l'échelle finit à ×16")
	check(vis("CashTier16", "BuyButton") == "false", `coupé : ×16 possédé = dernier palier, bouton d'achat caché ({vis("CashTier16", "BuyButton")})`)
end
check(promptCount("GamePass", 0) == 0, "jamais de fenêtre d'achat du gamepass 0")

---------------------------------------------------------------- B3 Server Cash, Server Speed, Server Luck
-- Régressions attrapées : carte dans le Template générique ; textes d'exemple laissés (« DOUBLE », « 1x → 2x » pour un ×4) ;
-- trois cartes au lieu d'une ; ×4 acheté sans passer par le serveur ; achat avec un Id 0 ; cartes montrées coupé ; GiftButton.
section(`B3 boosts du serveur ({PASS})`)
if ON then
	check(where("ServerCash2") == "BoostsSection.Grid/Template_ServerCash" and where("ServerSpeed2") == "BoostsSection.Grid/Template_ServerSpeed", `modèles : {where("ServerCash2")}, {where("ServerSpeed2")}`)
	check(where("ServerLuck2") == "BoostsSection.Grid/Template_ServerLuck", `Server Luck dans son modèle : {where("ServerLuck2")}`)
	check(card("ServerCash4") == nil and card("ServerCash8") == nil and card("ServerSpeed4") == nil and card("ServerSpeed8") == nil, "une seule carte par famille (palier suivant)")
	check(text("ServerCash2", "TitleMult") == "DOUBLE" and text("ServerCash2", "Title") == "Server Cash!" and text("ServerCash2", "GainFrom") == "1x" and text("ServerCash2", "Gain") == "2x", `Server Cash ×2 : « {text("ServerCash2", "TitleMult")} {text("ServerCash2", "Title")} {text("ServerCash2", "GainFrom")} → {text("ServerCash2", "Gain")} »`)
	check(text("ServerSpeed2", "Title") == "Server Speed!" and text("ServerSpeed2", "F2R_Shadow_Title") == "Server Speed!", `Server Speed : Title et son ombre « {text("ServerSpeed2", "Title")} »`)
	check(text("ServerLuck2", "Title") == "Server Luck!" and text("ServerLuck2", "TitleMult") == "DOUBLE", `Server Luck : « {text("ServerLuck2", "TitleMult")} {text("ServerLuck2", "Title")} »`)
	check(text("ServerCash2", "Effect") == "WHOLE SERVER · 30 MIN", `Effect « {text("ServerCash2", "Effect")} »`)
	local price = if IDS then "19" else "Soon"
	check(text("ServerCash2", "Price") == price and text("ServerSpeed2", "Price") == price, `prix : « {text("ServerCash2", "Price")} », « {text("ServerSpeed2", "Price")} » (attendu « {price} »)`)
	check(vis("ServerCash2", "GiftButton") == "false" and vis("ServerCash2", "F2R_Shadow_GiftButton") == "false" and vis("ServerSpeed2", "GiftButton") == "false", "GiftButton caché")
	check(el("ServerCash2", "Icon").Image == "rbxassetid://Template_ServerCash", "visuel du modèle gardé")
	buy("ServerCash2")
	check(promptCount("Product", 9612) == (if IDS then 1 else 0), `clic ×2 Server Cash : {promptCount("Product", 9612)} fenêtre(s) (attendu {if IDS then 1 else 0})`)
	check(promptCount("Product", 0) == 0, "jamais de fenêtre d'achat du produit 0")
	-- Un ×2 tourne : la carte passe à ×4, achetée par le serveur.
	Workspace:SetAttribute("ServerCash", 2)
	refresh()
	check(card("ServerCash4") ~= nil and card("ServerCash2") == nil and card("ServerCash8") == nil, "×2 en cours : la carte avance à ×4")
	check(text("ServerCash4", "TitleMult") == "×4" and text("ServerCash4", "GainFrom") == "2x" and text("ServerCash4", "Gain") == "4x" and vis("ServerCash4", "GainArrow") == "true", `×4 : « {text("ServerCash4", "TitleMult")} », {text("ServerCash4", "GainFrom")} → {text("ServerCash4", "Gain")}`)
	check(card("ServerSpeed2") ~= nil and card("ServerSpeed4") == nil, "Server Speed pas touché par un Server Cash en cours")
	buy("ServerCash4")
	if IDS then
		check(fires("ServerCash4") == 1 and promptCount("Product", 9614) == 0, `clic ×4 : demandé au serveur (remote {fires("ServerCash4")}, fenêtre directe {promptCount("Product", 9614)})`)
	else
		check(fires("ServerCash4") == 0 and promptCount("Product", 9614) == 0, "Id 0 : ni remote ni fenêtre pour le ×4")
	end
	Workspace:SetAttribute("ServerCash", 8)
	refresh()
	check(card("ServerCash8") ~= nil and card("ServerCash4") == nil, "×8 en cours : carte ×8 (se rachète pour prolonger)")
	check(text("ServerCash8", "TitleMult") == "×8" and vis("ServerCash8", "GainFrom") == "false" and vis("ServerCash8", "GainArrow") == "false", "×8 en cours : pas de « 8x → 8x »")
	Workspace:SetAttribute("ServerCash", nil)
	refresh()
	check(card("ServerCash2") ~= nil and card("ServerCash8") == nil, "fin du boost : retour à la carte ×2")
else
	for _, key in { "ServerCash2", "ServerCash4", "ServerCash8", "ServerSpeed2", "ServerSpeed4", "ServerSpeed8" } do
		check(card(key) == nil, `coupé : aucune carte {key}`)
	end
	check(where("ServerLuck2") == "BoostsSection.Grid/Template", `coupé : Server Luck dans le Template, comme avant ({where("ServerLuck2")})`)
end

---------------------------------------------------------------- B4 pastilles
-- Régressions attrapées : pas de pastille pour un boost du serveur en cours ; pastille sans boost ; mauvais facteur ; pastille
-- d'un boost fini.
section(`B4 pastilles ({PASS})`)
do
	local module = moduleScript(CONTROLLERS, "EventPillsController", "client/Controllers/EventPillsController.luau")
	local ok, Pills = pcall(requireModule, module, "client")
	check(ok and type(Pills) == "table" and type(Pills.Collect) == "function", `EventPillsController chargé ({tostring(Pills)})`)
	if ok and type(Pills) == "table" then
		local t = 10000
		local function keys()
			local out = {}
			for _, entry in Pills.Collect(Workspace, t, true, { Events = true }) do
				if entry.Key == "ServerCash" or entry.Key == "ServerSpeed" then
					table.insert(out, `{entry.Key} {entry.Factor} {entry.Name} {math.floor(entry.Remaining)}`)
				end
			end
			return table.concat(out, " | ")
		end
		check(keys() == "", `sans boost : aucune pastille (« {keys()} »)`)
		Workspace:SetAttribute("ServerCash", 4)
		Workspace:SetAttribute("ServerCashEndsAt", t + 600)
		Workspace:SetAttribute("ServerSpeed", 2)
		Workspace:SetAttribute("ServerSpeedEndsAt", t + 90)
		check(keys() == "ServerCash ×4 SERVER CASH 600 | ServerSpeed ×2 SERVER SPEED 90", `deux boosts en cours : « {keys()} »`)
		t += 100
		check(keys() == "ServerCash ×4 SERVER CASH 500", `Server Speed fini : « {keys()} »`)
		Workspace:SetAttribute("ServerCash", nil)
		Workspace:SetAttribute("ServerCashEndsAt", nil)
		check(keys() == "", "attributs retirés : plus de pastille")
		Workspace:SetAttribute("ServerSpeed", nil)
		Workspace:SetAttribute("ServerSpeedEndsAt", nil)
	end
end

summary(`catalogue950 boutique {PASS}`)
