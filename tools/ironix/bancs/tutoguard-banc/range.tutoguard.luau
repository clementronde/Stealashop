-- Banc tutoguard : juste avant startBanc() (après rangeclose.luau, Guard/Switch déjà rangé par range518.luau). Guard/TutoHold
-- dans le dossier Guard des services, avant le démarrage du serveur. Absent (arbre d'avant) : rien.
if SOURCES["server/Services/Guard/TutoHold.luau"] then
	moduleScript(SERVICES:FindFirstChild("Guard") or folder(SERVICES, "Guard"), "TutoHold", "server/Services/Guard/TutoHold.luau")
end
