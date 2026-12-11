---------------------------------------------------------------- banc refusedhit : avant l'arbre des modules
-- Lu après les sources du dépôt et avant l'en-tête du banc a16 (qui range SOURCES dans l'arbre des modules).
--   regle  : jeu DEV simulé (ProductIds.IsDev vrai : RefusedHitNoFxDev, OneWindowAtATimeDev, NoHitWhenCaughtDev…) ;
--   prodon : hors DEV, Features.RefusedHitNoFx = true et Features.OneWindowAtATime = true ;
--   coupe  : hors DEV, fichiers tels quels.
-- Faux GuardService à côté de WindowService (OnCatch noté, IsStunned piloté), comme le banc unevitrine.
do
	local function patch(key, from, to)
		local src = SOURCES[key]
		assert(src, "source absente : " .. key)
		local a, b = string.find(src, from, 1, true)
		assert(a, "texte absent de " .. key .. " : " .. from)
		assert(string.find(src, from, b + 1, true) == nil, "texte en double dans " .. key .. " : " .. from)
		SOURCES[key] = string.sub(src, 1, a - 1) .. to .. string.sub(src, b + 1)
	end
	if REFUSED_MODE == "regle" then
		patch("shared/Config/ProductIds.luau", "\tIsDev = IS_DEV,\n", "\tIsDev = true,\n")
	elseif REFUSED_MODE == "prodon" then
		patch("shared/Config/Features.luau", "\tRefusedHitNoFx = false,\n", "\tRefusedHitNoFx = true,\n")
		patch("shared/Config/Features.luau", "\tOneWindowAtATime = false,\n", "\tOneWindowAtATime = true,\n")
	end
end
GUARD = { stunned = {}, catchListeners = {} }
SOURCES["server/Services/GuardService.luau"] = [==[
local GuardService = {}
function GuardService.IsStunned(player)
	return GUARD.stunned[player] == true
end
function GuardService.OnCatch(listener)
	table.insert(GUARD.catchListeners, listener)
	return function() end
end
return GuardService
]==]
