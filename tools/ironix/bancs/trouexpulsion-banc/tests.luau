--!nocheck
-- Banc trouexpulsion (18/12, Cantin, bug vu en PROD : « il ne faut pas que la personne expulsée ni toute autre personne puisse
-- re-rentrer par le trou qui a été fait par l'expulsion » ; Features.LockExitNoReentry / LockExitNoReentryDev).
-- Vrais LockTrapService, GlassThrowService, PvPService… sur le faux Roblox d'a32 (préambule repris de verroupiege). Le faux
-- Roblox n'a pas de collisions : « peut traverser les murs » = toutes ses pièces dans GlassThrown et les murs dans
-- GlassThrowBarrier ; « retenu dedans » = PvPService.KeepsInside vrai (le serveur ne le sort pas).
-- SCENARIO (posé par run.sh) :
--   on    LockTrapGame et LockExitNoReentry allumés : l'évadé qui revient vers la boutique perd son passage, rentré il est
--         sorti par le serveur ; à-coup de moins de 0,5 stud toléré ; sortie tout droit inchangée ; mur du fond ; Bob jamais ;
--   off   LockExitNoReentry coupé : la règle d'avant (le bug) : l'évadé revenu dedans garde son passage et reste retenu.
-- Attentes en littéraux (vitres à ±31,6, murs de Bounds à ±32, mur du fond posé à z 8, marge de retour 0,5 stud).
-- Régressions attrapées : passage gardé en revenant ; évadé revenu dedans retenu (non sorti) ; passage coupé à la moindre
-- secousse ou avant d'être sorti ; sortie tout droit cassée ; retour par le mur du fond ignoré ; quoi que ce soit de changé coupé.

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
setFeature("LockTrapGame", true)
setFeature("LockTrapGameDev", false)
-- Cantin 21/12 : la sortie du propriétaire par la vitre a son banc (lockchase) ; ici, coupée : la règle d'avant, inchangée.
setFeature("OwnerWindowExit", false, true)
setFeature("OwnerWindowExitDev", false, true)
setFeature("LockExitNoReentry", ON)
setFeature("LockExitNoReentryDev", false)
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

local function passOpen(player)
	return groupsOf(player.Character) == "GlassThrown"
end
local function wallsOpen()
	return groupsOf(plot:FindFirstChild("PlotBarrier")) == "GlassThrowBarrier"
end
-- Enferme `player` au centre, attend la fin des 15 s : il a sa sortie (« Escape »).
local function trapAndWait(player, position)
	waitUnlocked()
	enter(player, position or S.center)
	advance(0.3)
	local t = lock(600)
	advanceUntil(t + 15.3)
	return t
end

section(`configuration (passe {SCENARIO})`)
check(LockTrapService.IsOn() == true, "mini-jeu du verrou allumé")

section("Eve s'échappe par la vitre de gauche puis fait demi-tour")
trapAndWait(eve)
check(stateOf(eve) == "Escape" and passOpen(eve) and wallsOpen(), "à 15 s : Eve peut sortir (murs ouverts pour elle)")
moveTo(eve, P(-20, 3, 0))
advance(0.2)
walkTo(eve, P(-33.5, 3, 0)) -- 1,5 stud hors du mur de gauche (x −32), dans la marge de 3 studs
advance(0.2)
check(#holes() == 1 and holes()[1].args[2] == paneL, "la vitre de gauche éclate (le trou)")
check(not isInside(eve), "Eve est dehors, à 1,5 stud du mur")
check(passOpen(eve) and stateOf(eve) == "Escape", "encore dans la marge : elle garde son passage (sortie en cours)")
walkTo(eve, P(-33.2, 3, 0)) -- à-coup de 0,3 stud vers le mur
advance(0.2)
check(passOpen(eve), "à-coup de 0,3 stud vers le mur : passage gardé (pas coupé à la moindre secousse)")
-- Demi-tour, par le trou, pas à pas (walkTo marcherait encore vers la cible après une sortie par le serveur).
moveTo(eve, P(-32.4, 3, 0))
advance(0.1)
if ON then
	check(not passOpen(eve) and not isInside(eve), "revenue à 0,4 stud du mur (1,1 stud vers la boutique), encore dehors : passage déjà retiré")
else
	check(passOpen(eve), "coupé (avant) : revenue à 0,4 stud du mur, passage gardé")
end
moveTo(eve, P(-30.5, 3, 0))
advance(0.3)
if ON then
	check(not passOpen(eve), `demi-tour : Eve a perdu son passage (pièces : {groupsOf(eve.Character)})`)
	check(not wallsOpen(), "murs de la boutique rendus au groupe Default")
	check(stateOf(eve) == nil and LockTrapService.GetState(eve) == nil, "plus d'état « Escape »")
	check(PvPService.KeepsInside(eve, plot) == false, "plus retenue par le verrou")
	check(not isInside(eve), "posée dedans malgré tout (le faux Roblox n'a pas de murs) : ressortie par le serveur")
else
	check(passOpen(eve) and wallsOpen(), "coupé (avant) : Eve garde son passage en revenant")
	check(isInside(eve) and at(eve, P(-30.5, 3, 0)), "coupé (avant) : Eve est rentrée par le trou et y reste")
	check(PvPService.KeepsInside(eve, plot) == true and stateOf(eve) == "Escape", "coupé (avant) : toujours retenue, état « Escape »")
end

section("Bob, de dehors, jamais")
moveTo(bob, P(-34, 3, 0))
advance(0.2)
moveTo(bob, P(-32.4, 3, 0))
advance(0.1)
moveTo(bob, P(-30.5, 3, 0))
advance(0.3)
check(groupsOf(bob.Character) == "Default", "Bob : pièces dans le groupe Default (les murs l'arrêtent)")
check(not isInside(bob) and stateOf(bob) == nil and PvPService.KeepsInside(bob, plot) == false, "Bob posé dedans : ressorti par le serveur, aucun état")

section("Dan sort puis rentre d'un bond entre deux relevés")
moveTo(eve, S.outside)
waitUnlocked()
moveTo(bob, S.outside)
trapAndWait(dan)
check(stateOf(dan) == "Escape" and passOpen(dan), "Dan peut sortir")
moveTo(dan, P(-20, 3, 0))
advance(0.2)
walkTo(dan, P(-34, 3, 0)) -- 2 studs dehors
advance(0.1)
check(passOpen(dan) and not isInside(dan), "Dan dehors, passage encore ouvert (sortie en cours)")
moveTo(dan, P(-25, 3, 0)) -- d'un bond, revenu dedans
advance(0.3)
if ON then
	check(not passOpen(dan) and stateOf(dan) == nil, "revenu dedans d'un bond : passage et état retirés")
	check(not isInside(dan) and PvPService.KeepsInside(dan, plot) == false, "ressorti par le serveur, plus retenu")
else
	check(passOpen(dan) and isInside(dan) and PvPService.KeepsInside(dan, plot) == true, "coupé (avant) : revenu dedans, retenu, passage gardé")
end

section("Fay sort tout droit : inchangé")
moveTo(dan, S.outside)
waitUnlocked()
trapAndWait(fay)
check(stateOf(fay) == "Escape" and passOpen(fay), "Fay peut sortir")
moveTo(fay, P(10, 3, 0))
advance(0.2)
walkTo(fay, P(37, 3, 0))
advance(0.3)
check(not isInside(fay) and at(fay, P(37, 3, 0)), "Fay sortie à pied par la droite")
check(stateOf(fay) == nil and not passOpen(fay) and not wallsOpen(), "Fay dehors : état et groupes retirés comme avant")

section("Eve sort par le mur du fond (z 8) puis revient")
moveTo(fay, S.outside)
waitUnlocked()
trapAndWait(eve, P(0, 3, 0))
check(stateOf(eve) == "Escape" and passOpen(eve), "Eve peut sortir")
walkTo(eve, P(0, 3, 10)) -- 2 studs derrière le mur du fond
advance(0.2)
check(passOpen(eve), "derrière le mur du fond : passage ouvert (sortie en cours)")
moveTo(eve, P(0, 3, 8.5))
advance(0.1)
check(passOpen(eve) == not ON, if ON then "revenue à 0,5 stud derrière le mur du fond : passage déjà retiré" else "coupé (avant) : passage gardé derrière le mur du fond")
moveTo(eve, P(0, 3, 6))
advance(0.3)
if ON then
	check(not passOpen(eve) and stateOf(eve) == nil and PvPService.KeepsInside(eve, plot) == false, "revenue par le mur du fond : passage retiré, plus retenue")
	check(not isInside(eve), "ressortie par le serveur")
else
	check(passOpen(eve) and PvPService.KeepsInside(eve, plot) == true, "coupé (avant) : revenue par le fond, retenue, passage gardé")
end

section("sortie")
check(not logHas("tick :", "WARN"), "aucune erreur dans les boucles des services")
check(not logHas("[LockTrapService] passage", "WARN"), "aucune erreur dans LockTrapService")
check(not logHas("mal formé", "WARN"), "aucun envoi de remote mal formé")
summary(`scénario {SCENARIO}`)
