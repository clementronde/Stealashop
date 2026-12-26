---------------------------------------------------------------- banc batimpact, passe client (voir run.sh)
-- Durées et marqueurs lus dans la place DEV le 26/12, écrits ici : SwingBat et SwingBat_Full 0,8 s, SwingStart 0,1, Impact 0,167,
-- SwingEnd 0,233 ; BatLaunchShort 0,933 s, Land 0,5. Le serveur n'y est pas : le banc pose ses attributs (BatStun, BatLaunch).
local ON, PRESENT = MODE ~= "off", MODE ~= "absente"
local LAUNCH = "BatLaunchShort"
local HERE = Vector3.new(700, 3, -700) -- la rue
local PING = 0.05

local function main()
	for _, name in { "SwingBat", "SwingBat_Full" } do
		CLIPS[name] = { 0.8, { SwingStart = 0.1, Impact = 0.167, SwingEnd = 0.233 } }
	end
	CLIPS[LAUNCH] = { 0.933, { Land = 0.5 } }
	CLIPS.Knockback = { 0.9, { Land = 0.533 } }
	CLIPS.Stunned = { 1.333, {}, {}, true }
	SOURCES["client/Controllers/AnimationController.luau"] = REAL_ANIMATION_CONTROLLER
	local animations = folder(folder(assets, "Animations"), "Player")
	local objects = {}
	for i, name in { "SwingBat", "SwingBat_Full", "Stunned", "Knockback", LAUNCH } do
		if name ~= LAUNCH or PRESENT then
			objects[name] = new("Animation", { Name = name, AnimationId = "rbxassetid://" .. i }, animations)
		end
	end
	new("Sound", { Name = "SwingBat_Impact" }, assets.Sounds)
	new("Sound", { Name = "SwingBat_Hit" }, assets.Sounds)
	new("Part", { Name = "Rue", Size = Vector3.new(400, 1, 400), CFrame = CFrame.new(700, -0.5, -700), Anchored = true, CanCollide = true }, Workspace)
	addTag(new("Part", { Name = "Hub", Size = Vector3.new(60, 40, 60), CFrame = CFrame.new(0, 3, 900), Anchored = true }, Workspace), "SafeZone")
	local function known(inst, key, value)
		rawget(inst, "_known")[key] = true
		rawget(inst, "_props")[key] = value
	end
	local character = LOCAL.Character
	local humanoid, root = character.Humanoid, character.HumanoidRootPart
	known(humanoid, "MoveDirection", Vector3.zero)
	if rawget(humanoid, "_props").Health == nil then known(humanoid, "Health", 100) end
	known(humanoid, "HipHeight", 2)
	for _, player in { LOCAL, OTHER, FAR } do
		known(player.Character.HumanoidRootPart, "AssemblyLinearVelocity", Vector3.zero)
	end
	Methods.GetState = function() return Enum.HumanoidStateType.Running end
	Methods.GetNetworkPing = function() return PING end
	local realDescendant = Methods.IsDescendantOf
	Methods.IsDescendantOf = function(self, ancestor)
		return ancestor == games.client or ancestor == games.server or realDescendant(self, ancestor)
	end
	-- L'Animator : pistes en cours, et l'annonce de chaque lecture, la sienne comprise.
	EVENTS.AnimationPlayed = true
	local realLoad = Methods.LoadAnimation
	Methods.LoadAnimation = function(self, animation)
		local track = realLoad(self, animation)
		local play = track.Play
		track.Animation, track.Rates = animation, {}
		track.Play = function(t, ...)
			play(t, ...)
			table.insert(track.Rates, { t = now(), v = track.Speed })
			taskLib.defer(function() self.AnimationPlayed:Fire(track) end)
		end
		local adjust = track.AdjustSpeed
		track.AdjustSpeed = function(t, speed)
			adjust(t, speed)
			table.insert(track.Rates, { t = now(), v = speed })
		end
		track.Destroy = function() track.Destroyed = true end
		return track
	end
	Methods.GetPlayingAnimationTracks = function(self)
		local out = {}
		for _, track in rawget(self, "_tracks") or {} do
			if track.IsPlaying then table.insert(out, track) end
		end
		return out
	end

	local sends, readies, shakes = {}, 0, {}
	local swingRemote, readyRemote = FAKE_NET.Client.SwingBat, FAKE_NET.Client.BatLaunchReady
	local realFire = swingRemote.Fire
	swingRemote.Fire = function(self, ...)
		table.insert(sends, { t = now(), n = select("#", ...), v = (...) })
		return realFire(self, ...)
	end
	readyRemote.Fire = function() readies += 1 end
	local shake = requireModule(MODULES["client/Controllers/UI/CameraShake.luau"], "client")
	check(shake.Scope.BatHit == true, "la secousse de la batte suit le réglage CAMERA SHAKE")
	shake.Add = function(source, spec)
		table.insert(shakes, { t = now(), source = source, spec = spec })
		return true
	end
	for _, name in { "AnimationController", "BatController" } do
		taskLib.spawn(requireModule(MODULES["client/Controllers/" .. name .. ".luau"], "client").Start)
	end
	step(0.5)
	check(readies == (if ON and PRESENT then 1 else 0), `BatLaunchReady envoyé {readies} fois`)
	local mine = TRACKS[LAUNCH] -- la piste du joueur local (nil si absente)

	local bat = new("Tool", { Name = "Bat" })
	bat:SetAttribute("BatTool", true)
	local handle = new("Part", { Name = "Handle", Size = Vector3.new(1, 3, 1) }, bat)
	local trail = new("Trail", { Name = "SwingTrail" }, handle)
	known(trail, "Enabled", false)
	bat.Parent = character

	local clickAt, soundsAt = 0, 0
	local function place(near)
		root.CFrame = CFrame.new(HERE)
		OTHER.Character.HumanoidRootPart.CFrame = CFrame.new(HERE + Vector3.new(0, 0, if near then -4 else -150))
	end
	local function move(on)
		rawget(humanoid, "_props").MoveDirection = if on then Vector3.new(0, 0, -1) else Vector3.zero
	end
	local function click()
		table.clear(sends)
		table.clear(shakes)
		for _, track in TRACKS do track.Rates = {} end
		clickAt, soundsAt = now(), now()
		bat.Activated:Fire()
	end
	local function near(value, wanted, eps)
		return value ~= nil and math.abs(value - wanted) <= (eps or 0.0175) -- une image
	end
	-- Vitesse `value` prise par `track` : son heure depuis `from`, ou nil.
	local function rateAt(track, value, from, index)
		local n = 0
		for _, e in track.Rates do
			if near(e.v, value, 1e-6) and e.t >= from then
				n += 1
				if n == (index or 1) then return e.t - from end
			end
		end
		return nil
	end
	local function hitSounds()
		return soundCount("SwingBat_Hit", soundsAt)
	end
	local function idle()
		OTHER:SetAttribute("BatStun", nil)
		step(1.6)
	end
	-- Un coup complet de `name` : vitesses, contact à 0,167 s, arrêt de `stop` s.
	local function swingShape(label, name, stop)
		local track = TRACKS[name]
		if ON then
			check(near(rateAt(track, 0.8, clickAt), 0), `{label} : 0,8 au clic`)
			check(near(rateAt(track, 1.6, clickAt), 0.125), `{label} : 1,6 à SwingStart ({rateAt(track, 1.6, clickAt)})`)
		else
			check(rateAt(track, 0.8, clickAt) == nil and rateAt(track, 1.6, clickAt) == nil, `{label} : vitesse jamais changée`)
		end
		local frozen = rateAt(track, 0, clickAt)
		check(near(frozen, 0.167, 0.02), `{label} : contact à 0,167 s ({frozen})`)
		local again = rateAt(track, 1, clickAt + (frozen or 0) + 1e-4)
		check(near(again, stop, 0.02), `{label} : arrêt de {stop} s, puis vitesse 1 ({again})`)
	end
	local function preview() -- la pose d'avance sur OTHER
		local track = TRACKS[LAUNCH]
		return if track ~= mine then track else nil
	end
	local function oldPreview() TRACKS[LAUNCH] = mine end

	print("== 1. Dans le vide")
	place(false)
	step(0.2)
	click()
	step(0.05)
	check(trail.Enabled ~= true, "traînée éteinte avant SwingStart")
	step(0.1)
	check(trail.Enabled == ON, "traînée allumée de SwingStart…")
	step(0.25)
	check(trail.Enabled ~= true, "… à SwingEnd")
	step(0.6)
	swingShape("vide, corps entier", "SwingBat_Full", 0.07)
	check(#sends == 1 and near(sends[1].t - clickAt, 0.167, 0.02), "envoyé à l'Impact")
	check(if ON then sends[1].n == 1 and sends[1].v == false else sends[1].n == 0, "et il le dit (coupé : aucun argument)")
	check(#shakes == 0 and preview() == nil, "ni secousse, ni pose")
	move(true)
	click()
	step(0.95)
	swingShape("vide, en marche", "SwingBat", 0.07)
	move(false)

	print("== 2. Il se met à marcher avant l'Impact")
	click()
	step(0.14)
	move(true)
	step(0.8)
	if ON then
		check(near(rateAt(TRACKS.SwingBat, 1.6, clickAt), 0.157, 0.02), "le geste relayé garde son allure")
	end
	local relayed = rateAt(TRACKS.SwingBat, 0, clickAt)
	check(near(relayed, 0.167, 0.02), `contact à la même heure ({relayed})`)
	local after = rateAt(TRACKS.SwingBat, 1, clickAt + (relayed or 0) + 1e-4)
	check(near(after, 0.07, 0.02), `puis vitesse 1 ({after})`)
	move(false)
	step(0.5)

	print("== 3. Touché, confirmé avant l'Impact")
	place(true)
	step(0.1)
	click()
	check(#sends == 1 and (if ON then sends[1].v == true else sends[1].n == 0), "parti au clic, et il le dit")
	step(0.1)
	OTHER:SetAttribute("BatStun", "Launch")
	step(0.03)
	check(#shakes == 0 and hitSounds() == 0, "rien avant l'Impact, même déjà confirmé")
	OTHER:SetAttribute("BatLaunch", 5000)
	step(0.045)
	check(hitSounds() == 1, `un choc à l'Impact ({hitSounds()})`)
	local held = preview()
	if ON then
		local spec = shakes[1] and shakes[1].spec
		check(#shakes == 1 and shakes[1].source == "BatHit" and near(shakes[1].t - clickAt, 0.167, 0.02), "une secousse à l'Impact")
		check(spec and spec.Duration == 0.2 and spec.Amplitude == 0.22 and near(spec.Angle, 0.013963, 1e-5) and spec.Frequency == 22 and spec.Roll == true and spec.Depth == false, "aux valeurs du film")
	else
		check(#shakes == 0, "pas de secousse")
	end
	if ON and PRESENT then
		check(held ~= nil and held.IsPlaying and held.FadeIn == 0 and near(held.Speed, 0.556, 1e-6), "la cible se plie tout de suite, sans fondu")
		step(0.14)
		check(held.IsPlaying and held.Speed == 0 and near(held.TimePosition, 0.067, 0.012), `tenue à l'image 2 ({held.TimePosition})`)
		local own = Methods.LoadAnimation(OTHER.Character.Humanoid.Animator, objects[LAUNCH])
		own:Play(0)
		step(0.02)
		check(not held.IsPlaying and held.Destroyed == true, "coupée quand arrive l'animation de la cible")
		check(own.IsPlaying and own.Destroyed == nil, "qui, elle, continue")
		own:Stop(0)
	else
		check(held == nil, "pas de pose d'avance")
	end
	step(0.7)
	swingShape("touché", "SwingBat_Full", if ON then 0.12 else 0.07)
	check(hitSounds() == 1 and #shakes == (if ON then 1 else 0), "un seul choc, une seule secousse en tout")
	oldPreview()
	idle()

	if ON then
		print("== 4. Touche sûre, pas encore confirmée")
		PING = 0.1
		for _, case in { "confirmée", "refusée", "ragdoll", "sans suite" } do
			click()
			step(0.183)
			local pose = preview()
			check(#shakes == 1 and hitSounds() == 1, `{case} : secousse et choc à l'Impact`)
			check((pose ~= nil and pose.IsPlaying) == PRESENT, `{case} : pose d'avance`)
			if case == "refusée" then
				step(0.05)
				check(pose == nil or (not pose.IsPlaying and pose.Destroyed), "refusée : pose coupée 0,2 s après le clic (ping + 0,1 s)")
			elseif case == "ragdoll" then
				OTHER:SetAttribute("BatStun", "Knockback")
				step(0.02)
				check(pose == nil or not pose.IsPlaying, "tombée en ragdoll : pose coupée tout de suite")
			else
				OTHER:SetAttribute("BatStun", "Launch")
				step(0.05)
				check(pose == nil or pose.IsPlaying, `{case} : pose gardée`)
				OTHER:SetAttribute("BatLaunch", now())
				step(0.6)
				check(pose == nil or (not pose.IsPlaying and pose.Destroyed), `{case} : jamais tenue plus de 0,6 s`)
			end
			step(0.7)
			check(#shakes == 1 and hitSounds() == 1, `{case} : ni secousse ni choc en double ({#shakes}, {hitSounds()})`)
			swingShape(case, "SwingBat_Full", 0.12)
			oldPreview()
			idle()
		end

		print("== 5. Pas d'avance dans le doute")
		OTHER:SetAttribute("Carrying", "Rare")
		click()
		step(0.183)
		check(#shakes == 0 and preview() == nil, "porteur (home run possible) : on attend la réponse")
		OTHER:SetAttribute("BatStun", "Launch")
		step(0.03)
		check(#shakes == 1 and (preview() ~= nil) == PRESENT, "réponse après l'Impact : secousse et pose")
		oldPreview()
		idle()
		click()
		step(0.1)
		OTHER:SetAttribute("BatStun", "Stun")
		step(0.8)
		check(#shakes == 0 and preview() == nil, "« Stun » (home run, intrus) : ni secousse, ni pose")
		swingShape("« Stun »", "SwingBat_Full", 0.07)
		OTHER:SetAttribute("Carrying", nil)
		idle()
		click()
		step(0.1)
		OTHER:SetAttribute("BatStun", "Knockback")
		step(0.8)
		check(#shakes == 1 and preview() == nil, "ragdoll confirmé : secousse, pas de pose")
		swingShape("ragdoll confirmé", "SwingBat_Full", 0.12)
		idle()
		local plot = new("Model", { Name = "PLOT_A" }, Workspace)
		plot:SetAttribute("OwnerUserId", 1)
		new("Part", { Name = "Bounds", Size = Vector3.new(60, 40, 60), CFrame = CFrame.new(HERE), Anchored = true, CanCollide = false }, plot)
		addTag(plot, "PlayerPlot")
		click()
		step(0.9)
		check(#shakes == 0 and preview() == nil, "intrus dans sa boutique : ni secousse, ni pose")
		plot:Destroy()
		PING = 0.05
		idle()
	end

	print("== 6. Il est touché")
	place(false)
	step(0.2)
	if ON and PRESENT then
		soundsAt = now()
		mine.Rates = {}
		LOCAL:SetAttribute("BatStun", "Launch")
		step(0.1)
		check(not mine.IsPlaying and not (TRACKS.Knockback and TRACKS.Knockback.IsPlaying) and not TRACKS.Stunned.IsPlaying, "avant le contact : rien ne joue, pas de Knockback")
		check(hitSounds() == 0, "ni son")
		local t = now()
		LOCAL:SetAttribute("BatLaunch", 5001)
		step(1 / 60)
		check(mine.IsPlaying and mine.FadeIn == 0 and near(mine.Speed, 0.556, 1e-6), "au contact : BatLaunchShort, sans fondu, plié au ralenti")
		check(hitSounds() == 1, "et le choc")
		step(0.13)
		check(mine.Speed == 1 and near(rateAt(mine, 1, t + 0.05), 0.07, 0.02), "vitesse 1 après 0,12 s")
		step(0.6)
		check(mine.IsPlaying and mine.Speed == 1 and mine.TimePosition > 0.5, "au sol à Land : elle continue")
		step(0.4)
		check(not mine.IsPlaying and TRACKS.Stunned.IsPlaying, "puis Stunned")
		LOCAL:SetAttribute("BatStun", nil)
		step(0.2)
		check(not TRACKS.Stunned.IsPlaying, "jusqu'au réveil")

		LOCAL:SetAttribute("BatStun", "Launch")
		LOCAL:SetAttribute("BatLaunch", 5002)
		step(0.2)
		root.CFrame = CFrame.new(HERE + Vector3.new(0, 10, 0))
		step(0.8)
		check(mine.IsPlaying and mine.Speed == 0 and near(mine.TimePosition, 0.5, 0.02), `encore en l'air à Land : pose tenue ({mine.TimePosition})`)
		root.CFrame = CFrame.new(HERE)
		step(0.05)
		check(mine.Speed == 1, "au sol : elle reprend")
		step(0.5)
		check(TRACKS.Stunned.IsPlaying, "puis Stunned (2)")
		LOCAL:SetAttribute("BatStun", nil)
		step(0.2)

		LOCAL:SetAttribute("BatStun", "Launch")
		LOCAL:SetAttribute("BatLaunch", 5003)
		root.CFrame = CFrame.new(HERE + Vector3.new(0, 10, 0))
		step(1)
		LOCAL:SetAttribute("BatStun", nil)
		step(0.2)
		check(not mine.IsPlaying and not TRACKS.Stunned.IsPlaying, "réveillé en l'air : plus rien ne joue")
		root.CFrame = CFrame.new(HERE)

		LOCAL:SetAttribute("BatStun", "Launch")
		step(0.4)
		check(not TRACKS.Stunned.IsPlaying, "contact pas encore annoncé : on attend")
		step(0.15)
		check(TRACKS.Stunned.IsPlaying and not mine.IsPlaying, "jamais annoncé (coup interrompu) : Stunned après 0,5 s")
		LOCAL:SetAttribute("BatLaunch", 5004)
		step(0.05)
		check(not mine.IsPlaying, "annonce trop tardive : ignorée")
		LOCAL:SetAttribute("BatStun", nil)
		step(0.2)
	elseif ON then
		LOCAL:SetAttribute("BatStun", "Launch")
		LOCAL:SetAttribute("BatLaunch", 5001)
		step(0.05)
		check(TRACKS.Stunned.IsPlaying, "animation absente : Stunned")
		LOCAL:SetAttribute("BatStun", nil)
		step(0.2)
	end
	LOCAL:SetAttribute("BatStun", "Knockback")
	step(0.05)
	check(TRACKS.Knockback.IsPlaying, "ragdoll : Knockback, comme avant")
	step(1)
	check(TRACKS.Stunned.IsPlaying, "puis Stunned, comme avant")
	LOCAL:SetAttribute("BatStun", nil)
	step(0.2)

	print("== 7. Deux autres joueurs")
	soundsAt = now()
	FAR:SetAttribute("BatStun", if ON then "Launch" else "Knockback")
	step(0.05)
	check(hitSounds() == (if ON then 0 else 1), "le choc attend le contact")
	FAR:SetAttribute("BatLaunch", 5005)
	step(0.05)
	check(hitSounds() == 1, "un choc, au contact")
	LOCAL.CharacterAdded:Fire(character)
	step(0.2)
	check(readies == (if ON and PRESENT then 1 else 0), "réapparu : pas de second BatLaunchReady")

	local bad = {}
	for _, line in LOG do
		if line.kind == "WARN" and (string.find(line.text, "erreur", 1, true) or string.find(line.text, "attempt", 1, true) or string.find(line.text, "BatImpact", 1, true)) then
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
