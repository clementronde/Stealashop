-- Banc menage2212, partie « evenement » (POTION RAIN) : Features.Potions coupé (« coupe », le fichier d'aujourd'hui), allumé
-- (« allume »), et « mut » (coupé, mais le format posé sans condition). Attentes en littéraux.
local Services = game.Services
local Config = ReplicatedStorage.Shared.Config
for _, name in { "LiveEvents", "Boosts", "Weight", "Tools", "Disguise" } do
	node("ModuleScript", name, Config)._key = "shared/Config/" .. name .. ".luau"
end
node("ModuleScript", "ItemWeight", ReplicatedStorage.Shared)._key = "shared/ItemWeight.luau"
node("ModuleScript", "Find", node("Folder", "Contract", ReplicatedStorage.Shared))._value = { inMap = function() return true end }
node("ModuleScript", "EventService", Services)._key = "server/Services/EventService.luau" -- le vrai
node("ModuleScript", "TrainingService", Services)._value = { GetGainMultiplier = function() return 1 end }
for _, name in { "AdminAbuseService", "AdminAnnounceService", "AdminTargetService", "FeedbackService" } do
	node("ModuleScript", name, Services)._value = { Command = function() return false, "stub" end }
end

local FEATURES = "shared/Config/Features.luau"
local want = if VARIANTE == "allume" then "true" else "false"
local text, count = string.gsub(SOURCES[FEATURES], "\n\tPotions = %a+,", "\n\tPotions = " .. want .. ",")
check("Features.Potions posé une fois", count == 1, count)
SOURCES[FEATURES] = text
if VARIANTE == "mut" then
	local s, n = string.gsub(SOURCES["shared/Config/LiveEvents.luau"], "and potions%.On == false", "and false")
	check("mutant posé", n == 1, n)
	SOURCES["shared/Config/LiveEvents.luau"] = s
end
local ON = VARIANTE == "allume"

for _, name in { "Features", "Potions", "LiveEvents" } do
	cache[Config[name]] = nil -- le harnais les a peut-être déjà lus
end
Workspace.GetServerTimeNow = function()
	return 1767052800 -- mardi 30/12/2025, 0 h UTC : loin du rendez-vous du samedi
end
RANKS = { Owner = 255 }
local owner = newPlayer("Owner")
owner.GetRankInGroupAsync = function()
	return 255
end
STUDIO = false -- jeu publié : le cas réel de Cantin et Clément
loadAdmin()
local LiveEvents = requireModule(Config.LiveEvents)
local EventService = requireModule(Services.EventService)
local AdminLists = requireModule(ReplicatedStorage.Shared.AdminLists)

-- Ce qui est proposé (liste du panel admin) : seuls les événements live, dans l'ordre affiché.
local shown = {}
for _, entry in (AdminLists.Entries or AdminLists.List or AdminLists.Get)("Events") do
	if LiveEvents.ById[entry.Id] ~= nil or entry.Id == "PotionRain" then
		table.insert(shown, entry.Id)
	end
end
local expected = if ON then "AdminAbuse LuckRush SaleNight PotionRain ItemRain TrainingWeekend" else "AdminAbuse LuckRush SaleNight ItemRain TrainingWeekend"
check("panel admin : " .. expected, table.concat(shown, " ") == expected, table.concat(shown, " "))
check("pastille POTIONS " .. (if ON then "présente" else "absente"), (LiveEvents.Pills.PotionRain ~= nil) == ON)

-- Ce qui se lance : un Id envoyé quand même (vieux panel ouvert, message forgé), en ligne puis dans Studio.
for _, studio in { false, true } do
	STUDIO = studio
	loadAdmin()
	local where = if studio then "Studio" else "en ligne"
	fire(owner, "StartEvent", nil, nil, "PotionRain")
	local r = lastReply()
	local live, delay = Workspace:GetAttribute("LiveEvent"), Workspace:GetAttribute("LiveEventPotionDelay")
	if ON then
		check(where .. " : POTION RAIN lancé, potions 5 fois plus fréquentes", r[2] == true and r[3] == "POTION RAIN started for 10:00" and live == "PotionRain" and delay == 0.2, r[3])
		fire(owner, "StartEvent", nil, nil, "StopLive")
		check(where .. " : arrêté", Workspace:GetAttribute("LiveEvent") == nil and Workspace:GetAttribute("LiveEventPotionDelay") == nil, lastReply()[3])
	else
		check(where .. " : POTION RAIN refusé, rien d'annoncé aux joueurs", r[2] == false and live == nil and delay == nil, r[3])
		local ok, message = EventService.Launch("PotionRain", "banc")
		check(where .. " : EventService refuse aussi", ok == false and message == "Unknown live event." and Workspace:GetAttribute("LiveEvent") == nil, message)
	end
	-- Les autres événements marchent toujours.
	fire(owner, "StartEvent", nil, nil, "SaleNight")
	check(where .. " : SALE NIGHT lancé comme avant", lastReply()[2] == true and Workspace:GetAttribute("LiveEvent") == "SaleNight" and Workspace:GetAttribute("LiveEventWindowHealth") == 0.5, lastReply()[3])
	fire(owner, "StartEvent", nil, nil, "StopLive")
	check(where .. " : SALE NIGHT arrêté", Workspace:GetAttribute("LiveEvent") == nil, lastReply()[3])
end
print(`evenement {VARIANTE} : {CHECKS} vérification(s), {FAILS} échec(s)`)
