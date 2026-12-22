--!nocheck
-- Scénarios du banc l873 (voir run.sh). SOURCES est posé par run.sh.
local checks, fails = 0, 0
local function check(ok, what)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC : " .. what)
	elseif VERBOSE then
		print("ok : " .. what)
	end
end
local function near(a, b, tol)
	return type(a) == "number" and math.abs(a - b) <= (tol or 1e-3)
end
local function ctor() return setmetatable({}, { __index = function() return function() return {} end end }) end
Color3, Vector3, Vector2, UDim, UDim2, NumberRange, ColorSequence, NumberSequence, TweenInfo, CFrame =
	ctor(), ctor(), ctor(), ctor(), ctor(), ctor(), ctor(), ctor(), ctor(), ctor()
Enum = setmetatable({}, { __index = function(_, k) return setmetatable({}, { __index = function(_, v) return k .. "." .. v end }) end })
local DEV_GAME = 10774974820 -- jeu DEV (Balance.Profiles.DevGameId)
local TEST_GAME = 10778712931 -- jeu TEST (CLAUDE.md)

-- Monde : vrais modules de src/shared dans un faux arbre ; `edit` change le texte de Config/Features.
local function world(gameId, subs)
	local nodes = {}
	local function node(path)
		if nodes[path] then return nodes[path] end
		local n = { __path = path, __kids = {} }
		n.Name = string.match(path, "([^/]+)$") or path
		nodes[path] = n
		local parentPath = string.match(path, "^(.*)/[^/]+$")
		if parentPath then
			local p = node(parentPath)
			n.Parent = p
			p.__kids[n.Name] = n
		end
		function n:FindFirstChild(child) return self.__kids[child] end
		function n:WaitForChild(child) return assert(self.__kids[child], "WaitForChild " .. child) end
		function n:IsA(class) return class == "ModuleScript" or class == "Instance" end
		function n:GetAttribute() return nil end
		setmetatable(n, { __index = function(self, k) return rawget(self, "__kids")[k] end })
		return n
	end
	for path in SOURCES do node((string.gsub(path, "%.luau$", ""))) end
	local replicated = { Shared = node("shared") }
	function replicated:WaitForChild(c) return assert(self[c], c) end
	function replicated:FindFirstChild() return nil end
	local fakeGame = { GameId = gameId, PlaceId = 0, PrivateServerOwnerId = 0 }
	function fakeGame:GetService(name)
		if name == "ReplicatedStorage" then return replicated end
		return setmetatable({}, { __index = function() return function() return false end end })
	end
	local cache = {}
	local function req(n)
		local path = n.__path
		if cache[path] ~= nil then return cache[path] end
		local src = assert(SOURCES[path .. ".luau"], "source absente : " .. path)
		if path == "shared/Config/Features" and subs then
			for _, p in subs do
				local out, count = string.gsub(src, p[1], p[2])
				assert(count == 1, p[1] .. " introuvable")
				src = out
			end
		end
		local fn = assert(loadstring(src, "=" .. path))
		local env = setmetatable({ script = n, game = fakeGame }, { __index = getfenv(0) })
		env.require = req
		setfenv(fn, env)
		cache[path] = fn()
		return cache[path]
	end
	local shared = node("shared")
	return {
		Features = req(shared.Config.Features),
		Balance = req(shared.Config.Balance),
		Zones = req(shared.Config.Zones),
		Chase = req(shared.Config.Chase),
		TruckEvent = req(shared.Config.TruckEvent),
		Witness = req(shared.Config.Witness),
		Guards = req(shared.Config.Guards),
	}
end

local PROD_GAME = 0 -- Studio hors ligne et bancs : la PROD (Config/GameEnv)
-- 22/12 : ShortCorridor vaut true partout depuis PROD = DEV (Cantin 17/12, f0cd3ef2) : les mondes coupés le remettent à false.
local PROD_OFF = { { "\n\tShortCorridor = true,", "\n\tShortCorridor = false," } }
local DEV_ONLY = PROD_OFF -- X coupé, …Dev tel quel : c'est …Dev seul qui allume
local DEV_OFF = { PROD_OFF[1], { "\n\tShortCorridorDev = true,", "\n\tShortCorridorDev = false," } }

-- Map courte du DEV, lue par MCP le 13/12 (lecture seule) ; anciennes positions : ServerStorage/MapBackups/2026-12-13_map036_avant.
local GATE_1_X = 30.4 -- ZoneGate_1 (bouche du hub), inchangée
local TRUCK_Z1_X = 89.9 -- TruckSpawn_Repere de la zone 1 (ancien : 129.6), sur l'axe, tourné de 30° (look 0,866 ; 0,5)
local COS30 = 0.866
local WINDOW_Z = 64.5 -- face des vitrines (ancienne : 120.4)
local PATH_Z = 52 -- circuits WitnessPaths (anciens : 92)
local LANDING_EXTRA = 20 -- TruckEventService.LANDING_EXTRA_RADIUS
-- Trajet vitrine -> bord de la zone safe (x 24), nouveau, zones 1 à 6.
local ROUTE = { 60.3, 213.7, 421.7, 644.2, 884.2, 1168.2 }

