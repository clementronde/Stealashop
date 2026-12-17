--!nocheck
-- Banc sleepguards, partie monétisation (13/12, boost Robux Sleeping Guards) : vrais MonetizationService, DataService,
-- Guard/Sleep, Config/Boosts et Config/Monetization sur le faux Roblox d'a53 (comme l807). Le jeu du banc n'est pas DEV :
-- Ids de PROD (Config/Boosts : 3744353548). Passe SG_PASS (run.sh) : « on » (Features.SleepGuardsBoost = true) ou « off »
-- (false ; SleepGuardsBoostDev reste true : il ne doit pas compter hors du jeu DEV).
-- Règle de Cantin (13/12) : aucune recharge ; un rachat, même pendant le sommeil, remet la fin à 60 s de ce rachat.
-- Attendus en littéraux (79 R$, 60 s, Id 3744353548), jamais recalculés par le code testé.
-- Revue pr-test-analyzer : chaque contrôle dit la régression qu'il attrape.
local PASS = SG_PASS
local ON = PASS == "on"
local ID = 3744353548
moduleScript(folder(SERVICES, "Guard"), "Sleep", "server/Services/Guard/Sleep.luau")
advance(1000)
startServer()
local MS = serverModule("MonetizationService")
local Mon = sharedModule("Config/Monetization")
local Boosts = sharedModule("Config/Boosts")
local Sleep = requireModule(SERVICES:FindFirstChild("Guard"):FindFirstChild("Sleep"), "server")

local function decision(entry)
	settle(entry, 10)
	local d = entry.decision
	return if type(d) == "table" or type(d) == "userdata" then d.Name else tostring(d)
end
local function savedWith(purchaseId)
	for _, data in SAVED do
		if type(data.Purchases) == "table" and data.Purchases[purchaseId] ~= nil then
			return data
		end
	end
	return nil
end
local function announces(player, pattern)
	local n = 0
	for _, e in REMOTE_LOG do
		if (e.name == "Announce" or e.name == "Notify") and e.to == player then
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

---------------------------------------------------------------- 0. Config
-- Régressions attrapées : Ready qui ne suit pas l'interrupteur (vendu coupé, ou jamais vendu allumé) ; la variante Dev qui
-- allume la PROD ; Id de PROD perdu ; prix ou durée changés ; une recharge revenue (Cooldown, attribut lu par le HUD) ; la
-- carte de la boutique qui ne voit pas le même boost.
section(`0 Config (passe {PASS})`)
local entry = nil
for _, b in Boosts.List do
	if b.Key == "SleepGuards" then
		entry = b
	end
end
check(entry ~= nil and entry.Id == ID and entry.Price == 79 and entry.Duration == 60, "SleepGuards : Id PROD 3744353548, 79 R$, 60 s")
check(entry ~= nil and (entry.Cooldown == nil or entry.Cooldown == 0) and entry.CooldownAttribute == nil,
	"aucune recharge (Cooldown 0, pas de CooldownAttribute : bouton du HUD toujours cliquable)")
check(entry ~= nil and entry.Ready == ON, `Ready = {tostring(ON)} (SleepGuardsBoost ; SleepGuardsBoostDev ignoré hors DEV)`)
local card = nil
for _, sb in Mon.ShopBoosts do
	if sb.Key == "SleepGuards" then
		card = sb
	end
end
check(card ~= nil and card.Boost.Ready == ON and card.Boost.Id == ID and card.Boost.Price == 79, "carte « Sleeping Guards 60s » : même produit, même Ready")
check(Sleep ~= nil and not Sleep.Asleep(), "personne ne dort au départ")

local ann = join("Ann", newProfile8(), 81)
local bob = join("Bob", newProfile8(), 82)
advance(3)

