--!nocheck
-- Banc achats1312 (13/12, audit des achats Robux, agents/audit-1312/achats-rapport.md : I1, I2, M1) : vrais
-- MonetizationService, DataService, DisplayService, StatsService, ToolService, ShopService sur le faux Roblox d'a53 (comme
-- l807 et sleepguards), faux PolicyService d'a584 (Bob restreint, Cy en erreur, les autres permis). Le jeu du banc n'est
-- pas DEV : seules les valeurs PROD des interrupteurs comptent (ServerLuckPolicyServer, GrantEffectLast,
-- SpeedPackMessageFix ; les variantes …Dev restent true et ne doivent rien allumer ici).
-- Passe A1312_PASS (run.sh) : « on » (les trois allumés), « off » (coupés : comportement d'avant, défauts compris), « preuve »
-- (coupés, attentes de « on » : doit échouer).
-- Attendus en littéraux (500 $, 2 600 $, 3 600 s, 1 800 s, 4 800 Speed, « 14.4K »), jamais recalculés par le code testé.
-- Revue pr-test-analyzer : chaque section dit la régression qu'elle attrape.
local PASS = A1312_PASS
local FIXED = PASS ~= "off" -- attentes du comportement corrigé (on, preuve)
advance(1000)
startServer()
local MS = serverModule("MonetizationService")
local Mon = sharedModule("Config/Monetization")
local Telemetry = serverModule("TelemetryService")
local Shop = serverModule("ShopService")
local Stats = serverModule("StatsService")
local Ann = sharedModule("Announce")

local function decision(entry)
	settle(entry, 10)
	local d = entry.decision
	return if type(d) == "table" or type(d) == "userdata" then d.Name else tostring(d)
end
local function prompts(player, id)
	local n = 0
	for _, e in MARKET.prompts do
		if e.player == player and e.kind == "Product" and (id == nil or e.id == id) then
			n += 1
		end
	end
	return n
end
local function ask(player, key)
	fireAs(player, "PromptServerLuck", key)
	flush()
	advance(1.1) -- au-delà du débit du remote (1 par seconde)
end
local function pendingOf(player)
	local pending = dataOf(player).PendingGrants
	local n = 0
	if type(pending) == "table" then
		for _ in pending do
			n += 1
		end
	end
	return n
end
local function telemetry(player, sku)
	local list = {}
	for _, e in TELEMETRY do
		if e.player == player and e.kind == "Robux" and e.sku == sku then
			table.insert(list, e.amount)
		end
	end
	return list
end
local function owns(player, toolId)
	return table.find(dataOf(player).Tools.Owned, toolId) ~= nil
end
local function boostLeft(player, from)
	local endsAt = player:GetAttribute("CashBoostEndsAt")
	return if type(endsAt) == "number" then endsAt - from else nil
end
local function luckLeft(from)
	local endsAt = Workspace:GetAttribute("ServerLuckEndsAt")
	return if type(endsAt) == "number" then endsAt - from else nil
end
local function near(value, want)
	return type(value) == "number" and math.abs(value - want) <= 2
end
-- Annonces reçues par `player` (Announce ou Notify, à lui ou à tous) dont un texte contient `pattern`.
local function heard(player, pattern)
	local n = 0
	for _, e in REMOTE_LOG do
		if (e.name == "Announce" or e.name == "Notify") and (e.to == nil or e.to == player) then
			for i = 1, e.args.n do
				if type(e.args[i]) == "string" and string.find(e.args[i], pattern, 1, true) then
					n += 1
					break
				end
			end
		end
	end
	return n
end
local function retryWindow()
	advance(65, 0.5) -- au moins un passage des dons à refaire (toutes les 60 s)
end
local ID = {}
for _, key in { "ServerLuck2", "ServerLuck4", "ServerLuck8", "Cash10", "StarterPack", "Speed10" } do
	ID[key] = Mon.ProductByKey[key].Id
end

---------------------------------------------------------------- 0. réglages
-- Régressions attrapées : une variante …Dev qui allume la PROD ; un interrupteur pas suivi ; une offre testée plus vendue
-- (le banc ne vérifierait plus rien).
section(`0 réglages (passe {PASS})`)
local audit = MS.Audit
if PASS ~= "preuve" then
	local on = PASS == "on"
	check(audit ~= nil and audit.on("ServerLuckPolicyServer") == on and audit.on("GrantEffectLast") == on and audit.on("SpeedPackMessageFix") == on,
		`les trois interrupteurs lus {tostring(on)} (variantes …Dev ignorées hors DEV)`)
end
do
	local sold = true
	for key, id in ID do
		local p = Mon.ProductByKey[key]
		if id == 0 or p.Ready ~= true then
			sold = false
		end
	end
	check(sold and MS.IsEnabled(), "Server Luck ×2, ×4, ×8, Cash10, Starter Pack, Speed10 en vente, boutique allumée")
	check(Mon.CashPacks.MinPerMinute == 50 and Mon.StarterPack.Cash == 2600 and Mon.StarterPack.Tool == "Hammer" and Mon.StarterPack.BoostSeconds == 3600,
		"réglages : 50 $/min au moins, Starter Pack 2 600 $, Hammer, ×2 argent 3 600 s")
	check(Mon.ProductByKey.ServerLuck8.LuckMinutes == 30 and Mon.ProductByKey.Speed10.SpeedMinutes == 10, "×8 Server Luck 30 min, Speed10 10 min")
end

local ada = join("Ada", newProfile8(), 91)
local bob = join("Bob", newProfile8(), 92)
local cy = join("Cy", newProfile8(), 93)
advance(6) -- règle des comptes lue au départ, 1er essai des dons à refaire passé

---------------------------------------------------------------- A. fenêtre Server Luck ouverte par le serveur (I2)
-- Régressions attrapées : la fenêtre ouverte pour un compte restreint (Robux payés puis bloqués, règle Roblox) ou dont la
-- règle est illisible ; la règle qui bloque aussi un compte permis ; la règle lue avant l'escalier (message d'escalier perdu
-- pour une carte verrouillée).
section("A1 compte permis : fenêtre ouverte")
check(ada:GetAttribute("PaidRandomItems") == "allowed" and bob:GetAttribute("PaidRandomItems") == "restricted" and cy:GetAttribute("PaidRandomItems") == nil,
	"règle lue par le serveur : Ada permise, Bob restreint, Cy illisible")
