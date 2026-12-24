-- Interrupteur allumé. Attendus écrits à la main ; hors zone = horsZone (scene.luau), jamais la fonction du jeu.
local vec = Vector3.new
do
	local f = SOURCES["shared/Config/Features.luau"]
	check(string.find(f, "\tTreadmillMoveExit = false,", 1, true) ~= nil and string.find(f, "\tTreadmillMoveExitDev = false,", 1, true) ~= nil, "TreadmillMoveExit : éteint partout (Cantin 24/12 : « tu le remets comme avant »)")
end
-- SECTIONS (run.sh, mutants) : ne jouer que ces parties.
local function section(n) return SECTIONS == nil or string.find(SECTIONS, tostring(n), 1, true) ~= nil end
local env = setmetatable({}, { __index = getfenv(1) })
local stick = assert(loadstring(SOURCES["shared/FullStick.luau"], "FullStick"))
setfenv(stick, env)
local FullStick = stick()

-- Descente complète : `geste(S)` fait descendre. Rend la position du joueur à la fin du pas de côté, et tout ce qu'il ne doit
-- jamais voir : une saccade, un crédit après la descente, une remontée, une ligne de l'anti-triche.
local function descend(nom, S, geste, genre)
	local avant = S.montees
	S.apres = function() S.saccade = math.max(S.saccade, S.pas) end
	S.saccade, S.recuA = 0, nil
	geste(S)
	local t = S.joue(0.5, function() return not S.course end)
	check(not S.course and t <= 2.01 * S.dt, `{nom} : descendu à l'image suivante ({string.format("%.3f", t)} s)`)
	S.joue(0.25 + S.dt)
	local p = S.pos()
	local ok, hors = horsZone(p, genre)
	check(ok and math.abs(p.Y - 3) < 0.01, `{nom} : debout à côté, hors de toute la zone ({p}, {string.format("%.2f", hors)} stud)`)
	S.fini = function()
		check(S.recuA ~= nil and S.montees == avant, `{nom} : jamais remonté ({S.montees - avant})`)
		local apres = 0
		for _, g in S.gains do
			if S.recuA == nil or g[1] >= S.recuA then apres += g[2] end
		end
		check(apres == 0 and not S.session(), `{nom} : aucune Speed après la descente ({apres})`)
		check(S.B.hum.WalkSpeed == MARCHE and S.B.hum.AutoRotate == true and S.A.hum.WalkSpeed == MARCHE, `{nom} : vitesse et rotation rendues ({S.B.hum.WalkSpeed})`)
		check(S.detections == 0 and S.erreur() == nil, `{nom} : ni anti-triche ni erreur ({tostring(S.detection or S.erreur())})`)
	end
	return p
end
local function pret(o)
	local S = scene(o)
	check(S.monte(), "monté en entrant dans la zone")
	S.joue(0.8)
	return S
end
local function angle(p, dx, dz) -- écart (degrés) entre la sortie et le côté poussé
	return math.deg(math.acos(math.clamp((p.X * dx + p.Z * dz) / math.sqrt(p.X ^ 2 + p.Z ^ 2) / math.sqrt(dx * dx + dz * dz), -1, 1)))
end

-- 1. Chaque entrée, dans les huit directions ; la boutique tournée de 0, 45 et 90° comme dans le hub ; 50 et 300 ms.
if section(1) then
	local ENTREES = {
		{ "joystick du téléphone", function(d) return FullStick.Scale(d * 0.45, 0.2) end },
		{ "joystick à demi (FullStick coupé)", function(d) return d * 0.3 end },
		{ "clavier", function(d) return d end },
		{ "manette", function(d) return FullStick.Scale(d * 0.9, 0.2) end },
		{ "saut en poussant", function(d, S) S.saute() return d end },
	}
	for n, entree in ENTREES do
		for i = 0, 7 do
			local dx, dz = math.cos(i * math.pi / 4), math.sin(i * math.pi / 4)
			local S = pret({ angle = ({ 0, 45, 90 })[(i + n) % 3 + 1], lat = if (i + n) % 2 == 0 then 0.05 else 0.3 })
			local nom = `{entree[1]}, {i * 45}°, {S.lat * 1000} ms`
			local d = entree[2](vec(dx, 0, dz), S)
			local p = descend(nom, S, function() S.pousse(d.X, d.Z) end)
			check(angle(p, dx, dz) < 1, `{nom} : sorti du côté poussé ({p})`)
			check(S.saccade < 1, `{nom} : aucun saut de position, au plus 1 stud par image ({string.format("%.2f", S.saccade)})`)
			S.joue(1)
			local q = S.pos()
			check((q.X - p.X) * dx + (q.Z - p.Z) * dz > MARCHE * d.Magnitude * 0.8 and angle(q, dx, dz) < 1, `{nom} : il continue tout droit ({q})`)
			S.joue(2)
			S.fini()
			check(S.pivots == 0, `{nom} : le serveur n'a déplacé personne ({S.pivots})`)
		end
	end
