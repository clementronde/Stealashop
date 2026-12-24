-- Chaque règle seule : l'écran et le tapis vrais, l'étape du serveur posée à la main (interrupteurs du fichier, jeu DEV).
local PLAQUE = { 5.5, 15.9 } -- CollectPad_01 du DEV, repère du tapis (relevé dans Studio le 24/12)
local features = SOURCES["shared/Config/Features.luau"]
check(string.find(features, "\tTutoNoJump = false,", 1, true) ~= nil and string.find(features, "\tTutoNoJumpDev = true,", 1, true) ~= nil, "TutoNoJump : éteint en PROD, allumé au DEV")

local function duo(entree)
	local T, E = nouveauTapis(), nouvelEcran(entree or "Touch")
	E.tapis = T
	local D = { T = T, E = E }
	function D.etape(step, hint, x, z, have, need)
		E.t.s.tuto = { Step = step, Hint = hint, Target = if x then E.vec(x, 3, z) else nil, Have = have, Need = need }
	end
	-- `secondes` en poussant (dx, dz) : à pied il avance, sur le tapis il est tenu. S'arrête à `fin()`. Rend le temps passé.
	function D.pousse(dx, dz, secondes, fin)
		local t = 0
		while t < secondes - 0.001 do
			for _ = 1, 6 do T.image(nil, dx, dz) end
			D.texte = E.play(dx, dz)
			t += 0.1
			if fin and fin() then break end
		end
		return t
	end
	function D.monte(step, hint, x, z) -- arrive par l'arrière en marchant, et monte
		D.etape(step, hint, x, z, 0, 5)
		T.M.moveTo(T.alice, T.vec(0, 3, 9))
		D.pousse(0, -1, 2, T.sur)
		check(T.sur(), `montée par l'arrière (étape {step})`)
	end
	local function descendu() return not T.sur() end
	D.descendu = descendu
	return D
end

-- 1. L'étape du tapis : tenu, quoi qu'il pousse ; finie : la consigne suivante tout de suite, puis avancer fait descendre.
for _, entree in { "KeyboardAndMouse", "Touch", "Gamepad" } do
	local D = duo(entree)
	local T, E = D.T, D.E
	D.monte(6, nil, 0, 0)
	D.pousse(0, 0, 0.5) D.pousse(1, 0, 2) D.pousse(0, 0, 0.5) D.pousse(0, 1, 2)
	check(T.sur() and E.demandes == 0, `{entree} : pendant l'entraînement, bouger ne fait pas descendre ({E.demandes} demande)`)
	check(D.texte == "RUN ON THE TREADMILL" and E.t.sub() == "SPEED HELPS YOU ESCAPE", `{entree} : RUN ON THE TREADMILL, SPEED HELPS YOU ESCAPE ({D.texte}, {tostring(E.t.sub())})`)
	D.pousse(0, 0, 0.5)
	E.attributs.Cash = 3
	D.etape(7, "CollectCash", PLAQUE[1], PLAQUE[2], 3, 110)
	E.t.pad.Attributes = { PadCash = 5, PadRate = 0, PadAt = 0 }
	local t = D.pousse(0, 0, 3, function() return D.texte ~= "RUN ON THE TREADMILL" end)
	check(D.texte == "GET $110" and t <= 1 and T.sur(), `{entree} : étape finie, encore sur le tapis : « {D.texte} » après {string.format("%.1f", t)} s`)
	D.pousse(0, 0, 3)
	check(T.sur() and E.demandes == 0, `{entree} : sans rien toucher, il reste sur le tapis (rien ne le pousse)`)
	local avant = T.pos()
	t = D.pousse(0.33, 0.94, 1, D.descendu)
	check(not T.sur() and t <= 0.2, `{entree} : il avance vers sa plaque : descendu en {string.format("%.1f", t)} s`)
	check(T.hum.WalkSpeed == 16 and T.hum.AutoRotate == true, `{entree} : vitesse et rotation rendues ({T.hum.WalkSpeed})`)
	check((T.pos() - avant).Magnitude <= 2 and T.bond < 0.01, `{entree} : descendu sur place, aucun saut de position ({T.bond})`)
	D.pousse(0.33, 0.94, 1)
	check(not T.sur() and math.abs(T.pos().X - PLAQUE[1]) < 1.5 and math.abs(T.pos().Z - PLAQUE[2]) < 2.5 and T.montees == 1, `{entree} : à sa plaque en 1 s de marche, sans remonter ({T.pos().X}, {T.pos().Z})`)
	check(E.saut == nil and E.demandes == 1, `{entree} : aucun texte « JUMP », une seule demande ({tostring(E.saut)}, {E.demandes})`)
