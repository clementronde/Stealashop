--!nocheck
-- Banc defenses (22/12) : voir run.sh. Attentes en littéraux : arrêts de 1 s (colle) et 1,5 s (banane, portique), 3 s sans piège
-- après un autre arrêt, voleur chargé à 34 studs/s et joueur à 40 en zone safe, HumanoidRootPart à 3,19 studs du sol (relevé
-- des rigs R15 de la place), zones de 3 et 4,5 studs de haut.

local FEATURES = "shared/Config/Features.luau"
local function setFeature(name, value, optional)
	local text, n = string.gsub(SOURCES[FEATURES], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1 or (optional and n == 0), `Features.{name} introuvable ({n})`)
	SOURCES[FEATURES] = text
end
local function both(name, value)
	setFeature(name, value)
	setFeature(name .. "Dev", value, true)
end
local ON, OLD = SCENARIO == "on", SCENARIO == "ancien"
setFeature("Traps", ON or OLD)
setFeature("NewTraps", false)
setFeature("TrapsThiefOnly", ON, true)
setFeature("TrapsThiefOnlyDev", false, true)
setFeature("TrapsDev", false)
setFeature("NewTrapsDev", false)
for _, name in { "SafeZoneSpeed", "ShopLock", "LockTrapGame", "LockBrokenDoor", "LockNoCooldown", "LockNoGap" } do
	both(name, true)
end
for _, name in { "OwnerWindowExit", "LongLockFactor", "LockPlusFive", "ShopLockFloorButton", "LockShopServerRange", "ShopInsideBackWall" } do
	both(name, false)
end

-- Défauts posés dans les sources (mutants.sh).
local TRAP = "server/Services/TrapService.luau"
local function mutate(from, to)
	local at, stop = string.find(SOURCES[TRAP], from, 1, true)
	assert(at ~= nil, `mutant {MUTANT} : « {from} » introuvable`)
	assert(string.find(SOURCES[TRAP], from, stop, true) == nil, `mutant {MUTANT} : « {from} » trouvé deux fois`)
	SOURCES[TRAP] = string.sub(SOURCES[TRAP], 1, at - 1) .. to .. string.sub(SOURCES[TRAP], stop + 1)
end
if MUTANT == "visiteur" then
	mutate("elseif thievesOnly and (candidate.Victim == nil or", "elseif thievesOnly and (false and")
elseif MUTANT == "pieds" then
	mutate("testPoint(root, thievesOnly)", "root.Position")
elseif MUTANT == "deuxfois" then
	mutate("if caughtInTheft[player] or (last", "if (last")
	mutate("candidate.Victim ~= owner or caughtInTheft[player])", "candidate.Victim ~= owner)")
elseif MUTANT == "batte" then
	mutate("or says(\"BatService\", \"IsStunned\", player)", "")
	mutate("or says(\"BatService\", \"IsRagdolled\", player)", "")
elseif MUTANT == "repit" then
	mutate("(last ~= nil and now - last < Traps.StunGrace)", "false")
elseif MUTANT == "verrou" then
	mutate("return player:GetAttribute(LOCK_TRAP_ATTRIBUTE) ~= nil", "return false")
elseif MUTANT == "ralenti" then
	mutate("if trap.SlowTime <= 0 or thiefOnly() then", "if trap.SlowTime <= 0 then")
elseif MUTANT == "ancien" then
	mutate("return features.TrapsThiefOnly == true", "return true")
elseif MUTANT == "coupe" then
	mutate("return SkillTree.DefenseOn(\"Traps\")", "return true")
elseif MUTANT ~= "" then
	error("mutant inconnu : " .. MUTANT)
end

SOURCES["stub/TelemetryService"] = [==[
local TelemetryService = {}
function TelemetryService.LogEconomy() end
function TelemetryService.LogEvent() end
return TelemetryService
]==]
SOURCES["stub/MonetizationService"] = [==[
local MonetizationService = {}
function MonetizationService.HasPass(player, key)
	return false
end
return MonetizationService
]==]
moduleScript(SERVICES, "TelemetryService", "stub/TelemetryService")
moduleScript(SERVICES, "MonetizationService", "stub/MonetizationService")
for _, name in { "SkillTreeService", "GlassThrowService", "LockTrapService", "TrapService" } do
	moduleScript(SERVICES, name, `server/Services/{name}.luau`)
