-- Banc vigiles2212 (repris de sleepguards) : après range602.luau. Guard/Sleep dans le dossier Guard des services, avant le
-- démarrage du serveur (startBanc, tests.luau d'a193).
if SOURCES["server/Services/Guard/Sleep.luau"] then
	moduleScript(SERVICES:FindFirstChild("Guard") or folder(SERVICES, "Guard"), "Sleep", "server/Services/Guard/Sleep.luau")
end
-- Banc vigiles2212 : Guard/Life au même endroit.
if SOURCES["server/Services/Guard/Life.luau"] then
	moduleScript(SERVICES:FindFirstChild("Guard") or folder(SERVICES, "Guard"), "Life", "server/Services/Guard/Life.luau")
end
