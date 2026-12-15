--!nocheck
-- Banc indexf2r (L-910 point 8) : scénario INDEXF2R_SCENARIO (f2r, renomme, coupe, ancien), voir run.sh.
advance(1000)
startServer()
local AlertBadge = sharedModule("AlertBadge", "client")
make("Decal", { Name = "ICON_TOOL_Wrench", Texture = "rbxassetid://9101" }, ICONS)
local SCENARIO = INDEXF2R_SCENARIO

-- Zone 1 complète sauf le Sachet surprise (Z1_SachetSurprise), zone 2 complète.
local data = newProfile()
local n = 0
for _, zone in { 1, 2 } do
	for _, item in Index.ByZone[zone] do
		if item.Id ~= "Z1_SachetSurprise" then
			n += 1
			addItem(data, `a-{n}`, item.Id, nil, zone, 500)
		end
	end
end
local ada = join("Ada", data)
local playerGui = ada:FindFirstChild("PlayerGui")
local v3 = if SCENARIO ~= "renomme" then buildIndexV3Gui(playerGui) else nil
local gui = nil
if SCENARIO == "f2r" or SCENARIO == "coupe" then
	gui = buildIndexF2RGui(playerGui, "UI_Index_F2R")
elseif SCENARIO == "renomme" then
	gui = buildIndexF2RGui(playerGui, "UI_Index")
end
local renamed = nil
if SCENARIO == "coupe" then
	renamed = buildIndexF2RGui(playerGui, "UI_Index") -- l'écran renommé, interrupteur coupé : éteint comme l'ancien UI_Index
	renamed.Enabled = true
end
for _, screen in { gui, renamed } do -- faux Roblox sans moteur de mise en page : tailles de la liste posées à la main
	local list = screen and screen.Root.Window.Body.Panel.Cards
	if list then
		list.AbsoluteWindowSize = Vector2.new(300, 300)
		list.AbsoluteCanvasSize = Vector2.new(300, 300)
	end
end
local hud = make("ScreenGui", { Name = "UI_HUD", ResetOnSpawn = false })
local rail = make("Frame", { Name = "LeftRail" }, hud)
make("TextButton", { Name = "IndexButton", Text = "" }, rail)
hud.Parent = playerGui
advance(1.5)
startClient(ada)
advance(0.5)

local function previews(cards)
	local count = 0
	for _, child in cards:GetChildren() do
		if string.sub(child.Name, 1, 8) == "Preview_" then
			count += 1
		end
	end
	return count
end
local function cardsOf(cards)
	local out = {}
	for _, child in cards:GetChildren() do
		if string.sub(child.Name, 1, 5) == "Item_" then
			table.insert(out, child)
		end
	end
	table.sort(out, function(a, b)
		return a.LayoutOrder < b.LayoutOrder
	end)
	return out
end
local function cardOf(cards, itemId)
	for _, card in cardsOf(cards) do
		if string.match(card.Name, "^Item_%d+_(.+)$") == itemId then
			return card
		end
	end
	return nil
end
local function lit(alert)
	return alert.Visible == true and AlertBadge.IsOn(alert)
end

click(hud.LeftRail.IndexButton)
advance(0.5)

section("démarrage")
check(not logHas("[Loader", "WARN"), "aucun module en échec au chargement")
check(not logHas("IndexController", "WARN", "client"), "IndexController : aucun avertissement")

