CLIENT_LIST = { "ChaseController", "MusicController", "HeistController", "TheftAlertController", "AnimationController" }
-- Comme le banc a477 : StealMusic allumé dans le faux arbre (MUS_Heist au 1er coup sur la porte d'une boutique de joueur).
SOURCES["shared/Config/Features.luau"] = string.gsub(SOURCES["shared/Config/Features.luau"], "\n\tStealMusic = false,", "\n\tStealMusic = true,")
-- Hors Studio le jeu DEV n'est pas reconnu : ProtoFidelityChase posé à la main, allumé ou coupé selon le scénario.
-- 22/12 : vaut true partout depuis PROD = DEV (Cantin 17/12, f0cd3ef2).
do
	local source, n = string.gsub(SOURCES["shared/Config/Features.luau"], "\n\tProtoFidelityChase = %a+,", "\n\tProtoFidelityChase = " .. tostring(PROTO_ON) .. ",")
	assert(n == 1, "ProtoFidelityChase introuvable dans Features")
	SOURCES["shared/Config/Features.luau"] = source
end
SOURCES["shared/Anim/MarkerSounds.luau"] = string.gsub(SOURCES["shared/Anim/MarkerSounds.luau"], 'game:GetService%("Debris"%)', '{ AddItem = function() end }')
