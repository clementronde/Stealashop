-- Banc passants2212 (voir run.sh). Attentes en littéraux : coins, vitrines et distances relevés dans la place DEV.
local Services = game:FindFirstChild("Services")
SERVICES.ContentProvider = {}

-- Vrai AnimPlayer, sur des pistes comptées.
local animModule = ReplicatedStorage.Shared.Anim.AnimPlayer
animModule._value = nil
animModule._key = "shared/Anim/AnimPlayer.luau"
local count = { moves = 0, anims = 0, turns = 0, dist = 0, players = 0 }
local inService = false
local PLAYING, SPEED = {}, {} -- [modèle][nom]
function methods.LoadAnimation(self, animation)
	local model, name = self.Parent.Parent, animation.Name
	local t = { IsPlaying = false, Looped = true, TimePosition = 0 }
	function t:Play(_fade, _weight, speed)
		count.anims += 1
		self.IsPlaying = true
		PLAYING[model][name] = true
		SPEED[model][name] = speed or 1
	end
	function t:Stop()
		count.anims += 1
		self.IsPlaying = false
		PLAYING[model][name] = nil
	end
	function t:AdjustSpeed(speed)
		count.anims += 1
		SPEED[model][name] = speed
	end
	function t:GetMarkerReachedSignal() return newSignal() end
	return t
end
local clone = methods.Clone
function methods.Clone(self)
	local copy = clone(self)
	local humanoid = copy and copy:FindFirstChildOfClass("Humanoid")
	if humanoid then
		rawset(humanoid:FindFirstChildOfClass("Animator"), "Destroying", newSignal())
		PLAYING[copy], SPEED[copy] = {}, {}
	end
	return copy
end
local moveTo = methods.MoveTo
function methods.MoveTo(self, goal)
	count.moves += 1
	moveTo(self, goal)
end
local setIndex = I.__newindex
I.__newindex = function(self, k, v)
	if inService and k == "CFrame" then count.turns += 1 end
	setIndex(self, k, v)
end
local getVector = V.__index
V.__index = function(v, k)
	if inService and (k == "Magnitude" or k == "Unit") then count.dist += 1 end
	return getVector(v, k)
end

local FEAT = table.clone(requireConfig("Features"))
FEAT.PasserbyLife2212 = false
FEAT.PasserbyLife2212Dev = ON
FEAT.CrowdVarietyDev, FEAT.PassersbyDev, FEAT.PassersbyZ2Dev = true, true, true
cache[Config.Features] = FEAT
module("FarPace", Services.Npc, "server/Services/Npc/FarPace.luau")
module("LiveFeatures", ReplicatedStorage.Shared, nil, { On = function() return true end })
local people = {}
local function person(x, z)
	local character = node("Model", "Joueur")
	local root = node("Part", "HumanoidRootPart", character)
	root.CFrame = CFrame.new(x, 3, z)
	return { Character = character }
end
function Players.GetPlayers()
	count.players += 1
	return people
end
local seed = 12345
FakeRandom.new = function()
	local function draw()
		seed = (seed * 1103515245 + 12345) % 2147483648
		return seed / 2147483648
	end
	return {
		NextNumber = function(_, a, b) return if a == nil then draw() else a + draw() * (b - a) end,
		NextInteger = function(_, a, b) return a + math.floor(draw() * (b - a + 1)) end,
	}
end

