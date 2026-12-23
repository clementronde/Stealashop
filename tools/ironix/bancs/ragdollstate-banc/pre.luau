-- Banc ragdollstate : après pre518.luau. Le jeu du banc n'est pas DEV : les interrupteurs PROD du scénario sont allumés
-- ici (sous sortie-lot1-banc/coupe.sh, ils sont d'abord remis à leur valeur de main d'avant la sortie) : ragdoll de capture
-- (GuardCatchRagdoll, V2 : CatchThrowV2), PvP libre à la batte (BatFreePvP), et RagdollStateFix sauf « …off ».
local function softPatchRS(key, from, to)
	local source = SOURCES[key]
	if source == nil then
		return
	end
	SOURCES[key] = (string.gsub(source, from, to))
end
local FEATURES_RS = "shared/Config/Features.luau"
for _, name in { "GuardCatchRagdoll", "CatchThrowV2", "BatFreePvP" } do
	softPatchRS(FEATURES_RS, "\t" .. name .. " = false,", "\t" .. name .. " = true,")
end
-- 22/12 : vaut true partout depuis PROD = DEV (Cantin 17/12, f0cd3ef2) : posé dans tous les scénarios.
softPatchRS(FEATURES_RS, "\tRagdollStateFix = %a+,", "\tRagdollStateFix = " .. tostring(string.find(A193_SCENARIO, "off", 1, true) == nil) .. ",")
