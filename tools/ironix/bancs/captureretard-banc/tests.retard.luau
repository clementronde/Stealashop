	---------------------------------------------------------------- captureretard (N10, Cantin 21/12)
	-- Collé après les aides de close-banc (duel, stopDrive, backDrive, circleDrive, curveDrive). Une poursuite par geste,
	-- vitesses de marche réelles des zones ; l'écran du joueur est la vérité : distance entre sa vraie place et l'image du
	-- vigile que son client affiche. Deux juges sur la même course :
	--   jeu    la vraie capture de GuardService (retour en arrière borné, déjà dans le jeu) ;
	--   naïf   ce que ferait un serveur sans retour en arrière : vrai vigile à REACH studs de la position reçue.
	-- Capture injuste : quand la capture arrive chez le joueur, il n'a pas encore vu le vigile à SEEN studs ou moins.
	-- Fuite injuste : l'image l'a touché (REACH studs) et aucune capture n'arrive dans WAIT s.
	local SEEN, WAIT = 5, 0.6
	local SIM = string.split(S, "_") -- retard_<aller simple en images>_<erreur de tampon en images>_<zone>
	local LF, ERR = tonumber(SIM[2]) or 2, tonumber(SIM[3]) or 0
	local ZONE = tonumber(SIM[4]) or 1
	local ONE = LF / 60
	UP += ERR / 60 -- tampon montant réel différent de celui que suppose BaseSeconds
	local total = { runs = 0, jeuC = 0, jeuInj = 0, jeuFuite = 0, naifC = 0, naifInj = 0, naifFuite = 0, touches = 0, worst = 0, waitSum = 0, waitN = 0, waitMax = 0, naifWorst = 0 }
	local GESTES = {
		{ name = "arrêt", drive = stopDrive },
		{ name = "demi-tour", drive = function() return backDrive(0) end },
		{ name = "cercle", drive = function(w) return circleDrive(math.max(9, w / 6), 1) end },
		{ name = "quart de tour", drive = function(w) return curveDrive(math.max(12, w * 0.4), math.pi / 2, 1) end },
		{ name = "large esquive", drive = function() return backDrive(24) end },
	}
	local function at(trace, t)
		for _, s in trace do
			if s.t >= t - 1e-6 then
				return s
			end
		end
		return trace[#trace]
	end
	for z = ZONE, ZONE do
		local w = SPEEDS[z].walk
		for _, g in GESTES do
			local trace = {}
			local rec = duel({
				walk = w, L = ONE, seconds = 8, drive = g.drive(w),
				startWhen = function(r, t)
					PING[r.P] = 2 * ONE -- Player:GetNetworkPing() : aller-retour (doc Roblox, T-116)
					return t >= 5
				end,
				each = function(r, me)
					local groot, sroot = r.model:FindFirstChild("HumanoidRootPart"), rootOf(r.P)
					if groot and sroot and r.image then
						table.insert(trace, { t = now(), img = horizontal(me, r.image), srv = horizontal(groot.Position, sroot.Position), caught = r.caught0 ~= nil })
					end
				end,
			})
			local label = string.format("zone %d (%.0f studs/s), %s", z, w, g.name)
			check(rec ~= nil and rec.moveT ~= nil and #trace > 0, label .. " : poursuite et geste joués")
			if rec and rec.moveT and #trace > 0 then
				total.runs += 1
				local touchT, naifT, jeuT = nil, nil, nil
				for _, s in trace do
					if touchT == nil and s.img <= REACH then touchT = s.t end
					if naifT == nil and s.srv <= REACH and not s.caught then naifT = s.t end
					if jeuT == nil and s.caught then jeuT = s.t end
				end
				local function judge(t, prefix)
					local seen = nil
					local closest = math.huge -- au plus près de l'image vue avant l'arrivée de la capture
					if t then
						seen = at(trace, t + ONE).img
						total[prefix .. "C"] += 1
						for _, s in trace do
							if s.t <= t + ONE + 1e-6 then closest = math.min(closest, s.img) end
						end
						if closest > SEEN then total[prefix .. "Inj"] += 1 end
					end
					return if t then closest else nil, seen
				end
				local sj = judge(jeuT, "jeu")
				local sn = judge(naifT, "naif")
				if sj then total.worst = math.max(total.worst, sj) end
				if sn then total.naifWorst = math.max(total.naifWorst, sn) end
				if touchT then
					total.touches += 1
					if jeuT == nil or jeuT + ONE - touchT > WAIT then total.jeuFuite += 1 end
					if naifT == nil or naifT + ONE - touchT > WAIT then total.naifFuite += 1 end
					if jeuT then
						local d = math.max(jeuT + ONE - touchT, 0)
						total.waitSum += d
						total.waitN += 1
						total.waitMax = math.max(total.waitMax, d)
					end
				end
				print(string.format("  mesure %s : image au contact %s ; jeu : capture %s, vigile déjà vu à %s studs ; naïf : %s, vu à %s", label,
					if touchT then string.format("%.2f s", touchT - rec.moveT) else "jamais",
					if jeuT then string.format("%.2f s", jeuT - rec.moveT) else "aucune", fmt(sj),
					if naifT then string.format("%.2f s", naifT - rec.moveT) else "aucune", fmt(sn)))
			end
			finish416(rec)
		end
	end
	print(string.format("BILAN zone %d, aller-retour %d ms, erreur de tampon %+d ms : %d courses, image au contact %d fois | jeu : %d captures, %d injustes (pire %.1f studs), %d fuites injustes, attente moyenne après contact %.0f ms (max %.0f) | naïf : %d captures, %d injustes (pire %.1f studs), %d fuites injustes",
		ZONE, LF * 2000 / 60, ERR * 1000 / 60, total.runs, total.touches, total.jeuC, total.jeuInj, total.worst, total.jeuFuite,
		if total.waitN > 0 then total.waitSum / total.waitN * 1000 else 0, total.waitMax * 1000, total.naifC, total.naifInj, total.naifWorst, total.naifFuite))
	print(string.format("CHIFFRES %d %d %d %d %d %.1f %d %.0f %.0f %d %d %.1f %d", LF, ERR, total.touches, total.jeuC, total.jeuInj, total.worst, total.jeuFuite,
		total.waitSum * 1000, total.waitMax * 1000, total.naifC, total.naifInj, total.naifWorst, total.naifFuite))
	check(total.runs == #GESTES, "R0 toutes les courses jouées")
	if ERR == 0 then
		check(total.jeuC >= 2, "R1 le jeu attrape (au moins arrêt et demi-tour) : " .. total.jeuC)
		if LF <= 4 then
			check(total.jeuInj == 0, "R2 aucune capture injuste vue par le joueur : " .. total.jeuInj)
		else
			-- Limite connue (21/12) à 267 ms : cercle serré à plus de 80 studs/s, le fantôme rejoué par le serveur (Guard/Close)
			-- s'écarte de quelques studs de celui du client ; jamais plus de 10 studs.
			check(total.jeuInj <= 1 and total.worst <= 10, string.format("R2b à 267 ms : au plus une capture limite, vigile vu à 10 studs au plus (%d, %.1f)", total.jeuInj, total.worst))
		end
		check(total.jeuFuite == 0, "R3 aucune fuite injuste : " .. total.jeuFuite)
	end
