---------------------------------------------------------------- scénarios armes14 (voir run.sh)
-- Pistes : prêtes 0,5 s après la première demande du fichier (préchargement ou chargement), et jamais avant 0,05 s pour une piste neuve
-- (V0 du banc, comme pistesarmes) ; poids qui monte et descend pendant les fondus ; priorité ; piste détruite : plus rien.
local PRET, NEUVE = 0.5, 0.05
local RANG = { Core = 0, Idle = 1, Movement = 2, Action = 3 }
local FICHIER, NOM_DE, PRIORITE = {}, {}, {} -- [nom] = heure où il est prêt ; [AnimationId] = nom ; [nom] = celle de Clément (contrat)
local PISTES = {} -- toutes les pistes chargées
local JOURNAL = {}
local function note(kind, name, extra)
	if MODE == "vieilles" then table.insert(JOURNAL, string.format("%.4f %s %s %s", now(), kind, name, extra or "")) end
end
local function demande(name) FICHIER[name] = FICHIER[name] or now() + PRET end
do
	local real = Methods.LoadAnimation
	function Methods.LoadAnimation(self, animation)
		local parAnimate = rawget(self, "_class") == "Humanoid" -- Animate charge par le Humanoid, notre code par l'Animator
		local animator = if parAnimate then self:FindFirstChildOfClass("Animator") or {} else self -- {} : personnage en cours de destruction
		local name = NOM_DE[animation.AnimationId] or animation.AnimationId
		local track = real(animator, { Name = name })
		demande(name)
		track.nom, track.parAnimate, track.Priority = name, parAnimate, Enum.AnimationPriority[PRIORITE[name] or "Core"]
		track.KeyframeReached = newSignal()
		local prete, detruite = math.max(FICHIER[name], now() + NEUVE), false
		local depuis, montee, arretee, descente = 0, 0, nil, 0
		local tick, play, stop, weight, speed = track.Tick, track.Play, track.Stop, track.AdjustWeight, track.AdjustSpeed
		function track.Tick(dt) if now() >= prete and not detruite then tick(dt) end end
		function track.Play(_, fade, w, s)
			if detruite then return end
			play(track, fade, w, s)
			depuis, montee, arretee = now(), fade or 0.1, nil
			note("joue", name, `{tostring(fade)} {tostring(w)} {tostring(s)} {track.Priority.Name} {parAnimate}`)
		end
		function track.Stop(_, fade)
			if track.IsPlaying then
				note("arrête", name, `{tostring(fade)} {parAnimate}`)
				arretee, descente = now(), fade or 0.1
			end
			stop(track, fade)
		end
		function track.AdjustWeight(_, w, fade)
			if not parAnimate then note("poids", name, `{w} {tostring(fade)}`) end
			weight(track, w)
		end
		function track.AdjustSpeed(_, s)
			if not parAnimate then note("vitesse", name, tostring(s)) end
			speed(track, s)
		end
		function track.Destroy() detruite, track.IsPlaying = true, false end
		function track.poids() -- ce que la piste pose sur le corps en ce moment, de 0 à 1
			if detruite or now() < prete then return 0 end
			if track.IsPlaying then return track.Weight * (if montee > 0 then math.min(1, (now() - depuis) / montee) else 1) end
			if arretee == nil or descente <= 0 then return 0 end
			return track.Weight * math.max(0, 1 - (now() - arretee) / descente)
		end
		table.insert(PISTES, { animator = animator, track = track })
		return track
	end
	local client = games.client
	local service = client.GetService
	client.GetService = function(self, name)
		if name == "ContentProvider" then
			return { PreloadAsync = function(_, list) for _, animation in list do demande(NOM_DE[animation.AnimationId]) end end }
		end
		return service(self, name)
	end
	-- Ce que le script Animate utilise en plus : événements, minuscules, wait().
	for _, name in { "Died", "Jumping", "Climbing", "GettingUp", "FreeFalling", "FallingDown", "Seated", "PlatformStanding", "Swimming", "Chatted", "Changed" } do EVENTS[name] = true end
	local connect = SignalMT.Connect
	function SignalMT.Connect(self, fn)
		local connection = connect(self, fn)
		connection.disconnect = connection.Disconnect
		return connection
	end
	SignalMT.connect = SignalMT.Connect
