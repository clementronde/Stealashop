-- Banc vol-simple, point 5 (Cantin 16/12) : après vitrepnj-banc/pre.luau (NpcWindowRegen allumé, StoreStealth, GuardAlert,
-- StoreNoLateEntry : la PROD d'aujourd'hui). Le jeu du banc n'est pas DEV : StoreReentryFree allumé ici dans « reentree » ;
-- « reentreecoupe » : false, le code d'avant.
-- 22/12 : vaut true partout depuis PROD = DEV (Cantin 17/12, f0cd3ef2) : posé dans les deux scénarios.
do
	local key = "shared/Config/Features.luau"
	if SOURCES[key] ~= nil then
		SOURCES[key] = (string.gsub(SOURCES[key], "\tStoreReentryFree = %a+,", "\tStoreReentryFree = " .. tostring(A193_SCENARIO == "reentree") .. ","))
	end
end
