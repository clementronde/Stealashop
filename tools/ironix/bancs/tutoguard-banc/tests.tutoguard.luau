	---------------------------------------------------------------- tutoguard (Cantin 14/12, Features.TutorialGuardNoCatch)
	-- Collé comme tests.safeline.luau : après les tests du banc close (et lisse de vigile0812), dans le bloc `do` de la tête
	-- d'a443 (chase416, finish416, speedCarry, View, MOMENTUM…). Vrai GuardService, réseau simulé (ping 67 ms), magasins en
	-- zone 1. Cantin : « pour le tuto, il faudrait que le vigile n'attrape jamais le joueur […] il lui reste tout le temps à
	-- la même distance […] seulement pour le tuto et pas pour la zone 1 ».
	--   « tuto »      : interrupteur allumé (copie de src). Joueur en tuto (TutorialStep 3), plus lent puis plus rapide que le
	--                   vigile : jamais attrapé, distance tenue en course et à l'arrêt ; joueur hors tuto (TutorialStep 0,
	--                   ancien joueur) en zone 1 : attrapé comme avant.
	--   « tutocoupe » : coupé (le fichier) : joueur en tuto attrapé, comme avant.
	-- Attendus en littéraux (10 studs ± marge, 4 studs de capture), jamais recalculés avec Guard/TutoHold.Speed.
	if CBASE == "tuto" or CBASE == "tutocoupe" then
		local ON = CBASE == "tuto"
		local Hold = GS._TutoHold
		local GuardsCfg = sharedModule("Config/Guards")
		section(`{S} : vigile qui n'attrape jamais un joueur en tuto ({if ON then "allumé" else "coupé"})`)
		check(FeaturesCfg.TutorialGuardNoCatchDev == true, "T0 Features : TutorialGuardNoCatchDev allumé (DEV)")
		check(FeaturesCfg.TutorialGuardNoCatch == ON, "T0b Features : TutorialGuardNoCatch " .. tostring(ON) .. " ici (copie de src)")
		check(Hold ~= nil and type(Hold.Speed) == "function" and type(Hold.Applies) == "function",
			"T0c Guard/TutoHold chargé par GuardService (régression : module absent, le tuto attrapé)")
		local cfg = GuardsCfg.TutorialHold
		check(type(cfg) == "table" and cfg.Distance == 10, "T0d Config/Guards.TutorialHold.Distance = 10")
		local live = if Hold then Hold.Config() else nil
		check(live ~= nil and live.Distance == 10 and live.ReturnGain == 1.5 and live.ReturnSurplusFactor == 2.5,
			"T0e Guard/TutoHold.Config : Distance 10, retour de la poursuite V3 (ReturnGain 1,5, ReturnSurplusFactor 2,5)")
		check(type(GS._TutoHoldOn) == "function" and type(GS._TutoHoldStep) == "function", "T0f GuardService._TutoHoldOn et _TutoHoldStep présents")

		-- Calcul pur, attendus à la main (cfg du banc, pas celle du jeu : la formule seule).
		if Hold then
			local c = { Distance = 10, ReturnGain = 1.5, ReturnSurplusFactor = 2.5 }
			check(near(Hold.Speed(c, 12, 16, 10, 16), 16), "T1 à 10 studs, joueur qui fuit à 16 : 16 (l'écart ne bouge pas)")
			check(near(Hold.Speed(c, 12, 16, 20, 16), 31), "T1b à 20 studs : 16 + 1,5 × 10 = 31")
			check(near(Hold.Speed(c, 12, 16, 60, 16), 56), "T1c à 60 studs : plafond 3,5 × 16 = 56")
			check(near(Hold.Speed(c, 80, 16, 60, 16), 80), "T1d vigile plus rapide (80) : plafond 80")
			check(near(Hold.Speed(c, 12, 16, 8, 16), 13), "T1e à 8 studs : 16 − 1,5 × 2 = 13 (le joueur reprend de l'avance)")
			check(near(Hold.Speed(c, 12, 16, 3, 16), 5.5), "T1f à 3 studs : 5,5")
			check(near(Hold.Speed(c, 12, 16, 4, 0), 0), "T1g joueur arrêté à 4 studs : 0, il ne s'approche plus")
			check(near(Hold.Speed(c, 12, 16, 10, -16), 0), "T1h joueur qui revient vers lui : 0")
			check(near(Hold.Speed(c, 12, 16, 12, 40), 19), "T1i vitesse reçue au-delà de sa marche bornée à 16 : 16 + 3 = 19")
			check(near(Hold.Speed(c, 12, 16, 0 / 0, 16), 16), "T1j écart invalide : comme à la distance")
			check(near(Hold.Speed(c, 12, 0, 30, 0), 12), "T1k joueur immobilisé (marche 0) loin : sa vitesse de poursuite, 12")
			-- Qui est concerné.
			local P = thief(speedCarry(20))
			P:SetAttribute("TutorialStep", 3)
			check(Hold.Applies("Day", P) == ON and Hold.Applies("Night", P) == ON, "T2 vigile de jour et de nuit : règle du tuto " .. tostring(ON))
			check(not Hold.Applies("Driver", P), "T2b policier et conducteur du camion : jamais")
			P:SetAttribute("TutorialStep", 0)
			check(not Hold.Applies("Day", P), "T2c TutorialStep 0 (tuto fini, ancien joueur) : non")
			P:SetAttribute("TutorialStep", nil)
			check(not Hold.Applies("Day", P), "T2d sans TutorialStep : non")
			check(not Hold.Applies("Day", nil), "T2e sans joueur : non")
			endChase(P)
		end

		local baseThief = thief
		local STEP = nil
		thief = function(speed)
			local P = baseThief(speed)
			if STEP ~= nil then
				P:SetAttribute("TutorialStep", STEP)
			end
			return P
		end
		local BASE = ZonesList[1].GuardSpeed -- vitesse de poursuite du vigile de la zone 1 dans ce banc (studs/s)

		-- Course tout droit, arrêt à STOP s, relevé jusqu'à SECONDS s : captures, écart serveur (copie reçue − vigile),
		-- distance vue par le joueur, déplacement du vigile pendant l'arrêt.
		local STOP, SECONDS = 10, 16
		local function run(step, marche, label, back)
			STEP = step
			local stopped = false
			local rec = chase416({ speed = speedCarry(marche), L = PING60, seconds = SECONDS, frame = function(t, r)
				MOMENTUM = 700
				if not stopped and t >= STOP then
					stopped = true
					if back then
						walk(r.P, Vector3.new(-4000, 3, 0)) -- demi-tour : il court droit sur le vigile, puis le dépasse
					else
						stop(r.P)
					end
				end
			end })
			STEP = nil
			check(rec ~= nil and rec.model ~= nil, label .. " : braquage, vigile apparu")
			if rec == nil or rec.model == nil then
				return nil
			end
			local m = { caught = rec.caughtT ~= nil, minSeen = math.huge, minServer = math.huge, seenLo = math.huge, seenHi = -math.huge }
			local runLo, runHi, stopLo, stopHi = math.huge, -math.huge, math.huge, -math.huge
			local guardAtStop, guardEnd = nil, nil
			for _, s in rec.samples do
				local t = s.t - rec.startT
				m.minSeen = math.min(m.minSeen, s.seen)
				m.minServer = math.min(m.minServer, s.server)
				if t >= STOP - 3 and t < STOP then
					runLo, runHi = math.min(runLo, s.server), math.max(runHi, s.server)
					m.seenLo, m.seenHi = math.min(m.seenLo, s.seen), math.max(m.seenHi, s.seen)
				end
				if t >= STOP + 2 then
					stopLo, stopHi = math.min(stopLo, s.seen), math.max(stopHi, s.seen)
					guardAtStop = guardAtStop or s.guard
					guardEnd = s.guard
				end
			end
			m.runLo, m.runHi, m.stopLo, m.stopHi = runLo, runHi, stopLo, stopHi
			m.stopMoved = if guardAtStop and guardEnd then horizontal(guardAtStop, guardEnd) else -1
			print(string.format("  mesure %s %s : marche %.1f (vigile %.1f), %s, écart serveur en course %.1f à %.1f (vu %.1f à %.1f), vu %s %.1f à %.1f, plus près vu %.1f (serveur %.1f), vigile déplacé de %.2f studs ensuite",
				S, label, marche, BASE, if m.caught then string.format("attrapé à %.1f s", rec.caughtT - rec.startT) else "jamais attrapé",
				runLo, runHi, m.seenLo, m.seenHi, if back then "après le demi-tour" else "à l'arrêt", stopLo, stopHi, m.minSeen, m.minServer, m.stopMoved))
			finish416(rec)
			return m
		end

		if ON then
			-- Joueur en tuto plus lent que le vigile : il le rejoint à sa vitesse, puis tient la distance.
			local slow = run(3, BASE * 0.8, "tuto, plus lent que le vigile")
			if slow then
				check(not slow.caught, "T3 joueur en tuto plus lent que le vigile : jamais attrapé en 16 s, arrêt de 6 s compris (régression : capture au contact)")
				check(slow.runLo >= 8 and slow.runHi <= 12.5, "T3b en course : écart tenu entre 8 et 12,5 studs (" .. fmt(slow.runLo) .. " à " .. fmt(slow.runHi) .. ")")
				check(slow.stopLo >= 7 and slow.stopHi <= 13, "T3c à l'arrêt : le joueur le voit entre 7 et 13 studs (" .. fmt(slow.stopLo) .. " à " .. fmt(slow.stopHi) .. ")")
				check(slow.minSeen > 6, "T3d jamais au contact ni à le pousser : jamais vu à moins de 6 studs (" .. fmt(slow.minSeen) .. ")")
				check(slow.stopMoved >= 0 and slow.stopMoved < 1, "T3e à l'arrêt il ne s'approche plus (" .. fmt(slow.stopMoved) .. " studs en 4 s)")
			end
			-- Joueur en tuto plus rapide que le vigile (comme le vigile lent du tuto) : il le rejoint quand même (retour de la poursuite V3).
			local fast = run(3, BASE * 1.15, "tuto, plus rapide que le vigile")
			if fast then
				check(not fast.caught, "T4 joueur en tuto plus rapide : jamais attrapé")
				check(fast.runLo >= 8 and fast.runHi <= 12.5, "T4b il le rejoint (retour de la poursuite V3) et tient l'écart entre 8 et 12,5 studs (" .. fmt(fast.runLo) .. " à " .. fmt(fast.runHi) .. ")")
				check(fast.minSeen > 6, "T4c jamais vu à moins de 6 studs (" .. fmt(fast.minSeen) .. ")")
			end
			-- Demi-tour : le joueur en tuto revient droit sur le vigile et le croise : toujours pas attrapé (croisement refusé).
			local turn = run(3, BASE * 0.8, "tuto, demi-tour vers le vigile", true)
			if turn then
				check(not turn.caught, "T4d demi-tour vers le vigile : jamais attrapé, ni au croisement (régression : capture « croisé » ou « à l'arrêt »)")
			end
			-- Zone 1, joueur hors tuto (TutorialStep 0 : tuto fini, ancien joueur), même course : attrapé comme avant.
			local other = run(0, BASE * 0.8, "hors tuto (TutorialStep 0), zone 1")
			if other then
				check(other.caught, "T5 joueur hors tuto en zone 1 : attrapé, comme avant (régression : règle du tuto pour tout le monde)")
				check(other.minSeen < 4, "T5b il est venu au contact (" .. fmt(other.minSeen) .. " studs)")
			end
		else
			-- Coupé : le joueur en tuto est attrapé comme avant.
			local tutoOff = run(3, BASE * 0.8, "tuto, interrupteur coupé")
			if tutoOff then
				check(tutoOff.caught, "T6 coupé : joueur en tuto attrapé, comme avant")
			end
		end
		thief = baseThief
	end
