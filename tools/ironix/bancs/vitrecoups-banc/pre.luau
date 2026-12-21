---------------------------------------------------------------- banc vitrecoups : avant l'arbre des modules
-- VC_MODE : allume ; coupe (WindowHitSmooth et …Dev à false) ; mut_debit, mut_place, mut_attente, mut_tard, mut_barre (allumé,
-- une seule pièce du correctif retirée : le banc doit rougir).
do
	local function patch(key, from, to)
		local src = SOURCES[key]
		assert(src, "source absente : " .. key)
		local a, b = string.find(src, from, 1, true)
		assert(a, "texte absent de " .. key .. " : " .. from)
		assert(string.find(src, from, b + 1, true) == nil, "texte en double dans " .. key .. " : " .. from)
		SOURCES[key] = string.sub(src, 1, a - 1) .. to .. string.sub(src, b + 1)
	end
	if VC_MODE == "coupe" then
		patch("shared/Config/Features.luau", "\tWindowHitSmooth = true,\n", "\tWindowHitSmooth = false,\n")
		patch("shared/Config/Features.luau", "\tWindowHitSmoothDev = true,\n", "\tWindowHitSmoothDev = false,\n")
	elseif VC_MODE == "mut_debit" then
		patch("shared/Net/Definitions.luau", "SmoothJitter = 2,", "SmoothJitter = 0.5,")
	elseif VC_MODE == "mut_place" then
		patch("shared/Config/Balance.luau", "RewindSeconds = 0.5,", "RewindSeconds = 0,")
	elseif VC_MODE == "mut_attente" then
		patch("shared/Config/Balance.luau", "HoldSeconds = 0.25,", "HoldSeconds = 0,")
	elseif VC_MODE == "mut_tard" then
		patch("client/Controllers/HitController.luau", "\telseif track and smooth() then\n", "\telseif false then\n")
	elseif VC_MODE == "mut_barre" then
		patch("client/Controllers/WindowController.luau", "\t\tsettle(windowId, (if before then before.hp else maxHp) - hp) -- Cantin 21/12\n", "")
	else
		assert(VC_MODE == "allume", "mode inconnu : " .. tostring(VC_MODE))
	end
	-- Place du joueur vue par le serveur : en retard sur le coup (SERVER_POS, tests.luau) ; seule lecture remplacée.
	local ws = SOURCES["server/Services/WindowService.luau"]
	local n, m
	ws, n = string.gsub(ws, "%(root :: BasePart%)%.Position", "SERVER_POS(root)")
	ws, m = string.gsub(ws, "local position = root%.Position", "local position = SERVER_POS(root)")
	assert(n >= 4 and m == 1, "lectures de la place du joueur : " .. n .. " et " .. m)
	SOURCES["server/Services/WindowService.luau"] = ws
	-- Effets de verre (creux, éclats) : pas le sujet et très lents hors Studio ; seul l'appel LocalHit est noté.
	SOURCES["client/Controllers/ShatterController.luau"] = [==[
local ShatterController = {}
function ShatterController.LocalHit() end
return ShatterController
]==]
	-- Le vrai module Net (débit, contrôle des arguments), à côté du faux qui porte les autres remotes.
	SOURCES["shared/Net/NetReal.luau"] = SOURCES["shared/Net/Net.luau"]
end
-- Remotes de Roblox, pour le vrai Net côté serveur.
for _, class in { "RemoteEvent", "UnreliableRemoteEvent" } do
	PROPS[class] = function()
		return { OnServerEvent = newSignal() }
	end
end