end
moduleScript(CONTROLLERS, "TrapController", "client/Controllers/TrapController.luau")
SOURCES["stub/Physics"] = [==[
return game:GetService("PhysicsService")
]==]
local Physics = requireModule(moduleScript(folder(ServerScriptService, "BancAide"), "Physics", "stub/Physics"), "server")
Physics.GetRegisteredCollisionGroups = function()
	local list = {}
	for name in COLLISION_GROUPS do
		table.insert(list, { name = name })
	end
	return list
end
Physics.CollisionGroupsAreCollidable = function(_, a, b)
	return COLLIDABLE[a .. "|" .. b] ~= false
end

-- Pièges aux tailles relevées dans la place DEV (22/12) : TriggerZone du bas du piège vers le haut.
local trapsFolder = folder(ASSETS, "Traps")
for id, size in {
	GlueMat = Vector3.new(3.2, 3, 3.2),
	NetBox = Vector3.new(3.4, 3.5, 3.4),
	AlarmGate = Vector3.new(2.6, 4.5, 1.2),
	BananaPeel = Vector3.new(3.2, 3, 3.2),
	TrapDoor = Vector3.new(3, 3, 3),
} do
	local model = make("Model", { Name = "TRAP_" .. id })
	local base = make("Part", { Name = "Base", Anchored = true, CanCollide = true, Size = Vector3.new(3, 0.2, 3), CFrame = CFrame.new(0, 0.1, 0), PivotOffset = CFrame.new(0, -0.1, 0) }, model)
	model.PrimaryPart = base
	make("Part", { Name = "TriggerZone", Anchored = true, CanCollide = false, Transparency = 1, Size = size, CFrame = CFrame.new(0, size.Y / 2, 0) }, model)
	make("Model", { Name = "Armed" }, model)
	make("Model", { Name = "Triggered" }, model)
	model.Parent = trapsFolder
end
-- Emplacements en rangée, 3,5 studs derrière la porte (Z -36), comme dans la place ; le 4e est à côté de l'ouverture.
local SLOT_X = { -4, 0, 4, 9 }
for _, entry in SHOPS do
	local floor = entry.model:FindFirstChild("PlotFloor")
	for i, x in SLOT_X do
		local a = make("Attachment", { Name = string.format("TrapSlot_%02d", i) }, floor)
		a.CFrame = CFrame.new(x, 0.3 - 0.15, -36)
	end
end

startServer()
local SkillTreeService = serverModule("SkillTreeService")
local TrapService = serverModule("TrapService")
WindowService.GetPlotRegen = function()
	return 0
end

local adaProfile = victimProfile()
addItem(adaProfile, "v-six", "Z1_CanetteDeSoda", 6)
local ada = join("Ada", adaProfile)
local eve = join("Eve", newProfile())
local bob = join("Bob", newProfile())
for _, player in { ada, eve, bob } do
	giveBat(player)
end
advance(1.2)
startClient(eve)
advance(0.5)

local FEET = 3.19 -- HumanoidRootPart au-dessus du sol d'un R15 debout (HipHeight 2,19 + 1)
local Y = 0.3 + FEET
local function body(player)
	humanoidOf(player).HipHeight = 2.19
end
for _, player in { ada, eve, bob } do
	body(player)
end
for _, d in Workspace:GetDescendants() do
	if d:IsA("BasePart") and d.CollisionGroup == nil then
		d.CollisionGroup = "Default"
	end
end

local plot = shopOf(ada)
local S = refsOfShop(plot)
local H = refsOfShop(shopOf(eve))
local id = windowIdOf(plot)
local index = plot:GetAttribute("PlotIndex")
local function P(x, z)
	return S.origin * Vector3.new(x, Y, z)
end
local INSIDE, OUTSIDE = -30, -46
local adaData, eveData = DataService.Get(ada), DataService.Get(eve)

local function level(count)
	Workspace:SetAttribute("SkillTest", `Ada Traps {count}`)
	Workspace:SetAttribute("SkillTest", nil)
	advance(2.1) -- Traps.SyncInterval
end
local function traps()
	local ids = {}
	for _, trap in TrapService.GetTraps(plot) do
		table.insert(ids, trap.Id)
	end
	return table.concat(ids, ",")
end
-- Marche à la vraie vitesse du personnage (StatsService), image par image ; rend le temps passé et le temps arrêté.
local function walk(player, target)
	local spent, stopped = 0, 0
	local dt = 1 / 60
	while spent < 60 do
		local root = rootOf(player)
		local delta = target - root.Position
		if delta.Magnitude < 0.05 then
			break
		end
		local speed = walkSpeed(player)
		if speed <= 0 then
			stopped += dt
		else
			moveTo(player, root.Position + delta.Unit * math.min(delta.Magnitude, speed * dt))
		end
		advance(dt, dt)
		spent += dt
	end
	return spent, stopped
