--!nocheck
-- Banc topitems2212 (voir run.sh). Chaque section dit la régression qu'elle attrape. Codes et textes attendus : littéraux.
local ON = TOPITEMS_PASS == "on"
local TI = sharedModule("Config/TopItems")
local CODE_CHIPS_1200 = 661326954425447 -- « Z1_ChipsMystere|| », 1 200 $/s (Python)
local CODE_SIGMA_7 = 193938082328075 -- « Z1_BoissonSigma|Big|Gold », 7 $/s
local CODE_BANANA_25B = 2018192686695728 -- « Z1_BananeScotchee||Rainbow », 2,5 G$/s
local CODE_ICE_5M = 1438594709390925 -- « Z1_GlaceArcEnCiel|| », 5 M$/s
local function ids(rows)
	local list = {}
	for _, row in rows do
		table.insert(list, row.UserId)
	end
	return table.concat(list, " ")
end
local function published(name)
	local text = Workspace:GetAttribute(name)
	return if text then TI.Unpack(HttpService:JSONDecode(text)) else nil
end
local function server() return ids(published("TopItemsServer") or {}) end
local function world() return ids(published("TopItemsWorld") or {}) end
local function rowOfUser(name, userId)
	for _, row in published(name) or {} do
		if row.UserId == userId then
			return row
		end
	end
	return nil
end
local function profile(list) -- { { uid, itemId, slot, poids, mutation } }
	local data = newProfile8()
	for _, x in list do
		addItem(data, x[1], x[2], x[3])
		data.Items[x[1]].Weight = x[4]
		data.Items[x[1]].Mutation = x[5]
	end
	return data
end

if ON then
	-- Régressions : deux objets confondus (empreinte), valeur déformée, entier trop grand, donnée d'un vieux catalogue qui plante.
	section("1 codage")
	check(TI.Collisions() == 0, `aucune empreinte en double dans le catalogue ({TI.Collisions()})`)
	check(TI.Encode("Z1_ChipsMystere", nil, nil, 1200) == CODE_CHIPS_1200, "Chips 1 200")
	check(TI.Encode("Z1_BoissonSigma", "Big", "Gold", 7) == CODE_SIGMA_7, "Big Gold Sigma Drink 7")
	check(TI.Encode("Z1_BananeScotchee", nil, "Rainbow", 2.5e9) == CODE_BANANA_25B, "Rainbow Taped Banana 2,5 G")
	check(TI.Encode("Z1_ChipsMystere", "Cosmic", "Meteor", 1e36) == 7730943212946963, "1e36 : sous 2^53")
	check(TI.Encode("Z1_ChipsMystere", "Cosmic", "Meteor", 1e99) == 7730943212946963, "au-delà : plafonné")
	local back = TI.Decode(CODE_SIGMA_7)
	check(back and back.ItemId == "Z1_BoissonSigma" and back.Size == "Big" and back.Effect == "Gold" and back.Income == 7, "Sigma Drink relu")
	back = TI.Decode(CODE_CHIPS_1200)
	check(back and back.Size == nil and back.Effect == nil and back.Income == 1200, `Chips relu à 1200 ({back and back.Income})`)
	check(TI.Encode("Z1_Inconnu", nil, nil, 5) == 0 and TI.Encode("Z1_ChipsMystere", nil, nil, 0) == 0 and TI.Encode("Z1_ChipsMystere", nil, nil, 0 / 0) == 0, "inconnu, 0, NaN : 0")
	check(TI.Decode(CODE_CHIPS_1200 + 1) == nil and TI.Decode(5) == nil and TI.Decode("x") == nil and TI.Decode(nil) == nil and TI.Decode(2 ^ 60) == nil, "illisible : nil")
	check(TI.Key(4210) == "User_4210" and TI.Key(12345678901) == "User_12345678901" and TI.UserIdOf("User_4210") == 4210 and TI.UserIdOf("4210") == nil, "clé User_<UserId>")
end

