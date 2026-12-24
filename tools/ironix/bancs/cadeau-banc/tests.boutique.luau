--!nocheck
---------------------------------------------------------------- banc cadeau, partie boutique (Cantin 18/12, Features.RobuxGift)
-- Vrais RobuxShopController et GiftController sur le faux Roblox d'a39, écran v26 refait comme dans catalogue950 (cartes à
-- GiftButton et son ombre F2R_Shadow_GiftButton ; BoostsSection : boutons cachés par Clément, comme dans le DEV du 18/12),
-- faux Net du client (pre.boutique.luau de boutique1412 : NET_FIRES). Passe CADEAU_PASS : « on » (Ids de banc 9710 Cash10,
-- 9730 Cash30, 9719 CashX2, 9701 gamepass ×2 Cash ; Cash60 et les autres à 0), « sanspass » (comme on, RobuxGiftPasses coupé),
-- « off » (interrupteur coupé, mêmes Ids), « id0 » (Ids du dépôt). Attentes en littéraux.
local PASS = CADEAU_PASS
local ON = PASS == "on" or PASS == "sanspass"
local RES = PASS == "on" -- gamepasses proposés en cadeau
local HUD = buildHud(PLAYER_GUI)
local V2 = buildRobuxShopV2(PLAYER_GUI)
local function buyButton(parent)
	local buy = make("TextButton", { Name = "BuyButton", Text = "" }, parent)
	-- Places relevées dans la place DEV le 24/12 : les boosts ont le cadeau à 13 % de la carte du bouton d'achat, le reste à 1,3 à 4 %.
	local boost = string.sub(parent.Parent.Parent.Name, 1, 6) == "Boosts"
	buy.Position, buy.Size = if boost then UDim2.fromScale(0.7887, 0.425) else UDim2.fromScale(0.579, 0.6292), if boost then UDim2.fromScale(0.1903, 0.4978) else UDim2.fromScale(0.3816, 0.33)
	buy.AnchorPoint = Vector2.new(0, 0)
	for _, name in { "GiftButton", "F2R_Shadow_GiftButton" } do
		local gift = parent:FindFirstChild(name)
		if gift then
			gift.AnchorPoint = Vector2.new(0, 0)
			gift.Position, gift.Size = if boost then UDim2.fromScale(0.5586, 0.4741) else UDim2.fromScale(0.3882, 0.6292), if boost then UDim2.fromScale(0.0968, 0.5172) else UDim2.fromScale(0.1645, 0.304)
		end
	end
	local content = make("Frame", { Name = "Content" }, buy)
	make("ImageLabel", { Name = "RobuxIcon" }, content)
	make("TextLabel", { Name = "Price", Text = "" }, content)
	return buy
end
local function card26(parent, name, giftVisible)
	local frame = make("Frame", { Name = name, Visible = false, Size = UDim2.fromScale(1, 1) }, parent)
	make("ImageLabel", { Name = "Icon", Image = "rbxassetid://1" }, frame)
	make("TextLabel", { Name = "ItemName", Text = "Sample" }, frame)
	make("TextLabel", { Name = "Effect", Text = "Sample effect" }, frame)
	make("Frame", { Name = "F2R_Shadow_GiftButton", Visible = giftVisible }, frame)
	make("TextButton", { Name = "GiftButton", Text = "", Visible = giftVisible }, frame)
	buyButton(frame)
	return frame
end
local function grid26(section, gridName, templates, giftVisible)
	local grid = make("Frame", { Name = gridName }, section)
	for _, name in templates do
		card26(grid, name, giftVisible)
	end
	return grid
end
v2El(V2, "Tabs"):Destroy()
local content = v2El(V2, "Content")
for _, name in { "GamepassesSection", "BoostsSection", "CashSection" } do
	v2El(V2, name):Destroy()
