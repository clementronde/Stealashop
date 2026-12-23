--!nocheck
-- Banc greedyfix (audit 13/12 n° 9) : interrupteurs du scénario, posés dans la source de Config/Features avant le chargement.
-- Valeurs PROD de main gardées pour OneWindowAtATime, StoreNoLateEntry et RefusedHitNoFx (posées ici pour ne pas dépendre
-- d'un changement de main) ; StoreStealth et GuardAlert allumés sauf en « sansstealth » ; HeistGreedyFix = true sauf en
-- « coupe » (fichier tel quel). Interrupteur absent (arbre de base) : signalé, rien posé.
local function set(name, value)
	local src = SOURCES["shared/Config/Features.luau"]
	local a, n1 = string.gsub(src, "\t" .. name .. " = true,", "\t" .. name .. " = " .. tostring(value) .. ",")
	if n1 == 0 then
		a, n1 = string.gsub(src, "\t" .. name .. " = false,", "\t" .. name .. " = " .. tostring(value) .. ",")
	end
	if n1 ~= 1 then
		print("  interrupteur absent de Config/Features : " .. name)
		return
	end
	SOURCES["shared/Config/Features.luau"] = a
end
set("OneWindowAtATime", true)
set("StoreNoLateEntry", true)
set("RefusedHitNoFx", true)
set("StoreStealth", GREEDY_MODE ~= "sansstealth")
set("GuardAlert", GREEDY_MODE ~= "sansstealth")
-- 22/12 : l'interrupteur vaut true partout depuis PROD = DEV (Cantin 17/12, f0cd3ef2) : « coupe » et « dev » remettent X à false.
FILE_ON = string.find(SOURCES["shared/Config/Features.luau"], "\tHeistGreedyFix = true,", 1, true) ~= nil
set("HeistGreedyFix", GREEDY_MODE ~= "coupe" and GREEDY_MODE ~= "dev")
if GREEDY_MODE == "dev" then
	-- Fichier tel quel, jeu DEV simulé : HeistGreedyFixDev allume la règle.
	local src = SOURCES["shared/Config/ProductIds.luau"]
	local a, n1 = string.gsub(src, "\tIsDev = IS_DEV,\n", "\tIsDev = true,\n")
	if n1 == 1 then
		SOURCES["shared/Config/ProductIds.luau"] = a
	else
		print("  absent de Config/ProductIds : IsDev = IS_DEV")
	end
end