end
local function known(inst, key, value)
	rawget(inst, "_known")[key] = true
	if rawget(inst, "_props")[key] == nil then rawget(inst, "_props")[key] = value end
end
-- Le vrai script Animate, posé dans le personnage comme le fait Roblox, avec ses objets Animation.
local function lanceAnimate(character)
	local humanoid = character.Humanoid
	for key, value in { MoveDirection = Vector3.zero, AutomaticScalingEnabled = true, HipHeight = 2, EvaluateStateMachine = true, RootPart = character.HumanoidRootPart } do known(humanoid, key, value) end
	local script = new("LocalScript", { Name = "Animate" })
	local slot = new("StringValue", { Name = "toolnone" }, script)
	new("Animation", { Name = "ToolNoneAnim", AnimationId = "http://www.roblox.com/asset/?id=507768375" }, slot)
	local emote = new("BindableFunction", { Name = "PlayEmote" }, script)
	known(emote, "OnInvoke", 0)
	script.Parent = character
	local graine = 1
	local env = setmetatable({
		script = script, game = games.client, Enum = Enum, Instance = InstanceAPI, Vector3 = Vector3, tick = now,
		wait = function(t) return taskLib.wait(t), now() end,
		UserSettings = function() return { IsUserFeatureEnabled = function() return false end } end,
		math = setmetatable({ randomseed = function() end, random = function(a, b)
			graine = (graine * 1103515245 + 12345) % 2147483648
			return a + graine % (b - a + 1)
		end }, { __index = math }),
	}, { __index = getfenv(1) })
	local fn = assert(loadstring(ANIMATE, "Animate"))
	setfenv(fn, env)
	taskLib.spawn(fn)
end

local QUATRE = { "SwordAndShield", "GiantChopsticks", "BatteringRam", "RopeToy" }