-- Valeurs attendues : { coupé, allumé }.
local RETURN = { { 75, 47 }, { 175, 97 }, { 300, 162 }, { 450, 242 }, { 625, 331 }, { 825, 442 } }
local function expect(W, on, tag)
	local B, Z, C, T, Wi, G = W.Balance, W.Zones, W.Chase, W.TruckEvent, W.Witness, W.Guards
	local i = if on then 2 else 1
	check(B.ShortCorridor == on, `{tag} : Balance.ShortCorridor = {on} (vu {B.ShortCorridor})`)
	for z = 1, 6 do
		check(Z[z].ReturnDistance == RETURN[z][i], `{tag} : zone {z} ReturnDistance {RETURN[z][i]} (vu {Z[z].ReturnDistance})`)
	end
	local v = function(off, onv) return if on then onv else off end
	check(C.V3.HoldDistance == v(24, 13), `{tag} : Chase.V3.HoldDistance {v(24, 13)} (vu {C.V3.HoldDistance})`)
	check(T.ScatterRadius == v(45, 24), `{tag} : TruckEvent.ScatterRadius {v(45, 24)} (vu {T.ScatterRadius})`)
	check(near(T.ScatterMinRadius, v(18, 9.6)), `{tag} : TruckEvent.ScatterMinRadius {v(18, 9.6)} (vu {T.ScatterMinRadius})`)
	check(T.ArriveDistance == v(90, 49), `{tag} : TruckEvent.ArriveDistance {v(90, 49)} (vu {T.ArriveDistance})`)
	check(near(T.ArriveDriveTime, v(2.34, 1.274)), `{tag} : TruckEvent.ArriveDriveTime {v(2.34, 1.274)} (vu {T.ArriveDriveTime})`)
	check(near(T.ArriveSkidTime, v(0.7, 0.381)), `{tag} : TruckEvent.ArriveSkidTime {v(0.7, 0.381)} (vu {T.ArriveSkidTime})`)
	check(near(T.BrakeDelay, v(2.34, 1.274)), `{tag} : TruckEvent.BrakeDelay {v(2.34, 1.274)} (vu {T.BrakeDelay})`)
	check(Wi.Crowd.Length == v(34, 18), `{tag} : Witness.Crowd.Length {v(34, 18)} (vu {Wi.Crowd.Length})`)
	check(Wi.Crowd.Spacing.MaxPush == v(20, 11), `{tag} : Witness.Crowd.Spacing.MaxPush {v(20, 11)} (vu {Wi.Crowd.Spacing.MaxPush})`)
	check(Wi.FleeDistance == v(30, 16), `{tag} : Witness.FleeDistance {v(30, 16)} (vu {Wi.FleeDistance})`)

	-- Jamais changés (vitesses, distances de corps, réglages de Cantin), allumé ou coupé.
	check(near(B.Stats.CorridorSpeedScale, 1.4) and near(B.Stats.RealSpeedScale, 2.8) and B.Stats.HubRealSpeedScale == 2, `{tag} : ×1,4 gardé (RealSpeedScale 2,8, hub 2)`)
	check(near(B.Carry.StolenItemWalkSpeed, 44.8), `{tag} : objet volé à 44,8 studs/s`)
	check(B.Guard.CatchDistance == 4 and B.Guard.GiveUpLead == 120, `{tag} : capture à 4, jauge du vigile à 120`)
	check(C.V3.HoldSeconds == 0.5 and C.HoldDistance == 14, `{tag} : HoldSeconds 0,5 et HoldDistance V2 14 gardés`)
	check(G.TutorialHold.Distance == 10, `{tag} : vigile du tuto tenu à 10 studs (TutorialHold)`)
	check(T.BoxGap == 10 and T.ArriveTipTime == 0.55 and T.ArriveSettleTime == 0.3, `{tag} : BoxGap 10, chute et rebond du camion gardés`)
	check(near(T.ArriveDistance / (T.ArriveDriveTime + T.ArriveSkidTime / 2), 33.457, 0.01), `{tag} : camion à 33,46 studs/s à l'arrivée (vu {T.ArriveDistance / (T.ArriveDriveTime + T.ArriveSkidTime / 2)})`)
	check(Wi.Crowd.Start == 2 and Wi.Crowd.PassageMin == 8 and Wi.Crowd.PassageMax == 24, `{tag} : foule Start 2, passage 8 à 24 gardés`)
	check(Wi.Photo.Distance == 8 and Wi.Photo.SideOffset == 2 and Wi.Photo.LeaveDistance == 40, `{tag} : photographe à 8 et 2, LeaveDistance 40 gardés`)
