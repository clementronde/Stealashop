--!nocheck
-- easeoff : StoreSpeedCap et CorridorSpeedScale allumés, StoreSpeedEase et StoreSpeedEaseDev coupés : saut net, comme avant.
SCENARIO_ON = false
do
	local key = "shared/Config/Features.luau"
	for _, name in { "StoreSpeedCap", "CorridorSpeedScale" } do
		local patched, count = string.gsub(SOURCES[key], name .. " = false", name .. " = true")
		assert(count == 1, "Features." .. name .. " introuvable")
		SOURCES[key] = patched
	end
	local patched, count = string.gsub(SOURCES[key], "StoreSpeedEaseDev = true", "StoreSpeedEaseDev = false")
	assert(count == 1, "Features.StoreSpeedEaseDev introuvable")
	assert(string.find(patched, "StoreSpeedEase = false", 1, true), "Features.StoreSpeedEase n'est pas coupé")
	SOURCES[key] = patched
end
