--!nocheck
-- l828 (off) : Features.FallSafetyNet et FallSafetyNetDev = false (la source est réécrite avant le chargement), quel que soit
-- Config/ProductIds.IsDev du faux Roblox.
L828_ON = false
do
	local key = "shared/Config/Features.luau"
	local src = SOURCES[key]
	local n1, n2
	src, n1 = string.gsub(src, "\n\tFallSafetyNet = %a+,", "\n\tFallSafetyNet = false,")
	src, n2 = string.gsub(src, "\n\tFallSafetyNetDev = %a+,", "\n\tFallSafetyNetDev = false,")
	assert(n1 == 1 and n2 == 1, "interrupteurs introuvables dans Config/Features")
	SOURCES[key] = src
end
