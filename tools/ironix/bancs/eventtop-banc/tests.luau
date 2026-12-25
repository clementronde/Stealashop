---------------------------------------------------------------- scénarios (attentes : note de Clément du 23/12, en littéraux)
local PHONE, SMALL, PC = { w = 844, h = 390, touch = true }, { w = 667, h = 375, touch = true }, { w = 1920, h = 1080 }
local function world(size, more)
	local opts = table.clone(size)
	for k, v in more or {} do opts[k] = v end
	return newWorld(opts)
end
-- Annonce jouée jusqu'à sa sortie (0,5 s d'attente, 3 s, 0,2 s).
local function settle() advance(4) end
local function xOf(card) return card.Position.X.Offset end
local function anchors(W) -- cartes : bord gauche et largeur, de gauche à droite
	local list = {}
	for _, slot in W.top().Row:GetChildren() do
		if slot:IsA("Frame") then table.insert(list, `{slot.Name}@{xOf(slot)}+{slot.Size.X.Offset}`) end
	end
	table.sort(list, function(a, b) return tonumber(string.match(a, "@(-?[%d%.]+)")) < tonumber(string.match(b, "@(-?[%d%.]+)")) end)
	return table.concat(list, " ")
end
local function tweenOf(object, from) -- dernier tween joué sur cet objet depuis `from`
	for i = #TWEENS, 1, -1 do
		if TWEENS[i].object == object and TWEENS[i].at >= (from or 0) then return TWEENS[i] end
	end
	return nil
end

-- Une erreur dans un scénario compte pour un échec, les autres tournent quand même.
local function scenario(name, fn)
	local ok, err = pcall(fn)
	check(`{name} : jusqu'au bout`, ok, err)
end

