-- Banc sleepguards : après range602.luau. Guard/Sleep dans le dossier Guard des services (comme DayAlert), avant le
-- démarrage du serveur (startBanc, tests.luau d'a193).
if SOURCES["server/Services/Guard/Sleep.luau"] then
	moduleScript(SERVICES:FindFirstChild("Guard") or folder(SERVICES, "Guard"), "Sleep", "server/Services/Guard/Sleep.luau")
end
