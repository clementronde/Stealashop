-- Interrupteurs, mutants et bouchons (avant la mise en place). Modes : on (modèles là, interrupteurs allumés), absent (interrupteurs
-- allumés, modèles absents), off (modèles là, interrupteurs coupés). Un mutant joue dans le mode où sa règle se voit.
local MUTANT = string.match(SCENARIO, "^mut%-(.+)$")
MODE = if SCENARIO == "off" or MUTANT == "coupe" or MUTANT == "piege" then "off" elseif SCENARIO == "absent" or MUTANT == "absent" then "absent" else "on"
local function patch(key, from, to)
	local source = SOURCES[key]
	local at, stop = string.find(source, from, 1, true)
	assert(at, `patch introuvable dans {key} : {from}`)
	assert(string.find(source, from, stop + 1, true) == nil, `patch en double dans {key} : {from}`)
	SOURCES[key] = string.sub(source, 1, at - 1) .. to .. string.sub(source, stop + 1)
end
local function switch(name, value)
	local text, n = string.gsub(SOURCES["shared/Config/Features.luau"], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1, `Features.{name} introuvable`)
	SOURCES["shared/Config/Features.luau"] = text
end
-- L-1050 (25/12) : la promenade de la boule et les météores par zone ont leur banc (evenements2512) ; ici, sans elles.
switch("EventZones", false)
switch("EventZonesDev", false)
switch("EventActions", true)
switch("EventActionsDev", true)
for _, name in { "EventDiscoReflections", "EventDiscoReflectionsPhone", "EventVolcano", "EventMeteorDrops" } do
	switch(name, MODE ~= "off")
	switch(name .. "Dev", MODE ~= "off")
end
local S, D, C = "server/Services/EventActionsService.luau", "shared/EventDecor.luau", "shared/Config/EventActions.luau"
local CTL = "client/Controllers/EventDecorController.luau"
local MUTANTS = {
	ouverture = { D, "Disco.OpenAngle = rad(44)", "Disco.OpenAngle = rad(40)" },
	vitesse = { D, "Disco.Speed = rad(6.4)", "Disco.Speed = rad(6)" },
	traj = { D, "math.max(140, 0.275 * distance - 140)", "math.max(140, 0.3 * distance - 140)" },
	vol = { C, "RockSpeed = 400,", "RockSpeed = 800," },
	rue = { S, "local street = current.Stand[userId] or current.Zone", "local street = current.Zone" },
	joueur = { S, "if ground ~= nil and not playerNear(ground, Config.Decor.RockPlayerClear) then", "if ground ~= nil then" },
	nuit = { "client/Controllers/SkyController.luau", "local dusk = evening * (1 - nightShare)", "local dusk = evening" },
	remise = { "client/Controllers/SkyController.luau", "Lighting.ExposureCompensation = baseExposure", "" },
	teinte = { D, 'EventDecor.TintDrop = { "Color1", "Color2", "Color3" }', 'EventDecor.TintDrop = {}' },
	piege = { S, "template = nil -- modèles du décor", "template = template -- modèles du décor" },
	menage = { CTL, "\tif scene ~= nil then\n\t\tscene:Destroy()\n\tend\n", "" },
	ciel = { CTL, "\t\trealSky.Parent = Lighting\n", "" },
	boucle = { CTL, "\t\tloop:Disconnect() -- plus rien à dessiner : aucun travail par image\n", "" },
	manque = { "client/Controllers/EventDecor/VolcanoScene.luau", "\t\tif source == nil then\n\t\t\treturn nil\n\t\tend\n", "" },
	vfx = { CTL, "effects = not reduced and LiveFeatures.On(", "effects = LiveFeatures.On(" },
	telephone = { D, "for i = 0, (if phone then 59 else 99) do", "for i = 0, 99 do" },
	coupe = { S, "return if on and EventDecor.Ready(EventDecor.Kinds.Disco) then", "return if EventDecor.Ready(EventDecor.Kinds.Disco) then" },
	absent = { D, "if folder == nil then\n\t\treturn false\n\tend\n\tif kind == EventDecor.Kinds.Disco then", "if kind == EventDecor.Kinds.Disco then return true end\n\tif folder == nil then\n\t\treturn false\n\tend\n\tif kind == EventDecor.Kinds.Disco then" },
}
if MUTANT then
	patch(table.unpack((assert(MUTANTS[MUTANT], "mutant inconnu"))))
end
THEME = nil -- { Theme, StartsAt } du faux AdminAbuseService
SOURCES["stub/AdminAbuseService"] = "local A = {} function A.GetState() return { Theme = THEME } end return A"
SOURCES["stub/TelemetryService"] = "local T = {} function T.LogEconomy() end function T.LogEvent() end return T"
