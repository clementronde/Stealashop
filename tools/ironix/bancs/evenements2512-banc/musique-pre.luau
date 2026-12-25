CLIENT_LIST = { "ChaseController", "MusicController", "HeistController", "TheftAlertController", "AnimationController", "EventThemeController" }
local function switch(name, value)
	for _, key in { name, name .. "Dev" } do
		local source, n = string.gsub(SOURCES["shared/Config/Features.luau"], "\n\t" .. key .. " = %a+,", "\n\t" .. key .. " = " .. tostring(value) .. ",")
		assert(n == 1, key .. " introuvable dans Features")
		SOURCES["shared/Config/Features.luau"] = source
	end
end
switch("AdminAbuseThemes", true)
switch("AdminBoostDecors", true)
switch("EventDisplay", SCENARIO ~= "off")
SOURCES["shared/Anim/MarkerSounds.luau"] = string.gsub(SOURCES["shared/Anim/MarkerSounds.luau"], 'game:GetService%("Debris"%)', '{ AddItem = function() end }')
local M, T = "client/Controllers/MusicController.luau", "client/Controllers/EventThemeController.luau"
local MUTANTS = {
	rang = { M, "	if nearTruck and ensureTrack(Music.TruckTrack, TRUCK_EFFECT) then", "	if false then" },
	doublon = { T, 'local music = if featureOn("EventDisplay") then nil else findMusic(attrs.MusicName)', "local music = findMusic(attrs.MusicName)" },
	retour = { T, "return wantedOrder[1] or wanted", "return if active or actives[1] then ((active or actives[1]) :: any).id else nil" },
	attente = { M, "elseif kind == EVENT and os.clock() < holdUntil then", "elseif false then" },
}
local mutant = string.match(SCENARIO, "^mut%-(.+)$")
if mutant then
	local key, from, to = table.unpack((assert(MUTANTS[mutant], "mutant inconnu")))
	local at, stop = string.find(SOURCES[key], from, 1, true)
	assert(at and not string.find(SOURCES[key], from, stop + 1, true), "mutant pas posé")
	SOURCES[key] = string.sub(SOURCES[key], 1, at - 1) .. to .. string.sub(SOURCES[key], stop + 1)
end
-- Services que le faux Roblox d'a42 n'a pas : EventThemeController lit Lighting (rien à y changer ici) et les attributs du Workspace.
do
	local light = { ColorShift_Top = Color3.new(0, 0, 0), FindFirstChildOfClass = function() return nil end }
	local plain = games.client.GetService
	games.client.GetService = function(self, name)
		return if name == "Lighting" then light else plain(self, name)
	end
end
rawset(Workspace, "AttributeChanged", { Connect = function() end }) -- le thème est relu chaque seconde
