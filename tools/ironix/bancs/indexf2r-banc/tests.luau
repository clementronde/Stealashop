--!nocheck
-- Banc indexf2r (L-910 point 8 ; L-917 : Index v18c ; L-930 et L-931 point 2 : Index v19) : scénario INDEXF2R_SCENARIO (f2r, renomme, apercus, sansicone, coupe, ancien),
-- voir run.sh. Attentes en littéraux : textes, couleurs de la note de Clément (docs/claude/notes/2026-12-15_index_v18c_pour_ironix.md).
advance(1000)
startServer()
local AlertBadge = sharedModule("AlertBadge", "client")
make("Decal", { Name = "ICON_TOOL_Wrench", Texture = "rbxassetid://9101" }, ICONS)
local SCENARIO = INDEXF2R_SCENARIO
if SCENARIO ~= "sansicone" then
	for zone = 1, 7 do -- L-931 : une image fixe par zone, UI_Icon_Zone<n> (littéraux : 9200 + n)
		make("Decal", { Name = `UI_Icon_Zone{zone}`, Texture = `rbxassetid://{9200 + zone}` }, ICONS)
	end
end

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
if SCENARIO == "f2r" or SCENARIO == "coupe" or SCENARIO == "sansicone" then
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
	section("contrat UI_Index sur l'écran v19 renommé")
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
	check(found == 37 and #optionalAbsent == 0, `{found} éléments trouvés, facultatifs absents : {table.concat(optionalAbsent, ", ")}`)
	summary(`scénario {SCENARIO}`)
	return
end
-- F-050 (Lot E, Features.IndexPreferV19) : deux Index F2R ensemble, la v18c (sans ZonePanel) et la v19 (avec). Allumé : la v19
-- gagne dans les deux ordres d'arrivée et quel que soit le nom ; v19coupe (interrupteur coupé) : comme avant (le premier trouvé).
if string.sub(SCENARIO, 1, 3) == "v19" then
	local function build(name, withZonePanel)
		local screen = buildIndexF2RGui(nil, name)
		if not withZonePanel then
			screen.Root.Window.Body.ZonePanel:Destroy()
		end
		local list = screen.Root.Window.Body.Panel.List
		list.AbsoluteWindowSize = Vector2.new(300, 300)
		list.AbsoluteCanvasSize = Vector2.new(300, 300)
		list.AbsolutePosition = Vector2.new(0, 0)
		list.ZoneSection.Cards.AbsolutePosition = Vector2.new(0, 0)
		list.ZoneSection.Cards.AbsoluteSize = Vector2.new(0, 0)
		screen.Parent = playerGui
		return screen
	end
	local hudGui = make("ScreenGui", { Name = "UI_HUD", ResetOnSpawn = false })
	local rail = make("Frame", { Name = "LeftRail" }, hudGui)
	make("TextButton", { Name = "IndexButton", Text = "" }, rail)
	hudGui.Parent = playerGui
	local old, new
	if SCENARIO == "v19ap" then
		old = build("UI_Index", false) -- v18c d'abord, v19 après
	elseif SCENARIO == "v19av" then
		old = build("UI_Index_F2R", true) -- v19 d'abord, v18c après
	else
		old = build("UI_Index_F2R", false) -- v19nom et v19coupe : les deux là au départ, la v18c a le nom et la place du premier
		new = build("UI_Index", true)
	end
	advance(1.5)
	startClient(ada)
	advance(0.5)
	if SCENARIO == "v19ap" then
		new = build("UI_Index_F2R", true)
	elseif SCENARIO == "v19av" then
		new = build("UI_Index", false)
	end
	advance(0.5)
	local v19, v18 = old, new
	if SCENARIO == "v19ap" then
		v19, v18 = new, old
	elseif SCENARIO == "v19nom" then
		v19, v18 = new, old
	end
	if SCENARIO == "v19coupe" then
		v19, v18 = new, old
	end
	click(hudGui.LeftRail.IndexButton)
	advance(0.5)
	local function filled(screen)
		local count = 0
		for _, child in screen.Root.Window.Body.Panel.List:GetChildren() do
			if string.sub(child.Name, 1, 5) == "Zone_" then
				count += 1
			end
		end
		return count
	end
	section(`deux Index F2R ({SCENARIO})`)
	if SCENARIO == "v19coupe" then
		check(v18.Enabled == true and filled(v18) > 0, "coupé : le premier trouvé (la v18c) s'ouvre, comme avant")
		check(v19.Enabled == false and filled(v19) == 0, "coupé : la v19 n'est pas ouverte, comme avant")
	else
		check(v19.Enabled == true and filled(v19) > 0, `la v19 s'ouvre et se remplit ({filled(v19)} zone(s))`)
		check(v18.Enabled == false and filled(v18) == 0, "la v18c reste éteinte et vide")
		click(v19.Root.Window.CloseButton)
		advance(1)
		check(v19.Enabled == false, "la v19 se referme")
	end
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
		list.AbsolutePosition = Vector2.new(0, 0)
		list.ZoneSection.Cards.AbsolutePosition = Vector2.new(0, 0) -- copié dans chaque section : rien de mesuré
		list.ZoneSection.Cards.AbsoluteSize = Vector2.new(0, 0)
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
check(SCENARIO == "sansicone" or not logHas("IndexController", "WARN", "client"), "IndexController : aucun avertissement")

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
		check(list.ZoneSection.Cards.Template.Visible == false and gui.Root.Window.Body.ItemPanel.ItemName.Text == "Dubai Chocolate", "Template et ItemPanel tels que livrés")
		check(gui.Root.Window.Body.ZonePanel.ClaimButton.Label.Text == "LOCKED" and gui.Root.Window.Body.ZonePanel.ZonePrizeLabel.Text == "ZONE 1 PRIZE", "ZonePanel tel que livré")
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

if SCENARIO == "sansicone" then
	section("sans Decal UI_Icon_Zone<n> : l'image de Clément reste, un avertissement, le reste marche")
	check(z1.ZoneHeader.ZoneIcon.Icon.Image == "rbxassetid://1" and z1.ZoneHeader.ZoneIcon.Icon.Visible == true and z1.ZoneHeader.ZoneIcon.Silhouette.Visible == false, "zone 1 : image de l'écran gardée, Icon visible, sans silhouette")
	check(logHas("UI_Icon_Zone1", "PRINT", "client") and logHas("UI_Icon_Zone6", "PRINT", "client"), "message par zone (UI_Icon_Zone1 et UI_Icon_Zone6)")
	check(z1.ZoneHeader.ZoneCount.Text == "11/12" and body.ZonePanel.ZonePrizeLabel.Text == "ZONE 1 PRIZE", "compte et ZonePanel normaux")
	summary(`scénario {SCENARIO}`)
	return
end

section("en-têtes : nom, compte, icône de zone (v19)")
local h1, h2, h3 = z1.ZoneHeader, z2.ZoneHeader, z3.ZoneHeader
check(h1.ZoneName.Text == "MINI MART" and h2.ZoneName.Text == "PIRATE PORT", `ZoneName « {h1.ZoneName.Text} », « {h2.ZoneName.Text} »`)
check(h1.ZoneCount.Text == "11/12" and h2.ZoneCount.Text == string.format("%d/%d", #Index.ByZone[2], #Index.ByZone[2]) and h3.ZoneCount.Text == string.format("0/%d", #Index.ByZone[3]), `ZoneCount « {h1.ZoneCount.Text} », « {h2.ZoneCount.Text} », « {h3.ZoneCount.Text} »`)
check(h1.F2R_Shadow_ZoneCount.Text == "11/12", "ZoneCount : ombre pareille")
check(h1:FindFirstChild("ZoneBar") == nil and h1:FindFirstChild("ClaimButton") == nil and h1:FindFirstChild("ZonePrizeName") == nil and h1:FindFirstChild("PrizeIcon") == nil, "l'en-tête v19 n'a plus ni ZoneBar, ni ClaimButton, ni prix")
local ZONE_ICON = { [1] = "rbxassetid://9201", [2] = "rbxassetid://9202", [3] = "rbxassetid://9203", [4] = "rbxassetid://9204", [5] = "rbxassetid://9205", [6] = "rbxassetid://9206" }
for zone, frame in { z1, z2, z3, z4, list.Zone_5, z6 } do
	local icon = frame.ZoneHeader.ZoneIcon
	check(icon.Icon.Image == ZONE_ICON[zone] and icon.Icon.Visible == true and icon.Silhouette.Visible == false, `zone {zone} : UI_Icon_Zone{zone} (« {icon.Icon.Image} »), Icon visible, sans silhouette`)
end
check(z3.ZoneHeader.ZoneIcon.Icon.Image ~= ICON_TEXTURE.Z3_TraineauDuPereNoel and z2.ZoneHeader.ZoneIcon.Icon.Image ~= ICON_TEXTURE.Z2_Kraken, "plus l'objet le plus rare (zone 1 : Ticket gagnant, ex.)")

section("ZonePanel : la zone qui domine la liste (V0), prix et ClaimButton")
local zp = body.ZonePanel
local cb = zp.ClaimButton
local scrolls = 0
local function scrollTo(zone) -- Cards de la zone voulue en haut de la fenêtre (300 de haut), les autres 200 plus bas ou plus haut
	for _, frame in sectionsOf(list) do
		frame.Cards.AbsolutePosition = Vector2.new(0, (frame.LayoutOrder - zone) * 200)
		frame.Cards.AbsoluteSize = Vector2.new(400, 200)
	end
	scrolls += 1
	list.CanvasPosition = Vector2.new(0, scrolls) -- déclenche la mesure
	flush()
	advance(0.1)
end
check(zp.Visible == true and zp.ZonePrizeLabel.Text == "ZONE 1 PRIZE" and zp.ZonePrizeName.Text == "WRENCH" and zp.PrizeIcon.Icon.Image == "rbxassetid://9101", `zone 1 d'abord (rien de mesuré) : « {zp.ZonePrizeLabel.Text} », « {zp.ZonePrizeName.Text} », icône ICON_TOOL_Wrench`)
check(cb.Label.Text == "LOCKED" and cb.F2R_Shadow_Label.Text == "LOCKED" and cb.Dim.Visible == true and cb.PrizeLock.Visible == true, "zone 1 : LOCKED, voile et cadenas")
check(near(cb.Label.Position.X.Scale, 0.090226, 1e-6) and near(cb.Label.Size.X.Scale, 0.93985, 1e-6) and near(cb.F2R_Shadow_Label.Position.X.Scale, 0.090226, 1e-6), "LOCKED : Label posé tel quel (à droite du cadenas)")
scrollTo(2) -- zone 2 : 200 visibles ; zone 1 : 0 ; zone 3 : 100
check(zp.ZonePrizeLabel.Text == "ZONE 2 PRIZE", `défilé sur la zone 2 : « {zp.ZonePrizeLabel.Text} »`)
check(cb.Label.Text == "CLAIM" and cb.F2R_Shadow_Label.Text == "CLAIM" and cb.Dim.Visible == false and cb.PrizeLock.Visible == false, "zone 2 : CLAIM, sans voile ni cadenas")
check(near(cb.Label.Position.X.Scale, 0, 1e-6) and near(cb.Label.Size.X.Scale, 1, 1e-6) and near(cb.Label.Position.Y.Scale, 0.248738, 1e-6) and near(cb.F2R_Shadow_Label.Position.X.Scale, 0, 1e-6) and near(cb.F2R_Shadow_Label.Size.X.Scale, 1, 1e-6), "CLAIM : Label (et ombre) sur toute la largeur, même hauteur")
scrollTo(3)
check(zp.ZonePrizeLabel.Text == "ZONE 3 PRIZE" and cb.Label.Text == "LOCKED" and near(cb.Label.Position.X.Scale, 0.090226, 1e-6), "zone 3 : LOCKED, Label revenu à sa place")
-- à cheval : la zone 2 montre 200 de haut dans la fenêtre (60 à 260), la zone 1 montre 60, la zone 3 montre 40
for _, frame in sectionsOf(list) do
	frame.Cards.AbsolutePosition = Vector2.new(0, (frame.LayoutOrder - 2) * 200 + 60) -- zone 2 de 60 à 260 (200), zone 3 de 260 à 460 (40), zone 1 de -140 à 60 (60)
end
scrolls += 1
list.CanvasPosition = Vector2.new(0, scrolls)
flush()
advance(0.1)
check(zp.ZonePrizeLabel.Text == "ZONE 2 PRIZE", `à cheval : la zone 2 (200 contre 60 et 40) : « {zp.ZonePrizeLabel.Text} »`)
scrollTo(1)
check(zp.ZonePrizeLabel.Text == "ZONE 1 PRIZE" and cb.Label.Text == "LOCKED", "retour en haut : zone 1")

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
check(panel.ItemName.Text == "Dubai Chocolate" and panel:FindFirstChild("Rarity") == nil and panel:FindFirstChild("ClaimedLabel") == nil, `1re carte montrée (« {panel.ItemName.Text} »), sans Rarity ni ClaimedLabel`)
check(choco.Selected.Visible == true and bag.Selected.Visible == false, "Selected sur la carte choisie seulement")
check(string.match(panel.EarnsValue.Text, "^%$[%d%.]+[KMB]?/s$") ~= nil and panel.EarnsValue.Visible == true and panel.EarnsLabel.Visible == true and panel.NotFoundLabel.Visible == false, `EARNS « {panel.EarnsValue.Text} », NOT FOUND caché`)
check(panel.ItemClaimButton.Visible == false, "CLAIM par objet caché")
check(panel.BigIcon.Icon.Image == ICON_TEXTURE.Z1_ChocolatDeDubai and sameColor(panel.BigIcon.Icon.ImageColor3, Color3.new(1, 1, 1)), "BigIcon : l'icône, en blanc")
click(bag)
advance(0.3)
check(bag.Selected.Visible == true and choco.Selected.Visible == false, "appui : Selected passe sur le Sachet")
check(panel.ItemName.Text == "???" and panel.NotFoundLabel.Visible == true, "Sachet : « ??? », NOT FOUND YET")
check(panel.EarnsLabel.Visible == false and panel.EarnsValue.Visible == false, "NOT FOUND YET : EarnsLabel et EarnsValue cachés")
check(panel.ItemClaimButton.Visible == false, "pas trouvé : pas de CLAIM par objet")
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
check(m1 and #sectionsOf(list) == 6 and zp.Visible == false, "MUTATIONS : 6 sections, ZonePanel caché")
check(m1 and m1.ZoneHeader.ZoneCount.Text == "0/12" and cardOf(m1, "Z1_ChocolatDeDubai").ItemName.Text == "???", "MUTATIONS : aucune mutation obtenue, « 0/12 », « ??? »")
click(world)
advance(0.3)
z1, z2 = list.Zone_1, list.Zone_2
h1, h2 = z1.ZoneHeader, z2.ZoneHeader
check(world.Pressed.Visible == true and near(world.Label.Position.Y.Scale, 0.376222, 1e-6) and near(mutations.Label.Position.Y.Scale, 0.26352, 1e-6), "retour à WORLD : Labels à leur place posée")
check(zp.Visible == true and zp.ZonePrizeLabel.Text == "ZONE 1 PRIZE" and h1.ZoneCount.Text == "11/12", "WORLD : ZonePanel revenu (zone 1), « 11/12 »")
check(panel.ItemName.Text == "???" and cardOf(z1, "Z1_SachetSurprise").Selected.Visible == true, "objet choisi gardé (le Sachet)")

section("réclamer : zone 1 refusée, zone 2 prête puis réclamée")
advance(1.1)
scrollTo(1)
local sent = #serverCalls("ClaimIndexReward")
click(cb)
advance(0.5)
check(#serverCalls("ClaimIndexReward") == sent and (ada:GetAttribute("IndexClaimed") or "") == "", "zone 1 pas complète : rien envoyé, rien réclamé")
advance(1.1)
scrollTo(2)
local before = #serverCalls("ClaimIndexReward")
click(cb)
flush()
advance(0.5)
local calls = serverCalls("ClaimIndexReward")
check(#calls == before + 1 and calls[#calls].args[1] == 2, "ClaimIndexReward(2) envoyé au serveur (zone du ZonePanel)")
check(ada:GetAttribute("IndexClaimed") == "2", `IndexClaimed « {tostring(ada:GetAttribute("IndexClaimed"))} »`)
check(cb.Label.Text == "CLAIMED" and cb.F2R_Shadow_Label.Text == "CLAIMED" and cb.Dim.Visible == true and cb.PrizeLock.Visible == false, "zone 2 : CLAIMED, voile sans cadenas")
check(near(cb.Label.Position.X.Scale, 0, 1e-6) and near(cb.Label.Size.X.Scale, 1, 1e-6), "CLAIMED : Label sur toute la largeur")
check(claimAll.Visible == false and bar.Visible == true, "plus rien à réclamer : la barre revient")
check(not lit(world.Alert), "pastille de WORLD éteinte")

section("zone 1 complétée, CLAIM ALL")
IndexService.Discover(ada, "Z1_SachetSurprise")
flush()
advance(0.3)
scrollTo(1)
check(h1.ZoneCount.Text == "12/12" and cb.Label.Text == "CLAIM" and near(cb.Label.Position.X.Scale, 0, 1e-6), `zone 1 prête (« {h1.ZoneCount.Text} », « {cb.Label.Text} »)`)
check(cardOf(z1, "Z1_SachetSurprise").ItemName.Text ~= "???" and panel.ItemName.Text ~= "???", "Sachet trouvé : carte et fiche à jour")
check(claimAll.Visible == true and claimAll.Label.Text == "CLAIM ALL (1)", `« {claimAll.Label.Text} »`)
check(bar.Counter.Text == string.format("UNLOCKED %d / %d", n + 1, Index.Total), `compteur « {bar.Counter.Text} »`)
advance(1.1)
click(claimAll)
flush()
advance(0.5)
calls = serverCalls("ClaimIndexReward")
check(#calls == before + 2 and calls[#calls].args[1] == nil, "ClaimIndexReward() (toutes les zones) envoyé au serveur")
check(ada:GetAttribute("IndexClaimed") == "1,2", `CLAIM ALL : IndexClaimed « {tostring(ada:GetAttribute("IndexClaimed"))} »`)
check(cb.Label.Text == "CLAIMED" and claimAll.Visible == false, "zone 1 réclamée")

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