end
grid26(make("Frame", { Name = "GamepassesSection", Size = UDim2.fromScale(1, 0) }, content), "Grid", { "Template" }, true)
grid26(make("Frame", { Name = "BoostsSection", Size = UDim2.fromScale(1, 0) }, content), "Grid", { "Template", "Template_Cash", "Template_Speed", "Template_OpenNow" }, false)
local cashSection = make("Frame", { Name = "CashSection", Size = UDim2.fromScale(1, 0) }, content)
grid26(cashSection, "Grid", { "Template" }, true)
grid26(cashSection, "GridLarge", { "Template" }, true)
grid26(cashSection, "GridWide", { "Template" }, true)
local speedSection = make("Frame", { Name = "SpeedSection", Size = UDim2.fromScale(1, 0) }, content)
grid26(speedSection, "Grid", { "Template" }, true)
grid26(speedSection, "GridLarge", { "Template" }, true)
V2_OFFSETS.SpeedSection = 1900
layoutV2(V2)

moduleScript(CONTROLLERS:FindFirstChild("UI"), "UiMatch", "client/Controllers/UI/UiMatch.luau")
moduleScript(CONTROLLERS, "GiftController", "client/Controllers/GiftController.luau")
-- Autres joueurs du serveur : Bo (possède ×2 Cash), Cléo, et Ada elle-même (joueur local).
local bo = make("Player", { Name = "Bo", DisplayName = "Bo", UserId = 202 }, Players)
local cleo = make("Player", { Name = "Cleo", DisplayName = "Cleo", UserId = 203 }, Players)
bo:SetAttribute("PassAutoCollect", true)
Players.GetUserThumbnailAsync = Players.GetUserThumbnailAsync or function(_, userId)
	return `rbxthumb://{userId}`, true
end
P1:SetAttribute("Income", 100)
P1:SetAttribute("PaidRandomItems", "allowed")
-- Cantin 23/12 (L-972) : l'écran de choix est celui de Clément, posé dans la place (ici un écran aux noms du contrat) ; passe
-- « sansecran » : pas encore livré ; « incomplet » : livré sans PlayerName ; « sanscroix » : sans CloseButton. Attentes d'avant : tests.boutique.luau.avant-ecran.
do
	local function ecranDeClement(name, displayOrder)
		local screen = make("ScreenGui", { Name = name, ResetOnSpawn = false, DisplayOrder = displayOrder, Enabled = false })
		local root = make("Frame", { Name = "Root" }, screen)
		make("TextLabel", { Name = "Title", Text = "" }, root)
		make("TextButton", { Name = "CloseButton", Text = "Close" }, root)
		make("TextLabel", { Name = "Empty", Text = "No other player on this server", Visible = false }, root)
		local list = make("ScrollingFrame", { Name = "List" }, root)
		local template = make("TextButton", { Name = "Template", Text = "", Visible = false }, list)
		make("ImageLabel", { Name = "Avatar" }, template)
		make("TextLabel", { Name = "PlayerName", Text = "" }, template)
		make("TextLabel", { Name = "Owned", Text = "Already owned", Visible = false }, template)
		return screen
	end
	if CADEAU_PASS ~= "sansecran" then
		local screen = ecranDeClement("UI_GiftPicker", 60)
		if CADEAU_PASS == "sanscroix" then
			screen.Root.CloseButton:Destroy()
		elseif CADEAU_PASS == "incomplet" then
			screen.Root.List.Template.PlayerName:Destroy()
		end
		screen.Parent = PLAYER_GUI
	end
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
local function vis(key, name)
	local c = card(key)
	local e = c and c:FindFirstChild(name, true)
	return if e then tostring(e.Visible) else "absent"
end
local function fires()
	local out = {}
	for _, e in NET_FIRES do
		if e.name == "GiftPrompt" then
			table.insert(out, e)
		end
	end
	return out
end
local function picker()
	return PLAYER_GUI:FindFirstChild("UI_GiftPicker")
end
advance(1.3)
flush()

