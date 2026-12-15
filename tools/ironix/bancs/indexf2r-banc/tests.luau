--!nocheck
-- Banc indexf2r (L-910 point 8 ; L-917 : Index v18c) : scénario INDEXF2R_SCENARIO (f2r, renomme, apercus, coupe, ancien),
-- voir run.sh. Attentes en littéraux : textes, couleurs de la note de Clément (docs/claude/notes/2026-12-15_index_v18c_pour_ironix.md).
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
local v3 = if SCENARIO ~= "renomme" and SCENARIO ~= "apercus" then buildIndexV3Gui(playerGui) else nil
local gui = nil
if SCENARIO == "f2r" or SCENARIO == "coupe" then
	gui = buildIndexF2RGui(playerGui, "UI_Index_F2R")
elseif SCENARIO == "renomme" then
	gui = buildIndexF2RGui(playerGui, "UI_Index")
elseif SCENARIO == "apercus" then
	gui = buildIndexF2RPreviewGui(playerGui, "UI_Index_F2R")
end
if SCENARIO == "contrat" then
	-- Contrôle de Clément rejoué hors Studio (comme renommer_ecrans_f2r.luau et ContractChecker.checkScreen : chaque segment
	-- cherché parmi les descendants, doublons, classe, Template caché, noms réservés) sur f2r_ui_index_code_pret.luau
	-- sous le nom UI_Index.
	local UI = sharedModule("Contract/UI")
	local Find = sharedModule("Contract/Find")
	local screen = buildIndexF2RGui(nil, "UI_Index")
	local defs = {}
	for _, def in UI.Screens do
		if def.Name == "UI_Index" then
			table.insert(defs, def)
		end
	end
	section("contrat UI_Index sur l'écran v18c renommé")
	check(#defs == 1, `une seule définition UI_Index ({#defs})`)
	local reds, found, optionalAbsent = {}, 0, {}
	local reserved = {}
	for _, name in UI.ReservedNames do
		reserved[name] = true
	end
	for _, element in (defs[1] or { Elements = {} }).Elements do
		local current = screen
		local ok = true
		for segment in string.gmatch(element.Path, "[^%.]+") do
			local matches = Find.all(current, segment)
			if #matches == 0 then
				if element.Optional then
					table.insert(optionalAbsent, element.Path)
				else
					table.insert(reds, `{element.Path} absent`)
				end
				ok = false
				break
			end
			if #matches > 1 then
				table.insert(reds, `{element.Path} : {#matches} « {segment} »`)
			end
			current = matches[1]
		end
		if ok then
			found += 1
			if element.Class and not current:IsA(element.Class) then
				table.insert(reds, `{element.Path} : {current.ClassName} au lieu de {element.Class}`)
			end
			if element.Template and current:IsA("GuiObject") and current.Visible then
				table.insert(reds, `{element.Path} visible (Template)`)
			end
			check(Find.path(screen, element.Path) == current, `{element.Path} : Find.path du code trouve le même élément`)
		end
	end
	for _, descendant in screen:GetDescendants() do
		if reserved[descendant.Name] then
			table.insert(reds, `{descendant.Name} : nom réservé`)
		end
	end
	check(#reds == 0, `0 rouge ({table.concat(reds, " ; ")})`)
	check(found == 40 and #optionalAbsent == 0, `{found} éléments trouvés, facultatifs absents : {table.concat(optionalAbsent, ", ")}`)
	summary(`scénario {SCENARIO}`)
	return
end
local renamed = nil
if SCENARIO == "coupe" then
	renamed = buildIndexF2RGui(playerGui, "UI_Index") -- l'écran renommé, interrupteur coupé : éteint comme l'ancien UI_Index
	renamed.Enabled = true
end
for _, screen in { gui, renamed } do -- faux Roblox sans moteur de mise en page : tailles de la liste posées à la main
	local list = screen and screen.Root.Window.Body.Panel.List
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

local function startsWith(text, prefix)
	return string.sub(text, 1, #prefix) == prefix
end
local function previews(list)
	local count = 0
	for _, child in list:GetDescendants() do
		if startsWith(child.Name, "Preview_") then
			count += 1
		end
	end
	return count
end
local function sectionsOf(list)
	local out = {}
	for _, child in list:GetChildren() do
		if startsWith(child.Name, "Zone_") then
			table.insert(out, child)
		end
	end
	table.sort(out, function(a, b)
		return a.LayoutOrder < b.LayoutOrder
	end)
	return out
end
local function cardsOf(section)
	local out = {}
	for _, child in section.Cards:GetChildren() do
		if startsWith(child.Name, "Item_") then
			table.insert(out, child)
		end
	end
	table.sort(out, function(a, b)
		return a.LayoutOrder < b.LayoutOrder
	end)
	return out
end
local function cardOf(section, itemId)
	for _, card in cardsOf(section) do
		if string.match(card.Name, "^Item_%d+_(.+)$") == itemId then
			return card
		end
	end
	return nil
end
local function lit(alert)
	return alert.Visible == true and AlertBadge.IsOn(alert)
end
local function hexOf(color) -- faux Roblox sans Color3:ToHex
	return string.format("%02x%02x%02x", math.round(color.R * 255), math.round(color.G * 255), math.round(color.B * 255))
end
local function hexes(sequence)
	local out = {}
	for _, keypoint in sequence.Keypoints do
		table.insert(out, hexOf(keypoint.Value))
	end
	return table.concat(out, ",")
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
		local list = gui.Root.Window.Body.Panel.List
		check(gui.Enabled == false, "UI_Index_F2R pas ouvert")
		check(#list:GetChildren() == 1 and list.ZoneSection.Visible == false and #sectionsOf(list) == 0, `UI_Index_F2R pas touché ({#list:GetChildren()} enfant(s) dans List)`)
		check(gui.Root.Tabs.LimitedTab.Visible == true, "LimitedTab pas touché")
		check(list.ZoneSection.Cards.Template.Visible == false and gui.Root.Window.Body.ItemPanel.ItemName.Text == "Brass Compass", "Template et ItemPanel tels que livrés")
		check(list.ZoneSection.ZoneHeader.ClaimButton.Label.Text == "LOCKED", "ClaimButton tel que livré")
	end
	if renamed then
		check(renamed.Enabled == false and #sectionsOf(renamed.Root.Window.Body.Panel.List) == 0, "UI_Index (écran renommé) éteint et pas touché, comme l'ancien UI_Index")
	end
	click(v3.Root.Window.CloseButton)
	advance(1)
	check(v3.Enabled == false, "UI_Index_v3 refermé")
	summary(`scénario {SCENARIO}`)
	return
end

local root = gui.Root
local body = root.Window.Body
local list = body.Panel.List
local panel = body.ItemPanel
local bar = body.UnlockedBar
local claimAll = body.ClaimAllButton
local tabs = root.Tabs

section("écran validé ouvert, les autres éteints")
check(gui.Enabled == true, `{gui.Name} ouvert`)
if v3 then
	check(v3.Enabled == false, "UI_Index_v3 éteint")
end
check(root.Tabs.LimitedTab.Visible == false, "LIMITED caché (catégorie à venir)")

section("List : une ZoneSection par zone, dans l'ordre de Config")
local sections = sectionsOf(list)
check(#sections == 6, `6 sections ({#sections})`)
for rank, frame in sections do
	check(frame.Name == `Zone_{rank}` and frame.LayoutOrder == rank and frame.Visible == true, `section {rank} : « {frame.Name} », LayoutOrder {frame.LayoutOrder}, visible`)
	check(frame.Cards:FindFirstChild("Template") == nil, `section {rank} : pas de 2e Template`)
	check(#cardsOf(frame) == #Index.ByZone[rank] and #cardsOf(frame) <= 15, `section {rank} : {#cardsOf(frame)} cartes (15 au plus)`)
end
check(list:GetChildren()[1] == list.ZoneSection and list.ZoneSection.Visible == false, "modèle ZoneSection gardé caché, premier enfant de List")
check(#list.ZoneSection.Cards:GetChildren() == 2 and list.ZoneSection.Cards.Template.Visible == false, "modèle : Cards.Template seul, caché")
check(previews(list) == 0, "rien d'aperçu (Preview_*) dans List")
local z1, z2, z3, z4, z6 = list.Zone_1, list.Zone_2, list.Zone_3, list.Zone_4, list.Zone_6

section("couleurs d'en-tête (note de Clément)")
local function headerIs(frame, back, top, bottom)
	local header = frame.ZoneHeader
	local gradient = header["Rectangle 2"]:FindFirstChildOfClass("UIGradient")
	return hexOf(header["Rectangle 1"].BackgroundColor3) == back and hexes(gradient.Color) == top .. "," .. bottom
end
check(headerIs(z1, "467b25", "3bd110", "7ed107"), "zone 1 : #467b25, #3bd110 -> #7ed107")
check(headerIs(z2, "c11748", "cb2d4b", "cd6a7d"), "zone 2 : #c11748, #cb2d4b -> #cd6a7d")
check(headerIs(z3, "d09f16", "d1b217", "d1c68b"), "zone 3 : #d09f16, #d1b217 -> #d1c68b")
check(headerIs(z4, "683087", "933ebc", "a467c2"), "zone 4 : #683087, #933ebc -> #a467c2")
check(headerIs(list.Zone_5, "366180", "5091be", "8bb4d1"), "zone 5 : #366180, #5091be -> #8bb4d1")
check(headerIs(z6, "467b25", "3bd110", "7ed107"), "zone 6 = zone 1")
check(hexOf(list.ZoneSection.ZoneHeader["Rectangle 1"].BackgroundColor3) == "c11748", "modèle pas recoloré")

section("en-têtes : nom, icône, barre")
local h1, h2, h3 = z1.ZoneHeader, z2.ZoneHeader, z3.ZoneHeader
check(h1.ZoneName.Text == "MINI MART" and h2.ZoneName.Text == "PIRATE PORT", `ZoneName « {h1.ZoneName.Text} », « {h2.ZoneName.Text} »`)
check(h1.ZoneBar.ZoneCount.Text == "11/12" and h1.ZoneBar.ZonePercent.Text == "92%", `zone 1 : « {h1.ZoneBar.ZoneCount.Text} » « {h1.ZoneBar.ZonePercent.Text} »`)
check(near(h1.ZoneBar.Fill.Size.X.Scale, 11 / 12, 1e-6) and near(h1.ZoneBar.Fill.Size.Y.Scale, 1, 1e-6), `zone 1 : Fill {h1.ZoneBar.Fill.Size.X.Scale}`)
check(h3.ZoneBar.ZoneCount.Text == string.format("0/%d", #Index.ByZone[3]) and h3.ZoneBar.ZonePercent.Text == "0%" and near(h3.ZoneBar.Fill.Size.X.Scale, 0, 1e-6), `zone 3 : « {h3.ZoneBar.ZoneCount.Text} » « {h3.ZoneBar.ZonePercent.Text} »`)
check(h2.ZoneBar.ZonePercent.Text == "100%" and near(h2.ZoneBar.Fill.Size.X.Scale, 1, 1e-6), "zone 2 : 100%")
check(h2.ZoneIcon.Icon.Visible == true and h2.ZoneIcon.Silhouette.Visible == false and h2.ZoneIcon.Icon.Image == ICON_TEXTURE.Z2_Kraken, `zone 2 : Icon du Kraken (le plus rare), trouvé`)
check(h3.ZoneIcon.Icon.Visible == false and h3.ZoneIcon.Silhouette.Visible == true and h3.ZoneIcon.Silhouette.Image == ICON_TEXTURE.Z3_TraineauDuPereNoel and sameColor(h3.ZoneIcon.Silhouette.ImageColor3, Color3.new(0, 0, 0)), `zone 3 : Silhouette noire du Traîneau du père Noël (le plus rare)`)

section("en-têtes : prix et ClaimButton (LOCKED, CLAIM)")
check(h1.ZonePrizeLabel.Text == "ZONE 1 PRIZE" and h1.ZonePrizeName.Text == "WRENCH" and h1.PrizeIcon.Icon.Image == "rbxassetid://9101", `zone 1 : « {h1.ZonePrizeLabel.Text} », « {h1.ZonePrizeName.Text} », icône ICON_TOOL_Wrench`)
check(h2.ZonePrizeLabel.Text == "ZONE 2 PRIZE", `« {h2.ZonePrizeLabel.Text} »`)
local c1, c2 = h1.ClaimButton, h2.ClaimButton
check(c1.Label.Text == "LOCKED" and c1.F2R_Shadow_Label.Text == "LOCKED" and c1.Dim.Visible == true and c1.PrizeLock.Visible == true, "zone 1 : LOCKED, voile et cadenas")
check(near(c1.Label.Position.X.Scale, 0.238095, 1e-6) and near(c1.Label.Size.X.Scale, 0.714286, 1e-6) and near(c1.F2R_Shadow_Label.Position.X.Scale, 0.238095, 1e-6), "LOCKED : Label posé tel quel (à droite du cadenas)")
check(c2.Label.Text == "CLAIM" and c2.F2R_Shadow_Label.Text == "CLAIM" and c2.Dim.Visible == false and c2.PrizeLock.Visible == false, "zone 2 : CLAIM, sans voile ni cadenas")
check(near(c2.Label.Position.X.Scale, 0, 1e-6) and near(c2.Label.Size.X.Scale, 1, 1e-6) and near(c2.Label.Position.Y.Scale, 0.248738, 1e-6) and near(c2.F2R_Shadow_Label.Position.X.Scale, 0, 1e-6) and near(c2.F2R_Shadow_Label.Size.X.Scale, 1, 1e-6), "CLAIM : Label (et ombre) sur toute la largeur, même hauteur")
check(h3.ClaimButton.Label.Text == "LOCKED", "zone 3 : LOCKED")

section("cartes")
local first = cardsOf(z1)[1]
check(first and first.Name == "Item_01_Z1_ChocolatDeDubai" and first.Visible == true, `1re carte « {first and first.Name} »`)
local choco = cardOf(z1, "Z1_ChocolatDeDubai")
check(choco and choco.ItemName.Text == "Dubai Chocolate" and choco.Icon.Visible == true and choco.Icon.Image == ICON_TEXTURE.Z1_ChocolatDeDubai, "trouvé : Dubai Chocolate, Icon avec son image")
check(choco and sameColor(choco.Icon.ImageColor3, Color3.new(1, 1, 1)) and choco.Silhouette.Visible == false, "trouvé : Icon blanc, Silhouette cachée")
check(choco and choco.Rarity.Text == "COMMON" and hexOf(choco.Rarity.TextColor3) == "d8dbe1", `trouvé : rareté « {choco and choco.Rarity.Text} », #d8dbe1`)
check(choco and hexes(choco:FindFirstChildOfClass("UIGradient").Color) == "c8cdd5,898f98" and hexOf(choco.BackgroundColor3) == "ffffff", "Common : dégradé #c8cdd5 -> #898f98, fond blanc gardé")
local bag = cardOf(z1, "Z1_SachetSurprise")
check(bag and bag.ItemName.Text == "???" and bag.Icon.Visible == false, "pas trouvé : « ??? », Icon caché")
check(bag and bag.Silhouette.Visible == true and bag.Silhouette.Image == ICON_TEXTURE.Z1_SachetSurprise and sameColor(bag.Silhouette.ImageColor3, Color3.new(0, 0, 0)), "pas trouvé : Silhouette noire de Clément avec l'image de l'objet")
local CARD = { -- note de Clément : dégradé de fond, couleur du texte Rarity
	Common = { "c8cdd5,898f98", "d8dbe1" },
	Uncommon = { "6de9b1,25af70", "97f0c7" },
	Rare = { "6db9ff,2579c7", "97cdff" },
	Epic = { "c288f9,8342c1", "d4aafb" },
	Legendary = { "ffd45f,c79714", "ffe18d" },
	Mythic = { "ff768d,c72e48", "ff9dae" },
	Secret = { "ff4f4f,ffc831,4fe46b,44a5ff,b166f8", "ffffff" },
}
local seen, wrong = {}, {}
for _, frame in sections do
	for _, card in cardsOf(frame) do
		local rarity = card:GetAttribute("Rarity")
		local want = CARD[rarity]
		if want then
			seen[rarity] = true
			if hexes(card:FindFirstChildOfClass("UIGradient").Color) ~= want[1] or hexOf(card.Rarity.TextColor3) ~= want[2] then
				table.insert(wrong, card.Name)
			end
		end
	end
end
local seenList = {}
for rarity in seen do
	table.insert(seenList, rarity)
end
table.sort(seenList)
check(#wrong == 0 and #seenList >= 5, `couleurs de rareté des cartes ({table.concat(seenList, ", ")}) ; fausses : {table.concat(wrong, ", ")}`)

section("fiche ItemPanel et carte choisie")
check(panel.ItemName.Text == "Dubai Chocolate" and panel.Rarity.Text == "COMMON", `1re carte montrée (« {panel.ItemName.Text} », « {panel.Rarity.Text} »)`)
check(choco.Selected.Visible == true and bag.Selected.Visible == false, "Selected sur la carte choisie seulement")
check(string.match(panel.EarnsValue.Text, "^%$[%d%.]+[KMB]?/s$") ~= nil and panel.EarnsValue.Visible == true and panel.EarnsLabel.Visible == true and panel.NotFoundLabel.Visible == false, `EARNS « {panel.EarnsValue.Text} », NOT FOUND caché`)
check(panel.ClaimedLabel.Visible == true and panel.F2R_Shadow_ClaimedLabel.Visible == true and panel.ItemClaimButton.Visible == false, "trouvé : CLAIMED (et son ombre), CLAIM par objet caché")
check(panel.BigIcon.Icon.Image == ICON_TEXTURE.Z1_ChocolatDeDubai and sameColor(panel.BigIcon.Icon.ImageColor3, Color3.new(1, 1, 1)), "BigIcon : l'icône, en blanc")
click(bag)
advance(0.3)
check(bag.Selected.Visible == true and choco.Selected.Visible == false, "appui : Selected passe sur le Sachet")
check(panel.ItemName.Text == "???" and panel.Rarity.Text == "COMMON" and panel.NotFoundLabel.Visible == true, `Sachet : « ??? », « {panel.Rarity.Text} », NOT FOUND YET`)
check(panel.EarnsLabel.Visible == false and panel.EarnsValue.Visible == false, "NOT FOUND YET : EarnsLabel et EarnsValue cachés")
check(panel.ClaimedLabel.Visible == false and panel.F2R_Shadow_ClaimedLabel.Visible == false and panel.ItemClaimButton.Visible == false, "pas trouvé : ni CLAIMED ni CLAIM par objet")
check(panel.BigIcon.Icon.Image == ICON_TEXTURE.Z1_SachetSurprise and sameColor(panel.BigIcon.Icon.ImageColor3, Color3.new(0, 0, 0)), "Sachet : silhouette noire")

section("onglets")
local world, mutations = tabs.WorldTab, tabs.MutationsTab
check(world.Pressed.Visible == true and world.Relief.Visible == false and mutations.Pressed.Visible == false and mutations.Relief.Visible == true, "WORLD enfoncé, MUTATIONS en relief")
check(near(world.Label.Position.Y.Scale, 0.376222, 1e-6) and near(world.F2R_Shadow_Label.Position.Y.Scale, 0.401754, 1e-6) and near(mutations.Label.Position.Y.Scale, 0.26352, 1e-6), "Labels à leur place posée")
check(claimAll.Visible == true and bar.Visible == false, "CLAIM ALL à la place de la barre (zone 2 à réclamer)")
check(claimAll.Label.Text == "CLAIM ALL (1)" and claimAll.F2R_Shadow_Label.Text == "CLAIM ALL (1)", `« {claimAll.Label.Text} »`)
check(bar.Counter.Text == string.format("UNLOCKED %d / %d", n, Index.Total) and bar.F2R_Shadow_Counter.Text == bar.Counter.Text, `compteur « {bar.Counter.Text} », ombre pareille`)
check(lit(world.Alert), "pastille de WORLD allumée")
click(mutations)
advance(0.3)
check(mutations.Pressed.Visible == true and mutations.Relief.Visible == false and world.Pressed.Visible == false and world.Relief.Visible == true, "MUTATIONS enfoncé, WORLD en relief")
check(near(mutations.Label.Position.Y.Scale, 0.37622, 1e-6) and near(mutations.F2R_Shadow_Label.Position.Y.Scale, 0.401752, 1e-6), `MUTATIONS : Label descendu ({mutations.Label.Position.Y.Scale})`)
check(near(world.Label.Position.Y.Scale, 0.263522, 1e-6) and near(world.F2R_Shadow_Label.Position.Y.Scale, 0.289054, 1e-6), `WORLD : Label remonté ({world.Label.Position.Y.Scale})`)
local m1 = list:FindFirstChild("Zone_1")
check(m1 and #sectionsOf(list) == 6 and m1.ZoneHeader.ClaimButton.Visible == false and m1.ZoneHeader.ZonePrizeLabel.Visible == false and m1.ZoneHeader.ZonePrizeName.Visible == false and m1.ZoneHeader.PrizeIcon.Visible == false, "MUTATIONS : 6 sections, prix de zone cachés")
check(m1 and m1.ZoneHeader.ZoneBar.ZoneCount.Text == "0/12" and cardOf(m1, "Z1_ChocolatDeDubai").ItemName.Text == "???", "MUTATIONS : aucune mutation obtenue, « 0/12 », « ??? »")
click(world)
advance(0.3)
z1, z2 = list.Zone_1, list.Zone_2
h1, h2 = z1.ZoneHeader, z2.ZoneHeader
c1, c2 = h1.ClaimButton, h2.ClaimButton
check(world.Pressed.Visible == true and near(world.Label.Position.Y.Scale, 0.376222, 1e-6) and near(mutations.Label.Position.Y.Scale, 0.26352, 1e-6), "retour à WORLD : Labels à leur place posée")
check(c1.Visible == true and h1.ZonePrizeName.Visible == true and h1.PrizeIcon.Visible == true and h1.ZoneBar.ZoneCount.Text == "11/12", "WORLD : prix revenus, « 11/12 »")
check(panel.ItemName.Text == "???" and cardOf(z1, "Z1_SachetSurprise").Selected.Visible == true, "objet choisi gardé (le Sachet)")

section("réclamer : zone 1 refusée, zone 2 prête puis réclamée")
advance(1.1)
local sent = #serverCalls("ClaimIndexReward")
click(c1)
advance(0.5)
check(#serverCalls("ClaimIndexReward") == sent and (ada:GetAttribute("IndexClaimed") or "") == "", "zone 1 pas complète : rien envoyé, rien réclamé")
advance(1.1)
local before = #serverCalls("ClaimIndexReward")
click(c2)
flush()
advance(0.5)
local calls = serverCalls("ClaimIndexReward")
check(#calls == before + 1 and calls[#calls].args[1] == 2, "ClaimIndexReward(2) envoyé au serveur")
check(ada:GetAttribute("IndexClaimed") == "2", `IndexClaimed « {tostring(ada:GetAttribute("IndexClaimed"))} »`)
check(c2.Label.Text == "CLAIMED" and c2.F2R_Shadow_Label.Text == "CLAIMED" and c2.Dim.Visible == true and c2.PrizeLock.Visible == false, "zone 2 : CLAIMED, voile sans cadenas")
check(near(c2.Label.Position.X.Scale, 0, 1e-6) and near(c2.Label.Size.X.Scale, 1, 1e-6), "CLAIMED : Label sur toute la largeur")
check(claimAll.Visible == false and bar.Visible == true, "plus rien à réclamer : la barre revient")
check(not lit(world.Alert), "pastille de WORLD éteinte")

section("zone 1 complétée, CLAIM ALL")
IndexService.Discover(ada, "Z1_SachetSurprise")
flush()
advance(0.3)
check(h1.ZoneBar.ZonePercent.Text == "100%" and c1.Label.Text == "CLAIM" and near(c1.Label.Position.X.Scale, 0, 1e-6), `zone 1 prête (« {h1.ZoneBar.ZonePercent.Text} », « {c1.Label.Text} »)`)
check(cardOf(z1, "Z1_SachetSurprise").ItemName.Text ~= "???" and panel.ItemName.Text ~= "???" and panel.ClaimedLabel.Visible == true, "Sachet trouvé : carte et fiche à jour")
check(claimAll.Visible == true and claimAll.Label.Text == "CLAIM ALL (1)", `« {claimAll.Label.Text} »`)
check(bar.Counter.Text == string.format("UNLOCKED %d / %d", n + 1, Index.Total), `compteur « {bar.Counter.Text} »`)
advance(1.1)
click(claimAll)
flush()
advance(0.5)
calls = serverCalls("ClaimIndexReward")
check(#calls == before + 2 and calls[#calls].args[1] == nil, "ClaimIndexReward() (toutes les zones) envoyé au serveur")
check(ada:GetAttribute("IndexClaimed") == "1,2", `CLAIM ALL : IndexClaimed « {tostring(ada:GetAttribute("IndexClaimed"))} »`)
check(c1.Label.Text == "CLAIMED" and claimAll.Visible == false, "zone 1 réclamée")

section("défilement : ScrollThumb suit List")
list.AbsoluteWindowSize = Vector2.new(300, 100)
list.AbsoluteCanvasSize = Vector2.new(300, 400)
list.CanvasPosition = Vector2.new(0, 150)
flush()
local thumb = body.Panel.ScrollTrack.ScrollThumb
check(near(thumb.Size.Y.Scale, 0.25, 1e-6) and near(thumb.Position.Y.Scale, 0.375, 1e-6), `curseur {thumb.Size.Y.Scale} à {thumb.Position.Y.Scale}`)
check(near(thumb.Size.X.Scale, 1, 1e-6), "largeur de Clément gardée")

section("fermeture")
click(root.Window.CloseButton)
advance(1)
check(gui.Enabled == false, "écran refermé")
check(#sectionsOf(list) == 0 and list.ZoneSection.Parent == list, "sections retirées, modèle gardé")
check(not logHas("IndexController", "WARN", "client"), "IndexController : toujours aucun avertissement")
summary(`scénario {SCENARIO}`)
