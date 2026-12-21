---------------------------------------------------------------- banc vitrecoups (Cantin, 21/12, Features.WindowHitSmooth)
-- Vrais HitController et WindowController (client), Net, RateLimiter, WindowService (serveur). Entre les
-- deux : une latence, une gigue et des paquets retenus (dans l'ordre, comme un RemoteEvent fiable), et la place du joueur
-- qui arrive au serveur PIPE s après un coup envoyé au même instant. Attentes en littéraux.
local ON = VC_MODE ~= "coupe"
local A = "STORE_Z1_Superette"
local PIPE = 0.05
local places = {} -- { t, position } du joueur chez lui, une par image

function SERVER_POS(root)
	if LOCAL.Character == nil or root ~= LOCAL.Character:FindFirstChild("HumanoidRootPart") then
		return root.Position
	end
	local wanted = now() - LATENCY - PIPE
	for i = #places, 1, -1 do
		if places[i].t <= wanted then
			return places[i].p
		end
	end
	return if places[1] then places[1].p else root.Position
end

local function main()
	print("== Banc vitrecoups, mode " .. VC_MODE)
	local function known(inst, key, value)
		rawget(inst, "_known")[key] = true
		if rawget(inst, "_props")[key] == nil then
			rawget(inst, "_props")[key] = value
		end
	end
	for _, gui in ReplicatedStorage.Assets.UI:GetDescendants() do
		if gui:IsA("BillboardGui") then
			known(gui, "SizeOffset", Vector2.new(0, 0))
		end
	end
	local cam = Workspace.CurrentCamera
	known(cam, "ViewportSize", Vector2.new(1280, 720))
	known(cam, "WorldToViewportPoint", function()
		return Vector3.new(640, 360, 10), true
	end)

	-- Boutique d'un autre joueur, à l'écart : sa porte (Plot_1).
	local plot = new("Model", { Name = "PLOT_Test" })
	plot.WorldPivot = CFrame.new(-140, 0, 20)
	new("Part", { Name = "Window", Size = Vector3.new(6, 7, 0.4), CFrame = CFrame.new(-140, 4, 20) }, plot)
	plot:SetAttribute("PlotIndex", 1)
	plot:SetAttribute("OwnerUserId", 2)
	plot.Parent = Workspace.Map
	addTag(plot, "PlayerPlot")

	-- HitWindow passe par le vrai Net du serveur : arrivée → OnServerEvent → débit → WindowService.
	local realNet = requireModule(MODULES["shared/Net/NetReal.luau"], "server")
	local violations = {}
	realNet.OnViolation = function(_, name, reason)
		table.insert(violations, { t = now(), name = name, reason = reason })
	end
	FAKE_NET.Server.HitWindow = realNet.Server.HitWindow
	local remote = ReplicatedStorage:FindFirstChild("Remotes"):FindFirstChild("HitWindow")
	local JITTER, STALL_EVERY, STALL = 0, 0, 0
	local rng = 7
	local function random()
		rng = (rng * 16807) % 2147483647
		return rng / 2147483647
	end
	local lastArrival, sent = 0, {}
	FAKE_NET.Client.HitWindow.Fire = function(_, id)
		table.insert(sent, { t = now(), id = id })
		local extra = JITTER * random()
		if STALL_EVERY > 0 and #sent % STALL_EVERY == 0 then
			extra += STALL
		end
		local arrival = math.max(lastArrival, now() + LATENCY + extra)
		lastArrival = arrival
		taskLib.delay(arrival - now(), function()
			remote.OnServerEvent:Fire(LOCAL, id)
		end)
	end

	local WS = requireModule(MODULES["server/Services/WindowService.luau"], "server")
	WS.Init()
	taskLib.spawn(WS.Start)
	local WC = requireModule(MODULES["client/Controllers/WindowController.luau"], "client")
	local SC = requireModule(MODULES["client/Controllers/ShatterController.luau"], "client")
	local HC = requireModule(MODULES["client/Controllers/HitController.luau"], "client")
	local AC = requireModule(MODULES["client/Controllers/AnimationController.luau"], "client")
	-- Chaque lecture déclenche son marqueur Impact à 0,133 s, sauf si elle repart avant (comme en jeu).
	ANIM.NoTrack = false
	local play = AC.PlayPlayer
	local playing = 0
	AC.PlayPlayer = function(name)
		local track = play(name)
		playing += 1
		local mine = playing
		taskLib.delay(0.133, function()
			if playing == mine and track then
				track:FireMarker("Impact")
			end
		end)
		return track
	end
	WC.Init()
	taskLib.spawn(WC.Start)
	taskLib.spawn(HC.Start)

	local root = LOCAL.Character.HumanoidRootPart
	local velocity = Vector3.new(0, 0, 0)
	local perFrame = nil
	HEARTBEAT:Connect(function(dt)
		if velocity.Magnitude > 0 then
			root.CFrame = CFrame.new(root.Position + velocity * dt) * (root.CFrame - root.Position)
		end
		table.insert(places, { t = now(), p = root.Position })
		if #places > 200 then
			table.remove(places, 1)
		end
		if perFrame then
			perFrame()
		end
	end)
	rawget(LOCAL.Character.Humanoid, "_props").MoveDirection = Vector3.new(0, 0, 0)
	local tool = new("Tool", { Name = "Poings" })
	tool:SetAttribute("ToolId", "Fists")
	tool.Parent = LOCAL.Character
	step(0.5)

	local impacts = {} -- retours de verre joués chez le joueur
	local realLocalHit = SC.LocalHit
	SC.LocalHit = function(id, point, track)
		table.insert(impacts, id)
		return realLocalHit(id, point, track)
	end
	local function counted(id, since)
		local n = 0
		for _, e in FAKE_REMOTES.WindowHit.sent do
			if e.to == LOCAL and e.args[1] == id and e.args[3] == LOCAL and e.t >= since then
				n += 1
			end
		end
		return n
	end
	local FACE = CFrame.Angles(0, math.pi, 0) -- regard vers +Z, la vitre A
	-- Attend sans frapper que la vitre soit de nouveau pleine et que les verrous de débit soient rendus.
	local function rest(position)
		velocity = Vector3.new(0, 0, 0)
		root.CFrame = CFrame.new(position) * FACE
		WS.Rebuild(A)
		step(9)
	end
	-- Clics réguliers pendant `seconds` à `cps` clics par seconde.
	local function clicks(seconds, cps)
		local every = 1 / cps
		local t0 = now()
		local nextAt = t0
		while now() - t0 < seconds - 1e-6 do
			if now() >= nextAt - 1e-6 then
				nextAt += every
				tool.Activated:Fire()
			end
			step(1 / 60)
		end
	end

	print("\n== 1. Devant la vitre, clics rapides : coups envoyés et coups comptés")
	DAMAGE[LOCAL] = 0.01
	local lostTotal, sentTotal = 0, 0
	for _, latency in { 0, 0.05, 0.1, 0.15, 0.25 } do
		for _, net in { { "régulier", 0, 0, 0 }, { "gigue 60 ms", 0.06, 0, 0 }, { "gigue 60 ms + paquet retenu 250 ms", 0.06, 9, 0.25 } } do
			LATENCY, JITTER, STALL_EVERY, STALL = latency, net[2], net[3], net[4]
			rest(Vector3.new(-3, 3, 15))
			local t = now()
			local before = #sent
			clicks(6, 7)
			step(1)
			local s, c = #sent - before, counted(A, t)
			sentTotal += s
			lostTotal += s - c
			print(string.format("       %3d ms, %s : %d envoyés, %d comptés, %d perdus", latency * 1000, net[1], s, c, s - c))
			check(s >= 28 and s <= 31, "5 coups par seconde partent du client")
			if ON then
				check(c == s, "aucun coup perdu")
			elseif net[4] == 0 and net[2] == 0 then
				check(c == s, "réseau parfait : aucun coup perdu avant non plus")
			end
		end
	end
	print(string.format("       TOTAL : %d perdus sur %d", lostTotal, sentTotal))
	if not ON then
		check(lostTotal >= 10, "coupé : le défaut est bien là (coups perdus par le débit)")
	end

	print("\n== 2. En courant : impact vu chez le joueur, coup compté par le serveur")
	-- Départ à `gap` studs de la vitre (z = 19,8), course à `speed` ; un clic après `delay` s.
	local seen, kept = 0, 0
	local function run(label, start, v, latency)
		LATENCY, JITTER, STALL_EVERY = latency, 0, 0
		rest(start)
		velocity = v
		step(2 / 60)
		local t = now()
		local nSent, nImpact = #sent, #impacts
		tool.Activated:Fire()
		step(0.25)
		velocity = Vector3.new(0, 0, 0)
		step(1)
		local r = { sent = #sent - nSent, impact = #impacts - nImpact, count = counted(A, t) }
		seen += r.impact
		kept += r.count
		print(string.format("       %s, %d ms : impact %d, compté %d", label, latency * 1000, r.impact, r.count))
		return r
	end
	for _, latency in { 0, 0.1, 0.25 } do
		for _, speed in { 32, 70, 100 } do
			local r = run("s'éloigne à " .. speed, Vector3.new(-3, 3, 17), Vector3.new(0, 0, -speed), latency)
			check(r.impact == 1 and r.count <= 1, "impact joué, un coup au plus")
			if ON then
				check(r.count == 1, "coup vu en s'éloignant : compté")
			end
		end
		for _, speed in { 32, 60 } do
			-- Trop loin au clic (plus de 8 studs), à portée à l'impact.
			local r = run("arrive à " .. speed, Vector3.new(-3, 3, 19.8 - 9.5 - speed * 2 / 60), Vector3.new(0, 0, speed), latency)
			if ON then
				check(r.impact == 1 and r.count == 1, "vitrine atteinte pendant le geste : impact joué et compté")
			else
				check(r.impact == 0 and r.count == 0, "coupé : coup dans le vide, comme avant")
			end
		end
	end
	if not ON then
		check(seen - kept >= 3, "coupé : le défaut est bien là (impacts vus, coups refusés)")
	end

	-- Entrée par le côté, très vite : à portée chez lui à l'impact, encore loin pour le serveur.
	LATENCY = 0.1
	rest(Vector3.new(-3, 3, -60))
	velocity = Vector3.new(0, 0, 140)
	while root.Position.Z < 19.8 - 7.9 do
		step(1 / 60)
	end
	do
		-- À cet instant, le coup part : la place vue à son arrivée date de PIPE s (7 studs de retard à 140 studs/s).
		local t = now()
		FAKE_NET.Client.HitWindow:Fire(A)
		step(1 / 60)
		velocity = Vector3.new(0, 0, 0)
		step(1)
		check(counted(A, t) == (if ON then 1 else 0), if ON then "place en retard sur le coup : gardé, puis compté" else "coupé : refusé « trop loin », comme avant")
	end

	print("\n== 3. Client menteur : rien à gagner")
	LATENCY, JITTER, STALL_EVERY = 0.05, 0, 0
	rest(Vector3.new(-3, 3, 15))
	local t = now()
	for _ = 1, 60 * 7 do
		remote.OnServerEvent:Fire(LOCAL, A)
		step(1 / 60)
	end
	local flood = counted(A, t)
	check(flood <= (if ON then 38 else 36) and flood >= 35, "60 envois par seconde pendant 7 s : " .. flood .. " comptés (5 par seconde, 2 d'avance en plus au plus)")
	rest(Vector3.new(-3, 3, -40))
	t = now()
	for _ = 1, 60 do
		remote.OnServerEvent:Fire(LOCAL, A)
		step(1 / 60)
	end
	step(1)
	check(counted(A, t) == 0, "jamais venu à portée : aucun coup")
	rest(Vector3.new(-3, 3, 15))
	root.CFrame = CFrame.new(-3, 3, -40) * FACE
	step(0.05 + PIPE + 0.6)
	t = now()
	remote.OnServerEvent:Fire(LOCAL, A)
	step(1)
	check(counted(A, t) == 0, "parti depuis 0,6 s : aucun coup")
	remote.OnServerEvent:Fire(LOCAL, A, true)
	step(1)
	check(counted(A, t) == 0 and violations[#violations].reason == "ArgCount", "argument en trop (« déjà gardé ») : refusé par Net")
	LOCAL.Character.HumanoidRootPart.CFrame = CFrame.new(-3, 3, 15) * FACE
	step(0.3)
	rawget(LOCAL.Character.Humanoid, "_props").Health = 0
	t = now()
	remote.OnServerEvent:Fire(LOCAL, A)
	step(0.5)
	check(counted(A, t) == 0, "mort : aucun coup")
	rawget(LOCAL.Character.Humanoid, "_props").Health = 100

	print("\n== 4. Porte d'une boutique : trois coups arrivés ensemble après un paquet retenu")
	root.CFrame = CFrame.new(-140, 3, 15) * FACE
	step(4)
	t = now()
	for _ = 1, 3 do
		remote.OnServerEvent:Fire(LOCAL, "Plot_1")
	end
	step(0.5)
	check(counted("Plot_1", t) == (if ON then 3 else 1), if ON then "les 3 coups comptés" else "coupé : 1 seul compté, comme avant")

	print("\n== 5. Barre de PV : baisse à l'impact, rejoint le serveur, ne remonte pas")
	-- Vitrine de la zone 2, un vingtième de ses PV par coup. Réparation : 3 % par seconde, 0,3 coup par envoi (2 par s).
	local C = "STORE_Z2_Jouets"
	local front = Vector3.new(40, 3, 15)
	local cap = windowC:GetAttribute("MaxHP")
	DAMAGE[LOCAL] = cap / 20
	LOCAL:SetAttribute("Damage", cap / 20)
	local label = LOCAL.PlayerGui:FindFirstChild("BB_WindowHP_" .. C):FindFirstChild("Label")
	-- PV affichés, en coups (20 = pleine).
	local function bar()
		local text = string.match(label.Text, "^([%d%.]+) / ")
		return tonumber(text) * 20 / cap
	end
	local function serverBar()
		local hp = WC.GetHP(C)
		return (hp or cap) * 20 / cap
	end
	local function fresh()
		WS.Rebuild(C)
		root.CFrame = CFrame.new(front) * FACE
		step(22) -- verrou « une vitrine à la fois » (20 s) et chrono de casse (8 s) finis
	end
	for _, latency in { 0, 0.1, 0.25 } do
		LATENCY, JITTER = latency, 0.03
		fresh()
		check(near(bar(), 20, 0.1), "barre pleine (" .. tostring(bar()) .. ")")
		local at, firstDrop, last, up = now(), nil, bar(), 0
		perFrame = function()
			local hp = bar()
			if hp < 19.5 and firstDrop == nil then
				firstDrop = now() - at
			end
			up = math.max(up, hp - last)
			last = hp
		end
		clicks(2, 7)
		step(1.5)
		perFrame = nil
		local hits = counted(C, at)
		print(string.format("       %d ms : première baisse à %.3f s, plus forte remontée %.2f coup, %d coups comptés", latency * 1000, firstDrop or -1, up, hits))
		check(hits >= 10, "au moins 10 coups comptés en 2 s")
		if ON then
			check(firstDrop ~= nil and firstDrop <= 0.133 + 2.5 / 60, "la barre baisse à l'impact (0,133 s), quelle que soit la latence")
		else
			check(firstDrop ~= nil and firstDrop >= 0.133 + 2 * latency - 1 / 60, "coupé : la barre attend l'aller-retour")
		end
		check(up <= 0.5, "aucune remontée d'un coup (réparation seulement)")
		check(near(bar(), serverBar(), 20 / cap), string.format("au repos : barre = PV du serveur (%.2f / %.2f)", bar(), serverBar()))
	end
	if ON then
		fresh()
		WC.PredictHit(C)
		check(near(bar(), 19, 20 / cap) and bar() < 19.5, "coup montré d'avance : un coup de moins")
		step(1.4)
		check(near(bar(), 20, 0.1), "jamais compté par le serveur : rendu après 1 s")
		for _ = 1, 40 do
			WC.PredictHit(C)
		end
		check(bar() > 0, "jamais 0 d'avance : la casse vient du serveur")
		check(near(serverBar(), 20, 0.01), "GetHP reste celui du serveur")
		step(1.4)
	end

	print("\n== 6. Casse : un seul WindowBroken, PV à 0")
	LATENCY, JITTER = 0.25, 0.06
	DAMAGE[LOCAL] = 1
	rest(Vector3.new(-3, 3, 15))
	step(14)
	local broken = #FAKE_REMOTES.WindowBroken.sent
	t = now()
	clicks(4.5, 7)
	check(#FAKE_REMOTES.WindowBroken.sent == broken + 1, "vitrine cassée une fois")
	check(windowA:GetAttribute("Broken") == true, "Broken posé")
	local warns = {}
	for _, line in LOG do
		if line.kind == "WARN" and string.find(line.text, "tick", 1, true) then
			table.insert(warns, line.text)
		end
	end
	check(#warns == 0, "aucune erreur dans le pas du serveur")
end

local ok, err = pcall(main)
if not ok then
	FAILS += 1
	print("  ÉCHEC erreur : " .. tostring(err))
end
summary()
