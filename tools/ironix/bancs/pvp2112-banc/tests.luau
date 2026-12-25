--!nocheck
-- Banc pvp2112 (Cantin 21/12, réserve, lot 4). SCENARIO : « on », « off » (les trois interrupteurs coupés), « mut-<nom> » (« on »
-- avec une ligne du vrai code cassée exprès : run.sh attend au moins un échec). Voir run.sh.
-- Attendus écrits à la main : 15 min = 900 s de jeu, 60 s d'interdiction, 2 s d'étourdissement, poussée 16 / 6 studs/s, 0,15 s.

-- `n` studs devant la porte, côté rue.
local function S0(S, n)
	return S.front * -n
end
CLASS_EVENTS.TriggerEnded = true -- L-1051 : absent du faux Roblox d'a32 (PvPController, StealFirstCome)
local MUTANT = string.match(SCENARIO, "^mut%-(.+)$")
local ON = SCENARIO ~= "off"
local PLACE = SCENARIO == "place" or MUTANT == "bouge" or MUTANT == "cote" -- L-986 (22/12) : la cible ne bouge plus
local function patch(key, from, to)
	local source = string.gsub(SOURCES[key], "\r", "")
	local at, stop = string.find(source, from, 1, true)
	assert(at, `patch introuvable dans {key} : {from}`)
	SOURCES[key] = string.sub(source, 1, at - 1) .. to .. string.sub(source, stop + 1)
end
local function setFeature(name, value)
	local key = "shared/Config/Features.luau"
	local text, n = string.gsub(SOURCES[key], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1, `Features.{name} introuvable ({n})`)
	SOURCES[key] = text
end
for _, name in { "BeginnerRobShield", "RobBanDistinct", "SafeZoneBat" } do
	setFeature(name, ON)
	setFeature(name .. "Dev", false)
end
setFeature("SafeHitInPlace", PLACE)
setFeature("SafeHitInPlaceDev", false)
for _, name in { "ShopLock", "ShopLockGate", "BatFreePvP", "ThiefHitByAnyone", "TutorialSafe", "ShopAttackerMark" } do
	setFeature(name, true)
end
local PVP, BAT = "server/Services/PvPService.luau", "server/Services/BatService.luau"
local MUTANTS = {
	porte = { PVP, "if beginnerSafe(victim) then\n\t\t\tnotice(", "if false then\n\t\t\tnotice(" },
	prise = { PVP, "if beginnerSafe(victim) then\n\t\treturn", "if false then\n\t\treturn" },
	duree = { PVP, "played < PvP.BeginnerRobShieldDuration", "played < 600" },
	casse = { PVP, "data.BrokePlayerDoor = true", "local _ = data" },
	grille = { "client/Controllers/ShopLockGateController.luau", "if Features.RobBanDistinct == true or", "if false and" },
	tapis = { BAT, 'if says(training, "IsTraining", target)', 'if false and says(training, "IsTraining", target)' },
	etourdi = { BAT, "knockback(target.root, direction, Bat.SafePush)", 'knockback(target.root, direction, Bat.SafePush) stun(player, "Stun")' },
	bouge = { BAT, "player:SetAttribute(PUSH_SIDE_ATTRIBUTE,", "knockback(target.root, direction, Bat.SafePush) player:SetAttribute(PUSH_SIDE_ATTRIBUTE," },
	cote = { BAT, 'if from:Dot(target.root.CFrame.RightVector) > 0 then "Right"', 'if from:Dot(target.root.CFrame.RightVector) < 0 then "Right"' },
	priorite = { BAT, 'elseif usage == "Push" then 0 else 1', 'elseif usage == "Push" then 1 else 1' },
}
if MUTANT then
	patch(table.unpack((assert(MUTANTS[MUTANT], "mutant inconnu"))))
end

