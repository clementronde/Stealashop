---------------------------------------------------------------- scénarios battecorps (voir run.sh)
-- Les deux animations de Clément : 0,8 s, Impact à 0,167 s (écrits ici, jamais lus dans le code).
local FULL_ON = MODE == "on" or MODE == "marqueur"
local AT_CLICK = MODE ~= "marqueur" -- BatSeenHit : le souffle part au clic
local UPPER, FULL = "SwingBat", "SwingBat_Full"
local HERE = Vector3.new(700, 3, -700) -- la rue, loin de tout et des autres joueurs du monde

local function main()
	CLIPS[UPPER], CLIPS[FULL] = { 0.8, { Impact = 0.167 } }, { 0.8, { Impact = 0.167 } }
	CLIPS.Stunned = { 1, {}, {}, true }
	SOURCES["client/Controllers/AnimationController.luau"] = REAL_ANIMATION_CONTROLLER
	local animations = folder(folder(assets, "Animations"), "Player")
	for _, name in { UPPER, FULL, "Stunned" } do
		if name ~= FULL or MODE ~= "absente" then
			new("Animation", { Name = name, AnimationId = "rbxassetid://1" }, animations)
		end
	end
	new("Sound", { Name = "SwingBat_Impact" }, assets.Sounds)
	new("Sound", { Name = "SwingBat_Hit" }, assets.Sounds)
	local function known(inst, key, value)
		rawget(inst, "_known")[key] = true
		rawget(inst, "_props")[key] = value
	end
	local character = LOCAL.Character
	local humanoid, root = character.Humanoid, character.HumanoidRootPart
	known(humanoid, "MoveDirection", Vector3.zero)
	if rawget(humanoid, "_props").Health == nil then known(humanoid, "Health", 100) end
	for _, player in { LOCAL, OTHER, FAR } do
		known(player.Character.HumanoidRootPart, "AssemblyLinearVelocity", Vector3.zero)
	end
	Methods.GetState = function() return Enum.HumanoidStateType.Running end
	Methods.GetNetworkPing = function() return 0.05 end
	local realDescendant = Methods.IsDescendantOf
	Methods.IsDescendantOf = function(self, ancestor)
		return ancestor == games.client or ancestor == games.server or realDescendant(self, ancestor)
	end
	-- La zone safe est ailleurs.
	addTag(new("Part", { Name = "Hub", Size = Vector3.new(60, 40, 60), CFrame = CFrame.new(0, 3, 900), Anchored = true }, Workspace), "SafeZone")

	local EVENTS_LOG = {} -- { t, kind, name }
	local clickAt = 0
	local function log(kind, name)
		table.insert(EVENTS_LOG, { t = now(), kind = kind, name = name })
		print(string.format("JOURNAL %.4f %s %s", now(), kind, name))
	end
	local remote = FAKE_NET.Client.SwingBat
	local realFire = remote.Fire
	remote.Fire = function(self, ...)
		log("envoi", "SwingBat")
		return realFire(self, ...)
	end
	local realPlay = Methods.Play
	Methods.Play = function(self)
		log("son", self.Name)
		return realPlay(self)
	end
	for _, name in { "AnimationController", "BatController" } do
		taskLib.spawn(requireModule(MODULES["client/Controllers/" .. name .. ".luau"], "client").Start)
	end
	step(0.5)
	for _, name in { UPPER, FULL } do
		local track = TRACKS[name]
		if track then
			local adjust, play = track.AdjustSpeed, track.Play
			function track.AdjustSpeed(_, speed)
				-- un arrêt sur image compte s'il se voit
				if speed == 0 and track.Weight >= 0.5 then log("arrêt", name) end
				adjust(track, speed)
			end
			function track.Play(...)
				log("joue", name)
				play(...)
			end
		end
	end

	local bat = new("Tool", { Name = "Bat" })
	bat:SetAttribute("BatTool", true)
	bat.Parent = character
	local function move(on)
		rawget(humanoid, "_props").MoveDirection = if on then Vector3.new(0, 0, -1) else Vector3.zero
	end
	local function place(near)
		root.CFrame = CFrame.new(HERE)
		OTHER.Character.HumanoidRootPart.CFrame = CFrame.new(HERE + Vector3.new(0, 0, if near then -4 else -150))
	end
	local function seen(name) -- la piste `name` se voit
		local track = TRACKS[name]
		return track ~= nil and track.IsPlaying and track.Weight >= 0.5
	end
	local function only(name)
		return seen(name) and not seen(if name == FULL then UPPER else FULL)
	end
	local function click()
		clickAt = now()
		bat.Activated:Fire()
	end
	local function list(kind, name)
		local out = {}
		for _, e in EVENTS_LOG do
			if e.kind == kind and e.t >= clickAt and (name == nil or e.name == name) then
				table.insert(out, e.t - clickAt)
			end
		end
		return out
	end
	local function near(value, wanted)
		return value ~= nil and math.abs(value - wanted) <= 0.0175 -- une image
	end
	-- Ce qui ne change jamais, quel que soit le geste. `atClick` : quelqu'un à portée au clic.
	local function same(label, atClick)
		local sends, puffs, stops = list("envoi"), list("son", "SwingBat_Impact"), list("arrêt")
		check(#sends == 1 and near(sends[1], if atClick and AT_CLICK then 0 else 0.167), `{label} : un seul coup envoyé, à {sends[1]} s ({#sends})`)
		check(#puffs == 1 and near(puffs[1], if AT_CLICK then 0 else 0.167), `{label} : un seul souffle, à {puffs[1]} s ({#puffs})`)
		check(#stops == 1 and near(stops[1], 0.167), `{label} : un seul arrêt sur image visible, à {stops[1]} s ({#stops})`)
	end
	local still = if FULL_ON then FULL else UPPER

	print("== 1. À l'arrêt")
	place(false)
	step(0.2)
	click()
	check(only(still) and TRACKS[still].FadeIn == 0.03, `à l'arrêt : {still}, fondu court des coups`)
	step(0.4)
	check(only(still), "le même geste jusqu'au bout")
	step(0.8)
	check(not seen(FULL) and not seen(UPPER), "puis plus rien")
	same("à l'arrêt")

	print("== 2. En marche, et arrêt pendant le coup")
	move(true)
	click()
	check(only(UPPER), "en marche : SwingBat")
	step(0.1)
	move(false)
	step(0.2)
	check(only(UPPER), "il s'arrête pendant le coup : SwingBat continue")
	step(0.9)
	same("en marche")

	print("== 3. Quelqu'un à portée")
	place(true)
	step(0.1)
	click()
	step(0.1)
	if AT_CLICK then
		OTHER:SetAttribute("BatStun", "Stun") -- la réponse du serveur, au coup parti au clic
	end
	check(#list("son", "SwingBat_Hit") == 0, "pas de choc avant l'Impact, même déjà confirmé")
	step(0.1)
	check(#list("son", "SwingBat_Hit") == 1, "un choc à l'Impact")
	OTHER:SetAttribute("BatStun", "Stun")
	step(0.3)
	OTHER:SetAttribute("BatStun", nil)
	step(0.7)
	check(#list("son", "SwingBat_Hit") == 1, `la confirmation du serveur ne le rejoue pas ({#list("son", "SwingBat_Hit")})`)
	same("quelqu'un à portée", true)
	place(false)

	print("== 4. Il se met à marcher avant l'Impact")
	click()
	step(0.1)
	local before = TRACKS[still].TimePosition
	move(true)
	step(1 / 60)
	check(only(UPPER) and math.abs(TRACKS[UPPER].TimePosition - before) <= 0.034, `SwingBat finit le geste, au même moment ({TRACKS[UPPER].TimePosition} après {before})`)
	step(0.5)
	check(only(UPPER), "jusqu'au bout")
	step(0.6)
	check(not seen(UPPER) and not seen(FULL), "puis plus rien")
	same("départ avant l'Impact")
	move(false)
	click()
	check(only(still), `coup suivant à l'arrêt : {still}, bien visible`)

	print("== 5. Il se met à marcher après l'Impact")
	step(0.4)
	move(true)
	step(0.05)
	check(only(UPPER) and TRACKS[UPPER].TimePosition > 0.3, "SwingBat finit le geste, sans repartir du début")
	step(0.4) -- 0,85 s après le clic : le coup suivant est permis, SwingBat joue peut-être encore
	same("départ après l'Impact")
	move(false)
	click()
	check(only(still), `clic dès la recharge finie, après un départ : {still}`)
	step(0.3)
	click()
	step(0.9)
	check(#list("envoi") == 0, "clic avant la fin de la recharge : rien, comme avant")

	print("== 6. Étourdi pendant le coup, touche de marche tenue")
	click()
	step(0.05)
	LOCAL:SetAttribute("BatStun", "Stun")
	move(true)
	step(0.3)
	check(TRACKS.Stunned.IsPlaying and #list("joue") == 1, `rien ne se relance par-dessus Stunned ({#list("joue")} geste lancé)`)
	LOCAL:SetAttribute("BatStun", nil)
	move(false)
	step(1)

	print("== 7. Sur le tapis")
	LOCAL:SetAttribute("TrainingMachine", "Treadmill")
	click()
	check(only(UPPER), "ses jambes courent : SwingBat")
	step(1)
	LOCAL:SetAttribute("TrainingMachine", nil)

	if not FULL_ON then
		for _, e in EVENTS_LOG do
			if e.name == FULL then
				check(false, "SwingBat_Full jouée alors qu'elle ne doit pas l'être")
			end
		end
	end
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
