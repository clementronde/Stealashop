-- Banc l806 (Clément 12/12, L-806) : le vigile de ronde du 1er magasin du harnais du banc vigile0812 (vrai GuardService ;
-- lampe en main coupée : lentille au centre du HumanoidRootPart). Collé après les aides de tests.a249.luau et tests.luau
-- d'a193. L'ouverture d'un colis = l'attribut RevealProtected du Player (StoreHeistService.setProtected), posé et retiré ici.
local ST = A193_SCENARIO
local ON = L806_ON == true
local BASE = if string.sub(ST, -5) == "coupe" then string.sub(ST, 1, -6) else ST
local FeaturesCfg = sharedModule("Config/Features")
local GuardsCfg = sharedModule("Config/Guards")
local IC = GuardsCfg.Inspect
local Blind = Guard._UnboxBlind
local PROTECTED = "RevealProtected"

local function flat2(v)
	return Vector3.new(v.X, 0, v.Z)
end

check(Blind ~= nil, "U0 Guard/UnboxBlind chargé par GuardService (champ _UnboxBlind)")
check(FeaturesCfg.GuardBlindDuringUnboxDev == true and (FeaturesCfg.GuardBlindDuringUnbox == true) == ON,
	-- xtrue (13/12) : « calcul » lit le fichier (PROD allumé depuis 4af4d394) ; « …coupe » : coupé par le banc (copie : tests.l806.luau.avant-xtrue)
	"U1 interrupteurs : Dev allumé ; PROD " .. (if ST == "calcul" then "allumé (valeur du fichier)" elseif ON then "allumé" else "coupé par le banc"))

---------------------------------------------------------------- Guard/UnboxBlind seul
if Blind then
	local attrs = {}
	local fake = { Name = "Fake" }
	function fake:GetAttribute(name)
		return attrs[name]
	end
	local other = { Name = "Other" }
	function other:GetAttribute(_name)
		return nil
	end
	attrs[PROTECTED] = true
	local trot = { phase = "Trot", target = fake }
	local search = { phase = "Go", search = true }
	local plain = { phase = "Go", search = false }
	if ON then
		check(Blind.On() and Blind.Hidden(fake) and not Blind.Hidden(other) and not Blind.Hidden(nil), "U2 allumé : en ouverture = RevealProtected vrai")
		check(Blind.Target(trot, nil, nil) == fake, "U3 suivi (Notice, Trot) d'un joueur en ouverture : à lâcher")
		check(Blind.Target({ phase = "Idle", target = fake }, search, { searchPlayer = fake }) == fake, "U4 recherche en cours de ce joueur : à arrêter")
		check(Blind.Target({ phase = "Trot", target = other }, nil, nil) == nil and Blind.Target({ phase = "Idle" }, plain, { searchPlayer = fake }) == nil,
			"U5 un autre joueur suivi, ou une inspection sans recherche : rien")
		attrs[PROTECTED] = nil
		check(Blind.Target(trot, nil, nil) == nil, "U6 ouverture finie (attribut retiré) : plus rien à lâcher")
	else
		check(not Blind.On() and not Blind.Hidden(fake) and Blind.Target(trot, search, { searchPlayer = fake }) == nil,
			"U2 coupé : rien n'est lâché, même en ouverture (le code d'avant)")
	end
end

---------------------------------------------------------------- vrai GuardService : le vigile de ronde du 1er magasin
local function patrollerOf(store)
	local active = Workspace:FindFirstChild("ActiveGuards")
	local box = store:FindFirstChild("Bounds")
	for _, m in (if active then active:GetChildren() else {}) do
		local r = m:FindFirstChild("HumanoidRootPart")
		if r and m:GetAttribute("GuardPatrol") == true then
			local p = box.CFrame:Inverse() * r.Position
			if math.abs(p.X) <= box.Size.X / 2 + 0.5 and math.abs(p.Z) <= box.Size.Z / 2 + 0.5 then
				return m
			end
		end
	end
	return nil
end
local function own(model, player)
	local id = player.UserId
	local fill, rate, at = model:GetAttribute("WitnessFill_" .. id), model:GetAttribute("WitnessRate_" .. id), model:GetAttribute("WitnessAt_" .. id)
	if type(fill) ~= "number" or type(rate) ~= "number" or type(at) ~= "number" then
		return 0, 0
	end
	return math.clamp(fill + rate * math.max(Workspace:GetServerTimeNow() - at, 0), 0, 1), rate
end

