--!nocheck
-- Banc batte2512 (25/12). SCENARIO : « on », « on-2 » (autres tirages), « off », « mut-<nom> ». Voir run.sh.
-- Deux scènes dans le même faux monde, loin l'une de l'autre : SRV, ce que le serveur tient (Ann et Ben), et CLI, l'écran du
-- frappeur (ses jumeaux AnnC, le joueur local, et BenC). Le banc fait le réseau entre les deux : SwingBat arrive un aller plus tard,
-- les attributs de Ben repartent vers BenC un retour plus tard. Hypothèses (tirées à chaque essai, jamais lues dans Config/Bat) :
--   ping 50, 100 ou 200 ms aller-retour, GetNetworkPing à ± 10 % ; gigue du coup 0 à 30 ms ;
--   copie du frappeur sur le serveur : aller + tampon de 0,12 à 0,32 s, regard compris ; image de la cible chez lui : retour +
--   tampon de 0,07 à 0,17 s (relevé du 24/11 en Studio : 0,34 s pour les deux tampons ensemble).
-- SwingBat de Clément (v8) : marqueur Impact à 0,167 s. Vu touché : à 7 studs au plus et à 60° au plus du regard, ou à moins de
-- 3 studs, à l'écran du frappeur, au clic ou à l'Impact. Vu manqué : à plus de 8 studs du clic à l'Impact.
local MUTANT = string.match(SCENARIO, "^mut%-(.+)$")
local ON = SCENARIO ~= "off"
local IMPACT = 0.167
local function patch(key, from, to)
	local source = string.gsub(SOURCES[key], "\r", "")
	local at, stop = string.find(source, from, 1, true)
	assert(at, `patch introuvable dans {key} : {from}`)
	SOURCES[key] = string.sub(source, 1, at - 1) .. to .. string.sub(source, stop + 1)
end
local function setFeature(name, value, optional)
	local key = "shared/Config/Features.luau"
	local text, n = string.gsub(SOURCES[key], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1 or optional, `Features.{name} introuvable ({n})`)
	SOURCES[key] = text
	return n == 1
