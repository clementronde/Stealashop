-- Banc npcfige, témoins : deux témoins sur un circuit de 6 points, la vitrine surveillée à 13 studs du côté bas.
local function vec3(x, y, z) return Vector3.new(x, y, z) end
local map = node("Folder", "Map", Workspace)
local zone1 = node("Folder", "Zone_1", map)
local folder = node("Folder", "Witnesses", zone1)
local store = newStore("STORE_Z1_A", zone1, 1, vec3(40, 5, -13))
store.Window.CFrame = CFrame.lookAt(vec3(40, 5, -13), vec3(40, 5, -12))
store.Window.Size = vec3(10, 6, 0.5)
newPaths(zone1, { vec3(0, 3, 0), vec3(40, 3, 0), vec3(80, 3, 0), vec3(80, 3, 60), vec3(40, 3, 60), vec3(0, 3, 60) })
local M = { newWitness("NPC_Witness_Z1_01", folder, vec3(60, 3, 60), "STORE_Z1_A"), newWitness("NPC_Witness_Z1_02", folder, vec3(20, 3, 60), "STORE_Z1_A") }
for _, m in M do node("Animation", "CallPolice", m.Animations) end -- sans elle : passant seulement (L-656)
people = { person(5000, 0) }
POLICE_TEMPLATE = nil
local Service = loadWitness()
local function where(m) return rootOf(m).Position end
local function stateOf(m)
	for _, entry in Service.GetState(store) do
		if entry.Witness == m then return entry.State end
	end
	return nil
end
local seen, nearWindow = {}, false
EACH = function()
	for _, m in M do
		if rootOf(m).Anchored == true and not seen[m] then
			seen[m] = true
			nearWindow = nearWindow or apart(where(m), vec3(40, 0, -13)) <= 20
		end
	end
end
advance(40)
EACH = nil
if not ON then
	check("coupé : jamais figés", next(seen) == nil)
	check("coupé : ils marchent", playing(M[1], "Walk") and free(M[1]))
	print(`{CHECKS} vérification(s), {FAILS} échec(s)`)
	return
end
for i, m in M do check(`témoin {i} figé : ancré, Humanoid arrêté, aucune animation`, fixed(m)) end
check("aucun figé devant la vitrine", not nearWindow)
local at, orders = where(M[1]), moves(M[1])
advance(120)
check("deux minutes : ni pas ni ordre de marche", apart(where(M[1]), at) == 0 and moves(M[1]) == orders)
people = { person(at.X + 299, at.Z) }
advance(0.3)
check("joueur à 299 studs : réveillé, sa marche rejouée", free(M[1]) and playing(M[1], "Walk"))
check("réveil sans saut", apart(where(M[1]), at) <= 16 * 0.3, apart(where(M[1]), at))
advance(2)
check("il avance pour de bon", apart(where(M[1]), at) > 2, apart(where(M[1]), at))

-- Un coup sur sa vitrine pendant qu'il est figé (joueur encore loin : cas limite) : il se retourne, et reste libre.
people = { person(5000, 0) }
advance(40)
check("figés avant le coup", fixed(M[1]) and fixed(M[2]))
hit(people[1], store)
check("coup : réveillés à l'instant", free(M[1]) and free(M[2]))
check("coup : il regarde", stateOf(M[1]) == "Watch", stateOf(M[1]))
advance(3)
check("jamais figé pendant son regard", free(M[1]) and stateOf(M[1]) ~= "Stroll", stateOf(M[1]))
advance(90)
check("balade reprise puis figé", fixed(M[1]), stateOf(M[1]))
breakWindow(people[1], store)
advance(0.1)
check("casse : réveillé à l'instant", free(M[1]))
local from = where(M[1])
advance(1)
check("casse : il ne reste pas planté (fuite ou appel)", free(M[1]) and (apart(where(M[1]), from) > 3 or stateOf(M[1]) ~= "Stroll"), apart(where(M[1]), from))
advance(90)
check("figé une fois le calme revenu", fixed(M[1]), stateOf(M[1]))
LIVE_CUT = true
advance(0.3)
check("interrupteur coupé en jeu : réveillés", free(M[1]) and free(M[2]) and playing(M[1], "Walk"))
print(`{CHECKS} vérification(s), {FAILS} échec(s)`)
