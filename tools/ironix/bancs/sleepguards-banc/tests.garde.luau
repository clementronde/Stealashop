-- Banc sleepguards, partie vigiles (13/12, boost Robux Sleeping Guards, Guard/Sleep) : collé après les aides de
-- tests.a249.luau et tests.luau d'a193 (harnais d'a518 et L-602, l602-banc/assemble.sh). Vrai GuardService, vrai Guard/Sleep.
-- Le sommeil est lancé ici par Guard/Sleep.Start (le reçu Robux est testé par la partie monétisation, tests.mon.luau).
--   garde        poursuite en cours, sommeil : poursuite finie, vigile arrêté sur place 60 s, voleur arrêté jamais attrapé,
--                rachat à 30 s restantes : fin remise à 60 s du rachat (Cantin 13/12, sans recharge) ; nouveau vol : aucun
--                vigile, aucun policier ; réveil 60 s après le rachat, il repart (marche) sans reprendre la poursuite
--   gardeoff     même déroulé sans sommeil (mesure « avant ») : voleur arrêté attrapé, vigile pour le 2e vol
--   garderonde   vigile de ronde (Features.GuardDayPatrol allumé par run.sh) : figé 60 s, puis il reprend sa ronde
--   gardecatch   achat pendant une capture : au réveil il rentre et reprend sa ronde (relecture du 13/12)
-- Attendus écrits en littéraux (60 s, rachat à 30 s, distances), jamais recalculés par Guard/Sleep.
-- Revue pr-test-analyzer : chaque contrôle dit la régression qu'il attrape.
local SG = A193_SCENARIO
local ON_SG = SG == "garde" or SG == "garderonde"
local Sleep = Guard._Sleep
section(`sleepguards {SG}`)
check(Sleep ~= nil and type(Sleep.Hold) == "function", "G0 Guard/Sleep chargé par GuardService (régression : module absent, rien ne dort)")
check(Sleep ~= nil and Sleep.Config ~= nil and Sleep.Config.Duration == 60 and (Sleep.Config.Cooldown or 0) == 0 and Sleep.Config.CooldownAttribute == nil,
	"G0 Config/Boosts.SleepGuards : 60 s de sommeil, aucune recharge")
check(Sleep ~= nil and Sleep.Affects({ kind = "Day" }) and Sleep.Affects({ kind = "Night" })
	and Sleep.Affects({ kind = "Driver", driver = { Police = true } })
	and not Sleep.Affects({ kind = "Driver", driver = { SendHome = function() end } }),
	"G0 concernés : vigile de jour, de nuit, policier ; pas le conducteur du camion")
check(Sleep ~= nil and not Sleep.Asleep() and not Sleep.Blocks(),
	"G0 au départ : personne ne dort (régression : vigiles endormis sans achat)")
check(Sleep ~= nil and Sleep.Bound() == true, "G0 lié par GuardService.Start (sinon le reçu est refusé)")

local function displacement(model, seconds)
	local root = model:FindFirstChild("HumanoidRootPart")
	local from = root.Position
	local maxD = 0
	local t0 = now()
	while now() - t0 < seconds and model.Parent ~= nil do
		advance(FRAME)
		maxD = math.max(maxD, horizontal(root.Position, from))
	end
	return maxD, horizontal(root.Position, from)
end

