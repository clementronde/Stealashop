---------------------------------------------------------------- banc articulations (L-1049, 24/12)
-- Attentes en littéraux : 13 articulations sur 15 deviennent molles (Root et Neck gardés), angles 50 et ±35 (Config/GlassThrow au
-- 24/12), place de la lentille calculée à la main sur le rig ci-dessous.
print("== Banc articulations : chute, relevé et lampe, Motor6D ou AnimationConstraint (L-1049)")
local v = Vector3.new

-- Services voisins bouchonnés (comme a503) ------------------------------------------------------------------------
local function muteRemote()
	local s = newSignal()
	local none = function() end
	return { Connect = function(_, fn) return s:Connect(fn) end, Fire = none, FireAll = none, FireClient = none, FireAllClients = none }
end
local function remotes()
	return setmetatable({}, { __index = function(t, name) local r = muteRemote(); rawset(t, name, r); return r end })
end
FAKE_NET = { Server = remotes(), Client = remotes() }
SOURCES["shared/Net/Net.luau"] = "return FAKE_NET"
SOURCES["shared/Config/ProductIds.luau"] = "return { IsDev = true }"
SOURCES["server/Services/CarryService.luau"] = [==[
return { GetPayload = function() return nil end, IsCarrying = function() return false end, Drop = function() return nil end,
	GetDrop = function() return nil, nil end, Fail = function() end, IsFallenDrop = function() return false end,
	PickUpDrop = function() return false end, OnDropExpired = function() return function() end end }
]==]
SOURCES["server/Services/NightCycleService.luau"] = "return { IsShielded = function() return false end }"
SOURCES["server/Services/StatsService.luau"] = "return { SetSpeedModifier = function() end }"
SOURCES["server/Services/ToolService.luau"] = "return { IsHoldingBat = function() return true end }"
SOURCES["server/Services/AntiCheatService.luau"] = "return { Allow = function() end, Verify = function() return true end }"
SOURCES["server/Services/GlassThrowService.luau"] = "return { IsThrown = function() return false end }"
SOURCES["server/Services/GuardService.luau"] = "return { IsStunned = function() return false end }"
SOURCES["server/Services/TutorialService.luau"] = "return { IsActive = function() return false end }"

local ROOTS = { shared = { ReplicatedStorage, "Shared" }, server = { ServerScriptService, "Server" } }
MODULES = {}
local keys = {}
for key in SOURCES do
	table.insert(keys, key)
