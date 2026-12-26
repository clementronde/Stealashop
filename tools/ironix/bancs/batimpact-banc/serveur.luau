--!nocheck
-- Banc batimpact, passe serveur (voir run.sh). Vrais BatService, Net, Ragdoll, RagdollCap, LiveFeatures et Config ; AntiCheatService,
-- StatsService et CarryService notés seulement. Attentes écrites en littéraux (note 2026-12-26_coup_de_batte.md) : contact 0,167 s
-- après le clic, moins le ping ; arrêt 0,12 s ; 20 studs/s à plat et 0,45 s en l'air (44,145 studs/s vers le haut, gravité 196,2) ; fin à 2 s.
local MODE, MUTANT = string.match(SCENARIO, "^serveur%-([^:]+):?(.*)$")
local ON = MODE == "on"
local BAT = "server/Services/BatService.luau"
local function patch(key, from, to)
	local source = string.gsub(SOURCES[key], "\r", "")
	local at, stop = string.find(source, from, 1, true)
	assert(at, `patch introuvable dans {key} : {from}`)
	SOURCES[key] = string.sub(source, 1, at - 1) .. to .. string.sub(source, stop + 1)
end
local function setFeature(name, value)
	for _, key in { name, name .. "Dev" } do
		local text, n = string.gsub(SOURCES["shared/Config/Features.luau"], "\n(%s+)" .. key .. " = %a+,", "\n%1" .. key .. " = " .. tostring(value) .. ",")
		assert(n == 1 or ANCIEN, `Features.{key} introuvable ({n})`)
		SOURCES["shared/Config/Features.luau"] = text
	end
end
setFeature("BatImpactFeel", ON)
for _, name in { "BatFreePvP", "SafeZoneBat", "SafeHitInPlace", "RagdollCap", "RagdollStateFix" } do
	setFeature(name, true)
end
for _, name in { "BatServerRewind", "BatSeenHit", "ThiefHitByAnyone", "HitThroughOwnGlass" } do
	setFeature(name, false)
end
local MUTANTS = {
	attente = { BAT, "math.max(touchAt - now, 0))", "0)" },
	ping = { BAT, "(if ok and type(ping) == \"number\" and ping > 0 then ping else 0), 0)", "0, 0)" },
	pret = { BAT, "or not launchReady[player] or", "or" },
	homerun = { BAT, "if sceneOk and scene ~= nil then nil else contactAt[player]", "contactAt[player]" },
	scene = { BAT, 'if RevealState.IsProtected(player) or player:GetAttribute("CutsceneSafe") == true then', "if false then" },
	mort = { BAT, "if character.Parent == nil or state.Humanoid.Health <= 0 or player.Parent", "if player.Parent" },
	autre = { BAT, "standUp(state, false, true)", "standUp(state, false)" },
	saut = { BAT, "setJump(player, humanoid, nil)", "" },
	regard = { BAT, "humanoid.AutoRotate = launch.AutoRotate", "" },
	poussee = { BAT, "launch.Mover:Destroy()", "" },
	ordre = { BAT, "task.delay(Bat.ImpactFeel.Stop, fly, state, launch)", "fly(state, launch)" },
	interrupteur = { BAT, "or not impactFeelOn() then", "then" },
	zone = { BAT, 'target.usage ~= "Unmask" and not isInSafeZone(target.root.Position)', 'target.usage ~= "Unmask"' },
}
if MUTANT ~= "" then
	patch(table.unpack((assert(MUTANTS[MUTANT], "mutant inconnu : " .. MUTANT))))
end

ALLOWS, JUMPS, SPEEDS, DROPPED, HELD = {}, {}, {}, {}, {}
SOURCES["stub/AntiCheatService"] =
	"local A = {} function A.Allow(p, s, r) table.insert(ALLOWS, { t = os.clock(), p = p, s = s, r = r }) end function A.Verify() return true end return A"
