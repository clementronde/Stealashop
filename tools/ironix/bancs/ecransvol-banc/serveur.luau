--!nocheck
-- Banc ecransvol, parties serveur et serveurprod : le vrai dépôt de PvPService, src tel quel (produits pas créés). PART = « serveur »
-- (jeu DEV) ou « serveurprod » (jeu PROD, Revenge et WantedList allumés). Voir run.sh.
moduleScript(folder(SERVICES, "PvP"), "RobRules", "server/Services/PvP/RobRules.luau")
SOURCES["stub/MonetizationService"] = "return { Priority = 150, Revenge = { refresh = function() end }, IsEnabled = function() return true end }"
moduleScript(SERVICES, "MonetizationService", "stub/MonetizationService")
PROMPTS = {}
MARKET_STUB = {
	PromptProductPurchase = function(_, player, id)
		table.insert(PROMPTS, { player = player, id = id })
	end,
	PromptProductPurchaseFinished = { Connect = function() end },
}
local replaced
SOURCES["server/Services/RevengeService.luau"], replaced = string.gsub(SOURCES["server/Services/RevengeService.luau"], 'game:GetService%("MarketplaceService"%)', "MARKET_STUB")
moduleScript(SERVICES, "RevengeService", "server/Services/RevengeService.luau")
moduleScript(SERVICES, "WantedService", "server/Services/WantedService.luau")
startServer()
local DEV = PART == "serveur"
local SPEED = sharedModule("Config/Balance").Carry.StolenItemWalkSpeed
local adaData, bobData = victimProfile(), newProfile()
adaData.Monetization, bobData.Monetization = {}, {}
adaData.Items["v-chips"].Mutation = { Effect = "Gold" }
adaData.Items["v-chips"].Weight = 33.5
local ada, bob = join("Ada", adaData), join("Bob", bobData)
advance(1.2)
local plot = shopOf(ada)
local function to(name, player)
	local out = {}
	for _, e in remotes(name) do
		if e.to == player then
			table.insert(out, e.args)
		end
	end
	return out
end
local function again(slot)
	advance(3.1)
	return steal(bob, plot, slot) or (breakDoor(bob, plot) and steal(bob, plot, slot))
end

section("1 vol réel, produits pas créés")
check(replaced == 1, "1a fenêtre d'achat du banc branchée")
check(breakDoor(bob, plot) and steal(bob, plot, 2), "1b Bob prend les Chips d'Ada")
advance(0.5)
local wantedList = to("Wanted", ada)
local last = wantedList[#wantedList] or {}
check(last[2] == "Bob" and last[4] == true and last[5] == "Z1_PaquetDeChips", "1c WANTED : Bob, et l'objet qu'il porte")
check(#to("RevengeOffer", ada) == 0, "1d rien avant le dépôt")
runHome(bob, plot, SPEED)
advance(0.5)
local offers = to("RevengeOffer", ada)
if not DEV then
	check(#offers == 0, "1e PROD : une offre qui ne se vend pas n'est jamais montrée")
	check(adaData.Monetization.Revenge == nil and #PROMPTS == 0, "1f aucune fiche, aucune fenêtre")
	summary("banc ecransvol serveurprod")
	return
end
local offer = offers[1] or {}
check(#offers == 1 and offer[2] == bob.UserId and offer[3] == "Bob" and offer[4] == "Z1_PaquetDeChips", "1e DEV : Ada voit l'offre, Bob, ses Chips")
check(offer[6] == 19 and offer[7] == 33.5 and offer[8] == "Gold", `1f prix prévu 19, poids et effet (lu {offer[6]})`)
check(sharedModule("TheftScreens").IsClosed(offer[1] or "") == true, "1g marquée fermée")
local win = to("StealWin", bob)
check(#win == 1 and win[1][1] == ada.UserId and win[1][4] == offer[5] and last[6] == offer[5] and offer[5] > 0, `1h StealWin à Bob ; même revenu partout ({offer[5]}, {last[6]})`)
check(adaData.Monetization.Revenge == nil, "1i aucune fiche dans le profil")

section("2 demande sur une offre fermée")
fireAs(ada, "RevengeBuy", offer[1])
advance(20)
check(#PROMPTS == 0 and #to("RevengeState", ada) == 0 and adaData.Monetization.Revenge == nil, "2a ni fenêtre d'achat, ni fiche, ni réponse")
local copies = 0
for _, item in adaData.Items do
	copies += if item.Id == "Z1_PaquetDeChips" then 1 else 0
end
check(copies == 0, "2b aucune copie donnée")

section("3 règles de Cantin")
check(again(3), "3a Bob prend les Nouilles")
kill(bob)
advance(1)
check(#to("RevengeOffer", ada) == 1, "3b objet rendu : aucune offre")
local Screens, Monetization = sharedModule("TheftScreens"), sharedModule("Config/Monetization")
Screens.SendClosedOffer(bob, ada, { Id = Monetization.Crate.Items[1] }, 10)
check(#to("RevengeOffer", ada) == 1, "3c objet vendu en Robux (caisse exclusive) : aucune offre")
check(Monetization.RevengeOfferFor("Epic") == nil and Monetization.RevengeOfferFor("Common") == nil, "3c2 dans le dépôt, rien ne se vend")
local prices = {}
for _, item in sharedModule("Config/Items").List do
	if prices[item.Rarity] == nil and not item.Exclusive and table.find(Monetization.Crate.Items, item.Id) == nil then
		Screens.SendClosedOffer(bob, ada, { Id = item.Id }, 10)
		local list = to("RevengeOffer", ada)
		prices[item.Rarity] = list[#list][6]
	end
end
local EXPECT = { Common = 19, Uncommon = 19, Rare = 19, Epic = 49, Legendary = 49, Mythic = 99, Secret = 99 }
local seen = 0
for rarity, price in prices do
	seen += 1
	check(price == EXPECT[rarity], `3d {rarity} : {EXPECT[rarity]} R$ (lu {price})`)
end
check(seen >= 5, `3e au moins cinq raretés vues ({seen})`)
check(not logHas("RevengeService", "WARN") and not logHas("WantedService", "WARN"), "3f aucune erreur")
summary("banc ecransvol serveur")