-- Zone 1 (relevé du 22/12) : circuit de 6 points à |z| 52, deux vitrines à |z| 64,5. « ligne » : aller-retour sans coin.
local RUE = { vec3(44.4, 3, 52), vec3(84.3, 3, 52), vec3(124.2, 3, 52), vec3(124.2, 3, -52), vec3(84.3, 3, -52), vec3(44.4, 3, -52) }
local COINS = { RUE[1], RUE[3], RUE[4], RUE[6] }
local PATH = if CIRCUIT == "rue" then RUE else { RUE[1], RUE[2], RUE[3] }
local Zone1 = node("Folder", "Zone_1", node("Folder", "Map", Workspace))
newStore("STORE_Nord", Zone1, 1, vec3(84.3, 5.8, 64.5))
local sud = newStore("STORE_Sud", Zone1, 1, vec3(84.3, 5.8, -64.5))
newPaths(Zone1, PATH)
-- Relevé du 22/12 : ce panneau solide est posé sur le circuit de la zone 1, dans la courbe du coin (124,2 ; 52). Un témoin
-- (pièce non ancrée) se trouve sur un autre coin au démarrage : il ne compte pas.
local PANNEAU = vec3(124.2, 3, 52)
local SOLID = {
	{ x = 118.84, z = 52.01, w = 2.6, d = 0.15, low = 0.5, high = 2.7, Anchored = true },
	{ x = 44.4, z = -52, w = 2, d = 1, low = 0, high = 5, Anchored = false },
}
local queries = 0
RaycastParams = { new = function() return { skip = {}, AddToFilter = function(self, what) self.skip[what] = true end } end }
OverlapParams = { new = function() return {} end }
function Workspace.Raycast(_, from, way, rays)
	queries += 1
	local best = { Instance = { Anchored = true }, Position = vec3(from.X, 0, from.Z) } -- le sol
	for _, p in SOLID do
		if not rays.skip[p] and math.abs(from.X - p.x) <= p.w / 2 and math.abs(from.Z - p.z) <= p.d / 2 and p.high <= from.Y then
			best = { Instance = p, Position = vec3(from.X, p.high, from.Z) }
		end
	end
	return best
end
function Workspace.GetPartBoundsInBox(_, frame, size)
	queries += 1
	local c, found = frame.Position, {}
	for _, p in SOLID do
		if math.abs(c.X - p.x) <= (size.X + p.w) / 2 and math.abs(c.Z - p.z) <= (size.Z + p.d) / 2 and p.low <= c.Y + size.Y / 2 and p.high >= c.Y - size.Y / 2 then
			table.insert(found, p)
		end
	end
	return found
end
local folder = node("Folder", "Passersby", node("Folder", "Assets", ReplicatedStorage))
local models = node("Folder", "Models", folder)
newCartTemplate(node("Folder", "Props", folder), "ENV_Z1_Caddie")
-- Trois modèles : le flâneur (3), le pressé (8), et un aux attributs faux.
local OWN = { { 3, 3 }, { 8, 8 }, { 500, 0 / 0 } }
local GESTURES = { "Pause_Phone", "Pause_Wave", "Pause_Window" }
for k = 1, 3 do
	local names = { "Idle", "Walk", "Look", "Flee" }
	if KIND == "neuf" then for _, g in GESTURES do table.insert(names, g) end end
	local m = newPasserbyTemplate(models, `NPC_Passerby_Z1_0{k}`, names)
	for _, a in m.Animations:GetChildren() do a.AnimationId = "rbxassetid://123" end
	if KIND == "neuf" then
		m:SetAttribute("WalkSpeed", OWN[k][1])
		m:SetAttribute("WalkAnimSpeed", OWN[k][2])
		node("Animation", "Pause_Vide", m.Animations).AnimationId = "" -- pas publiée : jamais tirée
		local phone = node("Part", "Phone", m)
		phone.CFrame = CFrame.new(0, 3, 0)
		phone.Transparency = 0.5 -- ni caché ni visible : on voit si le code y touche
	end
end
people = { person(84.3, 0) } -- au milieu de la rue : à 52 studs de tout passant

