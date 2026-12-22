---------------------------------------------------------------- scénarios armes2212
-- Masse, pioche et rame : 0,6 s, Impact à 0,267 s (note de Clément) ; les autres coups : 0,4 s et 0,133 s (défaut de
-- coups2212/pre.luau).
for _, name in { "Sledge_Overhead", "Sledge_Side", "Sledge_Rising", "Pickaxe_Dig", "Pickaxe_Side", "Pickaxe_Rip", "Oar_Row", "Oar_Slap", "Oar_Push" } do
	CLIPS["Hit_" .. name] = { 0.6, { Impact = 0.267 } }
	CLIPS["Hit_" .. name .. "_Full"] = { 0.6, { Impact = 0.267 } }
end

-- Attendus, à la main. { coups d'avant, coups propres (nil : les mêmes), attente d'avant, attente propre, son }. "-" : toolnone.
local LIGHT = { "Hit_Light_Overhead", "Hit_Light_Side", "Hit_Light_Backhand" }
local CROWBAR = { "Hit_Crowbar_Overhead", "Hit_Crowbar_Thrust", "Hit_Crowbar_Side" }
local SLEDGE = { "Hit_Sledge_Overhead", "Hit_Sledge_Side", "Hit_Sledge_Rising" }
local AXE = { "Hit_Axe_DiagDown", "Hit_Axe_DiagBack", "Hit_Axe_DiagUp" }
local L, H = "HitWindow_Impact", "HitWindowHeavy_Impact"
local NEW = { -- les onze armes de L-998
	Plunger = { { "Hit_Plunger_Stick", "Hit_Plunger_Jab", "Hit_Plunger_Swat" }, nil, "ToolIdle_Shoulder", "ToolIdle_Plunger", L },
	FryingPan = { { "Hit_Pan_Flat", "Hit_Pan_Overhead", "Hit_Pan_Backhand" }, nil, "ToolIdle_Shoulder", "ToolIdle_FryingPan", L },
	Wrench = { LIGHT, nil, "-", "ToolIdle_Wrench", L },
	Machete = { LIGHT, { "Hit_Machete_DiagDown", "Hit_Machete_Slice", "Hit_Machete_DiagUp" }, "ToolIdle_Machete", "ToolIdle_Machete", L },
	TikiClub = { CROWBAR, { "Hit_Tiki_Smash", "Hit_Tiki_Swing", "Hit_Tiki_Uppercut" }, "ToolIdle_TikiClub", "ToolIdle_TikiClub", L },
	StoneAxe = { CROWBAR, { "Hit_StoneAxe_Chop", "Hit_StoneAxe_Side", "Hit_StoneAxe_Wild" }, "ToolIdle_Shoulder", "ToolIdle_StoneAxe", L },
	Crowbar = { CROWBAR, nil, "ToolIdle_ShoulderBar", "ToolIdle_Crowbar", L },
	Pickaxe = { SLEDGE, { "Hit_Pickaxe_Dig", "Hit_Pickaxe_Side", "Hit_Pickaxe_Rip" }, "ToolIdle_Shoulder", "ToolIdle_Pickaxe", H },
	ShipOar = { SLEDGE, { "Hit_Oar_Row", "Hit_Oar_Slap", "Hit_Oar_Push" }, "ToolIdle_ShipOar", "ToolIdle_ShipOar", H },
	Sledgehammer = { SLEDGE, nil, "ToolIdle_Shoulder", "ToolIdle_Sledgehammer", H },
	Chainsaw = { { "Hit_Chainsaw_Cut", "Hit_Chainsaw_Sweep", "Hit_Chainsaw_Rise" }, nil, "ToolIdle_ShoulderGrinder", "ToolIdle_Chainsaw", H },
}
-- Les neuf armes de L-1008 (banc armes9) : aucune de leurs animations propres n'est posée ici, elles gardent celles d'avant.
local SAME = { -- les autres : rien ne change, jamais de *_Full (sauf les poings, L-988)
	Shovel = { CROWBAR, nil, "ToolIdle_ShoulderBar", nil, L },
	CactusClub = { CROWBAR, nil, "ToolIdle_Shoulder", nil, L },
	IcePick = { CROWBAR, nil, "ToolIdle_Shoulder", nil, L },
	MagmaHammer = { SLEDGE, nil, "ToolIdle_Shoulder", nil, H },
	Hammer = { { "Hit_Hammer_Chop", "Hit_Hammer_Side", "Hit_Hammer_Backhand" }, nil, "ToolIdle_Shoulder", nil, H },
	Anchor = { { "Hit_Anchor_Overhead", "Hit_Anchor_Side", "Hit_Anchor_Rising" }, nil, "ToolIdle_Shoulder", nil, H },
	FireAxe = { AXE, nil, "ToolIdle_Shoulder", nil, H },
	ObsidianAxe = { AXE, nil, "ToolIdle_Shoulder", nil, H },
	AngleGrinder = { { "Hit_Grinder_Cut", "Hit_Grinder_Sweep", "Hit_Grinder_Rise" }, nil, "ToolIdle_ShoulderGrinder", nil, H },
	Fists = { { "Hit_Fists_Jab", "Hit_Fists_Hook" }, nil, "-", nil, L },
}
local BODY = { Fists = true, Plunger = true } -- L-988 : corps entier déjà là, quel que soit WeaponOwnAnims