end
local function effect(player)
	return player:GetAttribute("TrapEffect")
end
local function openDoor(player)
	if not WindowService.IsBroken(id) then
		assert(breakDoor(player, plot, 400), `{player.Name} n'a pas cassé la porte`)
	end
end
-- Prise au présentoir par le vrai remote (début et fin du maintien).
local function grab(player, slot)
	standBy(player, plot, slot)
	fireAs(player, "StealItem", index, slot, "Begin")
	advance(1.0)
	fireAs(player, "StealItem", index, slot, "End")
	flush()
	for _, d in player.Character:GetDescendants() do
		if d:IsA("BasePart") and d.CollisionGroup == nil then
			d.CollisionGroup = "Default"
		end
	end
	return CarryService.IsCarrying(player)
end
-- Du présentoir à la rue par la ligne X = x de la porte.
local function goOut(player, x)
	moveTo(player, S.center) -- à plus de 30 studs des pièges : ce déplacement du banc n'est pas un trajet (Traps.SweepMax)
	advance(0.2)
	moveTo(player, P(x, INSIDE))
	return walk(player, P(x, OUTSIDE))
end
local function goHome(player)
	local home = refsOfShop(shopOf(player))
	local up = Vector3.new(0, Y - 3, 0)
	walkTo(player, HUB_CENTER, 34)
	walkTo(player, home.outside + up, 34)
	walkTo(player, home.center + up, 34)
	advance(0.3)
end
local function rest()
	moveTo(eve, H.center)
	moveTo(bob, refsOfShop(shopOf(bob)).center)
	moveTo(ada, P(20, 30))
	advance(16) -- piège réarmé (15 s), immunité (8 s) finie
end
local function owns(data, itemId)
	for _, item in data.Items do
		if item.Id == itemId then
			return true
		end
	end
	return false
end
moveTo(ada, P(20, 30))