local function main()
	for _, gui in ReplicatedStorage.Assets.UI:GetDescendants() do
		if gui:IsA("BillboardGui") then known(gui, "SizeOffset", Vector2.new(0, 0)) end
	end
	local cam = Workspace.CurrentCamera
	known(cam, "ViewportSize", Vector2.new(1280, 720))
	known(cam, "WorldToViewportPoint", function() return Vector3.new(640, 360, 10), true end)
	SOURCES["client/Controllers/AnimationController.luau"] = REAL_ANIMATION_CONTROLLER

	-- Tout le contrat posé. Coups des armes neuves : 0,8 s et Impact à 0,267 s en « duree », 0,6 s ailleurs ; les autres, 0,4 s et 0,133 s.
	local Contract = requireModule(MODULES["shared/Contract/Animations.luau"], "client")
	local Tools = requireModule(MODULES["shared/Config/Tools.luau"], "client")
	local neufs = {}
	for _, tool in Tools.List do
		if tool.NeedsModel then
			for _, coup in tool.HitAnimations do neufs[coup], neufs[coup .. "_Full"] = true, true end
		end
	end
	local animations = folder(folder(assets, "Animations"), "Player")
	for index, spec in Contract.Player do
		local name, id = spec.Name, "rbxassetid://" .. (1000 + index)
		PRIORITE[name], NOM_DE[id] = spec.Priority, name
		if string.sub(name, 1, 9) == "ToolIdle_" then
			CLIPS[name] = { 2, {}, {}, true }
		elseif neufs[name] then
			CLIPS[name] = { if MODE == "duree" then 0.8 else 0.6, { Impact = 0.267 } }
		end
		new("Animation", { Name = name, AnimationId = id }, animations)
	end
	for _, id in { "507766666", "507766951", "507766388", "507777826", "507767714", "507767968", "507768375", "507765000" } do -- repos, marche, course, chute, outil
		CLIPS["http://www.roblox.com/asset/?id=" .. id] = { 1, {}, {}, true }
	end
	local soundFolder = folder(assets.Sounds, "Player")
	new("Sound", { Name = "HitWindow_Impact" }, soundFolder)
	new("Sound", { Name = "HitWindowHeavy_Impact" }, soundFolder)

	local WS = requireModule(MODULES["server/Services/WindowService.luau"], "server")
	WS.Init()
	taskLib.spawn(WS.Start)
	local bodyState = Enum.HumanoidStateType.Running
	Methods.GetState = function() return bodyState end
	local realDescendant = Methods.IsDescendantOf
	Methods.IsDescendantOf = function(self, ancestor)
		return ancestor == games.client or ancestor == games.server or realDescendant(self, ancestor)
	end
	local character, humanoid, root = LOCAL.Character, LOCAL.Character.Humanoid, LOCAL.Character.HumanoidRootPart
	rawset(humanoid.Animator, "_tracks", {}) -- la piste factice du banc a16
	lanceAnimate(character)
	known(root, "AssemblyLinearVelocity", Vector3.zero)
	root.CFrame = CFrame.new(-3, 3, 15) * CFrame.Angles(0, math.pi, 0)
	DAMAGE[LOCAL] = 0.001
	LOCAL:SetAttribute("Damage", 0.001)
	LOCAL:SetAttribute("EquippedTool", "Fists")
	local controllers = {}
	for _, name in { "WindowController", "ShatterController", "AnimationController", "HitController" } do
		controllers[name] = requireModule(MODULES["client/Controllers/" .. name .. ".luau"], "client")
	end
	controllers.WindowController.Init()
	for _, name in { "WindowController", "ShatterController", "AnimationController", "HitController" } do
		taskLib.spawn(controllers[name].Start)
	end
	local AC = controllers.AnimationController
	check(#Tools.List == 39, `{#Tools.List} armes (39 attendues)`)
	local envois = {}
	local hitWindow = FAKE_NET.Client.HitWindow
	local realFire = hitWindow.Fire
	hitWindow.Fire = function(self, id, ...)
		table.insert(envois, now())
		note("coup envoyé", tostring(id))
		return realFire(self, id, ...)
	end

	local tool, arrivee
	local function enMain(id, sansAttribut) -- l'arme quitte la main, `id` y arrive, dans la même image
		if tool then
			tool:Destroy()
			tool = nil
		end
		if id then
			if not sansAttribut then LOCAL:SetAttribute("EquippedTool", id) end
			tool = new("Tool", { Name = id })
			new("Part", { Name = "Handle" }, tool)
			tool:SetAttribute("ToolId", id)
			tool.Parent = character
			arrivee = now()
		end
	end
	local function marche(on)
		rawget(humanoid, "_props").MoveDirection = if on then Vector3.new(1, 0, 0) else Vector3.zero
		root.AssemblyLinearVelocity = if on then Vector3.new(16, 0, 0) else Vector3.zero
		humanoid.Running:Fire(if on then 16 else 0)
	end
	local function clic() tool.Activated:Fire() end

	if MODE == "vieilles" then
		-- Le même joueur avec les 25 armes d'avant ; run.sh compare les journaux des deux codes. -----------------------------------------
		step(1)
		local n = 0
		for _, def in Tools.List do
			if def.NeedsModel then continue end
			n += 1
			enMain(def.Id)
			step(0.2)
			for _ = 1, 4 do clic() step(0.35) end
			marche(true)
			for _ = 1, 4 do clic() step(0.35) end
			enMain(nil)
			step(0.13)
			enMain(def.Id)
			clic()
			step(0.1)
			marche(false)
			step(0.6)
			AC.SetCarrying(true)
			step(0.1)
			enMain(nil)
			step(0.3)
			AC.SetCarrying(false)
			enMain(def.Id)
			step(0.05)
			bodyState = Enum.HumanoidStateType.Freefall
			humanoid.FreeFalling:Fire(true)
			step(0.4)
			bodyState = Enum.HumanoidStateType.Running
			humanoid.Running:Fire(0)
			step(0.3)
		end
		check(n == 25 and #envois == 225, `{n} armes d'avant, {#envois} coups envoyés (25 et 225)`)
		for _, sound in SOUND_LOG do
			if string.sub(sound.name, 1, 9) == "HitWindow" then table.insert(JOURNAL, string.format("%.4f son %s", sound.t, sound.name)) end
		end
		for _, line in JOURNAL do print("JOURNAL " .. line) end
		return
	end

	-- Ce qui tient les pièces de l'arme en main (bouclier, 2e baguette, corde) et sa main gauche : ses propres animations, à cette image.
	local NOMS = {}
	for _, id in QUATRE do
		local noms = { ["ToolIdle_" .. id] = true, [`ToolIdle_{id}_Full`] = true }
		for _, coup in Tools.ById[id].HitAnimations do noms[coup], noms[coup .. "_Full"] = true, true end
		NOMS[id] = noms
	end
	local mesure = { images = 0, vides = 0, pire = 1, ou = "", par = {}, visible = 0, etrangere = 0, roblox = 0 }
	local function regarde(ou)
		local id = if tool then tool.Name else nil
		local tenue, couches = 0, {}
		for _, p in PISTES do
			local track, corps = p.track, p.animator.Parent
			if corps == nil or corps.Parent ~= character then continue end
			-- L'attente tenue d'une arme qui n'est plus en main.
			if not track.parAnimate and track.IsPlaying and id ~= string.match(track.nom, "^ToolIdle_(.+)$") and table.find(QUATRE, string.match(track.nom, "^ToolIdle_(.+)$") or "") then
				mesure.etrangere += 1
			end
			local w = track.poids()
			if w > 0 then
				if id and NOMS[id] and NOMS[id][track.nom] then tenue += w end
				table.insert(couches, { rang = RANG[track.Priority.Name], w = w, track = track })
			end
		end
		if id == nil or NOMS[id] == nil then return end
		mesure.images += 1
		if tenue < 0.999 then
			mesure.vides += 1
			mesure.par[ou] = (mesure.par[ou] or 0) + 1
			if tenue < mesure.pire then mesure.pire, mesure.ou = tenue, `{id}, {ou}, {math.floor((now() - arrivee) * 1000 + 0.5)} ms après l'arrivée en main` end
		end
		-- Passé la prise en main, l'attente tenue est toujours couverte par ce que jouent les autres armes : Animate, corps entier, coups.
		if now() - arrivee > 0.3 then
			local dessus = 0
			for _, c in couches do
				if string.find(c.track.nom, "507768375", 1, true) then mesure.roblox += 1 end -- la pose « outil en main » de Roblox
				if c.track.nom ~= "ToolIdle_" .. id or c.track.parAnimate then dessus += if c.rang > 0 then c.w else 0 end
			end
			for _, c in couches do
				if c.track.nom == "ToolIdle_" .. id and not c.track.parAnimate and (c.rang > 0 or dessus < 0.999) then mesure.visible += 1 end
			end
		end
	end
	local function images(n, ou)
		for _ = 1, n do
			step(1 / 60)
			regarde(ou)
		end
	end
	local function prend(id, ou, sansAttribut)
		enMain(id, sansAttribut)
		regarde(ou) -- l'image où elle arrive
	end
	step(1.2)

	for _, id in QUATRE do
		marche(true)
		images(20, "rien en main")
		prend(id, "prise en courant")
		images(45, "prise en courant")
		for _ = 1, 4 do clic() images(21, "coups en courant") end
		marche(false)
		images(30, "arrêt")
		for _ = 1, 4 do clic() images(21, "coups à l'arrêt") end
		clic()
		images(5, "départ pendant un coup")
		marche(true)
		images(50, "départ pendant un coup")
		bodyState = Enum.HumanoidStateType.Freefall
		humanoid.FreeFalling:Fire(true)
		images(30, "chute")
		bodyState = Enum.HumanoidStateType.Running
		marche(true)
		-- Un colis pris : la boucle de portage part tout de suite, l'arme quitte la main quand le serveur la range.
		AC.SetCarrying(true)
		images(12, "portage, arme pas encore rangée")
		enMain(nil)
		images(30, "portage")
		AC.SetCarrying(false)
		prend(id, "reprise après le portage")
		images(20, "reprise après le portage")
		LOCAL:SetAttribute("TrainingMachine", "Treadmill")
		images(20, "tapis")
		LOCAL:SetAttribute("TrainingMachine", nil)
		enMain(nil)
		images(10, "rangée")
	end
	-- Changements d'arme rapides : les quatre entre elles et avec d'autres, toutes les 1 à 9 images ; attribut avant, ou en retard.
	local suite = { "SwordAndShield", "GiantChopsticks", "Machete", "RopeToy", "SwordAndShield", "Fists", "BatteringRam", "RopeToy", "FishBone", "GiantChopsticks", "SwordAndShield", "SwordAndShield" }
	for tour, n in { 1, 2, 3, 5, 7, 9 } do
		marche(tour % 2 == 0)
		for i, id in suite do
			prend(id, `changement toutes les {n} images`, i % 3 == 0)
			if n > 4 then clic() end
			images(n, `changement toutes les {n} images`)
		end
	end
	images(30, "après les changements")
	-- Réapparition avec l'arme équipée : personnage et Animate neufs, l'arme prise tout de suite, ou plus tard.
	for _, id in QUATRE do
		for _, attente in { -1, 0, 1, 20 } do -- -1 : l'arme est déjà en main quand le personnage arrive
			prend(id, "avant la réapparition")
			images(20, "avant la réapparition")
			LOCAL.CharacterRemoving:Fire(character)
			tool = nil
			character:Destroy()
			local model = new("Model", { Name = "Ironix" })
			root = new("Part", { Name = "HumanoidRootPart", Size = Vector3.new(2, 2, 1), CFrame = CFrame.new(-3, 3, 15) * CFrame.Angles(0, math.pi, 0) }, model)
			known(root, "AssemblyLinearVelocity", Vector3.zero)
			humanoid = new("Humanoid", {}, model)
			new("Animator", {}, humanoid)
			character = model
			model.Parent = Workspace
			lanceAnimate(model)
			LOCAL.Character = model
			if attente < 0 then enMain(id) end
			LOCAL.CharacterAdded:Fire(model)
			marche(true)
			if attente < 0 then
				step(4 / 60) -- 0,07 s : les pistes du personnage neuf sont prêtes (V0 du banc)
			else
				images(4 + attente, "réapparition, rien en main")
				prend(id, "réapparition")
			end
			images(30, "réapparition")
			marche(false)
			images(30, "réapparition, à l'arrêt")
		end
	end
	print(`  mesure : {mesure.images} images arme en main, {mesure.vides} sans rien qui tienne ses pièces`)
	if MODE == "sanssocle" then
		for ou, n in mesure.par do print(`    à vide, {ou} : {n} images`) end
		check(mesure.vides > 100 and mesure.pire == 0, `sans l'attente tenue : {mesure.vides} images à vide (pire : {mesure.ou}), le défaut est réel`)
	else
		check(mesure.images > 2800, `{mesure.images} images regardées, arme en main`)
		check(mesure.vides == 0, `une animation de l'arme tient ses pièces à chaque image : {mesure.vides} à vide, au pire {mesure.pire} ({mesure.ou})`)
		check(mesure.etrangere == 0, `attente tenue d'une arme qui n'est plus en main : {mesure.etrangere} image(s)`)
		check(mesure.visible == 0, `passé 0,3 s, on voit Animate, le corps entier et les coups, comme pour les autres armes : {mesure.visible} image(s) où l'attente tenue se voit`)
		check(mesure.roblox == 0, `jamais la pose « outil en main » de Roblox avec ces armes : {mesure.roblox} image(s)`)
	end

	-- Coups dans l'ordre pour les baguettes ; au hasard, jamais deux fois de suite, pour les autres. -----------------------------------------
	local function coup() -- le nom du coup que ce clic lance
		local from = #PLAYS
		clic()
		for i = from + 1, #PLAYS do
			if string.sub(PLAYS[i].name, 1, 4) == "Hit_" then return (string.gsub(PLAYS[i].name, "_Full$", "")) end
		end
		return "?"
	end
	if MODE == "main" then
		local serie = Tools.ById.GiantChopsticks.HitAnimations
		check(string.find(serie[1], "Right") ~= nil and string.find(serie[2], "Left") ~= nil and string.find(serie[3], "Both") ~= nil, "baguettes : droite, gauche, les deux, dans cet ordre dans Config/Tools")
		local vus = {}
		enMain("GiantChopsticks")
		for i = 1, 9 do
			table.insert(vus, coup())
			step(0.1)
			if i % 2 == 0 then marche(i % 4 == 0) end -- il part ou s'arrête pendant le coup
			step(0.4)
		end
		local trois = table.concat(serie, " ")
		check(table.concat(vus, " ") == `{trois} {trois} {trois}`, "baguettes, trois phrases de suite, en marchant comme à l'arrêt : " .. table.concat(vus, " "))
		coup()
		step(0.5)
		enMain("SwordAndShield")
		step(0.3)
		local compte, suivis, enOrdre, dernier = {}, 0, 0, nil
		serie = Tools.ById.SwordAndShield.HitAnimations
		for _ = 1, 60 do
			local nom = coup()
			compte[nom] = (compte[nom] or 0) + 1
			if nom == dernier then suivis += 1 end
			if dernier and table.find(serie, nom) == (table.find(serie, dernier) or 0) % 3 + 1 then enOrdre += 1 end
			dernier = nom
			step(0.45)
		end
		check(suivis == 0 and (compte[serie[1]] or 0) > 0 and (compte[serie[2]] or 0) > 0 and (compte[serie[3]] or 0) > 0 and enOrdre < 50, `épée : les trois coups au hasard, jamais deux fois de suite ({enOrdre} sur 59 dans l'ordre)`)
		enMain("GiantChopsticks")
		step(0.3)
		check(coup() == Tools.ById.GiantChopsticks.HitAnimations[1], "baguettes reprises : la phrase repart du premier coup")
	end
	if MODE == "duree" then
		-- Cadence, moment du coup et coup suivant, mêmes clics avec des coups de 0,6 puis de 0,8 s. -----------------------------------------
		local function regle(longueur, impact)
			for name in neufs do CLIPS[name][1], CLIPS[name][2].Impact = longueur, impact end
			for _, p in PISTES do
				if neufs[p.track.nom] then p.track.Length = longueur end
			end
		end
		-- `n` clics toutes les `periode` s ; rend l'heure de chaque coup envoyé et de chaque son d'impact, après le premier clic.
		local function rafale(longueur, impact, n, periode)
			regle(longueur, impact)
			step(1.5)
			local debut, coups, sons, noms = now(), {}, {}, {}
			for _ = 1, n do
				table.insert(noms, coup())
				step(periode)
			end
			step(1.5)
			for _, at in envois do if at >= debut then table.insert(coups, at - debut) end end
			for _, s in SOUND_LOG do if s.t >= debut and string.sub(s.name, 1, 9) == "HitWindow" then table.insert(sons, s.t - debut) end end
			return coups, sons, noms
		end
		local function pareil(a, b)
			if #a ~= #b then return false end
			for i, at in a do if math.abs(at - b[i]) > 1e-6 then return false end end
			return true
		end
		marche(false)
		for _, id in { "MochiMallet", "SwordAndShield", "GiantChopsticks", "BatteringRam" } do
			enMain(id)
			step(0.5)
			for _, rythme in { { 6, 1.2 }, { 10, 0.5 }, { 15, 0.2 }, { 21, 0.15 } } do
				local n, periode = rythme[1], rythme[2]
				local a, sa = rafale(0.6, 0.267, n, periode)
				local b, sb, noms = rafale(0.8, 0.267, n, periode)
				local attendus = if periode >= 0.2 then n else nil -- plus vite que 5 par seconde : le plafond, le dernier clic gardé
				check(pareil(a, b) and pareil(sa, sb) and (attendus == nil or #b == attendus), `{id}, {n} clics toutes les {periode} s : {#b} coups et {#sb} sons, aux mêmes images qu'à 0,6 s ({#a}, {#sa})`)
				local serres = 0
				for i = 2, #b do if b[i] - b[i - 1] < 0.2 - 0.02 then serres += 1 end end
				if periode >= 0.3 then
					check(#sb == n and math.abs(b[1] - 0.267) < 0.035 and math.abs(sb[1] - b[1]) < 0.02, `{id}, toutes les {periode} s : un son par coup, le coup part avec l'Impact ({string.format("%.3f", b[1])} s)`)
				else
					check(serres == 0 or periode < 0.2, `{id}, toutes les {periode} s : jamais deux coups à moins de 0,2 s`)
				end
				local suivis = 0
				for i = 2, #noms do if noms[i] == noms[i - 1] and noms[i] ~= "?" then suivis += 1 end end
				check(suivis == 0, `{id}, toutes les {periode} s : le coup suivant est toujours un autre`)
			end
		end
		-- Fin d'un coup de 0,8 s : l'attente revient, rien ne reste.
		rafale(0.8, 0.267, 1, 0.5)
		local reste = 0
		for _, p in PISTES do if neufs[p.track.nom] and p.track.IsPlaying then reste += 1 end end
		check(reste == 0, "coup de 0,8 s fini : plus aucun coup ne joue")
		-- Un Impact plus tardif : le coup part au plus tard à Shatter.Hit.ImpactMaxWait (0,3 s) ; au-delà, son et coup se séparent.
		local a, sa = rafale(0.8, 0.283, 1, 0.5)
		check(math.abs(sa[1] - a[1]) < 0.02, string.format("Impact à 0,283 s : coup à %.3f s, son à %.3f s, ensemble", a[1], sa[1]))
		a, sa = rafale(0.8, 0.45, 1, 0.5)
		check(math.abs(a[1] - 0.3) < 0.035 and sa[1] - a[1] > 0.1, string.format("Impact à 0,45 s : le coup part à %.3f s, le son à %.3f s", a[1], sa[1]))
		print(string.format("  mesure : Impact à 0,45 s : dégâts et éclats à %.3f s, son et contact de l'arme à %.3f s", a[1], sa[1]))
	end
	local bad = {}
	for _, line in LOG do
		if line.kind == "WARN" and (string.find(line.text, "erreur", 1, true) or string.find(line.text, "attempt", 1, true)) then table.insert(bad, line.text) end
	end
	check(#bad == 0, "aucune erreur dans la sortie " .. table.concat(bad, " | "))
end

local ok, err = xpcall(main, function(e) return tostring(e) .. "\n" .. debug.traceback() end)
if not ok then
	FAILS += 1
	print("  ÉCHEC erreur : " .. tostring(err))
end
summary()
