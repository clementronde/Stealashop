-- Banc nuitouverte, partie « tuto » (voir run.sh) : vrai TutorialService, joueur automatique du banc dixminutes qui ne suit que la
-- consigne. OUVERTE : attribut NightStreetOpen posé (ce que fait NightCycleService allumé). La référence est la même partie sans nuit.
Workspace:SetAttribute("NightStreetOpen", if OUVERTE then true else nil)
print(`== T. compte neuf, première nuit pendant le premier vol (rue {if OUVERTE then "ouverte" else "fermée"})`)
local DUREE = 480
local function nuitHint(f)
	return f.hint == "Night" or f.hint == "NightClosed" or f.hint == "NightTrain" or f.key == "NightTrain"
end
local function jalons(T)
	return {
		porte = quand(T, function(f) return f.carry end),
		expose = quand(T, function(f) return f.step >= 6 end),
		fini = quand(T, function(f) return f.t > 60 and f.step == 0 end),
	}
end
local ref = partie("sans nuit", { duree = DUREE })
local R = jalons(ref.trames)
check(R.porte ~= nil and R.porte < 90 and R.expose ~= nil and R.fini ~= nil, `T1 référence sans nuit : premier objet à {R.porte} s, exposé à {R.expose} s, tuto fini à {R.fini} s`)
local consignes, retard, bloque, rentre = 0, 0, 0, 0
local cas = 0
-- La nuit tombe 30 s après l'alerte : ici de 1 s à la fin du premier vol, puis pendant la suite du tuto.
local departs = {}
for tombe = 1, math.ceil(R.porte) + 12, 2 do table.insert(departs, tombe - 30) end
for tombe = 60, 260, 40 do table.insert(departs, tombe - 30) end
for _, a in departs do
	cas += 1
	-- Alerte avant l'arrivée du joueur : la phase est déjà là quand il arrive.
	local j = partie("nuit" .. a, { duree = DUREE, alerte = math.max(a, 0), debut = if a < 0 then function() FIN_ALERTE = heure() + 30 + a setPhase("Warning") end else nil, nuit = 120 })
	local J = jalons(j.trames)
	if quand(j.trames, nuitHint) then consignes += 1 end
	if J.porte == nil or J.expose == nil or J.fini == nil then bloque += 1
	else retard = math.max(retard, J.porte - R.porte, J.expose - R.expose, J.fini - R.fini) end
end
if OUVERTE then
	check(consignes == 0, `T2 {cas} nuits : jamais « rentre chez toi », « la rue rouvre dans », ni tapis à la place du vol ({consignes})`)
	check(bloque == 0, `T3 {cas} nuits : premier objet volé, exposé, tuto fini ({bloque} bloquées)`)
	check(retard <= 3, `T4 aucune étape n'arrive plus tard que sans nuit (pire retard {retard} s)`)
else
	check(consignes > 0, `T2 coupé : les consignes de nuit sont là, comme avant ({consignes} parties sur {cas})`)
	check(retard > 30 or bloque > 0, `T3 coupé : la nuit d'avant retarde le débutant (pire retard {retard} s, {bloque} bloquées)`)
end
if VERBOSE then print(`  pire retard {retard} s, bloquées {bloque}, consignes de nuit {consignes} sur {cas}`) end
summary()
