-- vitrepnj (Cantin et Clément, 14/12 ; Features.NpcWindowRegen) : collé après les aides de tests.luau d'a193 et de
-- tests.a249.luau (assemble.sh). Magasin A du banc : vitrine de 20 × 10 × 0,5 studs en (65, 5, 30,75), intérieur vers +z
-- (Bounds de z 32 à 58), rue vers −z ; rideau Shutter en (65, 15, 31,3). Attentes en littéraux.
--   allume  casse : décompte de 10 s (WindowRegenAt), vitrine cassée à 9,7 s, entière à 10,3 s (PV pleins), rideau jamais
--           baissé, intrus resté dedans ni sorti ni fermé, pas de rideau local (ClosedStores) ; recassée par un 2e joueur :
--           nouveau chrono et nouveau décompte ; vigiles : vitrines dans GuardShutter avec leur chemin
--   coince  joueur pris dans la vitre au moment où elle revient : posé dehors s'il sortait, dedans s'il entrait, du côté de
--           son centre s'il est immobile ; jamais dans la tranche
--   pur     Shared/NpcWindowRegen : sortie permise de l'intérieur, entrée refusée de dehors, droit perdu au retour,
--           décompte, place d'un joueur pris dans la vitre
--   coupe   interrupteur coupé : la règle d'avant (vitrine cassée bien après 10 s, rideau baissé, rideau local, vitrine
--           refaite à 30 s, vitrines hors de GuardShutter)
local SVP = A193_SCENARIO
local ONVP = SVP ~= "coupe"
local FeatVp = sharedModule("Config/Features")
local ShatterVp = sharedModule("Config/Shatter")
local RegenVp = sharedModule("NpcWindowRegen")
local HeistVp = serverModule("StoreHeistService")
local WINDOW_A = STORE_A:FindFirstChild("Window")
local SHUTTER_A = STORE_A:FindFirstChild("Shutter")

check(FeatVp.NpcWindowRegen == ONVP and FeatVp.NpcWindowRegenDev == true,
	"0 Features : NpcWindowRegenDev allumé (DEV), NpcWindowRegen = " .. tostring(ONVP) .. " ici (posé par le banc)")
check(ShatterVp.NpcRegen ~= nil and ShatterVp.NpcRegen.Seconds == 10, "0 Config/Shatter.NpcRegen.Seconds = 10 (Cantin 14/12)")
check(RegenVp.On() == ONVP and HeistVp.Regen.On() == ONVP, "0 NpcWindowRegen.On() et StoreHeistService.Regen.On() = l'interrupteur")

local function insideA(player)
	local box = STORE_A:FindFirstChild("Bounds")
	local root = rootOf(player)
	if root == nil then
		return false
	end
	local p = box.CFrame:Inverse() * root.Position
	return math.abs(p.X) <= box.Size.X / 2 and math.abs(p.Y) <= box.Size.Y / 2 and math.abs(p.Z) <= box.Size.Z / 2
end
local function serverNow()
	return Workspace:GetServerTimeNow()
end
-- Avance jusqu'à l'heure serveur `t`, en relevant la plus basse hauteur du rideau et toute sortie forcée de `watch`.
local lowestShutter = SHUTTER_A.Position.Y
local function advanceTo(t, watch)
	local ejected = false
	while serverNow() < t do
		advance(FRAME)
		lowestShutter = math.min(lowestShutter, SHUTTER_A.Position.Y)
		if watch and not insideA(watch) then
			ejected = true
		end
	end
	return ejected
end
local function lastHP(windowId)
	local found = nil
	for _, e in REMOTE_LOG do
		if e.name == "WindowHP" and e.args[1] == windowId then
			found = e
		end
	end
	return found
end
local function fmtN(x)
	return if type(x) == "number" then string.format("%.2f", x) else tostring(x)
end