ask(ada, "ServerLuck2")
check(prompts(ada, ID.ServerLuck2) == 1, `Ada demande ×2 : une fenêtre ({prompts(ada, ID.ServerLuck2)})`)

section("A2 compte restreint ou règle illisible : ×2")
ask(bob, "ServerLuck2")
ask(cy, "ServerLuck2")
if FIXED then
	check(prompts(bob) == 0, `Bob (restreint) demande ×2 : aucune fenêtre ({prompts(bob)})`)
	check(prompts(cy) == 0, `Cy (règle illisible) demande ×2 : aucune fenêtre ({prompts(cy)})`)
else
	check(prompts(bob, ID.ServerLuck2) == 1 and prompts(cy, ID.ServerLuck2) == 1, "coupé, comme avant : fenêtre ouverte pour Bob et Cy (défaut I2)")
end

-- Régression attrapée : « illisible » gardé pour la session (le compte permis ne peut plus jamais acheter).
section("A2b règle de Cy lisible ensuite : fenêtre ouverte")
A584_FAIL.Cy = nil
ask(cy, "ServerLuck2")
check(prompts(cy, ID.ServerLuck2) == (if FIXED then 1 else 2), `Cy, règle relue « allowed » : fenêtre ×2 ouverte ({prompts(cy, ID.ServerLuck2)})`)
if FIXED then
	check(cy:GetAttribute("PaidRandomItems") == "allowed", "règle de Cy relue à la demande et gardée « allowed »")
end

section("A3 ×2 en cours : ×4")
check(decision(receipt(ada, ID.ServerLuck2, "A-SL2")) == "PurchaseGranted" and Workspace:GetAttribute("ServerLuck") == 2, "×2 d'Ada livré : ×2 tourne")
ask(ada, "ServerLuck4")
check(prompts(ada, ID.ServerLuck4) == 1, "Ada demande ×4 : une fenêtre")
ask(bob, "ServerLuck4")
if FIXED then
	check(prompts(bob) == 0, `Bob (restreint) demande ×4 : aucune fenêtre ({prompts(bob)})`)
else
	check(prompts(bob, ID.ServerLuck4) == 1, "coupé, comme avant : fenêtre ×4 ouverte pour Bob (défaut I2)")
end