SOURCES["server/Services/StatsService.luau"] = [==[
local S = {}
function S.SetSpeedModifier(p, _key, v) SPEEDS[p] = v end
function S.SetJumpFactor(p, _humanoid, _key, v) JUMPS[p] = v end
return S
]==]
SOURCES["server/Services/CarryService.luau"] = [==[
local C = {}
function C.GetPayload(p) return HELD[p] end
function C.IsCarrying(p) return HELD[p] ~= nil end
function C.Drop(p) table.insert(DROPPED, { t = os.clock(), p = p }) HELD[p] = nil return "D1" end
function C.OnDropExpired() return function() end end
function C.IsFallenDrop() return false end
function C.GetDrop() return nil end
return C
]==]
CAUGHT, THROWN, TUTO = {}, {}, {}
SOURCES["server/Services/GuardService.luau"] =
	"local G = { _CatchRagdoll = {} } function G.IsStunned() return false end function G._CatchRagdoll.IsDown(p) return CAUGHT[p] == true end return G"
SOURCES["server/Services/GlassThrowService.luau"] = "local G = {} function G.IsThrown(p) return THROWN[p] == true end return G"
moduleScript(SERVICES, "GuardService", "server/Services/GuardService.luau")
moduleScript(SERVICES, "GlassThrowService", "server/Services/GlassThrowService.luau")
moduleScript(folder(SERVICES, "PvP"), "BatRewind", "server/Services/PvP/BatRewind.luau")
STATES = {}
function Methods.ChangeState(self, state)
	table.insert(STATES, { t = now(), humanoid = self, state = tostring(state) })
end
NetServer = sharedModule("Net/Net")
BatService = serverModule("BatService")
BatService.Init()
taskLib.spawn(BatService.Start)
flush()

local HZ = 1 / 60
local STREET = Vector3.new(4000, 3, 0)
local FROM = Vector3.new(0, 0, 4) -- Ann à 4 studs, regard vers −Z : Ben part vers −Z
local ann, ben, cat = newPlayer("Ann"), newPlayer("Ben"), newPlayer("Cat")
make("Part", { Name = "Rue", Anchored = true, CanCollide = true, Size = Vector3.new(400, 1, 400), CFrame = CFrame.new(4000, -0.5, 0) }, MAP)
local PING = 0.05
for _, p in { ann, ben, cat } do
	rawset(p, "GetNetworkPing", function()
		return PING
	end)
end
local hits = 0
BatService.OnHit(function()
	hits += 1
end)
local function body(p, at)
	local character = spawnCharacter(p, at, Vector3.new(0, 0, -1))
	local humanoid = humanoidOf(p)
	humanoid.AutoRotate, humanoid.PlatformStand, humanoid.HipHeight, humanoid.WalkSpeed = true, false, 2, 30
	humanoid.RigType = Enum.HumanoidRigType.R15
	for _, part in character:GetChildren() do
		if part:IsA("BasePart") then
			part.AssemblyLinearVelocity, part.Anchored = Vector3.zero, false
			rawset(part, "_networkOwner", p)
		end
	end
	return character
end
local function ownerOf(p)
	return rawget(rootOf(p), "_networkOwner")
end
local function mover(p)
	local attachment = rootOf(p):FindFirstChild("BatLaunch")
	return attachment and attachment:FindFirstChildOfClass("LinearVelocity")
end
local T0 = 0
local log = {}
ben:GetAttributeChangedSignal("BatStun"):Connect(function()
	table.insert(log, { t = now() - T0, k = "BatStun", v = ben:GetAttribute("BatStun") })
end)
ben:GetAttributeChangedSignal("BatLaunch"):Connect(function()
	table.insert(log, { t = now() - T0, k = "BatLaunch", v = ben:GetAttribute("BatLaunch") })
end)
local function at(kind, index)
	local n = 0
	for _, e in log do
		if e.k == kind then
			n += 1
			if n == (index or 1) then
				return e.t, e.v
			end
		end
	end
	return nil
end
local function close(value, wanted)
	return value ~= nil and math.abs(value - wanted) <= 0.018 -- une image
end
local function ready(p)
	fireAs(p, "BatLaunchReady")
end
-- Tout remis à neuf, Ben devant Ann dans la rue (ou en `where`).
local function fresh(where, payload)
	advance(2.6, HZ)
	body(ann, (where or STREET) + FROM)
	body(ben, where or STREET)
	body(cat, STREET + Vector3.new(90, 0, 0))
	giveBat(ann).Parent = ann.Character
	ben:SetAttribute("CutsceneSafe", nil)
	ben:SetAttribute("RevealProtected", nil)
	table.clear(CAUGHT)
	table.clear(THROWN)
	HELD[ben] = payload
	advance(0.1, HZ)
	for _, list in { log, ALLOWS, DROPPED, STATES } do
		table.clear(list)
	end
	hits = 0
