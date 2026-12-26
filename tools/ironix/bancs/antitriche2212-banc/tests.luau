--!nocheck
-- antitriche2212 : attentes écrites en littéraux. Vitesses (studs/s) : 196 = la plus haute du couloir (70 × 2 × 1,4), 40 =
-- zone safe et magasins, 34 = voleur dans la zone safe, 245 = 196 + 25 % (aucun joueur n'y va : au-dessus du plafond).
-- Régressions attrapées : objet rangé sans avoir fait le trajet (S1), position invalide qui fait taire le contrôle (S2), action
-- acceptée n'importe où pendant la fenêtre du tapis (S5) ; et surtout un joueur honnête refusé ou sanctionné.
local SEEDS = PARTIES or 250
local ON = MODE == "on"
do
	local text = SOURCES["shared/Config/Features.luau"]
	-- 26/12 (Cantin) : la valeur PROD suit l'essai T-912 (allumée sur la version de sortie) ; le banc ne juge que la présence et le DEV.
	check(string.find(text, "\n\tAntiCheat2212 = ", 1, true) ~= nil and string.find(text, "\n\tAntiCheat2212Dev = true,", 1, true) ~= nil,
		"R0 interrupteur présent, allumé dans le DEV")
end
setSwitch("AntiCheat2212", ON)
setSwitch("AntiCheat2212Dev", ON)
local KEY = "server/Services/AntiCheatService.luau"
if MUTANT == "excuse-tout" then
	patch(KEY, "limit = walkable(track, speed, start, now) + excused", "limit = if excused > 0 then math.huge else walkable(track, speed, start, now)")
elseif MUTANT == "excuse-rien" then
	patch(KEY, "limit = walkable(track, speed, start, now) + excused", "limit = walkable(track, speed, start, now)")
elseif MUTANT == "sans-somme" then
	patch(KEY, "distance = math.max(distance, track.Budget - sample.Budget)", "")
elseif MUTANT == "sans-fini" then
	patch(KEY, "if strict and not isFiniteVector(position) then", "if false then")
elseif MUTANT == "sans-fenetre" then
	patch(KEY, "if strict and last ~= nil and not plausible(player, track, position, speed, now) then", "if false then")
elseif MUTANT == "sans-poussee" then
	patch(KEY, "Push = if seconds > 0 then math.min(seconds * AntiCheat.PushSpeedMax + AntiCheat.PushSlack, AntiCheat.PushReachMax) else 0", "Push = 0")
elseif MUTANT == "sans-suite" then
	patch(KEY, "for i = j, first, -1 do", "for i = j, j do")
elseif MUTANT == "sans-fige" then
	patch(KEY, "track.Stale = frozen", "")
elseif MUTANT == "sans-attente" then
	patch(KEY, "	if early then", "	if false then")
elseif MUTANT == "depart-libre" then
	patch(KEY, "if not fine then", "if false then")
elseif MUTANT == "arret-libre" then
	patch(KEY, "math.max(track.Stale, AntiCheat.IdleStaleMax)", "AntiCheat.StaleMax")
elseif MUTANT == "attente-longue" then
	patch(KEY, "threshold, now, now - AntiCheat.StaleMax)", "threshold, now)")
elseif MUTANT == "attente-mobile" then
	patch(KEY, "and flat(last - latest).Magnitude < STILL", "")
end
local Service = loadModule(KEY)
Service.Init()
local starts = {}
local verifyCarry = realVerifyCarry(Service, starts)

local function strikes(p) return Service.GetStrikes(p) end
local function carry(p) -- la prise d'un objet de magasin PNJ, comme UnboxService (OnCarryStarted)
	CARRYING[p] = true
	starts[p] = { Payload = p, From = p.root.Position, At = now() }
end
local function stow(p) return verifyCarry(p, p) end
local function speedTo(p, v) p.humanoid.WalkSpeed = v end
local function runX(factor) -- avance sur X à la vitesse du client
	return function(p, dt) p.client += vec(p.walk * (factor or 1) * dt, 0, 0) end
end
local function runTo(p, x) -- court jusqu'à x (vu par le client), au plus 60 s
	local t = now()
	while p.client.X < x - 0.5 and now() - t < 60 do
		run(p, 1 / 60, function(q, dt) q.client = vec(math.min(q.client.X + q.walk * dt, x), q.client.Y, q.client.Z) end)
	end
end
local G = 3 -- hauteur de la racine au sol

---------------------------------------------------------------------------------------------------
-- Trajets honnêtes : jamais une détection, jamais un refus au rangement, l'objet toujours porté.
---------------------------------------------------------------------------------------------------
local NETS = {
	{ name = "bon réseau", lag = 0.03 },
	{ name = "300 ms", lag = 0.3 },
	{ name = "300 ms, trou de 1 s", lag = 0.3, holeFor = 1 },
	{ name = "300 ms, trou de 2 s", lag = 0.3, holeFor = 2 },
}
local HONEST = {
	{ "course à 196 du fond du couloir", 4, function(p)
		carry(p)
		runTo(p, 1300)
	end },
	{ "magasin à 40, couloir à 196, arrivée à 40 et rangement 3 s plus tard", 4.5, function(p)
		speedTo(p, 40)
		run(p, 2.5, runX())
		carry(p)
		run(p, 1, runX())
		speedTo(p, 196)
		runTo(p, 1250)
		speedTo(p, 40)
		run(p, 3, runX())
	end },
	{ "bonus de vitesse (196) fini avant la fin, reste à 120", 4.5, function(p)
		carry(p)
		run(p, 5, runX())
		speedTo(p, 120)
		run(p, 3, runX())
	end },
	{ "coup de batte : recul de 0,15 s à 40", 4, function(p)
		carry(p)
		run(p, 1, runX())
		serverMove(Service, p, 0.15, "recul")
		run(p, 0.15 + p.net.lag, function(q, dt) q.client += vec(40 * dt, 0, 0) end)
		runTo(p, 900)
	end },
	{ "ragdoll de 2 s sur 100 studs, relevé, reprise", 4, function(p)
		carry(p)
		run(p, 1, runX())
		serverMove(Service, p, 2.5, "ragdoll")
		own(p, true)
		speedTo(p, 0)
		run(p, 0.5, function(q, dt) q.state.position += vec(200 * dt, 0, 0) end)
		run(p, 1.5)
		serverMove(Service, p, 0, "relevé", p.root.Position + vec(0, 1, 0))
		own(p, false)
		speedTo(p, 196)
		run(p, 0.2 + p.net.lag)
		runTo(p, 800)
	end },
	{ "projection de 100 studs juste avant l'arrivée", 4, function(p)
		speedTo(p, 34)
		run(p, 2.5)
		carry(p)
		run(p, 1, runX())
		serverMove(Service, p, 1.9, "projection")
		own(p, true)
		run(p, 0.5, function(q, dt) q.state.position += vec(200 * dt, 0, 0) end)
		run(p, 0.2)
	end },
	{ "capture (ragdoll long de 300 studs sans plafond), étourdi, retour à pied", 4, function(p)
		run(p, 1, runX())
		serverMove(Service, p, 8.5, "capture")
		own(p, true)
		speedTo(p, 0)
		run(p, 3, function(q, dt) q.state.position += vec(100 * dt, 0, 0) end)
		run(p, 1)
		serverMove(Service, p, 0, "relevé", p.root.Position)
		own(p, false)
		run(p, 1)
		speedTo(p, 196)
		run(p, p.net.lag)
		carry(p)
		runTo(p, 1200)
	end },
	{ "saut de l'étage : 30 studs de chute en courant", 4, function(p)
		p.client = vec(p.client.X, G, 0)
		carry(p)
		GROUND = function(at) return if at.X > 100 and at.X < 200 then 30 else 0 end
		run(p, 10, function(q, dt)
			local x = q.client.X + q.walk * dt
			local floor = if x > 100 and x < 200 then 30 + G else G
			q.fall = if q.client.Y > floor then (q.fall or 0) + 196 * dt else 0
			q.client = vec(math.min(x, 1100), if q.client.Y > floor then math.max(q.client.Y - q.fall * dt, floor) else floor, 0)
		end)
		GROUND = function() return 0 end
	end },
	{ "ressorts : sauts de 10,8 studs en courant", 4, function(p)
		carry(p)
		run(p, 6, function(q, dt)
			local t = (now() * 1000 % 660) / 1000 -- 0,66 s par saut
			q.client = vec(q.client.X + q.walk * dt, G + 65 * t - 98.1 * t * t, 0)
		end)
	end },
	{ "téléporté à sa base (1 200 studs) pendant qu'il court", 4, function(p)
		run(p, 1, runX())
		serverMove(Service, p, 0, "base", vec(1500, G, 0))
		run(p, 4, runX())
		carry(p)
		run(p, 2, runX())
	end },
	{ "téléporté à sa base avec l'objet sur lui", 4, function(p)
		carry(p)
		run(p, 1, runX())
		serverMove(Service, p, 0, "base", vec(1500, G, 0))
		run(p, 2, runX())
	end },
	{ "deux téléportations coup sur coup (0,1 s)", 4, function(p)
		carry(p)
		run(p, 1, runX())
		serverMove(Service, p, 0, "sortie", vec(700, G, 0))
		run(p, 0.1)
		serverMove(Service, p, 0, "base", vec(2400, G, 0))
		run(p, 4)
	end },
	{ "deux téléportations, la réponse du client arrive 1,5 s après la fin de la fenêtre", 4, function(p)
		run(p, 0.5)
		local frozen = p.client
		serverMove(Service, p, 0, "sortie", vec(3000, G, 0))
		serverMove(Service, p, 0, "base", vec(6500, G, 0))
		run(p, 4, function(q) q.client = frozen end) -- la réplication de la map le retient au départ
		p.client = vec(6500, G, 0)
		run(p, 1)
	end },
	{ "téléporté, réseau arrêté pendant toute la fenêtre, encore vu au départ après elle", 4, function(p)
		run(p, 0.5)
		local frozen = p.client
		serverMove(Service, p, 0, "base", vec(1500, G, 0))
		run(p, p.net.lag, function(q) q.client = frozen end)
		p.net = { lag = p.net.lag, holeAt = now() - p.t0 - p.net.lag, holeFor = 2.3 }
		run(p, 2.5, function(q) if q.client.X < 1500 then q.client = frozen end end)
		run(p, 2)
	end },
	{ "réapparition, puis pose sur sa parcelle", 4, function(p)
		run(p, 1, runX())
		p.humanoid.Died:Fire()
		run(p, 3)
		spawnCharacter(p, vec(-300, G, 0), 40)
		run(p, 0.05)
		serverMove(Service, p, 0, "parcelle", vec(60, G, 80))
		run(p, 4)
		speedTo(p, 196)
		run(p, 1)
		carry(p)
		run(p, 4, runX())
	end },
	{ "tapis : posé, court dessus, descend, repart", 4, function(p)
		speedTo(p, 40)
		run(p, 2)
		serverMove(Service, p, 0, "tapis", p.root.Position + vec(5, 1, 0))
		speedTo(p, 0)
		run(p, 3)
		speedTo(p, 40)
		run(p, 3, runX())
		speedTo(p, 196)
		carry(p)
		run(p, 3, runX())
	end },
	{ "monte sur le tapis et en descend tout de suite, à 196", 4, function(p)
		serverMove(Service, p, 0, "tapis", p.root.Position + vec(5, 1, 0))
		run(p, 1.2 + p.net.lag, runX())
	end },
	{ "sorti du magasin (12 studs) pendant le portage", 4, function(p)
		carry(p)
		run(p, 0.5)
		serverMove(Service, p, 0, "sortie du magasin", p.root.Position + vec(-12, 0, 0))
		run(p, p.net.lag)
		runTo(p, 1000)
	end },
	{ "serveur figé 2 s en pleine course", 4, function(p)
		carry(p)
		run(p, 1, runX())
		p.frozenUntil = now() + 2
		runTo(p, 1000)
	end },
	{ "une seule image à position invalide pendant la course", 4, function(p)
		carry(p)
		run(p, 2, runX())
		p.raw = vec(0 / 0, 0 / 0, 0 / 0)
		run(p, 0.05, runX())
		p.raw = nil
		runTo(p, 900)
	end },
}
local before, cases = 0, 0 -- `before` : refusés à tort interrupteur coupé
for _, case in HONEST do
	for _, net in NETS do
		for _, fps in { 60, 20 } do
			for _, holeAt in if net.holeFor then { 3.2, 4.5, 6 } else { 0 } do
				cases += 1
				local p = newPlayer(vec(0, G, 0), 196, { lag = net.lag, holeAt = holeAt, holeFor = net.holeFor }, fps)
				run(p, case[2] - 1)
				local returned = anomalyCount()
				local ok, err = pcall(case[3], p)
				-- L'arrivée : ses dernières positions finissent de parvenir au serveur ; chaque essai de rangement doit passer.
				local refused = 0
				for _ = 1, 8 do
					if not stow(p) then refused += 1 end
					run(p, 0.1)
				end
				run(p, 2.5)
				local fine = ok and strikes(p) == 0 and anomalyCount() == returned and refused == 0
				local label = `H {case[1]} ({net.name}{if net.holeFor then ` à {holeAt} s` else ""}, serveur {fps} i/s) : {strikes(p)} détection, {refused} refus{if ok then "" else " ERREUR " .. tostring(err)} {if fine then "" else LOG[#LOG]}`
				if ON then
					check(fine, label)
				elseif not fine then
					before += 1
					check(ok, label)
					print("  coupé, refusé à tort comme avant : " .. string.sub(label, 1, 200))
				end
				CARRYING[p] = nil
				leave(p)
			end
		end
	end
end
-- Positions livrées par paquets pendant toute la course, après un arrêt (cas L3b et L4a du banc a36) : un paquet toutes
-- les 0,5 à 2 s, puis à intervalles irréguliers (0,1 à 2 s, graines fixes).
if ON then
	local plans = {}
	for _, every in { 0.5, 0.9, 1.2, 1.7, 2 } do
		table.insert(plans, { name = `{every} s`, make = function() return function() return every end end })
	end
	for seed = 1, 12 do
		table.insert(plans, { name = `0,1 à 2 s (graine {seed})`, make = function()
			local n = seed
			return function()
				n = n * 16807 % 2147483647
				return 0.1 + 1.9 * (n % 1000) / 1000
			end
		end })
	end
	for _, plan in plans do
		for _, fps in { 60, 20 } do
			for _, walk in { 40, 70, 196 } do
				local p = newPlayer(vec(0, G, 0), walk, { lag = 0.1, batch = plan.make() }, fps)
				run(p, 5)
				carry(p)
				run(p, 20, runX())
				run(p, 2.5)
				check(stow(p) and strikes(p) == 0 and CARRYING[p] == true, `H2 course à {walk}, un paquet toutes les {plan.name}, serveur {fps} i/s : {strikes(p)} détection`)
				leave(p)
			end
		end
	end
end
check(cases >= 200, `H0 {cases} trajets honnêtes joués`)
if not ON then
	-- Relevé sur le code d'avant (commit d46fdecb, même banc) : 54 trajets honnêtes (sur les 320 joués) y étaient déjà refusés. Coupé = comme avant.
	check(before == 54, `H1 coupé : {before} trajets honnêtes refusés à tort, comme avant le 22/12 (54)`)
end

-- Parties au hasard : suites de déplacements du serveur, poussées, ragdolls, changements de vitesse et un trou du réseau, avec
-- un essai de rangement chaque seconde. Graines fixes.
if ON then
	for seed = 1, SEEDS do
		local rng = { s = seed }
		local function pick(a, b) -- générateur de Park et Miller
			rng.s = (rng.s * 48271) % 2147483647
			return a + (b - a) * (rng.s / 2147483647)
		end
		for _ = 1, 5 do pick(0, 1) end
		local p = newPlayer(vec(0, G, 0), 196, { lag = pick(0.02, 0.3), holeAt = pick(3, 12), holeFor = pick(0.3, 2) }, if seed % 2 == 0 then 20 else 60)
		run(p, 3)
		carry(p)
		local returned, refused, trace = anomalyCount(), 0, {}
		for _ = 1, 9 do
			local kind = math.floor(pick(0, 6))
			table.insert(trace, tostring(kind))
			if kind == 0 then
				speedTo(p, ({ 40, 120, 196 })[math.floor(pick(1, 3.99))])
			elseif kind == 1 then
				serverMove(Service, p, 0, "pose", vec(pick(-1500, 1500), G, pick(-200, 200)))
			elseif kind == 2 then
				serverMove(Service, p, 0.15, "recul")
				run(p, 0.15 + p.net.lag, function(q, dt) q.client += vec(40 * dt, 0, 0) end)
			elseif kind == 3 then
				serverMove(Service, p, 2.5, "ragdoll")
				own(p, true)
				run(p, 0.5, function(q, dt) q.state.position += vec(0, 0, 200 * dt) end)
				run(p, pick(0.1, 1.5))
				serverMove(Service, p, 0, "relevé", p.root.Position + vec(0, 1, 0))
				own(p, false)
			elseif kind == 4 then
				run(p, pick(0.1, 2)) -- immobile
			end
			local direction = if pick(0, 1) < 0.7 then 1 else -1
			run(p, pick(0.2, 1.5), runX(direction))
			if not stow(p) then refused += 1 end
		end
		run(p, 3)
		check(strikes(p) == 0 and refused == 0 and anomalyCount() == returned,
			`A partie au hasard {seed} ({table.concat(trace)}) : {strikes(p)} détection, {refused} refus {if strikes(p) + refused > 0 then LOG[#LOG] else ""}`)
		leave(p)
	end
end

---------------------------------------------------------------------------------------------------
-- Trajets impossibles. Allumé : refusé. Coupé : le résultat d'avant (la preuve que le trou existait).
---------------------------------------------------------------------------------------------------
local function fresh(at, walk)
	local p = newPlayer(at or vec(0, G, 0), walk or 40, { lag = 0.05 }, 60)
	run(p, 4)
	return p
end
local function jump(p, to) p.client = to end

do -- S1 : 5 s après la prise, le serveur le déplace de 12 studs, puis il se retrouve 1 000 studs plus loin
	local p = fresh()
	carry(p)
	run(p, 1)
	serverMove(Service, p, 0, "sortie du magasin", vec(12, G, 0))
	run(p, 0.5)
	jump(p, vec(1012, G, 0))
	run(p, 0.6)
	check(stow(p) == not ON, "S1a rangement après un petit déplacement du serveur et 1 000 studs jamais parcourus")
	run(p, 3)
	check((strikes(p) > 0) == ON, `S1b le saut fait dans la fenêtre est vu à sa fin ({strikes(p)} détection)`)
	leave(p)
end
do -- S1 : même chose avec une poussée ; 1 000 studs restent trop loin pour elle
	local p = fresh()
	carry(p)
	run(p, 1)
	serverMove(Service, p, 0.15, "recul")
	run(p, 0.3)
	jump(p, vec(1000, G, 0))
	run(p, 0.6)
	check(stow(p) == not ON, "S1c rangement après une poussée et 1 000 studs jamais parcourus")
	leave(p)
end
do -- S1 : petit déplacement du serveur, puis trop vite sans jamais dépasser un seuil isolé (245 studs en 2,5 s à 40)
	local p = fresh()
	carry(p)
	run(p, 0.1)
	serverMove(Service, p, 0, "sortie du magasin", vec(12, G, 0))
	run(p, 1.4, function(q, dt) q.client = vec(math.min(q.client.X + 80 * dt, 125), G, 0) end)
	run(p, 0.4)
	jump(p, p.client + vec(60, 0, 0))
	run(p, 0.3)
	jump(p, p.client + vec(60, 0, 0))
	run(p, 0.2)
	check(strikes(p) == 0, "S1d0 aucun seuil isolé dépassé avant le rangement")
	local passed = stow(p)
	check(passed == not ON, `S1d rangement à 245 studs en 2,4 s à 40, dont 12 par le serveur : {passed}`)
	leave(p)
end
do -- S1 : la part du serveur se compte depuis une place permise (ici, vu à 5 000 studs entre deux contrôles)
	local p = fresh()
	carry(p)
	run(p, 0.1)
	p.state.position = vec(5000, G, 0)
	serverMove(Service, p, 0, "sortie du magasin", vec(12, G, 0))
	run(p, 1.4, function(q, dt) q.client = vec(math.min(q.client.X + 80 * dt, 125), G, 0) end)
	run(p, 0.4)
	jump(p, p.client + vec(60, 0, 0))
	run(p, 0.3)
	jump(p, p.client + vec(60, 0, 0))
	run(p, 0.2)
	check(stow(p) == not ON, "S1e départ hors de toute place permise : sa distance n'est pas excusée")
	leave(p)
end
do -- S2 : position invalide, puis loin
	local nan = 0 / 0
	for _, bad in { { "pas un nombre", vec(nan, G, nan) }, { "infinie", vec(math.huge, G, 0) }, { "hauteur invalide", vec(0, nan, 0) } } do
		local p = fresh()
		carry(p)
		run(p, 0.5)
		p.raw = bad[2]
		run(p, 0.6)
		if ON then
			check(not Service.Verify(p) and strikes(p) == 0 and CARRYING[p] == true, `S2a {bad[1]} : action refusée, rien retiré, aucune détection`)
		end
		p.raw = nil
		jump(p, vec(1000, G, 0))
		run(p, 0.6)
		if bad[1] == "pas un nombre" then
			check((strikes(p) > 0) == ON, `S2b {bad[1]}, puis 1 000 studs plus loin : {strikes(p)} détection`)
		elseif ON then
			check(strikes(p) > 0, `S2b {bad[1]}, puis 1 000 studs plus loin : vu`)
		end
		leave(p)
	end
	if ON then
		local p = fresh()
		carry(p)
		run(p, 1, runX())
		local x = p.state.position.X
		p.raw = vec(nan, nan, nan)
		run(p, 1.7)
		p.raw = nil
		run(p, 0.5)
		check(p.state.position.X == p.state.position.X and math.abs(p.state.position.X - x) < 15, "S2c position invalide qui dure : remis près de sa dernière place valide")
		check(strikes(p) == 0 and CARRYING[p] == true, "S2d sans détection, objet gardé")
		run(p, 3, runX())
		check(stow(p) and strikes(p) == 0, "S2e puis le jeu reprend normalement")
		leave(p)
	end
end
do -- S5 : fenêtre du tapis
	local p = fresh()
	serverMove(Service, p, 0, "tapis", vec(5, G + 1, 0))
	run(p, 0.3)
	jump(p, vec(800, G, 0))
	run(p, 0.4)
	check(Service.Verify(p) == not ON, "S5a action à 800 studs du tapis pendant sa fenêtre")
	check(strikes(p) == 0, "S5b aucune sanction pendant la fenêtre")
	run(p, 2.5)
	check((strikes(p) > 0) == ON, `S5c fenêtre finie, resté à 800 studs : {strikes(p)} détection`)
	leave(p)
end
do -- S5 : resté sur le tapis, la fenêtre finie, le contrôle est de retour dans les deux passes
	local p = fresh()
	serverMove(Service, p, 0, "tapis", vec(5, G + 1, 0))
	run(p, 2.5)
	jump(p, vec(800, G, 0))
	run(p, 0.5)
	check(strikes(p) > 0, "S5d saut après la fin de la fenêtre : vu (comme avant)")
	leave(p)
end
-- Les tolérances du réseau ne couvrent pas un saut (banc a36 du 22/12, interrupteur allumé : V1d, M1a).
do -- immobile 5 s en portant un objet, puis 190 studs d'un coup à 40 : vu, comme avant
	local p = fresh()
	carry(p)
	run(p, 5)
	jump(p, vec(190, G, 0))
	run(p, 0.5)
	check(strikes(p) == 1 and CARRYING[p] ~= true, `T3 saut de 190 studs après un arrêt : vu tout de suite ({strikes(p)})`)
	leave(p)
end
do -- déplacé par le serveur, il l'a reçu ; 4 s plus tard il se retrouve au départ : vu, comme avant
	local p = fresh()
	serverMove(Service, p, 0, "sortie", vec(600, G, 0))
	run(p, 4)
	jump(p, vec(0, G, 0))
	run(p, 0.5)
	check(strikes(p) == 1, `T4 retour au départ 4 s après un déplacement du serveur : vu ({strikes(p)})`)
	leave(p)
end
do -- pareil, mais il a marché depuis : il avait donc bien reçu le déplacement
	local p = fresh()
	serverMove(Service, p, 0, "sortie", vec(600, G, 0))
	run(p, 1.5)
	run(p, 0.7, runX())
	jump(p, vec(0, G, 0))
	run(p, 0.4)
	check(strikes(p) == 1, `T5 retour au départ après avoir marché : vu ({strikes(p)})`)
	leave(p)
end
do -- immobile à l'arrivée, retour au départ 2 s après : peut être le réseau ; aucune action permise, puis vu s'il y reste
	local p = fresh()
	carry(p)
	serverMove(Service, p, 0, "sortie", vec(600, G, 0))
	run(p, 2)
	jump(p, vec(0, G, 0))
	run(p, 0.4)
	check(CARRYING[p] ~= true or not stow(p), "T6a retour au départ 2 s après, sans avoir bougé : rien n'est rangé")
	run(p, 1.5)
	check(strikes(p) == 1, `T6b toujours au départ 3,9 s après : vu ({strikes(p)})`)
	leave(p)
end
do -- Le contrôle de toujours, sans déplacement du serveur
	local p = fresh()
	carry(p)
	run(p, 0.5)
	jump(p, vec(700, G, 0))
	run(p, 0.5)
	check(strikes(p) > 0 and CARRYING[p] ~= true, "T1 téléport simple : détection, objet rendu (comme avant)")
	leave(p)
	p = fresh()
	carry(p)
	run(p, 4, runX(3))
	check(strikes(p) > 0, "T2 course à trois fois sa vitesse : détection (comme avant)")
	leave(p)
end
resume()
