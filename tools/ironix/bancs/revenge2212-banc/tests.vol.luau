--!nocheck
-- Banc revenge2212, partie « vol » (L-1002, voir run.sh) : vrais PvPService, CarryService et DisplayService sur le faux Roblox
-- d'a32. PvPService.AfterSteal est appelé au dépôt d'un objet volé à un vrai joueur, une fois, objet déjà chez le voleur,
-- avant ItemSecured et la sauvegarde de la victime ; jamais pour un objet rendu ni pour le bot ; son erreur ne change rien.
moduleScript(folder(SERVICES, "PvP"), "RobRules", "server/Services/PvP/RobRules.luau")
-- Boutique du bot (BotService du banc) : BOT_PLOT, un seul objet exposé, présentoir 1.
SOURCES["stub/BotService"] = [==[
local BotService = {}
function BotService.IsBotPlot(plot) return BOT_PLOT ~= nil and plot == BOT_PLOT end
function BotService.GetExposed(_plot) return if BOT_TAKEN then {} else { [1] = { Uid = "bot-1", ItemId = "Z1_Donut", Income = 1, Rarity = "Common" } } end
function BotService.Hold(_plot, _uid, _thief) BOT_HELD = true return true end
function BotService.Release(_plot, _uid, _thief) BOT_HELD = false return true end
function BotService.IsHeld(_plot, _uid) return BOT_HELD == true end
function BotService.TakeHeld(_plot, _uid, _thief) BOT_HELD = false BOT_TAKEN = true return true end
return BotService
]==]
moduleScript(SERVICES, "BotService", "stub/BotService")
startServer()
local SPEED = sharedModule("Config/Balance").Carry.StolenItemWalkSpeed
local adaData = victimProfile()
adaData.Items["v-chips"].Mutation = { Effect = "Gold" }
adaData.Items["v-chips"].Weight = 33.5
adaData.Items["v-chips"].Odds = 77
local ada = join("Ada", adaData)
local bobData = newProfile()
local bob = join("Bob", bobData)
local cyData = newProfile()
local cy = join("Cy", cyData)
advance(1.2)
local plot = shopOf(ada)

local calls = {}
local breaks = false
PvPService.AfterSteal = function(thief, victim, entry)
	table.insert(calls, {
		thief = thief,
		victim = victim,
		entry = entry,
		mine = entry ~= nil and bobData.Items["v-chips"] == entry,
		gone = adaData.Items["v-chips"] == nil,
		secured = #remotes("ItemSecured"),
		saves = #DataService.saves,
	})
	if breaks then
		error("panne d'AfterSteal (banc)")
	end
end
local function stealAgain(who, shop, slot)
	advance(3.1)
	return steal(who, shop, slot) or (breakDoor(who, shop) and steal(who, shop, slot))
end

section("1 vol réussi à un joueur")
check(breakDoor(bob, plot), "1a porte d'Ada cassée")
local secured, saves = #remotes("ItemSecured"), #DataService.saves
check(steal(bob, plot, 2), "1b Bob prend les Chips")
check(#calls == 0, "1c rien tant que l'objet n'est pas déposé")
runHome(bob, plot, SPEED)
advance(0.5)
check(#calls == 1, `1d AfterSteal une fois au dépôt (lu {#calls})`)
local c = calls[1] or {}
check(c.thief == bob and c.victim == ada and c.mine and c.gone, "1e voleur, victime, objet du profil du voleur, déjà retiré de chez Ada")
check(c.entry and c.entry.Id == "Z1_PaquetDeChips" and c.entry.Weight == 33.5 and c.entry.Odds == 77 and c.entry.Mutation.Effect == "Gold", "1f mutation, poids et cote de l'objet volé")
check(c.secured == secured and #remotes("ItemSecured") == secured + 1, "1g avant ItemSecured")
check(c.saves == saves and #DataService.saves > saves, "1h avant la sauvegarde des deux profils")

section("2 objet rendu : rien")
check(stealAgain(bob, plot, 3), "2a Bob prend les Nouilles")
kill(bob)
advance(1)
check(adaData.Items["v-noodles"] ~= nil and #calls == 1, "2b Bob meurt : rendues à Ada, AfterSteal pas appelé")

section("3 erreur d'AfterSteal : le vol se termine comme avant")
breaks = true
check(stealAgain(cy, plot, 4), "3a Cy prend le Donut")
secured = #remotes("ItemSecured")
runHome(cy, plot, SPEED)
advance(0.5)
check(#calls == 2 and cyData.Items["v-donut"] ~= nil and adaData.Items["v-donut"] == nil, "3b appelé, en erreur, Donut chez Cy quand même")
check(#remotes("ItemSecured") == secured + 1 and cyData.Lifetime.Steals == 1, "3c ItemSecured parti, vol compté")
breaks = false

section("4 vol au bot : rien")
local free = nil
for _, entry in SHOPS do
	if PlotService.GetOwner(entry.model) == nil then
		free = entry.model
	end
end
BOT_PLOT = free
WindowService.GetFreePlotHP = function(plot)
	return if plot == free then 5 else 0 -- comme BotService : la porte de sa boutique se casse
end
check(free ~= nil, "4a une boutique libre pour le bot")
if free then
	check(stealAgain(cy, free, 1), "4b Cy prend l'objet du bot")
	runHome(cy, free, SPEED)
	advance(0.5)
	check(cyData.Items["bot-1"] ~= nil, "4c objet du bot déposé chez Cy")
	check(#calls == 2, `4d AfterSteal pas appelé (lu {#calls})`)
	check(cyData.Lifetime.Steals == 1, "4e vol au bot pas compté, comme avant")
end
summary("banc revenge2212 vol")
