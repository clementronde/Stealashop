---------------------------------------------------------------- scénarios pistesarmes (voir run.sh)
-- Fichiers d'animation : prêts 0,5 s après la première demande (préchargement ou chargement d'une piste). Une piste neuve ne donne rien
-- avant 0,05 s, même fichier prêt : V0 du banc, pour qu'un chargement au premier coup se voie. Au-delà de 256 pistes vivantes sur un
-- Animator, une piste neuve ne joue pas (Roblox).
local PRET, NEUVE, LIMITE = 0.5, 0.05, 256
local FICHIER = {} -- [nom] = heure où il est prêt
local VIVANTES, SOMMET = {}, {} -- [Animator] = nombre, nombre le plus haut
local TRACE = {}
local function trace(kind, name, extra)
	table.insert(TRACE, string.format("%.4f %s %s %s", now(), kind, name, extra or ""))
end
local function demande(name)
	FICHIER[name] = FICHIER[name] or now() + PRET
end
do
	local real = Methods.LoadAnimation
	function Methods.LoadAnimation(self, animation)
		local track, name = real(self, animation), animation.Name
		demande(name)
		VIVANTES[self] = (VIVANTES[self] or 0) + 1
		SOMMET[self] = math.max(SOMMET[self] or 0, VIVANTES[self])
		local refusee = MODE ~= "avant" and VIVANTES[self] > LIMITE -- « avant » : l'idéal, sans la limite
		local prete, detruite = math.max(FICHIER[name], now() + NEUVE), false
		local tick, play, stop, weight, speed = track.Tick, track.Play, track.Stop, track.AdjustWeight, track.AdjustSpeed
		function track.Tick(dt)
			if now() >= prete and not detruite then tick(dt) end
		end
		function track.Play(_, fade, w, s)
			if refusee or detruite then return end
			play(track, fade, w, s)
			trace("joue", name, `{tostring(fade)} {tostring(w)} {tostring(s)}`)
		end
		function track.Stop(_, fade)
			if track.IsPlaying then trace("arrête", name, tostring(fade)) end
			stop(track, fade)
		end
		function track.AdjustWeight(_, w, fade) trace("poids", name, `{w} {tostring(fade)}`) weight(track, w) end
		function track.AdjustSpeed(_, s) trace("vitesse", name, tostring(s)) speed(track, s) end
		function track.Destroy()
			if not detruite then
				detruite, track.IsPlaying = true, false
				VIVANTES[self] -= 1
			end
		end
		return track
	end
	local client = games.client
	local service = client.GetService
	client.GetService = function(self, name)
		if name == "ContentProvider" then
			return { PreloadAsync = function(_, list) for _, animation in list do demande(animation.Name) end end }
		end
		return service(self, name)
	end
end

