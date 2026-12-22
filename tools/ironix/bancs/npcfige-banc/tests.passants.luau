-- Banc npcfige, passants. Circuit de 4 points ; la vitrine est à 10 studs du côté bas.
local zone = node("Folder", "Zone_1", node("Folder", "Map", Workspace))
local store = newStore("STORE_Z1", zone, 1, vec3(40, 4, -10))
local loop = { vec3(0, 0, 0), vec3(80, 0, 0), vec3(80, 0, 40), vec3(0, 0, 40) }
newPaths(zone, loop)
local folder = node("Folder", "Passersby", node("Folder", "Assets", ReplicatedStorage))
newPasserbyTemplate(node("Folder", "Models", folder), "NPC_Passerby_Z1_01")
newCartTemplate(node("Folder", "Props", folder), "ENV_Z1_Caddie")
people = { person(5000, 0) }
local list = loadService().GetState()
check("trois passants", #list == 3, #list)
local M = {}
for i, s in list do track(s.Model); M[i] = s.Model end
local function where(m) return rootOf(m).Position end

-- Loin de tout joueur : figés après 2 s, jamais devant la vitrine, plus aucun mouvement.
local start, first, nearWindow, seen = NOW, nil, false, {}
EACH = function()
	for _, m in M do
		if rootOf(m).Anchored == true and not seen[m] then
			seen[m] = where(m)
			first = first or NOW - start
			nearWindow = nearWindow or apart(where(m), vec3(40, 0, -10)) <= 20
		end
	end
end
advance(30)
EACH = nil
if not ON then
	check("coupé : jamais figés", next(seen) == nil)
	check("coupé : ils marchent", playing(M[1], "Walk") and free(M[1]))
	print(`{CHECKS} vérification(s), {FAILS} échec(s)`)
	return
end
for i, m in M do check(`passant {i} figé : ancré, Humanoid arrêté, aucune animation`, fixed(m)) end
check("pas avant 2 s sans joueur", first ~= nil and first >= 1.9, first)
check("aucun figé à 20 studs ou moins de la vitrine", not nearWindow)
local before, orders = {}, {}
for i, m in M do before[i] = where(m); orders[i] = moves(m) end
advance(120)
local still = true
for i, m in M do still = still and apart(where(m), before[i]) == 0 and moves(m) == orders[i] end
check("deux minutes : ni pas ni ordre de marche", still)

-- Un joueur à 301 studs du premier : rien ; à 299 : il repart de sa place, tout de suite, sur son circuit.
local one = where(M[1])
people = { person(one.X - 301, one.Z) }
advance(1)
check("joueur à 301 studs : toujours figé", fixed(M[1]))
people = { person(one.X - 299, one.Z) }
rootOf(M[1])._owner = "personne"
advance(0.3)
check("joueur à 299 studs : réveillé, sa marche rejouée", free(M[1]) and playing(M[1], "Walk"))
check("animation reprise où elle était", timeOf(M[1], "Walk") == 0.37, timeOf(M[1], "Walk"))
check("physique rendue au serveur", rootOf(M[1])._owner == "server", rootOf(M[1])._owner)
check("réveil sans saut", apart(where(M[1]), one) <= 16 * 0.3, apart(where(M[1]), one))
check("ordre de marche redonné aussitôt", moves(M[1]) > orders[1])
local worst = 0
EACH = function() worst = math.max(worst, distanceToLoop(loop, where(M[1]))) end
advance(3)
EACH = nil
check("il avance pour de bon", apart(where(M[1]), one) > 2, apart(where(M[1]), one))
check("il reste sur son circuit", worst <= 2.5, worst)

-- Reprise exacte : le même but qu'avant d'être figé.
people = { person(5000, 0) }
advance(30)
check("de nouveau figés", fixed(M[1]) and fixed(M[2]) and fixed(M[3]))
local goals = {}
for i, m in M do goals[i] = rawget(m:FindFirstChildOfClass("Humanoid"), "_goal") end
advance(100)
people = { person(40, 20) }
advance(0.3)
for i, m in M do
	local goal = rawget(m:FindFirstChildOfClass("Humanoid"), "_goal")
	check(`passant {i} : même but qu'avant`, apart(goal, goals[i]) < 1, `{goals[i]} -> {goal}`)
end

-- Gêné juste avant d'être figé : le temps passé figé ne compte pas comme « bloqué » (il sauterait au point suivant).
local walked = 0
while (where(M[1]).Z < 35 or math.abs(where(M[1]).X - 40) > 25) and walked < 120 do -- au milieu du côté haut
	advance(0.05)
	walked += 0.05
end
BLOCKED[rootOf(M[1])] = true
advance(0.6)
people = { person(5000, 0) }
advance(2.3)
check("gêné puis figé", fixed(M[1]))
local kept = rawget(M[1]:FindFirstChildOfClass("Humanoid"), "_goal")
advance(60)
BLOCKED = {}
people = { person(40, 20) }
advance(0.3)
check("gêné puis figé : même but au réveil", apart(kept, rawget(M[1]:FindFirstChildOfClass("Humanoid"), "_goal")) < 1)

-- Les joueurs partent au moment où il arrive devant la vitrine : il ne s'arrête pas là.
local waited = 0
while apart(where(M[1]), vec3(40, 0, -10)) > 19.5 and waited < 120 do
	advance(0.05)
	waited += 0.05
end
people = { person(5000, 0) }
advance(2.5)
check("devant la vitrine : toujours en marche", apart(where(M[1]), vec3(40, 0, -10)) <= 20 and free(M[1]), apart(where(M[1]), vec3(40, 0, -10)))
advance(20)
check("puis figé plus loin", fixed(M[1]) and apart(where(M[1]), vec3(40, 0, -10)) > 20)
people = { person(40, 20) }
advance(0.3)

-- Une animation en fondu de sortie au moment de se figer ne repart pas au réveil.
for _, m in M do FADING[m] = "Look" end
people = { person(5000, 0) }
advance(30)
people = { person(40, 20) }
advance(0.3)
check("fondu de sortie : pas rejoué au réveil", not playing(M[1], "Look") and playing(M[1], "Walk"))
FADING = {}

-- Vitrine cassée pendant qu'ils sont figés : ils s'enfuient, et jamais figés en fuite.
people = { person(5000, 0) }
advance(30)
check("figés avant la casse", fixed(M[1]))
BROKEN({ WindowId = store.Name, Kind = "NPC", Model = store, Breaker = people[1], ImpactPoint = vec3(0, 0, 0) })
check("casse : réveillés à l'instant, en fuite", free(M[1]) and playing(M[1], "Flee"))
local fled = where(M[1])
advance(1)
check("casse : il court vraiment", apart(where(M[1]), fled) > 5 and free(M[1]), apart(where(M[1]), fled))

-- Nuit, aube, puis interrupteur coupé en cours de partie.
advance(40)
check("figés avant la nuit", fixed(M[1]) and fixed(M[2]))
setNight(true)
check("nuit : retirés, plus rien d'ancré", M[1].Parent == nil and free(M[1]) and free(M[2]))
advance(5)
setNight(false)
advance(0.5)
check("aube : ils marchent", M[1].Parent ~= nil and free(M[1]) and playing(M[1], "Walk"))
advance(30)
check("figés de nouveau", fixed(M[1]))
LIVE_CUT = true
advance(0.3)
check("interrupteur coupé en jeu : tous réveillés", free(M[1]) and free(M[2]) and free(M[3]) and playing(M[1], "Walk"))
print(`{CHECKS} vérification(s), {FAILS} échec(s)`)
