-- Interrupteur, mutants et bouchons (avant la mise en place).
local MUTANT = string.match(SCENARIO, "^mut%-(.+)$")
ON = SCENARIO ~= "off"
local function patch(key, from, to)
	local source = SOURCES[key]
	local at, stop = string.find(source, from, 1, true)
	assert(at, `patch introuvable dans {key} : {from}`)
	assert(string.find(source, from, stop + 1, true) == nil, `patch en double dans {key} : {from}`)
	SOURCES[key] = string.sub(source, 1, at - 1) .. to .. string.sub(source, stop + 1)
end
-- L-1050 (25/12) : la promenade de la boule et les météores par zone ont leur banc (evenements2512) ; ici, sans elles.
do
	local text, n = string.gsub(SOURCES["shared/Config/Features.luau"], "\n(%s+EventZonesD?e?v? = )%a+,", "\n%1false,")
	assert(n == 2, "Features.EventZones introuvable")
	SOURCES["shared/Config/Features.luau"] = text
end
for _, name in { "EventActions", "EventActionsDev" } do
	local text, n = string.gsub(SOURCES["shared/Config/Features.luau"], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(ON) .. ",")
	assert(n == 1, `Features.{name} introuvable`)
	SOURCES["shared/Config/Features.luau"] = text
end
local S, R = "server/Services/EventActionsService.luau", "server/Services/ItemRainService.luau"
local MUTANTS = {
	deux = { S, "if hasOpened(current, player.UserId) then", "if false then" },
	zone = { S, "elseif crate.Zone == right then", "elseif true then" },
	joueur = { S, "or current.Rights[userId] ~= nil or", "or" },
	nuit = { S, 'if phase == "Night" and Workspace:GetAttribute("NightStreetOpen") ~= true then', "if false then" },
	magasin = { R, "or StoreZone.Contains(ground) ~= nil or StoreZone.Contains(standing) ~= nil then", "then" },
	coups = { S, "hits >= Config.MinHits and", "" },
	depart = { S, "if right ~= nil and not hasOpened(current, userId) then", "if false then" },
	arrivant = { S, "or current == nil or current.Present[player.UserId] == nil then", "or current == nil then" },
	exact = { "shared/Config/EventActions.luau", "ExactRarity = true,", "ExactRarity = false," },
}
if MUTANT then
	patch(table.unpack((assert(MUTANTS[MUTANT], "mutant inconnu"))))
end
THEME = nil -- { Theme, StartsAt } du faux AdminAbuseService
SOURCES["stub/AdminAbuseService"] = "local A = {} function A.GetState() return { Theme = THEME } end return A"
SOURCES["stub/TelemetryService"] = "local T = {} function T.LogEconomy() end function T.LogEvent() end return T"
