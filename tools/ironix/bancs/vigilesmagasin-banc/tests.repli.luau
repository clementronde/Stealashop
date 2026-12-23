-- Repli d'une zone sans vigile livré (L-1019) : findTemplate, extraite du vrai GuardService (collée au-dessus de ce fichier).
local n, bad = 0, 0
local function check(ok: boolean, label: string)
	n += 1
	if not ok then
		bad += 1
		print("ÉCHEC " .. label)
	end
end
local function avec(livres: { string }, zone: number): string
	table.clear(LIVRES)
	for _, nom in livres do
		LIVRES[nom] = nom
	end
	return tostring(findTemplate(zone))
end
check(avec({ "Guard_Z6", "Guard_Z7" }, 7) == "Guard_Z7", "P1 zone 7 livrée : son vigile")
check(avec({ "Guard_Z1", "Guard_Z5", "Guard_Z6" }, 7) == "Guard_Z6", "P2 zone 7 sans vigile : celui de la zone 6")
check(avec({ "Guard_Z1", "Guard_Z6" }, 9) == "Guard_Z6", "P3 zone 9 : la plus proche avant elle")
check(avec({ "Guard_Z6", "Guard" }, 7) == "Guard", "P4 le vigile commun passe avant, comme aujourd'hui")
check(avec({ "Guard_Z8" }, 7) == "nil", "P5 jamais celui d'une zone d'après")
check(avec({}, 3) == "nil", "P6 rien de livré : le personnage de secours, comme avant")
print(`banc repli : {n} vérification(s), {bad} échec(s)`)