end
local function swing(...)
	T0 = now()
	fireAs(ann, "SwingBat", ...)
end
local function rendu(label) -- rien ne reste posé sur Ben
	local humanoid = humanoidOf(ben)
	check(not BatService.IsRagdolled(ben), `{label} : plus au sol pour le serveur`)
	check(mover(ben) == nil, `{label} : plus de poussée`)
	check(humanoid.AutoRotate == true, `{label} : il tourne de nouveau`)
	check(JUMPS[ben] == nil, `{label} : il saute de nouveau`)
	check(humanoid.PlatformStand ~= true, `{label} : pas couché`)
	check(ownerOf(ben) == ben, `{label} : son personnage lui est rendu`)
end
-- Le ragdoll d'avant, tout de suite.
local function ragdoll(label, kind)
	check(at("BatLaunch") == nil, `{label} : pas d'envol`)
	check(humanoidOf(ben).PlatformStand == true and BatService.IsRagdolled(ben), `{label} : ragdoll tout de suite`)
	check(ownerOf(ben) == nil, `{label} : le serveur a son personnage tout de suite`)
	local t, value = at("BatStun")
	check(close(t, 0) and value == kind, `{label} : BatStun {kind} tout de suite ({value})`)
	local v = rootOf(ben).AssemblyLinearVelocity
	check(near(v.Z, -20, 0.01) and near(v.Y, 44.145, 0.01), `{label} : 20 studs/s à plat, 44,1 vers le haut ({v.Z}, {v.Y})`)
	check(#ALLOWS == 1 and ALLOWS[1].s == 2.5, `{label} : une autorisation de 2,5 s`)
end

section("1. Avant d'être prêt : ragdoll")
fresh()
if ANCIEN then
	swing()
else
	swing(true)
end
advance(HZ, HZ)
ragdoll("pas prêt", "Knockback")
advance(2.1, HZ)
rendu("pas prêt, fini")
check(close(at("BatStun", 2), 2), "assommé 2 s")
if ANCIEN then
	summary("scénario " .. SCENARIO)
	return
end
ready(ben)

-- Un coup dans la rue : pli puis envol, `wait` s après l'arrivée du coup.
local function flight(label, wait, kind)
	local before = rootOf(ben).Position
	advance(HZ / 2, HZ / 2)
	local t, value = at("BatStun")
	check(close(t, 0) and value == "Launch", `{label} : assommé tout de suite, BatStun Launch ({value})`)
	check(SPEEDS[ben] == 0, `{label} : vitesse 0 tout de suite`)
	check(JUMPS[ben] == 0, `{label} : ne saute pas`)
	check(#ALLOWS == 1 and ALLOWS[1].s == 2.5 and close(ALLOWS[1].t - T0, 0), `{label} : la même autorisation de 2,5 s que le ragdoll, dès l'accord`)
	check(hits == 1, `{label} : un coup compté ({hits})`)
	if wait > 0.02 then
		advance(wait - 0.03, HZ)
		check(at("BatLaunch") == nil and ownerOf(ben) == ben, `{label} : rien ne bouge avant le contact`)
	end
	while at("BatLaunch") == nil and now() - T0 < 1 do
		advance(HZ, HZ)
	end
	local launchAt, stamp = at("BatLaunch")
	check(close(launchAt, wait), `{label} : contact {wait} s après l'arrivée du coup ({launchAt})`)
	check(near((stamp or 0) - 5000 - T0, launchAt or -1, 0.001), `{label} : BatLaunch = heure du serveur`)
	check(near(rootOf(ben).CFrame.LookVector.Z, 1, 0.001), `{label} : tourné vers le frappeur`)
	check(humanoidOf(ben).AutoRotate == false, `{label} : il ne tourne plus`)
	check(ownerOf(ben) == ben and mover(ben) == nil, `{label} : plié, pas encore envolé`)
	advance(0.095, HZ)
	check(ownerOf(ben) == ben and (rootOf(ben).Position - before).Magnitude < 0.01, `{label} : toujours sur place 0,1 s après le contact`)
	advance(0.045, HZ)
	local m = mover(ben)
	check(ownerOf(ben) == nil, `{label} : le serveur prend son personnage 0,12 s après le contact`)
	local v = rootOf(ben).AssemblyLinearVelocity
	check(near(v.X, 0, 0.01) and near(v.Z, -20, 0.01) and near(v.Y, 44.145, 0.01), `{label} : la vitesse du ragdoll ({v.X}, {v.Y}, {v.Z})`)
	check(m ~= nil and near(m.PlaneVelocity.X, 0, 0.01) and near(m.PlaneVelocity.Y, -20, 0.01), `{label} : 20 studs/s tenus à plat`)
	check(m ~= nil and string.find(tostring(m.VelocityConstraintMode), "Plane", 1, true) ~= nil and m.SecondaryTangentAxis.Z == 1, `{label} : à plat seulement, la hauteur est libre`)
	check(humanoidOf(ben).PlatformStand ~= true, `{label} : ni couché, ni articulations coupées`)
	check(rootOf(ben):FindFirstChild("BatRagdoll", true) == nil, `{label} : pas de pièces de ragdoll`)
	advance(0.4, HZ)
	check(mover(ben) ~= nil, `{label} : poussée tenue 0,4 s`)
	advance(0.08, HZ)
	check(mover(ben) == nil, `{label} : plus de poussée après 0,45 s`)
	advance(1.95 - (now() - T0), HZ)
	check(BatService.IsRagdolled(ben) and ownerOf(ben) == nil and at("BatStun", 2) == nil, `{label} : encore assommé à 1,95 s`)
	advance(0.1, HZ)
	check(close(at("BatStun", 2), 2), `{label} : réveillé à 2 s ({at("BatStun", 2)})`)
	check(#ALLOWS == 2 and ALLOWS[2].s == 0, `{label} : relevé annoncé à l'anti-triche`)
	rendu(label)
end

if not ON then
	section("Coupé : comme avant, même prêt et parti au clic")
	for _, arg in { true, false } do
		fresh()
		swing(arg)
		advance(HZ, HZ)
		ragdoll(`coupé ({arg})`, "Knockback")
		advance(2.1, HZ)
		rendu(`coupé ({arg}), fini`)
	end
	fresh(nil, { Kind = "PlayerItem", VictimUserId = 999, Rarity = "Rare" })
	swing(true)
	advance(HZ, HZ)
	ragdoll("coupé, voleur", "Stun")
	check(#DROPPED == 1, "coupé, voleur : objet lâché tout de suite")
else
	section("2. L'heure du contact")
	fresh()
	swing(true)
	flight("au clic, 50 ms", 0.117)
	PING = 0.1
	fresh()
	swing(true)
	flight("au clic, 100 ms", 0.067)
	PING = 0.3
	fresh()
	swing(true)
	flight("au clic, 300 ms", 0)
	PING = 0.05
	fresh()
	swing(false)
	flight("à l'Impact", 0)
	fresh()
	swing()
	flight("sans argument", 0)
	fresh()
	fireAs(ann, "SwingBat", "clic")
	fireAs(ann, "SwingBat", 0.1)
	advance(0.1, HZ)
	check(hits == 0 and at("BatStun") == nil, "argument qui n'est pas un booléen : coup refusé par Net")

	section("3. Objet lâché")
	for _, case in { { "voleur", { Kind = "PlayerItem", VictimUserId = 999, Rarity = "Rare" } }, { "porteur", { Kind = "NPCItem", Rarity = "Rare" } } } do
		fresh(nil, case[2])
		swing(true)
		advance(HZ, HZ)
		check(#DROPPED == 1 and close(DROPPED[1].t - T0, 0), `{case[1]} : objet lâché à l'accord, pas au contact`)
		local _, value = at("BatStun")
		check(value == "Launch", `{case[1]} : envolé ({value})`)
		advance(0.3, HZ)
		check(ownerOf(ben) == nil and mover(ben) ~= nil, `{case[1]} : en l'air`)
		advance(1.8, HZ)
		rendu(case[1])
	end

	section("4. Il meurt, part, réapparaît, entre dans une scène ou dans un autre ragdoll")
	for _, moment in { { "pendant l'attente", 0.05 }, { "pendant le pli", 0.18 }, { "en l'air", 0.4 } } do
		for _, attribute in { "CutsceneSafe", "RevealProtected", "TruckSceneSafe" } do
			fresh()
			swing(true)
			advance(moment[2], HZ)
			ben:SetAttribute(attribute, true)
			advance(0.2, HZ)
			rendu(`{attribute} {moment[1]}`)
			ben:SetAttribute(attribute, nil)
		end
		fresh()
		swing(true)
		advance(moment[2], HZ)
		local humanoid, root = humanoidOf(ben), rootOf(ben)
		kill(ben)
		advance(0.2, HZ)
		check(not BatService.IsRagdolled(ben) and root:FindFirstChild("BatLaunch") == nil, `mort {moment[1]} : plus rien sur le corps`)
		check(humanoid.AutoRotate == true and JUMPS[ben] == nil, `mort {moment[1]} : tout est rendu`)
		body(ben, STREET + Vector3.new(0, 0, -30))
		advance(2, HZ)
		rendu(`réapparu après une mort {moment[1]}`)
		check(near(rootOf(ben).Position.Z, -30, 0.01), `réapparu après une mort {moment[1]} : pas poussé, pas replacé`)
		fresh()
		swing(true)
		advance(moment[2], HZ)
		body(ben, STREET + Vector3.new(0, 0, -30)) -- Reset : personnage changé sans mort
		advance(2.1, HZ)
		rendu(`personnage changé {moment[1]}`)
		check(near(rootOf(ben).Position.Z, -30, 0.01), `personnage changé {moment[1]} : pas poussé, pas replacé`)
		for name, set in { vitre = THROWN, capture = CAUGHT } do
			fresh()
			swing(true)
			advance(moment[2], HZ)
			set[ben] = true
			for _, part in ben.Character:GetChildren() do
				if part:IsA("BasePart") then
					rawset(part, "_networkOwner", nil) -- l'autre ragdoll a pris le corps
				end
			end
			humanoidOf(ben).PlatformStand = true
			advance(2.2, HZ)
			check(not BatService.IsRagdolled(ben) and mover(ben) == nil and JUMPS[ben] == nil, `{name} {moment[1]} : l'envol s'arrête`)
			check(ownerOf(ben) == nil and humanoidOf(ben).PlatformStand == true, `{name} {moment[1]} : l'autre ragdoll garde le corps`)
			humanoidOf(ben).PlatformStand = false
		end
		local gone = newPlayer("Parti")
		body(gone, STREET)
		ready(gone)
		fresh(STREET + Vector3.new(0, 0, 40))
		body(ben, STREET + Vector3.new(0, 0, 100))
		moveTo(ann, STREET + FROM, Vector3.new(0, 0, -1))
		swing(true)
		advance(moment[2], HZ)
		check(gone:GetAttribute("BatStun") == "Launch", `départ {moment[1]} : il était touché`)
		leave(gone)
		advance(2.2, HZ)
		check(not BatService.IsRagdolled(gone), `départ {moment[1]} : oublié, sans erreur`)
	end

	for phase = 0, 6 do -- la ronde de BatService passe toutes les 0,1 s : la mort tombe entre deux rondes
		fresh()
		advance(phase * HZ, HZ)
		swing(true)
		advance(0.1, HZ)
		kill(ben)
		local before = #log
		advance(0.2, HZ)
		check(at("BatLaunch") == nil and #log == before, `mort une image avant le contact ({phase}) : pas de contact`)
	end

	section("5. Second coup")
	fresh()
	giveBat(cat).Parent = cat.Character
	moveTo(cat, STREET + FROM, Vector3.new(0, 0, -1))
	swing(true)
	advance(0.05, HZ)
	fireAs(cat, "SwingBat", true)
	advance(0.3, HZ)
	check(at("BatLaunch", 2) == nil and hits == 1, `second frappeur pendant l'attente : refusé ({hits})`)
	moveTo(cat, rootOf(ben).Position + FROM, Vector3.new(0, 0, -1))
	advance(0.6, HZ)
	fireAs(cat, "SwingBat", true)
	advance(0.2, HZ)
	check(at("BatLaunch", 2) == nil and hits == 1, `en l'air ou à terre : refusé ({hits})`)
	advance(1.2, HZ)
	rendu("après un second coup refusé")
	table.clear(log)
	table.clear(ALLOWS)
	hits = 0
	moveTo(ben, STREET)
	moveTo(ann, STREET + FROM, Vector3.new(0, 0, -1))
	moveTo(cat, STREET + Vector3.new(90, 0, 0))
	swing(true)
	flight("refrappé une fois relevé", 0.117)

	section("5 bis. Coup gardé (BatSeenHit) : son attente est prise sur celle du contact")
	local rewind = requireModule(SERVICES:FindFirstChild("PvP"):FindFirstChild("BatRewind"), "server")
	local real = table.clone(rewind)
	PING = 0
	for _, case in { { true, 0.167 }, { false, 0 } } do -- parti au clic ou à l'Impact ; accordé 0,1 s après son arrivée (0,22 − 0,12)
		fresh()
		local arrived = now()
		rewind.On, rewind.Wide, rewind.Clear = function() return true end, function() return true end, function() return true end
		rewind.ViewOf = function() return { Missed = true, From = rootOf(ann).Position } end
		rewind.Later = function(view) return view end
		rewind.Seen = function(_, _, root)
			if now() - arrived < 0.09 then
				return nil, "pas encore là"
			end
			return root.Position, ""
		end
		swing(case[1])
		advance(0.5, HZ)
		local accepted, contact = at("BatStun"), at("BatLaunch")
		check(accepted ~= nil and accepted >= 0.09 and accepted <= 0.14, `gardé : accordé plus tard ({accepted})`)
		check(contact ~= nil and math.abs(contact - math.max(case[2], accepted or 0)) <= 0.02, `gardé : contact à l'heure de l'écran, jamais avant l'accord ({contact})`)
		for name, fn in real do
			rewind[name] = fn
		end
	end
	PING = 0.05

	section("6. Ce qui garde le ragdoll")
	fresh(nil, { Kind = "PlayerItem", VictimUserId = 1, Rarity = "Rare" })
	local shown = 0
	local realScene = BatService.SceneAfterHit
	BatService.SceneAfterHit = function()
		return function()
			shown += 1
		end
	end
	swing(true)
	advance(HZ, HZ)
	ragdoll("home run", "Stun")
	check(shown == 1, "home run : la scène part")
	BatService.SceneAfterHit = realScene
	fresh()
	T0 = now()
	BatService._Gear.Apply("équipement", rootOf(ann), {
		player = ben, root = rootOf(ben), humanoid = humanoidOf(ben), payload = nil, usage = "Free", distance = 4, push = nil, glass = false,
	}, now())
	advance(HZ, HZ)
	ragdoll("équipement", "Knockback")
	fresh()
	T0 = now()
	check(BatService.Fling(ben, Vector3.new(0, 0, -1), 9, 0.45) == true, "projection d'une défense")
	check(humanoidOf(ben).PlatformStand == true and at("BatLaunch") == nil, "projection d'une défense : ragdoll")
end

section("7. Zone safe : rien ne change")
local HUB_AT = Vector3.new(-40, 3, 0)
fresh(HUB_AT)
swing(true)
advance(0.5, HZ)
check(ben:GetAttribute("BatPush") ~= nil and ben:GetAttribute("BatPushSide") ~= nil, "coup léger sur place")
check(at("BatStun") == nil and at("BatLaunch") == nil and #ALLOWS == 0 and not BatService.IsRagdolled(ben), "ni assommé, ni envolé")
check((rootOf(ben).Position - HUB_AT).Magnitude < 0.01 and ownerOf(ben) == ben, "pas déplacé")
fresh(HUB_AT, { Kind = "PlayerItem", VictimUserId = 1, Rarity = "Rare" })
swing(true)
advance(0.5, HZ)
local _, defended = at("BatStun")
check(defended == "Stun" and at("BatLaunch") == nil and not BatService.IsRagdolled(ben), `son voleur dans le hub : assommé sur place ({defended})`)

local bad = {}
for _, line in LOG do
	if line.kind == "WARN" and (string.find(line.text, "tick", 1, true) or string.find(line.text, "attempt", 1, true)) then
		table.insert(bad, line.text)
	end
end
check(#bad == 0, "aucune erreur dans la sortie " .. table.concat(bad, " | "))
summary("scénario " .. SCENARIO)
