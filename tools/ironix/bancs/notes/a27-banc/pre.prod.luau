--!nocheck
-- Serveur hors Studio (RunService:IsStudio() = false).
SERVER_SIDE = "prod"
-- 13/12 (f3db0ddf) : l'état voulu de la PROD, le lancement admin en ligne écouté ; posé ici pour ne pas dépendre
-- de coupe.sh (qui remet AdminWorldEventsOnline à false).
do
	local features = SOURCES["shared/Config/Features.luau"]
	local patched, n = string.gsub(features, "AdminWorldEventsOnline = %a+", "AdminWorldEventsOnline = true")
	assert(n == 1, "pre.prod : interrupteur AdminWorldEventsOnline introuvable dans Config/Features")
	SOURCES["shared/Config/Features.luau"] = patched
end