if ST ~= "calcul" then
	advance(3)
	local model = patrollerOf(STORE_A)
	check(model ~= nil, "A0 un vigile de ronde dans le 1er magasin")
	if model then
		local root = model:FindFirstChild("HumanoidRootPart")
		local hum = model:FindFirstChildOfClass("Humanoid")
		local box = STORE_A:FindFirstChild("Bounds")
		local center = box.Position
		local gy = root.Position.Y
		local frozen = CFrame.lookAt(Vector3.new(center.X, gy, center.Z), Vector3.new(center.X, gy, center.Z - 10))
		local freeze = true
		local base0 = BEFORE_FRAME
		BEFORE_FRAME = function(dt)
			base0(dt)
			if freeze and model.Parent then
				root.CFrame = if type(frozen) == "function" then frozen() else frozen
			end
		end
		advance(0.5)
		local P = thief(speedFor(40))
		ensureOpen(P, STORE_A)
		local y = rootOf(P).Position.Y
		local behind = Vector3.new(center.X, y, center.Z + 12)
		place(P, behind, Vector3.new(0, 0, -1))
		advance(IC.NoiseLookTime + 1.5)
		local daySpeed = GuardsCfg.DayPatrol.Speed
		local function noticeRec()
			return Guard._Notices[model]
		end
		local function inspectRec()
			return Guard._Inspections[model]
		end
		local function drain(limit)
			local t = 0
			while t < (limit or 8) and own(model, P) > 0 do
				advance(FRAME)
				t += FRAME
			end
		end
		local G = Vector3.new(center.X, gy, center.Z + 8)
		frozen = CFrame.lookAt(G, G + Vector3.new(0, 0, -1))
		advance(1.2)
		drain()
		check(own(model, P) == 0 and chaserOf(P) == nil, "A1 derrière le vigile : pas vu, pas de poursuite")
		-- Place le joueur et attend le premier contrôle où il est vu ; libère le vigile (sauf `keep`).
		local function seenAt(spot, keep)
			place(P, spot, Vector3.new(0, 0, 1))
			local t0 = now()
			while now() - t0 < 0.6 do
				advance(FRAME)
				local _, rate = own(model, P)
				if rate > 0 then
					if not keep then
						freeze = false
					end
					return now() - t0
				end
			end
			if not keep then
				freeze = false
			end
			return nil
		end
		local function open()
			P:SetAttribute(PROTECTED, true) -- StoreHeistService.setProtected(player, true) : l'ouverture commence
		end
		local function opened()
			P:SetAttribute(PROTECTED, nil) -- objet en main : l'ouverture est finie
		end
		local S = Vector3.new(center.X, y, center.Z - 7)

		------------------------------------------------------------ repéré, il court vers lui, l'ouverture commence
		if BASE == "course" then
			local catches0 = #CATCHES
			local tSeen = seenAt(S)
			local rec = noticeRec()
			check(tSeen ~= nil and rec ~= nil and rec.phase ~= "Idle" and rec.target == P, "K0 vu à 15 studs : repéré, il part vers lui")
			local notices0 = if rec then rec.notices else 0
			open()
			local droppedAt, searchSeen, minDist, risen = nil, false, math.huge, false
			local t0 = now()
			while now() - t0 < 3 do
				advance(FRAME)
				local r = noticeRec()
				if droppedAt == nil and r ~= nil and r.phase == "Idle" then
					droppedAt = now() - t0
				end
				local ins = inspectRec()
				if ins ~= nil and ins.phase ~= "Idle" and ins.search == true then
					searchSeen = true
				end
				local _, rate = own(model, P)
				risen = risen or (rate > 0 and now() - t0 > 0.15) -- la pente du contrôle d'avant l'ouverture ne compte pas
				minDist = math.min(minDist, flat2(root.Position - rootOf(P).Position).Magnitude)
			end
			local r = noticeRec()
			print(string.format("  mesure %s : ouverture 3 s ; lâché %s s après son début, recherche %s, au plus près %.1f studs, marche %.1f, captures %d",
				ST, fmt(droppedAt), tostring(searchSeen), minDist, hum.WalkSpeed, #CATCHES - catches0))
			check(#CATCHES == catches0 and chaserOf(P) == nil and not risen, "K1 pendant l'ouverture : ni capture, ni poursuite, sa jauge ne monte pas")
			if ON then
				check(droppedAt ~= nil and droppedAt <= 0.25, "K2 lâché dès le début de l'ouverture (" .. fmt(droppedAt) .. " s)")
				check(not searchSeen, "K3 aucune recherche à sa place (il ne vient pas l'attendre)")
				check(model:GetAttribute("GuardPatrol") == true and math.abs(hum.WalkSpeed - daySpeed) < 1e-6 and r ~= nil and r.notices == notices0,
					"K4 il reprend sa ronde à la marche (" .. fmt(hum.WalkSpeed) .. ") sans le remarquer de nouveau")
				check(logHas("ouvre un colis, il ne le voit plus et reprend sa ronde (GuardBlindDuringUnbox"), "K5 sortie : une ligne GuardBlindDuringUnbox")
			else
				check(droppedAt == nil or searchSeen, "K2 coupé : pas lâché sur-le-champ, il va à sa dernière place vue (le code d'avant)")
				check(minDist <= 3, "K3 coupé : il vient à côté de lui (au plus près " .. fmt(minDist) .. " studs)")
				check(not logHas("GuardBlindDuringUnbox"), "K4 coupé : aucune ligne GuardBlindDuringUnbox")
			end
			-- L'ouverture finie : repéré de nouveau dans sa lampe, puis attrapé (course de GuardStoreCatch).
			opened()
			drain()
			place(P, behind, Vector3.new(0, 0, -1))
			freeze = true
			frozen = CFrame.lookAt(G, G + Vector3.new(0, 0, -1))
			advance(1.2)
			local r1 = noticeRec()
			local before = if r1 then r1.notices else 0
			local again = seenAt(S)
			local r2 = noticeRec()
			check(again ~= nil and r2 ~= nil and r2.notices > before and r2.target == P, "K6 ouverture finie : il le repère de nouveau dans sa lampe")
			local catches1 = #CATCHES
			local t1 = now()
			while now() - t1 < 3 and #CATCHES == catches1 do
				advance(FRAME)
			end
			check(#CATCHES > catches1 and CATCHES[#CATCHES].player == P, "K7 ouverture finie : il court et l'attrape")
		end

		------------------------------------------------------------ recherche en cours, l'ouverture commence
		if BASE == "recherche" then
			local shelf = make("Part", { Name = "SearchShelf", Anchored = true, CanCollide = true, CanQuery = true,
				Size = Vector3.new(2, 6.7, 13), CFrame = CFrame.new(center.X + 8, 3.35, center.Z - 5.5) }, STORE_A)
			local hide = Vector3.new(center.X + 11.5, y, center.Z - 7)
			local catches0 = #CATCHES
			seenAt(S)
			place(P, hide, Vector3.new(0, 0, 1)) -- caché derrière l'étagère dès qu'il est repéré
			local ins = nil
			local t0 = now()
			while now() - t0 < 2.5 do
				advance(FRAME)
				local i = inspectRec()
				if i and i.phase ~= "Idle" and i.search == true then -- Go, ou Look tout de suite s'il y est déjà
					ins = i
					break
				end
			end
			check(ins ~= nil, "R0 caché derrière l'étagère : il le cherche au dernier endroit vu")
			if ins then
				open()
				local stoppedAt, searchingAt05, again = nil, nil, false
				local t1 = now()
				while now() - t1 < 3 do
					advance(FRAME)
					if stoppedAt == nil and ins.phase == "Idle" then
						stoppedAt = now() - t1
					elseif stoppedAt ~= nil and ins.phase ~= "Idle" then
						again = true
					end
					if searchingAt05 == nil and now() - t1 >= 0.5 then
						searchingAt05 = ins.phase ~= "Idle"
					end
				end
				local st = Guard._StoreRunStates[model]
				print(string.format("  mesure %s : recherche arrêtée %s s après le début de l'ouverture, encore en recherche à 0,5 s : %s, marche %.1f",
					ST, fmt(stoppedAt), tostring(searchingAt05), hum.WalkSpeed))
				check(#CATCHES == catches0 and chaserOf(P) == nil, "R1 pendant l'ouverture : ni capture ni poursuite")
				if ON then
					check(stoppedAt ~= nil and stoppedAt <= 0.25 and not again, "R2 recherche arrêtée dès le début de l'ouverture (" .. fmt(stoppedAt) .. " s), pas reprise")
					check((st == nil or (st.searchPlayer == nil and st.lost == nil)) and math.abs(hum.WalkSpeed - daySpeed) < 1e-6,
						"R3 joueur cherché et « ? » rouge oubliés, il reprend sa ronde à la marche")
					check(logHas("ouvre un colis, il ne le voit plus et reprend sa ronde (GuardBlindDuringUnbox"), "R4 sortie : une ligne GuardBlindDuringUnbox")
				else
					check(searchingAt05 == true, "R2 coupé : il reste à le chercher à sa place (le code d'avant)")
				end
			end
			opened()
			shelf:Destroy()
		end

		------------------------------------------------------------ poursuite déjà lancée : inchangée
		if BASE == "poursuite" then
			place(P, S, Vector3.new(0, 0, 1))
			freeze = false
			local started = Guard.ChaseIntruder(P, STORE_A)
			advance(0.2)
			local chaser = chaserOf(P)
			check(started == true and chaser ~= nil, "P0 poursuite d'intrus lancée (ChaseIntruder)")
			open()
			local catches0 = #CATCHES
			local moved = 0
			local last = if chaser then chaser:FindFirstChild("HumanoidRootPart").Position else Vector3.zero
			local t0 = now()
			while now() - t0 < 2 do
				advance(FRAME)
				if chaser and chaser.Parent then
					local p = chaser:FindFirstChild("HumanoidRootPart").Position
					moved += flat2(p - last).Magnitude
					last = p
				end
			end
			print(string.format("  mesure %s : poursuivant déplacé de %.2f studs pendant 2 s d'ouverture", ST, moved))
			check(chaserOf(P) == chaser and #CATCHES == catches0 and logHas("est dans sa cinématique d'ouverture"),
				"P1 pendant l'ouverture : le poursuivant reste sur lui, figé (vague 62), sans capture")
			check(moved < 1.5, "P2 figé : il ne bouge plus (" .. fmt(moved) .. " studs en 2 s)")
			check(not logHas("GuardBlindDuringUnbox"), "P3 rien de L-806 sur une poursuite déjà lancée")
			opened()
			advance(0.5)
			check(logHas("de cinématique"), "P4 ouverture finie : il reprend (la règle d'avant)")
		end
	end
end

print(string.format("%d vérification(s), %d échec(s)", CHECKS, FAILS))
