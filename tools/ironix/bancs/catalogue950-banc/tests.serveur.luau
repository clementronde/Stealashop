--!nocheck
-- Banc catalogue950, partie serveur : sections 0 à 5 (préambule : pre.serveur.luau).
---------------------------------------------------------------- 0. config
-- Régressions attrapées : prix ou facteur faux ; offre vendue interrupteur coupé ; Id posé dans le dépôt (achat possible avant
-- la création des produits) ; échelle Cash qui ne continue pas (ou continue coupée) ; pass Sleeping Guards permanent ajouté.
section(`0 config (passe {PASS})`)
do
	local p, g = Mon.ProductByKey, Mon.PassByKey
	check(g.CashTier32.Price == 399 and g.CashTier32.Multiplier == 32 and g.CashTier64.Price == 799 and g.CashTier64.Multiplier == 64, `×32 Cash 399 R$, ×64 Cash 799 R$ ({g.CashTier32.Price}, {g.CashTier64.Price})`)
	check(g.CashTier32.Ready == ON and g.CashTier64.Ready == ON, `×32 et ×64 Cash : Ready = {tostring(ON)}`)
	check(g.CashTier32.DisplayName == "×32 Cash" and g.CashTier64.DisplayName == "×64 Cash", "noms ×32 Cash, ×64 Cash")
	check(g.DoubleLuck.Price == 199 and g.DoubleLuck.LuckFactor == 2 and g.DoubleLuck.Ready == ON and g.DoubleLuck.DisplayName == "×2 Luck", `×2 Luck : 199 R$, facteur 2, Ready = {tostring(ON)}`)
	check(Mon.DoubleLuck.Attribute == "PassDoubleLuck" and Mon.DoubleLuck.Factor == 2 and Mon.DoubleLuck.Live == ON, "Monetization.DoubleLuck : PassDoubleLuck, ×2")
	local cash = `{p.ServerCash2.Price}/{p.ServerCash4.Price}/{p.ServerCash8.Price}`
	local speed = `{p.ServerSpeed2.Price}/{p.ServerSpeed4.Price}/{p.ServerSpeed8.Price}`
	check(cash == "19/49/99" and speed == "19/49/99", `Server Cash {cash}, Server Speed {speed} (19/49/99)`)
	for _, row in { { "ServerCash2", "Cash", 2 }, { "ServerCash4", "Cash", 4 }, { "ServerCash8", "Cash", 8 }, { "ServerSpeed2", "Speed", 2 }, { "ServerSpeed4", "Speed", 4 }, { "ServerSpeed8", "Speed", 8 } } do
		local product = p[row[1]]
		check(product.Server == row[2] and product.ServerFactor == row[3] and product.ServerMinutes == 30 and product.Tab == "Boosts" and product.Ready == ON, `{row[1]} : {row[2]} ×{row[3]}, 30 min, onglet Boosts, Ready = {tostring(ON)}`)
		check(product.Luck == nil and product.Minutes == nil and product.X2 == nil, `{row[1]} : ni chance du serveur, ni pack d'argent, ni ×2 personnel`)
	end
	check(Mon.ServerBoosts.Live == ON, `ServerBoosts.Live = {tostring(ON)}`)
	check(Mon.ServerBoosts.Cash.Attribute == "ServerCash" and Mon.ServerBoosts.Cash.EndsAtAttribute == "ServerCashEndsAt" and Mon.ServerBoosts.Speed.Attribute == "ServerSpeed" and Mon.ServerBoosts.Speed.EndsAtAttribute == "ServerSpeedEndsAt", "attributs du Workspace des deux familles")
	local ids = `{g.CashTier32.Id},{g.CashTier64.Id},{g.DoubleLuck.Id},{p.ServerCash2.Id},{p.ServerCash4.Id},{p.ServerCash8.Id},{p.ServerSpeed2.Id},{p.ServerSpeed4.Id},{p.ServerSpeed8.Id}`
	check(ids == (if IDS then "9432,9464,9500,9612,9614,9618,9622,9624,9628" else "0,0,0,0,0,0,0,0,0"), `Ids : {ids}`)
	local needs = Mon.ServerLuck.Stairs.Needs
	check(needs.ServerLuck4 == 2 and needs.ServerLuck8 == 4, "escalier de la Server Luck inchangé")
	check(needs.ServerCash4 == (if ON then 2 else nil) and needs.ServerCash8 == (if ON then 4 else nil) and needs.ServerSpeed4 == (if ON then 2 else nil) and needs.ServerSpeed8 == (if ON then 4 else nil), `escalier Server Cash / Speed : {tostring(needs.ServerCash4)}, {tostring(needs.ServerCash8)}`)
	check(g.SleepGuards == nil and g.SleepingGuards == nil, "aucun gamepass Sleeping Guards permanent")
	-- Échelle Cash : carte du palier suivant, MAX au dernier.
	local function cardFor(owned)
		return Mon.CashCardKey(function(key)
			return owned[key] == true
		end)
	end
	local upTo16 = { DoubleCash = true, CashTier4 = true, CashTier8 = true, CashTier16 = true }
	local upTo32 = { DoubleCash = true, CashTier4 = true, CashTier8 = true, CashTier16 = true, CashTier32 = true }
	local all = { DoubleCash = true, CashTier4 = true, CashTier8 = true, CashTier16 = true, CashTier32 = true, CashTier64 = true }
	check(cardFor({}) == "DoubleCash", "sans palier : carte ×2 Cash")
	check(cardFor({ DoubleCash = true }) == "CashTier4", "×2 possédé : carte ×4 (jamais ×32 sans les paliers d'avant)")
	check(cardFor(upTo16) == (if ON then "CashTier32" else "CashTier16"), `×16 possédé : carte {cardFor(upTo16)}`)
	check(cardFor(upTo32) == (if ON then "CashTier64" else "CashTier16"), `×32 possédé : carte {cardFor(upTo32)}`)
	check(cardFor(all) == (if ON then "CashTier64" else "CashTier16"), `tout possédé : carte {cardFor(all)} (MAX)`)
	check(Mon.IsCashTier("CashTier32") == ON and Mon.IsCashTier("CashTier64") == ON and Mon.IsCashTier("CashTier16") == true, "IsCashTier suit l'interrupteur pour ×32 et ×64")
	check(#Mon.CashTiers.Ladder == (if ON then 6 else 4), `échelle Cash : {#Mon.CashTiers.Ladder} marches`)
end

---------------------------------------------------------------- 1. ×32 et ×64 Cash
-- Relecture du 17/12 : interrupteur recoupé après une vente, un palier ×32 ou ×64 payé garde son effet (attentes d'avant, à 16
-- dans la passe off : tests.serveur.luau.avant-relecture).
-- Régressions attrapées : ×32 ou ×64 pas appliqué, ou perdu quand la vente est recoupée ; paliers multipliés entre eux ; gamepass donné sur la
-- seule foi du signal du client (sans possession confirmée par Roblox) ; signal rejoué qui redonne ; acquis perdus au retour.
section("1 échelle Cash : ×32 puis ×64")
if IDS then
	MARKET.owns[201] = { [9402] = true, [9404] = true, [9408] = true, [9416] = true }
	MARKET.owns[202] = { [9402] = true }
	local ana = join("Ana", newProfile8(), 201)
	local ben = join("Ben", newProfile8(), 202)
	advance(3)
	check(near(income(ana), 16) and near(income(ben), 2), `départ : Ana ×{income(ana)} (16), Ben ×{income(ben)} (2)`)
	-- Achat de ×32 confirmé par Roblox.
	MARKET.owns[201][9432] = true
	finishPassPurchase(ana, 9432, true)
	advance(3)
	check(MS.HasPass(ana, "CashTier32") == true and ana:GetAttribute("PassCashTier32") == true, "×32 Cash acheté : possédé, attribut PassCashTier32")
	check(near(income(ana), 32), `Ana après ×32 : ×{income(ana)} (attendu 32, interrupteur coupé compris : un palier payé compte toujours)`)
	local unlocked = count(ana, "×32 Cash unlocked!")
	check(unlocked == 1, `message « ×32 Cash unlocked! » une fois ({unlocked})`)
	finishPassPurchase(ana, 9432, true) -- signal rejoué
	advance(3)
	check(count(ana, "×32 Cash unlocked!") == 1 and near(income(ana), 32), "signal rejoué : rien de plus")
	MARKET.owns[201][9464] = true
	finishPassPurchase(ana, 9464, true)
	advance(3)
	check(near(income(ana), 64), `Ana après ×64 : ×{income(ana)} (attendu 64 : le plus haut seul, jamais 32 × 64)`)
	check(near(MS.GetTemporaryIncomeMultiplier(ana), 1), "×64 Cash : permanent (part temporaire ×1)")
	-- Signal de fin d'achat sans possession chez Roblox (client tricheur) : rien.
	finishPassPurchase(ben, 9432, true)
	advance(8)
	check(MS.HasPass(ben, "CashTier32") == false and ben:GetAttribute("PassCashTier32") == nil and near(income(ben), 2), `Ben, ×32 sans possession confirmée : refusé (×{income(ben)})`)
	check(count(ben, "×32 Cash unlocked!") == 0, "Ben : aucun message d'achat")
	-- Retour : acquis gardés.
	leave(ana)
	advance(2)
	local back = join("Ana", newProfile8(), 201)
	advance(3)
	check(near(income(back), 64), `retour d'Ana : ×{income(back)} (64)`)
	leave(back)
	leave(ben)
	advance(2)
else
	check(Mon.PassByKey.CashTier32.Id == 0 and Mon.PassByKey.CashTier64.Id == 0, "Id 0 : aucun gamepass ×32 / ×64 à lire ni à vendre")
	MARKET.owns[203] = { [0] = true }
	local zed = join("Zed", newProfile8(), 203)
	advance(3)
	finishPassPurchase(zed, 0, true)
	advance(3)
	check(MS.HasPass(zed, "CashTier32") == false and MS.HasPass(zed, "CashTier64") == false and MS.HasPass(zed, "DoubleLuck") == false and near(income(zed), 1), "Id 0 : un signal d'achat du gamepass 0 ne donne rien")
	local asked = 0
	for _, call in MARKET.ownsCalls do
		if call.passId == 0 then
			asked += 1
		end
	end
	check(asked == 0, `Id 0 : possession jamais demandée à Roblox ({asked})`)
	leave(zed)
	advance(2)
end

---------------------------------------------------------------- 2. ×2 Luck permanent
-- Régressions attrapées : chance personnelle pas doublée ; doublée sans le gamepass ; droit perdu au retour ; droit pris sur
-- les reçus de Luck3 ; compte restreint (objets payants au hasard) qui en profite ; dose ×3 remplacée au lieu de multipliée.
section("2 ×2 Luck permanent")
if IDS then
	MARKET.owns[211] = { [9500] = true }
	local lea = join("Lea", newProfile8(), 211)
	local tom = join("Tom", newProfile8(), 212)
	advance(3)
	check(lea:GetAttribute("PaidRandomItems") == "allowed", `règle du compte lue par le serveur : {tostring(lea:GetAttribute("PaidRandomItems"))}`)
	check(MS.HasPass(lea, "DoubleLuck") == true and lea:GetAttribute("PassDoubleLuck") == true, "Lea : gamepass ×2 Luck possédé, attribut PassDoubleLuck")
	check(near(OpenLuck.PassFactorOf(lea), 2) and near(OpenLuck.PersonalFactorOf(lea), 2), `Lea : chance personnelle ×{OpenLuck.PersonalFactorOf(lea)} (2)`)
	check(near(OpenLuck.PersonalFactorOf(tom), 1) and tom:GetAttribute("PassDoubleLuck") == nil, `Tom (sans gamepass) : ×{OpenLuck.PersonalFactorOf(tom)} (1)`)
	check(lea:GetAttribute("PersonalLuck") == nil and dataOf(lea).Boosts.PersonalLuckEndsAt == nil, "aucune dose Luck3 posée par le gamepass (droit propre)")
	local purchases = 0
	for _ in dataOf(lea).Purchases do
		purchases += 1
	end
	check(purchases == 0, `aucun reçu noté pour le gamepass ({purchases})`)
	-- Un reçu Luck3 de Tom ne lui donne pas le gamepass.
	local luck3 = Mon.ProductByKey.Luck3
	if luck3.Id ~= 0 and luck3.Ready then
		local d = settle(receipt(tom, luck3.Id, "C950-L3"))
		check(d == GRANTED and near(OpenLuck.PersonalFactorOf(tom), 3) and MS.HasPass(tom, "DoubleLuck") == false, `Tom, dose ×3 de 30 min : ×{OpenLuck.PersonalFactorOf(tom)} (3), pas de gamepass`)
		local d2 = settle(receipt(lea, luck3.Id, "C950-L3b"))
		check(d2 == GRANTED and near(OpenLuck.PersonalFactorOf(lea), 6), `Lea, gamepass ×2 et dose ×3 : ×{OpenLuck.PersonalFactorOf(lea)} (6)`)
		advance(1900, 0.5)
		check(near(OpenLuck.PersonalFactorOf(lea), 2) and near(OpenLuck.PersonalFactorOf(tom), 1), `après la dose : Lea ×{OpenLuck.PersonalFactorOf(lea)} (2, pour toujours), Tom ×{OpenLuck.PersonalFactorOf(tom)} (1)`)
	else
		check(false, "Luck3 pas vendu dans la copie du banc : cumul non vérifié")
	end
	-- Compte restreint : pas d'effet (comme la chance du serveur).
	lea:SetAttribute("PaidRandomItems", "restricted")
	check(near(OpenLuck.PersonalFactorOf(lea), 1), "compte restreint : ×1")
	lea:SetAttribute("PaidRandomItems", "allowed")
	-- PolicyService en erreur pour un propriétaire du gamepass (règle inchangée, rendue visible) : tant que la règle du compte
	-- n'est pas lue, pas d'effet (comme la chance du serveur) ; lue à la relecture suivante (20 s), l'effet arrive seul.
	MARKET.owns[213] = { [9500] = true }
	A584_FAIL.Pol = true
	local pol = join("Pol", newProfile8(), 213)
	advance(3)
	check(pol:GetAttribute("PassDoubleLuck") == true and pol:GetAttribute("PaidRandomItems") == nil, `PolicyService en erreur : gamepass possédé, règle du compte pas lue ({tostring(pol:GetAttribute("PaidRandomItems"))})`)
	check(near(OpenLuck.PersonalFactorOf(pol), 1), `PolicyService en erreur : chance personnelle ×{OpenLuck.PersonalFactorOf(pol)} (1 tant que la règle n'est pas lue)`)
	A584_FAIL.Pol = nil
	advance(25, 0.5)
	check(pol:GetAttribute("PaidRandomItems") == "allowed" and near(OpenLuck.PersonalFactorOf(pol), 2), `PolicyService revenu : règle {tostring(pol:GetAttribute("PaidRandomItems"))}, chance ×{OpenLuck.PersonalFactorOf(pol)} (2, sans racheter ni revenir)`)
	leave(pol)
	-- Retour : droit gardé.
	leave(lea)
	advance(2)
	local back = join("Lea", newProfile8(), 211)
	advance(3)
	check(back:GetAttribute("PassDoubleLuck") == true and near(OpenLuck.PersonalFactorOf(back), 2), `retour de Lea : ×{OpenLuck.PersonalFactorOf(back)} (2)`)
	leave(back)
	leave(tom)
	advance(2)
else
	check(Mon.PassByKey.DoubleLuck.Id == 0, "Id 0 : gamepass ×2 Luck pas en vente")
end

---------------------------------------------------------------- 3. Server Cash
-- Régressions attrapées : boost pour l'acheteur seul ; facteur ou durée faux ; reçu rejoué qui ajoute une tranche ; plus
-- faible qui écrase le plus fort au lieu d'attendre ; annonce absente ou en double ; boost compté dans les packs d'argent
-- (part permanente) ; pas multiplié avec le gamepass ; file qui ne finit pas ; vendu coupé ou avec un Id 0.
section("3 Server Cash")
do
	MARKET.owns[221] = { [9402] = true }
	local amy = join("Amy", newProfile8(), 221) -- possède ×2 Cash
	local bob = join("Bob", newProfile8(), 222)
	local cat = join("Cat", newProfile8(), 223)
	advance(3)
	if not IDS then
		local d = settle(receipt(bob, 0, "C950-ZERO"))
		check(d == LATER, `Id 0 : reçu du produit 0 → {decisionName(d)}`)
		ask(bob, "ServerCash2")
		ask(bob, "ServerCash4")
		check(#MARKET.prompts == 0, `Id 0 : aucune fenêtre d'achat ({#MARKET.prompts})`)
		check(attr("ServerCash") == nil and near(income(bob), 1), "Id 0 : aucun boost")
	elseif not ON then
		local d = settle(receipt(bob, 9612, "C950-OFF"))
		check(d == LATER, `coupé : reçu Server Cash → {decisionName(d)}`)
		check(attr("ServerCash") == nil and near(income(bob), 1) and near(income(amy), 2), "coupé : aucun boost, revenus comme avant")
		ask(bob, "ServerCash2")
		check(prompts(bob, 9612) == 0, "coupé : aucune fenêtre d'achat")
	else
		-- Escalier : ×4 refusé tant qu'aucun ×2 ne tourne.
		ask(bob, "ServerCash4")
		check(prompts(bob, 9614) == 0 and count(bob, "×2 Server Cash must be active first!") == 1, "×4 demandé sans ×2 en cours : refusé, message, aucune fenêtre")
		local d1 = settle(receipt(bob, 9612, "C950-SC1"))
		check(d1 == GRANTED, `reçu ×2 : {decisionName(d1)}`)
		check(attr("ServerCash") == 2 and attr("ServerCashBy") == "Bob" and near(left("ServerCashEndsAt"), 1800, 3), `attributs : ×{tostring(attr("ServerCash"))}, par {tostring(attr("ServerCashBy"))}, encore {math.floor(left("ServerCashEndsAt"))} s`)
		check(near(income(bob), 2) and near(income(cat), 2), `tous les joueurs : Bob ×{income(bob)}, Cat ×{income(cat)} (2)`)
		check(near(income(amy), 4), `Amy (×2 Cash possédé) : ×{income(amy)} (2 × 2 = 4)`)
		check(near(MS.GetTemporaryIncomeMultiplier(cat), 2), "part temporaire ×2 (ni packs d'argent ni hors ligne)")
		check(near(tread(cat), 1), "Server Cash : tapis inchangé")
		local text = "Bob gave the whole server ×2 CASH for 30 min!"
		check(count(amy, text) == 1 and count(bob, text) == 1 and count(cat, text) == 1, `annonce à tous, une fois ({count(amy, text)}, {count(bob, text)}, {count(cat, text)})`)
		-- Reçu rejoué.
		local d1b = settle(receipt(bob, 9612, "C950-SC1"))
		check(d1b == GRANTED and near(left("ServerCashEndsAt"), 1800, 6) and count(cat, text) == 1, `même reçu rejoué : ni tranche ni annonce de plus (encore {math.floor(left("ServerCashEndsAt"))} s)`)
		-- ×4 permis maintenant ; ×8 pas encore.
		ask(cat, "ServerCash4")
		check(prompts(cat, 9614) == 1, "×4 demandé avec ×2 en cours : fenêtre d'achat ouverte par le serveur")
		ask(cat, "ServerCash8")
		check(prompts(cat, 9618) == 0 and count(cat, "×4 Server Cash must be active first!") == 1, "×8 demandé avec ×2 en cours : refusé")
		-- ×8 payé (reçu toujours livré), puis ×4 : en attente derrière le ×8.
		local d8 = settle(receipt(cat, 9618, "C950-SC8"))
		check(d8 == GRANTED and attr("ServerCash") == 8 and attr("ServerCashBy") == "Cat" and attr("ServerCashQueuedMax") == 2, `×8 : tourne tout de suite, ×2 en attente (×{tostring(attr("ServerCash"))}, attente ×{tostring(attr("ServerCashQueuedMax"))})`)
		check(near(income(bob), 8) and near(income(amy), 16), `revenus : Bob ×{income(bob)} (8), Amy ×{income(amy)} (16) : jamais 2 × 8 de serveur`)
		local d4 = settle(receipt(amy, 9614, "C950-SC4"))
		local queued = "Amy gave the server ×4 CASH for 30 min! Starts after the current one."
		check(d4 == GRANTED and attr("ServerCash") == 8 and attr("ServerCashQueuedMax") == 4, `×4 pendant le ×8 : en attente (×{tostring(attr("ServerCash"))}, attente ×{tostring(attr("ServerCashQueuedMax"))})`)
		check(count(bob, queued) == 1, "annonce « Starts after the current one. » une fois")
		check(near(left("ServerCashEndsAt"), 1800, 8), `le ×8 dure 30 min (encore {math.floor(left("ServerCashEndsAt"))} s)`)
		advance(1810, 0.5)
		check(attr("ServerCash") == 4 and near(income(bob), 4), `après 30 min : le ×4 prend la suite (×{tostring(attr("ServerCash"))})`)
		advance(1800, 0.5)
		check(attr("ServerCash") == 2 and near(income(bob), 2) and attr("ServerCashQueuedMax") == nil, `puis le ×2 reprend son reste (×{tostring(attr("ServerCash"))})`)
		advance(1810, 0.5)
		check(attr("ServerCash") == nil and attr("ServerCashEndsAt") == nil and attr("ServerCashBy") == nil, "fin de la file : attributs retirés")
		check(near(income(bob), 1) and near(income(amy), 2) and near(MS.GetTemporaryIncomeMultiplier(bob), 1), `après la fin : Bob ×{income(bob)} (1), Amy ×{income(amy)} (2)`)
		check(attr("ServerSpeed") == nil and attr("ServerLuck") == nil, "ni Server Speed ni Server Luck touchés")
	end
	leave(amy)
	leave(bob)
	leave(cat)
	advance(2)
end

---------------------------------------------------------------- 4. Server Speed
-- Régressions attrapées : Server Speed appliqué aux revenus au lieu du tapis ; pour l'acheteur seul ; deux ×2 qui font ×4
-- au lieu d'1 h de ×2 ; pas multiplié avec le gamepass Speed.
section("4 Server Speed")
if ON and IDS then
	local dan = join("Dan", newProfile8(), 231)
	local eve = join("Eve", newProfile8(), 232)
	advance(3)
	local d1 = settle(receipt(dan, 9622, "C950-SS1"))
	check(d1 == GRANTED and attr("ServerSpeed") == 2 and attr("ServerSpeedBy") == "Dan" and near(left("ServerSpeedEndsAt"), 1800, 3), `×2 Speed : ×{tostring(attr("ServerSpeed"))}, encore {math.floor(left("ServerSpeedEndsAt"))} s`)
	check(near(tread(dan), 2) and near(tread(eve), 2), `tapis de tous : Dan ×{tread(dan)}, Eve ×{tread(eve)} (2)`)
	check(near(income(eve), 1) and attr("ServerCash") == nil, "Server Speed : revenus inchangés")
	check(count(eve, "Dan gave the whole server ×2 SPEED for 30 min!") == 1, "annonce à Eve, une fois")
	local d2 = settle(receipt(eve, 9622, "C950-SS2"))
	check(d2 == GRANTED and attr("ServerSpeed") == 2 and near(left("ServerSpeedEndsAt"), 3600, 8) and near(tread(eve), 2), `deux ×2 : 1 h de ×2, pas ×4 (encore {math.floor(left("ServerSpeedEndsAt"))} s, ×{tread(eve)})`)
	advance(3620, 0.5)
	check(attr("ServerSpeed") == nil and near(tread(eve), 1), `après 1 h : fini (×{tread(eve)})`)
	leave(dan)
	leave(eve)
	advance(2)
else
	check(attr("ServerSpeed") == nil, "pas vendu dans cette passe : aucun Server Speed")
end

---------------------------------------------------------------- 4b. don en erreur, refait une seule fois
-- Régressions attrapées : reçu payé dont le don a levé une erreur perdu ; redonné à chaque essai (entrée de PendingGrants
-- jamais retirée : la tranche s'ajouterait toutes les 60 s) ; redonné par le reçu rejoué ; annoncé plusieurs fois.
section("4b don de boost serveur en erreur, refait une fois")
if ON and IDS then
	local hal = join("Hal", newProfile8(), 235)
	advance(8, 0.5) -- au-delà du premier essai des dons à refaire (5 s après le profil)
	local real = MS.ServerBoost.stairsMissing
	local thrown = 0
	MS.ServerBoost.stairsMissing = function(key)
		if thrown == 0 then
			thrown = 1
			error("panne posée par le banc")
		end
		return real(key)
	end
	local d = settle(receipt(hal, 9622, "C950-PEND"))
	local entry = dataOf(hal).PendingGrants and dataOf(hal).PendingGrants["C950-PEND"]
	check(thrown == 1 and attr("ServerSpeed") == nil and near(tread(hal), 1), `don en erreur : aucun boost (×{tostring(attr("ServerSpeed"))})`)
	check(type(entry) == "table" and entry.ProductId == 9622 and entry.Key == "ServerSpeed2" and entry.Tries == 1, `don à refaire gardé dans PendingGrants ({entry and entry.Key}, {entry and entry.Tries} essai)`)
	check(dataOf(hal).Purchases["C950-PEND"] ~= nil and d == GRANTED, `reçu noté, jamais redonné par Roblox ({decisionName(d)})`)
	check(count(hal, "Your purchase will be delivered shortly.") == 1, "le joueur est prévenu une fois")
	advance(70, 0.5) -- un essai toutes les 60 s
	check(attr("ServerSpeed") == 2 and attr("ServerSpeedBy") == "Hal" and near(left("ServerSpeedEndsAt"), 1770, 35), `refait : ×{tostring(attr("ServerSpeed"))}, encore {math.floor(left("ServerSpeedEndsAt"))} s (une tranche de 1800 s)`)
	check(dataOf(hal).PendingGrants["C950-PEND"] == nil, "entrée retirée de PendingGrants")
	check(count(hal, "Hal gave the whole server ×2 SPEED for 30 min!") == 1, "annoncé une fois")
	advance(200, 0.5) -- trois essais de plus : rien à refaire
	check(attr("ServerSpeed") == 2 and attr("ServerSpeedQueuedMax") == nil and near(left("ServerSpeedEndsAt"), 1570, 35), `trois essais plus tard : toujours une seule tranche (encore {math.floor(left("ServerSpeedEndsAt"))} s, attendu 1570)`)
	local again = settle(receipt(hal, 9622, "C950-PEND"))
	check(again == GRANTED and near(left("ServerSpeedEndsAt"), 1570, 40) and count(hal, "Hal gave the whole server ×2 SPEED for 30 min!") == 1, `reçu rejoué : rien de plus (encore {math.floor(left("ServerSpeedEndsAt"))} s)`)
	advance(1600, 0.5)
	check(attr("ServerSpeed") == nil and near(tread(hal), 1), "fin après 30 min, pas 1 h")
	MS.ServerBoost.stairsMissing = real
	leave(hal)
	advance(2)
else
	check(attr("ServerSpeed") == nil, "pas vendu dans cette passe : rien à refaire")
end

---------------------------------------------------------------- 5. arrêt du serveur
-- Régressions attrapées : file perdue à l'arrêt alors que la Server Luck est gardée ; crédit écrit dans la DataStore de la
-- Server Luck ; reprise en double ; BindToClose qui traîne sans rien à rendre ; lecture de DataStore à chaque arrivée alors
-- que rien n'est vendu.
section("5 arrêt du serveur et reprise")
check(#CLOSE_FNS == 1, `un seul BindToClose branché ({#CLOSE_FNS})`)
if ON and IDS then
	local fay = join("Fay", newProfile8(), 241)
	advance(3)
	check(callsTo("ServerCashCredit") == 14 and callsTo("ServerSpeedCredit") == 14, `une lecture des crédits par famille et par arrivée, 14 arrivées ({callsTo("ServerCashCredit")}, {callsTo("ServerSpeedCredit")})`)
	settle(receipt(fay, 9618, "C950-K8"))
	settle(receipt(fay, 9622, "C950-K2"))
	advance(600, 0.5)
	local done = 0
	for _, fn in CLOSE_FNS do
		taskLib.spawn(function()
			fn()
			done += 1
		end)
	end
	advance(2)
	check(done == 1, "BindToClose fini")
	local cash = DSS.data.ServerCashCredit and DSS.data.ServerCashCredit.Player_241
	local speed = DSS.data.ServerSpeedCredit and DSS.data.ServerSpeedCredit.Player_241
	check(type(cash) == "table" and #cash == 1 and cash[1].F == 8 and near(cash[1].S, 1200, 8), `crédit Server Cash rendu : ×{cash and cash[1] and cash[1].F} {cash and cash[1] and math.floor(cash[1].S)} s (×8, 1200 s)`)
	check(type(speed) == "table" and #speed == 1 and speed[1].F == 2 and near(speed[1].S, 1200, 8), `crédit Server Speed rendu : ×{speed and speed[1] and speed[1].F} {speed and speed[1] and math.floor(speed[1].S)} s (×2, 1200 s)`)
	check(DSS.data.ServerLuckCredit == nil or DSS.data.ServerLuckCredit.Player_241 == nil, "rien dans la DataStore de la Server Luck")
else
	local gus = join("Gus", newProfile8(), 242)
	advance(3)
	check(callsTo("ServerCashCredit") == 0 and callsTo("ServerSpeedCredit") == 0, `pas vendu : aucune lecture des crédits ({callsTo("ServerCashCredit")}, {callsTo("ServerSpeedCredit")})`)
	local done = 0
	for _, fn in CLOSE_FNS do
		taskLib.spawn(function()
			fn()
			done += 1
		end)
	end
	advance(0.2)
	check(done == 1, "rien à rendre : BindToClose rend la main tout de suite")
	leave(gus)
end

summary(`catalogue950 serveur {PASS}`)
