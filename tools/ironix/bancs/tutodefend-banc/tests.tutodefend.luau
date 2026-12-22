---------------------------------------------------------------- scénarios (agent a503, 26/11, décision de Cantin)
-- Banc tutodefend (audit 13/12 n° 7, Features.TutorialDefendAllowed / …Dev) : le propriétaire frappe à la batte une cible encore
-- dans son tuto quand il se défend (Defend, Intruder) ; Thief, Box, Free : la cible en tuto reste protégée. Harnais du banc a503
-- (vrai BatService et shared/, bouchons des services voisins). SCENARIO (posé par run.sh) : "on" (…Dev allumé, jeu DEV) ou
-- "off" (X et …Dev coupés : la batte d'avant, toute cible en tuto refusée).
print("== Banc tutodefend, scénario " .. SCENARIO)

local v = Vector3.new
if SCENARIO == "off" then
	local src = SOURCES["shared/Config/Features.luau"]
	-- 22/12 : TutorialDefendAllowed vaut true partout depuis l'alignement PROD = DEV (Cantin 17/12, f0cd3ef2) : X et …Dev coupés.
	local patched, n = string.gsub(src, "(\n%s+TutorialDefendAllowed%w*) = true", "%1 = false")
	assert(n == 2, "TutorialDefendAllowed et TutorialDefendAllowedDev introuvables dans Features")
	SOURCES["shared/Config/Features.luau"] = patched
end

-- Faux Net : SwingBat piloté, Notify relevé.
local SWING = newSignal()
NOTIFIES = {}
local function muteRemote()
	local s = newSignal()
	return {
		Connect = function(_, fn) return s:Connect(fn) end,
		Fire = function() end,
		FireAll = function() end,
		FireClient = function() end,
		FireAllClients = function() end,
	}
end
local server = {
	SwingBat = { Connect = function(_, fn) return SWING:Connect(fn) end },
	Notify = { Fire = function(_, player, text, kind) table.insert(NOTIFIES, { player = player, text = text, kind = kind, t = now() }) end },
}
FAKE_NET = {
	Server = setmetatable(server, { __index = function(t, name) local r = muteRemote(); rawset(t, name, r); return r end }),
	Client = setmetatable({}, { __index = function(t, name) local r = muteRemote(); rawset(t, name, r); return r end }),
}
SOURCES["shared/Net/Net.luau"] = "return FAKE_NET"
-- Jeu DEV (IsDev vrai : BatFreePvPDev s'applique) ou PROD (IsDev faux : BatFreePvP = false, la batte d'avant).
BENCH_PRODUCT_IDS = { IsDev = true }
SOURCES["shared/Config/ProductIds.luau"] = "return BENCH_PRODUCT_IDS"

-- Services voisins bouchonnés.
PAYLOAD = {} -- [Player] = payload porté
DROPS = {} -- { player, payload }
SOURCES["server/Services/CarryService.luau"] = [==[
local CarryService = {}
function CarryService.GetPayload(p) return PAYLOAD[p] end
function CarryService.IsCarrying(p) return PAYLOAD[p] ~= nil end
function CarryService.Drop(p, ground)
	table.insert(DROPS, { player = p, payload = PAYLOAD[p], ground = ground })
	PAYLOAD[p] = nil
	return "drop" .. #DROPS
end
function CarryService.GetDrop(_id) return nil, nil end
function CarryService.Fail() end
function CarryService.IsFallenDrop() return false end
function CarryService.PickUpDrop() return false end
function CarryService.OnDropExpired(_fn) return function() end end
return CarryService
]==]
SHIELDED = {}
SOURCES["server/Services/NightCycleService.luau"] = "return { IsShielded = function(p) return SHIELDED[p] == true end }"
SPEED = {}
SOURCES["server/Services/StatsService.luau"] = [==[
return { SetSpeedModifier = function(p, key, value) SPEED[p] = SPEED[p] or {}; SPEED[p][key] = value end }
]==]
SOURCES["server/Services/ToolService.luau"] = "return { IsHoldingBat = function() return true end }"
ALLOWS = {}
SOURCES["server/Services/AntiCheatService.luau"] = [==[
return {
	Allow = function(player, seconds, why) table.insert(ALLOWS, { player = player, seconds = seconds, why = why }) end,
	Verify = function() return true end,
}
]==]
-- États protégés pilotés (services lus au moment du coup par BatService).
THROWN, GUARD_STUN, PENDING, TUTO = {}, {}, {}, {}
SOURCES["server/Services/GlassThrowService.luau"] = "return { IsThrown = function(p) return THROWN[p] == true end }"
SOURCES["server/Services/GuardService.luau"] = [==[
return {
	IsStunned = function(p) return GUARD_STUN[p] == true end,
	_CatchShow = { IsPending = function(p) return PENDING[p] == true end },
}
]==]
SOURCES["server/Services/TutorialService.luau"] = "return { IsActive = function(p) return TUTO[p] == true end }"

local ROOTS = { shared = { ReplicatedStorage, "Shared" }, server = { ServerScriptService, "Server" }, client = { StarterPlayerScripts, "Client" } }
MODULES = {}
local keys = {}
for key in SOURCES do
	table.insert(keys, key)
end
table.sort(keys)
local function child(parent, name)
	return parent:FindFirstChild(name) or folder(parent, name)
end
for _, key in keys do
	local parts = string.split(key, "/")
	local root = ROOTS[parts[1]]
	local current = child(root[1], root[2])
	for i = 2, #parts - 1 do
		current = child(current, parts[i])
	end
	local name = string.gsub(parts[#parts], "%.luau$", "")
	MODULES[key] = moduleScript(current, name, key)
end

---------------------------------------------------------------- monde
new("Part", { Name = "Floor", Size = v(8000, 1, 8000), CFrame = CFrame.new(0, -0.5, 0), Anchored = true }, Workspace)
local map = folder(Workspace, "Map")
-- Zone safe : x de −150 à −50 (le couloir est en x > 0).
local safe = new("Part", { Name = "SafeZone", Size = v(100, 40, 200), CFrame = CFrame.new(-100, 10, 0), Anchored = true, CanCollide = false, CanQuery = false, Transparency = 1 }, map)
addTag(safe, "SafeZone")
-- Boutique (dans la zone safe) et son bot : volume Bounds autour de x = −100.
local plot = new("Model", { Name = "PLOT_1" }, map)
local plotBounds = new("Part", { Name = "Bounds", Size = v(30, 20, 30), CFrame = CFrame.new(-100, 10, 0), Anchored = true, CanCollide = false, CanQuery = false, Transparency = 1 }, plot)
plot.PrimaryPart = plotBounds
local botRoot = new("Part", { Name = "BotRoot", Size = v(2, 2, 1), CFrame = CFrame.lookAt(v(-104, 3, 0), v(-90, 3, 0)), Anchored = true, CanCollide = false, CanQuery = false }, Workspace)

-- Joueurs R15 simplifiés (comme le banc a315).
local function addPlayer(name, id)
	local player = new("Player", { Name = name, UserId = id }, Players)
	local model = new("Model", { Name = name })
	local root = new("Part", { Name = "HumanoidRootPart", Size = v(2, 2, 1), CFrame = CFrame.new(0, 3, 0) }, model)
	local function limb(n, offset, size)
		return new("Part", { Name = n, Size = size, CFrame = CFrame.new(offset + v(0, 3, 0)), CanCollide = false }, model)
	end
	local lower = limb("LowerTorso", v(0, -0.6, 0), v(2, 0.4, 1))
	local upper = limb("UpperTorso", v(0, 0.4, 0), v(2, 1.6, 1))
	local head = limb("Head", v(0, 1.8, 0), v(1.2, 1.2, 1.2))
	local la = limb("LeftUpperArm", v(-1.5, 0.5, 0), v(1, 1.2, 1))
	local ra = limb("RightUpperArm", v(1.5, 0.5, 0), v(1, 1.2, 1))
	local ll = limb("LeftUpperLeg", v(-0.5, -1.6, 0), v(1, 1.4, 1))
	local rl = limb("RightUpperLeg", v(0.5, -1.6, 0), v(1, 1.4, 1))
	local function motor(n, p0, p1)
		new("Motor6D", { Name = n, Part0 = p0, Part1 = p1, C0 = p0.CFrame:ToObjectSpace(p1.CFrame), C1 = CFrame.identity }, p1)
	end
	motor("Root", root, lower)
	motor("Waist", lower, upper)
	motor("Neck", upper, head)
	motor("LeftShoulder", upper, la)
	motor("RightShoulder", upper, ra)
	motor("LeftHip", lower, ll)
	motor("RightHip", lower, rl)
	new("Humanoid", { Name = "Humanoid" }, model)
	model.PrimaryPart = root
	model.Parent = Workspace
	player.Character = model
	return player
end
local A = addPlayer("Frappeur", 1)
local B = addPlayer("Cible", 2)
local C = addPlayer("Autre", 3)
local D = addPlayer("Victime", 4)
local PARK = { [A] = v(500, 3, 0), [B] = v(500, 3, 40), [C] = v(500, 3, 80), [D] = v(500, 3, 120) }

local function rootOf(p)
	return p.Character.HumanoidRootPart
end
local function place(p, pos, look)
	p.Character:PivotTo(CFrame.lookAt(pos, pos + (look or v(1, 0, 0))))
	for _, part in p.Character:GetDescendants() do
		if part:IsA("BasePart") then
			part.AssemblyLinearVelocity = Vector3.zero
		end
	end
end
local function fmt(p)
	return if p == nil then "nil" else string.format("(%.2f, %.2f, %.2f)", p.X, p.Y, p.Z)
end
local function count(p, class, name)
	local n = 0
	for _, d in p.Character:GetDescendants() do
		if d:IsA(class) and (name == nil or d.Name == name) then
			n += 1
		end
	end
	return n
end
local function motor(p, name)
	for _, d in p.Character:GetDescendants() do
		if d:IsA("Motor6D") and d.Name == name then
			return d
		end
	end
	return nil
end
local function statesOf(p)
	local out = {}
	for _, s in HUMANOID_STATES do
		if s[1] == p.Character.Humanoid then
			table.insert(out, s[2].Name)
		end
	end
	return out
end

-- Physique minimale : gravité, sol (racine en y = 3), frottement au sol, poussée LinearVelocity (mode Vector) ;
-- tout le personnage suit sa racine. Relevé du décollage et de l'atterrissage de la racine.
LIFT, LAND, PEAK = {}, {}, {}
HEARTBEAT:Connect(function(dt)
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root == nil then
			continue
		end
		local push = root:FindFirstChildOfClass("LinearVelocity")
		local vel = root.AssemblyLinearVelocity
		if push == nil and vel.Magnitude < 1e-3 and root.Position.Y <= 3 + 1e-6 then
			continue
		end
		if push then
			vel = push.VectorVelocity
		end
		local was = root.Position.Y
		local old = vel
		vel -= v(0, Workspace.Gravity * dt, 0)
		local pos = root.Position + (old + vel) / 2 * dt -- parabole exacte (vitesse moyenne de l'image)
		if pos.Y > 3 + 1e-6 and was <= 3 + 1e-6 and LIFT[player] == nil then
			LIFT[player] = now() - dt
		end
		if pos.Y < 3 then
			if LIFT[player] and LAND[player] == nil then
				-- instant exact du retour au sol dans l'image
				local f = (was - 3) / math.max(was - pos.Y, 1e-9)
				LAND[player] = now() - dt + f * dt
			end
			pos = v(pos.X, 3, pos.Z)
			vel = if push then v(vel.X, 0, vel.Z) else v(vel.X * 0.7, 0, vel.Z * 0.7)
			if vel.Magnitude < 0.5 then
				vel = Vector3.zero
			end
		end
		PEAK[player] = math.max(PEAK[player] or 0, pos.Y)
		local delta = pos - root.Position
		for _, part in character:GetDescendants() do
			if part:IsA("BasePart") then
				part.CFrame = part.CFrame + delta
			end
		end
		root.AssemblyLinearVelocity = vel
	end
end)

---------------------------------------------------------------- modules
local Features = requireModule(MODULES["shared/Config/Features.luau"], "server")
local LiveFeatures = requireModule(MODULES["shared/Config/LiveFeatures.luau"], "server")
local Bat = requireModule(MODULES["shared/Config/Bat.luau"], "server")
local GlassThrow = requireModule(MODULES["shared/Config/GlassThrow.luau"], "server")
local Service = requireModule(MODULES["server/Services/BatService.luau"], "server")
INTRUDER = {} -- [cible] = propriétaire de la boutique où elle est
Service.IsIntruder = function(hitter, target) return INTRUDER[target] == hitter end
HITS = {}
Service.OnHit(function(hitter, target, usage, payload)
	table.insert(HITS, { hitter = hitter, target = target, usage = usage, payload = payload, t = now() })
end)
Service.Init()
taskLib.spawn(Service.Start)

local function lastHit()
	return HITS[#HITS]
end
local function swing(p)
	local before = #HITS
	SWING:Fire(p)
	step(1 / 60)
	return if #HITS > before then HITS[#HITS] else nil
end
local function botSwing(target)
	return Service.BotSwing(plot, botRoot, target, plotBounds)
end
-- Tout remis à zéro : 3,5 s passées (étourdissement, ragdoll, recharge, immunité de 3 s), états vidés, joueurs garés.
local function reset()
	step(3.5)
	for _, t in { PAYLOAD, SHIELDED, THROWN, GUARD_STUN, PENDING, TUTO, INTRUDER, LIFT, LAND, PEAK } do
		table.clear(t)
	end
	for p, pos in PARK do
		p:SetAttribute("RevealProtected", nil)
		place(p, pos)
	end
	step(0.1)
end
-- A en x = 10 regarde +X ; la cible à 4 studs devant lui.
local function duel(target, x)
	x = x or 10
	place(A, v(x, 3, 0), v(1, 0, 0))
	place(target, v(x + 4, 3, 0), v(-1, 0, 0))
end
local function allEnabled(p)
	for _, d in p.Character:GetDescendants() do
		if d:IsA("Motor6D") and not d.Enabled then
			return false
		end
	end
	return true
end


local ON = SCENARIO == "on"
local function stolenBy(victim) return { Kind = "PlayerItem", ItemId = "V", Rarity = "Rare", VictimUserId = victim.UserId } end
-- Hors zone safe (couloir, x > 0) : A en x = 10, la cible à 4 studs devant lui, dans son tuto.
local function tutoDuel(target)
	reset()
	duel(target)
	TUTO[target] = true
end

print("-- Témoin : hors tuto, ses voleurs et intrus sont frappés")
do
	reset(); duel(B); PAYLOAD[B] = stolenBy(A)
	local h = swing(A)
	check(h ~= nil and h.usage == "Defend", "T0 voleur hors tuto : Defend")
end

print("-- Defend : le voleur du propriétaire, dans son tuto")
do
	tutoDuel(B); PAYLOAD[B] = stolenBy(A)
	local h = swing(A)
	check((h ~= nil) == ON, "T1 voleur en tuto : coup " .. (if ON then "accepté" else "refusé"))
	check(not ON or (h ~= nil and h.usage == "Defend"), "T1b usage Defend")
	-- Le même cas en zone safe (dans la boutique), comme le repro de l'audit.
	reset()
	place(A, v(-100, 3, 0), v(1, 0, 0)); place(B, v(-96, 3, 0), v(-1, 0, 0))
	PAYLOAD[B] = stolenBy(A); TUTO[B] = true
	local z = swing(A)
	check((z ~= nil) == ON, "T1c voleur en tuto, en zone safe : coup " .. (if ON then "accepté" else "refusé"))
end

print("-- Intruder : l'intrus de la boutique, dans son tuto")
do
	reset()
	place(A, v(-100, 3, 0), v(1, 0, 0)); place(B, v(-96, 3, 0), v(-1, 0, 0))
	INTRUDER[B] = A; TUTO[B] = true
	local h = swing(A)
	check((h ~= nil) == ON, "T2 intrus en tuto : coup " .. (if ON then "accepté" else "refusé"))
	check(not ON or (h ~= nil and h.usage == "Intruder"), "T2b usage Intruder")
end

print("-- Le reste de la protection du tuto ne change pas (refus dans les deux scénarios)")
do
	tutoDuel(B); PAYLOAD[B] = stolenBy(D) -- voleur d'un autre : usage Thief
	check(swing(A) == nil, "T3 Thief (objet volé à un autre) : cible en tuto protégée")
	tutoDuel(B); PAYLOAD[B] = { Kind = "NPCItem", ItemId = "V", Rarity = "Rare" }
	check(swing(A) == nil, "T4 Box (objet sorti d'un colis) : cible en tuto protégée")
	tutoDuel(B)
	check(swing(A) == nil, "T5 Free (mains vides) : cible en tuto protégée")
	tutoDuel(B); PAYLOAD[B] = stolenBy(A)
	check(swing(C) == nil, "T6 un tiers (C) qui frappe le voleur de A : cible en tuto protégée")
	reset()
	place(A, v(-100, 3, 0), v(1, 0, 0)); place(B, v(-96, 3, 0), v(-1, 0, 0))
	INTRUDER[B] = C; TUTO[B] = true
	check(swing(A) == nil, "T7 intrus de la boutique d'un autre (C) : A ne peut pas frapper la cible en tuto")
end

print("-- La clause « au sol » du lot ragdoll reste en place, même pour une défense")
do
	tutoDuel(B); PAYLOAD[B] = stolenBy(A); THROWN[B] = true
	check(swing(A) == nil, "T8 voleur en tuto et projeté à travers une vitre : refusé")
	tutoDuel(B); PAYLOAD[B] = stolenBy(A); GUARD_STUN[B] = true
	check(swing(A) == nil, "T9 voleur en tuto et attrapé par un vigile : refusé")
end
summary()
