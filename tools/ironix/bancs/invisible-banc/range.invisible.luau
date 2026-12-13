-- Banc invisible : après range602.luau. Guard/Sleep et Guard/Invisible dans le dossier Guard des services, InvisibleService
-- dans les services, avant le démarrage du serveur (startBanc, tests.luau d'a193).
local guardFolder = SERVICES:FindFirstChild("Guard") or folder(SERVICES, "Guard")
for _, name in { "Sleep", "Invisible" } do
	if SOURCES[`server/Services/Guard/{name}.luau`] and guardFolder:FindFirstChild(name) == nil then
		moduleScript(guardFolder, name, `server/Services/Guard/{name}.luau`)
	end
end
if SOURCES["server/Services/InvisibleService.luau"] then
	moduleScript(SERVICES, "InvisibleService", "server/Services/InvisibleService.luau")
end
