-- Banc admin1412, partie S (L-901 point 3, Features.AdminEventsAllServers) : commande StartEventAll du vrai AdminService (harnais
-- du banc a98), avec le vrai AdminAbuseService (IsListed, Publish, Subscribe) sur un faux MessagingService. Jeu publié (pas Studio),
-- serveur PROD (règles de la PROD d'AdminProdSafety en vigueur). Attentes en littéraux, jamais recalculées avec le code testé.
local Services = game.Services

NOW = 1000000
function Workspace.GetServerTimeNow()
	return NOW
end

-- Faux MessagingService : publications notées, abonnements gardés.
PUBLISHED = {}
SUBSCRIBERS = {}
local fakeMessaging = {
	PublishAsync = function(_, topic, message)
		table.insert(PUBLISHED, { topic = topic, message = message })
	end,
	SubscribeAsync = function(_, topic, fn)
		SUBSCRIBERS[topic] = fn
		return { Disconnect = function() end }
	end,
}
local baseGetService = game.GetService
game.GetService = function(self, name)
	if name == "MessagingService" then
		return fakeMessaging
	end
	return baseGetService(self, name)
end

do
	local config = ReplicatedStorage.Shared.Config
	for _, name in { "LiveEvents", "Boosts", "Weight", "Tools", "Disguise", "AdminAbuse" } do
		local m = node("ModuleScript", name, config)
		m._key = "shared/Config/" .. name .. ".luau"
	end
	local itemWeight = node("ModuleScript", "ItemWeight", ReplicatedStorage.Shared)
	itemWeight._key = "shared/ItemWeight.luau"
	local contract = node("Folder", "Contract", ReplicatedStorage.Shared)
	local find = node("ModuleScript", "Find", contract)
	find._value = {
		inMap = function()
			return true
		end,
	}
end
-- Vrai AdminAbuseService (transport et liste des admins d'ANNOUNCE).
local abuseModule = node("ModuleScript", "AdminAbuseService", Services)
abuseModule._key = "server/Services/AdminAbuseService.luau"
-- Faux EventService : lancements notés.
LAUNCHED = {}
local eventModule = node("ModuleScript", "EventService", Services)
eventModule._value = {
	Launch = function(id, who)
		table.insert(LAUNCHED, `Launch {id} by {who}`)
		return true, `{id} started`
	end,
	Stop = function(who)
		table.insert(LAUNCHED, `Stop by {who}`)
		return true, "live stopped"
	end,
}
for _, name in { "AdminAnnounceService", "AdminTargetService", "FeedbackService" } do
	local stub = node("ModuleScript", name, Services)
	stub._value = {
		Command = function()
			return false, "stub"
		end,
	}
end
PHASE = "Day"
local nightStub = requireModule(Services.NightCycleService)
nightStub.GetPhase = function()
	return PHASE
end
local vanModule = node("ModuleScript", "ArmoredVanService", Services)
vanModule._value = {
	IsActive = function()
		return false
	end,
}

local featuresModule = ReplicatedStorage.Shared.Config.Features
local ORIGINAL = SOURCES["shared/Config/Features.luau"]
local function withFeatures(on: boolean)
	local text = ORIGINAL
	text = string.gsub(text, "\tAdminEventsAllServers = %a+", "\tAdminEventsAllServers = " .. tostring(on))
	text = string.gsub(text, "AdminEventsAllServersDev = %a+", "AdminEventsAllServersDev = false")
	text = string.gsub(text, "AdminWorldEventsOnline = %a+", "AdminWorldEventsOnline = true")
	text = string.gsub(text, "\tAdminEventGuards = %a+", "\tAdminEventGuards = true")
	text = string.gsub(text, "\tAdminEventCleanup = %a+", "\tAdminEventCleanup = true")
	text = string.gsub(text, "\tAdminProdSafety = %a+", "\tAdminProdSafety = true")
	SOURCES["shared/Config/Features.luau"] = text
end

STUDIO = false
RANKS = { Owner = 255 }
-- Admins de Config/Admin.UserIds (littéraux du fichier : IRONIX01 et charmentvideo).
local ironix = newPlayer("Ironix")
ironix.UserId = 296770611
local clement = newPlayer("Clement")
clement.UserId = 5011925897
-- Admin par le seul rang du groupe (pas dans UserIds) et joueur ordinaire.
local owner = newPlayer("Owner")
owner.UserId = 4242
owner.GetRankInGroupAsync = function()
	return 255
end
local random = newPlayer("Random")
random.UserId = 777777

local function clear()
	Workspace:SetAttribute("TruckSpawnNow", nil)
	Workspace:SetAttribute("ArmoredVanNow", nil)
	table.clear(PUBLISHED)
	table.clear(LAUNCHED)
end
local function command(player, id, event, value)
	clear()
	REPLIES = {}
	fire(player, id, nil, value, event)
	local r = lastReply()
	return r or {}
end

local function fresh(on: boolean)
	withFeatures(on)
	-- Modules relus avec le Features de la passe.
	for _, m in { featuresModule, ReplicatedStorage.Shared.Config.Admin, ReplicatedStorage.Shared.Config.AdminAbuse, abuseModule } do
		cache[m] = nil
	end
	table.clear(SUBSCRIBERS)
	return loadAdmin()
end

-- 1. Coupé ------------------------------------------------------------------------------------------------------------------
local service = fresh(false)
do
	check("OFF1 coupé : aucun abonnement à AdminEvents_v1", SUBSCRIBERS["AdminEvents_v1"] == nil)
	local r = command(ironix, "StartEventAll", "Truck", 3)
	check("OFF2 coupé : StartEventAll refusée, message clair", r[2] == false and r[3] == "All-servers events are off (Features.AdminEventsAllServers).", r[3])
	check("OFF3 coupé : rien publié, rien lancé", #PUBLISHED == 0 and Workspace:GetAttribute("TruckSpawnNow") == nil)
	local got = service.ReceiveEventAll({ V = 1, Kind = "Event", Nonce = "n-off", Event = "Truck", Value = 2, SentAt = NOW, By = 296770611, ByName = "IRONIX01" })
	check("OFF4 coupé : message reçu ignoré", got == false and Workspace:GetAttribute("TruckSpawnNow") == nil)
	r = command(ironix, "StartEvent", "Truck", 4)
	check("OFF5 coupé : StartEvent de ce serveur comme avant", r[2] == true and r[3] == "Truck sent to zone 4" and Workspace:GetAttribute("TruckSpawnNow") == 4 and #PUBLISHED == 0, r[3])
end

-- 2. Allumé -----------------------------------------------------------------------------------------------------------------
service = fresh(true)
do
	check("ON1 abonnement à AdminEvents_v1 au démarrage", type(SUBSCRIBERS["AdminEvents_v1"]) == "function")
	local r = command(ironix, "StartEventAll", "Truck", 3)
	check("ON2 camion zone 3 sur tous les serveurs : accepté", r[2] == true and r[3] == "Truck sent to ALL servers. This server: Truck sent to zone 3", r[3])
	check("ON3 lancé ici aussi", Workspace:GetAttribute("TruckSpawnNow") == 3)
	local p = PUBLISHED[1]
	check("ON4 une publication sur AdminEvents_v1", #PUBLISHED == 1 and p.topic == "AdminEvents_v1")
	local m = if p then p.message else {}
	check("ON5 message : V 1, Kind Event, Truck, 3, envoyé par IRONIX01 à l'heure du serveur", m.V == 1 and m.Kind == "Event" and m.Event == "Truck" and m.Value == 3 and m.By == 296770611 and m.ByName == "Ironix" and m.SentAt == 1000000 and type(m.Nonce) == "string")
	check("ON6 journal : la commande y est", hasLog("StartEventAll"))

	-- Son propre message revient par l'abonnement : pas relancé.
	clear()
	SUBSCRIBERS["AdminEvents_v1"]({ Data = m })
	check("ON7 son propre message revenu : pas relancé", Workspace:GetAttribute("TruckSpawnNow") == nil)

	-- Débit : un envoi au plus toutes les 10 s par admin.
	r = command(ironix, "StartEventAll", "Van", nil)
	check("ON8 deuxième envoi tout de suite : refusé (10 s)", r[2] == false and r[3] == "Wait 10 s before the next all-servers event." and #PUBLISHED == 0, r[3])

	-- Un autre admin de la liste : événement live, puis son arrêt (après le délai).
	r = command(clement, "StartEventAll", "LuckRush", nil)
	check("ON9 LUCK ×3 sur tous les serveurs", r[2] == true and r[3] == "LuckRush sent to ALL servers. This server: LuckRush started" and LAUNCHED[1] == "Launch LuckRush by Clement (5011925897) · all servers" and #PUBLISHED == 1, r[3])

	-- Refus : joueur ordinaire, admin par le seul rang, événements pas permis en ligne, valeur fausse.
	r = command(random, "StartEventAll", "Truck", 2)
	check("ON10 non-admin : refusé sans réponse (comme toute commande), rien publié", r[2] == nil and hasLog("n'est pas admin (StartEventAll)") and #PUBLISHED == 0 and Workspace:GetAttribute("TruckSpawnNow") == nil, r[3])
	r = command(owner, "StartEventAll", "Truck", 2)
	check("ON11 admin par le seul rang du groupe : refusé, rien publié", r[2] == false and #PUBLISHED == 0 and Workspace:GetAttribute("TruckSpawnNow") == nil, r[3])
end
-- Nouveau serveur (débit remis à zéro) pour les refus d'Id.
service = fresh(true)
do
	for _, event in { "Fortune", "Night", "Day", "FortuneOpen", "Nope" } do
		local r = command(ironix, "StartEventAll", event, nil)
		check(`ON12 {event} : refusé (pas permis sur tous les serveurs), rien publié`, r[2] == false and #PUBLISHED == 0, r[3])
	end
	local r = command(ironix, "StartEventAll", "Truck", 2.5)
	check("ON13 zone 2,5 : refusée, rien publié", r[2] == false and #PUBLISHED == 0 and Workspace:GetAttribute("TruckSpawnNow") == nil, r[3])
end

-- 3. Réception d'un autre serveur ----------------------------------------------------------------------------------------------
service = fresh(true)
do
	local function msg(over)
		local m = { V = 1, Kind = "Event", Nonce = "n-1", Event = "Truck", Value = 5, SentAt = 1000000 - 2, By = 5011925897, ByName = "charmentvideo", Job = "autre" }
		for k, v in over do
			m[k] = v
		end
		return m
	end
	clear()
	SUBSCRIBERS["AdminEvents_v1"]({ Data = msg({}) })
	check("R1 message valide d'un admin de la liste : camion zone 5 ici", Workspace:GetAttribute("TruckSpawnNow") == 5)
	clear()
	check("R2 même Nonce reçu deux fois : une seule fois", service.ReceiveEventAll(msg({})) == false and Workspace:GetAttribute("TruckSpawnNow") == nil)
	local refused = {
		{ "R3 expéditeur pas dans UserIds", { Nonce = "n-3", By = 4242 } },
		{ "R4 Fortune (Studio seulement)", { Nonce = "n-4", Event = "Fortune" } },
		{ "R5 envoyé il y a 31 s", { Nonce = "n-5", SentAt = 1000000 - 31 } },
		{ "R6 daté de 61 s dans le futur", { Nonce = "n-6", SentAt = 1000000 + 61 } },
		{ "R7 zone 1,5", { Nonce = "n-7", Value = 1.5 } },
		{ "R8 version 2", { Nonce = "n-8", V = 2 } },
		{ "R9 sorte Announce", { Nonce = "n-9", Kind = "Announce" } },
		{ "R10 sans Nonce", { Nonce = false } },
		{ "R11 zone 90000", { Nonce = "n-11", Value = 90000 } },
		{ "R15 zone 0", { Nonce = "n-15", Value = 0 } },
	}
	for _, case in refused do
		clear()
		local over = case[2]
		local data = msg(over)
		if over.Nonce == false then
			data.Nonce = nil
		end
		check(case[1] .. " : refusé, rien lancé", service.ReceiveEventAll(data) == false and Workspace:GetAttribute("TruckSpawnNow") == nil)
	end
	clear()
	check("R12 pas une table : refusé", service.ReceiveEventAll("Truck") == false)
	clear()
	local ok = service.ReceiveEventAll(msg({ Nonce = "n-12", Event = "StopLive", Value = nil }))
	check("R13 arrêt de l'événement live reçu : arrêté ici", ok == true and LAUNCHED[1] == "Stop by charmentvideo (5011925897) · all servers")
	-- Un camion refusé ici (nuit) : rien, le serveur garde ses règles.
	PHASE = "Night"
	clear()
	check("R14 de nuit ici : camion reçu refusé par les règles du serveur", service.ReceiveEventAll(msg({ Nonce = "n-14" })) == false and Workspace:GetAttribute("TruckSpawnNow") == nil)
	PHASE = "Day"
end

print(`banc admin1412 S : {CHECKS} vérification(s), {FAILS} échec(s)`)
