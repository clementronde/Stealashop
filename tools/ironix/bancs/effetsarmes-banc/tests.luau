---------------------------------------------------------------- banc effetsarmes (23/12, L-993)
-- Attentes en littéraux : nombres des modèles de Clément (place DEV v2882) et tableau de sa note effets_armes.md.
local ON = EA_MODE ~= "coupe" and EA_MODE ~= "absent"
local A = "STORE_Z1_Superette"
local ROOT_SIZE = Vector3.new(0.2, 0.2, 0.2)

-- { nom, EmitCount, EmitCountLow, Delay, OnGlass }
local function model(id, contact, duration, list, more)
	local m = new("Model", { Name = "FX_Hit_" .. id })
	m:SetAttribute("Contact", contact)
	m:SetAttribute("Duration", duration)
	local root = new("Part", { Name = "Root", Size = ROOT_SIZE, Transparency = 1, Anchored = true, CanCollide = false, CanQuery = false }, m)
	m.PrimaryPart = root
	local function emitter(e, parent)
		local p = new("ParticleEmitter", { Name = e[1], Enabled = false, Rate = 0 }, parent)
		p:SetAttribute("EmitCount", e[2])
		p:SetAttribute("EmitCountLow", e[3])
		p:SetAttribute("Delay", e[4])
		p:SetAttribute("OnGlass", e[5])
	end
	for _, e in list do
		emitter(e, new("Attachment", { Name = e[1] }, root))
	end
	if more then
		more(m, root, emitter)
	end
	m.Parent = ReplicatedStorage.Assets.FX
	return m
end

