--!nocheck
-- l828 (L-828 point 2) : un joueur qui passe sous le sol de la map (Config/AntiCheat.FallMinY - FallMargin, soit -10 - 20 = -30
-- studs, attentes écrites en littéraux) est remis à son dernier point au sol, vivant, sans détection de triche, avec une seule
-- ligne de journal par chute ; rien pendant un déplacement du code (Allow), sur un mort, ni aux hauteurs voulues (étage, -20).
-- L828_ON (pre.<scénario>.luau) : interrupteur allumé (on) ou coupé (off, PROD : comme avant).
-- Régressions attrapées : joueur laissé dans le vide (coupé par erreur), filet qui mord coupé, qui mord dans un Allow (nuit,
-- tuto), à -20 ou en hauteur, qui tue ou compte une triche, qui écrit plusieurs lignes pour une chute.
local ON = L828_ON

startServer()
setStrict(true)
local Features = sharedModule("Config/Features")
local Cfg = sharedModule("Config/AntiCheat")

-- Lignes « chute de » du journal serveur (LOG du faux Roblox) depuis la dernière remise à zéro.
local mark = #LOG
local lines = {}
local function refresh()
	lines = {}
	for i = mark + 1, #LOG do
		local entry = LOG[i]
		if entry.kind == "WARN" and string.find(entry.text, "chute de", 1, true) then
			table.insert(lines, entry.text)
		end
	end
end
local function reset()
	mark = #LOG
	lines = {}
end

section(`F0 Réglages ({if ON then "allumé" else "coupé"})`)
check(Features.FallSafetyNet == ON and Features.FallSafetyNetDev == ON, `F0a FallSafetyNet et …Dev = {ON}`)
check(Cfg.FallMinY == -10 and Cfg.FallMargin == 20, "F0b limite -10, marge 20 (seuil -30)")

local GROUND = Vector3.new(120, 3, -10)
local ada = join("Ada", newProfile())
advance(1.2)
place(ada, GROUND)
settle()
advance(1)
local function y(p)
	return rootOf(p).Position.Y
end
check(near(y(ada), 3, 0.5), "F1a Ada au sol (y = 3)")

section("F2 Chute sous la limite")
cheatTeleport(ada, Vector3.new(GROUND.X + 2, -50, GROUND.Z))
advance(1.5)
refresh()
if ON then
	check(y(ada) > -5 and y(ada) < 8, `F2a allumé : remise au sol (y lu {y(ada)})`)
	check(horizontal(rootOf(ada).Position, GROUND) < 6, "F2b remise près de son dernier point au sol (moins de 6 studs)")
	check(humanoidOf(ada).Health > 0, "F2c vivante")
	check(strikes(ada) == 0 and detections() == 0, "F2d aucune détection de triche")
	check(#lines == 1, `F2e une seule ligne de journal pour la chute ({#lines})`)
	check(lines[1] ~= nil and string.find(lines[1], "(122, -50, -10)", 1, true) ~= nil, `F2f la ligne donne la position de la chute ({lines[1]})`)
	advance(3)
	refresh()
	check(#lines == 1 and y(ada) > -5, "F2g toujours une ligne, toujours au sol 3 s plus tard")
else
	check(y(ada) < -40, `F2a coupé : reste sous la limite (y lu {y(ada)})`)
	check(#lines == 0, "F2b coupé : aucune ligne de chute")
end

section("F3 Hauteurs voulues : rien")
place(ada, GROUND)
settle()
advance(1)
reset()
cheatTeleport(ada, Vector3.new(GROUND.X, -20, GROUND.Z + 1))
advance(1.5)
refresh()
check(near(y(ada), -20, 1), `F3a -20 (au-dessus du seuil -30) : laissée là (y lu {y(ada)})`)
check(#lines == 0, "F3b aucune ligne à -20")
place(ada, GROUND)
settle()
advance(1)
cheatTeleport(ada, Vector3.new(GROUND.X, 25, GROUND.Z))
advance(1.5)
check(y(ada) > 20, `F3c étage à y = 25 : laissée là (y lu {y(ada)})`)

section("F4 Déplacement du code (Allow) : le filet attend")
place(ada, GROUND)
settle()
advance(1)
reset()
place(ada, Vector3.new(GROUND.X, -50, GROUND.Z))
advance(0.5)
refresh()
check(near(y(ada), -50, 1), `F4a pendant l'Allow, laissée à -50 (y lu {y(ada)})`)
check(#lines == 0, "F4b aucune ligne pendant l'Allow")

section("F5 Personnage mort : rien")
local bob = join("Bob", newProfile())
advance(1.2)
place(bob, GROUND + Vector3.new(10, 0, 0))
settle()
advance(1)
reset()
kill(bob)
advance(0.5)
bob.Character:PivotTo(CFrame.new(GROUND.X + 10, -60, GROUND.Z))
advance(1.5)
refresh()
check(y(bob) < -40, `F5a mort : laissé là (y lu {y(bob)})`)
check(#lines == 0, "F5b aucune ligne pour un mort")
summary(`scénario {if ON then "on" else "off"}`)