section("A4 carte verrouillée : message de l'escalier inchangé")
local refused = string.format(Mon.ServerLuck.Stairs.Refused, 4)
ask(bob, "ServerLuck8")
check(#notifies(bob, refused) == 1, `Bob demande ×8 sans ×4 : « {refused} » (une fois)`)
check(prompts(bob, ID.ServerLuck8) == 0, "et aucune fenêtre ×8")

---------------------------------------------------------------- B. effet du don en dernier (I1)
-- Régressions attrapées : une erreur après l'effet d'un don (télémétrie, rafraîchissement de la boutique d'armes, annonce)
-- qui fait passer le don en PendingGrants et le fait redonner en entier au nouvel essai (argent ou chance en double) ; un
-- don sans erreur qui perd sa télémétrie, son message, son outil ou son boost.
local dan = join("Dan", newProfile8(), 94) -- aucun objet exposé : Cash10 = 10 min × 50 $ = 500 $
local eve = join("Eve", newProfile8(), 95)
local fay = join("Fay", newProfile8(), 96)
local gus = join("Gus", newProfile8(), 97)
local hal = join("Hal", newProfile8(), 98)
advance(6)

section("B1 pack d'argent, télémétrie en erreur")
do
	local cash0 = dataOf(dan).Cash
	local real = Telemetry.LogEconomy
	Telemetry.LogEconomy = function()
		error("télémétrie en panne (banc)")
	end
	local r = decision(receipt(dan, ID.Cash10, "B-CASH"))
	Telemetry.LogEconomy = real
	check(r == "PurchaseGranted", `reçu Cash10 : PurchaseGranted ({r})`)
	check(dataOf(dan).Cash == cash0 + 500, `500 $ donnés au reçu ({dataOf(dan).Cash - cash0})`)
	if FIXED then
		check(pendingOf(dan) == 0, `aucun don à refaire (PendingGrants : {pendingOf(dan)})`)
		check(#notifies(dan, "added to your cash") == 1 and #notifies(dan, "delivered shortly") == 0, "message du pack, pas « delivered shortly »")
	else
		check(pendingOf(dan) == 1, "coupé, comme avant : don à refaire gardé (défaut I1)")
	end
	retryWindow()
	if FIXED then
		check(dataOf(dan).Cash == cash0 + 500, `après les nouveaux essais : toujours 500 $ ({dataOf(dan).Cash - cash0})`)
	else
		check(dataOf(dan).Cash == cash0 + 1000, `coupé, comme avant : redonné en entier, 1 000 $ ({dataOf(dan).Cash - cash0})`)
	end
	check(pendingOf(dan) == 0, "plus rien en attente")
end

section("B2 Starter Pack, télémétrie en erreur")
do
	local cash0 = dataOf(eve).Cash
	local t0 = Workspace:GetServerTimeNow()
	local real = Telemetry.LogEconomy
	Telemetry.LogEconomy = function()
		error("télémétrie en panne (banc)")
	end
	local r = decision(receipt(eve, ID.StarterPack, "B-SP1"))
	Telemetry.LogEconomy = real
	check(r == "PurchaseGranted", `reçu StarterPack : PurchaseGranted ({r})`)
	if FIXED then
		check(dataOf(eve).Cash == cash0 + 2600 and owns(eve, "Hammer") and dataOf(eve).Tools.Equipped == "Hammer", "au reçu : 2 600 $, Hammer possédé et équipé")
		check(near(boostLeft(eve, t0), 3600), `×2 argent 3 600 s ({tostring(boostLeft(eve, t0))})`)
		check(pendingOf(eve) == 0, `aucun don à refaire ({pendingOf(eve)})`)
	else
		check(dataOf(eve).Cash == cash0 + 2600 and pendingOf(eve) == 1, "coupé, comme avant : 2 600 $ donnés, puis erreur : don à refaire gardé (défaut I1)")
	end
	retryWindow()
	if FIXED then
		check(dataOf(eve).Cash == cash0 + 2600, `après les nouveaux essais : toujours 2 600 $ ({dataOf(eve).Cash - cash0})`)
		check(near(boostLeft(eve, t0), 3600), `un seul ×2 argent : fin à 3 600 s du reçu ({tostring(boostLeft(eve, t0))})`)
	else
		check(dataOf(eve).Cash == cash0 + 5200, `coupé, comme avant : redonné en entier, 5 200 $ ({dataOf(eve).Cash - cash0})`)
	end
	check(owns(eve, "Hammer") and pendingOf(eve) == 0, "Hammer possédé, plus rien en attente")
end

section("B3 Starter Pack, rafraîchissement de la boutique d'armes en erreur")
do
	local cash0 = dataOf(fay).Cash
	local real = Shop.RefreshPlayer
	Shop.RefreshPlayer = function()
		error("rafraîchissement en panne (banc)")
	end
	local r = decision(receipt(fay, ID.StarterPack, "B-SP2"))
	Shop.RefreshPlayer = real
	check(r == "PurchaseGranted", `reçu StarterPack : PurchaseGranted ({r})`)
	local tRetry = Workspace:GetServerTimeNow()
	retryWindow()
	if FIXED then
		check(dataOf(fay).Cash == cash0 + 2600, `après les nouveaux essais : 2 600 $ une seule fois ({dataOf(fay).Cash - cash0})`)
		local left = boostLeft(fay, tRetry)
		check(type(left) == "number" and left > 3500 and left <= 3600 + 65, `un seul ×2 argent ({tostring(left)} s après le reçu)`)
	else
		check(dataOf(fay).Cash == cash0 + 5200, `coupé, comme avant : redonné en entier, 5 200 $ ({dataOf(fay).Cash - cash0})`)
	end
	check(owns(fay, "Hammer") and dataOf(fay).Tools.Equipped == "Hammer" and pendingOf(fay) == 0, "Hammer possédé et équipé, plus rien en attente")
end

section("B4 Server Luck ×8, annonce en erreur")
do
	local t0 = Workspace:GetServerTimeNow()
	local real = Ann.serverLuck
	Ann.serverLuck = function()
		error("annonce en panne (banc)")
	end
	local r = decision(receipt(gus, ID.ServerLuck8, "B-SL8"))
	Ann.serverLuck = real
	check(r == "PurchaseGranted", `reçu ServerLuck8 : PurchaseGranted ({r})`)
	check(Workspace:GetAttribute("ServerLuck") == 8 and Workspace:GetAttribute("ServerLuckBy") == "Gus", "×8 de Gus tourne")
	check(near(luckLeft(t0), 1800), `×8 : 1 800 s ({tostring(luckLeft(t0))})`)
	if FIXED then
		check(pendingOf(gus) == 0, `aucun don à refaire ({pendingOf(gus)})`)
	else
		check(pendingOf(gus) == 1, "coupé, comme avant : don à refaire gardé (défaut I1)")
	end
	retryWindow()
	if FIXED then
		check(near(luckLeft(t0), 1800), `après les nouveaux essais : toujours 1 800 s de ×8 ({tostring(luckLeft(t0))})`)
	else
		check(near(luckLeft(t0), 3600), `coupé, comme avant : redonné, 3 600 s de ×8 ({tostring(luckLeft(t0))})`)
	end
	check(pendingOf(gus) == 0, "plus rien en attente")
end

section("B5 dons sans erreur : inchangés")
do
	local cash0 = dataOf(hal).Cash
	local t0 = Workspace:GetServerTimeNow()
	check(decision(receipt(hal, ID.Cash10, "B-OK1")) == "PurchaseGranted" and dataOf(hal).Cash == cash0 + 500, "Cash10 : 500 $")
	local cashTel = telemetry(hal, "Cash10")
	check(#cashTel == 1 and cashTel[1] == 500 and #notifies(hal, "added to your cash") == 1, "télémétrie « Robux » 500 (Cash10) et message, une fois")
	check(decision(receipt(hal, ID.StarterPack, "B-OK2")) == "PurchaseGranted", "StarterPack : PurchaseGranted")
	check(dataOf(hal).Cash == cash0 + 3100 and owns(hal, "Hammer") and dataOf(hal).Tools.Equipped == "Hammer", "2 600 $ de plus, Hammer équipé")
	check(hal:GetAttribute("EquippedTool") == "Hammer", "boutique d'armes rafraîchie (EquippedTool)")
	check(near(boostLeft(hal, t0), 3600), `×2 argent 3 600 s ({tostring(boostLeft(hal, t0))})`)
	local spTel = telemetry(hal, "StarterPack")
	check(#spTel == 1 and spTel[1] == 2600 and #notifies(hal, "Starter Pack:") == 1, "télémétrie « Robux » 2 600 (StarterPack) et message, une fois")
	check(heard(ada, "Hal gave") == 0, "aucune annonce de Hal avant son achat")
	check(decision(receipt(hal, ID.ServerLuck8, "B-OK3")) == "PurchaseGranted", "ServerLuck8 : PurchaseGranted")
	check(heard(ada, "Hal gave") == 1, `annonce « Hal gave … LUCK » à tous, une fois (Ada : {heard(ada, "Hal gave")})`)
	check(pendingOf(hal) == 0, "aucun don à refaire")
	retryWindow()
	check(dataOf(hal).Cash == cash0 + 3100 and pendingOf(hal) == 0, "rien de plus après les nouveaux essais")
end

-- Régressions attrapées : l'ordre nouveau qui perd un don payé quand l'erreur vient AVANT l'effet (AddCash refusé) : plus
-- de don à refaire, ou un don à refaire qui redonne l'outil ou le boost en double.
section("B6 argent refusé (avant l'effet) : don à refaire, donné une fois")
do
	local kim = join("Kim", newProfile8(), 101)
	advance(6)
	local cash0 = dataOf(kim).Cash
	local t0 = Workspace:GetServerTimeNow()
	local real = DataService.AddCash
	DataService.AddCash = function()
		return nil
	end
	local r1 = decision(receipt(kim, ID.Cash10, "B-REF1"))
	local r2 = decision(receipt(kim, ID.StarterPack, "B-REF2"))
	DataService.AddCash = real
	check(r1 == "PurchaseGranted" and r2 == "PurchaseGranted", `reçus Cash10 et StarterPack : PurchaseGranted ({r1}, {r2})`)
	check(dataOf(kim).Cash == cash0 and pendingOf(kim) == 2, `rien d'argent donné, deux dons à refaire ({pendingOf(kim)})`)
	retryWindow()
	check(dataOf(kim).Cash == cash0 + 3100, `nouvel essai : 500 $ + 2 600 $, une fois ({dataOf(kim).Cash - cash0})`)
	check(owns(kim, "Hammer") and dataOf(kim).Tools.Equipped == "Hammer" and pendingOf(kim) == 0, "Hammer équipé, plus rien en attente")
	local left = boostLeft(kim, t0)
	check(type(left) == "number" and left > 3590 and left <= 3600 + 66, `un seul ×2 argent ({tostring(left)} s)`)
	check(#telemetry(kim, "StarterPack") == 1 and #telemetry(kim, "Cash10") == 1, "une télémétrie « Robux » par pack")
end

---------------------------------------------------------------- C. message d'un pack de Speed (M1)
-- Régressions attrapées : le message qui montre la Speed brute alors que la carte montre la Speed affichée (× trail) ; la
-- Speed donnée qui change avec le message (× trail donnée en plus) ; le message sans trail faux.
section("C pack de Speed, trail Wind ×3")
do
	local prof = newProfile8()
	prof.Upgrades.Treadmill = 3 -- tapis : 8 Speed/s ; Speed10 = 8 × 600 = 4 800
	local ivy = join("Ivy", prof, 99)
	local realTrail = Stats.GetTrailMultiplier
	Stats.GetTrailMultiplier = function(player)
		return if player == ivy then 3 else 1
	end
	Stats.Refresh(ivy)
	advance(2)
	check(ivy:GetAttribute("TrailMultiplier") == 3 and ivy:GetAttribute(Mon.SpeedPacks.GainAttribute) == 8, "carte : SpeedPackGain 8, TrailMultiplier 3 (elle montre 14.4K)")
	local speed0 = dataOf(ivy).Stats.Speed
	local r = decision(receipt(ivy, ID.Speed10, "C-S10"))
	check(r == "PurchaseGranted", `reçu Speed10 : PurchaseGranted ({r})`)
	check(dataOf(ivy).Stats.Speed == speed0 + 4800, `Speed donnée inchangée : +4 800 ({dataOf(ivy).Stats.Speed - speed0})`)
	if FIXED then
		check(#notifies(ivy, "+14.4K Speed added!") == 1 and #notifies(ivy, "+4.8K Speed added!") == 0, "message « +14.4K Speed added! », comme la carte")
	else
		check(#notifies(ivy, "+4.8K Speed added!") == 1, "coupé, comme avant : « +4.8K Speed added! » (défaut M1)")
	end
	-- Sans trail (×1) : le même texte dans les deux passes.
	local prof2 = newProfile8()
	prof2.Upgrades.Treadmill = 3
	local jo = join("Jo", prof2, 100)
	advance(2)
	local s0 = dataOf(jo).Stats.Speed
	check(decision(receipt(jo, ID.Speed10, "C-S10b")) == "PurchaseGranted" and dataOf(jo).Stats.Speed == s0 + 4800, "sans trail : +4 800")
	check(#notifies(jo, "+4.8K Speed added!") == 1, "sans trail : « +4.8K Speed added! »")
	Stats.GetTrailMultiplier = realTrail
end

summary(`scénario achats1312 {PASS}`)
