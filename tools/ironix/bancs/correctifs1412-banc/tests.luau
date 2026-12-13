--!nocheck
-- Banc correctifs1412 (14/12, points mineurs des relectures profondes du 13/12 : passation, section 0, « nuit du 13 au
-- 14/12 » point 5 et lots proposés par l'agent Admin v5). Vrais MonetizationService, DataService, StatsService,
-- ToolService, ShopService sur le faux Roblox d'a53 (comme achats1312). Le jeu du banc n'est pas DEV : seules les valeurs
-- PROD des interrupteurs comptent (StarterPackToolCheck, SpeedAddSafe ; variantes …Dev à true, elles ne doivent rien
-- allumer ici).
-- Passe C1412_PASS (run.sh) : « on » (les deux allumés), « off » (coupés : comportement d'avant, défauts compris), « preuve »
-- (coupés, attentes de « on » : doit échouer).
-- Attendus en littéraux (2 600 $, 4 800 Speed, 9007199254741992, 1000000000000009984…), jamais recalculés par le code testé.
-- Revue pr-test-analyzer : chaque section dit la régression qu'elle attrape.
local PASS = C1412_PASS
local FIXED = PASS ~= "off" -- attentes du comportement corrigé (on, preuve)
advance(1000)
startServer()
local MS = serverModule("MonetizationService")
local Mon = sharedModule("Config/Monetization")
local Stats = serverModule("StatsService")
local ToolS = serverModule("ToolService")
local Live = sharedModule("LiveFeatures")

local function decision(entry)
	settle(entry, 10)
	local d = entry.decision
	return if type(d) == "table" or type(d) == "userdata" then d.Name else tostring(d)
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
local function owns(player, toolId)
	return table.find(dataOf(player).Tools.Owned, toolId) ~= nil
end
local function boostLeft(player, from)
	local endsAt = player:GetAttribute("CashBoostEndsAt")
	return if type(endsAt) == "number" then endsAt - from else nil
end
local function retryWindow()
	advance(65, 0.5) -- au moins un passage des dons à refaire (toutes les 60 s)
end
local ID = {}
for _, key in { "StarterPack", "Speed10" } do
	ID[key] = Mon.ProductByKey[key].Id
end

---------------------------------------------------------------- 0. réglages
-- Régressions attrapées : une variante …Dev qui allume la PROD ; un interrupteur pas suivi ; une offre testée plus vendue.
section(`0 réglages (passe {PASS})`)
if PASS ~= "preuve" then
	local on = PASS == "on"
	check(MS.Audit.on("StarterPackToolCheck") == on and Live.On("SpeedAddSafe") == on,
		`StarterPackToolCheck et SpeedAddSafe lus {tostring(on)} (variantes …Dev ignorées hors DEV)`)
	check(MS.Audit.on("GrantEffectLast") == true, "GrantEffectLast allumé (le chemin PROD d'aujourd'hui, où vit le correctif 1)")
end
check(ID.StarterPack ~= 0 and ID.Speed10 ~= 0 and Mon.ProductByKey.StarterPack.Ready == true and Mon.ProductByKey.Speed10.Ready == true and MS.IsEnabled(),
	"Starter Pack et Speed10 en vente, boutique allumée")
check(Mon.StarterPack.Cash == 2600 and Mon.StarterPack.Tool == "Hammer" and Mon.StarterPack.BoostSeconds == 3600 and Mon.ProductByKey.Speed10.SpeedMinutes == 10,
	"réglages : Starter Pack 2 600 $, Hammer, ×2 argent 3 600 s ; Speed10 10 min")

---------------------------------------------------------------- A. Starter Pack : outil, puis argent (correctif 1)
-- Régressions attrapées : un pack livré (reçu accepté, PurchaseGranted) sans son Hammer quand ToolService le refuse (perte :
-- Roblox ne rappelle plus le reçu) ; un don à refaire qui redonne l'argent ou le boost en double ; un joueur parti avant le
-- nouvel essai qui perd son pack.
section("A1 Starter Pack, outil refusé au reçu")
do
	local kai = join("Kai", newProfile8(), 111)
	advance(6)
	local cash0 = dataOf(kai).Cash
	local real = ToolS.Grant
	ToolS.Grant = function()
		return false
	end
	local r = decision(receipt(kai, ID.StarterPack, "A-SP1"))
	ToolS.Grant = real
	check(r == "PurchaseGranted", `reçu StarterPack : PurchaseGranted ({r})`)
	if FIXED then
		check(dataOf(kai).Cash == cash0 and not owns(kai, "Hammer") and pendingOf(kai) == 1,
			`au reçu : ni argent ni outil, don à refaire gardé ({dataOf(kai).Cash - cash0} $, PendingGrants {pendingOf(kai)})`)
	else
		check(dataOf(kai).Cash == cash0 + 2600 and not owns(kai, "Hammer") and pendingOf(kai) == 0,
			"coupé, comme avant : 2 600 $ donnés, pas de Hammer, rien à refaire (défaut)")
	end
	local tRetry = Workspace:GetServerTimeNow()
	retryWindow()
	if FIXED then
		check(dataOf(kai).Cash == cash0 + 2600, `nouvel essai : 2 600 $, une fois ({dataOf(kai).Cash - cash0})`)
		check(owns(kai, "Hammer") and dataOf(kai).Tools.Equipped == "Hammer", "nouvel essai : Hammer possédé et équipé")
		local left = boostLeft(kai, tRetry)
		check(type(left) == "number" and left > 3500 and left <= 3600 + 66, `un seul ×2 argent ({tostring(left)} s)`)
		check(pendingOf(kai) == 0, "plus rien en attente")
	else
		check(dataOf(kai).Cash == cash0 + 2600 and not owns(kai, "Hammer"), "coupé, comme avant : le Hammer n'arrive jamais")
	end
	retryWindow()
	check(dataOf(kai).Cash == cash0 + 2600, `rien de plus ensuite ({dataOf(kai).Cash - cash0})`)
end

section("A2 Starter Pack, outil refusé, joueur parti avant le nouvel essai")
do
	local lea = join("Lea", newProfile8(), 112)
	advance(6)
	local cash0 = dataOf(lea).Cash
	local real = ToolS.Grant
	ToolS.Grant = function()
		return false
	end
	local r = decision(receipt(lea, ID.StarterPack, "A-SP2"))
	ToolS.Grant = real
	check(r == "PurchaseGranted", `reçu StarterPack : PurchaseGranted ({r})`)
	leave(lea)
	advance(2)
	local back = join("Lea", nil, 112)
	advance(6) -- PendingFirstDelay (5 s) après le chargement
	if FIXED then
		check(dataOf(back).Cash == cash0 + 2600 and owns(back, "Hammer") and pendingOf(back) == 0,
			`au retour : 2 600 $ et Hammer, une fois ({dataOf(back).Cash - cash0} $, PendingGrants {pendingOf(back)})`)
	else
		check(dataOf(back).Cash == cash0 + 2600 and not owns(back, "Hammer"), "coupé, comme avant : au retour, toujours pas de Hammer (défaut)")
	end
	retryWindow()
	check(dataOf(back).Cash == cash0 + 2600, `rien de plus ensuite ({dataOf(back).Cash - cash0})`)
end

-- Régression attrapée : une erreur ENTRE l'outil et l'argent (Equip en panne après l'ajout au profil) qui ferait perdre
-- l'argent ou redonner l'outil (les deux passes : ce cas était déjà sûr avec GrantEffectLast, il doit le rester).
section("A3 Starter Pack, équipement en erreur après l'ajout de l'outil")
do
	local max = join("Max", newProfile8(), 113)
	advance(6)
	local cash0 = dataOf(max).Cash
	local real = ToolS.Equip
	ToolS.Equip = function()
		error("équipement en panne (banc)")
	end
	local r = decision(receipt(max, ID.StarterPack, "A-SP3"))
	ToolS.Equip = real
	check(r == "PurchaseGranted", `reçu StarterPack : PurchaseGranted ({r})`)
	check(dataOf(max).Cash == cash0 and pendingOf(max) == 1, `au reçu : pas d'argent, don à refaire ({dataOf(max).Cash - cash0} $, {pendingOf(max)})`)
	retryWindow()
	retryWindow()
	local hammers = 0
	for _, id in dataOf(max).Tools.Owned do
		if id == "Hammer" then
			hammers += 1
		end
	end
	check(dataOf(max).Cash == cash0 + 2600 and hammers == 1 and dataOf(max).Tools.Equipped == "Hammer" and pendingOf(max) == 0,
		`nouvel essai : 2 600 $ une fois, un seul Hammer, équipé ({dataOf(max).Cash - cash0} $, {hammers} Hammer)`)
end

section("A4 Starter Pack sans erreur : inchangé")
do
	local ned = join("Ned", newProfile8(), 114)
	advance(6)
	local cash0 = dataOf(ned).Cash
	local t0 = Workspace:GetServerTimeNow()
	check(decision(receipt(ned, ID.StarterPack, "A-SP4")) == "PurchaseGranted", "StarterPack : PurchaseGranted")
	check(dataOf(ned).Cash == cash0 + 2600 and owns(ned, "Hammer") and dataOf(ned).Tools.Equipped == "Hammer" and pendingOf(ned) == 0,
		"2 600 $, Hammer équipé, rien à refaire")
	local left = boostLeft(ned, t0)
	check(type(left) == "number" and math.abs(left - 3600) <= 2, `×2 argent 3 600 s ({tostring(left)})`)
	check(#notifies(ned, "Starter Pack:") == 1, "message du pack, une fois")
end

---------------------------------------------------------------- B. pack de Speed : rafraîchissement en erreur (correctif 2)
-- Régressions attrapées : la Speed ajoutée puis l'erreur de StatsService.Refresh qui fait passer le pack en don à refaire
-- (redonné en entier : Speed doublée) ; la Speed perdue quand le rafraîchissement échoue.
section("B1 Speed10, rafraîchissement en erreur au reçu")
do
	local prof = newProfile8()
	prof.Upgrades.Treadmill = 3 -- tapis : 8 Speed/s ; Speed10 = 8 × 600 = 4 800
	local oli = join("Oli", prof, 121)
	advance(6)
	local speed0 = dataOf(oli).Stats.Speed
	local real = Stats.Refresh
	Stats.Refresh = function(player)
		if player == oli then
			error("rafraîchissement en panne (banc)")
		end
		return real(player)
	end
	local r = decision(receipt(oli, ID.Speed10, "B-S10"))
	Stats.Refresh = real
	check(r == "PurchaseGranted", `reçu Speed10 : PurchaseGranted ({r})`)
	check(dataOf(oli).Stats.Speed == speed0 + 4800, `au reçu : +4 800 Speed ({dataOf(oli).Stats.Speed - speed0})`)
	if FIXED then
		check(pendingOf(oli) == 0, `aucun don à refaire ({pendingOf(oli)})`)
		check(#notifies(oli, "Speed added!") == 1 and #notifies(oli, "delivered shortly") == 0, "message du pack, pas « delivered shortly »")
	else
		check(pendingOf(oli) == 1, "coupé, comme avant : don à refaire gardé (défaut)")
	end
	retryWindow()
	if FIXED then
		check(dataOf(oli).Stats.Speed == speed0 + 4800, `après les nouveaux essais : toujours +4 800 ({dataOf(oli).Stats.Speed - speed0})`)
	else
		check(dataOf(oli).Stats.Speed == speed0 + 9600, `coupé, comme avant : redonné en entier, +9 600 ({dataOf(oli).Stats.Speed - speed0})`)
	end
	check(pendingOf(oli) == 0, "plus rien en attente")
	Stats.AddSpeed(oli, 1) -- un gain de tapis : le rafraîchissement suivant remet l'attribut à jour
	check(oli:GetAttribute("Speed") == dataOf(oli).Stats.Speed, "attribut Speed remis à jour au rafraîchissement suivant")
end

section("B2 AddSpeed direct, rafraîchissement en erreur")
do
	local pia = join("Pia", newProfile8(), 122)
	advance(2)
	local speed0 = dataOf(pia).Stats.Speed
	local real = Stats.Refresh
	Stats.Refresh = function()
		error("rafraîchissement en panne (banc)")
	end
	local ok, value = pcall(Stats.AddSpeed, pia, 50)
	Stats.Refresh = real
	if FIXED then
		check(ok and value == speed0 + 50, `AddSpeed renvoie la Speed ajoutée (+50) malgré l'erreur ({tostring(ok)}, {tostring(value)})`)
	else
		check(not ok, "coupé, comme avant : l'erreur remonte à l'appelant (défaut)")
	end
	check(dataOf(pia).Stats.Speed == speed0 + 50, `Speed ajoutée une fois (+{dataOf(pia).Stats.Speed - speed0})`)
end

---------------------------------------------------------------- C. Speed au-delà de 2^53 (correctif 3)
-- Régressions attrapées : des gains de tapis perdus au-delà de 2^53 (Speed + 1 = Speed) ou arrondis vers le haut (1e18 +
-- 1 000 = 1e18 + 1 024 à chaque gain) ; une Speed infinie écrite dans le profil (il ne se sauvegarderait plus) ; un reste
-- gardé qui revient après une remise à zéro (renaissance) ; un calcul changé sous 2^53.
section("C1 2^53 + 1 000 fois 1")
do
	local quy = join("Quy", newProfile8(), 131)
	advance(2)
	local d = dataOf(quy)
	d.Stats.Speed = 9007199254740992 -- 2^53
	for _ = 1, 1000 do
		Stats.AddSpeed(quy, 1)
	end
	if FIXED then
		check(d.Stats.Speed == 9007199254741992, `Speed = 2^53 + 1 000 exactement ({string.format("%.0f", d.Stats.Speed)})`)
	else
		check(d.Stats.Speed == 9007199254740992, `coupé, comme avant : les 1 000 gains perdus ({string.format("%.0f", d.Stats.Speed)})`)
	end
	check(quy:GetAttribute("Speed") == d.Stats.Speed, "attribut Speed = profil")
end

section("C2 1e18 + 10 fois 1 000")
do
	local ria = join("Ria", newProfile8(), 132)
	advance(2)
	local d = dataOf(ria)
	d.Stats.Speed = 1000000000000000000
	for _ = 1, 10 do
		Stats.AddSpeed(ria, 1000)
	end
	if FIXED then
		-- 1e18 + 10 000 : le double le plus proche est 1e18 + 9 984 (écart de 128), 16 gardés pour la suite.
		check(d.Stats.Speed == 1000000000000009984, `Speed = 1e18 + 9 984 ({string.format("%.0f", d.Stats.Speed)})`)
		Stats.AddSpeed(ria, 112) -- 16 gardés + 112 = 128 : un écart entier
		check(d.Stats.Speed == 1000000000000010112, `le reste rejoint la Speed : 1e18 + 10 112 ({string.format("%.0f", d.Stats.Speed)})`)
	else
		check(d.Stats.Speed == 1000000000000010240, `coupé, comme avant : 1 024 par gain, 1e18 + 10 240 ({string.format("%.0f", d.Stats.Speed)})`)
	end
end

section("C3 infini refusé")
do
	local sam = join("Sam", newProfile8(), 133)
	advance(2)
	local d = dataOf(sam)
	d.Stats.Speed = 1.7e308
	local value = Stats.AddSpeed(sam, 1e308)
	if FIXED then
		check(value == nil and d.Stats.Speed == 1.7e308, `ajout refusé (nil), Speed inchangée ({tostring(value)}, {tostring(d.Stats.Speed)})`)
	else
		check(d.Stats.Speed == math.huge, "coupé, comme avant : Speed infinie dans le profil (défaut)")
	end
end

section("C4 reste oublié après une remise à zéro")
do
	local tom = join("Tom", newProfile8(), 134)
	advance(2)
	local d = dataOf(tom)
	d.Stats.Speed = 9007199254740992
	Stats.AddSpeed(tom, 1) -- reste de 1 gardé (allumé)
	d.Stats.Speed = 0 -- renaissance (RebirthService) ou admin
	Stats.AddSpeed(tom, 5)
	check(d.Stats.Speed == 5, `après la remise à 0 : +5 donne 5 ({d.Stats.Speed})`)
end

section("C5 sous 2^53 : comme avant")
do
	local uma = join("Uma", newProfile8(), 135)
	advance(2)
	local d = dataOf(uma)
	d.Stats.Speed = 100
	Stats.AddSpeed(uma, 0.1)
	Stats.AddSpeed(uma, 0.1)
	Stats.AddSpeed(uma, 0.1)
	check(d.Stats.Speed == 100.29999999999998, `100 + 3 × 0,1 = 100.29999999999998, l'addition d'avant ({string.format("%.17g", d.Stats.Speed)})`)
	check(Stats.AddSpeed(uma, -1) == nil and Stats.AddSpeed(uma, 0 / 0) == nil and Stats.AddSpeed(uma, math.huge) == nil, "montant négatif, NaN ou infini : nil")
	check(d.Stats.Speed == 100.29999999999998, "Speed inchangée par les refus")
end

summary(`scénario correctifs1412 {PASS}`)
