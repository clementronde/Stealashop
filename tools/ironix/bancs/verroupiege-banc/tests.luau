--!nocheck
-- Banc verroupiege (17/12, Cantin : mini-jeu du verrou ; Features.LockTrapGame / LockTrapGameDev).
-- SCENARIO (posé par run.sh) :
--   on    LockTrapGame = true : piège de 15 s (Cantin 17/12 : 30 → 15), l'intrus enfermé vole encore (présentoir, portage,
--         sortie par une vitre avec l'objet, dépôt), sortie par les vitres, verrou relancé, fins de situation ;
--   off   LockTrapGame = false, LockTrapGameDev = false : exactement la sortie devant la porte d'avant.
-- Attentes en littéraux (15 s de piège, verrous de 600, 100, 40 et 30 s posés par le banc, textes anglais, noms des groupes
-- de collision, hauteur du trou 14,3 = 14 + 0,3). Rien n'est recalculé avec Config/LockTrap.
-- Régressions attrapées : piège à la durée du verrou (600 s) ou à l'ancienne durée (30 s) au lieu de 15 ; intrus enfermé qui ne
-- peut plus voler (fenêtre de vol fermée par le verrou) ou joueur de dehors qui le peut ; intrus sorti devant la porte pendant le piège ;
-- murs ouverts avant la fin, ouverts pour un joueur de dehors ou laissés ouverts après la sortie ; vitre qui n'éclate pas, ou
-- à chaque image, ou depuis dehors ; nouveau piège au verrou relancé ou prolongé ; attributs ou groupes laissés après une
-- mort, un départ, une fin de verrou, une sortie par un coup, une boutique rendue ; quoi que ce soit de posé interrupteur coupé.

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
local ON = SCENARIO == "on"
setFeature("ShopLock", true)
setFeature("LockTrapGame", ON)
setFeature("LockTrapGameDev", false)
-- Cantin 21/12 : la sortie du propriétaire par la vitre a son banc (lockchase) ; ici, coupée : la règle d'avant, inchangée.
setFeature("OwnerWindowExit", false, true)
setFeature("OwnerWindowExitDev", false, true)
for _, name in { "LongLockFactor", "LockPlusFive", "ShopLockFloorButton", "ShopGlassThrow", "LockShopServerRange", "ShopInsideBackWall" } do
	both(name, false)
end
for _, name in { "LockBrokenDoor", "LockNoCooldown", "LockNoGap", "ShopGlassExitThrough", "ShopGlassRebuildWithInside" } do
	both(name, true)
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
for _, name in { "SkillTreeService", "GlassThrowService", "LockTrapService" } do
	moduleScript(SERVICES, name, `server/Services/{name}.luau`)
end
moduleScript(CONTROLLERS, "LockTrapController", "client/Controllers/LockTrapController.luau")

-- Faux PhysicsService d'a32 complété (liste des groupes, lecture d'une règle) : GlassThrowService en a besoin.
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

startServer()
local SkillTreeService = serverModule("SkillTreeService")
local LockTrapService = serverModule("LockTrapService")
local ShopInside = sharedModule("ShopInside")
WindowService.GetPlotRegen = function()
	return 0
end

local ada = join("Ada", victimProfile())
local eve = join("Eve", newProfile())
local bob = join("Bob", newProfile())
local dan = join("Dan", newProfile())
local fay = join("Fay", newProfile())
advance(1.2)
startClient(eve)
local Counter = clientModule("LockTrapController")
advance(0.5)

local plot = shopOf(ada)
local id = windowIdOf(plot)
local S = refsOfShop(plot)
local bounds = plot:FindFirstChild("Bounds")
local function P(x, y, z)
	return S.origin * Vector3.new(x, y, z)
end
-- Vitres de la boutique d'Ada : gauche et droite, du sol (0,3) à l'étage (20,3), comme les Pane_* de Clément (sans collision).
local function pane(name, x)
	local part = make("Part", { Name = name, Anchored = true, CanCollide = false, Transparency = 0.65, CFrame = S.origin * CFrame.new(x, 10.3, 0), Size = Vector3.new(0.3, 20, 22) }, plot)
	addTag(part, "ShopGlass")
	return part