if SG == "garde" or SG == "gardeoff" then
	local P, model = start249(speedFor(30))
	check(model ~= nil, "G1 braquage, un vigile poursuit le voleur")
	if model then
		local home = model:FindFirstChild("HumanoidRootPart").Position
		advance(3)
		check(Guard.IsChased(P), "G2 poursuite en cours avant l'achat")
		local away = horizontal(model:FindFirstChild("HumanoidRootPart").Position, home)
		check(away > 20, "G2b le vigile est sorti loin de sa réserve (" .. fmt(away) .. " studs)")
		local catches0 = #CATCHES
		local startedAt = now()
		if ON_SG then
			local ok, detail = Sleep.Start()
			check(ok == true, "G3 Start accepté (" .. tostring(detail) .. ")")
			local endsAt = Workspace:GetAttribute("GuardsSleepEndsAt")
			local serverNow = Workspace:GetServerTimeNow()
			check(type(endsAt) == "number" and math.abs(endsAt - serverNow - 60) < 0.1, "G4 GuardsSleepEndsAt = heure serveur + 60 s (" .. fmt(endsAt and endsAt - serverNow) .. ")")
			check(Workspace:GetAttribute("SleepCooldownEndsAt") == nil, "G5 aucune recharge posée (SleepCooldownEndsAt absent : bouton du HUD cliquable)")
			advance(2 * FRAME)
			check(not Guard.IsChased(P) and chaserOf(P) == nil, "G6 poursuite finie dès l'image suivante (régression : poursuite qui continue)")
			check(Carry.IsCarrying(P), "G7 le voleur garde son objet")
		end
		-- Le voleur s'arrête dans la rue : un vigile éveillé le rattrape et l'attrape en quelques secondes (gardeoff).
		stop(P)
		local maxD, endD = displacement(model, 30)
		print(string.format("  mesure %s : vigile déplacé de %.2f studs au plus en 30 s (%.2f à la fin), captures %d", SG, maxD, endD, #CATCHES - catches0))
		if ON_SG then
			check(#CATCHES == catches0, "G8 voleur arrêté 30 s : jamais attrapé (régression : capture pendant le sommeil)")
			check(maxD < 1.5, "G9 vigile resté sur place (" .. fmt(maxD) .. " studs ; régression : il marche ou rentre endormi)")
			check(Carry.IsCarrying(P), "G10 le voleur porte toujours l'objet")
			-- Rachat à 30 s restantes (Cantin 13/12 : aucune recharge, la fin repart à 60 s du rachat, sans cumul).
			while now() - startedAt < 30 do
				advance(FRAME)
			end
			local rebuyAt = now()
			local serverRebuy = Workspace:GetServerTimeNow()
			local ok2, detail2 = Sleep.Start()
			check(ok2 == true, "G15 rachat pendant le sommeil : accepté (" .. tostring(detail2) .. ")")
			local endsAt2 = Workspace:GetAttribute("GuardsSleepEndsAt")
			check(type(endsAt2) == "number" and math.abs(endsAt2 - serverRebuy - 60) < 0.1,
				"G15b fin remise à 60 s du rachat (" .. fmt(endsAt2 and endsAt2 - serverRebuy) .. " ; pas 90, pas 30)")
			check(Workspace:GetAttribute("SleepCooldownEndsAt") == nil, "G15c aucune recharge posée")
			-- Un 2e voleur braque l'autre magasin pendant le sommeil : aucun vigile ne sort.
			local P2, model2 = start249(speedFor(30))
			check(model2 == nil and not Guard.IsChased(P2), "G11 vol pendant le sommeil : aucun vigile ne sort (régression : spawnGuard non bloqué)")
			check(Carry.IsCarrying(P2), "G12 le 2e voleur porte son objet (le vol lui-même marche)")
			-- Un policier demandé pendant le sommeil (WitnessService : Police = true) est refusé avant sa création : la sonde note
			-- chaque champ lu en dehors de Target et Police (spawnDriver lirait Template, Spawn…).
			local probeRead = {}
			local function probe()
				return setmetatable({ Target = P2, Police = true }, {
					__index = function(_, k)
						probeRead[k] = true
						return nil
					end,
				})
			end
			local police = Guard.StartDriverChase(probe())
			local readNames = {}
			for k in probeRead do
				table.insert(readNames, tostring(k))
			end
			check(police == nil and #readNames == 0, "G13 policier demandé pendant le sommeil : refusé avant sa création (champs lus : " .. table.concat(readNames, ", ") .. ")")
			check(Guard.IsAsleep() == true, "G13b GuardService.IsAsleep vrai (le témoin garde son appel)")
			check(Sleep.Blocks() and Sleep.Asleep(), "G14 toujours endormis à " .. fmt(now() - startedAt) .. " s")
			-- 61 s après le 1er achat : sans rachat ils seraient réveillés ; ici toujours endormis, le vigile toujours sur place.
			local rootG = model:FindFirstChild("HumanoidRootPart")
			local frozenAt = rootG.Position
			while now() - startedAt < 61 do
				advance(FRAME)
			end
			check(Sleep.Asleep(), "G16 encore endormis 61 s après le 1er achat (rachat à 30 s)")
			check(model.Parent ~= nil and horizontal(rootG.Position, frozenAt) < 1.5, "G16b vigile toujours figé à 61 s")
			while now() - rebuyAt < 59 do
				advance(FRAME)
			end
			check(Sleep.Asleep(), "G16c encore endormis 59 s après le rachat")
			while now() - rebuyAt < 61 do
				advance(FRAME)
			end
			check(not Sleep.Asleep() and not Sleep.Blocks(), "G17 réveillés 61 s après le rachat")
			check(Guard.IsAsleep() == false, "G17b GuardService.IsAsleep faux au réveil")
			-- Témoin de la sonde : réveillés, la même demande va jusqu'à la création du policier (elle lit le reste de la poursuite).
			table.clear(probeRead)
			Guard.StartDriverChase(probe())
			check(next(probeRead) ~= nil, "G17c réveillés : la demande de policier n'est plus refusée d'office (la sonde voit la création)")
			check(model.Parent ~= nil, "G18a toujours en jeu au réveil (loin de sa réserve, il n'a pas pu rentrer en dormant)")
			if model.Parent ~= nil then
				local moved = displacement(model, 6)
				print(string.format("  mesure %s : après le réveil, vigile déplacé de %.2f studs en 6 s", SG, moved))
				check(moved > 3, "G18 réveillé, il repart vers son magasin (" .. fmt(moved) .. " studs en 6 s ; régression : figé pour de bon)")
			end
			check(not Guard.IsChased(P), "G19 il ne reprend pas la poursuite du voleur arrêté (sommeil = poursuite abandonnée)")
			check(#CATCHES == catches0, "G20 aucune capture jusque-là")
			local ok3 = Sleep.Start()
			check(ok3 == true and Sleep.Asleep(), "G24 nouvel achat après le réveil : accepté")
		else
			check(#CATCHES > catches0, "G8 sans sommeil : voleur arrêté attrapé (mesure « avant »)")
			check(not Sleep.Asleep(), "G9 personne ne dort")
			advance(10)
			local P2, model2 = start249(speedFor(30))
			check(model2 ~= nil, "G11 sans sommeil : un vigile sort pour le 2e vol (mesure « avant »)")
		end
	end
end

if SG == "gardecatch" then
	-- Relecture du 13/12 : achat pendant la capture (état Catch) : au réveil, il ne suit pas l'objet tombé ni ne repart pour
	-- qui le ramasse ; il rentre et reprend sa ronde (Features.GuardDayPatrol allumé par run.sh : c'est le vigile de ronde
	-- du 1er magasin qui part).
	advance(3)
	local P, model = start249(speedFor(30))
	check(model ~= nil, "C1 braquage du 1er magasin, un vigile poursuit le voleur")
	if model then
		local root = model:FindFirstChild("HumanoidRootPart")
		local center = STORE_A:FindFirstChild("Bounds").Position
		advance(3)
		local payload = Carry.GetPayload(P)
		stop(P)
		local rec = follow249(P, model, 14)
		check(rec.caught ~= nil, "C2 voleur arrêté : attrapé (le vigile est en Catch)")
		if rec.caught then
			local startedAt = now()
			check(Sleep.Start() == true, "C3 achat pendant la capture")
			local catchSpot = root.Position
			local homeAtSleep = horizontal(catchSpot, center)
			-- Un 2e joueur ramasse l'objet tombé pendant le sommeil (dans la rue), 1 s après l'achat : sans le correctif, le vigile
			-- lié, resté en Catch, repartirait pour lui à la fin de Catch (retargetLinked).
			advance(1)
			local dropId = if payload then Carry.DropIdOf(payload) else nil
			check(dropId ~= nil, "C5b l'objet est tombé au sol à la capture")
			local P2 = nil
			if dropId then
				local _, dropAt = Carry.GetDrop(dropId)
				P2 = thief(speedFor(30))
				rootOf(P2).CFrame = CFrame.new((dropAt or catchSpot) + Vector3.new(2, 0, 0))
				advance(0.5)
				check(Carry.PickUpDrop(P2, dropId) == true and Carry.IsCarrying(P2), "C5c un 2e joueur ramasse l'objet pendant le sommeil")
				stop(P2)
				advance(1)
				check(not Guard.IsChased(P2), "C5d endormi : personne ne part pour lui")
			end
			local maxD = displacement(model, 20)
			check(maxD < 1.5, "C4 endormi juste après la capture : il ne bouge plus (" .. fmt(maxD) .. " studs)")
			check(not Guard.IsChased(P), "C5 personne n'est poursuivi")
			while now() - startedAt < 61 do
				advance(FRAME)
			end
			check(not Sleep.Asleep(), "C6 réveillés à 61 s")
			local chased = false
			local t0 = now()
			while now() - t0 < 8 and model.Parent ~= nil do
				advance(FRAME)
				chased = chased or chaserOf(P) == model
				chased = chased or (P2 ~= nil and chaserOf(P2) == model)
			end
			local homeNow = horizontal(root.Position, center)
			print(string.format("  mesure %s : à la capture %.1f studs du magasin, 8 s après le réveil %.1f (déplacé de %.1f depuis la capture)",
				SG, homeAtSleep, homeNow, horizontal(root.Position, catchSpot)))
			check(not chased, "C7 au réveil, il ne repart après personne")
			check(homeNow < homeAtSleep - 10, "C8 au réveil, il rentre vers son magasin (" .. fmt(homeAtSleep) .. " → " .. fmt(homeNow) .. " studs ; régression : il garde l'objet tombé)")
			-- Ronde du magasin reprise : lui, revenu à temps, ou, retour de plus de 20 s (règle d'avant : « retour trop long »,
			-- il s'efface), le vigile de ronde reposé dans le magasin.
			local box = STORE_A:FindFirstChild("Bounds")
			local function patrolInStore(): boolean
				local active = Workspace:FindFirstChild("ActiveGuards")
				for _, m in (if active then active:GetChildren() else {}) do
					local r = m:FindFirstChild("HumanoidRootPart")
					if r and m:GetAttribute("GuardPatrol") == true then
						local p = box.CFrame:Inverse() * r.Position
						if math.abs(p.X) <= box.Size.X / 2 + 0.5 and math.abs(p.Z) <= box.Size.Z / 2 + 0.5 then
							return true
						end
					end
				end
				return false
			end
			local back = nil
			t0 = now()
			while now() - t0 < 40 do
				advance(FRAME)
				chased = chased or (model.Parent ~= nil and chaserOf(P) == model)
				chased = chased or (P2 ~= nil and model.Parent ~= nil and chaserOf(P2) == model)
				if patrolInStore() then
					back = now() - t0
					break
				end
			end
			print(string.format("  mesure %s : ronde du magasin reprise %s s plus tard, vigile %s", SG, fmt(back), if model.Parent then "rentré" else "effacé (retour trop long)"))
			check(back ~= nil, "C9 la ronde du magasin reprend (" .. fmt(back) .. " s après)")
			check(not chased, "C10 jusque-là, il n'est reparti après personne")
		end
	end
end

if SG == "garderonde" then
	local function patroller(store)
		local active = Workspace:FindFirstChild("ActiveGuards")
		local box = store:FindFirstChild("Bounds")
		for _, m in (if active then active:GetChildren() else {}) do
			local root = m:FindFirstChild("HumanoidRootPart")
			if root and m:GetAttribute("GuardPatrol") == true then
				local p = box.CFrame:Inverse() * root.Position
				if math.abs(p.X) <= box.Size.X / 2 + 0.5 and math.abs(p.Z) <= box.Size.Z / 2 + 0.5 then
					return m
				end
			end
		end
		return nil
	end
	advance(3)
	local model = patroller(STORE_A)
	check(model ~= nil, "R1 un vigile de ronde dans le 1er magasin")
	if model then
		local walked = displacement(model, 4)
		check(walked > 2, "R2 avant l'achat, il marche (" .. fmt(walked) .. " studs en 4 s)")
		local startedAt = now()
		check(Sleep.Start() == true, "R3 Start accepté")
		local maxD = displacement(model, 20)
		print(string.format("  mesure %s : vigile de ronde déplacé de %.2f studs au plus en 20 s de sommeil", SG, maxD))
		check(maxD < 1.5, "R4 endormi : il ne bouge plus (" .. fmt(maxD) .. " studs ; régression : ronde qui continue)")
		check(model:GetAttribute("GuardPatrol") == true, "R5 toujours vigile de ronde (rien n'a été défait)")
		-- Un voleur braque son magasin pendant le sommeil : le vigile de ronde ne part pas (_WakePatroller derrière le blocage).
		local root = model:FindFirstChild("HumanoidRootPart")
		local before = root.Position
		local P, chaser = start249(speedFor(30))
		check(chaser == nil and not Guard.IsChased(P), "R5b vol pendant le sommeil : personne ne part, vigile de ronde compris")
		check(horizontal(root.Position, before) < 1.5 and model:GetAttribute("GuardPatrol") == true, "R5c le vigile de ronde n'a pas bougé")
		check(now() - startedAt < 58, "R5d tout ça pendant le sommeil (" .. fmt(now() - startedAt) .. " s)")
		while now() - startedAt < 61 do
			advance(FRAME)
		end
		local moved = displacement(model, 8)
		print(string.format("  mesure %s : après le réveil, %.2f studs en 8 s", SG, moved))
		check(moved > 2, "R6 réveillé : il reprend sa ronde (" .. fmt(moved) .. " studs en 8 s ; régression : figé pour de bon)")
		check(model.Parent ~= nil and model:GetAttribute("GuardPatrol") == true, "R7 toujours en ronde dans son magasin")
	end
end

print(string.format("%d vérification(s), %d échec(s)", CHECKS, FAILS))