---- 0. Cantin 24/12 : une icône géante au milieu de l'écran (la réserve Looks de Clément, visible et pleine taille)
scenario("scénario 0", function()
	local W = world(PC)
	W.boost("Speed", 2, 300)
	settle()
	local shown, total = 0, 0
	for _, look in W.top().Looks:GetChildren() do
		for _, object in look:GetChildren() do
			if object:IsA("GuiObject") then
				total += 1
				if object.Visible then shown += 1 end
			end
		end
	end
	check("réserve Looks : aucune icône à l'écran", W.top().Enabled and total >= 5 and shown == 0, `{shown} sur {total}`)
	local card = W.top().Row:FindFirstChildOfClass("Frame")
	check("la carte garde son icône", card ~= nil and #TWEENS > 0)
end)

---- 1. Interrupteur coupé, écran absent, écran incomplet : les pastilles d'avant ; allumé : jamais les deux
scenario("scénario 1", function()
	local W = world(PC, { off = true })
	W.boost("Speed", 2, 300)
	advance(5)
	check("coupé : UI_EventTop reste éteint", W.top().Enabled == false and W.top().StartEvent.Visible == false and #W.top().Row:GetChildren() == 2)
	same("coupé : la pastille d'avant est là", table.concat(W.pills.GetState().Pills, " "), "Abuse_Speed")
	same("coupé : aucun attribut posé", W.me:GetAttribute("EventTopOn") or W.me:GetAttribute("EventTopBottom"), nil)
	same("coupé : HeistTimer pas touché", tostring(W.gui.UI_HUD.HeistTimer.Position), "{0.5, 0, 0.094, 0}")

	W = world(PC, { noScreen = true })
	W.boost("Speed", 2, 300)
	advance(5)
	same("écran absent : la pastille d'avant", table.concat(W.pills.GetState().Pills, " "), "Abuse_Speed")
	check("écran absent : dit en DEV", table.find(W.reports, "EventTop : écran absent") ~= nil, table.concat(W.reports, " | "))

	W = world(PC, { broken = "StartBoosts4.Pop.BoostList.Template" })
	W.boost("Speed", 2, 300)
	advance(5)
	same("écran incomplet : la pastille d'avant", table.concat(W.pills.GetState().Pills, " "), "Abuse_Speed")
	check("écran incomplet : l'élément est nommé", string.find(table.concat(W.reports, " | "), "StartBoosts4.Pop.BoostList.Template", 1, true) ~= nil)
	check("écran incomplet : il reste éteint", W.top().Enabled == false)

	W = world(PC, {})
	W.boost("Speed", 2, 300)
	advance(5)
	same("allumé : aucune pastille", #W.pills.GetState().Pills + #W.pills.GetState().Ribbons, 0)
	check("allumé : aucun écran des pastilles", W.gui:FindFirstChild("UI_EventPills") == nil)
	same("allumé : la carte", W.cards(), "Boost_Speed:CardFull")
	W.off = true
	W.featureChanged:Fire("EventTopDev")
	advance(0.2)
	check("coupé en route : éteint, la pastille revient", W.top().Enabled == false and W.pills.GetState().Pills[1] == "Abuse_Speed")

	-- Bonus permanents (Cantin 23/12) : ils restent en bas à droite ; le ×2 argent à durée passe en haut.
	W = world(PC, { hudMenu = true })
	for _, name in { "VIP", "DoubleCash", "DoubleTraining" } do W.me:SetAttribute("Pass" .. name, true) end
	W.me:SetAttribute("CashBoostEndsAt", CLOCK + 100)
	W.boost("Speed", 2, 300)
	settle()
	same("bonus permanents : leurs pastilles, elles seules", table.concat(W.pills.GetState().Pills, " "), "Bonus_Friend Bonus_Vip Bonus_Cash Bonus_Training")
	same("aucun ruban", #W.pills.GetState().Ribbons, 0)
	local function factor(key) return W.gui.UI_EventPills.Pills["Pill_" .. key].FactorLabel.Text end
	same("en bas : le ×2 Cash du pass seul", factor("Bonus_Cash"), "×2")
	same("en haut : le ×2 argent à durée et le boost de l'admin", W.cards() .. " " .. W.card("Boost_Cash").Pop.FactorLabel.Text, "Boost_Cash:CardShort Boost_Speed:CardShort ×2")
	check("en bas : aucun temps", W.gui.UI_EventPills.Pills.Pill_Bonus_Cash.Bubble.BubbleTimer.Visible == false)
	W.off = true
	W.featureChanged:Fire("EventTopDev")
	advance(1.2)
	same("coupé : le ×4 d'avant, avec son temps", factor("Bonus_Cash") .. " " .. tostring(W.gui.UI_EventPills.Pills.Pill_Bonus_Cash.Bubble.BubbleTimer.Visible), "×4 true")
end)

---- 2. Ordre et forme de la rangée
scenario("scénario 2", function()
	local W = world(PHONE, { settle = 0.5, start = function(W)
		W.boost("Speed", 2, 300)
	end })
	same("1 effet : carte complète", W.cards(), "Boost_Speed:CardFull")
	local body = W.card("Boost_Speed").Pop
	same("carte complète : titre", body.Body.EventTitle.Text, "×2 SPEED")
	same("carte complète : effet", body.Body.EffectText.Text, "FASTER TREADMILL")
	check("carte complète : effet montré, pas la liste ni la mutation", body.Body.EffectText.Visible and not body.Body.BoostList.Visible and not body.Mutation.Visible)
	same("sans mutation : le corps prend toute la carte", tostring(body.Body.Size) .. tostring(body.Body.Position), "{1, 0, 1, 0}{0.5, 0, 0.5, 0}")
	same("carte complète : largeur de Looks", anchors(W), "Boost_Speed@-127+254")
	same("couleurs et icône de Looks", body.Face.Look.Color .. " " .. body.Body.EventIcon.Image .. " " .. body.Body.EventTitle.Look.Color, "face:Boost_Speed icone:Boost_Speed titre:Boost_Speed")
	W.boost("Luck", 3, 100)
	settle()
	same("2 : courtes, celui qui finit en premier d'abord", W.cards(), "Boost_Luck:CardShort Boost_Speed:CardShort")
	same("2 courtes : centrées, 6 px entre elles", anchors(W), "Boost_Luck@-97+94 Boost_Speed@3+94")
	W.boost("Cash", 2, 200)
	settle()
	same("3 : courtes", W.cards(), "Boost_Luck:CardShort Boost_Cash:CardShort Boost_Speed:CardShort")
	local short = W.card("Boost_Luck").Pop
	check("courte : facteur et temps (à la seconde près)", short.FactorLabel.Text == "×3" and (short.EventTimer.Text == "1:32" or short.EventTimer.Text == "1:33"), short.EventTimer.Text)
	W.set("GuardsSleepEndsAt", CLOCK + 60)
	advance(1)
	same("4 : tuiles", W.cards(), "Boost_SleepGuards:Tile Boost_Luck:Tile Boost_Cash:Tile Boost_Speed:Tile")
	W.set("TruckZone", 3) W.set("TruckHP", 18300) W.set("TruckMaxHP", 30000) W.set("TruckEndsAt", CLOCK + 134)
	advance(1)
	same("camion : devant, complet ; les autres en tuiles", W.cards(), "Truck:CardTarget Boost_SleepGuards:Tile Boost_Luck:Tile Boost_Cash:Tile Boost_Speed:Tile")
	local truck = W.card("Truck").Pop
	same("camion : nom, zone, temps, PV", `{truck.TitleRow.EventTitle.Text} {truck.TitleRow.ZoneLabel.Text} {truck.EventTimer.Text} {truck.HPBar.HPText.Text} {truck.HPBar.Fill.Size.X.Scale}`, "TRUCK ZONE 3 2:14 18.3K / 30K 0.61")
	check("camion : aucune annonce", W.shownPanels() == "" and W.panel() == nil)
	W.set("TruckHP", 3000)
	advance(0.1)
	same("camion : les PV suivent sans attendre la seconde", truck.HPBar.HPText.Text .. " " .. truck.HPBar.Fill.Size.X.Scale, "3000 / 30K 0.1")
	W.theme("Disco", 400)
	settle()
	same("événement admin entre le camion et les boosts (le reste en « +N »)", string.sub(W.cards(), 1, 37), "Truck:CardTarget Theme_Disco:Tile Boo")
	W.set("TruckEndsAt", nil)
	advance(1)
	check("camion parti : sa carte aussi", string.find(W.cards(), "Truck", 1, true) == nil, W.cards())

	-- 226 + 4 × 50 = 426 px : plus que 420 (petit téléphone), moins que 500.
	local five = function(W)
		W.boost("Speed", 2, 300) W.boost("Luck", 3, 100) W.boost("Cash", 2, 200) W.boost("Glass", 2, 250)
		W.set("TruckZone", 3) W.set("TruckHP", 1) W.set("TruckMaxHP", 2) W.set("TruckEndsAt", CLOCK + 134)
	end
	W = world(PHONE, { settle = 0.5, start = five })
	same("844 : 426 px, tout tient", W.cards(), "Truck:CardTarget Boost_Luck:Tile Boost_Cash:Tile Boost_Glass:Tile Boost_Speed:Tile")
	W = world(SMALL, { settle = 0.5, start = five })
	same("667 : 420 px au plus, les dernières deviennent « +2 »", W.cards(), "Truck:CardTarget Boost_Luck:Tile Boost_Cash:Tile More:CardMore")
	same("« +2 »", W.card("More").Pop.MoreLabel.Text, "+2")
	W = world(SMALL, { settle = 0.5, start = function(W)
		W.set("VaultZone", 6) W.set("VaultHP", 5) W.set("VaultMaxHP", 10) W.set("VaultEndsAt", CLOCK + 100)
		W.boost("Speed", 2, 300) W.boost("Luck", 3, 200)
	end })
	-- 278 + 94 + 94 + 12 = 478 : trop pour 420.
	same("trop large : les courtes deviennent des tuiles", W.cards(), "Vault:CardTarget Boost_Luck:Tile Boost_Speed:Tile")
	W = world(PHONE, { settle = 0.5, start = function(W)
		W.set("VaultHP", 5) W.set("VaultMaxHP", 10) W.set("VaultEndsAt", CLOCK + 100)
		W.set("TruckHP", 5) W.set("TruckMaxHP", 10) W.set("TruckEndsAt", CLOCK + 50)
	end })
	same("deux à faire : la première complète, l'autre courte", W.cards(), "Truck:CardTarget Vault:CardShort")
	check("sans facteur : la courte montre le nom", W.card("Vault").Pop.EventTitle.Visible and not W.card("Vault").Pop.FactorLabel.Visible and W.card("Vault").Pop.EventTitle.Text == "FORTUNE VAULT")
	check("camion sans zone : pas de « ZONE »", W.card("Truck").Pop.TitleRow.ZoneLabel.Visible == false)
	W.set("ArmoredVanState", "Road") W.set("ArmoredVanEndsAt", CLOCK + 90)
	advance(1)
	check("fourgon : aucune carte (accord de Clément attendu)", string.find(W.cards(), "Van", 1, true) == nil)
end)

---- 3. Totaux : ce que le jeu applique, sources qui ont une fin seulement
scenario("scénario 3", function()
	local W = world(PHONE, { settle = 0.5, start = function(W)
		W.me:SetAttribute("PassDoubleCash", true) -- passe permanent
		W.boost("Speed", 2, 300)
		W.me:SetAttribute("AdSpeedX2EndsAt", CLOCK + 30)
		W.boost("Luck", 2, 300)
		W.set("ServerLuck", 3) W.set("ServerLuckEndsAt", CLOCK + 100)
		W.me:SetAttribute("CashX2Until", CLOCK + 60)
	end })
	local function text(key) return W.card(key).Pop.FactorLabel.Text .. " " .. W.card(key).Pop.EventTimer.Text end
	same("SPEED ×2 et ×2 = ×4, temps de la première", text("Boost_Speed"), "×4 0:30")
	same("LUCK ×2 et ×3 = ×5 (somme)", text("Boost_Luck"), "×5 1:40")
	same("CASH : la passe permanente ne compte pas", text("Boost_Cash"), "×2 1:00")
	advance(20.5)
	check("à 10 s d'une source sur deux : pas de rouge", W.card("Boost_Speed").Pop.RedFace.Visible == false)
	W.top().RowHit.Activated:Fire()
	advance(0.1)
	local line = W.top().ListPanel.Pop.List.Boost_Speed
	same("liste : total et sources", line.BoostName.Text .. " | " .. line.SourceText.Text, "×4 SPEED | ×2 AD · ×2 EVENT")
	same("liste : hauteur pour 3 lignes", W.top().ListPanel.Size.Y.Offset, 132)
	same("liste : 60 px du haut, posée par son milieu", W.top().ListPanel.Position.Y.Offset, 126)
	advance(5.1)
	check("liste : se referme seule", W.top().ListPanel.Visible == false)
	advance(5)
	same("première source finie : la carte reste, nouveau total, temps suivant", text("Boost_Speed"), "×2 4:29")
	W.me:SetAttribute("PaidRandomItems", "restricted")
	advance(0.2)
	same("compte restreint : la chance du serveur ne compte pas", W.card("Boost_Luck").Pop.FactorLabel.Text, "×2")
	W.boost("Speed", 3, 900)
	advance(1)
	same("relancé par l'admin : la même carte change de temps", text("Boost_Speed"), "×3 15:00")
	check("relancé : aucune annonce", W.panel() == nil)
	W.boost("Glass", 2, 300) W.boost("Trucks", 4, 300)
	W.live("SaleNight", 400)
	settle()
	W.top().RowHit.Activated:Fire()
	advance(0.1)
	same("vitres : ×2 admin et moitié de PV = ×4", W.top().ListPanel.Pop.List.Boost_Glass.BoostName.Text, "×4 WEAK GLASS")
	W.top().RowHit.Activated:Fire()
	check("liste : un second appui la ferme", W.top().ListPanel.Visible == false)
	W.me:SetAttribute("CashX2Until", CLOCK + 60)
	W.boost("Cash", 0.5, 900)
	settle()
	check("×2 et ×0.5 : sans effet, pas de carte", string.find(W.cards(), "Boost_Cash", 1, true) == nil)
end)

---- 4. Thèmes
scenario("scénario 4", function()
	local W = world(PHONE, {})
	W.theme("Disco", 360)
	advance(0.6)
	same("thème : une seule annonce, StartEvent", W.shownPanels(), "StartEvent")
	advance(1.5)
	local pop = W.top().StartEvent.Pop
	same("annonce : titre, durée", pop.EventTitle.Text .. " " .. pop.EventTimer.Text, "DISCO 6 min")
	same("annonce : titre large de TitleWidth, milieu à 112 + 62", tostring(pop.EventTitle.Size) .. tostring(pop.EventTitle.Position), "{0, 124, 0, 53}{0, 174, 0, 30}")
	same("annonce : ses deux boosts", pop.BoostList.Boost_Speed.Pop.FactorLabel.Text .. " " .. pop.BoostList.Boost_Cash.Pop.FactorLabel.Text, "×1.5 SPEED ×1.5 CASH")
	check("mutations coupées : ligne cachée", pop.MutationRow.Visible == false)
	check("pendant l'annonce : la rangée est cachée", W.top().Row.Visible == false and W.top().RowHit.Visible == false)
	advance(1.8)
	check("annonce : sortie", W.shownPanels() == "" and W.top().Row.Visible)
	same("une carte, celle du thème", W.cards(), "Theme_Disco:CardFull")
	same("mutations coupées : largeur WidthNoMutation", anchors(W), "Theme_Disco@-108+216")
	local card = W.card("Theme_Disco").Pop.Body
	same("carte du thème : ses boosts", `{card.EventTitle.Text} {card.BoostList.Boost_Speed.Pop.FactorLabel.Text} {card.BoostList.Boost_Cash.Pop.FactorLabel.Text}`, "DISCO ×1.5 ×1.5")
	advance(10)
	check("une seule fois", W.shownPanels() == "")
	W.me:SetAttribute("SpeedX2Until", CLOCK + 100)
	advance(1)
	same("autre source de vitesse : la carte SPEED vient", W.cards(), "Theme_Disco:CardShort Boost_Speed:CardShort")
	same("avec le total des deux", W.card("Boost_Speed").Pop.FactorLabel.Text, "×3")
	check("un boost acheté : aucune annonce", W.shownPanels() == "")
	W.theme(nil)
	advance(1)
	check("thème arrêté seul : ses boosts restent, sans nouvelle annonce de boost", string.find(W.cards(), "Boost_Cash", 1, true) ~= nil and W.panel() == nil, W.cards())
	settle()

	-- Le serveur écrit les boosts du thème un par un, puis le thème (startTheme) : une seule annonce, celle du thème.
	W = world(PHONE, {})
	W.boost("Speed", 1.5, 360)
	advance(0.4)
	W.boost("Cash", 1.5, 360)
	advance(0.4)
	W.theme("Disco", 360)
	advance(0.7)
	same("thème écrit en trois fois : StartEvent DISCO", W.shownPanels() .. " " .. W.top().StartEvent.Pop.EventTitle.Text, "StartEvent DISCO")
	advance(20)
	check("et rien d'autre après", W.shownPanels() == "" and W.cards() == "Theme_Disco:CardFull", W.cards())

	W = world(PHONE, { mutations = true })
	W.theme("MeteorShower", 360)
	advance(1)
	pop = W.top().StartEvent.Pop
	same("météores : textes LAVA", `{pop.EventTitle.Text} | {pop.MutationRow.EffectText.Text} {pop.MutationRow.MutationFactor.Text} {pop.MutationRow.Visible}`, "METEOR SHOWER | Stolen items can turn lava ×4 true")
	advance(4)
	same("météores : carte avec mutation, largeur WidthFull", anchors(W), "Theme_MeteorShower@-166+332")
	card = W.card("Theme_MeteorShower").Pop
	same("météores : « LAVA ITEMS ×4 »", card.Mutation.MutationTag.Text .. " " .. card.Mutation.MutationFactor.Text, "LAVA ITEMS ×4")
	same("avec mutation : le corps garde la place de Clément", tostring(card.Body.Size), "{1, -98, 1, 0}")

	W = world(PHONE, {})
	W.live("ItemRain", 300)
	advance(1)
	same("événement sans apparence : nom de Config, couleurs du modèle", W.top().StartEvent.Pop.EventTitle.Text .. " " .. W.top().StartEvent.Pop.Face.Look.Color, "ITEM RAIN neutre")
	check("sans boosts : liste cachée", W.top().StartEvent.Pop.BoostList.Visible == false)
	advance(4)
	same("sa carte", W.cards() .. " " .. W.card("Live_ItemRain").Pop.Body.EffectText.Text, "Live_ItemRain:CardFull GRAB THE ITEMS")
	W.live("AdminAbuse", 300)
	advance(1)
	same("rendez-vous du samedi : ×2 CASH et ×4 TRUCKS ensemble", W.shownPanels(), "StartBoosts2")
	same("ses facteurs", W.top().StartBoosts2.Pop.BoostList.Boost_Trucks.Pop.OwnTime.FactorLabel.Text, "×4")
end)

---- 5. Boosts lancés ensemble
scenario("scénario 5", function()
	local function launch(size, list)
		local W = world(size, {})
		for i, b in list do
			W.boost(b[1], b[2], b[3])
			if i < #list then advance(0.1) end
		end
		advance(1.6)
		return W
	end
	local W = launch(PHONE, { { "Speed", 2, 300 }, { "Cash", 2, 300 } })
	same("2 ensemble : une annonce StartBoosts2", W.shownPanels(), "StartBoosts2")
	local pop = W.top().StartBoosts2.Pop
	check("même durée (Clément 25/12) : titre au centre, aucune durée à côté", pop.EventTitle.Visible and not pop.EventTitleSide.Visible and not pop.EventTimer.Visible)
	local card = pop.BoostList.Boost_Cash.Pop
	check("même durée : sous chaque boost, OwnTime", card.OwnTime.Visible and not card.SameTime.Visible and card.OwnTime.FactorLabel.Text == "×2" and card.OwnTime.BoostName.Text == "Cash" and card.OwnTime.EventTimer.Text == "5 min" and pop.BoostList.Boost_Speed.Pop.OwnTime.EventTimer.Text == "5 min")
	same("carte aux couleurs du boost", card.Face.Look.Color .. " " .. card.OwnTime.Icon.Image, "face:Boost_Cash icone:Boost_Cash")
	advance(20)
	check("jamais une seconde annonce", W.shownPanels() == "")
	W = launch(PHONE, { { "Speed", 2, 300 }, { "Cash", 2, 600 } })
	pop = W.top().StartBoosts2.Pop
	check("durées différentes : titre au centre, durée dans chaque carte", pop.EventTitle.Visible and not pop.EventTitleSide.Visible and not pop.EventTimer.Visible)
	same("durées différentes : OwnTime", `{pop.BoostList.Boost_Speed.Pop.OwnTime.Visible} {pop.BoostList.Boost_Speed.Pop.OwnTime.EventTimer.Text} {pop.BoostList.Boost_Cash.Pop.OwnTime.EventTimer.Text}`, "true 5 min 10 min")
	W = launch(PHONE, { { "Speed", 2, 300 }, { "Cash", 2, 300 }, { "Glass", 2, 300 } })
	pop = W.top().StartBoosts3.Pop.BoostList
	same("nom de deux mots : une seule majuscule", pop.Boost_Glass.Pop.OwnTimeLong.BoostName.Text .. " " .. pop.Boost_Glass.Pop.OwnTimeLong.EventTimer.Text, "Weak glass 5 min")
	check("WEAK GLASS parmi 3 : OwnTimeLong partout", W.shownPanels() == "StartBoosts3" and pop.Boost_Speed.Pop.OwnTimeLong.Visible and pop.Boost_Glass.Pop.OwnTimeLong.Visible and not pop.Boost_Cash.Pop.OwnTime.Visible and not pop.Boost_Cash.Pop.SameTimeLong.Visible)
	same("3 : cartes de 138", pop.Boost_Glass.Size.X.Offset, 138)
	W = launch(PHONE, { { "Speed", 2, 300 }, { "Cash", 2, 300 }, { "Glass", 2, 900 } })
	check("durées différentes avec WEAK GLASS : OwnTimeLong", W.top().StartBoosts3.Pop.BoostList.Boost_Cash.Pop.OwnTimeLong.Visible)
	W = launch(PHONE, { { "Speed", 2, 300 }, { "Cash", 2, 300 }, { "Glass", 2, 300 }, { "Luck", 2, 300 } })
	check("4 : OwnTime (pas de grand format), WEAK GLASS compris", W.shownPanels() == "StartBoosts4" and W.top().StartBoosts4.Pop.BoostList.Boost_Glass.Pop.OwnTime.Visible)
	W = launch(PHONE, { { "Speed", 2, 300 }, { "Cash", 2, 300 }, { "Glass", 2, 300 }, { "Luck", 2, 300 }, { "Trucks", 2, 300 } })
	pop = W.top().StartBoosts5.Pop.BoostList
	same("5 : WEAK GLASS large de 104, les autres 87", `{W.shownPanels()} {pop.Boost_Glass.Size.X.Offset} {pop.Boost_Speed.Size.X.Offset}`, "StartBoosts5 104 87")
	advance(3)
	same("5 effets : 5 tuiles", W.cards(), "Boost_Speed:Tile Boost_Cash:Tile Boost_Glass:Tile Boost_Luck:Tile Boost_Trucks:Tile")
	W = launch(PHONE, { { "Glass", 2, 300 } })
	pop = W.top().StartEvent.Pop
	same("un seul : StartEvent", `{W.shownPanels()} {pop.EventTitle.Text} {pop.BoostList.Boost_Glass.Pop.FactorLabel.Text}`, "StartEvent WEAK GLASS ×2 WEAK GLASS")
	same("titre sans TitleWidth : 10 lettres, 250 px", `{pop.EventTitle.Size.X.Offset} {pop.EventTitle.Position.X.Offset}`, "250 237")
end)

---- 6. Animations : départs, durées, courbes ; tout par PopScale
scenario("scénario 6", function()
	local W = world(PHONE, {})
	local t0 = CLOCK
	W.boost("Speed", 2, 300)
	W.boost("Cash", 2, 300)
	advance(0.55)
	local panel = W.top().StartBoosts2.Pop
	local tw = tweenOf(panel.PopScale, t0)
	same("annonce : 25 % à 100 %, Back Out, 0,28 s", `{tw.from.Scale} {tw.goal.Scale} {tw.time} {tw.style} {tw.direction}`, "0.25 1 0.28 EasingStyle.Back EasingDirection.Out")
	check("annonce : ses éléments attendent", panel.EventTitle.PopScale.Scale == 0 and panel.BoostList.Boost_Speed.Pop.PopScale.Scale == 0)
	advance(1)
	local title, first, second = tweenOf(panel.EventTitle.PopScale, t0), tweenOf(panel.BoostList.Boost_Speed.Pop.PopScale, t0), tweenOf(panel.BoostList.Boost_Cash.Pop.PopScale, t0)
	same("titre : 40 % à 100 %, 0,24 s", `{title.from.Scale} {title.goal.Scale} {title.time}`, "0.4 1 0.24")
	same("cartes : 40 % à 100 %, 0,2 s", `{first.from.Scale} {first.goal.Scale} {first.time}`, "0.4 1 0.2")
	check("titre après le panneau (0,28 s)", title.at - tw.at >= 0.27 and title.at - tw.at < 0.36, title.at - tw.at)
	check("cartes décalées de 0,12 s", math.abs(math.abs(second.at - first.at) - 0.12) < 0.051, second.at - first.at)
	advance(2)
	local out = tweenOf(panel.PopScale, t0)
	same("sortie : 0,2 s", `{out.goal.Scale} {out.time}`, "0 0.2")
	check("elle reste 3 s", math.abs((out.at - tw.at) - 3) < 0.11, out.at - tw.at)
	advance(1)
	local a, b = tweenOf(W.card("Boost_Cash").Pop.PopScale, t0), tweenOf(W.card("Boost_Speed").Pop.PopScale, t0)
	same("cartes de la rangée : 50 % à 100 %, Back Out, 0,3 s", `{a.from.Scale} {a.goal.Scale} {a.time} {a.style}`, "0.5 1 0.3 EasingStyle.Back")
	check("cartes de la rangée : décalées de 0,1 s", math.abs(math.abs(a.at - b.at) - 0.1) < 0.051, a.at - b.at)
	local bad = ""
	for _, tween in TWEENS do
		for key in tween.goal do
			if key ~= "Scale" and key ~= "Position" then bad ..= key end
			if key == "Scale" and tween.object.Name ~= "PopScale" then bad ..= tween.object.Name end
		end
	end
	same("rien d'autre que PopScale ne grossit (aucune taille animée)", bad, "")

	-- Fin : 10 s, rouge et battement ; à zéro la carte sort, l'autre glisse.
	local over = CLOCK + 20
	W = world(PHONE, { settle = 0.5, start = function(W)
		W.boost("Speed", 2, 20) W.boost("Cash", 2, 300)
	end })
	advance(8.8)
	check("à 11 s : pas de rouge", W.card("Boost_Speed").Pop.RedFace.Visible == false)
	advance(1.5)
	check("à 10 s : RedEdge et RedFace", W.card("Boost_Speed").Pop.RedFace.Visible and W.card("Boost_Speed").Pop.RedEdge.Visible and not W.card("Boost_Cash").Pop.RedFace.Visible)
	check("deux effets : pas de LastSeconds", W.shownPanels() == "")
	t0 = CLOCK
	advance(3)
	local beats = 0
	for _, tween in TWEENS do
		if tween.object == W.card("Boost_Speed").Pop.PopScale and tween.at > t0 and tween.from.Scale == 1.05 and tween.goal.Scale == 1 then beats += 1 end
	end
	same("un battement de 1,05 à 1 par seconde", beats, 3)
	local gone = W.card("Boost_Speed")
	local goneScale = gone.Pop.PopScale
	t0 = CLOCK
	advance(6.6)
	W.expire()
	advance(0.1)
	tw = tweenOf(goneScale, t0)
	same("à zéro : la carte part en 0,2 s", `{tw.goal.Scale} {tw.time}`, "0 0.2")
	check("à l'heure exacte (0,1 s près)", math.abs(tw.at - over) < 0.11, tw.at - over)
	advance(0.5)
	check("la carte sortie est détruite", gone.Parent == nil)
	same("l'autre est au milieu", anchors(W), "Boost_Cash@-109+218")

	W = world(PHONE, { settle = 0.5, start = function(W)
		W.boost("Speed", 2, 20) W.boost("Cash", 2, 300) W.boost("Luck", 2, 400)
	end })
	advance(1)
	t0 = CLOCK
	W.boost("Speed", nil)
	advance(0.1)
	tw = tweenOf(W.card("Boost_Luck"), t0)
	same("glissement : 0,3 s, Sine, jusqu'à sa place", `{tw.time} {tw.style} {tw.from.Position} {tw.goal.Position}`, "0.3 EasingStyle.Sine {0.5, 53, 0, 0} {0.5, 3, 0, 0}")
end)

---- 7. Dernières secondes et bilan d'un thème
scenario("scénario 7", function()
	local W = world(PHONE, { mutations = true })
	W.theme("Disco", 30)
	settle()
	W.me:SetAttribute("Cash", 5000) -- + 4 000
	W.me:SetAttribute("Cash", 200) -- un achat : pas une perte de gain
	W.me:SetAttribute("Cash", 1400) -- + 1 200
	W.reveal:Fire(W.me, "s", "slot", "item", "Rare", "Disco")
	W.reveal:Fire(W.me, "s", "slot", "item", "Rare", "Gold")
	W.reveal:Fire(Instance.new("Player"), "s", "slot", "item", "Rare", "Disco")
	W.reveal:Fire(W.me, "s", "slot", "item", "Rare", "Disco")
	advance(16.6)
	same("à 10 s, seul : LastSeconds", W.shownPanels(), "LastSeconds")
	same("« DISCO ENDS IN »", W.top().LastSeconds.Pop.EventTitle.Text, "DISCO ENDS IN")
	check("la rangée lui laisse la place", W.top().Row.Visible == false)
	local number = tonumber(W.top().LastSeconds.Pop.EventNumber.Text)
	check("le compte", number == 10 or number == 9, number)
	advance(2)
	same("une seconde à la fois", tonumber(W.top().LastSeconds.Pop.EventNumber.Text), number - 2)
	advance(7.5)
	W.expire()
	advance(1.5)
	same("fin : le bilan, une chose à la fois", W.shownPanels(), "Recap")
	local pop = W.top().Recap.Pop
	same("bilan : textes", `{pop.EventTitle.Text} {pop.CashGained.AmountLabel.Text} {pop.ItemsGained.AmountLabel.Text}`, "DISCO IS OVER! YOU GOT: +$5.2K 2 DISCO")
	check("bilan : les deux compteurs", pop.CashGained.Visible and pop.ItemsGained.Visible)
	advance(4)
	check("puis plus rien, écran éteint", W.shownPanels() == "" and W.top().Enabled == false)

	W = world(PHONE, {})
	W.theme("Disco", 20)
	settle()
	W.me:SetAttribute("Cash", 5000)
	advance(17)
	W.expire()
	advance(0.5)
	check("compteur à zéro : pas montré", W.shownPanels() == "Recap" and W.top().Recap.Pop.CashGained.Visible and not W.top().Recap.Pop.ItemsGained.Visible, W.shownPanels())

	W = world(PHONE, {})
	W.theme("Disco", 20)
	settle()
	advance(17)
	W.expire()
	advance(1)
	same("rien gagné : pas de bilan", W.shownPanels(), "")

	W = world(PHONE, {})
	W.theme("Disco", 300)
	settle()
	W.me:SetAttribute("Cash", 5000)
	W.theme("SpeedStorm", 300)
	advance(1)
	same("remplacé par un autre thème : son annonce, pas de bilan", W.shownPanels() .. " " .. W.top().StartEvent.Pop.EventTitle.Text, "StartEvent SPEED STORM")
	advance(6)
	check("pas de bilan après", W.shownPanels() == "")
	W.me:SetAttribute("Cash", 6000)
	W.theme(nil)
	advance(0.5)
	same("arrêté par l'admin : le bilan", W.shownPanels() .. " " .. W.top().Recap.Pop.CashGained.AmountLabel.Text, "Recap +$1K")
	W = world(PHONE, { settle = 0.5, start = function(W) W.boost("Speed", 2, 9) end })
	advance(1)
	check("un boost seul : rouge, sans LastSeconds", W.shownPanels() == "" and W.card("Boost_Speed").Pop.RedFace.Visible)
end)

---- 8. Vol, fenêtre, arrivée, réapparition
scenario("scénario 8", function()
	for _, case in { { "Carrying", "Rare" }, { "StealthStore", "Store_1" }, { "RevealProtected", true } } do
		local W = world(PHONE, {})
		W.me:SetAttribute(case[1], case[2])
		W.theme("Disco", 300)
		advance(1)
		check(`{case[1]} : ni annonce, la rangée reste`, W.shownPanels() == "" and W.cards() == "Theme_Disco:CardFull" and W.top().Row.Visible)
		W.me:SetAttribute(case[1], nil)
		advance(5)
		check(`{case[1]} : pas d'annonce en retard`, W.shownPanels() == "")
	end
	for _, name in { "IsHeistTimerShown", "InHeist", "IsChased", "IsShown" } do
		local W = world(PHONE, {})
		W.says[name] = true
		W.theme("Disco", 300)
		advance(1)
		check(`{name} : pas d'annonce`, W.shownPanels() == "" and W.cards() == "Theme_Disco:CardFull")
	end
	local W = world(PHONE, {})
	W.theme("Disco", 14)
	advance(1)
	W.me:SetAttribute("Carrying", "Rare")
	advance(0.5)
	check("un vol commence : l'annonce sort tout de suite, la rangée revient", W.shownPanels() == "" and W.top().Row.Visible and W.cards() == "Theme_Disco:CardFull")
	W.me:SetAttribute("Cash", 5000)
	advance(5)
	check("dernières secondes d'un vol : la carte rougit, sans LastSeconds", W.shownPanels() == "" and W.card("Theme_Disco").Pop.RedFace.Visible)
	advance(8)
	W.expire()
	advance(1)
	same("fin pendant un vol : pas de bilan", W.shownPanels(), "")

	W = world(PHONE, {})
	W.boost("Speed", 2, 300)
	settle()
	W.mask.Push("PanelFocus", { KeepScreens = { "UI_RobuxShop" } })
	check("fenêtre ouverte : tout est caché", W.top().Enabled == false)
	W.boost("Cash", 2, 300)
	advance(5)
	check("fenêtre ouverte : reste caché", W.top().Enabled == false)
	W.mask.Pop("PanelFocus")
	advance(1.1)
	check("fermée : la rangée revient, le temps a continué", W.top().Enabled and W.card("Boost_Speed").Pop.EventTimer.Text == "4:50", W.card("Boost_Speed").Pop.EventTimer.Text)

	W = world(PHONE, { settle = 1.5, start = function(W) W.theme("Disco", 200) end })
	check("arrivé au milieu : la carte, sans annonce", W.shownPanels() == "" and W.cards() == "Theme_Disco:CardFull")
	W.top():Destroy()
	advance(0.2)
	W.copy()
	advance(1.5)
	check("écran refait (réapparition) : la carte, sans annonce", W.shownPanels() == "" and W.cards() == "Theme_Disco:CardFull" and W.top().Enabled and W.card("Theme_Disco") ~= nil)
	W.boost("Speed", nil)
	W.boost("Cash", nil)
	W.theme(nil)
	advance(3)
	check("tout arrêté par l'admin : rien, écran éteint", W.cards() == "" and W.top().Enabled == false)
	W.boost("Luck", 2, 300)
	advance(1)
	same("relancé après un arrêt : annoncé", W.shownPanels(), "StartEvent")

	-- File du haut : une annonce d'achat d'abord, la nôtre ensuite, les cartes sans attendre.
	W = world(PHONE, {})
	W.slot.Enqueue("Announce", function() task.wait(4) end)
	W.boost("Luck", 2, 300)
	advance(1.2)
	check("file du haut occupée : la carte est là, l'annonce attend", W.shownPanels() == "" and W.cards() == "Boost_Luck:CardFull")
	advance(3.2)
	same("file libre : l'annonce", W.shownPanels(), "StartEvent")
end)

---- 9. Échelles, marges, et ce qui se tient sous la rangée
scenario("scénario 9", function()
	local function measure(size, more)
		local W = world(size, more)
		W.boost("Speed", 2, 300)
		advance(0.9)
		local panel, a = W.top().StartEvent, 0
		a = panel.Pop.PopScale.Scale
		advance(3.5)
		local function r(x) return math.round(x * 100) / 100 end
		return W, `{r(W.top().Row.DeviceScale.Scale)} {r(W.top().Row.Position.Y.Offset)} {r(a)} {r(panel.Position.Y.Offset)} {W.me:GetAttribute("EventTopBottom") and r(W.me:GetAttribute("EventTopBottom"))}`
	end
	local W, got = measure(PHONE)
	same("844 × 390 : rangée ×1 à 8 px du haut, annonce ×1 au même bord, sous la rangée à 60", got, "1 30 1 64 60")
	W, got = measure(SMALL)
	same("667 × 375 : 6 px, annonce ×0,86, 60 px", got, "1 28 0.86 54.16 60")
	W, got = measure({ w = 1024, h = 710 })
	same("1024 × 710 : ×1,2 à 14 px, annonce ×1,2", got, "1.2 40.4 1.2 81.2 76.4")
	W, got = measure({ w = 1366, h = 768 })
	same("1366 × 768 : annonce ×1,3", string.split(got, " ")[3], "1.3")
	W, got = measure(PC)
	same("1920 × 1080 : ×1,6, annonce ×1,75", got, "1.6 49.2 1.75 112 97.2")
	-- Écran de jeu sous la barre de Roblox (58 px) : 97,2 - 58 = 39,2 ; HeistTimer est déjà plus bas (96 + 58).
	same("PC : le bandeau de zone descend sous la rangée", tostring(W.gui.UI_ZoneBanner.Banner.Position), "{0.5, 0, 0, 39.2}")
	same("PC : HeistTimer, déjà plus bas, ne bouge pas", tostring(W.gui.UI_HUD.HeistTimer.Position), "{0.5, 0, 0.094, 0}")
	same("PC : hauteur de la barre de zone", W.me:GetAttribute("EventTopHudY"), 97.2 - 58)
	W.boost("Speed", nil)
	advance(2)
	same("plus rien : tout revient à sa place", tostring(W.gui.UI_ZoneBanner.Banner.Position), "{0.5, 0, 0, 4}")
	check("plus rien : attributs retirés", W.me:GetAttribute("EventTopHudY") == nil and W.me:GetAttribute("EventTopTheftY") == nil and W.me:GetAttribute("EventTopBottom") == nil)
	W, got = measure({ w = 1920, h = 1080, console = true })
	same("télé : 54 px du haut", W.top().Row.Position.Y.Offset, 54 + 35.2)
	-- Télé sans barre de Roblox : HeistTimer à 101 px, bas de la rangée à 54 + 83,2 = 137,2.
	same("télé : HeistTimer descend sous la rangée", math.round((W.gui.UI_HUD.HeistTimer.Position.Y.Scale * 1080 + W.gui.UI_HUD.HeistTimer.Position.Y.Offset) * 10) / 10, 137.2)

	W = world(PHONE, { settle = 0.5, start = function(W) W.boost("Speed", 2, 300) end })
	same("téléphone : alerte de vol à 62", W.me:GetAttribute("EventTopTheftY"), 62)
	W.gui.UI_HUD.HeistTimer.Visible = true
	same("téléphone : HeistTimer là, l'alerte lui laisse la place", W.me:GetAttribute("EventTopTheftY"), -2000)
	W.gui.UI_HUD.HeistTimer.Visible = false
	same("HeistTimer parti : l'alerte revient", W.me:GetAttribute("EventTopTheftY"), 62)
	W.mask.Push("Chase", { KeepScreens = { "UI_Chase" } })
	check("écran masqué (RUN!, fenêtre) : rien n'est décalé", W.me:GetAttribute("EventTopTheftY") == nil)
end)

---- 10. Coût : une reprise par lancement, puis une par seconde ; rien sans événement
scenario("scénario 10", function()
	local W = world(PHONE, {})
	local real, count = W.model.Collect, 0
	local spy = { Collect = function(...) count += 1 return real(...) end }
	-- Model est figé : on compte par la lecture de l'heure de fin de la chance du serveur, faite une fois par reprise.
	local get = W.ws.GetAttribute
	local reads = 0
	W.ws.ServerReads = nil
	rawset(W.ws, "GetAttribute", function(self, name)
		if name == "GuardsSleepEndsAt" then reads += 1 end
		return get(self, name)
	end)
	advance(10)
	same("rien en cours : aucune reprise en 10 s", reads, 0)
	W.me:SetAttribute("Carrying", "Rare")
	W.boost("Speed", 2, 300)
	advance(0.05)
	check("un lancement (douze attributs) : une seule reprise", reads <= 1, reads)
	reads = 0
	advance(10)
	check("puis une par seconde", reads >= 9 and reads <= 12, reads)
	rawset(W.ws, "GetAttribute", nil)
end)

---- 11. Serveur : les attributs du coffre pour tous, le temps qu'il est fermé
scenario("scénario 11", function()
	local W = world(PC, {})
	W.server.Start()
	local vault = Instance.new("Model")
	vault.Parent = W.ws
	for name, value in { Zone = 6, EndsAt = CLOCK + 180, HP = 900, MaxHP = 1000 } do vault:SetAttribute(name, value) end
	table.insert(W.tagged, vault)
	W.tagSignal:Fire(vault)
	advance(0.2)
	same("coffre : sa carte, loin ou près", W.cards() .. " " .. W.card("Vault").Pop.HPBar.HPText.Text, "Vault:CardTarget 900 / 1000")
	vault:SetAttribute("HP", 400)
	advance(0.7)
	same("coffre : PV suivis", W.card("Vault").Pop.HPBar.HPText.Text, "400 / 1000")
	vault:SetAttribute("OpenedAt", CLOCK)
	advance(1)
	check("coffre ouvert : plus d'attribut ni de carte", W.ws:GetAttribute("VaultEndsAt") == nil and W.cards() == "")
end)

---- 12. L-1050 point 10 (Features.EventDisplay) : pendant un événement, les pastilles de boost restent en bas à droite
scenario("scénario 12", function()
	local W = world(PC, { display = true, hudMenu = true })
	for _, name in { "VIP", "DoubleCash", "DoubleTraining" } do W.me:SetAttribute("Pass" .. name, true) end
	settle()
	same("sans événement : les bonus permanents", table.concat(W.pills.GetState().Pills, " "), "Bonus_Friend Bonus_Vip Bonus_Cash Bonus_Training")
	W.me:SetAttribute("CashX2Until", CLOCK + 600)
	W.boost("Luck", 2, 300)
	settle()
	local pills = table.concat(W.pills.GetState().Pills, " ")
	same("Luck ×2 d'un admin : sa pastille est là, avec les autres", pills, "Abuse_Luck Boost_CashX2 Bonus_Friend Bonus_Vip Bonus_Cash Bonus_Training")
	same("… et la rangée du haut aussi", W.main.GetState().Panel == nil and string.find(W.cards(), "Boost_Luck", 1, true) ~= nil, true)
	same("son ×N et son temps", W.gui.UI_EventPills.Pills.Pill_Abuse_Luck.FactorLabel.Text .. " " .. tostring(W.gui.UI_EventPills.Pills.Pill_Abuse_Luck.Bubble.BubbleTimer.Visible), "×2 true")
	same("aucun ruban : l'annonce est en haut", #W.pills.GetState().Ribbons, 0)
	W.theme("Disco", 200)
	settle()
	local kept = true
	for _ = 1, 100 do
		advance(1)
		kept = kept and string.find(table.concat(W.pills.GetState().Pills, " "), "Abuse_Luck", 1, true) ~= nil and W.gui.UI_EventPills.Enabled ~= false
	end
	check("pendant tout un DISCO : la pastille Luck ×2 ne disparaît jamais", kept, table.concat(W.pills.GetState().Pills, " "))
	same("aucun ruban pendant le thème", #W.pills.GetState().Ribbons, 0)
	advance(201)
	same("à la fin de Luck : sa pastille part, les autres restent", table.concat(W.pills.GetState().Pills, " "), "Boost_CashX2 Bonus_Friend Bonus_Vip Bonus_Cash Bonus_Training")
end)

summary()