end
table.sort(keys)
for _, key in keys do
	local parts = string.split(key, "/")
	local current = ROOTS[parts[1]][1]
	for i, name in parts do
		if i == 1 then
			name = ROOTS[parts[1]][2]
		elseif i == #parts then
			break
		end
		current = current:FindFirstChild(name) or folder(current, name)
	end
	MODULES[key] = moduleScript(current, (string.gsub(parts[#parts], "%.luau$", "")), key)
end
new("Part", { Name = "Floor", Size = v(8000, 1, 8000), CFrame = CFrame.new(0, -0.5, 0), Anchored = true }, Workspace)
folder(Workspace, "Map")

-- Rig R15 ----------------------------------------------------------------------------------------------------------
-- { articulation, pièce du côté de la racine, pièce, place de l'attache dans chacune }. Le coude droit est tourné d'un quart de
-- tour autour de Y : l'ordre des produits de la chaîne de la main se voit.
local QUARTER = CFrame.Angles(0, math.rad(90), 0)
local JOINTS = {
	{ "Root", "HumanoidRootPart", "LowerTorso", v(0, -1, 0), v(0, -0.2, 0) },
	{ "Waist", "LowerTorso", "UpperTorso", v(0, 0.2, 0), v(0, -0.8, 0) },
	{ "Neck", "UpperTorso", "Head", v(0, 0.8, 0), v(0, -0.6, 0) },
	{ "LeftShoulder", "UpperTorso", "LeftUpperArm", v(-1, 0.6, 0), v(0.5, 0.4, 0) },
	{ "LeftElbow", "LeftUpperArm", "LeftLowerArm", v(0, -0.3, 0), v(0, 0.3, 0) },
	{ "LeftWrist", "LeftLowerArm", "LeftHand", v(0, -0.5, 0), v(0, 0.1, 0) },
	{ "RightShoulder", "UpperTorso", "RightUpperArm", v(1, 0.6, 0), v(-0.5, 0.4, 0) },
	{ "RightElbow", "RightUpperArm", "RightLowerArm", v(0, -0.3, 0), v(0, 0.3, 0), QUARTER },
	{ "RightWrist", "RightLowerArm", "RightHand", v(0, -0.5, 0), v(0, 0.1, 0) },
	{ "LeftHip", "LowerTorso", "LeftUpperLeg", v(-0.5, -0.2, 0), v(0, 0.4, 0) },
	{ "LeftKnee", "LeftUpperLeg", "LeftLowerLeg", v(0, -0.4, 0), v(0, 0.4, 0) },
	{ "LeftAnkle", "LeftLowerLeg", "LeftFoot", v(0, -0.5, 0), v(0, 0.1, 0) },
	{ "RightHip", "LowerTorso", "RightUpperLeg", v(0.5, -0.2, 0), v(0, 0.4, 0) },
	{ "RightKnee", "RightUpperLeg", "RightLowerLeg", v(0, -0.4, 0), v(0, 0.4, 0) },
	{ "RightAnkle", "RightLowerLeg", "RightFoot", v(0, -0.5, 0), v(0, 0.1, 0) },
}
local COLLIDES = { HumanoidRootPart = true, UpperTorso = true, LowerTorso = true, Head = true } -- relevé sur NPC_Police

-- `kind(nom)` : « Motor6D », « Rotule » (AnimationConstraint et sa BallSocketConstraint, l'avatar de Roblox), « Eteinte » (la même,
-- rotule éteinte), « Seule » (AnimationConstraint sans rotule), « Coupee » (AnimationConstraint déjà éteinte). `scale` : taille du corps.
local function buildRig(name, kind, scale)
	scale = scale or 1
	local model = new("Model", { Name = name })
	local parts = { HumanoidRootPart = new("Part", { Name = "HumanoidRootPart", Size = v(2, 2, 1) * scale, CFrame = CFrame.new(0, 3, 0) }, model) }
	model.PrimaryPart = parts.HumanoidRootPart
	for _, j in JOINTS do
		local part0 = parts[j[2]]
		local c0, c1 = CFrame.new(j[4] * scale) * (j[6] or CFrame.identity), CFrame.new(j[5] * scale)
		local part = new("Part", { Name = j[3], Size = v(1, 1, 1) * scale, CFrame = part0.CFrame * c0 * c1:Inverse(), CanCollide = COLLIDES[j[3]] == true }, model)
		parts[j[3]] = part
		local k = kind(j[1])
		local a0 = new("Attachment", { Name = j[1] .. "RigAttachment", CFrame = c0 }, part0)
		local a1 = new("Attachment", { Name = j[1] .. "RigAttachment", CFrame = c1 }, part)
		if k == "Motor6D" then
			new("Motor6D", { Name = j[1], Part0 = part0, Part1 = part, C0 = c0, C1 = c1 }, part)
			continue
		end
		new("AnimationConstraint", { Name = j[1], Attachment0 = a0, Attachment1 = a1, Enabled = k ~= "Coupee" }, part)
		if (k == "Rotule" or k == "Eteinte") and j[1] ~= "Root" then
			local b0, b1 = a0, a1
			if string.find(j[1], "Shoulder") then -- comme Roblox : un Attachment dans l'Attachment
				b0 = new("Attachment", { Name = "JointRotation", CFrame = CFrame.Angles(0, 0, math.rad(90)) }, a0)
				b1 = new("Attachment", { Name = "JointRotation", CFrame = CFrame.Angles(0, 0, math.rad(90)) }, a1)
			end
			new("BallSocketConstraint", { Name = j[1] .. "BallSocket", Attachment0 = b0, Attachment1 = b1, Enabled = k == "Rotule",
				LimitsEnabled = true, UpperAngle = 20, TwistLimitsEnabled = true, TwistLowerAngle = 5, TwistUpperAngle = 120, MaxFrictionTorque = 78.5 }, part)
		end
	end
	new("NoCollisionConstraint", { Name = "HeadNoCollision", Part0 = parts.Head, Part1 = parts.HumanoidRootPart }, parts.Head)
	new("Humanoid", { Name = "Humanoid" }, model)
	return model, parts
end
local function all(k)
	return function() return k end
end
local function holder(attachment) -- la pièce, plus haut que le parent s'il le faut
	local inst = attachment
	while inst ~= nil and not inst:IsA("BasePart") do
		inst = inst.Parent
	end
	return inst
end
-- Liens allumés entre les deux pièces d'une articulation : rigides, rotules.
local function links(model, p0, p1)
	local rigid, balls, ball = 0, 0, nil
	for _, d in model:GetDescendants() do
		local a, b, class
		if d:IsA("Motor6D") then
			a, b, class = d.Part0, d.Part1, "rigid"
		elseif d:IsA("AnimationConstraint") or d:IsA("BallSocketConstraint") then
			a, b, class = holder(d.Attachment0), holder(d.Attachment1), if d:IsA("AnimationConstraint") then "rigid" else "ball"
		end
		if class ~= nil and d.Enabled and ((a == p0 and b == p1) or (a == p1 and b == p0)) then
			if class == "rigid" then
				rigid += 1
			else
				balls += 1
				ball = d
			end
		end
	end
	return rigid, balls, ball
end
-- Tout l'arbre du personnage : chaque instance et ses propriétés (sauf place et vitesse des pièces, qui bougent).
local MOVES = { CFrame = true, AssemblyLinearVelocity = true, AssemblyAngularVelocity = true }
local function snapshot(model)
	local shot, count = {}, 0
	for _, d in model:GetDescendants() do
		local props = table.clone(rawget(d, "_props"))
		if d:IsA("BasePart") then
			for key in MOVES do
				props[key] = nil
			end
		end
		shot[d] = { props = props, parent = d.Parent }
		count += 1
	end
	return shot, count
end
local function sameAs(model, shot, count)
	local now_, n = snapshot(model)
	if n ~= count then
		return false, `{n} instances au lieu de {count}`
	end
	for d, before in shot do
		local after = now_[d]
		if after == nil or after.parent ~= before.parent then
			return false, `{d.Name} parti`
		end
		for key, value in before.props do
			if after.props[key] ~= value then
				return false, `{d:GetFullName()}.{key} : {tostring(after.props[key])} au lieu de {tostring(value)}`
			end
		end
	end
	return true, "identique"
end
local function named(model, name)
	local list = {}
	for _, d in model:GetDescendants() do
		if d.Name == name then
			table.insert(list, d)
		end
	end
	return list
end
local function rigAttachments(model) -- places des RigAttachment (Roblox : ne jamais les déplacer)
	local out = {}
	for _, d in model:GetDescendants() do
		if d:IsA("Attachment") and (string.find(d.Name, "RigAttachment$") or d.Name == "JointRotation") then
			out[d] = d.CFrame
		end
	end
	return out
end

-- Chutes -----------------------------------------------------------------------------------------------------------
local Bat = requireModule(MODULES["server/Services/BatService.luau"], "server")
local BatCfg = requireModule(MODULES["shared/Config/Bat.luau"], "server")
local CatchRagdoll = requireModule(MODULES["server/Services/Guard/CatchRagdoll.luau"], "server")
Bat.IsIntruder = function() return false end
Bat.Init()
taskLib.spawn(Bat.Start)
check(BatCfg.RagdollTime == 2, "durée du ragdoll de la batte : 2 s (inchangée)")

local nextId = 0
local function addPlayer(kind)
	nextId += 1
	local player = new("Player", { Name = "J" .. nextId, UserId = nextId }, Players)
	local model, parts = buildRig("J" .. nextId, kind)
	model.Parent = Workspace
	model:PivotTo(CFrame.new(nextId * 200, 3, 0))
	player.Character = model
	return player, model, parts
end
local function mix(name)
	if string.find(name, "^Left[HKA]") or string.find(name, "^Right[HKA]") then
		return "Motor6D" -- jambes
	elseif string.find(name, "^Left") then
		return "Seule" -- bras gauche
	end
	return "Rotule"
end

do -- la forme d'un vrai joueur du DEV, relevée en Play le 24/12 : 15 AnimationConstraint, 14 BallSocketConstraint, 0 Motor6D
	local n = { AnimationConstraint = 0, BallSocketConstraint = 0, Motor6D = 0 }
	for _, d in buildRig("Forme", all("Rotule")):GetDescendants() do
		if n[d.ClassName] then
			n[d.ClassName] += 1
		end
	end
	check(n.AnimationConstraint == 15 and n.BallSocketConstraint == 14 and n.Motor6D == 0,
		`rig « avec rotules » : la forme d'un vrai joueur, 15, 14 et 0 ({n.AnimationConstraint}, {n.BallSocketConstraint}, {n.Motor6D})`)
end

-- Une fois au sol : les 13 articulations molles, les deux autres tenues. `added` : rotules posées par le jeu.
local function checkDown(label, model, parts, tag, added)
	local soft, wrong = 0, {}
	for _, j in JOINTS do
		local rigid, balls = links(model, parts[j[2]], parts[j[3]])
		if j[1] == "Root" or j[1] == "Neck" then
			if rigid ~= 1 then
				table.insert(wrong, `{j[1]} lâché`)
			end
		elseif rigid == 0 and balls == 1 then
			soft += 1
		else
			table.insert(wrong, `{j[1]} {rigid} rigide(s) {balls} rotule(s)`)
		end
	end
	check(soft == 13 and #wrong == 0, `{label} : 13 articulations molles, Root et Neck tenus ({soft} ; {table.concat(wrong, ", ")})`)
	local sockets = 0
	for _, d in named(model, tag) do
		if d:IsA("BallSocketConstraint") then
			sockets += 1
			if d.UpperAngle ~= 50 or d.TwistLowerAngle ~= -35 or d.TwistUpperAngle ~= 35 or not d.LimitsEnabled or not d.TwistLimitsEnabled then
				sockets = -100
			end
		end
	end
	check(sockets == added, `{label} : {added} rotule(s) posée(s) par le jeu, à 50 et ±35 degrés ({sockets})`)
end

local CASES = { -- { nom, articulations, rotules posées, Attachment posés }
	{ "Motor6D", all("Motor6D"), 13, 26 },
	{ "AnimationConstraint avec rotules", all("Rotule"), 0, 0 },
	{ "AnimationConstraint sans rotule", all("Seule"), 13, 0 },
	{ "AnimationConstraint, rotules éteintes", all("Eteinte"), 13, 0 },
	{ "rig mélangé", mix, 9, 12 }, -- jambes 6 Motor6D (12 Attachment), bras gauche 3 sans rotule
}
for _, case in CASES do
	local label, kind, added, points = case[1], case[2], case[3], case[4]
	print("-- Batte (BatService.Fling), " .. label)
	local player, model, parts = addPlayer(kind)
	local humanoid = model.Humanoid
	local shot, count = snapshot(model)
	for round = 1, 2 do
		local name = `{label}, chute {round}`
		local rigAt = rigAttachments(model)
		check(Bat.Fling(player, v(1, 0, 0), 10, 0.4) == true, name .. " : part en ragdoll")
		checkDown(name, model, parts, "BatRagdoll", added)
		local put = 0
		for _, d in named(model, "BatRagdoll") do
			put += if d:IsA("Attachment") then 1 else 0
		end
		check(put == points, `{name} : {points} Attachment posés ({put})`)
		local still = true
		for d, at in rigAt do
			still = still and d.CFrame == at
		end
		check(still, name .. " : aucune attache du rig déplacée")
		check(parts.LeftHand.CanCollide and parts.RightFoot.CanCollide and humanoid.PlatformStand == true and NETWORK_OWNER[parts.LeftHand] == false,
			name .. " : membres qui heurtent le sol, PlatformStand, serveur propriétaire")
		step(1.9)
		check(Bat.IsRagdolled(player), name .. " : encore au sol à 1,9 s")
		step(0.2)
		local same, why = sameAs(model, shot, count)
		check(not Bat.IsRagdolled(player) and same, `{name} : relevé à 2 s, corps exactement comme avant ({why})`)
		check(NETWORK_OWNER[parts.LeftHand] == player and NETWORK_OWNER[parts.HumanoidRootPart] == player, name .. " : rendu au joueur")
		step(1)
	end
end

print("-- Motor6D : rotules aux C0 et C1")
do
	local player, model, parts = addPlayer(all("Motor6D"))
	Bat.Fling(player, v(1, 0, 0), 10, 0.4)
	local _, _, ball = links(model, parts.UpperTorso, parts.LeftUpperArm)
	check(ball ~= nil and ball.Attachment0.CFrame.Position == v(-1, 0.6, 0) and ball.Attachment1.CFrame.Position == v(0.5, 0.4, 0),
		"épaule gauche : attaches de la rotule à (−1, 0,6, 0) et (0,5, 0,4, 0)")
	step(3)
end

print("-- Une articulation déjà coupée le reste ; personnage parti pendant la chute")
do
	local player, model, parts = addPlayer(function(name) return if name == "LeftWrist" then "Coupee" else "Rotule" end)
	local shot, count = snapshot(model)
	Bat.Fling(player, v(1, 0, 0), 10, 0.4)
	step(2.2)
	local same, why = sameAs(model, shot, count)
	check(same and links(model, parts.LeftLowerArm, parts.LeftHand) == 0, `poignet gauche coupé avant la chute : pas rallumé au relevé ({why})`)
	Bat.Fling(player, v(1, 0, 0), 10, 0.4)
	step(0.5)
	parts.LeftHand:Destroy()
	step(2)
	check(not Bat.IsRagdolled(player) and links(model, parts.UpperTorso, parts.LeftUpperArm) == 1, "main détruite pendant la chute : le reste est relevé sans erreur")
end

print("-- Capture par un vigile (Guard/CatchRagdoll.Throw)")
for _, case in { CASES[1], CASES[2], CASES[5] } do
	local player, model, parts = addPlayer(case[2])
	local shot, count = snapshot(model)
	local label = "capture, " .. case[1]
	check(CatchRagdoll.Throw(player, model:GetPivot().Position - v(4, 0, 0), nil, nil, nil) == true and CatchRagdoll.IsDown(player), label .. " : part en ragdoll")
	checkDown(label, model, parts, "GuardRagdoll", case[3])
	step(12)
	local same, why = sameAs(model, shot, count)
	check(not CatchRagdoll.IsDown(player) and same and NETWORK_OWNER[parts.LeftHand] == player, `{label} : relevé, corps exactement comme avant ({why})`)
end

-- Lampe ------------------------------------------------------------------------------------------------------------
-- Main droite au repos, dans le repère de la racine ; l'avant-bras et la main sont tournés d'un quart de
-- tour (l'avant de la main regarde vers −X de la racine) :
--   LowerTorso −1 + 0,2 = −0,8 ; UpperTorso −0,8 + 0,2 + 0,8 = 0,2 ; bras (1 + 0,5, 0,2 + 0,6 − 0,4) = (1,5, 0,4) ;
--   avant-bras 0,4 − 0,3 − 0,3 = −0,2 ; main −0,2 − 0,5 − 0,1 = −0,8 : main au repos (1,5, −0,8, 0).
print("-- Lampe du vigile (Guard/Flashlight.Equip)")
local Flashlight = requireModule(MODULES["server/Services/Guard/Flashlight.luau"], "server")
local function near3(a, b)
	return (a - b).Magnitude < 1e-3
end
-- Vigile au bras balancé (la lampe suit la main) ; `hit` : HitPoint dans le repère du Handle, nil : pas de lampe livrée.
local function guard(kind, scale, hit)
	local model, parts = buildRig("Vigile", kind, scale)
	model:PivotTo(CFrame.new(-300, 3, 50) * CFrame.Angles(0, math.rad(30), 0))
	local hand = parts.RightHand
	hand.CFrame = hand.CFrame * CFrame.Angles(math.rad(40), 0, 0) * CFrame.new(0, 0.2, -0.7)
	local handle = nil
	if hit then
		local lamp = new("Model", { Name = "TOOL_Guard_Flashlight" }, model)
		handle = new("Part", { Name = "Handle", Size = v(0.4, 0.4, 1), CFrame = hand.CFrame * CFrame.new(0, -0.2, -0.5), CanCollide = false }, lamp)
		new("Attachment", { Name = "HitPoint", CFrame = CFrame.new(hit) }, handle)
		new("WeldConstraint", { Name = "FlashlightGrip", Part0 = hand, Part1 = handle }, handle)
	end
	model.Parent = Workspace
	return model, parts, handle
end
local GUARDS = {
	{ "Motor6D", all("Motor6D") }, { "AnimationConstraint", all("Rotule") }, { "sans rotule", all("Seule") }, { "rig mélangé", mix },
	{ "bras mélangé", function(name) return if name == "RightElbow" or name == "Waist" then "Motor6D" else "Rotule" end },
}
for _, case in GUARDS do
	local label = case[1]
	-- Lentille à (0, 0, −0,6) du Handle : (0, −0,2, −1,1) de la main, soit (−1,1, −0,2, 0) après le quart de tour.
	local model = guard(case[2], 1, v(0, 0, -0.6))
	local beam = Flashlight.Equip(model)
	check(beam ~= nil and beam.Parent == model.HumanoidRootPart and near3(beam.Position, v(0.4, -1, 0)),
		`{label} : le faisceau part de la lentille au repos, (0,4, −1, 0) ({if beam then tostring(beam.Position) else "aucun"})`)
	check(#named(model, "TOOL_Guard_Flashlight") == 1, label .. " : la lampe livrée est gardée, une seule")
	-- Corps 1,5 fois plus grand : main à (2,25, −1,2, 0), lampe inchangée.
	local big = guard(case[2], 1.5, v(0, 0, -0.6))
	local bigBeam = Flashlight.Equip(big)
	check(bigBeam ~= nil and near3(bigBeam.Position, v(1.15, -1.4, 0)), `{label}, vigile 1,5 fois plus grand : (1,15, −1,4, 0) ({if bigBeam then tostring(bigBeam.Position) else "aucun"})`)
	-- Pas de lampe livrée : celle du code est soudée à la main, faisceau à sa lentille. Grip (0, −0,15, −0,45), corps 1,2, lentille
	-- 0,08 : 0,45 + 0,6 + 0,08 = 1,13 devant la main au repos.
	local bare, bareParts = guard(case[2], 1, nil)
	local codeBeam = Flashlight.Equip(bare)
	local lamp = bare:FindFirstChild("TOOL_Guard_Flashlight", true)
	local grip = if lamp then lamp:FindFirstChild("FlashlightGrip", true) else nil
	check(grip ~= nil and grip.Part0 == bareParts.RightHand and codeBeam ~= nil and near3(codeBeam.Position, v(0.37, -0.95, 0)),
		`{label}, lampe du code : soudée à la main, faisceau à (0,37, −0,95, 0) ({if codeBeam then tostring(codeBeam.Position) else "aucun"})`)
	Flashlight.Unequip(bare)
	check(bare:FindFirstChild("TOOL_Guard_Flashlight", true) == nil and Flashlight.Beam(bare) == nil, label .. " : Unequip retire la lampe du code et le faisceau")
end
do
	-- Une pièce qui a les deux articulations : son Motor6D fait foi, comme avant.
	for _, first in { true, false } do
		local model, parts = guard(all(if first then "Motor6D" else "Rotule"), 1, v(0, 0, -0.6))
		local far = new("Attachment", { Name = "Autre", CFrame = CFrame.new(0, -9, 0) }, parts.RightLowerArm)
		if first then
			new("AnimationConstraint", { Name = "RightWrist", Attachment0 = far, Attachment1 = parts.RightHand.RightWristRigAttachment }, parts.RightHand)
		else
			new("Motor6D", { Name = "RightWrist", Part0 = parts.RightLowerArm, Part1 = parts.RightHand, C0 = CFrame.new(0, -1.5, 0), C1 = CFrame.new(0, 0.1, 0) }, parts.RightHand)
		end
		local want = if first then v(0.4, -1, 0) else v(0.4, -2, 0)
		local beam = Flashlight.Equip(model)
		check(beam ~= nil and near3(beam.Position, want), `les deux articulations au poignet, {if first then "AnimationConstraint" else "Motor6D"} en plus : le Motor6D fait foi ({if beam then tostring(beam.Position) else "aucun"})`)
	end
	-- Chaîne coupée : place de secours.
	local broken, parts = guard(all("Rotule"), 1, v(0, 0, -0.6))
	for _, d in parts.RightUpperArm:GetChildren() do
		if d:IsA("AnimationConstraint") then
			d:Destroy()
		end
	end
	local beam = Flashlight.Equip(broken)
	check(beam ~= nil and near3(beam.Position, v(1.5, -1, -1.1)), "épaule absente : place de secours (1,5, −1, −1,1)")
	-- HitPoint mal posé (cas mesuré de Guard_Z6 : plus de 3 studs au-dessus et devant) : ignoré, bout avant du Handle.
	for _, case in { { all("Rotule"), "AnimationConstraint" }, { all("Motor6D"), "Motor6D" } } do
		local far = guard(case[1], 1, v(2.9, 3.3, -1.7))
		local farBeam = Flashlight.Equip(far)
		check(farBeam ~= nil and near3(farBeam.Position, v(0.5, -1, 0)), `HitPoint loin de la lampe, {case[2]} : bout avant du Handle (0,5, −1, 0) ({if farBeam then tostring(farBeam.Position) else "aucun"})`)
	end
	-- HitPoint décalé mais proche (1,9 stud au-dessus du Handle) : gardé.
	local close = guard(all("Rotule"), 1, v(0, 2.1, 0))
	local closeBeam = Flashlight.Equip(close)
	check(closeBeam ~= nil and near3(closeBeam.Position, v(1, 1.1, 0)), `HitPoint décalé de 1,9 stud : gardé (1, 1,1, 0) ({if closeBeam then tostring(closeBeam.Position) else "aucun"})`)
end
summary()
