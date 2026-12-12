-- Banc l806 (Clément 12/12) : après range0812.luau. Guard/UnboxBlind dans le dossier Guard des services (comme Notice), avant
-- le require de GuardService ; absent d'un arbre d'avant : rien.
do
	local key = "server/Services/Guard/UnboxBlind.luau"
	local guardFolder = SERVICES:FindFirstChild("Guard") or folder(SERVICES, "Guard")
	if SOURCES[key] and guardFolder:FindFirstChild("UnboxBlind") == nil then
		moduleScript(guardFolder, "UnboxBlind", key)
	end
end