if SCENARIO == "ancien" or SCENARIO == "coupe" then
	section("ancien écran UI_Index_v3, comme avant")
	check(v3.Enabled == true, "UI_Index_v3 ouvert")
	check(#v3Cards(v3, "Zone1Section") == #Index.ByZone[1] and #v3Cards(v3, "Zone2Section") == #Index.ByZone[2], `cartes des sections (zone 1 : {#v3Cards(v3, "Zone1Section")})`)
	check(v3.Root.Window.UnlockedBar.Counter.Text == string.format("%d / %d discovered", n, Index.Total), `compteur « {v3.Root.Window.UnlockedBar.Counter.Text} »`)
	if gui then
		local cards = gui.Root.Window.Body.Panel.Cards
		check(gui.Enabled == false, "UI_Index_F2R pas ouvert")
		check(previews(cards) == 12 and #cardsOf(cards) == 0, `UI_Index_F2R pas touché ({previews(cards)} aperçus, {#cardsOf(cards)} cartes)`)
		check(gui.Root.Tabs.LimitedTab.Visible == true, "LimitedTab pas touché")
		check(cards.Template.Visible == false and gui.Root.Window.Body.ItemPanel.ItemName.Text == "Brass Compass", "Template et ItemPanel tels que livrés")
		check(gui.Root.Window.Body.ZonePanel.ClaimButton.Label.Text == "LOCKED", "ZonePanel tel que livré")
	end
	if renamed then
		check(renamed.Enabled == false and previews(renamed.Root.Window.Body.Panel.Cards) == 12, "UI_Index (écran renommé) éteint et pas touché, comme l'ancien UI_Index")
	end
	click(v3.Root.Window.CloseButton)
	advance(1)
	check(v3.Enabled == false, "UI_Index_v3 refermé")
	summary(`scénario {SCENARIO}`)
	return
end

local root = gui.Root
local body = root.Window.Body
local cards = body.Panel.Cards
local tab = body.Panel.Zone2Tab
local panel = body.ItemPanel
local prize = body.ZonePanel
local claim = prize.ClaimButton
local bar = body.UnlockedBar
local claimAll = body.ClaimAllButton

section("écran validé ouvert, les autres éteints")
check(gui.Enabled == true, `{gui.Name} ouvert`)
if v3 then
	check(v3.Enabled == false, "UI_Index_v3 éteint")
end
check(previews(cards) == 0, "cartes d'exemple Preview_* retirées")
check(cards.Template.Visible == false, "Template caché")
check(root.Tabs.LimitedTab.Visible == false, "LIMITED caché (catégorie à venir)")
check(root.Tabs.WorldTab.Pressed.Visible == true and root.Tabs.WorldTab.Relief.Visible == false, "WORLD enfoncé")

section("zone 1 : liste")
local list = cardsOf(cards)
check(#list == 12, `12 cartes de la zone 1 ({#list})`)
check(list[1] and list[1].Name == "Item_01_Z1_ChocolatDeDubai" and list[1].Visible == true, `1re carte « {list[1] and list[1].Name} »`)
local choco = cardOf(cards, "Z1_ChocolatDeDubai")
check(choco and choco.ItemName.Text == "Dubai Chocolate" and choco.Icon.Visible == true and choco.Icon.Image == ICON_TEXTURE.Z1_ChocolatDeDubai, "trouvé : Dubai Chocolate, Icon avec son image")
check(choco and sameColor(choco.Icon.ImageColor3, Color3.new(1, 1, 1)) and choco.Silhouette.Visible == false, "trouvé : Icon blanc, Silhouette cachée")
check(choco and choco.Rarity.Text == "COMMON", `trouvé : rareté « {choco and choco.Rarity.Text} »`)
local bag = cardOf(cards, "Z1_SachetSurprise")
check(bag and bag.ItemName.Text == "???" and bag.Icon.Visible == false, "pas trouvé : « ??? », Icon caché")
check(bag and bag.Silhouette.Visible == true and bag.Silhouette.Image == ICON_TEXTURE.Z1_SachetSurprise and sameColor(bag.Silhouette.ImageColor3, Color3.new(0, 0, 0)), "pas trouvé : Silhouette noire de Clément avec l'image de l'objet")
check(tab.ZoneName.Text == "MINI MART" and tab.F2R_Shadow_ZoneName == nil, `onglet : « {tab.ZoneName.Text} »`)
check(tab.ZonePercent.Text == "91%", `onglet : « {tab.ZonePercent.Text} » (11 sur 12)`)
check(bar.Counter.Text == string.format("UNLOCKED %d / %d", n, Index.Total) and bar.F2R_Shadow_Counter.Text == bar.Counter.Text, `compteur « {bar.Counter.Text} », ombre pareille`)

section("zone 1 : fiche ItemPanel")
check(panel.ItemName.Text == "Dubai Chocolate", `1re carte montrée (« {panel.ItemName.Text} »)`)
check(string.match(panel.EarnsValue.Text, "^%$[%d%.]+[KMB]?/s$") ~= nil and panel.NotFoundLabel.Visible == false, `EARNS « {panel.EarnsValue.Text} », NOT FOUND caché`)
check(panel.BigIcon.Icon.Image == ICON_TEXTURE.Z1_ChocolatDeDubai and sameColor(panel.BigIcon.Icon.ImageColor3, Color3.new(1, 1, 1)), "BigIcon : l'icône, en blanc")
click(bag)
advance(0.3)
check(panel.ItemName.Text == "???" and panel.EarnsValue.Text == "???" and panel.NotFoundLabel.Visible == true, "Sachet : « ??? », NOT FOUND YET")
check(panel.BigIcon.Icon.Image == ICON_TEXTURE.Z1_SachetSurprise and sameColor(panel.BigIcon.Icon.ImageColor3, Color3.new(0, 0, 0)), "Sachet : silhouette noire")

section("zone 1 : prix de zone verrouillé, CLAIM ALL pour la zone 2")
check(prize.ZonePrizeLabel.Text == "ZONE 1 PRIZE" and prize.ZonePrizeName.Text == "WRENCH", `« {prize.ZonePrizeLabel.Text} », « {prize.ZonePrizeName.Text} »`)
check(prize.PrizeIcon.Icon.Image == "rbxassetid://9101", "icône ICON_TOOL_Wrench")
check(claim.Label.Text == "LOCKED" and claim.F2R_Shadow_Label.Text == "LOCKED" and claim.Dim.Visible == true and claim.PrizeLock.Visible == true, "LOCKED, voile et cadenas")
advance(1.1)
local sent = #serverCalls("ClaimIndexReward")
click(claim)
advance(0.5)
check(#serverCalls("ClaimIndexReward") == sent and (ada:GetAttribute("IndexClaimed") or "") == "", "zone 1 pas complète : rien envoyé, rien réclamé")
check(claimAll.Visible == true and bar.Visible == false, "CLAIM ALL à la place de la barre (zone 2 à réclamer)")
check(claimAll.Label.Text == "CLAIM ALL (1)" and claimAll.F2R_Shadow_Label.Text == "CLAIM ALL (1)", `« {claimAll.Label.Text} »`)
check(lit(root.Tabs.WorldTab.Alert), "pastille de WORLD allumée")

section("zone 2 : onglet suivant, prête, réclamée")
click(tab)
advance(0.3)
check(tab.ZoneName.Text == "PIRATE PORT" and tab.ZonePercent.Text == "100%", `onglet : « {tab.ZoneName.Text} » « {tab.ZonePercent.Text} »`)
check(#cardsOf(cards) == #Index.ByZone[2] and cardOf(cards, "Z1_ChocolatDeDubai") == nil, `cartes de la zone 2 ({#cardsOf(cards)})`)
check(prize.ZonePrizeLabel.Text == "ZONE 2 PRIZE", `« {prize.ZonePrizeLabel.Text} »`)
check(claim.Label.Text == "CLAIM" and claim.Dim.Visible == false and claim.PrizeLock.Visible == false, "CLAIM, sans voile ni cadenas")
check(panel.NotFoundLabel.Visible == false and panel.ItemName.Text ~= "???", `fiche : 1re carte de la zone 2 (« {panel.ItemName.Text} »)`)
advance(1.1)
local before = #serverCalls("ClaimIndexReward")
click(claim)
flush()
advance(0.5)
local calls = serverCalls("ClaimIndexReward")
check(#calls == before + 1 and calls[#calls].args[1] == 2, "ClaimIndexReward(2) envoyé au serveur")
check(ada:GetAttribute("IndexClaimed") == "2", `IndexClaimed « {tostring(ada:GetAttribute("IndexClaimed"))} »`)
check(claim.Label.Text == "CLAIMED" and claim.Dim.Visible == true and claim.PrizeLock.Visible == false, "CLAIMED, voile sans cadenas")
check(claimAll.Visible == false and bar.Visible == true, "plus rien à réclamer : la barre revient")
check(not lit(root.Tabs.WorldTab.Alert), "pastille de WORLD éteinte")

section("zone 1 complétée, CLAIM ALL")
IndexService.Discover(ada, "Z1_SachetSurprise")
flush()
advance(0.3)
for _ = 1, Index.ZoneCount - 1 do -- 2 → 3 → … → 6 → 1
	click(tab)
end
advance(0.3)
check(tab.ZoneName.Text == "MINI MART" and tab.ZonePercent.Text == "100%", `retour en zone 1 (« {tab.ZoneName.Text} » « {tab.ZonePercent.Text} »)`)
check(claim.Label.Text == "CLAIM" and claimAll.Visible == true and claimAll.Label.Text == "CLAIM ALL (1)", `zone 1 prête, « {claimAll.Label.Text} »`)
check(bar.Counter.Text == string.format("UNLOCKED %d / %d", n + 1, Index.Total), `compteur « {bar.Counter.Text} »`)
advance(1.1)
click(claimAll)
flush()
advance(0.5)
calls = serverCalls("ClaimIndexReward")
check(#calls == before + 2 and calls[#calls].args[1] == nil, "ClaimIndexReward() (toutes les zones) envoyé au serveur")
check(ada:GetAttribute("IndexClaimed") == "1,2", `CLAIM ALL : IndexClaimed « {tostring(ada:GetAttribute("IndexClaimed"))} »`)
check(claim.Label.Text == "CLAIMED" and claimAll.Visible == false, "zone 1 réclamée")

section("défilement : ScrollThumb suit la liste")
cards.AbsoluteWindowSize = Vector2.new(300, 100)
cards.AbsoluteCanvasSize = Vector2.new(300, 400)
cards.CanvasPosition = Vector2.new(0, 150)
flush()
local thumb = body.Panel.ScrollTrack.ScrollThumb
check(near(thumb.Size.Y.Scale, 0.25, 1e-6) and near(thumb.Position.Y.Scale, 0.375, 1e-6), `curseur {thumb.Size.Y.Scale} à {thumb.Position.Y.Scale}`)
check(near(thumb.Size.X.Scale, 1, 1e-6), "largeur de Clément gardée")

section("fermeture")
click(root.Window.CloseButton)
advance(1)
check(gui.Enabled == false, "écran refermé")
check(not logHas("IndexController", "WARN", "client"), "IndexController : toujours aucun avertissement")
summary(`scénario {SCENARIO}`)