if SVP == "pur" then
	section("pur : Shared/NpcWindowRegen")
	-- Sortie de l'intérieur : dedans derrière la vitre (−1), puis dans la vitre (+0,2), puis devant (+1,5), puis loin (+3,5).
	local pass, peak = RegenVp.Pass(false, 0, true, true, -1)
	check(pass == true, "P1 dans le magasin, derrière la vitrine : droit de la traverser")
	pass, peak = RegenVp.Pass(pass, peak, false, true, 0.2)
	check(pass == true, "P2 en train de la traverser : droit gardé")
	pass, peak = RegenVp.Pass(pass, peak, false, true, 1.5)
	check(pass == true and peak == 1.5, "P3 sorti à 1,5 stud devant : droit gardé (peak 1,5)")
	pass, peak = RegenVp.Pass(pass, peak, false, true, 3.5)
	check(pass == false, "P4 à 3,5 studs devant (au-delà de 3) : la vitrine redevient solide pour lui")
	-- Entrée de dehors refusée.
	local inPass = RegenVp.Pass(false, 0, false, true, 1)
	check(inPass == false, "P5 dehors devant la vitrine : pas le droit de la traverser")
	inPass = RegenVp.Pass(false, 0, false, true, 0.1)
	check(inPass == false, "P6 dehors collé à la vitrine : toujours pas")
	-- Retour vers la vitrine après être sorti : droit perdu.
	local back, backPeak = RegenVp.Pass(true, 0, true, true, -0.5)
	back, backPeak = RegenVp.Pass(back, backPeak, false, true, 1.5)
	back, backPeak = RegenVp.Pass(back, backPeak, false, true, 0.8)
	check(back == false and backPeak == 0, "P7 sorti à 1,5 puis revenu à 0,8 : droit perdu (pas de retour à travers)")
	-- Décompte.
	check(RegenVp.Seconds() == 10, "P8 décompte de 10 s")
	check(RegenVp.Text(7.2) == "8s" and RegenVp.Text(10) == "10s" and RegenVp.Text(0.01) == "1s" and RegenVp.Text(0) == "0s",
		"P9 texte : 7,2 s → « 8s », 10 → « 10s », 0,01 → « 1s », 0 → « 0s »")
	check(RegenVp.Progress(100, 90) == 0 and RegenVp.Progress(100, 95) == 0.5 and RegenVp.Progress(100, 100) == 1
		and RegenVp.Progress(100, 120) == 1, "P10 barre : 0 à la casse, 0,5 à 5 s, 1 à 10 s et après")
	check(RegenVp.Left(100, 93) == 7 and RegenVp.Left(100, 101) == 0, "P11 secondes restantes : 7, puis 0 (jamais négatif)")
	-- Joueur pris dans la vitre (vitre du magasin A, Bounds au centre (65, 6, 45)).
	local cf, size, center = CFrame.new(65, 5, 30.75), Vector3.new(20, 10, 0.5), Vector3.new(65, 6, 45)
	local to, out = RegenVp.Unstick(cf, size, center, Vector3.new(65, 3, 31), Vector3.new(0, 0, -4))
	check(to ~= nil and out == true and math.abs(to.Z - 28) < 1e-6 and to.X == 65 and to.Y == 3,
		"P12 dans la vitre, en train de sortir (vers −z) : posé dehors en z = 28 (" .. tostring(to) .. ")")
	to, out = RegenVp.Unstick(cf, size, center, Vector3.new(65, 3, 30.6), Vector3.new(0, 0, 4))
	check(to ~= nil and out == false and math.abs(to.Z - 33.5) < 1e-6, "P13 en train d'entrer (vers +z) : posé dedans en z = 33,5 (" .. tostring(to) .. ")")
	to, out = RegenVp.Unstick(cf, size, center, Vector3.new(65, 3, 30.6), Vector3.new(0, 0, 0.2))
	check(to ~= nil and out == true and math.abs(to.Z - 28) < 1e-6, "P14 immobile, centre côté rue : posé dehors en z = 28")
	to, out = RegenVp.Unstick(cf, size, center, Vector3.new(65, 3, 31.2), Vector3.zero)
	check(to ~= nil and out == false and math.abs(to.Z - 33.5) < 1e-6, "P15 immobile, centre côté magasin : posé dedans en z = 33,5")
	check(RegenVp.Unstick(cf, size, center, Vector3.new(65, 3, 40), Vector3.zero) == nil, "P16 loin dans le magasin : rien")
	check(RegenVp.Unstick(cf, size, center, Vector3.new(65, 3, 28.9), Vector3.zero) == nil, "P17 à 1,85 stud devant : rien (pas dans la tranche)")
	check(RegenVp.Unstick(cf, size, center, Vector3.new(90, 3, 30.75), Vector3.zero) == nil, "P18 à côté de la vitrine (x = 90) : rien")
	check(RegenVp.Inside(CFrame.new(65, 6, 45), Vector3.new(28, 12, 26), Vector3.new(65, 3, 30), 3) == true
		and RegenVp.Inside(CFrame.new(65, 6, 45), Vector3.new(28, 12, 26), Vector3.new(65, 3, 28.5), 3) == false,
		"P19 « dans le magasin » : Bounds agrandi de 3 studs (z 29 à 61)")
