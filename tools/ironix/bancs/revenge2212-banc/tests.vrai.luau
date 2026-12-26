--!nocheck
-- Banc revenge2212, partie « vrai » (L-1002, voir run.sh) : le vrai dépôt de PvPService appelle le vrai RevengeService (faux
-- Roblox d'a32, DataService et MonetizationService de bouchon : seulement ce que RevengeService en lit).
moduleScript(folder(SERVICES, "PvP"), "RobRules", "server/Services/PvP/RobRules.luau")
SOURCES["stub/DataService"] = string.gsub(SOURCES["stub/DataService"], "return DataService%s*$", [==[
function DataService.SavedState(player, isSaved)
	for i = #DataService.saves, 1, -1 do
		if DataService.saves[i].player == player then
			return isSaved(DataService.saves[i].snapshot) == true
		end
	end
	return false
end
return DataService
]==])
SOURCES["stub/MonetizationService"] = [==[
return { Priority = 150, Revenge = { refresh = function() end }, IsEnabled = function() return true end }
]==]
moduleScript(SERVICES, "MonetizationService", "stub/MonetizationService")
-- Fenêtre d'achat : service absent du faux Roblox d'a32, posé en texte dans la copie du service.
PROMPTS = {}
FINISHED = {}
MARKET_STUB = {
	PromptProductPurchase = function(_, player, id)
		table.insert(PROMPTS, { player = player, id = id })
	end,
	PromptProductPurchaseFinished = {
		Connect = function(_, fn)
			table.insert(FINISHED, fn)
		end,
	},
}
local replaced
SOURCES["server/Services/RevengeService.luau"], replaced = string.gsub(SOURCES["server/Services/RevengeService.luau"], 'game:GetService%("MarketplaceService"%)', "MARKET_STUB")
moduleScript(SERVICES, "RevengeService", "server/Services/RevengeService.luau")
startServer()
local Money = serverModule("MonetizationService")
local SPEED = sharedModule("Config/Balance").Carry.StolenItemWalkSpeed
local adaData = victimProfile()
adaData.Monetization = adaData.Monetization or {}
adaData.Items["v-chips"].Mutation = { Effect = "Gold" }
adaData.Items["v-chips"].Weight = 33.5
adaData.Items["v-chips"].Odds = 77
local ada = join("Ada", adaData)
local bobData = newProfile()
bobData.Monetization = bobData.Monetization or {}
local bob = join("Bob", bobData)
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
local function first(list, id)
	for uid, item in list do
		if item.Id == id then
			return uid, item
		end
	end
	return nil, nil
end

section("1 vol réel, offre réelle")
check(replaced == 1, "1a fenêtre d'achat du banc branchée")
check(breakDoor(bob, plot) and steal(bob, plot, 2), "1b Bob prend les Chips d'Ada")
check(#to("RevengeOffer", ada) == 0, "1c rien avant le dépôt")
runHome(bob, plot, SPEED)
advance(0.5)
local offers = to("RevengeOffer", ada)
local offer = offers[1] or {}
check(#offers == 1 and offer[2] == bob.UserId and offer[3] == bob.DisplayName and offer[4] == "Z1_PaquetDeChips", "1d offre à Ada : Bob, ses Chips")
check(offer[6] == 19 and offer[7] == 33.5 and offer[8] == "Gold", "1e 19 R$, poids et effet de l'objet")
local win = to("StealWin", bob)
check(#win == 1 and win[1][1] == ada.UserId and win[1][3] == "Z1_PaquetDeChips", "1f StealWin à Bob : Ada, les Chips")

section("2 demande, fenêtre, don")
fireAs(ada, "RevengeBuy", offer[1])
flush()
advance(0.5)
check(#PROMPTS == 1 and PROMPTS[1].player == ada and PROMPTS[1].id == 9919, "2a une fenêtre à 19 R$ pour Ada")
local tier = sharedModule("Config/Monetization").Revenge.Offers[1]
check(Money.Revenge.problem(ada, adaData, tier) == nil, "2b le reçu peut être livré")
Money.Revenge.grant(ada, adaData, tier)
local _, copy = first(adaData.Items, "Z1_PaquetDeChips")
local _, theirs = first(bobData.Items, "Z1_PaquetDeChips")
check(copy ~= nil and copy.Weight == 33.5 and copy.Odds == 77 and copy.Mutation.Effect == "Gold", "2c copie exacte chez Ada")
check(theirs ~= nil and theirs ~= copy and theirs.Mutation ~= copy.Mutation and theirs.Paid == nil, "2d Bob garde les siens")

section("3 objet rendu : aucune offre")
advance(3.1)
check(steal(bob, plot, 3) or (breakDoor(bob, plot) and steal(bob, plot, 3)), "3a Bob prend les Nouilles")
kill(bob)
advance(1)
check(#to("RevengeOffer", ada) == 1 and #to("StealWin", bob) == 1, "3b rendues : ni offre ni StealWin")

section("4 achat d'essai dans Studio : à la place de la fenêtre")
local carlData = newProfile() -- un autre voleur : une copie par jour entre deux joueurs
carlData.Monetization = carlData.Monetization or {}
local carl = join("Carl", carlData)
advance(3.1)
check(steal(carl, plot, 3) or (breakDoor(carl, plot) and steal(carl, plot, 3)), "4a Carl prend les Nouilles")
runHome(carl, plot, SPEED)
advance(0.5)
local again = to("RevengeOffer", ada)[2] or {}
check(again[1] ~= nil, "4b une nouvelle offre")
local asked = {}
Money.TestBuy = { prompt = function(player, id, isPass)
	table.insert(asked, { player, id, isPass })
	return true
end }
local before = #PROMPTS
fireAs(ada, "RevengeBuy", again[1])
flush()
advance(0.5)
check(#asked == 1 and asked[1][1] == ada and asked[1][2] == 9919 and asked[1][3] == false and #PROMPTS == before, "4c demandé à l'essai, aucune fenêtre de Roblox")
summary("banc revenge2212 vrai")
