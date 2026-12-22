
-- Partie « fuite » de debut2212 : après rampe-zone2.luau (fuite, walkOf). Départs mesurés en jeu le 21/12 : 66 à 99 studs, 1 à 3 s
-- avant que le vigile suive la loi. { écart, sortie }.
local checks, fails = 0, 0
local function check(ok, quoi)
	checks += 1
	if not ok then fails += 1 print("ÉCHEC : " .. quoi) elseif VERBOSE then print("ok : " .. quoi) end
end
check(zone.SpeedRequired == 3000, `panneau 3 000 (vu {zone.SpeedRequired})`)
local DEPARTS = { { 66, 1 }, { 66, 2 }, { 90, 1 }, { 90, 2 }, { 99, 3 } }
for _, d in DEPARTS do
	for _, v in { 3000, 3300, 5000, 15000 } do
		local fin, ecart = fuite(v, d[1], d[2])
		check(fin == "safe" and ecart >= 15, `Speed {v}, vigile à {d[1]} studs, {d[2]} s : zone safe avec 15 studs ou plus ({fin} {math.floor(ecart)})`)
	end
end
-- Sous le panneau, vigile proche : attrapé, et d'autant plus tôt que la Speed est basse.
for _, d in { { 66, 1 }, { 90, 1 } } do
	local avant = math.huge
	for _, v in { 420, 1000, 1500, 2000, 2500, 2700 } do
		local fin, reste = fuite(v, d[1], d[2])
		check(fin == "pris" and reste < avant, `Speed {v}, vigile à {d[1]} studs, {d[2]} s : attrapé, plus près de la zone safe que la Speed d'en dessous ({fin} {math.floor(reste)})`)
		avant = reste
	end
end
for _, d in { { 66, 2 }, { 90, 2 } } do
	for _, v in { 420, 1500 } do -- 420 : la plainte de L-979 ; 1 500 : la moitié du panneau
		local fin = fuite(v, d[1], d[2])
		check(fin == "pris", `Speed {v}, vigile à {d[1]} studs, {d[2]} s : attrapé ({fin})`)
	end
end
-- Une hésitation de 0,3 s au panneau ne coûte pas la fuite.
local fin = fuite(3000, 90, 2, { S = 0.3, Fin = math.huge })
check(fin == "safe", `au panneau, 0,3 s d'arrêt : zone safe ({fin})`)
print(`{checks} vérification(s), {fails} échec(s)`)
