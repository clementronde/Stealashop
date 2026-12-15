-- Hors Studio le jeu DEV n'est pas reconnu : ProtoFidelityChase posé à la main, allumé ou coupé selon le scénario.
if PROTO_ON then
	SOURCES["shared/Config/Features.luau"] = string.gsub(SOURCES["shared/Config/Features.luau"], "\n\tProtoFidelityChase = false,", "\n\tProtoFidelityChase = true,")
end
