--!nocheck
-- l828 (on) : Features.FallSafetyNet et FallSafetyNetDev = true (la source est réécrite avant le chargement), quel que soit
-- Config/ProductIds.IsDev du faux Roblox.
L828_ON = true
do
	local key = "shared/Config/Features.luau"
	local src = SOURCES[key]
	local n1, n2
	src, n1 = string.gsub(src, "\n\tFallSafetyNet = %a+,", "\n\tFallSafetyNet = true,")
	src, n2 = string.gsub(src, "\n\tFallSafetyNetDev = %a+,", "\n\tFallSafetyNetDev = true,")
	assert(n1 == 1 and n2 == 1, "interrupteurs introuvables dans Config/Features")
	SOURCES[key] = src
end