end
-- Absent (code d'avant le 25/12) : le banc tourne quand même, pour montrer le défaut.
local KNOWN = setFeature("BatSeenHit", ON, true)
setFeature("BatSeenHitDev", false, true)
setFeature("BatServerRewindDev", false)
for _, name in { "BatServerRewind", "BatFreePvP", "BatReachV2", "SafeZoneBat", "SafeHitInPlace", "BeginnerRobShield", "StrikeFeel" } do
	setFeature(name, true)
end
local BAT, REWIND, CLIENT = "server/Services/BatService.luau", "server/Services/PvP/BatRewind.luau", "client/Controllers/BatController.luau"
local MUTANTS = {
	plafond = { REWIND, "+ view.Slip > Bat.SeenHit.MaxStuds", "+ view.Slip > math.huge" },
	fenetre = { REWIND, "if wide then Bat.SeenHit.ViewSlack else", "if false then 0 else" },
	garde = { BAT, "if resolveSwing(player, root, now, view, giveBack, false) and rewind", "if resolveSwing(player, root, now, view, giveBack, false) and false" },
	verifie = { BAT, "if held and not AntiCheatService.Verify(player) then", "if false then" },
	releve = { REWIND, "local track = record(target, root, now, not wide)", "local track = record(target, root, now, true)" },
	couvert = { REWIND, "if wide and not known then", "if false then" },
	capture = { BAT, "if busyReason(player, true, false) ~= nil or RevealState.IsProtected(player) then", "if false then" },
	mur = { BAT, "blocked = not BatRewind.Clear(view, seen, params) and", "blocked = false and" },
	cadence = { BAT, "if BatRewind.Wide() then Bat.SeenHit.CooldownSlack else", "if false then 0 else" },
	sure = { CLIENT, "elseif target and sureHit(swing, target) then", "elseif target then" },
	bouclier = { CLIENT, "or plotShielded(target.Player))", ")" },
	manque = { CLIENT, 'and reading(mine) ~= "Near" then', "then" },
	clic = { CLIENT, 'if mine and reading(mine) == "In" then', "if false then" },
	souffle = { CLIENT, "RefusedHit.setMuted(swing.Track, true)", "local _ = 0" },
	attente = { CLIENT, "swing.Confirmed = show", "show()" },
}
if MUTANT then
	patch(table.unpack((assert(MUTANTS[MUTANT], "mutant inconnu"))))
end

VERIFIED = { n = 0 }
SOURCES["stub/AntiCheatService"] = "local A = {} function A.Allow() end function A.Verify() VERIFIED.n += 1 return not VERIFIED.cheat end return A"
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
SOURCES["shared/Anim/MarkerSounds.luau"] = [==[
local M = { Player = {} }
function M.find() return nil end
function M.play(name, part) table.insert(SOUNDS, { t = os.clock(), name = name, part = part }) end
return M
]==]
-- AnimationController : SwingBat au marqueur Impact simulé dans le temps ; comme le vrai, le son du marqueur d'abord, sauf
-- lecture muette (Shared/RefusedHit), puis les autres branchements.
SWINGS = {}
NO_TRACK = false
SOURCES["stub/AnimationController"] = [==[
local Shared = game:GetService("ReplicatedStorage").Shared
local MarkerSounds = require(Shared.Anim.MarkerSounds)
local muted = Shared:FindFirstChild("RefusedHit")
local A = { played = {} }
local track = { Speed = 1, IsPlaying = true, signal = newSignal() }
function track.GetMarkerReachedSignal() return track.signal end
function track.AdjustSpeed(self, speed) self.Speed = speed if speed == 0 then table.insert(SWINGS, { t = os.clock(), stop = true }) end end
function A.PlayPlayer(name)
	table.insert(A.played, name)
	if name ~= "SwingBat" or NO_TRACK then return nil end
	table.insert(SWINGS, { t = os.clock() })
	task.delay(0.167, function()
		if not (muted and require(muted).isMuted(track)) then
			MarkerSounds.play("SwingBat_Impact", game:GetService("Players").LocalPlayer.Character.HumanoidRootPart)
		end
		track.signal:Fire()
	end)
	return track
end
function A.StopPlayer() end
return A
]==]
moduleScript(folder(SERVICES, "PvP"), "BatRewind", REWIND)
CAUGHT = {} -- attrapés par un vigile
SOURCES["server/Services/GuardService.luau"] = "local G = {} function G.IsStunned(player) return CAUGHT[player] == true end return G"
moduleScript(SERVICES, "GuardService", "server/Services/GuardService.luau")
OverlapParams = { new = function() return { FilterType = "Enum.RaycastFilterType.Exclude", FilterDescendantsInstances = {} } end }
Methods.GetPartsInPart = function() return {} end
NetServer = sharedModule("Net/Net")
BatService = serverModule("BatService")
BatService.Init()
flush()

local HZ = 1 / 60
local seed = if SCENARIO == "on-2" then 77 else 2512
local function rand(a, b)
	seed = (seed * 48271) % 2147483647
	return a + (b - a) * seed / 2147483647
end
local SRV = Vector3.new(4000, 3, 0) -- rue, loin de la zone safe du faux hub
local CLI = Vector3.new(4000, 3, 60000)
local UP = Vector3.new(0, 1, 0)
local X, Z = Vector3.new(1, 0, 0), Vector3.new(0, 0, 1)
local ann, ben, annC, benC = newPlayer("Ann"), newPlayer("Ben"), newPlayer("AnnC"), newPlayer("BenC")
local cat, dan, eve = newPlayer("Cat"), newPlayer("Dan"), newPlayer("Eve") -- joueurs du serveur, loin sauf dans les sections 6 et 7
for i, p in { ann, ben, annC, benC, cat, dan, eve } do
	spawnCharacter(p, SRV + X * 500 * i)
end
giveBat(ann).Parent = ann.Character
giveBat(annC).Parent = annC.Character
for _, p in { cat, dan, eve } do
	giveBat(p).Parent = p.Character
end
local PING, RTT, JITTER = 0, 0, 0
for _, p in { ann, annC, cat, dan, eve } do
	rawset(p, "GetNetworkPing", function()
		return PING
	end)
end
local hits = {}
BatService.OnHit(function(hitter, target, usage)
	table.insert(hits, { t = now(), target = target, usage = usage })
end)

-- Le réseau.
local SENDS = {}
local realFire = Methods.FireServer
function Methods.FireServer(self, ...)
	if self.Name ~= "SwingBat" then
		return realFire(self, ...)
	end
	table.insert(SENDS, now())
	taskLib.delay(RTT / 2 + JITTER, function()
		fireAs(ann, "SwingBat")
	end)
end
for _, attribute in { "BatStun", "BatPushSide", "BatPush" } do
	ben:GetAttributeChangedSignal(attribute):Connect(function()
		local value = ben:GetAttribute(attribute)
		taskLib.delay(RTT / 2, function()
			benC:SetAttribute(attribute, value)
		end)
	end)
end
Players.LocalPlayer = annC
CLIENT_PLAYER = make("Player", { Name = "Parti" })
-- Le client n'écoute que ses jumeaux : les joueurs du serveur sont de l'autre côté du réseau.
for _, p in { ann, ben, cat, dan, eve } do
	p.Parent = nil
end
clientModule("BatController").Start()
flush()
for _, p in { ann, ben, cat, dan, eve } do
	p.Parent = Players
end

-- Tampons du frappeur et de l'affichage, au plus court et au plus long ; « large » : bien au-delà de ce que Config/Bat suppose.
local BUFFERS = if SCENARIO == "large" then { 0.05, 0.42, 0.03, 0.25 } else { 0.12, 0.32, 0.07, 0.17 }
local SHOCKS = { SwingBat_Hit = true, Batte_Coup = true }
local function heard(shock) -- choc entendu sur BenC, ou souffle sur AnnC : heures
	local out = {}
	for _, s in SOUNDS do
		if if shock then SHOCKS[s.name] and s.part == rootOf(benC) else s.name == "SwingBat_Impact" and s.part == rootOf(annC) then
			table.insert(out, s.t)
		end
	end
	return out
end
local function settle() -- étourdissement et relevé finis, relevés vieux
	BEFORE_FRAME = nil
	for i, p in { ann, ben, annC, benC, cat, dan, eve } do
		moveTo(p, SRV + X * 900 * i + UP * 0)
	end
	advance(2.8, 0.1)
end

-- Un essai. `scene` : HitterAt(t), LookAt(t), TargetAt(t), en studs autour de zéro, sur l'horloge du frappeur (clic à t = 0) ; la cible
-- est donnée telle que le frappeur la voit. Rend ce que le joueur a vu, entendu et ce que le serveur a compté.
local function trial(rtt, speed, scene, prepare)
	settle()
	local up, view = scene.Up or rand(BUFFERS[1], BUFFERS[2]), scene.View or rand(BUFFERS[3], BUFFERS[4])
	RTT, JITTER = rtt, scene.Jitter or rand(0, 0.03)
	PING = rtt * (scene.PingFactor or rand(0.9, 1.1))
	for _, p in { ann, ben, annC, benC } do
		humanoidOf(p).WalkSpeed = speed
	end
	local START = now() + 0.8
	local lag = rtt / 2 + view
	local before = {}
	local function pose()
		local t = now() - START
		moveTo(ann, SRV + scene.HitterAt(t - rtt / 2 - up), scene.LookAt(t - rtt / 2 - up))
		moveTo(ben, SRV + scene.TargetAt(t + lag)) -- la vraie place, en avance sur l'image
		moveTo(annC, CLI + scene.HitterAt(t), scene.LookAt(t))
		moveTo(benC, CLI + scene.TargetAt(t))
		for _, p in { annC, benC } do
			local root = rootOf(p)
			root.AssemblyLinearVelocity = if before[p] then (root.Position - before[p]) / HZ else Vector3.zero
			before[p] = root.Position
		end
	end
	BEFORE_FRAME = pose
	pose()
	advance(0.8 - HZ / 2, HZ)
	if prepare then
		prepare()
	end
	table.clear(SOUNDS)
	table.clear(SENDS)
	table.clear(SWINGS)
	local count = #hits
	advance(HZ / 2, HZ / 2)
	local click = now()
	if scene.Liar then -- client menteur : aucun filtre, le coup part droit au serveur
		taskLib.delay(RTT / 2 + JITTER, function()
			fireAs(ann, "SwingBat")
		end)
	else
		batOf(annC).Activated:Fire()
	end
	flush()
	advance(IMPACT + 0.35 + rtt * 1.5 + 0.1, HZ)
	BEFORE_FRAME = nil
	local function seen(t)
		local offset = scene.TargetAt(t) - scene.HitterAt(t)
		local distance = offset.Magnitude
		local dot = if distance > 1e-6 then math.clamp(offset.Unit:Dot(scene.LookAt(t).Unit), -1, 1) else 1
		return distance <= 7 and (distance < 3 or math.deg(math.acos(dot)) <= 60), distance
	end
	local closest = math.huge
	for i = 0, 10 do
		closest = math.min(closest, select(2, seen(IMPACT * i / 10)))
	end
	local shocks, puffs = heard(true), heard(false)
	return {
		Clicked = seen(0),
		Contact = seen(IMPACT),
		Missed = closest > 8,
		Hit = hits[count + 1] ~= nil and hits[count + 1].target == ben,
		HitAt = if hits[count + 1] then hits[count + 1].t - click + rtt / 2 else nil, -- à l'écran du frappeur
		Wrong = hits[count + 1] ~= nil and hits[count + 1].target ~= ben,
		Shocks = #shocks,
		ShockAt = if shocks[1] then shocks[1] - click else nil,
		Puffs = #puffs,
		PuffAt = if puffs[1] then puffs[1] - click else nil,
		SentAt = if SENDS[1] then SENDS[1] - click else nil,
		Sends = #SENDS,
		Swings = #SWINGS,
	}
end

-- Les courses. `forward(t)` : intégrale d'une vitesse qui tourne à l'instant `turn`.
local function run(velocity, turn, after)
	return function(t)
		return if t > turn then after * (t - turn) + velocity * turn else velocity * t
	end
end
local function rotate(v, degrees)
	local a = math.rad(degrees)
	return Vector3.new(v.X * math.cos(a) - v.Z * math.sin(a), 0, v.X * math.sin(a) + v.Z * math.cos(a))
end
-- La cible, posée pour être vue à `ahead` devant et `aside` sur le côté du frappeur à l'instant `at` (entre le clic et l'Impact).
local function facing(hitterAt, lookAt, targetRun, ahead, aside, at)
	local look = lookAt(at).Unit
	local base = hitterAt(at) + look * ahead + rotate(look, 90) * aside - targetRun(at)
	return { HitterAt = hitterAt, LookAt = lookAt, TargetAt = function(t)
		return base + targetRun(t)
	end }