---------------------------------------------------------------- B1 boutons cadeau
-- Régressions attrapées : bouton cadeau montré sur une offre qu'on ne peut pas offrir (gamepass en Réserve, boost du serveur,
-- offre sans produit cadeau créé) : un bouton qui ne fait rien ; à l'inverse bouton resté caché sur une offre offrable ;
-- interrupteur coupé qui change quoi que ce soit aux boutons de Clément ; ombre du bouton oubliée.
section(`B1 boutons cadeau ({PASS})`)
check(card("Cash10") ~= nil and card("CashX2") ~= nil and card("Cash60") ~= nil and card("DoubleCash") ~= nil, "cartes Cash10, Cash60, CashX2 et ×2 Cash présentes")
if ON then
	check(vis("Cash10", "GiftButton") == "true" and vis("Cash10", "F2R_Shadow_GiftButton") == "true", `Cash10 (produit cadeau créé) : bouton et ombre montrés ({vis("Cash10", "GiftButton")})`)
	check(vis("CashX2", "GiftButton") == "true" and vis("CashX2", "F2R_Shadow_GiftButton") == "true", `CashX2 (bouton caché dans le modèle des boosts) : montré ({vis("CashX2", "GiftButton")})`)
	check(vis("Cash60", "GiftButton") == "false" and vis("Cash60", "F2R_Shadow_GiftButton") == "false", `Cash60 (produit cadeau pas créé) : caché ({vis("Cash60", "GiftButton")})`)
	check(card("AutoCollect") ~= nil and vis("AutoCollect", "GiftButton") == tostring(RES), `Auto Collect (gamepass) : bouton {if RES then "montré" else "caché (RobuxGiftPasses coupé)"} ({vis("AutoCollect", "GiftButton")})`)
	-- Carte d'une échelle (Réserve, Features.RobuxGiftTiers coupé) : jamais de bouton cadeau, produit cadeau créé ou non.
	check(vis("DoubleCash", "GiftButton") == "false", `×2 Cash (carte à paliers, Réserve) : caché ({vis("DoubleCash", "GiftButton")})`)
	check(vis("SpeedX2", "GiftButton") == "false" and vis("Lock10", "GiftButton") ~= "true", "boosts sans produit cadeau créé : cachés")
	for _, key in { "ServerLuck2", "ServerCash2", "ServerSpeed2" } do
		check(card(key) == nil or vis(key, "GiftButton") ~= "true", `{key} : jamais de bouton cadeau`)
	end