-- Serveur : la liste du monde a déjà quatre joueurs d'autres serveurs, un développeur caché et un objet disparu.
local STORE_NAME = nil
HIDDEN[900] = true
NAMES[801] = "Zoe"
advance(1000)
local seed = { User_801 = CODE_BANANA_25B, User_802 = CODE_CHIPS_1200, User_804 = CODE_ICE_5M, User_803 = CODE_ICE_5M, User_900 = CODE_BANANA_25B + 2 ^ 31, User_805 = CODE_BANANA_25B + 2 ^ 32 + 1 }
local open = DS_FAKE.GetOrderedDataStore
DS_FAKE.GetOrderedDataStore = function(self, name)
	if STORE[name] == nil and string.find(name, "TopItems", 1, true) then
		STORE_NAME = name
		STORE[name] = table.clone(seed)
	end
	return open(self, name)
end
startServer()
local TS = serverModule("TopItemsService")
local DS = serverModule("DataService")
local function key(id) return STORE_NAME and STORE[STORE_NAME][`User_{id}`] end

-- Ann : son meilleur est un Chips lourd en 2 ; Bob : même Chips, plus lourd ; Cat et Dan : à égalité ; Eve : rien d'exposé.
local ann = join("Ann", profile({ { "a1", "Z1_ChipsMystere", 1, 5 }, { "a2", "Z1_ChipsMystere", 2, 60 }, { "a3", "Z1_ChipsMystere", 3, 60 }, { "a4", "Z1_ChipsMystere", nil, 900 } }), 12)
local bob = join("Bob", profile({ { "b1", "Z1_ChipsMystere", 1, 200, { Size = nil, Effect = "Rainbow" } } }), 11)
local dan = join("Dan", profile({ { "d1", "Z1_ChipsMystere", 1, 20 } }), 14)
local cat = join("Cat", profile({ { "c1", "Z1_ChipsMystere", 1, 20 } }), 13)
local eve = join("Eve", profile({}), 15)
advance(12)