end
local paneL = pane("Pane_L_01", -31.6)
local paneR = pane("Pane_R_01", 31.6)

-- Faux Roblox d'a32 : une pièce n'y a pas de CollisionGroup ; dans Roblox, c'est « Default » (GlassThrowService ne prend
-- que les murs du groupe Default).
for _, d in Workspace:GetDescendants() do
	if d:IsA("BasePart") and d.CollisionGroup == nil then
		d.CollisionGroup = "Default"
	end
end

local function serverNow()
	return Workspace:GetServerTimeNow()
end
local function advanceUntil(t)
	if t > serverNow() then
		advance(t - serverNow())
	end
end
local function lockLeft()
	local u = plot:GetAttribute("LockedUntil")
	return if type(u) == "number" then u - serverNow() else 0
end
local function lock(seconds)
	local ok, reason = SkillTreeService.LockFor(ada, seconds)
	assert(ok, tostring(reason))
	return serverNow()
end
local function waitUnlocked()
	local u = plot:GetAttribute("LockedUntil")
	if type(u) == "number" then
		advanceUntil(u + 0.5)
	end
end
local function stateOf(player)
	return player:GetAttribute("LockTrapState"), player:GetAttribute("LockTrapEndsAt")
end
local function isInside(player)
	local root = rootOf(player)
	return root ~= nil and ShopInside.Contains(plot, bounds, root.Position)
end
local function at(player, position)
	local root = rootOf(player)
	return root ~= nil and (root.Position - position).Magnitude < 0.01
end
local function groupsOf(instance)
	local set, count = {}, 0
	for _, d in instance:GetDescendants() do
		if d:IsA("BasePart") then
			set[d.CollisionGroup or "(aucun)"] = true
			count += 1
		end
	end
	local names = {}
	for name in set do
		table.insert(names, name)
	end
	table.sort(names)
	return table.concat(names, ","), count
end
local function holes(filter)
	return remotes("GlassThrow", function(e)
		return e.args[1] == "Hole" and (filter == nil or filter(e))
	end)
end
local function enter(player, position)
	if not WindowService.IsBroken(id) then
		assert(breakDoor(player, plot, 400), `{player.Name} n'a pas cassé la porte`)
	end
	moveTo(player, position)
end
-- Prise au présentoir par le vrai remote (étapes Begin et End du maintien, a265), comme l824 : vrai si le joueur porte.
local function grab(player, slot)
	standBy(player, plot, slot)
	local index = plot:GetAttribute("PlotIndex")
	fireAs(player, "StealItem", index, slot, "Begin")
	advance(1.0)
	fireAs(player, "StealItem", index, slot, "End")
	flush()
	-- Faux Roblox d'a32 : l'objet porté (pièces neuves) n'a pas de CollisionGroup ; dans Roblox, « Default » (comme plus haut).
	for _, d in player.Character:GetDescendants() do
		if d:IsA("BasePart") and d.CollisionGroup == nil then
			d.CollisionGroup = "Default"
		end
	end
	return CarryService.IsCarrying(player)
end

section(`configuration (passe {SCENARIO})`)
check(LockTrapService.IsOn() == ON, `LockTrapService.IsOn() = {tostring(ON)}`)
check(type(PvPService.KeepsInside) == "function", "accroche PvPService.KeepsInside présente")

