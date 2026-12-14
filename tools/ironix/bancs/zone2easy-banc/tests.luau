--!nocheck
-- Scénarios du banc zone2easy (voir run.sh). SOURCES est posé par run.sh.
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
		Zones = req(shared.Config.Zones),
		Economy = req(shared.Config.Economy),
		Tools = req(shared.Config.Tools),
		AuraMerge = req(shared.Config.AuraMerge),
		Chase = req(shared.Config.Chase),
		AdvicePanel = req(shared.AdvicePanel),
		Formulas = req(shared.Config.Formulas),
		Balance = req(shared.Config.Balance),
		Format = req(shared.Format),
	}
end

local PROD_ON = { { "\n\tZone2Easy = false,", "\n\tZone2Easy = true," } }
local DEV_OFF = { { "\n\tZone2EasyDev = true,", "\n\tZone2EasyDev = false," } }
local NO_WEAPONS_V2 = {
	{ "\n\tZone2Easy = false,", "\n\tZone2Easy = true," },
	{ "\n\tWeaponsV2 = true,", "\n\tWeaponsV2 = false," },
	{ "\n\tWeaponsV2Dev = true,", "\n\tWeaponsV2Dev = false," },
}

-- Chiffres des zones 1 à 6 d'avant (main du 13/12, ba19530b ; PROD, table 2 du poids V2), relevés une fois :
-- Speed, Strength (AdvisedDamage), PV, marche au panneau (AdvisedSpeed), vigile de jour (GuardSpeed), porteur au panneau.
local BEFORE = {
	{ 0, 1, 15, 44.8, 37.52, 40.32 },
	{ 15000, 10, 272, 61.601, 58.24, 55.441 },
	{ 1600000, 300, 8159, 78.319, 73.36, 70.487 },
	{ 170000000, 10000, 271967, 95.056, 88.48, 85.551 },
	{ 19000000000, 320000, 8702929, nil, nil, nil },
	{ 30000000000000, 2000000, 101694915, nil, nil, nil },
}
-- Zone 2 allumée (chef code 14/12 : Speed 30, Train de 5 s) : Speed 30, ventouse (2), 27,197 × 2 = 54 PV ; marche 16,2487 × 2,8 ;
-- vigile (0,9 × 16,2487 + 1 = 15,6) × 2,8 ; porteur 16,2487 × 0,9 × 2,8.
local Z2_ON = { 30, 2, 54, 45.497, 43.68, 40.947 }
-- Clément 14/12 (Features.Zone1WindowHP5Dev = true du fichier, banc clement1412) : dans les jeux DEV et TEST, la vitrine de la
-- zone 1 a 5 PV ; le reste de la zone 1 ne change pas. PROD (jeu 0) : 15, comme avant.
local Z1_HP5 = { 0, 1, 5, 44.8, 37.52, 40.32 }
local function zone1Row(gameId)
	return if gameId == 0 then BEFORE[1] else Z1_HP5
end

local function zoneIs(W, z, row, tag)
	local Z = W.Zones[z]
	check(Z.SpeedRequired == row[1], `{tag} : zone {z} Speed {row[1]} (vu {Z.SpeedRequired})`)
	check(Z.AdvisedDamage == row[2], `{tag} : zone {z} Strength {row[2]} (vu {Z.AdvisedDamage})`)
	check(Z.WindowHP == row[3], `{tag} : zone {z} PV {row[3]} (vu {Z.WindowHP})`)
	if row[4] then
		check(near(Z.AdvisedSpeed, row[4]), `{tag} : zone {z} marche au panneau {row[4]} (vu {Z.AdvisedSpeed})`)
		check(near(Z.GuardSpeed, row[5]), `{tag} : zone {z} vigile de jour {row[5]} (vu {Z.GuardSpeed})`)
		check(near(Z.PanelCarrySpeed, row[6]), `{tag} : zone {z} porteur au panneau {row[6]} (vu {Z.PanelCarrySpeed})`)
	end
end