SOURCES["stub/TelemetryService"] = "local T = {} function T.LogEconomy() end function T.LogEvent() end return T"
SOURCES["stub/TutorialService"] = "local T = {} function T.IsActive(p) return IN_TUTO[p] == true end return T"
SOURCES["stub/TrainingService"] = "local T = {} function T.IsTraining(p) return ON_TREADMILL[p] == true end return T"
-- Temps de jeu cumulé (profil + session) : PLAYED[joueur], sinon celui du profil.
SOURCES["stub/NightCycleService"] = [==[
local N = { Priority = 115 }
function N.IsShielded(player) return SHIELDED[player] == true end
function N.GetShieldPlayed(player)
	local data = STORE[player.UserId]
	return PLAYED[player] or (data and data.Lifetime.PlaySeconds)
end
return N
]==]
IN_TUTO, ON_TREADMILL, PLAYED = {}, {}, {}
moduleScript(SERVICES, "TelemetryService", "stub/TelemetryService")
moduleScript(SERVICES, "TutorialService", "stub/TutorialService")
moduleScript(SERVICES, "TrainingService", "stub/TrainingService")
moduleScript(SERVICES, "SkillTreeService", "server/Services/SkillTreeService.luau")
moduleScript(folder(SERVICES, "PvP"), "ShopAttack", "server/Services/PvP/ShopAttack.luau")
moduleScript(SERVICES:FindFirstChild("PvP"), "RobRules", "server/Services/PvP/RobRules.luau")

startServer()
-- Le client de `player` : ses propres copies de PvPController et ShopLockGateController (vrai code).
local function clientOf(player)
	local controllers = folder(folder(CONTROLLERS.Parent, "Of" .. player.Name), "Controllers")
	Players.LocalPlayer = player
	local panel = requireModule(moduleScript(controllers, "PvPController", "client/Controllers/PvPController.luau"), "client")
	local gate = requireModule(moduleScript(controllers, "ShopLockGateController", "client/Controllers/ShopLockGateController.luau"), "client")
	taskLib.spawn(panel.Start)
	taskLib.spawn(gate.Start)
	advance(0.5)
	return {
		status = function(plot)
			local text = panel.GetPanelText(plot)
			return text and text.Status
		end,
		gate = function(plot)
			local entry = gate.GetGates()[plot.Name]
			return entry ~= nil and entry.Shut
		end,
	}
end
local function profile(seconds, victim)
	local data = if victim then victimProfile() else newProfile()
	data.Lifetime.PlaySeconds = seconds
	return data
end
local NEW_TEXT = "NEW PLAYER · CAN'T BE ROBBED YET"
local REFUSED = "This player is new: you can't rob them yet!"
local OVER = "New player protection is over: other players can rob your shop now!"

local GRAB = sharedModule("Config/PvP").StealGrabTime
local function phasedSteal(thief, plot, slot)
	standBy(thief, plot, slot)
	local index = plot:GetAttribute("PlotIndex")
	fireAs(thief, "StealItem", index, slot, "Begin")
	advance(GRAB + 0.1)
	fireAs(thief, "StealItem", index, slot, "End")
	flush()
	return CarryService.IsCarrying(thief)