-- Durée du banc : « dev », « partiel » et « vide » ne changent que les armes de L-998 ; un mutant se juge sur quelques armes.
if MODE == "dev" or MODE == "partiel" or MODE == "vide" or MUTANT then
	SAME = {}
end
local IMPACTS = { { "Sledgehammer", 0.267, 0.1 }, { "Pickaxe", 0.267, 0.1 }, { "ShipOar", 0.267, 0.1 }, { "Chainsaw", 0.133, 0.1 }, { "Machete", 0.133, 0.04 }, { "TikiClub", 0.133, 0.04 }, { "StoneAxe", 0.133, 0.04 }, { "FryingPan", 0.133, 0.04 }, { "Wrench", 0.133, 0.04 }, { "Crowbar", 0.133, 0.04 } }
local ALL = table.clone(NEW)
if MUTANT then
	NEW = { Machete = ALL.Machete, Wrench = ALL.Wrench, Chainsaw = ALL.Chainsaw }
	if MODE == "partiel" then
		NEW = { FryingPan = ALL.FryingPan }
	end
	IMPACTS = { { "Chainsaw", 0.133, 0.1 } }
end

local function main()
	print("== Banc armes2212, scénario " .. MODE)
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

	-- Objets Animation posés ----------------------------------------------------------------------------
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
	for _, name in { "HitWindow", "HitWindowHeavy", "Hit_Fists_Kick", "Hit_Fists_Finish", "Hit_Plunger_Finish", "TreadmillRun", "Sleep", "ToolIdle_Shoulder", "ToolIdle_ShoulderBar", "ToolIdle_ShoulderGrinder", "ToolIdle_ShipOar", "ToolIdle_Machete", "ToolIdle_TikiClub" } do
		pose(name)
	end
	for id in BODY do
		for _, name in if id == "Fists" then { "Hit_Fists_Jab", "Hit_Fists_Hook" } else ALL.Plunger[1] do
			pose(name .. "_Full")
		end
	end
	for _, list in { ALL, SAME } do
		for _, row in list do
			for _, name in row[1] do
				pose(name)
			end
		end
	end
	local MISSING = {}
	if MODE == "dev" then
		for _, list in { LIGHT, CROWBAR, SLEDGE } do
			for _, name in list do
				MISSING[name .. "_Full"] = true
			end
		end
	elseif MODE == "partiel" then
		for _, name in { "Hit_Pan_Flat_Full", "Hit_Tiki_Swing", "ToolIdle_FryingPan_Full", "ToolIdle_Sledgehammer", "ToolIdle_Wrench", "ToolIdle_Wrench_Full" } do
			MISSING[name] = true
		end
	end
	local fresh = {} -- les 64 lignes de Clément
	local freshCount = 0
	for line in string.gmatch(CONTRAT, "[^\n]+") do
		local name = string.match(line, 'Name = "([%w_]+)"')
		fresh[name] = line
		freshCount += 1
		if MODE ~= "vide" and not MISSING[name] then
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

	-- 1. Le tableau --------------------------------------------------------------------------------------
	local OWN = MODE ~= "vide" and MODE ~= "coupe"
	local function hitNames(id, row, moving)
		local list, full = row[1], BODY[id]
		if OWN and NEW[id] then
			full = true
			if row[2] then
				if MISSING[row[2][1]] or MISSING[row[2][2]] or MISSING[row[2][3]] then
					full = false -- un coup propre absent : la série d'avant
				else
					list = row[2]
				end
			end
		end
		local out = {}
		for _, name in list do
			table.insert(out, if full and not moving and not MISSING[name .. "_Full"] then name .. "_Full" else name)
		end
		table.sort(out)
		return table.concat(out, " ")
	end
	local function idleName(row, moving)
		local own = row[4]
		if not OWN or own == nil then
			return row[3]
		end
		if not moving and not MISSING[own .. "_Full"] then
			return own .. "_Full"
		end
		return if MISSING[own] then row[3] else own
	end
	for _, list in { NEW, SAME } do
		local ids = {}
		for id in list do
			table.insert(ids, id)
		end
		table.sort(ids)
		for _, id in ids do
			local row = list[id]
			equip(id)
			for _, moving in { false, true } do
				local place = if moving then "marche" else "arrêt"
				walk(moving)
				local want, got = idleName(row, moving), idle()
				check(got == want, `{id}, {place}, attente : {got} (attendu {want})`)
				local t = now()
				local expected = hitNames(id, row, moving)
				local clicks = 0
				-- Tirage au hasard : au moins 5 coups, puis jusqu'à avoir vu toute la série (40 au plus).
				while clicks < 5 or (clicks < 40 and #hits(t) < #expected) do
					clicks += 1
					tool.Activated:Fire()
					step(0.45)
				end
				step(0.2)
				local seen = hits(t)
				check(seen == expected, `{id}, {place}, coups : {seen} (attendu {expected})`)
				local own, other = sounds(t, row[5]), sounds(t, if row[5] == L then H else L)
				check(own == clicks and other == 0 and sentSince(t) == clicks, `{id}, {place} : {clicks} clics, {sentSince(t)} coups envoyés, {own} sons {row[5]}, {other} autres`)
				check(idle() == want, `{id}, {place} : l'attente revient après les coups`)
			end
			walk(false)
		end
	end
	check(#requireModule(MODULES["shared/Config/Tools.luau"], "client").List == 21, "les 21 armes sont dans le tableau")

	-- 2. Moment de l'impact et arrêt sur image --------------------------------------------------------------
	for _, case in IMPACTS do
		local id, at, stop = case[1], case[2], case[3]
		equip(id)
		local wrong = nil
		for _ = 1, 6 do
			local t = now()
			tool.Activated:Fire()
			local name = PLAYS[#PLAYS].name
			local track = TRACKS[name]
			local froze, thawed = nil, nil
			for _ = 1, 30 do
				step(1 / 60)
				if track.Speed == 0 then
					froze = froze or now()
				elseif froze then
					thawed = thawed or now()
				end
			end
			local delay = (sent[#sent] or 0) - t
			local held = if froze and thawed then thawed - froze else 0
			if math.abs(delay - at) > 0.02 or math.abs(held - stop) > 0.018 then
				wrong = `{name} : impact à {delay} s, arrêt {held} s`
			end
			step(0.2)
		end
		check(wrong == nil, `{id} : impact à {at} s, arrêt sur image de {stop} s {wrong or ""}`)
	end

	-- 3. Il part pendant son coup : le haut du corps prend la suite, un seul coup, un seul son -----------------
	for _, id in { "Machete", "Sledgehammer", "Crowbar", "ShipOar" } do
		equip(id)
		step(0.5)
		local t = now()
		tool.Activated:Fire()
		local first = PLAYS[#PLAYS].name
		step(0.08)
		walk(true, 0.05)
		local full = string.sub(first, -5) == "_Full"
		local base = if full then string.sub(first, 1, -6) else first
		check(TRACKS[base].IsPlaying and TRACKS[base].Weight >= 0.99 and (not full or TRACKS[first].Weight <= 0.02), `{id} : {first}, puis {base} en marchant`)
		check(idle() == idleName(ALL[id], true), `{id} : attente de marche dessous`)
		step(0.7)
		check(sentSince(t) == 1 and sounds(t, ALL[id][5]) == 1, `{id} : un coup, un son`)
		walk(false)
	end

	-- 4. La joie reste aux poings et à la ventouse ----------------------------------------------------------
	for _, id in { "Machete", "Wrench", "Pickaxe", "Plunger" } do
		equip(id)
		WS.Rebuild(A)
		power(1e6)
		step(1)
		local t = now()
		tool.Activated:Fire()
		step(2)
		local broken = controllers.WindowController.GetWindow(A):GetAttribute("Broken") == true
		local finish = string.find(hits(t), "_Finish", 1, true) ~= nil
		check(broken and finish == (id == "Plunger"), `{id} casse la vitre : {hits(t)}`)
	end

	-- 5. L'attente corps entier laisse la place --------------------------------------------------------------
	equip("Chainsaw")
	local WANT = if OWN then "ToolIdle_Chainsaw_Full" else "ToolIdle_ShoulderGrinder"
	local UPPER = if OWN then "ToolIdle_Chainsaw" else "ToolIdle_ShoulderGrinder"
	check(idle() == WANT, "tronçonneuse, à l'arrêt : " .. idle())
	if OWN then
		local track = TRACKS.ToolIdle_Chainsaw_Full
		check(track.Priority == Enum.AnimationPriority.Movement, "priorité Movement : au-dessus d'Animate, sous les coups")
	end
	bodyState = Enum.HumanoidStateType.Freefall
	step(0.1)
	check(idle() == UPPER, "en l'air : haut du corps seul, " .. idle())
	bodyState = Enum.HumanoidStateType.Running
	step(0.1)
	check(idle() == WANT, "retombé : " .. idle())
	root.AssemblyLinearVelocity = Vector3.new(6, 0, 0)
	step(0.1)
	check(idle() == UPPER, "il glisse encore (6 studs/s) : haut du corps seul")
	root.AssemblyLinearVelocity = Vector3.zero
	step(0.1)
	LOCAL:SetAttribute("TrainingMachine", "Treadmill")
	step(0.1)
	check(idle() == UPPER and TRACKS.TreadmillRun.IsPlaying, "sur le tapis : TreadmillRun garde le corps")
	LOCAL:SetAttribute("TrainingMachine", nil)
	step(0.1)
	check(idle() == WANT, "descendu du tapis : " .. idle())
	AC.PlayPlayer("Sleep")
	step(0.1)
	check(idle() == UPPER and TRACKS.Sleep.IsPlaying, "endormi (AFK) : Sleep garde le corps")
	AC.StopPlayer("Sleep")
	step(0.2)
	check(idle() == WANT, "réveillé : " .. idle())
	equip("Shovel")
	check(idle() == "ToolIdle_ShoulderBar", "pelle : " .. idle())
	equip("Machete")
	equip(nil)
	check(idle() == "-", "mains vides : toolnone de Roblox")
	equip("Machete")
	LOCAL.CharacterRemoving:Fire(LOCAL.Character)
	step(0.2)
	check(idle() == "ToolIdle_Machete", "personnage parti : plus d'attente corps entier")
	LOCAL.CharacterAdded:Fire(LOCAL.Character)
	step(0.3)
	check(idle() == (if OWN then "ToolIdle_Machete_Full" else "ToolIdle_Machete"), "réapparu, machette en main : " .. idle())

	-- 6. Contrat : les 64 lignes de Clément, réglage par réglage ----------------------------------------------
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
	check(freshCount == 64 and #wrong == 0, `{freshCount} noms de Clément au contrat, comme dans ses notes {table.concat(wrong, " ")}`)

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
