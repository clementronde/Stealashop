---------------------------------------------------------------- scénarios armes9
-- Durées et Impact : note de Clément (deux mains 0,6 s et 0,267 s ; haches 0,4 s et 0,167 s ; meuleuse et piolet 0,4 s et 0,133 s,
-- le défaut de coups2212/pre.luau) ; marteau 0,3 s et 0,1 s (L-573).
local function clip(length, impact, names)
	for _, name in names do
		CLIPS["Hit_" .. name] = { length, { Impact = impact } }
		CLIPS["Hit_" .. name .. "_Full"] = { length, { Impact = impact } }
	end
end
clip(0.6, 0.267, { "Shovel_Slap", "Shovel_Side", "Shovel_Scoop", "Cactus_Slam", "Cactus_Swipe", "Cactus_Uppercut", "Magma_Meteor", "Magma_Sweep", "Magma_Erupt", "Anchor_Overhead", "Anchor_Side", "Anchor_Rising", "Sledge_Overhead", "Sledge_Side", "Sledge_Rising" })
clip(0.4, 0.167, { "Axe_DiagDown", "Axe_DiagBack", "Axe_DiagUp", "Obsidian_Cleave", "Obsidian_Reap", "Obsidian_Rise" })
clip(0.3, 0.1, { "Hammer_Chop", "Hammer_Side", "Hammer_Backhand" })

-- Attendus, à la main.
local CROWBAR = { "Hit_Crowbar_Overhead", "Hit_Crowbar_Thrust", "Hit_Crowbar_Side" }
local SLEDGE = { "Hit_Sledge_Overhead", "Hit_Sledge_Side", "Hit_Sledge_Rising" }
local AXE = { "Hit_Axe_DiagDown", "Hit_Axe_DiagBack", "Hit_Axe_DiagUp" }
local L, H = "HitWindow_Impact", "HitWindowHeavy_Impact"
-- old : coups d'avant ; own : coups propres (nil : les mêmes) ; full : ses coups ont une version corps entier ; idleOld, idle ;
-- sound ; stop : arrêt sur image ; at, atOld : Impact après le clic ; base : repli d'avant ; power : puissance.
local ARMS = {
	Shovel = { old = CROWBAR, own = { "Hit_Shovel_Slap", "Hit_Shovel_Side", "Hit_Shovel_Scoop" }, full = true, idleOld = "ToolIdle_ShoulderBar", idle = "ToolIdle_Shovel", sound = L, stop = 0.04, at = 0.267, atOld = 0.133, base = "HitWindow", power = 180 },
	CactusClub = { old = CROWBAR, own = { "Hit_Cactus_Slam", "Hit_Cactus_Swipe", "Hit_Cactus_Uppercut" }, full = true, idleOld = "ToolIdle_Shoulder", idle = "ToolIdle_CactusClub", sound = L, stop = 0.04, at = 0.267, atOld = 0.133, base = "HitWindow", power = 330 },
	IcePick = { old = CROWBAR, own = { "Hit_IcePick_Stab", "Hit_IcePick_Hook", "Hit_IcePick_Cross" }, full = true, idleOld = "ToolIdle_Shoulder", idle = "ToolIdle_IcePick", sound = L, stop = 0.04, at = 0.133, atOld = 0.133, base = "HitWindow", power = 15000 },
	MagmaHammer = { old = SLEDGE, own = { "Hit_Magma_Meteor", "Hit_Magma_Sweep", "Hit_Magma_Erupt" }, full = true, idleOld = "ToolIdle_Shoulder", idle = "ToolIdle_MagmaHammer", sound = H, stop = 0.1, at = 0.267, atOld = 0.267, base = "HitWindowHeavy", power = 200000 },
	Hammer = { old = { "Hit_Hammer_Chop", "Hit_Hammer_Side", "Hit_Hammer_Backhand" }, full = false, idleOld = "ToolIdle_Shoulder", idle = "ToolIdle_Hammer", sound = H, stop = 0.04, at = 0.1, atOld = 0.1, base = "HitWindowHeavy", power = 2000 },
	Anchor = { old = { "Hit_Anchor_Overhead", "Hit_Anchor_Side", "Hit_Anchor_Rising" }, full = true, idleOld = "ToolIdle_Shoulder", idle = "ToolIdle_Anchor", sound = H, stop = 0.1, at = 0.267, atOld = 0.267, base = "HitWindowHeavy", power = 5400 },
	FireAxe = { old = AXE, full = true, idleOld = "ToolIdle_Shoulder", idle = "ToolIdle_FireAxe", sound = H, stop = 0.07, at = 0.167, atOld = 0.167, base = "HitWindowHeavy", power = 60000 },
	ObsidianAxe = { old = AXE, own = { "Hit_Obsidian_Cleave", "Hit_Obsidian_Reap", "Hit_Obsidian_Rise" }, full = true, idleOld = "ToolIdle_Shoulder", idle = "ToolIdle_ObsidianAxe", sound = H, stop = 0.07, at = 0.167, atOld = 0.167, base = "HitWindowHeavy", power = 77000 },
	AngleGrinder = { old = { "Hit_Grinder_Cut", "Hit_Grinder_Sweep", "Hit_Grinder_Rise" }, full = true, idleOld = "ToolIdle_ShoulderGrinder", idle = "ToolIdle_AngleGrinder", sound = H, stop = 0.1, at = 0.133, atOld = 0.133, base = "HitWindowHeavy", power = 100000 },
}
if MUTANT then -- un mutant se juge sur trois armes, assez pour chaque règle
	ARMS = { Shovel = ARMS.Shovel, Hammer = ARMS.Hammer, ObsidianAxe = ARMS.ObsidianAxe }
