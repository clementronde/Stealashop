---------------------------------------------------------------- scénarios coups2212
-- Après le monde du banc a16 (magasins A et B de la zone 1, vitre dont un coup SMALL retire un huitième ; LOCAL et OTHER). Un coup fait DAMAGE[joueur] PV.
local function main()
	local MODE = SCENARIO
	local ON = MODE ~= "off" and MODE ~= "vide"
	if MODE == "lent" then
		LATENCY = 0.15
	end
	print("== Banc coups2212, scénario " .. MODE)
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
	known(cam, "WorldToViewportPoint", function(_, _p)
		return Vector3.new(640, 360, 10), true
	end)
	SOURCES["client/Controllers/AnimationController.luau"] = REAL_ANIMATION_CONTROLLER

	-- Animations posées : celles d'avant ; et celles de Clément, sauf dans « vide ».
	local FULL = { "Hit_Fists_Jab_Full", "Hit_Fists_Hook_Full", "Hit_Plunger_Stick_Full", "Hit_Plunger_Jab_Full", "Hit_Plunger_Swat_Full" }
	local OLD = { "HitWindow", "HitWindowHeavy", "Hit_Fists_Jab", "Hit_Fists_Hook", "Hit_Fists_Kick", "Hit_Plunger_Stick", "Hit_Plunger_Jab", "Hit_Plunger_Swat", "Hit_Light_Overhead", "Hit_Light_Side", "Hit_Light_Backhand", "SwingBat", "CarryIdle", "CarryRun" }
	local NEW = { "Hit_Fists_Finish", "Hit_Plunger_Finish", "Pushed", "Pushed_Mirror", "Pushed_Hands", "Pushed_Hands_Mirror", table.unpack(FULL) }
	local animations = folder(folder(assets, "Animations"), "Player")
	for _, list in if MODE == "vide" then { OLD } else { OLD, NEW } do
		for _, name in list do
			new("Animation", { Name = name, AnimationId = "rbxassetid://1" }, animations)
		end
	end
	new("Sound", { Name = "HitWindow_Impact" }, folder(assets.Sounds, "Player"))
	new("Sound", { Name = "SwingBat_Hit" }, assets.Sounds)
	if MODE ~= "vide" then
		new("Sound", { Name = "Batte_Coup" }, assets.Sounds)
		local effect = new("Model", { Name = "FX_PlayerHit" })
		effect:SetAttribute("Arret", 0.04)
		effect:SetAttribute("Duration", 0.4)
		local base = new("Part", { Name = "Root", Size = Vector3.new(1, 1, 1), Anchored = true }, effect)
		for _, group in { "Lumiere", "Grains_Droite", "Grains_Gauche", "Fumee_Droite", "Fumee_Gauche" } do
			local at = new("Attachment", { Name = group }, base)
			new("ParticleEmitter", { Name = "E_" .. group }, at):SetAttribute("EmitCount", 3)
		end
		effect.Parent = assets.FX
	end
	-- Boutique de OTHER : sa porte est une vitrine « Plot ».
	local plot = new("Model", { Name = "PLOT_Test" })
	plot.WorldPivot = CFrame.new(-40, 0, 20)
	new("Part", { Name = "Window", Size = Vector3.new(6, 7, 0.4), CFrame = CFrame.new(-40, 4, 20) }, plot)
	plot:SetAttribute("PlotIndex", 1)
	plot:SetAttribute("OwnerUserId", 2)
	plot.Parent = Workspace.Map
	addTag(plot, "PlayerPlot")

	local WS = requireModule(MODULES["server/Services/WindowService.luau"], "server")
	WS.Init()
	taskLib.spawn(WS.Start)
	local humanoid = LOCAL.Character.Humanoid
	rawget(humanoid, "_props").MoveDirection = Vector3.zero
	known(humanoid, "MoveDirection", Vector3.zero)
	known(LOCAL.Character.HumanoidRootPart, "AssemblyLinearVelocity", Vector3.zero)
	-- IsDescendantOf(game) : le faux Workspace n'a pas de parent.
	local realDescendant = Methods.IsDescendantOf
	Methods.IsDescendantOf = function(self, ancestor)
		return ancestor == games.client or ancestor == games.server or realDescendant(self, ancestor)
	end
	local controllers = {}
	for _, name in { "WindowController", "ShatterController", "AnimationController", "HitController", "BatController" } do
		controllers[name] = requireModule(MODULES["client/Controllers/" .. name .. ".luau"], "client")
	end
	controllers.WindowController.Init()
	for _, name in { "WindowController", "ShatterController", "AnimationController", "HitController", "BatController" } do
		taskLib.spawn(controllers[name].Start)
	end
	step(0.5)
	local AC = controllers.AnimationController
	local A, B = "STORE_Z1_Superette", "STORE_Z1_Kiosque"
	local LEG = LATENCY
	local SMALL = controllers.WindowController.GetWindow(A):GetAttribute("MaxHP") / 8

	-- Comptages ---------------------------------------------------------------------------------------
	local joys = 0 -- fois où le bras monte vraiment (0,633 s atteint, piste entière, pas en train de s'arrêter)
	local reached = {}
	HEARTBEAT:Connect(function()
		for _, name in { "Hit_Fists_Finish", "Hit_Plunger_Finish" } do
			local track = TRACKS[name]
			if track then
				local up = track.IsPlaying and track.Weight >= 0.5 and track.TimePosition >= 0.633
				if up and not reached[name] then
					joys += 1
				end
				reached[name] = up
			end
		end
	end)
	local function serverHits(player, since)
		local n = 0
		for _, e in FAKE_REMOTES.WindowHit.sent do
			if e.to == LOCAL and e.args[3] == player and e.t >= since then -- envoyé à chaque joueur proche
				n += 1
			end
		end
		return n
	end
	local sent = {}
	local hitWindow = FAKE_NET.Client.HitWindow
	local realFire = hitWindow.Fire
	hitWindow.Fire = function(self, id, ...)
		table.insert(sent, now())
		return realFire(self, id, ...)
	end
	local function sentSince(t)
		local n = 0
		for _, at in sent do
			if at >= t then
				n += 1
			end
		end
		return n
	end
	local function playsSince(t)
		local out = {}
		for _, p in PLAYS do
			if p.t >= t and string.find(p.name, "Hit", 1, true) == 1 then
				table.insert(out, p.name)
			end
		end
		return out
	end
	local function has(list, name)
		return table.find(list, name) ~= nil
	end
	local function finishes(list)
		local n = 0
		for _, name in list do
			if string.find(name, "_Finish", 1, true) then
				n += 1
			end
		end
		return n
	end
	local function soundsSince(name, t)
		local n = 0
		for _, e in SOUND_LOG do
			if e.name == name and e.t >= t then
				n += 1
			end
		end
		return n
	end

	local root = LOCAL.Character.HumanoidRootPart
	local tool
	local function equip(id)
		if tool then
			tool:Destroy()
		end
		tool = new("Tool", { Name = id })
		tool:SetAttribute("ToolId", id)
		tool.Parent = LOCAL.Character
		step(0.05)
	end
	local function face(id)
		if id == A then
			root.CFrame = CFrame.new(-3, 3, 15) * CFrame.Angles(0, math.pi, 0)
		elseif id == B then
			root.CFrame = CFrame.new(-3, 3, -15)
		else
			root.CFrame = CFrame.new(-40, 3, 15) * CFrame.Angles(0, math.pi, 0)
		end
	end
	local function walk(on)
		rawget(humanoid, "_props").MoveDirection = if on then Vector3.new(1, 0, 0) else Vector3.zero
	end
	local function broken(id)
		return controllers.WindowController.GetWindow(id):GetAttribute("Broken") == true
	end
	local function otherHits(id, damage)
		DAMAGE[OTHER] = damage
		OTHER.Character.HumanoidRootPart.CFrame = CFrame.new(4, 3, if id == B then -15 else 15)
		for _, handler in FAKE_REMOTES.HitWindow.serverHandlers do
			taskLib.spawn(handler, OTHER, id)
		end
	end
	-- Vitre neuve, à ses PV max, joueur à l'arrêt devant elle, dégâts d'un coup annoncés comme le fait StatsService.
	local nudge = 0
	local function fresh(id, damage)
		walk(false)
		root.CFrame = CFrame.new(0, 3, 0)
		step(1.5) -- plus aucun coup en route
		if not broken(id) then
			otherHits(id, 1000) -- entamée : l'autre la casse, elle repart de zéro
			step(LEG + 1)
		end
		WS.Rebuild(id)
		OTHER.Character.HumanoidRootPart.CFrame = CFrame.new(4, 3, 60)
		DAMAGE[LOCAL] = damage
		nudge += 1e-6 -- autre valeur à chaque fois : le client oublie les dégâts du dernier coup compté
		LOCAL:SetAttribute("Damage", damage + nudge)
		face(id)
		step(LEG * 2 + 0.2)
		joys = 0
		return now()
	end
	local function click()
		tool.Activated:Fire()
	end
	local function lastBreaker()
		local list = FAKE_REMOTES.WindowBroken.sent
		return list[#list] and list[#list].args[3]
	end

	print("\n== 1. Vitre pleine, à l'arrêt : corps entier, jamais de joie")
	equip("Fists")
	local t = fresh(A, SMALL)
	for _ = 1, 4 do
		click()
		step(0.45)
	end
	local plays = playsSince(t)
	check(#plays == 4 and finishes(plays) == 0 and joys == 0, "4 coups, aucun *_Finish : " .. table.concat(plays, " "))
	if ON then
		local good, twice = true, false
		for i, name in plays do
			good = good and (name == "Hit_Fists_Jab_Full" or name == "Hit_Fists_Hook_Full")
			twice = twice or name == plays[i - 1]
		end
		check(good and not twice, "les deux coups corps entier, jamais le même deux fois de suite, plus de coup de pied")
		check(soundsSince("HitWindow_Impact", t) == 4, "un son d'impact par coup")
	else
		check(not string.find(table.concat(plays, " "), "_Full", 1, true), "série d'avant")
	end
	check(serverHits(LOCAL, t) == 4, "4 coups comptés par le serveur")

	print("\n== 2. Clics continus jusqu'à la casse : une seule joie, sur le coup qui casse")
	t = fresh(A, SMALL)
	local breakAt
	for _ = 1, 60 * 6 do
		click() -- un clic à chaque image, comme un clic automatique
		step(1 / 60)
		if broken(A) then
			breakAt = breakAt or now()
			if now() > breakAt + 0.3 then
				break
			end
		end
	end
	local hits = serverHits(LOCAL, t)
	check(breakAt ~= nil and hits >= 7 and hits <= 10, `cassée en {hits} coups comptés`)
	local rate = hits / math.max(breakAt - t, 0.01)
	check(rate > 3.5, `cadence gardée jusqu'au dernier coup ({math.floor(rate * 10) / 10} coups/s)`)
	step(1.2)
	plays = playsSince(t)
	if ON then
		check(joys == 1, `une joie ({joys})`)
		check(sentSince(t) == hits, `aucun coup en plus : {sentSince(t)} envoyés, {hits} comptés`)
	else
		check(joys == 0 and finishes(plays) == 0, "aucune joie ni *_Finish")
	end
	check(#FAKE_REMOTES.WindowBroken.sent > 0 and (MODE == "mut-serveur" or lastBreaker() == LOCAL), "WindowBroken dit qui a cassé")
	-- La vitre d'à côté se frappe tout de suite après.
	t = fresh(B, SMALL)
	click()
	step(0.4)
	check(serverHits(LOCAL, t) == 1, "coup suivant sur une autre vitre : compté")
	otherHits(B, 1000) -- vitre commencée cassée : le joueur local peut revenir sur A (OneWindowAtATime)

	print("\n== 3. À un coup de casser, deux joueurs ensemble : une seule joie")
	-- L'autre le premier.
	t = fresh(A, 40)
	click()
	step(0.05)
	otherHits(A, 40)
	step(1.3)
	check(broken(A) and lastBreaker() ~= LOCAL, "l'autre a cassé le premier")
	check(joys == 0, `pas de joie chez le joueur local ({joys})`)
	if ON then
		check(finishes(playsSince(t)) == 1 and VISIBLE.Hit_Fists_Finish <= 0.54, `coup arrêté à CheerStart ({math.floor((VISIBLE.Hit_Fists_Finish or 0) * 1000)} ms montrées)`)
		check(math.abs((TRACKS.Hit_Fists_Finish.StopFade or 0) - 0.1) < 1e-6, "arrêt en fondu de 0,10 s")
	end
	-- Lui le premier.
	t = fresh(A, 40)
	click()
	step(0.2 + 0.03 + LEG)
	otherHits(A, 40)
	step(1.5)
	check(broken(A) and joys == (if ON then 1 else 0), `cassée par lui : {joys} joie`)
	check(sentSince(t) == 1, "un seul coup envoyé")

	print("\n== 4. Un coup normal casse (PV mal connus)")
	t = fresh(A, SMALL)
	DAMAGE[LOCAL] = 1000 -- le serveur compte bien plus que ce que le client attend
	click()
	step(LEG * 2 + 1.2)
	plays = playsSince(t)
	check(broken(A) and sentSince(t) == 1, "cassée d'un coup normal")
	if ON then
		check(joys == 1 and #plays == 2 and not string.find(plays[1], "_Finish", 1, true) and finishes(plays) == 1, "la joie prend la suite, une fois : " .. table.concat(plays, " "))
		check(math.abs((TRACKS.Hit_Fists_Finish.FadeIn or 0) - 0.15) < 1e-6 and soundsSince("HitWindow_Impact", t) == 1, "fondu 0,15 s, pas de second impact")
	else
		check(joys == 0 and #plays == 1, "rien de plus")
	end
	t = fresh(A, SMALL)
	DAMAGE[LOCAL] = 1000
	walk(true)
	click()
	step(LEG * 2 + 1.2)
	check(broken(A) and joys == 0 and finishes(playsSince(t)) == 0, "en marchant : pas de joie")
	t = fresh(A, SMALL)
	DAMAGE[LOCAL] = 1
	click()
	step(0.2)
	otherHits(A, 40)
	step(1.2)
	check(broken(A) and joys == 0 and finishes(playsSince(t)) == 0, "cassée par l'autre pendant ses coups normaux : pas de joie")

	print("\n== 5. En mouvement")
	t = fresh(A, 40)
	walk(true)
	click()
	step(1.2)
	plays = playsSince(t)
	check(broken(A) and joys == 0 and #plays == 1 and (plays[1] == "Hit_Fists_Jab" or plays[1] == "Hit_Fists_Hook"), "le coup qui casse en marchant : haut du corps, sans joie : " .. table.concat(plays, " "))
	-- Lancé à l'arrêt, puis il marche avant l'impact.
	t = fresh(A, SMALL)
	click()
	step(0.08)
	walk(true)
	step(0.05)
	if ON then
		local full = playsSince(t)[1]
		local base = string.gsub(full, "_Full", "")
		check(TRACKS[base].IsPlaying and TRACKS[base].Weight >= 0.99 and TRACKS[full].Weight <= 0.02, `{full} laisse la place à {base}`)
		check(math.abs(TRACKS[base].TimePosition - TRACKS[full].TimePosition) < 0.02, "au même moment du geste")
	end
	step(0.6)
	check(serverHits(LOCAL, t) == 1 and soundsSince("HitWindow_Impact", t) == 1, `un coup compté, un seul son d'impact ({soundsSince("HitWindow_Impact", t)})`)
	walk(false)
	step(0.2)
	click()
	step(0.1)
	if ON then
		local name = playsSince(t)
		check(TRACKS[name[#name]].Weight >= 0.99, "coup suivant à l'arrêt : poids entier")
	end
	-- Le coup qui casse, il part avant CheerStart, puis pendant la joie.
	t = fresh(A, 40)
	click()
	step(0.35)
	walk(true)
	step(1)
	check(broken(A) and joys == 0, "parti avant CheerStart : pas de joie")
	t = fresh(A, 40)
	click()
	step(0.95)
	walk(true)
	step(0.05)
	if ON then
		check(joys == 1 and not TRACKS.Hit_Fists_Finish.IsPlaying and math.abs(TRACKS.Hit_Fists_Finish.StopFade - 0.15) < 1e-6, "parti pendant la joie : arrêtée en 0,15 s")
	end

	print("\n== 6. Arrêts sur image")
	t = fresh(A, SMALL)
	click()
	step(0.15)
	local track = TRACKS[playsSince(t)[1]]
	check(track.Speed == 0, "coup normal : figé à l'impact")
	step(0.06)
	check(track.Speed == 1, "relancé 0,04 s après")
	if ON then
		t = fresh(A, 40)
		click()
		step(0.22)
		local finish = TRACKS.Hit_Fists_Finish
		check(math.abs(finish.Speed - 0.07) < 1e-6, "coup qui casse : ralenti à 0,07")
		step(0.14)
		check(math.abs(finish.Speed - 0.07) < 1e-6, "encore à 0,07 pendant l'arrêt sur image de la casse")
		step(0.08)
		check(finish.Speed == 1, "relancé 0,20 s après l'impact")
	end

	print("\n== 7. Capture, coup refusé, porte, ventouse, autre arme")
	t = fresh(A, 40)
	click()
	step(0.95)
	LOCAL:SetAttribute("GuardStunned", 1)
	step(0.03)
	if ON then
		check(not TRACKS.Hit_Fists_Finish.IsPlaying, "attrapé pendant la joie : elle s'arrête")
	end
	LOCAL:SetAttribute("GuardStunned", nil)
	t = fresh(A, 40)
	LOCAL:SetAttribute("HeistStores", B)
	DAMAGE[LOCAL] = 0.01 -- le vrai serveur ne compterait rien
	click()
	step(1)
	check(finishes(playsSince(t)) == 0 and joys == 0, `coup que le serveur refusera : pas de *_Finish ({table.concat(playsSince(t), " ")}, {joys})`)
	LOCAL:SetAttribute("HeistStores", nil)
	step(1)
	t = fresh("Plot_1", 40)
	local maxHp = controllers.WindowController.GetWindow("Plot_1"):GetAttribute("MaxHP")
	for _ = 1, 60 * 30 do
		click()
		step(1 / 60)
		if broken("Plot_1") then
			break
		end
	end
	step(1.3)
	check(broken("Plot_1") and joys == (if ON then 1 else 0), `porte d'un joueur ({maxHp} PV) : {joys} joie`)
	equip("Plunger")
	t = fresh(A, SMALL)
	click()
	step(0.5)
	check((string.find(playsSince(t)[1], "Hit_Plunger", 1, true) == 1) and (string.find(playsSince(t)[1], "_Full", 1, true) ~= nil) == ON, "ventouse : " .. playsSince(t)[1])
	t = fresh(A, 40)
	click()
	step(1.3)
	check(has(playsSince(t), "Hit_Plunger_Finish") == ON and joys == (if ON then 1 else 0), "ventouse, coup qui casse")
	equip("Wrench")
	t = fresh(A, 40)
	click()
	step(1.3)
	check(string.find(playsSince(t)[1], "Hit_Light", 1, true) == 1 and #playsSince(t) == 1 and joys == 0, "clé à molette : rien ne change")

	print("\n== 8. Course portée")
	root.AssemblyLinearVelocity = Vector3.new(44.8, 0, 0)
	AC.SetCarrying(true)
	step(0.1)
	local expected = if SCENARIO == "off" then 2.8 else 2
	check(TRACKS.CarryRun and math.abs(TRACKS.CarryRun.Speed - expected) < 1e-3, `à 44,8 studs/s : vitesse {TRACKS.CarryRun and TRACKS.CarryRun.Speed} (attendu {expected})`)
	AC.SetCarrying(false)
	root.AssemblyLinearVelocity = Vector3.zero

	print("\n== 9. Coup de batte en zone safe (clients)")
	tool:Destroy()
	step(0.5)
	local PLACE = Vector3.new(0, 3, -100)
	local hub = new("Part", { Name = "Hub", Size = Vector3.new(60, 40, 60), CFrame = CFrame.new(PLACE), Anchored = true, CanCollide = false }, Workspace)
	addTag(hub, "SafeZone")
	for _, player in { LOCAL, OTHER } do
		new("Part", { Name = "Head", Size = Vector3.new(1.2, 1.2, 1.2), CFrame = CFrame.new(PLACE) }, player.Character)
	end
	root.CFrame = CFrame.new(PLACE) -- regarde vers -Z
	local otherRoot = OTHER.Character.HumanoidRootPart
	otherRoot.CFrame = CFrame.new(PLACE + Vector3.new(0, 0, -4))
	OTHER.Character.Head.CFrame = CFrame.new(PLACE + Vector3.new(0, 1.5, -4))
	step(0.2)
	local HIT = if SCENARIO == "off" or SCENARIO == "vide" then "SwingBat_Hit" else "Batte_Coup"
	local NEWFX = SCENARIO ~= "off" and SCENARIO ~= "vide"
	local function effects()
		local n = 0
		for _, child in Workspace:GetChildren() do
			if child.Name == "FX_PlayerHit" then
				n += 1
			end
		end
		return n
	end
	local function push(player, side)
		if side then
			player:SetAttribute("BatPushSide", side)
		end
		player:SetAttribute("BatPush", now())
	end
	-- Victime : le joueur local, mains vides, touché à droite puis à gauche ; un outil en main.
	local before = root.CFrame.Position
	local at = now()
	push(LOCAL, "Right")
	check((TRACKS.Pushed_Mirror ~= nil and TRACKS.Pushed_Mirror.IsPlaying) == NEWFX, "touché à droite : Pushed_Mirror")
	check(soundsSince(HIT, at) == 1 and effects() == (if NEWFX then 1 else 0), `un son {HIT}, {effects()} effet`)
	if NEWFX then
		check(TRACKS.Pushed_Mirror.FadeIn == 0 and TRACKS.Pushed_Mirror.Speed == 0, "fondu 0, arrêt sur image")
		local names = {}
		for _, e in EMIT_LOG do
			if e.t >= at then
				table.insert(names, e.name or (e.emitter and e.emitter.Name) or "?")
			end
		end
		table.sort(names)
		check(#names == 3, "3 émetteurs, du côté touché : " .. table.concat(names, " "))
		step(0.06)
		check(TRACKS.Pushed_Mirror.Speed == 1, "relancé 0,04 s après")
		push(LOCAL, "Left")
		check(TRACKS.Pushed.IsPlaying and not TRACKS.Pushed_Mirror.IsPlaying, "touché à gauche : Pushed remplace l'autre")
		local bat = new("Tool", { Name = "Bat" })
		bat.Parent = LOCAL.Character
		step(0.1)
		push(LOCAL, "Left")
		check(TRACKS.Pushed_Hands.IsPlaying, "un outil en main : Pushed_Hands")
		bat:Destroy()
		step(0.6)
		check(effects() == 0, "effets détruits")
	end
	step(0.6)
	check((root.CFrame.Position - before).Magnitude < 1e-6, "la cible n'a pas bougé")
	-- Frappeur : le joueur local, batte en main.
	local batTool = new("Tool", { Name = "Bat" })
	batTool:SetAttribute("BatTool", true)
	batTool.Parent = LOCAL.Character
	step(1)
	if SCENARIO == "souffle" or SCENARIO == "mut-muet" then
		-- 25/12 (BatSeenHit) : le vrai AnimationController joue le son du marqueur ; le souffle parti au clic ne se rejoue pas.
		new("Sound", { Name = "SwingBat_Impact" }, assets.Sounds)
		local click = now()
		batTool.Activated:Fire()
		check(TRACKS.SwingBat.IsPlaying and TRACKS.SwingBat.FadeIn == 0.03, "geste lancé à l'image du clic, fondu court des coups")
		check(soundsSince("SwingBat_Impact", click) == 1, "souffle à l'image du clic")
		step(0.15)
		check(TRACKS.SwingBat.Speed == 0, "arrêt sur image à l'Impact, comme avant")
		step(0.3)
		check(TRACKS.SwingBat.Speed == 1 and soundsSince("SwingBat_Impact", click) == 1, `un seul souffle en tout ({soundsSince("SwingBat_Impact", click)})`)
		return
	end
	local function swing()
		local since = now()
		batTool.Activated:Fire()
		step(0.15)
		return since, soundsSince(HIT, since), effects()
	end
	local since, heard, shown = swing()
	check(heard == (if SCENARIO == "off" then 0 else 1) and shown == (if NEWFX then 1 else 0), `frappeur : dès l'impact, {heard} son, {shown} effet`)
	step(0.1)
	push(OTHER, "Left")
	step(0.02)
	check(soundsSince(HIT, since) == 1, `confirmé par le serveur : pas joué deux fois ({soundsSince(HIT, since)})`)
	step(1.2)
	since = now()
	push(OTHER, "Right")
	check(soundsSince(HIT, since) == 1, "coup d'un autre joueur sur OTHER : son à la confirmation")
	-- Pas d'avance quand ce n'est pas sûr.
	for _, case in {
		{ "cible sur le tapis", OTHER, "TrainingMachine", "Treadmill" },
		{ "cible qui porte un objet", OTHER, "Carrying", "Common" },
		{ "frappeur dans le tuto", LOCAL, "TutorialStep", 3 },
	} do
		step(1.2)
		case[2]:SetAttribute(case[3], case[4])
		since, heard, shown = swing()
		check(heard == 0 and shown == 0, "pas d'avance : " .. case[1])
		case[2]:SetAttribute(case[3], nil)
	end
	hub:Destroy()
	step(1.2)
	since, heard, shown = swing()
	check(heard == 0 and shown == 0, "couloir : rien d'avance, comme avant")
	otherRoot.CFrame = CFrame.new(PLACE + Vector3.new(0, 0, -4))
	since = now()
	OTHER:SetAttribute("BatStun", "Stun")
	check(soundsSince("SwingBat_Hit", since) == 1, "couloir : SwingBat_Hit à la confirmation, comme avant")

	print("\n== Sortie")
	local bad = {}
	for _, line in LOG do
		if line.kind == "WARN" and (string.find(line.text, "erreur", 1, true) or string.find(line.text, "attempt", 1, true) or string.find(line.text, "n'est pas un marqueur", 1, true)) then
			table.insert(bad, line.text)
		end
	end
	check(#bad == 0, "aucune erreur dans la sortie " .. table.concat(bad, " | "))
end

local ok, err = xpcall(main, function(e)
	return tostring(e) .. "\n" .. debug.traceback()
end)
if not ok then
	FAILS += 1
	print("  ÉCHEC erreur : " .. tostring(err))
end
summary()