if SCENARIO == "off" then
	section("coupé : le vol d'aujourd'hui")
	level(4)
	check(TrapService.IsEnabled() == false, "pièges coupés")
	check(traps() == "" and plot:FindFirstChild("PlacedTraps") == nil, "aucun piège posé, aucun dossier")
	openDoor(eve)
	check(grab(eve, 1), "Eve prend l'objet du présentoir 1")
	local _, stopped = goOut(eve, 0)
	check(stopped == 0 and effect(eve) == nil, "Eve sort sans arrêt, sans attribut")
	goHome(eve)
	check(owns(eveData, "Z1_CanetteDeSoda") and adaData.Items["v-soda"] == nil, "objet déposé chez Eve")
	check(#notifies(eve, "walked into") == 0 and #notifies(ada, "walked into") == 0, "aucun message de piège")
elseif OLD then
	section("Traps sans TrapsThiefOnly : le comportement de novembre, inchangé")
	level(4)
	check(traps() == "GlueMat,NetBox,AlarmGate,GlueMat", `disposition d'avant (trouvé {traps()})`)
	openDoor(eve)
	-- Un visiteur les mains vides, centre du corps dans la zone du portique (4,5 studs de haut).
	moveTo(bob, P(4, OUTSIDE))
	advance(0.2)
	local _, stopped = walk(bob, P(4, INSIDE))
	check(near(stopped, 1.5, 0.05), `Bob, visiteur, arrêté 1,5 s par le portique (trouvé {stopped})`)
	check(#remotes("CameraSpotted") == 1, "portique : le propriétaire reçoit CameraSpotted")
	-- La colle, 3 studs de haut : le centre du corps d'un R15 debout passe au-dessus.
	moveTo(eve, P(-4, OUTSIDE))
	advance(0.2)
	_, stopped = walk(eve, P(-4, INSIDE))
	check(stopped == 0 and effect(eve) == nil, "colle : Eve debout passe au-dessus de la zone de 3 studs (défaut d'avant, prouvé)")
	moveTo(eve, S.origin * Vector3.new(-4, 1.8, -36))
	advance(0.2)
	check(effect(eve) == "GlueMat" and walkSpeed(eve) == 0, "colle : arrêtée, centre du corps dans la zone")
	advance(1.1)
	check(near(walkSpeed(eve), 20, 0.01) and effect(eve) == "GlueMat", `colle : ralentie de moitié ensuite (trouvé {walkSpeed(eve)})`)
	advance(4.2)
	check(effect(eve) == nil and near(walkSpeed(eve), 40, 0.01), "colle : libre 5 s après")
else
	section("pose : un piège par niveau, trois au plus")
	check(TrapService.IsEnabled() == true, "pièges allumés")
	level(1)
	check(traps() == "GlueMat", `niveau 1 : la colle (trouvé {traps()})`)
	level(2)
	check(traps() == "GlueMat,BananaPeel", `niveau 2 : plus la banane (trouvé {traps()})`)
	level(3)
	check(traps() == "GlueMat,BananaPeel,AlarmGate", `niveau 3 : plus le portique (trouvé {traps()})`)
	level(4)
	check(traps() == "GlueMat,BananaPeel,AlarmGate", `niveau 4 d'un ancien profil : trois pièges, ni trappe ni filet (trouvé {traps()})`)
	check(near(walkSpeed(bob), 40, 0.01), `joueur en zone safe : 40 studs/s (trouvé {walkSpeed(bob)})`)

	section("personne d'autre qu'un voleur chargé")
	openDoor(eve)
	for _, x in { -4, 0, 4 } do
		moveTo(bob, P(x, OUTSIDE))
		advance(0.2)
		local _, stopped = walk(bob, P(x, INSIDE))
		local _, back = walk(bob, P(x, OUTSIDE))
		check(stopped == 0 and back == 0 and effect(bob) == nil, `Bob, visiteur les mains vides, entre et sort en X {x} sans être touché`)
		moveTo(ada, P(x, INSIDE))
		advance(0.2)
		_, stopped = walk(ada, P(x, OUTSIDE))
		check(stopped == 0 and effect(ada) == nil, `Ada, propriétaire, passe en X {x} sans être touchée`)
	end
	moveTo(eve, P(0, OUTSIDE))
	advance(0.2)
	local _, stoppedIn = walk(eve, P(0, INSIDE))
	check(stoppedIn == 0, "Eve, qui a cassé la porte, entre les mains vides sans être arrêtée")
	check(#notifies(bob, "walked into") == 0 and #notifies(eve, "walked into") == 0, "aucun message de piège")

	section("vol complet par la colle : un arrêt de 1 s, puis l'objet arrive chez Eve")
	check(grab(eve, 1) and PvPService.IsThiefOf(eve, ada), "Eve vole la Canette de soda")
	advance(0.1)
	check(near(walkSpeed(eve), 34, 0.01), `voleur chargé : 34 studs/s (trouvé {walkSpeed(eve)})`)
	local spent, stopped = goOut(eve, -4)
	check(near(stopped, 1, 0.05), `colle : arrêtée 1 s (trouvé {stopped})`)
	check(near(spent, 16 / 34 + 1, 0.08), `sortie de 16 studs : {spent} s, pour 0,47 s de course et 1 s d'arrêt`)
	check(effect(eve) == nil and near(walkSpeed(eve), 34, 0.01), "aussitôt à 34 studs/s, plus d'attribut TrapEffect (aucun ralenti)")
	check(PvPService.IsThiefOf(eve, ada) and CarryService.IsCarrying(eve), "Eve porte toujours l'objet : le vol continue")
	check(#notifies(eve, "You walked into a Glue Trap!") == 1 and #notifies(ada, "Eve walked into your Glue Trap!") == 1, "un message chez chacune")
	goHome(eve)
	check(owns(eveData, "Z1_CanetteDeSoda") and adaData.Items["v-soda"] == nil, "vol réussi : objet déposé chez Eve")

	section("banane et portique : 1,5 s, et rien de plus")
	rest()
	openDoor(eve)
	check(grab(eve, 2), "Eve vole les chips")
	_, stopped = goOut(eve, 0)
	check(near(stopped, 1.5, 0.05), `banane : arrêtée 1,5 s (trouvé {stopped})`)
	-- Un seul arrêt par vol : elle repasse sur les trois pièges, longtemps après l'immunité de 8 s.
	advance(10)
	for _, x in { -4, 4, 0 } do
		local _, again = goOut(eve, x)
		check(again == 0, `même vol, X {x} : pas de deuxième arrêt`)
	end
	goHome(eve)
	check(owns(eveData, "Z1_PaquetDeChips"), "deuxième vol réussi")
	rest()
	openDoor(eve)
	check(grab(eve, 3) or grab(eve, 4), "Eve vole encore")
	_, stopped = goOut(eve, 4)
	check(near(stopped, 1.5, 0.05), `portique : arrêtée 1,5 s (trouvé {stopped})`)
	check(#remotes("CameraSpotted") == 0, "portique : aucun CameraSpotted (la marque rouge et l'alerte de vol suffisent)")
	goHome(eve)
	check(PvPService.GetTheft(eve) == nil, "troisième vol fini")

	section("esquive : à côté des pièges, ou en sautant")
	rest()
	openDoor(eve)
	check(grab(eve, 4) or grab(eve, 5), "Eve vole encore")
	_, stopped = goOut(eve, -2)
	check(stopped == 0, "entre la colle et la banane : aucun arrêt")
	moveTo(eve, S.center)
	advance(0.2)
	moveTo(eve, S.origin * Vector3.new(-4, Y + 3, INSIDE)) -- pieds à 3 studs du sol, au-dessus de la colle
	_, stopped = walk(eve, S.origin * Vector3.new(-4, Y + 3, OUTSIDE))
	check(stopped == 0, "saut par-dessus la colle : aucun arrêt")

	section("batte : jamais deux arrêts à la suite")
	goHome(eve)
	rest()
	openDoor(eve)
	check(grab(eve, 5) or grab(eve, 4), "Eve vole encore")
	-- Ada frappe Eve arrêtée par la colle : l'arrêt du piège s'efface, il ne reste que celui du coup.
	moveTo(eve, S.center)
	advance(0.2)
	moveTo(eve, P(-4, -36))
	advance(0.15)
	check(effect(eve) == "GlueMat" and walkSpeed(eve) == 0, "Eve prise par la colle")
	moveTo(ada, P(-4, -32), S.front)
	humanoidOf(ada):EquipTool(batOf(ada))
	fireAs(ada, "SwingBat")
	flush()
	check(BatService.IsStunned(eve) or BatService.IsRagdolled(eve), "Ada frappe Eve pendant l'arrêt")
	advance(0.15)
	check(effect(eve) == nil, "l'arrêt du piège est effacé : seul celui du coup reste")
	check(not CarryService.IsCarrying(eve), "le coup rend l'objet, comme aujourd'hui")
end

if ON then
	section("après un autre arrêt : 3 s sans piège, et rien pendant le mini-jeu du verrou")
	-- Vraies règles de TrapService, vrai vol ; l'arrêt vient du vrai BatService.IsStunned, forcé le temps du contrôle.
	rest()
	advance(60) -- interdiction de voler d'Eve (60 s) finie
	openDoor(eve)
	check(grab(eve, 4) or grab(eve, 5), "Eve vole de nouveau")
	local realStunned = BatService.IsStunned
	BatService.IsStunned = function(player)
		return player == eve
	end
	moveTo(eve, P(-4, -36))
	advance(0.3)
	check(effect(eve) == nil, "étourdie dans la colle : le piège ne la prend pas")
	BatService.IsStunned = realStunned
	advance(2.5)
	check(effect(eve) == nil, "2,5 s après : toujours pas")
	advance(0.8)
	check(effect(eve) == "GlueMat", "plus de 3 s après, encore dans la colle : prise")
	advance(1.2)
	goHome(eve)

	rest()
	openDoor(eve)
	check(grab(eve, 6), "Eve vole avant le verrou")
	moveTo(eve, S.center)
	assert(SkillTreeService.LockFor(ada, 40))
	advance(0.3)
	check(eve:GetAttribute("LockTrapState") == "Trapped", "Eve enfermée par le verrou")
	moveTo(eve, P(-4, -36))
	advance(0.4)
	check(effect(eve) == nil, "enfermée, sur la colle : aucun arrêt")
	advance(15)
	check(eve:GetAttribute("LockTrapState") == "Escape", "fin du piège du verrou : Eve doit sortir par une vitre")
	moveTo(eve, P(0, -36))
	advance(0.4)
	check(effect(eve) == nil, "pendant sa sortie : aucun arrêt")

	section("départ et réapparition")
	leave(eve)
	advance(1)
	check(#TrapService.GetTraps(plot) == 3, "les pièges d'Ada restent posés")
	leave(ada)
	advance(2.5)
	check(#TrapService.GetTraps(plot) == 0 and plot:FindFirstChild("PlacedTraps") == nil, "Ada partie : pièges retirés")
end

section("sortie")
check(not logHas("tick :", "WARN"), "aucune erreur dans les boucles des services")
check(not logHas("[TrapService]", "WARN"), "aucun avertissement de TrapService")
check(not logHas("ERREUR"), "aucune erreur")
check(not logHas("mal formé", "WARN"), "aucun envoi de remote mal formé")
summary(`scénario {SCENARIO}`)