if not ON then
	-- Régression : fonction coupée qui écrit, publie ou montre quelque chose.
	section("coupé")
	buildUi(ann)
	local S = buildScreens(ann)
	startClient(ann)
	advance(700, 0.5)
	leave(bob)
	advance(20)
	check(STORE_NAME == nil and DS_OPENED == 0 and #REQUESTS == 0, `aucun store, aucune requête ({DS_OPENED}, {#REQUESTS})`)
	check(Workspace:GetAttribute("TopItemsServer") == nil and Workspace:GetAttribute("TopItemsWorld") == nil, "aucun attribut")
	check(S.hud[1].Visible == false and S.hud[2].Visible == false and S.updates.Visible == false, "boutons laissés cachés")
	check(S.top.Enabled == true and S.log.Enabled == true, "écrans pas touchés")
	check(#S.logList:GetChildren() == 1 and #S.topList:GetChildren() == 1, "aucune ligne clonée")
	clientModule("TopItemsController").Open()
	clientModule("UpdateLogController").Open()
	check(clientModule("UpdateLogController").IsOpen() == false and clientModule("TopItemsController").GetState().Open == false, "Open ne fait rien")
	summary()
	return
end

-- Régressions : mauvais objet choisi, objet de l'inventaire désigné, égalité qui change d'ordre, joueur sans objet listé.
section("2 liste du serveur")
check(server() == "11 12 13 14", `plus gros d'abord, égalité par UserId, Eve absente ({server()})`)
local rowAnn = rowOfUser("TopItemsServer", 12)
check(rowAnn and rowAnn.ItemId == "Z1_ChipsMystere" and rowAnn.Weight == 60 and rowAnn.Floor == 1 and rowAnn.Name == "Ann", "Ann : le Chips de 60 kg exposé, pas celui de 900 kg de l'inventaire")
check(rowOfUser("TopItemsServer", 11).Effect == "Rainbow", "Bob : mutation gardée")
check(DisplayService.GetExposed(ann)[2].Income == rowAnn.Income, "revenu de l'étiquette")
check(TS.ServerRows()[1].UserId == 11, "ServerRows")

-- Régression : protégé désigné comme cible ; protection en panne qui laisse passer.
section("3 protections")
for _, name in { "NightCycleService", "PvPService", "TutorialService", "BaseShieldService" } do
	PROTECTED[name] = { [bob] = true }
	advance(6)
	check(server() == "12 13 14", `{name} : Bob pas désigné ({server()})`)
	PROTECTED[name] = nil
end
DisplayService.IsHidden = function(player) return player == bob end
advance(6)
check(server() == "12 13 14", "boutique en chargement : Bob pas désigné")
DisplayService.IsHidden = function() return false end
PROTECTED.BaseShieldService = "ERROR"
advance(6)
check(server() == "", `protection en panne : personne n'est désigné ({server()})`)
PROTECTED.BaseShieldService = nil
advance(6)
check(server() == "11 12 13 14", "protections levées : la liste revient")

-- Régressions : ordre, développeur ou objet disparu montré, lieu d'un joueur révélé, une requête par nom.
section("4 liste du monde")
check(STORE_NAME ~= nil and string.find(STORE_NAME, "^TopItemsV1") ~= nil and #STORE_NAME <= 50, `store {STORE_NAME}`)
check(countRequests("read") == 1, `une lecture au démarrage ({countRequests("read")})`)
check(countRequests("names") == 1, `une requête de noms pour tous ({countRequests("names")})`)
local all = published("TopItemsWorld")
check(string.sub(world(), 1, 11) == "801 803 804", `801, puis 803 et 804 à égalité par UserId ({world()})`)
check(rowOfUser("TopItemsWorld", 900) == nil and rowOfUser("TopItemsWorld", 805) == nil, "développeur et objet inconnu absents")
check(rowOfUser("TopItemsWorld", 801).Name == "Zoe" and rowOfUser("TopItemsWorld", 801).Income == 2.5e9, "Zoe, 2,5 G")
check(rowOfUser("TopItemsWorld", 12) ~= nil and rowOfUser("TopItemsWorld", 15) == nil, "joueurs présents compris, Eve absente")
local located = false
for _, row in all do
	located = located or row.Floor ~= nil or row.Weight ~= nil
end
check(not located, "aucun lieu dans la liste du monde")

-- Régression : objet tenu par un voleur, volé ou vendu encore affiché.
section("5 objet pris, rendu, volé")
DisplayService.Hold(ann, "a2")
DisplayService.Hold(ann, "a3")
advance(6)
check(rowOfUser("TopItemsServer", 12).Weight == 5, "a2 et a3 tenus : le Chips de 5 kg")
DisplayService.Release(ann, "a2")
advance(6)
check(rowOfUser("TopItemsServer", 12).Weight == 60, "a2 rendu : 60 kg")
DisplayService.TakeHeld(ann, "a3")
advance(6)
check(rowOfUser("TopItemsServer", 12).Weight == 60, "a3 volé : a2 reste le meilleur")

-- Régressions : écriture qui se répète, budget ignoré, panne qui perd l'écriture ou vide la liste.
section("6 écritures, budget, panne")
DS_BUDGET.OrderedWrite = 0
local before = countRequests("write")
advance(300, 0.5)
check(countRequests("write") == before and key(11) == nil, "budget à 0 : écriture repoussée")
DS_BUDGET.OrderedWrite = nil
DS_DOWN.write, DS_DOWN.read = true, true
local listBefore = world()
advance(300, 0.5)
check(key(11) == nil and countRequests("write") == before + 4, `panne : 4 essais, rien d'écrit ({countRequests("write") - before})`)
check(world() == listBefore and #listBefore > 0, "lecture en panne : la liste d'avant reste")
DS_DOWN.write, DS_DOWN.read = nil, nil
advance(300, 0.5)
local income = DisplayService.GetExposed(bob)[1].Income
check(key(11) == TI.Encode("Z1_ChipsMystere", nil, "Rainbow", income) and key(12) ~= nil and key(13) == key(14), "retour : les 4 joueurs écrits")
check(key(15) == nil and countRequests("remove") == 1, `Eve : sa clé retirée une fois ({countRequests("remove")})`)
local writes, reads = countRequests("write"), countRequests("read")
advance(1200, 0.5)
check(countRequests("write") == writes and countRequests("remove") == 1, `vingt minutes sans changement : aucune écriture ({countRequests("write") - writes})`)
check(countRequests("read") - reads == 4, `4 lectures en 20 min, donc 12 par heure ({countRequests("read") - reads})`)
HIDDEN[13] = true
DisplayService.Unplace(dan, "d1")
advance(301, 0.5)
check(key(14) == nil and rowOfUser("TopItemsWorld", 14) == nil and rowOfUser("TopItemsServer", 14) == nil, "Dan range son objet : retiré partout")
check(rowOfUser("TopItemsWorld", 13) == nil and rowOfUser("TopItemsServer", 13) ~= nil, "compte caché : absent du monde, présent sur le serveur")

-- Régressions : départ perdu, objet volé gardé, ligne effacée à l'arrivée, joueur parti encore désigné.
section("7 départ et arrivée")
DS.Get(ann).Items.a2 = nil -- volé entre le dernier relevé et le départ
leave(ann)
advance(6)
local left = TI.Decode(key(12))
check(rowOfUser("TopItemsServer", 12) == nil, "Ann partie : plus désignée")
check(left ~= nil and left.Income < rowAnn.Income and rowOfUser("TopItemsWorld", 12) ~= nil, "Ann : le Chips de 5 kg, pas celui qu'on lui a volé")
local fay = join("Fay", profile({}), 802)
advance(11)
check(rowOfUser("TopItemsWorld", 802) ~= nil and rowOfUser("TopItemsWorld", 802).Income == 1200, "Fay arrive, boutique pas encore installée : sa ligne reste")
leave(fay)
advance(6)
check(key(802) == CODE_CHIPS_1200, "partie au bout de 11 s : sa ligne reste")
join("Fay", profile({}), 802)
advance(70, 0.5)
check(rowOfUser("TopItemsWorld", 802) == nil, "70 s après son retour, boutique vraiment vide : sa ligne part")
advance(300, 0.5)
check(key(802) == nil, "et sa clé est retirée")

-- Régressions : bouton jamais montré, mauvais onglet, textes faux, lignes en trop, écran ouvert à l'arrivée.
section("8 écran UI_TopItems")
buildUi(bob)
local S = buildScreens(bob)
startClient(bob)
advance(1)
local TC = clientModule("TopItemsController")
check(S.top.Enabled == false and S.hud[1].Visible and S.hud[2].Visible, "écran fermé, les deux boutons montrés")
click(S.hud[2])
advance(1)
check(S.top.Enabled == true and TC.GetState().Open, "ouvert par le bouton")
check(S.tabs.ServerTab:FindFirstChild("Selected").Visible and not S.tabs.WorldTab:FindFirstChild("Selected").Visible, "onglet du serveur choisi")
local function line(n)
	local f = S.topList:FindFirstChild(`Row_{n}`)
	return f, function(name) return f:FindFirstChild(name).Text end
end
local first, text = line(1)
check(first.Visible and text("RankLabel") == "#1" and text("PlayerName") == "Bob" and text("ItemName") == "Rainbow Mystery Chips" and text("RarityLabel") == "COMMON" and text("WeightLabel") == "200 kg", `ligne de Bob ({text("ItemName")}, {text("RarityLabel")}, {text("WeightLabel")})`)
check(text("WhereLabel") == "Your shop" and first:FindFirstChild("You").Visible, "sa boutique")
check(first:FindFirstChild("Avatar").Image == "rbxthumb://type=AvatarHeadShot&id=11&w=150&h=150" and first:FindFirstChild("Icon").Image == ICON_TEXTURE.Z1_ChipsMystere, "images")
local second, text2 = line(2)
check(text2("PlayerName") == "Cat" and text2("WhereLabel") == "Cat's shop" and not second:FindFirstChild("You").Visible, `ligne de Cat ({text2("WhereLabel")})`)
check(line(3) == nil and TC.GetState().Shown == 2 and not S.empty.Visible, "deux lignes")
click(S.tabs.WorldTab)
local _, worldText = line(1)
check(worldText("PlayerName") == "Zoe" and worldText("ItemName") == "Rainbow Taped Banana" and worldText("ValueLabel") == "+$2.5B/s" and worldText("WhereLabel") == "" and worldText("WeightLabel") == "", `monde : Zoe ({worldText("ItemName")}, {worldText("ValueLabel")})`)
Workspace:SetAttribute("TopItemsWorld", HttpService:JSONEncode(TI.Pack({ { UserId = 802, Name = 'A"b', ItemId = "Z1_ChipsMystere", Income = TI.Decode(CODE_CHIPS_1200).Income } })))
flush()
check(worldText("PlayerName") == 'A"b' and worldText("ValueLabel") == "+$1.2K/s" and not line(2).Visible, `repeint tout seul, lignes en trop cachées ({worldText("ValueLabel")})`)
Workspace:SetAttribute("TopItemsWorld", "[[")
flush()
check(S.empty.Visible and S.empty.Text == "No items yet" and not first.Visible, "attribut illisible : liste vide, sans erreur")
click(S.tabs.ServerTab)
Workspace:SetAttribute("TopItemsServer", HttpService:JSONEncode(TI.Pack({ { UserId = 13, Name = "Cat", ItemId = "Z1_ChipsMystere", Income = 5, Floor = 2 } })))
flush()
check(text("WhereLabel") == "Cat's shop, floor 2", "étage")
click(S.topClose)
advance(1)
check(S.top.Enabled == false and not TC.GetState().Open, "fermé")

-- Régressions : mise à jour vide ou trop longue, ordre faux, ligne sur une fonction coupée, français ou date dans le texte.
section("9 mises à jour")
local Log = sharedModule("Config/UpdateLog").List
check(#Log == 6, `six mises à jour ({#Log})`)
for index, update in Log do
	check(update.Number == 7 - index and #update.Lines >= 3 and #update.Lines <= 6 and #update.Title > 0, `mise à jour {update.Number} : ordre, {#update.Lines} lignes`)
	local all_ = update.Title .. table.concat(update.Lines, " ")
	check(string.find(all_, "[\128-\255]") == nil and string.find(all_, "20%d%d") == nil and string.find(all_, "%d+/%d+") == nil, `mise à jour {update.Number} : ni accent ni date`)
	for _, text_ in update.Lines do
		if #text_ > 100 then
			check(false, `ligne de {#text_} caractères : {text_}`)
		end
	end
end
local F = sharedModule("Config/Features")
for _, name in { "BeginnerRobShield", "Zone2Sign", "Zone3Sign", "RarityDiscoverySpeed", "CarryFadeForAll", "CarryZoom", "WindowRepairWorkers", "OwnerWindowExit" } do
	check(F[name] == true, `annoncé en tête, donc allumé : {name}`)
end
check(sharedModule("Config/PvP").BeginnerRobShieldDuration == 900, "« first 15 minutes » : 900 s")
local UC = clientModule("UpdateLogController")
check(S.log.Enabled == false and S.updates.Visible, "écran fermé, bouton montré")
click(S.updates)
advance(1)
check(S.log.Enabled and UC.IsOpen(), "ouvert")
local newest = S.logList:FindFirstChild("Update_6")
local oldest = S.logList:FindFirstChild("Update_1")
check(newest.LayoutOrder == 1 and oldest.LayoutOrder == 6 and newest:FindFirstChild("Latest").Visible and not oldest:FindFirstChild("Latest").Visible, "la plus récente en haut, seule marquée")
check(oldest:FindFirstChild("UpdateTitle").Text == "Grand Opening" and oldest:FindFirstChild("NumberLabel").Text == "UPDATE 1", "titre et numéro")
check(S.logList:FindFirstChild("Update_5"):FindFirstChild("LinesLabel").Text == "• The game runs smoother, especially on phones and tablets\n• Item Rain falls smoothly for everyone\n• Less lag when you carry items", "lignes à puces")
check(S.logList:FindFirstChild("Template").Visible == false and #S.logList:GetChildren() == 7, "Template caché, six lignes")
click(S.logClose)
advance(1)
check(S.log.Enabled == false, "fermé")
summary()
