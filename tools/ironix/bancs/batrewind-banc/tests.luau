--!nocheck
-- Banc batrewind (Cantin 21/12). SCENARIO : « on », « on-2 » (autres tirages), « off », « mut-<nom> ». Voir run.sh.
-- Réseau simulé (hypothèses du banc, tirées à chaque essai, jamais lues dans Config/Bat.Rewind) :
--   ping aller-retour 0 à 250 ms ; GetNetworkPing à ± 10 % près ; gigue du coup 0 à 30 ms ;
--   copie du frappeur sur le serveur : aller + tampon de 0,12 à 0,32 s ; image de la cible chez le frappeur : retour + tampon
--   de 0,07 à 0,17 s (relevé du 24/11 en Studio : 0,34 s pour les deux tampons ensemble, dont 0,12 d'affichage).
-- Vu comme touché : à 7 studs au plus et à 60° au plus du regard, ou à moins de 3 studs, sur l'écran du frappeur à l'Impact.
-- Vu comme raté : à plus de 8 studs. Entre les deux : ni l'un ni l'autre.
local MUTANT = string.match(SCENARIO, "^mut%-(.+)$")
local ON = SCENARIO ~= "off"
local function patch(key, from, to)
	local source = string.gsub(SOURCES[key], "\r", "")
	local at, stop = string.find(source, from, 1, true)
	assert(at, `patch introuvable dans {key} : {from}`)
	SOURCES[key] = string.sub(source, 1, at - 1) .. to .. string.sub(source, stop + 1)
end
local function setFeature(name, value)
	local key = "shared/Config/Features.luau"
	local text, n = string.gsub(SOURCES[key], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1, `Features.{name} introuvable ({n})`)
	SOURCES[key] = text
end
setFeature("BatServerRewind", ON)
setFeature("BatServerRewindDev", false)
for _, name in { "BatFreePvP", "BatReachV2", "SafeZoneBat" } do
	setFeature(name, true)
end
local BAT, REWIND = "server/Services/BatService.luau", "server/Services/PvP/BatRewind.luau"
local MUTANTS = {
	retour = { REWIND, "At = now - math.min(network + rules.ViewSeconds, rules.MaxSeconds)", "At = now" },
	avance = { REWIND, "from += lead", "from += lead * 0" },
	borne = { REWIND, "math.min(network + rules.ViewSeconds, rules.MaxSeconds)", "(network + rules.ViewSeconds)" },
	saut = { REWIND, "track = nil :: any -- téléporté", "track.MovedAt = now" },
	cadence = { BAT, "nextSwingAt[player] or -math.huge) + Bat.Cooldown", "nextSwingAt[player] or -math.huge) + 0" },
	son = { "client/Controllers/BatController.luau", "return -- déjà entendu", "local _ = 0 -- déjà entendu" },
}
if MUTANT then
	patch(table.unpack((assert(MUTANTS[MUTANT], "mutant inconnu"))))
end

VERIFIED = { n = 0 }
SOURCES["stub/AntiCheatService"] = "local A = {} function A.Allow() end function A.Verify() VERIFIED.n += 1 return true end return A"
SOURCES["server/Services/StatsService.luau"] = "local S = {} function S.SetSpeedModifier() end return S"
SOURCES["server/Services/CarryService.luau"] = [==[
local C = {}
function C.GetPayload() return nil end
function C.IsCarrying() return false end
function C.OnDropExpired() return function() end end
function C.IsFallenDrop() return false end
function C.GetDrop() return nil end
return C
]==]
SOUNDS = {}
SOURCES["shared/Anim/MarkerSounds.luau"] = "local M = {} function M.play(name, part) table.insert(SOUNDS, { name = name, part = part }) end return M"
moduleScript(folder(SERVICES, "PvP"), "BatRewind", REWIND)

-- Absents du faux Roblox d'a32 : aucune pièce ne contient la cible.
OverlapParams = { new = function() return { FilterType = "Enum.RaycastFilterType.Exclude", FilterDescendantsInstances = {} } end }
Methods.GetPartsInPart = function() return {} end
NetServer = sharedModule("Net/Net")
BatService = serverModule("BatService")
BatService.Init()
flush()

local HZ = 1 / 60
-- Tirages reproductibles (le Random du faux Roblox est commun à tout le banc).
local seed = if SCENARIO == "on-2" then 77 else 2112
local function rand(a, b)
	seed = (seed * 48271) % 2147483647
	return a + (b - a) * seed / 2147483647
end
local FAR = Vector3.new(4000, 3, 0) -- couloir, loin de la zone safe du faux hub
local ann = newPlayer("Ann")
local ben = newPlayer("Ben")
for _, p in { ann, ben } do
	spawnCharacter(p, FAR + Vector3.new(0, 0, if p == ann then 0 else 300))
end
giveBat(ann).Parent = ann.Character
local PING = 0
rawset(ann, "GetNetworkPing", function()
	return PING
end)
local hits = {}
BatService.OnHit(function(_, target, usage)
	table.insert(hits, { target = target, usage = usage })
end)
local function rotate(v, degrees)
	local a = math.rad(degrees)
	return Vector3.new(v.X * math.cos(a) - v.Z * math.sin(a), 0, v.X * math.sin(a) + v.Z * math.cos(a))
end
local function settle() -- étourdissement et relevé finis, relevés vieux
	BEFORE_FRAME = nil
	moveTo(ann, FAR + Vector3.new(0, 0, -900))
	moveTo(ben, FAR + Vector3.new(0, 0, 900))
	advance(2.8, 0.1)
end

-- Un essai : hitterAt(t) et `look` du frappeur sur SON client, targetAt(t) la copie de la cible sur le serveur ; le coup part à
-- t = 0. Renvoie touché ?, distance vue, angle vu, distance à l'écran de la victime.
local function trial(rtt, hitterAt, look, targetAt, speed)
	settle()
	local up, view = rand(0.12, 0.32), rand(0.07, 0.17)
	local arrive = rtt / 2 + rand(0, 0.03)
	PING = rtt * rand(0.9, 1.1)
	humanoidOf(ann).WalkSpeed = speed
	humanoidOf(ben).WalkSpeed = speed
	local START = now() + 0.9 - arrive -- heure du serveur au moment où le coup part
	local function pose()
		local t = now() - START
		moveTo(ann, hitterAt(t - rtt / 2 - up), look)
		moveTo(ben, targetAt(t))
	end
	BEFORE_FRAME = pose
	pose()
	advance(0.9, HZ)
	pose()
	local before = #hits
	fireAs(ann, "SwingBat")
	flush()
	BEFORE_FRAME = nil
	local offset = targetAt(-rtt / 2 - view) - hitterAt(0)
	local distance = offset.Magnitude
	local dot = if distance > 1e-6 then math.clamp(offset.Unit:Dot(look.Unit), -1, 1) else 1
	-- Victime : ping de 80 ms, tampons de 0,22 et 0,12 s ; elle apprend le coup un aller plus tard.
	local victim = (targetAt(arrive + 0.04 + 0.04 + 0.22) - hitterAt(arrive - rtt / 2 - up - 0.12)).Magnitude
	return #hits > before, distance, math.deg(math.acos(dot)), victim
end

local LAT = { 0, 0.05, 0.1, 0.15, 0.2, 0.25 }
local SPEEDS = { 45, 70, 100, 140 } -- marche réelle dans le couloir, du départ aux dernières zones
local function straight(at, velocity)
	return function(t)
		return at + velocity * t
	end
end
-- Course qui passe par `at` à t = 0 et a tourné de `degrees` à l'instant `turn` (négatif).
local function bent(at, velocity, turn, degrees)
	local after = rotate(velocity, degrees)
	return function(t)
		return if t > turn then at + after * t else at + after * turn + velocity * (t - turn)
	end
end
local X = Vector3.new(1, 0, 0)
-- `lag` : retard moyen de l'image (retour + 0,12 s) ; la cible est posée pour être VUE à (gap, aside) du frappeur, à peu près.
local KINDS = {
	{ "poursuite", function(speed, lag, gap)
		return straight(FAR, X * speed * rand(0.9, 1.1)), X, straight(FAR + gap + X * speed * lag, X * speed)
	end },
	{ "croisement", function(speed, lag, gap)
		local velocity = Vector3.new(0, 0, speed)
		return straight(FAR, Vector3.zero), X, straight(FAR + gap + velocity * lag, velocity)
	end },
	{ "virages", function(speed, lag, gap)
		local its = X * speed
		return bent(FAR, X * speed * rand(0.9, 1.1), -rand(0, 0.5), rand(-45, 45)), X, bent(FAR + gap + its * lag, its, -rand(0, 0.5), rand(-60, 60))
	end },
	{ "face à face", function(speed, lag, gap)
		return straight(FAR, X * speed), X, straight(FAR + gap - X * speed * lag, X * -speed)
	end },
	{ "arrêt", function(_, _, gap)
		return straight(FAR, Vector3.zero), X, straight(FAR + gap, Vector3.zero)
	end },
}
local TRIES = if MUTANT then 3 else 14
local results = {}
local function add(key, touched, distance, angle, victim)
	local r = results[key] or { seen = 0, refused = 0, missed = 0, wrong = 0, victim = 0, hits = 0 }
	results[key] = r
	if distance <= 7 and (angle <= 60 or distance < 3) then
		r.seen += 1
		r.refused += if touched then 0 else 1
	elseif distance > 8 then
		r.missed += 1
		r.wrong += if touched then 1 else 0
	end
	if touched then
		r.hits += 1
		r.victim += victim
	end
end
local function percent(a, b)
	return if b > 0 then 100 * a / b else 0
end
local function row(label)
	local r = results[label]
	print(string.format("MESURE %-4s %-12s vus touchés refusés %5.1f %% (sur %d) ; vus ratés comptés %5.1f %% (sur %d) ; écran de la victime %4.1f studs", SCENARIO, label, percent(r.refused, r.seen), r.seen, percent(r.wrong, r.missed), r.missed, if r.hits > 0 then r.victim / r.hits else 0))
end

if MUTANT == nil or MUTANT == "retour" or MUTANT == "avance" then
	section("1. mesure")
	for _, rtt in LAT do
		for _, speed in SPEEDS do
			for _, kind in KINDS do
				for _ = 1, TRIES do
					local gap = Vector3.new(rand(1, 14), 0, rand(-3, 3))
					local hitterAt, look, targetAt = kind[2](speed, rtt / 2 + 0.12, gap)
					local touched, distance, angle, victim = trial(rtt, hitterAt, look, targetAt, speed)
					if kind[1] ~= "arrêt" then
						for _, key in { `{math.round(rtt * 1000)} ms`, `{speed} studs/s`, "tout" } do
							add(key, touched, distance, angle, victim)
						end
					end
					add(kind[1], touched, distance, angle, victim)
				end
			end
		end
	end
	for _, rtt in LAT do
		row(`{math.round(rtt * 1000)} ms`)
	end
	for _, speed in SPEEDS do
		row(`{speed} studs/s`)
	end
	for _, kind in KINDS do
		row(kind[1])
	end
	row("tout")
	local all, still = results.tout, results["arrêt"]
	check(all.seen >= 60 and all.missed >= 60, `assez d'essais ({all.seen} vus touchés, {all.missed} vus ratés)`)
	check(still.refused == 0 and still.wrong == 0, "deux joueurs arrêtés : jamais d'écart")
	if ON then
		check(percent(all.refused, all.seen) <= 25, `vus touchés refusés : 25 % au plus ({percent(all.refused, all.seen)})`)
		check(percent(all.wrong, all.missed) <= 25, `vus ratés comptés : 25 % au plus ({percent(all.wrong, all.missed)})`)
	else
		check(percent(all.refused, all.seen) >= 40, `coupé : le défaut signalé est bien là ({percent(all.refused, all.seen)} % refusés)`)
	end
end

-- Scène posée à la main : en `back` s, la copie de la cible passe de `from` à `to` ; frappeur immobile.
local function scene(from, to, back, ping, prepare)
	settle()
	PING = ping
	humanoidOf(ann).WalkSpeed, humanoidOf(ben).WalkSpeed = 100, 100
	moveTo(ann, FAR, X)
	moveTo(ben, from)
	advance(0.9, HZ)
	if prepare then
		prepare()
	end
	local steps = math.max(math.round(back / HZ), 1)
	for i = 1, steps do
		moveTo(ben, from:Lerp(to, i / steps))
		advance(HZ, HZ)
	end
	local before = #hits
	fireAs(ann, "SwingBat")
	flush()
	return #hits > before
end
section("2. client menteur, cadence")
local FRONT = FAR + X * 5
if ON then
	-- 0,7 s de course à 100 studs/s : hors de portée depuis 0,68 s, plus que tout retour permis.
	check(not scene(FRONT, FAR + X * 75, 0.7, 5), "ping gonflé à 5 s : retour borné, rien de touché")
	check(not scene(FRONT, FAR + X * 75, 0.7, 0 / 0) and not scene(FRONT, FAR + X * 75, 0.7, -1), "ping illisible : rien de touché")
	check(not scene(FRONT, FAR + X * 60, HZ, 0.25), "cible téléportée 55 studs plus loin : pas frappée à son ancienne place")
end
check(scene(FRONT, FRONT, 0.1, 0.25), "cible immobile à 5 studs : touchée")
check(not scene(FAR + X * 12, FAR + X * 12, 0.1, 0, function()
	rootOf(ann).AssemblyLinearVelocity = Vector3.new(5000, 0, 0)
end), "vitesse déclarée de 5 000 studs/s, sans bouger : aucune portée gagnée")
rootOf(ann).AssemblyLinearVelocity = Vector3.zero
check(not scene(FAR + X * 45, FAR + X * 45, 0.05, 0, function()
	moveTo(ann, FAR + X * 30, X)
end), "frappeur téléporté de 30 studs : aucune avance gagnée (cible à 15 studs)")
settle()
moveTo(ann, FAR, X)
VERIFIED.n = 0
for _ = 1, 100 do
	fireAs(ann, "SwingBat")
	advance(0.1, 0.1)
end
check(VERIFIED.n >= 9 and VERIFIED.n <= 13, `10 coups par seconde pendant 10 s : {VERIFIED.n} pris en compte (13 au plus)`)
-- Coups honnêtes toutes les 0,8 s, arrivés avec 0 ou 0,2 s de gigue.
advance(2, 0.1)
VERIFIED.n = 0
local clock = 0
for i = 1, 40 do
	local at = i * 0.8 + (if i % 2 == 0 then 0 else 0.2)
	advance(at - clock, at - clock)
	clock = at
	fireAs(ann, "SwingBat")
	flush()
end
check((VERIFIED.n == 40) == ON, `40 coups honnêtes avec gigue : {VERIFIED.n} pris en compte (40 allumé)`)

section("3. murs et zone safe")
local wall
local function putWall(x)
	return function()
		wall = make("Part", { Name = "Wall", Anchored = true, CanCollide = true, Size = Vector3.new(1, 40, 40), CFrame = CFrame.new(FAR + X * x) }, Workspace)
	end
end
check(not scene(FRONT, FRONT, 0.1, 0.1, putWall(2.5)), "mur entre les deux : refusé")
wall:Destroy()
if ON then
	-- Ping 80 ms : image vieille d'environ 0,2 s ; vue à 5 studs, elle est déjà 12 studs plus loin, derrière un mur.
	check(scene(FRONT, FAR + X * 17, 0.2, 0.08, putWall(12)), "vue devant le mur, passée derrière depuis : touchée")
	wall:Destroy()
end
local zone
check(not scene(FRONT, FAR + X * 11, 0.1, 0.1, function()
	zone = make("Part", { Name = "SafeZone", Anchored = true, CanCollide = false, Size = Vector3.new(20, 40, 40), CFrame = CFrame.new(FAR + X * 18) }, Workspace)
	addTag(zone, "SafeZone")
end), "déjà en zone safe sur le serveur : protégée, même vue dehors")
zone:Destroy()

section("4. son chez le frappeur (BatController)")
settle()
Players.LocalPlayer = ann
-- Le faux réseau est instantané, le vrai non : l'envoi du client est jeté (joueur « parti »), fireAs fait arriver le coup après.
CLIENT_PLAYER = make("Player", { Name = "Parti" })
clientModule("BatController").Start()
flush()
local function clientSwing(at)
	settle()
	PING = 0
	moveTo(ann, FAR, X)
	moveTo(ben, at)
	advance(0.9, HZ)
	table.clear(SOUNDS)
	batOf(ann).Activated:Fire()
	flush()
	return #SOUNDS
end
check(clientSwing(FRONT) == (if ON then 1 else 0), `cible vue touchée : son tout de suite, allumé seulement ({#SOUNDS})`)
fireAs(ann, "SwingBat")
flush()
check(BatService.IsStunned(ben) and #SOUNDS == 1, `confirmation du serveur : un seul son en tout ({#SOUNDS})`)
check(clientSwing(FAR + X * 12) == 0, "cible hors de portée : aucun son")
check(clientSwing(FAR - X * 5) == 0, "cible dans le dos : aucun son")

section("sortie")
check(not logHas("BatRewind", "WARN") and not logHas("traceback", "WARN"), "aucune erreur")
summary(`scénario {SCENARIO}`)