elseif SVP == "allume" or SVP == "coupe" then
	section(`{SVP} : vitrine d'un magasin PNJ cassée`)
	advance(2)
	local windowId = WINDOW_A:GetAttribute("WindowId")
	local SP = Guard._ShutterPass
	if SP then
		SP.Sync()
	end
	local P = thief(speedFor(30))
	local before = serverNow()
	ensureOpen(P, STORE_A)
	local regenAt = STORE_A:GetAttribute("WindowRegenAt")
	print(string.format("  mesure %s : casse à %.2f, WindowRegenAt %s", SVP, before, fmtN(regenAt)))
	check(WINDOW_A:GetAttribute("Broken") == true and STORE_A:GetAttribute("HeistOpen") == true, "A1 vitrine cassée, magasin ouvert")
	-- Intrus : entre, sort (fermé pour lui), revient dedans et y reste.
	place(P, Vector3.new(65, 3, 45))
	advance(0.5)
	place(P, Vector3.new(65, 3, 20))
	advance(0.5)
	local closedAttr = P:GetAttribute("ClosedStores")
	local Q = thief(speedFor(30))
	place(Q, Vector3.new(65, 3, 45))
	advance(0.3)
	if ONVP then
		check(type(regenAt) == "number" and regenAt - before >= 10 and regenAt - before <= 10.3,
			"A2 décompte : fin à 10 s de la casse (" .. fmtN(if type(regenAt) == "number" then regenAt - before else nil) .. " s)")
		check(closedAttr == nil, "A3 sorti du magasin : pas de rideau local (ClosedStores absent)")
		local ejected = advanceTo(regenAt - 0.3, Q)
		check(WINDOW_A:GetAttribute("Broken") == true and STORE_A:GetAttribute("WindowRegenAt") == regenAt, "A4 à 9,7 s : vitrine encore cassée, décompte en cours")
		ejected = advanceTo(regenAt + 0.3, Q) or ejected
		local hp = lastHP(windowId)
		print(string.format("  mesure allume : à 10,3 s, Broken %s, CanCollide %s, Transparency %s, dernier WindowHP %s / %s",
			tostring(WINDOW_A:GetAttribute("Broken")), tostring(WINDOW_A.CanCollide), tostring(WINDOW_A.Transparency),
			fmtN(hp and hp.args[2]), fmtN(hp and hp.args[3])))
		check(WINDOW_A:GetAttribute("Broken") == false and WINDOW_A.CanCollide == true and WINDOW_A.Transparency == 0,
			"A5 à 10,3 s : vitrine entière (solide, visible)")
		check(hp ~= nil and hp.args[2] == hp.args[3] and hp.args[3] > 0 and WINDOW_A:GetAttribute("MaxHP") == hp.args[3],
			"A6 PV pleins (WindowHP = PV max)")
		check(STORE_A:GetAttribute("WindowRegenAt") == nil, "A7 décompte retiré")
		check(not ejected and insideA(Q), "A8 intrus resté dedans : jamais sorti de force")
		advanceTo(serverNow() + 20, Q)
		print(string.format("  mesure allume : 30 s après la casse, rideau au plus bas y = %.2f (levé 15), Q dedans %s, HeistOpen %s",
			lowestShutter, tostring(insideA(Q)), tostring(STORE_A:GetAttribute("HeistOpen"))))
		check(lowestShutter >= 14.99, "A9 le rideau ne descend jamais (y ≥ 15 pendant 30 s)")
		check(insideA(Q) and STORE_A:GetAttribute("HeistOpen") == true and Q:GetAttribute("ClosedStores") == nil,
			"A10 30 s après : intrus toujours dedans, magasin ouvert pour lui, aucun rideau local")
		check(WINDOW_A:GetAttribute("Broken") == false, "A11 vitrine toujours entière (aucune attente de réouverture)")
		-- Recassée par P (dehors) alors que Q est encore dedans : nouveau chrono, nouveau décompte.
		local endsBefore = STORE_A:GetAttribute("HeistEndsAt")
		local again = serverNow()
		breakStore(P, STORE_A)
		local regen2 = STORE_A:GetAttribute("WindowRegenAt")
		local ends2 = STORE_A:GetAttribute("HeistEndsAt")
		print(string.format("  mesure allume : recasse à %.2f, HeistEndsAt %s → %s, WindowRegenAt %s", again, fmtN(endsBefore), fmtN(ends2), fmtN(regen2)))
		check(WINDOW_A:GetAttribute("Broken") == true, "A12 vitrine de nouveau cassable : recassée")
		check(type(ends2) == "number" and ends2 >= again + 9.9, "A13 nouveau chrono à la recasse (magasin resté ouvert)")
		check(type(regen2) == "number" and regen2 - again >= 10 and regen2 - again <= 10.3, "A14 nouveau décompte de 10 s")
		advanceTo(regen2 + 0.3)
		check(WINDOW_A:GetAttribute("Broken") == false, "A15 refaite 10 s après la recasse")
		-- Tout le monde dehors : le magasin se ferme, toujours sans rideau.
		place(Q, Vector3.new(65, 3, 15))
		advanceTo(serverNow() + 3)
		check(STORE_A:GetAttribute("HeistOpen") == false and lowestShutter >= 14.99, "A16 magasin vide : fermé, rideau levé")
		-- Vigiles : vitrines dans GuardShutter, avec leur chemin.
		local state = SP and SP.GetState()
		local modifier = WINDOW_A:FindFirstChild("GuardShutterPath")
		print(string.format("  mesure allume : vitrine A %s, B %s, %s pièce(s) de vitrine", tostring(WINDOW_A.CollisionGroup),
			tostring(STORE_B:FindFirstChild("Window").CollisionGroup), tostring(state and state.Windows)))
		check(WINDOW_A.CollisionGroup == "GuardShutter" and STORE_B:FindFirstChild("Window").CollisionGroup == "GuardShutter"
			and state ~= nil and state.Windows == 2, "A17 vigiles : les deux vitrines dans GuardShutter (traversées par « Guards »)")
		check(COLLIDABLE["GuardShutter|Guards"] == false and (COLLISION_GROUPS.Players ~= true or COLLIDABLE["GuardShutter|Players"] ~= false),
			"A18 GuardShutter : les vigiles passent, les joueurs butent (sortie des joueurs sur leur client)")
		check(modifier ~= nil and modifier.PassThrough == true, "A19 chemin des vigiles permis à travers la vitrine (PathfindingModifier)")
		-- Coupé en jeu : les vitrines seules reviennent à Default.
		local realOn = Guard._Switch.On
		Guard._Switch.On = function(name)
			if name == "NpcWindowRegen" then
				return false
			end
			return realOn(name)
		end
		SP.Sync()
		check(WINDOW_A.CollisionGroup == "Default" and SHUTTER_A.CollisionGroup == "GuardShutter" and SP.GetState().Windows == 0,
			"A20 coupé en jeu : vitrines rendues à Default, rideau toujours traversé (GuardThroughShutter)")
		Guard._Switch.On = realOn
	else
		check(regenAt == nil, "C1 coupé : pas de décompte (WindowRegenAt absent)")
		check(type(closedAttr) == "string", "C2 coupé : sorti du magasin, rideau local publié (ClosedStores = " .. tostring(closedAttr) .. ")")
		place(Q, Vector3.new(65, 3, 15)) -- magasin vide : il se ferme à la fin du chrono
		advanceTo(before + 10.5)
		check(WINDOW_A:GetAttribute("Broken") == true, "C3 coupé : à 10,5 s, vitrine encore cassée")
		local rebuiltAt = nil
		while serverNow() < before + 45 do
			advance(FRAME)
			lowestShutter = math.min(lowestShutter, SHUTTER_A.Position.Y)
			if rebuiltAt == nil and WINDOW_A:GetAttribute("Broken") ~= true then
				rebuiltAt = serverNow() - before
			end
		end
		print(string.format("  mesure coupe : rideau au plus bas y = %.2f, vitrine refaite à %s s", lowestShutter, fmtN(rebuiltAt)))
		check(lowestShutter < 10, "C4 coupé : le rideau est descendu (magasin fermé)")
		check(rebuiltAt ~= nil and rebuiltAt >= 29.5, "C5 coupé : vitrine refaite 30 s après la casse au plus tôt (" .. fmtN(rebuiltAt) .. ")")
		check(WINDOW_A.CollisionGroup == "Default" and (SP == nil or SP.GetState().Windows == 0), "C6 coupé : vitrine hors de GuardShutter")
	end
