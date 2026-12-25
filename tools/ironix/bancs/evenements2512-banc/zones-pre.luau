-- Points 11 et 12 : interrupteurs, mutants et bouchons (avant la mise en place). Modes : on (décor de Clément), sans (modèles absents),
-- off (Features.EventZones coupé). Un mutant joue dans le mode où sa règle se voit.
local MUTANT = string.match(SCENARIO, "^mut%-(.+)$")
MODE = if SCENARIO == "off" or SCENARIO == "sans" then SCENARIO else "on"
local function patch(key, from, to)
	local source = SOURCES[key]
	local at, stop = string.find(source, from, 1, true)
	assert(at, `patch introuvable dans {key} : {from}`)
	assert(string.find(source, from, stop + 1, true) == nil, `patch en double dans {key} : {from}`)
	SOURCES[key] = string.sub(source, 1, at - 1) .. to .. string.sub(source, stop + 1)
end
local function switch(name, value)
	for _, key in { name, name .. "Dev" } do
		local text, n = string.gsub(SOURCES["shared/Config/Features.luau"], "\n(%s+)" .. key .. " = %a+,", "\n%1" .. key .. " = " .. tostring(value) .. ",")
		assert(n == 1, `Features.{key} introuvable`)
		SOURCES["shared/Config/Features.luau"] = text
	end
end
for _, name in { "EventActions", "Zone7", "Zone8", "Zone9", "Zone10", "Zone11", "Zone12", "EventDiscoReflections", "EventDiscoReflectionsPhone", "EventVolcano", "EventMeteorDrops" } do
	switch(name, true)
end
switch("EventZones", MODE ~= "off")
local S = "server/Services/EventActionsService.luau"
local MUTANTS = {
	poids = { S, "parts[zone] = Config.Zones.BallWeights[zone] or 0", "parts[zone] = 1" },
	repete = { S, "if middles[zone] ~= nil and zone ~= except then", "if middles[zone] ~= nil then" },
	portee = { S, "if zone <= limit then", "if true then" },
	tous = { S, "if stop == Config.Zones.DropStops and not shared then weakest else last", "last" },
	fermee = { S, "return math.min(math.max(EventReach.Last() or #Zones, Config.Zones.MinReach), #Zones)", "return #Zones" },
	coffre = { S, "if planned == stop and dropCrate(", "if dropCrate(" },
	vide = { S, "current.Number == stop // perWave + 1 and ", "" },
	force = { S, "math.min(damage / meteor.Strength, Config.Zones.MaxStrength)", "1" },
	plafond = { S, "math.min(damage / meteor.Strength, Config.Zones.MaxStrength)", "damage / meteor.Strength" },
	faible = { S, "local first = random:NextInteger(1, weakest)", "local first = lastZone()" },
	rues = { S, "local zone = table.remove(streets, 1) :: number", "local zone = streets[1]" },
	suit = { "client/Controllers/EventDecorController.luau", "if ball then ball - sceneBase :: Vector3 else nil)", "nil)" },
	reflets = { "client/Controllers/EventDecor/DiscoScene.luau", "LOT[n], CIBLES[n] = p, Disco.Turn(REPOS[i], theta, axis + ecart)", "LOT[n], CIBLES[n] = p, Disco.Turn(REPOS[i], theta, axis)" },
	ballons = { "client/Controllers/EventDecor/DiscoScene.luau", "\t\tWorkspace:BulkMoveTo(FIXES, cibles, Enum.BulkMoveMode.FireCFrameChanged)\n", "" },
}
if MUTANT then
	patch(table.unpack((assert(MUTANTS[MUTANT], "mutant inconnu"))))
end
-- Sortie du tirage de rue, pour le compter sans jouer des milliers d'événements.
patch(S, "\nreturn EventActionsService", "\n(EventActionsService :: any)._DrawStreet = drawStreet\nreturn EventActionsService")
THEME = nil -- { Theme, StartsAt } du faux AdminAbuseService
SOURCES["stub/AdminAbuseService"] = "local A = {} function A.GetState() return { Theme = THEME } end return A"
SOURCES["stub/TelemetryService"] = "local T = {} function T.LogEconomy() end function T.LogEvent() end return T"
