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

print(`banc admineventguards : {CHECKS} vérification(s), {FAILS} échec(s)`)
