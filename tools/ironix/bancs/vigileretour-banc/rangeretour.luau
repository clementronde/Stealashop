-- Banc vigileretour (Cantin 18/12) : après rangevol.luau. Guard/SafeReturn dans le dossier Guard des services, avant le require
-- de GuardService ; absent d'un arbre d'avant : rien (le banc rougit, U0 et S3).
do
	local guardFolder = SERVICES:FindFirstChild("Guard") or folder(SERVICES, "Guard")
	local key = "server/Services/Guard/SafeReturn.luau"
	if SOURCES[key] and guardFolder:FindFirstChild("SafeReturn") == nil then
		moduleScript(guardFolder, "SafeReturn", key)
	end
end