end
local function always(v)
	return function()
		return v
	end
end
local KINDS = {
	{ "poursuite", function(speed)
		return run(X * speed * rand(0.9, 1.1), 0, X * speed), always(X), run(X * speed, 0, X * speed)
	end },
	{ "croisement", function(speed)
		return always(Vector3.zero), always(X), run(Z * speed, 0, Z * speed)
	end },
	{ "virages", function(speed)
		local turn, before = -rand(0, 0.5), X * speed
		local after = rotate(before, rand(-45, 45))
		local its = X * speed
		return run(before, turn, after), function(t)
			return if t > turn then after.Unit else X
		end, run(its, -rand(0, 0.5), rotate(its, rand(-60, 60)))
	end },
	{ "face à face", function(speed)
		return run(X * speed, 0, X * speed), always(X), run(X * -speed, 0, X * -speed)
	end },
	{ "demi-tour", function(speed) -- il fuyait vers -X, son poursuivant derrière lui ; il se retourne et frappe
		local turn = -rand(0.02, 0.3)
		return run(X * -speed, turn, X * speed), function(t)
			return if t > turn then X else X * -1
		end, run(X * -speed, 0, X * -speed)
	end },
	{ "passage", function(speed) -- cible arrêtée, frappeur lancé
		return run(X * speed, 0, X * speed), always(X), always(Vector3.zero)
	end },
	{ "arrêt", function()
		return always(Vector3.zero), always(X), always(Vector3.zero)
	end },
}
local LAT = { 0.05, 0.1, 0.2 }
local SPEEDS = { 40, 70, 100, 140, 170 }
local TRIES = if MUTANT then 3 else 10
local results = {}
local function add(key, r)
	local e = results[key] or { clicked = 0, clickedRefused = 0, contact = 0, contactRefused = 0, missed = 0, wrong = 0, shocks = 0, false_ = 0, silent = 0, hits = 0, at = 0, shockAt = 0 }
	results[key] = e
	if r.Clicked then
		e.clicked += 1
		e.clickedRefused += if r.Hit then 0 else 1
	end
	if r.Contact then
		e.contact += 1
		e.contactRefused += if r.Hit then 0 else 1
	end
	if r.Missed then
		e.missed += 1
		e.wrong += if r.Hit then 1 else 0
	end
	if r.Shocks > 0 then
		e.shocks += 1
		e.false_ += if r.Hit then 0 else 1
	end
	if r.Hit then
		e.hits += 1
		e.silent += if r.Shocks == 1 then 0 else 1
		e.at += r.HitAt
		e.shockAt += r.ShockAt or 0
	end
