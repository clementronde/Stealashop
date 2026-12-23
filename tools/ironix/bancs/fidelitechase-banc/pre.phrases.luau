-- Hors Studio le jeu DEV n'est pas reconnu : ProtoFidelityChase posé à la main, allumé ou coupé selon le scénario.
-- 22/12 : vaut true partout depuis PROD = DEV (Cantin 17/12, f0cd3ef2).
do
	local source, n = string.gsub(SOURCES["shared/Config/Features.luau"], "\n\tProtoFidelityChase = %a+,", "\n\tProtoFidelityChase = " .. tostring(PROTO_ON) .. ",")
	assert(n == 1, "ProtoFidelityChase introuvable dans Features")
	SOURCES["shared/Config/Features.luau"] = source
end