if ON then
	---------------------------------------------------------------- 0b. Guard/Sleep pas lié
	-- Régression attrapée (relecture du 13/12) : GuardService.Start planté avant Sleep.Bind : reçu accepté (payé) pour un
	-- sommeil qui n'arrête aucun vigile.
	section("0b pas lié à GuardService")
	check(Sleep.Bound() == false, "ce banc n'a pas de GuardService : Guard/Sleep pas lié")
	local r0 = decision(receipt(ann, ID, "SG-0"))
	check(r0 == "NotProcessedYet", `reçu SG-0 pas lié : NotProcessedYet ({r0})`)
	check(not Sleep.Asleep() and savedWith("SG-0") == nil and dataOf(ann).Purchases["SG-0"] == nil, "rien donné, rien noté")
	local pending0 = dataOf(ann).PendingGrants
	check(pending0 == nil or pending0["SG-0"] == nil, "aucune dette PendingGrants")
	check(announces(bob, "put the guards to sleep!") == 0, "aucune annonce")
	-- Lié comme GuardService.Start le fait (fonctions sans effet : ce banc n'a pas de vigile).
	local noop = function() end
	Sleep.Bind({}, noop, noop, noop, noop)
	check(Sleep.Bound() == true, "lié")

	---------------------------------------------------------------- 1. achat
	-- Régressions attrapées : reçu accepté sans endormir ; sommeil sans reçu noté (payé deux fois au rappel) ; fin du sommeil
	-- absente ou fausse ; recharge posée ; annonce manquante chez un autre joueur ; argent donné par erreur.
	section("1 achat")
	local cash0 = dataOf(ann).Cash
	local t1 = Workspace:GetServerTimeNow()
	local r1 = decision(receipt(ann, ID, "SG-1"))
	check(r1 == "PurchaseGranted", `reçu SG-1 : PurchaseGranted ({r1})`)
	check(Sleep.Asleep(), "vigiles endormis")
	check(savedWith("SG-1") ~= nil, "PurchaseId SG-1 sauvegardé")
	local endsAt = Workspace:GetAttribute("GuardsSleepEndsAt")
	check(type(endsAt) == "number" and math.abs(endsAt - t1 - 60) < 0.5, `fin du sommeil à +60 s ({tostring(endsAt and endsAt - t1)})`)
	check(Workspace:GetAttribute("SleepCooldownEndsAt") == nil, "aucune recharge posée (SleepCooldownEndsAt absent)")
	check(announces(ann, "Ann put the guards to sleep!") == 1 and announces(bob, "Ann put the guards to sleep!") == 1,
		"annonce « Ann put the guards to sleep! » à Ann et à Bob, une fois")
	check(dataOf(ann).Cash == cash0, "aucun argent donné")

	---------------------------------------------------------------- 2. reçu rejoué
	-- Régression attrapée : un rappel du même reçu redonne (fin repoussée, annonce en double).
	section("2 reçu rejoué")
	advance(10)
	local r1b = decision(receipt(ann, ID, "SG-1"))
	check(r1b == "PurchaseGranted", `même PurchaseId rappelé : PurchaseGranted ({r1b})`)
	check(Workspace:GetAttribute("GuardsSleepEndsAt") == endsAt, "rien de redonné : fin inchangée (+60 s du 1er achat)")
	check(announces(bob, "put the guards to sleep!") == 1, "pas de 2e annonce")

	---------------------------------------------------------------- 3. rachat pendant le sommeil
	-- Régressions attrapées : rachat refusé (recharge revenue : payé sans effet) ; durées cumulées (30 + 60 = 90 s restantes) ;
	-- fin pas remise ; reçu pas noté ; annonce manquante.
	section("3 rachat à 30 s restantes")
	advance(20) -- 30 s après SG-1 : il reste 30 s
	local t2 = Workspace:GetServerTimeNow()
	local r2 = decision(receipt(bob, ID, "SG-2"))
	check(r2 == "PurchaseGranted", `rachat SG-2 pendant le sommeil : PurchaseGranted ({r2})`)
	check(savedWith("SG-2") ~= nil, "SG-2 sauvegardé")
	local endsAt2 = Workspace:GetAttribute("GuardsSleepEndsAt")
	check(type(endsAt2) == "number" and math.abs(endsAt2 - t2 - 60) < 0.5, `fin remise à +60 s du rachat ({tostring(endsAt2 and endsAt2 - t2)} ; pas 90)`)
	check(type(endsAt2) == "number" and math.abs(endsAt2 - t1 - 90) < 0.5, `soit 90 s après le 1er achat ({tostring(endsAt2 and endsAt2 - t1)})`)
	check(announces(ann, "Bob put the guards to sleep!") == 1 and announces(bob, "Bob put the guards to sleep!") == 1, "annonce de Bob à tous")
	check(Workspace:GetAttribute("SleepCooldownEndsAt") == nil, "toujours aucune recharge posée")

	---------------------------------------------------------------- 4. fin du sommeil
	-- Régressions attrapées : réveil à l'ancienne fin (60 s du 1er achat) malgré le rachat ; sommeil sans fin ; rachat rejoué
	-- qui redonne.
	section("4 fin du sommeil")
	advance(31) -- 61 s après SG-1, 31 s après SG-2
	check(Sleep.Asleep(), "encore endormis 61 s après le 1er achat (rachat à 30 s)")
	local r2b = decision(receipt(bob, ID, "SG-2"))
	check(r2b == "PurchaseGranted" and Workspace:GetAttribute("GuardsSleepEndsAt") == endsAt2, "SG-2 rappelé : rien de redonné, fin inchangée")
	check(announces(ann, "Bob put the guards to sleep!") == 1, "pas de 2e annonce de Bob")
	advance(27) -- 88 s après SG-1
	check(Sleep.Asleep(), "encore endormis à 88 s")
	-- Cantin 17/12 (SleepWakeAnnounce) : pas d'annonce de réveil à la fin prévue par le 1er achat (60 s), le rachat l'a repoussée.
	check(announces(bob, "The guards woke up!") == 0, "pas d'annonce de réveil à 88 s (fin du 1er achat dépassée, rachat en cours)")
	advance(3) -- 91 s après SG-1
	check(not Sleep.Asleep(), "réveillés à 91 s (60 s après le rachat)")
	check(announces(ann, "The guards woke up!") == 1 and announces(bob, "The guards woke up!") == 1,
		"annonce « The guards woke up! » à Ann et à Bob, une seule fois, au vrai réveil")
	local r3 = decision(receipt(ann, ID, "SG-3"))
	check(r3 == "PurchaseGranted" and Sleep.Asleep(), "nouvel achat après le réveil : livré, endormis de nouveau")
	advance(30)
	check(announces(bob, "The guards woke up!") == 1, "pas de 2e annonce de réveil pendant le nouveau sommeil")
	advance(31)
	check(announces(bob, "The guards woke up!") == 2, "nouveau réveil après SG-3 : une annonce de plus")
else
	---------------------------------------------------------------- 1. coupé
	-- Régressions attrapées : vendu coupé (reçu accepté, vigiles endormis) ; attributs posés coupé.
	section("1 coupé")
	local r1 = decision(receipt(ann, ID, "SG-1"))
	check(r1 == "NotProcessedYet", `coupé : reçu laissé à Roblox ({r1})`)
	check(not Sleep.Asleep() and savedWith("SG-1") == nil and dataOf(ann).Purchases["SG-1"] == nil, "coupé : rien donné, rien noté")
	check(Workspace:GetAttribute("GuardsSleepEndsAt") == nil and Workspace:GetAttribute("SleepCooldownEndsAt") == nil, "coupé : aucun attribut")
	check(announces(bob, "put the guards to sleep!") == 0, "coupé : aucune annonce")
end

summary(`scénario sleepguards mon-{PASS}`)