local function main()
	local function known(inst, key, value)
		rawget(inst, "_known")[key] = true
		if rawget(inst, "_props")[key] == nil then rawget(inst, "_props")[key] = value end
	end
	for _, gui in ReplicatedStorage.Assets.UI:GetDescendants() do
		if gui:IsA("BillboardGui") then known(gui, "SizeOffset", Vector2.new(0, 0)) end
	end
	local cam = Workspace.CurrentCamera
	known(cam, "ViewportSize", Vector2.new(1280, 720))
	known(cam, "WorldToViewportPoint", function() return Vector3.new(640, 360, 10), true end)
	SOURCES["client/Controllers/AnimationController.luau"] = REAL_ANIMATION_CONTROLLER

	-- Tout le contrat posé, les 7 noms à venir compris -------------------------------------------------------------
	local Contract = requireModule(MODULES["shared/Contract/Animations.luau"], "client")
	local animations = folder(folder(assets, "Animations"), "Player")
	for index, spec in Contract.Player do
		if string.sub(spec.Name, 1, 9) == "ToolIdle_" then CLIPS[spec.Name] = { 2, {}, {}, true } end -- une attente boucle
		new("Animation", { Name = spec.Name, AnimationId = "rbxassetid://" .. (1000 + index) }, animations)
	end
	check(#Contract.Player == 351, `contrat du joueur : {#Contract.Player} animations posées (351 attendues, 343, 7 à venir et SwingBat_Full)`)
	local soundFolder = folder(assets.Sounds, "Player")
	new("Sound", { Name = "HitWindow_Impact" }, soundFolder)
	new("Sound", { Name = "HitWindowHeavy_Impact" }, soundFolder)

	-- Le reste de ce que porte l'Animator : le script Animate (20 pistes, une par tenue vue, une en cours) et l'ouverture d'un colis (12).
	local function animate(character)
		local animator = character.Humanoid:FindFirstChildOfClass("Animator")
		local script = new("LocalScript", { Name = "Animate" }, character)
		local slot = new("StringValue", { Name = "toolnone" }, script)
		for i = 1, 32 do animator:LoadAnimation(new("Animation", { Name = "Roblox_" .. i, AnimationId = "rbxassetid://" .. i })) end
		local vues, enCours = {}, nil
		slot.ChildAdded:Connect(function(animation)
			local id = animation.AnimationId
			if not vues[id] then
				vues[id] = true
				animator:LoadAnimation(animation)
			end
			if enCours then enCours:Destroy() end
			enCours = animator:LoadAnimation(animation)
		end)
		new("Animation", { Name = "ToolNoneAnim", AnimationId = "rbxassetid://507768375" }, slot)
		return animator
	end
	local animator = animate(LOCAL.Character)

	local WS = requireModule(MODULES["server/Services/WindowService.luau"], "server")
	WS.Init()
	taskLib.spawn(WS.Start)
	local bodyState = Enum.HumanoidStateType.Running
	Methods.GetState = function() return bodyState end
	local realDescendant = Methods.IsDescendantOf
	Methods.IsDescendantOf = function(self, ancestor)
		return ancestor == games.client or ancestor == games.server or realDescendant(self, ancestor)
	end
	local humanoid, root = LOCAL.Character.Humanoid, LOCAL.Character.HumanoidRootPart
	known(humanoid, "MoveDirection", Vector3.zero)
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
	local Tools = requireModule(MODULES["shared/Config/Tools.luau"], "client")
	check(#Tools.List == 39, `{#Tools.List} armes (39 attendues)`)

	local envois = {}
	local hitWindow = FAKE_NET.Client.HitWindow
	local realFire = hitWindow.Fire
	hitWindow.Fire = function(self, id, ...)
		table.insert(envois, now())
		trace("coup envoyé", tostring(id))
		return realFire(self, id, ...)
	end
	local tool
	local function enMain(id) -- l'arme quitte la main, `id` y arrive
		if tool then
			tool:Destroy()
			tool = nil
		end
		if id then
			tool = new("Tool", { Name = id })
			tool:SetAttribute("ToolId", id)
			tool.Parent = LOCAL.Character
		end
	end
	local function marche(on) rawget(humanoid, "_props").MoveDirection = if on then Vector3.new(1, 0, 0) else Vector3.zero end
	local function sons(t)
		local n = 0
		for _, e in SOUND_LOG do
			if e.t >= t and string.sub(e.name, 1, 9) == "HitWindow" then n += 1 end
		end
		return n
	end
	local function coups(t)
		local n = 0
		for _, at in envois do n += if at >= t then 1 else 0 end
		return n
	end

	if MODE == "avant" or MODE == "apres" then
		-- Le même joueur, geste pour geste, avant et après : run.sh compare les deux journaux ligne à ligne. ------------
		step(0.3)
		enMain("Fists")
		tool.Activated:Fire() -- premier clic de la partie, fichiers pas encore tous là
		step(1)
		local bons = 0
		for index, def in Tools.List do
			-- Achat ou Equip : l'attribut et l'outil arrivent ensemble, dans un ordre ou dans l'autre.
			if index % 2 == 0 then LOCAL:SetAttribute("EquippedTool", def.Id) end
			enMain(def.Id)
			step(1 / 60)
			LOCAL:SetAttribute("EquippedTool", def.Id)
			step(0.1)
			local t = now()
			for _ = 1, 3 do
				tool.Activated:Fire()
				step(0.35)
			end
			marche(true)
			step(0.2)
			for _ = 1, 3 do
				tool.Activated:Fire()
				step(0.35)
			end
			marche(false)
			step(0.2)
			-- Rangée puis reprise (touche 1) : le clic part dans la même image.
			enMain(nil)
			step(0.4)
			enMain(def.Id)
			tool.Activated:Fire()
			step(0.05)
			marche(true) -- et le joueur s'en va pendant le coup
			step(0.6)
			marche(false)
			step(0.4)
			if coups(t) == 7 and sons(t) == 7 then bons += 1 else check(false, `{def.Id} : {coups(t)} coups, {sons(t)} sons pour 7 clics`) end
		end
		check(bons == 39, `{bons} armes sur 39 : 7 clics, 7 coups envoyés, 7 sons d'impact`)
		-- Les premières armes, libérées entre-temps.
		for _, id in { "Plunger", "Wrench", "FishBone", "MochiMallet" } do
			LOCAL:SetAttribute("EquippedTool", id)
			enMain(id)
			step(0.1)
			local t = now()
			tool.Activated:Fire()
			step(0.7)
			check(coups(t) == 1 and sons(t) == 1, `{id} reprise à la fin : {coups(t)} coup, {sons(t)} son (1 et 1 attendus)`)
		end
		-- Une arme prise par la main seule (attribut en retard).
		enMain("Machete")
		step(0.1)
		tool.Activated:Fire()
		step(0.7)
		-- Équipée d'abord, prise en main ensuite : le clic part dans l'image où elle arrive.
		enMain(nil)
		LOCAL:SetAttribute("EquippedTool", "Anchor")
		step(0.3)
		enMain("Anchor")
		tool.Activated:Fire()
		step(0.7)
		for _, line in TRACE do print("JOURNAL " .. line) end
	else
		-- Combien de pistes vivent sur l'Animator du joueur ------------------------------------------------------------
		step(1)
		local depart = VIVANTES[animator]
		if not ON then
			check(depart == 385, `coupé : {depart} pistes à l'apparition (385 : les 351 du contrat et 34 d'ailleurs), au-delà des 256`)
		else
			-- 48 hors armes (SwingBat_Full comprise), 6 des poings (3 coups, 2 corps entier, la joie), 34 d'ailleurs, et l'attente des 4 armes HoldIdle (24/12, banc armes14).
			check(depart == 92, `apparition, poings équipés : {depart} pistes (92 attendues)`)
			local function change(id)
				LOCAL:SetAttribute("EquippedTool", id)
				enMain(id)
				step(0.2)
				tool.Activated:Fire()
				step(0.5)
			end
			for _, id in { "Plunger", "Machete", "Pickaxe", "MagmaHammer", "MochiMallet", "GiantChopsticks", "CatPaw", "BeardedAxe", "BatteringRam", "Hammerhead" } do change(id) end
			check(SOMMET[animator] <= 200, `dix changements d'arme : {SOMMET[animator]} pistes au plus (200 au plus)`)
			for _, def in Tools.List do change(def.Id) end
			check(SOMMET[animator] <= 200, `les 39 armes l'une après l'autre : {SOMMET[animator]} pistes au plus (200 au plus)`)
			for _, def in Tools.List do change(def.Id) end
			local deux = SOMMET[animator]
			for _, def in Tools.List do change(def.Id) end
			check(deux <= 200 and SOMMET[animator] == deux, `deux tours de plus : {deux} au plus, et le sommet ne monte plus ({SOMMET[animator]})`)
			local prise = 0
			AC.OnMarker("Grab", "Grab", function() prise += 1 end)
			CLIPS.Grab = nil
			local grab = AC.PlayPlayer("Grab")
			check(grab ~= nil and grab.IsPlaying, "après tout ça, Grab se joue")
			-- Une piste qui joue ne se libère pas ; libérée puis reprise, elle garde ses branchements, une seule fois.
			local AnimPlayer = requireModule(MODULES["shared/Anim/AnimPlayer.luau"], "client")
			local anims = AnimPlayer.new(animator, animations, Contract.Player, "Banc", function() return true end)
			local vus = 0
			anims:OnMarker("Hit_Axe_DiagUp", "Impact", function() vus += 1 end)
			check(next(anims.tracks) == nil and anims:LoadAll() == 0, "à la demande : ni OnMarker ni LoadAll ne chargent")
			local piste = anims:Play("Hit_Axe_DiagUp")
			check(anims:Unload("Hit_Axe_DiagUp") == false and piste.IsPlaying, "Unload : une piste qui joue reste")
			step(0.6)
			check(vus == 1 and anims:Unload("Hit_Axe_DiagUp") == true and anims.tracks.Hit_Axe_DiagUp == nil, `Unload : finie, elle part ({vus} marqueur)`)
			anims:Play("Hit_Axe_DiagUp")
			step(0.6)
			check(vus == 2, `reprise : son marqueur une seule fois de plus ({vus})`)
			anims:Destroy()
		end
		-- Réapparition : un Animator neuf, l'arme équipée déjà prête.
		if ON then
			LOCAL:SetAttribute("EquippedTool", "ObsidianAxe")
			enMain(nil)
			local old = LOCAL.Character
			LOCAL.CharacterRemoving:Fire(old)
			local model = new("Model", { Name = "Ironix" })
			new("Part", { Name = "HumanoidRootPart", Size = Vector3.new(2, 2, 1), CFrame = root.CFrame }, model)
			humanoid = new("Humanoid", {}, model)
			new("Animator", {}, humanoid)
			known(humanoid, "MoveDirection", Vector3.zero)
			known(model.HumanoidRootPart, "AssemblyLinearVelocity", Vector3.zero)
			local fresh = animate(model)
			model.Parent = Workspace
			LOCAL.Character = model
			LOCAL.CharacterAdded:Fire(model)
			step(0.3)
			check(VIVANTES[fresh] == 92, `réapparition : {VIVANTES[fresh]} pistes (92 : 47, les 7 de la hache d'obsidienne, 34 d'ailleurs, 4 attentes tenues)`)
			enMain("ObsidianAxe")
			local t = now()
			tool.Activated:Fire()
			step(0.6)
			check(coups(t) == 1 and sons(t) == 1, `réapparition : premier coup, {coups(t)} envoyé, {sons(t)} son`)
		end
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
