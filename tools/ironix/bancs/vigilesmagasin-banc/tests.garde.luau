--!nocheck
-- Banc vigilesmagasin (L-1017), vrai GuardService. RONDE : vigile de ronde dans chaque magasin (la PROD) ou non. Le modèle
-- d'un vigile se lit à son nom : le clone garde celui de son modèle. Déroulé fixe, le même pour tous les CAS : son empreinte
-- (modèles, places, vitesses, cibles, à chaque image) sans attribut doit être celle du code d'avant (run.sh).
section("vigilesmagasin " .. CAS .. (if RONDE then "" else " sans ronde"))
local WANT_A = if CAS == "propre" then "Guard_Z1_Pharaon" else "Guard_Z1"
local WANT_B = if CAS == "propre" then "Guard_Z1_Momie" else "Guard_Z1"
local hash, frames = 5381, 0
local function mark(text)
	for i = 1, #text do
		hash = (hash * 33 + string.byte(text, i)) % 4294967296
	end
end
local function everyGuard()
	local active = Workspace:FindFirstChild("ActiveGuards")
	return if active then active:GetChildren() else {}
end
local seen = {} -- tous les noms de vigiles de jour vus
local function run(seconds, untilTrue)
	local t0 = now()
	while now() - t0 < seconds - 1e-6 do
		if untilTrue and untilTrue() then
			return true
		end
		advance(FRAME)
		frames += 1
		for _, m in everyGuard() do
			local root, humanoid = m:FindFirstChild("HumanoidRootPart"), m:FindFirstChildOfClass("Humanoid")
			if root and humanoid then
				if string.sub(m.Name, 1, 10) ~= "NightGuard" then
					seen[m.Name] = (seen[m.Name] or 0) + 1
				end
				local p = root.Position
				mark(string.format("%s %.3f %.3f %.3f %.3f %s", m.Name, p.X, p.Y, p.Z, humanoid.WalkSpeed or 0, tostring(m:GetAttribute("TargetUserId"))))
			end
		end
	end
	return false
end
-- Vigiles de jour dans l'emprise d'un magasin (B est en z < 0, A en z > 0).
local function inStore(store)
	local list = {}
	local box = store:FindFirstChild("Bounds")
	for _, m in everyGuard() do
		local root = m:FindFirstChild("HumanoidRootPart")
		local p = root and box.CFrame:Inverse() * root.Position
		if p and math.abs(p.X) <= 15 and math.abs(p.Z) <= 14 and string.sub(m.Name, 1, 10) ~= "NightGuard" then
			table.insert(list, m)
		end
	end
	return list
end
local function vol(store, dz)
	local P = thief(speedFor(30))
	run(8)
	heist(P, store, OUT + Vector3.new(0, 0, dz))
	walk(P, FAR2 + Vector3.new(0, 0, dz))
	run(4, function() return chaserOf(P) ~= nil end)
	return P, chaserOf(P)
end
local function nom(model)
	return if model then model.Name else "aucun"
end

