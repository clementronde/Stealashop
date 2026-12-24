-- Le vrai tuto joué par le joueur automatique de dixminutes, sur le vrai tapis et devant le vrai écran. Attendus à la main.
-- Il lit la consigne une seconde, marche vers son point, fait le geste ; sur le tapis il ne connaît que ça : la consigne est
-- « cours » → il reste ; elle montre autre chose → il pousse vers ce point. Il ne saute JAMAIS.
local COUPE = PASSE == "coupe"
local DUREE = if COUPE then 420 else 720

local function partie(nom, entree, tient)
	local S = charge(CHUNK_S, "serveur")
	local T, E = nouveauTapis(), nouvelEcran(entree)
	E.tapis = T
	local R = { T = T, E = E, descentes = {}, texteApres = nil }
	local tapisEn, home, pousse = nil, nil, { 0, 0 } -- point du tapis dans le monde du serveur ; départ ; direction tenue
	local function direction(but, de) -- vers `but` ; clavier : une des 8 directions, à fond ; doigt : le joystick à 70 %
		local x, z = but.X - de.X, but.Z - de.Z
		local n = math.sqrt(x * x + z * z)
		if n < 0.1 then return { 0, 0 } end
		if tient then return { x / n * 0.7, z / n * 0.7 } end
		local angle = math.round(math.atan2(z, x) / (math.pi / 4)) * math.pi / 4
		return { math.cos(angle), math.sin(angle) }
	end
	S.VRAI_TAPIS = function(j, but)
		if but then
			pousse = direction(but, j.pos)
		elseif not tient then
			pousse = { 0, 0 } -- au clavier, il relâche dès qu'il court ; au doigt, il pousse toujours
		end
	end
	S.IMAGE = function(j, f)
		tapisEn = tapisEn or j.P.treadmill
		home = home or E.vec(f.pos.X, f.pos.Y, f.pos.Z)
		if f.mort then return end
		local function copie(v) return if v then E.vec(v.X, v.Y, v.Z) else nil end
		local g = table.clone(f)
		g.pos, g.target, g.ktarget, g.machine = copie(f.pos), copie(f.target), copie(f.ktarget), T.sur()
		E.C.POSE(E.t, g, home)
		local de = T.pos()
		local vers = T.vec(f.pos.X - tapisEn.X, 3, f.pos.Z - tapisEn.Z)
		local descendu = false
		local montait = T.sur()
		for i = 1, 5 do
			for k = 1, 6 do
				local n = ((i - 1) * 6 + k) / 30
				local dx, dz = vers.X - de.X, vers.Z - de.Z
				local marche = math.abs(dx) + math.abs(dz) > 0.01
				if T.sur() or descendu or montait then
					T.image(nil, pousse[1], pousse[2])
				elseif marche then
					local d = direction(T.vec(vers.X, 0, vers.Z), de)
					if tient then pousse = d end
					T.image(T.vec(de.X + dx * n, 3, de.Z + dz * n), d[1], d[2])
				else
					T.image(vers, 0, 0)
				end
				if T.sur() then montait = true end
			end
			local etait = T.sur()
			local texte = E.play(pousse[1], pousse[2])
			if etait then
				if f.step == 7 and f.target == nil then R.sansBut = true end
				if f.step == 6 and E.t.sub() then R.sub = E.t.sub() end
				if f.step == 7 and R.etape7 == nil then R.etape7 = f.t end
			end
			if R.etape7 and R.texteApres == nil and texte ~= "RUN ON THE TREADMILL" then R.texteApres, R.apresAt = texte, f.t end
			if etait and E.demandes > #R.descentes then
				descendu = true
				table.insert(R.descentes, { t = f.t, step = f.step, cle = E.cle(), texte = texte, vitesse = T.hum.WalkSpeed, tourne = T.hum.AutoRotate, x = T.pos().X, z = T.pos().Z })
			end
		end
		j.p:SetAttribute("TrainingMachine", if T.sur() then "Treadmill" else nil)
		if montait then -- le tapis l'a pris, ou l'a rendu : sa vraie place
			local p = T.pos()
			j.pos = S.Vector3.new(tapisEn.X + p.X, j.pos.Y, tapisEn.Z + p.Z)
			S.moveTo(j.p, j.pos)
		end
		if LISTE and (E.dernier ~= E.textes[#E.textes]) then
			E.dernier = E.textes[#E.textes]
			print(`LISTE {nom} {f.t} s {if T.sur() then "[tapis] " else ""}{E.dernier}`)
		end
	end
	local ok, j = pcall(S.PARTIE, "trajet", { duree = DUREE })
	if not ok then
		check(false, `{nom} : partie jouée sans erreur ({j})`)
		return nil
	end
	R.j, R.S = j, S
	for _, f in j.trames do
		if R.fini == nil and f.t > 60 and f.step == 0 then R.fini = f.t end
		R.derniere = f
	end
	check(#E.t.w.warns == 0, `{nom} : aucune erreur du contrôleur ({tostring(E.t.w.warns[1])})`)
	check(not T.M.hasLog("WARN"), `{nom} : aucune erreur du tapis`)
	return R
end

for _, cas in { { "clavier", "KeyboardAndMouse", false }, { "doigt, joystick jamais lâché", "Touch", true } } do
	local nom = cas[1]
	local R = partie(nom, cas[2], cas[3])
	if R == nil then continue end
	local E, T = R.E, R.T
	if COUPE then
		-- Le défaut du 18/12, reproduit : le texte demande un saut, ce joueur ne saute pas, il reste là.
		check(R.fini == nil and R.derniere.step == 7 and R.derniere.machine, `{nom} : coupé, sans sauter il reste coincé sur le tapis (étape {R.derniere.step} à la fin)`)
		check(R.texteApres == "JUMP TO GET OFF THE TREADMILL", `{nom} : coupé, JUMP TO GET OFF THE TREADMILL comme avant ({tostring(R.texteApres)})`)
		check(R.sub == "THEN JUMP TO GET OFF", `{nom} : coupé, THEN JUMP TO GET OFF comme avant ({tostring(R.sub)})`)
		check(E.demandes == 0, `{nom} : coupé, avancer ne demande rien ({E.demandes})`)
		continue
	end
	check(R.fini ~= nil, `{nom} : le tuto est fini sans un seul saut (à {tostring(R.fini)} s ; dernière étape {R.derniere.step}, sur le tapis : {tostring(R.derniere.machine)})`)
	check(R.S.EXPOSE(R.j.data) and R.j.data.ZonesReached ~= nil, `{nom} : après le tuto, Hoverboard exposé et zone 2 atteinte, toujours sans sauter`)
	check(E.saut == nil, `{nom} : aucun texte « JUMP », du début à la zone 2 ({tostring(E.saut)})`)
	check(R.sub == "SPEED HELPS YOU ESCAPE", `{nom} : la petite ligne du tapis reste SPEED HELPS YOU ESCAPE ({tostring(R.sub)})`)
	-- La consigne suivante s'affiche moins d'une seconde après la fin de l'étape, avec son point (regles.luau : sur le tapis).
	local suivante = if COURT then { "COLLECT YOUR CASH", "BUY THE PLUNGER" } else { "GET $110", "GO TO THE TOOL SHOP" }
	check(R.texteApres ~= nil and table.find(suivante, R.texteApres) ~= nil, `{nom} : tapis fini, la consigne suivante tout de suite ({tostring(R.texteApres)})`)
	check(R.etape7 ~= nil and R.apresAt ~= nil and R.apresAt - R.etape7 <= 1, `{nom} : affichée en 1 s au plus ({tostring(R.etape7)} → {tostring(R.apresAt)} s)`)
	check(R.sansBut == nil, `{nom} : la flèche a toujours un point à montrer`)
	local premiere = R.descentes[1]
	check(premiere ~= nil and premiere.step == 7 and premiere.t - (R.etape7 or 0) <= 2.5, `{nom} : descendu dans les 2,5 s, pendant l'étape 7 (étape {premiere and premiere.step}, {premiere and premiere.t} s)`)
	for i, d in R.descentes do
		check(d.vitesse == 16 and d.tourne == true, `{nom} : descente {i} (étape {d.step}, {d.cle}) : vitesse et rotation rendues ({d.vitesse}, {tostring(d.tourne)})`)
		check(d.cle ~= "StayOnTreadmill" and d.cle ~= "StepOnTreadmill", `{nom} : descente {i} : jamais pendant l'entraînement ({d.cle})`)
		check(math.abs(d.x) + math.abs(d.z) < 0.01, `{nom} : descente {i} : à sa place sur la bande, rien ne l'a déplacé ({d.x}, {d.z})`)
	end
	check(T.bond < 0.01, `{nom} : jamais déplacé d'un coup en descendant ({T.bond} stud)`)
	check(#R.descentes >= 2, `{nom} : descendu aussi du tapis d'après le tuto ({#R.descentes} descentes, {T.montees} montées)`)
end