end
local MISSING = {}
if MODE == "partiel" then
	for _, name in { "Hit_Cactus_Swipe", "Hit_Obsidian_Reap", "Hit_IcePick_Hook_Full", "ToolIdle_Anchor", "ToolIdle_FireAxe_Full", "ToolIdle_MagmaHammer", "ToolIdle_MagmaHammer_Full" } do
		MISSING[name] = true
	end
end
local OWN = MODE == "on" or MODE == "partiel"

local function main()
	print("== Banc armes9, scénario " .. MODE)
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

	-- Objets Animation posés : ceux du DEV d'aujourd'hui, puis les 57 de Clément selon le scénario ----------------
	local posed = {} -- [nom] = id
	local nameOf = {} -- [id] = nom
	local animations = folder(folder(assets, "Animations"), "Player")
	local count = 0
	local function pose(name)
		if posed[name] == nil then
			count += 1
			posed[name] = "rbxassetid://" .. (1000 + count)
			nameOf[posed[name]] = name
			new("Animation", { Name = name, AnimationId = posed[name] }, animations)
		end
	end
	for _, name in { "HitWindow", "HitWindowHeavy", "TreadmillRun", "Sleep", "ToolIdle_Shoulder", "ToolIdle_ShoulderBar", "ToolIdle_ShoulderGrinder" } do
		pose(name)
	end
	for _, arm in ARMS do
		for _, name in arm.old do
			pose(name)
		end
	end
	local fresh = {} -- les 57 lignes de Clément
	local freshCount = 0
	for line in string.gmatch(CONTRAT, "[^\n]+") do
		local name = string.match(line, 'Name = "([%w_]+)"')
		fresh[name] = line
		freshCount += 1
		if MODE == "idvide" then
			new("Animation", { Name = name, AnimationId = if freshCount % 2 == 0 then "" else "rbxassetid://" }, animations)
		elseif MODE ~= "vide" and MODE ~= "videvar" and not MISSING[name] then
			pose(name)
		end
	end
	local soundFolder = folder(assets.Sounds, "Player")
	new("Sound", { Name = L }, soundFolder)
	new("Sound", { Name = H }, soundFolder)

	-- Animate de Roblox, réduit à sa pose « outil en main ».
	local DEFAULT = "rbxassetid://507768375"
	local animate = new("LocalScript", { Name = "Animate" }, LOCAL.Character)
	local slot = new("StringValue", { Name = "toolnone" }, animate)
	new("Animation", { Name = "ToolNoneAnim", AnimationId = DEFAULT }, slot)

	local WS = requireModule(MODULES["server/Services/WindowService.luau"], "server")
	WS.Init()
	taskLib.spawn(WS.Start)
	local humanoid = LOCAL.Character.Humanoid
	local root = LOCAL.Character.HumanoidRootPart
	known(humanoid, "MoveDirection", Vector3.zero)
	known(root, "AssemblyLinearVelocity", Vector3.zero)
	local bodyState = Enum.HumanoidStateType.Running
	Methods.GetState = function()
		return bodyState
	end
	local realDescendant = Methods.IsDescendantOf
	Methods.IsDescendantOf = function(self, ancestor)
		return ancestor == games.client or ancestor == games.server or realDescendant(self, ancestor)
	end
	local controllers = {}
	for _, name in { "WindowController", "ShatterController", "AnimationController", "HitController" } do
		controllers[name] = requireModule(MODULES["client/Controllers/" .. name .. ".luau"], "client")
	end
	controllers.WindowController.Init()
	for _, name in { "WindowController", "ShatterController", "AnimationController", "HitController" } do
		taskLib.spawn(controllers[name].Start)
	end
	step(0.5)
	local AC = controllers.AnimationController
	local A = "STORE_Z1_Superette"

	-- Mesures -------------------------------------------------------------------------------------------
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
			n += if at >= t then 1 else 0
		end
		return n
	end
	local function sounds(t, name)
		local n = 0
		for _, e in SOUND_LOG do
			n += if e.t >= t and e.name == name then 1 else 0
		end
		return n
	end
	local function hits(t)
		local seen, list = {}, {}
		for _, p in PLAYS do
			if p.t >= t and string.sub(p.name, 1, 3) == "Hit" and not seen[p.name] then
				seen[p.name] = true
				table.insert(list, p.name)
			end
		end
		table.sort(list)
		return table.concat(list, " ")
	end
	local tool
	local function equip(id)
		if tool then
			tool:Destroy()
			tool = nil
		end
		if id then
			tool = new("Tool", { Name = id })
			tool:SetAttribute("ToolId", id)
			tool.Parent = LOCAL.Character
		end
		step(0.3)
	end
	local function walk(on, wait)
		rawget(humanoid, "_props").MoveDirection = if on then Vector3.new(1, 0, 0) else Vector3.zero
		step(wait or 0.3)
	end
	-- L'attente vue : la version corps entier si elle joue, sinon celle d'Animate.
	local function idle()
		local full, n = nil, 0
		for name, track in TRACKS do
			if string.sub(name, 1, 9) == "ToolIdle_" and track.IsPlaying then
				full, n = name, n + 1
			end
		end
		if full then
			return if n > 1 then "PLUSIEURS" else full
		end
		local list = slot:GetChildren()
		if #list ~= 1 then
			return "TOOLNONE CASSÉ"
		end
		return if list[1].AnimationId == DEFAULT then "-" else nameOf[list[1].AnimationId]
	end
	root.CFrame = CFrame.new(-3, 3, 15) * CFrame.Angles(0, math.pi, 0)
	local function power(damage)
		DAMAGE[LOCAL] = damage
		LOCAL:SetAttribute("Damage", damage)
	end
	power(0.001)
	step(0.2)

	-- 1. Attente, coups, son : à l'arrêt et en marche ---------------------------------------------------------
	local function hitNames(arm, moving)
		if not VARIANTS then
			return arm.base
		end
		local list, full = arm.old, OWN and arm.full
		if OWN and arm.own then
			if MISSING[arm.own[1]] or MISSING[arm.own[2]] or MISSING[arm.own[3]] then
				full = false -- un coup propre absent : la série d'avant
			else
				list = arm.own
			end
		end
		local out = {}
		for _, name in list do
			table.insert(out, if full and not moving and not MISSING[name .. "_Full"] then name .. "_Full" else name)
		end
		table.sort(out)
		return table.concat(out, " ")
	end
	local function idleName(arm, moving)
		if OWN and not moving and not MISSING[arm.idle .. "_Full"] then
			return arm.idle .. "_Full"
		end
		return if OWN and not MISSING[arm.idle] then arm.idle else arm.idleOld
	end
	local ids = {}
	for id in ARMS do
		table.insert(ids, id)
	end
	table.sort(ids)
	for _, id in ids do
		local arm = ARMS[id]
		equip(id)
		for _, moving in { false, true } do
			local place = if moving then "marche" else "arrêt"
			walk(moving)
			local want, got = idleName(arm, moving), idle()
			check(got == want, `{id}, {place}, attente : {got} (attendu {want})`)
			local t = now()
			local expected = hitNames(arm, moving)
			local clicks = 0
			-- Tirage au hasard : au moins 4 coups, puis jusqu'à avoir vu toute la série (40 au plus).
			while clicks < 4 or (clicks < 40 and #hits(t) < #expected) do
				clicks += 1
				tool.Activated:Fire()
				step(0.3, 30)
			end
			step(0.3, 30)
			local seen = hits(t)
			check(seen == expected, `{id}, {place}, coups : {seen} (attendu {expected})`)
			-- Le repli HitWindow / HitWindowHeavy porte son propre son.
			local sound = if VARIANTS then arm.sound elseif arm.base == "HitWindow" then L else H
			local own, other = sounds(t, sound), sounds(t, if sound == L then H else L)
			check(own == clicks and other == 0 and sentSince(t) == clicks, `{id}, {place} : {clicks} clics, {sentSince(t)} coups envoyés, {own} sons {sound}, {other} autres`)
			check(idle() == want, `{id}, {place} : l'attente revient après les coups`)
		end
		walk(false)
	end

	-- 2. Moment des dégâts, arrêt sur image, cadence -----------------------------------------------------------
	for _, id in ids do
		local arm = ARMS[id]
		equip(id)
		step(0.6)
		local whole = arm.own and OWN and not (MISSING[arm.own[1]] or MISSING[arm.own[2]] or MISSING[arm.own[3]])
		local at = if whole then arm.at else arm.atOld
		if VARIANTS then
			local wrong = nil
			for _ = 1, 3 do
				local t = now()
				tool.Activated:Fire()
				local name = PLAYS[#PLAYS].name
				local track = TRACKS[name]
				local froze, thawed = nil, nil
				for _ = 1, 40 do
					step(1 / 60)
					if track.Speed == 0 then
						froze = froze or now()
					elseif froze then
						thawed = thawed or now()
					end
				end
				local delay = (sent[#sent] or 0) - t
				local held = if froze and thawed then thawed - froze else 0
				if math.abs(delay - at) > 0.02 or math.abs(held - arm.stop) > 0.018 then
					wrong = `{name} : impact à {delay} s, arrêt {held} s`
				end
				step(0.1)
			end
			check(wrong == nil, `{id} : coup {at} s après le clic, arrêt sur image de {arm.stop} s {wrong or ""}`)
		end
		-- Dix clics par seconde pendant 1,2 s : cinq coups par seconde, avec toutes les animations.
		local t = now()
		for _ = 1, 12 do
			tool.Activated:Fire()
			step(0.1)
		end
		step(0.5)
		local first, last, gap, before = nil, nil, math.huge, nil
		for _, when in sent do
			if when >= t then
				first = first or when
				gap = if before then math.min(gap, when - before) else gap
				before, last = when, when
			end
		end
		local n = sentSince(t)
		check((n == 6 or n == 7) and gap >= 0.13, `{id} : {n} coups pour 1,2 s de clics serrés (6 ou 7 attendus), écart minimal {gap} s`)
		print(string.format("    mesure %s %s : premier coup %.3f s, dernier %.3f s, %d coups, %d sons d'impact", MODE, id, first - t, last - t, n, sounds(t, L) + sounds(t, H)))
	end

	-- 3. Il part pendant son coup : le haut du corps prend la suite, un seul coup, un seul son -----------------
	if VARIANTS then
		for _, id in if MUTANT then { "Shovel" } else { "Shovel", "MagmaHammer", "Anchor", "ObsidianAxe", "Hammer" } do
			local arm = ARMS[id]
			equip(id)
			step(0.5)
			local t = now()
			tool.Activated:Fire()
			local first = PLAYS[#PLAYS].name
			step(0.06)
			walk(true, 0.03)
			local full = string.sub(first, -5) == "_Full"
			local base = if full then string.sub(first, 1, -6) else first
			check(TRACKS[base].IsPlaying and TRACKS[base].Weight >= 0.99 and (not full or TRACKS[first].Weight <= 0.02), `{id} : {first}, puis {base} en marchant`)
			step(0.7)
			check(sentSince(t) == 1 and sounds(t, arm.sound) == 1, `{id} : un coup, un son`)
			walk(false)
		end
	end

	-- 4. Config et contrat ----------------------------------------------------------------------------------------
	local Tools = requireModule(MODULES["shared/Config/Tools.luau"], "client")
	local Feel = requireModule(MODULES["shared/Config/AnimFeel.luau"], "client")
	local soundOf = {}
	for _, entry in requireModule(MODULES["shared/Anim/MarkerSounds.luau"], "client").Player do
		if entry.Marker == "Impact" then
			soundOf[entry.Anim] = entry.Sound
		end
	end
	for _, id in ids do
		local arm, def = ARMS[id], Tools.ById[id]
		check(def.Power == arm.power, `{id} : puissance {def.Power} (attendu {arm.power})`)
		check((def.FullHits == true) == arm.full, `{id} : coups corps entier {tostring(def.FullHits)}`)
		local wrong = {}
		for _, old in arm.old do
			if Feel.Hitstop[old] ~= arm.stop or soundOf[old] ~= arm.sound then
				table.insert(wrong, old)
			end
		end
		for index, name in arm.own or arm.old do
			for _, one in if arm.full then { name, name .. "_Full" } else { name } do
				if Feel.Hitstop[one] ~= Feel.Hitstop[arm.old[index]] or soundOf[one] ~= soundOf[arm.old[index]] then
					table.insert(wrong, one)
				end
			end
		end
		check(#wrong == 0, `{id} : arrêt sur image et son du coup d'avant pour chaque coup neuf {table.concat(wrong, " ")}`)
	end
	local specs, twice = {}, {}
	for _, spec in requireModule(MODULES["shared/Contract/Animations.luau"], "client").Player do
		if specs[spec.Name] then
			table.insert(twice, spec.Name)
		end
		specs[spec.Name] = spec
	end
	check(#twice == 0, "aucun nom en double au contrat " .. table.concat(twice, " "))
	local wrong = {}
	for name, line in fresh do
		local spec = specs[name]
		local same = spec ~= nil
			and tostring(spec.Loop) == string.match(line, "Loop = (%w+)")
			and spec.Priority == string.match(line, 'Priority = "(%w+)"')
			and spec.Marker == string.match(line, 'Marker = "(%w+)"')
			and (spec.UpperBodyOnly == true) == (string.find(line, "UpperBodyOnly = true", 1, true) ~= nil)
		if not same then
			table.insert(wrong, name)
		end
	end
	check(freshCount == 57 and #wrong == 0, `{freshCount} noms de Clément au contrat, comme dans sa note {table.concat(wrong, " ")}`)
	check(specs.Hit_Grinder_Cut.UpperBodyOnly == true and specs.Hit_Grinder_Sweep.UpperBodyOnly == true, "Hit_Grinder_Cut et _Sweep : haut du corps au contrat")

	print("\n== Sortie")
	local bad, about = {}, {}
	for _, line in LOG do
		if line.kind == "WARN" then
			if string.find(line.text, "erreur", 1, true) or string.find(line.text, "attempt", 1, true) or string.find(line.text, "n'est pas un marqueur", 1, true) then
				table.insert(bad, line.text)
			end
			for name in fresh do
				if string.find(line.text, name, 1, true) then
					table.insert(about, line.text)
				end
			end
		end
	end
	check(#bad == 0, "aucune erreur dans la sortie " .. table.concat(bad, " | "))
	check(#about == 0, `aucun avertissement sur les noms neufs, posés ou non ({#about}) {about[1] or ""}`)
end

local ok, err = xpcall(main, function(e)
	return tostring(e) .. "\n" .. debug.traceback()
end)
if not ok then
	FAILS += 1
	print("  ÉCHEC erreur : " .. tostring(err))
end
summary()
