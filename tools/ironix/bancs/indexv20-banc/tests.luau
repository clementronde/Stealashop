--!nocheck
-- Banc indexv20 (L-1064) : scénario SCENARIO, voir run.sh. Attentes en littéraux, relevées dans la note de Clément
-- (docs/claude/notes/2026-12-26_index_v20.md), son écran et sa table ; jamais recalculées avec le code testé.
advance(1000)
startServer()

if SCENARIO == "table" then
	section("Config/IndexVisual : la table de Clément, telle quelle")
	local mine = sharedModule("Config/IndexVisual")
	local his = requireModule(moduleScript(SHARED, "IndexVisualClement", "banc/IndexVisualClement"), "server")
	local compared, differ = 0, {}
	local function compare(a, b, path)
		if type(a) ~= "table" or type(b) ~= "table" then
			compared += 1
			if a ~= b then
				table.insert(differ, path)
			end
			return
		end
		for key in a do
			compare(a[key], b[key], `{path}.{key}`)
		end
		for key in b do
			if a[key] == nil then
				table.insert(differ, `{path}.{key}`)
			end
		end
	end
	compare(mine, his, "IndexVisual")
	check(#differ == 0 and compared > 800, `{compared} valeurs pareilles ; différentes : {table.concat(differ, ", ")}`)
	check(table.isfrozen(mine) and table.isfrozen(mine.Items.Z1_ChocolatDeDubai.Box), "table gelée, comme les autres Config")
	section("chaque objet des 12 zones a son entrée")
	local shown, missing, inZone, badLines = 0, {}, {}, {}
	check(Index.ZoneCount == 12, `12 zones ({Index.ZoneCount})`)
	for zone = 1, 12 do
		check(#Index.ByZone[zone] == 12, `zone {zone} : 12 objets pour 12 places ({#Index.ByZone[zone]})`)
		check(mine.Zones[zone] ~= nil and mine.Prizes[Index.ZoneRewardIcon(zone)] ~= nil, `zone {zone} : cadrage de l'icône de zone et du prix ({Index.ZoneRewardIcon(zone)})`)
		for _, item in Index.ByZone[zone] do
			shown += 1
			inZone[item.Id] = true
			local visual = mine.Items[item.Id]
			if visual == nil then
				table.insert(missing, item.Id)
			elseif select(2, string.gsub(visual.Card, "\n", "")) > 2 or select(2, string.gsub(visual.Panel, "\n", "")) > 1 then
				table.insert(badLines, item.Id)
			end
		end
	end
	check(shown == 144 and #missing == 0, `144 objets montrés ({shown}) ; sans entrée : {table.concat(missing, ", ")}`)
	check(#badLines == 0, `3 lignes au plus sur la carte, 2 dans la fiche ; fautifs : {table.concat(badLines, ", ")}`)
	local unused = {}
	for id in mine.Items do
		if not inZone[id] then
			table.insert(unused, id)
		end
	end
	check(#unused == 0, `aucune entrée sans objet : {table.concat(unused, ", ")}`)
	section("le compteur : 144, sans l'objet sans zone (Cantin 26/12)")
	local extra = {}
	for _, item in Index.Listed do
		if not inZone[item.Id] then
			table.insert(extra, item.Id)
		end
	end
	check(Index.Total == 144 and #extra == 0 and #Index.Secrets == 1 and Index.Secrets[1].Id == "Secret_ToilettesEnOr" and Index.CountAll({ Secret_ToilettesEnOr = 1, Z1_ChocolatDeDubai = 1 }) == 1 and Index.Encode({ Secret_ToilettesEnOr = 1 }) == "Secret_ToilettesEnOr", `Index.Total {Index.Total} ; hors des sections : {table.concat(extra, ", ")}`)
	summary(`scénario {SCENARIO}`)
	return
end

if SCENARIO == "contrat" then
	-- Comme ContractChecker.checkScreen : chaque segment cherché parmi les descendants, doublons, classe, Template caché.
	local UI = sharedModule("Contract/UI")
	local Find = sharedModule("Contract/Find")
	local screen = buildIndexV20Gui(nil, "UI_Index")
	section("contrat UI_Index sur l'écran v20")
	local reds, absent, found = {}, {}, 0
	for _, def in UI.Screens do
		if def.Name ~= "UI_Index" then
			continue
		end
		for _, element in def.Elements do
			local current = screen
			for segment in string.gmatch(element.Path, "[^%.]+") do
				local matches = Find.all(current, segment)
				if #matches ~= 1 then
					if #matches > 1 or not element.Optional then
						table.insert(reds, `{element.Path} : {#matches} « {segment} »`)
					else
						table.insert(absent, element.Path)
					end
					current = nil
					break
				end
				current = matches[1]
			end
			if current then
				found += 1
				if element.Class and not current:IsA(element.Class) then
					table.insert(reds, `{element.Path} : {current.ClassName}`)
				end
				if element.Template and current.Visible then
					table.insert(reds, `{element.Path} visible (Template)`)
				end
			end
		end
	end
	for _, descendant in screen:GetDescendants() do
		if table.find(UI.ReservedNames, descendant.Name) then
			table.insert(reds, `{descendant.Name} : nom réservé`)
		end
	end
	print("INFO facultatifs absents : " .. table.concat(absent, ", "))
	check(#reds == 0 and found >= 30, `0 rouge, {found} éléments trouvés ({table.concat(reds, " ; ")})`)
	summary(`scénario {SCENARIO}`)
	return
end

for zone = 1, 12 do
	make("Decal", { Name = `UI_Icon_Zone{zone}`, Texture = `rbxassetid://{9200 + zone}` }, ICONS)
end
make("Decal", { Name = "ICON_TOOL_Wrench", Texture = "rbxassetid://9101" }, ICONS)
make("Decal", { Name = "ICON_WHEEL_Cash", Texture = "rbxassetid://9102" }, ICONS)

-- Zone 1 complète sauf le Sachet surprise, zone 2 complète.
local data = newProfile()
local owned = 0
for _, zone in { 1, 2 } do
	for _, item in Index.ByZone[zone] do
		if item.Id ~= "Z1_SachetSurprise" then
			owned += 1
			addItem(data, `a-{owned}`, item.Id, nil, zone, 500)
		end
	end
end
local ada = join("Ada", data)
local playerGui = ada:FindFirstChild("PlayerGui")
local f2r = buildIndexF2RGui(playerGui, "UI_Index_F2R")
local ON = SCENARIO == "v20" or SCENARIO == "renomme" or SCENARIO == "dev"
local gui = nil
if SCENARIO ~= "absent" then
	gui = buildIndexV20Gui(playerGui, if SCENARIO == "renomme" or SCENARIO == "coupenom" then "UI_Index" else "UI_Index_v20")
end
if SCENARIO == "coupenom" then
	f2r:Destroy()
end
local preview = nil
if ON then
	preview = buildIndexV20Gui(playerGui, "_PHONE_CLAUDE") -- aperçu de Clément : même attribut UiLot, jamais lu
end
local hud = make("ScreenGui", { Name = "UI_HUD", ResetOnSpawn = false })
local rail = make("Frame", { Name = "LeftRail" }, hud)
make("TextButton", { Name = "IndexButton", Text = "" }, rail)
hud.Parent = playerGui
advance(1.5)

local function snapshot(screen) -- tout ce que le code pourrait changer dans l'écran
	local out = {}
	for _, inst in screen:GetDescendants() do
		table.insert(out, `{inst:GetFullName()} {tostring(inst.Visible)} {tostring(inst.Text)} {tostring(inst.Image)} {tostring(inst.Position)} {tostring(inst.Size)}`)
	end
	local count = 0
	for _ in screen:GetAttributes() do
		count += 1
	end
	table.insert(out, `attributs {count}`)
	return table.concat(out, "\n")
end
local delivered = if gui then snapshot(gui) else ""
local previewDelivered = if preview then snapshot(preview) else ""
startClient(ada)
advance(0.5)
local listeningClosed = #USER_INPUT.InputBegan.handlers + #USER_INPUT.InputChanged.handlers + #USER_INPUT.InputEnded.handlers

local Find = sharedModule("Contract/Find")
local function at(root, path)
	return Find.path(root, path)
end
local function zoneFrames(list)
	local out = {}
	for _, child in list:GetChildren() do
		if string.match(child.Name, "^Zone_%d+$") then
			table.insert(out, child)
		end
	end
	return out
end
local function cardOf(list, zone, id)
	for _, card in at(list, `Zone_{zone}`).Cards:GetChildren() do
		if string.match(card.Name, "^Item_%d+_(.+)$") == id then
			return card
		end
	end
	return nil
end
local function place(object, x, y, w, h)
	local p, s = object.Position, object.Size
	return near(p.X.Scale, x, 2e-6) and near(p.Y.Scale, y, 2e-6) and near(s.X.Scale, w, 2e-6) and near(s.Y.Scale, h, 2e-6) and p.X.Offset == 0 and s.X.Offset == 0
end
local function hexOf(color)
	return string.format("%02x%02x%02x", math.round(color.R * 255), math.round(color.G * 255), math.round(color.B * 255))
end
local function both(root, name, text) -- texte et son ombre
	return at(root, name).Text == text and at(root, "F2R_Shadow_" .. name).Text == text
end

local sentAtOpen = #serverCalls("ClaimIndexReward")
click(hud.LeftRail.IndexButton)
advance(0.5)
section("démarrage")
check(not logHas("[Loader", "WARN") and not logHas("IndexController", "WARN", "client") and not logHas("IndexV20", "WARN", "client"), "aucun module en échec, aucun avertissement")

if not ON then
	if SCENARIO == "coupenom" then
		section("coupé mais renommé UI_Index : l'Index d'avant l'ouvre, sans le rendu de la v20 (dit dans le rapport)")
		local list = at(gui, "List")
		check(gui.Enabled == true and #zoneFrames(list) == 12, "l'écran s'ouvre et se remplit")
		check(at(cardOf(list, 1, "Z1_ChocolatDeDubai"), "ItemName").Text == "Dubai Chocolate" and at(gui, "Counter").Text == "UNLOCKED 23 / 144", "textes de l'Index d'avant : nom sur une ligne, « UNLOCKED 23 / 144 »")
		check(at(at(list, "Zone_3"), "ZoneHeader.Backdrop").Image == at(at(list, "Zone_1"), "ZoneHeader.Backdrop").Image, "le même fond pour toutes les zones")
		summary(`scénario {SCENARIO}`)
		return
	end
	section("l'Index d'avant, exactement")
	local list = at(f2r, "List")
	local zones = if SCENARIO == "prod" then 6 else 12
	check(f2r.Enabled == true and #zoneFrames(list) == zones, `UI_Index_F2R ouvert, {zones} zones`)
	check(at(cardOf(list, 1, "Z1_ChocolatDeDubai"), "ItemName").Text == "Dubai Chocolate" and at(cardOf(list, 1, "Z1_ChocolatDeDubai"), "Rarity").Text == "COMMON", "cartes d'avant (« Dubai Chocolate », « COMMON »)")
	check(at(at(list, "Zone_1"), "ZoneName").Text == "MINI MART" and at(at(list, "Zone_1"), "ZoneCount").Text == "11/12", "en-tête d'avant")
	check(at(f2r, "Counter").Text == (if SCENARIO == "prod" then "UNLOCKED 23 / 72" else "UNLOCKED 23 / 144"), `compteur d'avant « {at(f2r, "Counter").Text} »`)
	check(at(f2r, "ZonePrizeName").Text == "WRENCH", "prix d'avant « WRENCH »")
	check(#USER_INPUT.InputChanged.handlers + #USER_INPUT.InputBegan.handlers + #USER_INPUT.InputEnded.handlers == listeningClosed, "aucune écoute d'entrée de plus")
	if gui then
		check(gui.Enabled == false and snapshot(gui) == delivered, "UI_Index_v20 éteint, rien n'y a changé (textes, images, places, attributs)")
	end
	click(at(f2r, "CloseButton"))
	advance(1)
	check(f2r.Enabled == false, "refermé")
	summary(`scénario {SCENARIO}`)
	return
end

local list = at(gui, "List")
local panel, zp, bar, claimAll = at(gui, "ItemPanel"), at(gui, "ZonePanel"), at(gui, "UnlockedBar"), at(gui, "ClaimAllButton")

section("la v20 s'ouvre, les autres restent éteints")
check(gui.Enabled == true, `{gui.Name} ouvert`)
check(f2r.Enabled == false and #zoneFrames(at(f2r, "List")) == 0, "UI_Index_F2R éteint et vide")
check(preview.Enabled == false and snapshot(preview) == previewDelivered, "_PHONE_CLAUDE (même attribut UiLot) pas touché")
check(#zoneFrames(list) == 12 and at(list, "ZoneSection").Visible == false, "12 sections, modèle caché")

if SCENARIO == "dev" then
	check(bar.Counter.Text == "23 / 144" and at(cardOf(list, 1, "Z1_ChocolatDeDubai"), "ItemName").Text == "Dubai\nChocolate", `réglages du DEV : la v20 remplie, « {bar.Counter.Text} »`)
	summary(`scénario {SCENARIO}`)
	return
end

if SCENARIO == "renomme" then
	check(at(cardOf(list, 1, "Z1_ChocolatDeDubai"), "ItemName").Text == "Dubai\nChocolate" and bar.Counter.Text == "23 / 144", "rempli comme la v20")
	check(gui:GetAttribute("Blur") == nil and gui:GetAttribute("HideHud") == nil, "UI_Index : listes de Config/UiMotion, aucun attribut posé")
	section("un vieil Index arrivé après reste éteint")
	local late = buildIndexF2RGui(playerGui, "UI_Index_F2R")
	late.Enabled = true
	late.Parent = nil
	late.Parent = playerGui
	advance(0.2)
	check(late.Enabled == false and #zoneFrames(at(late, "List")) == 0 and gui.Enabled == true, "la v20 reste branchée et ouverte")
	section("écran recréé (ResetOnSpawn, renvoi de StarterGui)")
	gui:Destroy()
	local again = buildIndexV20Gui(nil, "UI_Index")
	again.Parent = playerGui
	advance(0.5)
	check(again.Enabled == false, "fermé jusqu'au bouton")
	click(hud.LeftRail.IndexButton)
	advance(0.5)
	check(again.Enabled == true and #zoneFrames(at(again, "List")) == 12, "le bouton l'ouvre et il se remplit")
	USER_INPUT.InputChanged:Fire(pointer("MouseWheel", 200, 100, -1))
	advance(0.5)
	check(at(again, "List").CanvasPosition.Y == 300, `molette : une seule écoute, une seule zone ({at(again, "List").CanvasPosition.Y})`)
	summary(`scénario {SCENARIO}`)
	return
end

section("fonds : une image par rareté et par zone")
local CARD = { Common = "img:u7176210", Uncommon = "img:uc173362", Rare = "img:u1dd4728", Epic = "img:u18d7d2e", Legendary = "img:u64a8636", Mythic = "img:u3082b0f", Secret = "img:u5c37cc0", Divine = "img:u7b12829" }
local TEXT = { Common = { "Common", "ffffff" }, Uncommon = { "Uncommon", "a9ffd6" }, Rare = { "Rare", "b9e6ff" }, Epic = { "Epic", "ecd0ff" }, Legendary = { "Legendary", "fff0a0" }, Mythic = { "Mythic", "ffd0d8" }, Secret = { "Secret", "ffffff" }, Divine = { "Divine", "fff6cf" } }
local seen, wrong, images = {}, {}, {}
for _, frame in zoneFrames(list) do
	for _, card in frame.Cards:GetChildren() do
		local rarity = card:GetAttribute("Rarity")
		if rarity then
			local image = card.Backdrop.Image
			seen[rarity] = true
			images[image] = rarity
			local text = TEXT[rarity]
			if image ~= CARD[rarity] or text == nil or not both(card, "Rarity", text[1]) or hexOf(at(card, "Rarity").TextColor3) ~= text[2] then
				table.insert(wrong, card.Name)
			end
		end
	end
end
local kinds, pictures = 0, 0
for _ in seen do
	kinds += 1
end
for _ in images do
	pictures += 1
end
check(#wrong == 0 and kinds == 8 and pictures == 8, `8 raretés, 8 fonds, texte « Uncommon » et sa couleur ; fausses : {table.concat(wrong, ", ")}`)
local HEADER = { [1] = "img:ua176f46", [3] = "img:u76b2784", [10] = "img:u49fce37", [12] = "img:uaf26293" }
for zone, image in HEADER do
	check(at(at(list, `Zone_{zone}`), "ZoneHeader.Backdrop").Image == image, `en-tête de la zone {zone} : {image}`)
end
check(panel.Backdrop.Image == "img:uc296624" and zp.Backdrop.Image == "img:uc9bf281", "fiche Item_Common, prix Prize_1")

section("en-tête : disposition Z<n>, un mot par ligne, icône cadrée")
local h1, h12 = at(list, "Zone_1.ZoneHeader"), at(list, "Zone_12.ZoneHeader")
check(both(h1, "ZoneName", "MINI\nMART") and place(at(h1, "ZoneName"), 0.02381, 0.034913, 0.952381, 0.137143), "zone 1 : « MINI / MART », places Z1")
check(place(at(h12, "ZoneName"), 0.02381, 0.0388, 0.952381, 0.048946), "zone 12 : places Z12")
check(both(h1, "ZoneCount", "11/12") and both(at(list, "Zone_2.ZoneHeader"), "ZoneCount", "12/12"), "comptes 11/12 et 12/12, ombres pareilles")
local z3 = at(list, "Zone_3.ZoneHeader")
check(at(z3, "ZoneIcon.Icon").Image == "rbxassetid://9203" and place(at(z3, "ZoneIcon.Icon"), -0.09538, -0.09538, 1.19076, 1.19076), "zone 3 : UI_Icon_Zone3, dessin à la taille de sa case")
check(at(z3, "ShadowBox.IconShadow").Image == "rbxassetid://9203" and place(at(z3, "ShadowBox.IconShadow"), -0.09538, -0.09538, 1.19076, 1.19076), "zone 3 : ombre pareille")

section("cartes : L1, L2, L3, cadrage et ombres")
local choco, bag, melon, sigma = cardOf(list, 1, "Z1_ChocolatDeDubai"), cardOf(list, 1, "Z1_SachetSurprise"), cardOf(list, 1, "Z1_PastequeMewing"), cardOf(list, 1, "Z1_BoissonSigma")
check(both(choco, "ItemName", "Dubai\nChocolate") and place(at(choco, "ItemName"), 0.057545, 0.050005, 0.88491, 0.306985), "2 lignes : L2")
check(both(melon, "ItemName", "Mewing\nWater-\nmelon") and place(at(melon, "ItemName"), 0.057545, 0.004669, 0.88491, 0.449654), "3 lignes : L3")
check(both(sigma, "ItemName", "Sigma Drink") and place(at(sigma, "ItemName"), 0.057545, 0.05913, 0.88491, 0.153492), "1 ligne : L1")
check(place(at(choco, "IconBox"), 0.063939, 0.351191, 0.872123, 0.478939) and place(at(choco, "ShadowBox"), 0.076726, 0.38578, 0.872123, 0.478939), "L2 : cases de l'icône et de son ombre")
for _, path in { "IconBox.Icon", "ShadowBox.IconShadow" } do
	local image = at(choco, path)
	check(image.Image == ICON_TEXTURE.Z1_ChocolatDeDubai and place(image, 0.177183, -0.031058, 0.645634, 1.059996), `L2 : {path} cadrée`)
end
check(at(choco, "Icon").Visible == true and at(choco, "Silhouette").Visible == false and choco.Selected.Visible == true, "trouvé et choisi")
check(both(bag, "ItemName", "???") and place(at(bag, "ItemName"), 0.057545, 0.05913, 0.88491, 0.153492), "pas trouvé : « ??? », L1")
check(at(bag, "Silhouette").Visible == true and at(bag, "Silhouette").Image == ICON_TEXTURE.Z1_SachetSurprise and at(bag, "Icon").Visible == false and at(bag, "IconShadow").Image == ICON_TEXTURE.Z1_SachetSurprise, "pas trouvé : Silhouette et ombre de l'objet")

section("fiche : L1, L2, M, mutations")
check(both(panel, "ItemName", "Dubai Chocolate") and place(at(panel, "ItemName"), 0.075758, 0.558336, 0.848485, 0.13558), "1 ligne sans mutation : L1")
check(both(panel, "DetailMutations", ""), "sans mutation : rien (plus de « No mutation yet »)")
check(place(at(panel, "BigIcon"), 0.151515, 0.081081, 0.69697, 0.45045) and place(at(panel, "BigIcon.Icon"), 0.211958, -0.031058, 0.576085, 1.059996) and at(panel, "IconShadow").Image == ICON_TEXTURE.Z1_ChocolatDeDubai, "L1 : grande icône cadrée, ombre pareille")
check(both(panel, "EarnsValue", "$3/s") and at(panel, "NotFoundLabel").Visible == false, `gain « {at(panel, "EarnsValue").Text} »`)
click(melon)
advance(0.3)
check(both(panel, "ItemName", "Mewing\nWatermelon") and place(at(panel, "ItemName"), 0.075758, 0.463964, 0.848485, 0.234234) and melon.Selected.Visible == true and choco.Selected.Visible == false, "2 lignes : L2, carte choisie")
click(bag)
advance(0.3)
check(both(panel, "ItemName", "???") and at(panel, "NotFoundLabel").Visible == true and at(panel, "EarnsValue").Visible == false and at(panel, "F2R_Shadow_EarnsValue").Visible == false and hexOf(at(panel, "BigIcon.Icon").ImageColor3) == "000000", "pas trouvé : « ??? », NOT FOUND YET, silhouette")
do
	local Mutations = sharedModule("IndexMutations", "client")
	local book = {}
	Mutations.Note(book, "Z1_ChocolatDeDubai", { Effect = "Gold" }, 1)
	Mutations.Note(book, "Z1_ChocolatDeDubai", { Effect = "Shiny" }, 1)
	ada:SetAttribute(Mutations.Attribute, Mutations.Encode(book))
	flush()
end
click(cardOf(list, 1, "Z1_ChocolatDeDubai"))
advance(0.3)
check(both(panel, "DetailMutations", "Shiny · Gold") and place(at(panel, "ItemName"), 0.075758, 0.436714, 0.848485, 0.13558) and place(at(panel, "BigIcon.Icon"), 0.286849, -0.031058, 0.426302, 1.059996), `mutations « {at(panel, "DetailMutations").Text} » : L1M`)

section("objet hors de la table : son nom, L1, image entière")
do
	local V20 = requireModule(CONTROLLERS.UI.IndexV20, "client")
	local card, big, box = V20.Visual({ Id = "Z99_Inconnu", DisplayName = "Brand New Item" })
	check(card == "Brand New Item" and big == "Brand New Item" and V20.Lines(card) == 1 and box[1] == 0 and box[2] == 0 and box[3] == 1 and box[4] == 1, "« Brand New Item », 1 ligne, { 0, 0, 1, 1 }")
	local icon = at(sigma, "Icon")
	local clone = icon:Clone()
	V20.Fit(clone, box, 1.28027)
	check(place(clone, 0.109457, 0, 0.781085, 1), "image entière centrée, en entier dans la case")
end

section("compteur, barre, pastilles, onglets")
check(both(bar, "Counter", "23 / 144") and near(at(bar, "Fill").Size.X.Scale, 23 / 144, 1e-6), `« {bar.Counter.Text} »`)
check(claimAll.Visible == true and bar.Visible == false and both(claimAll, "Label", "CLAIM ALL (1)"), "CLAIM ALL (1) à la place de la barre")
local world, mutations = at(gui, "Tabs.WorldTab"), at(gui, "Tabs.MutationsTab")
check(world.Pressed.Visible == true and mutations.Pressed.Visible == false and near(at(world, "Label").Position.Y.Scale, 0.2213, 1e-6), "WORLD enfoncé, à sa place")

section("défilement : la liste s'arrête toujours sur une zone")
local function y()
	return list.CanvasPosition.Y
end
local function prize()
	return at(zp, "ZonePrizeLabel").Text
end
local thumb = at(gui, "ScrollTrack.ScrollThumb")
check(y() == 0 and prize() == "ZONE 1 PRIZE", "ouvert sur la zone 1")
check(near(list.CanvasSize.Y.Scale, 12, 1e-6) and near(thumb.Size.Y.Scale, 0.125, 1e-6) and near(thumb.Position.Y.Scale, 0, 1e-6), `12 pages, curseur 0,125 ({thumb.Size.Y.Scale})`)
USER_INPUT.InputChanged:Fire(pointer("MouseWheel", 200, 100, -1))
advance(0.5)
check(y() == 300 and prize() == "ZONE 2 PRIZE" and zp.Backdrop.Image == "img:u4307172", `un cran de molette : la zone 2 (canevas {y()}), prix et fond de la zone 2`)
USER_INPUT.InputChanged:Fire(pointer("MouseWheel", 200, 100, -1))
USER_INPUT.InputChanged:Fire(pointer("MouseWheel", 200, 100, -1))
advance(0.5)
check(y() == 900, `deux crans de suite : deux zones ({y()})`)
USER_INPUT.InputChanged:Fire(pointer("MouseWheel", 200, 100, 1))
advance(0.5)
check(y() == 600 and prize() == "ZONE 3 PRIZE", `un cran vers le haut : la zone 3 ({y()})`)
USER_INPUT.InputChanged:Fire(pointer("MouseWheel", 900, 100, 1))
advance(0.5)
check(y() == 600, "molette hors de la liste : rien")
for _ = 1, 4 do
	USER_INPUT.InputChanged:Fire(pointer("MouseWheel", 200, 100, -0.25))
end
advance(0.5)
check(y() == 900, `quatre quarts de cran (pavé tactile) : une zone ({y()})`)
local function swipe(fromY, toY, state)
	local finger = pointer("Touch", 200, fromY)
	USER_INPUT.InputBegan:Fire(finger)
	finger.Position = Vector3.new(200, toY, 0)
	USER_INPUT.InputChanged:Fire(finger)
	list.CanvasPosition = Vector2.new(0, y() + (fromY - toY)) -- la liste de Roblox suit le doigt
	advance(0.3)
	local held = y()
	finger.UserInputState = state or "Enum.UserInputState.End"
	USER_INPUT.InputEnded:Fire(finger)
	return held
end
check(swipe(250, 150) == 1000, "doigt posé : la liste suit, pas de recalage")
check(list.ScrollingEnabled == false, "au relâché : élan coupé pendant le glissement")
advance(0.5)
check(y() == 1200 and list.ScrollingEnabled == true and prize() == "ZONE 5 PRIZE", `glissement vers le haut : la zone 5 ({y()}), défilement rendu`)
swipe(150, 340)
advance(0.5)
check(y() == 900, `glissement vers le bas, même long : une seule zone ({y()})`)
swipe(200, 180)
advance(0.5)
check(y() == 900, `petit glissement (20 px sur 300) : revient à sa zone ({y()})`)
swipe(250, 150, "Enum.UserInputState.Cancel")
advance(0.5)
check(y() == 900, "geste annulé par le système : revient à sa zone")
list.CanvasPosition = Vector2.new(0, 1390)
advance(0.05)
list.CanvasPosition = Vector2.new(0, 1400)
advance(0.6)
check(y() == 1500, `arrêt entre deux zones (stick, élan) : la plus proche ({y()})`)
local mouse = pointer("MouseButton1", 714, 285)
USER_INPUT.InputBegan:Fire(mouse) -- ScrollTrack : 50 à 290 ; 285 = la dernière zone
advance(0.5)
check(y() == 3300 and prize() == "ZONE 12 PRIZE" and near(thumb.Position.Y.Scale, 0.875, 1e-6), `appui en bas de la piste : la zone 12 ({y()}), curseur en bas`)
check(both(zp, "ZonePrizeName", "$" .. string.sub(Index.ZoneRewardText(12), 3)), `prix en argent « {at(zp, "ZonePrizeName").Text} »`)
check(at(zp, "PrizeIcon.Icon").Image == "rbxassetid://9102" and place(at(zp, "PrizeIcon.Icon"), 0, 0.057646, 1.005733, 0.889691) and at(zp, "IconShadow").Image == "rbxassetid://9102", "icône d'argent cadrée, ombre pareille")
USER_INPUT.InputChanged:Fire(pointer("MouseMovement", 720, 175)) -- 125 / 240 = la 7e
advance(0.5)
check(y() == 1800, `curseur tiré : la zone 7 ({y()})`)
USER_INPUT.InputEnded:Fire(mouse)
USER_INPUT.InputChanged:Fire(pointer("MouseMovement", 720, 60))
advance(0.5)
check(y() == 1800, "relâché : la souris ne tire plus")
USER_INPUT.InputChanged:Fire(pointer("MouseWheel", 200, 100, -1))
advance(0.05)
SECTION_H, WINDOW_H = 171.5, 171.5 -- écran redimensionné pendant un glissement (844 × 390)
list.CanvasPosition = Vector2.new(0, 1799)
rawget(list, "_propSignals").AbsoluteWindowSize:Fire()
advance(0.6)
check(near(y(), 1200.5, 1e-6), `écran redimensionné : toujours calé sur la zone 8 ({y()})`)
at(list, "Zone_4").Cards:GetChildren()[2].SelectionGained:Fire()
advance(0.6)
check(near(y(), 514.5, 1e-6), `manette : une carte de la zone 4 choisie montre la zone 4 entière ({y()})`)
local offGrid = 0
for _, goal in SLIDES do
	if goal % 300 ~= 0 and goal % 171.5 ~= 0 then
		offGrid += 1
	end
end
check(#SLIDES >= 12 and offGrid == 0, `{#SLIDES} glissements, tous vers un multiple de la hauteur`)
SECTION_H, WINDOW_H = 300, 300
rawget(list, "_propSignals").AbsoluteWindowSize:Fire()
advance(0.3)

section("CLAIM : la même demande au serveur")
local cb = at(zp, "ClaimButton")
local function goTo(zone)
	USER_INPUT.InputBegan:Fire(pointer("MouseButton1", 714, 50 + (zone - 0.5) * 20))
	USER_INPUT.InputEnded:Fire(pointer("MouseButton1", 714, 50 + (zone - 0.5) * 20))
	advance(1.2)
end
goTo(1)
check(prize() == "ZONE 1 PRIZE" and both(zp, "ZonePrizeName", "Wrench") and place(at(zp, "PrizeIcon.Icon"), -0.109459, -0.039139, 1.218918, 1.078279), "zone 1 : « Wrench », icône cadrée")
check(both(cb, "Label", "LOCKED") and at(cb, "Dim").Visible == true and at(cb, "PrizeLock").Visible == true and near(at(cb, "Label").Position.X.Scale, 0.357572, 1e-6), "zone 1 : LOCKED, voile, cadenas, texte à sa place")
click(cb)
advance(1.2)
check(#serverCalls("ClaimIndexReward") == sentAtOpen, "zone pas complète : rien envoyé")
goTo(2)
check(both(cb, "Label", "CLAIM") and at(cb, "Dim").Visible == false and at(cb, "PrizeLock").Visible == false and at(cb, "Label").Position.X.Scale == 0 and at(cb, "Label").Size.X.Scale == 1, "zone 2 : CLAIM, texte sur toute la largeur")
click(cb)
flush()
advance(1.2)
local calls = serverCalls("ClaimIndexReward")
check(#calls == sentAtOpen + 1 and calls[#calls].args[1] == 2 and ada:GetAttribute("IndexClaimed") == "2", "ClaimIndexReward(2), zone 2 réclamée")
check(both(cb, "Label", "CLAIMED") and at(cb, "Dim").Visible == true and at(cb, "PrizeLock").Visible == false and claimAll.Visible == false and bar.Visible == true, "CLAIMED, la barre revient")
check(y() == 300, "réclamer ne bouge pas la liste")
IndexService.Discover(ada, "Z1_SachetSurprise")
flush()
advance(0.3)
bag = cardOf(list, 1, "Z1_SachetSurprise")
check(both(bag, "ItemName", "Mystery\nBag") and place(at(bag, "ItemName"), 0.057545, 0.050005, 0.88491, 0.306985) and at(bag, "Icon").Visible == true and both(at(list, "Zone_1.ZoneHeader"), "ZoneCount", "12/12"), "objet découvert écran ouvert : nom coupé, de L1 à L2, 12/12")
check(both(claimAll, "Label", "CLAIM ALL (1)") and both(bar, "Counter", "24 / 144"), "CLAIM ALL (1), « 24 / 144 »")
click(claimAll)
flush()
advance(1.2)
calls = serverCalls("ClaimIndexReward")
check(#calls == sentAtOpen + 2 and calls[#calls].args[1] == nil and ada:GetAttribute("IndexClaimed") == "1,2", "ClaimIndexReward() : tout réclamé")

section("MUTATIONS")
click(mutations)
advance(0.3)
check(mutations.Pressed.Visible == true and zp.Visible == false and y() == 0 and #zoneFrames(list) == 12, "onglet enfoncé, prix caché, retour à la zone 1")
check(both(cardOf(list, 1, "Z1_ChocolatDeDubai"), "ItemName", "Dubai\nChocolate") and both(cardOf(list, 1, "Z1_BoissonSigma"), "ItemName", "???") and both(at(list, "Zone_1.ZoneHeader"), "ZoneCount", "1/12") and both(bar, "Counter", "1 / 144"), "seul l'objet muté est montré, 1/12, « 1 / 144 »")
check(near(at(bar, "Fill").Size.X.Scale, 0.045, 1e-6), "barre jamais plus petite que 0,045")
click(world)
advance(0.3)

section("fermeture et coût")
local backdropsLoaded = 0
for image, times in PRELOADED do
	if string.sub(image, 1, 4) == "img:" then
		backdropsLoaded += 1
		if times ~= 1 then
			table.insert(wrong, image)
		end
	end
end
check(backdropsLoaded == 40 and #wrong == 0, `40 fonds préchargés, une fois chacun ({backdropsLoaded}), sans attendre (préchargement de 5 s, écran déjà rempli)`)
check(gui:GetAttribute("Blur") == true and gui:GetAttribute("HideHud") == true, "UI_Index_v20 : flou et HUD caché comme UI_Index (attributs lus par UI/Motion)")
local open = #USER_INPUT.InputBegan.handlers + #USER_INPUT.InputChanged.handlers + #USER_INPUT.InputEnded.handlers
click(at(gui, "CloseButton"))
advance(1)
local closed = #USER_INPUT.InputBegan.handlers + #USER_INPUT.InputChanged.handlers + #USER_INPUT.InputEnded.handlers
check(gui.Enabled == false and #zoneFrames(list) == 0, "fermé, sections retirées")
check(open == listeningClosed + 3 and closed == listeningClosed, `écoutes d'entrée : 3 ouvert, 0 fermé ({open - listeningClosed}, {closed - listeningClosed})`)
local slides = #SLIDES
USER_INPUT.InputChanged:Fire(pointer("MouseWheel", 200, 100, -1))
advance(1)
check(#SLIDES == slides, "fermé : la molette ne fait rien")
click(hud.LeftRail.IndexButton)
advance(0.5)
check(gui.Enabled == true and #zoneFrames(list) == 12 and y() == 0, "rouvert sur la zone 1")
check(not logHas("IndexController", "WARN", "client"), "toujours aucun avertissement")
summary(`scénario {SCENARIO}`)