if not ON then
	section("coupé : comme avant")
	enter(eve, S.center)
	advance(0.3)
	check(isInside(eve), "Eve est dans la boutique d'Ada, porte cassée")
	lock(600)
	advance(0.3)
	check(not WindowService.IsBroken(id), "porte refaite par le verrou")
	check(not isInside(eve), "Eve sortie devant la porte par le serveur (règle d'avant)")
	check(plot:GetAttribute("StealOpen") == nil, "fenêtre de vol fermée par le verrou (règle d'avant)")
	check(#notifies(eve, "door") + #notifies(eve, "shop") > 0, "Eve a reçu le message de sortie d'avant")
	check(stateOf(eve) == nil and stateOf(ada) == nil, "aucun attribut LockTrapState")
	check(PvPService.KeepsInside(eve, plot) == false and LockTrapService.Holds(eve, plot) == false, "personne n'est retenu")
	check(LockTrapService.GetState(eve) == nil, "aucun décompte")
	moveTo(eve, S.center)
	advance(31)
	check(not isInside(eve), "Eve remise dedans : sortie de nouveau")
	check(groupsOf(eve.Character) == "Default" and groupsOf(plot:FindFirstChild("PlotBarrier")) == "Default", "aucun groupe de collision posé après 31 s")
	check(#remotes("GlassThrow") == 0, "aucune vitre éclatée")
	check(Counter.GetState().Text == nil and eve.PlayerGui:FindFirstChild("LockTrapV0") == nil, "aucun compteur chez Eve")
	check(math.abs(lockLeft() - 568.7) < 1, `le verrou de 600 s continue (reste {lockLeft()})`)
else
	section("textes du compteur (anglais, V0)")
	local text, timer = Counter.Text("Hunt", 115, 100)
	check(text == "You have 15 s to hit the thieves in your shop!" and timer == "15s", `propriétaire : « {tostring(text)} », « {timer} »`)
	text, timer = Counter.Text("Trapped", 112.2, 100)
	check(text == "Locked in! Escape in 13 s" and timer == "13s", `enfermé, 12,2 s restantes arrondies au-dessus : « {tostring(text)} »`)
	text, timer = Counter.Text("Escape", nil, 100)
	check(text == "Smash through a window to escape!" and timer == "", `fin du piège : « {tostring(text)} »`)
	check(Counter.Text("Escaping", nil, 100) == "They're escaping!", "propriétaire, fin du piège : « They're escaping! »")
	check(Counter.Text(nil, nil, 100) == nil and Counter.Text("Autre", 130, 100) == nil, "sans état : rien")

	section("verrou sans personne dedans : comme avant")
	moveTo(eve, S.outside)
	lock(40)
	advance(0.5)
	check(math.abs(lockLeft() - 39.5) < 0.2, `verrou de 40 s posé (reste {lockLeft()})`)
	for _, p in { ada, eve, bob, dan, fay } do
		check(stateOf(p) == nil and LockTrapService.GetState(p) == nil, `{p.Name} : aucun état`)
	end
	check(groupsOf(plot:FindFirstChild("PlotBarrier")) == "Default", "murs dans le groupe Default")
	check(Counter.GetState().Text == nil, "aucun compteur")
	waitUnlocked()
	check(plot:GetAttribute("LockedUntil") == nil, "verrou fini")

	section("verrou de 10 min avec Eve dedans : piège de 15 s")
	enter(eve, S.center)
	advance(0.3)
	local t0 = lock(600)
	advance(0.2)
	check(not WindowService.IsBroken(id), "porte refaite par le verrou")
	check(at(eve, S.center), "Eve n'a pas été sortie devant la porte : toujours au centre")
	local state, endsAt = stateOf(eve)
	check(state == "Trapped", `Eve : état « Trapped » (trouvé {tostring(state)})`)
	check(type(endsAt) == "number" and math.abs(endsAt - t0 - 15) < 0.05, `Eve : fin du piège 15 s après le verrou, pas 600 ni 30 (trouvé {tostring(endsAt and endsAt - t0)})`)
	local ownerState, ownerEnds = stateOf(ada)
	check(ownerState == "Hunt" and ownerEnds == endsAt, `Ada : état « Hunt », même fin (trouvé {tostring(ownerState)})`)
	check(math.abs(lockLeft() - 599.8) < 0.2, `le verrou, lui, dure 600 s (reste {lockLeft()})`)
	check(stateOf(bob) == nil and stateOf(dan) == nil, "Bob et Dan, dehors : aucun état")
	check(PvPService.KeepsInside(eve, plot) == true and PvPService.KeepsInside(bob, plot) == false, "Eve retenue, pas Bob")

	section("pendant le piège : ni sortie ni entrée")
	walkTo(eve, P(-30.6, 3, 0)) -- contre la vitre de gauche
	advance(0.3)
	check(#holes() == 0, "Eve fonce dans la vitre pendant le piège : elle n'éclate pas")
	check(groupsOf(eve.Character) == "Default", "Eve : pièces dans le groupe Default (les murs l'arrêtent)")
	check(groupsOf(plot:FindFirstChild("PlotBarrier")) == "Default", "murs dans le groupe Default")
	check(isInside(eve) and at(eve, P(-30.6, 3, 0)), "Eve toujours dedans, pas déplacée par le serveur")
	moveTo(bob, S.center) -- un joueur de dehors posé dedans (triche) : le serveur le ressort, comme avant
	advance(0.3)
	check(not isInside(bob) and stateOf(bob) == nil, "Bob, entré pendant le piège : ressorti par le serveur, aucun état")

	section("pendant le piège : Eve, enfermée, vole encore ; Bob, de dehors, jamais")
	local adaData = DataService.Get(ada)
	check(PvPService.KeepsInside(eve, plot) == true, "Eve retenue pendant sa prise")
	check(grab(eve, 1) == true, "Eve, enfermée, prend la Canette de soda sur le présentoir 1 d'Ada")
	check(PvPService.IsThiefOf(eve, ada) and CarryService.IsCarrying(eve), "Eve porte l'objet volé (vol en cours chez Ada)")
	check(adaData.Display["1"] == "v-soda", "l'objet reste tenu chez Ada jusqu'au dépôt (règle d'aujourd'hui)")
	check(isInside(eve) and stateOf(eve) == "Trapped", "Eve toujours dedans, toujours enfermée")
	check(grab(bob, 2) == false and not PvPService.IsThiefOf(bob, ada), "Bob, posé dedans (triche) : sa prise au présentoir 2 est refusée")
	check(adaData.Display["2"] == "v-chips", "présentoir 2 intact")
	advance(0.3)
	check(not isInside(bob), "Bob ressorti par le serveur")

	advanceUntil(t0 + 5.5)
	check(Counter.GetState().Text == "Locked in! Escape in 10 s", `compteur d'Eve à 5,5 s : « {tostring(Counter.GetState().Text)} »`)
	local label = eve.PlayerGui:FindFirstChild("LockTrapV0") and eve.PlayerGui.LockTrapV0:FindFirstChild("Message")
	check(label ~= nil and label.Text == "Locked in! Escape in 10 s", "ligne de repli posée dans le PlayerGui d'Eve")
	check(label ~= nil and label.Position.Y.Scale > 0.15, "repli sous le haut de l'écran (annonces)")
	advanceUntil(t0 + 14.5)
	state = stateOf(eve)
	check(state == "Trapped" and isInside(eve), "à 14,5 s : toujours enfermée")
	check(groupsOf(eve.Character) == "Default", "à 14,5 s : murs toujours solides pour elle")

	section("à 15 s : sortie par les vitres, l'objet volé en main")
	advanceUntil(t0 + 15.3)
	state, endsAt = stateOf(eve)
	check(state == "Escape" and endsAt == nil, `Eve : état « Escape » (trouvé {tostring(state)})`)
	ownerState = stateOf(ada)
	check(ownerState == "Escaping", `Ada : état « Escaping » (trouvé {tostring(ownerState)})`)
	check(Counter.GetState().Text == "Smash through a window to escape!", `compteur d'Eve : « {tostring(Counter.GetState().Text)} »`)
	check(math.abs(lockLeft() - 584.7) < 0.2, `le verrou continue (reste {lockLeft()})`)
	check(groupsOf(eve.Character) == "GlassThrown", `Eve : toutes ses pièces dans GlassThrown (trouvé {groupsOf(eve.Character)})`)
	check(groupsOf(plot:FindFirstChild("PlotBarrier")) == "GlassThrowBarrier", `murs de la boutique d'Ada dans GlassThrowBarrier (trouvé {groupsOf(plot:FindFirstChild("PlotBarrier"))})`)
	check(Physics:CollisionGroupsAreCollidable("GlassThrown", "GlassThrowBarrier") == false, "Eve ne heurte plus ces murs")
	check(Physics:CollisionGroupsAreCollidable("Default", "GlassThrowBarrier") == true, "un joueur de dehors (Default) les heurte toujours")
	check(groupsOf(bob.Character) == "Default" and groupsOf(ada.Character) == "Default", "Bob et Ada : groupe Default")
	check(groupsOf(shopOf(bob):FindFirstChild("PlotBarrier")) == "Default", "murs de la boutique de Bob : inchangés")
	moveTo(bob, S.center)
	advance(0.3)
	check(not isInside(bob) and stateOf(bob) == nil, "Bob, entré pendant la sortie d'Eve : ressorti par le serveur")
	moveTo(eve, P(-20, 3, 0))
	advance(0.2)
	check(#holes() == 0, "loin de la vitre : pas d'éclat")
	walkTo(eve, P(-37, 3, 0)) -- à travers la vitre de gauche, jusqu'à 5 studs dehors
	advance(0.3)
	local list = holes()
	check(#list == 1, `la vitre éclate une seule fois (trouvé {#list})`)
	local hole = list[1]
	check(hole ~= nil and hole.args[2] == paneL and hole.args[5] == eve and hole.args[7] == true, "trou neuf dans la vitre de gauche, pour Eve")
	check(hole ~= nil and math.abs(hole.args[3].Y - 3.3) < 0.01, `trou à sa hauteur, rez-de-chaussée (Y {hole and hole.args[3].Y})`)
	check(not isInside(eve) and at(eve, P(-37, 3, 0)), "Eve est dehors, sortie à pied (aucune téléportation)")
	check(stateOf(eve) == nil and LockTrapService.GetState(eve) == nil, "Eve dehors : plus d'état")
	check(stateOf(ada) == nil, "Ada : plus d'état")
	check(groupsOf(eve.Character) == "Default", "Eve dehors : pièces rendues au groupe Default (les murs l'arrêtent de nouveau)")
	check(groupsOf(plot:FindFirstChild("PlotBarrier")) == "Default", "murs rendus au groupe Default")
	check(Counter.GetState().Text == nil and eve.PlayerGui:FindFirstChild("LockTrapV0") == nil, "compteur d'Eve retiré")
	check(PvPService.IsThiefOf(eve, ada) and CarryService.IsCarrying(eve), "Eve dehors porte toujours l'objet volé (vol en cours, règles d'aujourd'hui)")
	walkTo(eve, P(-37, 3, -46)) -- devant la boutique, par le côté
	walkTo(eve, S.outside)
	local H = refsOfShop(shopOf(eve))
	walkTo(eve, HUB_CENTER)
	walkTo(eve, H.outside)
	walkTo(eve, Vector3.new(H.door.X, 3, H.door.Z) - H.front * 3)
	walkTo(eve, H.center)
	advance(0.3)
	check(PvPService.GetTheft(eve) == nil and not CarryService.IsCarrying(eve), "Eve a déposé l'objet chez elle")
	check(adaData.Display["1"] == nil and adaData.Items["v-soda"] == nil, "l'objet a quitté le profil d'Ada")
	local eveHas = false
	for _, entry in DataService.Get(eve).Items do
		if entry.Id == "Z1_CanetteDeSoda" then
			eveHas = true
		end
	end
	check(eveHas, "la Canette de soda est dans le profil d'Eve")
	moveTo(eve, P(-37, 3, 0))
	advance(0.3)

	section("jamais dans l'autre sens")
	walkTo(eve, P(-33, 3, 0)) -- revient contre la vitre, de dehors
	advance(0.3)
	check(#holes() == 1, "de dehors vers la vitre : elle n'éclate pas")
	check(groupsOf(eve.Character) == "Default" and PvPService.KeepsInside(eve, plot) == false, "Eve : aucun droit de traverser, pas retenue")
	moveTo(eve, S.center) -- posée dedans (triche) : traitée comme tout joueur de dehors
	advance(0.3)
	check(not isInside(eve) and stateOf(eve) == nil, "Eve remise dedans : ressortie par le serveur, aucun nouveau piège")
	advance(7)
	check(#remotes("GlassThrow", function(e) return e.args[1] == "Repair" and e.args[2] == paneL end) == 1, "la vitre se répare (Repair)")

	section("étage, verrou prolongé puis relancé en boucle")
	waitUnlocked()
	enter(dan, P(0, 14, 0)) -- à l'étage
	advance(0.3)
	local t1 = lock(30)
	advance(0.2)
	local danState, danEnds = stateOf(dan)
	check(danState == "Trapped" and math.abs(danEnds - t1 - 15) < 0.05, "Dan, à l'étage : enfermé 15 s")
	lock(30) -- prolongé pendant le piège : 60 s de verrou
	advance(0.2)
	check(select(2, stateOf(dan)) == danEnds, "verrou prolongé : la fin du piège de Dan ne bouge pas")
	check(math.abs(lockLeft() - 59.6) < 0.2, `verrou de 60 s (reste {lockLeft()})`)
	advanceUntil(t1 + 15.3)
	check(stateOf(dan) == "Escape" and groupsOf(dan.Character) == "GlassThrown", "à 15 s : Dan peut sortir, verrou encore posé")
	for round = 1, 3 do
		waitUnlocked()
		check(plot:GetAttribute("LockedUntil") == nil and stateOf(dan) == nil and stateOf(ada) == nil, `tour {round} : verrou fini, plus d'état chez Dan ni chez Ada`)
		check(groupsOf(dan.Character) == "Default" and groupsOf(plot:FindFirstChild("PlotBarrier")) == "Default", `tour {round} : groupes rendus`)
		check(at(dan, P(0, 14, 0)), `tour {round} : Dan est resté dedans`)
		lock(30)
		local trappedAgain = false
		ON_FRAME = function()
			if stateOf(dan) == "Trapped" then
				trappedAgain = true
			end
		end
		advance(0.3)
		check(stateOf(dan) == "Escape", `tour {round} : verrou relancé, Dan garde sa sortie (« Escape » tout de suite)`)
		check(LockTrapService.GetState(dan).EndsAt == danEnds, `tour {round} : son décompte n'est pas reparti`)
		check(groupsOf(dan.Character) == "GlassThrown", `tour {round} : murs ouverts pour lui`)
		check(at(dan, P(0, 14, 0)), `tour {round} : pas sorti devant la porte par le serveur`)
		advance(5)
		ON_FRAME = nil
		check(not trappedAgain, `tour {round} : jamais « Trapped » de nouveau`)
	end
	local before = #holes()
	walkTo(dan, P(37, 14, 0)) -- à travers la vitre de droite, à l'étage
	advance(0.3)
	list = holes()
	hole = list[#list]
	check(#list == before + 1 and hole.args[2] == paneR and hole.args[5] == dan, "étage : la vitre de droite éclate pour Dan")
	check(math.abs(hole.args[3].Y - 14.3) < 0.01, `trou à la hauteur de l'étage (Y {hole.args[3].Y})`)
	check(not isInside(dan) and stateOf(dan) == nil and groupsOf(dan.Character) == "Default", "Dan dehors : état et groupe retirés")
	check(groupsOf(plot:FindFirstChild("PlotBarrier")) == "Default", "murs rendus")

	section("porte déjà refaite avec Fay dedans (Sealed), puis verrou : Fay vole encore")
	waitUnlocked()
	enter(fay, S.center)
	advance(0.3)
	check(WindowService.Rebuild(id) == true, "porte refaite avec Fay dedans, sans verrou (ShopGlassRebuildWithInside)")
	advance(0.3)
	check(plot:GetAttribute("StealOpen") == true and isInside(fay), "Fay dedans, fenêtre de vol ouverte pour elle (Sealed)")
	local t3 = lock(40)
	advance(0.3)
	check(stateOf(fay) == "Trapped" and math.abs(select(2, stateOf(fay)) - t3 - 15) < 0.05, "verrou porte intacte : Fay enfermée 15 s")
	check(plot:GetAttribute("StealOpen") == true, "le verrou ne ferme pas la fenêtre de vol de Fay (avant : fermée)")
	check(grab(fay, 2) == true and PvPService.IsThiefOf(fay, ada), "Fay, enfermée, prend le Paquet de chips (présentoir 2)")
	check(grab(bob, 4) == false and not PvPService.IsThiefOf(bob, ada), "Bob, posé dedans (triche) : prise refusée")
	advance(0.3)
	check(not isInside(bob), "Bob ressorti par le serveur")
	advanceUntil(t3 + 15.3)
	check(stateOf(fay) == "Escape" and CarryService.IsCarrying(fay), "à 15 s : Fay peut sortir, l'objet en main")
	walkTo(fay, P(37, 3, 0))
	advance(0.3)
	check(not isInside(fay) and PvPService.IsThiefOf(fay, ada), "Fay sortie par la vitre de droite avec l'objet")
	advance(0.3)
	check(plot:GetAttribute("StealOpen") == nil, "plus personne de retenu dedans : fenêtre de vol fermée")
	walkTo(fay, P(37, 3, -46))
	walkTo(fay, S.outside)
	local F = refsOfShop(shopOf(fay))
	walkTo(fay, HUB_CENTER)
	walkTo(fay, F.outside)
	walkTo(fay, Vector3.new(F.door.X, 3, F.door.Z) - F.front * 3)
	walkTo(fay, F.center)
	advance(0.3)
	check(PvPService.GetTheft(fay) == nil and DataService.Get(ada).Display["2"] == nil, "Fay a déposé le Paquet de chips chez elle")
	moveTo(fay, S.outside)
	advance(0.3)

	section("mort, départ, fin du verrou, coup, boutique rendue")
	waitUnlocked()
	enter(eve, P(-10, 3, 0))
	moveTo(bob, P(0, 3, 0))
	moveTo(dan, P(10, 3, 0))
	moveTo(fay, P(0, 3, 10))
	advance(0.3)
	local t2 = lock(100)
	advance(0.2)
	for _, p in { eve, bob, dan, fay } do
		check(stateOf(p) == "Trapped", `{p.Name} enfermé`)
	end
	kill(eve)
	advance(0.3)
	check(stateOf(eve) == nil and LockTrapService.GetState(eve) == nil, "Eve morte : état retiré")
	check(stateOf(ada) == "Hunt", "Ada : toujours « Hunt » (trois enfermés)")
	leave(dan)
	advance(0.3)
	check(LockTrapService.GetState(dan) == nil, "Dan parti : décompte oublié")
	plot:SetAttribute("LockedUntil", nil) -- le verrou finit avant les 15 s (méga lock retiré, par exemple)
	advance(0.3)
	check(stateOf(bob) == nil and stateOf(fay) == nil and stateOf(ada) == nil, "fin du verrou avant 15 s : plus d'état chez personne")
	check(groupsOf(bob.Character) == "Default" and groupsOf(plot:FindFirstChild("PlotBarrier")) == "Default", "fin du verrou : aucun groupe posé")
	lock(100)
	advance(0.2)
	check(stateOf(bob) == "Trapped" and math.abs(select(2, stateOf(bob)) - t2 - 15) < 0.05, "verrou relancé avant 15 s : le décompte de Bob continue, il ne repart pas")
	check(PvPService.KickOut(plot, bob, "banc verroupiege") == true, "Bob sorti par un coup (défense de boutique)")
	advance(0.3)
	check(not isInside(bob) and stateOf(bob) == nil and LockTrapService.GetState(bob) == nil, "Bob dehors : état retiré")
	check(stateOf(fay) == "Trapped" and stateOf(ada) == "Hunt", "Fay toujours enfermée, Ada « Hunt »")
	advanceUntil(t2 + 15.3)
	check(stateOf(fay) == "Escape" and groupsOf(fay.Character) == "GlassThrown", "à 15 s du premier verrou : Fay peut sortir")
	leave(ada)
	advance(0.3)
	check(fay:GetAttribute("LockTrapState") == nil and LockTrapService.GetState(fay) == nil, "Ada partie (boutique rendue) : état de Fay retiré")
	check(groupsOf(fay.Character) == "Default" and groupsOf(plot:FindFirstChild("PlotBarrier")) == "Default", "boutique rendue : groupes rendus")
end

section("sortie")
check(not logHas("tick :", "WARN"), "aucune erreur dans les boucles des services")
check(not logHas("[LockTrapService] passage", "WARN"), "aucune erreur dans LockTrapService")
check(not logHas("[LockTrapController]", "WARN"), "aucune erreur dans LockTrapController")
check(not logHas("mal formé", "WARN"), "aucun envoi de remote mal formé")
summary(`scénario {SCENARIO}`)