local function main()
	print("== Banc effetsarmes, mode " .. EA_MODE)
	for _, gui in ReplicatedStorage.Assets.UI:GetDescendants() do
		if gui:IsA("BillboardGui") then
			rawget(gui, "_known").SizeOffset = true
			rawget(gui, "_props").SizeOffset = Vector2.new(0, 0)
		end
	end
	local cam = Workspace.CurrentCamera
	for key, value in { ViewportSize = Vector2.new(1280, 720), WorldToViewportPoint = function() return Vector3.new(640, 360, 10), true end } do
		rawget(cam, "_known")[key] = true
		rawget(cam, "_props")[key] = value
	end
	new("Decal", { Name = "FX_HitSpark", Texture = "rbxassetid://1" }, ReplicatedStorage.Assets.FX)
	new("Decal", { Name = "FX_HitRuns", Texture = "rbxassetid://2" }, ReplicatedStorage.Assets.FX)

	model("MagmaHammer", Vector3.new(0, 3.53, 0.53), 1.21, {
		{ "Embers", 5, 2 }, { "ShardsDark", 5, 2 }, { "Shards", 9, 4 }, { "Smoke", 4, 2 }, { "Crown", 6, 3 }, { "Rocks", 5, 2 }, { "Runs", 1, 1, nil, true },
	}, function(_, root)
		new("ParticleEmitter", { Name = "Drips", Enabled = false, Rate = 15 }, new("Attachment", { Name = "Swing" }, root))
	end)
	model("AngleGrinder", Vector3.new(-0.375, 3.02, -0.12), 0.65, {
		{ "Jet1", 8, 4 }, { "Jet3", 5, 2, 0.14 }, { "Flare", 2, 1 }, { "Fall", 7, 3 }, { "Smoke", 3, 1 }, { "Jet2", 7, 3, 0.07 },
	}, function(m, root, emitter)
		local glow = new("PointLight", { Name = "Glow", Enabled = false, Brightness = 2.5, Range = 10 }, new("Attachment", { Name = "Glow" }, root))
		glow:SetAttribute("Peak", 2.5)
		glow:SetAttribute("Time", 0.3)
		glow:SetAttribute("Flicker", true)
		local ground = new("Part", { Name = "Ground", Size = Vector3.new(3, 0.1, 2), CFrame = CFrame.new(-3.4, 0, 2.9), Anchored = true, CanCollide = false, CanQuery = false }, m)
		emitter({ "Bounce1", 4, 2, 0.3 }, ground)
		emitter({ "Bounce2", 3, 1, 0.35 }, ground)
	end)

	-- Porte d'une boutique d'un autre joueur, à l'écart.
	local plot = new("Model", { Name = "PLOT_Test" })
	plot.WorldPivot = CFrame.new(-140, 0, 20)
	new("Part", { Name = "Window", Size = Vector3.new(6, 7, 0.4), CFrame = CFrame.new(-140, 4, 20), Transparency = 0.5 }, plot)
	plot:SetAttribute("PlotIndex", 1)
	plot:SetAttribute("OwnerUserId", 2)
	plot.Parent = Workspace.Map
	addTag(plot, "PlayerPlot")

	local WS = requireModule(MODULES["server/Services/WindowService.luau"], "server")
	WS.Init()
	taskLib.spawn(WS.Start)
	local WC = requireModule(MODULES["client/Controllers/WindowController.luau"], "client")
	local SC = requireModule(MODULES["client/Controllers/ShatterController.luau"], "client")
	local HC = requireModule(MODULES["client/Controllers/HitController.luau"], "client")
	local AC = requireModule(MODULES["client/Controllers/AnimationController.luau"], "client")
	-- Marqueur Impact à 0,133 s de chaque lecture, sauf si elle repart avant.
	ANIM.NoTrack = false
	local play, playing = AC.PlayPlayer, 0
	AC.PlayPlayer = function(name)
		local track = play(name)
		playing += 1
		local mine = playing
		taskLib.delay(0.133, function()
			if playing == mine then
				track:FireMarker("Impact")
			end
		end)
		return track
	end
	WC.Init()
	taskLib.spawn(WC.Start)
	taskLib.spawn(SC.Start)
	taskLib.spawn(HC.Start)
	rawget(LOCAL.Character.Humanoid, "_props").MoveDirection = Vector3.new(0, 0, 0)
	DAMAGE[LOCAL], DAMAGE[OTHER] = 0.01, 0.01

	-- Handle droite, à (x, 2, 16) devant le joueur : le bout de l'arme (Contact) est au-dessus d'elle.
	local function weapon(owner, id, handleAt)
		for _, child in owner.Character:GetChildren() do
			if child:IsA("Tool") then
				child.Parent = nil
			end
		end
		if id == nil then
			return nil
		end
		local tool = new("Tool", { Name = id })
		tool:SetAttribute("ToolId", id)
		new("MeshPart", { Name = "Handle", Size = Vector3.new(0.3, 1, 0.3), CFrame = CFrame.new(handleAt or Vector3.new(-3, 2, 16)) }, tool)
		tool.Parent = owner.Character
		return tool
	end
	local function since(t)
		local total, by, n = 0, {}, 0
		for _, e in FX_LOG do
			if e.t >= t - 1e-9 then
				total += e.count
				n += 1
				by[e.name] = (by[e.name] or 0) + e.count
			end
		end
		return total, by, n
	end
	local function last(name)
		for i = #FX_LOG, 1, -1 do
			if FX_LOG[i].name == name then
				return FX_LOG[i]
			end
		end
		return nil
	end
	local function copies()
		local n = 0
		for _, d in Workspace:GetDescendants() do
			if string.sub(d.Name, 1, 7) == "FX_Hit_" then
				n += 1
			end
		end
		return n
	end
	local function swings()
		local n, lit = 0, 0
		for _, d in Workspace:GetDescendants() do
			if d.Name == "Drips" and d.Parent.Parent.Name == "Handle" then
				n += 1
				lit += if d.Enabled then 1 else 0
			end
		end
		return n, lit
	end
	local function lights(t)
		local out = {}
		for _, tween in TWEENS do
			if tween.Instance.Name == "Glow" and tween.At == nil then
				tween.At = now()
			end
			if tween.At and tween.At >= t - 1e-9 then
				table.insert(out, tween)
			end
		end
		return out
	end
	local function common(t) -- effet commun : paillettes (24) et nuage (5) d'un coup
		local n = {}
		for _, e in emits(t) do
			table.insert(n, e.count)
		end
		table.sort(n)
		return table.concat(n, "+")
	end
	-- Clément 23/12 (L-1016) : paillettes et nuage seulement sans effet propre ; le reste du coup ne change pas.
	local OWN = if ON then "" else "5+24"
	local function rest(t) -- cubes de verre créés, éclairs communs et sons de verre depuis t
		local flashes = 0
		for _, tween in TWEENS do
			if tween.Instance:IsA("PointLight") and tween.Seen == nil and tween.Instance.Name ~= "Glow" then
				tween.Seen = true
				flashes += 1
			end
		end
		return `{flashes} éclair, {soundCount("Glass_Hit", t)} son`
	end
	local function otherHits(id)
		for _, handler in FAKE_REMOTES.HitWindow.serverHandlers do
			taskLib.spawn(handler, OTHER, id or A)
		end
	end
	local function close(p, x, y, z)
		return p ~= nil and near(p.X, x, 0.01) and near(p.Y, y, 0.01) and near(p.Z, z, 0.01)
	end
	step(1)

	print("\n== 1. Marteau de lave : le coup, son moment, sa place, une seule fois")
	local tool = weapon(LOCAL, "MagmaHammer")
	step(0.2)
	check(copies() == 0, "rien au repos, arme en main")
	local t = now()
	rest(t)
	tool.Activated:Fire()
	step(0.1)
	check(select(3, since(t)) == 0, "rien avant l'impact")
	local n, lit = swings()
	check(if ON then n == 1 and lit == 1 else n == 0, "pendant le geste : les gouttes sur la poignée")
	step(0.06)
	local total, by, sends = since(t)
	check(if ON then total == 35 and sends == 7 and by.Runs == 1 else total == 0, `à l'impact : 35 particules en 7 envois (lu : {total} en {sends})`)
	if ON then
		-- Poignée (-3, 2, 16) + Contact (0 ; 3,53 ; 0,53), ramené à 0,15 stud devant la vitre (face à z = 19,8).
		check(close(last("Shards").at, -3, 5.53, 19.65), `au bout de l'arme, devant la vitre (lu : {last("Shards").at})`)
	end
	check(#named("GlassCube") == 5, `les 5 bouts de verre restent (lu : {#named("GlassCube")})`)
	n, lit = swings()
	check(lit == 0, "gouttes coupées à l'impact")
	step(1.5)
	check(since(t) == (if ON then 35 else 0), "la réponse du serveur ne le rejoue pas")
	check(common(t) == OWN, `ni paillettes ni nuage communs avec l'effet propre (lu : {common(t)})`)
	local kept = rest(t)
	check(kept == "1 éclair, 1 son", `l'éclair et le son restent (lu : {kept})`)
	check(geoCalls(A, t) >= 1, "le creux reste")
	check(copies() == (if ON then 1 else 0), "une copie pour ce joueur")
	if not ON then
		check(Workspace:FindFirstChild("_WeaponHitFX") == nil and #PRELOADED == 0, "coupé : ni dossier, ni copie, ni image préchargée")
	else
		check(table.concat(PRELOADED, ",") == "FX_HitSpark,FX_HitRuns", "les images sont préchargées une fois")
	end

	print("\n== 2. Arme sans modèle, poings, arme livrée plus tard")
	for _, id in { "Machete", "Fists" } do
		tool = weapon(LOCAL, id)
		t = now()
		tool.Activated:Fire()
		step(0.5)
		check(since(t) == 0 and common(t) == "5+24", id .. " : l'effet commun seul")
	end
	model("FishBone", Vector3.new(0, 3, 0), 0.5, { { "Bones", 10, 5 } })
	tool = weapon(LOCAL, "FishBone")
	t = now()
	tool.Activated:Fire()
	step(0.5)
	check(since(t) == (if ON then 10 else 0) and common(t) == OWN, "un modèle posé plus tard marche sans code")
	-- L'effet propre ne peut pas se jouer sur ce coup : l'effet commun reste.
	model("Empty", Vector3.new(0, 3, 0), 0.5, {})
	model("NoLow", Vector3.new(0, 3, 0), 0.5, { { "Bits", 6, 0 } })
	tool = weapon(LOCAL, "Empty")
	t = now()
	tool.Activated:Fire()
	step(0.5)
	check(common(t) == "5+24", `modèle sans particules : l'effet commun (lu : {common(t)})`)
	weapon(OTHER, "NoLow", Vector3.new(4, 2, 16))
	t = now()
	otherHits()
	step(0.5)
	check(common(t) == "5+24", `coup d'un autre, version légère à 0 : l'effet commun (lu : {common(t)})`)
	weapon(OTHER, nil)
	tool = weapon(LOCAL, "NoLow")
	t = now()
	tool.Activated:Fire()
	step(0.5)
	check(common(t) == OWN and since(t) == (if ON then 6 else 0), "la même en version complète : l'effet propre")

	print("\n== 3. Disqueuse : retards, lumière, sol, clics rapides")
	tool = weapon(LOCAL, "AngleGrinder")
	step(1)
	lights(0)
	t = now()
	tool.Activated:Fire()
	step(0.16)
	check(since(t) == (if ON then 20 else 0), `à l'impact : 20 (lu : {since(t)})`)
	local lit3 = lights(t)
	check(#lit3 == (if ON then 1 else 0), "une lumière")
	if ON then
		check(lit3[1].Goals.Brightness == 0 and near(lit3[1].Info.Time, 0.3) and lit3[1].Info.EasingStyle == Enum.EasingStyle.Bounce and near(lit3[1].Instance.Brightness, 2.5), "de 2,5 à 0 en 0,3 s, tremblée")
	end
	step(0.6)
	check(since(t) == (if ON then 39 else 0), `avec les envois retardés : 39 (lu : {since(t)})`)
	if ON then
		-- Contact x = -3 - 0,375 ; X du modèle à droite du joueur (donc -X du monde) ; Ground à (-3,4 ; 0 ; 2,9) du modèle.
		local bounce = last("Bounce1").at
		check(close(bounce, 0.025, 0.02, 16.75), `rebond posé sur le sol, côté joueur (lu : {bounce})`)
	end
	step(1)
	t = now()
	lights(0)
	local full, light, marks = 0, 0, {}
	for i = 1, 180 do
		if i % 9 == 1 then
			tool.Activated:Fire()
		end
		step(1 / 60)
		for _, tween in lights(now() - 1 / 60) do
			if not table.find(marks, tween.At) then
				table.insert(marks, tween.At)
			end
		end
	end
	step(1)
	for _, e in FX_LOG do
		if e.t >= t and e.name == "Jet1" then
			full += if e.count == 8 then 1 else 0
			light += if e.count == 4 then 1 else 0
		end
	end
	local worst = 0
	for _, a in marks do
		local inside = 0
		for _, b in marks do
			inside += if b >= a and b < a + 1 then 1 else 0
		end
		worst = math.max(worst, inside)
	end
	print(`       3 s de clics : {full} coups complets, {light} légers, {worst} lumières au plus en 1 s`)
	-- Clics de 0 à 2,85 s, 5 coups par seconde : 0 ; 0,2 ; … ; 3,0 (le dernier clic, gardé), soit 16 coups.
	check(soundCount("Glass_Hit", t) == 16, `16 coups (sons de verre : {soundCount("Glass_Hit", t)})`)
	check(#emits(t) == (if ON then 0 else 32), "version légère aussi : ni paillettes ni nuage")
	check(full + light == (if ON then 16 else 0), `un effet par coup (lu : {full + light})`)
	check(if ON then full >= 5 and light >= 5 and worst <= 3 and worst >= 1 else worst == 0, "jamais plus de 3 lumières par seconde")

	print("\n== 4. Coup refusé, attrapé, vraiment dans le vide, lancé avant d'être à portée")
	step(1)
	REFUSE.Reason = "SafeZone"
	t = now()
	tool.Activated:Fire()
	step(0.6)
	check(since(t) == 0 and common(t) == "", "refusé : ni l'effet de l'arme, ni l'effet commun")
	REFUSE.Reason = nil
	tool = weapon(LOCAL, "MagmaHammer")
	t = now()
	tool.Activated:Fire()
	step(0.05)
	LOCAL:SetAttribute("GuardStunned", 1)
	step(0.6)
	check(since(t) == 0 and select(2, swings()) == 0, "attrapé pendant le geste : rien, gouttes coupées")
	LOCAL:SetAttribute("GuardStunned", nil)
	local body = LOCAL.Character.HumanoidRootPart
	local home = body.CFrame
	body.CFrame = home + Vector3.new(0, 0, -20)
	t = now()
	tool.Activated:Fire()
	step(0.6)
	check(since(t) == 0, "dans le vide : rien")
	t = now()
	tool.Activated:Fire()
	step(0.05)
	body.CFrame = home
	step(1)
	check(since(t) == (if ON then 35 else 0), `lancé hors de portée, à portée à l'impact : une fois (lu : {since(t)})`)

	print("\n== 5. Arme rangée, changée ou reprise, mort")
	t = now()
	tool.Activated:Fire()
	step(0.05)
	local new5 = weapon(LOCAL, "FishBone")
	step(0.6)
	check(since(t) == 0 and common(t) == "5+24", "changée pendant le geste : ni l'ancienne ni la nouvelle, l'effet commun")
	check(select(1, swings()) == 0, "plus de gouttes sur l'arme rangée")
	step(1.5)
	check(copies() == 0, `l'ancienne copie est retirée (lu : {copies()})`)
	for _ = 1, 5 do
		tool = weapon(LOCAL, "MagmaHammer")
		tool.Activated:Fire()
		step(0.4)
	end
	check(copies() <= (if ON then 5 else 0), "reprise cinq fois : au plus une copie par reprise récente")
	step(1.5)
	check(copies() == (if ON then 1 else 0), `puis une seule (lu : {copies()})`)
	t = now()
	tool.Activated:Fire()
	step(0.05)
	LOCAL.Character.Humanoid.Health = 0
	LOCAL.Character.Humanoid.Died:Fire()
	step(1.6)
	check(since(t) == 0 and copies() == 0 and select(1, swings()) == 0, "mort pendant le geste : rien, tout est retiré")
	LOCAL.Character.Humanoid.Health = 100

	print("\n== 6. Les autres joueurs")
	weapon(OTHER, "AngleGrinder", Vector3.new(4, 2, 16))
	step(1)
	lights(0)
	t = now()
	otherHits()
	step(1)
	check(since(t) == (if ON then 17 else 0) and common(t) == OWN, `version légère : 17, sans l'effet commun (lu : {since(t)})`)
	check(#lights(t) == 0, "sans lumière")
	t = now()
	weapon(OTHER, "MagmaHammer", Vector3.new(4, 2, 0))
	otherHits()
	step(0.2)
	if ON then
		check(close(last("Crown").at, 4, 3, 19.65), `pose en retard : au point du coup (lu : {last("Crown").at})`)
	end
	check(select(2, swings()) == 0, "pas de gouttes pour les autres")
	local view = cam.CFrame
	cam.CFrame = CFrame.new(0, 6, -90)
	step(1)
	t = now()
	otherHits()
	step(1)
	check(since(t) == 0, "caméra à plus de 100 studs : rien")
	cam.CFrame = view
	Players.PlayerRemoving:Fire(OTHER)
	step(1.6)
	check(copies() == 0, "parti : sa copie est retirée")

	print("\n== 7. Vitre cassée, porte d'une boutique")
	tool = weapon(LOCAL, "MagmaHammer")
	tool.Activated:Fire()
	step(0.5)
	t = now()
	DAMAGE[LOCAL] = 1000
	tool.Activated:Fire()
	step(1)
	local cleared = {}
	for _, e in CLEAR_LOG do
		if e.t >= t then
			table.insert(cleared, e.name)
		end
	end
	check(WS.IsBroken(A), "vitre cassée")
	check(since(t) == (if ON then 35 else 0), "le coup qui casse a son effet, une fois")
	check(table.concat(cleared, ",") == (if ON then "Runs" else ""), `la lave collée part avec la vitre, elle seule (lu : {table.concat(cleared, ",")})`)
	DAMAGE[LOCAL] = 0.01
	body.CFrame = CFrame.new(-140, 3, 15) * CFrame.Angles(0, math.pi, 0)
	tool.Handle.CFrame = CFrame.new(-140, 2, 16)
	cam.CFrame = CFrame.new(-140, 6, 10)
	step(1)
	t = now()
	tool.Activated:Fire()
	step(1)
	check(common(t) == OWN and since(t) == (if ON then 35 else 0), "porte d'un joueur : même règle que l'effet commun")

	print("\n== 8. Téléphone, VISUAL EFFECTS sur OFF")
	tool = weapon(LOCAL, "AngleGrinder", Vector3.new(-140, 2, 16))
	UIS_STUB.TouchEnabled, UIS_STUB.KeyboardEnabled = true, false
	step(1)
	lights(0)
	t = now()
	tool.Activated:Fire()
	step(1)
	check(since(t) == (if ON then 17 else 0) and #lights(t) == 0, `téléphone : 17, sans lumière (lu : {since(t)})`)
	UIS_STUB.TouchEnabled, UIS_STUB.KeyboardEnabled = false, true
	tool.Activated:Fire()
	step(0.16)
	LOCAL:SetAttribute("VfxEnabled", false)
	step(0.05)
	check(copies() == 0, "coupés pendant l'effet : tout s'arrête")
	t = now()
	tool.Activated:Fire()
	step(1)
	check(since(t) == 0 and copies() == 0 and common(t) == "", "OFF : rien, comme aujourd'hui")
	LOCAL:SetAttribute("VfxEnabled", true)

	local warned = warnings()
	check(#warned == 0, `aucun avertissement ({warned[1] or ""})`)
	summary()
end
main()
