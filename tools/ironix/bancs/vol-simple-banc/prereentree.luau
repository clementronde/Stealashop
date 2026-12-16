-- Banc vol-simple, point 5 (Cantin 16/12) : après vitrepnj-banc/pre.luau (NpcWindowRegen allumé, StoreStealth, GuardAlert,
-- StoreNoLateEntry : la PROD d'aujourd'hui). Le jeu du banc n'est pas DEV : StoreReentryFree allumé ici dans « reentree » ;
-- « reentreecoupe » : valeur du fichier (false), le code d'avant.
if A193_SCENARIO == "reentree" then
	local key = "shared/Config/Features.luau"
	if SOURCES[key] ~= nil then
		SOURCES[key] = (string.gsub(SOURCES[key], "\tStoreReentryFree = false,", "\tStoreReentryFree = true,"))
	end
end
