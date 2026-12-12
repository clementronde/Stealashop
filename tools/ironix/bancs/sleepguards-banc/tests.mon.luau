--!nocheck
-- Banc sleepguards, partie monétisation (13/12, boost Robux Sleeping Guards) : vrais MonetizationService, DataService,
-- Guard/Sleep, Config/Boosts et Config/Monetization sur le faux Roblox d'a53 (comme l807). Le jeu du banc n'est pas DEV :
-- Ids de PROD (Config/Boosts : 3744353548). Passe SG_PASS (run.sh) : « on » (Features.SleepGuardsBoost = true) ou « off »
-- (false ; SleepGuardsBoostDev reste true : il ne doit pas compter hors du jeu DEV).
-- Attendus en littéraux (79 R$, 60 s, 300 s, Id 3744353548), jamais recalculés par le code testé.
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
-- allume la PROD ; Id de PROD perdu ; prix ou durées changés ; la carte de la boutique qui ne voit pas le même boost.
section(`0 Config (passe {PASS})`)
local entry = nil
for _, b in Boosts.List do
	if b.Key == "SleepGuards" then
		entry = b
	end
end
check(entry ~= nil and entry.Id == ID and entry.Price == 79 and entry.Duration == 60 and entry.Cooldown == 300, "SleepGuards : Id PROD 3744353548, 79 R$, 60 s, 300 s")
check(entry ~= nil and entry.Ready == ON, `Ready = {tostring(ON)} (SleepGuardsBoost ; SleepGuardsBoostDev ignoré hors DEV)`)
check(entry ~= nil and entry.CooldownAttribute == "SleepCooldownEndsAt" and entry.CooldownHolder == "Workspace", "recharge : SleepCooldownEndsAt sur Workspace (lu par le HUD)")
local card = nil
for _, sb in Mon.ShopBoosts do
	if sb.Key == "SleepGuards" then
		card = sb
	end
end
check(card ~= nil and card.Boost.Ready == ON and card.Boost.Id == ID and card.Boost.Price == 79, "carte « Sleeping Guards 60s » : même produit, même Ready")
check(Sleep ~= nil and not Sleep.Asleep() and Sleep.CooldownLeft() == 0, "personne ne dort au départ")

local ann = join("Ann", newProfile8(), 81)
local bob = join("Bob", newProfile8(), 82)
advance(3)

if ON then
	---------------------------------------------------------------- 1. achat
	-- Régressions attrapées : reçu accepté sans endormir ; sommeil sans reçu noté (payé deux fois au rappel) ; recharge ou fin
	-- du sommeil absentes ou fausses ; annonce manquante chez un autre joueur ; argent donné par erreur.
	section("1 achat")
	local cash0 = dataOf(ann).Cash
	local serverNow = Workspace:GetServerTimeNow()
	local r1 = decision(receipt(ann, ID, "SG-1"))
	check(r1 == "PurchaseGranted", `reçu SG-1 : PurchaseGranted ({r1})`)
	check(Sleep.Asleep(), "vigiles endormis")
	check(savedWith("SG-1") ~= nil, "PurchaseId SG-1 sauvegardé")
	local endsAt = Workspace:GetAttribute("GuardsSleepEndsAt")
	local coolAt = Workspace:GetAttribute("SleepCooldownEndsAt")
	check(type(endsAt) == "number" and math.abs(endsAt - serverNow - 60) < 0.5, `fin du sommeil à +60 s ({tostring(endsAt and endsAt - serverNow)})`)
	check(type(coolAt) == "number" and math.abs(coolAt - serverNow - 300) < 0.5, `fin de recharge à +300 s ({tostring(coolAt and coolAt - serverNow)})`)
	check(announces(ann, "Ann put the guards to sleep!") == 1 and announces(bob, "Ann put the guards to sleep!") == 1, "annonce « Ann put the guards to sleep! » à Ann et à Bob, une fois")
	check(dataOf(ann).Cash == cash0, "aucun argent donné")

	---------------------------------------------------------------- 2. reçu rejoué
	-- Régression attrapée : un rappel du même reçu endort une 2e fois (recharge repoussée, annonce en double).
	section("2 reçu rejoué")
	advance(10)
	local r1b = decision(receipt(ann, ID, "SG-1"))
	check(r1b == "PurchaseGranted", `même PurchaseId rappelé : PurchaseGranted ({r1b})`)
	check(Workspace:GetAttribute("SleepCooldownEndsAt") == coolAt and Workspace:GetAttribute("GuardsSleepEndsAt") == endsAt, "rien de redonné : fin et recharge inchangées")
	check(announces(bob, "put the guards to sleep!") == 1, "pas de 2e annonce")

	---------------------------------------------------------------- 3. 2e achat pendant la recharge
	-- Régressions attrapées : un 2e achat accepté (payé sans effet, ou sommeil prolongé) ; reçu noté sans don (jamais rappelé) ;
	-- dette créée (PendingGrants) pour un refus.
	section("3 achat pendant la recharge")
	advance(20)
	local r2 = decision(receipt(bob, ID, "SG-2"))
	check(r2 == "NotProcessedYet", `reçu SG-2 pendant la recharge : NotProcessedYet ({r2})`)
	check(dataOf(bob).Purchases["SG-2"] == nil and savedWith("SG-2") == nil, "SG-2 pas noté (Roblox le rappellera)")
	local pending = dataOf(bob).PendingGrants
	check(pending == nil or pending["SG-2"] == nil, "aucune dette PendingGrants")
	check(Workspace:GetAttribute("SleepCooldownEndsAt") == coolAt and Workspace:GetAttribute("GuardsSleepEndsAt") == endsAt, "fin et recharge inchangées")
	check(announces(bob, "Bob put the guards to sleep!") == 0, "pas d'annonce pour Bob")

	---------------------------------------------------------------- 4. réveil et fin de recharge
	-- Régressions attrapées : sommeil sans fin ; recharge qui dure toujours ; reçu rappelé jamais livré après la recharge.
	section("4 réveil, puis recharge finie")
	advance(31) -- 1 + 10 + 20 + 31 = 62 s après l'achat (à une image près)
	check(not Sleep.Asleep(), "réveillés à 62 s")
	local r2b = decision(receipt(bob, ID, "SG-2"))
	check(r2b == "NotProcessedYet", "toujours en recharge à 62 s : NotProcessedYet")
	advance(240)
	check(Sleep.CooldownLeft() == 0, "recharge finie à 302 s")
	local serverNow2 = Workspace:GetServerTimeNow()
	local r2c = decision(receipt(bob, ID, "SG-2"))
	check(r2c == "PurchaseGranted" and Sleep.Asleep(), `SG-2 rappelé après la recharge : livré ({r2c})`)
	check(savedWith("SG-2") ~= nil, "SG-2 sauvegardé")
	check(math.abs(Workspace:GetAttribute("SleepCooldownEndsAt") - serverNow2 - 300) < 0.5, "nouvelle recharge de 300 s depuis ce reçu")
	check(announces(ann, "Bob put the guards to sleep!") == 1, "annonce de Bob à Ann")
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
