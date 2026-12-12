--!nocheck
-- l795 (matchoff) : Features.GuardStoreSpeedMatch et GuardStoreSpeedMatchDev = false (la source est réécrite avant le chargement),
-- quel que soit Config/ProductIds.IsDev du faux Roblox ; StoreSpeedCap allumé dans les deux passes (la règle du 09/12).
L795_ON = false
do
	local key = "shared/Config/Features.luau"
	local src = SOURCES[key]
	local n1, n2, n3
	src, n1 = string.gsub(src, "\n\tGuardStoreSpeedMatch = %a+,", "\n\tGuardStoreSpeedMatch = false,")
	src, n2 = string.gsub(src, "\n\tGuardStoreSpeedMatchDev = %a+,", "\n\tGuardStoreSpeedMatchDev = false,")
	src, n3 = string.gsub(src, "\n\tStoreSpeedCap = %a+,", "\n\tStoreSpeedCap = true,")
	assert(n1 == 1 and n2 == 1 and n3 == 1, "interrupteurs introuvables dans Config/Features")
	SOURCES[key] = src
end
-- Vigile de zone 1 du harnais à 13,4 studs/s (échelle 1, poursuite d avant a153) : vitesse des magasins (et de la zone
-- safe) posée à 10 pour que la limite morde sur le vrai vigile (X3).
do
	local key = "shared/Config/Balance.luau"
	local src, n = string.gsub(SOURCES[key], "\n\t\tWalkSpeed = 20 %* REAL_SPEED_SCALE,", "\n\t\tWalkSpeed = 10,")
	assert(n == 1, "Balance.SafeZoneSpeed.WalkSpeed introuvable")
	SOURCES[key] = src
end
