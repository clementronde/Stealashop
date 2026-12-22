
-- Partie « fuite3 » de debut2212 (Cantin 22/12, L-995 point 1) : zone 3 au panneau de 300 000, après rampe-zone2.luau (ZONE=3).
-- La rampe n'a pas changé : elle ne dépend que du rapport Speed / panneau. Mêmes départs que « fuite ».
local checks, fails = 0, 0
local function check(ok, quoi)
	checks += 1
	if not ok then fails += 1 print("ÉCHEC : " .. quoi) elseif VERBOSE then print("ok : " .. quoi) end
end
check(zone.SpeedRequired == 300000, `panneau 300 000 (vu {zone.SpeedRequired})`)
for _, d in { { 66, 1 }, { 66, 2 }, { 90, 1 }, { 90, 2 }, { 99, 3 } } do
	for _, v in { 300000, 330000, 1600000 } do
		local fin, ecart = fuite(v, d[1], d[2])
		check(fin == "safe" and ecart >= 25, `Speed {v}, vigile à {d[1]} studs, {d[2]} s : zone safe avec 25 studs ou plus ({fin} {math.floor(ecart)})`)
	end
	local fin = fuite(100000, d[1], d[2])
	check(d[2] == 3 or fin == "pris", `Speed 100 000 (le tiers du panneau), vigile à {d[1]} studs, {d[2]} s : attrapé ({fin})`)
end
local fin = fuite(150000, 90, 1)
check(fin == "pris", `la moitié du panneau, vigile proche : attrapé ({fin})`)
fin = fuite(300000, 90, 2, { S = 0.3, Fin = math.huge })
check(fin == "safe", `au panneau, 0,3 s d'arrêt : zone safe ({fin})`)
print(`{checks} vérification(s), {fails} échec(s)`)