run(4)
if RONDE then
	local a, b = inStore(STORE_A), inStore(STORE_B)
	check(#a == 1 and a[1].Name == WANT_A, `R1 ronde du magasin A : {WANT_A} ({nom(a[1])})`)
	check(#b == 1 and b[1].Name == WANT_B, `R2 ronde du magasin B, même zone : {WANT_B} ({nom(b[1])})`)
	local first = a[1]
	-- Ronde, poursuite, capture, retour, ronde : le même.
	local P, chaser = vol(STORE_A, 0)
	check(chaser ~= nil and chaser == first, "R3 vol dans A : le vigile de ronde de A poursuit")
	run(3)
	local n = #CATCHES
	stop(P)
	run(14, function() return #CATCHES > n end)
	check(#CATCHES > n, "R4 voleur attrapé")
	run(120, function() return #inStore(STORE_A) == 1 and inStore(STORE_A)[1]:GetAttribute("GuardPatrol") == true end)
	print("  mesure retour : même vigile " .. tostring(inStore(STORE_A)[1] == first) .. ", " .. #everyGuard() .. " en jeu")
	a = inStore(STORE_A)
	check(#a == 1 and a[1].Name == WANT_A, `R5 après la capture, dans A : {WANT_A} ({nom(a[1])})`)
	local Q, chaserB = vol(STORE_B, -20)
	check(chaserB ~= nil and chaserB.Name == WANT_B, `R6 vol dans B : {WANT_B} ({nom(chaserB)})`)
	Carry.FailNoDrop(Q, "Banc")
	run(25)
	-- Remplaçants : le vigile de chaque magasin disparaît (mort), la ronde en remet un.
	for _, m in everyGuard() do
		m:FindFirstChildOfClass("Humanoid").Died:Fire()
	end
	run(1 / 30)
	check(#everyGuard() == 0, "R7 plus aucun vigile")
	run(5)
	a, b = inStore(STORE_A), inStore(STORE_B)
	check(#a == 1 and a[1].Name == WANT_A and a[1] ~= first, `R8 remplaçant dans A : {WANT_A} ({nom(a[1])})`)
	check(#b == 1 and b[1].Name == WANT_B, `R9 remplaçant dans B : {WANT_B} ({nom(b[1])})`)
	-- Nuit : les vigiles de nuit ne dépendent d'aucun magasin (look de la zone) ; ceux des magasins restent les leurs.
	Guard.StartNightPatrol({ InCorridor = function() return false end, Ignores = function() return true end, SendHome = function() end })
	run(3)
	local night = 0
	for _, m in everyGuard() do
		if string.sub(m.Name, 1, 10) == "NightGuard" then
			night += 1
		end
	end
	check(night > 0, `R10 vigiles de nuit posés ({night})`)
	check(logHas("(ReplicatedStorage.Assets.Guards.Guard_Z1) en ronde, zone 1"), "R11 vigile de nuit : le look de la zone, pas celui d'un magasin")
	check(not logHas("vigile de nuit NightGuard_Z1_1 (ReplicatedStorage.Assets.Guards.Guard_Z1_"), "R12 aucun vigile de nuit au look d'un magasin")
	Guard.StopNightPatrol()
	run(3)
	a, b = inStore(STORE_A), inStore(STORE_B)
	check(#a == 1 and a[1].Name == WANT_A and #b == 1 and b[1].Name == WANT_B, "R13 après la nuit : chacun le sien")
else
	check(#everyGuard() == 0, "S1 personne avant le vol")
	local P, chaser = vol(STORE_A, 0)
	check(nom(chaser) == WANT_A, `S2 vol dans A : {WANT_A} sort ({nom(chaser)})`)
	local Q, other = vol(STORE_B, -20)
	check(nom(other) == WANT_B, `S3 vol dans B : {WANT_B} sort ({nom(other)})`)
	check(chaser ~= nil and chaser.Name == WANT_A, "S4 celui de A garde son modèle")
	Carry.FailNoDrop(P, "Banc")
	Carry.FailNoDrop(Q, "Banc")
	run(30)
	local E = thief(speedFor(30))
	place(E, OUT)
	Guard.ChaseIntruder(E, STORE_B)
	run(1)
	check(nom(chaserOf(E)) == WANT_B, `S5 intrus de B : {WANT_B} ({nom(chaserOf(E))})`)
end
local names = {}
for name in seen do
	table.insert(names, name)
end
table.sort(names)
local allowed = if CAS == "propre" then "Guard_Z1_Momie Guard_Z1_Pharaon" else "Guard_Z1"
check(table.concat(names, " ") == allowed, `T1 seuls modèles vus de tout le déroulé : {allowed} ({table.concat(names, " ")})`)

if CAS == "propre" and RONDE and Guard._StoreTemplate then
	-- Choix du modèle, cas par cas (attendus en dur).
	local store = make("Model", { Name = "STORE_Essai" }, Workspace)
	for _, case in {
		{ "Guard_Z1_Momie", 1, "Guard_Z1_Momie" },
		{ "Guard_Z1_Momie", 5, "Guard_Z1_Momie" }, -- zone sans modèle : le sien quand même
		{ nil, 1, "Guard_Z1" },
		{ "", 1, "Guard_Z1" },
		{ "Inconnu", 1, "Guard_Z1" },
		{ "SansHumanoid", 1, "Guard_Z1" },
		{ "SansRacine", 1, "Guard_Z1" },
		{ 3, 1, "Guard_Z1" },
		{ true, 1, "Guard_Z1" },
		{ "Inconnu", 5, "Guard_Z1" }, -- L-1019 (23/12) : zone sans modèle ni commun : celui de la zone livrée avant elle
	} do
		store:SetAttribute("GuardModel", case[1])
		local got = nom(Guard._StoreTemplate(store, case[2]))
		check(got == case[3], `U {tostring(case[1])} en zone {case[2]} : {case[3]} ({got})`)
	end
	fauxVigile("Guard")
	store:SetAttribute("GuardModel", "Inconnu")
	check(nom(Guard._StoreTemplate(store, 5)) == "Guard", "U nom inconnu, zone sans modèle : le commun")
end
print("  mesure " .. CAS .. " : " .. frames .. " images, modèles " .. table.concat(names, " "))
print(string.format("EMPREINTE %.0f", hash))
print(string.format("%d vérification(s), %d échec(s)", CHECKS, FAILS))
