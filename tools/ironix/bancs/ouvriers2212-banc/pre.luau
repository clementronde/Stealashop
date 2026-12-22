-- ouvriers2212 : après pre599.luau. Contexte de la PROD, posé quelle que soit la valeur du fichier ; WindowRepairWorkers
-- coupé seulement dans les scénarios « …coupe ».
local function setOu(name, value)
	local key = "shared/Config/Features.luau"
	local source, count = string.gsub(SOURCES[key], "\n\t" .. name .. " = %a+,", "\n\t" .. name .. " = " .. tostring(value) .. ",")
	assert(count == 1, "interrupteur introuvable : " .. name)
	SOURCES[key] = source
end
for _, name in { "GuardAlert", "StoreStealth", "StoreNoLateEntry", "GuardThroughShutter", "GuardReturnThroughShutter", "NpcWindowRegen", "StoreReentryFree", "NpcCatchRepair" } do
	setOu(name, true)
end
setOu("WindowRepairWorkers", not string.find(A193_SCENARIO, "coupe"))
setOu("WindowRepairWorkersDev", not string.find(A193_SCENARIO, "coupe"))