end

-- 2. Dans les huit directions.
for i = 0, 7 do
	local D = duo()
	D.monte(6, nil, 0, 0) D.pousse(0, 0, 1) D.etape(7, nil, 0, 40)
	local dx, dz = math.cos(i * math.pi / 4), math.sin(i * math.pi / 4)
	D.pousse(dx, dz, 2)
	local p = D.T.pos()
	check(not D.T.sur() and D.T.montees == 1 and math.abs(p.X * dz - p.Z * dx) < 0.1 and p.X * dx + p.Z * dz > 20, `direction {i * 45}° : parti tout droit, sans remonter`)
end

-- 3. Le joystick jamais lâché depuis la montée.
do
	local D = duo()
	D.monte(6, nil, 0, 0)
	D.pousse(0, -0.7, 5)
	check(D.T.sur(), "joystick tenu pendant toute l'étape : il court toujours")
	D.etape(7, nil, 0, 40)
	local t = D.pousse(0, 0.7, 2, D.descendu)
	check(not D.T.sur() and t <= 0.2, `étape finie, sans jamais lâcher : descendu en {string.format("%.1f", t)} s`)
end

-- 4. Il repasse sur le tapis à l'étape 7 : tenu en marchant, il a 1 s pour lâcher ; lâché puis repoussé, tout de suite.
do
	local D = duo()
	D.monte(7, nil, 0, -40)
	D.pousse(0, -1, 0.7)
	check(D.T.sur(), "monté en marchant : pas rejeté dans la première seconde")
	local t = D.pousse(0, -1, 3, D.descendu)
	check(not D.T.sur() and t >= 0.1 and t <= 0.6, `il tient toujours : descendu vers 1 s (0,7 + {string.format("%.1f", t)} s)`)
	D = duo()
	D.monte(7, nil, 0, -40)
	D.pousse(0, 0, 0.2)
	t = D.pousse(1, 0, 3, D.descendu)
	check(not D.T.sur() and t <= 0.2, `lâché puis repoussé : descendu en {string.format("%.1f", t)} s`)
end

-- 5. Rien ne change quand la consigne ne l'envoie pas ailleurs (L-608 : seul un saut fait descendre), et le saut marche toujours.
do
	local D = duo()
	D.monte(0) D.pousse(0, 0, 0.5) D.pousse(1, 0, 3)
	check(D.T.sur() and D.E.demandes == 0, "tuto fini, aucune consigne : bouger ne fait rien, comme avant")
	D.E.attributs.TutoAfterTell = true
	D.pousse(0, 0, 1) D.pousse(1, 0, 3)
	check(D.texte == "YOUR SHOP EARNS OFFLINE, UP TO 2H!" and D.T.sur() and D.E.demandes == 0, `un message ne fait pas descendre ({D.texte})`)
	D.pousse(0, 0, 8)
	D.E.attributs.TutoAfter, D.E.attributs.TutoAfterTarget = "GoZone", D.E.vec(100, 3, 0)
	D.pousse(0, 0, 1)
	check(D.texte == "GO TO ZONE 2!" and D.T.sur(), `consigne d'après, sur le tapis ({D.texte})`)
	D.pousse(1, 0, 1, D.descendu)
	check(not D.T.sur(), "GO TO ZONE 2! : avancer fait descendre")
	D = duo()
	D.monte(2, "NightTrain", 0, 0) D.pousse(0, 0, 0.5) D.pousse(1, 0, 2)
	check(D.T.sur() and D.texte == "RUN ON THE TREADMILL" and D.E.t.sub() == nil, `nuit pendant un vol : le tapis le garde ({D.texte}, {tostring(D.E.t.sub())})`)
	D.etape(2, nil, 60, 0) D.pousse(1, 0, 1, D.descendu)
	check(not D.T.sur(), "l'aube, BREAK THE WINDOW : avancer fait descendre")
	D = duo()
	D.monte(6, nil, 0, 0) D.pousse(0, 0, 1)
	D.T.M.setState(D.T.alice, "Jumping") D.pousse(0, 0, 0.1)
	check(not D.T.sur(), "un saut fait toujours descendre")
end

-- 6. Le serveur tarde à répondre : une demande par seconde au plus (sa limite : 4).
do
	local D = duo()
	D.monte(6, nil, 0, 0) D.pousse(0, 0, 1) D.etape(7, nil, 0, 40)
	D.T.leave = function() end
	D.pousse(0, 1, 3)
	check(D.E.demandes >= 2 and D.E.demandes <= 4, `serveur muet pendant 3 s : {D.E.demandes} demandes`)
end
