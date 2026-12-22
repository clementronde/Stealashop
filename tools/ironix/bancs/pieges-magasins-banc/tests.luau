-- Scénarios du banc pieges-magasins. Attendus en littéraux : cycle du rayon de niveau 1 = 1,4 libre + 1 annonce + 2 allumé
-- (4,4 s) ; caméra de niveau 1 = ±50° en 9 s, vue 0,9 s ; corps R15 : racine à 3 studs du sol ; marche en magasin 40 studs/s.
local v3 = Vector3.new
local checks, fails = 0, 0
local function check(ok, what)
	checks += 1
	if not ok then fails += 1; print("ÉCHEC : " .. what) elseif VERBOSE then print("ok : " .. what) end
end
local function same(got, want, what) check(got == want, `{what} : attendu {want}, obtenu {got}`) end
local function near(got, want, what, eps) check(math.abs(got - want) <= (eps or 1e-6), `{what} : attendu {want}, obtenu {got}`) end
local BEAM = { "Laser_01", v3(0, 3, 0), v3(20, 6, 0.4) } -- rideau de 6 studs de haut, en travers

-- Entré assez longtemps avant `at` pour être armé, il va de `from` à `to` pendant le contrôle fait à l'heure `at`.
local function cross(at, from, to, options)
	options = options or {}
	local W = newWorld()
	local store = W.store(options.zone or 9, options.id or "RuneForge", { options.beam or BEAM })
	local p = W.join("A", options.ping)
	p.attrs.StealthStore = store.Name
	W.now = at - 5
	W.tick(0, p, from)
	W.now = at - 0.1
	W.tick(0, p, from)
	W.tick(0.1, p, to)
	return #W.chases, W, p, store
end
local IN, OUT = v3(0, 3, 2), v3(0, 3, -2)
local K = 4.4 * 100 -- cent cycles : l'heure 440 commence un cycle

-- 1. Rayon : allumé de 2,4 à 4,4 ; jugé 0,1 s en arrière, 0,15 s de tolérance à chaque bout : [2,65 ; 4,35].
same(cross(K + 1.0, IN, OUT), 0, "rayon éteint, on passe")
same(cross(K + 2.2, IN, OUT), 0, "rayon annoncé, on passe encore")
same(cross(K + 2.6, IN, OUT), 0, "rayon à peine allumé : toléré")
same(cross(K + 2.7, IN, OUT), 1, "rayon allumé : touché")
same(cross(K + 4.3, IN, OUT), 1, "rayon allumé, vers la fin : touché")
same(cross(K + 4.4, IN, OUT), 0, "rayon qui s'éteint : toléré")
-- Réseau : aller-retour de 0,4 s, la position a 0,3 s : allumé entre 2,85 et 4,55 pour le serveur.
same(cross(K + 2.8, IN, OUT, { ping = 0.4 }), 0, "ping 400 ms : son écran montrait encore le passage libre")
same(cross(K + 2.9, IN, OUT, { ping = 0.4 }), 1, "ping 400 ms : touché")
same(cross(K + 4.5, IN, OUT, { ping = 0.4 }), 1, "ping 400 ms : encore touché, il l'a traversé allumé")
same(cross(K + 2.95, IN, OUT, { ping = 5 }), 1, "ping énorme : retard plafonné à 0,35 s")
-- Bords : 20 studs de large, trajet balayé entre deux contrôles, saut par-dessus, déplacement par le jeu.
same(cross(K + 3, v3(9.9, 3, 2), v3(9.9, 3, -2)), 1, "au bord du rayon, dedans")
same(cross(K + 3, v3(10.1, 3, 2), v3(10.1, 3, -2)), 0, "au bord du rayon, dehors")
same(cross(K + 3, v3(0, 3, 2), v3(0, 3, 0.3)), 0, "arrêté juste avant")
same(cross(K + 3, v3(0, 3, 10), v3(0, 3, -10)), 0, "20 studs d'un coup : déplacé par le jeu, pas touché")
local LOW = { "Laser_01", v3(0, 1, 0), v3(20, 2, 0.4) } -- rayon bas, dessus à 2 studs
same(cross(K + 3, IN, OUT, { beam = LOW }), 1, "rayon bas, à pied : touché")
same(cross(K + 3, v3(0, 4.3, 2), v3(0, 4.3, -2), { beam = LOW }), 1, "rayon bas, saut trop court (pieds à 1,3)")
same(cross(K + 3, v3(0, 4.5, 2), v3(0, 4.5, -2), { beam = LOW }), 0, "rayon bas, sauté (pieds à 1,5 : 0,6 stud offert)")
local HIGH = { "Laser_01", v3(0, 7, 0), v3(20, 2, 0.4) } -- dessous à 6 studs
same(cross(K + 3, IN, OUT, { beam = HIGH }), 0, "rayon au-dessus de la tête")

