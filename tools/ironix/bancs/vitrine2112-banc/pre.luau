-- vitrine2112 : après pre599.luau. Contexte de la PROD d'aujourd'hui, quelle que soit la valeur du fichier (le jeu du banc
-- n'est pas DEV : seules les clés sans « Dev » jouent). NpcCatchRepair coupé seulement dans « capturecoupe ».
local function setVt(name, value)
	local key = "shared/Config/Features.luau"
	local source, count = string.gsub(SOURCES[key], "\n\t" .. name .. " = %a+,", "\n\t" .. name .. " = " .. tostring(value) .. ",")
	assert(count == 1, "interrupteur introuvable : " .. name)
	SOURCES[key] = source
end
for _, name in { "GuardAlert", "StoreStealth", "StoreNoLateEntry", "GuardThroughShutter", "GuardReturnThroughShutter", "NpcWindowRegen", "StoreReentryFree" } do
	setVt(name, true)
end
setVt("NpcCatchRepair", A193_SCENARIO ~= "capturecoupe")
-- 22/12 : avec WindowRepairWorkers, les ouvriers viennent à chaque réparation (banc ouvriers2212). Ici, la règle du 21/12 :
-- interrupteur coupé, attentes inchangées.
for _, name in { "WindowRepairWorkers", "WindowRepairWorkersDev" } do
	if string.find(SOURCES["shared/Config/Features.luau"], "\n\t" .. name .. " = ") then
		setVt(name, false)
	end
end
