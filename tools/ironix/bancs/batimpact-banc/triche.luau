-- Banc batimpact, passe anti-triche (voir run.sh). Vrai AntiCheatService. L'envol rejoué comme BatService le fait : autorisation de 2,5 s à
-- l'accord ; immobile pendant l'attente (0,167 s au plus) et le pli (0,12 s) ; 20 studs/s à plat et 44,145 vers le haut, le
-- serveur tient le corps ; au sol jusqu'à 2 s ; relevé (autorisation de 0 s), puis il repart en courant.
local MODE, MUTANT = string.match(SCENARIO, "^triche%-([^:]+):?(.*)$")
MODE = MODE or "on"
setSwitch("AntiCheat2212", MODE == "on")
setSwitch("AntiCheat2212Dev", MODE == "on")
local Service = loadModule("server/Services/AntiCheatService.luau")
Service.Init()
local function launch(label, net, walk, wait, drop, twice, speed)
	speed = speed or 20
	GROUND = function(position) return if drop > 0 and position.Z < -4 then -drop else 0 end
	local p = newPlayer(vec(0, 3, 0), walk, net)
	-- Il courait quand il est touché.
	run(p, 1.5, function(q, dt) q.client += vec(0, 0, -q.walk * dt) end)
	p.client = vec(0, 3, 0)
	local z0 = p.client.Z
	Service.Allow(p, 0, "banc : départ")
	p.root.CFrame = p.root.CFrame
	p.state.position = vec(0, 3, z0)
	run(p, 1.5)
	local before = Service.GetStrikes(p)
	for _ = 1, if twice then 2 else 1 do
		local accept = now()
		p.humanoid.WalkSpeed = 0
		if MUTANT ~= "sansavis" then
			Service.Allow(p, 2.5, "banc : envol")
		end
		run(p, wait + 0.12)
		local from = p.state.position
		own(p, true)
		local flying = now()
		while now() - accept < 2 do
			local t = now() - flying
			local floor = (GROUND(p.state.position) or 0) + 3
			local y = from.Y + 44.145 * t - 98.1 * t * t
			p.state.position = vec(from.X, math.max(y, floor), from.Z - speed * math.min(t, 0.45))
			p.root.AssemblyLinearVelocity = vec(0, 0, if t < 0.45 then -speed else 0)
			run(p, 1 / 60)
		end
		check(math.abs(p.state.position.Z - from.Z + speed * 0.45) < 0.5, `{label} : {speed * 0.45} studs parcourus`)
		check(Service.Verify(p) == true, `{label} : rien à lui reprocher au relevé`)
		Service.Allow(p, 0, "banc : relevé")
		own(p, false)
		p.humanoid.WalkSpeed = walk
		run(p, 0.2)
	end
	run(p, 3, function(q, dt) q.client += vec(0, 0, -q.walk * dt) end)
	check(Service.Verify(p) == true and Service.GetStrikes(p) == before, `{label} : ni refus ni sanction ensuite ({Service.GetStrikes(p) - before})`)
	leave(p)
end
for _, net in { { name = "50 ms", lag = 0.05 }, { name = "300 ms", lag = 0.3 } } do
	for _, walk in { 30, 196 } do
		launch(`{net.name}, {walk} studs/s, au clic`, { lag = net.lag }, walk, 0.167, 0)
		launch(`{net.name}, {walk} studs/s, à l'Impact`, { lag = net.lag }, walk, 0, 0)
		launch(`{net.name}, {walk} studs/s, dans un trou de 40 studs`, { lag = net.lag }, walk, 0.167, 40)
		launch(`{net.name}, {walk} studs/s, deux fois de suite`, { lag = net.lag }, walk, 0.167, 0, true)
		-- L'envol du jeu fait 9 studs, que l'anti-triche laisserait passer même sans avis : dix fois plus loin, pour éprouver l'avis lui-même.
		launch(`{net.name}, {walk} studs/s, envol de 90 studs`, { lag = net.lag }, walk, 0.167, 0, false, 200)
	end
end
resume()