end
local function percent(a, b)
	return if b > 0 then 100 * a / b else 0
end
local function mean(a, b)
	return if b > 0 then a / b else 0
end
local function row(label)
	local r = results[label]
	print(string.format(
		"MESURE %-4s %-12s faux chocs %5.1f %% (sur %3d) ; vus touchés refusés : à l'Impact %5.1f %% (sur %3d), au clic %5.1f %% (sur %3d) ; vus manqués comptés %5.1f %% (sur %3d) ; du clic à la réponse %.3f s, au choc %.3f s",
		SCENARIO, label, percent(r.false_, r.shocks), r.shocks, percent(r.contactRefused, r.contact), r.contact,
		percent(r.clickedRefused, r.clicked), r.clicked, percent(r.wrong, r.missed), r.missed, mean(r.at, r.hits), mean(r.shockAt, r.hits)
	))
end

local TRACE = 0 -- somme de contrôle de tout ce que le joueur et le serveur ont fait (passe coupée : la même qu'avant le 25/12)
local function trace(r)
	for _, name in { "HitAt", "ShockAt", "PuffAt", "SentAt", "Shocks", "Sends" } do
		TRACE = (TRACE * 131 + math.round((r[name] or 9) * 1000)) % 2147483647
	end
end
local MEASURE = MUTANT == nil or table.find({ "manque", "clic", "souffle", "attente", "garde" }, MUTANT) ~= nil
if MEASURE then
	section("1. mesure")
	local puffs, twice, shockEarly, other = 0, 0, 0, 0
	for _, rtt in LAT do
		for _, speed in SPEEDS do
			for _, kind in KINDS do
				for _ = 1, TRIES do
					local hitterAt, lookAt, targetRun = kind[2](speed)
					local r = trial(rtt, speed, facing(hitterAt, lookAt, targetRun, rand(1, 13), rand(-3, 3), rand(0, IMPACT)))
					trace(r)
					puffs += if r.Puffs == 1 and near(r.PuffAt, if ON then 0 else IMPACT, HZ) then 0 else 1
					twice += if r.Shocks > 1 or r.Sends > 1 then 1 else 0
					shockEarly += if r.ShockAt and r.ShockAt < IMPACT - 1e-6 then 1 else 0
					other += if r.Wrong then 1 else 0
					if kind[1] ~= "arrêt" then
						for _, key in { `{math.round(rtt * 1000)} ms`, `{speed} studs/s`, "tout" } do
							add(key, r)
						end
					end
					add(kind[1], r)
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
	print(`TRACE {SCENARIO} {TRACE}`)
	local all, still = results.tout, results["arrêt"]
	check(MUTANT ~= nil or (all.contact >= 60 and all.missed >= 60 and all.clicked >= 60), `assez d'essais ({all.contact} vus touchés à l'Impact, {all.missed} vus manqués)`)
	check(still.contactRefused == 0 and still.wrong == 0 and still.false_ == 0, "deux joueurs arrêtés : jamais d'écart")
	check(twice == 0 and other == 0, `un clic, un envoi et un choc au plus ({twice})`)
	check(shockEarly == 0, `jamais de choc avant l'arrivée de la batte ({shockEarly})`)
	check(puffs == 0, `un souffle par coup, {if ON then "au clic" else "à l'Impact, comme avant"} ({puffs} écart(s))`)
	check(all.silent == 0, `chaque coup compté s'entend une fois ({all.silent} écart(s))`)
	if SCENARIO == "large" then
		check(percent(all.false_, all.shocks) <= 10 and percent(all.contactRefused, all.contact) <= 15, "tampons mal estimés : encore 10 % de faux chocs et 15 % de refus au plus")
	elseif ON then
		check(percent(all.false_, all.shocks) <= 3, `son de choc sans coup compté : 3 % au plus ({percent(all.false_, all.shocks)})`)
		check(percent(all.contactRefused, all.contact) <= 5, `vus touchés à l'Impact, refusés : 5 % au plus ({percent(all.contactRefused, all.contact)})`)
		check(percent(all.clickedRefused, all.clicked) <= 5, `vus touchés au clic, refusés : 5 % au plus ({percent(all.clickedRefused, all.clicked)})`)
		check(percent(all.wrong, all.missed) <= 3, `vus manqués, comptés : 3 % au plus ({percent(all.wrong, all.missed)})`)
		check(percent(results["170 studs/s"].contactRefused, results["170 studs/s"].contact) <= 12, "même à 170 studs/s : 12 % au plus")
	else
		check(TRACE == 1754337099, `coupé : gestes, envois, sons et coups comptés identiques à ceux de 8b0dda89 ({TRACE})`) -- relevé sur 8b0dda89
		check(percent(all.false_, all.shocks) >= 15, `coupé : le défaut signalé est bien là ({percent(all.false_, all.shocks)} % de faux chocs)`)
	end
end

-- Scènes fixes : tampons et ping exactement comme prévus, sauf mention.
local function fixed(hitterAt, look, targetAt, more)
	local scene = { HitterAt = hitterAt, LookAt = if type(look) == "function" then look else always(look), TargetAt = targetAt, Up = 0.22, View = 0.12, Jitter = 0, PingFactor = 1 }
	for key, value in more or {} do
		scene[key] = value
	end
	return scene
end
local LIAR = { Liar = true }
local function pursuit(speed, gap, more)
	return fixed(run(X * speed, 0, X * speed), X, function(t)
		return X * (speed * t + gap)
	end, more)
end
local still = always(Vector3.zero)

if ON then
	section("2. client menteur")
	check(trial(0.1, 170, fixed(still, X, always(X * 6.5), LIAR)).Hit, "à l'arrêt, à 6,5 studs : touché")
	check(not trial(0.1, 170, fixed(still, X, always(X * 7.5), LIAR)).Hit, "à l'arrêt, à 7,5 studs : refusé, aucune portée gagnée")
	check(trial(0.1, 170, pursuit(170, 6, LIAR)).Hit, "en courant à 170 studs/s, vu à 6 studs : touché")
	check(not trial(0.1, 170, pursuit(170, 34, LIAR)).Hit, "en courant à 170 studs/s, vu à 34 studs : refusé (tolérance plafonnée)")
	local function gone(t) -- vu à 5 studs jusqu'à 0,7 s avant le coup
		return X * (5 + 100 * math.max(t + 0.75, 0))
	end
	check(not trial(0.1, 100, fixed(still, X, gone, { Liar = true, PingFactor = 50 })).Hit, "ping gonflé à 5 s : retour en arrière borné")
	-- Demi-tour 0,25 s avant le coup : le serveur voit encore le frappeur s'éloigner ; sa vraie place n'arrive qu'après.
	local function uturn(more)
		local at = run(X * -100, -0.25, X * 100)
		return fixed(at, function(t)
			return if t > -0.25 then X else X * -1
		end, always(at(0) + X * 5), more)
	end
	check(trial(0.1, 100, uturn()).Hit, "demi-tour juste avant le coup : touché, dès que sa vraie place arrive")
	VERIFIED.cheat = true
	local caught = trial(0.1, 100, uturn(), function()
		VERIFIED.cheat = false
		taskLib.delay(0.12, function() -- le coup est reçu, puis l'anti-triche refuse
			VERIFIED.cheat = true
		end)
	end)
	VERIFIED.cheat = false
	check(not caught.Hit, "déplacement sanctionné pendant l'attente : refusé")

	section("3. murs")
	local walls = {}
	local function wallAt(x)
		for _, scene in { SRV, CLI } do
			table.insert(walls, make("Part", { Name = "Wall", Anchored = true, CanCollide = true, Size = Vector3.new(1, 40, 40), CFrame = CFrame.new(scene + X * x) }, Workspace))
		end
	end
	local function noWalls()
		for _, wall in walls do
			wall:Destroy()
		end
		table.clear(walls)
	end
	wallAt(2.5)
	local r = trial(0.2, 100, fixed(still, X, always(X * 5)))
	check(not r.Hit and r.Shocks == 0 and r.Puffs == 1, "un mur entre les deux : ni coup ni choc, le souffle seul")
	noWalls()
	table.insert(walls, make("Part", { Name = "Pane", Anchored = true, CanCollide = true, Size = Vector3.new(1, 40, 40), CFrame = CFrame.new(CLI + X * 2.5) }, Workspace))
	r = trial(0.05, 40, fixed(still, X, always(X * 5)))
	check(r.Hit and r.Shocks == 1 and near(r.ShockAt, IMPACT, HZ), `obstacle à l'écran que le serveur laisse passer (sa propre vitre) : choc confirmé, à l'Impact ({r.ShockAt})`)
	noWalls()
	wallAt(10)
	r = trial(0.1, 140, fixed(function(t)
		return X * (8 + 140 * math.min(t, 0))
	end, X, always(X * 13)))
	check(not r.Hit and r.Shocks == 0, "lancé à 140 studs/s contre un mur, cible derrière : jamais touchée à travers")
	r = trial(0.1, 140, fixed(function(t)
		return X * (8 + 140 * math.min(t, 0))
	end, X, always(X * 17), LIAR))
	check(not r.Hit, "pareil, client menteur et cible à 9 studs : la tolérance ne passe pas le mur")
	noWalls()

	section("4. coups que le serveur refuse par règle : jamais de choc")
	local near5 = always(X * 5)
	local plot = SHOPS[1].model
	plot:SetAttribute("OwnerUserId", benC.UserId)
	SHIELDED[ben] = true
	r = trial(0.05, 40, fixed(still, X, near5))
	check(not r.Hit and r.Shocks == 0, "bouclier débutant inconnu du client, 50 ms : la réponse aurait dû arriver, pas de choc")
	plot:SetAttribute("NewPlayerShield", true)
	r = trial(0.2, 40, fixed(still, X, near5))
	check(not r.Hit and r.Shocks == 0, "bouclier débutant annoncé sur sa boutique, 200 ms : pas de choc")
	plot:SetAttribute("NewPlayerShield", nil)
	plot:SetAttribute("OwnerUserId", nil)
	SHIELDED[ben] = nil
	r = trial(0.2, 40, fixed(still, X, near5), function()
		ben:SetAttribute("RevealProtected", true)
		benC:SetAttribute("RevealProtected", true)
	end)
	check(not r.Hit and r.Shocks == 0, "en pleine ouverture de colis : pas de choc")
	ben:SetAttribute("RevealProtected", nil)
	benC:SetAttribute("RevealProtected", nil)
	benC:SetAttribute("TutorialStep", 3)
	r = trial(0.2, 40, fixed(still, X, near5))
	check(r.Hit and r.Shocks == 1 and near(r.ShockAt, 0.2, 0.05), `cible dans son tuto : pas sûr, le choc attend le serveur ({r.ShockAt})`)
	benC:SetAttribute("TutorialStep", nil)
	local zones = {}
	local function zoneOver(x, width)
		for _, scene in { SRV, CLI } do
			local zone = make("Part", { Name = "SafeZone", Anchored = true, CanCollide = false, Size = Vector3.new(width, 40, 40), CFrame = CFrame.new(scene + X * x) }, Workspace)
			addTag(zone, "SafeZone")
			table.insert(zones, zone)
		end
	end
	zoneOver(-5, 12)
	r = trial(0.2, 40, fixed(still, X, near5))
	check(not r.Hit and r.Shocks == 0, "frappeur en zone safe, cible dehors : pas de choc")
	zoneOver(5, 12)
	r = trial(0.2, 40, fixed(still, X, near5))
	check(r.Shocks == 1 and near(r.ShockAt, IMPACT, HZ) and ben:GetAttribute("BatPush") ~= nil, `les deux en zone safe : un coup léger, un seul choc, à l'Impact ({r.ShockAt})`)
	r = trial(0.05, 40, fixed(still, X, near5))
	check(r.Shocks == 1 and near(r.ShockAt, IMPACT, HZ), `pareil à 50 ms, réponse déjà là : un seul choc, à l'Impact ({r.ShockAt})`)
	for _, zone in zones do
		zone:Destroy()
	end

	section("5. le clic")
	r = trial(0.05, 40, fixed(still, X, near5))
	check(near(r.SentAt, 0) and near(r.PuffAt, 0) and near(r.ShockAt, IMPACT, HZ) and r.Hit, "cible à portée au clic : souffle et envoi à l'image du clic, choc à l'arrivée de la batte")
	check(r.Swings == 2, `un geste, un arrêt sur image à l'Impact ({r.Swings})`)
	r = trial(0.2, 40, fixed(still, X, function(t)
		return X * (if t < 0.1 then 60 else 5)
	end))
	check(near(r.SentAt, IMPACT, HZ) and r.Hit and near(r.ShockAt, IMPACT, HZ), "cible arrivée à portée pendant le geste : envoi et choc à l'Impact")
	r = trial(0.1, 40, fixed(still, X, always(X * 200)))
	check(near(r.SentAt, IMPACT, HZ) and r.Shocks == 0 and r.Puffs == 1, "personne autour : le coup part quand même (message de la vitrine), souffle seul")
	r = trial(0.1, 140, pursuit(140, 11))
	check(r.Sends == 0 and not r.Hit and r.Shocks == 0 and r.Puffs == 1, "vu manqué de 4 studs en pleine course : rien n'est envoyé, souffle seul")
	NO_TRACK = true
	r = trial(0.1, 40, fixed(still, X, near5))
	check(near(r.SentAt, 0) and r.Hit and r.Puffs == 0 and r.Shocks == 1, "animation absente : le coup part au clic")
	NO_TRACK = false

	r = trial(0.1, 140, fixed(still, X, function(t)
		return Vector3.new(4, 0, 140 * t)
	end, { View = 0.17, Jitter = 0.03 }))
	check(r.Hit and r.Shocks == 1, "cible qui croise à 140 studs/s, 0,08 s de plus que le retard prévu : touchée")

	section("6. entre deux cibles")
	settle()
	r = trial(0.1, 40, fixed(still, X, always(X * 6), LIAR), function()
		moveTo(cat, SRV + rotate(X, 100) * 3.5)
	end)
	check(r.Hit and not r.Wrong, "Ben devant à 6 studs, Cat de côté à 3,5 studs : c'est Ben")

	section("7. plusieurs frappeurs en même temps")
	-- `n` joueurs en tout frappent Ben ; les autres qu'Ann sont à côté d'elle, leurs coups arrivent 3 ms l'un après l'autre.
	local function crowd(n)
		return function()
			for k, p in { cat, dan, eve } do
				if k < n then
					humanoidOf(p).WalkSpeed = 140
					moveTo(p, SRV + Z * ({ -3.5, 3.5, 7 })[k], X)
					taskLib.delay(HZ / 2 + RTT / 2 + 0.003 * k, function()
						fireAs(p, "SwingBat")
					end)
				end
			end
		end
	end
	for n = 1, 4 do
		local wrong = {}
		for _, gap in { 28, 34, 40, 46, 52 } do -- Ben, à 140 studs/s, arrivera devant eux 0,2 à 0,37 s après l'image frappée
			local far = trial(0.1, 140, fixed(still, X, function(t)
				return Vector3.new(4, 0, 140 * t - gap)
			end, LIAR), crowd(n))
			if far.Hit then
				table.insert(wrong, gap)
			end
		end
		check(#wrong == 0, `{n} frappeur(s) : cible vue de 28 à 52 studs, jamais touchée ({table.concat(wrong, ", ")})`)
		check(trial(0.1, 140, uturn(LIAR), n > 1 and function() -- les autres frappent dans le vide, plus loin
			for k, p in { cat, dan, eve } do
				if k < n then
					moveTo(p, SRV + X * -400 + Z * 60 * k, X)
					taskLib.delay(HZ / 2 + RTT / 2 + 0.003 * k, function()
						fireAs(p, "SwingBat")
					end)
				end
			end
		end or nil).Hit, `{n} frappeur(s) : le coup vu touché compte toujours`)
	end
	r = trial(0.1, 140, fixed(still, X, function(t) -- Ben, téléporté devant Ann 0,1 s après l'image qu'elle voyait
		return if t < 0.1 then X * 300 else X * 5
	end, LIAR))
	check(not r.Hit, "cible téléportée devant le frappeur depuis l'image : refusé, aucun relevé à cet instant")

	section("8. frappeur attrapé pendant l'attente")
	for _, case in {
		{ "attrapé par un vigile", function(on)
			CAUGHT[ann] = on
		end },
		{ "en pleine ouverture d'un colis", function(on)
			ann:SetAttribute("RevealProtected", on)
		end },
		{ "dans la scène du camion", function(on)
			ann:SetAttribute("TruckSceneSafe", on)
		end },
	} do
		r = trial(0.1, 100, uturn(LIAR), function()
			taskLib.delay(HZ / 2 + 0.1, case[2], true)
		end)
		case[2](nil)
		check(not r.Hit, `{case[1]} 0,1 s après son clic : son coup ne touche plus personne`)
	end

	section("9. cadence")
	settle()
	moveTo(ann, SRV, X)
	RTT, JITTER = 0, 0
	VERIFIED.n = 0
	for _ = 1, 100 do
		fireAs(ann, "SwingBat")
		advance(0.1, 0.1)
	end
	check(VERIFIED.n >= 9 and VERIFIED.n <= 14, `10 coups par seconde pendant 10 s : {VERIFIED.n} pris en compte (14 au plus)`)
	advance(2, 0.1)
	VERIFIED.n = 0
	local clock = 0
	for i = 1, 40 do -- un clic toutes les 0,8 s, envoyé au clic ou à l'Impact, 0 ou 0,2 s de gigue
		local at = i * 0.8 + (if i % 2 == 0 then 0 else 0.367)
		advance(at - clock, at - clock)
		clock = at
		fireAs(ann, "SwingBat")
		flush()
	end
	check(VERIFIED.n == 40, `40 coups honnêtes, au clic ou à l'Impact, avec gigue : {VERIFIED.n} pris en compte`)
end

section("sortie")
check(not logHas("BatRewind", "WARN") and not logHas("traceback", "WARN"), "aucune erreur")
summary(`scénario {SCENARIO}`)