end

-- 2. Saut seul : à côté aussi, sans bouger ensuite. Zones de L-608 (cercle) et d'avant (a454), et toutes les tailles.
if section(2) then
	for genre in TAPIS do
		for _, regle in { "UseZone", "cercle", "bords" } do
			if genre == "SansZone" and regle == "UseZone" then continue end
			local S = pret({ genre = genre, flags = { TreadmillMoveExit = true, TreadmillZoneEnter = regle == "UseZone", TreadmillLock = regle == "cercle" } })
			local p = descend(`{genre}, {regle}, saut seul`, S, function() S.saute() end, genre)
			S.joue(1.5)
			check((S.pos() - p).Magnitude < 0.05, `{genre}, {regle}, saut seul : il reste où il est posé ({S.pos()})`)
			S.fini()
			-- Il revient de lui-même : il remonte tout de suite, une fois, et gagne de nouveau.
			local avant, gagne = S.montees, S.total()
			S.monte()
			S.joue(3)
			check(S.course and S.session() and S.montees == avant + 1 and S.total() >= gagne + 2 * GAIN, `{genre}, {regle} : revenu, il remonte et gagne ({S.montees - avant}, {S.total() - gagne})`)
			for i = 0, 7, if regle == "UseZone" then 1 else 3 do
				local dx, dz = math.cos(i * math.pi / 4), math.sin(i * math.pi / 4)
				if i > 0 then
					S.lache() S.joue(0.6) S.monte() S.joue(0.6)
				end
				descend(`{genre}, {regle}, {i * 45}°`, S, function() S.pousse(dx, dz) end, genre)
				S.joue(0.5)
				S.fini()
			end
		end
	end
end

