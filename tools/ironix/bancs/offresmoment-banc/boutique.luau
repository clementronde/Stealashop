--!nocheck
-- Banc offresmoment, partie boutique : vrais MomentOfferController et RobuxShopController sur l'écran v2 d'a208 (faux Net d'argentmanque :
-- NET_HANDLERS, NET_FIRES). Tous les présentoirs achetés : la boutique s'ouvre et s'arrête sur la carte +4 Displays ; l'achat : son clic.
local HUD = buildHud(PLAYER_GUI)
local V2 = buildRobuxShopV2(PLAYER_GUI)
for _, name in { "MomentOfferController", "UnlockBannerController", "CashShortController" } do
	moduleScript(CONTROLLERS, name, `client/Controllers/{name}.luau`)
end
moduleScript(CONTROLLERS, "ChaseController", "fake/ChaseController.luau")
local uiFolder = CONTROLLERS:FindFirstChild("UI")
for _, name in { "HudMask", "OfferGate", "TopSpace", "PackShop" } do
	if uiFolder:FindFirstChild(name) == nil then
		moduleScript(uiFolder, name, `client/Controllers/UI/{name}.luau`)
	end
end
P1:SetAttribute("DisplaySlotsLevel", 13)
P1:SetAttribute("FloorStands", 8)
P1:SetAttribute("PassKnownExtraStands", true)
P1:SetAttribute("ExtraStandsReady", true)
layoutV2(V2)
startClient()
local Moment = clientModule("MomentOfferController")
local list = v2El(V2, "List")
local CARD_Y = 1234
local function layout()
	layoutV2(V2)
	local card = v2Card(V2, "ExtraStands")
	if card then
		card.AbsolutePosition = Vector2.new(0, V2_LIST_TOP + CARD_Y - list.CanvasPosition.Y)
	end
end
local function settle(seconds)
	flush()
	advance(seconds or 1.5)
	layout()
end
section("préparation")
check(type(NET_HANDLERS.MomentOffer) == "function", "MomentOfferController écoute le remote MomentOffer")
click(hudButton(HUD, "RobuxShopButton"))
settle()
check(V2.Enabled == true and v2Card(V2, "ExtraStands") ~= nil, "la carte +4 Displays est dans la boutique")
click(v2El(V2, "CloseButton"))
settle()
list.CanvasPosition = Vector2.new(0, 0)
layout()
check(V2.Enabled == false, "boutique fermée")
local prompts, fires = #MARKET.prompts, #NET_FIRES

section("présentoirs pleins, tout acheté en argent du jeu")
taskLib.spawn(NET_HANDLERS.MomentOffer, "Displays")
settle(3)
check(V2.Enabled == true, "la boutique s'ouvre")
check(list.CanvasPosition.Y == CARD_Y, `arrêtée sur la carte +4 Displays (Y = {list.CanvasPosition.Y})`)
check(Moment.GetState().Offered["Pass:ExtraStands"] == 1, "comptée une fois")
check(#MARKET.prompts == prompts and #NET_FIRES == fires, `aucune fenêtre d'achat ni demande au serveur sans clic ({#MARKET.prompts - prompts}, {#NET_FIRES - fires})`)
local card = v2Card(V2, "ExtraStands")
local buy = nil
for _, inst in card:GetDescendants() do
	if inst.Name == "BuyButton" and inst:IsA("GuiButton") then
		buy = inst
	end
end
buy = buy or card
click(buy)
settle()
local last = NET_FIRES[#NET_FIRES]
check(#NET_FIRES == fires + 1 and last.name == "PromptExtraStands", `clic sur la carte : demandée au serveur, qui décide ({#NET_FIRES - fires}, {last and last.name})`)
check(#MARKET.prompts == prompts, "aucune fenêtre ouverte par le client")
summary("boutique")