end
section("1. débutant : porte et objets protégés")
local bob = join("Bob", profile(3600)) -- compte ancien
local ada = join("Ada", profile(0, true)) -- débutante
advance(1)
local plotA, plotB = shopOf(ada), shopOf(bob)
local bobClient = clientOf(bob)
local SA = refsOfShop(plotA)
moveTo(bob, SA.outside + S0(SA, 3))
advance(0.6)
check((plotA:GetAttribute("NewPlayerShield") == true) == ON, "attribut NewPlayerShield sur la parcelle d'Ada (allumé seulement)")
check(plotB:GetAttribute("NewPlayerShield") == nil, "compte ancien (1 h de jeu) : pas de protection")
check((bobClient.status(plotA) == NEW_TEXT) == ON, `panneau d'Ada chez Bob : « {bobClient.status(plotA)} »`)
check(PvPService.IsBeginnerProtected(ada) == ON and not PvPService.IsBeginnerProtected(bob), "IsBeginnerProtected (lot 5)")
local broken = breakDoor(bob, plotA, 120)
if ON then
	check(not broken, "porte d'Ada intacte après 120 coups")
	check(#notifies(bob, REFUSED) >= 1, "message à Bob")
	PLAYED[ada] = 899
	check(not breakDoor(bob, plotA, 120), "899 s de jeu : encore protégée")
	-- Porte ouverte de force : la prise est refusée aussi.
	local real = WindowService.CanBeHit
	WindowService.CanBeHit = function() return true end
	check(breakDoor(bob, plotA, 300), "porte cassée de force (le banc contourne la règle)")
	WindowService.CanBeHit = real
	check(not phasedSteal(bob, plotA, 1), "prise refusée")
	PLAYED[ada] = 900
	advance(1)
	check(plotA:GetAttribute("NewPlayerShield") == nil and #notifies(ada, OVER) == 1, "900 s : protection finie, Ada prévenue une fois")
	check(WindowService.IsBroken(windowIdOf(plotA)) or breakDoor(bob, plotA, 300), "900 s : porte cassable")
else
	check(broken, "coupé : porte cassée comme avant")
	check(#notifies(bob, REFUSED) == 0 and #notifies(ada, OVER) == 0, "coupé : aucun message")
end
check(phasedSteal(bob, plotA, 1), "Bob vole un objet")
CarryService.Fail(bob, "Bat")
advance(0.5)
check(STORE[bob.UserId].BrokePlayerDoor == nil, "compte ancien : rien écrit dans le profil")

section("2. débutant qui casse la porte d'un autre joueur")
local cy = join("Cy", profile(60, true))
advance(1)
local plotC = shopOf(cy)
if ON then
	local forced = WindowService.CanBeHit
	WindowService.CanBeHit = function() return true end
	breakDoor(bob, plotC, 300)
	WindowService.CanBeHit = forced
	check(not phasedSteal(bob, plotC, 1), "porte ouverte de force : prise refusée chez Cy")
	check(plotC:GetAttribute("NewPlayerShield") == true, "Cy protégée")
end
breakDoor(cy, plotB, 5)
check(STORE[cy.UserId].BrokePlayerDoor == nil and PvPService.IsBeginnerProtected(cy) == ON, "5 coups sans casser : encore protégée")
check(breakDoor(cy, plotB, 300), "Cy casse la porte de Bob")
advance(1)
check((STORE[cy.UserId].BrokePlayerDoor == true) == ON, "profil : BrokePlayerDoor écrit (allumé seulement)")
check(plotC:GetAttribute("NewPlayerShield") == nil and #notifies(cy, OVER) == (if ON then 1 else 0), "protection de Cy finie, elle est prévenue")
check(WindowService.IsBroken(windowIdOf(plotC)) or breakDoor(bob, plotC, 300), "la porte de Cy se casse")

section("3. interdiction de revoler (un seul joueur) et vrai verrou (tous)")
local dan = join("Dan", profile(3600))
giveBat(ada)
giveBat(bob)
giveBat(cy)
giveBat(dan)
local danClient = clientOf(dan)
local function swing(hitter, target, gap)
	local p = rootOf(target).Position
	moveTo(hitter, p + Vector3.new(gap or 3, 0, 0), Vector3.new(-1, 0, 0))
	if not holdsBat(hitter) then
		humanoidOf(hitter):EquipTool(batOf(hitter))
	end
	advance(0.9)
	fireAs(hitter, "SwingBat")
	flush()
end
advance(4)
check(WindowService.IsBroken(windowIdOf(plotA)) or breakDoor(bob, plotA, 300), "Bob recasse la porte d'Ada")
moveTo(bob, SA.center)
advance(0.3)
swing(ada, bob)
advance(3)
local left = PvPService.GetRobCooldown(bob, plotA)
check(left > 50 and left <= 60, `Bob frappé chez Ada : interdit 60 s (reste {math.ceil(left)})`)
check(PvPService.GetRobCooldown(dan, plotA) == 0 and plotA:GetAttribute("LockedUntil") == nil, "Dan pas interdit, et aucun verrou posé sur la parcelle")
moveTo(bob, SA.outside + S0(SA, 5))
moveTo(dan, SA.outside + S0(SA, 5) + Vector3.new(5, 0, 0))
advance(0.6)
-- Cause du bug : même grille que le verrou, chez Bob seul, sans aucun verrou.
check(bobClient.gate(plotA) == not ON, if ON then "Bob : plus de grille de verrou" else "avant : grille de verrou chez Bob seul (le bug)")
check(not danClient.gate(plotA), "Dan : pas de grille")
local s = bobClient.status(plotA) or ""
check(string.match(s, if ON then "^You can't rob this shop: 0:%d%d$" else "^ROB AGAIN IN %d+s$") ~= nil, `panneau chez Bob : « {s} »`)
check(danClient.status(plotA) == nil or danClient.status(plotA) == "OPEN", `panneau chez Dan : « {danClient.status(plotA)} »`)
WindowService.Rebuild(windowIdOf(plotA))
ada:SetAttribute("LockReadyAt", nil)
moveTo(ada, SA.outside + S0(SA, 2))
fireAs(ada, "LockShop")
flush()
advance(0.6)
check(plotA:GetAttribute("LockedUntil") ~= nil, "Ada verrouille sa boutique")
check(bobClient.gate(plotA) and danClient.gate(plotA), "vrai verrou : grille chez Bob et chez Dan")
check(string.match(danClient.status(plotA) or "", "^LOCKED %d+s$") ~= nil, `verrou chez Dan : « {danClient.status(plotA)} »`)
if ON then
	check(bobClient.status(plotA) == danClient.status(plotA), "vrai verrou : même texte chez Bob, pourtant interdit")
end
local eve = join("Eve", profile(3600)) -- arrive pendant le verrou
local eveClient = clientOf(eve)
moveTo(eve, SA.outside + S0(SA, 5))
advance(0.6)
check(eveClient.gate(plotA), "arrivée pendant le verrou : grille chez Eve")
for _, p in { bob, dan, eve } do
	check(not breakDoor(p, plotA, 15), `verrou : coups de {p.Name} refusés par le serveur`)
end
leave(eve)

section("4. coups de batte en zone safe")
local HUB_A, HUB_B = Vector3.new(0, 3, 0), Vector3.new(400, 3, 0) -- zone safe ; dehors
local heard = {}
BatService.OnHit(function(_, target, usage)
	table.insert(heard, { target = target, usage = usage })
end)
local function pushOf(p)
	local attachment = rootOf(p):FindFirstChild("BatKnockback")
	return attachment and attachment:FindFirstChildOfClass("LinearVelocity")
end
moveTo(ada, HUB_A + Vector3.new(0, 0, 60))
moveTo(cy, HUB_A + Vector3.new(0, 0, -60))
advance(40) -- étourdissements, marques et verrou finis
moveTo(bob, HUB_A)
swing(dan, bob)
local mover = pushOf(bob)
check((mover ~= nil) == (ON and not PLACE), if PLACE then "Bob touché sans être déplacé" else "Dan pousse Bob dans le hub (allumé seulement)")
check((bob:GetAttribute("BatPush") ~= nil) == ON, "attribut BatPush : coup compté (allumé seulement)")
check((bob:GetAttribute("BatPushSide") ~= nil) == PLACE, "attribut BatPushSide (sur place seulement)")
if PLACE then
	-- Dan frappe de face, du côté droit de Bob puis du gauche : place, vitesse et côté.
	for _, case in { { Vector3.new(4, 0, 0), "Right" }, { Vector3.new(-4, 0, 0), "Left" } } do
		advance(1)
		moveTo(bob, HUB_A, Vector3.new(0, 0, -1)) -- regarde vers -Z : sa droite est +X
		moveTo(dan, HUB_A + case[1], -case[1].Unit)
		if not holdsBat(dan) then
			humanoidOf(dan):EquipTool(batOf(dan))
		end
		local place = rootOf(bob).Position
		fireAs(dan, "SwingBat")
		flush()
		check(bob:GetAttribute("BatPushSide") == case[2], `côté touché : {bob:GetAttribute("BatPushSide")} (attendu {case[2]})`)
		advance(0.5)
		check((rootOf(bob).Position - place).Magnitude < 1e-3 and pushOf(bob) == nil, "Bob n'a pas bougé")
	end
end
if ON and mover then
	local v = mover.VectorVelocity
	check(math.abs(v.X + 16) < 1e-3 and math.abs(v.Y - 6) < 1e-3, `poussée légère : {v.X}, {v.Y} (attendu -16, 6)`)
	check(type(bob:GetAttribute("BatPush")) == "number", "attribut BatPush (son chez les clients)")
end
check(bob:GetAttribute("BatStun") == nil and not BatService.IsStunned(bob) and not BatService.IsRagdolled(bob), "ni étourdi ni en ragdoll")
check((walkSpeed(bob) or 0) > 0, "vitesse gardée")
check(#heard == 0, "aucun écouteur prévenu (ni défense ni statistique)")
advance(0.5)
check(pushOf(bob) == nil, "poussée finie")
for _, case in { { "la cible est sur le tapis", bob, ON_TREADMILL }, { "le frappeur est sur le tapis", dan, ON_TREADMILL }, { "la cible est dans le tuto", bob, IN_TUTO }, { "le frappeur est dans le tuto", dan, IN_TUTO } } do
	case[3][case[2]] = true
	moveTo(bob, HUB_A)
	local counted = bob:GetAttribute("BatPush")
	swing(dan, bob)
	check(bob:GetAttribute("BatPush") == counted and pushOf(bob) == nil, `refusé : {case[1]}`)
	case[3][case[2]] = nil
	advance(0.3)
end
-- Porteur d'un objet de magasin : rien ne tombe.
local payload = { Kind = "NPCItem", ItemId = "Z1_Donut", Rarity = "Common", Zone = 1, StoreId = "S", SlotId = "1", Luck = 1 }
local started = CarryService.StartCarry(bob, payload)
check(started ~= false and CarryService.IsCarrying(bob), "Bob porte un objet de magasin")
moveTo(bob, HUB_A)
advance(1)
local countedBefore = bob:GetAttribute("BatPush")
swing(dan, bob)
check((bob:GetAttribute("BatPush") ~= countedBefore) == ON and (pushOf(bob) ~= nil) == (ON and not PLACE), "porteur : touché")
check(CarryService.IsCarrying(bob), "il garde son objet")
advance(0.5)
CarryService.Fail(bob, "Bat")
advance(0.3)
-- À cheval sur la limite : refusé, comme avant.
moveTo(bob, Vector3.new(298.5, 3, 0))
advance(1)
countedBefore = bob:GetAttribute("BatPush")
swing(dan, bob, 3)
check(bob:GetAttribute("BatPush") == countedBefore and pushOf(bob) == nil and not BatService.IsStunned(bob), "frappeur dehors, cible en zone safe : refusé comme avant")
-- Couloir : le coup libre d'avant.
moveTo(bob, HUB_B)
swing(dan, bob)
check(BatService.IsStunned(bob) and heard[#heard] and heard[#heard].usage == "Free", "couloir : coup libre inchangé (assommé)")
advance(4)
-- Défense de sa boutique d'abord, même si un passant est plus près.
local intruderAt = SA.center
check(breakDoor(cy, plotA, 300), "Cy casse la porte d'Ada")
moveTo(cy, intruderAt)
moveTo(ada, intruderAt + Vector3.new(5, 0, 0), Vector3.new(-1, 0, 0))
moveTo(bob, HUB_A)
local count = #heard
if not holdsBat(ada) then
	humanoidOf(ada):EquipTool(batOf(ada))
end
advance(0.9)
fireAs(ada, "SwingBat")
flush()
check(#heard == count + 1 and heard[#heard].target == cy and heard[#heard].usage == "Intruder" and BatService.IsStunned(cy), "Ada frappe l'intruse Cy : défense inchangée, étourdie")
advance(4)
-- Bob marqué rouge (il a frappé la porte d'Ada), Dan passant plus près d'Ada que lui.
WindowService.Rebuild(windowIdOf(plotA))
advance(60) -- fin de l'interdiction de Bob
breakDoor(bob, plotA, 2)
moveTo(bob, HUB_A)
moveTo(dan, HUB_A + Vector3.new(2, 0, 0))
moveTo(ada, HUB_A + Vector3.new(4.5, 0, 0), Vector3.new(-1, 0, 0))
if not holdsBat(ada) then
	humanoidOf(ada):EquipTool(batOf(ada))
end
advance(0.9)
count = #heard
fireAs(ada, "SwingBat")
flush()
check(#heard == count + 1 and heard[#heard].target == bob and heard[#heard].usage == "Intruder", "le « rouge » passe avant le passant plus proche")

section("sortie")
check(not logHas("tick", "WARN"), "aucune étape en erreur")
check(not logHas("PvPController]", "WARN") and not logHas("ShopLockGateController]", "WARN"), "contrôleurs sans erreur")
summary(`scénario {SCENARIO}`)
