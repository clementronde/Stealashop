-- Banc admineventguards : StartEvent Truck et Van en ligne (jeu publié, pas Studio) avec Features.AdminEventGuards.
-- Attentes en littéraux (messages, états), jamais recalculées avec le code testé.
local Services = game.Services

do
	local config = ReplicatedStorage.Shared.Config
	for _, name in { "LiveEvents", "Boosts", "Weight", "Tools", "Disguise" } do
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
for _, name in { "EventService", "AdminAbuseService", "AdminAnnounceService", "AdminTargetService", "FeedbackService" } do
	local stub = node("ModuleScript", name, Services)
	stub._value = {
		Launch = function()
			return false, "stub"
		end,
		Stop = function()
			return false, "stub"
		end,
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
VAN_ACTIVE = false
local vanModule = node("ModuleScript", "ArmoredVanService", Services)
vanModule._value = {
	IsActive = function()
		return VAN_ACTIVE
	end,
}

local featuresModule = ReplicatedStorage.Shared.Config.Features
local function withFeatures(guards: boolean)
	local text = SOURCES["shared/Config/Features.luau"]
	text = string.gsub(text, "AdminWorldEventsOnline = %a+", "AdminWorldEventsOnline = true")
	text = string.gsub(text, "\tAdminEventGuards = %a+", "\tAdminEventGuards = " .. tostring(guards))
	text = string.gsub(text, "AdminEventGuardsDev = %a+", "AdminEventGuardsDev = false")
	SOURCES["shared/Config/Features.luau"] = text
	cache[featuresModule] = nil
end

STUDIO = false
RANKS = { Owner = 255 }
local owner = newPlayer("Owner")
owner.GetRankInGroupAsync = function()
	return 255
end

local function clear()
	Workspace:SetAttribute("TruckSpawnNow", nil)
	Workspace:SetAttribute("ArmoredVanNow", nil)
end
local fakeTruck = node("Model", "FakeEventTruck", Workspace)
rawset(fakeTruck, "Parent", nil)
tag(fakeTruck, "EventTruck")
local function truckOn(on)
	rawset(fakeTruck, "Parent", if on then Workspace else nil)
end
local function startEvent(event, value)
	clear()
	fire(owner, "StartEvent", nil, value, event)
	return lastReply()
end

-- Interrupteur coupé : exactement comme avant, tout passe (le défaut démontré par l'audit).
withFeatures(false)
loadAdmin()
do
	VAN_ACTIVE, PHASE = true, "Day"
	local r = startEvent("Truck", 3)
	check("OFF1 fourgon en jeu, interrupteur coupé : camion accepté", r[2] == true and Workspace:GetAttribute("TruckSpawnNow") == 3, r[3])
	VAN_ACTIVE, PHASE = false, "Night"
	r = startEvent("Truck", 3)
	check("OFF2 nuit, interrupteur coupé : camion accepté", r[2] == true and Workspace:GetAttribute("TruckSpawnNow") == 3, r[3])
	truckOn(true)
	PHASE = "Warning"
	r = startEvent("Van", nil)
	check("OFF3 camion en jeu et alerte, interrupteur coupé : fourgon accepté", r[2] == true and Workspace:GetAttribute("ArmoredVanNow") == true, r[3])
	truckOn(false)
end

-- Interrupteur allumé.
withFeatures(true)
loadAdmin()
do
	PHASE, VAN_ACTIVE = "Day", false
	truckOn(false)
	local r = startEvent("Truck", 3)
	check("ON1 jour, rien en jeu : camion accepté", r[2] == true and Workspace:GetAttribute("TruckSpawnNow") == 3, r[3])
	r = startEvent("Van", nil)
	check("ON2 jour, rien en jeu : fourgon accepté", r[2] == true and Workspace:GetAttribute("ArmoredVanNow") == true, r[3])

	VAN_ACTIVE = true
	r = startEvent("Truck", 3)
	check("ON3 fourgon en jeu : camion refusé, message clair, crochet non posé", r[2] == false and r[3] == "The armored van is on the road: no truck now." and Workspace:GetAttribute("TruckSpawnNow") == nil, r[3])
	VAN_ACTIVE = false

	truckOn(true)
	r = startEvent("Van", nil)
	check("ON4 camion en jeu : fourgon refusé, message clair, crochet non posé", r[2] == false and r[3] == "A truck is in play: no armored van now." and Workspace:GetAttribute("ArmoredVanNow") == nil, r[3])
	truckOn(false)

	for _, phase in { "Night", "Warning" } do
		PHASE = phase
		r = startEvent("Truck", 3)
		check("ON5 " .. phase .. " : camion refusé", r[2] == false and r[3] == "Night or night alert: no vehicle now (wait for the day)." and Workspace:GetAttribute("TruckSpawnNow") == nil, r[3])
		r = startEvent("Van", nil)
		check("ON6 " .. phase .. " : fourgon refusé", r[2] == false and r[3] == "Night or night alert: no vehicle now (wait for the day)." and Workspace:GetAttribute("ArmoredVanNow") == nil, r[3])
	end
	PHASE = "Day"
	r = startEvent("Truck", 2)
	check("ON7 retour du jour : camion zone 2 accepté", r[2] == true and Workspace:GetAttribute("TruckSpawnNow") == 2, r[3])
end

-- L-1055 (26/12) : Night et Day de l'admin en ligne, permis seulement là où NightCycleService.CanSkip dit oui (jeu DEV), sur ce serveur.
do
	local config = ReplicatedStorage.Shared.Config
	local function stubEnv(value: any)
		local old = config:FindFirstChild("GameEnv")
		if old then
			config._children.GameEnv = nil
			cache[old] = nil
		end
		if value then
			local m = node("ModuleScript", "GameEnv", config)
			m._value = value
		end
	end
	local text = SOURCES["shared/Config/Features.luau"]
	text = string.gsub(text, "\tAdminEventCleanup = %a+", "\tAdminEventCleanup = true")
	text = string.gsub(text, "\tAdminEventsAllServers = %a+", "\tAdminEventsAllServers = true")
	text = string.gsub(text, "\tAdminForceUnbox = %a+", "\tAdminForceUnbox = true")
	SOURCES["shared/Config/Features.luau"] = text
	cache[featuresModule] = nil
	local function reload(env: any, canSkip: boolean?)
		stubEnv(env)
		nightStub.CanSkip = if canSkip == nil then nil else function()
			return canSkip
		end
		cache[config.Admin] = nil
		cache[ReplicatedStorage.Shared.AdminLists] = nil
		loadAdmin()
		table.clear(CALLS)
	end
	local DEV, TEST = { IsDev = true, IsTest = false }, { IsDev = false, IsTest = true }
	local function shown()
		return owner:GetAttribute("AdminOnlineEvents")
	end

	reload(DEV, true)
	nightStub.SkipTo = function(phase, duration)
		table.insert(CALLS, { name = "SkipTo", args = { phase, duration } })
		return true
	end
	check("NJ1 DEV publié, SkipTo permis : Night et Day montrés", shown() == "Truck,Van,Night,Day", shown())
	local r = startEvent("Night", nil)
	check("NJ2 Night accepté, une fois", r[2] == true and r[3] == "Night started" and #called("SkipTo") == 1 and called("SkipTo")[1].args[1] == "Night", r[3])
	r = startEvent("Day", nil)
	check("NJ3 Day accepté", r[2] == true and r[3] == "Day started" and #called("SkipTo") == 2 and called("SkipTo")[2].args[1] == "Day", r[3])
	requireModule(Services.AdminAbuseService).IsListed = function()
		return true
	end
	fire(owner, "StartEventAll", nil, nil, "Night")
	r = lastReply()
	check("NJ4 tous les serveurs : Night refusé, cycle jamais appelé", r[1] == "StartEventAll" and r[2] == false and r[3] == "This event can't be sent to all servers." and #called("SkipTo") == 2, r[3])
	local guest = newPlayer("Guest")
	fire(guest, "StartEvent", nil, nil, "Night")
	check("NJ5 pas admin : rien, aucun attribut", #called("SkipTo") == 2 and guest:GetAttribute("AdminOnlineEvents") == nil)

	reload(TEST, false)
	check("NJ6 TEST, SkipTo refusé : Night et Day cachés", shown() == "Truck,Van", shown())
	r = startEvent("Night", nil)
	check("NJ7 TEST : Night refusé, cycle jamais appelé", r[2] == false and r[3] == "Studio only for now." and #called("SkipTo") == 0, r[3])

	-- PROD : même si le cycle disait oui, les règles de la PROD refusent.
	reload(nil, true)
	check("NJ8 PROD : Night et Day cachés", shown() == "Truck,Van", shown())
	for _, id in { "Night", "Day" } do
		r = startEvent(id, nil)
		check(`NJ9 PROD : {id} refusé, cycle jamais appelé`, r[2] == false and r[3] == "Not allowed on the live game (PROD)." and #called("SkipTo") == 0, r[3])
	end

	-- Point 8 : l'attribut AdminNextBox suit le choix gardé par le serveur.
	reload(DEV, true)
	local service = requireModule(Services.AdminService)
	local function nextBox()
		return owner:GetAttribute("AdminNextBox")
	end
	local itemId = next(requireModule(config.Items).ById) -- un objet du jeu, quel que soit le catalogue allumé
	check("BX1 rien de choisi : pas d'attribut", nextBox() == nil)
	fire(owner, "ForceNextUnbox", nil, 5, itemId)
	check("BX2 choisi : attribut posé", lastReply()[2] == true and nextBox() == true, lastReply()[3])
	fire(owner, "ForceNextUnbox", nil, nil, "Clear")
	check("BX3 annulé : attribut retiré, plus rien à prendre", lastReply()[3] == "Next box: normal draw" and nextBox() == nil and service.TakeForcedUnbox(owner) == nil, lastReply()[3])
	fire(owner, "ForceNextUnbox", nil, 5, itemId)
	local taken = service.TakeForcedUnbox(owner)
	check("BX4 colis ouvert : l'objet choisi sort une fois, attribut retiré", taken ~= nil and taken.ItemId == itemId and nextBox() == nil and service.TakeForcedUnbox(owner) == nil)
end

print(`banc admineventguards : {CHECKS} vérification(s), {FAILS} échec(s)`)