local service = loadService()
local S = service.GetState()
local M = {}
for i, s in S do M[i] = s.Model; track(s.Model) end
check("trois passants", #M == 3, #M)
local function hum(m) return m:FindFirstChildOfClass("Humanoid") end
local function at(m) return rootOf(m).Position end
local function gestureOf(m)
	for name in PLAYING[m] do
		if string.sub(name, 1, 6) == "Pause_" then return name end
	end
	return nil
end
local function modeOf(m)
	for _, s in service.GetState() do if s.Model == m then return s.Mode, s.Step end end
	return "", 0
end
local function angle(a, b) -- degrés
	return math.deg(math.acos(math.clamp((a.X * b.X + a.Z * b.Z) / math.sqrt((a.X ^ 2 + a.Z ^ 2) * (b.X ^ 2 + b.Z ^ 2)), -1, 1)))
end
local fire = RunService.Heartbeat.Fire
function RunService.Heartbeat:Fire(dt)
	inService = true
	fire(self, dt)
	inService = false
end

-- La marche du harnais, racine seule (le reste du corps ne sert pas ici) : 3 fois plus rapide.
function advance(seconds)
	for _ = 1, math.floor(seconds / 0.05 + 0.5) do
		NOW += 0.05
		for _, h in HUMANOIDS do
			local goal = rawget(h.humanoid, "_goal")
			if goal and rawget(h.root._parent, "_parent") then
				local from = rawget(h.root, "_cf").p
				local x, z = goal.X - from.X, goal.Z - from.Z
				local distance = math.sqrt(x * x + z * z)
				if distance > 0.05 then
					local move = math.min(h.humanoid.WalkSpeed * 0.05, distance) / distance
					local to = vec3(from.X + x * move, from.Y, from.Z + z * move)
					rawset(h.root, "_cf", CFrame.lookAt(to, vec3(to.X + x, to.Y, to.Z + z)))
				end
			end
		end
		RunService.Heartbeat:Fire(0.05)
	end
end

local stat = {}
for i in M do
	stat[i] = { lo = math.huge, hi = 0, slide = 0, gait = 0, panel = 0, sharp = 0, corner = 0, off = 0, outside = 0, pauses = 0, gestures = {}, short = math.huge, facing = 0,
		waveFar = 0, phoneBad = 0, unknown = nil, idleGone = 0, last = nil, walked = 0, sense = 0, flipped = -math.huge, resumed = -math.huge }
end
local ANIM = { 3, 8, 5 } -- vitesse au sol de Walk de chaque modèle (le 3e : attribut illisible, 5)
local print4 = 0 -- empreinte de la balade
local function watch()
	for i, m in M do
		local r = stat[i]
		local mode, sense = modeOf(m)
		local position, look, gesture = at(m), rootOf(m).CFrame.LookVector, gestureOf(m)
		if HASH then
			local text = string.format("%.4f|%.4f|%.4f|%s|%s", position.X, position.Z, hum(m).WalkSpeed, mode, tostring(PLAYING[m].Walk))
			for b = 1, #text do print4 = (print4 * 31 + string.byte(text, b)) % 1000000007 end
		end
		if not PLAYING[m].Idle then r.idleGone += 1 end
		for name in PLAYING[m] do
			if not table.find({ "Idle", "Walk", "Look", "Flee", "Pause_Phone", "Pause_Wave", "Pause_Window" }, name) then r.unknown = name end
		end
		local phone = m:FindFirstChild("Phone")
		if phone then
			local want = if gesture == "Pause_Phone" then 0 else 1
			if phone.Transparency ~= want then r.phoneBad += 1 end
		end
		if mode == "Walk" and PLAYING[m].Walk then
			r.walked += 1
			local speed = hum(m).WalkSpeed
			r.lo, r.hi = math.min(r.lo, speed), math.max(r.hi, speed)
			r.slide = math.max(r.slide, math.abs(SPEED[m].Walk * (if KIND == "neuf" then ANIM[i] else 5) - speed))
			r.gait = math.max(r.gait, math.abs(SPEED[m].Walk - math.clamp(speed / 5, 0.5, 1.6)))
			if sense ~= r.sense then r.sense, r.flipped = sense, NOW end -- demi-tour : le corps se tourne au pas d'après
			if r.last and NOW - r.flipped > 0.2 and NOW - r.resumed > 0.2 then
				local turned = angle(r.last.look, look)
				if flatDistance(position, PANNEAU) < 9 then
					r.panel = math.max(r.panel, turned)
				else
					r.sharp = math.max(r.sharp, turned)
				end
				for _, c in COINS do
					if turned > 5 and flatDistance(position, c) < 9 then r.corner += 1 end
				end
			end
			r.last = { look = look }
			r.off = math.max(r.off, distanceToLoop(PATH, position))
			r.outside = math.max(r.outside, math.abs(position.Z) - 52, position.X - 124.2, 44.4 - position.X)
		else
			r.last, r.resumed = nil, NOW -- à l'arrêt : il se retourne vers son chemin en repartant
		end
		if mode == "Pause" then
			if not r.since then
				r.since, r.gesture, r.pauses = NOW, gesture, r.pauses + 1
				r.gestures[gesture or "Idle"] = (r.gestures[gesture or "Idle"] or 0) + 1
				r.playerFar = math.huge
				for _, p in people do r.playerFar = math.min(r.playerFar, flatDistance(position, p.Character.HumanoidRootPart.Position)) end
				if gesture == "Pause_Wave" then r.waveFar = math.max(r.waveFar, r.playerFar) end
			elseif r.gesture and not r.seen and NOW - r.since > 0.6 then
				r.seen = true
				local target = if r.gesture == "Pause_Window" then vec3(84.3, 3, if position.Z >= 0 then 64.5 else -64.5)
					elseif r.gesture == "Pause_Wave" then people[1].Character.HumanoidRootPart.Position else nil
				if target then r.facing = math.max(r.facing, angle(target - position, look)) end
			end
		elseif r.since then
			if r.gesture then r.short = math.min(r.short, NOW - r.since) end
			r.since, r.seen, r.gesture = nil, nil, nil
		end
	end
end
local function go(seconds)
	for _ = 1, math.floor(seconds / 0.05 + 0.5) do
		advance(0.05)
		watch()
	end
end
advance(0.15) -- premier pas du service
local FIRST = 700 -- s
local atStart = queries
go(FIRST)
local note = {}
for k, v in count do table.insert(note, string.format("%s %.3f", k, v / FIRST / 3)) end
table.sort(note)
print(`mesure par passant et par seconde ({if ON then "allumé" else "coupé"}, {KIND}, {CIRCUIT}) : {table.concat(note, ", ")}`)
local distances = count.dist / FIRST / 3

local function sum(key)
	local total = 0
	for _, r in stat do total += (r.gestures[key] or 0) end
	return total
end
local function worst(key)
	local value = -math.huge
	for _, r in stat do value = math.max(value, r[key]) end
	return value
end
for i, r in stat do check(`passant {i} : il marche et il s'arrête`, r.walked > 5000 and r.pauses >= 10, `{r.walked} {r.pauses}`) end
check("Idle toujours en dessous", worst("idleGone") == 0)
check("aucune animation inconnue ou pas publiée", stat[1].unknown == nil and stat[2].unknown == nil and stat[3].unknown == nil)
if CIRCUIT == "rue" then print(`mesure circuit : angle max d'un pas {math.floor(worst("sharp"))}°, écart max {string.format("%.2f", worst("off"))} studs, dehors {string.format("%.2f", worst("outside"))}`) end

local rounded = ON and CIRCUIT == "rue"
if rounded then
	check("virages arrondis : jamais plus de 60° d'un coup, hors demi-tour", worst("sharp") <= 60, worst("sharp"))
	check("coin du panneau solide : sec, comme avant", worst("panel") >= 80, worst("panel"))
	check("la place est regardée au démarrage seulement", atStart > 0 and queries == atStart, `{atStart} {queries}`)
	check("des coins pris en plusieurs fois", stat[1].corner >= 20 and stat[2].corner >= 20, `{stat[1].corner} {stat[2].corner}`)
	check("jamais à plus de 2,8 studs du circuit (2 aux coins et 0,8 de zigzag, comme avant)", worst("off") <= 2.8, worst("off"))
	check("jamais plus de 0,9 stud du côté des façades (vitres à 12,5, eau à 12 ; 1 stud de tangage en plus)", worst("outside") <= 0.9, worst("outside"))
elseif CIRCUIT == "rue" then
	check("coupé : les coins tournent sec (80° ou plus)", worst("sharp") >= 80, worst("sharp"))
end
if ON and KIND == "neuf" then
	-- 3, 8 et 10 (500 borné), × [0,6375 ; 1,4375] de la balade variée
	check("le flâneur marche autour de 3", stat[1].lo >= 1.91 and stat[1].hi <= 4.32, `{stat[1].lo} {stat[1].hi}`)
	check("le pressé marche autour de 8", stat[2].lo >= 5.09 and stat[2].hi <= 11.51, `{stat[2].lo} {stat[2].hi}`)
	check("500 studs/s est ramené à 10", stat[3].lo >= 6.37 and stat[3].hi <= 14.38, `{stat[3].lo} {stat[3].hi}`)
	check("aucun pied qui glisse (vitesse de lecture × vitesse de Walk = vitesse)", stat[1].slide < 1e-6 and stat[2].slide < 1e-6, `{stat[1].slide} {stat[2].slide}`)
	check("vitesse d'animation illisible : 5, lecture bornée à 1,6", stat[3].gait < 1e-6, stat[3].gait)
	check("à chaque arrêt un geste", sum("Idle") == 0 and sum("Pause_Window") >= 10 and sum("Pause_Phone") >= 10, `{sum("Idle")} {sum("Pause_Window")} {sum("Pause_Phone")}`)
	check("aucun joueur proche : aucun salut", sum("Pause_Wave") == 0, sum("Pause_Wave"))
	check("un geste dure au moins 2,5 s", stat[1].short >= 2.4 and stat[2].short >= 2.4 and stat[3].short >= 2.4, `{stat[1].short} {stat[2].short} {stat[3].short}`)
	check("Pause_Window : tourné vers la vitrine la plus proche", worst("facing") <= 3, worst("facing"))
	check("téléphone visible pendant Pause_Phone, et seulement là", worst("phoneBad") == 0, worst("phoneBad"))
	check("coût : pas plus de 15,6 distances par seconde et par passant (15,6 avant)", distances <= 15.6, distances)
	-- Un joueur sur le trottoir nord : des saluts, à 15 studs au plus, tournés vers lui.
	people = { person(84.3, 46) }
	go(900)
	check("joueur proche : des saluts", sum("Pause_Wave") >= 3, sum("Pause_Wave"))
	check("jamais à plus de 15 studs", worst("waveFar") <= 15, worst("waveFar"))
	check("tourné vers lui, ou vers sa vitrine", worst("facing") <= 3, worst("facing"))
	check("téléphone toujours juste", worst("phoneBad") == 0, worst("phoneBad"))

	if sum("Pause_Phone") > 0 then
		-- Coup, casse, nuit et coupure pendant le téléphone.
		local function phoning() -- le premier au téléphone, à portée de la vitrine sud
			for _ = 1, 40000 do
				go(0.05)
				for _, m in M do
					if gestureOf(m) == "Pause_Phone" and modeOf(m) == "Pause" and at(m).Z < 0 and flatDistance(at(m), vec3(84.3, 0, -64.5)) < 38 then return m end
				end
			end
			error("personne au téléphone")
		end
		local m = phoning()
		HIT({}, "w", "NPC", sud, 1)
		check("coup : il range son téléphone et regarde", gestureOf(m) == nil and m.Phone.Transparency == 1 and PLAYING[m].Look == true and modeOf(m) == "Look")
		go(6)
		m = phoning()
		BROKEN({ Kind = "NPC", Model = sud })
		check("casse : il range son téléphone et s'enfuit à 14", gestureOf(m) == nil and m.Phone.Transparency == 1 and PLAYING[m].Flee == true and hum(m).WalkSpeed == 14)
		go(10)
		check("après la fuite : il remarche à sa vitesse", hum(m).WalkSpeed < 14.4 and not PLAYING[m].Flee)
		m = phoning()
		setNight(true)
		check("nuit : geste coupé", gestureOf(m) == nil and m.Phone.Transparency == 1 and m.Parent == nil)
		setNight(false)
		m = phoning()
		FEAT.PasserbyLife2212Dev = false
		advance(0.2)
		check("coupé en jeu : geste arrêté, téléphone caché", gestureOf(m) == nil and m.Phone.Transparency == 1)
		advance(120)
		for i, one in M do
			stat[i].lo, stat[i].hi = math.huge, 0
		end
		for _ = 1, 4000 do
			advance(0.05)
			for i, one in M do
				if gestureOf(one) then stat[i].unknown = "geste" end
				if modeOf(one) == "Walk" then stat[i].lo, stat[i].hi = math.min(stat[i].lo, hum(one).WalkSpeed), math.max(stat[i].hi, hum(one).WalkSpeed) end
			end
		end
		check("coupé en jeu : plus de geste, tous autour de 5", stat[1].unknown == nil and stat[2].unknown == nil and worst("hi") <= 7.19 and math.min(stat[1].lo, stat[2].lo, stat[3].lo) >= 3.18, `{worst("hi")}`)
	end
else
	check("vitesses d'avant : autour de 5", worst("hi") <= 7.19 and math.min(stat[1].lo, stat[2].lo, stat[3].lo) >= 3.18, `{worst("hi")}`)
	check("Walk faite pour 5 : aucun pied qui glisse", KIND == "neuf" or worst("slide") < 1e-6, worst("slide"))
	check("à l'arrêt : Idle seulement", sum("Pause_Window") + sum("Pause_Phone") + sum("Pause_Wave") == 0)
	if KIND == "neuf" then check("coupé : le téléphone n'est pas touché", M[1].Phone.Transparency == 0.5) end
end
check("aucun avertissement", #warnings() == 0, warnings()[1])
print(`{CHECKS} vérification(s), {FAILS} échec(s), empreinte {print4}`)