-- 3. Obstacles. Murs en repère du tapis ; `attendu` : le côté où il doit finir.
if section(3) then
	local DROITE = { 7, 7.5, 0, 12, -30, 30 }
	local GAUCHE, DEVANT, DERRIERE = { -7.5, -7, 0, 12, -30, 30 }, { -30, 30, 0, 12, -8.8, -8.3 }, { -30, 30, 0, 12, 7, 7.5 }
	local function libre(S, nom) -- ni dans un mur, ni de l'autre côté
		local p = S.B.root.CFrame
		for _, m in S.B.pieces({ FilterDescendantsInstances = { S.B.perso, S.B.tapis } }) do
			if m.Name ~= "Sol" and S.B.touche(p, vec(1.8, 3.4, 1.8), m.CFrame, m.Size) then check(false, `{nom} : dans {m.Name}`) end
		end
	end
	for _, cas in {
		{ "mur à droite", { DROITE }, 1, 0, function(p) return math.abs(p.X) < 0.1 and math.abs(p.Z) > 6.9 end },
		{ "mur derrière (façade)", { DERRIERE }, 0, 1, function(p) return math.abs(p.Z) < 0.1 and math.abs(p.X) > 7.3 end },
		{ "coincé : libre à gauche seulement", { DROITE, DEVANT, DERRIERE }, 1, 0, function(p) return p.X < -7.3 and math.abs(p.Z) < 0.1 end },
		{ "coincé : libre derrière seulement", { DROITE, DEVANT, GAUCHE }, 0, -1, function(p) return p.Z > 7.4 and math.abs(p.X) < 0.1 end },
		{ "coincé : libre à droite seulement", { GAUCHE, DEVANT, DERRIERE }, 0, 1, function(p) return p.X > 7.3 and math.abs(p.Z) < 0.1 end },
		{ "mur mince à mi-chemin", { { 5, 5.3, 0, 12, -30, 30 } }, 1, 0, function(p) return p.X < 4.1 end },
		{ "présentoir bas à droite", { { 6.6, 9.6, 0, 1.96, -1.5, 1.5 } }, 1, 0, function(p) return math.abs(math.abs(p.Z) - p.X) < 0.1 and p.X > 6 end },
		{ "autre joueur debout à droite", { { 6.9, 7.9, 0, 5, -0.5, 0.5 } }, 1, 0, function(p) return math.abs(math.abs(p.Z) - p.X) < 0.1 and p.X > 6 end },
		{ "autre tapis à droite", {}, 1, 0, function(p) return p.X < 6.5 end, { voisins = { { x = 13.5, z = 0, sansMur = true } } } },
		{ "boutique d'un autre à droite", {}, 1, 0, function(p) return p.X < 5.6 end, { voisins = { { x = 13, z = -30 } } } },
		{ "pas de sol à droite", {}, 1, 0, function(p) return p.X < 6 end, { sol = { { -200, 6, -1, 0, -200, 200 } } } },
		{ "sol 6 studs plus bas à droite", {}, 1, 0, function(p) return p.X < 6 end, { sol = { { -200, 6, -1, 0, -200, 200 }, { 6, 200, -7, -6, -200, 200 } } } },
		{ "estrade : le sol 6 studs plus bas, sauf à gauche", {}, 1, 0, function(p) return p.X < -7.3 end, { sol = { { -200, -5, -1, 0, -200, 200 }, { -5, 200, -7, -6, -200, 200 } } } },
		{ "eau à droite", {}, 1, 0, function(p) return p.X < 6 end, { sol = { { -200, 6, -1, 0, -200, 200 }, { 6, 200, -1, 0, -200, 200, { Material = Enum.Material.Water } } } } },
	} do
		for _, lat in { 0.05, 0.3 } do
			local nom = `{cas[1]}, {lat * 1000} ms`
			local o = cas[6] or {}
			local S = scene({ murs = cas[2], voisins = o.voisins, sol = o.sol, lat = lat })
			-- posé sur la bande : ces murs l'empêchent parfois d'arriver par la droite
			S.B.root.CFrame = S.B.R * CFrame.new(0, 3.86, 3)
			S.joue(1)
			check(S.course and S.session(), `{nom} : en séance`)
			local p = descend(nom, S, function() S.pousse(cas[3], cas[4]) end)
			check(cas[5](p), `{nom} : du côté libre le plus proche ({p})`)
			libre(S, nom)
			-- Il pousse toujours vers l'obstacle, 12 s : jamais repris, même s'il retraverse le tapis. (Trou, eau : il s'arrête.)
			if o.sol then S.lache() end
			S.joue(12)
			libre(S, nom)
			S.fini()
			-- Il lâche, puis revient de lui-même sur la bande : repris une fois.
			if cas[1] == "coincé : libre à gauche seulement" then
				local q = S.pos()
				check(q.X > 5, `{nom} : il a bien retraversé son tapis en poussant ({q})`)
				S.lache() S.joue(1)
				check(not S.course and not S.session(), `{nom} : lâché dans la zone, il ne remonte pas tout seul`)
				S.pousse(-1, 0) S.joue(1, function() return S.course end) S.lache() S.joue(1)
				check(S.course and S.session() and S.montees == 2, `{nom} : revenu de lui-même, il remonte ({S.montees})`)
			end
		end
	end
	do -- Entouré de tous côtés : il descend sur place, plus aucun gain, il peut marcher.
		local S = pret()
		for _, W in { S.A, S.B } do
			for _, m in { DROITE, GAUCHE, DEVANT, DERRIERE } do W.piece(W.workspace, "Mur", table.unpack(m)) end
		end
		S.pousse(0, 1)
		S.joue(4)
		check(not S.course and not S.session() and S.total() == 0 and S.pos().Z < 7 and S.B.hum.WalkSpeed == MARCHE, `aucune place : descendu sur place, sans gain ({S.pos()}, {S.total()})`)
	end
end

-- 4. Joystick tenu : depuis la montée, puis très longtemps.
if section(4) then
	for _, lat in { 0.05, 0.3 } do
		local S = scene({ lat = lat })
		S.monte(true) -- il pousse toujours vers la gauche
		local t = S.joue(3, function() return not S.course end)
		check(t > 0.95 and t < 1.05, `monté en marchant, {lat * 1000} ms : tenu 1 s, puis descendu ({string.format("%.2f", t)} s)`)
		S.joue(25)
		check(S.montees == 1 and S.total() <= GAIN and S.pos().X < -100, `joystick tenu 25 s : une seule montée, il s'éloigne ({S.montees}, {S.pos()})`)
		S = scene({ lat = lat })
		S.monte(true) S.joue(0.2) S.lache() S.joue(0.05)
		t = select(1, (function() S.pousse(-1, 0) return S.joue(1, function() return not S.course end) end)())
		check(t <= 0.02, `lâché puis repris 0,25 s après la montée : descendu à l'image suivante ({string.format("%.3f", t)} s)`)
		S.joue(0.27)
		check(horsZone(S.pos()) and S.pos().X < 0, `… à côté ({S.pos()})`)
		S.joue(3)
		check(horsZone(S.pos()) and S.montees <= 1 and not S.session() and S.total() == 0 and S.pivots == 0, `… même à {lat * 1000} ms, jamais ramené sur le tapis ({S.pos()}, {S.pivots})`)
		-- Un petit coup de joystick (0,05 s) suffit : dehors, pas au bord de la bande.
		S = pret({ lat = lat })
		S.pousse(0, 1) S.joue(0.05) S.lache() S.joue(2)
		check(horsZone(S.pos()) and S.pos().Z > 7 and S.montees == 1 and not S.session() and S.total() == 0, `petit coup de joystick, {lat * 1000} ms : à côté du tapis, sans gain ({S.pos()})`)
		-- Il se ravise : demi-tour sans lâcher, il revient et remonte une fois ; il lâche, il court.
		S = pret({ lat = lat })
		S.pousse(1, 0) S.joue(0.6) S.pousse(-1, 0)
		S.joue(3, function() return S.course end)
		S.lache() S.joue(2.5)
		check(S.course and S.session() and S.montees == 2 and S.total() >= 2 * GAIN, `demi-tour sans lâcher : revenu, il remonte ({S.montees}, {S.total()})`)
	end
	do -- Le joystick poussé avec la caméra qui tourne (téléphone) : un grand cercle, jamais une boucle serrée.
		local S = pret()
		for i = 0, 11 do
			local a = i * math.pi / 6
			S.pousse(math.cos(a), math.sin(a)) S.joue(1)
		end
		check(S.montees <= 2, `caméra qui tourne 12 s, joystick tenu : au plus une remontée ({S.montees - 1})`)
	end
end

-- 5. Gains : ce qui a été couru est payé, rien après ; la bulle en cours s'arrête ; toucher l'écran n'est pas bouger.
if section(5) then
	for _, lat in { 0.05, 0.3 } do
		local S = pret({ lat = lat })
		S.joue(4.4) -- 5,2 s de tapis chez le client
		S.B.game:GetService("UserInputService").InputBegan:Fire({ UserInputType = Enum.UserInputType.Touch, KeyCode = Enum.KeyCode.Unknown }, false)
		S.B.game:GetService("UserInputService").InputBegan:Fire({ UserInputType = Enum.UserInputType.MouseButton1, KeyCode = Enum.KeyCode.Unknown }, true)
		S.joue(0.2)
		check(S.course and S.session(), `{lat * 1000} ms : toucher une bulle, un bouton ou l'écran ne fait pas descendre`)
		check(S.total() == 5 * GAIN, `{lat * 1000} ms : 5 secondes payées ({S.total()})`)
		check(S.service.BubbleBoost(S.A.joueur, 10, 5), "bulle ×10 prise, 5 crédits")
		S.joue(1)
		check(S.total() == 5 * GAIN + 10 * GAIN, `un crédit ×10 versé ({S.total()})`)
		descend(`bulle en cours, {lat * 1000} ms`, S, function() S.pousse(1, 0) end)
		S.joue(8)
		S.fini()
		check(S.service.BubbleMultiplier(S.A.joueur) == 1 and S.total() == 15 * GAIN, `les 4 autres crédits de la bulle ne sont pas versés ({S.total()})`)
	end
end

-- 6. TrainLeave en double, en retard, ou d'un tricheur.
if section(6) then
	for _, lat in { 0.05, 0.3 } do
		local S = pret({ lat = lat })
		descend(`TrainLeave en triple, {lat * 1000} ms`, S, function()
			S.pousse(1, 0)
			S.net.Client.TrainLeave:Fire() S.net.Client.TrainLeave:Fire()
		end)
		S.joue(0.3)
		S.net.Client.TrainLeave:Fire() -- en retard : la séance est finie
		S.joue(1)
		S.fini()
		S.lache() S.joue(0.2)
		local gagne = S.total()
		S.monte() S.joue(4)
		check(S.course and S.session() and S.montees == 2 and S.total() >= gagne + 3 * GAIN, `… puis il remonte et sa nouvelle séance tient ({S.montees}, {S.total() - gagne})`)
		-- Hors du tapis, ni l'une ni l'autre demande ne le déplace ni ne le paie.
		S.pousse(1, 0) S.joue(2) S.lache() S.joue(1)
		local p, n = S.pos(), S.total()
		for _ = 1, 20 do S.net.Client.TrainLeave:Fire() S.net.Client.TrainTap:Fire() S.joue(0.1) end
		S.joue(2)
		check((S.pos() - p).Magnitude < 0.01 and S.total() == n and not S.session() and S.pivots == 0, `loin du tapis, 20 demandes : ni déplacé ni payé ({S.total() - n})`)
		-- Client modifié : il ne dit pas qu'il est parti. Le serveur le voit hors de la bande et arrête.
		S = pret({ lat = lat })
		S.B.root.CFrame = S.B.R * CFrame.new(30, 3, 0)
		local t = S.t()
		S.joue(4)
		local tard = 0
		for _, g in S.gains do if g[1] - T0 > t + lat + 0.05 then tard += g[2] end end
		check(not S.session() and tard == 0, `parti sans le dire : le serveur arrête les gains seul ({tard})`)
	end
end

-- 7. Le tuto : la vraie V7S.WalkOff du tuto et ce contrôleur ensemble, puis TrainLeave envoyé par un autre écran seulement.
if section(7) then
	do
		local code = SOURCES["client/Controllers/TutorialV4Controller.luau"]
		local a = assert(string.find(code, "V7S.WalkOff = function(clock: number)", 1, true), "V7S.WalkOff introuvable")
		local b = string.find(code, "\nend\n", a, true)
		for _, ailleurs in { false, true } do -- pendant l'entraînement (RUN ON THE TREADMILL), puis la consigne d'après
			for _, lat in { 0.05, 0.3 } do
				local S = pret({ lat = lat })
				local fn = assert(loadstring("local V7S = {}\n" .. string.sub(code, a, b + 4) .. "\nreturn V7S"))
				setfenv(fn, setmetatable({
					localPlayer = S.B.joueur, lastGuide = { Key = "x" }, Features = {}, isDev = true, Tutorial = { WalkOff = { HeldTime = 1 } },
					TutorialV4 = { LeavesTreadmill = function() return ailleurs end, On = function() return true end },
					Shared = S.B.shared, require = S.B.require,
				}, { __index = getfenv(1) }))
				local V7S = fn()
				local apres = S.apres
				local nom = `tuto, {if ailleurs then "consigne suivante" else "pendant l'entraînement"}, {lat * 1000} ms`
				local image = S.image
				S.image = function() V7S.WalkOff(NOW) image() end
				S.joue(0.5)
				local p = descend(nom, S, function() S.pousse(0.6, 0.8) end)
				check(angle(p, 0.6, 0.8) < 1, `{nom} : la même sortie ({p})`)
				S.joue(2)
				S.fini()
				S.lache() S.joue(0.5) S.monte() S.joue(1)
				check(S.course and S.session(), `{nom} : la consigne le renvoie au tapis, il y remonte`)
			end
		end
		-- Demande d'un autre écran, sans que ce contrôleur ait rien décidé (monté en poussant, avant 1 s) : même pas de côté.
		for _, lat in { 0.05, 0.3 } do
			local S = scene({ lat = lat })
			S.monte(true)
			S.joue(0.7)
			S.net.Client.TrainLeave:Fire()
			S.lache()
			S.joue(2 * lat + 0.3)
			local p = S.pos()
			check(horsZone(p) and not S.course and not S.session(), `TrainLeave d'un autre écran, {lat * 1000} ms : posé à côté ({p})`)
			S.joue(3)
			check((S.pos() - p).Magnitude < 0.05, `… et il y reste ({S.pos()})`)
			check(S.montees == 1 and S.erreur() == nil, "… et pas repris")
		end
	end
end

-- 8. Fin de séance qui ne vient pas de lui : il ne bouge pas. Tapis amélioré : la séance continue, puis la sortie est bonne.
if section(8) then
	for _, tient in { false, true } do
		for _, cas in { "Stop", "machine retirée", "mort" } do
			local S = pret()
			if tient then S.lache() end
			local p = S.pos()
			if cas == "Stop" then S.service.Stop(S.A.joueur)
			elseif cas == "mort" then S.A.hum.Health = 0 S.B.hum.Health = 0 S.A.hum.Died:Fire()
			else S.A.tapis.Parent = nil S.B.tapis.Parent = nil end
			S.joue(1.5)
			check(not S.session() and (S.pos() - p).Magnitude < 0.9 and math.abs(S.pos().X) < 0.01 and S.envois.TrainLeave == 0, `{cas} : fini sur place, comme avant ({S.pos()})`)
			check(S.erreur() == nil, `{cas} : aucune erreur ({tostring(S.erreur())})`)
		end
	end
	do
		local S = pret()
		for _, W in { S.A, S.B } do
			local vieux = W.tapis
			W.boutique(nil, 1, 0, 0, "Void", true, W.plot)
			vieux.Parent = nil
		end
		S.joue(2)
		check(S.course and S.session() and S.montees == 1 and S.envois.TrainLeave == 0, "tapis amélioré pendant la course : la séance continue")
		descend("tapis amélioré (Void)", S, function() S.pousse(1, 0) end, "Void")
		S.joue(1)
		S.fini()
	end
end

-- 9. Téléphone lent (10 images par seconde), joueur très rapide, mort pendant le pas de côté, déplacé par le jeu pendant le pas.
if section(9) then
	do
		local S = pret({ dt = 0.1 })
		descend("10 images par seconde", S, function() S.pousse(0, 1) end)
		S.joue(1.5) S.fini()
		S = pret({ dt = 0.3 })
		descend("3 images par seconde", S, function() S.pousse(-1, 0) end)
		S = pret({ marche = 140, lat = 0.3 })
		S.pousse(1, 0) S.joue(2)
		check(S.montees == 1 and S.detections == 0 and S.pos().X > 150 and not S.session(), `140 studs/s : sorti, aucune alerte de l'anti-triche ({S.detections}, {tostring(S.detection)})`)
		S = pret()
		S.pousse(1, 0) S.joue(0.1) S.B.hum.Health = 0 S.A.hum.Health = 0
		S.joue(1)
		check(S.erreur() == nil and not S.session(), "mort pendant le pas de côté : rien ne casse")
		S = pret()
		S.pousse(1, 0) S.joue(0.1) S.lache()
		S.B.root.CFrame = S.B.R * CFrame.new(80, 3, -40)
		S.joue(1)
		check(math.abs(S.pos().X - 80) < 2 and math.abs(S.pos().Z + 40) < 2, `déplacé par le jeu pendant le pas : il y reste ({S.pos()})`)
	end
end
