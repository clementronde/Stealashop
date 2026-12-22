-- vitrepnj (14/12) : après pre599.luau. Le jeu du banc n'est pas DEV (NpcWindowRegenDev ne joue pas) : le contexte de la
-- PROD d'aujourd'hui pour tous les scénarios (braquage sous surveillance StoreStealth avec GuardAlert, plus d'entrée après
-- le chrono StoreNoLateEntry, vigiles à travers le rideau GuardThroughShutter et GuardReturnThroughShutter), et
-- NpcWindowRegen allumé sauf dans « coupe » (la règle d'avant).
local function softPatchVp(from, to)
	local key = "shared/Config/Features.luau"
	local source = SOURCES[key]
	if source ~= nil then
		SOURCES[key] = (string.gsub(source, from, to))
	end
end
for _, name in { "GuardAlert", "StoreStealth", "StoreNoLateEntry", "GuardThroughShutter", "GuardReturnThroughShutter" } do
	softPatchVp("\t" .. name .. " = false,", "\t" .. name .. " = true,")
end
-- 22/12 : vaut true partout depuis PROD = DEV (Cantin 17/12, f0cd3ef2) : posé dans tous les scénarios.
softPatchVp("\tNpcWindowRegen = %a+,", "\tNpcWindowRegen = " .. tostring(A193_SCENARIO ~= "coupe") .. ",")
-- coince : chrono du braquage porté à 14 s (Balance.Heist.Duration) pour que l'entrée soit encore permise quand la vitrine
-- revient à 10 s (avec 10 s, celui qui entre à ce moment arrive après le chrono et la règle StoreNoLateEntry le ressort).
if A193_SCENARIO == "coince" then
	local key = "shared/Config/Balance.luau"
	if SOURCES[key] ~= nil then
		SOURCES[key] = (string.gsub(SOURCES[key], "\t\tDuration = 10,\n\t\tBreakerHeadStart", "\t\tDuration = 14,\n\t\tBreakerHeadStart"))
	end
end