-- 2. Alerte : le bon vigile, un seul départ, un message, puis plus rien pendant 12 s.
do
	local n, W, p, store = cross(K + 3, IN, OUT)
	same(n, 1, "un départ")
	check(W.chases[1][1] == p and W.chases[1][2] == store, "le joueur touché et son magasin")
	same(#W.notified, 1, "un message")
	same(W.notified[1][2], "The alarm woke the guard!", "texte")
	near(store:FindFirstChild("Laser_01", true).attrs.HazardHitAt, K + 3, "pièce marquée")
	same(#W.speeds, 0, "pas de ralentissement")
	W.chased[p] = nil -- le vigile abandonne tout de suite : le délai seul protège
	local z = -2
	while W.now < K + 3 + 11.85 do z = -z; W.tick(0.1, p, v3(0, 3, z)) end
	same(#W.chases, 1, "traversées répétées pendant 11,9 s : toujours une seule alerte")
	while W.now < K + 3 + 17 do z = -z; W.tick(0.1, p, v3(0, 3, z)) end
	same(#W.chases, 2, "ensuite, les pièges comptent de nouveau")
	check(W.chases[2][3] >= K + 3 + 12, "jamais avant 12 s")
end
do -- Vigile refusé (déjà sorti pour un autre) : pas de message qui mentirait.
	local W = newWorld(); W.chaseOk = false
	local p = W.join("A"); p.attrs.StealthStore = W.store(9, "RuneForge", { BEAM }).Name
	W.now = K - 2; W.tick(0, p, IN); W.now = K + 2.9; W.tick(0, p, IN); W.tick(0.1, p, OUT)
	same(#W.chases, 1, "vigile demandé"); same(#W.notified, 0, "refusé : aucun message")
end

-- 3. Rien ne compte tant qu'il est déjà puni, protégé ou invisible ; annoncé 1,5 s avant de compter de nouveau.
for _, case in {
	{ "poursuivi", function(W, p, on) W.chased[p] = on end },
	{ "poursuivi la nuit", function(W, p, on) W.night[p] = on end },
	{ "film d'ouverture", function(W, p, on) p.attrs.RevealProtected = if on then true else nil end },
	{ "potion", function(W, p, on) W.hidden[p] = on end },
	{ "boost Invisible", function(W, p, on) W.invisible[p] = on end },
	{ "vigiles endormis", function(W, p, on) W.asleep = on end },
	{ "mort", function(W, p, on) p.humanoid.Health = if on then 0 else 100 end },
} do
	local W = newWorld()
	local p = W.join("A"); p.attrs.StealthStore = W.store(9, "RuneForge", { BEAM }).Name
	case[2](W, p, true)
	W.now = K - 3; W.tick(0, p, IN); W.now = K + 2.9; W.tick(0, p, IN); W.tick(0.1, p, OUT)
	same(#W.chases, 0, case[1] .. " : pas d'alerte")
	same(p.attrs.HazardArmedAt, -1, case[1] .. " : pièges au repos chez lui")
	case[2](W, p, false)
	W.tick(0.1, p, OUT)
	near(p.attrs.HazardArmedAt, K + 3.1 + 1.5, case[1] .. " fini : annoncé 1,5 s", 1e-6)
	W.tick(0.1, p, IN)
	same(#W.chases, 0, case[1] .. " fini : pas encore compté")
end

-- 4. Entrée : 1,5 s d'annonce.
for _, case in { { 1.4, 0 }, { 1.6, 1 } } do
	local W = newWorld()
	local p = W.join("A"); p.attrs.StealthStore = W.store(9, "RuneForge", { BEAM }).Name
	W.now = K + 3.5 - case[1]; W.tick(0, p, IN)
	W.now = K + 3.4; W.tick(0, p, IN); W.tick(0.1, p, OUT)
	same(#W.chases, case[2], `rayon traversé {case[1]} s après l'entrée`)
end

-- 5. Caméra : cône de 20 × 20 studs, pointe sous la tête (0, 10, 0), vers −Z.
local EYE_AT, CONE = v3(0, 10, 0), v3(20, 0.2, 20)
do
	local rules = newWorld().config.Rules
	local rest = CFrame.new(0, 0.1, -10)
	local function seen(x, y, z) return rules.InCone(rest, CONE, v3(x, y, z), 3, 1) end
	same(seen(0, 3, -10), true, "dans l'axe"); same(seen(3.9, 3, -10), true, "au bord, dedans (5 de large, 1 offert)")
	same(seen(4.1, 3, -10), false, "au bord, dehors"); same(seen(-4.1, 3, -10), false, "au bord gauche, dehors")
	same(seen(0, 3, -18.9), true, "au bout, dedans"); same(seen(0, 3, -19.1), false, "au bout, dehors")
	same(seen(0, 3, 1), false, "derrière la caméra"); same(seen(0, 10, -10), true, "en saut : toujours vu")
	same(seen(0, 18, -10), false, "à l'étage")
	local turned = rules.ConeAt(rest, EYE_AT, math.rad(30))
	near(turned.Position.X, -5, "tourné de 30° : x"); near(turned.Position.Z, -8.660254, "tourné de 30° : z")
	near(rules.Yaw({ Camera = { SweepAngle = 40, Period = 9 } }, 1, 2.25), 0.6981317, "un quart de période : 40°")
end
-- Joueur qui reste dans l'axe du cône pendant `inside`, sort `outside`, etc. (durées en s).
local function followed(plan, options)
	options = options or {}
	local W = newWorld()
	W.walls = options.walls or {}
	local p = W.join("A", options.ping); p.attrs.StealthStore = W.store(8, "PetPalace", { { "Camera_01", EYE_AT, CONE } }).Name
	W.now = 900; W.tick(0, p, v3(0, 3, 5))
	W.now = 910
	local marks = {}
	for i, seconds in plan do
		for _ = 1, math.round(seconds * 10) do
			local at = W.now + 0.1 - 0.1 - (options.ping or 0) / 2 -- son écran
			local angle = 0.8726646 * math.sin(2 * math.pi * at / 9)
			W.tick(0.1, p, if i % 2 == 1 then v3(-10 * math.sin(angle), 3, -10 * math.cos(angle)) else v3(0, 3, 5))
			table.insert(marks, p.attrs.HazardSeenAt ~= nil)
		end
	end
	return #W.chases, marks, W
end
same(followed({ 0.9 }), 0, "vu 0,8 s (neuf contrôles) : rien")
same(followed({ 1.1 }), 1, "vu 1 s : alerte")
same(followed({ 5 }), 1, "vu longtemps : une seule alerte")
same(followed({ 0.7, 0.5, 0.7 }), 0, "sorti 0,5 s : le compte repart de zéro")
same(followed({ 0.7, 0.2, 0.4 }), 1, "sorti 0,2 s : le compte continue")
same(followed({ 5 }, { walls = { { v3(-20, 0, -6), v3(20, 9, -5) } } }), 0, "derrière un meuble : jamais vu")
same(followed({ 5 }, { walls = { { v3(-20, 0, -6), v3(20, 1, -5) } } }), 1, "meuble bas : vu par-dessus")
do
	local _, marks, W = followed({ 0.5, 1 })
	same(marks[1], true, "jauge montrée dès le premier contrôle"); same(marks[#marks], false, "jauge effacée")
	same(#W.notified, 0, "pas de message")
end

-- 6. Dalles : 6 × 6 studs, dessus à 0,4 ; 0,5 stud offert.
local function pad(kind, x, y)
	local W = newWorld()
	local store = W.store(7, "NineTailsShrine", { { kind, v3(0, 0.2, 0), v3(6, 0.4, 6) } })
	local p = W.join("A"); p.attrs.StealthStore = store.Name
	W.tick(0, p, v3(10, y, 0)); W.tick(2, p, v3(10, y, 0)); W.tick(0.1, p, v3(x, y, 0))
	return W, p, store
end
same(#pad("SlowPlate_01", 2.4, 3.4).speeds, 1, "bord de la dalle, dedans"); same(#pad("SlowPlate_01", 2.6, 3.4).speeds, 0, "bord de la dalle, dehors")
same(#pad("SlowPlate_01", 0, 3.9).speeds, 1, "pieds au ras"); same(#pad("SlowPlate_01", 0, 4.1).speeds, 0, "sautée")
do
	local W, p = pad("SlowPlate_01", 0, 3.4)
	local start = W.now
	same(W.speeds[1][2], "StoreHazard", "clé"); same(W.speeds[1][3], 0.6, "marche × 0,6"); same(#W.chases, 0, "aucun vigile")
	for _ = 1, 37 do W.tick(0.1, p, v3(0, 3.4, 0)) end
	same(#W.speeds, 2, "ralenti une fois, rendu une fois, resté dessus 3,7 s")
	same(W.speeds[2][3], nil, "vitesse rendue"); near(W.speeds[2][4] - start, 1.2, "après 1,2 s", 0.101)
end
do
	local W, p = pad("SlowPlate_01", 0, 3.4)
	p.attrs.StealthStore = nil; W.tick(0.1)
	same(#W.speeds, 2, "sorti du magasin : vitesse rendue tout de suite"); same(p.attrs.HazardArmedAt, nil, "attributs retirés")
end
same(#pad("NoisePlate_01", 0, 3.4).chases, 1, "dalle bruyante : vigile réveillé"); same(#pad("NoisePlate_01", 0, 3.4).speeds, 0, "sans ralentissement")

-- 7. Zones 1 à 6, magasin sans pièce, pièce d'une autre famille, hors magasin : rien du tout.
local ALL = { BEAM, { "Camera_01", EYE_AT, CONE }, { "SlowPlate_01", v3(0, 0.2, 0), v3(20, 0.4, 20) }, { "NoisePlate_01", v3(0, 0.2, -2), v3(20, 0.4, 20) } }
local function silent(zone, id, pieces, what)
	local W = newWorld()
	local store = W.store(zone, id, pieces)
	local p = W.join("A"); p.attrs.StealthStore = store.Name
	for i = 1, 200 do W.tick(0.1, p, v3(0, 3, if i % 2 == 0 then 2 else -2)) end
	check(#W.chases == 0 and #W.speeds == 0 and #W.notified == 0 and W.rays == 0, what .. " : aucun effet")
	same(p.writes, 0, what .. " : aucun attribut"); same(W.asked, 1, what .. " : magasin lu une fois en 20 s")
end
for zone = 1, 6 do silent(zone, "RuneForge", ALL, `zone {zone} avec toutes les pièces`) end
silent(9, "RuneForge", nil, "zone 9 sans dossier Hazards"); silent(7, "ShogunsArmory", { BEAM }, "rayon posé dans un magasin à dalles"); silent(9, "Inconnu", ALL, "magasin sans plan")
do
	local W = newWorld(); W.store(9, "RuneForge", ALL); local p = W.join("A")
	for i = 1, 100 do W.tick(0.1, p, v3(0, 3, if i % 2 == 0 then 2 else -2)) end
	check(#W.chases == 0 and p.writes == 0 and W.asked == nil and W.rays == 0, "personne dedans : rien n'est calculé")
end

-- 8. Interrupteur, avec la vraie boucle Start.
local function run(W, seconds)
	local thread = coroutine.create(W.service.Start)
	local _, wait = assert(coroutine.resume(thread))
	local stop = W.now + seconds
	return function(duringStep)
		while W.now < stop do
			W.now += wait
			if duringStep then duringStep() end
			_, wait = assert(coroutine.resume(thread))
		end
		stop = W.now + seconds
	end
end
for _, case in { { { prod = false, dev = false }, false }, { { prod = false, dev = true }, true }, { { prod = false, dev = true, isDev = false }, false }, { { prod = true, dev = false, isDev = false }, true } } do
	local W = newWorld(case[1])
	local p = W.join("A"); p.attrs.StealthStore = W.store(9, "RuneForge", { BEAM }).Name
	local z = 2
	run(W, 20)(function() z = -z; p.root.Position = v3(0, 3, z) end)
	same(#W.chases > 0, case[2], `interrupteur X={case[1].prod} XDev={case[1].dev} DEV={case[1].isDev ~= false}`)
	if not case[2] then check(p.writes == 0 and W.asked == nil, "coupé : rien n'est lu ni écrit"); same(W.sleeping[#W.sleeping], 1, "coupé : une lecture par seconde") end
end
do -- Coupé pendant un ralentissement : tout est rendu.
	local W = newWorld()
	local p = W.join("A"); p.attrs.StealthStore = W.store(7, "NineTailsShrine", { { "SlowPlate_01", v3(0, 0.2, 0), v3(6, 0.4, 6) } }).Name
	local go = run(W, 1.8); go()
	same(#W.speeds, 1, "ralenti")
	W.features.StoreHazardsDev = false; go()
	same(#W.speeds, 2, "coupé : vitesse rendue"); same(W.speeds[2][3], nil, "vitesse d'origine"); same(p.attrs.HazardArmedAt, nil, "coupé : attributs retirés")
end
for _, line in { "\n\tStoreHazards = false,\n", "\n\tStoreHazardsDev = false,\n" } do check(string.find(SOURCES["shared/Config/Features"], line, 1, true) ~= nil, "livré éteint partout") end
for _, line in { "\n\t\tStoreHazards = true,", "\n\t\tStoreHazardsDev = true,\n" } do check(string.find(SOURCES["shared/Config/LiveFeatures"], line, 1, true) ~= nil, "rallumable sans republier") end

-- 9. Réglages : danger annoncé, répartition, une alerte à la fois.
do
	local c = newWorld().config
	for i, level in c.Levels do
		check(level.Laser.Warn >= 0.8 and level.Camera.SeenTime >= 0.8, `niveau {i} : au moins 0,8 s d'annonce`)
		check(level.Laser.Off + level.Laser.Warn >= 1.8, `niveau {i} : au moins 1,8 s pour passer`)
	end
	check(c.AnnounceTime >= 0.8 and c.AlertCooldown > 10 and c.Look.BeamWarnRate < 3, "annonce à l'entrée, délai après alerte, battement lent")
	local count, mixed = 0, {}
	for id, plan in c.Stores do count += 1; if #plan.Families > 1 then table.insert(mixed, id) end end
	table.sort(mixed)
	same(count, 12, "12 magasins (zones 7 à 12)"); same(table.concat(mixed, " "), "CoralPalace PearlVault", "familles mélangées en zone 12 seulement")
end

-- 10. Client : ce qui est montré est ce que le serveur contrôle ; repos dès que ça ne compte pas.
do
	local me = node("Player", "Moi")
	me.Character = node("Model", "Moi"); local root = me.Character:add(node("Part", "HumanoidRootPart", { Position = v3(0, 3, 40) }))
	local W = newWorld({ client = true, localPlayer = me })
	local store = W.store(12, "CoralPalace", { BEAM, { "Camera_01", EYE_AT, CONE } })
	local z6 = W.store(6, "RuneForge", ALL)
	local beam, cone, head = store:FindFirstChild("Beam", true), store:FindFirstChild("Cone", true), store:FindFirstChild("Head", true)
	W.controller.Refresh(); check(W.render ~= nil, "proche : montré")
	-- niveau 3 : 1 libre, 0,8 annonce, 2,4 allumé (4,2 s) ; caméra ±40° en 8 s, vue 0,8 s.
	local function at(t) W.now = t; W.render() end
	at(4200.5); same(beam.Transparency, 1, "libre : rien"); at(4201.05); check(beam.Transparency < 1 and beam.Transparency > 0.5, "annonce : pâle")
	same(store:FindFirstChild("Laser_01", true):FindFirstChild("WarnSound").plays, 1, "son d'annonce, une fois"); at(4201.2)
	same(store:FindFirstChild("Laser_01", true):FindFirstChild("WarnSound").plays, 1, "pas répété"); at(4202); same(beam.Transparency, 0.1, "allumé : net")
	at(8002); near(cone.CFrame.Position.X, -6.427876, "cône tourné de 40°", 1e-5); near(cone.Transparency, 0.7, "cône pâle")
	me.attrs.HazardSeenAt = W.now - 0.4; at(W.now); near(cone.Transparency, 0.475, "vu la moitié du temps : cône à mi-chemin", 1e-6)
	me.attrs.HazardSeenAt = nil
	me.attrs.StealthStore, me.attrs.HazardArmedAt = store.Name, -1
	at(4202); same(beam.Transparency, 1, "poursuivi : rayon au repos"); same(cone.Transparency, 1, "poursuivi : cône caché")
	me.attrs.HazardArmedAt = 4203; at(4202); same(beam.Transparency, 0.1, "compte dans 1 s : montré avant")
	me.attrs.HazardArmedAt = 4210; at(4202); same(beam.Transparency, 1, "après un déclenchement : repos")
	store:FindFirstChild("Laser_01", true).attrs.HazardHitAt = 4202; at(4202); same(store:FindFirstChild("Laser_01", true):FindFirstChild("HitSound").plays, 1, "son du déclenchement")
	same(z6:FindFirstChild("Head", true).moves, nil, "zone 6 : jamais touchée")
	root.Position = v3(0, 3, 500); W.controller.Refresh()
	same(W.render, nil, "loin : plus aucun travail par image"); near(cone.CFrame.Position.X, 0, "loin : cône à sa pose"); near(head.CFrame.R[1][3], 0, "loin : tête droite"); same(beam.Transparency, 1, "loin : rayon caché")
	root.Position = v3(0, 3, 0); W.features.StoreHazardsDev = false; local moves = head.moves; W.controller.Refresh()
	check(W.render == nil and head.moves == moves, "coupé : rien n'est touché")
end

-- 11. Temps de vol, vrai service, entrée à 120 moments répartis sur le cycle. Porte en z = 0, colis en z = −60, 40 studs/s,
-- maintien 1 s (Légendaire). `prudent` : attend devant le piège ; sinon : fonce. Trajet et maintien seuls : 1,5 + 1 = 2,5 s.
local function heist(zone, id, pieces, careful, phase)
	local W = newWorld()
	local store = W.store(zone, id, pieces)
	local rules, level = W.config.Rules, W.config.Levels[W.config.Stores[id].Level]
	local p = W.join("A"); p.attrs.StealthStore = store.Name
	W.now = 3000 + phase; W.tick(0, p, v3(0, 3, 20)); W.now += 1.4; W.tick(0.1, p, v3(0, 3, 0)) -- armé : 1,5 s à regarder, sans compter
	local start, z, x, held = W.now, 0, 0, 0
	-- Ce que ce joueur voit : le prochain pas de 4 studs est-il sûr ?
	local function safe()
		for _, piece in pieces do
			local family, _, number = rules.Family(piece[1])
			if family == "Laser" and z > piece[2].Z and z - 4 <= piece[2].Z + 1 then
				if rules.Laser(level, number, W.now + 0.1) ~= "Off" then return false end
			elseif family == "Camera" and z > -40 and z - 4 <= -40 then -- sort du couvert : il lui faut 0,5 s de marche + 1 s
				for k = 2, 17 do
					local cone = rules.ConeAt(CFrame.new(piece[2].X, 0.1, piece[2].Z - piece[3].Z / 2), piece[2], rules.Yaw(level, number, W.now + k / 10))
					if k >= 5 and rules.InCone(cone, piece[3], v3(0, 3, -60), 3, 0) then return false end
				end
			end
		end
		return true
	end
	while held < 0.999 do
		if W.now - start > 60 then return 60, #W.chases, #W.speeds end
		local speed = 4
		local slow = W.speeds[#W.speeds]
		if slow and slow[3] then speed = 2.4 end
		if z <= -60 then
			held += 0.1
		elseif not careful then
			z = math.max(z - speed, -60)
		elseif safe() then
			-- contourne une dalle de 6 studs centrée sur l'axe : 4 studs de côté, pris sur l'avance de ce pas
			local want = 0
			for _, piece in pieces do
				if rules.Family(piece[1]) == "Plate" and math.abs(z - 4 - piece[2].Z) < 7 then want = 4 end
			end
			local side = math.clamp(want - x, -2.4, 2.4)
			x += side
			z = math.max(z - math.sqrt(16 - side * side), -60)
		end
		W.tick(0.1, p, v3(x, 3, z))
	end
	return W.now - start, #W.chases, math.ceil(#W.speeds / 2)
end
local function laser(n, z) return { `Laser_0{n}`, v3(0, 3, z), v3(30, 6, 0.4) } end
local WATCH = { "Camera_01", v3(0, 12, -46), v3(28, 0.2, 22) } -- pointe à 14 studs du colis, cône tourné vers lui
local LAYOUTS = {
	{ "sans piège", 9, "RuneForge", {} },
	{ "7 dalles lentes x2", 7, "NineTailsShrine", { { "SlowPlate_01", v3(0, 0.2, -20), v3(6, 0.4, 6) }, { "SlowPlate_02", v3(0, 0.2, -42), v3(6, 0.4, 6) } } },
	{ "7 dalles bruyantes x2", 7, "ShogunsArmory", { { "NoisePlate_01", v3(0, 0.2, -20), v3(6, 0.4, 6) }, { "NoisePlate_02", v3(0, 0.2, -42), v3(6, 0.4, 6) } } },
	{ "8 caméra x1", 8, "PetPalace", { WATCH } },
	{ "9 rayon x1", 9, "RuneForge", { laser(1, -30) } },
	{ "10 caméra x1", 10, "TombTreasures", { WATCH } },
	{ "11 rayons x2", 11, "DragonsRoost", { laser(1, -20), laser(2, -40) } },
	{ "11 caméra x1", 11, "RoyalArmory", { WATCH } },
	{ "12 rayons x2 + dalle", 12, "PearlVault", { laser(1, -16), { "NoisePlate_01", v3(0, 0.2, -28), v3(6, 0.4, 6) }, laser(2, -42) } },
	{ "12 caméra + rayon", 12, "CoralPalace", { laser(1, -20), WATCH } },
}
local N = 120
for _, layout in if RAPIDE then {} else LAYOUTS do
	local out = {}
	for _, careful in { false, true } do
		local total, worst, alerts, slows = 0, 0, 0, 0
		for i = 0, N - 1 do
			local t, a, s = heist(layout[2], layout[3], layout[4], careful, i * 45 / N)
			total += t; worst = math.max(worst, t); alerts += math.min(a, 1); slows += s
		end
		table.insert(out, { total / N, worst, alerts / N, slows / N })
	end
	local rush, care = out[1], out[2]
	print(string.format("MESURE %-24s fonce : %.2f s, alerté %3.0f %%, ralenti %.1f fois | prudent : %.2f s (pire %.1f), alerté %3.0f %%, ralenti %.1f fois",
		layout[1], rush[1], rush[3] * 100, rush[4], care[1], care[2], care[3] * 100, care[4]))
	if #layout[4] == 0 then
		near(rush[1], 2.5, "sans piège : 2,5 s", 0.11); same(rush[3], 0, "sans piège : jamais alerté"); near(care[1], 2.5, "sans piège, prudent : pareil", 0.11)
	else
		check(rush[3] >= 0.25 or rush[4] >= 1, layout[1] .. " : foncer ne suffit plus")
		check(care[3] == 0 and care[4] == 0, layout[1] .. " : un joueur prudent passe toujours")
		check(care[1] - 2.5 <= 5 and care[2] <= 12, layout[1] .. " : l'attente reste courte")
	end
end
print(`banc pieges-magasins : {checks} vérification(s), {fails} échec(s)`)