else
	-- Coupé (Réserve, réglage du dépôt) : aucun bouton cadeau visible, ceux que la maquette laisse visibles compris (attente
	-- d'avant, « pas touchés » : tests.boutique.luau.avant-reserve) ; id0 : allumé, rien de vendable : tous cachés.
	local expected = "false"
	for _, key in { "Cash10", "Cash60", "DoubleCash", "AutoCollect", "VIP", "CashX2", "Speed10" } do
		if card(key) then
			check(vis(key, "GiftButton") == "false" and vis(key, "F2R_Shadow_GiftButton") == "false", `{key} : bouton cadeau et ombre cachés ({vis(key, "GiftButton")})`)
		end
	end
	local visible = 0
	for _, d in V2:GetDescendants() do
		if d.Name == "GiftButton" and d.Visible and d:FindFirstAncestorWhichIsA("ScreenGui") == V2 then
			local hidden = false
			local p = d.Parent
			while p and p ~= V2 do
				if p:IsA("GuiObject") and not p.Visible then
					hidden = true
				end
				p = p.Parent
			end
			if not hidden then
				visible += 1
			end
		end
	end
	check(visible == 0, `aucun bouton cadeau visible à l'écran ({visible})`)
	check(vis("Cash10", "GiftButton") == expected, `Cash10 : GiftButton Visible = {expected} ({vis("Cash10", "GiftButton")})`)
	check(vis("DoubleCash", "GiftButton") == expected, `×2 Cash : GiftButton Visible = {expected} ({vis("DoubleCash", "GiftButton")})`)
	check(vis("CashX2", "GiftButton") == "false", "CashX2 : caché (comme dans le modèle)")
end

---------------------------------------------------------------- B2 choix du joueur
-- Régressions attrapées : écran pas ouvert au clic (ou ouvert coupé) ; soi-même dans la liste ; demande envoyée avec une
-- mauvaise clé ou un mauvais joueur, ou envoyée deux fois ; écran resté ouvert après le choix ou à la fermeture de la boutique.
section(`B2 choix du joueur ({PASS})`)
click(card("Cash10"):FindFirstChild("GiftButton", true))
advance(0.3)
if not ON then
	check(picker() == nil or picker().Enabled == false, "clic sur le bouton cadeau : aucun écran de choix")
	check(#fires() == 0, "aucune demande envoyée")
else
	local gui = picker()
	check(gui ~= nil and gui.Enabled == true, "UI_GiftPicker de Clément ouvert")
	check(gui ~= nil and gui:GetAttribute("CodeFallback") == nil and gui.DisplayOrder == 60, "c'est bien le sien : son DisplayOrder, pas d'écran du code")
	check(PLAYER_GUI:FindFirstChild("UI_GiftPickerFallback") == nil, "aucune seconde interface à côté")
	check(gui.Root.Empty.Visible == false, "deux autres joueurs : Root.Empty caché")
	local root = gui and gui:FindFirstChild("Root")
	local list = root and root:FindFirstChild("List")
	check(root ~= nil and root:FindFirstChild("Title") ~= nil and root:FindFirstChild("CloseButton") ~= nil and list ~= nil and list:FindFirstChild("Template") ~= nil, "noms du contrat : Root, Title, CloseButton, List, Template")
	local template = list and list:FindFirstChild("Template")
	check(template ~= nil and template.Visible == false and template:FindFirstChild("Avatar") ~= nil and template:FindFirstChild("PlayerName") ~= nil and template:FindFirstChild("Owned") ~= nil, "Template caché : Avatar, PlayerName, Owned")
	check(root.Title.Text == "Gift 10 Minutes of Cash to…", `titre ({root.Title.Text})`)
	check(list:FindFirstChild("Player_202") ~= nil and list:FindFirstChild("Player_203") ~= nil, "une ligne par autre joueur (Bo, Cleo)")
	check(list:FindFirstChild("Player_101") == nil, "jamais soi-même")
	check(list.Player_202.PlayerName.Text == "Bo" and list.Player_203.PlayerName.Text == "Cleo", "noms affichés")
	check(list.Player_202.Owned.Visible == false and list.Player_203.Owned.Visible == false, "produit : jamais « Already owned »")
	-- Cantin 24/12 : « quand je clique, il n'y a aucun UI ». Boutique ouverte, le masque de la fenêtre cache tout écran absent de sa
	-- liste : ceux qui s'ouvrent depuis la boutique doivent y être.
	local focusModule = CONTROLLERS:FindFirstChild("UI"):FindFirstChild("PanelFocus") or moduleScript(CONTROLLERS:FindFirstChild("UI"), "PanelFocus", "client/Controllers/UI/PanelFocus.luau")
	local kept = requireModule(focusModule, "client").Spec({ V2 }, {}).KeepScreens
	check(table.find(kept, "UI_GiftPicker") ~= nil and table.find(kept, "UI_ChanceDetails") ~= nil, "boutique ouverte : le choix du joueur et les chances restent à l'écran")
	check(table.find(kept, "UI_Displayed") == nil or table.find(kept, "UI_HUD") == nil, "le reste de l'UI est bien caché")
	-- Cantin 24/12 : boutons cadeau au milieu de la carte sur ×2 Cash, ×2 Speed et Lock.
	local far, near26 = card("CashX2"), card("Cash10")
	local moved = far:FindFirstChild("GiftButton", true)
	check(math.abs(moved.Position.X.Scale - 0.6789) < 0.0005 and math.abs(moved.Position.Y.Scale - 0.4741) < 0.0005, `×2 Cash : cadeau collé au bouton d'achat ({moved.Position.X.Scale})`)
	check(math.abs(far:FindFirstChild("F2R_Shadow_GiftButton", true).Position.X.Scale - 0.6789) < 0.0005, "son ombre aussi")
	check(math.abs(near26:FindFirstChild("GiftButton", true).Position.X.Scale - 0.3882) < 0.0005, "carte déjà bien posée : rien ne bouge")
	click(list.Player_203)
	advance(0.3)
	local sent = fires()
	check(#sent == 1 and sent[1].args[1] == "Cash10" and sent[1].args[2] == 203 and sent[1].args.n == 2, `GiftPrompt("Cash10", 203) envoyé une fois ({#sent})`)
	check(gui.Enabled == false, "écran fermé après le choix")
	check(#MARKET.prompts == 0, "aucune fenêtre d'achat ouverte par le client (le serveur l'ouvre)")
	-- Rouvert pour une autre offre, fermé par CloseButton, puis avec la boutique.
	click(card("CashX2"):FindFirstChild("GiftButton", true))
	advance(0.3)
	check(gui.Enabled == true and root.Title.Text == "Gift ×2 Cash to…", `rouvert pour ×2 Cash 30 min ({root.Title.Text})`)
	click(root.CloseButton)
	advance(0.2)
	check(gui.Enabled == false and #fires() == 1, "CloseButton : fermé, rien envoyé")
	click(card("CashX2"):FindFirstChild("GiftButton", true))
	advance(0.3)
	-- Un joueur part pendant le choix : sa ligne disparaît.
	Players.PlayerRemoving:Fire(cleo)
	cleo.Parent = nil
	flush()
	advance(0.2)
	check(list:FindFirstChild("Player_203") == nil and list:FindFirstChild("Player_202") ~= nil, "joueur parti : ligne retirée")
	click(root.CloseButton)
	advance(0.2)
	if RES then
		-- Gamepass : un joueur qui l'a déjà est marqué « Already owned » et sa ligne ne se clique pas.
		click(card("AutoCollect"):FindFirstChild("GiftButton", true))
		advance(0.3)
		check(gui.Enabled == true and root.Title.Text == "Gift Auto Collect to…", `choix ouvert pour le gamepass Auto Collect ({root.Title.Text})`)
		check(list.Player_202.Owned.Visible == true and list.Player_202.Owned.Text == "Already owned", "Bo possède Auto Collect : « Already owned »")
		click(list.Player_202)
		advance(0.3)
		check(#fires() == 1 and gui.Enabled == true, "clic sur un joueur qui l'a déjà : rien envoyé, écran gardé")
	else
		click(card("AutoCollect"):FindFirstChild("GiftButton", true))
		advance(0.3)
		check(gui.Enabled == false and #fires() == 1, "gamepass, RobuxGiftPasses coupé : clic sans effet")
		click(card("CashX2"):FindFirstChild("GiftButton", true))
		advance(0.3)
	end
	-- Carte d'une échelle : clic sur son bouton caché sans effet.
	local firesBefore = #fires()
	click(root.CloseButton)
	advance(0.2)
	click(card("DoubleCash"):FindFirstChild("GiftButton", true))
	advance(0.3)
	check(gui.Enabled == false and #fires() == firesBefore, "carte à paliers : clic sans effet (ni écran, ni demande)")
	click(card("CashX2"):FindFirstChild("GiftButton", true))
	advance(0.3)
	click(hudButton(HUD, "RobuxShopButton"))
	advance(1.5)
	flush()
	check(V2.Enabled == false and gui.Enabled == false, "boutique fermée : le choix se ferme avec elle")
	-- Plus personne d'autre sur le serveur (Bo part aussi) : la phrase de Clément, et le titre garde l'offre.
	Players.PlayerRemoving:Fire(bo)
	bo.Parent = nil
	flush()
	click(hudButton(HUD, "RobuxShopButton"))
	advance(1.7)
	flush()
	click(card("CashX2"):FindFirstChild("GiftButton", true))
	advance(0.3)
	check(gui.Enabled == true and gui.Root.Empty.Visible == true, "seul sur le serveur : Root.Empty montré")
	check(root.Title.Text == "Gift ×2 Cash to…", `seul : le titre garde l'offre ({root.Title.Text})`)
	check(list:FindFirstChild("Player_202") == nil and list:FindFirstChild("Player_203") == nil, "seul : aucune ligne")
	-- Écran sans Root.Empty (facultatif) : la phrase va dans le titre.
	click(root.CloseButton)
	advance(0.2)
	gui.Root.Empty:Destroy()
	click(card("CashX2"):FindFirstChild("GiftButton", true))
	advance(0.3)
	check(root.Title.Text == "No other player on this server", `seul, sans Root.Empty : phrase dans le titre ({root.Title.Text})`)
end

summary(`banc cadeau, boutique (passe {PASS})`)