local function common(W, tag)
	-- Ce que l'exception ne touche jamais.
	check(#W.Zones == 6, tag .. " : 6 zones")
	check(W.Zones[2].Kit[1] == "Wrench" and W.Zones[2].Kit[2] == "Spark", tag .. " : kit de la zone 2 gardé (Wrench, Spark)")
	check(W.AuraMerge.ZoneMultiplier(2) == 2, tag .. " : armes de la zone 2 toujours ×2 (AuraMerge)")
	check(W.AuraMerge.ToolPower(W.Tools.ById.Wrench) == 10, tag .. " : Wrench à 10 en jeu (auras retirées)")
	check(W.Tools.ById.Wrench.Price == 400 and W.Tools.ById.Plunger.Price == 110, tag .. " : prix Wrench 400, Plunger 110")
	local t1, t2, t3 = W.Economy.ProfileTables[1], W.Economy.ProfileTables[2], W.Economy.ProfileTables[3]
	check(t1.SpeedRequired[2] == 3000 and t2.SpeedRequired[2] == 15000 and t3.SpeedRequired[2] == 15000,
		tag .. " : repères de conversion des profils inchangés (3K, 15K, 15K)")
	check(W.Economy.Active.Zone1SpeedRequired == 60 and W.Chase.Zone1SpeedRequired == 60, tag .. " : Zone1SpeedRequired inchangé (60, Economy et Chase), pas lu par l exception")
	-- L-873 : trajet de la zone 2 ramené à 97 avec la map courte (Balance.ShortCorridor, DEV et TEST), 175 coupé.
	local returnDistance = if W.Balance.ShortCorridor then 97 else 175
	check(W.Zones[2].ReturnDistance == returnDistance and W.Zones[2].BaseIncome == 8, tag .. ` : trajet ({returnDistance}) et revenu de la zone 2 inchangés par Zone2Easy`)
end

local function increasing(W, tag)
	local AP = W.AdvicePanel
	local s, d, h = {}, {}, {}
	for z = 1, 3 do
		local Z = W.Zones[z]
		s[z], d[z], h[z] = Z.SpeedRequired, Z.AdvisedDamage, Z.WindowHP
	end
	check(s[1] < s[2] and s[2] < s[3], `{tag} : Speed strictement croissante z1 < z2 < z3 ({s[1]}, {s[2]}, {s[3]})`)
	check(d[1] < d[2] and d[2] < d[3], `{tag} : Strength strictement croissante ({d[1]}, {d[2]}, {d[3]})`)
	check(h[1] < h[2] and h[2] < h[3], `{tag} : PV strictement croissants ({h[1]}, {h[2]}, {h[3]})`)
	for z = 3, 6 do
		check(W.Zones[z].SpeedRequired > W.Zones[z - 1].SpeedRequired and W.Zones[z].WindowHP > W.Zones[z - 1].WindowHP, `{tag} : zone {z} au-dessus de la zone {z - 1}`)
	end
	return AP
end

-- 1. PROD (fichier) : coupé, la zone 2 d'avant.
do
	local W = world(0)
	check(W.Features.Zone2Easy == false and W.Features.Zone2EasyDev == true, "fichier : Zone2Easy = false, Zone2EasyDev = true")
	for z = 1, 6 do zoneIs(W, z, BEFORE[z], "PROD coupé") end
	common(W, "PROD coupé")
	increasing(W, "PROD coupé")
	check(W.AdvicePanel.speedText(W.Zones[2]) == "Speed 15K" and W.AdvicePanel.strengthText(W.Zones[2]) == "Strength 10", "PROD coupé : panneau « Speed 15K », « Strength 10 »")
	check(W.Format.hp(W.Zones[2].WindowHP) == "272", "PROD coupé : vitrine « 272 » PV")
end

-- 2. DEV et TEST avec Zone2EasyDev = false : coupé aussi.
for _, case in { { "DEV, Zone2EasyDev coupé", DEV_GAME } } do
	local W = world(case[2], DEV_OFF)
	zoneIs(W, 1, zone1Row(case[2]), case[1])
	for z = 2, 6 do zoneIs(W, z, BEFORE[z], case[1]) end
	common(W, case[1])
end

-- 3. Allumé : DEV et TEST (Zone2EasyDev du fichier), PROD avec Zone2Easy = true.
for _, case in { { "DEV (fichier)", DEV_GAME, nil }, { "TEST (fichier)", TEST_GAME, nil }, { "PROD + Zone2Easy", 0, PROD_ON } } do
	local tag, W = case[1], world(case[2], case[3])
	zoneIs(W, 2, Z2_ON, tag)
	zoneIs(W, 1, zone1Row(case[2]), tag)
	for _, z in { 3, 4, 5, 6 } do zoneIs(W, z, BEFORE[z], tag) end
	common(W, tag)
	increasing(W, tag)
	local AP = W.AdvicePanel
	check(AP.speedText(W.Zones[1]) == "Speed 0" and AP.speedText(W.Zones[2]) == "Speed 30" and AP.speedText(W.Zones[3]) == "Speed 1.6M",
		`{tag} : panneaux « Speed 0 », « Speed 30 », « Speed 1.6M » (vu {AP.speedText(W.Zones[2])}, {AP.speedText(W.Zones[3])})`)
	check(AP.strengthText(W.Zones[1]) == "Strength 1" and AP.strengthText(W.Zones[2]) == "Strength 2" and AP.strengthText(W.Zones[3]) == "Strength 300",
		`{tag} : panneaux « Strength 1 », « Strength 2 », « Strength 300 »`)
	local z1Text = if case[2] == 0 then "15" else "5" -- Clément 14/12 : Zone1WindowHP5Dev
	check(W.Format.hp(W.Zones[1].WindowHP) == z1Text and W.Format.hp(W.Zones[2].WindowHP) == "54" and W.Format.hp(W.Zones[3].WindowHP) == "8159",
		`{tag} : vitrines « {z1Text} », « 54 », « 8159 » PV`)
	-- Le joueur qui sort du tuto (ventouse ; 30 de Speed avec un Train de 5 s, 60 avec 10 s) est au vert sur les deux chiffres.
	check(AP.levelOf(2, W.Zones[2].AdvisedDamage) == "Green" and AP.levelOf(30, W.Zones[2].SpeedRequired) == "Green" and AP.levelOf(60, W.Zones[2].SpeedRequired) == "Green", tag .. " : ventouse, 30 et 60 de Speed au vert en zone 2")
	check(AP.levelOf(24, W.Zones[2].SpeedRequired) == "Orange", tag .. " : 24 de Speed (4 crédits sur 5) orange en zone 2")
	-- Poursuite V3 (option A) : base du vigile = PanelCarrySpeed ; un porteur (Formulas.WalkSpeed × Carry.NPCBoxSpeedMultiplier)
	-- à 30 de Speed marche exactement à cette base (40,947 : écart tenu), à 60 plus vite (41,472), à 24 à 0,12 studs/s en dessous.
	local carry = function(speed) return W.Formulas.WalkSpeed(speed, 1) * W.Balance.Carry.NPCBoxSpeedMultiplier end
	check(near(carry(30), 40.947) and near(carry(60), 41.472) and near(carry(24), 40.831), `{tag} : porteur à 30 / 60 / 24 de Speed : 40,947 / 41,472 / 40,831 (vu {carry(30)}, {carry(60)}, {carry(24)})`)
	check(carry(30) >= W.Zones[2].PanelCarrySpeed - 1e-9 and carry(60) > W.Zones[2].PanelCarrySpeed, tag .. " : à 30 et à 60 de Speed, le vigile de la zone 2 ne se rapproche pas (base V3 ≤ marche du porteur)")
	check(W.Zones[2].PanelCarrySpeed - carry(24) < 0.2, tag .. " : à 24 de Speed, rapprochement de base sous 0,2 studs/s")
	check(AP.levelOf(1, W.Zones[2].AdvisedDamage) ~= "Green", tag .. " : poings (1) pas au vert en zone 2")
	-- Vigile de jour de la zone 2 entre celui de la zone 1 et celui de la zone 3.
	check(W.Zones[1].GuardSpeed < W.Zones[2].GuardSpeed and W.Zones[2].GuardSpeed < W.Zones[3].GuardSpeed, tag .. " : vigile z1 < z2 < z3")
end

-- 4. Sans la ventouse (WeaponsV2 coupé) : l'exception ne s'allume pas, même avec Zone2Easy.
do
	local W = world(0, NO_WEAPONS_V2)
	check(W.Tools.ById.Plunger == nil, "sans WeaponsV2 : pas de ventouse")
	check(W.Zones[2].SpeedRequired == 15000 and W.Zones[2].AdvisedDamage == 10 and W.Zones[2].WindowHP == 272, "sans WeaponsV2 : zone 2 d'avant malgré Zone2Easy")
end

print(`banc zone2easy : {checks} vérification(s), {fails} échec(s)`)