end

-- Vitesses et économie des zones : relevées sur le monde coupé, puis identiques allumé (même nombre au bit près).
local FIELDS = { "SpeedRequired", "AdvisedDamage", "WindowHP", "AdvisedSpeed", "GuardSpeed", "PanelCarrySpeed", "BaseIncome" }
local function sameZones(A, Bw, tag)
	check(#A.Zones == #Bw.Zones, `{tag} : même nombre de zones`)
	for z = 1, #A.Zones do
		for _, f in FIELDS do
			check(A.Zones[z][f] == Bw.Zones[z][f], `{tag} : zone {z} {f} inchangé ({A.Zones[z][f]} / {Bw.Zones[z][f]})`)
		end
	end
end

-- Cohérence avec la map courte (allumé), en littéraux mesurés.
local function fitsMap(W, tag)
	local T, Wi, Z, C = W.TruckEvent, W.Witness, W.Zones, W.Chase
	local startX = TRUCK_Z1_X - COS30 * T.ArriveDistance
	check(startX > GATE_1_X + 10, `{tag} : camion de la zone 1 part dans la zone 1 (x {startX} > 40,4)`)
	check(T.ScatterRadius + LANDING_EXTRA < WINDOW_Z - 10, `{tag} : colis du camion à {T.ScatterRadius + LANDING_EXTRA} studs au plus de l'axe, loin des vitrines (64,5)`)
	check(Wi.Crowd.Start + Wi.Crowd.Length <= WINDOW_Z / 2, `{tag} : foule dans la moitié de chaussée côté vitrine ({Wi.Crowd.Start + Wi.Crowd.Length} ≤ 32,25)`)
	check((WINDOW_Z - PATH_Z) + Wi.FleeDistance < WINDOW_Z, `{tag} : un témoin qui fuit reste de son côté de la rue`)
	check(Wi.Photo.Distance < WINDOW_Z - PATH_Z, `{tag} : photographe entre la vitre et le circuit (8 < 12)`)
	for z = 1, 6 do
		check(Z[z].ReturnDistance < ROUTE[z], `{tag} : zone {z} ReturnDistance {Z[z].ReturnDistance} sous le trajet mesuré {ROUTE[z]}`)
		if z > 1 then
			check(Z[z].ReturnDistance > Z[z - 1].ReturnDistance, `{tag} : ReturnDistance croissante (zone {z})`)
		end
	end
	check(C.V3.HoldDistance < ROUTE[1] / 4, `{tag} : écart tenu sous le quart du trajet le plus court (zone 1, {ROUTE[1]})`)
end

-- 1. Fichier : ShortCorridor et ShortCorridorDev à true.
do
	local W = world(PROD_GAME)
	check(W.Features.ShortCorridor == true and W.Features.ShortCorridorDev == true, "fichier : ShortCorridor et ShortCorridorDev à true (PROD = DEV)")
end

-- 2. Coupé : PROD avec ShortCorridor = false, DEV avec les deux à false.
local OFF = world(PROD_GAME, PROD_OFF)
expect(OFF, false, "PROD, ShortCorridor coupé")
local DEV_CUT = world(DEV_GAME, DEV_OFF)
expect(DEV_CUT, false, "DEV, les deux coupés")
-- Ancienne valeur dans la map courte : le défaut que L-873 corrige (camion de la zone 1 parti dans la bouche du hub).
check(TRUCK_Z1_X - COS30 * DEV_CUT.TruckEvent.ArriveDistance < GATE_1_X, "coupé dans la map courte : le camion de la zone 1 partirait avant ZoneGate_1 (le défaut corrigé)")

-- 3. Allumé : PROD, DEV et TEST (fichier), DEV par ShortCorridorDev seul.
for _, case in { { "DEV (fichier)", DEV_GAME, nil, DEV_CUT }, { "TEST (fichier)", TEST_GAME, nil, DEV_CUT }, { "PROD (fichier)", PROD_GAME, nil, OFF }, { "DEV, ShortCorridorDev seul", DEV_GAME, DEV_ONLY, DEV_CUT } } do
	local tag, W = case[1], world(case[2], case[3])
	expect(W, true, tag)
	sameZones(case[4], W, tag)
	fitsMap(W, tag)
end

print(`banc l873 : {checks} vérification(s), {fails} échec(s)`)