elseif SVP == "coince" then
	section("coince : joueur pris dans la vitre qui revient")
	check(sharedModule("Config/Balance").Heist.Duration == 14, "K0 banc : chrono du braquage à 14 s (entrée encore permise à 10 s)")
	advance(2)
	local cases = {
		{ name = "sort", from = 31.6, goal = Vector3.new(65, 3, 10), expect = "dehors" },
		{ name = "entre", from = 29.9, goal = Vector3.new(65, 3, 50), expect = "dedans" },
		{ name = "immobile", from = 30.9, goal = nil, expect = "dedans" },
	}
	for index, case in cases do
		local P = thief(speedFor(30))
		local before = serverNow()
		ensureOpen(P, STORE_A)
		local regenAt = STORE_A:GetAttribute("WindowRegenAt")
		check(type(regenAt) == "number", `K{index}a {case.name} : décompte posé`)
		if type(regenAt) ~= "number" then
			continue
		end
		place(P, Vector3.new(65, 3, 45))
		advanceTo(regenAt - 0.6)
		place(P, Vector3.new(65, 3, case.from))
		if case.goal then
			walk(P, case.goal, 1.5)
		else
			stop(P)
		end
		advanceTo(regenAt + 2 * FRAME)
		stop(P)
		local root = rootOf(P)
		local z = root.Position.Z
		local plane = math.abs(z - 30.75)
		local side = if z < 30.75 then "dehors" else "dedans"
		print(string.format("  mesure coince %s : parti de z = %.2f, après la vitre refaite z = %.2f (%s, %.2f stud du plan), Broken %s",
			case.name, case.from, z, side, plane, tostring(WINDOW_A:GetAttribute("Broken"))))
		check(WINDOW_A:GetAttribute("Broken") == false, `K{index}b {case.name} : vitrine refaite`)
		check(side == case.expect and plane >= 0.25 + 1.5, `K{index}c {case.name} : posé {case.expect}, hors de la tranche de la vitre ({string.format("%.2f", plane)} stud du plan)`)
		place(P, Vector3.new(65, 3, 10))
		local limit = serverNow() + 8 -- chrono de 14 s du banc : il finit au plus 4 s après la vitre refaite
		while serverNow() < limit and STORE_A:GetAttribute("HeistOpen") == true do
			advance(FRAME)
		end
		check(STORE_A:GetAttribute("HeistOpen") == false and SHUTTER_A.Position.Y >= 14.99,
			`K{index}d {case.name} : magasin vide refermé à la fin du chrono, sans rideau`)
		local _ = before
	end
end

print(string.format("%d vérification(s), %d échec(s)", CHECKS, FAILS))
